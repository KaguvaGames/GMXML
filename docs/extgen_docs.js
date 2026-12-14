/**
 * @function_partial xml_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial xml_is_ready
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial xml_last_error_code
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial xml_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial xml_error_line
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial xml_error_column
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial xml_set_limits
 * @param {Real} max_depth
 * @param {Real} max_megabytes
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial xml_get_info
 * @returns {Struct.XmlInfo}
 * @function_end
 */

/**
 * @function_partial xml_shutdown
 * @function_end
 */

/**
 * @function_partial __xml_fail
 * @param {Real} code
 * @param {String} message
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __xml_take
 * @param {Buffer} buffer
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __xml_take_string
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial xml_number_to_string
 * @param {Real} value
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial __xml_create
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __xml_load_string
 * @param {String} text
 * @param {Real} flags
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __xml_load_buffer
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @param {Real} encoding
 * @param {Real} flags
 * @param {String} source
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial xml_clone
 * @param {Real} document
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial xml_destroy
 * @param {Real} handle
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial xml_exists
 * @param {Real} handle
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial __xml_save
 * @param {Real} node
 * @param {Real} format
 * @param {Real} encoding
 * @param {String} indent
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial xml_get_type
 * @param {Real} node
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial xml_get_name
 * @param {Real} node
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial xml_get_value
 * @param {Real} node
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial __xml_has_text
 * @param {Real} node
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial __xml_get_text
 * @param {Real} node
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial xml_get_all_text
 * @param {Real} node
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial __xml_get_number
 * @param {Real} node
 * @param {Real} fallback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __xml_get_bool
 * @param {Real} node
 * @param {Bool} fallback
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial xml_get_path
 * @param {Real} node
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial xml_get_line
 * @param {Real} node
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial xml_get_depth
 * @param {Real} node
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial xml_root
 * @param {Real} node
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial xml_document
 * @param {Real} node
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial xml_parent
 * @param {Real} node
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __xml_first_child
 * @param {Real} node
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __xml_last_child
 * @param {Real} node
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __xml_next
 * @param {Real} node
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __xml_previous
 * @param {Real} node
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __xml_child
 * @param {Real} node
 * @param {String} name
 * @param {Real} index
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __xml_child_count
 * @param {Real} node
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial xml_first_node
 * @param {Real} node
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial xml_last_node
 * @param {Real} node
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial xml_next_node
 * @param {Real} node
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial xml_previous_node
 * @param {Real} node
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __xml_collect
 * @param {Real} node
 * @param {Real} what
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial xml_attribute_exists
 * @param {Real} node
 * @param {String} name
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial xml_attribute_count
 * @param {Real} node
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial xml_attribute_first
 * @param {Real} node
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial xml_attribute_find
 * @param {Real} node
 * @param {String} name
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __xml_attribute_get
 * @param {Real} node
 * @param {String} name
 * @param {String} fallback
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial __xml_attribute_get_number
 * @param {Real} node
 * @param {String} name
 * @param {Real} fallback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __xml_attribute_get_bool
 * @param {Real} node
 * @param {String} name
 * @param {Bool} fallback
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial __xml_attribute_set
 * @param {Real} node
 * @param {String} name
 * @param {String} value
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial xml_attribute_remove
 * @param {Real} node
 * @param {String} name
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial xml_attribute_clear
 * @param {Real} node
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial xml_set_name
 * @param {Real} node
 * @param {String} name
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial __xml_set_value
 * @param {Real} node
 * @param {String} value
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial __xml_set_text
 * @param {Real} node
 * @param {String} text
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial __xml_add
 * @param {Real} parent
 * @param {Real} type
 * @param {String} text
 * @param {Real} before
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __xml_add_xml
 * @param {Real} parent
 * @param {String} text
 * @param {Real} flags
 * @param {Real} before
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __xml_copy
 * @param {Real} node
 * @param {Real} parent
 * @param {Real} before
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __xml_move
 * @param {Real} node
 * @param {Real} parent
 * @param {Real} before
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial xml_remove
 * @param {Real} node
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial xml_clear
 * @param {Real} node
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial __xml_query_create
 * @param {String} xpath
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __xml_query_adhoc
 * @param {String} xpath
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __xml_query_set_string
 * @param {Real} query
 * @param {String} name
 * @param {String} value
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial __xml_query_set_number
 * @param {Real} query
 * @param {String} name
 * @param {Real} value
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial __xml_query_set_bool
 * @param {Real} query
 * @param {String} name
 * @param {Bool} value
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial __xml_query_set_nodes
 * @param {Real} query
 * @param {String} name
 * @param {Buffer} buffer
 * @param {Real} count
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial __xml_select
 * @param {Real} query
 * @param {Real} node
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __xml_select_first
 * @param {Real} query
 * @param {Real} node
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __xml_query_type
 * @param {Real} query
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __xml_evaluate_number
 * @param {Real} query
 * @param {Real} node
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial __xml_evaluate_string
 * @param {Real} query
 * @param {Real} node
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial __xml_evaluate_bool
 * @param {Real} query
 * @param {Real} node
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial __xml_to_json
 * @param {Real} node
 * @param {Real} flags
 * @param {String} prefix
 * @param {String} text_key
 * @param {String} arrays
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial XmlInfo
 * @member {Real} documents
 * @member {Real} queries
 * @member {Real} handles
 * @member {Real} bytes
 * @member {Real} peak_bytes
 * @struct_end
 */

/**
 * @enum_partial XmlError
 * @member Ok
 * @member Nothing
 * @member InvalidHandle
 * @member WrongType
 * @member InvalidArgument
 * @member OutOfMemory
 * @member ParseFailed
 * @member TooDeep
 * @member BadEncoding
 * @member BadQuery
 * @member NotAllowed
 * @member FileNotFound
 * @member FileFailed
 * @member NotReady
 * @enum_end
 */

/**
 * @enum_partial XmlType
 * @member None
 * @member Document
 * @member Element
 * @member Text
 * @member CData
 * @member Comment
 * @member Instruction
 * @member Declaration
 * @member Doctype
 * @member Attribute
 * @enum_end
 */

/**
 * @enum_partial XmlLoad
 * @member Default
 * @member KeepWhitespace
 * @member TrimText
 * @member DropComments
 * @member Fragment
 * @enum_end
 */

/**
 * @enum_partial XmlFormat
 * @member Default
 * @member Raw
 * @member NoDeclaration
 * @member NoEmptyTags
 * @member AttributesOnLines
 * @member SingleQuotes
 * @member DropControlCharacters
 * @member ByteOrderMark
 * @enum_end
 */

/**
 * @enum_partial XmlEncoding
 * @member Auto
 * @member UTF8
 * @member UTF16LE
 * @member UTF16BE
 * @member UTF32LE
 * @member UTF32BE
 * @member Latin1
 * @member Windows1252
 * @enum_end
 */

