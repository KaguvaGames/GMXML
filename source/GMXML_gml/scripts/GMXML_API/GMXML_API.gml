// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum XmlError
{
    Ok = 0,
    Nothing = -1,
    InvalidHandle = -2,
    WrongType = -3,
    InvalidArgument = -4,
    OutOfMemory = -5,
    ParseFailed = -6,
    TooDeep = -7,
    BadEncoding = -8,
    BadQuery = -9,
    NotAllowed = -10,
    FileNotFound = -11,
    FileFailed = -12,
    NotReady = -13
}

enum XmlType
{
    None = 0,
    Document = 1,
    Element = 2,
    Text = 3,
    CData = 4,
    Comment = 5,
    Instruction = 6,
    Declaration = 7,
    Doctype = 8,
    Attribute = 9
}

enum XmlLoad
{
    Default = 0,
    KeepWhitespace = 1,
    TrimText = 2,
    DropComments = 4,
    Fragment = 8
}

enum XmlFormat
{
    Default = 0,
    Raw = 1,
    NoDeclaration = 2,
    NoEmptyTags = 4,
    AttributesOnLines = 8,
    SingleQuotes = 16,
    DropControlCharacters = 32,
    ByteOrderMark = 64
}

enum XmlEncoding
{
    Auto = 0,
    UTF8 = 1,
    UTF16LE = 2,
    UTF16BE = 3,
    UTF32LE = 4,
    UTF32BE = 5,
    Latin1 = 6,
    Windows1252 = 7
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.XmlInfo}
 */
function XmlInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 4171480102;

    self.documents = undefined;
    self.queries = undefined;
    self.handles = undefined;
    self.bytes = undefined;
    self.peak_bytes = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __XmlInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.XmlInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __XmlInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: documents, type: Float64
        if (!is_numeric(self.documents)) show_error($"{_where} :: self.documents expected number", true);
        buffer_write(_buffer, buffer_f64, self.documents);

        // field: queries, type: Float64
        if (!is_numeric(self.queries)) show_error($"{_where} :: self.queries expected number", true);
        buffer_write(_buffer, buffer_f64, self.queries);

        // field: handles, type: Float64
        if (!is_numeric(self.handles)) show_error($"{_where} :: self.handles expected number", true);
        buffer_write(_buffer, buffer_f64, self.handles);

        // field: bytes, type: Float64
        if (!is_numeric(self.bytes)) show_error($"{_where} :: self.bytes expected number", true);
        buffer_write(_buffer, buffer_f64, self.bytes);

        // field: peak_bytes, type: Float64
        if (!is_numeric(self.peak_bytes)) show_error($"{_where} :: self.peak_bytes expected number", true);
        buffer_write(_buffer, buffer_f64, self.peak_bytes);

    }
}

/**
 * @func __XmlInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.XmlInfo}
 * @ignore
 */
function __XmlInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new XmlInfo();
    with (_inst)
    {
        // field: documents, type: Float64
        self.documents = buffer_read(_buffer, buffer_f64);

        // field: queries, type: Float64
        self.queries = buffer_read(_buffer, buffer_f64);

        // field: handles, type: Float64
        self.handles = buffer_read(_buffer, buffer_f64);

        // field: bytes, type: Float64
        self.bytes = buffer_read(_buffer, buffer_f64);

        // field: peak_bytes, type: Float64
        self.peak_bytes = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function xml_get_version (no wrapper is required)


// Skipping function xml_is_ready (no wrapper is required)


// Skipping function xml_last_error_code (no wrapper is required)


// Skipping function xml_last_error (no wrapper is required)


// Skipping function xml_error_line (no wrapper is required)


// Skipping function xml_error_column (no wrapper is required)


// Skipping function xml_set_limits (no wrapper is required)


/**
 * @returns {Struct.XmlInfo}
 */
function xml_get_info()
{
    var __available__ = __GMXML_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __xml_get_info(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __XmlInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function xml_shutdown (no wrapper is required)


// Skipping function __xml_fail (no wrapper is required)


/**
 * @param {Id.Buffer} _buffer
 * @returns {Real}
 */
function __xml_take(_buffer)
{
    var __available__ = __GMXML_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMXML_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    var __return_value__ = ____xml_take(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function __xml_take_string (no wrapper is required)


// Skipping function xml_number_to_string (no wrapper is required)


// Skipping function __xml_create (no wrapper is required)


// Skipping function __xml_load_string (no wrapper is required)


/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Real} _encoding
 * @param {Real} _flags
 * @param {String} _source
 * @returns {Real}
 */
function __xml_load_buffer(_buffer, _offset, _size, _encoding, _flags, _source)
{
    var __available__ = __GMXML_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMXML_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    // param: _encoding, type: Int32
    if (!is_numeric(_encoding)) show_error($"{_GMFUNCTION_} :: _encoding expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _encoding);

    // param: _flags, type: Int32
    if (!is_numeric(_flags)) show_error($"{_GMFUNCTION_} :: _flags expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _flags);

    // param: _source, type: String
    if (!is_string(_source)) show_error($"{_GMFUNCTION_} :: _source expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_source));
    buffer_write(__args_buffer__, buffer_string, _source);

    var __return_value__ = ____xml_load_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function xml_clone (no wrapper is required)


// Skipping function xml_destroy (no wrapper is required)


// Skipping function xml_exists (no wrapper is required)


// Skipping function __xml_save (no wrapper is required)


// Skipping function xml_get_type (no wrapper is required)


// Skipping function xml_get_name (no wrapper is required)


// Skipping function xml_get_value (no wrapper is required)


// Skipping function __xml_has_text (no wrapper is required)


// Skipping function __xml_get_text (no wrapper is required)


// Skipping function xml_get_all_text (no wrapper is required)


// Skipping function __xml_get_number (no wrapper is required)


// Skipping function __xml_get_bool (no wrapper is required)


// Skipping function xml_get_path (no wrapper is required)


// Skipping function xml_get_line (no wrapper is required)


// Skipping function xml_get_depth (no wrapper is required)


// Skipping function xml_root (no wrapper is required)


// Skipping function xml_document (no wrapper is required)


// Skipping function xml_parent (no wrapper is required)


// Skipping function __xml_first_child (no wrapper is required)


// Skipping function __xml_last_child (no wrapper is required)


// Skipping function __xml_next (no wrapper is required)


// Skipping function __xml_previous (no wrapper is required)


// Skipping function __xml_child (no wrapper is required)


// Skipping function __xml_child_count (no wrapper is required)


// Skipping function xml_first_node (no wrapper is required)


// Skipping function xml_last_node (no wrapper is required)


// Skipping function xml_next_node (no wrapper is required)


// Skipping function xml_previous_node (no wrapper is required)


// Skipping function __xml_collect (no wrapper is required)


// Skipping function xml_attribute_exists (no wrapper is required)


// Skipping function xml_attribute_count (no wrapper is required)


// Skipping function xml_attribute_first (no wrapper is required)


// Skipping function xml_attribute_find (no wrapper is required)


// Skipping function __xml_attribute_get (no wrapper is required)


// Skipping function __xml_attribute_get_number (no wrapper is required)


// Skipping function __xml_attribute_get_bool (no wrapper is required)


// Skipping function __xml_attribute_set (no wrapper is required)


// Skipping function xml_attribute_remove (no wrapper is required)


// Skipping function xml_attribute_clear (no wrapper is required)


// Skipping function xml_set_name (no wrapper is required)


// Skipping function __xml_set_value (no wrapper is required)


// Skipping function __xml_set_text (no wrapper is required)


// Skipping function __xml_add (no wrapper is required)


// Skipping function __xml_add_xml (no wrapper is required)


// Skipping function __xml_copy (no wrapper is required)


// Skipping function __xml_move (no wrapper is required)


// Skipping function xml_remove (no wrapper is required)


// Skipping function xml_clear (no wrapper is required)


// Skipping function __xml_query_create (no wrapper is required)


// Skipping function __xml_query_adhoc (no wrapper is required)


// Skipping function __xml_query_set_string (no wrapper is required)


// Skipping function __xml_query_set_number (no wrapper is required)


// Skipping function __xml_query_set_bool (no wrapper is required)


/**
 * @param {Real} _query
 * @param {String} _name
 * @param {Id.Buffer} _buffer
 * @param {Real} _count
 * @returns {Bool}
 */
function __xml_query_set_nodes(_query, _name, _buffer, _count)
{
    var __available__ = __GMXML_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _query, type: Float64
    if (!is_numeric(_query)) show_error($"{_GMFUNCTION_} :: _query expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _query);

    // param: _name, type: String
    if (!is_string(_name)) show_error($"{_GMFUNCTION_} :: _name expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_name));
    buffer_write(__args_buffer__, buffer_string, _name);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMXML_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _count, type: Float64
    if (!is_numeric(_count)) show_error($"{_GMFUNCTION_} :: _count expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _count);

    var __return_value__ = ____xml_query_set_nodes(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return bool(__return_value__);
}

// Skipping function __xml_select (no wrapper is required)


// Skipping function __xml_select_first (no wrapper is required)


// Skipping function __xml_query_type (no wrapper is required)


// Skipping function __xml_evaluate_number (no wrapper is required)


// Skipping function __xml_evaluate_string (no wrapper is required)


// Skipping function __xml_evaluate_bool (no wrapper is required)


/**
 * @param {Real} _node
 * @param {Real} _flags
 * @param {String} _prefix
 * @param {String} _text_key
 * @param {String} _arrays
 * @returns {Real}
 */
function __xml_to_json(_node, _flags, _prefix, _text_key, _arrays)
{
    var __available__ = __GMXML_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _node, type: Float64
    if (!is_numeric(_node)) show_error($"{_GMFUNCTION_} :: _node expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _node);

    // param: _flags, type: Int32
    if (!is_numeric(_flags)) show_error($"{_GMFUNCTION_} :: _flags expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _flags);

    // param: _prefix, type: String
    if (!is_string(_prefix)) show_error($"{_GMFUNCTION_} :: _prefix expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_prefix));
    buffer_write(__args_buffer__, buffer_string, _prefix);

    // param: _text_key, type: String
    if (!is_string(_text_key)) show_error($"{_GMFUNCTION_} :: _text_key expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_text_key));
    buffer_write(__args_buffer__, buffer_string, _text_key);

    // param: _arrays, type: String
    if (!is_string(_arrays)) show_error($"{_GMFUNCTION_} :: _arrays expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_arrays));
    buffer_write(__args_buffer__, buffer_string, _arrays);

    var __return_value__ = ____xml_to_json(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/// @ignore
function __GMXML_get_decoders()
{
    static __decoders__ = [
        __XmlInfo_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMXML_is_available()
{
    static __available__ = extension_exists("GMXML");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export XmlError, XmlType, XmlLoad, XmlFormat, XmlEncoding, XmlInfo, xml_get_info, __xml_take, __xml_load_buffer, __xml_query_set_nodes, __xml_to_json
