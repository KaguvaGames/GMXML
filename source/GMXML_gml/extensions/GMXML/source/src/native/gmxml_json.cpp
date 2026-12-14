// An element as JSON, from which GameMaker's json_parse makes structs. The README describes the result
#include "gmxml_state.h"

#include <algorithm>
#include <unordered_map>
#include <unordered_set>

namespace gmxml
{
namespace
{

struct Options
{
    bool numbers = false;
    bool allArrays = false; // "*"
    std::string prefix, textKey;
    mutable int depth = 0;
    mutable bool deep = false;             // the JSON has too many levels
    std::unordered_set<std::string> arrays; // elements with these names are always arrays
};

void putString(std::string_view s, std::string& out)
{
    static const char* const digits = "0123456789abcdef";
    out += '"';
    for (const char c : s)
    {
        if (c == '"' || c == '\\')
        {
            out += '\\';
            out += c;
        }
        else if (static_cast<std::uint8_t>(c) < 0x20)
        {
            out += "\\u00";
            out += digits[c >> 4];
            out += digits[c & 15];
        }
        else
            out += c;
    }
    out += '"';
}

void putValue(std::string_view s, const Options& o, std::string& out)
{
    double v = 0;
    if (o.numbers && toNumber(s, v) && v - v == 0)
    {
        std::string_view d = trimmed(s);
        if (d[0] == '-' || d[0] == '+')
            d.remove_prefix(1);
        if (d.size() < 2 || d[0] != '0' || d[1] < '0' || d[1] > '9') // 007 is a name rather than a number
        {
            out += numberText(v);
            return;
        }
    }
    putString(s, out);
}

void putKey(std::string_view key, bool& first, std::string& out)
{
    if (!first)
        out += ',';
    first = false;
    putString(key, out);
    out += ':';
}

void putElement(const pugi::xml_node& n, const Options& o, std::string& out);

// Children with the same name become one array
void putChildren(const pugi::xml_node& n, const Options& o, bool first, std::string& out)
{
    std::vector<std::vector<pugi::xml_node>> groups;
    std::unordered_map<std::string_view, std::size_t> where;
    for (pugi::xml_node c = n.first_child(); c; c = c.next_sibling())
    {
        if (c.type() != pugi::node_element)
            continue;
        const auto [it, fresh] = where.try_emplace(c.name(), groups.size());
        if (fresh)
            groups.emplace_back();
        groups[it->second].push_back(c);
    }
    for (const auto& g : groups)
    {
        putKey(g[0].name(), first, out);
        const bool array = g.size() > 1 || o.allArrays || (!o.arrays.empty() && o.arrays.count(g[0].name()) > 0);
        if (array)
        {
            out += '[';
            o.deep = ++o.depth > kJsonDepth || o.deep;
        }
        for (std::size_t i = 0; i < g.size(); i++)
        {
            if (i > 0)
                out += ',';
            putElement(g[i], o, out);
        }
        if (array)
        {
            out += ']';
            o.depth--;
        }
    }
}

void putElement(const pugi::xml_node& n, const Options& o, std::string& out)
{
    std::string text;
    bool elements = false;
    for (pugi::xml_node c = n.first_child(); c; c = c.next_sibling())
    {
        if (isText(c))
            text += c.value();
        elements = elements || c.type() == pugi::node_element;
    }
    std::string_view t = text;
    if (elements || (isBlank(t) && t.find('\n') != std::string_view::npos)) // spaces that are only layout
        t = trimmed(t);
    if (!elements && !n.first_attribute())
    {
        putValue(t, o, out);
        return;
    }
    out += '{';
    o.deep = ++o.depth > kJsonDepth || o.deep;
    bool first = true;
    std::unordered_set<std::string_view> seen;
    for (pugi::xml_attribute a = n.first_attribute(); a; a = a.next_attribute())
    {
        // an attribute that is there twice is wrong XML: the first one counts. Without a prefix an element wins over an attribute
        if (!seen.insert(a.name()).second || (o.prefix.empty() && n.child(a.name())))
            continue;
        putKey(o.prefix + a.name(), first, out);
        putValue(a.value(), o, out);
    }
    if (!t.empty())
    {
        putKey(o.textKey, first, out);
        putValue(t, o, out);
    }
    if (elements && !o.deep)
        putChildren(n, o, first, out);
    out += '}';
    o.depth--;
}

} // namespace
} // namespace gmxml

using namespace gmxml;

double __xml_to_json(double node, std::int32_t flags, std::string_view prefix, std::string_view text_key, std::string_view arrays)
{
    std::string& out = prepared();
    out.clear();
    const Ref r = resolve(node, Want::Parent);
    if (!r)
        return -1;
    const pugi::xml_node n = r.isDocument() ? r.doc->xml.document_element() : r.node;
    if (!n)
    {
        fail(XmlError::Nothing, "the document has no root element");
        return -1;
    }
    Options o;
    o.numbers = (flags & 1) != 0;
    o.prefix = prefix;
    o.textKey = text_key;
    while (!arrays.empty())
    {
        const std::string_view name = arrays.substr(0, arrays.find('\n'));
        if (name == "*")
            o.allArrays = true;
        else
            o.arrays.emplace(name);
        arrays.remove_prefix(std::min(arrays.size(), name.size() + 1));
    }
    putElement(n, o, out);
    if (o.deep)
    {
        out.clear();
        fail(XmlError::TooDeep, "more than " + std::to_string(kJsonDepth) + " structs and arrays inside each other: too much for json_parse");
        return -1;
    }
    return static_cast<double>(out.size());
}
