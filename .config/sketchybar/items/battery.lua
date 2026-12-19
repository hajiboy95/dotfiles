local battery = SBAR.add("item", "battery", {
	position = "right",
	update_freq = 120,
	icon = {
		font = {
			family = "Hack Nerd Font",
			style = "Regular",
		},
	},
	label = { drawing = false },
})

local function battery_update()
	SBAR.exec("pmset -g batt", function(batt_info)
		local found, _, charge = batt_info:find("(%d+)%%")

		if found then
			local charge_num = tonumber(charge)
			local is_charging = batt_info:find("AC Power")

			local color = COLORS.text_color
			local should_draw_label = false

			if charge_num < 10 then
				color = COLORS.red
				should_draw_label = true
			elseif charge_num < 30 then
				color = COLORS.orange
				should_draw_label = true
			end

			local icon
			if is_charging then
				icon = ""
				-- Charging is in progress: the active colour. Low is no
				-- longer urgent while plugged in.
				color = COLORS.accent_color
				should_draw_label = false
			else
				if charge_num > 90 then
					icon = "󰁹"
				elseif charge_num > 60 then
					icon = "󰂀"
				elseif charge_num > 40 then
					icon = "󰁾"
				elseif charge_num > 10 then
					icon = "󰁼"
				else
					icon = "󰂎"
				end
			end

			local icon_padding = DEFAULT_ITEM.icon.padding_right * (should_draw_label and 0.5 or 1.0)

			battery:set({
				icon = {
					string = icon,
					color = color,
					padding_right = icon_padding,
				},
				label = { string = charge .. "%", color = color, drawing = should_draw_label },
			})
		end
	end)
end

battery:subscribe("mouse.entered", function()
	battery:set({
		icon = { padding_right = DEFAULT_ITEM.icon.padding_right * 0.5 },
		label = { drawing = true },
	})
end)

battery:subscribe("mouse.exited", function()
	battery_update()
end)

battery:subscribe({ "routine", "power_source_change", "system_woke" }, battery_update)

THEME.on_change(battery_update)
