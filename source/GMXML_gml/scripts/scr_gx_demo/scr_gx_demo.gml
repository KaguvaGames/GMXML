// The demo's pages. Each one is a short, separate example of one way to use GMXML.

#macro DEMO_W 1280
#macro DEMO_H 720
#macro DEMO_AUTOTEST false // tools/windows/gx_apk.ps1 -Autotest turns it on: Android has no environment variables

function demo_text(_x, _y, _text, _color = c_white, _scale = 1)
{
    if (draw_get_font() == -1)
    {
        // GameMaker's own font has neither tabs nor letters with accents: only the picture is simpler, the text in the document isn't
        _text = string_replace_all(string(_text), "\t", "  ");
        var _from = "áéíóúüñÁÉÍÓÚÜÑ", _to = "aeiouunAEIOUUN";
        for (var _i = 1; _i <= 14; _i++) _text = string_replace_all(_text, string_char_at(_from, _i), string_char_at(_to, _i));
    }
    draw_text_transformed_color(_x, _y, _text, _scale, _scale, 0, _color, _color, _color, _color, 1);
}

/// "#f2b134" to a colour of GameMaker
function demo_colour(_text, _default = c_white)
{
    if (string_length(_text) != 7 || string_char_at(_text, 1) != "#") return _default;
    var _v = 0;
    for (var _i = 2; _i <= 7; _i++) _v = _v * 16 + max(0, string_pos(string_char_at(_text, _i), "0123456789abcdef") - 1);
    return make_colour_rgb((_v >> 16) & 255, (_v >> 8) & 255, _v & 255);
}

/// "0,0 96,16 128,96" to [0, 0, 96, 16, 128, 96]
function demo_points(_text)
{
    var _parts = string_split(string_replace_all(_text, ",", " "), " ", true);
    for (var _i = array_length(_parts) - 1; _i >= 0; _i--) _parts[_i] = real(_parts[_i]);
    return _parts;
}

// ---------------------------------------------------------------------------------------------------------------------
// 1. A map made with Tiled (.tmx): everything the page needs is read once, then the document is destroyed
// ---------------------------------------------------------------------------------------------------------------------
function DemoMap() constructor
{
    title = "A map from Tiled";
    help = "Village.tmx: tile colours are properties of the tileset, people and zones are objects";
    top = 112;
    var _document = xml_load_file("gmxml/Village.tmx");
    if (_document == 0) { show_debug_message("GX: " + xml_last_error()); }
    var _map = xml_root(_document);
    w = xml_attribute_get_number(_map, "width");
    h = xml_attribute_get_number(_map, "height");
    cell = 32;

    colours = [c_black];
    xml_foreach(xml_child(_map, "tileset"), function(_tile)
    {
        var _colour = xml_select_first(_tile, "properties/property[@name = 'colour']/@value");
        colours[xml_attribute_get_number(_tile, "id") + 1] = demo_colour(xml_get_text(_colour));
    }, "tile");

    layers = [];
    xml_foreach(_map, function(_layer)
    {
        var _numbers = string_split(string_replace_all(xml_get_text(xml_child(_layer, "data")), "\n", ""), ",");
        for (var _i = array_length(_numbers) - 1; _i >= 0; _i--) _numbers[_i] = real(_numbers[_i]);
        array_push(layers, _numbers);
    }, "layer");

    people = [];
    zones = [];
    var _objects = xml_select(_map, "objectgroup/object");
    for (var _i = 0; _i < array_length(_objects); _i++)
    {
        var _o = _objects[_i], _x = xml_attribute_get_number(_o, "x"), _y = xml_attribute_get_number(_o, "y"), _shape = xml_select_first(_o, "polygon | polyline");
        if (_shape != 0) array_push(zones, { x: _x, y: _y, title: xml_attribute_get(_o, "name"), closed: xml_get_name(_shape) == "polygon", points: demo_points(xml_attribute_get(_shape, "points")) });
        else array_push(people, { x: _x, y: _y, title: xml_attribute_get(_o, "name"), says: xml_get_text(xml_select_first(_o, "properties/property[@name = 'says']/@value")) });
    }
    xml_destroy(_document);

    static step = function() {};

    static draw = function()
    {
        for (var _l = 0; _l < array_length(layers); _l++)
        {
            var _tiles = layers[_l], _edge = _l == 0 ? 0 : 2;
            for (var _i = 0; _i < w * h; _i++)
            {
                if (_tiles[_i] == 0) continue;
                var _x = (_i mod w) * cell, _y = top + (_i div w) * cell;
                draw_set_color(colours[_tiles[_i]]);
                draw_rectangle(_x + _edge, _y + _edge, _x + cell - 1 - _edge, _y + cell - 1 - _edge, false);
            }
        }
        draw_set_color(#ffd166);
        for (var _i = 0; _i < array_length(zones); _i++)
        {
            var _z = zones[_i], _p = _z.points, _n = array_length(_p);
            for (var _k = 0; _k < _n - (_z.closed ? 0 : 2); _k += 2) draw_line_width(_z.x + _p[_k], top + _z.y + _p[_k + 1], _z.x + _p[(_k + 2) mod _n], top + _z.y + _p[(_k + 3) mod _n], 3);
        }
        for (var _i = 0; _i < array_length(people); _i++)
        {
            var _o = people[_i], _text = _o.says == "" ? _o.title : $"{_o.title}: {_o.says}", _tx = min(_o.x + 24, DEMO_W - string_width(_text) - 8);
            draw_set_color(#ffd166);
            draw_circle(_o.x, top + _o.y, 9, false);
            draw_set_color(#1a222b);
            draw_rectangle(_tx - 6, top + _o.y - 12, _tx + string_width(_text) + 6, top + _o.y + 12, false);
            demo_text(_tx, top + _o.y - 9, _text);
        }
    };

    static clean = function() {};
}

// ---------------------------------------------------------------------------------------------------------------------
// 2. An SVG drawing: the document stays, and is drawn from its nodes every frame. Clicks change it
// ---------------------------------------------------------------------------------------------------------------------
function DemoDrawing() constructor
{
    title = "An SVG drawing";
    help = "Click: the shape under the mouse gets another colour. The text on the right is the changed document";
    size = 1.45;
    left = 24;
    top = 122;
    document = xml_load_file("gmxml/badge.svg");
    shapes = xml_select(document, "/svg/g/*");
    text = xml_save_string(xml_root(document), XmlFormat.Default, "  ");

    static find_shape = function(_x, _y)
    {
        for (var _i = array_length(shapes) - 1; _i >= 0; _i--)
        {
            var _s = shapes[_i], _n = function(_s, _name) { return xml_attribute_get_number(_s, _name); };
            switch (xml_get_name(_s))
            {
                case "circle": if (point_distance(_x, _y, _n(_s, "cx"), _n(_s, "cy")) < _n(_s, "r")) return _s; break;
                case "rect": if (_x >= _n(_s, "x") && _y >= _n(_s, "y") && _x < _n(_s, "x") + _n(_s, "width") && _y < _n(_s, "y") + _n(_s, "height")) return _s; break;
            }
        }
        return 0;
    };

    static step = function()
    {
        if (!mouse_check_button_pressed(mb_left)) return;
        var _shape = find_shape((device_mouse_x_to_gui(0) - left) / size, (device_mouse_y_to_gui(0) - top) / size);
        if (_shape == 0) return;
        var _digits = "0123456789abcdef", _colour = "#";
        repeat (6) _colour += string_char_at(_digits, 1 + irandom(15));
        xml_attribute_set(_shape, "fill", _colour);
        text = xml_save_string(xml_root(document), XmlFormat.Default, "  ");
    };

    static draw = function()
    {
        for (var _i = 0; _i < array_length(shapes); _i++)
        {
            var _s = shapes[_i];
            // a group's colour counts for the shapes in it
            draw_set_color(demo_colour(xml_attribute_get(_s, "fill", xml_attribute_get(xml_parent(_s), "fill"))));
            switch (xml_get_name(_s))
            {
                case "circle": draw_circle(left + xml_attribute_get_number(_s, "cx") * size, top + xml_attribute_get_number(_s, "cy") * size, xml_attribute_get_number(_s, "r") * size, false); break;
                case "rect":
                    var _x = left + xml_attribute_get_number(_s, "x") * size, _y = top + xml_attribute_get_number(_s, "y") * size;
                    draw_rectangle(_x, _y, _x + xml_attribute_get_number(_s, "width") * size, _y + xml_attribute_get_number(_s, "height") * size, false);
                    break;
                case "polygon":
                    var _p = demo_points(xml_attribute_get(_s, "points")), _cx = 0, _cy = 0, _n = array_length(_p);
                    for (var _k = 0; _k < _n; _k += 2) { _cx += _p[_k] * 2 / _n; _cy += _p[_k + 1] * 2 / _n; }
                    for (var _k = 0; _k < _n; _k += 2) draw_triangle(left + _cx * size, top + _cy * size, left + _p[_k] * size, top + _p[_k + 1] * size, left + _p[(_k + 2) mod _n] * size, top + _p[(_k + 3) mod _n] * size, false);
                    break;
            }
        }
        var _t = xml_select_first(document, "//text"), _text = xml_get_all_text(_t);
        demo_text(left + xml_attribute_get_number(_t, "x") * size - string_width(_text), top + xml_attribute_get_number(_t, "y") * size - 24, _text, c_white, 2);
        demo_text(650, 122, text, #9fb3c8, 0.72);
    };

    static clean = function() { xml_destroy(document); };
}

// ---------------------------------------------------------------------------------------------------------------------
// 3. A news feed (RSS) as structs
// ---------------------------------------------------------------------------------------------------------------------
function DemoNews() constructor
{
    title = "A news feed";
    help = "news.rss as structs: xml_to_struct(document).channel.item[0].title";
    var _document = xml_load_file("gmxml/news.rss");
    channel = xml_to_struct(_document).channel;
    xml_destroy(_document);

    static step = function() {};

    static draw = function()
    {
        demo_text(24, 130, channel.title, #f2cc8f, 2.4);
        demo_text(24, 184, channel.description, #9fb3c8, 1.3);
        var _items = xml_as_array(channel.item);
        for (var _i = 0; _i < array_length(_items); _i++)
        {
            var _y = 240 + _i * 130, _item = _items[_i];
            draw_set_color(#26313d);
            draw_rectangle(24, _y, DEMO_W - 24, _y + 112, false);
            demo_text(44, _y + 14, _item.title, c_white, 1.6);
            demo_text(44, _y + 50, $"{_item.pubDate}  by {_item[$ "dc:creator"]}", #81b29a);
            var _story = "", _xml = _item.description;
            if (_xml != "")
            {
                // the description is a piece of HTML, which here is also correct XML once a lone & is written as &amp;
                var _part = xml_load_string(string_replace_all(_xml, " & ", " &amp; "), XmlLoad.Fragment);
                _story = xml_get_all_text(_part);
                xml_destroy(_part);
            }
            demo_text(44, _y + 78, _story == "" ? "(no text)" : _story, #c9d6e2);
        }
    };

    static clean = function() {};
}

// ---------------------------------------------------------------------------------------------------------------------
// 4. Questions to a document, in XPath
// ---------------------------------------------------------------------------------------------------------------------
function DemoQuestions() constructor
{
    title = "Questions in XPath";
    help = "Click, or keys up and down: the next question to Village.tmx. The last one is wrong on purpose";
    document = xml_load_file("gmxml/Village.tmx");
    questions = ["//object[@type = 'npc']", "//object[@type = 'npc']/@name", "count(//tile)", "sum(//property[@name = 'gold']/@value)", "//tile[properties/property[@name = 'solid']/@value = 'true']/@type",
        "string(//property[@name = 'weather'])", "//object[polygon or polyline]", "//object[@x > 600 and @y > 300]", "/map/*", "//object[@name = 'Goat'"];
    chosen = 0;
    answer = "";

    static ask = function()
    {
        var _a = xml_evaluate(document, questions[chosen]);
        if (_a == undefined) answer = "Error: " + xml_last_error();
        else if (is_array(_a))
        {
            answer = $"{array_length(_a)} found\n\n";
            for (var _i = 0; _i < min(8, array_length(_a)); _i++)
            {
                var _text = xml_save_string(_a[_i], XmlFormat.Raw);
                answer += $"{xml_get_path(_a[_i])}   line {xml_get_line(_a[_i])}\n    {string_copy(string_replace_all(_text, "\n", " "), 1, 120)}{string_length(_text) > 120 ? "..." : ""}\n";
            }
        }
        else answer = $"{typeof(_a)}: {_a}";
    };
    ask();

    static step = function()
    {
        var _by = keyboard_check_pressed(vk_down) - keyboard_check_pressed(vk_up) + (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) > 112);
        if (_by == 0) return;
        chosen = (chosen + _by + array_length(questions)) mod array_length(questions);
        ask();
    };

    static draw = function()
    {
        for (var _i = 0; _i < array_length(questions); _i++) demo_text(44, 126 + _i * 24, questions[_i], _i == chosen ? #f2cc8f : #6f8296, 1.1);
        demo_text(24, 126 + chosen * 24, ">", #f2cc8f, 1.1);
        demo_text(24, 390, answer, #c9d6e2);
    };

    static clean = function() { xml_destroy(document); };
}

// ---------------------------------------------------------------------------------------------------------------------
// 5. A struct saved as XML, in the save area
// ---------------------------------------------------------------------------------------------------------------------
function DemoSave() constructor
{
    title = "A struct as an XML file";
    help = "Click: the player finds something. The file is written and read again each time";
    file = "gmxml_player.xml";
    var _old = file_exists(file) ? xml_load_file(file) : 0;
    player = _old != 0 ? xml_to_struct(_old, { numbers: true, arrays: ["item"] }) : undefined;
    if (_old != 0) xml_destroy(_old);
    if (!is_struct(player) || !struct_exists(player, "bag")) player = { _name: "Olga", gold: 12, position: { _x: 304, _y: 240.5 }, bag: { item: ["map", "goat bell"] } };
    text = "";

    static save = function()
    {
        var _document = xml_from_struct(player, "player");
        text = xml_save_file(_document, file) ? "" : xml_last_error();
        xml_destroy(_document);
        _document = xml_load_file(file);
        text += xml_save_string(_document);
        xml_destroy(_document);
    };
    save();

    static step = function()
    {
        if (!mouse_check_button_pressed(mb_left) || device_mouse_y_to_gui(0) < 112) return;
        var _things = ["rope", "apple", "key & lock", "<old> letter", "café cup"];
        if (array_length(player.bag.item) > 12) player.bag.item = [];
        array_push(player.bag.item, _things[irandom(4)]);
        player.gold += irandom(5);
        save();
    };

    static draw = function()
    {
        demo_text(24, 130, text, #c9d6e2, 1.3);
        demo_text(700, 130, "The struct:\n" + string_replace_all(json_stringify(player, true), "\t", "    "), #81b29a, 1);
    };

    static clean = function() {};
}
