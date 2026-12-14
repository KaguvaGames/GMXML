"""Writes the demo's included files (our own content, free to use): python tools/make_fixtures.py"""
import os

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'source', 'GMXML_gml', 'datafiles', 'gmxml')
os.makedirs(OUT, exist_ok=True)


def write(name, text, encoding='utf-8', mark=b''):
    with open(os.path.join(OUT, name), 'wb') as f:
        f.write(mark + text.encode(encoding))


# --- a map as Tiled 1.11 saves it: 1 grass, 2 water, 3 sand, 4 tree, 5 wall, 6 roof, 7 path, 8 flower
W, H = 32, 18
ground = [[1] * W for _ in range(H)]
things = [[0] * W for _ in range(H)]
for y in range(H):
    for x in range(W):
        river = 21 + [0, 0, 1, 1, 2, 2, 2, 1, 1, 0, 0, -1, -1, -1, 0, 0, 1, 1][y]
        if river <= x <= river + 2:
            ground[y][x] = 2
        elif x in (river - 1, river + 3):
            ground[y][x] = 3
        if y == 9 and 2 <= x <= 29:
            ground[y][x] = 7
        if x == 9 and 4 <= y <= 14:
            ground[y][x] = 7
        if ground[y][x] == 1 and (x * 7 + y * 13) % 11 == 0:
            things[y][x] = 4
        elif ground[y][x] == 1 and (x * 5 + y * 3) % 17 == 0:
            things[y][x] = 8
for hx, hy in ((4, 4), (12, 5), (12, 12), (27, 4)):
    for y in range(3):
        for x in range(4):
            things[hy + y][hx + x] = 6 if y < 2 else 5


def csv(rows):
    return '\n' + ',\n'.join(','.join(str(v) for v in r) for r in rows) + '\n'


kinds = [('grass', '#5c9a4a'), ('water', '#3f7fb5'), ('sand', '#d8c383'), ('tree', '#2f6b36'), ('wall', '#c9a27a'), ('roof', '#a8483c'), ('path', '#b59a6d'), ('flower', '#e08fb0')]
tiles = ''.join(f'''  <tile id="{i}" type="{name}">
   <properties>
    <property name="colour" type="color" value="{colour}"/>
    <property name="solid" type="bool" value="{'true' if name in ('water', 'tree', 'wall', 'roof') else 'false'}"/>
   </properties>
  </tile>
''' for i, (name, colour) in enumerate(kinds))
write('Village.tmx', f'''<?xml version="1.0" encoding="UTF-8"?>
<map version="1.10" tiledversion="1.11.2" orientation="orthogonal" renderorder="right-down" width="{W}" height="{H}" tilewidth="32" tileheight="32" infinite="0" nextlayerid="5" nextobjectid="9">
 <properties>
  <property name="music" value="village &amp; river"/>
  <property name="weather">light rain,
fog in the evening</property>
 </properties>
 <tileset firstgid="1" name="village" tilewidth="32" tileheight="32" tilecount="8" columns="8">
  <image source="village.png" width="256" height="32"/>
{tiles} </tileset>
 <layer id="1" name="ground" width="{W}" height="{H}">
  <data encoding="csv">{csv(ground)}</data>
 </layer>
 <layer id="2" name="things" width="{W}" height="{H}" opacity="0.9">
  <data encoding="csv">{csv(things)}</data>
 </layer>
 <objectgroup id="3" name="people" color="#ffd166">
  <object id="1" name="Player" type="start" x="304" y="304">
   <point/>
  </object>
  <object id="2" name="Olga" type="npc" x="200" y="240" width="32" height="32">
   <properties>
    <property name="says" value="Have you seen my goat?"/>
    <property name="gold" type="int" value="12"/>
   </properties>
  </object>
  <object id="3" name="José" type="npc" x="528" y="352" width="32" height="32">
   <properties>
    <property name="says" value="The bridge is &quot;closed&quot;."/>
    <property name="gold" type="int" value="7"/>
   </properties>
  </object>
  <object id="4" name="Goat" type="animal" x="910.5" y="420.25" rotation="15">
   <ellipse/>
  </object>
 </objectgroup>
 <objectgroup id="4" name="zones">
  <object id="5" name="pond" type="zone" x="640" y="96">
   <polygon points="0,0 96,16 128,96 48,128 -32,64"/>
  </object>
  <object id="6" name="fence" type="zone" x="352" y="352">
   <polyline points="0,0 160,0 160,96"/>
  </object>
 </objectgroup>
</map>
''')

write('badge.svg', '''<?xml version="1.0" encoding="UTF-8" standalone="no"?>
<!DOCTYPE svg PUBLIC "-//W3C//DTD SVG 1.1//EN" "http://www.w3.org/Graphics/SVG/1.1/DTD/svg11.dtd" [
 <!ENTITY gold "#f2b134">
]>
<!-- drawn by hand for GMXML -->
<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="0 0 400 400" width="400" height="400">
  <title>Badge</title>
  <defs>
    <style type="text/css"><![CDATA[
      .ring > circle { stroke-width: 6 }
    ]]></style>
  </defs>
  <g id="ring" class="ring">
    <circle cx="200" cy="200" r="180" fill="#26466d"/>
    <circle cx="200" cy="200" r="160" fill="#f2b134"/>
    <circle cx="200" cy="200" r="146" fill="#1d3557"/>
  </g>
  <g id="castle" fill="#e9ecef">
    <rect x="130" y="180" width="140" height="100"/>
    <rect x="110" y="140" width="40" height="140"/>
    <rect x="250" y="140" width="40" height="140"/>
    <polygon points="105,140 130,95 155,140" fill="#c8553d"/>
    <polygon points="245,140 270,95 295,140" fill="#c8553d"/>
    <rect x="182" y="225" width="36" height="55" fill="#5b3a29"/>
    <circle cx="200" cy="225" r="18" fill="#5b3a29"/>
  </g>
  <g id="stars" fill="#f2b134">
    <polygon points="200,55 206,73 225,73 210,84 216,102 200,91 184,102 190,84 175,73 194,73"/>
  </g>
  <text x="200" y="322" text-anchor="middle" fill="#ffffff">Level <tspan font-weight="bold">7</tspan></text>
</svg>
''')

write('news.rss', '''<?xml version="1.0" encoding="utf-8"?>
<rss version="2.0" xmlns:atom="http://www.w3.org/2005/Atom" xmlns:dc="http://purl.org/dc/elements/1.1/">
  <channel>
    <title>News of the Village</title>
    <link>https://example.com/village</link>
    <description>What happened &amp; what will happen</description>
    <language>en</language>
    <atom:link href="https://example.com/village/feed.rss" rel="self" type="application/rss+xml"/>
    <item>
      <title>The bridge is open again</title>
      <link>https://example.com/village/3</link>
      <dc:creator>Olga</dc:creator>
      <pubDate>Fri, 11 Dec 2026 18:30:00 GMT</pubDate>
      <category>roads</category>
      <category>river</category>
      <guid isPermaLink="false">village-3</guid>
      <description><![CDATA[<p>After <b>three weeks</b> of work, carts & goats can cross.</p>]]></description>
    </item>
    <item>
      <title>Café Señor Goat opens &#8220;soon&#8221;</title>
      <link>https://example.com/village/2</link>
      <dc:creator>José</dc:creator>
      <pubDate>Wed, 09 Dec 2026 09:00:00 GMT</pubDate>
      <category>food</category>
      <guid isPermaLink="false">village-2</guid>
      <description>&lt;p&gt;Nobody knows when. &#x1F410;&lt;/p&gt;</description>
    </item>
    <item>
      <title>A goat is missing</title>
      <link>https://example.com/village/1</link>
      <dc:creator>Olga</dc:creator>
      <pubDate>Mon, 07 Dec 2026 12:15:00 GMT</pubDate>
      <guid isPermaLink="false">village-1</guid>
      <description/>
    </item>
  </channel>
</rss>
''')

write('broken.xml', '<inventory>\n\t<item name="axe">\n\t\t<price>12</price>\n\t</itme>\n</inventory>\n')
write('old_program.xml', '<?xml version="1.0" encoding="ISO-8859-1"?>\r\n<player name="Íñigo" title="señor">\r\n  <motto>¡Olé!</motto>\r\n</player>\r\n', 'latin-1')
write('from_excel.xml', '<?xml version="1.0" encoding="UTF-16"?>\r\n<prices currency="€"><price item="Öl">3.5</price><price item="茶">2</price></prices>\r\n', 'utf-16-le', b'\xff\xfe')
write('from_notepad.xml', '<a name="Łódź">é€</a>\r\n', 'utf-8', b'\xef\xbb\xbf')
print('written', sorted(os.listdir(OUT)))
