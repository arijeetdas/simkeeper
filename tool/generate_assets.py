"""Generates SIMKeeper's bundled, original artwork.

Run from the project root:  python tool/generate_assets.py

Outputs
  assets/icons/devices/*.svg     device illustrations (Android, iPhone, ...)
  assets/icons/misc/*.svg        generic SIM / network / broadband icons
  assets/icons/operators/*.svg   monogram badges for bundled providers
  assets/icons/app/*.png         launcher icon, adaptive layers, splash logo

All artwork is drawn here from primitives. Operator badges are plain
monograms in an approximate brand colour, *not* the operators' trademarked
logos. Replace a badge with an official SVG only if you hold the rights.
"""
import os
import re

from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DEV = os.path.join(ROOT, 'assets', 'icons', 'devices')
MISC = os.path.join(ROOT, 'assets', 'icons', 'misc')
OPS = os.path.join(ROOT, 'assets', 'icons', 'operators')
APP = os.path.join(ROOT, 'assets', 'icons', 'app')
for d in (DEV, MISC, OPS, APP):
    os.makedirs(d, exist_ok=True)


def write(path, svg):
    with open(path, 'w', encoding='utf-8') as f:
        f.write(svg.strip() + '\n')


def svg(body, w=96, h=96):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" '
            f'viewBox="0 0 {w} {h}">{body}</svg>')


# ---------------------------------------------------------------- devices
# Mid-tone bodies and light screens read well on both light and dark themes.

ANDROID = svg('''
<defs>
<linearGradient id="af" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#4A5662"/><stop offset=".55" stop-color="#2A323B"/><stop offset="1" stop-color="#1B2127"/></linearGradient>
<linearGradient id="aw" x1="0" y1="0" x2=".7" y2="1"><stop offset="0" stop-color="#0E9F92"/><stop offset=".55" stop-color="#2FC787"/><stop offset="1" stop-color="#B6E86A"/></linearGradient>
<linearGradient id="ag" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#FFFFFF" stop-opacity=".22"/><stop offset=".5" stop-color="#FFFFFF" stop-opacity="0"/></linearGradient>
</defs>
<rect x="68.6" y="23" width="2.2" height="9" rx="1.1" fill="#2A323B"/>
<rect x="68.6" y="35" width="2.2" height="16" rx="1.1" fill="#2A323B"/>
<rect x="27" y="6" width="42" height="84" rx="8" fill="url(#af)"/>
<rect x="27.6" y="6.6" width="40.8" height="82.8" rx="7.5" fill="none" stroke="#FFFFFF" stroke-opacity=".12" stroke-width=".8"/>
<rect x="29.2" y="8.2" width="37.6" height="79.6" rx="6.2" fill="url(#aw)"/>
<circle cx="60" cy="24" r="13" fill="#FFFFFF" fill-opacity=".12"/>
<circle cx="34" cy="70" r="11" fill="#003B33" fill-opacity=".10"/>
<circle cx="48" cy="12.6" r="1.9" fill="#11161B"/>
<circle cx="48.6" cy="12" r=".55" fill="#5A6A7A"/>
<rect x="32.4" y="11.8" width="5.2" height="1.7" rx=".85" fill="#FFFFFF" fill-opacity=".9"/>
<rect x="58.6" y="11.8" width="2" height="1.7" rx=".5" fill="#FFFFFF" fill-opacity=".9"/>
<rect x="61.4" y="11.8" width="2.6" height="1.7" rx=".5" fill="#FFFFFF" fill-opacity=".9"/>
<rect x="32.4" y="19" width="31.2" height="15" rx="5" fill="#FFFFFF" fill-opacity=".92"/>
<circle cx="38.6" cy="26.5" r="3.4" fill="#0E9F92"/>
<path d="M37.2 26.6 l1 1 l2 -2.2" fill="none" stroke="#FFFFFF" stroke-width="1" stroke-linecap="round" stroke-linejoin="round"/>
<rect x="44" y="23.4" width="15" height="2.4" rx="1.2" fill="#1F2A30"/>
<rect x="44" y="27.6" width="10" height="2" rx="1" fill="#8FA3A8"/>
<rect x="32.4" y="37.4" width="15" height="15" rx="5" fill="#FFFFFF" fill-opacity=".88"/>
<circle cx="39.9" cy="44.9" r="4.2" fill="none" stroke="#CFE9E2" stroke-width="1.6"/>
<path d="M39.9 40.7 a4.2 4.2 0 1 1 -4 5.4" fill="none" stroke="#0E9F92" stroke-width="1.6" stroke-linecap="round"/>
<rect x="48.6" y="37.4" width="15" height="15" rx="5" fill="#FFFFFF" fill-opacity=".88"/>
<rect x="51.6" y="45" width="2" height="4.6" rx="1" fill="#9FD9B8"/>
<rect x="54.6" y="42.6" width="2" height="7" rx="1" fill="#5CC98F"/>
<rect x="57.6" y="40.6" width="2" height="9" rx="1" fill="#0E9F92"/>
<circle cx="36" cy="64.6" r="3.2" fill="#FFFFFF" fill-opacity=".95"/>
<circle cx="44" cy="64.6" r="3.2" fill="#FFE082"/>
<circle cx="52" cy="64.6" r="3.2" fill="#80DEEA"/>
<circle cx="60" cy="64.6" r="3.2" fill="#FFAB91"/>
<rect x="32.4" y="72" width="31.2" height="6.6" rx="3.3" fill="#FFFFFF" fill-opacity=".92"/>
<circle cx="36.2" cy="75.3" r="1.4" fill="none" stroke="#5F7378" stroke-width=".9"/>
<rect x="39.4" y="74.6" width="12" height="1.4" rx=".7" fill="#B6C4C7"/>
<rect x="42" y="83.4" width="12" height="1.4" rx=".7" fill="#FFFFFF" fill-opacity=".85"/>
<path d="M29.2 8.2 h20 l-20 40z" fill="url(#ag)"/>
''')

APPLE = svg('''
<defs>
<linearGradient id="pf" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#8E959F"/><stop offset=".18" stop-color="#D8DCE2"/><stop offset=".5" stop-color="#AEB4BD"/><stop offset=".82" stop-color="#D8DCE2"/><stop offset="1" stop-color="#868D97"/></linearGradient>
<linearGradient id="pw" x1="0" y1="0" x2=".8" y2="1"><stop offset="0" stop-color="#4F7BFF"/><stop offset=".5" stop-color="#8E63F5"/><stop offset="1" stop-color="#FF8AB0"/></linearGradient>
<linearGradient id="pg" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#FFFFFF" stop-opacity=".2"/><stop offset=".5" stop-color="#FFFFFF" stop-opacity="0"/></linearGradient>
</defs>
<rect x="25.4" y="20" width="1.8" height="5" rx=".9" fill="#9CA3AD"/>
<rect x="25.4" y="28" width="1.8" height="8" rx=".9" fill="#9CA3AD"/>
<rect x="25.4" y="38" width="1.8" height="8" rx=".9" fill="#9CA3AD"/>
<rect x="68.8" y="29" width="1.8" height="12" rx=".9" fill="#9CA3AD"/>
<rect x="27" y="6" width="42" height="84" rx="14" fill="url(#pf)"/>
<rect x="28.5" y="7.5" width="39" height="81" rx="12.6" fill="#0D0F14"/>
<rect x="30.1" y="9.1" width="35.8" height="77.8" rx="11.2" fill="url(#pw)"/>
<circle cx="58" cy="30" r="14" fill="#FFFFFF" fill-opacity=".10"/>
<circle cx="36" cy="66" r="12" fill="#2A0F4A" fill-opacity=".12"/>
<rect x="42" y="11.4" width="12" height="4" rx="2" fill="#0D0F14"/>
<circle cx="51.6" cy="13.4" r=".8" fill="#2B3346"/>
<rect x="33.2" y="12.4" width="5" height="1.8" rx=".9" fill="#FFFFFF" fill-opacity=".92"/>
<rect x="58" y="12.4" width="2" height="1.8" rx=".5" fill="#FFFFFF" fill-opacity=".92"/>
<rect x="60.8" y="12.4" width="2.4" height="1.8" rx=".5" fill="#FFFFFF" fill-opacity=".92"/>
<rect x="33.4" y="19" width="29.2" height="13" rx="4.4" fill="#FFFFFF" fill-opacity=".3"/>
<circle cx="38.6" cy="25.5" r="3" fill="#FFFFFF" fill-opacity=".95"/>
<rect x="43.4" y="22.6" width="15" height="2.4" rx="1.2" fill="#FFFFFF" fill-opacity=".95"/>
<rect x="43.4" y="26.6" width="10" height="2" rx="1" fill="#FFFFFF" fill-opacity=".7"/>
<g>
<rect x="34" y="36" width="5.6" height="5.6" rx="1.7" fill="#FFFFFF"/>
<rect x="41.4" y="36" width="5.6" height="5.6" rx="1.7" fill="#FFD54F"/>
<rect x="48.8" y="36" width="5.6" height="5.6" rx="1.7" fill="#4FC3F7"/>
<rect x="56.2" y="36" width="5.6" height="5.6" rx="1.7" fill="#81C784"/>
<rect x="34" y="44" width="5.6" height="5.6" rx="1.7" fill="#FF8A65"/>
<rect x="41.4" y="44" width="5.6" height="5.6" rx="1.7" fill="#FFFFFF"/>
<rect x="48.8" y="44" width="5.6" height="5.6" rx="1.7" fill="#F06292"/>
<rect x="56.2" y="44" width="5.6" height="5.6" rx="1.7" fill="#4DD0E1"/>
<rect x="34" y="52" width="5.6" height="5.6" rx="1.7" fill="#BA68C8"/>
<rect x="41.4" y="52" width="5.6" height="5.6" rx="1.7" fill="#AED581"/>
<rect x="48.8" y="52" width="5.6" height="5.6" rx="1.7" fill="#FFFFFF"/>
<rect x="56.2" y="52" width="5.6" height="5.6" rx="1.7" fill="#FFB74D"/>
</g>
<rect x="32.6" y="73.6" width="30.8" height="8.4" rx="3.8" fill="#FFFFFF" fill-opacity=".3"/>
<rect x="34.6" y="75.3" width="5" height="5" rx="1.5" fill="#66BB6A"/>
<rect x="41.8" y="75.3" width="5" height="5" rx="1.5" fill="#42A5F5"/>
<rect x="49" y="75.3" width="5" height="5" rx="1.5" fill="#FFFFFF"/>
<rect x="56.2" y="75.3" width="5" height="5" rx="1.5" fill="#FFCA28"/>
<rect x="42" y="84.4" width="12" height="1.2" rx=".6" fill="#FFFFFF" fill-opacity=".9"/>
<path d="M30.1 9.1 h19 l-19 38z" fill="url(#pg)"/>
''')

OTHER_PHONE = svg('''
<rect x="30" y="8" width="36" height="80" rx="9" fill="#5B4B8A"/>
<rect x="34" y="14" width="28" height="26" rx="3" fill="#EDE7FF"/>
<rect x="38" y="20" width="14" height="3" rx="1.5" fill="#B9A9F0"/>
<rect x="38" y="26" width="20" height="3" rx="1.5" fill="#D2C7F7"/>
<rect x="42" y="46" width="12" height="6" rx="3" fill="#EDE7FF"/>
<g fill="#D2C7F7">
<rect x="35" y="56" width="7" height="5" rx="1.5"/><rect x="44.5" y="56" width="7" height="5" rx="1.5"/><rect x="54" y="56" width="7" height="5" rx="1.5"/>
<rect x="35" y="64" width="7" height="5" rx="1.5"/><rect x="44.5" y="64" width="7" height="5" rx="1.5"/><rect x="54" y="64" width="7" height="5" rx="1.5"/>
<rect x="35" y="72" width="7" height="5" rx="1.5"/><rect x="44.5" y="72" width="7" height="5" rx="1.5"/><rect x="54" y="72" width="7" height="5" rx="1.5"/></g>
<rect x="44" y="10" width="8" height="1.8" rx=".9" fill="#3D3260"/>
''')

TABLET = svg('''
<rect x="10" y="18" width="76" height="60" rx="8" fill="#37474F"/>
<rect x="15" y="23" width="66" height="50" rx="3.5" fill="#E1F5FE"/>
<circle cx="12.6" cy="48" r="1.2" fill="#90A4AE"/>
<rect x="21" y="30" width="24" height="16" rx="3" fill="#81D4FA"/>
<rect x="49" y="30" width="26" height="7" rx="2" fill="#B3E5FC"/>
<rect x="49" y="40" width="20" height="6" rx="2" fill="#B3E5FC"/>
<rect x="21" y="52" width="54" height="5" rx="2.5" fill="#B3E5FC"/>
<rect x="21" y="61" width="38" height="5" rx="2.5" fill="#CFEBFB"/>
''')

ROUTER = svg('''
<rect x="22" y="12" width="4" height="34" rx="2" fill="#455A64"/>
<rect x="70" y="12" width="4" height="34" rx="2" fill="#455A64"/>
<path d="M14 18 a14 14 0 0 1 0 -10" fill="none" stroke="#26A69A" stroke-width="2.4" stroke-linecap="round"/>
<path d="M82 18 a14 14 0 0 0 0 -10" fill="none" stroke="#26A69A" stroke-width="2.4" stroke-linecap="round"/>
<rect x="10" y="46" width="76" height="28" rx="9" fill="#37474F"/>
<rect x="10" y="46" width="76" height="9" rx="4.5" fill="#455A64"/>
<g><circle cx="24" cy="64" r="2.6" fill="#66BB6A"/><circle cx="34" cy="64" r="2.6" fill="#66BB6A"/>
<circle cx="44" cy="64" r="2.6" fill="#FFCA28"/><circle cx="54" cy="64" r="2.6" fill="#29B6F6"/></g>
<rect x="64" y="61" width="14" height="6" rx="1.5" fill="#263238"/>
<rect x="20" y="74" width="10" height="4" rx="1.5" fill="#263238"/><rect x="66" y="74" width="10" height="4" rx="1.5" fill="#263238"/>
''')

HOTSPOT = svg('''
<path d="M36 22 a16 16 0 0 1 24 0" fill="none" stroke="#FF7043" stroke-width="3" stroke-linecap="round"/>
<path d="M30 15 a25 25 0 0 1 36 0" fill="none" stroke="#FFAB91" stroke-width="3" stroke-linecap="round"/>
<rect x="22" y="30" width="52" height="52" rx="14" fill="#4E342E"/>
<rect x="28" y="36" width="40" height="22" rx="5" fill="#FBE9E7"/>
<g fill="#FF7043"><rect x="33" y="48" width="4" height="6" rx="1"/><rect x="39" y="45" width="4" height="9" rx="1"/>
<rect x="45" y="42" width="4" height="12" rx="1"/><rect x="51" y="39" width="4" height="15" rx="1" opacity=".45"/></g>
<rect x="57" y="41" width="8" height="5" rx="1.2" fill="none" stroke="#4E342E" stroke-width="1.2"/>
<rect x="58" y="42" width="4.5" height="3" fill="#66BB6A"/>
<circle cx="48" cy="70" r="5" fill="#6D4C41"/><circle cx="48" cy="70" r="2.2" fill="#FF7043"/>
''')

FIBER = svg('''
<defs><radialGradient id="g" cx=".5" cy=".5" r=".5"><stop offset="0" stop-color="#FFF59D"/>
<stop offset="1" stop-color="#FFF59D" stop-opacity="0"/></radialGradient></defs>
<path d="M8 70 C30 70 34 48 56 48" fill="none" stroke="#0288D1" stroke-width="5" stroke-linecap="round"/>
<path d="M8 80 C34 80 36 52 58 52" fill="none" stroke="#26C6DA" stroke-width="5" stroke-linecap="round"/>
<path d="M8 60 C28 60 32 44 54 44" fill="none" stroke="#7E57C2" stroke-width="5" stroke-linecap="round"/>
<rect x="54" y="38" width="16" height="20" rx="4" fill="#37474F"/>
<rect x="70" y="44" width="8" height="8" rx="2" fill="#546E7A"/>
<circle cx="82" cy="48" r="12" fill="url(#g)"/>
<circle cx="80" cy="48" r="2.6" fill="#FFF176"/>
<path d="M84 34 l4 -4 M86 48 h6 M84 62 l4 4" stroke="#FFD54F" stroke-width="2.2" stroke-linecap="round"/>
''')

write(os.path.join(DEV, 'android_phone.svg'), ANDROID)
write(os.path.join(DEV, 'apple_phone.svg'), APPLE)
write(os.path.join(DEV, 'other_phone.svg'), OTHER_PHONE)
write(os.path.join(DEV, 'tablet.svg'), TABLET)
write(os.path.join(DEV, 'router.svg'), ROUTER)
write(os.path.join(DEV, 'hotspot.svg'), HOTSPOT)
write(os.path.join(DEV, 'broadband_fiber.svg'), FIBER)

# ------------------------------------------------------------------- misc

SIM = svg('''
<path d="M30 10 h30 l14 14 v56 a6 6 0 0 1 -6 6 H30 a6 6 0 0 1 -6 -6 V16 a6 6 0 0 1 6 -6z" fill="#5C6BC0"/>
<rect x="34" y="44" width="28" height="26" rx="4" fill="#FFD54F"/>
<path d="M34 53 h28 M34 61 h28 M48 44 v26" stroke="#E0A800" stroke-width="1.6"/>
''')
NETWORK = svg('''
<g fill="#5C6BC0"><rect x="16" y="62" width="10" height="18" rx="2.5"/><rect x="32" y="50" width="10" height="30" rx="2.5"/>
<rect x="48" y="36" width="10" height="44" rx="2.5"/><rect x="64" y="20" width="10" height="60" rx="2.5"/></g>
''')
write(os.path.join(MISC, 'sim_generic.svg'), SIM)
write(os.path.join(MISC, 'network_generic.svg'), NETWORK)
write(os.path.join(MISC, 'broadband_generic.svg'), FIBER)

# -------------------------------------------------------- operator badges

catalogue = open(os.path.join(ROOT, 'lib', 'features', 'providers', 'data',
                              'provider_catalogue.dart'), encoding='utf-8').read()
# Whitespace-tolerant: `dart format` may split an entry across lines.
seeds = re.findall(
    r"ProviderSeed\(\s*'([a-z0-9_]+)',\s*'([^']+)',\s*'[A-Z]{2}',\s*"
    r"brandColor:\s*0xFF([0-9A-F]{6}),\s*hasLogo:\s*true",
    catalogue)


def monogram(name):
    words = re.findall(r'[A-Za-z0-9&]+', name)
    if len(name) <= 4:
        return name
    return ''.join(w[0] for w in words[:2]).upper() if len(words) > 1 else name[:2]


def luminance(hex6):
    r, g, b = (int(hex6[i:i + 2], 16) / 255 for i in (0, 2, 4))
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


for pid, name, color in seeds:
    text = monogram(name)
    fg = '#111111' if luminance(color) > 0.6 else '#FFFFFF'
    size = 34 if len(text) <= 2 else 26 if len(text) == 3 else 21
    write(os.path.join(OPS, f'{pid}.svg'), svg(f'''
<rect x="4" y="4" width="88" height="88" rx="24" fill="#{color}"/>
<rect x="4" y="4" width="88" height="44" rx="24" fill="#FFFFFF" opacity=".10"/>
<text x="48" y="{48 + size * 0.36:.1f}" text-anchor="middle" font-family="sans-serif"
 font-weight="700" font-size="{size}" fill="{fg}">{text.replace('&', '&amp;')}</text>
'''))
print(f'{len(seeds)} operator badges')

# ---------------------------------------------------------------- app icon

S = 1024


def gradient(size, top=(0x3D, 0x5A, 0xFE), bottom=(0x00, 0xBF, 0xA5)):
    img = Image.new('RGBA', (size, size))
    px = img.load()
    for y in range(size):
        for x in range(size):
            t = (x * 0.35 + y * 0.65) / size
            px[x, y] = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3)) + (255,)
    return img


def _sim_geometry(size, scale):
    """Shared measurements for the coloured and monochrome glyphs."""
    s = size * scale
    cx, cy = size / 2, size / 2
    w, h = s * 0.42, s * 0.54
    x0, y0 = cx - w / 2, cy - h / 2
    cut = w * 0.30
    r = w * 0.12
    poly = [(x0 + r, y0), (x0 + w - cut, y0), (x0 + w, y0 + cut), (x0 + w, y0 + h - r),
            (x0 + w - r, y0 + h), (x0 + r, y0 + h), (x0, y0 + h - r), (x0, y0 + r)]
    chip = [x0 + w * 0.2, y0 + h * 0.46, x0 + w * 0.8, y0 + h * 0.84]
    # Check badge: larger than before and tucked in over the bottom-right
    # corner, so the whole glyph stays inside a round launcher mask.
    br = s * 0.125
    bx, by = x0 + w - br * 0.55, y0 + h - br * 0.55
    tick = [(bx - br * 0.45, by + br * 0.02), (bx - br * 0.08, by + br * 0.38),
            (bx + br * 0.48, by - br * 0.36)]
    return dict(s=s, x0=x0, y0=y0, w=w, h=h, r=r, poly=poly, chip=chip,
                br=br, bx=bx, by=by, tick=tick)


def sim_glyph(size, scale=1.0, shadow=True):
    """White SIM card with a gradient-coloured chip and a check badge."""
    g = _sim_geometry(size, scale)
    s, x0, y0, w, h, r = g['s'], g['x0'], g['y0'], g['w'], g['h'], g['r']
    layer = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    if shadow:
        sh = Image.new('RGBA', (size, size), (0, 0, 0, 0))
        ImageDraw.Draw(sh).polygon([(px, py + s * 0.02) for px, py in g['poly']], fill=(0, 0, 0, 70))
        layer = Image.alpha_composite(layer, sh.filter(ImageFilter.GaussianBlur(s * 0.02)))
    d = ImageDraw.Draw(layer)
    d.polygon(g['poly'], fill=(255, 255, 255, 255))
    d.rounded_rectangle([x0 + r, y0 + r, x0 + w - r, y0 + h - r], radius=r, fill=(255, 255, 255, 255))
    # chip
    chip = g['chip']
    d.rounded_rectangle(chip, radius=w * 0.07, fill=(0x3D, 0x5A, 0xFE, 255))
    lw = max(2, int(s * 0.010))
    mx = (chip[0] + chip[2]) / 2
    for fy in (0.34, 0.66):
        yy = chip[1] + (chip[3] - chip[1]) * fy
        d.line([chip[0], yy, chip[2], yy], fill=(0x8F, 0xA4, 0xFF, 255), width=lw)
    d.line([mx, chip[1], mx, chip[3]], fill=(0x8F, 0xA4, 0xFF, 255), width=lw)
    # check badge
    br, bx, by = g['br'], g['bx'], g['by']
    d.ellipse([bx - br, by - br, bx + br, by + br], fill=(0x00, 0xC8, 0x8C, 255),
              outline=(255, 255, 255, 255), width=max(3, int(s * 0.014)))
    d.line(g['tick'], fill=(255, 255, 255, 255), width=max(4, int(s * 0.028)), joint='curve')
    return layer


def sim_glyph_mono(size, scale):
    """Single-colour version for Android 13+ themed icons.

    The launcher repaints every visible pixel in one theme colour, so
    details must be gaps, not colours: the chip is a window in the card
    with its contact lines kept, a gap rings the badge to separate it from
    the card, and the tick is cut out of the badge.
    """
    g = _sim_geometry(size, scale)
    s, x0, y0, w, h, r = g['s'], g['x0'], g['y0'], g['w'], g['h'], g['r']
    m = Image.new('L', (size, size), 0)
    d = ImageDraw.Draw(m)
    d.polygon(g['poly'], fill=255)
    d.rounded_rectangle([x0 + r, y0 + r, x0 + w - r, y0 + h - r], radius=r, fill=255)
    chip = g['chip']
    d.rounded_rectangle(chip, radius=w * 0.07, fill=0)
    lw = max(3, int(s * 0.016))
    mx = (chip[0] + chip[2]) / 2
    for fy in (0.34, 0.66):
        yy = chip[1] + (chip[3] - chip[1]) * fy
        d.line([chip[0], yy, chip[2], yy], fill=255, width=lw)
    d.line([mx, chip[1], mx, chip[3]], fill=255, width=lw)
    br, bx, by = g['br'], g['bx'], g['by']
    gap = s * 0.022
    d.ellipse([bx - br - gap, by - br - gap, bx + br + gap, by + br + gap], fill=0)
    d.ellipse([bx - br, by - br, bx + br, by + br], fill=255)
    d.line(g['tick'], fill=0, width=max(4, int(s * 0.030)), joint='curve')
    white = Image.new('L', (size, size), 255)
    return Image.merge('RGBA', (white, white, white, m))


# Full icon (iOS + legacy Android): no transparency, iOS applies its own mask.
icon = Image.alpha_composite(gradient(S), sim_glyph(S, 1.12))
icon.convert('RGB').save(os.path.join(APP, 'app_icon.png'))

# Adaptive icon: the launcher shows the middle ~66% of the layer and masks
# it to a circle/squircle. At 0.86 the card and badge fill that zone while
# staying inside a round mask.
FG = 0.86
Image.alpha_composite(Image.new('RGBA', (S, S), (0, 0, 0, 0)), sim_glyph(S, FG)).save(
    os.path.join(APP, 'app_icon_foreground.png'))
gradient(S).convert('RGB').save(os.path.join(APP, 'app_icon_background.png'))
# Monochrome (Android 13 themed icons), same size as the foreground.
sim_glyph_mono(S, FG).save(os.path.join(APP, 'app_icon_monochrome.png'))

# Splash: rounded gradient tile with the glyph, on transparent background.
tile = Image.new('RGBA', (S, S), (0, 0, 0, 0))
mask = Image.new('L', (S, S), 0)
ImageDraw.Draw(mask).rounded_rectangle([S * .18, S * .18, S * .82, S * .82], radius=S * .16, fill=255)
tile.paste(gradient(S), (0, 0), mask)
tile = Image.alpha_composite(tile, sim_glyph(S, 0.62))
tile.save(os.path.join(APP, 'splash_logo.png'))
print('app icons written')
