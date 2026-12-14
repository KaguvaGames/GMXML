// Loading and saving
#include "gmxml_state.h"
#include "gmxml_web.h"

#include <algorithm>
#include <cstdlib>
#include <cstring>

namespace gmxml
{

namespace
{

enum LoadFlags
{
    KeepWhitespace = 1,
    TrimText = 2,
    DropComments = 4,
    Fragment = 8
};
enum FormatFlags
{
    Raw = 1,
    NoDeclaration = 2,
    NoEmptyTags = 4,
    AttributesOnLines = 8,
    SingleQuotes = 16,
    DropControl = 32,
    ByteOrderMark = 64
};

std::string quoted(std::string_view s)
{
    constexpr std::size_t most = 60;
    std::string q = "<";
    if (s.size() <= most)
        q += s;
    else
    {
        std::size_t n = most;
        while (n > 0 && (static_cast<std::uint8_t>(s[n]) & 0xC0) == 0x80)
            n--;
        q.append(s.substr(0, n)).append("...");
    }
    return q + ">";
}

void failAt(XmlError code, std::string_view source, std::string_view text, std::size_t offset, const std::string& what)
{
    const Place p = placeOf(text, offset);
    std::string m;
    if (!source.empty())
        m.append(source).append(", ");
    m += "line " + std::to_string(p.line) + ", column " + std::to_string(p.column) + ": " + what;
    fail(code, std::move(m), p.line, p.column);
}

// pugixml says what it was reading when it stopped. Say what is wrong, and where that began
void explain(const pugi::xml_parse_result& r, std::string_view source, std::string_view text)
{
    std::size_t at = std::min(static_cast<std::size_t>(std::max<std::ptrdiff_t>(r.offset, 0)), text.size());
    const bool last = at + 1 >= text.size();
    Scan s = scanTo(text, last ? text.size() : at);
    const bool atEnd = last && s.inside != Inside::Text;
    if (last && !atEnd && r.status != pugi::status_end_element_mismatch)
        s = scanTo(text, at);
    auto nameAt = [&](std::size_t i) {
        std::size_t e = i;
        while (e < text.size() && !isSpace(text[e]) && text[e] != '>' && text[e] != '<' && text[e] != '/')
            e++;
        return text.substr(i, e - i);
    };
    auto lineOf = [&](std::size_t i) { return std::to_string(placeOf(text, i).line); };
    std::string m;
    switch (r.status)
    {
    case pugi::status_bad_comment:
        at = s.inside == Inside::Comment ? s.insideAt : at;
        m = "the comment that begins here has no end (-->)";
        break;
    case pugi::status_bad_cdata:
        at = s.inside == Inside::CData ? s.insideAt : at;
        m = "the CDATA section that begins here has no end (]]>)";
        break;
    case pugi::status_bad_pi:
        at = s.inside == Inside::Instruction ? s.insideAt : at;
        m = "this instruction is not written correctly, or has no end (?>)";
        break;
    case pugi::status_bad_doctype:
        at = s.inside == Inside::Doctype ? s.insideAt : at;
        m = "the doctype is not written correctly, or has no end";
        break;
    case pugi::status_bad_start_element:
    case pugi::status_bad_attribute:
    {
        const std::string tag = s.inside == Inside::Tag ? quoted(nameAt(s.insideAt + 1)) : "a tag";
        if (atEnd)
        {
            at = s.inside == Inside::Tag ? s.insideAt : at;
            m = "the text ends inside " + tag;
        }
        else if (r.status == pugi::status_bad_attribute && at > 0 && (text[at - 1] == '"' || text[at - 1] == '\''))
        {
            at--;
            m = "the attribute value that begins here has no closing " + std::string(1, text[at]);
        }
        else if (r.status == pugi::status_bad_attribute)
            m = "an attribute of " + tag + " is not written correctly: name=\"value\" is needed";
        else
            m = "the tag " + tag + " is not written correctly";
        break;
    }
    case pugi::status_bad_end_element:
        at = std::min(text.rfind('<', at), at);
        m = atEnd ? "the text ends inside a closing tag" : "a closing tag has only a name: </name>";
        break;
    case pugi::status_end_element_mismatch:
        if (at >= 2 && text[at - 1] == '/' && text[at - 2] == '<')
        {
            const std::string closing = quoted("/" + std::string(nameAt(at)));
            at -= 2;
            m = s.open.empty() ? closing + " closes nothing" : closing + " can't close " + quoted(s.open.back().name) + " from line " + lineOf(s.open.back().at);
        }
        else if (!s.open.empty())
        {
            at = s.open.back().at;
            m = quoted(s.open.back().name) + " is never closed";
        }
        else
            m = "a tag is not closed";
        break;
    case pugi::status_unrecognized_tag:
        if (at > 0 && at <= text.size() && text[at - 1] == '<')
            at--;
        m = "a < that begins no tag. In a text it is written &lt;";
        break;
    default:
        m = r.description();
        break;
    }
    failAt(XmlError::ParseFailed, source, text, at, m);
}

struct Writer final : pugi::xml_writer
{
    std::string& out;
    bool full = false;
    explicit Writer(std::string& o) : out(o) {}
    void write(const void* data, std::size_t size) override
    {
        if (full || out.size() + size > gMemory.limit)
            full = true;
        else
            out.append(static_cast<const char*>(data), size);
    }
};

bool sameText(std::string_view a, std::string_view b)
{
    if (a.size() != b.size())
        return false;
    for (std::size_t i = 0; i < a.size(); i++)
        if (a[i] != b[i] && !((a[i] ^ b[i]) == 32 && (a[i] | 32) >= 'a' && (a[i] | 32) <= 'z'))
            return false;
    return true;
}

// The first line of a saved document. Its encoding is the one the text gets, whatever the loaded file said
std::string declaration(const pugi::xml_node& n, Encoding encoding, char quote)
{
    std::string d = "<?xml";
    auto put = [&](std::string_view name, std::string_view value) {
        d.append(" ").append(name).append("=").append(1, quote);
        for (const char c : value)
        {
            if (c == '&' || c == '<' || c == quote)
                d.append("&#").append(std::to_string(static_cast<int>(c))).append(";");
            else
                d += c;
        }
        d += quote;
    };
    if (!n)
    {
        put("version", "1.0");
        put("encoding", encodingName(encoding));
    }
    const bool missing = !n.attribute("encoding") && encoding != Encoding::Utf8;
    for (pugi::xml_attribute a = n.first_attribute(); a; a = a.next_attribute())
    {
        put(a.name(), std::strcmp(a.name(), "encoding") == 0 ? encodingName(encoding) : a.value());
        if (missing && a == n.first_attribute()) // after the version
            put("encoding", encodingName(encoding));
    }
    return d + "?>";
}

bool save(const Ref& r, int format, Encoding encoding, std::string_view indentView, std::string& out)
{
    out.clear();
    const std::string indent(indentView);
    if (encoding == Encoding::Auto)
        encoding = Encoding::Utf8;
    unsigned int f = format & Raw ? pugi::format_raw : pugi::format_indent;
    if (format & NoEmptyTags)
        f |= pugi::format_no_empty_element_tags;
    if ((format & AttributesOnLines) && !(format & Raw))
        f |= pugi::format_indent_attributes;
    if (format & SingleQuotes)
        f |= pugi::format_attribute_single_quote;
    if (format & DropControl)
        f |= pugi::format_skip_control_chars;

    std::string text;
    if (r.attribute)
        text = r.attribute.value();
    else
    {
        Writer w(text);
        const pugi::xml_node first = r.node.first_child();
        const bool has = r.isDocument() && first.type() == pugi::node_declaration;
        if (r.isDocument() && !(format & NoDeclaration))
        {
            text = declaration(has ? first : pugi::xml_node(), encoding, format & SingleQuotes ? '\'' : '"');
            if (!(format & Raw))
                text += '\n';
        }
        if (!r.isDocument())
            r.node.print(w, indent.c_str(), f, pugi::encoding_utf8);
        else if (!has)
            r.node.print(w, indent.c_str(), f, pugi::encoding_utf8);
        else
            for (pugi::xml_node n = first.next_sibling(); n; n = n.next_sibling())
                n.print(w, indent.c_str(), f, pugi::encoding_utf8);
        if (w.full)
        {
            fail(XmlError::OutOfMemory, "the XML text would be larger than the memory limit, " + std::to_string(gMemory.limit >> 20) + " MB (xml_set_limits)");
            return false;
        }
        if (!r.isDocument() && !text.empty() && text.back() == '\n')
            text.pop_back();
    }

    const bool mark = (format & ByteOrderMark) != 0;
    if (encoding == Encoding::Utf8 && !mark)
    {
        out.swap(text);
        return true;
    }
    std::string why;
    if (fromUtf8(text, encoding, mark, out, why))
        return true;
    out.clear();
    fail(XmlError::BadEncoding, why);
    return false;
}

double load(std::string_view bytes, Encoding encoding, int flags, std::string_view source)
{
    installAllocator();
    auto d = std::make_unique<Document>();
    if (!parse(*d, bytes, encoding, flags, source))
        return 0;
    d->fragment = (flags & Fragment) != 0;
    const double h = newDocument(std::move(d));
    if (h != 0)
        fine();
    return h;
}

// Where a node begins in the text it was loaded from
std::size_t offsetOf(const pugi::xml_node& n)
{
    const std::ptrdiff_t at = n.offset_debug(); // of the name or value
    const std::ptrdiff_t mark = n.type() == pugi::node_element ? 1 : n.type() == pugi::node_cdata ? 9 : 0;
    return static_cast<std::size_t>(std::max<std::ptrdiff_t>(at - mark, 0));
}

} // namespace

bool parse(Document& d, std::string_view bytes, Encoding encoding, int flags, std::string_view source)
{
    if (bytes.size() > gMemory.limit)
    {
        fail(XmlError::OutOfMemory, "the text has " + std::to_string(bytes.size() >> 20) + " MB, more than the memory limit (xml_set_limits)");
        return false;
    }
    const std::string in = source.empty() ? std::string() : std::string(source) + ": ";
    std::string declared, converted, why;
    if (encoding == Encoding::Auto)
        encoding = detectEncoding(bytes, declared);
    std::string_view text = bytes;
    if (encoding != Encoding::Utf8)
    {
        if (!toUtf8(bytes, encoding, converted, why))
        {
            fail(XmlError::BadEncoding, in + "not valid " + encodingName(encoding) + ": " + why);
            return false;
        }
        text = converted;
    }
    while (!text.empty() && text.back() == 0) // the end of a buffer_string, or of a buffer that is larger than the text
        text.remove_suffix(1);

    const Utf8Check check = checkUtf8(text);
    if (!check.ok)
    {
        if (check.zero)
            failAt(XmlError::ParseFailed, source, text, check.badAt, "a zero byte in the middle of the text");
        else if (!declared.empty() && !sameText(declared, "UTF-8"))
            failAt(XmlError::BadEncoding, source, text, check.badAt, "the text is in the encoding " + declared + ", which is not supported: save the file as UTF-8");
        else
            failAt(XmlError::BadEncoding, source, text, check.badAt, "not valid UTF-8. If the file is from an old program, try XmlEncoding.Windows1252");
        return false;
    }
    if (check.characterReferences)
    {
        const Scan s = scanTo(text, text.size());
        if (s.badReference)
        {
            failAt(XmlError::ParseFailed, source, text, s.badReferenceAt, "a character reference (&#...;) that is no character");
            return false;
        }
    }

    unsigned int options = pugi::parse_full | pugi::parse_ws_pcdata_single | pugi::parse_fragment;
    if (flags & KeepWhitespace)
        options ^= pugi::parse_ws_pcdata_single | pugi::parse_ws_pcdata; // one instead of the other
    if (flags & TrimText)
        options |= pugi::parse_trim_pcdata;
    if (flags & DropComments)
        options = (options & ~static_cast<unsigned int>(pugi::parse_comments | pugi::parse_pi)) | pugi::parse_merge_pcdata;

    watchMemory();
    const pugi::xml_parse_result r = d.xml.load_buffer(text.data(), text.size(), options, pugi::encoding_utf8);
    if (outOfMemory())
        return false;
    if (!r)
    {
        explain(r, source, text);
        return false;
    }

    if (!(flags & Fragment))
    {
        pugi::xml_node root;
        for (pugi::xml_node n = d.xml.first_child(), next; n; n = next)
        {
            next = n.next_sibling();
            if (n.type() == pugi::node_element)
            {
                if (root)
                {
                    failAt(XmlError::ParseFailed, source, text, offsetOf(n), "a second root element, " + quoted(n.name()) + ". XmlLoad.Fragment allows it");
                    return false;
                }
                root = n;
            }
            else if (isText(n))
            {
                if (n.type() == pugi::node_cdata || !isBlank(n.value()))
                {
                    std::size_t at = offsetOf(n);
                    while (at < text.size() && isSpace(text[at]))
                        at++;
                    failAt(XmlError::ParseFailed, source, text, at, root ? "text after the root element" : "text where the root element should begin");
                    return false;
                }
                d.xml.remove_child(n);
            }
        }
        if (!root)
        {
            fail(XmlError::ParseFailed, in + (isBlank(text) ? "the text is empty" : "there is no element in the text"));
            return false;
        }
    }

    bool deep = false;
    std::size_t where = 0;
    walk(d.xml, [&](const pugi::xml_node& n, int depth) {
        if (!deep && depth > gMaxDepth && n.type() == pugi::node_element)
        {
            deep = true;
            where = offsetOf(n);
        }
        return !deep;
    });
    if (deep)
    {
        failAt(XmlError::TooDeep, source, text, where, "more than " + std::to_string(gMaxDepth) + " elements inside each other (xml_set_limits)");
        return false;
    }
    d.lines = lineStarts(text);
    return true;
}

} // namespace gmxml

// ---------------------------------------------------------------------------------------------------------------------
// GML
// ---------------------------------------------------------------------------------------------------------------------

using namespace gmxml;

namespace
{
constexpr int kLastEncoding = static_cast<int>(Encoding::Windows1252);
}

double __xml_create()
{
    installAllocator();
    fine();
    return newDocument(std::make_unique<Document>());
}

double __xml_load_string(std::string_view text, std::int32_t flags)
{
    return load(text, Encoding::Utf8, flags, ""); // GameMaker's strings are UTF-8, whatever a declaration inside says
}

double __xml_load_buffer(gm::wire::GMBuffer buffer, double offset, double size, std::int32_t encoding, std::int32_t flags, std::string_view source)
{
    const auto total = static_cast<double>(buffer.length());
    if (!(offset >= 0) || offset > total || size != size || size > total - offset)
    {
        fail(XmlError::InvalidArgument, "offset and size are not inside the buffer, which has " + numberText(total) + " bytes");
        return 0;
    }
    if (encoding < 0 || encoding > kLastEncoding)
    {
        fail(XmlError::InvalidArgument, "no such XmlEncoding");
        return 0;
    }
    const auto n = static_cast<std::size_t>(size < 0 ? total - offset : size);
    const char* p = reinterpret_cast<const char*>(buffer.data()) + static_cast<std::size_t>(offset);
    webReading(p, n);
#if defined(__EMSCRIPTEN__)
    std::uint32_t whole = 0;
    if (char* text = source.empty() || n == 0 ? nullptr : gmx_original(std::string(source).c_str(), p, static_cast<std::uint32_t>(n), &whole))
    {
        const double document = load(std::string_view(text, whole), Encoding::Utf8, flags, source);
        std::free(text);
        return document;
    }
#endif
    return load(std::string_view(p, n), static_cast<Encoding>(encoding), flags, source);
}

double xml_clone(double document)
{
    const Ref r = resolve(document, Want::Node);
    if (!r)
        return 0;
    if (!r.isDocument())
    {
        fail(XmlError::WrongType, "xml_clone is for documents: use xml_copy for a node");
        return 0;
    }
    auto d = std::make_unique<Document>();
    watchMemory();
    d->xml.reset(r.doc->xml);
    if (outOfMemory())
        return 0;
    d->fragment = r.doc->fragment;
    return newDocument(std::move(d));
}

double __xml_save(double node, std::int32_t format, std::int32_t encoding, std::string_view indent)
{
    const Ref r = resolve(node);
    if (!r)
        return -1;
    if (encoding < 0 || encoding > kLastEncoding || !isBlank(indent))
    {
        fail(XmlError::InvalidArgument, isBlank(indent) ? "no such XmlEncoding" : "the indent can only have spaces and tabs");
        return -1;
    }
    return save(r, format, static_cast<Encoding>(encoding), indent, prepared()) ? static_cast<double>(prepared().size()) : -1;
}

double __xml_take(gm::wire::GMBuffer buffer)
{
    std::string s;
    s.swap(prepared());
    const std::size_t n = std::min<std::size_t>(s.size(), buffer.length());
    if (n > 0)
        std::memcpy(buffer.data(), s.data(), n);
    webWritten(buffer.data(), n);
    return static_cast<double>(n);
}

std::string __xml_take_string()
{
    std::string s;
    s.swap(prepared());
    return s;
}

std::string xml_number_to_string(double value) { return numberText(value); }
