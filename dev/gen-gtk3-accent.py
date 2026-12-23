#!/usr/bin/env python3
"""Write Yaru's sage accent, recoloured to the theme's slate, into gtk-3.0/gtk.css.

Yaru GTK3 is compiled Sass, so its accent (#637769 and ~40 derived shades) is
hard-coded in hundreds of declarations rather than read from a variable. This
script extracts every declaration that uses a sage-family colour from the
installed Yaru theme, hue-shifts those colours to slate, and inlines them in
gtk-3.0/gtk.css between the GENERATED markers (inline, not @import: snaps see
gtk.css through a symlink, so a relative import would not resolve). The block
sits before the handwritten rules so those still win. User CSS outranks the
theme in GTK, so this applies to every GTK3 app without replacing Yaru.

Usage: dev/gen-gtk3-accent.py   (re-run after a Yaru update)
"""
import re
import subprocess
from pathlib import Path

from slate import THEME, recolour

REPO = Path(__file__).resolve().parent.parent
GRESOURCE = f"/usr/share/themes/{THEME}/gtk-3.0/gtk.gresource"
css = subprocess.run(
    ["gresource", "extract", GRESOURCE, f"/com/ubuntu/themes/{THEME}/3.0/gtk.css"],
    check=True, capture_output=True, text=True).stdout
css = re.sub(r"/\*.*?\*/", "", css, flags=re.S)

out = []
for m in re.finditer(r"([^{}@]+)\{([^{}]*)\}", css):
    selector, body = m.group(1).strip(), m.group(2)
    decls = []
    for decl in body.split(";"):
        if ":" not in decl:
            continue
        new, changed = recolour(decl.strip())
        if changed:
            decls.append(new)
    if decls:
        out.append("%s {\n  %s; }" % (selector, ";\n  ".join(decls)))

defines = []
for m in re.finditer(r"@define-color\s+(\S+)\s+([^;]+);", css):
    new, changed = recolour(m.group(2))
    if changed:
        defines.append("@define-color %s %s;" % (m.group(1), new))

BEGIN = "/* ==== BEGIN GENERATED ACCENT (dev/gen-gtk3-accent.py) ==== */"
END = "/* ==== END GENERATED ACCENT ==== */"
block = (BEGIN + "\n/* Yaru %s's sage accent, hue-shifted to slate. Do not edit by hand. */\n\n" % THEME
         + "\n".join(defines) + "\n\n" + "\n\n".join(out) + "\n" + END)

dest = REPO / "gtk-3.0" / "gtk.css"
text = dest.read_text()
if BEGIN in text:
    text = text[:text.index(BEGIN)] + block + text[text.index(END) + len(END):]
else:
    # after the file's header comment
    cut = text.index("*/") + 2
    text = text[:cut] + "\n\n\n" + block + text[cut:]
dest.write_text(text)
print("updated %s: %d rules, %d colour defines" % (dest.relative_to(REPO), len(out), len(defines)))
