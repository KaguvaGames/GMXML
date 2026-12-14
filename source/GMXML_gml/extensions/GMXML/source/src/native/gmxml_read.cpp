// Reading nodes and attributes, and walking from one to the next
#include "gmxml_state.h"

#include <algorithm>
#include <cstring>

namespace gmxml
{

pugi::xml_attribute findAttribute(const pugi::xml_node& n, std::string_view name)
{
    pugi::xml_attribute a = n.first_attribute();
    while (a && name != a.name())
        a = a.next_attribute();
    return a;
}

namespace
{

bool isElement(const pugi::xml_node& n, std::string_view name) { return n.type() == pugi::node_element && (name.empty() || name == n.name()); }

// What a game sees as the text of a node: for an element the texts directly inside. room is used when there are several
std::string_view textOf(const Ref& r, std::string& room)
{
    if (r.attribute)
        return r.attribute.value();
    if (r.node.type() != pugi::node_element && !r.isDocument())
        return r.node.value();
    std::string_view one;
    int count = 0;
    for (pugi::xml_node n = r.node.first_child(); n; n = n.next_sibling())
    {
        if (!isText(n))
            continue;
        if (++count == 1)
            one = n.value();
        else
        {
            if (count == 2)
                room = one;
            room += n.value();
        }
    }
    return count > 1 ? std::string_view(room) : one;
}

// One part of a path that XPath understands
std::string stepOf(const pugi::xml_node& n)
{
    auto alike = [&](const pugi::xml_node& o) {
        if (isText(n))
            return isText(o);
        return o.type() == n.type() && (n.type() == pugi::node_comment || std::strcmp(o.name(), n.name()) == 0);
    };
    std::string step;
    if (n.type() == pugi::node_element)
        step = n.name();
    else if (isText(n))
        step = "text()";
    else if (n.type() == pugi::node_comment)
        step = "comment()";
    else if (n.type() == pugi::node_pi)
        step = "processing-instruction('" + std::string(n.name()) + "')";
    else
        return n.type() == pugi::node_doctype ? "(doctype)" : "(declaration)"; // XPath can't see these
    std::size_t at = 1;
    bool more = false;
    for (pugi::xml_node p = n.previous_sibling(); p; p = p.previous_sibling())
        at += alike(p) ? 1 : 0;
    for (pugi::xml_node p = n.next_sibling(); p && !more && at == 1; p = p.next_sibling())
        more = alike(p);
    return at > 1 || more ? step + "[" + std::to_string(at) + "]" : step;
}

} // namespace
} // namespace gmxml

using namespace gmxml;

// ---------------------------------------------------------------------------------------------------------------------
// What a node is and has
// ---------------------------------------------------------------------------------------------------------------------

std::int32_t xml_get_type(double node)
{
    const Ref r = resolve(node);
    return !r ? 0 : r.attribute ? static_cast<std::int32_t>(XmlType::Attribute) : static_cast<std::int32_t>(r.node.type()); // the same numbers
}

std::string xml_get_name(double node)
{
    const Ref r = resolve(node);
    return r.attribute ? r.attribute.name() : r.node.name();
}

std::string xml_get_value(double node)
{
    const Ref r = resolve(node);
    return r.attribute ? r.attribute.value() : r.node.value();
}

bool __xml_has_text(double node)
{
    const Ref r = resolve(node);
    if (!r || r.attribute || (r.node.type() != pugi::node_element && !r.isDocument()))
        return static_cast<bool>(r);
    for (pugi::xml_node n = r.node.first_child(); n; n = n.next_sibling())
        if (isText(n))
            return true;
    return false;
}

std::string __xml_get_text(double node)
{
    const Ref r = resolve(node);
    std::string room;
    return r ? std::string(textOf(r, room)) : std::string();
}

std::string xml_get_all_text(double node)
{
    const Ref r = resolve(node);
    if (!r)
        return "";
    if (r.attribute)
        return r.attribute.value();
    if (r.node.type() != pugi::node_element && !r.isDocument())
        return r.node.value();
    std::string s;
    appendText(r.node, s);
    return s;
}

double __xml_get_number(double node, double fallback)
{
    const Ref r = resolve(node);
    std::string room;
    double v = 0;
    return r && toNumber(textOf(r, room), v) ? v : fallback;
}

bool __xml_get_bool(double node, bool fallback)
{
    const Ref r = resolve(node);
    std::string room;
    bool v = false;
    return r && toBool(textOf(r, room), v) ? v : fallback;
}

std::string xml_get_path(double node)
{
    const Ref r = resolve(node);
    if (!r)
        return "";
    if (r.isDocument())
        return "/";
    std::vector<std::string> steps;
    for (pugi::xml_node n = r.node; n.parent(); n = n.parent())
        steps.push_back(stepOf(n));
    std::string path;
    for (auto i = steps.rbegin(); i != steps.rend(); ++i)
        path.append("/").append(*i);
    return r.attribute ? path + "/@" + r.attribute.name() : path;
}

std::int32_t xml_get_line(double node)
{
    const Ref r = resolve(node);
    const std::ptrdiff_t at = r && !r.doc->lines.empty() ? r.node.offset_debug() : -1;
    if (at < 0)
        return 0;
    const auto& v = r.doc->lines;
    return static_cast<std::int32_t>(std::upper_bound(v.begin(), v.end(), static_cast<std::uint32_t>(at)) - v.begin());
}

std::int32_t xml_get_depth(double node)
{
    const Ref r = resolve(node);
    return r ? depthOf(r.node) + (r.attribute ? 1 : 0) : 0;
}

// ---------------------------------------------------------------------------------------------------------------------
// From one to the next. An empty name means any element
// ---------------------------------------------------------------------------------------------------------------------

double xml_root(double node)
{
    const Ref r = resolve(node);
    return r ? handleOf(*r.doc, r.doc->xml.document_element()) : 0;
}

double xml_document(double node)
{
    const Ref r = resolve(node);
    return r ? handleOf(*r.doc, r.doc->xml) : 0;
}

double xml_parent(double node)
{
    const Ref r = resolve(node);
    return r ? handleOf(*r.doc, r.attribute ? r.node : r.node.parent()) : 0;
}

double __xml_first_child(double node, std::string_view name)
{
    const Ref r = resolve(node, Want::Node);
    pugi::xml_node n = r.node.first_child();
    while (n && !isElement(n, name))
        n = n.next_sibling();
    return r ? handleOf(*r.doc, n) : 0;
}

double __xml_last_child(double node, std::string_view name)
{
    const Ref r = resolve(node, Want::Node);
    pugi::xml_node n = r.node.last_child();
    while (n && !isElement(n, name))
        n = n.previous_sibling();
    return r ? handleOf(*r.doc, n) : 0;
}

double __xml_next(double node, std::string_view name)
{
    const Ref r = resolve(node, Want::Node);
    pugi::xml_node n = r.node.next_sibling();
    while (n && !isElement(n, name))
        n = n.next_sibling();
    return r ? handleOf(*r.doc, n) : 0;
}

double __xml_previous(double node, std::string_view name)
{
    const Ref r = resolve(node, Want::Node);
    pugi::xml_node n = r.node.previous_sibling();
    while (n && !isElement(n, name))
        n = n.previous_sibling();
    return r ? handleOf(*r.doc, n) : 0;
}

double __xml_child(double node, std::string_view name, std::int32_t index)
{
    const Ref r = resolve(node, Want::Node);
    if (index >= 0)
        for (pugi::xml_node n = r.node.first_child(); n; n = n.next_sibling())
            if (isElement(n, name) && index-- == 0)
                return handleOf(*r.doc, n);
    return 0;
}

std::int32_t __xml_child_count(double node, std::string_view name)
{
    const Ref r = resolve(node, Want::Node);
    std::int32_t count = 0;
    for (pugi::xml_node n = r.node.first_child(); n; n = n.next_sibling())
        count += isElement(n, name) ? 1 : 0;
    return count;
}

double xml_first_node(double node)
{
    const Ref r = resolve(node, Want::Node);
    return r ? handleOf(*r.doc, r.node.first_child()) : 0;
}

double xml_last_node(double node)
{
    const Ref r = resolve(node, Want::Node);
    return r ? handleOf(*r.doc, r.node.last_child()) : 0;
}

double xml_next_node(double node)
{
    const Ref r = resolve(node);
    return !r ? 0 : r.attribute ? handleOf(*r.doc, r.node, r.attribute.next_attribute()) : handleOf(*r.doc, r.node.next_sibling());
}

double xml_previous_node(double node)
{
    const Ref r = resolve(node);
    return !r ? 0 : r.attribute ? handleOf(*r.doc, r.node, r.attribute.previous_attribute()) : handleOf(*r.doc, r.node.previous_sibling());
}

double __xml_collect(double node, std::int32_t what, std::string_view name)
{
    std::string& out = prepared();
    out.clear();
    const Ref r = resolve(node, Want::Node);
    if (!r)
        return -1;
    auto add = [&](double h) { out.append(reinterpret_cast<const char*>(&h), sizeof h); };
    if (what == 3)
        for (pugi::xml_attribute a = r.node.first_attribute(); a; a = a.next_attribute())
            add(handleOf(*r.doc, r.node, a));
    else if (what == 2)
        walk(r.node, [&](const pugi::xml_node& n, int depth) {
            if (depth > 0 && isElement(n, name))
                add(handleOf(*r.doc, n));
            return true;
        });
    else
        for (pugi::xml_node n = r.node.first_child(); n; n = n.next_sibling())
            if (what == 1 || isElement(n, name))
                add(handleOf(*r.doc, n));
    return static_cast<double>(out.size() / sizeof(double));
}

// ---------------------------------------------------------------------------------------------------------------------
// Attributes
// ---------------------------------------------------------------------------------------------------------------------

bool xml_attribute_exists(double node, std::string_view name)
{
    const Ref r = resolve(node, Want::Node);
    return static_cast<bool>(findAttribute(r.node, name));
}

std::int32_t xml_attribute_count(double node)
{
    const Ref r = resolve(node, Want::Node);
    std::int32_t n = 0;
    for (pugi::xml_attribute a = r.node.first_attribute(); a; a = a.next_attribute())
        n++;
    return n;
}

double xml_attribute_first(double node)
{
    const Ref r = resolve(node, Want::Node);
    return r ? handleOf(*r.doc, r.node, r.node.first_attribute()) : 0;
}

double xml_attribute_find(double node, std::string_view name)
{
    const Ref r = resolve(node, Want::Node);
    return r ? handleOf(*r.doc, r.node, findAttribute(r.node, name)) : 0;
}

std::string __xml_attribute_get(double node, std::string_view name, std::string_view fallback)
{
    const Ref r = resolve(node, Want::Node);
    const pugi::xml_attribute a = findAttribute(r.node, name);
    return a ? std::string(a.value()) : std::string(fallback);
}

double __xml_attribute_get_number(double node, std::string_view name, double fallback)
{
    const Ref r = resolve(node, Want::Node);
    const pugi::xml_attribute a = findAttribute(r.node, name);
    double v = 0;
    return a && toNumber(a.value(), v) ? v : fallback;
}

bool __xml_attribute_get_bool(double node, std::string_view name, bool fallback)
{
    const Ref r = resolve(node, Want::Node);
    const pugi::xml_attribute a = findAttribute(r.node, name);
    bool v = false;
    return a && toBool(a.value(), v) ? v : fallback;
}
