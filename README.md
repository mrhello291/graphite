# Graphite

Neutral graphite-grey UI on light frosted glass, with a slate accent. The top bar
and dock are clear glass that blends into the wallpaper. The example profile of
[linux-themer](https://github.com/mrhello291/linux-themer), which brings it along. Made for
Ubuntu 26.04 / GNOME 50.

```console
$ themer apply graphite
```

Needs Ubuntu's `yaru-theme-gtk` and `gnome-shell-extensions` (both preinstalled).

![Graphite on GNOME 50: Files, Text Editor and the terminal over the Graphite wallpaper, with the clear-glass dock and top bar](images/desktop.webp)

## The look

Graphite is meant to feel quiet: greys that step back so your windows don't
compete with the desktop, glass that shows the wallpaper's colour instead of
going black, and one accent, slate, used sparingly for what's on or selected.

| Quick settings | Calendar and notifications |
|---|---|
| ![Quick settings: frosted panel, slate toggles for Wi-Fi and Dark Style](images/quick-settings.webp) | ![The calendar and notifications: frosted cards, today in slate](images/calendar.webp) |
| Borderless frosted cards; the toggles that are on turn slate, the rest stay glass. | The same cards and the same slate for today, set in Mona Sans. |

| Overview | App grid |
|---|---|
| ![The overview: window previews over the blurred wallpaper](images/overview.webp) | ![The app grid: Colloid's icons in grey, frosted folders](images/app-grid.webp) |
| The wallpaper blurred light rather than dimmed, so the windows float on it. | Colloid's icons with grey folders; apps it lacks get Graphite's own icons. |

![The lock screen: a large thin clock over the blurred wallpaper](images/lock-screen.webp)

**Lock screen.** A large, thin clock over the wallpaper, blurred (GNOME 50 has no
separate lock picture), and a small frosted pill to unlock.

<sub>Screenshots: a real GNOME Shell 50 running headless in themer's sandbox, with
Graphite applied by `themer apply graphite` and the apps as Ubuntu ships them.</sub>

## What's in it

| area | what |
|---|---|
| **Shell** | `shell/Graphite/gnome-shell/gnome-shell.css` on top of Yaru-dark: borderless frosted cards, slate accent |
| **Apps** | `gtk-4.0/gtk.css` (libadwaita: translucent chrome, the same titlebar controls everywhere); `gtk-3.0/` on Yaru-sage-dark, its sage accent recoloured to slate; `qt/` runs Qt apps through XWayland so their titlebars match; `apps/ptyxis/` gives the terminal Atom's neutral greys, a little translucent |
| **Icons** | Graphite-Colloid (Colloid in grey, Dark or Light, built from source with build steps; its install script is never run), plus `icons/overrides/` for apps Colloid lacks |
| **Pointer** | Bibata Modern Ice |
| **Fonts** | Mona Sans (interface, documents, window titles), JetBrains Mono (monospace), for every app; Noto Color Emoji as the emoji fallback |
| **Extensions** | Blur My Shell and Dash to Dock (pinned in `themer.lock`), User Themes (Ubuntu's), and three of its own: `crisp-icons` (sharp icons while zoomed), `graphite-lock-screen` (the lock screen, which the shell theme can't reach), `graphite-bms-accent` (slate over Blur My Shell's accent colours). Keeps Ubuntu Dock off: two docks would show |
| **Wallpaper** | `wallpapers/Graphite/`: slate light over graphite, dark enough for the clear glass; the lock screen shows it blurred |
| **Sounds** | six sets (Ocean, Deepin, elementary, Yaru, Ubuntu Touch, Freedesktop), loudness-matched. Picked: elementary's bell for alerts, Ocean's new-mail sound for notifications, Deepin's shutter for screenshots, Ocean's service-login at login, Ocean for the rest. Each set's `CREDITS` names its source and licence |
| **Settings** | `dconf/` (dark style, slate accent …), `extensions.d/` (Blur My Shell's pipelines, Dash to Dock) |
| **Launchers** | launcher icons fixed for snaps |

## How the parts fit together

Graphite is one look spread over several places that don't know about each other.
That's why it's a profile and not a set of separate themes:

```mermaid
flowchart TB
    SL["slate #5d7186"]:::slate
    SL --> SH["shell CSS<br/>top bar, quick settings, overview"]:::tinted
    SL --> G4["GTK 4 CSS<br/>libadwaita apps"]:::tinted
    SL --> G3["GTK 3 CSS<br/>Yaru-sage-dark's sage recoloured<br/>(dev/gen-gtk3-accent.py)"]:::tinted
    SL --> GP["a slate Yaru-sage-dark<br/>plain GTK 4 apps, Chrome<br/>(dev/gen-gtk4-accent.py)"]:::tinted
    SL --> BA["graphite-bms-accent<br/>over Blur My Shell's accent"]:::tinted
    SL --> LS["graphite-lock-screen"]:::tinted
    GL["frosted glass"]:::glass
    GL --> BP["Blur My Shell pipelines<br/>(dev/pipelines.py)"]:::glass
    GL --> SH
    GL --> DD["Dash to Dock: clear glass"]:::glass
    WP["wallpaper: dark enough<br/>for the clear glass"]:::graphite --> GL
    DK["dark style<br/>(requires.settings: color-scheme)"]:::dark --> SH
    DK --> G3
    classDef slate fill:#5d7186,stroke:#3e4c5b,color:#ffffff
    classDef tinted fill:#d5dce4,stroke:#5d7186,color:#1e2730
    classDef glass fill:#f4f7fa,stroke:#9aa8b6,stroke-dasharray:5 3,color:#1e2730
    classDef graphite fill:#3a4452,stroke:#9aa8b6,color:#f4f7fa
    classDef dark fill:#1f2329,stroke:#9aa8b6,color:#e6e9ee
```

- **Slate everywhere.** The accent is drawn by each part's own CSS, not taken from
  GNOME's accent setting. On Ubuntu, the `slate` setting maps to a Yaru colour, and
  no setting gives Graphite's `#5d7186`.
- **Dark style is required.** The shell and GTK 3 themes are dark only. Switch GNOME
  to light and themer tells you what that breaks (it's named in
  `[requires.settings]`).
- **The glass depends on the wallpaper.** The top bar and dock are clear, so the
  wallpaper is part of the look; `themer pick wallpaper yours` keeps your own if you
  prefer.

## Menus have no gradient

Graphite's menus are one flat colour. Blur My Shell makes a menu's background
transparent, but that only clears its colour. A gradient stays, and what was left of it
faded the glass to near-black at the lower end. The top bar had the same problem once.

## Accent over Blur My Shell

With Blur My Shell's dark popup style (`style-popup = 1`), its stylesheet paints checked
quick toggles, today in the calendar and focus rings with `-st-accent-color !important`.
In St, extension stylesheets outrank the shell theme whatever the specificity, and
Ubuntu's St maps the `slate` accent setting to Yaru's sage `#657B69`. So those widgets
came out sage.

`graphite-bms-accent` is an extension stylesheet too. Its rules start with
`#uiGroup.bms-popup-background-dark` (the actor Blur My Shell puts its class on), and the
id outranks every Blur My Shell rule. Where the shell theme styles a widget, the rules
repeat its values; elsewhere they keep Blur My Shell's shape and swap the accent for
slate.

Release 80 dropped the transparent style Graphite was made for. The dark one is nearly
the same, and the same extension takes back what it adds: a hairline round dialogs, a box
in open submenus, pill-shaped cards and stronger highlights in the dock. The class names
belong to that release, so `themer.lock` pins it. Before moving to a newer one, run
`BMS_DIR=<its folder> dev/check-accent.sh` and compare pictures.

`dev/check-accent.sh` resolves the 29 affected widgets with St under four system
accents and fails if any colour changes. That needs no reference colours: a widget
that follows the system accent is caught because its colour moves. The sandbox run
includes that check.

## No sage left over

The same sage showed wherever Yaru draws something Graphite doesn't restyle: selected
text, the preview when you tile a window, the boxes you drag with the mouse. Three places
draw those, and each needed its own answer:

| where | what covers it | why this way |
|---|---|---|
| the shell | `shell/Graphite/gnome-shell/accent.css`: Yaru's accent rules in slate | it's imported, and St gives imported rules less weight, so every handwritten rule still wins |
| plain GTK 4 apps, and Chrome's own colours | a copy of Yaru-sage-dark in `~/.local/share/themes`, with slate for sage | GTK looks there before `/usr/share/themes`. In `~/.config/gtk-4.0/gtk.css` the rules would reach libadwaita apps too |
| GTK 3 apps | the generated block in `gtk-3.0/gtk.css` | that file is only read by GTK 3 |

All three are generated from the installed Yaru, so run the generators again after a Yaru
update. `dev/check-shell-accent.sh` fails if any of the 546 selectors Yaru colours with
the accent still follows it.

## Authoring tools (`dev/`)

themer ignores `dev/`. These are for working on Graphite itself.

| tool | use |
|---|---|
| `dev/check-shell-css.sh` | parse the shell CSS with St, GNOME Shell's own CSS engine |
| `dev/st-query.sh "stage\|.quick-toggle@checked"` | what St resolves a selector chain to (`ST_EXTRA_CSS=` adds extension stylesheets) |
| `dev/preview.py gtk4\|adw\|gtk3 out.png` | render GTK widgets with the current CSS |
| `dev/shot.py out.png` | screenshot helper |
| `dev/check-accent.sh` | check that no widget Blur My Shell paints follows the system accent |
| `dev/check-shell-accent.sh` | the same for the shell theme itself |
| `dev/gen-shell-accent.py` | regenerate `shell/Graphite/gnome-shell/accent.css` |
| `dev/gen-gtk3-accent.py` | regenerate the GTK 3 accent block in `gtk-3.0/gtk.css` |
| `dev/gen-gtk4-accent.py` | regenerate the slate Yaru for plain GTK 4 apps, in `home/` |
| `dev/gen-wallpaper.py` | regenerate `wallpapers/Graphite/graphite.jpg` (`out.png 1280 720` for a preview) |
| `dev/gen-sounds.py` | regenerate `sounds/` from the sets' upstream sources at pinned release tags (needs git and ffmpeg) |
| `dev/pipelines.py` | regenerate `extensions.d/blur-my-shell-pipelines.toml` from its table |
