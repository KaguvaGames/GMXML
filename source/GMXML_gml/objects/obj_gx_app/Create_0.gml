/// The demo's controller: shows one page at a time, and runs the autotest
pages = [DemoMap, DemoDrawing, DemoNews, DemoQuestions, DemoSave];
names = ["1 Map", "2 Drawing", "3 News", "4 Questions", "5 Save file", "6 Tests"];
page = -1;
scene = undefined;
display_set_gui_size(DEMO_W, DEMO_H);
// a font of the system has letters such as ñ; browsers and phones can't give one, and keep GameMaker's own
font = os_browser == browser_not_a_browser && os_type != os_android && os_type != os_ios ? font_add("Arial", 13, false, false, 32, 383) : -1;
draw_set_font(font_exists(font) ? font : -1);

open_page = function(_page)
{
    if (scene != undefined) scene.clean();
    scene = undefined;
    page = _page;
    if (_page < array_length(pages))
    {
        var _make = pages[_page];
        scene = new _make();
    }
    else if (!variable_global_exists("gt") || global.gt.done) gt_start();
};

// Unattended run: GMXML_AUTOTEST=1, the argument -autotest, or ?autotest=1 in a browser. Tests, every page with a picture,
// then the log file, and the game ends
autotest = DEMO_AUTOTEST || (os_browser == browser_not_a_browser && environment_get_variable("GMXML_AUTOTEST") != "");
for (var _i = 0; _i <= parameter_count(); _i++) if (string_pos("autotest", parameter_string(_i)) > 0) autotest = true;
order = [5, 0, 1, 2, 3, 4];
turn = -1;
shot = false;
frames = 0;
random_set_seed(1);
if (autotest) exception_unhandled_handler(function(_e)
{
    show_debug_message($"GX: exception {_e.longMessage}\nGX: RESULT=FAIL");
    if (os_browser == browser_not_a_browser)
    {
        var _f = file_text_open_write("gmxml_autotest_log.txt");
        file_text_write_string(_f, $"{_e.longMessage}\nRESULT=FAIL\n");
        file_text_close(_f);
    }
    return 1;
});
else open_page(0);
