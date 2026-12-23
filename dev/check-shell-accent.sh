#!/usr/bin/env bash
# The shell theme on its own must not depend on the system accent either.
#
#   dev/check-shell-accent.sh [shell-theme-folder]     (default: shell/Graphite)
#
# Takes every selector Yaru colours with -st-accent-*, resolves it with St (GNOME Shell's CSS
# engine) in this theme under two system accents, and fails if a colour moves: then the theme
# neither restyles it nor covers it in accent.css. The accent is set in a throwaway GSettings
# keyfile, so the desktop's own settings aren't read or changed.
set -euo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
css="$(readlink -f "${1:-$here/shell/Graphite}")/gnome-shell/gnome-shell.css"
yaru=/usr/share/gnome-shell/theme/Yaru-dark/gnome-shell.css
[ -f "$css" ] && [ -f "$yaru" ] || { echo "not found: $css or $yaru"; exit 2; }
lib="$(dirname "$(find /usr/lib -name 'St-*.typelib' -path '*gnome-shell*' 2>/dev/null | head -1)")"
mutter="$(dirname "$(find /usr/lib -name 'Clutter-*.typelib' -path '*mutter*' 2>/dev/null | head -1)")"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT

cat > "$tmp/resolve.js" <<'JS'
const {St, Gio, GLib} = imports.gi;
const [themeCss, yaruCss] = ARGV;
const theme = new St.Theme({application_stylesheet: Gio.File.new_for_path(themeCss)});
const ctx = new St.ThemeContext();
ctx.set_theme(theme);
const css = new TextDecoder().decode(GLib.file_get_contents(yaruCss)[1]).replace(/\/\*[\s\S]*?\*\//g, '');
const hex = c => '#' + [c.red, c.green, c.blue, c.alpha].map(v => v.toString(16).padStart(2, '0')).join('');
const all = (part, re) => [...part.matchAll(re)].map(m => m[1]).join(' ') || null;
const seen = new Set();
for (const [, selectors, body] of css.matchAll(/([^{}]+)\{([^{}]*)\}/g)) {
    if (!body.includes('-st-accent')) continue;
    for (const sel of selectors.split(',').map(s => s.trim().replace(/\s+/g, ' ')).filter(Boolean)) {
        if (seen.has(sel)) continue;
        seen.add(sel);
        let node = ctx.get_root_node();
        for (const part of sel.replace(/\s*>\s*/g, ' ').split(' ')) {
            const name = part.match(/^St(\w+)/)?.[1];
            node = St.ThemeNode.new(ctx, node, theme, (St[name] ?? St.Widget).$gtype,
                part.match(/#([\w-]+)/)?.[1] ?? null, all(part, /\.([\w-]+)/g), all(part, /:([\w-]+)/g), '');
        }
        const out = [`bg ${hex(node.get_background_color())}`, `fg ${hex(node.get_foreground_color())}`];
        if ([0, 1, 2, 3].some(i => node.get_border_width(i))) out.push(`border ${hex(node.get_border_color(0))}`);
        const shadow = node.get_box_shadow();
        if (shadow) out.push(`shadow ${hex(shadow.color)}`);
        for (const p of ['selection-background-color', 'selected-color', 'caret-color', '-barlevel-active-background-color']) {
            const [ok, c] = node.lookup_color(p, true);
            if (ok) out.push(`${p} ${hex(c)}`);
        }
        print(`${sel}\t${out.join('  ')}`);
    }
}
JS

resolve() {   # resolve <accent> <stylesheet>
    mkdir -p "$tmp/$1/glib-2.0/settings"
    printf "[org/gnome/desktop/interface]\naccent-color='%s'\n" "$1" > "$tmp/$1/glib-2.0/settings/keyfile"
    GSETTINGS_BACKEND=keyfile XDG_CONFIG_HOME="$tmp/$1" LD_LIBRARY_PATH="$lib:$mutter" GI_TYPELIB_PATH="$lib:$mutter" \
        gjs "$tmp/resolve.js" "$2" "$yaru" 2>/dev/null
}
for accent in red blue; do
    resolve $accent "$css" > "$tmp/$accent.txt" & resolve $accent "$yaru" > "$tmp/yaru-$accent.txt" & done; wait
total="$(wc -l < "$tmp/red.txt")"
moves() { diff "$tmp/$1red.txt" "$tmp/$1blue.txt" | grep '^<' | cut -c3- || true; }
yaru_moves="$(moves yaru- | wc -l)"
[ "$total" -gt 100 ] && [ "$yaru_moves" -gt 100 ] || { echo "St resolved too little: $total selectors, $yaru_moves follow the accent in Yaru"; exit 2; }
echo "$total selectors; in Yaru itself $yaru_moves of them follow the system accent"
left="$(moves "")"
[ -z "$left" ] || { echo "FAIL these still do:"; echo "$left"; exit 1; }
echo "OK: none does in $(basename "$(dirname "$(dirname "$css")")")"
