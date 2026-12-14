for (var _i = 0; _i < array_length(names); _i++)
{
    var _w = DEMO_W / 6, _x = _i * _w;
    draw_set_color(_i == page ? #2f6f8f : #26313d);
    draw_rectangle(_x + 2, 4, _x + _w - 3, 40, false);
    demo_text(_x + 14, 13, names[_i]);
}
if (!xml_is_ready()) { demo_text(24, 60, "loading..."); exit; }
if (scene != undefined)
{
    scene.draw();
    demo_text(24, 52, scene.title, c_white, 1.4);
    demo_text(24, 84, scene.help, #9fb3c8);
}
if (page == 5)
{
    var _t = global.gt, _n = array_length(_t.lines);
    demo_text(24, 56, $"{_t.passed} passed, {_t.failed} failed{_t.done ? "" : ", testing " + _t.part}", _t.failed == 0 ? #81b29a : #e07a5f, 1.4);
    for (var _i = max(0, _n - 33); _i < _n; _i++) demo_text(24, 92 + (_i - max(0, _n - 33)) * 18, _t.lines[_i], #c9d6e2, 0.85);
}
