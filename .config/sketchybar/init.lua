require("globals")
-- The C helpers' bin/ is gitignored, so a fresh clone has none; make
-- is a no-op when a binary is up to date.
os.execute('cd "$CONFIG_DIR/helpers/menus" && make >/dev/null 2>&1')
os.execute('cd "$CONFIG_DIR/helpers/events" && make >/dev/null 2>&1')
os.execute('cd "$CONFIG_DIR/helpers/mouse" && make >/dev/null 2>&1')
SBAR.begin_config()

local separator_module = require("items.separator")

require("items.menus")
separator_module.create("menu_separator")

-- Right items, from the right edge inwards.
-- An invisible anchor at the right pill's far end for the month view:
-- right items lay out in the order they are added, so it must come
-- first. (A `--move` at load runs before the items exist.)
CAL_VIEW_ANCHOR = SBAR.add("item", "cal.view.anchor", {
	position = "right",
	width = 0,
	padding_left = 0,
	padding_right = 0,
	icon = { drawing = false },
	label = { drawing = false },
})
require("items.theme_picker")
require("items.calendar")
require("items.next_event")
require("items.control_center")
require("items.battery")
require("items.devices")
require("items.volume")
require("items.tailscale")
require("items.pomodoro")

SBAR.add("bracket", "right.bracket", { "theme_picker", "pomodoro" }, { background = { drawing = true } })
separator_module.create("spotify_separator", "right")
require("items.spotify")

separator_module.create("resources_separator")
require("items.resources")

-- The active look's pill shape (or strip), now that the pills exist.
THEME.apply_shape()
-- Ghostty follows the active scheme from the start, not only on a pick.
THEME.sync_ghostty()
SBAR.end_config()

SBAR.event_loop()
