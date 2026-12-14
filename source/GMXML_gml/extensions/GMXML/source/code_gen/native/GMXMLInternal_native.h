// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class XmlError : std::int32_t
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
    };

    enum class XmlType : std::int32_t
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
    };

    enum class XmlLoad : std::int32_t
    {
        Default = 0,
        KeepWhitespace = 1,
        TrimText = 2,
        DropComments = 4,
        Fragment = 8
    };

    enum class XmlFormat : std::int32_t
    {
        Default = 0,
        Raw = 1,
        NoDeclaration = 2,
        NoEmptyTags = 4,
        AttributesOnLines = 8,
        SingleQuotes = 16,
        DropControlCharacters = 32,
        ByteOrderMark = 64
    };

    enum class XmlEncoding : std::int32_t
    {
        Auto = 0,
        UTF8 = 1,
        UTF16LE = 2,
        UTF16BE = 3,
        UTF32LE = 4,
        UTF32BE = 5,
        Latin1 = 6,
        Windows1252 = 7
    };

}


namespace gm_structs
{
    struct XmlInfo;

    struct XmlInfo
    {
        double documents;
        double queries;
        double handles;
        double bytes;
        double peak_bytes;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::XmlInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::XmlInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.documents);
        gm::wire::codec::writeValue(_buf, obj.queries);
        gm::wire::codec::writeValue(_buf, obj.handles);
        gm::wire::codec::writeValue(_buf, obj.bytes);
        gm::wire::codec::writeValue(_buf, obj.peak_bytes);
    }

    template<>
    inline gm_structs::XmlInfo readValue<gm_structs::XmlInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::XmlInfo obj;
        obj.documents = gm::wire::codec::readValue<double>(_buf);
        obj.queries = gm::wire::codec::readValue<double>(_buf);
        obj.handles = gm::wire::codec::readValue<double>(_buf);
        obj.bytes = gm::wire::codec::readValue<double>(_buf);
        obj.peak_bytes = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::XmlInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

}

std::string xml_get_version();
bool xml_is_ready();
std::int32_t xml_last_error_code();
std::string xml_last_error();
std::int32_t xml_error_line();
std::int32_t xml_error_column();
bool xml_set_limits(std::int32_t max_depth, double max_megabytes);
std::optional<gm_structs::XmlInfo> xml_get_info();
void xml_shutdown();
double __xml_fail(std::int32_t code, std::string_view message);
double __xml_take(gm::wire::GMBuffer buffer);
std::string __xml_take_string();
std::string xml_number_to_string(double value);
double __xml_create();
double __xml_load_string(std::string_view text, std::int32_t flags);
double __xml_load_buffer(gm::wire::GMBuffer buffer, double offset, double size, std::int32_t encoding, std::int32_t flags, std::string_view source);
double xml_clone(double document);
bool xml_destroy(double handle);
bool xml_exists(double handle);
double __xml_save(double node, std::int32_t format, std::int32_t encoding, std::string_view indent);
std::int32_t xml_get_type(double node);
std::string xml_get_name(double node);
std::string xml_get_value(double node);
bool __xml_has_text(double node);
std::string __xml_get_text(double node);
std::string xml_get_all_text(double node);
double __xml_get_number(double node, double fallback);
bool __xml_get_bool(double node, bool fallback);
std::string xml_get_path(double node);
std::int32_t xml_get_line(double node);
std::int32_t xml_get_depth(double node);
double xml_root(double node);
double xml_document(double node);
double xml_parent(double node);
double __xml_first_child(double node, std::string_view name);
double __xml_last_child(double node, std::string_view name);
double __xml_next(double node, std::string_view name);
double __xml_previous(double node, std::string_view name);
double __xml_child(double node, std::string_view name, std::int32_t index);
std::int32_t __xml_child_count(double node, std::string_view name);
double xml_first_node(double node);
double xml_last_node(double node);
double xml_next_node(double node);
double xml_previous_node(double node);
double __xml_collect(double node, std::int32_t what, std::string_view name);
bool xml_attribute_exists(double node, std::string_view name);
std::int32_t xml_attribute_count(double node);
double xml_attribute_first(double node);
double xml_attribute_find(double node, std::string_view name);
std::string __xml_attribute_get(double node, std::string_view name, std::string_view fallback);
double __xml_attribute_get_number(double node, std::string_view name, double fallback);
bool __xml_attribute_get_bool(double node, std::string_view name, bool fallback);
bool __xml_attribute_set(double node, std::string_view name, std::string_view value);
bool xml_attribute_remove(double node, std::string_view name);
bool xml_attribute_clear(double node);
bool xml_set_name(double node, std::string_view name);
bool __xml_set_value(double node, std::string_view value);
bool __xml_set_text(double node, std::string_view text);
double __xml_add(double parent, std::int32_t type, std::string_view text, double before);
double __xml_add_xml(double parent, std::string_view text, std::int32_t flags, double before);
double __xml_copy(double node, double parent, double before);
double __xml_move(double node, double parent, double before);
bool xml_remove(double node);
bool xml_clear(double node);
double __xml_query_create(std::string_view xpath);
double __xml_query_adhoc(std::string_view xpath);
bool __xml_query_set_string(double query, std::string_view name, std::string_view value);
bool __xml_query_set_number(double query, std::string_view name, double value);
bool __xml_query_set_bool(double query, std::string_view name, bool value);
bool __xml_query_set_nodes(double query, std::string_view name, gm::wire::GMBuffer buffer, double count);
double __xml_select(double query, double node);
double __xml_select_first(double query, double node);
std::int32_t __xml_query_type(double query);
double __xml_evaluate_number(double query, double node);
std::string __xml_evaluate_string(double query, double node);
bool __xml_evaluate_bool(double query, double node);
double __xml_to_json(double node, std::int32_t flags, std::string_view prefix, std::string_view text_key, std::string_view arrays);
