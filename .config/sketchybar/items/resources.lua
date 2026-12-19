-- CPU, GPU and RAM load, then network throughput.

local core_count = 1
local handle = io.popen("sysctl -n machdep.cpu.thread_count")
if handle then
	local result = handle:read("*a")
	core_count = tonumber(result) or 1
	handle:close()
end

local graph_width = 140

-- CPU, GPU and RAM as compact "icon NN%" items in the bar. A click on
-- any of them opens a popup (like the pomodoro's) with a line graph
-- per metric (one sample per tick, 0..1); the graphs record while the
-- popup is closed, so they open with history. GPU load is ioreg's
-- "Device Utilization %" of the Apple GPU: no sudo, ~20 ms a read.
local popup_anchor = "cpu"

local function load_color(used)
	return (used > 80 and COLORS.red) or (used > 60 and COLORS.orange) or nil
end

local metrics = {}

local function add_metric(name, icon, update_freq, command, parse)
	local compact = SBAR.add("item", name, {
		position = "left",
		icon = { string = icon, padding_right = DEFAULT_ITEM.icon.padding_right * 0.5 },
		label = { string = "0%", padding_right = 0 },
	})
	local graph = SBAR.add("graph", name .. ".graph", graph_width, {
		position = "popup." .. popup_anchor,
		graph = {
			color = COLORS.accent_color,
			-- Faint wash under the line: its bottom edge marks 0%.
			fill_color = LOOK.with_alpha(COLORS.accent_color, 0x26),
			line_width = 1.5,
		},
		-- The graph spans the icon's own band, centred on its line, so
		-- 0% sits level with the icon's bottom and 100% with its top.
		background = {
			height = 16,
			y_offset = DEFAULT_ITEM.icon.y_offset,
			drawing = true,
			color = 0x00000000,
			border_width = 0,
		},
		icon = { string = icon, padding_left = 10, padding_right = 6 },
		label = {
			string = "0%",
			padding_left = 6,
			padding_right = 10,
			width = 44,
			align = "right",
		},
	})

	-- Sketchybar's graph_draw starts its path at the oldest sample
	-- (y[cursor]) at the left edge, then jumps to the newest there: a
	-- vertical stroke down to whatever is oldest, 0 after a reload. So
	-- keep the window here and re-push it whole each tick. A pushed
	-- table reads left to right (oldest to newest, so "now" sits beside
	-- the label), and its last entry fills that start slot: the leftmost
	-- sample again, so the stroke vanishes.
	local history = {}
	for i = 1, graph_width - 1 do
		history[i] = 0
	end

	local function update()
		SBAR.exec(command, function(result)
			local used = math.max(0, math.min(parse(result), 100))
			local color = load_color(used)
			local icon_color = color or DEFAULT_ITEM.icon.color
			local label = { string = math.floor(used) .. "%", color = color or DEFAULT_ITEM.label.color }
			table.remove(history, 1)
			table.insert(history, used / 100)
			local window = { table.unpack(history) }
			window[#window + 1] = history[1]
			graph:push(window)
			compact:set({ icon = { color = icon_color }, label = label })
			graph:set({ icon = { color = icon_color }, label = label })
		end)
	end

	-- One clock per metric, on the compact item: it ticks whether or
	-- not the graph is drawn.
	compact:set({ update_freq = update_freq })
	compact:subscribe("routine", update)
	table.insert(metrics, { compact = compact, graph = graph, update = update })
	return compact, graph
end

local function toggle_popup()
	local anchor = metrics[1].compact
	local open = anchor:query().popup.drawing == "on"
	anchor:set({ popup = { drawing = not open } })
end

add_metric("cpu", "􀧓", 2, "ps -A -o %cpu | awk '{s+=$1} END {print s}'", function(r)
	return (tonumber(r) or 0) / core_count
end)
add_metric(
	"gpu",
	"󰢮",
	2,
	[[ioreg -r -d 1 -c IOAccelerator | grep -o '"Device Utilization %"=[0-9]*' | head -1 | cut -d= -f2]],
	function(r)
		return tonumber(r) or 0
	end
)
add_metric(
	"memory",
	"􀫦",
	5,
	"memory_pressure | grep 'System-wide memory free percentage:' | awk '{print 100-$5}'",
	function(r)
		return tonumber(r) or 0
	end
)

metrics[1].compact:set({ popup = { align = "left" } })
-- Click, not hover: sketchybar reports leaving the bar but not
-- leaving a popup, so a hover-opened popup left downward stays open.
for _, m in ipairs(metrics) do
	m.compact:subscribe("mouse.clicked", toggle_popup)
	m.graph:subscribe("mouse.clicked", toggle_popup)
end
metrics[1].compact:subscribe("mouse.exited.global", function()
	metrics[1].compact:set({ popup = { drawing = false } })
end)

-- Hard-coded: on Ethernet or any other interface the readout stays 0.
local interface = "en0"
local popup_width = 50 -- fixed, so the readout does not jitter
local position = "left"

local function format_speed(speed_val)
	local speed = tonumber(speed_val) or 0
	if speed > 999 then
		return string.format("%4.0f Mbps", speed / 1000)
	else
		return string.format("%4.0f kbps", speed)
	end
end

local pad_r = 4
local arrow_shift = pad_r * 0.75
local network_up = SBAR.add("item", "network_up", {
	position = position,
	width = 0, -- zero width stacks upload over download
	update_freq = 2,
	y_offset = 5,
	label = {
		font = { size = DEFAULT_ITEM.label.font.size * 0.75 },
		string = "0 kbps",
		width = popup_width,
	},
	icon = {
		font = { size = DEFAULT_ITEM.icon.font.size * 0.75 },
		string = "",
		color = COLORS.disabled_color,
		highlight_color = COLORS.accent_color,
		padding_right = pad_r,
	},
})

local network_down = SBAR.add("item", "network_down", {
	position = position,
	y_offset = -5,
	label = {
		font = { size = DEFAULT_ITEM.label.font.size * 0.75 },
		string = "   0 kbps",
		width = popup_width,
	},
	icon = {
		font = { size = DEFAULT_ITEM.icon.font.size * 0.75 },
		string = "",
		color = COLORS.disabled_color,
		highlight_color = COLORS.accent_color,
		padding_left = DEFAULT_ITEM.icon.padding_left + arrow_shift,
		padding_right = pad_r - arrow_shift,
	},
})

local function network_update()
	SBAR.exec("ifstat -i " .. interface .. " -b 0.1 1 | tail -n1", function(result)
		local down, up = result:match("(%d+%.?%d*)%s+(%d+%.?%d*)")
		down = tonumber(down) or 0
		up = tonumber(up) or 0

		network_down:set({
			label = { string = format_speed(down) },
			icon = { highlight = (down > 0) },
		})

		network_up:set({
			label = { string = format_speed(up) },
			icon = { highlight = (up > 0) },
		})
	end)
end

network_up:subscribe("routine", network_update)

SBAR.add("bracket", "resources.bracket", {
	"cpu",
	"gpu",
	"memory",
	"network_up",
	"network_down", -- the stack's width comes from this one
}, {
	background = { drawing = true },
})

for _, m in ipairs(metrics) do
	m.update()
end
network_update()

THEME.on_change(function()
	for _, m in ipairs(metrics) do
		m.graph:set({
			graph = {
				color = COLORS.accent_color,
				fill_color = LOOK.with_alpha(COLORS.accent_color, 0x26),
			},
		})
		m.update()
	end
	for _, item in ipairs({ network_up, network_down }) do
		item:set({ icon = { color = COLORS.disabled_color, highlight_color = COLORS.accent_color } })
	end
end)
