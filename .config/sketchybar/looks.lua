-- The look: colours, plus the active look's font (helpers/shapes.lua
-- owns fonts and shapes). Global LOOK (alias COLORS).
local colors = {}
local config_dir = os.getenv("CONFIG_DIR")
local theme_file = config_dir .. "/helpers/active_theme.txt"

-- Create the directory once when the script loads if not available yet
os.execute("mkdir -p " .. config_dir .. "/helpers")

-- 1. Define Common Colors
colors.white = 0xffffffff
colors.transparent = 0x00000000
colors.red = 0xffff4444
colors.orange = 0xffffa500
colors.charging = 0xffffd700

-- 2. Define Your Schemes
local schemes = {
	gruvbox = {
		look = "retro", -- default look (helpers/shapes.lua): warm, print-era palette
		bar_color = 0x70282828,
		accent_color = 0xffd79921,
		secondary_accent = 0xfffabd2f,
		space_focused_window = 0xff83a598, -- Gruvbox aqua: separates from the yellow accent for red-green colour vision
		disabled_color = 0xffd3d3d3,
		background = 0xfa1e1e2e,
		background_border = 0xff45475a,
		popup_background = 0xff282828,
		popup_border = 0xffd79921,
		pocket_color = 0xff83a598, -- its aqua: the yellow accent sits too near the kiwis' green for red-green vision
	},
	teal = {
		look = "glass", -- default look (helpers/shapes.lua): a cool hue that reads well under glass
		swatch = 0xff2cf9ed, -- the picker's dot: its navy accent vanishes on a dark popup
		-- Its accent (#001F30) vanishes on KiwiDesk's glass shelf:
		-- KiwiDesk gets these instead there.
		kiwi = {
			accent_color = 0xff2cf9ed,
			disabled_color = 0xff7fc4cc,
			space_focused_window = 0xffffb547,
		},
		bar_color = 0x40001f30,
		accent_color = 0xfa001f30,
		secondary_accent = 0xff397d89,
		space_focused_window = 0xff8a1c7c, -- Magenta: the old cyan matched the cyan pill
		disabled_color = 0xff397d89,
		background = 0xff2cf9ed,
		background_border = 0xfa001f30,
		popup_background = 0xff2cf9ed,
		popup_border = 0xfa001f30,
		pocket_color = 0xff2cf9ed, -- its cyan: the navy accent vanishes on the dark plate
		-- Under Liquid Glass the cyan pill drops to 25% and the dark
		-- wallpaper shows through: navy text vanishes there, so the
		-- glass pills take light text on a dark popup instead.
		glass = {
			text_color = 0xffe0fbf9,
			accent_color = 0xff2cf9ed,
			secondary_accent = 0xff7fc4cc,
			disabled_color = 0xff7fc4cc,
			space_focused_window = 0xffffb547,
			popup_background = 0xff001f30,
			popup_border = 0xff2cf9ed,
		},
	},
	blacknwhite = {
		look = "tiler", -- default look (helpers/shapes.lua): monochrome wants hard edges
		bar_color = 0x40000000,
		accent_color = 0xffffffff,
		secondary_accent = 0xffa9cce3,
		space_focused_window = 0xff00d2ff, -- Electric blue highlight
		disabled_color = 0xffb0b0b0,
		background = 0xfa101314,
		background_border = 0xffffffff,
		popup_background = 0xff101314,
		popup_border = 0xffffffff,
		pocket_color = 0xff00d2ff, -- its blue: white is Automatic's own ink
	},
	purple = {
		look = "neon", -- default look (helpers/shapes.lua): a saturated violet carries a bloom
		bar_color = 0x70140c42,
		accent_color = 0xffeb46f9,
		secondary_accent = 0xffbb8fce, -- light enough for the date on the dark pill
		space_focused_window = 0xff00f3ff, -- Neon cyan highlight
		disabled_color = 0xffb8a1d9,
		background = 0xfa140c42,
		background_border = 0xff2e2a5a,
		popup_background = 0xff140c42,
		popup_border = 0xffeb46f9,
		pocket_color = 0xffeb46f9,
	},
	red = {
		look = "tiler", -- default look (helpers/shapes.lua): a glowing red ring reads as an error
		bar_color = 0x7023090e,
		accent_color = 0xffff2453,
		secondary_accent = 0xffff6b81, -- light enough for the date on the dark pill
		space_focused_window = 0xfff7fc17, -- Neon yellow highlight
		disabled_color = 0xffe1a2a6,
		background = 0xfa23090e,
		background_border = 0xff3c1a22,
		popup_background = 0xff23090e,
		popup_border = 0xffff2453,
		pocket_color = 0xffff2453,
	},
	blue = {
		look = "glass", -- default look (helpers/shapes.lua): closest to native macOS
		bar_color = 0x70021254,
		accent_color = 0xff15bdf9,
		secondary_accent = 0xff5dade2,
		space_focused_window = 0xffff7f00, -- Neon orange highlight
		disabled_color = 0xffaac5e0,
		background = 0xfa021254,
		background_border = 0xff223973,
		popup_background = 0xff021254,
		popup_border = 0xff15bdf9,
		pocket_color = 0xff15bdf9,
	},
	green = {
		look = "strip", -- default look (helpers/shapes.lua): calm, native
		bar_color = 0x70003315,
		accent_color = 0xff1dfca1,
		secondary_accent = 0xff52be80,
		space_focused_window = 0xff15bdf9, -- Electric blue highlight
		disabled_color = 0xffa1e0c0,
		background = 0xfa003315,
		background_border = 0xff0f4d2b,
		popup_background = 0xff003315,
		popup_border = 0xff1dfca1,
		pocket_color = 0xff15bdf9, -- its blue: a mint pocket hides the green kiwis
	},
	orange = {
		look = "retro", -- default look (helpers/shapes.lua): warm, like gruvbox
		bar_color = 0x70381c02,
		accent_color = 0xfff97716,
		secondary_accent = 0xffeb984e,
		space_focused_window = 0xff15bdf9, -- Electric cyan highlight
		disabled_color = 0xffe0bfa1,
		background = 0xfa381c02,
		background_border = 0xff4f2e11,
		popup_background = 0xff381c02,
		popup_border = 0xfff97716,
		pocket_color = 0xfff97716,
	},
	yellow = {
		look = "strip", -- default look (helpers/shapes.lua): a yellow glow smears on light wallpapers
		bar_color = 0x702d2b02,
		accent_color = 0xfff7fc17,
		secondary_accent = 0xfff4d03f,
		space_focused_window = 0xffeb46f9, -- Magenta highlight
		disabled_color = 0xffe9dea1,
		background = 0xfa2d2b02,
		background_border = 0xff4e4b13,
		popup_background = 0xff2d2b02,
		popup_border = 0xfff7fc17,
		pocket_color = 0xfff7fc17,
	},
	liquid_glass = {
		look = "glass", -- default look (helpers/shapes.lua): it is the glass colour
		bar_color = 0x00000000,
		-- Plain text white; "on" in True Dark's cyan, which reads on the
		-- glass (4.7:1) and stays apart from the orange front-app
		-- highlight and the attention colours for red-green vision.
		text_color = 0xffffffff,
		accent_color = 0xff64d2ff,
		secondary_accent = 0xffd6eaf8,
		space_focused_window = 0xffff9f0a, -- Apple orange: white vs cyan merged for red-green colour vision
		disabled_color = 0xffc7c7cc, -- light enough to read on glass
		background = 0x20ffffff,
		background_border = 0x40ffffff,
		popup_background = 0xee1a1d1e,
		popup_border = 0x80ffffff,
		pocket_color = 0xff64d2ff,
	},
}

-- 2b. The "kiwidesk" scheme: built at load from the active KiwiDesk
-- profile's own colours (a missing key falls back to gui.json's
-- shared look), so sketchybar and KiwiDesk wear one palette.
-- Picking it hands KiwiDesk its profile colours back.
local kiwi_paths = {
	{ "border.set_focused_color", "border.focused_color" },
	{ "border.set_unfocused_color", "border.unfocused_color" },
	{ "kiwishelf.set_fill_color", "kiwishelf.fill_color" },
	{ "kiwishelf.set_border_color", "kiwishelf.border_color" },
	{ "kiwishelf.set_item_color", "kiwishelf.item_color" },
	{ "kiwishelf.set_active_item_color", "kiwishelf.active_item_color" },
	{ "kiwishelf.set_highlight_color", "kiwishelf.highlight_color" },
	{ "kiwishelf.set_hover_item_color", "kiwishelf.hover_item_color" },
	{ "kiwishelf.set_hover_fill_color", "kiwishelf.hover_fill_color" },
	{ "kiwishelf.set_group_badge_color", "kiwishelf.group_badge_color" },
	{ "kiwishelf.set_group_badge_text_color", "kiwishelf.group_badge_text_color" },
	{ "space_bar.set_focused_item_color", "space_bar.focused_item_color" },
	{ "space_bar.set_focused_highlight_color", "space_bar.focused_highlight_color" },
	{ "drag.set_ghost_border_color", "drag.ghost.border_color" },
	{ "drag.set_ghost_fill_color", "drag.ghost.fill_color" },
	{ "drag.set_drop_zone_border_color", "drag.drop_zone.border_color" },
	{ "drag.set_drop_zone_fill_color", "drag.drop_zone.fill_color" },
	{ "pocket.set_color", "pocket.color" },
}

-- Shape keys the "KiwiDesk" look restores (helpers/shapes.lua).
local style_paths = {
	"kiwishelf.background_style",
	"kiwishelf.background_fit",
	"kiwishelf.corner_roundness",
	"kiwishelf.border",
	"kiwishelf.border_width",
	"kiwishelf.highlight_width",
	"kiwishelf.outer_margin",
	"kiwishelf.inner_margin",
	"kiwishelf.thickness",
	"kiwishelf.item_gap",
	"kiwishelf.glyph_size",
	"kiwishelf.font_size",
	"kiwishelf.font_family",
	"kiwishelf.font_weight",
	"space_bar.glyph_gap",
	"gap.global.inner.horizontal",
	"gap.global.inner.vertical",
	"gap.global.outer.top",
	"gap.global.outer.bottom",
	"gap.global.outer.left",
	"gap.global.outer.right",
	"kiwishelf.liquid_glass",
	"kiwishelf.fill_fade",
	"drag.liquid_glass",
	"sticky.liquid_glass",
	"shortcut_panel.liquid_glass",
	"border.width",
	"border.corner_style",
	"border.glow",
	"border.glow_size",
	"border.sheen",
	"app_bar.active_indicator",
	"space_bar.active_indicator",
	"kiwishelf.alignment",
	"kiwishelf.order",
	"kiwishelf.icon_source",
	"kiwishelf.dim_factor",
	"space_bar.active_dim_factor",
	"kiwishelf.tint_hub_and_plates",
}

-- Reads every path above; returns { [path] = "#hex" } or nil. An
-- empty colour is Automatic and reads back as "", so picking the
-- KiwiDesk scheme hands Automatic back too.
local function read_kiwidesk_profile()
	local wanted = {}
	for _, entry in ipairs(kiwi_paths) do
		table.insert(wanted, entry[2])
	end
	local handle = io.popen(
		[[python3 - ']]
			.. table.concat(wanted, " ")
			.. [[' ']]
			.. table.concat(style_paths, " ")
			.. [[' 2>/dev/null <<'PY'
import json, os, subprocess, sys
base = os.path.expanduser("~/.config/KiwiDesk")
try:
    status = subprocess.run(["kiwidesk", "get_profile_status"],
        capture_output=True, text=True, timeout=2).stdout
    name = json.loads(status).get("name") or "Starter"
except Exception:
    name = "Starter"
def load(path):
    try:
        with open(path) as f:
            return json.load(f).get("settings", {})
    except Exception:
        return {}
sources = [load(os.path.join(base, "profiles", name + ".json")),
           load(os.path.join(base, "gui.json"))]
for path in sys.argv[1].split():
    for src in sources:
        node = src
        for key in path.split("."):
            node = node.get(key) if isinstance(node, dict) else None
        if isinstance(node, str) and node.startswith("#"):
            print(path + "=" + node)
            break
        if node == "":
            print("auto:" + path)
            break
glass = None
for src in sources:
    value = (src.get("kiwishelf") or {}).get("liquid_glass")
    if isinstance(value, bool):
        glass = value
        break
print("liquid_glass=" + ("on" if glass else "off"))
# The profile's own shape, for the "KiwiDesk" look.
for path in sys.argv[2].split():
    for src in sources:
        node = src
        for key in path.split("."):
            node = node.get(key) if isinstance(node, dict) else None
        if isinstance(node, (bool, int, float, str)):
            print("style:" + path + "=" + json.dumps(node))
            break
for src in sources:
    family = (src.get("kiwishelf") or {}).get("font_family")
    if isinstance(family, str) and family:
        print("font_family=" + family)
        break
PY]]
	)
	if not handle then
		return nil
	end
	local out = handle:read("*a")
	handle:close()
	local values = {}
	for path, hex in out:gmatch("([%w%._]+)=(#%x+)") do
		values[path] = hex
	end
	for path in out:gmatch("auto:([%w%._]+)") do
		values[path] = ""
	end
	values.liquid_glass = out:match("liquid_glass=on") ~= nil
	values.font_family = out:match("font_family=([^\n]+)")
	values.style = {}
	for path, raw in out:gmatch("style:([%w%._]+)=([^\n]+)") do
		if raw == "true" or raw == "false" then
			values.style[path] = raw == "true"
		else
			values.style[path] = tonumber(raw) or raw:match('^"(.*)"$') or raw
		end
	end
	return next(values) and values or nil
end

-- "#RRGGBB" / "#RRGGBBAA", the "#" optional -> 0xAARRGGBB
local function argb(hex)
	hex = "#" .. hex:gsub("^#", "")
	local rgb = tonumber(hex:sub(2, 7), 16)
	local alpha = #hex >= 9 and tonumber(hex:sub(8, 9), 16) or 0xff
	return alpha * 0x1000000 + rgb
end

local function with_alpha(value, alpha)
	-- Plain arithmetic, not bitwise operators: stylua's parser in the
	-- pre-commit hook only knows Lua 5.1.
	return value % 0x1000000 + alpha * 0x1000000
end
colors.with_alpha = with_alpha

local kiwi_profile_values = read_kiwidesk_profile()
local function build_kiwidesk_scheme()
	local v = function(path, fallback)
		local hex = kiwi_profile_values[path]
		return hex and hex ~= "" and argb(hex) or fallback
	end
	local fill = v("kiwishelf.fill_color", 0xb31a1a2e)
	schemes.kiwidesk = {
		label = "KiwiDesk",
		look = "kiwidesk", -- the profile's own shape too
		is_kiwidesk_profile = true,
		bar_color = fill,
		-- Sketchybar draws text and icons in accent_color, so it takes
		-- the shelf's text colours, not the (darker) ring purple.
		accent_color = v("kiwishelf.active_item_color", 0xffb38ed9),
		text_color = v("kiwishelf.item_color", 0xffe8eaf6),
		secondary_accent = v("kiwishelf.item_color", 0xffe8eaf6),
		space_focused_window = v("space_bar.focused_item_color", 0xffb38ed9),
		-- Dim = the text colour at 50%: text_color is item_color too, so
		-- the bare value would make "off" look the same as "on".
		disabled_color = with_alpha(v("kiwishelf.item_color", 0xffe8eaf6), 0x80),
		background = fill,
		background_border = v("kiwishelf.border_color", 0x59e8eaf6),
		popup_background = with_alpha(fill, 0xee),
		popup_border = v("kiwishelf.highlight_color", 0xff564ab6),
	}
end
if kiwi_profile_values then
	build_kiwidesk_scheme()
end

-- 2c. Looks (helpers/shapes.lua) own the shape, Liquid Glass
-- included. The worn look is kept in helpers/active_look.txt; a
-- colour switch keeps it. Each scheme names a default look, worn
-- only until a look was ever picked.
local shapes = require("helpers.shapes")
shapes.set_own(kiwi_profile_values and kiwi_profile_values.style)
colors.shapes = shapes
colors.look_file = config_dir .. "/helpers/active_look.txt"
colors.look_pin = nil
local lf = io.open(colors.look_file, "r")
if lf then
	local content = lf:read("*all"):gsub("%s+", "")
	if shapes.presets[content] then
		colors.look_pin = content
	end
	lf:close()
end

function colors.effective_look(name)
	local scheme = schemes[name]
	return colors.look_pin or (scheme and scheme.look) or "glass"
end

-- A scheme as worn under a look. Under Liquid Glass the pills turn
-- glass-like: the hue at most 25% and a light rim. KiwiDesk's real
-- glass keeps the theme's own tint (glass_tint; the owner prefers it
-- as is), and the scheme's `glass` table fixes colours that only work
-- on its opaque pill (teal's navy text). A copy: the scheme stays
-- as written, so a later non-glass look gets it back whole.
function colors.resolve(name, look)
	local scheme = schemes[name]
	if not scheme then
		return nil
	end
	local shape = shapes.get(look or colors.effective_look(name))
	local data = {}
	for k, v in pairs(scheme) do
		data[k] = v
	end
	if (shape.kiwi.glass or shape.sb.tint) and data.background then
		local alpha = math.floor(data.background / 0x1000000) % 0x100
		-- Real glass tints with the full colour; a flat tint is painted
		-- as is, so KiwiDesk gets the same see-through colour.
		data.glass_tint = shape.kiwi.glass and data.background or with_alpha(data.background, math.min(alpha, 0x40))
		-- The glass draws its own light edge; an opaque theme border
		-- inside it reads as a second line.
		data.glass_border = 0x40ffffff
		data.background = with_alpha(data.background, math.min(alpha, 0x40))
		data.background_border = 0x40ffffff
		for key, value in pairs(scheme.glass or {}) do
			data[key] = value
		end
	else
		-- The KiwiDesk overrides answer the glass shelf (teal's navy
		-- vanishes there); on an opaque shelf the scheme reads as is.
		data.kiwi = nil
	end
	data.shape = shape.sb
	data.font = shape.kiwi.font
	data.look = look or colors.effective_look(name)
	return data
end

-- 3. Select Active Scheme
local active_name
local first_available = next(schemes)

local f = io.open(theme_file, "r")
if f then
	local content = f:read("*all"):gsub("%s+", "")
	if schemes[content] then
		active_name = content
	end
	f:close()
end

active_name = active_name or (schemes.kiwidesk and "kiwidesk") or first_available
colors.look_pin = colors.look_pin or colors.effective_look(active_name)
-- 4. Merge. `colors.use` swaps the active scheme IN PLACE (the same
-- table every module holds as COLORS), so a live theme switch needs
-- no reload: helpers/theme.lua re-applies the colours afterwards.
local scheme_keys = {}
function colors.use(name)
	local data = colors.resolve(name)
	if not data then
		return false
	end
	for k in pairs(scheme_keys) do
		colors[k] = nil
	end
	scheme_keys = {}
	for k, v in pairs(data) do
		colors[k] = v
		scheme_keys[k] = true
	end
	-- Labels and icons read text_color; a scheme without one keeps its
	-- accent, as before.
	if not data.text_color then
		colors.text_color = colors.accent_color
		scheme_keys.text_color = true
	end
	colors.active_scheme_name = name
	if colors.resolve_font then
		colors.resolve_font(data.font)
	end
	return true
end

colors.use(active_name)
colors.all_schemes = schemes
colors.theme_file = theme_file

-- KiwiDesk colours per scheme key (replaces JankyBorders). Pushed
-- only when a theme is PICKED (items/theme_picker.lua), never at
-- load, so KiwiDesk keeps its profile's colours until you choose.
-- Live only (KiwiDesk does not save them). Anything not listed
-- keeps the profile's colour.
-- A source is a scheme key, or { key, alpha } for that colour at a
-- new alpha (0x00–0xff). Tints follow the profile's own alphas.
local kiwi_map = {
	-- Focus border
	{ "border.set_focused_color", "accent_color" },
	{ "border.set_unfocused_color", { "disabled_color", 0x40 } },
	-- KiwiShelf
	-- The pills' colour (KiwiDesk's glass tint), not bar_color: the
	-- bar strip itself is transparent.
	{ "kiwishelf.set_fill_color", "glass_tint" },
	{ "kiwishelf.set_border_color", "glass_border" },
	{ "kiwishelf.set_item_color", "disabled_color" },
	{ "kiwishelf.set_active_item_color", "accent_color" },
	{ "kiwishelf.set_highlight_color", "accent_color" },
	{ "kiwishelf.set_hover_item_color", "accent_color" },
	{ "kiwishelf.set_hover_fill_color", { "accent_color", 0x33 } },
	{ "kiwishelf.set_group_badge_color", "secondary_accent" },
	{ "kiwishelf.set_group_badge_text_color", "popup_background" },
	{ "space_bar.set_focused_item_color", "space_focused_window" },
	{ "space_bar.set_focused_highlight_color", "space_focused_window" },
	-- Dragging: the ghost in the accent, the drop zone in the
	-- theme's contrasting highlight.
	{ "drag.set_ghost_border_color", "accent_color" },
	{ "drag.set_ghost_fill_color", { "accent_color", 0x40 } },
	{ "drag.set_drop_zone_border_color", "space_focused_window" },
	{ "drag.set_drop_zone_fill_color", { "space_focused_window", 0x26 } },
	-- The pocket mark: one of the scheme's own accents, picked to clear
	-- KiwiDesk's red-green separation floor against the kiwis' green.
	{ "pocket.set_color", "pocket_color" },
}

-- 0xAARRGGBB -> "#RRGGBBAA"
local function kiwi_hex(value)
	return string.format("#%06X%02X", value % 0x1000000, math.floor(value / 0x1000000) % 0x100)
end

-- One shell command running each { verb, "#hex" }, every one even if
-- another is refused; "true" when empty or when the CLI is missing,
-- so a click never fails on it.
local function kiwi_shell(pairs_list)
	local parts = {}
	for _, entry in ipairs(pairs_list) do
		table.insert(parts, "kiwidesk " .. entry[1] .. " '" .. entry[2] .. "'")
	end
	if #parts == 0 then
		return "true"
	end
	return "{ command -v kiwidesk >/dev/null 2>&1 && " .. table.concat(parts, "; ") .. "; } >/dev/null 2>&1"
end

-- What picking `scheme` sends KiwiDesk: { verb, "#hex" } pairs.
local function kiwi_pushes(scheme)
	-- The KiwiDesk scheme hands the profile's exact colours back. Fonts
	-- belong to the looks (helpers/shapes.lua).
	if scheme.is_kiwidesk_profile then
		local list = {}
		for _, entry in ipairs(kiwi_paths) do
			local hex = kiwi_profile_values and kiwi_profile_values[entry[2]]
			if hex then
				table.insert(list, { entry[1], hex })
			end
		end
		return list
	end
	local list = {}
	for _, entry in ipairs(kiwi_map) do
		local source = entry[2]
		local key, alpha = source, nil
		if type(source) == "table" then
			key, alpha = source[1], source[2]
		end
		local value = (scheme.kiwi and scheme.kiwi[key]) or scheme[key]
		-- Glass off: KiwiDesk takes the pills' own colours.
		if key == "glass_tint" and not value then
			value = scheme.background
		elseif key == "glass_border" and not value then
			value = scheme.background_border
		end
		if value then
			if alpha then
				value = with_alpha(value, alpha)
			end
			table.insert(list, { entry[1], kiwi_hex(value) })
		end
	end
	return list
end

function colors.kiwidesk_command(scheme)
	return kiwi_shell(kiwi_pushes(scheme))
end

-- "#RRGGBB", "rrggbb" and "#rrggbbff" are one colour; "" is Automatic.
local function same_hex(a, b)
	local function full(hex)
		hex = (hex or ""):upper():gsub("^#", "")
		return #hex == 6 and hex .. "FF" or hex
	end
	return full(a) == full(b)
end

-- Whether KiwiDesk's live colours are the ones the active scheme
-- sends: the echo of our own pick, which must not repaint the bar.
-- A look holds no drag colours, so a path it lacks says nothing.
function colors.kiwidesk_wears_active(live)
	local path_of = {}
	for _, entry in ipairs(kiwi_paths) do
		path_of[entry[1]] = entry[2]
	end
	for _, push in ipairs(kiwi_pushes(colors)) do
		local worn = live[path_of[push[1]]]
		if worn and not same_hex(worn, push[2]) then
			return false
		end
	end
	return true
end

-- Rebuilds the "kiwidesk" scheme and look from what KiwiDesk wears
-- now, saved or not (`look.current`).
function colors.adopt_kiwidesk(live)
	kiwi_profile_values = live.colors
	shapes.set_own(live.style)
	build_kiwidesk_scheme()
end

-- Ghostty follows the picked scheme through an include its config
-- loads last (`config-file = ?sketchybar-colors`); SIGUSR2 makes a
-- running Ghostty reload it. Colour only: the Ghostty theme keeps its
-- ANSI palette and text colour, Ghostty its own opacity and blur.
-- The one switch: false leaves Ghostty alone (the bar then removes its
-- colours file at start, so Ghostty wears its own theme again).
colors.follow_ghostty = true
colors.ghostty_file = os.getenv("HOME") .. "/.config/ghostty/sketchybar-colors"

local function ghostty_hex(value)
	return string.format("#%06x", value % 0x1000000)
end

-- Relative luminance of 0xAARRGGBB, 0 (black) to 1 (white).
local function luminance(value)
	local function channel(shift)
		local c = math.floor(value / shift) % 0x100 / 255
		return c <= 0.04045 and c / 12.92 or ((c + 0.055) / 1.055) ^ 2.4
	end
	return 0.2126 * channel(0x10000) + 0.7152 * channel(0x100) + 0.0722 * channel(1)
end

-- Scales the RGB of 0xAARRGGBB by `factor`, keeping its hue; opaque.
local function scaled(value, factor)
	local out = 0
	for _, shift in ipairs({ 0x10000, 0x100, 1 }) do
		local c = math.floor(value / shift) % 0x100
		out = out + math.min(0xff, math.floor(c * factor + 0.5)) * shift
	end
	return 0xff000000 + out
end

-- Ghostty's theme keeps its light text, so a look's ground is darkened
-- until that text reads on it, and its accent lightened until it shows.
local function ghostty_ground(value)
	local factor = 1
	while luminance(scaled(value, factor)) > 0.06 and factor > 0.05 do
		factor = factor * 0.85
	end
	return scaled(value, factor)
end

local function ghostty_accent(value)
	local factor = 1
	while luminance(scaled(value, factor)) < 0.25 and factor < 8 do
		factor = factor * 1.2
	end
	return scaled(value, factor)
end

function colors.ghostty_config(scheme)
	-- bar_color is every scheme's dark tint (a pill can be bright, as
	-- teal's cyan), so the theme's light text stays readable on it.
	-- The cursor takes the KiwiDesk accent where a scheme has one: it
	-- answers a dark ground (teal's navy accent vanishes there).
	local raw = schemes[scheme.active_scheme_name] or {}
	local accent = (raw.kiwi and raw.kiwi.accent_color) or scheme.accent_color
	accent = ghostty_accent(accent)
	local ground = ghostty_hex(ghostty_ground(scheme.bar_color))
	return table.concat({
		"# Written by the sketchybar theme picker (looks.lua). Local, not in git.",
		"background = " .. ground,
		"cursor-color = " .. ghostty_hex(accent),
		"cursor-text = " .. ground,
		"selection-background = " .. ghostty_hex(accent),
		"selection-foreground = " .. ground,
		"split-divider-color = " .. ghostty_hex(accent),
	}, "\n")
end

-- Reload only a running Ghostty; never start one.
colors.ghostty_reload = "pkill -USR2 -x ghostty >/dev/null 2>&1; true"

-- Fonts. Words (titles, names, menu rows) wear the KiwiDesk shelf's
-- font so both bars share their handwriting; numbers and icons stay
-- Hack Nerd Font, whose equal-width digits keep readouts from
-- jittering and whose glyphs nothing else has.
colors.icon_font = "Hack Nerd Font"
colors.text_font = colors.icon_font
colors.text_style = "Semibold"

-- Style names vary per family (Apple Chancery's only one is
-- "Chancery", Charter's "Roman"), and sketchybar falls back to the
-- system font on a wrong one, so helpers/fontstyle asks macOS.
-- Nothing back = not installed: stay on Hack.
local fontstyle_dir = config_dir .. "/helpers/fontstyle"
os.execute("cd '" .. fontstyle_dir .. "' && make >/dev/null 2>&1")
local style_cache = {}
local function style_of(family)
	if style_cache[family] == nil then
		local handle = io.popen("'" .. fontstyle_dir .. "/bin/fontstyle' '" .. family:gsub("'", "") .. "' 2>/dev/null")
		local style = handle and handle:read("*l") or ""
		if handle then
			handle:close()
		end
		style_cache[family] = style or ""
	end
	return style_cache[family]
end

-- Sets the word font for the active look (called by colors.use); a
-- family sketchybar cannot find (Tiler's "System Monospaced") wears
-- Hack, monospaced too.
function colors.resolve_font(family)
	local style = family and style_of(family) or ""
	if style ~= "" then
		colors.text_font, colors.text_style = family, style
	else
		colors.text_font, colors.text_style = colors.icon_font, "Semibold"
	end
end
colors.resolve_font(colors.font)

-- A label font table for words; `scale` multiplies the default size.
function colors.word_font(scale)
	return {
		family = colors.text_font,
		style = colors.text_style,
		size = 13.5 * (scale or 1),
	}
end

return colors
