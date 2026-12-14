// Adding, changing, moving and removing. Either all of a call happens, or nothing and there is an error
#include "gmxml_state.h"

namespace gmxml
{
namespace
{

bool goodName(std::string_view name)
{
    if (isName(name))
        return true;
    fail(XmlError::InvalidArgument, "\"" + std::string(name) + "\" can't be a name in XML: no spaces or symbols, and no digit, - or . in front");
    return false;
}

// <?xml ...?> is the declaration
bool isXml(std::string_view s) { return s.size() == 3 && (s[0] | 32) == 'x' && (s[1] | 32) == 'm' && (s[2] | 32) == 'l'; }

double refuse(XmlError code, const char* why)
{
    fail(code, why);
    return 0;
}

// May a node of this type go into parent? moved: a node that only changes its place doesn't count
bool allowed(const Document& d, const pugi::xml_node& parent, pugi::xml_node_type type, const pugi::xml_node& moved = pugi::xml_node())
{
    auto hasOther = [&] {
        for (pugi::xml_node n = parent.first_child(); n; n = n.next_sibling())
            if (n.type() == type && n != moved)
                return true;
        return false;
    };
    const bool head = type == pugi::node_declaration || type == pugi::node_doctype;
    const char* why = nullptr;
    if (parent.type() == pugi::node_element)
        why = head ? "a declaration or doctype belongs in the document, not in an element" : nullptr;
    else if (head)
        why = hasOther() ? "the document already has one" : nullptr;
    else if (!d.fragment && type == pugi::node_element && hasOther())
        why = "a document has only one root element: add to xml_root(document)";
    else if (!d.fragment && (type == pugi::node_pcdata || type == pugi::node_cdata))
        why = "text can't be outside of the root element";
    if (why)
        fail(XmlError::NotAllowed, why);
    return !why;
}

// The node in front of which something goes; 0 = at the end
bool placeBefore(double before, const pugi::xml_node& parent, pugi::xml_node& out)
{
    if (before == 0)
        return true;
    const Ref b = resolve(before, Want::Node);
    if (!b)
        return false;
    if (b.node.parent() != parent)
    {
        fail(XmlError::InvalidArgument, "`before` is not directly inside the parent");
        return false;
    }
    out = b.node;
    return true;
}

// A document begins with the declaration, then comes the doctype, then the root element
pugi::xml_node inOrder(const pugi::xml_node& parent, pugi::xml_node_type type, pugi::xml_node before)
{
    if (parent.type() != pugi::node_document)
        return before;
    if (type == pugi::node_declaration)
        return parent.first_child();
    if (type == pugi::node_doctype)
    {
        for (pugi::xml_node n = parent.first_child(); n && n != before; n = n.next_sibling())
            if (n.type() == pugi::node_element)
                return n;
        // fall through to the rule about the declaration
    }
    if (type == pugi::node_element)
        for (pugi::xml_node n = before; n; n = n.next_sibling())
            if (n.type() == pugi::node_doctype)
                return n.next_sibling();
    return before.type() == pugi::node_declaration ? before.next_sibling() : before;
}

bool canHaveAttribute(const pugi::xml_node& n, std::string_view name)
{
    if (n.type() != pugi::node_element)
        fail(XmlError::NotAllowed, "only elements have attributes");
    else if (findAttribute(n, name))
        fail(XmlError::NotAllowed, "the element already has an attribute of that name");
    else
        return true;
    return false;
}

double moveAttribute(const Ref& from, const Ref& to, double beforeHandle)
{
    pugi::xml_attribute before;
    if (beforeHandle != 0)
    {
        const Ref b = resolve(beforeHandle);
        if (!b)
            return 0;
        if (!b.attribute || b.node != to.node)
            return refuse(XmlError::InvalidArgument, "`before` is not an attribute of that element");
        before = b.attribute;
    }
    const double h = handleOf(*from.doc, from.node, from.attribute);
    if (before == from.attribute)
        return h;
    if (from.node != to.node && !canHaveAttribute(to.node, from.attribute.name()))
        return 0;
    watchMemory();
    pugi::xml_node target = to.node, source = from.node;
    const pugi::xml_attribute a = before ? target.insert_copy_before(from.attribute, before) : target.append_copy(from.attribute);
    if (outOfMemory())
    {
        if (a)
            target.remove_attribute(a);
        return 0;
    }
    repoint(*from.doc, from.attribute, *to.doc, target, a);
    source.remove_attribute(from.attribute);
    return h;
}

} // namespace
} // namespace gmxml

using namespace gmxml;

// ---------------------------------------------------------------------------------------------------------------------
// Names, values, texts and attributes
// ---------------------------------------------------------------------------------------------------------------------

bool xml_set_name(double node, std::string_view name)
{
    const Ref r = resolve(node);
    if (!r || !goodName(name))
        return false;
    pugi::xml_attribute a = r.attribute;
    pugi::xml_node n = r.node;
    if (!a && n.type() != pugi::node_element && n.type() != pugi::node_pi)
    {
        fail(XmlError::WrongType, "only elements, attributes and instructions have a name");
        return false;
    }
    if (a)
    {
        const pugi::xml_attribute other = findAttribute(n, name);
        if (other && other != a)
        {
            fail(XmlError::NotAllowed, "the element already has an attribute of that name");
            return false;
        }
    }
    else if (n.type() == pugi::node_pi && isXml(name))
    {
        fail(XmlError::InvalidArgument, "an instruction can't be called xml: that is the declaration");
        return false;
    }
    watchMemory();
    if (a)
        a.set_name(name.data(), name.size());
    else
        n.set_name(name.data(), name.size());
    return !outOfMemory();
}

bool __xml_set_value(double node, std::string_view value)
{
    const Ref r = resolve(node);
    if (!r)
        return false;
    pugi::xml_attribute a = r.attribute;
    pugi::xml_node n = r.node;
    if (!a && (n.type() == pugi::node_element || n.type() == pugi::node_document || n.type() == pugi::node_declaration))
    {
        fail(XmlError::WrongType, "this node has no value of its own: use xml_set_text or xml_attribute_set");
        return false;
    }
    watchMemory();
    if (a)
        a.set_value(value.data(), value.size());
    else
        n.set_value(value.data(), value.size());
    return !outOfMemory();
}

bool __xml_set_text(double node, std::string_view text)
{
    const Ref r = resolve(node);
    if (!r)
        return false;
    if (r.attribute || r.node.type() != pugi::node_element)
        return __xml_set_value(node, text);
    pugi::xml_node n = r.node, keep;
    if (!text.empty())
    {
        for (pugi::xml_node c = n.first_child(); c && !keep; c = c.next_sibling())
            if (isText(c))
                keep = c;
        watchMemory();
        const bool fresh = !keep;
        if (fresh)
            keep = n.append_child(pugi::node_pcdata);
        keep.set_value(text.data(), text.size());
        if (outOfMemory())
        {
            if (fresh && keep)
                n.remove_child(keep);
            return false;
        }
    }
    for (pugi::xml_node c = n.first_child(), next; c; c = next)
    {
        next = c.next_sibling();
        if (isText(c) && c != keep)
        {
            forgetNode(*r.doc, c);
            n.remove_child(c);
        }
    }
    return true;
}

bool __xml_attribute_set(double node, std::string_view name, std::string_view value)
{
    const Ref r = resolve(node, Want::Node);
    if (!r)
        return false;
    pugi::xml_node n = r.node;
    if (n.type() != pugi::node_element && n.type() != pugi::node_declaration)
    {
        fail(XmlError::WrongType, "only elements and the declaration have attributes");
        return false;
    }
    pugi::xml_attribute a = findAttribute(n, name);
    const bool fresh = !a;
    if (fresh && !goodName(name))
        return false;
    watchMemory();
    if (fresh)
    {
        a = n.append_attribute("a");
        a.set_name(name.data(), name.size());
    }
    a.set_value(value.data(), value.size());
    if (!outOfMemory())
        return true;
    if (fresh && a)
        n.remove_attribute(a);
    return false;
}

bool xml_attribute_remove(double node, std::string_view name)
{
    const Ref r = resolve(node, Want::Node);
    const pugi::xml_attribute a = findAttribute(r.node, name);
    if (!a)
        return false;
    forgetAttribute(*r.doc, a);
    pugi::xml_node n = r.node;
    return n.remove_attribute(a);
}

bool xml_attribute_clear(double node)
{
    const Ref r = resolve(node, Want::Node);
    if (!r)
        return false;
    for (pugi::xml_attribute a = r.node.first_attribute(); a; a = a.next_attribute())
        forgetAttribute(*r.doc, a);
    pugi::xml_node n = r.node;
    n.remove_attributes();
    return true;
}

// ---------------------------------------------------------------------------------------------------------------------
// Nodes
// ---------------------------------------------------------------------------------------------------------------------

double __xml_add(double parent, std::int32_t type, std::string_view text, double before)
{
    const Ref r = resolve(parent, Want::Parent);
    if (!r)
        return 0;
    if (type < static_cast<int>(XmlType::Element) || type > static_cast<int>(XmlType::Doctype))
        return refuse(XmlError::InvalidArgument, "nodes of this XmlType can't be added. Attributes: xml_attribute_set");
    const auto t = static_cast<pugi::xml_node_type>(type);
    std::string_view name, value = text;
    if (t == pugi::node_element)
        name = text;
    if (t == pugi::node_pi) // "name value"
    {
        name = text.substr(0, text.find_first_of(" \t\r\n"));
        value = trimmed(text.substr(name.size()));
        if (isXml(name))
            return refuse(XmlError::InvalidArgument, "<?xml ...?> is the declaration: use XmlType.Declaration");
    }
    pugi::xml_node at;
    if (((t == pugi::node_element || t == pugi::node_pi) && !goodName(name)) || !allowed(*r.doc, r.node, t) || !placeBefore(before, r.node, at))
        return 0;
    at = inOrder(r.node, t, at);
    watchMemory();
    pugi::xml_node p = r.node, n = at ? p.insert_child_before(t, at) : p.append_child(t);
    if (!name.empty())
        n.set_name(name.data(), name.size());
    if (t == pugi::node_declaration)
    {
        n.set_name("xml");
        n.append_attribute("version").set_value("1.0");
        n.append_attribute("encoding").set_value("UTF-8");
    }
    else if (t != pugi::node_element)
        n.set_value(value.data(), value.size());
    if (outOfMemory())
    {
        if (n)
            p.remove_child(n);
        return 0;
    }
    return handleOf(*r.doc, n);
}

double __xml_copy(double node, double parent, double before)
{
    const Ref from = resolve(node), to = from ? resolve(parent, Want::Parent) : Ref{};
    if (!to)
        return 0;
    pugi::xml_node p = to.node;
    if (from.attribute)
    {
        if (!canHaveAttribute(p, from.attribute.name()))
            return 0;
        watchMemory();
        const pugi::xml_attribute a = p.append_copy(from.attribute);
        if (!outOfMemory())
            return handleOf(*to.doc, p, a);
        if (a)
            p.remove_attribute(a);
        return 0;
    }
    if (from.isDocument())
        return refuse(XmlError::WrongType, "a document can't go into another: copy xml_root(document), or use xml_clone");
    pugi::xml_node at;
    if (!allowed(*to.doc, p, from.node.type()) || !placeBefore(before, p, at))
        return 0;
    at = inOrder(p, from.node.type(), at);
    watchMemory();
    const pugi::xml_node n = at ? p.insert_copy_before(from.node, at) : p.append_copy(from.node);
    if (!outOfMemory())
        return handleOf(*to.doc, n);
    if (n)
        p.remove_child(n);
    return 0;
}

double __xml_move(double node, double parent, double before)
{
    const Ref from = resolve(node), to = from ? resolve(parent, Want::Parent) : Ref{};
    if (!to)
        return 0;
    if (from.attribute)
        return moveAttribute(from, to, before);
    if (from.isDocument())
        return refuse(XmlError::WrongType, "a document can't go into another: move xml_root(document)");
    for (pugi::xml_node p = to.node; p; p = p.parent())
        if (p == from.node)
            return refuse(XmlError::NotAllowed, "a node can't be moved into itself");
    pugi::xml_node p = to.node, old = from.node, at;
    if (!allowed(*to.doc, p, old.type(), old) || !placeBefore(before, p, at))
        return 0;
    if (at == old)
        return node;
    at = inOrder(p, old.type(), at);
    if (at == old)
        return node;
    if (from.doc == to.doc)
    {
        if (at)
            p.insert_move_before(old, at);
        else
            p.append_move(old);
        return node;
    }
    // into another document: a copy takes over the handles
    watchMemory();
    const pugi::xml_node n = at ? p.insert_copy_before(old, at) : p.append_copy(old);
    if (outOfMemory())
    {
        if (n)
            p.remove_child(n);
        return 0;
    }
    repoint(*from.doc, old, *to.doc, n);
    old.parent().remove_child(old);
    return node;
}

double __xml_add_xml(double parent, std::string_view text, std::int32_t flags, double before)
{
    const Ref r = resolve(parent, Want::Parent);
    pugi::xml_node at;
    if (!r || !placeBefore(before, r.node, at))
        return 0;
    Document d;
    if (!parse(d, text, Encoding::Utf8, flags | static_cast<int>(gm_enums::XmlLoad::Fragment), ""))
        return 0;
    int elements = 0;
    for (pugi::xml_node n = d.xml.first_child(), next; n; n = next)
    {
        next = n.next_sibling();
        if (n.type() == pugi::node_declaration || n.type() == pugi::node_doctype || (r.isDocument() && !r.doc->fragment && isText(n) && isBlank(n.value())))
        {
            d.xml.remove_child(n); // the text was a whole document, and only its content is wanted
            continue;
        }
        if (!allowed(*r.doc, r.node, n.type()))
            return 0;
        elements += n.type() == pugi::node_element ? 1 : 0;
    }
    if (elements > 1 && r.isDocument() && !r.doc->fragment)
        return refuse(XmlError::NotAllowed, "a document has only one root element: add to xml_root(document)");
    at = inOrder(r.node, elements > 0 ? pugi::node_element : pugi::node_comment, at);
    pugi::xml_node p = r.node;
    std::vector<pugi::xml_node> added;
    watchMemory();
    for (pugi::xml_node n = d.xml.first_child(); n && !gMemory.refused; n = n.next_sibling())
        added.push_back(at ? p.insert_copy_before(n, at) : p.append_copy(n));
    if (outOfMemory())
    {
        for (const pugi::xml_node& n : added)
            if (n)
                p.remove_child(n);
        return 0;
    }
    fine();
    return added.empty() ? 0 : handleOf(*r.doc, added[0]);
}

bool xml_remove(double node)
{
    const Ref r = resolve(node);
    if (!r)
        return false;
    pugi::xml_node n = r.node;
    if (r.attribute)
    {
        forgetAttribute(*r.doc, r.attribute);
        return n.remove_attribute(r.attribute);
    }
    if (r.isDocument())
    {
        fail(XmlError::WrongType, "xml_remove is for nodes and attributes: use xml_destroy for a document");
        return false;
    }
    forgetNode(*r.doc, n);
    return n.parent().remove_child(n);
}

bool xml_clear(double node)
{
    const Ref r = resolve(node, Want::Parent);
    if (!r)
        return false;
    for (pugi::xml_node c = r.node.first_child(); c; c = c.next_sibling())
        forgetNode(*r.doc, c);
    pugi::xml_node n = r.node;
    n.remove_children();
    return true;
}
