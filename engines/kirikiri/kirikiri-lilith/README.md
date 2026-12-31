# Lilith KAG pages (untested in game)

The ten profiles use IDs from [Furoshiki's KiriKiri identifier](https://github.com/sommepo/furoshiki/blob/845059ca14dbdba8db7a0b953a53ee169f0ba01d/shared/identify/kirikiri.h).
Each ID was computed from an installed program and its starting archive.
These IDs do not establish whether the core can run those releases.

## What the parser expects

Feed one complete visible message or one set of choices at a time, including
the speaker and original KAG tags. Include only the branch that actually ran.
The parser does not evaluate TJS, expand macros or decide which page is visible.

- For the eight KiriKiri 2 builds, keep the name macro (`NAME_W` or `NAME_M`)
  through `T_NEXT`, or one `SELECT_CENTER` tag with numbered answers.
- For the two KiriKiri Z builds (Kurenai and Ochiru Hitozuma), keep the
  standalone `【name】` line with the message, or the `seladd` tags through `select`.
- Both paths join physical wraps and associate each `ruby` reading with the next
  code point. Only the observed double-quoted tag forms are handled.

## Core integration needed

The last callback proposes a module called `KAG_PAGE_V1` for offline testing.
**No public core supplies it.** Replace this adapter when the core's actual
text interface is available. With no such module the script emits nothing.
The [krkr2 parser](https://github.com/2468785842/krkr2/blob/e144de1d44bbf23e2ae5396fad0b8dc59bb02288/cpp/core/script/kag/KAGParserEx.cpp)
can expand a macro before returning its tags. A feed of expanded tags or
drawn glyphs would need different handling.

In the test adapter, two little-endian unsigned 32-bit values at the module
base give the page serial and byte count. The UTF-8 page follows immediately
(up to 16 KiB). Use a new serial for each completed page, keep it when
restoring the same page after a menu, and use zero length while hidden.
There are no cell positions, visibility events or cursor data in this draft.
In-game capture, lookup alignment, menu handling and save loads remain unverified.

## Offline smoke test

Run this synthetic example with Lua 5.4 from the repository root.

```lua
local frame, loaded, serial, source, result = nil, nil, 1, "", {}
reader = {
    module = function(name)
        if name == "KAG_PAGE_V1" then return { base = 100, size = 16392 } end
    end,
    on_frame = function(f) frame = f end,
    on_state_loaded = function(f) loaded = f end,
    emit = function(line) result[#result + 1] = line end
}
mem = {
    u32 = function(a) return ({ [100] = serial, [104] = #source })[a] end,
    read = function(a, n) assert(a == 108 and n == #source) return source end
}
local function send(s)
    serial, source = serial + 1, s
    frame()
    frame()
end
local engine = "engines/kirikiri/kirikiri-lilith/engine-kirikiri-lilith.lua"
reader.game_id = "LPK30008_19B32096"
dofile(engine)
send('[NAME_W n="A"]\n青い[ruby text="そら"]空[T_NEXT]')
assert(#result == 1 and result[1].speaker == "A" and result[1].text == "青い空")
assert(result[1].ruby[1][1] == 2 and result[1].ruby[1][3] == "そら")
send('[SELECT_CENTER sel_1="東" sel_2="西"]')
assert(result[2].channel == "choice" and result[2].text == "東\n西")
reader.game_id = "KR_D2867EAB"
dofile(engine)
send("【B】\r\n海へ。")
assert(result[3].speaker == "B" and result[3].text == "海へ。")
send('[seladd text="南"]\n[seladd text="北"]\n[select]')
assert(result[4].channel == "choice" and result[4].text == "南\n北")
send("")
send("\255")
send(string.rep("a", 16385))
assert(#result == 4)
```
