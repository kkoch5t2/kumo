"""Center Kumo in the launcher icon and write Android icon resources.

Run after: KUMO_ICON=1 flutter test test/preview/icon_render_test.dart
Kumo is centered on its visible body (the faint contact shadow is ignored),
so the icon looks optically centered.
"""
from pathlib import Path

from PIL import Image, ImageDraw

SRC = Path('/tmp/kumo_icon')
RES = Path(__file__).resolve().parent.parent / 'android/app/src/main/res'


def centered(fg: Image.Image, nudge: float = 0.0) -> Image.Image:
    alpha = fg.split()[3].point(lambda a: 255 if a > 200 else 0)
    l, t, r, b = alpha.getbbox()
    w, h = fg.size
    dx = round(w / 2 - (l + r) / 2)
    dy = round(h / 2 - (t + b) / 2 + h * nudge)
    out = Image.new('RGBA', fg.size, (0, 0, 0, 0))
    out.paste(fg, (dx, dy), fg)
    return out


def main() -> None:
    fg = centered(Image.open(SRC / 'fg.png').convert('RGBA'))
    bg = Image.open(SRC / 'bg.png').convert('RGBA')
    big = Image.alpha_composite(Image.open(SRC / 'bg_1024.png').convert('RGBA'), centered(Image.open(SRC / 'fg_1024.png').convert('RGBA')))
    mask = Image.new('L', big.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, *big.size), radius=int(big.size[0] * .23), fill=255)
    full = Image.new('RGBA', big.size, (0, 0, 0, 0))
    full.paste(big, (0, 0), mask)
    full.save(SRC / 'full.png')
    for d, s in [('mdpi', 1), ('hdpi', 1.5), ('xhdpi', 2), ('xxhdpi', 3), ('xxxhdpi', 4)]:
        full.resize((int(48 * s),) * 2, Image.LANCZOS).save(RES / f'mipmap-{d}/ic_launcher.png', optimize=True)
        fg.resize((int(108 * s),) * 2, Image.LANCZOS).save(RES / f'mipmap-{d}/ic_launcher_foreground.png', optimize=True)
        bg.convert('RGB').resize((int(108 * s),) * 2, Image.LANCZOS).save(RES / f'mipmap-{d}/ic_launcher_background.png', optimize=True)
    # preview: adaptive icon under a circle mask, plus how it looks small
    comp = Image.alpha_composite(bg, fg)
    k = int(comp.size[0] * 18 / 108)
    v = comp.crop((k, k, comp.size[0] - k, comp.size[1] - k))
    m = Image.new('L', v.size, 0)
    ImageDraw.Draw(m).ellipse((0, 0, *v.size), fill=255)
    circ = Image.new('RGBA', v.size, (238, 244, 255, 255))
    circ.paste(v, (0, 0), m)
    row = Image.new('RGBA', (v.size[0] * 3 + 80, v.size[1]), (238, 244, 255, 255))
    row.paste(circ, (0, 0))
    row.paste(full.resize(v.size, Image.LANCZOS), (v.size[0] + 40, 0), full.resize(v.size, Image.LANCZOS))
    small = circ.resize((96, 96), Image.LANCZOS).resize(v.size, Image.NEAREST)
    row.paste(small, (v.size[0] * 2 + 80, 0))
    row.save(SRC / 'preview.png')


if __name__ == '__main__':
    main()
