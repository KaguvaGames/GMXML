// Tests the C++ part without GameMaker, for use with the address and undefined behaviour sanitizers (run.sh).
// The GML autotest covers the functions a game calls; this is for wrong, hostile and random input
#include "gmxml_state.h"

#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <random>

static int gBad = 0, gGood = 0;
static void check(bool ok, const std::string& what)
{
    (ok ? gGood : gBad)++;
    if (!ok)
        std::printf("FAILED %s   [error %d: %s]\n", what.c_str(), xml_last_error_code(), xml_last_error().c_str());
}
static void same(const std::string& a, const std::string& b, const std::string& what) { check(a == b, what + ": got |" + a + "| wanted |" + b + "|"); }

static std::string str(double n, int format = 1 | 2, int encoding = 0, const char* indent = "\t")
{
    return __xml_save(n, format, encoding, indent) < 0 ? "ERROR" : __xml_take_string();
}
static double bytes(std::string s, int encoding = 0, int flags = 0, const char* name = "")
{
    return __xml_load_buffer(gm::wire::GMBuffer(s.data(), s.size()), 0, -1, encoding, flags, name);
}
static std::vector<double> taken(double n)
{
    std::vector<double> v(n > 0 ? static_cast<std::size_t>(n) : 0);
    __xml_take(gm::wire::GMBuffer(v.data(), v.size() * 8));
    return v;
}
static void wrong(const std::string& text, int code, int line, int column, const std::string& part, int flags = 0)
{
    const double d = bytes(text, 0, flags);
    const std::string shown = text.size() > 60 ? text.substr(0, 60) + "..." : text;
    check(d == 0 && xml_last_error_code() == code, "refused: " + shown);
    check(xml_error_line() == line && xml_error_column() == column, "place of " + shown + " is " + std::to_string(xml_error_line()) + ":" + std::to_string(xml_error_column()));
    check(xml_last_error().find(part) != std::string::npos, "message of " + shown + " has '" + part + "'");
    if (d != 0)
        xml_destroy(d);
}

static void errors()
{
    wrong("", -6, 0, 0, "empty");
    wrong("  \n ", -6, 0, 0, "empty");
    wrong("<!-- x -->", -6, 0, 0, "no element");
    wrong("hello", -6, 1, 1, "text where the root");
    wrong("<a/>\n  hello", -6, 2, 3, "text after the root");
    wrong("<a/>\n <b/>", -6, 2, 2, "second root element, <b>");
    wrong("<a>\n\t<b>\n\t</c>\n</a>", -6, 3, 2, "</c> can't close <b> from line 2");
    wrong("<a>\n  <b>\n", -6, 2, 3, "<b> is never closed");
    wrong("</a>", -6, 1, 1, "closes nothing");
    wrong("<a x=1/>", -6, 1, 6, "attribute of <a>");
    wrong("<a x='1/>", -6, 1, 6, "no closing '");
    wrong("<a\n  x='1'", -6, 1, 1, "ends inside <a>");
    wrong("<a x=>", -6, 1, 6, "attribute of <a>");
    wrong("<a", -6, 1, 1, "ends inside <a>");
    wrong("<a></a", -6, 1, 4, "ends inside");
    wrong("<a>\n<!-- x </a>", -6, 2, 1, "comment");
    wrong("<a>\n<![CDATA[ x </a>", -6, 2, 1, "CDATA");
    wrong("<a>1 < 2</a>", -6, 1, 6, "&lt;");
    wrong("<a>&#0;</a>", -6, 1, 4, "character reference");
    wrong("<a>&#xD800;</a>", -6, 1, 4, "character reference");
    wrong("<a>&#x110000;</a>", -6, 1, 4, "character reference");
    wrong("<a>\n&#99999999999999999999;</a>", -6, 2, 1, "character reference");
    wrong(std::string("<a>b\0c</a>", 10), -6, 1, 5, "zero byte");
    wrong("<a>\xC3\xB1\n\xF1 </a>", -8, 2, 1, "not valid UTF-8");
    wrong("<?xml version='1.0' encoding='KOI8-R'?>\n<a>\xF1</a>", -8, 2, 4, "KOI8-R");
    wrong("<!DOCTYPE a [ <!ELEMENT a", -6, 1, 1, "doctype");
    wrong("<a\xC3\xB1/><b>", -6, 1, 6, "<b> is never closed");
}

static void entities()
{
    // No entity is ever expanded or fetched
    std::string bomb = "<?xml version=\"1.0\"?>\n<!DOCTYPE lolz [\n<!ENTITY lol \"lol\">\n";
    for (int i = 1; i < 10; i++)
    {
        bomb += "<!ENTITY lol" + std::to_string(i) + " \"";
        for (int k = 0; k < 10; k++)
            bomb += "&lol" + (i > 1 ? std::to_string(i - 1) : std::string()) + ";";
        bomb += "\">\n";
    }
    bomb += "]>\n<lolz>&lol9;</lolz>";
    double d = bytes(bomb);
    same(__xml_get_text(xml_root(d)), "&lol9;", "billion laughs stay a text");
    xml_destroy(d);
    d = bytes("<!DOCTYPE a [<!ENTITY x SYSTEM \"file:///etc/passwd\">]><a>&x;</a>");
    same(__xml_get_text(xml_root(d)), "&x;", "external entity is not read");
    xml_destroy(d);
    d = bytes("<a>&lt;&gt;&amp;&quot;&apos;&#65;&#x42;&#x1F600;&nbsp;& </a>");
    same(__xml_get_text(xml_root(d)), "<>&\"'AB\xF0\x9F\x98\x80&nbsp;& ", "references");
    xml_destroy(d);
}

static void encodings()
{
    const std::string text = "<a \xC3\xB1='\xE2\x82\xAC'>\xC3\xA9\xF0\x9F\x98\x80</a>";
    const double d = __xml_load_string(text, 0);
    const std::string plain = str(d);
    for (int e = 1; e <= 5; e++)
        for (int mark = 0; mark < 2; mark++)
        {
            const double n = __xml_save(d, mark ? 64 : 0, e, "\t");
            const std::string out = __xml_take_string();
            check(n == static_cast<double>(out.size()) && n > 0, "encoding " + std::to_string(e));
            const double back = bytes(out);
            same(str(back), plain, "encoding " + std::to_string(e) + " detected, mark " + std::to_string(mark));
            xml_destroy(back);
            const double told = bytes(out, e);
            same(str(told), plain, "encoding " + std::to_string(e) + " told");
            xml_destroy(told);
        }
    xml_destroy(d);

    double l = __xml_load_string("<a b='\xE2\x82\xAC'>\xC3\xA9</a>", 0);
    __xml_save(l, 1, 6, "");
    std::string out = __xml_take_string();
    same(out, "<?xml version=\"1.0\" encoding=\"ISO-8859-1\"?><a b=\"&#8364;\">\xE9</a>", "Latin1");
    double b = bytes(out);
    same(str(b), str(l), "Latin1 back");
    xml_destroy(b);
    __xml_save(l, 1, 7, "");
    out = __xml_take_string();
    same(out, "<?xml version=\"1.0\" encoding=\"windows-1252\"?><a b=\"\x80\">\xE9</a>", "Windows-1252");
    b = bytes(out);
    same(str(b), str(l), "Windows-1252 back");
    xml_destroy(b);
    __xml_add(xml_root(l), 5, "\xE4\xB8\xAD", 0);
    check(__xml_save(l, 1, 6, "") < 0 && xml_last_error_code() == -8, "a comment can't have characters Latin1 doesn't know");
    xml_destroy(l);

    l = __xml_load_string("<?xml version='1.0' encoding='ISO-8859-1'?><a>\xC3\xA9</a>", 0);
    same(__xml_get_text(xml_root(l)), "\xC3\xA9", "a string is UTF-8 whatever it says");
    same(str(l, 1), "<?xml version=\"1.0\" encoding=\"UTF-8\"?><a>\xC3\xA9</a>", "and the declaration is corrected");
    same(xml_get_value(__xml_add(l, 5, "x", 0)), "x", "comment");
    xml_destroy(l);
    check(bytes(std::string("<\0a\0/\0>", 7), 2) == 0 && xml_last_error_code() == -8, "half a UTF-16 character");
    check(bytes(std::string("<\0\0\xD8/\0>\0", 8), 2) == 0 && xml_last_error_code() == -8, "half a surrogate pair");
}

static void deep()
{
    std::string s;
    for (int i = 0; i < 1000; i++)
        s += "<a>";
    std::string e;
    for (int i = 0; i < 1000; i++)
        e += "</a>";
    double d = bytes(s + e);
    check(d != 0, "1000 levels");
    check(__xml_to_json(d, 0, "_", "__text", "*") < 0 && xml_last_error_code() == -7, "but not as structs");
    xml_destroy(d);
    wrong("<r>" + s + e + "</r>", -7, 1, 3001, "more than 1000");
    const auto t = std::chrono::steady_clock::now();
    const int n = 1000000;
    std::string big;
    for (int i = 0; i < n; i++)
        big += "<a>";
    for (int i = 0; i < n; i++)
        big += "</a>";
    wrong(big, -7, 1, 3001, "more than 1000");
    wrong(big.substr(0, 3 * n), -6, 1, 3 * n - 2, "never closed");
    xml_set_limits(100000, 0);
    d = bytes(big.substr(3 * (n - 100000), 7 * 100000));
    check(d != 0, "100000 levels when the game wants them");
    double in = d;
    for (int i = 0; i < 100000; i++)
        in = __xml_first_child(in, "");
    check(in != 0 && xml_get_depth(in) == 100000, "depth of the innermost");
    const double c = xml_clone(d);
    same(std::to_string(str(c).size()), std::to_string(str(d).size()), "clone");
    check(__xml_select(__xml_query_adhoc("//a"), d) == 100000, "XPath over 100000 levels");
    check(xml_get_all_text(d).empty(), "text");
    xml_destroy(c);
    xml_destroy(d);
    check(!xml_exists(in), "the innermost is gone");
    xml_set_limits(0, 0);
    for (const char* p : {"(", "[", "-", "not(", "a[", "a/"})
    {
        std::string q;
        for (int i = 0; i < 100000; i++)
            q += p;
        check(__xml_query_create(q) == 0 && xml_last_error_code() == -9, std::string("100000 times ") + p + " in a query");
    }
    std::string ok = "1";
    for (int i = 0; i < 50; i++)
        ok = "(" + ok + ")";
    check(__xml_evaluate_number(__xml_query_adhoc(ok), bytes("<a/>")) == 1, "50 brackets");
    std::printf("deep: %.2f s\n", std::chrono::duration<double>(std::chrono::steady_clock::now() - t).count());
    xml_shutdown();
}

static void memory()
{
    xml_set_limits(0, 4);
    std::string s = "<a>";
    for (int i = 0; i < 100000; i++)
        s += "<b/>";
    s += "</a>";
    check(bytes(s) == 0 && xml_last_error_code() == -5, "over the limit");
    check(xml_get_info()->bytes == 0, "all memory is back");
    double d = bytes("<a><b>text</b></a>");
    const double b = __xml_first_child(xml_root(d), "");
    const std::string huge(5 << 20, 'x');
    const std::string before = str(d);
    check(!__xml_set_text(b, huge) && xml_last_error_code() == -5, "a text over the limit");
    check(!__xml_attribute_set(b, "x", huge) && xml_last_error_code() == -5, "an attribute over the limit");
    check(__xml_add(b, 3, huge, 0) == 0 && xml_last_error_code() == -5, "a node over the limit");
    check(!xml_set_name(b, huge) && xml_last_error_code() == -5, "a name over the limit");
    same(str(d), before, "nothing changed");
    int copies = 0;
    while (__xml_copy(b, b, 0) != 0 && copies < 100)
        copies++;
    check(xml_last_error_code() == -5 && copies > 5, "copies into itself until the memory is full: " + std::to_string(copies));
    check(str(d) != "ERROR" || xml_last_error_code() == -5, "still works");
    check(__xml_select(__xml_query_adhoc("//*[count(//*) > 0]"), bytes("<a/>")) >= 0 || xml_last_error_code() == -5, "a query with little memory");
    xml_shutdown();
    check(xml_get_info()->bytes == 0 && xml_get_info()->handles == 0 && xml_get_info()->documents == 0, "everything is free");
    xml_set_limits(0, 0);
}

static void handles()
{
    const double d = bytes("<a><b x='1' y='2'><c/></b><d/></a>");
    const double root = xml_root(d), b = __xml_first_child(root, ""), c = __xml_first_child(b, "c"), x = xml_attribute_find(b, "x");
    check(xml_remove(b), "remove");
    for (const double h : {b, c, x})
    {
        check(!xml_exists(h) && xml_get_name(h).empty() && xml_last_error_code() == -2, "stale handle");
        check(!xml_remove(h) && !xml_set_name(h, "q") && __xml_add(h, 2, "q", 0) == 0 && __xml_move(h, root, 0) == 0 && __xml_select(__xml_query_adhoc("*"), h) < 0, "stale everywhere");
        check(__xml_add(root, 2, "q", h) == 0 && xml_last_error_code() == -2, "stale `before`");
    }
    for (const double h : {1.0, -5.0, 1e300, -1e300, std::nan(""), HUGE_VAL, 0.5, 67108864.0, 67108864.5, 1e15, 9007199254740992.0})
        check(!xml_exists(h) && xml_get_type(h) == 0 && xml_last_error_code() == -2, "nonsense handle");
    check(xml_get_type(0) == 0 && xml_last_error_code() == -1, "0 is nothing");
    const double q = __xml_query_create("a");
    check(xml_get_type(q) == 0 && xml_last_error_code() == -2, "a query is no node");
    check(__xml_select(d, d) == -1 && xml_last_error_code() == -2, "a document is no query");
    check(xml_destroy(q) && !xml_destroy(q), "a query once");
    check(xml_destroy(d) && !xml_exists(root) && !xml_destroy(d), "a document once");

    // Between documents the handles move with the nodes
    const double p = bytes("<p><q a='1' b='2'>text<r/><s><t/></s></q></p>"), o = bytes("<o><z/></o>");
    const double n = __xml_first_child(xml_root(p), "q"), t = __xml_first_child(__xml_first_child(n, "s"), "t"), ab = xml_attribute_find(n, "b");
    check(__xml_move(n, xml_root(o), __xml_first_child(xml_root(o), "z")) == n, "move to another document");
    same(str(o), "<o><q a=\"1\" b=\"2\">text<r/><s><t/></s></q><z/></o>", "there");
    same(str(p), "<p/>", "here");
    xml_destroy(p);
    same(xml_get_path(t), "/o/q/s/t", "inner handle");
    same(xml_get_path(ab), "/o/q/@b", "attribute handle");
    check(__xml_move(ab, __xml_first_child(xml_root(o), "z"), 0) == ab && xml_get_path(ab) == "/o/z/@b", "move an attribute");
    xml_destroy(o);
    check(!xml_exists(t) && !xml_exists(ab), "gone");
    check(xml_get_info()->handles == 0, "no handle is left");
    xml_shutdown();
}

static void order()
{
    const double d = __xml_create();
    const double root = __xml_add(d, 2, "root", 0);
    __xml_add(d, 8, "root", 0);
    __xml_add(d, 7, "", 0);
    __xml_add(d, 5, "end", 0);
    __xml_add(d, 5, "start", xml_first_node(d));
    same(str(d, 1), "<?xml version=\"1.0\" encoding=\"UTF-8\"?><!--start--><!DOCTYPE root><root/><!--end-->", "order");
    check(__xml_add(d, 2, "two", 0) == 0 && xml_last_error_code() == -10, "one root");
    check(__xml_add(d, 3, "text", 0) == 0 && xml_last_error_code() == -10, "no text outside");
    check(__xml_add(d, 7, "", 0) == 0 && __xml_add(d, 8, "x", 0) == 0, "one declaration, one doctype");
    check(__xml_add(root, 7, "", 0) == 0 && __xml_add(root, 8, "x", 0) == 0, "not in an element");
    for (const char* bad : {"", " ", "a b", "1a", "-a", "<", "a>", "a\"", "a=b", "\xFF"})
        check(__xml_add(root, 2, bad, 0) == 0 && xml_last_error_code() == -4, std::string("name ") + bad);
    check(__xml_move(root, root, 0) == 0 && xml_last_error_code() == -10, "into itself");
    check(__xml_add(root, 1, "", 0) == 0 && __xml_add(root, 9, "", 0) == 0 && __xml_add(root, 77, "", 0) == 0, "types");
    check(__xml_add_xml(root, "<a/>t<b/>", 0, 0) != 0 && __xml_add_xml(root, "<a><b></a>", 0, 0) == 0, "add_xml");
    same(str(root), "<root><a/>t<b/></root>", "all or nothing");
    xml_destroy(d);
}

// Random damage to a good text: no crash, no hang, and what loads can be saved and loaded again with the same result
static void fuzz(unsigned seed, int rounds)
{
    const std::string base = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<!DOCTYPE a [<!ENTITY x \"y\">]>\n<a b=\"1\" c='&lt;&#65;'>text &amp; more<!-- c -->"
                             "<b><![CDATA[ <x> ]]></b><?pi data?><c d=\"\xC3\xA9\"/>\n  <e>\xF0\x9F\x98\x80 1.5</e></a>\n";
    const char* bits[] = {"<", ">", "&", "\"", "'", "/", "?", "!", "]]>", "-->", "<!--", "<![CDATA[", "<?", "?>", "&#", ";", "&#x", "=", " ", "\n", "<a>", "</a>", "\xC3", "\xFF", "<!DOCTYPE", "[", "]", "xml", "encoding=\"UTF-16\""};
    std::mt19937 rng(seed);
    int loaded = 0;
    for (int i = 0; i < rounds; i++)
    {
        std::string s = base;
        const int changes = 1 + static_cast<int>(rng() % 4);
        for (int k = 0; k < changes; k++)
        {
            const std::size_t at = rng() % (s.size() + 1);
            switch (rng() % 4)
            {
            case 0: s.insert(at, bits[rng() % (sizeof bits / sizeof *bits)]); break;
            case 1: s.erase(at, rng() % 12); break;
            case 2: s.insert(at, s.substr(rng() % s.size(), rng() % 40)); break;
            default: if (at < s.size()) s[at] = static_cast<char>(rng()); break;
            }
            if (s.empty())
                s = "<";
        }
        const int encoding = rng() % 8 == 0 ? static_cast<int>(rng() % 8) : 0, flags = static_cast<int>(rng() % 16);
        const double d = bytes(s, encoding, flags);
        if (d == 0)
        {
            const int c = xml_last_error_code();
            if ((c != -6 && c != -8) || xml_last_error().empty())
                check(false, "code of a damaged text");
            continue;
        }
        loaded++;
        const double n = __xml_collect(d, 2, "");
        for (const double h : taken(n))
        {
            xml_get_path(h);
            xml_get_line(h);
            __xml_get_number(h, 0);
            if (rng() % 8 == 0)
                xml_remove(h);
            else if (rng() % 8 == 0)
                __xml_move(h, xml_root(d), 0);
        }
        if (xml_root(d) != 0)
            __xml_to_json(d, 1, "_", "__text", "*");
        // The text that comes out is stable
        const std::string once = str(d, 1);
        const double again = bytes(once, 0, 8 | 1);
        if (again == 0)
        {
            // a few things pugixml loads can't be written as correct XML: a doctype with odd brackets
            if (s.find("<!DOCTYPE") == std::string::npos)
                check(false, "saved text loads again: " + once);
        }
        else
        {
            const std::string twice = str(again, 1);
            check(twice == once || once.find("<!DOCTYPE") != std::string::npos, "stable: " + once + " -> " + twice);
            xml_destroy(again);
        }
        xml_destroy(d);
    }
    std::printf("fuzz %u: %d of %d texts loaded\n", seed, loaded, rounds);
    check(xml_get_info()->handles == 0 && xml_get_info()->bytes < 1000000, "nothing leaks");
    xml_shutdown();
    check(xml_get_info()->bytes == 0, "all memory is back");
}

static void fuzzQueries(int rounds)
{
    const char* bits[] = {"/", "//", "a", "b", "*", "@", "[", "]", "(", ")", "1", "'x'", "$v", "=", "<", "+", "-", " and ", " div ", "|", ".", "..", "::", "ancestor", "following", "position()", "last()", "count(", "concat(", "substring(", ",", "\"", "node()", "text()"};
    const double d = bytes("<a x='1'><b>1</b><b y='2'>2</b><c><b/>x</c></a>");
    std::mt19937 rng(5);
    int good = 0;
    for (int i = 0; i < rounds; i++)
    {
        std::string q;
        for (int k = 0, n = 1 + static_cast<int>(rng() % 9); k < n; k++)
            q += bits[rng() % (sizeof bits / sizeof *bits)];
        const double h = __xml_query_adhoc(q);
        if (q.find("$v") != std::string::npos)
            __xml_query_set_number(h, "v", 2);
        const double n = __xml_select(h, d);
        if (n >= 0)
            good++;
        __xml_evaluate_string(h, d);
        __xml_evaluate_number(h, xml_root(d));
        __xml_evaluate_bool(h, xml_root(d));
    }
    std::printf("queries: %d of %d give nodes\n", good, rounds);
    xml_shutdown();
}

static void large()
{
    std::string s = "<list>\n";
    for (int i = 0; i < 200000; i++)
        s += "  <item id=\"" + std::to_string(i) + "\" name=\"thing\">" + std::to_string(i * 0.5) + "</item>\n";
    s += "</list>\n";
    const auto t = std::chrono::steady_clock::now();
    auto lap = [&, last = t](const char* what) mutable {
        const auto now = std::chrono::steady_clock::now();
        std::printf("  %-28s %.0f ms\n", what, std::chrono::duration<double, std::milli>(now - last).count());
        last = now;
    };
    const double d = bytes(s);
    lap("load 10 MB, 200000 elements");
    check(d != 0 && __xml_child_count(xml_root(d), "item") == 200000, "large");
    std::vector<double> all = taken(__xml_collect(d, 2, ""));
    lap("200000 handles");
    check(__xml_select(__xml_query_adhoc("//item[@id mod 2 = 0]"), d) == 100000, "select");
    lap("XPath");
    str(d, 0);
    lap("save");
    check(xml_get_line(all.back()) == 200001, "line");
    xml_destroy(d);
    lap("destroy");
}

int main(int argc, char** argv)
{
    errors();
    entities();
    encodings();
    deep();
    memory();
    handles();
    order();
    large();
    const int rounds = argc > 1 ? std::atoi(argv[1]) : 20000;
    for (unsigned seed = 1; seed <= 4; seed++)
        fuzz(seed, rounds);
    fuzzQueries(rounds * 2);
    std::printf("%d passed, %d failed\n", gGood, gBad);
    return gBad ? 1 : 0;
}
