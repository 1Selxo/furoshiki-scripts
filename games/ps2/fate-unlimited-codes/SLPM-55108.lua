-- reader: no hooks
-- reader: title フェイト/アンリミテッドコード (Fate/Unlimited Codes)
-- reader: version SLPM-55108 3AF675BA
-- reader: reads Arcade story dialogue. Portraits have no speaker labels.
if reader.build_id~="3AF675BA" then error("Expected SLPM-55108 3AF675BA") end

-- Index zero is the first glyph on the first 21 x 21 sheet.
local data=assert(reader.data("charset"),"SLPM-55108.charset is required")
local chars={}
local i=0
for c in data:gmatch("([^\n]*)\n") do
    chars[i]=c
    i=i+1
end
local last,shown
local function hide()
    if shown then reader.layout("story",nil) end
    shown=false
end
reader.on_state_loaded(function() last,shown=nil,nil end)
reader.on_frame(function()
    -- The same storage holds unrelated objects outside story events.
    local panel=0x1780c80
    if mem.f32(panel)~=178 or mem.f32(panel+4)~=298 or mem.u32(panel+48)~=6 then
        return hide()
    end
    local p,n=mem.u32(panel+32),mem.u32(panel+44)
    if not p or p<0x100000 or p>=0x1fffe00 or not n or n<1 or n>96 then return hide() end
    local raw=mem.read(p,(n+1)*4)
    if not raw or string.unpack("<I4",raw,n*4+1)~=0xffff then return hide() end
    -- A message can repeat the words of the one before it.
    local key=p..raw
    if shown and last==key then return end
    local line,cells,x,y="",{},178,298
    for j=0,n-1 do
        local code=string.unpack("<I4",raw,4*j+1)
        if code==0xfffe then
            x,y=178,y+30
        else
            if x>=620 or y>=420 then return hide() end
            local c=chars[code]
            line=line..(c and c~="" and c or "〓")
            cells[#cells+1]={x,y,24,24}
            x=x+24
        end
    end
    if line=="" then return hide() end
    if last~=key then
        reader.emit{window="story",text=line}
        last=key
    end
    reader.layout("story",{space={640,448},glyphs=cells})
    shown=true
end)
