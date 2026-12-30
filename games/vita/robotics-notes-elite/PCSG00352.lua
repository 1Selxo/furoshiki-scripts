-- reader: no hooks
-- reader: title ROBOTICS;NOTES ELITE
-- reader: version PCSG00352 1.02 5409CF98
-- reader: reads Story text and speaker fields. No phone, TIPS or menus.
-- MAGES character order from [DC]'s ROBOTICS;NOTES ELITE table
-- (0xDC00/scripts), checked against this release's script and live text. That table is
-- based on the Committee of Zero's sc3tools. Both are under the MIT License
-- (https://opensource.org/license/mit): Copyright (c) 2021 0xDC00, and
-- Copyright (c) Committee of Zero.
-- See also the MAGES control codes in the STEINS;GATE 0 Vita profile.
if reader.build_id~="5409CF98" then error("Expected PCSG00352 5409CF98") end

local font={}
local index=0
local data=assert(reader.data("charset"),"PCSG00352.charset is required")
for c in data:gmatch("([^\n]*)\n") do
    font[index]=c~="" and c or "〓"
    index=index+1
end
font[63]=" "

-- The display list holds parallel buffers. Each u16 value, even a command,
-- has a corresponding slot in both the size and position buffers.
local base=reader.base
local message=base+0x330554
local last,visible
local function hide()
    if visible then reader.layout("story",nil) end
    visible=false
end
reader.on_state_loaded(function() last,visible=nil,nil end)
reader.on_frame(function()
    if mem.u32(base+0x32dd30)~=8 or mem.u32(base+0x6a2b64)~=1 then return hide() end
    local n=mem.u32(message)
    if not n or n<1 or n>1024 then return hide() end
    local function buffer(offset,stride)
        local p=mem.u32(message+offset)
        if p and p~=0 then return mem.read(p,n*stride) end
    end
    local raw=buffer(0x18,2)
    if not raw then return hide() end
    if visible and last==raw then return end
    local sizes,xy=buffer(0x20,16),buffer(0x24,8)
    if not sizes or not xy then return hide() end
    local speaker,line,cells="","",{}
    local name,ruby=false,false
    for i=0,n-1 do
        local v=string.unpack("<I2",raw,i*2+1)
        if v==0x8001 then name=true
        elseif v==0x8002 then name=false
        elseif v==0x8003 or v==0x8008 then break
        elseif v==0x800a then ruby=true
        elseif v==0x800b then ruby=false
        elseif v<0x8000 and not ruby then
            local c=font[v] or "〓"
            if name then
                speaker=speaker..c
            else
                local x,y=string.unpack("<i4i4",xy,i*8+1)
                local w,h=string.unpack("<i4i4",sizes,i*16+1)
                cells[#cells+1]=w>0 and h>0 and {x,y,w,h} or false
                line=line..c
            end
        end
    end
    if line=="" then return hide() end
    if last~=raw then
        reader.emit{window="story",speaker=speaker,text=line}
        last=raw
    end
    reader.layout("story",{space={1280,720},glyphs=cells})
    visible=true
end)
