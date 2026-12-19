local max_items = 15
local animation_seconds = (APPLICATION_MENU_TRANSITION_FRAMES / 60)

local config_dir = os.getenv("CONFIG_DIR")
local menu_bin = config_dir .. "/helpers/menus/bin/menus"

local mouse_on_menu = false

local menu_items_list = {}

local menu_item = SBAR.add("item", "menu_trigger", {
	position = "left",
	icon = { font = { size = 20.0 }, string = "" },
	label = { drawing = false },
})

table.insert(menu_items_list, menu_item.name)

local menu_items = {}
for i = 1, max_items do
	local item = SBAR.add("item", "menu." .. i, {
		position = "left",
		drawing = false,
		width = 0,
		icon = { drawing = false },
		label = {
			font = LOOK.word_font(),
			padding_left = DEFAULT_ITEM.icon.padding_left,
			y_offset = 0,
		},
		click_script = menu_bin .. " -s " .. i,
	})

	menu_items[i] = THEME.track_word(item)
	table.insert(menu_items_list, item.name)
end

SBAR.add("bracket", "menus.bracket", menu_items_list, {
	background = {
		drawing = true,
	},
})

local function update_menus_visuals(menus_string)
	local idx = 1
	for menu_text in string.gmatch(menus_string, "[^\r\n]+") do
		if idx <= max_items then
			menu_items[idx]:set({
				label = { string = menu_text, drawing = true },
				drawing = not APPLICATION_MENU_COLLAPSED,
			})
			idx = idx + 1
		end
	end

	for i = idx, max_items do
		menu_items[i]:set({ drawing = false, width = 0 })
	end
end

local function open_menu()
	if APPLICATION_MENU_COLLAPSED == false then
		return
	end
	APPLICATION_MENU_COLLAPSED = false

	SBAR.exec(menu_bin .. " -l", function(result)
		if APPLICATION_MENU_COLLAPSED then
			return
		end
		update_menus_visuals(result)
		SBAR.animate("tanh", APPLICATION_MENU_TRANSITION_FRAMES, function()
			SBAR.set("/menu\\..*/", {
				width = "dynamic",
				label = { drawing = true, color = COLORS.disabled_color },
			})
		end)
	end)
end

local function close_menu()
	if APPLICATION_MENU_COLLAPSED then
		return
	end
	APPLICATION_MENU_COLLAPSED = true

	SBAR.animate("tanh", APPLICATION_MENU_TRANSITION_FRAMES, function()
		SBAR.set("/menu\\..*/", {
			width = 0,
			label = { color = 0x00000000 },
		})
	end)

	SBAR.delay(animation_seconds, function()
		if APPLICATION_MENU_COLLAPSED then
			SBAR.set("/menu\\..*/", { drawing = false })
		end
	end)
end

local function update_state()
	if mouse_on_menu then
		open_menu()
	else
		-- A short delay: moving between items exits one before entering the next.
		SBAR.delay(0.01, function()
			if not mouse_on_menu then
				close_menu()
			end
		end)
	end
end

local function toggle_menu()
	if APPLICATION_MENU_COLLAPSED then
		open_menu()
	else
		close_menu()
	end
end

menu_item:subscribe("mouse.clicked", function(env)
	if env.BUTTON == "right" then
		toggle_menu()
		return
	elseif env.BUTTON == "left" then
		SBAR.exec(menu_bin .. " -s 0")
	end
end)

menu_item:subscribe("mouse.exited", function()
	mouse_on_menu = false
	update_state()
end)

menu_item:subscribe("mouse.entered", function()
	mouse_on_menu = true
end)

for i = 1, max_items do
	menu_items[i]:subscribe("mouse.entered", function()
		mouse_on_menu = true
		menu_items[i]:set({
			label = { font = LOOK.word_font(), color = COLORS.accent_color },
		})
		update_state()
	end)

	menu_items[i]:subscribe("mouse.exited", function()
		mouse_on_menu = false
		menu_items[i]:set({
			label = { font = LOOK.word_font(), color = COLORS.disabled_color },
		})
		update_state()
	end)

	menu_items[i]:subscribe("mouse.clicked", function()
		update_state()
	end)
end
