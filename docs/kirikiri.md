# KiriKiri script bring-up

**Untested in game.** Each [game file](../games/kirikiri/) loads independently.
There is no dependency on an engine Lua file. Each script checks its game ID,
reads a page, parses the title's tags, and emits a message or choice.

## Where to connect the real core

1. Confirm the ID with `tools/agent.py start`. These filenames come from
   [Start and IdOf](https://github.com/sommepo/furoshiki/blob/845059ca14dbdba8db7a0b953a53ee169f0ba01d/shared/identify/kirikiri.h)
   on the installed executable and starting archive. Check `reader.build_id`
   separately when the core provides it. An archive fingerprint cannot identify
   a changed patch archive.
2. Start with `read_page(previous)` in one game. It is the same isolated
   function in all ten files so that the verified input code can be reused.
   The current test harness supplies a module called `KAG_PAGE_V1`. **No public
   core supplies it**, so these scripts currently emit nothing in Furoshiki.
   The test contains two little-endian 32-bit values, serial and byte count,
   followed by a complete UTF-8 page. Zero length means hidden.
3. Check the new core's actual memory regions, version, bounds and encoding.
   Like [Rance 01](../games/system4/rance-01/RANCE01.lua), track each presentation
   by serial. If there is an event ring, drain all new slots in order and
   reset partial text on overflow or load. The current callback assumes
   one complete page per poll. For UTF-16LE use the reader's conversion
   function before counting characters.
4. Check what the core exposes. The [KAG parser](https://github.com/2468785842/krkr2/blob/e144de1d44bbf23e2ae5396fad0b8dc59bb02288/cpp/core/script/kag/KAGParserEx.cpp)
   may expand a macro before its caller receives a tag. If the core reports
   original tags, send only the executed branch through the current wait to
   `parse_page`. For Z, pass one paragraph or a complete selection. If it
   provides rendered runs, use those directly and assemble visible lines
   before emitting. Never parse the whole scenario as the current page.
5. Follow the [NScripter reader](../engines/nscripter/nscripter/engine-nscripter.lua)
   for separate message and choice windows. Align one cell per emitted code
   point after dropping the speaker, indent and ruby readings. Use false for
   a line break. Clear layouts under menus and restore them without counting
   the text twice. Confirm actual cursor indices before calling `reader.cursor`.

## Checks

From the repository root run the synthetic tests with Lua 5.4.

```sh
lua5.4 tools/test-kirikiri.lua games/kirikiri/*/*.lua
python tools/check.py --lua luac5.4
```

The first command also accepts one path. It mocks the reader and the proposed
page input. After integration, follow [the live checks](checking.md) for each
game. Verify a new game, a loaded save, speakers followed by narration, wrapped
text, choice navigation, hidden windows and backlog. Record real `watch`,
`lookups`, `lookups --none` and replay results before requesting a merge.
