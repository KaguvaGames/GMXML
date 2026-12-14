// XPath 1.0: compiled queries and their variables
#include "gmxml_state.h"
#include "gmxml_web.h"

#include <algorithm>
#include <cstring>
#include <map>

namespace gmxml
{

struct Variable
{
    pugi::xpath_value_type type = pugi::xpath_type_node_set; // what XPath allows everywhere, until there is a value
    bool given = false;
    double number = 0;
    bool yes = false;
    std::string text;
    std::vector<double> nodes; // handles, because the nodes may be removed before the query runs
};

struct Query
{
    std::string text;
    std::map<std::string, Variable, std::less<>> variables; // the names in the query
    std::unique_ptr<pugi::xpath_variable_set> set;
    std::unique_ptr<pugi::xpath_query> query; // null: has to be compiled (again)
};

double gAdhoc = 0;

void destroyQuery(Query* q) { delete q; }

namespace
{

bool inName(char c)
{
    return static_cast<std::uint8_t>(c) >= 0x80 || c == '_' || c == '-' || c == '.' || (c >= '0' && c <= '9') || ((c | 32) >= 'a' && (c | 32) <= 'z');
}

// The names behind $ signs, outside of quotes
void findVariables(Query& q)
{
    const std::string& s = q.text;
    char quote = 0;
    for (std::size_t i = 0; i < s.size(); i++)
    {
        if (quote)
        {
            if (s[i] == quote)
                quote = 0;
            continue;
        }
        if (s[i] == '"' || s[i] == '\'')
            quote = s[i];
        if (s[i] != '$')
            continue;
        std::size_t e = i + 1;
        while (e < s.size() && (inName(s[e]) || (s[e] == ':' && e + 1 < s.size() && inName(s[e + 1]))))
            e++;
        if (e > i + 1)
            q.variables.try_emplace(s.substr(i + 1, e - i - 1));
        i = e - 1;
    }
}

bool compile(Query& q)
{
    if (q.query)
        return true;
    q.set = std::make_unique<pugi::xpath_variable_set>();
    for (const auto& [name, v] : q.variables)
        q.set->add(name.c_str(), v.type); // pugixml has to know the types
    watchMemory();
    q.query = std::make_unique<pugi::xpath_query>(q.text.c_str(), q.set.get());
    if (outOfMemory())
    {
        q.query.reset();
        return false;
    }
    const pugi::xpath_parse_result& r = q.query->result();
    if (r)
        return true;
    const auto at = static_cast<std::size_t>(std::max<std::ptrdiff_t>(r.offset, 0));
    const int column = placeOf(q.text, at).column;
    fail(XmlError::BadQuery, "XPath " + q.text + ", character " + std::to_string(column) + ": " + r.description(), 1, column);
    q.query.reset();
    return false;
}

pugi::xpath_node contextOf(const Ref& r) { return r.attribute ? pugi::xpath_node(r.attribute, r.node) : pugi::xpath_node(r.node); }

// d: the document of the last one, usually also of this one
double handleOfResult(const pugi::xpath_node& n, Document*& d)
{
    const pugi::xml_node owner = n.attribute() ? n.parent() : n.node();
    if (!owner)
        return 0;
    const void* root = owner.root().internal_object();
    if (!d || d->xml.internal_object() != root)
        d = documentWith(root);
    return !d ? 0 : n.attribute() ? handleOf(*d, owner, n.attribute()) : handleOf(*d, owner);
}

bool giveValue(Query& q, const std::string& name, const Variable& v)
{
    const char* n = name.c_str();
    if (v.type == pugi::xpath_type_number)
        return q.set->set(n, v.number);
    if (v.type == pugi::xpath_type_boolean)
        return q.set->set(n, v.yes);
    if (v.type == pugi::xpath_type_string)
        return q.set->set(n, v.text.c_str());
    std::vector<pugi::xpath_node> nodes;
    for (const double h : v.nodes)
    {
        const Ref r = quietly(h);
        if (!r)
        {
            fail(XmlError::InvalidHandle, "a node in the variable $" + name + " was removed, or its document destroyed");
            return false;
        }
        nodes.push_back(contextOf(r));
    }
    return q.set->set(n, pugi::xpath_node_set(nodes.data(), nodes.data() + nodes.size()));
}

// Ready to run: compiled, and every variable has its value
Query* prepare(double query, const Ref& context)
{
    Query* q = context ? queryOf(query) : nullptr;
    if (!q)
        return nullptr;
    for (const auto& [name, v] : q->variables)
        if (!v.given)
        {
            // a query that is written wrong should say that first
            if (compile(*q))
                fail(XmlError::BadQuery, "XPath " + q->text + ": the variable $" + name + " has no value");
            return nullptr;
        }
    if (!compile(*q))
        return nullptr;
    fine();
    watchMemory();
    for (const auto& [name, v] : q->variables)
        if (!giveValue(*q, name, v))
        {
            if (!failed() && !outOfMemory())
                fail(XmlError::BadQuery, "the variable $" + name + " could not be set");
            return nullptr;
        }
    return q;
}

bool givesNodes(const Query& q)
{
    if (q.query->return_type() == pugi::xpath_type_node_set)
        return true;
    fail(XmlError::BadQuery, "XPath " + q.text + " doesn't give nodes: use xml_evaluate");
    return false;
}

Variable* variable(double query, std::string_view name, pugi::xpath_value_type type)
{
    Query* q = queryOf(query);
    if (!q)
        return nullptr;
    const auto it = q->variables.find(name);
    if (it == q->variables.end())
    {
        fail(XmlError::InvalidArgument, "XPath " + q->text + " has no variable $" + std::string(name));
        return nullptr;
    }
    Variable& v = it->second;
    if (v.type != type)
    {
        v.type = type;
        q->query.reset(); // it was compiled for another type
    }
    v.given = true;
    fine();
    return &v;
}

} // namespace
} // namespace gmxml

using namespace gmxml;

double __xml_query_create(std::string_view xpath)
{
    installAllocator();
    auto q = std::make_unique<Query>();
    q->text = xpath;
    findVariables(*q);
    if (!compile(*q))
        return 0;
    fine();
    const double h = addSlot(Kind::Query, q.get());
    if (h != 0)
        q.release(); // the slot has it now
    return h;
}

double __xml_query_adhoc(std::string_view xpath)
{
    installAllocator();
    if (!alive(gAdhoc))
    {
        auto fresh = std::make_unique<Query>();
        gAdhoc = addSlot(Kind::Query, fresh.get());
        if (gAdhoc == 0)
            return 0;
        fresh.release();
    }
    Query* q = queryOf(gAdhoc);
    if (q->text != xpath)
    {
        *q = Query{};
        q->text = xpath;
        findVariables(*q);
    }
    for (auto& e : q->variables)
        e.second.given = false;
    fine();
    return gAdhoc;
}

bool __xml_query_set_string(double query, std::string_view name, std::string_view value)
{
    Variable* v = variable(query, name, pugi::xpath_type_string);
    if (v)
        v->text = value;
    return v != nullptr;
}

bool __xml_query_set_number(double query, std::string_view name, double value)
{
    Variable* v = variable(query, name, pugi::xpath_type_number);
    if (v)
        v->number = value;
    return v != nullptr;
}

bool __xml_query_set_bool(double query, std::string_view name, bool value)
{
    Variable* v = variable(query, name, pugi::xpath_type_boolean);
    if (v)
        v->yes = value;
    return v != nullptr;
}

bool __xml_query_set_nodes(double query, std::string_view name, gm::wire::GMBuffer buffer, double count)
{
    if (!(count >= 0) || count * sizeof(double) > static_cast<double>(buffer.length()))
    {
        fail(XmlError::InvalidArgument, "count is larger than the buffer");
        return false;
    }
    Variable* v = variable(query, name, pugi::xpath_type_node_set);
    if (!v)
        return false;
    v->nodes.resize(static_cast<std::size_t>(count));
    const std::size_t bytes = v->nodes.size() * sizeof(double);
    webReading(buffer.data(), bytes);
    if (bytes > 0)
        std::memcpy(v->nodes.data(), buffer.data(), bytes);
    return true;
}

double __xml_select(double query, double node)
{
    std::string& out = prepared();
    out.clear();
    const Ref r = resolve(node);
    const Query* q = prepare(query, r);
    if (!q || !givesNodes(*q))
        return -1;
    pugi::xpath_node_set found = q->query->evaluate_node_set(contextOf(r));
    if (outOfMemory())
        return -1;
    found.sort(); // in the order of the document, also after | and axes that go backwards
    Document* d = r.doc;
    for (const pugi::xpath_node& n : found)
    {
        const double h = handleOfResult(n, d);
        out.append(reinterpret_cast<const char*>(&h), sizeof h);
    }
    return static_cast<double>(found.size());
}

double __xml_select_first(double query, double node)
{
    const Ref r = resolve(node);
    const Query* q = prepare(query, r);
    if (!q || !givesNodes(*q))
        return 0;
    const pugi::xpath_node n = q->query->evaluate_node(contextOf(r));
    Document* d = r.doc;
    return outOfMemory() ? 0 : handleOfResult(n, d);
}

std::int32_t __xml_query_type(double query)
{
    Query* q = queryOf(query);
    return q && compile(*q) ? static_cast<std::int32_t>(q->query->return_type()) : 0;
}

double __xml_evaluate_number(double query, double node)
{
    const Ref r = resolve(node);
    const Query* q = prepare(query, r);
    if (!q)
        return 0;
    const double v = q->query->evaluate_number(contextOf(r));
    return outOfMemory() ? 0 : v;
}

std::string __xml_evaluate_string(double query, double node)
{
    const Ref r = resolve(node);
    const Query* q = prepare(query, r);
    if (!q)
        return "";
    const std::string s = q->query->evaluate_string(contextOf(r));
    // pugixml's substring() and translate() count bytes: half a letter would not be a valid string
    std::string good;
    for (std::string_view rest = s;;)
    {
        const Utf8Check c = checkUtf8(rest);
        good += rest.substr(0, c.ok ? rest.size() : c.badAt);
        if (c.ok)
            return outOfMemory() ? std::string() : good;
        rest.remove_prefix(c.badAt + 1);
    }
}

bool __xml_evaluate_bool(double query, double node)
{
    const Ref r = resolve(node);
    const Query* q = prepare(query, r);
    if (!q)
        return false;
    const bool v = q->query->evaluate_boolean(contextOf(r));
    return !outOfMemory() && v;
}
