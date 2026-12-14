// What the parts of the extension share: errors, handles, documents. Only the game's thread comes here
#pragma once

#include "GMXML_native.h"
#include "gmxml_pugi.h"
#include "gmxml_text.h"

#include <memory>
#include <string>
#include <string_view>
#include <unordered_map>
#include <vector>

namespace gmxml
{

using gm_enums::XmlError;
using gm_enums::XmlType;

// --- errors. Every function of the extension ends with fine() or fail()
void fine();
void fail(XmlError code, std::string message, int line = 0, int column = 0);
bool failed();

// --- native memory
struct Memory
{
    std::size_t used = 0, peak = 0, limit = 0;
    bool refused = false; // an allocation failed since the last watch()
};
extern Memory gMemory;
extern int gMaxDepth;
constexpr int kJsonDepth = 127; // structs and arrays inside each other: json_parse of GameMaker can't read more
void watchMemory();
bool outOfMemory(); // reports it
void setDefaultLimits();
void installAllocator();

// --- handles: a number is generation * 2^26 + slot. A slot's generation grows when it is freed, so an old number never fits again
struct Document;
struct Query;
enum class Kind : std::uint8_t
{
    Free,
    Document,
    Node,
    Attribute,
    Query
};
struct Slot
{
    void* pointer = nullptr;  // Document, Query, or pugixml's node or attribute
    void* owner = nullptr;    // the node that has the attribute
    std::uint32_t generation = 1;
    std::uint32_t document = 0; // slot of the document
    Kind kind = Kind::Free;
};

struct Document
{
    pugi::xml_document xml;
    std::unordered_map<const void*, std::uint32_t> slots; // nodes and attributes that have a handle
    std::vector<std::uint32_t> lines;                     // where the lines of the loaded text begin
    std::uint32_t slot = 0;
    bool fragment = false;                                // may have several root elements
};

// What a handle stands for. Empty if there was an error
struct Ref
{
    Document* doc = nullptr;
    pugi::xml_node node;
    pugi::xml_attribute attribute; // then node is its element
    explicit operator bool() const { return doc != nullptr; }
    bool isDocument() const { return node.type() == pugi::node_document && !attribute; }
};

enum class Want
{
    Any,       // also an attribute
    Node,      // not an attribute
    Parent,    // an element or a document
    Element
};
Ref resolve(double handle, Want want = Want::Any);
bool alive(double handle);
Ref quietly(double handle); // like resolve, without an error

double handleOf(Document& d, const pugi::xml_node& n);
double handleOf(Document& d, const pugi::xml_node& owner, const pugi::xml_attribute& a);
void forgetNode(Document& d, const pugi::xml_node& n); // with everything inside
void forgetAttribute(Document& d, const pugi::xml_attribute& a);
void repoint(Document& from, const pugi::xml_node& a, Document& to, const pugi::xml_node& b); // the handles of a tree now mean its copy

void repoint(Document& from, const pugi::xml_attribute& a, Document& to, const pugi::xml_node& owner, const pugi::xml_attribute& b);

double addSlot(Kind k, void* p);
Document* documentWith(const void* root); // by pugixml's root node
double newDocument(std::unique_ptr<Document> d);
Query* queryOf(double handle);
void destroyQuery(Query* q);
extern double gAdhoc; // the hidden query of calls that give XPath as a text; 0 at first
std::size_t countSlots(Kind k);

// Bytes or handles for GML, until __xml_take
std::string& prepared();

// Walks a tree in document order. f(node, depth) returns false to leave out what is inside
template <class F> void walk(const pugi::xml_node& top, F f)
{
    pugi::xml_node n = top;
    int depth = 0;
    while (n)
    {
        if (f(n, depth) && n.first_child())
        {
            n = n.first_child();
            depth++;
            continue;
        }
        while (n != top && !n.next_sibling())
        {
            n = n.parent();
            depth--;
        }
        if (n == top)
            return;
        n = n.next_sibling();
    }
}

inline bool isText(const pugi::xml_node& n) { return n.type() == pugi::node_pcdata || n.type() == pugi::node_cdata; }
void appendText(const pugi::xml_node& n, std::string& out); // of everything inside
int depthOf(const pugi::xml_node& n);
pugi::xml_attribute findAttribute(const pugi::xml_node& n, std::string_view name);

// Reads text into d. Reports errors, with source (a file name, or "")
bool parse(Document& d, std::string_view bytes, Encoding encoding, int flags, std::string_view source);

} // namespace gmxml
