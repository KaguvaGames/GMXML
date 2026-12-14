#include "gmxml_state.h"

#include "core/GMExtUtils.h"

#include <algorithm>
#include <cstdlib>

namespace gmxml
{

// ---------------------------------------------------------------------------------------------------------------------
// Errors
// ---------------------------------------------------------------------------------------------------------------------

namespace
{
XmlError gCode = XmlError::Ok;
std::string gMessage;
int gLine = 0, gColumn = 0;
int gWarnings = 0;
} // namespace

void fine()
{
    if (gCode == XmlError::Ok)
        return;
    gCode = XmlError::Ok;
    gMessage.clear();
    gLine = gColumn = 0;
}

void fail(XmlError code, std::string message, int line, int column)
{
    gCode = code;
    gMessage = std::move(message);
    gLine = line;
    gColumn = column;
}

bool failed() { return gCode != XmlError::Ok; }

// ---------------------------------------------------------------------------------------------------------------------
// Memory: pugixml's, with a limit, so a file of other people can't take all there is
// ---------------------------------------------------------------------------------------------------------------------

Memory gMemory;
int gMaxDepth = 0;

namespace
{
constexpr std::size_t kHead = 16; // the size, in front of each block; keeps the alignment

void* take(std::size_t n)
{
    if (n > gMemory.limit || gMemory.used > gMemory.limit - n)
    {
        gMemory.refused = true;
        return nullptr;
    }
    char* p = static_cast<char*>(std::malloc(n + kHead));
    if (!p)
    {
        gMemory.refused = true;
        return nullptr;
    }
    *reinterpret_cast<std::size_t*>(p) = n;
    gMemory.used += n;
    if (gMemory.used > gMemory.peak)
        gMemory.peak = gMemory.used;
    return p + kHead;
}

void give(void* p)
{
    if (!p)
        return;
    char* b = static_cast<char*>(p) - kHead;
    gMemory.used -= *reinterpret_cast<std::size_t*>(b);
    std::free(b);
}
} // namespace

void setDefaultLimits()
{
    gMaxDepth = 1000;
#if defined(__EMSCRIPTEN__)
    gMemory.limit = std::size_t{512} << 20;
#else
    gMemory.limit = std::size_t{1024} << 20;
#endif
}

void installAllocator()
{
    static bool once = false;
    if (once)
        return;
    once = true;
    setDefaultLimits();
    pugi::set_memory_management_functions(take, give);
}

void watchMemory() { gMemory.refused = false; }

bool outOfMemory()
{
    if (!gMemory.refused)
        return false;
    fail(XmlError::OutOfMemory, "not enough memory: the documents have " + std::to_string(gMemory.used >> 20) + " MB, the limit is " + std::to_string(gMemory.limit >> 20) +
                                    " MB (xml_set_limits)");
    return true;
}

// ---------------------------------------------------------------------------------------------------------------------
// Handles
// ---------------------------------------------------------------------------------------------------------------------

namespace
{
constexpr double kSlots = 67108864.0; // 2^26
constexpr std::uint32_t kLastGeneration = (1u << 27) - 1;

std::vector<Slot> gSlots;
std::vector<std::uint32_t> gFree;
std::size_t gCounts[5] = {};

double number(std::uint32_t slot) { return gSlots[slot].generation * kSlots + slot; }

std::uint32_t takeSlot(Kind k, void* p, std::uint32_t document, void* owner)
{
    std::uint32_t i;
    if (!gFree.empty())
    {
        i = gFree.back();
        gFree.pop_back();
    }
    else
    {
        if (gSlots.size() >= static_cast<std::size_t>(kSlots))
            return UINT32_MAX;
        i = static_cast<std::uint32_t>(gSlots.size());
        gSlots.emplace_back();
    }
    Slot& s = gSlots[i];
    s.pointer = p;
    s.owner = owner;
    s.document = document;
    s.kind = k;
    gCounts[static_cast<int>(k)]++;
    return i;
}

void freeSlot(std::uint32_t i)
{
    Slot& s = gSlots[i];
    gCounts[static_cast<int>(s.kind)]--;
    s.pointer = s.owner = nullptr;
    s.kind = Kind::Free;
    if (s.generation < kLastGeneration) // a slot that was used 134 million times is retired
    {
        s.generation++;
        gFree.push_back(i);
    }
    else
        s.generation = 0;
}

Slot* slotOf(double h)
{
    if (!(h >= kSlots) || h >= kSlots * (1u << 27))
        return nullptr;
    const auto v = static_cast<std::uint64_t>(h);
    if (static_cast<double>(v) != h)
        return nullptr;
    const auto i = static_cast<std::uint32_t>(v & ((1u << 26) - 1)), g = static_cast<std::uint32_t>(v >> 26);
    if (i >= gSlots.size() || gSlots[i].generation != g || gSlots[i].kind == Kind::Free)
        return nullptr;
    return &gSlots[i];
}

// A mistake in the game's code: also in the log, because nobody may look at xml_last_error()
void mistake(XmlError code, const std::string& message)
{
    fail(code, message);
    if (gWarnings < 20)
    {
        gWarnings++;
        gm::log::Write(gm::log::Level::Warning, "GMXML", "xml", "%s", message.c_str());
    }
}

void badHandle(double h)
{
    if (h == 0)
        fail(XmlError::Nothing, "0 is no node: the call that should have given it found nothing");
    else
        mistake(XmlError::InvalidHandle, slotOf(h) ? "this handle is a query, not a node"
                                                    : "no such node: it was removed, its document was destroyed, or " + numberText(h) + " never was a handle");
}

Ref refOf(const Slot& s)
{
    Ref r;
    if (s.kind == Kind::Document)
    {
        r.doc = static_cast<Document*>(s.pointer);
        r.node = r.doc->xml;
    }
    else if (s.kind == Kind::Node || s.kind == Kind::Attribute)
    {
        r.doc = static_cast<Document*>(gSlots[s.document].pointer);
        r.node = pugi::xml_node(static_cast<pugi::xml_node_struct*>(s.kind == Kind::Node ? s.pointer : s.owner));
        if (s.kind == Kind::Attribute)
            r.attribute = pugi::xml_attribute(static_cast<pugi::xml_attribute_struct*>(s.pointer));
    }
    return r;
}
} // namespace

bool alive(double h) { return slotOf(h) != nullptr; }

Ref quietly(double h)
{
    const Slot* s = slotOf(h);
    return s ? refOf(*s) : Ref{};
}

Ref resolve(double h, Want want)
{
    const Ref r = quietly(h);
    if (!r)
    {
        badHandle(h);
        return r;
    }
    const char* needs = nullptr;
    if (want != Want::Any && r.attribute)
        needs = want == Want::Element ? "an element is needed here" : "a node is needed here";
    else if (want == Want::Element && r.node.type() != pugi::node_element)
        needs = "an element is needed here";
    else if (want == Want::Parent && r.node.type() != pugi::node_element && r.node.type() != pugi::node_document)
        needs = "an element or a document is needed here";
    if (needs)
    {
        static const char* const names[] = {"nothing", "a document", "an element", "a text", "a CDATA section", "a comment", "an instruction", "the XML declaration", "a doctype"};
        mistake(XmlError::WrongType, std::string(needs) + ", this handle is " + (r.attribute ? "an attribute" : names[r.node.type()]));
        return {};
    }
    fine();
    return r;
}

double handleOf(Document& d, const pugi::xml_node& n)
{
    if (!n)
        return 0;
    if (n.type() == pugi::node_document)
        return number(d.slot);
    const auto [it, fresh] = d.slots.try_emplace(n.internal_object(), 0);
    if (fresh)
        it->second = takeSlot(Kind::Node, n.internal_object(), d.slot, nullptr);
    if (it->second != UINT32_MAX)
        return number(it->second);
    d.slots.erase(it);
    fail(XmlError::OutOfMemory, "more than 67 million handles");
    return 0;
}

double handleOf(Document& d, const pugi::xml_node& owner, const pugi::xml_attribute& a)
{
    if (!a)
        return 0;
    const auto [it, fresh] = d.slots.try_emplace(a.internal_object(), 0);
    if (fresh)
        it->second = takeSlot(Kind::Attribute, a.internal_object(), d.slot, owner.internal_object());
    if (it->second != UINT32_MAX)
        return number(it->second);
    d.slots.erase(it);
    fail(XmlError::OutOfMemory, "more than 67 million handles");
    return 0;
}

void forgetAttribute(Document& d, const pugi::xml_attribute& a)
{
    const auto it = d.slots.find(a.internal_object());
    if (it == d.slots.end())
        return;
    freeSlot(it->second);
    d.slots.erase(it);
}

void forgetNode(Document& d, const pugi::xml_node& top)
{
    if (d.slots.empty())
        return;
    walk(top, [&](const pugi::xml_node& n, int) {
        const auto it = d.slots.find(n.internal_object());
        if (it != d.slots.end())
        {
            freeSlot(it->second);
            d.slots.erase(it);
        }
        for (pugi::xml_attribute a = n.first_attribute(); a; a = a.next_attribute())
            forgetAttribute(d, a);
        return !d.slots.empty();
    });
}

namespace
{
void change(Document& from, const void* old, Document& to, void* now, void* owner)
{
    const auto it = from.slots.find(old);
    if (it == from.slots.end())
        return;
    const std::uint32_t i = it->second;
    from.slots.erase(it);
    Slot& s = gSlots[i];
    s.pointer = now;
    s.owner = owner;
    s.document = to.slot;
    to.slots[now] = i;
}
} // namespace

void repoint(Document& from, const pugi::xml_node& top, Document& to, const pugi::xml_node& copy)
{
    pugi::xml_node b = copy;
    int before = 0;
    bool first = true;
    walk(top, [&](const pugi::xml_node& a, int depth) {
        // the copy has the same shape, so it can be walked in step
        if (!first)
        {
            if (depth > before)
                b = b.first_child();
            else
            {
                for (int i = depth; i < before; i++)
                    b = b.parent();
                b = b.next_sibling();
            }
        }
        first = false;
        before = depth;
        change(from, a.internal_object(), to, b.internal_object(), nullptr);
        pugi::xml_attribute y = b.first_attribute();
        for (pugi::xml_attribute x = a.first_attribute(); x && y; x = x.next_attribute(), y = y.next_attribute())
            change(from, x.internal_object(), to, y.internal_object(), b.internal_object());
        return true;
    });
}

void repoint(Document& from, const pugi::xml_attribute& a, Document& to, const pugi::xml_node& owner, const pugi::xml_attribute& b)
{
    change(from, a.internal_object(), to, b.internal_object(), owner.internal_object());
}

double addSlot(Kind k, void* p)
{
    const std::uint32_t i = takeSlot(k, p, 0, nullptr);
    if (i == UINT32_MAX)
    {
        fail(XmlError::OutOfMemory, "more than 67 million handles");
        return 0;
    }
    return number(i);
}

double newDocument(std::unique_ptr<Document> d)
{
    const double h = addSlot(Kind::Document, d.get());
    if (h == 0)
        return 0;
    d->slot = static_cast<std::uint32_t>(slotOf(h) - gSlots.data());
    d.release(); // the slot has it now
    return h;
}

Document* documentWith(const void* root)
{
    for (const Slot& s : gSlots)
        if (s.kind == Kind::Document && static_cast<Document*>(s.pointer)->xml.internal_object() == root)
            return static_cast<Document*>(s.pointer);
    return nullptr;
}

Query* queryOf(double h)
{
    const Slot* s = slotOf(h);
    if (s && s->kind == Kind::Query)
        return static_cast<Query*>(s->pointer);
    if (h == 0)
        fail(XmlError::Nothing, "0 is no query: it was not created");
    else
        mistake(XmlError::InvalidHandle, s ? "this handle is a node, not a query" : "no such query: it was destroyed, or " + numberText(h) + " never was a handle");
    return nullptr;
}

std::size_t countSlots(Kind k) { return gCounts[static_cast<int>(k)]; }

std::string& prepared()
{
    static std::string s;
    return s;
}

int depthOf(const pugi::xml_node& n)
{
    int d = 0;
    for (pugi::xml_node p = n.parent(); p; p = p.parent())
        d++;
    return d;
}

void appendText(const pugi::xml_node& top, std::string& out)
{
    walk(top, [&](const pugi::xml_node& n, int) {
        if (isText(n))
            out += n.value();
        return true;
    });
}

namespace
{
void destroy(Slot& s)
{
    const auto i = static_cast<std::uint32_t>(&s - gSlots.data());
    if (s.kind == Kind::Document)
    {
        const std::unique_ptr<Document> d(static_cast<Document*>(s.pointer));
        for (const auto& e : d->slots)
            freeSlot(e.second);
        freeSlot(i);
    }
    else
    {
        destroyQuery(static_cast<Query*>(s.pointer));
        freeSlot(i);
    }
}
} // namespace

} // namespace gmxml

// ---------------------------------------------------------------------------------------------------------------------
// GML
// ---------------------------------------------------------------------------------------------------------------------

using namespace gmxml;

std::string xml_get_version() { return "GMXML 1.0.0 (pugixml 1.16)"; }
bool xml_is_ready() { return true; }
std::int32_t xml_last_error_code() { return static_cast<std::int32_t>(gCode); }
std::string xml_last_error() { return gMessage; }
std::int32_t xml_error_line() { return gLine; }
std::int32_t xml_error_column() { return gColumn; }

bool xml_set_limits(std::int32_t max_depth, double max_megabytes)
{
    installAllocator();
    if (max_depth < 0 || max_depth > 100000 || !(max_megabytes >= 0) || max_megabytes > 1e6)
    {
        fail(XmlError::InvalidArgument, "max_depth must be 0 to 100000, max_megabytes 0 to 1000000");
        return false;
    }
    setDefaultLimits();
    if (max_depth > 0)
        gMaxDepth = max_depth;
    if (max_megabytes > 0)
    {
        const double most = sizeof(std::size_t) < 8 ? 2047 : 1e6;
        gMemory.limit = static_cast<std::size_t>(std::min(max_megabytes, most) * 1048576.0);
    }
    fine();
    return true;
}

std::optional<gm_structs::XmlInfo> xml_get_info()
{
    gm_structs::XmlInfo o;
    o.documents = static_cast<double>(countSlots(Kind::Document));
    o.queries = static_cast<double>(countSlots(Kind::Query) - (alive(gAdhoc) ? 1 : 0));
    o.handles = static_cast<double>(countSlots(Kind::Node) + countSlots(Kind::Attribute));
    o.bytes = static_cast<double>(gMemory.used);
    o.peak_bytes = static_cast<double>(gMemory.peak);
    fine();
    return o;
}

void xml_shutdown()
{
    for (std::size_t i = 0; i < gSlots.size(); i++)
        if (gSlots[i].kind == Kind::Document || gSlots[i].kind == Kind::Query)
            destroy(gSlots[i]);
    prepared() = std::string();
    fine();
}

double __xml_fail(std::int32_t code, std::string_view message)
{
    fail(static_cast<XmlError>(code), std::string(message));
    return 0;
}

bool xml_exists(double handle) { return alive(handle); }

bool xml_destroy(double handle)
{
    Slot* s = slotOf(handle);
    if (!s)
        badHandle(handle);
    else if (s->kind != Kind::Document && s->kind != Kind::Query)
        mistake(XmlError::WrongType, "xml_destroy is for documents and queries: use xml_remove for a node or an attribute");
    else
    {
        destroy(*s);
        fine();
        return true;
    }
    return false;
}
