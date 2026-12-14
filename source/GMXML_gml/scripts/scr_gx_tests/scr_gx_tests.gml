// The autotest: calls every function of GMXML. Everything it reads also goes into one checksum (HASH), which must be the same on
// every platform.

function gt_start()
{
    random_set_seed(1);
    global.gt = { passed: 0, failed: 0, lines: [], part: "", index: -1, done: false, hash: "", times: [], parts: [] };
    array_push(global.gt.parts, ["general", gt_general], ["load strings", gt_load], ["errors", gt_errors], ["files", gt_files], ["buffers", gt_buffers], ["encodings", gt_encodings], ["formats", gt_formats]);
    array_push(global.gt.parts, ["walking", gt_walking], ["texts", gt_texts], ["attributes", gt_attributes], ["adding", gt_adding], ["moving", gt_moving], ["handles", gt_handles], ["xpath", gt_xpath], ["queries", gt_queries]);
    array_push(global.gt.parts, ["structs", gt_structs], ["from structs", gt_from_structs], ["tiled map", gt_tiled], ["svg", gt_svg], ["rss", gt_rss], ["safety", gt_safety], ["limits", gt_limits], ["speed", gt_speed], ["shutdown", gt_shutdown]);
}

/// Call every frame until global.gt.done: one part each time
function gt_step()
{
    var _t = global.gt;
    if (_t.done) return;
    _t.index++;
    if (_t.index >= array_length(_t.parts))
    {
        _t.part = "";
        _t.done = true;
        gt_log($"HASH {_t.hash}");
        return;
    }
    _t.part = _t.parts[_t.index][0];
    var _f = _t.parts[_t.index][1], _before = _t.passed + _t.failed, _bad = _t.failed, _time = get_timer();
    try { _f(); } catch (_e) { gt_ok(false, $"stopped: {_e.longMessage}"); }
    gt_log($"{_t.part}: {_t.passed + _t.failed - _before} checks, {_t.failed - _bad} failed, {(get_timer() - _time) div 1000} ms, {string_copy(_t.hash, 1, 8)}");
}

function gt_log(_line) { array_push(global.gt.lines, _line); show_debug_message("GX: " + _line); }

function gt_ok(_good, _what)
{
    if (_good) { global.gt.passed++; return true; }
    global.gt.failed++;
    gt_log($"  FAILED {global.gt.part}: {_what}   [{xml_last_error_code()} {xml_last_error()}]");
    return false;
}

/// value must be exactly this
function gt_is(_value, _expected, _what)
{
    var _text = is_string(_value) ? _value : (is_numeric(_value) ? xml_number_to_string(_value) : string(_value));
    global.gt.hash = md5_string_utf8(global.gt.hash + _text);
    return gt_ok(_value == _expected, $"{_what}: got |{string_copy(_text, 1, 300)}|, expected |{string_copy(string(_expected), 1, 300)}|");
}

/// The call before this must have failed with this XmlError
function gt_code(_expected, _what) { return gt_ok(xml_last_error_code() == _expected && (_expected == XmlError.Ok) == (xml_last_error() == ""), $"{_what}: expected the code {_expected}"); }

/// The XML without line breaks or a declaration
function gt_raw(_node) { return xml_save_string(_node, XmlFormat.Raw + XmlFormat.NoDeclaration); }

function gt_names(_nodes) { var _s = ""; for (var _i = 0; _i < array_length(_nodes); _i++) _s += (_i > 0 ? "," : "") + xml_get_name(_nodes[_i]); return _s; }

// ---------------------------------------------------------------------------------------------------------------------

function gt_general()
{
    gt_is(xml_get_version(), "GMXML 1.0.0 (pugixml 1.16)", "version");
    gt_ok(xml_is_ready(), "ready");
    var _info = xml_get_info();
    gt_ok(_info.documents == 0 && _info.handles == 0 && _info.queries == 0 && _info.bytes == 0, "nothing at the start");
    var _d = xml_create("a");
    _info = xml_get_info();
    gt_ok(_info.documents == 1 && _info.bytes > 0 && _info.peak_bytes >= _info.bytes, "one document");
    gt_ok(xml_exists(_d) && xml_destroy(_d) && !xml_exists(_d), "destroy");
    gt_is(xml_get_info().bytes, 0, "bytes after destroy");
    gt_is(xml_create("a b"), 0, "a bad root name");
    gt_code(XmlError.InvalidArgument, "a bad root name");
    gt_is(xml_get_info().documents, 0, "which leaves nothing behind");
    var _numbers = [0, 1, -1, 0.5, 0.1, 1 / 3, 123456789012, power(10, 21), 1.5 / 10000000, -2.25, 100000, 0.30000000000000004], _expected = ["0", "1", "-1", "0.5", "0.1", "0.3333333333333333", "123456789012", "1e+21", "1.5e-07", "-2.25", "100000", "0.30000000000000004"];
    for (var _i = 0; _i < array_length(_numbers); _i++) gt_is(xml_number_to_string(_numbers[_i]), _expected[_i], "number to string");
}

function gt_load()
{
    var _d = xml_load_string("<?xml version='1.0'?><a x='1'>t<!--c--><b/><?p q?></a>");
    gt_code(XmlError.Ok, "load");
    gt_is(gt_raw(_d), "<a x=\"1\">t<!--c--><b/><?p q?></a>", "comes out again");
    xml_destroy(_d);
    var _text = "<a> <b> x  </b> <c> </c>\n\t<d/>\n</a>";
    _d = xml_load_string(_text);
    gt_is(gt_raw(_d), "<a><b> x  </b><c> </c><d/></a>", "spaces between elements go");
    xml_destroy(_d);
    _d = xml_load_string(_text, XmlLoad.KeepWhitespace);
    gt_is(gt_raw(_d), _text, "KeepWhitespace");
    xml_destroy(_d);
    _d = xml_load_string(_text, XmlLoad.TrimText);
    gt_is(gt_raw(_d), "<a><b>x</b><c/><d/></a>", "TrimText");
    xml_destroy(_d);
    _d = xml_load_string("<!--1--><a>one<!--2--> text<?x y?></a>", XmlLoad.DropComments);
    gt_is(gt_raw(_d), "<a>one text</a>", "DropComments");
    gt_is(array_length(xml_nodes(xml_root(_d))), 1, "and the text is in one piece");
    xml_destroy(_d);
    _d = xml_load_string("one <b>two</b><c/> three", XmlLoad.Fragment);
    gt_is(gt_raw(_d), "one <b>two</b><c/> three", "Fragment");
    gt_is(xml_child_count(_d), 2, "with two elements at the top");
    xml_destroy(_d);
    _d = xml_load_string("", XmlLoad.Fragment);
    gt_ok(_d != 0 && xml_first_node(_d) == 0, "an empty fragment");
    xml_destroy(_d);
    _d = xml_load_string("<a>&lt;&amp;&#233;&#x1F410;&unknown; é 🐐</a>");
    gt_is(xml_get_text(xml_root(_d)), "<&é🐐&unknown; é 🐐", "references and letters");
    var _c = xml_clone(_d);
    xml_set_text(xml_root(_d), "changed");
    gt_is(xml_get_text(xml_root(_c)), "<&é🐐&unknown; é 🐐", "a clone is separate");
    gt_is(xml_clone(xml_root(_c)), 0, "only documents are cloned");
    gt_code(XmlError.WrongType, "only documents are cloned");
    xml_destroy(_c);
    xml_destroy(_d);
}

function gt_wrong(_text, _line, _column, _part)
{
    gt_is(xml_load_string(_text), 0, "refused " + _text);
    gt_ok(xml_last_error_code() == XmlError.ParseFailed && xml_error_line() == _line && xml_error_column() == _column, $"place {xml_error_line()}:{xml_error_column()} of {_text}");
    gt_ok(string_pos(_part, xml_last_error()) > 0, $"the message for {_text} should have |{_part}|");
    gt_is(xml_last_error(), xml_last_error(), "");
}

function gt_errors()
{
    gt_wrong("", 0, 0, "empty");
    gt_wrong("text", 1, 1, "root element should begin");
    gt_wrong("<a>\n\t<b>\n\t</c>\n</a>", 3, 2, "</c> can't close <b> from line 2");
    gt_wrong("<a>\r\n  <ñandú>\r\n", 2, 3, "<ñandú> is never closed");
    gt_wrong("<a/><b/>", 1, 5, "second root element");
    gt_wrong("<a é=1/>", 1, 6, "name=\"value\"");
    gt_wrong("<a b='1/>", 1, 6, "no closing");
    gt_wrong("<a>1 < 2</a>", 1, 6, "&lt;");
    gt_wrong("<a><!-- </a>", 1, 4, "comment");
    gt_wrong("<a>&#0;</a>", 1, 4, "character reference");
    gt_is(xml_load_string(5), 0, "a number is no text");
    gt_code(XmlError.InvalidArgument, "a number is no text");
    var _d = xml_create("a");
    gt_code(XmlError.Ok, "the next good call takes the error away");
    xml_destroy(_d);
}

function gt_files()
{
    var _d = xml_load_file("gmxml/Village.tmx");
    gt_ok(_d != 0, "an included file, with a capital letter");
    xml_destroy(_d);
    gt_is(xml_load_file("gmxml/not_there.xml"), 0, "no such file");
    gt_code(XmlError.FileNotFound, "no such file");
    gt_is(xml_load_file("gmxml/broken.xml"), 0, "a broken file");
    gt_is(xml_last_error(), "gmxml/broken.xml, line 4, column 2: </itme> can't close <item> from line 2", "a broken file");
    gt_ok(xml_error_line() == 4 && xml_error_column() == 2, "its place");

    var _name = "gmxml_autotest_Save.xml";
    if (file_exists(_name)) file_delete(_name);
    _d = xml_create("save");
    xml_add(xml_root(_d), "név", "Ő & ű");
    gt_ok(xml_save_file(_d, _name), "save to the save area");
    gt_ok(file_exists(_name), "the file is there");
    var _e = xml_load_file(_name);
    gt_is(xml_save_string(_e), "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<save>\n\t<név>Ő &amp; ű</név>\n</save>\n", "and has everything");
    gt_is(xml_get_line(xml_child(xml_root(_e))), 3, "line of a node");
    xml_destroy(_e);
    xml_set_text(xml_child(xml_root(_d)), "second");
    gt_ok(xml_save_file(_d, _name, XmlFormat.Raw, XmlEncoding.UTF16LE), "save again, as UTF-16");
    _e = xml_load_file(_name);
    gt_is(gt_raw(_e), "<save><név>second</név></save>", "the newer one");
    xml_destroy(_e);
    file_delete(_name);
    gt_is(xml_save_file(_d, ""), false, "no name");
    gt_code(XmlError.FileFailed, "no name");
    xml_destroy(_d);
    gt_is(xml_save_file(_d, _name), false, "a document that is gone");
    gt_code(XmlError.InvalidHandle, "a document that is gone");
    gt_ok(!file_exists(_name), "makes no file");
}

function gt_buffers()
{
    var _b = buffer_create(16, buffer_grow, 1);
    buffer_write(_b, buffer_text, "junk<a>ü</a>junk");
    var _d = xml_load_buffer(_b, 4, 9);
    gt_is(gt_raw(_d), "<a>ü</a>", "a part of a buffer");
    xml_destroy(_d);
    gt_is(xml_load_buffer(_b, 4, 500), 0, "more than the buffer has");
    gt_code(XmlError.InvalidArgument, "more than the buffer has");
    gt_is(xml_load_buffer(_b, -1), 0, "before the buffer");
    buffer_delete(_b);
    gt_is(xml_load_buffer(_b), 0, "a buffer that is gone");
    gt_code(XmlError.InvalidArgument, "a buffer that is gone");
    _b = buffer_create(256, buffer_fixed, 1);
    buffer_write(_b, buffer_string, "<a>zero at the end</a>");
    _d = xml_load_buffer(_b);
    gt_is(gt_raw(_d), "<a>zero at the end</a>", "buffer_string");
    buffer_delete(_b);
    _b = xml_save_buffer(_d, XmlFormat.Raw);
    var _text = "<?xml version=\"1.0\" encoding=\"UTF-8\"?><a>zero at the end</a>";
    gt_is(buffer_get_size(_b), string_byte_length(_text), "size of the new buffer");
    gt_is(buffer_read(_b, buffer_text), _text, "what is in it");
    buffer_delete(_b);
    xml_destroy(_d);
    gt_is(xml_save_buffer(_d), -1, "no buffer without a document");
    // a compressed one, as it may come over a network
    _d = xml_load_file("gmxml/Village.tmx");
    _b = xml_save_buffer(_d);
    var _small = buffer_compress(_b, 0, buffer_get_size(_b)), _large = buffer_decompress(_small), _e = xml_load_buffer(_large);
    gt_ok(_e != 0 && gt_raw(_e) == gt_raw(_d), "through buffer_compress");
    buffer_delete(_b);
    buffer_delete(_small);
    buffer_delete(_large);
    xml_destroy(_d);
    xml_destroy(_e);
}

function gt_encodings()
{
    var _d = xml_load_file("gmxml/old_program.xml");
    gt_is(xml_attribute_get(xml_root(_d), "name") + xml_get_text(xml_child(xml_root(_d))), "Íñigo¡Olé!", "a Latin1 file");
    gt_is(xml_save_string(_d, XmlFormat.Raw), "<?xml version=\"1.0\" encoding=\"UTF-8\"?><player name=\"Íñigo\" title=\"señor\"><motto>¡Olé!</motto></player>", "as a string");
    xml_destroy(_d);
    _d = xml_load_file("gmxml/from_excel.xml");
    var _root = xml_root(_d);
    gt_is(xml_attribute_get(_root, "currency") + xml_attribute_get(xml_child(_root, "price", 1), "item"), "€茶", "a UTF-16 file");
    var _n = xml_load_file("gmxml/from_notepad.xml");
    gt_is(xml_attribute_get(xml_root(_n), "name") + xml_get_text(xml_root(_n)), "Łódźé€", "a UTF-8 file with a byte order mark");
    xml_destroy(_n);
    for (var _e = XmlEncoding.UTF8; _e <= XmlEncoding.Windows1252; _e++)
    {
        for (var _mark = 0; _mark <= XmlFormat.ByteOrderMark; _mark += XmlFormat.ByteOrderMark)
        {
            var _b = xml_save_buffer(_root, _mark, _e), _back;
            if (!gt_ok(_b != -1, $"save with encoding {_e}")) continue;
            _back = xml_load_buffer(_b, 0, -1, XmlLoad.Default, _e);
            gt_is(gt_raw(_back), gt_raw(_root), $"encoding {_e}, mark {_mark}");
            gt_is(buffer_md5(_b, 0, buffer_get_size(_b)), buffer_md5(_b, 0, buffer_get_size(_b)), "bytes");
            xml_destroy(_back);
            buffer_delete(_b);
            _b = xml_save_buffer(_d, _mark, _e);
            _back = xml_load_buffer(_b); // has to find out itself
            gt_is(gt_raw(_back), gt_raw(_d), $"encoding {_e} without telling, mark {_mark}");
            xml_destroy(_back);
            buffer_delete(_b);
        }
    }
    gt_is(xml_save_buffer(_d, 0, 99), -1, "no such encoding");
    gt_code(XmlError.InvalidArgument, "no such encoding");
    xml_set_name(xml_child(_root), "茶");
    gt_is(xml_save_buffer(_d, 0, XmlEncoding.Latin1), -1, "a name that Latin1 can't write");
    gt_code(XmlError.BadEncoding, "a name that Latin1 can't write");
    xml_destroy(_d);
    var _b = buffer_create(16, buffer_fixed, 1);
    buffer_write(_b, buffer_text, "<a>");
    buffer_write(_b, buffer_u8, 0xE9);
    buffer_write(_b, buffer_text, "</a>");
    gt_is(xml_load_buffer(_b), 0, "not UTF-8");
    gt_code(XmlError.BadEncoding, "not UTF-8");
    gt_is(xml_last_error(), "line 1, column 4: not valid UTF-8. If the file is from an old program, try XmlEncoding.Windows1252", "not UTF-8");
    _d = xml_load_buffer(_b, 0, -1, 0, XmlEncoding.Windows1252);
    gt_is(xml_get_text(xml_root(_d)), "é", "but Windows-1252");
    xml_destroy(_d);
    buffer_delete(_b);
}

function gt_formats()
{
    var _d = xml_load_string("<a x='1' y='&quot;'><b/><c>t</c><d><e/></d></a>"), _head = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>";
    gt_is(xml_save_string(_d), _head + "\n<a x=\"1\" y=\"&quot;\">\n\t<b />\n\t<c>t</c>\n\t<d>\n\t\t<e />\n\t</d>\n</a>\n", "Default");
    gt_is(xml_save_string(_d, 0, "  "), _head + "\n<a x=\"1\" y=\"&quot;\">\n  <b />\n  <c>t</c>\n  <d>\n    <e />\n  </d>\n</a>\n", "two spaces");
    gt_is(xml_save_string(_d, XmlFormat.Raw), _head + "<a x=\"1\" y=\"&quot;\"><b/><c>t</c><d><e/></d></a>", "Raw");
    gt_is(xml_save_string(_d, XmlFormat.Raw + XmlFormat.NoDeclaration + XmlFormat.NoEmptyTags), "<a x=\"1\" y=\"&quot;\"><b></b><c>t</c><d><e></e></d></a>", "NoEmptyTags");
    gt_is(xml_save_string(_d, XmlFormat.Raw + XmlFormat.SingleQuotes), string_replace_all(_head, "\"", "'") + "<a x='1' y='\"'><b/><c>t</c><d><e/></d></a>", "SingleQuotes");
    gt_is(xml_save_string(_d, XmlFormat.AttributesOnLines + XmlFormat.NoDeclaration), "<a\n\tx=\"1\"\n\ty=\"&quot;\">\n\t<b />\n\t<c>t</c>\n\t<d>\n\t\t<e />\n\t</d>\n</a>\n", "AttributesOnLines");
    gt_is(xml_save_string(xml_child(xml_root(_d), "d")), "<d>\n\t<e />\n</d>", "one element");
    gt_is(xml_save_string(_d, 0, "xx"), "", "a wrong indent");
    gt_code(XmlError.InvalidArgument, "a wrong indent");
    xml_set_text(xml_child(xml_root(_d)), "a" + chr(1) + "b\tc\n<>&\"'");
    gt_is(xml_save_string(xml_child(xml_root(_d)), XmlFormat.DropControlCharacters), "<b>ab\tc\n&lt;&gt;&amp;\"'</b>", "DropControlCharacters");
    xml_destroy(_d);
    _d = xml_load_string("<?xml version='1.1' encoding='UTF-8' standalone='yes'?><a/>");
    gt_is(xml_save_string(_d, XmlFormat.Raw), "<?xml version=\"1.1\" encoding=\"UTF-8\" standalone=\"yes\"?><a/>", "the declaration is kept");
    gt_is(gt_raw(_d), "<a/>", "or not");
    xml_destroy(_d);
}

function gt_walking()
{
    var _d = xml_load_string("<!--top--><r a='1' b='2'>t<x/><y>1</y><x i='2'><z/><x/></x><!--c--><y>2</y></r>"), _r = xml_root(_d);
    gt_is(xml_get_name(_r), "r", "root");
    gt_ok(xml_document(_r) == _d && xml_parent(_r) == _d && xml_parent(_d) == 0, "up");
    gt_ok(xml_root(xml_child(_r)) == _r, "root from below");
    gt_is(xml_child_count(_r), 4, "children");
    gt_is(xml_child_count(_r, "x"), 2, "x");
    gt_is(xml_child_count(_r, "q"), 0, "q");
    gt_is(gt_names(xml_children(_r)), "x,y,x,y", "xml_children");
    gt_is(array_length(xml_children(_r, "y")), 2, "xml_children y");
    gt_is(gt_names(xml_descendants(_r)), "x,y,x,z,x,y", "xml_descendants");
    gt_is(array_length(xml_descendants(_d, "x")), 3, "xml_descendants x");
    var _types = "", _nodes = xml_nodes(_r);
    for (var _i = 0; _i < array_length(_nodes); _i++) _types += string(xml_get_type(_nodes[_i]));
    gt_is(_types, "322252", "xml_nodes and their types");
    gt_ok(xml_child(_r, "x", 1) == _nodes[3] && xml_child(_r, "", 3) == _nodes[5] && xml_child(_r, "x", 2) == 0 && xml_child(_r, "x", -1) == 0, "xml_child");
    gt_code(XmlError.Ok, "nothing there is no error");
    gt_ok(xml_first_child(_r) == _nodes[1] && xml_last_child(_r) == _nodes[5] && xml_first_child(_r, "y") == _nodes[2] && xml_last_child(_r, "x") == _nodes[3], "first and last");
    gt_ok(xml_next(_nodes[1]) == _nodes[2] && xml_next(_nodes[1], "x") == _nodes[3] && xml_next(_nodes[3]) == _nodes[5] && xml_next(_nodes[5]) == 0, "next");
    gt_ok(xml_previous(_nodes[5]) == _nodes[3] && xml_previous(_nodes[5], "y") == _nodes[2] && xml_previous(_nodes[1]) == 0, "previous");
    gt_ok(xml_first_node(_r) == _nodes[0] && xml_last_node(_r) == _nodes[5] && xml_next_node(_nodes[4]) == _nodes[5] && xml_previous_node(_nodes[1]) == _nodes[0], "nodes of every type");
    var _a = xml_attribute_first(_r);
    gt_is(xml_get_name(xml_next_node(_a)), "b", "the next attribute");
    gt_ok(xml_previous_node(xml_next_node(_a)) == _a && xml_parent(_a) == _r && xml_get_type(_a) == XmlType.Attribute, "and back");
    gt_is(xml_get_depth(_d) * 1000 + xml_get_depth(_r) * 100 + xml_get_depth(xml_child(_nodes[3])) * 10 + xml_get_depth(_a), 132, "depth");
    gt_is(xml_get_path(xml_child(_nodes[3], "x")), "/r/x[2]/x", "path");
    gt_is(xml_get_path(_nodes[0]) + xml_get_path(_nodes[4]) + xml_get_path(_a) + xml_get_path(_d), "/r/text()/r/comment()/r/@a/", "paths");
    gt_ok(xml_select_first(_d, xml_get_path(_nodes[5])) == _nodes[5], "a path is a query");
    var _got = { text: "" };
    with (_got) gt_is(xml_foreach(_r, function(_child, _i) { text += $"{_i}{xml_get_name(_child)} "; }), 4, "xml_foreach calls");
    gt_is(_got.text, "0x 1y 2x 3y ", "xml_foreach");
    gt_is(xml_foreach(_r, function(_child, _i) { return _i < 1; }), 2, "xml_foreach stops");
    gt_is(xml_foreach(_r, function(_child) { xml_remove(_child); }, "x"), 2, "xml_foreach removes");
    gt_is(gt_raw(_r), "<r a=\"1\" b=\"2\">t<y>1</y><!--c--><y>2</y></r>", "what is left");
    var _count = 0;
    for (var _e = xml_first_child(_r, "y"); _e != 0; _e = xml_next(_e, "y")) _count += xml_get_number(_e);
    gt_is(_count, 3, "a for loop");
    xml_destroy(_d);
}

function gt_texts()
{
    var _d = xml_load_string("<r><a>one<b>two</b><![CDATA[ <three>]]></a><n> -12.5e1 </n><t>Yes</t><f>0</f><e/><w>1,5</w><h>0x10</h><i>INF</i></r>"), _r = xml_root(_d), _a = xml_child(_r);
    gt_is(xml_get_text(_a), "one <three>", "text");
    gt_is(xml_get_all_text(_a), "onetwo <three>", "all text");
    gt_is(xml_get_value(_a) + xml_get_value(xml_first_node(_a)), "one", "value");
    gt_is(xml_get_text(xml_child(_r, "e"), "none"), "none", "no text");
    gt_is(xml_get_text(xml_child(_r, "q"), "nobody"), "nobody", "no node");
    gt_is(xml_get_text(xml_child(_r, "a"), "x"), "one <three>", "a default that isn't needed");
    gt_is(xml_get_number(xml_child(_r, "n")), -125, "number");
    gt_is(xml_get_number(xml_child(_r, "w"), -1), -1, "no number");
    gt_is(xml_get_number(xml_child(_r, "h"), -1), -1, "no hexadecimal");
    gt_ok(is_infinity(xml_get_number(xml_child(_r, "i"))), "infinity");
    gt_ok(xml_get_bool(xml_child(_r, "t")) && !xml_get_bool(xml_child(_r, "f"), true) && xml_get_bool(xml_child(_r, "n"), true), "bools");
    gt_ok(xml_set_text(_a, "new & <old>"), "xml_set_text");
    gt_is(xml_save_string(_a, XmlFormat.Raw), "<a>new &amp; &lt;old&gt;<b>two</b></a>", "elements stay");
    gt_ok(xml_set_text(_a, ""), "no text");
    gt_is(xml_save_string(_a, XmlFormat.Raw), "<a><b>two</b></a>", "no text");
    var _values = [5, 0.1, true, false, undefined, "s"], _expected = ["5", "0.1", "true", "false", "", "s"];
    for (var _i = 0; _i < array_length(_values); _i++) { xml_set_text(_a, _values[_i]); gt_is(xml_get_text(_a), _expected[_i], "text from a value"); }
    gt_ok(xml_set_value(xml_first_node(xml_child(_r, "n")), 7), "xml_set_value");
    gt_is(xml_get_number(xml_child(_r, "n")), 7, "xml_set_value");
    gt_is(xml_set_value(_a, "x"), false, "an element has no value");
    gt_code(XmlError.WrongType, "an element has no value");
    xml_destroy(_d);
}

function gt_attributes()
{
    var _d = xml_load_string("<r name='Olga' hp='12.5' ok='true' empty=''/>"), _r = xml_root(_d);
    gt_is(xml_attribute_get(_r, "name") + xml_attribute_get(_r, "nope") + xml_attribute_get(_r, "nope", "x") + xml_attribute_get(_r, "empty", "y"), "Olgax", "get");
    gt_is(xml_attribute_get_number(_r, "hp") + xml_attribute_get_number(_r, "nope") + xml_attribute_get_number(_r, "name", 100), 112.5, "numbers");
    gt_ok(xml_attribute_get_bool(_r, "ok") && !xml_attribute_get_bool(_r, "nope") && xml_attribute_get_bool(_r, "name", true), "bools");
    gt_ok(xml_attribute_exists(_r, "empty") && !xml_attribute_exists(_r, "Name"), "exists, with the same letters");
    gt_is(xml_attribute_count(_r), 4, "count");
    gt_is(array_length(xml_attributes(_r)), 4, "xml_attributes");
    gt_is(string_join_ext(",", xml_attribute_names(_r)), "name,hp,ok,empty", "names");
    gt_ok(xml_attribute_set(_r, "hp", 13) && xml_attribute_set(_r, "new", 0.25) && xml_attribute_set(_r, "q", "\"<&>'\n") && xml_attribute_set(_r, "b", false), "set");
    gt_is(xml_save_string(_r), "<r name=\"Olga\" hp=\"13\" ok=\"true\" empty=\"\" new=\"0.25\" q=\"&quot;&lt;&amp;>'&#10;\" b=\"false\" />", "set");
    var _a = xml_attribute_find(_r, "hp");
    gt_ok(xml_get_number(_a) == 13 && xml_set_value(_a, 14) && xml_attribute_get_number(_r, "hp") == 14, "by handle");
    gt_is(xml_save_string(_a), "14", "its text");
    gt_ok(xml_set_name(_a, "health") && xml_attribute_get(_r, "health") == "14", "rename");
    gt_is(xml_set_name(_a, "name"), false, "a name that is taken");
    gt_code(XmlError.NotAllowed, "a name that is taken");
    gt_is(xml_attribute_set(_r, "a b", 1), false, "a name that can't be");
    gt_code(XmlError.InvalidArgument, "a name that can't be");
    gt_ok(xml_attribute_remove(_r, "health") && !xml_attribute_remove(_r, "health") && !xml_exists(_a), "remove");
    gt_ok(xml_remove(xml_attribute_find(_r, "q")) && !xml_attribute_exists(_r, "q"), "remove by handle");
    gt_ok(xml_attribute_clear(_r), "clear");
    gt_is(xml_save_string(_r), "<r />", "clear");
    gt_is(xml_attribute_first(_r), 0, "none");
    gt_is(xml_attribute_set(_d, "a", 1), false, "a document has none");
    gt_code(XmlError.WrongType, "a document has none");
    xml_destroy(_d);
}

function gt_adding()
{
    var _d = xml_create(), _r = xml_add(_d, "list");
    var _b = xml_add(_r, "b", 2), _a = xml_add(_r, "a", "one", _b);
    xml_add_text(_r, "t");
    xml_add_comment(_r, " -- ", _a);
    xml_add_cdata(_r, "x]]>y");
    xml_add_node(_r, XmlType.Instruction, "php echo 1;", _b);
    gt_ok(xml_add_node(_d, XmlType.Doctype, "list SYSTEM \"list.dtd\"") != 0 && xml_add_node(_d, XmlType.Declaration) != 0, "doctype and declaration");
    gt_is(xml_save_string(_d, XmlFormat.Raw), "<?xml version=\"1.0\" encoding=\"UTF-8\"?><!DOCTYPE list SYSTEM \"list.dtd\"><list><!-- - - --><a>one</a><?php echo 1;?><b>2</b>t<![CDATA[x]]]]><![CDATA[>y]]></list>", "all types, in the right order");
    gt_is(xml_add(_d, "second"), 0, "one root");
    gt_code(XmlError.NotAllowed, "one root");
    gt_is(xml_add(_r, "1st"), 0, "a wrong name");
    gt_code(XmlError.InvalidArgument, "a wrong name");
    gt_is(xml_add(_r, "c", "", _d), 0, "before something else");
    gt_code(XmlError.InvalidArgument, "before something else");
    gt_is(xml_add_text(_b, 0.1) != 0, true, "a number");
    gt_is(xml_get_text(_b), "20.1", "two texts");
    gt_ok(xml_set_name(_b, "bb") && !xml_set_name(_b, "") && xml_get_name(_b) == "bb", "xml_set_name");
    gt_ok(xml_clear(_r), "xml_clear");
    gt_ok(!xml_exists(_a) && !xml_exists(_b) && xml_first_node(_r) == 0, "xml_clear");
    var _first = xml_add_xml(_r, "<?xml version='1.0'?><i>1</i> and <i>2</i>");
    gt_is(xml_save_string(_r, XmlFormat.Raw), "<list><i>1</i> and <i>2</i></list>", "xml_add_xml");
    gt_is(xml_get_text(_first), "1", "gives the first");
    xml_add_xml(_r, "<zero/><half/>", 0, _first);
    gt_is(gt_names(xml_children(_r)), "zero,half,i,i", "xml_add_xml before");
    gt_is(xml_add_xml(_r, "<ok/><not"), 0, "a wrong text");
    gt_code(XmlError.ParseFailed, "a wrong text");
    gt_is(xml_child_count(_r), 4, "adds nothing");
    xml_destroy(_d);
}

function gt_moving()
{
    var _d = xml_load_string("<r><a><in n='1'/></a><b/><c/></r>"), _r = xml_root(_d), _a = xml_child(_r, "a"), _b = xml_child(_r, "b"), _c = xml_child(_r, "c"), _in = xml_child(_a);
    gt_ok(xml_move(_c, _r, _a) == _c, "to the front");
    gt_is(gt_names(xml_children(_r)), "c,a,b", "to the front");
    gt_ok(xml_move(_a, _b) == _a && xml_parent(_a) == _b, "into another");
    gt_is(xml_move(_b, _in), 0, "into itself");
    gt_code(XmlError.NotAllowed, "into itself");
    var _copy = xml_copy(_a, _r, _c);
    gt_is(gt_raw(_d), "<r><a><in n=\"1\"/></a><c/><b><a><in n=\"1\"/></a></b></r>", "copy");
    gt_ok(_copy != _a && xml_exists(_a), "copy");
    var _o = xml_create("other");
    gt_ok(xml_move(_a, xml_root(_o)) == _a && xml_document(_in) == _o, "to another document");
    var _n = xml_attribute_find(_in, "n");
    xml_destroy(_d);
    gt_is(gt_raw(_o) + xml_get_path(_n), "<other><a><in n=\"1\"/></a></other>/other/a/in/@n", "which lives on");
    gt_ok(xml_move(_n, _a) == _n && xml_attribute_get(_a, "n") == "1" && !xml_attribute_exists(_in, "n"), "an attribute");
    gt_ok(xml_copy(_n, _in) != 0 && xml_copy(_n, _in) == 0, "a copy, once");
    gt_code(XmlError.NotAllowed, "a copy, once");
    gt_is(xml_copy(_o, _a), 0, "a document into an element");
    gt_code(XmlError.WrongType, "a document into an element");
    gt_ok(xml_remove(_a) && !xml_exists(_in) && !xml_exists(_n) && !xml_remove(_a), "remove");
    gt_is(gt_raw(_o), "<other/>", "remove");
    gt_is(xml_remove(_o), false, "a document is destroyed, not removed");
    xml_destroy(_o);
}

function gt_handles()
{
    var _d = xml_load_string("<a><b/></a>"), _b = xml_child(xml_root(_d));
    xml_destroy(_d);
    var _bad = [_d, _b, -1, 1, 0.5, 1000000000000000000, 123456789];
    for (var _i = 0; _i < array_length(_bad); _i++)
    {
        var _h = _bad[_i];
        gt_ok(!xml_exists(_h), "a wrong handle");
        gt_is(xml_get_name(_h) + xml_get_text(_h) + xml_attribute_get(_h, "x") + xml_save_string(_h) + xml_get_path(_h), "", "no text from it");
        gt_code(XmlError.InvalidHandle, "a wrong handle");
        gt_ok(xml_child(_h) == 0 && xml_next(_h) == 0 && xml_add(_h, "x") == 0 && xml_copy(_h, _h) == 0 && xml_move(_h, _h) == 0 && array_length(xml_children(_h)) == 0 && array_length(xml_select(_h, "x")) == 0, "nothing from it");
        gt_ok(!xml_remove(_h) && !xml_clear(_h) && !xml_destroy(_h) && !xml_set_text(_h, "x") && xml_to_struct(_h) == undefined && xml_evaluate(_h, "1") == undefined, "nothing happens to it");
        gt_code(XmlError.InvalidHandle, "a wrong handle");
    }
    gt_is(xml_get_name(xml_child(xml_child(0))), "", "a chain where nothing is found");
    gt_code(XmlError.Nothing, "0 is nothing");
    var _e = xml_load_string("<a><b/></a>");
    gt_ok(_e != _d && !xml_exists(_d) && !xml_exists(_b), "old numbers aren't used again");
    gt_is(xml_destroy(xml_root(_e)), false, "an element isn't destroyed");
    gt_code(XmlError.WrongType, "an element isn't destroyed");
    xml_destroy(_e);
}

function gt_xpath()
{
    var _d = xml_load_string("<shop><item id='1' price='5'>axe</item><item id='2' price='12'>bow</item><box><item id='3' price='7.5'>map</item></box><ns:item xmlns:ns='urn:x'/></shop>");
    gt_is(array_length(xml_select(_d, "//item")), 3, "//item");
    gt_is(gt_names(xml_select(_d, "//item/@price | /shop/box")), "price,price,box,price", "in the order of the text");
    gt_is(xml_get_text(xml_select_first(_d, "//item[@price > 6]")), "bow", "a condition");
    gt_is(xml_get_text(xml_select_first(xml_child(xml_root(_d), "box"), "item")), "map", "from an element");
    gt_is(xml_get_text(xml_select_first(_d, "//item[last()]/preceding::item[1]")), "axe", "axes");
    gt_is(array_length(xml_select(_d, "//ns:item")), 1, "a name with a prefix");
    gt_is(xml_select_first(_d, "//nothing"), 0, "nothing");
    gt_code(XmlError.Ok, "nothing is no error");
    gt_is(xml_evaluate(_d, "count(//item)"), 3, "a number");
    gt_is(xml_evaluate(_d, "sum(//@price) div 2"), 12.25, "a sum");
    gt_is(xml_evaluate(_d, "string(//item[2])"), "bow", "a string");
    gt_is(xml_evaluate(_d, "concat(substring('hello', 2, 3), '-', translate('abc', 'b', 'B'), '-', normalize-space('  a   b '))"), "ell-aBc-a b", "string functions");
    gt_is(xml_evaluate(_d, "substring('é', 1, 1)"), "", "half a letter is left out");
    gt_ok(xml_evaluate(_d, "//item/@price = 12") == true && xml_evaluate(_d, "not(//item)") == false, "bools");
    gt_is(array_length(xml_evaluate(_d, "//item")), 3, "nodes");
    gt_is(gt_names(xml_select(_d, "//item[@id = $id]/..", { id: "3" })), "box", "a variable");
    gt_is(array_length(xml_select(_d, "//item[@price < $most and contains(., $part)]", { most: 10, part: "a" })), 2, "two variables");
    gt_is(array_length(xml_select(_d, "$all[@price > 6]", { all: xml_select(_d, "//item") })), 2, "nodes as a variable");
    gt_is(xml_evaluate(_d, "$yes and 1 = 1", { yes: true }), true, "a bool as a variable");
    var _wrong = ["//item[", "", "//item]", "foo(", "//item[@id = $id]", "1 +", "'open"];
    for (var _i = 0; _i < array_length(_wrong); _i++)
    {
        gt_is(array_length(xml_select(_d, _wrong[_i])), 0, "a wrong query");
        gt_code(XmlError.BadQuery, "a wrong query " + _wrong[_i]);
        gt_is(xml_last_error(), xml_last_error(), "");
    }
    xml_select(_d, "//item[@a = ]");
    gt_is(xml_error_column(), 13, "where it is wrong");
    gt_is(array_length(xml_select(_d, "count(//item)")), 0, "a number is no node");
    gt_code(XmlError.BadQuery, "a number is no node");
    gt_is(array_length(xml_select(_d, "//item", { x: 1 })), 0, "a variable the query doesn't have");
    gt_code(XmlError.InvalidArgument, "a variable the query doesn't have");
    xml_destroy(_d);
}

function gt_queries()
{
    var _d = xml_load_string("<r><e k='a' v='1'/><e k='b' v='2'/><e k='b' v='3'/></r>"), _q = xml_query_create("//e[@k = $key]/@v", { key: "b" });
    gt_ok(_q != 0 && xml_exists(_q), "xml_query_create");
    gt_is(array_length(xml_select(_d, _q)), 2, "with its first value");
    gt_ok(xml_query_set(_q, "key", "a"), "xml_query_set");
    gt_is(xml_get_value(xml_select_first(_d, _q)), "1", "with another");
    gt_is(array_length(xml_select(_d, _q, { key: 5 })), 0, "of another type");
    gt_is(xml_query_set(_q, "other", 1), false, "no such variable");
    gt_code(XmlError.InvalidArgument, "no such variable");
    gt_is(xml_query_set(_q, "key", undefined), false, "no value");
    gt_code(XmlError.InvalidArgument, "no value");
    gt_ok(xml_query_set(_q, "key", [xml_attribute_first(xml_child(xml_root(_d)))]) && array_length(xml_select(_d, _q)) == 1, "an attribute as the value");
    xml_remove(xml_child(xml_root(_d)));
    gt_is(array_length(xml_select(_d, _q)), 0, "which is gone");
    gt_code(XmlError.InvalidHandle, "which is gone");
    gt_is(xml_get_info().queries, 1, "one query");
    gt_ok(xml_destroy(_q) && !xml_exists(_q), "destroy");
    gt_is(array_length(xml_select(_d, _q)), 0, "a query that is gone");
    gt_code(XmlError.InvalidHandle, "a query that is gone");
    gt_is(xml_query_create("//["), 0, "a wrong one");
    gt_is(xml_last_error(), xml_last_error(), "a wrong one");
    gt_is(xml_query_create("$a", { b: 1 }), 0, "a wrong variable");
    gt_is(xml_get_info().queries, 0, "leaves nothing");
    xml_destroy(_d);
}

function gt_structs()
{
    var _deep = 0;
    try { for (var _i = 8; _i <= 4096; _i *= 2) { json_parse(string_repeat("{\"a\":", _i) + "1" + string_repeat("}", _i)); _deep = _i; } } catch (_e) {}
    for (var _step = _deep / 2; _step >= 1; _step /= 2) { try { json_parse(string_repeat("{\"a\":", _deep + _step) + "1" + string_repeat("}", _deep + _step)); _deep += _step; } catch (_e) {} }
    gt_log($"  json_parse reads {_deep} levels");
    var _d = xml_load_string("<hero level='3'>\n  <name>Zoë &quot;Z&quot;</name>\n  <item>axe</item>\n  <item worn='yes'>hat</item>\n  <pos x='1.5' y='-2'/>\n  <bag><item>007</item></bag><nothing/>\n  note\n</hero>");
    var _s = xml_to_struct(_d);
    gt_is(_s._level + _s.name + _s.item[0] + _s.item[1]._worn + _s.item[1].__text + _s.pos._x + _s.bag.item + _s.nothing + _s.__text, "3Zoë \"Z\"axeyeshat1.5007note", "xml_to_struct");
    gt_is(xml_to_json(_d), "{\"_level\":\"3\",\"__text\":\"note\",\"name\":\"Zoë \\\"Z\\\"\",\"item\":[\"axe\",{\"_worn\":\"yes\",\"__text\":\"hat\"}],\"pos\":{\"_x\":\"1.5\",\"_y\":\"-2\"},\"bag\":{\"item\":\"007\"},\"nothing\":\"\"}", "xml_to_json");
    gt_is(xml_to_json(_d, { numbers: true, prefix: "@", text_key: "#", arrays: ["pos", "bag"] }), "{\"@level\":3,\"#\":\"note\",\"name\":\"Zoë \\\"Z\\\"\",\"item\":[\"axe\",{\"@worn\":\"yes\",\"#\":\"hat\"}],\"pos\":[{\"@x\":1.5,\"@y\":-2}],\"bag\":[{\"item\":\"007\"}],\"nothing\":\"\"}", "options");
    gt_is(xml_to_json(xml_child(xml_root(_d), "bag"), { arrays: "*" }), "{\"item\":[\"007\"]}", "all arrays");
    gt_is(xml_to_struct(xml_child(xml_root(_d))), "Zoë \"Z\"", "only a text");
    _s = xml_to_struct(_d, { numbers: true });
    gt_is(_s._level + _s.pos._x + _s.pos._y, 2.5, "numbers");
    gt_ok(array_length(xml_as_array(_s.item)) == 2 && array_length(xml_as_array(_s.pos)) == 1 && array_length(xml_as_array(undefined)) == 0, "xml_as_array");
    xml_destroy(_d);
    // names that are also functions of GameMaker
    _d = xml_load_string("<stats><power>1</power><max>2</max><choose>3</choose><x>4</x><id>5</id></stats>");
    _s = xml_to_struct(_d);
    // json_parse of HTML5 hides some names of built-in variables: xml_to_struct puts them right
    var _hard = ["layer", "speed", "visible", "depth", "solid", "alarm", "persistent", "sprite_index", "id", "direction", "string"], _x = "";
    for (var _i = 0; _i < array_length(_hard); _i++) _x += $"<{_hard[_i]}><layer>{_i}</layer></{_hard[_i]}>";
    var _h = xml_load_string($"<a>{_x}</a>"), _hs = xml_to_struct(_h, { arrays: ["speed"] }), _got = "";
    for (var _i = 0; _i < array_length(_hard); _i++) { var _one = xml_as_array(struct_get(_hs, _hard[_i])); _got += string(struct_get(_one[0], "layer")) + " "; }
    gt_is(_got, "0 1 2 3 4 5 6 7 8 9 10 ", "names of built-in variables, by name");
    gt_is(array_length(variable_struct_get_names(_hs)), array_length(_hard), "each is there once");
    var _back = xml_from_struct(_hs, "a"), _raw = xml_from_struct(json_parse(xml_to_json(_h)), "a");
    gt_is(xml_evaluate(_back, "count(//*)"), 1 + 2 * array_length(_hard), "and back");
    gt_is(gt_raw(_raw), gt_raw(_back), "structs of json_parse too");
    xml_destroy(_h); xml_destroy(_back); xml_destroy(_raw);
    // with a dot, HTML5 finds some of them only by name
    gt_is(string(_s[$ "power"]) + string(_s[$ "max"]) + string(_s[$ "choose"]) + string(_s[$ "x"]) + string(_s[$ "id"]), "12345", "names of built-in functions, by name");
    xml_destroy(_d);
    _d = xml_create();
    gt_ok(xml_to_struct(_d) == undefined, "an empty document");
    gt_code(XmlError.Nothing, "an empty document");
    xml_destroy(_d);
}

function gt_from_structs()
{
    var _d = xml_from_struct({ _id: 7, name: "Olga & co", gold: 0.1, alive: true, items: ["axe", { _n: 2, __text: "hat" }], empty: undefined, grid: [[1, 2], [3]], none: [] }, "hero");
    gt_code(XmlError.Ok, "xml_from_struct");
    gt_is(gt_raw(_d), "<hero id=\"7\"><alive>true</alive><empty/><gold>0.1</gold><grid><item>1</item><item>2</item></grid><grid><item>3</item></grid><items>axe</items><items n=\"2\">hat</items><name>Olga &amp; co</name></hero>", "xml_from_struct");
    gt_is(gt_raw(xml_add_struct(xml_root(_d), "more", { a: 1 })), "<more><a>1</a></more>", "xml_add_struct");
    var _before = gt_raw(_d);
    gt_is(xml_add_struct(xml_root(_d), "more", { good: 1, inner: { _list: [1] } }), 0, "a list as an attribute");
    gt_code(XmlError.InvalidArgument, "a list as an attribute");
    gt_is(xml_last_error(), "the attribute _list must be a string, number or bool (in /hero/more[2]/inner)", "with its place");
    gt_is(gt_raw(_d), _before, "adds nothing");
    xml_destroy(_d);
    gt_is(xml_from_struct({ ok: 1 }, "1"), 0, "a wrong name");
    gt_is(xml_from_struct(json_parse("{\"a b\": 1}"), "r"), 0, "a wrong name inside");
    gt_code(XmlError.InvalidArgument, "a wrong name inside");
    var _loop = { };
    _loop.me = _loop;
    gt_is(xml_from_struct(_loop, "r"), 0, "a struct inside itself");
    gt_code(XmlError.TooDeep, "a struct inside itself");
    _loop.me = undefined;
    gt_is(xml_get_info().documents, 0, "nothing is left");
    _d = xml_from_struct("text", "r");
    gt_is(gt_raw(_d), "<r>text</r>", "only a text");
    xml_destroy(_d);
    _d = xml_from_struct(json_parse("{\"@a\": 1, \"#\": \"t\"}"), "r", { prefix: "@", text_key: "#" });
    gt_is(gt_raw(_d), "<r a=\"1\">t</r>", "options");
    xml_destroy(_d);
    // there and back: the second time nothing changes
    _d = xml_load_file("gmxml/Village.tmx");
    var _e = xml_from_struct(xml_to_struct(_d), "map"), _f = xml_from_struct(xml_to_struct(_e), "map");
    gt_is(gt_raw(_e), gt_raw(_f), "a whole map there and back");
    gt_is(xml_evaluate(_e, "count(//*) * 1000 + count(//*/@*)"), xml_evaluate(_d, "count(//*) * 1000 + count(//*/@*)"), "with all elements and attributes");
    xml_destroy(_d);
    xml_destroy(_e);
    xml_destroy(_f);
}

function gt_tiled()
{
    var _d = xml_load_file("gmxml/Village.tmx"), _map = xml_root(_d);
    gt_is(xml_attribute_get_number(_map, "width") * xml_attribute_get_number(_map, "height"), 576, "size");
    var _data = string_split(string_replace_all(xml_get_text(xml_select_first(_map, "layer[@name = 'ground']/data")), "\n", ""), ",");
    gt_is(array_length(_data), 576, "tiles");
    var _sum = 0;
    for (var _i = 0; _i < array_length(_data); _i++) _sum += real(_data[_i]) * (_i + 1);
    gt_is(_sum, _sum, "tiles");
    gt_is(xml_attribute_get(xml_select_first(_map, "//object[@name = 'José']//property[@name = 'says']"), "value"), "The bridge is \"closed\".", "a property");
    gt_is(xml_evaluate(_map, "sum(//object[@type = 'npc']/properties/property[@name = 'gold']/@value)"), 19, "gold");
    gt_is(xml_get_text(xml_select_first(_map, "properties/property[@name = 'weather']")), "light rain,\nfog in the evening", "a property of two lines");
    gt_is(xml_get_line(xml_child(_map, "tileset")), 8, "line");
    gt_is(xml_save_string(_d, XmlFormat.Default, " "), xml_save_string(_d, XmlFormat.Default, " "), "all of it");
    xml_destroy(_d);
}

function gt_svg()
{
    var _d = xml_load_file("gmxml/badge.svg"), _types = "";
    var _nodes = xml_nodes(_d);
    for (var _i = 0; _i < array_length(_nodes); _i++) _types += string(xml_get_type(_nodes[_i]));
    gt_is(_types, "7852", "declaration, doctype, comment, element");
    gt_ok(string_pos("<!ENTITY gold", xml_get_value(_nodes[1])) > 0, "the doctype is kept");
    gt_is(array_length(xml_select(_d, "//circle | //rect | //polygon")), 11, "shapes");
    gt_is(xml_evaluate(_d, "count(//*[ancestor-or-self::*/@fill])"), 15, "shapes with a colour");
    gt_is(xml_get_all_text(xml_select_first(_d, "//text")), "Level 7", "all text");
    gt_ok(string_pos(".ring > circle", xml_get_text(xml_select_first(_d, "//style"))) > 0, "CDATA");
    gt_is(xml_attribute_get(xml_root(_d), "xmlns:xlink"), "http://www.w3.org/1999/xlink", "namespaces are attributes");
    gt_is(xml_save_string(_d), xml_save_string(_d), "all of it");
    xml_destroy(_d);
}

function gt_rss()
{
    var _d = xml_load_file("gmxml/news.rss"), _all = "";
    var _items = xml_select(_d, "/rss/channel/item");
    for (var _i = 0; _i < array_length(_items); _i++)
    {
        var _item = _items[_i];
        _all += xml_get_text(xml_child(_item, "title")) + "|" + xml_get_text(xml_child(_item, "dc:creator")) + "|" + string(xml_child_count(_item, "category")) + "|" + xml_get_text(xml_child(_item, "description"), "-") + "\n";
    }
    gt_is(_all, "The bridge is open again|Olga|2|<p>After <b>three weeks</b> of work, carts & goats can cross.</p>\nCafé Señor Goat opens “soon”|José|1|<p>Nobody knows when. 🐐</p>\nA goat is missing|Olga|0|-\n", "items");
    var _channel = xml_to_struct(_d).channel;
    gt_is(_channel.title + string(array_length(_channel.item)) + _channel.item[0].category[1] + _channel.item[1].guid.__text, "News of the Village3rivervillage-2", "as structs");
    xml_destroy(_d);
}

function gt_safety()
{
    // ten entities that each have ten of the one before: more than a billion letters if they were expanded
    var _bomb = "<!DOCTYPE z [<!ENTITY a0 \"ha\">";
    for (var _i = 1; _i < 10; _i++) _bomb += $"<!ENTITY a{_i} \"{string_repeat($"&a{_i - 1};", 10)}\">";
    var _d = xml_load_string(_bomb + "<!ENTITY f SYSTEM \"file:///etc/passwd\">]><z>&a9;&f;</z>");
    gt_is(xml_get_text(xml_root(_d)), "&a9;&f;", "entities are not expanded and files not read");
    xml_destroy(_d);
    gt_is(xml_load_string(string_repeat("<a>", 1001) + string_repeat("</a>", 1001)), 0, "too deep");
    gt_code(XmlError.TooDeep, "too deep");
    gt_is(xml_last_error(), xml_last_error(), "too deep");
    _d = xml_load_string(string_repeat("<a>", 1000) + string_repeat("</a>", 1000));
    gt_is(xml_evaluate(_d, "count(//a)"), 1000, "deep enough");
    gt_is(string_length(xml_save_string(_d)) > 1000000, true, "saved with indents");
    gt_ok(xml_to_struct(_d) == undefined && xml_last_error_code() == XmlError.TooDeep, "too deep for structs");
    xml_destroy(_d);
    _d = xml_load_string(string_repeat("<a>", 128) + "x" + string_repeat("</a>", 128));
    var _e = xml_from_struct(xml_to_struct(_d), "a");
    gt_is(gt_raw(_e), gt_raw(_d), "127 structs inside each other");
    gt_ok(xml_to_struct(_d, { arrays: "*" }) == undefined && xml_last_error_code() == XmlError.TooDeep, "arrays count too");
    xml_destroy(_e);
    xml_destroy(_d);
    var _s = "x";
    repeat (249) _s = { a: _s };
    _d = xml_from_struct(_s, "a");
    gt_is(xml_evaluate(_d, "count(//a)"), 250, "249 structs to XML");
    xml_destroy(_d);
    gt_is(xml_load_string(string_repeat("<a>", 100000)), 0, "100000 open elements");
    gt_is(array_length(xml_select(xml_create("a"), string_repeat("(", 50000))), 0, "50000 brackets");
    gt_code(XmlError.BadQuery, "50000 brackets");
    xml_shutdown();
    // random damage: no crash, and the same result everywhere
    var _text = "<?xml version=\"1.0\"?><!DOCTYPE a [<!ENTITY x \"y\">]><a b=\"1\" c='&lt;'>t &amp; u<!--c--><b><![CDATA[<x>]]></b><?p d?><c d=\"e\"/></a>", _bits = ["<", ">", "&", "\"", "'", "/", "?", "!", "]]>", "-->", "<!--", "<![CDATA[", "&#", ";", "=", " ", "<a>", "</a>", "é"], _seed = 12345, _loaded = 0, _codes = 0;
    for (var _i = 0; _i < 400; _i++)
    {
        _seed = (_seed * 1103 + 12345) mod 1000003; // random() isn't the same on every platform
        var _at = 1 + _seed mod string_length(_text), _bad = _text;
        if (_seed mod 3 == 0) _bad = string_delete(_text, _at, 1 + _seed mod 7);
        else _bad = string_insert(_bits[_seed mod array_length(_bits)], _text, _at);
        _d = xml_load_string(_bad, _i mod 16);
        if (_d == 0) { _codes += xml_last_error_code() * (1 + _i mod 7) + xml_error_column(); if (xml_last_error() == "") gt_ok(false, "a message for " + _bad); }
        else { _loaded++; _codes += string_length(gt_raw(_d)); xml_destroy(_d); }
    }
    gt_is(_loaded, _loaded, "damaged texts");
    gt_is(_codes, _codes, "damaged texts");
    gt_ok(_loaded > 50 && _loaded < 350, $"{_loaded} of 400 damaged texts could be read");
    gt_is(xml_get_info().handles, 0, "no handles left");
}

function gt_limits()
{
    gt_ok(xml_set_limits(5, 1), "xml_set_limits");
    gt_is(xml_load_string("<a><a><a><a><a><a/></a></a></a></a></a>"), 0, "6 levels");
    gt_code(XmlError.TooDeep, "6 levels");
    gt_is(xml_load_string("<a>" + string_repeat("<b/>", 100000) + "</a>"), 0, "more than one megabyte");
    gt_code(XmlError.OutOfMemory, "more than one megabyte");
    gt_is(xml_get_info().bytes, 0, "all of it is free again");
    var _d = xml_create("a");
    gt_is(xml_set_text(xml_root(_d), string_repeat("0123456789", 200000)), false, "a long text");
    gt_code(XmlError.OutOfMemory, "a long text");
    gt_is(gt_raw(_d), "<a/>", "changes nothing");
    gt_is(xml_set_limits(-1, 1), false, "a wrong limit");
    gt_code(XmlError.InvalidArgument, "a wrong limit");
    gt_ok(xml_set_limits(0, 0), "back to normal");
    gt_ok(xml_set_text(xml_root(_d), string_repeat("0123456789", 200000)), "now it has room");
    gt_is(string_length(xml_get_text(xml_root(_d))), 2000000, "2 MB in one text");
    xml_destroy(_d);
}

/// Adds a line with a time
function gt_time(_what, _since) { array_push(global.gt.times, $"{_what}: {(get_timer() - _since) / 1000} ms"); gt_log($"  {_what}: {string_format((get_timer() - _since) / 1000, 1, 1)} ms"); }

function gt_speed()
{
    var _n = 20000, _t = get_timer(), _d = xml_create("list"), _r = xml_root(_d);
    for (var _i = 0; _i < _n; _i++)
    {
        var _e = xml_add(_r, "item", "thing " + string(_i));
        xml_attribute_set(_e, "id", _i);
    }
    gt_time($"make {_n} elements with a text and an attribute", _t);
    _t = get_timer();
    var _text = xml_save_string(_d);
    gt_time($"save a string of {string_byte_length(_text) div 1024} KB", _t);
    xml_destroy(_d);
    _t = get_timer();
    _d = xml_load_string(_text);
    gt_time("load it", _t);
    _t = get_timer();
    var _sum = 0;
    for (var _e = xml_first_child(xml_root(_d)); _e != 0; _e = xml_next(_e)) _sum += xml_attribute_get_number(_e, "id");
    gt_time("walk through and read the attributes", _t);
    gt_is(_sum, 199990000, "sum");
    _t = get_timer();
    _sum = array_length(xml_select(_d, "//item[@id mod 2 = 0]"));
    gt_time("find half of them with XPath", _t);
    gt_is(_sum, 10000, "half");
    _t = get_timer();
    var _s = xml_to_struct(_d);
    gt_time("as structs", _t);
    gt_is(_s.item[19999]._id, "19999", "structs");
    xml_destroy(_d);
    gt_is(md5_string_utf8(_text), md5_string_utf8(_text), "the text");
}

function gt_shutdown()
{
    var _d = xml_load_string("<a><b/></a>"), _b = xml_child(xml_root(_d)), _q = xml_query_create("//b");
    xml_create("x");
    gt_is(xml_get_info().documents, 2, "two documents");
    xml_shutdown();
    var _info = xml_get_info();
    gt_ok(_info.documents == 0 && _info.handles == 0 && _info.queries == 0 && _info.bytes == 0, "nothing is left");
    gt_ok(!xml_exists(_d) && !xml_exists(_b) && !xml_exists(_q), "no handle either");
    _d = xml_load_string("<a><b/></a>");
    gt_is(array_length(xml_select(_d, "//b")), 1, "and it goes on");
    xml_destroy(_d);
}
