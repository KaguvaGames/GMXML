# GMXML

XML for GameMaker: read, search, change and write it. Tiled maps, SVG drawings, RSS feeds, settings of other programs, or your own files.
Every function starts with `xml_`. Built on [pugixml](https://pugixml.org) 1.16 (MIT).

```gml
var _document = xml_load_file("Village.tmx");
if (_document == 0) { show_debug_message(xml_last_error()); exit; } // Village.tmx, line 4, column 2: </itme> can't close <item> from line 2

var _map = xml_root(_document);
width = xml_attribute_get_number(_map, "width");

xml_foreach(_map, function(_layer) { show_debug_message(xml_attribute_get(_layer, "name")); }, "layer");

var _enemies = xml_select(_map, "//object[@type = $type]", { type: "enemy" }); // XPath, gives an array
xml_attribute_set(_enemies[0], "x", 64);
xml_add(_map, "note", "changed by the game");

xml_save_file(_document, "Village.tmx"); // into the save area
xml_destroy(_document);
```

## When to use it

**A good choice for:**

- Reading files made by other programs, such as settings, RSS feeds and level files, and saving them again.
- Finding things in a large file with one search, instead of walking through it in GML.
- XML from strangers: it opens no other files or addresses and has limits for depth and memory.

**Better with something else:**

- Your own saves and settings: JSON with json_parse and json_stringify is built in and gives you structs directly.
- Tiled maps or SVG pictures that you want to show: GMTiled and GMVector read and draw them for you.
- Reading a large file value by value on Android: each call is slow there, so turn it into a struct in one call.

## Status

Version 1.0.0, tested 2026-12-12 with runtime 2024.14.4.268, on real phones 2026-12-22. Every autotest ends with the same `HASH`, `013da586...`: all platforms read exactly the same.

| Platform | Built | Autotest |
|---|---|---|
| Windows x64 | yes | 499 passed, 0 failed |
| macOS (arm64 + x86_64) | yes | 499 passed, 0 failed, on an M1 (arm64) |
| Linux x64 (glibc 2.34 and newer) | yes | 499 passed, 0 failed, on Ubuntu 24.04 |
| HTML5 | yes | 499 passed, 0 failed, in headless Edge. No other browser tried |
| Android (arm64-v8a, armeabi-v7a, x86_64) | yes | 499 passed, 0 failed, on the arm64 Android 15 emulator. armeabi-v7a and x86_64 are built, not run |
| Android, real phone | yes | 499 passed, 0 failed, on a Pixel 9 (Android 17, arm64) |
| iOS, real phone | yes | 499 passed, 0 failed, on an iPhone 13 |

The C++ alone: 1,736 checks with the address and undefined-behaviour sanitizers on Linux, 0 failed; 12,000 damaged texts and 6,000 damaged queries among them.

Never tried: YYC builds, Opera GX, browsers other than Edge, and the iOS simulator.

## The main ideas

- **Documents, nodes, attributes and queries are numbers.** 0 means "there is none". Functions that are asked for something from 0 give 0, "" or
  the default, so chains such as `xml_get_text(xml_child(xml_child(_root, "player"), "name"), "nobody")` are safe.
- **Destroy documents** with `xml_destroy`. That also ends all their nodes. `xml_shutdown` destroys everything.
- **Wrong handles are never a crash.** A node that was removed, or whose document was destroyed, gives the error `XmlError.InvalidHandle`.
  Its number isn't used again. The first 20 such mistakes are also written to the debug log.
- **Errors:** functions return 0, false, "" or an empty array. `xml_last_error_code()` gives an `XmlError`, `xml_last_error()` a sentence,
  `xml_error_line()` and `xml_error_column()` the place in the text (or, for XPath, the character in the query). The next call that works clears them.
- **Nothing happens by halves.** A call that fails leaves the document as it was.

## Functions

| | |
|---|---|
| Documents | `xml_create` `xml_load_string` `xml_load_buffer` `xml_load_file` `xml_save_string` `xml_save_buffer` `xml_save_file` `xml_clone` `xml_destroy` `xml_exists` |
| Walk through elements | `xml_root` `xml_document` `xml_parent` `xml_child` `xml_child_count` `xml_first_child` `xml_last_child` `xml_next` `xml_previous` `xml_children` `xml_descendants` `xml_foreach` |
| Walk through all nodes | `xml_first_node` `xml_last_node` `xml_next_node` `xml_previous_node` `xml_nodes` |
| Read | `xml_get_name` `xml_get_text` `xml_get_number` `xml_get_bool` `xml_get_all_text` `xml_get_value` `xml_get_type` `xml_get_path` `xml_get_line` `xml_get_depth` |
| Attributes | `xml_attribute_get` `xml_attribute_get_number` `xml_attribute_get_bool` `xml_attribute_set` `xml_attribute_exists` `xml_attribute_count` `xml_attribute_first` `xml_attribute_find` `xml_attributes` `xml_attribute_names` `xml_attribute_remove` `xml_attribute_clear` |
| Change | `xml_set_text` `xml_set_value` `xml_set_name` `xml_add` `xml_add_text` `xml_add_cdata` `xml_add_comment` `xml_add_node` `xml_add_xml` `xml_copy` `xml_move` `xml_remove` `xml_clear` |
| XPath | `xml_select` `xml_select_first` `xml_evaluate` `xml_query_create` `xml_query_set` |
| Structs | `xml_to_struct` `xml_to_json` `xml_from_struct` `xml_add_struct` `xml_as_array` |
| General | `xml_last_error` `xml_last_error_code` `xml_error_line` `xml_error_column` `xml_set_limits` `xml_get_info` `xml_shutdown` `xml_is_ready` `xml_get_version` `xml_number_to_string` |

Arguments are described above each function in `GMXML_Tools` and `GMXML_API`, and the editor shows them.

Names are compared letter by letter: `Name` isn't `name`. A name with a prefix, `dc:creator`, is simply a name; `xmlns` is an ordinary attribute.

## Loops

```gml
for (var _e = xml_first_child(_list, "item"); _e != 0; _e = xml_next(_e, "item")) { ... }  // fastest, and needs no memory

xml_foreach(_list, function(_item, _index) { if (...) return false; }, "item");            // may remove or move items; false stops
```

Large files: each call costs time, most of all on Android. Reading one attribute of 20,000 elements, call by call, took 14 ms on an M1 Mac, 34 ms on a
Windows PC, 230 ms in a browser and 1.9 s on the Android emulator. `xml_to_struct` on the same file took 40 ms there, and an XPath query 4 ms.

## Loading

`XmlLoad` values can be added together:

- `KeepWhitespace`: spaces and line breaks between elements become texts. Normally only texts with something in them are kept, or a text of spaces that is
  all an element has (`<sep> </sep>`).
- `TrimText`: texts lose the spaces at both ends.
- `DropComments`: comments and instructions are left out, and the texts around them joined.
- `Fragment`: several root elements, and text beside them, are allowed.

**Encoding.** Strings in GameMaker are UTF-8, so a declaration such as `encoding="ISO-8859-1"` inside a string is ignored. For files and buffers the first bytes
decide, then the declaration, else it is UTF-8. UTF-8, UTF-16, UTF-32, ISO-8859-1 and Windows-1252 are known; a wrong byte is an error with its place.

## Saving

`XmlFormat` values can be added together: `Raw` (no line breaks), `NoDeclaration`, `NoEmptyTags` (`<a></a>` instead of `<a/>`), `AttributesOnLines`,
`SingleQuotes`, `DropControlCharacters` (characters that XML doesn't allow), `ByteOrderMark`.

- A document gets a declaration that names the encoding it is really written in. A single node gets none.
- In ISO-8859-1 and Windows-1252, other characters in texts and attributes are written as `&#8364;`. In names and comments that isn't possible: an error.
- `xml_save_file` reads the file back and compares it before it says `true`.
- Numbers are written with all their digits (GameMaker's `string(0.125)` gives 0.13), and `true` as `true`.

## Structs

`xml_to_struct` turns an element into structs, arrays and strings:

```xml
<hero level="3">
  <name>Olga</name>
  <item>axe</item>
  <item worn="yes">hat</item>
  <pos x="1.5" y="2"/>
</hero>
```
```gml
{ _level: "3", name: "Olga", item: ["axe", { _worn: "yes", __text: "hat" }], pos: { _x: "1.5", _y: "2" } }
```

| XML | GameMaker |
|---|---|
| an element without attributes and elements | a string, "" if it is empty |
| any other element | a struct |
| an attribute | a field with `_` in front (option `prefix`) |
| the text of an element that also has attributes or elements | the field `__text` (option `text_key`), without spaces at the ends. Missing if there is none |
| several elements with the same name | an array in their place |
| comments, instructions, the doctype | left out |

Options, as a struct: `numbers: true` turns texts such as `12` and `-0.5` into numbers (not `007`); `arrays: ["item"]` makes these names arrays even when there
is only one, `arrays: "*"` all of them. Without it, `xml_as_array(_hero.item)` gives an array in any case.

In browsers, GameMaker finds fields that have the name of one of its functions or built-in variables (`string`, `power`, `visible`) only by name:
`_s[$ "visible"]`, not `_s.visible`. Attributes have their `_` and are safe.

What gets lost: the order between elements of different names, and where a text was between elements. For such files use the nodes.

`xml_from_struct(struct, "hero")` is the other way round. Fields are written in alphabetical order, so the result is the same on every platform. An array inside an
array becomes `<item>` elements, `undefined` an empty element, an empty array nothing.

From XML, 127 structs and arrays may be inside each other, as many as `json_parse` can read; to XML, 250 structs. `XmlError.TooDeep` tells when it is more.

## XPath

All of XPath 1.0: `//enemy[@hp > 10]`, `count(//tile)`, `string(/map/@name)`, `item[last()]`, `ancestor::group`.

- `xml_select` gives nodes, `xml_evaluate` whatever the query is about: a number, a string, a bool, or nodes.
- Use variables for values of players, never `+`: `xml_select(_d, "//user[@name = $name]", { name: _typed })`. Values may be strings, numbers, bools, and arrays of nodes.
- `xml_query_create` reads a query once, for one that runs every frame.
- `substring`, `string-length` and `translate` count bytes, not letters, so they are only right for English letters; half a letter is left out of the result.
  `contains`, `starts-with`, `concat`, `=` and the rest work with every language. For the others use GameMaker's `string_` functions.
- `//@*` also finds the attributes of the declaration; `//*/@*` doesn't.
- `//ns:item` finds elements whose name is written exactly so. Namespace addresses are not looked at.

## Files from strangers

- **The doctype is kept but never followed.** No entity is expanded except `&lt; &gt; &amp; &quot; &apos;` and `&#...;`. Others stay in the text as they are
  (`&nbsp;`). So there is no "billion laughs" bomb, and no file or address named in a document is ever opened. A DTD is not used to check a document.
- **Depth:** more than 1,000 elements inside each other is an error. **Memory:** all documents together may have 1 GB, in browsers 512 MB. Change both with `xml_set_limits`.
- Reading, copying, saving and destroying don't call themselves for each level, so a deep file can't overflow the stack.
- A query can be made so that it takes very long on a large document. Don't run queries that strangers wrote.
- pugixml is lenient about a few rules of XML: an element with the same attribute twice (the first one counts), a lone `&` or `>` in a text, and characters in names
  are not refused.

## Platforms

- **Files:** plain names work for included files and the save area on every platform, because GameMaker itself opens them.
- **HTML5** runs the same C++ as WebAssembly, in GMXML.js (130 KB, 85 KB gzipped). See [docs/HTML5.md](docs/HTML5.md) for the comparison with the browser's own parser.
  `xml_is_ready()` is false for a moment in browsers that refuse to compile it right away: wait for it before the first call.
- Copy the scripts `GMXML_API`, `GMXML_Tools`, `ExtensionCore_api`, `ExtensionCore_exports` and the extensions `GMXML` and `ExtensionCore`.

## Building and testing

`tools/` has a script for each platform; `tests/run.sh` builds the C++ with the address and undefined-behaviour sanitizers and feeds it wrong, deep, huge and
randomly damaged texts. The demo runs the autotest with `GMXML_AUTOTEST=1`, `-autotest`, or `?autotest=1` in a browser. `HASH` in its log covers
everything the tests read, and is the same on all platforms.

After an extgen run: `tools/mac/extgen.sh`, `tools/mac/pull_generated.sh`, and `python tools/web/make_web.py --yy`.

## Support

GMXML is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

GMXML: free to use, also in games you sell. Your game's credits must say "Uses GMXML by Kaguva Games". See [LICENSE](LICENSE).
Contains pugixml, Copyright (c) 2006-2026 Arseny Kapoulkine, MIT. Both texts are in LICENSE; give them with your game.
