// The part of GMXML that is written in GML: the functions with optional arguments, files, arrays and structs.
// Part of the extension: copy this script with GMXML_API and ExtensionCore_api.
//
// Documents, nodes, attributes and queries are numbers. 0 means "there is none", so `while (_node != 0)` and `if (_node)` work.

// ---------------------------------------------------------------------------------------------------------------------
// Documents: load, save
// ---------------------------------------------------------------------------------------------------------------------

/// @func xml_create([root])
/// @desc A new document. Destroy it with xml_destroy.
/// @param {String} [root] name of the root element. Without it the document is empty
/// @returns {Real} the document, 0 if the name is wrong
function xml_create(_root = "")
{
    var _document = __xml_create();
    if (_root != "" && __xml_add(_document, XmlType.Element, _root, 0) == 0) return __xml_give_up(_document);
    return _document;
}

/// @func xml_load_string(text, [flags])
/// @desc Reads XML from a string. Destroy the document with xml_destroy.
/// @param {String} text
/// @param {Real} [flags] XmlLoad values, added together
/// @returns {Real} the document, 0 if the text is wrong: xml_last_error(), xml_error_line() and xml_error_column() say why and where
function xml_load_string(_text, _flags = XmlLoad.Default)
{
    if (!is_string(_text)) return __xml_fail(XmlError.InvalidArgument, "xml_load_string needs a string");
    return __xml_load_string(_text, _flags);
}

/// @func xml_load_file(filename, [flags], [encoding])
/// @desc Reads an XML file: an included file, or one from the save area.
/// @param {String} filename
/// @param {Real} [flags] XmlLoad values, added together
/// @param {Real} [encoding] an XmlEncoding. XmlEncoding.Auto finds out: from the first bytes, then from the declaration
/// @returns {Real} the document, 0 if it can't be read (see xml_load_string)
function xml_load_file(_filename, _flags = XmlLoad.Default, _encoding = XmlEncoding.Auto)
{
    if (!is_string(_filename) || !file_exists(_filename)) return __xml_fail(XmlError.FileNotFound, $"there is no file {_filename}");
    var _buffer = buffer_load(_filename);
    if (!buffer_exists(_buffer)) return __xml_fail(XmlError.FileFailed, $"the file {_filename} can't be read");
    var _document = __xml_load_buffer(_buffer, 0, buffer_get_size(_buffer), _encoding, _flags, _filename);
    buffer_delete(_buffer);
    return _document;
}

/// @func xml_load_buffer(buffer, [offset], [size], [flags], [encoding])
/// @desc Reads XML from a buffer, for example one that http_get_file or network_send_raw filled.
/// @param {Id.Buffer} buffer
/// @param {Real} [offset] first byte
/// @param {Real} [size] in bytes. -1 = all that was written to the buffer
/// @param {Real} [flags] XmlLoad values, added together
/// @param {Real} [encoding] an XmlEncoding
/// @returns {Real} the document, 0 if it can't be read (see xml_load_string)
function xml_load_buffer(_buffer, _offset = 0, _size = -1, _flags = XmlLoad.Default, _encoding = XmlEncoding.Auto)
{
    if (!buffer_exists(_buffer)) return __xml_fail(XmlError.InvalidArgument, "xml_load_buffer: this buffer doesn't exist");
    if (_size < 0)
    {
        _size = buffer_get_used_size(_buffer);
        if (_size <= _offset) _size = buffer_get_size(_buffer); // bytes that an extension wrote don't count as used
        _size = max(0, _size - _offset);
    }
    return __xml_load_buffer(_buffer, _offset, _size, _encoding, _flags, "");
}

/// @func xml_save_string(node, [format], [indent])
/// @desc The XML text of a document, or of one node with everything inside.
/// @param {Real} node
/// @param {Real} [format] XmlFormat values, added together
/// @param {String} [indent] spaces or tabs for each level; a tab if left out
/// @returns {String} "" if it fails
function xml_save_string(_node, _format = XmlFormat.Default, _indent = "\t")
{
    return __xml_save(_node, _format & ~XmlFormat.ByteOrderMark, XmlEncoding.UTF8, _indent) > 0 ? __xml_take_string() : "";
}

/// @func xml_save_buffer(node, [format], [encoding], [indent])
/// @desc The XML text in a new buffer, without a zero at the end. Delete it with buffer_delete.
/// @param {Real} node
/// @param {Real} [format] XmlFormat values, added together
/// @param {Real} [encoding] an XmlEncoding; UTF-8 if left out
/// @param {String} [indent] spaces or tabs for each level; a tab if left out
/// @returns {Id.Buffer} -1 if it fails
function xml_save_buffer(_node, _format = XmlFormat.Default, _encoding = XmlEncoding.UTF8, _indent = "\t")
{
    var _size = __xml_save(_node, _format, _encoding, _indent);
    return _size < 0 ? -1 : __xml_take_buffer(_size);
}

/// @func xml_save_file(node, filename, [format], [encoding], [indent])
/// @desc Writes the XML text to a file in the save area.
/// @param {Real} node
/// @param {String} filename
/// @param {Real} [format] XmlFormat values, added together
/// @param {Real} [encoding] an XmlEncoding; UTF-8 if left out
/// @param {String} [indent] spaces or tabs for each level; a tab if left out
/// @returns {Bool} true if the file was written
function xml_save_file(_node, _filename, _format = XmlFormat.Default, _encoding = XmlEncoding.UTF8, _indent = "\t")
{
    if (!is_string(_filename) || _filename == "")
    {
        __xml_fail(XmlError.FileFailed, "xml_save_file needs a file name");
        return false;
    }
    var _buffer = xml_save_buffer(_node, _format, _encoding, _indent);
    if (_buffer == -1) return false;
    var _size = buffer_get_size(_buffer), _good = false;
    buffer_save(_buffer, _filename);
    // buffer_save doesn't say whether it worked: look
    if (file_exists(_filename))
    {
        var _check = buffer_load(_filename);
        if (buffer_exists(_check))
        {
            _good = buffer_get_size(_check) == _size && buffer_md5(_check, 0, _size) == buffer_md5(_buffer, 0, _size);
            buffer_delete(_check);
        }
    }
    buffer_delete(_buffer);
    if (!_good) __xml_fail(XmlError.FileFailed, $"the file {_filename} could not be written");
    return _good;
}

// ---------------------------------------------------------------------------------------------------------------------
// Walking. Elements only; xml_first_node, xml_next_node... also see texts and comments
// ---------------------------------------------------------------------------------------------------------------------

/// @func xml_child(node, [name], [index])
/// @desc A child element. xml_child(_map, "layer", 2) is the third <layer>.
/// @param {Real} node
/// @param {String} [name] "" = any
/// @param {Real} [index] from 0
/// @returns {Real} 0 if there is none
function xml_child(_node, _name = "", _index = 0) { return __xml_child(_node, _name, _index); }

/// @func xml_child_count(node, [name])
/// @param {Real} node
/// @param {String} [name] "" = any
/// @returns {Real} number of child elements
function xml_child_count(_node, _name = "") { return __xml_child_count(_node, _name); }

/// @func xml_first_child(node, [name])
/// @param {Real} node
/// @param {String} [name] "" = any
/// @returns {Real} the first child element, 0 if there is none
function xml_first_child(_node, _name = "") { return __xml_first_child(_node, _name); }

/// @func xml_last_child(node, [name])
/// @param {Real} node
/// @param {String} [name] "" = any
/// @returns {Real} the last child element, 0 if there is none
function xml_last_child(_node, _name = "") { return __xml_last_child(_node, _name); }

/// @func xml_next(node, [name])
/// @desc for (var _e = xml_first_child(_list, "item"); _e != 0; _e = xml_next(_e, "item")) ...
/// @param {Real} node
/// @param {String} [name] "" = any
/// @returns {Real} the next element beside this one, 0 after the last
function xml_next(_node, _name = "") { return __xml_next(_node, _name); }

/// @func xml_previous(node, [name])
/// @param {Real} node
/// @param {String} [name] "" = any
/// @returns {Real} the element in front of this one, 0 before the first
function xml_previous(_node, _name = "") { return __xml_previous(_node, _name); }

/// @func xml_children(node, [name])
/// @param {Real} node
/// @param {String} [name] "" = any
/// @returns {Array<Real>} the child elements
function xml_children(_node, _name = "") { return __xml_take_handles(__xml_collect(_node, 0, _name)); }

/// @func xml_nodes(node)
/// @param {Real} node
/// @returns {Array<Real>} all nodes directly inside: elements, texts, CDATA sections, comments, instructions
function xml_nodes(_node) { return __xml_take_handles(__xml_collect(_node, 1, "")); }

/// @func xml_descendants(node, [name])
/// @param {Real} node
/// @param {String} [name] "" = any
/// @returns {Array<Real>} the elements inside, at every depth, in the order of the text
function xml_descendants(_node, _name = "") { return __xml_take_handles(__xml_collect(_node, 2, _name)); }

/// @func xml_attributes(node)
/// @param {Real} node
/// @returns {Array<Real>} the attributes: xml_get_name and xml_get_value read them
function xml_attributes(_node) { return __xml_take_handles(__xml_collect(_node, 3, "")); }

/// @func xml_attribute_names(node)
/// @param {Real} node
/// @returns {Array<String>}
function xml_attribute_names(_node)
{
    var _names = xml_attributes(_node);
    for (var _i = array_length(_names) - 1; _i >= 0; _i--) _names[_i] = xml_get_name(_names[_i]);
    return _names;
}

/// @func xml_foreach(node, function, [name])
/// @desc Calls function(child, index) for the child elements. The function may change or remove them, and stops the loop with `return false;`
/// @param {Real} node
/// @param {Function} function
/// @param {String} [name] "" = any
/// @returns {Real} how many calls there were
function xml_foreach(_node, _function, _name = "")
{
    var _children = xml_children(_node, _name), _calls = 0;
    for (var _i = 0, _n = array_length(_children); _i < _n; _i++)
    {
        if (!xml_exists(_children[_i])) continue; // the function removed it
        _calls++;
        if (_function(_children[_i], _i) == false) break; // no return gives undefined, which isn't false
    }
    return _calls;
}

// ---------------------------------------------------------------------------------------------------------------------
// Texts and attributes
// ---------------------------------------------------------------------------------------------------------------------

/// @func xml_get_text(node, [default])
/// @desc The text directly inside an element, or the value of another node or of an attribute. xml_get_all_text also takes the text of elements inside.
/// @param {Real} node
/// @param {Any} [default] when there is no node or no text
/// @returns {String}
function xml_get_text(_node, _default = "")
{
    var _text = __xml_get_text(_node);
    return _text == "" && _default != "" && !__xml_has_text(_node) ? _default : _text;
}

/// @func xml_get_number(node, [default])
/// @desc The text as a number: 12, -0.5, 1e3. A text with anything else gives the default.
/// @param {Real} node
/// @param {Real} [default]
/// @returns {Real}
function xml_get_number(_node, _default = 0) { return __xml_get_number(_node, _default); }

/// @func xml_get_bool(node, [default])
/// @desc The text as a bool: true, yes, 1 or false, no, 0, with any letters. Others give the default.
/// @param {Real} node
/// @param {Bool} [default]
/// @returns {Bool}
function xml_get_bool(_node, _default = false) { return __xml_get_bool(_node, _default); }

/// @func xml_attribute_get(node, name, [default])
/// @param {Real} node
/// @param {String} name
/// @param {String} [default] when the element doesn't have this attribute
/// @returns {String}
function xml_attribute_get(_node, _name, _default = "") { return __xml_attribute_get(_node, _name, _default); }

/// @func xml_attribute_get_number(node, name, [default])
/// @param {Real} node
/// @param {String} name
/// @param {Real} [default] when the element doesn't have this attribute, or it is no number
/// @returns {Real}
function xml_attribute_get_number(_node, _name, _default = 0) { return __xml_attribute_get_number(_node, _name, _default); }

/// @func xml_attribute_get_bool(node, name, [default])
/// @param {Real} node
/// @param {String} name
/// @param {Bool} [default] when the element doesn't have this attribute, or it is neither true nor false
/// @returns {Bool}
function xml_attribute_get_bool(_node, _name, _default = false) { return __xml_attribute_get_bool(_node, _name, _default); }

/// @func xml_attribute_set(node, name, value)
/// @desc Changes an attribute, or adds it at the end.
/// @param {Real} node
/// @param {String} name
/// @param {Any} value a string, number or bool
/// @returns {Bool}
function xml_attribute_set(_node, _name, _value) { return __xml_attribute_set(_node, _name, __xml_text(_value)); }

/// @func xml_set_text(node, text)
/// @desc Changes the text of an element; elements inside stay. "" removes the text.
/// @param {Real} node
/// @param {Any} text a string, number or bool
/// @returns {Bool}
function xml_set_text(_node, _text) { return __xml_set_text(_node, __xml_text(_text)); }

/// @func xml_set_value(node, value)
/// @desc Changes a text, CDATA section, comment, instruction, doctype or attribute.
/// @param {Real} node
/// @param {Any} value a string, number or bool
/// @returns {Bool}
function xml_set_value(_node, _value) { return __xml_set_value(_node, __xml_text(_value)); }

// ---------------------------------------------------------------------------------------------------------------------
// Adding, copying, moving. `before` is a node beside which the new one goes, 0 = at the end
// ---------------------------------------------------------------------------------------------------------------------

/// @func xml_add(parent, name, [text], [before])
/// @desc Adds an element.
/// @param {Real} parent an element, or a document that has no root element yet
/// @param {String} name
/// @param {Any} [text] a string, number or bool
/// @param {Real} [before]
/// @returns {Real} the element, 0 if it fails
function xml_add(_parent, _name, _text = undefined, _before = 0)
{
    var _node = __xml_add(_parent, XmlType.Element, _name, _before);
    if (_node == 0 || _text == undefined) return _node;
    _text = __xml_text(_text);
    if (_text == "" || __xml_set_text(_node, _text)) return _node;
    var _code = xml_last_error_code(), _message = xml_last_error();
    xml_remove(_node);
    return __xml_fail(_code, _message);
}

/// @func xml_add_text(parent, text, [before])
/// @param {Real} parent
/// @param {Any} text a string, number or bool
/// @param {Real} [before]
/// @returns {Real} the text node, 0 if it fails
function xml_add_text(_parent, _text, _before = 0) { return __xml_add(_parent, XmlType.Text, __xml_text(_text), _before); }

/// @func xml_add_cdata(parent, text, [before])
/// @desc A text that is written as <![CDATA[...]]>: readable when it has many < and &
/// @param {Real} parent
/// @param {Any} text
/// @param {Real} [before]
/// @returns {Real} the CDATA node, 0 if it fails
function xml_add_cdata(_parent, _text, _before = 0) { return __xml_add(_parent, XmlType.CData, __xml_text(_text), _before); }

/// @func xml_add_comment(parent, text, [before])
/// @param {Real} parent
/// @param {Any} text
/// @param {Real} [before]
/// @returns {Real} the comment, 0 if it fails
function xml_add_comment(_parent, _text, _before = 0) { return __xml_add(_parent, XmlType.Comment, __xml_text(_text), _before); }

/// @func xml_add_node(parent, type, [text], [before])
/// @desc Adds a node of any type.
/// @param {Real} parent
/// @param {Real} type an XmlType
/// @param {String} [text] element: its name. Instruction: "name value". Doctype: what follows <!DOCTYPE. Declaration: nothing
/// @param {Real} [before]
/// @returns {Real} the node, 0 if it fails
function xml_add_node(_parent, _type, _text = "", _before = 0) { return __xml_add(_parent, _type, __xml_text(_text), _before); }

/// @func xml_add_xml(parent, xml, [flags], [before])
/// @desc Adds what is written in a string: "<b>bold</b> and more". If the text is wrong, nothing is added.
/// @param {Real} parent
/// @param {String} xml
/// @param {Real} [flags] XmlLoad values, added together
/// @param {Real} [before]
/// @returns {Real} the first node that was added, 0 if it fails
function xml_add_xml(_parent, _xml, _flags = XmlLoad.Default, _before = 0) { return __xml_add_xml(_parent, _xml, _flags, _before); }

/// @func xml_copy(node, parent, [before])
/// @desc Copies a node with everything inside, or an attribute. The parent may be in another document.
/// @param {Real} node
/// @param {Real} parent
/// @param {Real} [before]
/// @returns {Real} the copy, 0 if it fails
function xml_copy(_node, _parent, _before = 0) { return __xml_copy(_node, _parent, _before); }

/// @func xml_move(node, parent, [before])
/// @desc Moves a node with everything inside, or an attribute, also to another document. All its handles stay valid.
/// @param {Real} node
/// @param {Real} parent
/// @param {Real} [before]
/// @returns {Real} the node, 0 if it fails
function xml_move(_node, _parent, _before = 0) { return __xml_move(_node, _parent, _before); }

// ---------------------------------------------------------------------------------------------------------------------
// XPath. A query is a text, or the handle of xml_query_create for one that runs often
// ---------------------------------------------------------------------------------------------------------------------

/// @func xml_select(node, query, [variables])
/// @desc The nodes and attributes an XPath 1.0 query finds: xml_select(_map, "//object[@type = $t]", { t: "enemy" })
/// @param {Real} node where it begins. // and / begin at the document
/// @param {String,Real} query
/// @param {Struct} [variables] values for the $names: strings, numbers, bools, or arrays of nodes
/// @returns {Array<Real>} in the order of the text. Empty if there are none, or if the query is wrong (xml_last_error_code)
function xml_select(_node, _query, _variables = undefined)
{
    _query = __xml_query(_query, _variables);
    return _query == 0 ? [] : __xml_take_handles(__xml_select(_query, _node));
}

/// @func xml_select_first(node, query, [variables])
/// @desc The first one that xml_select would give.
/// @param {Real} node
/// @param {String,Real} query
/// @param {Struct} [variables]
/// @returns {Real} 0 if there is none, or if the query is wrong
function xml_select_first(_node, _query, _variables = undefined)
{
    _query = __xml_query(_query, _variables);
    return _query == 0 ? 0 : __xml_select_first(_query, _node);
}

/// @func xml_evaluate(node, query, [variables])
/// @desc The result of a query of any kind: "count(//enemy)" a number, "string(@name)" a string, "@x > 5" a bool, "//enemy" an array of nodes
/// @param {Real} node
/// @param {String,Real} query
/// @param {Struct} [variables]
/// @returns {Any} undefined if the query is wrong
function xml_evaluate(_node, _query, _variables = undefined)
{
    _query = __xml_query(_query, _variables);
    if (_query == 0) return undefined;
    var _result = undefined;
    switch (__xml_query_type(_query))
    {
        case 1: return __xml_take_handles(__xml_select(_query, _node));
        case 2: _result = __xml_evaluate_number(_query, _node); break;
        case 3: _result = __xml_evaluate_string(_query, _node); break;
        case 4: _result = __xml_evaluate_bool(_query, _node); break;
    }
    return xml_last_error_code() == XmlError.Ok ? _result : undefined;
}

/// @func xml_query_create(xpath, [variables])
/// @desc Reads a query once, so it can run many times. Destroy it with xml_destroy.
/// @param {String} xpath
/// @param {Struct} [variables]
/// @returns {Real} the query, 0 if it is wrong: xml_last_error() says why, xml_error_column() where
function xml_query_create(_xpath, _variables = undefined)
{
    var _query = __xml_query_create(_xpath);
    if (_query == 0 || _variables == undefined || __xml_query_variables(_query, _variables)) return _query;
    return __xml_give_up(_query);
}

/// @func xml_query_set(query, name, value)
/// @desc Gives a variable of a query its value, for all runs from now on.
/// @param {Real} query from xml_query_create
/// @param {String} name without $
/// @param {Any} value a string, number, bool, or an array of nodes
/// @returns {Bool}
function xml_query_set(_query, _name, _value)
{
    if (is_string(_value)) return __xml_query_set_string(_query, _name, _value);
    if (is_bool(_value)) return __xml_query_set_bool(_query, _name, _value);
    if (is_numeric(_value)) return __xml_query_set_number(_query, _name, _value);
    if (!is_array(_value))
    {
        __xml_fail(XmlError.InvalidArgument, $"the value of ${_name} must be a string, number, bool or an array of nodes");
        return false;
    }
    var _n = array_length(_value), _buffer = buffer_create(max(8, _n * 8), buffer_fixed, 8);
    for (var _i = 0; _i < _n; _i++) buffer_write(_buffer, buffer_f64, is_numeric(_value[_i]) ? _value[_i] : -1);
    var _good = __xml_query_set_nodes(_query, _name, _buffer, _n);
    buffer_delete(_buffer);
    return _good;
}

// ---------------------------------------------------------------------------------------------------------------------
// Structs
// ---------------------------------------------------------------------------------------------------------------------

/// @func xml_to_struct(node, [options])
/// @desc An element with everything inside as structs, arrays and strings. <hero level="3"><item>axe</item></hero> becomes { _level: "3", item: "axe" }
/// @param {Real} node a document (then its root element) or an element
/// @param {Struct} [options] prefix: of attributes ("_"). text_key: for the text of elements that also have attributes or elements ("__text").
///        numbers: true = texts that are numbers become numbers. arrays: names of elements that are arrays also when there is only one, or "*" for all
/// @returns {Any} a struct; a string if the element has only text; undefined if it fails
function xml_to_struct(_node, _options = undefined)
{
    var _json = xml_to_json(_node, _options);
    if (_json == "") return undefined;
    var _value = json_parse(_json);
    if (os_browser != browser_not_a_browser) __xml_repair(_value);
    return _value;
}

/// @func xml_to_json(node, [options])
/// @desc Like xml_to_struct, but the JSON text.
/// @param {Real} node
/// @param {Struct} [options]
/// @returns {String} "" if it fails
function xml_to_json(_node, _options = undefined)
{
    var _prefix = "_", _text_key = "__text", _flags = 0, _names = "";
    if (_options != undefined)
    {
        _prefix = __xml_option(_options, "prefix", _prefix);
        _text_key = __xml_option(_options, "text_key", _text_key);
        if (__xml_option(_options, "numbers", false)) _flags = 1;
        _names = __xml_option(_options, "arrays", "");
        if (is_array(_names)) _names = string_join_ext("\n", _names);
    }
    return __xml_to_json(_node, _flags, _prefix, _text_key, _names) < 0 ? "" : __xml_take_string();
}

/// @func xml_from_struct(value, root, [options])
/// @desc The other way round: a new document from a struct. Names that begin with the prefix become attributes, arrays become repeated elements.
/// @param {Any} value a struct, array, string, number or bool
/// @param {String} root name of the root element
/// @param {Struct} [options] prefix, text_key: as in xml_to_struct
/// @returns {Real} the document, 0 if it fails
function xml_from_struct(_value, _root, _options = undefined)
{
    var _document = __xml_create();
    return xml_add_struct(_document, _root, _value, _options) == 0 ? __xml_give_up(_document) : _document;
}

/// @func xml_add_struct(parent, name, value, [options])
/// @desc Like xml_from_struct, but as an element inside another.
/// @param {Real} parent
/// @param {String} name of the element
/// @param {Any} value
/// @param {Struct} [options]
/// @returns {Real} the element, 0 if it fails
function xml_add_struct(_parent, _name, _value, _options = undefined)
{
    var _prefix = "_", _text_key = "__text";
    if (_options != undefined)
    {
        _prefix = __xml_option(_options, "prefix", _prefix);
        _text_key = __xml_option(_options, "text_key", _text_key);
    }
    var _node = __xml_add(_parent, XmlType.Element, _name, 0);
    if (_node == 0) return 0;
    if (__xml_fill(_node, _value, _prefix, _text_key, 0))
    {
        __xml_fail(XmlError.Ok, "");
        return _node;
    }
    var _code = xml_last_error_code(), _message = $"{xml_last_error()} (in {__xml_fill_path()})";
    xml_remove(_node);
    return __xml_fail(_code, _message);
}

/// @func xml_as_array(value)
/// @desc For values of xml_to_struct that are an array only when there are several: an array in any case. undefined gives [].
/// @param {Any} value
/// @returns {Array}
function xml_as_array(_value)
{
    if (is_array(_value)) return _value;
    return _value == undefined ? [] : [_value];
}

// ---------------------------------------------------------------------------------------------------------------------
// For the functions above only
// ---------------------------------------------------------------------------------------------------------------------

/// @ignore Keeps the error of a call that failed while something half finished is destroyed
function __xml_give_up(_handle)
{
    var _code = xml_last_error_code(), _message = xml_last_error();
    xml_destroy(_handle);
    return __xml_fail(_code, _message);
}

/// @ignore GameMaker's string() would cut numbers to two decimals
function __xml_text(_value)
{
    if (is_string(_value)) return _value;
    if (_value == undefined) return "";
    if (is_bool(_value)) return _value ? "true" : "false";
    return is_numeric(_value) ? xml_number_to_string(_value) : string(_value);
}

/// @ignore
function __xml_option(_options, _name, _default) { return variable_struct_exists(_options, _name) ? variable_struct_get(_options, _name) : _default; }

/// @ignore
function __xml_take_buffer(_size)
{
    var _buffer = buffer_create(max(1, _size), buffer_fixed, 1);
    __xml_take(_buffer);
    buffer_set_used_size(_buffer, _size); // the extension's writes don't move it
    return _buffer;
}

/// @ignore
function __xml_take_handles(_count)
{
    if (_count <= 0) return [];
    var _array = array_create(_count), _buffer = buffer_create(_count * 8, buffer_fixed, 8);
    __xml_take(_buffer);
    buffer_set_used_size(_buffer, _count * 8);
    for (var _i = 0; _i < _count; _i++) _array[_i] = buffer_read(_buffer, buffer_f64);
    buffer_delete(_buffer);
    return _array;
}

/// @ignore A query from a text or a handle, with its variables; 0 if something is wrong
function __xml_query(_query, _variables)
{
    if (is_string(_query)) _query = __xml_query_adhoc(_query);
    return _variables == undefined || __xml_query_variables(_query, _variables) ? _query : 0;
}

/// @ignore
function __xml_query_variables(_query, _variables)
{
    var _names = variable_struct_get_names(_variables);
    for (var _i = 0, _n = array_length(_names); _i < _n; _i++)
        if (!xml_query_set(_query, _names[_i], variable_struct_get(_variables, _names[_i]))) return false;
    return true;
}

/// @ignore Puts a value into an element. false: there is an error
function __xml_fill(_node, _value, _prefix, _text_key, _depth)
{
    if (_depth >= 250) return __xml_fill_error(_node, XmlError.TooDeep, "more than 250 structs inside each other, or one that has itself inside");
    if (is_array(_value))
    {
        // an array that has no name of its own
        for (var _i = 0, _n = array_length(_value); _i < _n; _i++)
        {
            var _item = __xml_add(_node, XmlType.Element, "item", 0);
            if (_item == 0) return __xml_fill_error(_node);
            if (!__xml_fill(_item, _value[_i], _prefix, _text_key, _depth + 1)) return false;
        }
        return true;
    }
    if (!is_struct(_value) || is_method(_value))
    {
        if (!__xml_is_simple(_value)) return __xml_fill_error(_node, XmlError.InvalidArgument, $"a value of the type {typeof(_value)} can't be written as XML");
        return __xml_set_text(_node, __xml_text(_value)) || __xml_fill_error(_node);
    }
    var _names = variable_struct_get_names(_value), _long = string_length(_prefix);
    array_sort(_names, true); // their own order isn't the same on every platform
    for (var _i = 0, _n = array_length(_names); _i < _n; _i++)
    {
        var _name = _names[_i], _v = variable_struct_get(_value, _name);
        if (_v == undefined && os_browser != browser_not_a_browser) _v = __xml_field(_value, _name);
        if (_name == _text_key)
        {
            if (!__xml_is_simple(_v)) return __xml_fill_error(_node, XmlError.InvalidArgument, $"{_name} must be a string, number or bool");
            if (_v != undefined && _v != "" && __xml_add(_node, XmlType.Text, __xml_text(_v), xml_first_node(_node)) == 0) return __xml_fill_error(_node);
        }
        else if (_long > 0 && string_starts_with(_name, _prefix))
        {
            if (!__xml_is_simple(_v)) return __xml_fill_error(_node, XmlError.InvalidArgument, $"the attribute {_name} must be a string, number or bool");
            if (_v != undefined && !__xml_attribute_set(_node, string_delete(_name, 1, _long), __xml_text(_v))) return __xml_fill_error(_node);
        }
        else
        {
            var _list = is_array(_v) ? _v : [_v];
            for (var _k = 0, _m = array_length(_list); _k < _m; _k++)
            {
                var _child = __xml_add(_node, XmlType.Element, _name, 0);
                if (_child == 0) return __xml_fill_error(_node);
                if (!__xml_fill(_child, _list[_k], _prefix, _text_key, _depth + 1)) return false;
            }
        }
    }
    return true;
}

/// @ignore In browsers, json_parse stores fields with the name of some built-in variables (layer, depth, speed, visible...) where
/// struct_get, struct_exists and the dot don't look. struct_foreach finds them
function __xml_field(_struct, _name)
{
    var _search = { wanted: _name, found: undefined };
    struct_foreach(_struct, method(_search, function(_n, _v) { if (_n == wanted) found = _v; }));
    return _search.found;
}

/// @ignore Stores such fields again, so that they can be read by name. The value comes from json_parse: at most 127 levels
function __xml_repair(_value)
{
    if (is_array(_value))
    {
        for (var _i = 0, _n = array_length(_value); _i < _n; _i++) __xml_repair(_value[_i]);
        return;
    }
    if (!is_struct(_value)) return;
    var _names = variable_struct_get_names(_value);
    for (var _i = 0, _n = array_length(_names); _i < _n; _i++)
    {
        var _name = _names[_i], _v = variable_struct_get(_value, _name);
        if (_v == undefined)
        {
            _v = __xml_field(_value, _name);
            variable_struct_remove(_value, _name);
            variable_struct_set(_value, _name, _v);
        }
        __xml_repair(_v);
    }
}

/// @ignore
function __xml_is_simple(_value) { return is_string(_value) || is_numeric(_value) || is_bool(_value) || _value == undefined; }

/// @ignore Remembers where in the struct the error happened
function __xml_fill_error(_node, _code = undefined, _message = "")
{
    if (_code == undefined) { _code = xml_last_error_code(); _message = xml_last_error(); }
    __xml_fill_path(xml_get_path(_node));
    __xml_fail(_code, _message);
    return false;
}

/// @ignore
function __xml_fill_path(_set = undefined)
{
    static _path = "";
    if (_set != undefined) _path = _set;
    return _path;
}
