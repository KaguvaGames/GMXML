"""Writes the demo's .yy files and GMXML.yyp by hand (never gm-cli resourcetool): python tools/gen_demo_yy.py"""
import os, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
G = os.path.join(ROOT, 'source', 'GMXML_gml')
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import *

# event file -> (number, type)
EV = {"Create_0": (0, 0), "Step_0": (0, 3), "Draw_64": (64, 8), "Draw_75": (75, 8)}
d = os.path.join(G, 'objects', 'obj_gx_app')
write(os.path.join(d, 'obj_gx_app.yy'), object_yy('obj_gx_app', [EV[f[:-4]] for f in sorted(os.listdir(d)) if f.endswith('.gml')], None))
SCRIPTS = ["scr_gx_demo", "scr_gx_tests"]
for s in SCRIPTS:
    write(os.path.join(G, 'scripts', s, s + '.yy'), script_yy(s))
write(os.path.join(G, 'rooms', 'rm_gx_demo', 'rm_gx_demo.yy'), room_yy('rm_gx_demo', ['obj_gx_app']))

res = [("ExtensionCore", "extensions/ExtensionCore/ExtensionCore.yy"), ("GMXML", "extensions/GMXML/GMXML.yy")]
res += [(s, f"scripts/{s}/{s}.yy") for s in ["ExtensionCore_api", "ExtensionCore_exports", "GMXML_API", "GMXML_Tools"] + SCRIPTS]
res += [("obj_gx_app", "objects/obj_gx_app/obj_gx_app.yy"), ("rm_gx_demo", "rooms/rm_gx_demo/rm_gx_demo.yy")]
write(os.path.join(G, 'GMXML.yyp'), project_yy('GMXML', res, ['rm_gx_demo'], ['gmxml/' + f for f in sorted(os.listdir(os.path.join(G, 'datafiles', 'gmxml')))]))
print('ok', len(res), 'resources')
