"""Yaru's sage turned into the theme's slate, for gen-gtk3-accent.py and gen-gtk4-accent.py."""
import colorsys
import re

THEME = "Yaru-sage-dark"
TARGET_HUE = 211 / 360          # slate #5d7186
SAT_GAIN = 2.0                  # sage is greyer (s~0.09) than slate (s~0.18)


def is_sage(r, g, b):
    h, l, s = colorsys.rgb_to_hls(r / 255, g / 255, b / 255)
    return 0.30 < h < 0.45 and 0.04 < s < 0.20  # sage family, not success green


def shift(r, g, b):
    h, l, s = colorsys.rgb_to_hls(r / 255, g / 255, b / 255)
    r, g, b = colorsys.hls_to_rgb(TARGET_HUE, l, min(1.0, s * SAT_GAIN))
    return round(r * 255), round(g * 255), round(b * 255)


def recolour(value):
    changed = False

    def hex_sub(m):
        nonlocal changed
        r, g, b = (int(m.group(1)[i:i + 2], 16) for i in (0, 2, 4))
        if not is_sage(r, g, b):
            return m.group(0)
        changed = True
        return "#%02x%02x%02x" % shift(r, g, b)

    def rgba_sub(m):
        nonlocal changed
        fn, args = m.group(1), [a.strip() for a in m.group(2).split(",")]
        r, g, b = (float(a) for a in args[:3])
        if not is_sage(r, g, b):
            return m.group(0)
        changed = True
        return "%s(%s)" % (fn, ", ".join([str(c) for c in shift(r, g, b)] + args[3:]))

    value = re.sub(r"#([0-9a-fA-F]{6})\b", hex_sub, value)
    value = re.sub(r"\b(rgba?)\(([\d.\s]+,[\d.\s]+,[\d.\s]+(?:,[\d.\s]+)?)\)", rgba_sub, value)
    return value, changed
