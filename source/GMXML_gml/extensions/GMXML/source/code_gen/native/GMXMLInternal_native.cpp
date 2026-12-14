// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMXMLInternal_native.h"
#include "GMXMLInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMXML_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__xml_get_version()
{
    static std::string __result;
    __result = xml_get_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__xml_is_ready()
{
    auto&& __result = xml_is_ready();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__xml_last_error_code()
{
    auto&& __result = xml_last_error_code();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__xml_last_error()
{
    static std::string __result;
    __result = xml_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__xml_error_line()
{
    auto&& __result = xml_error_line();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__xml_error_column()
{
    auto&& __result = xml_error_column();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__xml_set_limits(double max_depth, double max_megabytes)
{
    auto&& __result = xml_set_limits(static_cast<std::int32_t>(max_depth), static_cast<double>(max_megabytes));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__xml_get_info(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = xml_get_info();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct XmlInfo>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__xml_shutdown()
{
    xml_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE____xml_fail(double code, char* message)
{
    auto&& __result = __xml_fail(static_cast<std::int32_t>(code), message);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_take(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    auto&& __result = __xml_take(buffer);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE____xml_take_string()
{
    static std::string __result;
    __result = __xml_take_string();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__xml_number_to_string(double value)
{
    static std::string __result;
    __result = xml_number_to_string(static_cast<double>(value));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____xml_create()
{
    auto&& __result = __xml_create();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_load_string(char* text, double flags)
{
    auto&& __result = __xml_load_string(text, static_cast<std::int32_t>(flags));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_load_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    // field: encoding, type: Int32
    std::int32_t encoding = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: flags, type: Int32
    std::int32_t flags = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: source, type: String
    std::string_view source = gm::wire::codec::readValue<std::string_view>(__br);

    auto&& __result = __xml_load_buffer(buffer, offset, size, encoding, flags, source);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__xml_clone(double document)
{
    auto&& __result = xml_clone(static_cast<double>(document));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__xml_destroy(double handle)
{
    auto&& __result = xml_destroy(static_cast<double>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__xml_exists(double handle)
{
    auto&& __result = xml_exists(static_cast<double>(handle));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_save(double node, double format, double encoding, char* indent)
{
    auto&& __result = __xml_save(static_cast<double>(node), static_cast<std::int32_t>(format), static_cast<std::int32_t>(encoding), indent);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__xml_get_type(double node)
{
    auto&& __result = xml_get_type(static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__xml_get_name(double node)
{
    static std::string __result;
    __result = xml_get_name(static_cast<double>(node));
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__xml_get_value(double node)
{
    static std::string __result;
    __result = xml_get_value(static_cast<double>(node));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____xml_has_text(double node)
{
    auto&& __result = __xml_has_text(static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE____xml_get_text(double node)
{
    static std::string __result;
    __result = __xml_get_text(static_cast<double>(node));
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__xml_get_all_text(double node)
{
    static std::string __result;
    __result = xml_get_all_text(static_cast<double>(node));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____xml_get_number(double node, double fallback)
{
    auto&& __result = __xml_get_number(static_cast<double>(node), static_cast<double>(fallback));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_get_bool(double node, double fallback)
{
    auto&& __result = __xml_get_bool(static_cast<double>(node), static_cast<bool>(fallback));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__xml_get_path(double node)
{
    static std::string __result;
    __result = xml_get_path(static_cast<double>(node));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__xml_get_line(double node)
{
    auto&& __result = xml_get_line(static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__xml_get_depth(double node)
{
    auto&& __result = xml_get_depth(static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__xml_root(double node)
{
    auto&& __result = xml_root(static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__xml_document(double node)
{
    auto&& __result = xml_document(static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__xml_parent(double node)
{
    auto&& __result = xml_parent(static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_first_child(double node, char* name)
{
    auto&& __result = __xml_first_child(static_cast<double>(node), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_last_child(double node, char* name)
{
    auto&& __result = __xml_last_child(static_cast<double>(node), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_next(double node, char* name)
{
    auto&& __result = __xml_next(static_cast<double>(node), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_previous(double node, char* name)
{
    auto&& __result = __xml_previous(static_cast<double>(node), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_child(double node, char* name, double index)
{
    auto&& __result = __xml_child(static_cast<double>(node), name, static_cast<std::int32_t>(index));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_child_count(double node, char* name)
{
    auto&& __result = __xml_child_count(static_cast<double>(node), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__xml_first_node(double node)
{
    auto&& __result = xml_first_node(static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__xml_last_node(double node)
{
    auto&& __result = xml_last_node(static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__xml_next_node(double node)
{
    auto&& __result = xml_next_node(static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__xml_previous_node(double node)
{
    auto&& __result = xml_previous_node(static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_collect(double node, double what, char* name)
{
    auto&& __result = __xml_collect(static_cast<double>(node), static_cast<std::int32_t>(what), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__xml_attribute_exists(double node, char* name)
{
    auto&& __result = xml_attribute_exists(static_cast<double>(node), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__xml_attribute_count(double node)
{
    auto&& __result = xml_attribute_count(static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__xml_attribute_first(double node)
{
    auto&& __result = xml_attribute_first(static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__xml_attribute_find(double node, char* name)
{
    auto&& __result = xml_attribute_find(static_cast<double>(node), name);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE____xml_attribute_get(double node, char* name, char* fallback)
{
    static std::string __result;
    __result = __xml_attribute_get(static_cast<double>(node), name, fallback);
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____xml_attribute_get_number(double node, char* name, double fallback)
{
    auto&& __result = __xml_attribute_get_number(static_cast<double>(node), name, static_cast<double>(fallback));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_attribute_get_bool(double node, char* name, double fallback)
{
    auto&& __result = __xml_attribute_get_bool(static_cast<double>(node), name, static_cast<bool>(fallback));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_attribute_set(double node, char* name, char* value)
{
    auto&& __result = __xml_attribute_set(static_cast<double>(node), name, value);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__xml_attribute_remove(double node, char* name)
{
    auto&& __result = xml_attribute_remove(static_cast<double>(node), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__xml_attribute_clear(double node)
{
    auto&& __result = xml_attribute_clear(static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__xml_set_name(double node, char* name)
{
    auto&& __result = xml_set_name(static_cast<double>(node), name);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_set_value(double node, char* value)
{
    auto&& __result = __xml_set_value(static_cast<double>(node), value);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_set_text(double node, char* text)
{
    auto&& __result = __xml_set_text(static_cast<double>(node), text);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_add(double parent, double type, char* text, double before)
{
    auto&& __result = __xml_add(static_cast<double>(parent), static_cast<std::int32_t>(type), text, static_cast<double>(before));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_add_xml(double parent, char* text, double flags, double before)
{
    auto&& __result = __xml_add_xml(static_cast<double>(parent), text, static_cast<std::int32_t>(flags), static_cast<double>(before));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_copy(double node, double parent, double before)
{
    auto&& __result = __xml_copy(static_cast<double>(node), static_cast<double>(parent), static_cast<double>(before));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_move(double node, double parent, double before)
{
    auto&& __result = __xml_move(static_cast<double>(node), static_cast<double>(parent), static_cast<double>(before));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__xml_remove(double node)
{
    auto&& __result = xml_remove(static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__xml_clear(double node)
{
    auto&& __result = xml_clear(static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_query_create(char* xpath)
{
    auto&& __result = __xml_query_create(xpath);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_query_adhoc(char* xpath)
{
    auto&& __result = __xml_query_adhoc(xpath);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_query_set_string(double query, char* name, char* value)
{
    auto&& __result = __xml_query_set_string(static_cast<double>(query), name, value);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_query_set_number(double query, char* name, double value)
{
    auto&& __result = __xml_query_set_number(static_cast<double>(query), name, static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_query_set_bool(double query, char* name, double value)
{
    auto&& __result = __xml_query_set_bool(static_cast<double>(query), name, static_cast<bool>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_query_set_nodes(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: query, type: Float64
    double query = gm::wire::codec::readValue<double>(__br);

    // field: name, type: String
    std::string_view name = gm::wire::codec::readValue<std::string_view>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: count, type: Float64
    double count = gm::wire::codec::readValue<double>(__br);

    auto&& __result = __xml_query_set_nodes(query, name, buffer, count);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_select(double query, double node)
{
    auto&& __result = __xml_select(static_cast<double>(query), static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_select_first(double query, double node)
{
    auto&& __result = __xml_select_first(static_cast<double>(query), static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_query_type(double query)
{
    auto&& __result = __xml_query_type(static_cast<double>(query));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_evaluate_number(double query, double node)
{
    auto&& __result = __xml_evaluate_number(static_cast<double>(query), static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE____xml_evaluate_string(double query, double node)
{
    static std::string __result;
    __result = __xml_evaluate_string(static_cast<double>(query), static_cast<double>(node));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE____xml_evaluate_bool(double query, double node)
{
    auto&& __result = __xml_evaluate_bool(static_cast<double>(query), static_cast<double>(node));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE____xml_to_json(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: node, type: Float64
    double node = gm::wire::codec::readValue<double>(__br);

    // field: flags, type: Int32
    std::int32_t flags = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: prefix, type: String
    std::string_view prefix = gm::wire::codec::readValue<std::string_view>(__br);

    // field: text_key, type: String
    std::string_view text_key = gm::wire::codec::readValue<std::string_view>(__br);

    // field: arrays, type: String
    std::string_view arrays = gm::wire::codec::readValue<std::string_view>(__br);

    auto&& __result = __xml_to_json(node, flags, prefix, text_key, arrays);
    return static_cast<double>(__result);
}

