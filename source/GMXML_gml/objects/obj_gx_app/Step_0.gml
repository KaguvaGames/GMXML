/// @desc Pages and the autotest
if (!xml_is_ready()) exit; // a browser that loads the WebAssembly part late
if (!autotest)
{
    for (var _i = 0; _i < array_length(names); _i++) if (keyboard_check_pressed(ord(string(_i + 1)))) open_page(_i);
    if (mouse_check_button_pressed(mb_left) && device_mouse_y_to_gui(0) < 44) open_page(clamp(device_mouse_x_to_gui(0) div (DEMO_W / 6), 0, 5));
}
else
{
    frames++;
    if (turn < 0 && frames < 30) exit; // let the window appear
    var _tests = page == 5;
    if (turn >= 0 && frames == (_tests ? 400 : 60)) shot = true;
    if (turn < 0 || (frames > 200 && (!_tests || (global.gt.done && frames > 410))))
    {
        turn++;
        frames = 0;
        if (turn < array_length(order)) open_page(order[turn]);
        else
        {
            var _t = global.gt, _text = $"{xml_get_version()} on os {os_type}, browser {os_browser}\n", _info = xml_get_info();
            if (_info.documents != 0 || _info.queries != 0) gt_ok(false, $"the demo left {_info.documents} documents open");
            var _result = _t.failed == 0 ? "PASS" : "FAIL";
            for (var _i = 0; _i < array_length(_t.lines); _i++) _text += _t.lines[_i] + "\n";
            _text += $"{_t.passed} passed, {_t.failed} failed\nRESULT={_result}\n";
            show_debug_message($"GX: {_t.passed} passed, {_t.failed} failed RESULT={_result}");
            autotest = false;
            if (os_browser == browser_not_a_browser)
            {
                var _f = file_text_open_write("gmxml_autotest_log.txt");
                file_text_write_string(_f, _text);
                file_text_close(_f);
                game_end();
            }
            exit;
        }
    }
}
if (scene != undefined) scene.step();
if (page == 5) gt_step();
