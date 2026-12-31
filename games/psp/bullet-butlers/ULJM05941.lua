-- reader: no hooks
-- reader: title Bullet Butlers -銃弾の彼方-
-- reader: reads Narration in the opening
-- reader: version ULJM-05941 (Japan)
-- The renderer stores an index into its cache for each glyph, plus its screen
-- position. Each cache entry holds the index in the game's own font order.
-- ULJM05941.charset lists those characters starting at zero, 16 per row.
-- The table covers the opening. Unknown characters suppress the entire line.
-- Names, choices and backlog are not read.

if reader.build_id ~= "62584CFE" then error("Expected ULJM-05941 EBOOT 62584CFE") end

local chars, n = {}, 0
for _, c in utf8.codes(assert(reader.data("charset"))) do
    if c ~= 10 and c ~= 13 then
        chars[n] = utf8.char(c)
        n = n + 1
    end
end

local last, shown
local function hide()
    if shown then reader.layout("story", nil) end
    shown = false
end

reader.on_frame(function()
    local id = mem.u32(0x08BFB148)
    if not id or id == 0 or mem.u32(0x08BFB420) ~= 1 or
       mem.u32(0x08BFB16C) ~= 0 or mem.u32(0x08BFB17C) ~= 0 then
        hide()
        return
    end
    if id == last and shown then return end

    -- The final draw count excludes line breaks and stale slots from the
    -- previous line. The larger count beside the ready flag includes both.
    local count = mem.u32(0x09FFF588)
    if not count or count < 1 or count > 120 then return hide() end
    local words, cells = {}, {}
    for i = 0, count - 1 do
        local offset = i * 4
        local x = mem.u32(0x08BFC450 + offset)
        local y = mem.u32(0x08BFB450 + offset)
        local slot = mem.u32(0x08BFE450 + offset)
        if not slot or slot >= 512 or not x or not y or x >= 480 or y < 176 or y >= 272 then
            return hide()
        end
        local c = chars[mem.u32(0x08C01450 + 4 * slot)]
        if not c then return hide() end
        words[i + 1], cells[i + 1] = c, { x, y, 15, 16 }
    end
    if id ~= last then reader.emit{ window = "story", text = table.concat(words) } end
    reader.layout("story", { space = {480, 272}, glyphs = cells })
    shown, last = true, id
end)
