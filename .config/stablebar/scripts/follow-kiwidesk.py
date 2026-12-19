#!/usr/bin/env python3
"""StableBar follows the KiwiDesk look: colours, font, KiwiShelf shape.

  follow-kiwidesk.py           read `kiwidesk look.current`, apply it as
                               one `--batch` of `tokens` (session edit)
  follow-kiwidesk.py --stream  StableBar `stream` provider: print one
                               hidden-widget line, apply once, then run
                               `kiwidesk watch look_change -- <this>`
                               until StableBar stops the provider
  follow-kiwidesk.py --print   print the batch, apply nothing

Ghostty: writes ~/.config/ghostty/kiwidesk-colors (ground = the
shelf fill darkened, accent lightened, as SketchyBar's looks.lua did)
and reloads a running Ghostty with SIGUSR2.

Shape: background_fit "full" under the plain style draws one strip
(bar.style) and clears the group pills and their spacing and padding,
so every item sits the widgets' own padding apart; "hug", or the
boxed style, draws a pill per group.
corner_roundness (%), outer_margin (bar inset, at least EDGE_CLEAR;
pills keep a fixed 8 pt gap), border /
border_width (strip or pill outline) and liquid_glass map onto
bar/groupDefaults.
thickness is not mapped: the bar stays 32 pt (the notch) and every
pill 30 pt, as SketchyBar's.

Colour mapping (kiwishelf.* unless named; +NN = alpha):
  surface fill_color; surfacePopup fill_color+FF; hairline
  border_color; text item_color; textDim +80, textMuted +99, track
  +40, textWash and surfaceRaised +26; accent active_item_color;
  accentText hover_item_color; hoverFill hover_fill_color;
  spaceFocused space_bar.focused_item_color, spaceVisible +66;
  font font_family (System -> system, empty -> Hack Nerd Font);
  fontWeight font_weight. warning, critical, iconFont stay fixed.
  rateWidth, valueWidth, labelWidth, percentWidth: COLUMNS measured
  in that font with CoreText (text_width.py).
An empty KiwiDesk colour
(Automatic) keeps the token's current value. No --persist: StableBar
keeps session edits across --reload, and the stream re-applies at
every StableBar start.
"""

import json
import math
import os
import signal
import subprocess
import sys

sys.dont_write_bytecode = True  # no __pycache__ beside a stowed script
from text_width import width_of  # noqa: E402

STABLEBAR = os.environ.get(
    "STABLEBAR", "/Applications/StableBar.app/Contents/MacOS/StableBar"
)
CONFIG = os.environ.get("STABLEBAR_CONFIG") or os.path.expanduser(
    "~/.config/stablebar/config.json"
)
FONT_FALLBACK = "Hack Nerd Font"
TMP = os.environ.get("TMPDIR", "/tmp")
PIDFILE = os.path.join(TMP, "stablebar-follow-kiwidesk.pid")
STAMP = os.path.join(TMP, "stablebar-follow-kiwidesk.last")
BAR_HEIGHT = 32
PILL_HEIGHT = 28  # 2 pt clear of the screen top and bottom
# min pt from the screen edge to a pill: the display's rounded
# corners clip anything closer
EDGE_CLEAR = 10
PILL_GAP = 8  # fixed, not the look's item_gap (owner 2026-12-19)
# Fixed text columns in the two-line widgets (network, CPU/GPU), sized
# to the look's font: token -> texts ("#" = the font's widest digit).
# SLACK covers StableBar drawing text wider than CoreText's advance:
# Apple Chancery's "100" clipped at advance + 2.1 pt, fit at + 3.1.
COLUMN_FONT_SIZE = 9.5
COLUMN_SLACK = 3.5
COLUMNS = {
    "rateWidth": ["### bit/s", "### kbit/s", "### Mbit/s", "### Gbit/s"],
    "valueWidth": ["100"],
    "labelWidth": ["CPU", "GPU"],
    "percentWidth": ["%"],
}
# KiwiDesk family names StableBar's fonts can't resolve.
FONT_NAMES = {"System": "system", "System Monospaced": "Menlo"}

# KiwiDesk font_weight (CSS-style 100-900) -> StableBar fontWeight.
WEIGHTS = [
    (150, "ultralight"),
    (250, "thin"),
    (350, "light"),
    (450, "regular"),
    (550, "medium"),
    (650, "semibold"),
]


def weight_name(value):
    try:
        number = float(value)
    except (TypeError, ValueError):
        return "regular"
    if number <= 0:
        return "regular"
    for limit, name in WEIGHTS:
        if number < limit:
            return name
    return "bold"


def rgb(hex_color):
    """'#RRGGBB' of a '#RRGGBB[AA]' colour, or None when empty."""
    if not isinstance(hex_color, str):
        return None
    value = hex_color.strip().lstrip("#")
    if len(value) not in (6, 8):
        return None
    return "#" + value[:6].upper()


def full(hex_color):
    base = rgb(hex_color)
    return None if base is None else "#" + hex_color.strip().lstrip("#").upper()


def tokens_for(look):
    colors = look.get("colors", {})
    style = look.get("style", {})
    item = rgb(colors.get("kiwishelf.item_color"))
    fill = colors.get("kiwishelf.fill_color")
    accent = full(colors.get("kiwishelf.active_item_color"))
    space = rgb(colors.get("space_bar.focused_item_color"))
    tokens = {
        "surface": full(fill),
        # Popups: opaque, so the window behind never shows through.
        "surfacePopup": rgb(fill) and rgb(fill) + "FF",
        "hairline": full(colors.get("kiwishelf.border_color")),
        "text": item,
        "textDim": item and item + "80",
        "textMuted": item and item + "99",
        "track": item and item + "40",
        "textWash": item and item + "26",
        "surfaceRaised": item and item + "26",
        "accent": accent,
        "accentText": full(colors.get("kiwishelf.hover_item_color")),
        "hoverFill": full(colors.get("kiwishelf.hover_fill_color")),
        "spaceFocused": space,
        "spaceVisible": space and space + "66",
    }
    tokens = {key: value for key, value in tokens.items() if value}
    family = style.get("kiwishelf.font_family")
    family = family.strip() if isinstance(family, str) else ""
    tokens["font"] = FONT_NAMES.get(family, family) or FONT_FALLBACK
    tokens["fontWeight"] = weight_name(style.get("kiwishelf.font_weight"))
    tokens.update(column_widths(tokens["font"], tokens["fontWeight"]))
    return tokens


def column_widths(font, weight):
    """COLUMNS widths in `font`; none when CoreText can't resolve it."""
    bold = weight in ("semibold", "bold")
    widths = {}
    for token, texts in COLUMNS.items():
        width = width_of(font, COLUMN_FONT_SIZE, texts, bold=bold)
        if width is None:
            return {}
        widths[token] = math.ceil(width + COLUMN_SLACK)
    return widths


# Ghostty follows the look through an include its config loads last
# (`config-file = ?kiwidesk-colors`); SIGUSR2 reloads a running Ghostty,
# never starts one. Colour only: the theme keeps its palette and text.
GHOSTTY_FILE = os.path.expanduser("~/.config/ghostty/kiwidesk-colors")


def channels(hex_color):
    value = hex_color.lstrip("#")[:6]
    return [int(value[i : i + 2], 16) for i in (0, 2, 4)]


def luminance(rgb_values):
    def linear(c):
        c = c / 255
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4

    r, g, b = (linear(c) for c in rgb_values)
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def scaled(rgb_values, factor):
    return [min(0xFF, int(c * factor + 0.5)) for c in rgb_values]


def ghostty_ground(hex_color):
    """Darkened until the theme's light text reads on it."""
    base, factor = channels(hex_color), 1.0
    while luminance(scaled(base, factor)) > 0.06 and factor > 0.05:
        factor *= 0.85
    return scaled(base, factor)


def ghostty_accent(hex_color):
    """Lightened until it shows on the dark ground."""
    base, factor = channels(hex_color), 1.0
    while luminance(scaled(base, factor)) < 0.25 and factor < 8:
        factor *= 1.2
    return scaled(base, factor)


def ghostty_config(look):
    colors = look.get("colors", {})
    fill = rgb(colors.get("kiwishelf.fill_color"))
    accent = rgb(colors.get("kiwishelf.active_item_color"))
    if not fill or not accent:
        return None

    def hexed(v):
        return "#%02x%02x%02x" % tuple(v)

    ground, cursor = hexed(ghostty_ground(fill)), hexed(ghostty_accent(accent))
    return (
        "\n".join(
            [
                "# Written by StableBar's look sync (follow-kiwidesk.py). Local,"
                " not in git.",
                f"background = {ground}",
                f"cursor-color = {cursor}",
                f"cursor-text = {ground}",
                f"selection-background = {cursor}",
                f"selection-foreground = {ground}",
                f"split-divider-color = {cursor}",
            ]
        )
        + "\n"
    )


def sync_ghostty(look):
    text = ghostty_config(look)
    if text is None:
        return
    try:
        with open(GHOSTTY_FILE) as handle:
            if handle.read() == text:
                return
    except OSError:
        pass
    with open(GHOSTTY_FILE, "w") as handle:
        handle.write(text)
    subprocess.run(
        ["pkill", "-USR2", "-x", "ghostty"],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )


def number(style, key, fallback):
    value = style.get(key)
    return (
        value
        if isinstance(value, (int, float)) and not isinstance(value, bool)
        else fallback
    )


def shape_for(look):
    """bar and groupDefaults edits for the KiwiShelf shape."""
    style = look.get("style", {})
    # The fit reaches only the plain plate; boxed draws a box per item
    # whatever the fit, so it stays pills (lua-reference set_background_fit).
    boxed = style.get("kiwishelf.background_style") == "boxed"
    full_strip = not boxed and style.get("kiwishelf.background_fit") == "full"
    roundness = max(0, min(number(style, "kiwishelf.corner_roundness", 100), 100)) / 100
    margin = max(0, number(style, "kiwishelf.outer_margin", 6))
    border = bool(style.get("kiwishelf.border"))
    width = number(style, "kiwishelf.border_width", 1) if border else 0
    glass = bool(style.get("kiwishelf.liquid_glass"))
    clear = "#00000000"
    if full_strip:
        vertical = min(margin, 4)
        strip = BAR_HEIGHT - 2 * vertical
        bar = {
            "marginHorizontal": margin,
            "marginVertical": vertical,
            "inset": EDGE_CLEAR,
            # one strip: a group boundary gaps like items inside a group
            "spacing": 0,
            "style": {
                "background": "@token.surface",
                "cornerRadius": round(roundness * strip / 2, 1),
                "borderColor": "@token.hairline",
                "borderWidth": width,
                "borderEdges": "all",
            },
        }
        groups = {"background": clear, "borderWidth": 0, "paddingHorizontal": 0}
    else:
        bar = {
            "marginHorizontal": 0,
            "marginVertical": 0,
            "inset": max(margin, EDGE_CLEAR),
            "spacing": PILL_GAP,
            "style": {"background": clear, "cornerRadius": 0, "borderWidth": 0},
        }
        # The look's border outlines each pill, as KiwiShelf's own.
        radius = round(roundness * PILL_HEIGHT / 2, 1)
        groups = {
            "background": "@token.surface",
            "cornerRadius": radius,
            # keep content clear of the rounded ends
            "paddingHorizontal": max(8, round(radius * 0.5, 1)),
            "borderColor": "@token.hairline",
            "borderWidth": width,
        }
    bar["glass"] = {
        "enabled": glass,
        "groups": True,
        "popups": False,
        "widgets": False,
        "bar": True,
    }
    return bar, groups


def batch_for(look):
    bar, groups = shape_for(look)
    return [
        {"action": "tokens", "properties": tokens_for(look)},
        {"action": "bar", "properties": bar},
        {"action": "groupDefaults", "properties": groups},
    ]


def read_look():
    out = subprocess.run(
        ["kiwidesk", "look.current"],
        capture_output=True,
        text=True,
        timeout=10,
        check=True,
    ).stdout
    return json.loads(out)


def bar_pid():
    try:
        out = subprocess.run(
            [STABLEBAR, "--config", CONFIG, "--status"],
            capture_output=True,
            text=True,
            timeout=10,
            check=True,
        ).stdout
        return str(json.loads(out).get("pid", ""))
    except (subprocess.SubprocessError, OSError, ValueError):
        return ""


def apply(force=False):
    look = read_look()
    sync_ghostty(look)
    batch = json.dumps(batch_for(look), sort_keys=True)
    stamp = bar_pid() + "\n" + batch
    try:
        with open(STAMP) as handle:
            if handle.read() == stamp and not force:
                return 0
    except OSError:
        pass
    result = subprocess.run(
        [STABLEBAR, "--config", CONFIG, "--batch", batch],
        capture_output=True,
        text=True,
        timeout=20,
    )
    if result.returncode != 0:
        sys.stderr.write(result.stderr or result.stdout)
    else:
        with open(STAMP, "w") as handle:
            handle.write(stamp)
    return result.returncode


def stop_previous():
    """End a watcher an earlier, crashed StableBar left behind."""
    try:
        with open(PIDFILE) as handle:
            pid = int(handle.read().strip())
        os.kill(pid, signal.SIGTERM)
    except (OSError, ValueError):
        pass


def stream():
    print(json.dumps({"text": "", "hidden": True}), flush=True)
    try:
        apply()
    except (subprocess.SubprocessError, OSError, ValueError) as error:
        sys.stderr.write(f"look sync: {error}\n")
    stop_previous()
    watcher = subprocess.Popen(
        ["kiwidesk", "watch", "look_change", "--", os.path.abspath(__file__)],
        stdin=subprocess.DEVNULL,
        stdout=subprocess.DEVNULL,
        stderr=sys.stderr,
    )
    with open(PIDFILE, "w") as handle:
        handle.write(str(watcher.pid))

    def finish(*_):
        watcher.terminate()
        sys.exit(0)

    signal.signal(signal.SIGTERM, finish)
    signal.signal(signal.SIGHUP, finish)
    code = watcher.wait()
    sys.exit(code or 1)


def main():
    if "--stream" in sys.argv[1:]:
        stream()
    elif "--print" in sys.argv[1:]:
        print(json.dumps(batch_for(read_look()), indent=2))
    else:
        sys.exit(apply(force="--force" in sys.argv[1:]))


if __name__ == "__main__":
    main()
