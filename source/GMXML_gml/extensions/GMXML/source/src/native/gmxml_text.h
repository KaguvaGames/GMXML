// Text: encodings, places in a text, numbers. Knows nothing about documents
#pragma once

#include <cstddef>
#include <cstdint>
#include <string>
#include <string_view>
#include <vector>

namespace gmxml
{

enum class Encoding
{
    Auto = 0,
    Utf8,
    Utf16LE,
    Utf16BE,
    Utf32LE,
    Utf32BE,
    Latin1,
    Windows1252
};

inline bool isSpace(char c) { return c == ' ' || c == '\t' || c == '\n' || c == '\r'; }
bool isBlank(std::string_view s);
std::string_view trimmed(std::string_view s);

// Finds out how a file is written. declared: what its declaration says, as it is there
Encoding detectEncoding(std::string_view bytes, std::string& declared);

// Bytes in another encoding to UTF-8. false: they are not valid, why says what is wrong
bool toUtf8(std::string_view bytes, Encoding from, std::string& out, std::string& why);

struct Utf8Check
{
    bool ok = true;
    std::size_t badAt = 0;          // first byte that isn't UTF-8, or a zero
    bool zero = false;              // it is a zero
    bool characterReferences = false; // there is a "&#" somewhere
};
Utf8Check checkUtf8(std::string_view s);

// A saved document (UTF-8) to another encoding. false: a character in a name, comment, CDATA or instruction doesn't exist in it
bool fromUtf8(std::string_view xml, Encoding to, bool mark, std::string& out, std::string& why);
const char* encodingName(Encoding e);

void appendUtf8(std::string& out, std::uint32_t c);

struct Place
{
    int line = 0, column = 0;
};
// Line and character, both from 1. Lines end with \n, \r\n or \r
Place placeOf(std::string_view text, std::size_t offset);
std::vector<std::uint32_t> lineStarts(std::string_view text);

// What is open at a place in a text: for messages about XML that isn't well-formed
struct Open
{
    std::string_view name;
    std::size_t at;
};
enum class Inside
{
    Text,
    Tag,
    Comment,
    CData,
    Instruction,
    Doctype
};
struct Scan
{
    std::vector<Open> open;
    Inside inside = Inside::Text;
    std::size_t insideAt = 0;         // where that tag, comment... begins
    bool badReference = false;        // a reference such as &#0; that is no character
    std::size_t badReferenceAt = 0;
};
Scan scanTo(std::string_view text, std::size_t end);

// XML allows almost every letter in a name, but no spaces, quotes or symbols such as <
bool isName(std::string_view s);

// A whole text as a number: digits with an optional sign, point and exponent; INF, -INF, NaN. No other letters, no hexadecimal
bool toNumber(std::string_view s, double& value);
bool toBool(std::string_view s, bool& value); // true, false, yes, no, 1, 0
std::string numberText(double v);

} // namespace gmxml
