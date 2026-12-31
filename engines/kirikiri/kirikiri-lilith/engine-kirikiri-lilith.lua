-- reader: no hooks
-- reader: console kirikiri
-- reader: engine kirikiri-lilith
-- reader: games LPK30008_19B32096 LPK30012_43E5D705 LPK10011_0A22E1D8 HITOZUMA_ANIM_167818B3 LPK10007_D15DCF1C KR_D2867EAB LBK30040_5841DFAD LBK30068_3431A848 LPK30004_CF322320 LBK30048_997A5E9A
-- reader: reads Untested KAG page parser for dialogue, narration, speakers, ruby and choices
-- reader: no layout The proposed page input has no glyph coordinates.
--
-- Written against scenario samples from the ten builds above. Untested in game.
-- KAG_PAGE_V1 is a proposal, absent from the public core. See README.md.

local z = reader.game_id == "HITOZUMA_ANIM_167818B3" or reader.game_id == "KR_D2867EAB"

-- KiriKiri 2 gives all answers on one macro. Z builds the list one tag at a time.
local function answers(source)
    local list = {}
    if z then
        for tag in source:gmatch("%[seladd%s+[^%]]*%]") do
            local answer = tag:match('%stext%s*=%s*"([^"]+)"')
            if not answer then return end
            list[#list + 1] = answer
        end
    else
        local tag = source:match("%[SELECT_CENTER%s+[^%]]*%]")
        if not tag then return end
        for index, answer in tag:gmatch('%ssel_(%d+)%s*=%s*"([^"]+)"') do
            if tonumber(index) ~= #list + 1 then return end
            list[#list + 1] = answer
        end
    end
    if #list > 0 then return { channel = "choice", text = table.concat(list, "\n") } end
end

local function page(source)
    if source:find("\0", 1, true) or not utf8.len(source) then return end
    local lines, speaker = {}, nil
    for line in source:gmatch("[^\r\n]+") do
        local name = z and line:match("^【(.+)】$")
        if name then
            speaker = name
        elseif not line:find("^[;*@]") then
            lines[#lines + 1] = line:gsub("\\$", "")
        end
    end
    source = table.concat(lines, "\n")
    if (z and source:find("[select]", 1, true)) or (not z and source:find("%[SELECT_CENTER%s")) then
        return answers(source)
    end
    if z then
        if source:find("[seladd ", 1, true) then return end
    else
        speaker = source:match('%[NAME_[WM]%s+n="([^"]+)"')
        local stop = source:find("[T_NEXT]", 1, true)
        if not stop then return end
        source = source:sub(1, stop - 1)
    end

    -- Physical wraps in a scenario do not split a sentence. Ruby applies to
    -- the next Unicode character, even when the preceding text is multibyte.
    local parts, ruby, count = {}, {}, 0
    local function append(s)
        s = s:gsub("\n", "")
        if count == 0 then s = s:gsub("^　", "") end
        if #s > 0 then
            parts[#parts + 1] = s
            count = count + utf8.len(s)
        end
    end
    local pos = 1
    while true do
        local first = source:find("[", pos, true)
        if not first then break end
        local last = source:find("]", first + 1, true)
        if not last then return end
        local tag = source:sub(first + 1, last - 1)
        append(source:sub(pos, first - 1))
        local reading = tag:match('^ruby%s+text="([^"]+)"')
        if reading then ruby[#ruby + 1] = { count, 1, reading } end
        pos = last + 1
    end
    append(source:sub(pos))
    if ruby[#ruby] and ruby[#ruby][1] >= count then return end
    return { text = table.concat(parts), speaker = speaker, ruby = ruby }
end

local seen
reader.on_state_loaded(function() seen = nil end)
reader.on_frame(function()
    -- Proposed adapter only. No absolute address or fallback scan.
    local block = reader.module("KAG_PAGE_V1")
    if not block or block.size < 8 then return end
    local serial = mem.u32(block.base)
    if not serial or serial == seen then return end
    local size = mem.u32(block.base + 4)
    if not size or size == 0 or size > math.min(16384, block.size - 8) then return end
    local source = mem.read(block.base + 8, size)
    if not source or #source ~= size or mem.u32(block.base) ~= serial then return end
    local line = page(source)
    seen = serial
    if line and line.text:find("%S") then reader.emit(line) end
end)
