-- reader: no hooks
-- reader: title Dies irae ～Amantes amentes～
-- reader: reads Dialogue, narration, speakers, furigana, and choices
-- reader: version Version 1.0.0 (the base game)
-- reader: touch game
-- Dies irae ～Amantes amentes～, Switch.
-- Written for main build 7B32C7F2DE45AC0C10FEB3711A6932FB (the base game, no update).
--
-- light's own engine ("Malie"), a 32-bit program. The story is written in one block of text, on the
-- full screen or in a message window; the program's table of what makes up the picture leads to it. A
-- block has a list with one entry for each character of its page, in the order of the script: the
-- character (Shift-JIS), its cell on a 1280x720 screen, its opacity. The whole page is there from the
-- start, and two numbers say which characters the last press of the button brought. A reading
-- (furigana) follows the word it stands over, in smaller characters. The name on a message window's
-- plate is a block of its own, drawn beside the message's. The profile reads these once a frame;
-- nothing is hooked.
--
-- A page fills up over several presses. What each press brings is one message, and the messages
-- of a page keep their places until the page goes.
--
-- The answers of a choice are buttons, each with its text some way below it in a tree: the table holds
-- the top of the tree, and one node holds all the buttons.
--
-- Not read: the opening's text (pictures), the backlog, menus.

local BUILD = "7B32C7F2DE45AC0C10FEB3711A6932FB"
if reader.build_id ~= BUILD then
    error("this profile is for build " .. BUILD .. ", the game is " .. tostring(reader.build_id))
end
local base = reader.base

-- The table of the pieces that make up the picture: their number and the list of them.
local TABLE, N_ITEMS, ITEMS, MAX_ITEMS = 0x2168e4, 0x04, 0x10, 256
-- The piece that draws the message points at its text.
local P_TEXT, T_BLOCK = -0x64, 0x20
-- A node of the tree: the table of the nodes below it, the node above, its text, its place.
local N_TABLE, N_ABOVE, N_TEXT, N_X, N_Y = 0x04, 0x08, 0x1c, 0x60, 0x64
local TOP = 0x80               -- from a node to where the picture's own table points
local BELOW = 8                -- an answer's cells lie this much under its button's place
local MAX_ANSWERS, DEPTH = 12, 8
-- How many things can be pressed: 2 in the story, and 3 with two more for each answer in a choice. The
-- backlog and the system menu add theirs.
local SCREEN, STORY, CHOICE, EACH = 0x216944, 2, 3, 2
-- Not zero while the player has hidden the window.
local HIDDEN = 0x2168f4
-- A block of text.
local L_RECT = 0x64            -- the room for the text: left, top, right, bottom
local L_CHARS, L_COUNT = 0x84, 0x88
local L_FADE = 0xa0            -- float: how far the last press's characters have come in, 0 to 1.
                               -- 0 with every character counted as shown: a page still to come
local L_SHOWN = 0xa8           -- how many entries of the list are on screen, or fading in
local L_KIND, TEXT = 0x1c, 0x16 -- what each block of text says it is
local L_SIZE = 0xac
local ENTRY = 52
local MAX_CHARS = 2000
local WIDTH, HEIGHT = 1280, 720

-- Frames for which the number of shown characters must have stood. Fast-forward goes through a
-- press in less.
local STEADY = 4
-- Frames for which no page must be found before the last one counts as gone.
local GONE = 6
-- The search through the whole tree is made in one frame out of this many.
local LOOK = 4
-- Text with less height than this is a name.
local PLATE = 60

local function valid(p) return p ~= nil and p >= 0x400000 and p < 0x40000000 and p % 4 == 0 end

-- A block of text's fields and its room, or nil when there is none at `layer`.
local function block(layer)
    local raw = mem.read(layer, L_SIZE)
    if not raw or #raw < L_SIZE or string.unpack("<I4", raw, L_KIND + 1) ~= TEXT then return nil end
    local x0, y0, x1, y1 = string.unpack("<i4i4i4i4", raw, L_RECT + 1)
    if x0 < 0 or y0 < 0 or x1 <= x0 or y1 <= y0 or x1 > WIDTH or y1 > HEIGHT then return nil end
    return raw, {x0, y0, x1, y1}
end

-- The characters of a block, or nil when it has none.
local function characters(layer)
    local raw, rect = block(layer)
    if not raw then return nil end
    local list, count = string.unpack("<I4I4", raw, L_CHARS + 1)
    local fade, _, shown = string.unpack("<fI4I4", raw, L_FADE + 1)
    if not valid(list) or count == 0 or count > MAX_CHARS or shown > count then return nil end
    if not (fade > 0) then shown = 0 end
    return list, count, shown, rect
end

-- The list of a table, or nil.
local function listed(t)
    if not valid(t) then return nil end
    local n, items = mem.u32(t + N_ITEMS), mem.u32(t + ITEMS)
    if not n or n == 0 or n > MAX_ITEMS or not valid(items) then return nil end
    local raw = mem.read(items, 4 * n)
    if not raw or #raw < 4 * n then return nil end
    local out = {}
    for i = 1, n do out[i] = string.unpack("<I4", raw, 4 * i - 3) end
    return out
end

-- A block as a page, or nil when it has no characters or is only high enough for a name.
local function page_of(at)
    local list, count, shown, rect = characters(at)
    if not list or rect[4] - rect[2] < PLATE then return nil end
    return {list = list, count = count, shown = shown, rect = rect}
end

-- The page that a node somewhere below this one draws.
local function page_below(node, depth)
    for _, child in ipairs(listed(mem.u32(node + N_TABLE)) or {}) do
        if valid(child) then
            local owner = mem.u32(child + N_TEXT)
            local found = valid(owner) and page_of(owner - T_BLOCK)
            if found then
                found.above = node
                return found
            end
            found = depth > 0 and page_below(child, depth - 1)
            if found then return found end
        end
    end
    return nil
end

-- The page on screen, with the node that its window hangs from. Nil when there is no page, and for a
-- moment while the game replaces an element. What draws the page is in the table; while a group of
-- elements fades it is somewhere below the group instead. A full page's own block is in the table too.
local function page_layer(frame)
    local drawn, own
    local items = listed(mem.u32(base + TABLE)) or {}
    for _, item in ipairs(items) do
        if valid(item) then
            local owner = mem.u32(item + P_TEXT)
            local found = valid(owner) and page_of(owner - T_BLOCK)
            if found then
                found.above = mem.u32(item - TOP + N_ABOVE)
                drawn = found
            end
            own = page_of(item) or own
        end
    end
    local now = drawn or own
    if not now and frame % LOOK == 0 then
        for _, item in ipairs(items) do
            now = now or valid(item) and page_below(item - TOP, DEPTH) or nil
        end
    end
    return now
end

-- The entries of a list; nil while it is being made.
local function entries(page)
    local raw = mem.read(page.list, ENTRY * page.count)
    if not raw or #raw < ENTRY * page.count then return nil end
    local out, tall = {}, 0
    for i = 0, page.count - 1 do
        local code, x0, y0, x1, y1 = string.unpack("<I4i4i4i4i4", raw, i * ENTRY + 1)
        local e = {code = code, x = x0, y = y0, w = x1 - x0, h = y1 - y0}
        if code ~= 0 then
            if code > 0xffff or e.w <= 0 or e.h <= 0 or e.h > 200 then return nil end
            tall = math.max(tall, e.h)
        end
        out[i + 1] = e
    end
    for _, e in ipairs(out) do
        e.small = e.code ~= 0 and e.h * 3 < tall * 2
        e.text = e.code == 0 and "" or
            text.sjis(e.code > 0xff and string.char(e.code >> 8, e.code & 0xff) or string.char(e.code))
        e.blank = e.text == "" or e.text == "　" or e.text == " "
    end
    return out
end

local OPENS = "「『（〝“‘【＜《"
local CLOSES = "。」』）？！…”〟―"

local function one_of(set, s) return s ~= "" and s ~= nil and set:find(s, 1, true) ~= nil end

-- Whether a new row begins a new paragraph. A paragraph begins with a blank or an opening mark;
-- a row that is only the last one's overflow does not.
local function begins(before, first)
    return first.text == "　" or one_of(OPENS, first.text) or one_of(CLOSES, before.text)
end

-- One message out of the entries from `first` to `last`: its text, readings and cells.
local function message(list, first, last)
    local out, cells, ruby, length = {}, {}, {}, 0
    local before -- the last full-sized character
    local at = {}  -- where each full-sized character of the row is: {position, x, w}
    local i = first
    while i <= last do
        local e = list[i]
        if e.small then
            -- A reading: over the characters before it whose middles it covers.
            local reading, x0, x1 = {}, e.x, e.x + e.w
            while i <= last and list[i].small do
                reading[#reading + 1] = list[i].text
                x0, x1 = math.min(x0, list[i].x), math.max(x1, list[i].x + list[i].w)
                i = i + 1
            end
            local start, size
            for k = #at, 1, -1 do
                local middle = at[k][2] + at[k][3] / 2
                if middle < x0 or at[k][4].blank then break end
                if middle <= x1 or not start then
                    start = at[k][1]
                    size = (size or 0) + 1
                end
            end
            -- Dots beside a word stress it and are no reading.
            local said = table.concat(reading):gsub(" ", ""):gsub("　", "")
            local dots = said:gsub("、", ""):gsub("・", ""):gsub("﹅", "") == ""
            if start and not dots then ruby[#ruby + 1] = {start, size, said} end
        else
            if e.text ~= "" then
                if before and math.abs(e.y - before.y) > e.h // 2 then
                    at = {}
                    if begins(before, e) then
                        out[#out + 1], cells[#cells + 1] = "\n", false
                        length = length + 1
                    end
                end
                -- The blank that a paragraph begins with is no part of the message.
                local lead = e.blank and (length == 0 or out[#out] == "\n")
                if not lead then
                    out[#out + 1] = e.text
                    cells[#cells + 1] = not e.blank and {e.x, e.y, e.w, e.h}
                    at[#at + 1] = {length, e.x, e.w, e}
                    length = length + 1
                end
                before = e
            end
            i = i + 1
        end
    end
    while #out > 0 and (out[#out] == "\n" or out[#out] == "　" or out[#out] == " ") do
        out[#out], cells[#cells] = nil, nil
    end
    return table.concat(out), ruby, cells
end

-- The name on a message window's plate; "" when a line has none.
local function speaker(now)
    if not valid(now.above) then return "" end
    for _, node in ipairs(listed(mem.u32(now.above + N_TABLE)) or {}) do
        local owner = valid(node) and mem.u32(node + N_TEXT)
        if owner and valid(owner) then
            local list, count, shown, room = characters(owner - T_BLOCK)
            if list and shown > 0 and room[4] <= now.rect[2] then
                local name = entries({list = list, count = count})
                return name and (message(name, 1, count)) or ""
            end
        end
    end
    return ""
end

-- The text somewhere below a node, as entries.
local function text_below(node, depth)
    for _, child in ipairs(listed(mem.u32(node + N_TABLE)) or {}) do
        if valid(child) then
            local owner = mem.u32(child + N_TEXT)
            if valid(owner) then
                local list, count = characters(owner - T_BLOCK)
                local found = list and entries({list = list, count = count})
                if found then return found end
            end
            local found = depth > 0 and text_below(child, depth - 1)
            if found then return found end
        end
    end
    return nil
end

-- The buttons somewhere below a node: the first `count` nodes side by side that all have text below them.
local function buttons_below(node, count, depth)
    local nodes = listed(mem.u32(node + N_TABLE)) or {}
    if #nodes == count then
        local out = {}
        for i, button in ipairs(nodes) do
            local found = valid(button) and text_below(button, DEPTH)
            if not found then break end
            out[i] = {node = button, found = found}
        end
        if #out == count then return out end
    end
    for _, child in ipairs(nodes) do
        local out = depth > 0 and valid(child) and buttons_below(child, count, depth - 1)
        if out then return out end
    end
    return nil
end

-- The answers of the choice on screen from the top down, or nil: the text of all, and their cells.
local function answers(screen)
    local count = (screen - CHOICE) // EACH
    if (screen - CHOICE) % EACH ~= 0 or count < 2 or count > MAX_ANSWERS then return nil end
    for _, item in ipairs(listed(mem.u32(base + TABLE)) or {}) do
        local out = valid(item) and buttons_below(item - TOP, count, DEPTH)
        if out then
            for _, answer in ipairs(out) do
                local x, y = mem.f32(answer.node + N_X), mem.f32(answer.node + N_Y)
                if not x or not y then return nil end
                answer.x, answer.y = x // 1 | 0, y // 1 | 0
                local _
                answer.body, _, answer.cells = message(answer.found, 1, #answer.found)
            end
            table.sort(out, function(a, b) return a.y < b.y or a.y == b.y and a.x < b.x end)
            local texts, cells = {}, {}
            for i, answer in ipairs(out) do
                if i > 1 then cells[#cells + 1] = false end
                for _, c in ipairs(answer.cells) do
                    cells[#cells + 1] = c and {c[1] + answer.x, c[2] + answer.y + BELOW, c[3], c[4]}
                end
                texts[i] = answer.body
            end
            return table.concat(texts, "\n"), cells
        end
    end
    return nil
end

local page = nil     -- {key, read (entries), windows ({name, cells}), covered}
local number = 0     -- of the windows given out

local function withdraw()
    if not page then return end
    for _, window in ipairs(page.windows) do reader.layout(window.name, nil) end
    page = nil
end

local function place(window)
    reader.layout(window.name, {space = {WIDTH, HEIGHT}, glyphs = window.cells})
end

-- Takes the places of the page's words away while something else is on screen, and puts them back.
local function cover(covered)
    if not page or page.covered == covered then return end
    page.covered = covered
    for _, window in ipairs(page.windows) do
        if covered then reader.layout(window.name, nil) else place(window) end
    end
end

local choice = nil   -- {name, text, cells, since, screen, said, covered}

local function end_choice()
    if choice and choice.said then reader.layout(choice.name, nil) end
    choice = nil
end

-- Reads a choice once its answers have stood for a moment.
local function follow_choice(frame, screen)
    if choice and choice.said or frame % LOOK ~= 0 then return end
    local body, cells = answers(screen)
    if not body then return end
    if not choice or choice.text ~= body then
        choice = {name = "choice", text = body, since = frame, screen = screen, said = false, covered = false}
    end
    choice.cells = cells
    if frame - choice.since < STEADY then return end
    choice.said = true
    withdraw()
    reader.emit{text = body, channel = "choice", window = choice.name}
    place(choice)
end

reader.on_frame(function(frame)
    local screen = mem.u32(base + SCREEN)
    if not screen then return end
    local hidden = mem.u32(base + HIDDEN) ~= 0
    cover(hidden or screen ~= STORY)
    if choice and choice.said and choice.covered ~= (hidden or screen ~= choice.screen) then
        choice.covered = not choice.covered
        if choice.covered then reader.layout(choice.name, nil) else place(choice) end
    end
    if hidden then return end
    if screen ~= STORY then
        follow_choice(frame, screen)
        return
    end
    end_choice()
    local now = page_layer(frame)
    if not now and page and frame - page.seen < GONE then return end
    if not now or now.shown == 0 then
        withdraw()
        return
    end
    if page then page.seen = frame end
    -- A new page has a new list; its place can be the last one's, so its first and last
    -- characters are asked too.
    local key = (mem.read(now.list, 20) or "") .. (mem.read(now.list + (now.count - 1) * ENTRY, 20) or "")
    if not page or page.list ~= now.list or page.count ~= now.count or page.key ~= key
        or now.shown < page.read then
        withdraw()
        page = {list = now.list, count = now.count, key = key, read = 0, windows = {}, covered = false,
                shown = now.shown, since = frame, seen = frame}
        return
    end
    if now.shown ~= page.shown then
        page.shown, page.since = now.shown, frame
        return
    end
    if now.shown == page.read or frame - page.since < STEADY then return end
    local list = entries(now)
    if not list then return end
    local body, ruby, cells = message(list, page.read + 1, now.shown)
    page.read = now.shown
    if not body:find("%S") then return end
    number = number % 99 + 1
    local window = {name = "page." .. number, cells = cells}
    page.windows[#page.windows + 1] = window
    reader.emit{speaker = speaker(now), text = body, ruby = ruby, window = window.name}
    place(window)
end)
