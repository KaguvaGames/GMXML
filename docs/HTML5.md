# HTML5: the same C++ instead of the browser's parser

GMXML.js holds pugixml and GMXML's C++ as WebAssembly: 130 KB, 85 KB gzipped. Browsers have a parser of their own, `DOMParser`, that would cost nothing to
download. Measured in headless Edge on a laptop, 2026-12-12, with `tools/web/compare.sh`:

| 20,000 elements, 916 KB | GMXML | DOMParser |
|---|---|---|
| load | 25 ms | 150 ms |
| XPath `//item[@id mod 2 = 0]` | 15 ms | 45 ms |
| save | 9 ms | 51 ms |
| walk through all, reading one attribute each, one call at a time | 280 ms | 14 ms |

The laptop was busy with other work, so take the figures as sizes, not as exact times. Files of 4 KB take about 1 ms or less with both, for everything.

GMXML is faster at loading, searching and saving. The browser is faster at single steps from element to element, because it needs no call into WebAssembly. In a
game much of that advantage goes to GML itself; for large files, `xml_select`, `xml_to_struct` and `xml_children` do many steps in one call.

What decided it is that **the results must be the same on every platform**, and DOMParser's are not:

| | GMXML, everywhere | DOMParser |
|---|---|---|
| `<!DOCTYPE a [<!ENTITY x "y">]><a>&x;</a>` | `&x;` stays | expands it: `y` |
| `<a>&nbsp;</a>` | `&nbsp;` stays | error |
| `<a x="1" x="2"/>` | loads, the first one counts | error |
| `<p:a/>` without `xmlns:p` | loads | error |
| errors | code, sentence, line and column | a web page with a text that differs between browsers |
| encodings of files, formats of saving, limits of depth and memory | the same | not available |

## Files in browsers

`buffer_load` of GameMaker's web version spoils files that begin with a byte order mark (UTF-16 files, and UTF-8 files of some editors): letters above 255 are lost.
`xml_load_file` notices that and reads the file again in the right way. `xml_load_buffer` can't, when the buffer comes from `buffer_load`.

`xml_save_file` writes into the browser's storage, as `buffer_save` does: a few megabytes at most. It reads the file back, so `true` means it is there.
