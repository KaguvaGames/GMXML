#include "gmxml_text.h"

#include <clocale>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <limits>

namespace gmxml
{

bool isBlank(std::string_view s)
{
    for (const char c : s)
        if (!isSpace(c))
            return false;
    return true;
}

std::string_view trimmed(std::string_view s)
{
    while (!s.empty() && isSpace(s.front()))
        s.remove_prefix(1);
    while (!s.empty() && isSpace(s.back()))
        s.remove_suffix(1);
    return s;
}

// ---------------------------------------------------------------------------------------------------------------------
// Encodings
// ---------------------------------------------------------------------------------------------------------------------

namespace
{

// 0x80 to 0x9F of Windows-1252. The five places without a character stay what they are in Latin-1, as browsers do it
constexpr std::uint16_t k1252[32] = {0x20AC, 0x81,   0x201A, 0x0192, 0x201E, 0x2026, 0x2020, 0x2021, 0x02C6, 0x2030, 0x0160,
                                     0x2039, 0x0152, 0x8D,   0x017D, 0x8F,   0x90,   0x2018, 0x2019, 0x201C, 0x201D, 0x2022,
                                     0x2013, 0x2014, 0x02DC, 0x2122, 0x0161, 0x203A, 0x0153, 0x9D,   0x017E, 0x0178};

std::uint8_t byteAt(std::string_view s, std::size_t i) { return static_cast<std::uint8_t>(s[i]); }

// The length of the valid UTF-8 character at i, 0 if it isn't one
std::size_t utf8Length(std::string_view s, std::size_t i, std::uint32_t* value = nullptr)
{
    const std::uint8_t a = byteAt(s, i);
    const std::size_t left = s.size() - i;
    auto more = [&](std::size_t k) { return (byteAt(s, i + k) & 0xC0) == 0x80; };
    std::uint32_t c = a;
    std::size_t n = 0;
    if (a < 0x80)
        n = 1;
    else if (a >= 0xC2 && a <= 0xDF && left > 1 && more(1))
    {
        c = (a & 31u) << 6 | (byteAt(s, i + 1) & 63u);
        n = 2;
    }
    else if ((a & 0xF0) == 0xE0 && left > 2 && more(1) && more(2))
    {
        c = (a & 15u) << 12 | (byteAt(s, i + 1) & 63u) << 6 | (byteAt(s, i + 2) & 63u);
        n = c < 0x800 || (c >= 0xD800 && c <= 0xDFFF) ? 0 : 3;
    }
    else if (a >= 0xF0 && a <= 0xF4 && left > 3 && more(1) && more(2) && more(3))
    {
        c = (a & 7u) << 18 | (byteAt(s, i + 1) & 63u) << 12 | (byteAt(s, i + 2) & 63u) << 6 | (byteAt(s, i + 3) & 63u);
        n = c < 0x10000 || c > 0x10FFFF ? 0 : 4;
    }
    if (value)
        *value = c;
    return n;
}

bool has(std::string_view s, std::size_t i, std::string_view what) { return s.size() - i >= what.size() && s.compare(i, what.size(), what) == 0; }

std::string hex(std::uint32_t v)
{
    char b[16];
    std::snprintf(b, sizeof b, "%X", static_cast<unsigned>(v));
    return b;
}

} // namespace

void appendUtf8(std::string& out, std::uint32_t c)
{
    auto put = [&](std::uint32_t b) { out += static_cast<char>(static_cast<std::uint8_t>(b)); };
    if (c < 0x80)
        put(c);
    else if (c < 0x800)
    {
        put(0xC0 | c >> 6);
        put(0x80 | (c & 63));
    }
    else if (c < 0x10000)
    {
        put(0xE0 | c >> 12);
        put(0x80 | (c >> 6 & 63));
        put(0x80 | (c & 63));
    }
    else
    {
        put(0xF0 | c >> 18);
        put(0x80 | (c >> 12 & 63));
        put(0x80 | (c >> 6 & 63));
        put(0x80 | (c & 63));
    }
}

const char* encodingName(Encoding e)
{
    switch (e)
    {
    case Encoding::Utf16LE:
    case Encoding::Utf16BE: return "UTF-16";
    case Encoding::Utf32LE:
    case Encoding::Utf32BE: return "UTF-32";
    case Encoding::Latin1: return "ISO-8859-1";
    case Encoding::Windows1252: return "windows-1252";
    default: return "UTF-8";
    }
}

Encoding detectEncoding(std::string_view s, std::string& declared)
{
    using namespace std::string_view_literals;
    declared.clear();
    if (has(s, 0, "\xFF\xFE\0\0"sv))
        return Encoding::Utf32LE;
    if (has(s, 0, "\0\0\xFE\xFF"sv))
        return Encoding::Utf32BE;
    if (has(s, 0, "\xFF\xFE"sv))
        return Encoding::Utf16LE;
    if (has(s, 0, "\xFE\xFF"sv))
        return Encoding::Utf16BE;
    if (has(s, 0, "\xEF\xBB\xBF"sv))
        return Encoding::Utf8;
    if (has(s, 0, "<\0\0\0"sv))
        return Encoding::Utf32LE;
    if (has(s, 0, "\0\0\0<"sv))
        return Encoding::Utf32BE;
    if (has(s, 0, "<\0"sv))
        return Encoding::Utf16LE;
    if (has(s, 0, "\0<"sv))
        return Encoding::Utf16BE;
    if (!has(s, 0, "<?xml"sv))
        return Encoding::Utf8;

    const std::string_view head = s.substr(0, std::min<std::size_t>(s.find("?>"), 512));
    std::size_t i = head.find("encoding");
    if (i == std::string_view::npos)
        return Encoding::Utf8;
    i += 8;
    while (i < head.size() && (isSpace(head[i]) || head[i] == '='))
        i++;
    if (i >= head.size() || (head[i] != '"' && head[i] != '\''))
        return Encoding::Utf8;
    const std::size_t end = head.find(head[i], i + 1);
    if (end == std::string_view::npos)
        return Encoding::Utf8;
    declared = head.substr(i + 1, end - i - 1);

    std::string plain;
    for (const char c : declared)
        if (c != '-' && c != '_' && c != ' ')
            plain += c >= 'a' && c <= 'z' ? static_cast<char>(c - 32) : c;
    if (plain == "ISO88591" || plain == "LATIN1" || plain == "L1")
        return Encoding::Latin1;
    if (plain == "WINDOWS1252" || plain == "CP1252")
        return Encoding::Windows1252;
    return Encoding::Utf8;
}

bool toUtf8(std::string_view s, Encoding from, std::string& out, std::string& why)
{
    out.clear();
    if (from == Encoding::Latin1 || from == Encoding::Windows1252)
    {
        out.reserve(s.size() + s.size() / 8);
        for (const char ch : s)
        {
            const auto c = static_cast<std::uint8_t>(ch);
            appendUtf8(out, from == Encoding::Windows1252 && c >= 0x80 && c < 0xA0 ? k1252[c - 0x80] : c);
        }
        return true;
    }
    const bool big = from == Encoding::Utf16BE || from == Encoding::Utf32BE;
    const std::size_t unit = from == Encoding::Utf16LE || from == Encoding::Utf16BE ? 2 : 4;
    if (s.size() % unit != 0)
    {
        why = std::string("the text ends in the middle of a ") + (unit == 2 ? "UTF-16" : "UTF-32") + " character";
        return false;
    }
    auto read = [&](std::size_t i) {
        std::uint32_t v = 0;
        for (std::size_t k = 0; k < unit; k++)
            v |= static_cast<std::uint32_t>(byteAt(s, i + k)) << 8 * (big ? unit - 1 - k : k);
        return v;
    };
    out.reserve(s.size() / unit + s.size() / 8);
    for (std::size_t i = 0; i < s.size(); i += unit)
    {
        std::uint32_t c = read(i);
        if (unit == 2 && c >= 0xD800 && c <= 0xDBFF && i + 2 < s.size())
        {
            const std::uint32_t d = read(i + 2);
            if (d >= 0xDC00 && d <= 0xDFFF)
            {
                c = 0x10000 + ((c - 0xD800) << 10) + (d - 0xDC00);
                i += 2;
            }
        }
        if (c > 0x10FFFF || (c >= 0xD800 && c <= 0xDFFF))
        {
            why = "byte " + std::to_string(i) + ": " + hex(c) + " is not a character";
            return false;
        }
        appendUtf8(out, c);
    }
    return true;
}

Utf8Check checkUtf8(std::string_view s)
{
    Utf8Check r;
    std::size_t i = 0;
    while (i < s.size())
    {
        // eight plain letters at once
        std::uint64_t w;
        while (i + 8 <= s.size())
        {
            std::memcpy(&w, s.data() + i, 8);
            const std::uint64_t zero = (w - 0x0101010101010101u) & ~w & 0x8080808080808080u;
            const std::uint64_t x = w ^ 0x2626262626262626u, amp = (x - 0x0101010101010101u) & ~x & 0x8080808080808080u;
            if ((w & 0x8080808080808080u) | zero | (r.characterReferences ? 0 : amp))
                break;
            i += 8;
        }
        for (const std::size_t stop = std::min(s.size(), i + 8); i < stop;)
        {
            const std::size_t n = s[i] == 0 ? 0 : utf8Length(s, i);
            if (n == 0)
            {
                r.ok = false;
                r.badAt = i;
                r.zero = s[i] == 0;
                return r;
            }
            if (s[i] == '&' && i + 1 < s.size() && s[i + 1] == '#')
                r.characterReferences = true;
            i += n;
        }
    }
    return r;
}

bool fromUtf8(std::string_view s, Encoding to, bool mark, std::string& out, std::string& why)
{
    out.clear();
    if (to == Encoding::Latin1 || to == Encoding::Windows1252)
    {
        // what the encoding doesn't have becomes &#NN; in texts and attribute values. The document is well-formed here
        enum { Text, Tag, Quote, Markup } state = Text;
        char quote = 0;
        std::string_view end;
        out.reserve(s.size());
        for (std::size_t i = 0; i < s.size();)
        {
            std::uint32_t c = 0;
            const std::size_t n = std::max<std::size_t>(1, utf8Length(s, i, &c));
            if (c < 0x80)
            {
                if (state == Text && c == '<')
                {
                    state = has(s, i, "<!") || has(s, i, "<?") ? Markup : Tag;
                    end = has(s, i, "<!--") ? "-->" : has(s, i, "<![CDATA[") ? "]]>" : has(s, i, "<?") ? "?>" : "";
                    if (state == Markup && end.empty()) // a doctype: its end is the > outside of brackets
                    {
                        std::size_t e = i;
                        for (int deep = 0; e < s.size() && !(s[e] == '>' && deep == 0); e++)
                            deep += s[e] == '[' ? 1 : s[e] == ']' ? -1 : 0;
                        end = s.substr(i, std::min(e + 1, s.size()) - i);
                        end = end.substr(end.size() - 1);
                        for (; i < e; i++)
                        {
                            if (byteAt(s, i) >= 0x80)
                            {
                                why = "the doctype has a character that doesn't exist in " + std::string(encodingName(to));
                                return false;
                            }
                            out += s[i];
                        }
                        out += '>';
                        i++;
                        state = Text;
                        continue;
                    }
                }
                else if (state == Tag && c == '>')
                    state = Text;
                else if (state == Tag && (c == '"' || c == '\''))
                {
                    state = Quote;
                    quote = static_cast<char>(c);
                }
                else if (state == Quote && s[i] == quote)
                    state = Tag;
                else if (state == Markup && c == '>' && i + 1 >= end.size() && s.compare(i + 1 - end.size(), end.size(), end) == 0)
                    state = Text;
                out += static_cast<char>(c);
                i++;
                continue;
            }
            int b = -1;
            if (to == Encoding::Windows1252)
                for (int k = 0; k < 32; k++)
                    if (k1252[k] == c)
                        b = 0x80 + k;
            if (b < 0 && c < 0x100 && (to == Encoding::Latin1 || c >= 0xA0))
                b = static_cast<int>(c);
            if (b >= 0)
                out += static_cast<char>(static_cast<std::uint8_t>(b));
            else if (state == Text || state == Quote)
                out += "&#" + std::to_string(c) + ";";
            else
            {
                why = std::string("a ") + (state == Tag ? "name" : "comment, CDATA section or instruction") + " has the character U+" + hex(c) + ", which doesn't exist in " + encodingName(to);
                return false;
            }
            i += n;
        }
        return true;
    }
    if (to == Encoding::Auto || to == Encoding::Utf8)
    {
        if (mark)
            out = "\xEF\xBB\xBF";
        out.append(s);
        return true;
    }
    const bool big = to == Encoding::Utf16BE || to == Encoding::Utf32BE;
    const int unit = to == Encoding::Utf16LE || to == Encoding::Utf16BE ? 2 : 4;
    auto put = [&](std::uint32_t v) {
        for (int k = 0; k < unit; k++)
            out += static_cast<char>(static_cast<std::uint8_t>(v >> 8 * (big ? unit - 1 - k : k)));
    };
    out.reserve((s.size() + 1) * static_cast<std::size_t>(unit));
    put(0xFEFF);
    for (std::size_t i = 0; i < s.size();)
    {
        std::uint32_t c = 0;
        i += std::max<std::size_t>(1, utf8Length(s, i, &c));
        if (unit == 2 && c >= 0x10000)
        {
            put(0xD800 + ((c - 0x10000) >> 10));
            put(0xDC00 + ((c - 0x10000) & 0x3FF));
        }
        else
            put(c);
    }
    return true;
}

// ---------------------------------------------------------------------------------------------------------------------
// Places
// ---------------------------------------------------------------------------------------------------------------------

Place placeOf(std::string_view s, std::size_t offset)
{
    offset = std::min(offset, s.size());
    Place p{1, 1};
    std::size_t i = has(s, 0, "\xEF\xBB\xBF") ? 3 : 0;
    for (; i < offset; i++)
    {
        if (s[i] == '\n' || (s[i] == '\r' && (i + 1 >= s.size() || s[i + 1] != '\n')))
        {
            p.line++;
            p.column = 1;
        }
        else if ((byteAt(s, i) & 0xC0) != 0x80)
            p.column++;
    }
    return p;
}

std::vector<std::uint32_t> lineStarts(std::string_view s)
{
    std::vector<std::uint32_t> v{0};
    for (std::size_t i = 0; i < s.size(); i++)
        if (s[i] == '\n' || (s[i] == '\r' && (i + 1 >= s.size() || s[i + 1] != '\n')))
            v.push_back(static_cast<std::uint32_t>(i + 1));
    return v;
}

namespace
{
bool nameEnds(char c) { return isSpace(c) || c == '>' || c == '/' || c == '<' || c == '=' || c == '"' || c == '\'' || c == 0; }
} // namespace

Scan scanTo(std::string_view s, std::size_t end)
{
    Scan r;
    end = std::min(end, s.size());
    auto reference = [&](std::size_t i) { // at "&#": is it a character?
        if (r.badReference)
            return;
        const bool hexa = i + 2 < s.size() && s[i + 2] == 'x';
        std::uint32_t v = 0;
        std::size_t k = i + (hexa ? 3 : 2), digits = 0;
        for (; k < s.size(); k++, digits++)
        {
            const char c = s[k];
            const int d = c >= '0' && c <= '9' ? c - '0' : hexa && (c | 32) >= 'a' && (c | 32) <= 'f' ? (c | 32) - 'a' + 10 : -1;
            if (d < 0)
                break;
            v = std::min<std::uint32_t>(v * (hexa ? 16 : 10) + static_cast<std::uint32_t>(d), 0x1000000);
        }
        if (k >= s.size() || s[k] != ';' || digits == 0)
            return; // no reference: it stays text
        if (v == 0 || v > 0x10FFFF || (v >= 0xD800 && v <= 0xDFFF))
        {
            r.badReference = true;
            r.badReferenceAt = i;
        }
    };
    std::size_t i = 0;
    while (i < end)
    {
        r.inside = Inside::Text;
        if (s[i] != '<')
        {
            if (s[i] == '&' && i + 1 < s.size() && s[i + 1] == '#')
                reference(i);
            i++;
            continue;
        }
        r.insideAt = i;
        const auto skip = [&](Inside what, std::string_view open, std::string_view close) {
            const std::size_t e = s.find(close, i + open.size());
            r.inside = what;
            i = e == std::string_view::npos ? s.size() : e + close.size();
        };
        if (has(s, i, "<!--"))
            skip(Inside::Comment, "<!--", "-->");
        else if (has(s, i, "<![CDATA["))
            skip(Inside::CData, "<![CDATA[", "]]>");
        else if (has(s, i, "<?"))
            skip(Inside::Instruction, "<?", "?>");
        else if (has(s, i, "<!"))
        {
            r.inside = Inside::Doctype;
            int deep = 0;
            char quote = 0;
            for (i += 2; i < s.size(); i++)
            {
                const char c = s[i];
                if (quote)
                    quote = c == quote ? static_cast<char>(0) : quote;
                else if (c == '"' || c == '\'')
                    quote = c;
                else if (c == '[')
                    deep++;
                else if (c == ']')
                    deep--;
                else if (c == '>' && deep <= 0)
                {
                    i++;
                    break;
                }
            }
        }
        else
        {
            r.inside = Inside::Tag;
            const std::size_t at = i;
            const bool closes = i + 1 < s.size() && s[i + 1] == '/';
            const std::size_t from = i + (closes ? 2 : 1);
            std::size_t to = from;
            while (to < s.size() && !nameEnds(s[to]))
                to++;
            char quote = 0;
            bool complete = false;
            for (i = to; i < end; i++)
            {
                const char c = s[i];
                if (quote)
                {
                    if (c == quote)
                        quote = 0;
                    else if (c == '&' && i + 1 < s.size() && s[i + 1] == '#')
                        reference(i);
                }
                else if (c == '"' || c == '\'')
                    quote = c;
                else if (c == '>')
                {
                    complete = true;
                    break;
                }
            }
            if (!complete)
                return r; // the place is inside this tag
            if (closes)
            {
                if (!r.open.empty())
                    r.open.pop_back();
            }
            else if (s[i - 1] != '/')
                r.open.push_back({s.substr(from, to - from), at});
            i++;
        }
        if (i > end || (i == end && i == s.size() && r.inside != Inside::Tag && s.back() != '>'))
            return r; // the place is inside this comment...
    }
    r.inside = Inside::Text;
    return r;
}

bool isName(std::string_view s)
{
    if (s.empty())
        return false;
    for (std::size_t i = 0; i < s.size();)
    {
        std::uint32_t c = 0;
        const std::size_t n = utf8Length(s, i, &c);
        if (n == 0)
            return false;
        const bool letter = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_' || c == ':' || (c >= 0xC0 && c != 0xD7 && c != 0xF7 && !(c >= 0x2000 && c <= 0x200B) && !(c >= 0x200E && c <= 0x206F) && c != 0x3000 && c < 0xF0000 && !(c >= 0xFFF0 && c <= 0xFFFF) && c != 0xFEFF);
        const bool later = (c >= '0' && c <= '9') || c == '-' || c == '.' || c == 0xB7;
        if (!letter && !(later && i > 0))
            return false;
        i += n;
    }
    return true;
}

// ---------------------------------------------------------------------------------------------------------------------
// Numbers
// ---------------------------------------------------------------------------------------------------------------------

namespace
{
// strtod and printf use the decimal point of the device's language if the game's process chose one
char decimalPoint()
{
#if defined(__ANDROID__) || defined(__EMSCRIPTEN__)
    return '.';
#else
    const lconv* l = std::localeconv();
    return l && l->decimal_point && l->decimal_point[0] ? l->decimal_point[0] : '.';
#endif
}
} // namespace

bool toNumber(std::string_view s, double& value)
{
    s = trimmed(s);
    if (s.empty() || s.size() > 400)
        return false;
    if (s == "INF" || s == "+INF" || s == "-INF")
    {
        value = s[0] == '-' ? -std::numeric_limits<double>::infinity() : std::numeric_limits<double>::infinity();
        return true;
    }
    if (s == "NaN")
    {
        value = std::numeric_limits<double>::quiet_NaN();
        return true;
    }
    std::size_t i = s[0] == '-' || s[0] == '+' ? 1 : 0, digits = 0;
    auto count = [&](std::size_t& n) {
        for (; i < s.size() && s[i] >= '0' && s[i] <= '9'; i++)
            n++;
    };
    count(digits);
    std::size_t point = std::string_view::npos;
    if (i < s.size() && s[i] == '.')
    {
        point = i++;
        count(digits);
    }
    if (digits == 0)
        return false;
    if (i < s.size() && (s[i] == 'e' || s[i] == 'E'))
    {
        i++;
        if (i < s.size() && (s[i] == '-' || s[i] == '+'))
            i++;
        std::size_t exponent = 0;
        count(exponent);
        if (exponent == 0)
            return false;
    }
    if (i != s.size())
        return false;
    std::string z(s);
    if (point != std::string_view::npos)
        z[point] = decimalPoint();
    value = std::strtod(z.c_str(), nullptr);
    return true;
}

bool toBool(std::string_view s, bool& value)
{
    s = trimmed(s);
    char b[6] = {};
    if (s.empty() || s.size() > 5)
        return false;
    for (std::size_t i = 0; i < s.size(); i++)
        b[i] = s[i] >= 'A' && s[i] <= 'Z' ? static_cast<char>(s[i] + 32) : s[i];
    const std::string_view v(b, s.size());
    const bool yes = v == "true" || v == "1" || v == "yes", no = v == "false" || v == "0" || v == "no";
    if (yes || no)
        value = yes;
    return yes || no;
}

std::string numberText(double v)
{
    if (std::isnan(v))
        return "NaN";
    if (std::isinf(v))
        return v < 0 ? "-INF" : "INF";
    if (v == 0)
        return "0"; // also for -0
    char b[64];
    if (std::fabs(v) < 1e15 && v == std::floor(v))
    {
        std::snprintf(b, sizeof b, "%.0f", v);
        return b;
    }
    const char point = decimalPoint();
    for (int digits = 15; digits <= 17; digits++)
    {
        std::snprintf(b, sizeof b, "%.*g", digits, v);
        if (std::strtod(b, nullptr) == v)
            break;
    }
    if (point != '.')
        for (char& c : b)
            if (c == point)
                c = '.';
    return b;
}

} // namespace gmxml
