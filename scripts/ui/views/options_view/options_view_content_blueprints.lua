-- chunkname: @scripts/ui/views/options_view/options_view_content_blueprints.lua

local ButtonPassTemplates = require("scripts/ui/pass_templates/button_pass_templates")
local CheckboxPassTemplates = require("scripts/ui/pass_templates/checkbox_pass_templates")
local DropdownPassTemplates = require("scripts/ui/pass_templates/dropdown_pass_templates")
local InputUtils = require("scripts/managers/input/input_utils")
local CustomControllerLayout = require("scripts/settings/input/custom_controller_layout")
local KeybindPassTemplates = require("scripts/ui/pass_templates/keybind_pass_templates")
local OptionsViewSettings = require("scripts/ui/views/options_view/options_view_settings")
local SliderPassTemplates = require("scripts/ui/pass_templates/slider_pass_templates")
local UIFontSettings = require("scripts/managers/ui/ui_font_settings")
local Text = require("scripts/utilities/ui/text")
local grid_size = OptionsViewSettings.grid_size
local grid_width = grid_size[1]
local settings_grid_width = 1000
local settings_value_width = 500
local settings_value_height = 64
local group_header_height = 80
local group_sub_header_height = 30
local DEFAULT_NUM_DECIMALS = 0
local value_font_style = table.clone(UIFontSettings.list_button)

value_font_style.offset = {
	settings_grid_width - settings_value_width + 25,
	0,
	8,
}

local header_font_style = table.clone(UIFontSettings.header_2)

header_font_style.text_vertical_alignment = "bottom"
header_font_style.font_size = 28
header_font_style.offset = {
	30,
	0,
	0,
}

local sub_header_font_style = table.clone(UIFontSettings.header_4)

sub_header_font_style.text_vertical_alignment = "bottom"
sub_header_font_style.font_size = 26
sub_header_font_style.offset = {
	30,
	0,
	0,
}
sub_header_font_style.drop_shadow = false

local blueprints = {}

blueprints.spacing_vertical = {
	size_function = function (parent, entry)
		return {
			entry.size and entry.size[1] or grid_width,
			entry.size and entry.size[2] or 20,
		}
	end,
}
blueprints.settings_button = {
	size_function = function (parent, entry)
		return {
			entry.size and entry.size[1] or grid_width,
			entry.size and entry.size[2] or settings_value_height,
		}
	end,
	pass_template = ButtonPassTemplates.list_button_with_icon,
	init = function (parent, widget, entry, callback_name, changed_callback_name)
		local content = widget.content
		local hotspot = content.hotspot

		hotspot.pressed_callback = function ()
			local is_disabled = entry.disabled or false

			if is_disabled then
				return
			end

			callback(parent, callback_name, widget, entry)()
		end

		local display_name = entry.display_name

		content.text = Managers.localization:localize(display_name)
		content.icon = entry.icon
		content.entry = entry
	end,
}
blueprints.button = {
	size_function = function (parent, entry)
		return {
			entry.size and entry.size[1] or settings_grid_width,
			entry.size and entry.size[2] or settings_value_height,
		}
	end,
	pass_template_function = function (parent, entry, size)
		return ButtonPassTemplates.settings_button(size[1], size[2], entry.value_width or settings_value_width, true)
	end,
	init = function (parent, widget, entry, callback_name, changed_callback_name)
		local content = widget.content

		content.hotspot.pressed_callback = function ()
			local is_disabled = entry.disabled or false

			if is_disabled then
				return
			end

			callback(parent, callback_name, widget, entry)()
		end

		local display_name = entry.display_name

		content.text = Managers.localization:localize(display_name)
		content.button_text = Localize("loc_settings_change")
		content.entry = entry
		content.entry.value_width = entry.value_width or settings_value_width

		entry.changed_callback = function (changed_value)
			callback(parent, changed_callback_name, widget, entry)()
		end
	end,
}
blueprints.group_header = {
	size_function = function (parent, entry)
		return {
			entry.size and entry.size[1] or settings_grid_width,
			entry.size and entry.size[2] or group_header_height,
		}
	end,
	pass_template = {
		{
			pass_type = "text",
			value_id = "text",
			style = header_font_style,
			value = Localize("loc_settings_option_unavailable"),
		},
	},
	init = function (parent, widget, entry, callback_name, changed_callback_name)
		local content = widget.content
		local display_name = entry.display_name

		content.text = Managers.localization:localize(display_name)
	end,
}
blueprints.group_sub_header = {
	size_function = function (parent, entry)
		return {
			entry.size and entry.size[1] or settings_grid_width,
			entry.size and entry.size[2] or group_sub_header_height,
		}
	end,
	pass_template = {
		{
			pass_type = "text",
			value_id = "text",
			style = sub_header_font_style,
			value = Localize("loc_settings_option_unavailable"),
		},
	},
	init = function (parent, widget, entry, callback_name, changed_callback_name)
		local content = widget.content
		local display_name = entry.display_name

		content.text = Managers.localization:localize(display_name)
	end,
}
blueprints.checkbox = {
	size_function = function (parent, entry)
		return {
			entry.size and entry.size[1] or settings_grid_width,
			entry.size and entry.size[2] or settings_value_height,
		}
	end,
	pass_template_function = function (parent, entry, size)
		return CheckboxPassTemplates.settings_checkbox(size[1], size[2], entry.value_width or settings_value_width, 2, true, entry.is_sub_setting)
	end,
	init = function (parent, widget, entry, callback_name, changed_callback_name)
		local content = widget.content
		local display_name = entry.display_name or "loc_settings_option_unavailable"

		content.text = Managers.localization:localize(display_name)
		content.entry = entry
		content.entry.value_width = entry.value_width or settings_value_width

		for i = 1, 2 do
			local widget_option_id = "option_" .. i

			content[widget_option_id] = i == 1 and Managers.localization:localize("loc_setting_checkbox_on") or Managers.localization:localize("loc_setting_checkbox_off")
		end

		entry.changed_callback = function (changed_value)
			callback(parent, callback_name, widget, entry)()
			callback(parent, changed_callback_name, widget, entry)()
		end
	end,
	update = function (parent, widget, input_service, dt, t)
		local content = widget.content
		local entry = content.entry

		if entry.update then
			entry.update(entry)
		end

		local value = entry.get_function(entry)
		local on_activated = entry.on_activated
		local pass_input = true
		local hotspot = content.hotspot
		local is_disabled = entry.disabled or false

		content.disabled = is_disabled

		local new_value

		if hotspot.on_pressed and not parent._navigation_column_changed_this_frame and not is_disabled then
			new_value = not value
		end

		for i = 1, 2 do
			local widget_option_id = "option_hotspot_" .. i
			local option_hotspot = content[widget_option_id]
			local is_selected = value and i == 1 or not value and i == 2

			option_hotspot.is_selected = is_selected
		end

		if new_value ~= nil and new_value ~= value then
			on_activated(new_value, entry)
		end
	end,
}

local function slider_init_function(parent, widget, entry, callback_name, changed_callback_name)
	local content = widget.content
	local display_name = entry.display_name or "loc_settings_option_unavailable"

	content.text = Managers.localization:localize(display_name)
	content.entry = entry
	content.entry.value_width = entry.value_width
	content.area_length = content.entry.value_width
	content.step_size = entry.normalized_step_size

	if not entry.normalized_step_size and entry.step_size_value then
		local value_range = entry.max_value - entry.min_value

		content.step_size = entry.step_size_value / value_range
	end

	content.apply_on_drag = entry.apply_on_drag and true

	local get_function = entry.get_function
	local value = get_function(entry)

	content.previous_slider_value = value
	content.slider_value = value

	entry.pressed_callback = function ()
		local is_disabled = entry.is_disabled

		if is_disabled then
			return
		end

		callback(parent, callback_name, widget, entry)()
	end

	entry.changed_callback = function (changed_value)
		callback(parent, changed_callback_name, widget, entry)()
	end
end

blueprints.percent_slider = {
	size_function = function (parent, entry)
		return {
			entry.size and entry.size[1] or settings_grid_width,
			entry.size and entry.size[2] or settings_value_height,
		}
	end,
	pass_template_function = function (parent, entry, size)
		return SliderPassTemplates.settings_percent_slider(size[1], size[2], entry.value_width or settings_value_width, true, entry.is_sub_setting)
	end,
	init = function (parent, widget, entry, callback_name, changed_callback_name)
		slider_init_function(parent, widget, entry, callback_name, changed_callback_name)
	end,
	update = function (parent, widget, input_service, dt, t)
		local content = widget.content
		local entry = content.entry

		if entry.update then
			entry.update(entry)
		end

		local pass_input = true
		local is_disabled = entry.disabled or false

		content.disabled = is_disabled

		local using_gamepad = not parent:using_cursor_navigation()
		local get_function = entry.get_function
		local value = get_function(entry) / 100
		local on_activated = entry.on_activated
		local format_value_function = entry.format_value_function
		local drag_value, new_value
		local apply_on_drag = content.apply_on_drag and not is_disabled
		local drag_active = content.drag_active and not is_disabled
		local focused = using_gamepad and content.exclusive_focus and not is_disabled

		if drag_active or focused then
			if not parent._selected_settings_widget then
				parent:set_exclusive_focus_on_grid_widget(widget.name)
			end

			local slider_value = content.slider_value

			drag_value = slider_value or get_function(entry) / 100
		elseif not focused then
			local previous_slider_value = content.previous_slider_value
			local slider_value = content.slider_value

			if content.drag_previously_active then
				parent:set_exclusive_focus_on_grid_widget(nil)

				if previous_slider_value ~= slider_value then
					new_value = slider_value
					drag_value = new_value or get_function(entry) / 100
				end
			elseif value ~= slider_value then
				content.slider_value = value
				content.previous_slider_value = value
				content.scroll_add = nil
			end

			content.previous_slider_value = slider_value
		end

		content.drag_previously_active = drag_active

		local display_value = format_value_function((drag_value or value) * 100)

		if display_value then
			content.value_text = display_value
		end

		local hotspot = content.hotspot

		if hotspot.on_pressed and not is_disabled then
			if focused then
				new_value = content.slider_value
			elseif using_gamepad and entry.pressed_callback then
				entry.pressed_callback()
			end
		end

		if focused and parent:can_exit() then
			parent:set_can_exit(false)
		end

		if apply_on_drag and drag_value and not new_value and content.slider_value ~= content.previous_slider_value then
			new_value = content.slider_value
		end

		if new_value then
			on_activated(new_value * 100, entry)

			content.slider_value = new_value
			content.previous_slider_value = new_value
			content.scroll_add = nil
		end

		return pass_input
	end,
}
blueprints.value_slider = {
	size_function = function (parent, entry)
		return {
			entry.size and entry.size[1] or settings_grid_width,
			entry.size and entry.size[2] or settings_value_height,
		}
	end,
	pass_template_function = function (parent, entry, size)
		return SliderPassTemplates.settings_value_slider(size[1], size[2], entry.value_width or settings_value_width, true, entry.is_sub_setting)
	end,
	init = function (parent, widget, entry, callback_name, changed_callback_name)
		slider_init_function(parent, widget, entry, callback_name, changed_callback_name)
	end,
	update = function (parent, widget, input_service, dt, t)
		local content = widget.content
		local entry = content.entry

		if entry.update then
			entry.update(entry)
		end

		local pass_input = true
		local is_disabled = entry.disabled or false

		content.disabled = is_disabled

		local using_gamepad = not parent:using_cursor_navigation()
		local min_value = entry.min_value
		local max_value = entry.max_value
		local get_function = entry.get_function
		local explode_function = entry.explode_function
		local value = get_function(entry)
		local normalized_value = math.normalize_01(value, min_value, max_value)
		local on_activated = entry.on_activated
		local format_value_function = entry.format_value_function
		local drag_value, new_normalized_value
		local apply_on_drag = content.apply_on_drag and not is_disabled
		local drag_active = content.drag_active and not is_disabled
		local drag_previously_active = content.drag_previously_active
		local focused = content.exclusive_focus and using_gamepad and not is_disabled

		if drag_active or focused then
			if not parent._selected_settings_widget then
				parent:set_exclusive_focus_on_grid_widget(widget.name)
			end

			local slider_value = content.slider_value

			drag_value = slider_value and explode_function(slider_value, entry) or get_function(entry)
		elseif not focused or drag_previously_active then
			local previous_slider_value = content.previous_slider_value
			local slider_value = content.slider_value

			if drag_previously_active then
				parent:set_exclusive_focus_on_grid_widget(nil)

				if previous_slider_value ~= slider_value then
					new_normalized_value = slider_value
					drag_value = slider_value and explode_function(slider_value, entry) or get_function(entry)
				end
			elseif normalized_value ~= slider_value then
				content.slider_value = normalized_value
				content.previous_slider_value = normalized_value
				content.scroll_add = nil
			end

			content.previous_slider_value = slider_value
		end

		content.drag_previously_active = drag_active

		local display_value = format_value_function(drag_value or value)

		if display_value then
			content.value_text = display_value
		end

		local hotspot = content.hotspot

		if hotspot.on_pressed then
			if focused then
				new_normalized_value = content.slider_value
			elseif using_gamepad and entry.pressed_callback then
				entry.pressed_callback()
			end
		end

		if focused and parent:can_exit() then
			parent:set_can_exit(false)
		end

		if apply_on_drag and drag_value and not new_normalized_value and content.slider_value ~= content.previous_slider_value then
			new_normalized_value = content.slider_value
		end

		if new_normalized_value then
			local new_value = explode_function(new_normalized_value, entry)

			on_activated(new_value, entry)

			content.slider_value = new_normalized_value
			content.previous_slider_value = new_normalized_value
			content.scroll_add = nil
		end

		return pass_input
	end,
}
blueprints.slider = {
	size_function = function (parent, entry)
		return {
			entry.size and entry.size[1] or settings_grid_width,
			entry.size and entry.size[2] or settings_value_height,
		}
	end,
	pass_template_function = function (parent, entry, size)
		return SliderPassTemplates.settings_value_slider(size[1], size[2], entry.value_width or settings_value_width, true, entry.is_sub_setting)
	end,
	init = function (parent, widget, entry, callback_name, changed_callback_name)
		local content = widget.content
		local display_name = entry.display_name or "loc_settings_option_unavailable"

		content.text = Managers.localization:localize(display_name)
		content.entry = entry
		content.entry.value_width = entry.value_width or settings_value_width
		content.area_length = content.entry.value_width
		content.step_size = entry.step_size_fraction
		content.apply_on_drag = entry.apply_on_drag and true

		local get_function = entry.get_function
		local value, value_fraction = get_function(entry)

		content.previous_slider_value = value_fraction
		content.slider_value = value_fraction
		entry.pressed_callback = callback(parent, callback_name, widget, entry)

		entry.changed_callback = function (changed_value)
			callback(parent, changed_callback_name, widget, entry)()
		end
	end,
	update = function (parent, widget, input_service, dt, t)
		local content = widget.content
		local entry = content.entry

		if entry.update then
			entry.update(entry)
		end

		local pass_input = true
		local is_disabled = entry.disabled or false

		content.disabled = is_disabled

		local using_gamepad = not parent:using_cursor_navigation()
		local get_function = entry.get_function
		local value, value_fraction = get_function(entry)
		local on_activated = entry.on_activated
		local format_value_function = entry.format_value_function
		local num_decimals = entry.num_decimals
		local drag_value, new_value_fraction
		local apply_on_drag = entry.apply_on_drag and not is_disabled
		local drag_active = content.drag_active and not is_disabled
		local drag_previously_active = content.drag_previously_active
		local focused = content.exclusive_focus and using_gamepad and not is_disabled

		if drag_active or focused then
			drag_value = math.lerp(entry.min_value, entry.max_value, content.slider_value)
		elseif not focused or drag_previously_active then
			local previous_slider_value = content.previous_slider_value
			local slider_value = content.slider_value

			if drag_previously_active then
				if previous_slider_value ~= slider_value then
					new_value_fraction = slider_value
					drag_value = math.lerp(entry.min_value, entry.max_value, new_value_fraction)
				end
			elseif value_fraction ~= slider_value then
				content.slider_value = value_fraction
				content.previous_slider_value = value_fraction
				content.scroll_add = nil
			end

			content.previous_slider_value = slider_value
		end

		content.drag_previously_active = drag_active

		local display_value

		if format_value_function then
			display_value = format_value_function(entry, drag_value or value)
		else
			local number_format = string.format("%%.%sf", num_decimals or DEFAULT_NUM_DECIMALS)

			display_value = string.format(number_format, drag_value or value)
		end

		if display_value then
			content.value_text = display_value
		end

		local hotspot = content.hotspot

		if hotspot.on_pressed and not is_disabled then
			if focused then
				new_value_fraction = content.slider_value
			elseif not hotspot.is_hover then
				entry.pressed_callback()
			end
		end

		if focused and parent:can_exit() then
			parent:set_can_exit(false)
		end

		if apply_on_drag and drag_value and not new_value_fraction and content.slider_value ~= content.previous_slider_value then
			new_value_fraction = content.slider_value
		end

		if new_value_fraction then
			local new_value = math.lerp(entry.min_value, entry.max_value, new_value_fraction)

			on_activated(new_value, entry)

			content.slider_value = new_value_fraction
			content.previous_slider_value = new_value_fraction
			content.scroll_add = nil
		end

		return pass_input
	end,
}

local max_visible_options = OptionsViewSettings.max_visible_dropdown_options or 5

local function refresh_dropdown_options(content, style, row_height)
	local options = content.options
	local options_by_id = content.options_by_id

	table.clear(options_by_id)

	for i = 1, #options do
		local option = options[i]

		options_by_id[option.id] = option
	end

	local num_options = #options
	local num_visible_options = math.min(num_options, max_visible_options)

	content.num_visible_options = num_visible_options

	local visible_height = row_height * num_visible_options

	content.area_length = visible_height

	local scroll_length = math.max(row_height * num_options - visible_height, 0)

	content.scroll_length = scroll_length
	content.scroll_amount = scroll_length > 0 and row_height / scroll_length or 0
	content.thumb_disabled = scroll_length <= 0
	style.dropdown_background.size[2] = visible_height
	style.scrollbar_track.size[2] = visible_height

	return num_options, num_visible_options
end

blueprints.dropdown = {
	size_function = function (parent, entry)
		return {
			entry.size and entry.size[1] or settings_grid_width,
			entry.size and entry.size[2] or settings_value_height,
		}
	end,
	pass_template_function = function (parent, entry, size)
		local has_options_function = entry.options_function ~= nil
		local has_dynamic_contents = entry.has_dynamic_contents
		local display_name = entry.display_name or "loc_settings_option_unavailable"

		return DropdownPassTemplates.settings_dropdown(size[1], size[2], entry.value_width or settings_value_width, max_visible_options, true, entry.is_sub_setting)
	end,
	init = function (parent, widget, entry, callback_name, changed_callback_name)
		local content = widget.content
		local display_name = entry.display_name or "loc_settings_option_unavailable"

		content.text = Managers.localization:localize(display_name)
		content.entry = entry
		content.entry.value_width = entry.value_width or settings_value_width

		local has_options_function = entry.options_function ~= nil
		local has_dynamic_contents = entry.has_dynamic_contents
		local options = entry.options or entry.options_function and entry.options_function()
		local optional_num_decimals = entry.optional_num_decimals
		local number_format = string.format("%%.%sf", optional_num_decimals or DEFAULT_NUM_DECIMALS)

		content.number_format = number_format
		content.options_by_id = {}
		content.options = options

		content.hotspot.pressed_callback = function ()
			local is_disabled = entry.disabled or false

			if is_disabled then
				return
			end

			callback(parent, callback_name, widget, entry)()
		end

		local size = entry.size

		refresh_dropdown_options(content, widget.style, size[2])

		entry.changed_callback = function (changed_value)
			callback(parent, changed_callback_name, widget, entry, changed_value)()
		end
	end,
	update = function (parent, widget, input_service, dt, t)
		local content = widget.content
		local entry = content.entry

		if entry.update then
			entry.update(entry)
		end

		local pass_input = true
		local is_disabled = entry.disabled or false

		content.disabled = is_disabled

		local using_gamepad = not parent:using_cursor_navigation()
		local offset = widget.offset
		local style = widget.style
		local options = content.options
		local options_by_id = content.options_by_id
		local size = entry.size
		local num_options, num_visible_options = refresh_dropdown_options(content, style, size[2])

		if content.selected_index and (num_options == 0 or num_options < content.selected_index) then
			content.selected_index = num_options > 0 and num_options or nil
		end

		local focused = content.exclusive_focus and not is_disabled

		if focused and parent:can_exit() then
			content.selected_index = nil

			parent:set_can_exit(false)
		end

		local new_selection_index
		local selected_index = content.selected_index
		local value, new_value
		local hotspot = content.hotspot
		local hotspot_style = style.hotspot

		if selected_index and focused then
			if using_gamepad and hotspot.on_pressed then
				new_value = options[selected_index].id
			end

			hotspot_style.on_pressed_sound = hotspot_style.on_pressed_fold_in_sound
		else
			hotspot_style.on_pressed_sound = hotspot_style.on_pressed_fold_out_sound
		end

		if entry.get_function then
			value = entry.get_function(entry)
		else
			value = content.internal_value or "<not selected>"
		end

		local localization_manager = Managers.localization
		local preview_option = options_by_id[value]
		local preview_option_id = preview_option and preview_option.id
		local preview_value = preview_option and preview_option.display_name or "loc_settings_option_unavailable"
		local ignore_localization = preview_option and preview_option.ignore_localization
		local preview_icon = preview_option and preview_option.icon
		local has_preview_icon = not not preview_icon

		content.value_text = ignore_localization and preview_value or localization_manager:localize(preview_value)
		content.value_icon = preview_icon
		style.text.offset = has_preview_icon and style.text.icon_offset or style.text.default_offset
		style.icon.visible = has_preview_icon

		local scroll_amount = parent:settings_scroll_amount()
		local scroll_area_height = parent:settings_grid_length()
		local dropdown_length = size[2] * (num_visible_options + 1)
		local grow_downwards = true
		local always_keep_order = true

		if scroll_area_height <= offset[2] - scroll_amount + dropdown_length then
			grow_downwards = false
		end

		content.grow_downwards = grow_downwards

		local highlighted_option_id = content.highlighted_option_id
		local highlighted_option_missing = false

		if focused and selected_index and highlighted_option_id then
			local current_option = options[selected_index]

			if not current_option or current_option.id ~= highlighted_option_id then
				selected_index = nil

				for i = 1, #options do
					if options[i].id == highlighted_option_id then
						selected_index = i

						break
					end
				end

				highlighted_option_missing = selected_index == nil
			end
		end

		if not selected_index or not focused or highlighted_option_missing then
			for i = 1, #options do
				local option = options[i]

				if option.id == preview_option_id then
					selected_index = i

					break
				end
			end

			selected_index = selected_index or 1
		end

		local is_selected_option_disabled = false
		local first_option_index_available

		for i = 1, #options do
			local option = options[i]

			if option.validation_function and not option.validation_function() then
				option.is_disabled = true

				if content.selected_index == i then
					is_selected_option_disabled = true
				end
			else
				option.is_disabled = false
				first_option_index_available = first_option_index_available or i
			end
		end

		if is_selected_option_disabled then
			if first_option_index_available then
				new_selection_index = first_option_index_available
				new_value = first_option_index_available
			else
				content.selected_index = nil
				new_value = nil
			end
		end

		local prev_option_index, next_option_index

		if selected_index then
			for i = selected_index - 1, 1, -1 do
				local option = options[i]

				if not option.is_disabled then
					prev_option_index = i

					break
				end
			end

			for i = selected_index + 1, #options do
				local option = options[i]

				if not option.is_disabled then
					next_option_index = i

					break
				end
			end
		end

		if selected_index and focused then
			if input_service:get("navigate_up_continuous") then
				if grow_downwards or not grow_downwards and always_keep_order then
					new_selection_index = prev_option_index
				else
					new_selection_index = next_option_index
				end
			elseif input_service:get("navigate_down_continuous") then
				if grow_downwards or not grow_downwards and always_keep_order then
					new_selection_index = next_option_index
				else
					new_selection_index = prev_option_index
				end
			end
		end

		local selection_changed = selected_index ~= content.selected_index

		if new_selection_index or not content.selected_index or selection_changed then
			if new_selection_index then
				selected_index = new_selection_index
			end

			if num_visible_options < num_options then
				local step_size = 1 / num_options
				local new_scroll_percentage = math.min(selected_index - 1, num_options) * step_size

				content.scroll_percentage = new_scroll_percentage
				content.scroll_add = nil
			end

			content.selected_index = selected_index
		end

		local scroll_percentage = content.scroll_percentage

		if scroll_percentage and num_visible_options < num_options then
			local step_size = 1 / (num_options - (num_visible_options - 1))

			content.start_index = math.max(1, math.ceil(scroll_percentage / step_size))
		elseif num_options <= num_visible_options then
			content.start_index = 1
		end

		local max_start_index = math.max(1, num_options - num_visible_options + 1)

		if content.start_index and max_start_index < content.start_index then
			content.start_index = max_start_index
		end

		local option_hovered = false
		local option_index = 1
		local start_index = content.start_index or 1
		local end_index = math.min(start_index + num_visible_options - 1, num_options)
		local using_scrollbar = num_visible_options < num_options

		for i = start_index, end_index do
			local actual_i = i

			if not grow_downwards and always_keep_order then
				actual_i = end_index - i + start_index
			end

			local option_text_id = "option_text_" .. option_index
			local option_icon_id = "option_icon_" .. option_index
			local option_hotspot_id = "option_hotspot_" .. option_index
			local outline_style_id = "outline_" .. option_index
			local option_hotspot = content[option_hotspot_id]
			local option = options[actual_i]

			option_hotspot.is_disabled = option.is_disabled
			option_hovered = option_hovered or option_hotspot.is_hover and not option_hotspot.is_disabled
			option_hotspot.is_selected = actual_i == selected_index

			if not new_value and focused and not using_gamepad and option_hotspot.on_pressed and not option_hotspot.is_disabled then
				option_hotspot.on_pressed = nil
				new_value = option.id
				selected_index = actual_i
				content.selected_index = actual_i
			end

			local option_display_name = option.display_name
			local option_ignore_localization = option.ignore_localization
			local option_icon = option.icon
			local has_option_icon = not not option_icon

			content[option_icon_id] = option_icon
			content[option_text_id] = option_ignore_localization and option_display_name or localization_manager:localize(option_display_name)

			local options_y = size[2] * option_index

			style[option_hotspot_id].offset[2] = grow_downwards and options_y or -options_y
			style[option_text_id].offset[2] = grow_downwards and options_y or -options_y
			style[option_icon_id].offset[2] = grow_downwards and options_y or -options_y
			style[option_text_id].offset[1] = has_option_icon and style[option_text_id].icon_offset[1] or style[option_text_id].default_offset[1]
			style[option_icon_id].visible = has_option_icon

			local entry_length = using_scrollbar and content.entry.value_width - style.scrollbar_hotspot.size[1] or content.entry.value_width

			style[outline_style_id].size[1] = entry_length
			style[option_text_id].size[1] = content.entry.value_width
			option_index = option_index + 1
		end

		local value_changed = new_value ~= nil

		if value_changed and new_value ~= value then
			local on_activated = entry.on_activated

			on_activated(new_value, entry)
		end

		local highlighted_option = selected_index and options[selected_index]

		content.highlighted_option_id = highlighted_option and highlighted_option.id or nil

		local scrollbar_hotspot = content.scrollbar_hotspot
		local scrollbar_hovered = scrollbar_hotspot.is_hover

		pass_input = using_gamepad or value_changed or not option_hovered and not scrollbar_hovered

		return pass_input
	end,
}
blueprints.keybind = {
	size_function = function (parent, entry)
		return {
			entry.size and entry.size[1] or settings_grid_width,
			entry.size and entry.size[2] or settings_value_height,
		}
	end,
	pass_template_function = function (parent, entry, size)
		return KeybindPassTemplates.settings_keybind(size[1], size[2], entry.value_width or settings_value_width, entry.is_sub_setting)
	end,
	init = function (parent, widget, entry, callback_name, changed_callback_name)
		local content = widget.content
		local display_name = entry.display_name or "loc_settings_option_unavailable"

		content.text = entry.display_text or parent:_localize(display_name)
		content.entry = entry
		content.entry.value_width = content.entry.value_width or settings_value_width
		content.key_unassigned_string = Managers.localization:localize("loc_keybind_unassigned")
	end,
	update = function (parent, widget, input_service, dt, t)
		local content = widget.content
		local entry = content.entry
		local value = entry.get_function(entry)
		local preview_value = value and InputUtils.localized_string_from_key_info(value) or content.key_unassigned_string

		content.value_text = preview_value

		local hotspot = content.hotspot

		if hotspot.on_released then
			parent:show_keybind_popup(widget, entry)
		end
	end,
}

local description_font_style = table.clone(UIFontSettings.body_small)

description_font_style.offset = {
	25,
	0,
	3,
}
description_font_style.text_horizontal_alignment = "left"
description_font_style.text_vertical_alignment = "center"
description_font_style.hover_text_color = Color.ui_brown_super_light(255, true)
blueprints.description = {
	size_function = function (parent, entry)
		return {
			entry.size and entry.size[1] or settings_grid_width - 225,
			entry.size and entry.size[2] or settings_value_height,
		}
	end,
	pass_template = {
		{
			pass_type = "text",
			style_id = "text",
			value_id = "text",
			style = description_font_style,
			value = Localize("loc_settings_option_unavailable"),
		},
	},
	init = function (parent, widget, entry, callback_name)
		local content = widget.content
		local style = widget.style

		content.entry = entry

		if entry.update then
			entry.update(entry)
		end

		local text_style = style.text
		local display_name = entry.display_name
		local display_params = entry.display_params
		local localized_text = Managers.localization:localize(display_name, display_params ~= nil, display_params)
		local ui_renderer = parent._ui_renderer
		local size = content.size
		local height = Text.text_height(ui_renderer, localized_text, text_style, size)
		local override_style = entry.style

		if override_style then
			table.merge(text_style, override_style)
		end

		size[2] = math.ceil(height)
		content.text = localized_text
	end,
	update = function (parent, widget, input_service, dt, t)
		local content = widget.content
		local entry = content.entry

		if not entry or not entry.update then
			return
		end

		local changed = entry.update(entry)

		if changed then
			local display_params = entry.display_params
			local display_name = entry.display_name
			local localized_text = Managers.localization:localize(display_name, display_params ~= nil, display_params)
			local ui_renderer = parent._ui_renderer
			local size = content.size
			local style = widget.style
			local text_style = style.text
			local height = Text.text_height(ui_renderer, localized_text, text_style, size)

			size[2] = math.ceil(height)
			content.text = localized_text
		end
	end,
}

local controller_image_height = 594
local controller_image_input_services = {
	"Ingame",
}
local controller_image_input_devices = {
	InputUtils.last_gamepad_device_type(),
}

local function _sync_controller_image_device(widget)
	local device_type = InputUtils.last_gamepad_device_type()
	local content = widget.content
	local show_ps = device_type == "ps4_controller"

	content.show_ps_controller = show_ps
	content.controller_image_device = device_type
	controller_image_input_devices[1] = device_type

	if IS_WINDOWS then
		if show_ps then
			content.image = "content/ui/materials/controller_image_ps5"
		else
			content.image = "content/ui/materials/controller_image_xbox"
		end
	end
end

local temp_input_display_values = {}

local function controller_image_apply_custom_text_function(widget)
	_sync_controller_image_device(widget)

	local content = widget.content
	local style = widget.style
	local device_type = CustomControllerLayout.layout_device_type()
	local entries_by_button = CustomControllerLayout.get_display_label_entries(device_type)

	for input_key, _ in pairs(temp_input_display_values) do
		if input_key ~= "image" then
			content[input_key] = ""
		end
	end

	table.clear(temp_input_display_values)

	for style_id, style_data in pairs(style) do
		local additional_inputs = style_data.additional_inputs

		if additional_inputs then
			local list = entries_by_button[style_id]

			if not list then
				list = {}
				entries_by_button[style_id] = list
			end

			for i = 1, #additional_inputs do
				local extra_list = entries_by_button[additional_inputs[i]]

				if extra_list then
					for j = 1, #extra_list do
						list[#list + 1] = extra_list[j]
					end
				end
			end
		end
	end

	for button_id, list in pairs(entries_by_button) do
		if style[button_id] then
			local text = CustomControllerLayout.concat_labels(list)

			if text ~= "" then
				temp_input_display_values[button_id] = text
				content[button_id] = text
			end
		end
	end
end

local function controller_image_apply_text_function(widget)
	_sync_controller_image_device(widget)

	local content = widget.content
	local save_manager = Managers.save
	local player = Managers.player:local_player(1)

	if player and save_manager then
		local account_data = save_manager:account_data()
		local saved_layout_name = account_data.input_settings.controller_layout

		if saved_layout_name == "custom" then
			controller_image_apply_custom_text_function(widget)

			return
		end
	end

	local style = widget.style

	for input_key, _ in pairs(temp_input_display_values) do
		content[input_key] = ""
	end

	table.clear(temp_input_display_values)

	local entries_by_button = {}
	local input_manager = Managers.input

	for _, service_type in ipairs(controller_image_input_services) do
		local alias = input_manager:alias_object(service_type)

		if alias then
			local alias_table = alias:alias_table()

			for alias_name, _ in pairs(alias_table) do
				local key_info = alias:get_keys_for_alias(alias_name, controller_image_input_devices)

				if key_info then
					local display_name = alias:description(alias_name)
					local hide_in_controller_layout = alias:hide_in_controller_layout(alias_name)

					if display_name and not hide_in_controller_layout then
						local main_input = key_info.main
						local list = entries_by_button[main_input]

						if not list then
							list = {}
							entries_by_button[main_input] = list
						end

						CustomControllerLayout.append_label_entries(alias, alias_name, list)

						local input_style = style[main_input]
						local additional_inputs = input_style and input_style.additional_inputs

						if additional_inputs then
							for i = 1, #additional_inputs do
								local additional_input = additional_inputs[i]

								for extra_alias_name, _ in pairs(alias_table) do
									local extra_key_info = alias:get_keys_for_alias(extra_alias_name, controller_image_input_devices)

									if extra_key_info and extra_key_info.main == additional_input then
										CustomControllerLayout.append_label_entries(alias, extra_alias_name, list)
									end
								end
							end
						end
					end
				end
			end
		end

		CustomControllerLayout.append_view_label_entries(entries_by_button, controller_image_input_devices[1])

		for button_id, list in pairs(entries_by_button) do
			local text = CustomControllerLayout.concat_labels(list)

			if text ~= "" then
				temp_input_display_values[button_id] = text
				content[button_id] = text
			end
		end
	end
end

local controller_image_pass_template = {}
local _controller_pass_visibility

local function add_to_controller_template(entry)
	if _controller_pass_visibility then
		entry.visibility_function = _controller_pass_visibility
	end

	controller_image_pass_template[#controller_image_pass_template + 1] = entry
end

local controller_text_input_size = 220
local controller_text_right_pos = 1000 - controller_text_input_size

if IS_PLAYSTATION then
	add_to_controller_template({
		pass_type = "texture",
		style_id = "image",
		value = "content/ui/materials/controller_image_ps5",
		value_id = "image",
		style = {
			horizontal_alignment = "left",
			vertical_alignment = "top",
			size = {
				970,
				controller_image_height,
			},
			offset = {
				30,
				0,
				0,
			},
			color = Color.terminal_text_body(255, true),
		},
	})
elseif IS_WINDOWS then
	add_to_controller_template({
		pass_type = "texture",
		style_id = "image",
		value = "content/ui/materials/controller_image_xbox",
		value_id = "image",
		style = {
			horizontal_alignment = "left",
			vertical_alignment = "top",
			size = {
				970,
				controller_image_height,
			},
			offset = {
				30,
				0,
				0,
			},
			color = Color.terminal_text_body(255, true),
		},
	})
end

if IS_PLAYSTATION or IS_WINDOWS then
	if IS_WINDOWS then
		function _controller_pass_visibility(content)
			return content.show_ps_controller
		end
	end

	add_to_controller_template({
		pass_type = "text",
		style_id = "ps4_controller_touch",
		value = "",
		value_id = "ps4_controller_touch",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "right",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				controller_text_right_pos,
				-controller_image_height - 35 + 75,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "ps4_controller_l2",
		value = "",
		value_id = "ps4_controller_l2",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				30,
				-controller_image_height - 35 + 139,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "ps4_controller_l1",
		value = "",
		value_id = "ps4_controller_l1",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				30,
				-controller_image_height - 35 + 136 + 65,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "ps4_controller_left",
		value = "",
		value_id = "ps4_controller_left",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			additional_inputs = {
				"ps4_controller_l3",
			},
			offset = {
				30,
				-controller_image_height - 35 + 307 + 208,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "ps4_controller_d_up",
		value = "",
		value_id = "ps4_controller_d_up",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				30,
				-controller_image_height - 35 + 119 + 145,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "ps4_controller_d_left",
		value = "",
		value_id = "ps4_controller_d_left",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				30,
				-controller_image_height - 35 + 214 + 112,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "ps4_controller_d_down",
		value = "",
		value_id = "ps4_controller_d_down",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				30,
				-controller_image_height - 35 + 389,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "ps4_controller_d_right",
		value = "",
		value_id = "ps4_controller_d_right",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				30,
				-controller_image_height - 35 + 212 + 240,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "ps4_controller_options",
		value = "",
		value_id = "ps4_controller_options",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "right",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				controller_text_right_pos,
				-controller_image_height - 35 + 264,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "ps4_controller_r2",
		value = "",
		value_id = "ps4_controller_r2",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "right",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				controller_text_right_pos,
				-controller_image_height - 35 + 139,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "ps4_controller_r1",
		value = "",
		value_id = "ps4_controller_r1",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "right",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				controller_text_right_pos,
				-controller_image_height - 35 + 136 + 65,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "ps4_controller_triangle",
		value = "",
		value_id = "ps4_controller_triangle",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "right",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				controller_text_right_pos,
				-controller_image_height - 35 + 327,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "ps4_controller_circle",
		value = "",
		value_id = "ps4_controller_circle",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "right",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				controller_text_right_pos,
				-controller_image_height - 35 + 245 + 145,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "ps4_controller_cross",
		value = "",
		value_id = "ps4_controller_cross",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "right",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				controller_text_right_pos,
				-controller_image_height - 35 + 276 + 176,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "ps4_controller_square",
		value = "",
		value_id = "ps4_controller_square",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "right",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				controller_text_right_pos,
				-controller_image_height - 35 + 307 + 208,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "ps4_controller_right",
		value = "",
		value_id = "ps4_controller_right",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "right",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			additional_inputs = {
				"ps4_controller_r3",
			},
			offset = {
				controller_text_right_pos,
				-controller_image_height - 35 + 338 + 240,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})

	_controller_pass_visibility = nil
end

if not IS_PLAYSTATION then
	if IS_XBS then
		add_to_controller_template({
			pass_type = "texture",
			style_id = "image",
			value = "content/ui/materials/controller_image_xbox",
			value_id = "image",
			style = {
				horizontal_alignment = "left",
				vertical_alignment = "top",
				size = {
					970,
					controller_image_height,
				},
				offset = {
					30,
					0,
					0,
				},
				color = Color.terminal_text_body(255, true),
			},
		})
	end

	if IS_WINDOWS then
		function _controller_pass_visibility(content)
			return not content.show_ps_controller
		end
	end

	add_to_controller_template({
		pass_type = "text",
		style_id = "xbox_controller_back",
		value = "",
		value_id = "xbox_controller_back",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				30,
				-controller_image_height - 35 + 110,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "xbox_controller_left_trigger",
		value = "",
		value_id = "xbox_controller_left_trigger",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				30,
				-controller_image_height - 35 + 173,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "xbox_controller_left_shoulder",
		value = "",
		value_id = "xbox_controller_left_shoulder",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				30,
				-controller_image_height - 35 + 172 + 65,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "xbox_controller_left",
		value = "",
		value_id = "xbox_controller_left",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			additional_inputs = {
				"xbox_controller_left_thumb",
			},
			offset = {
				30,
				-controller_image_height - 35 + 300,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "xbox_controller_d_up",
		value = "",
		value_id = "xbox_controller_d_up",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				30,
				-controller_image_height - 35 + 244 + 145,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "xbox_controller_d_left",
		value = "",
		value_id = "xbox_controller_d_left",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				30,
				-controller_image_height - 35 + 276 + 176,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "xbox_controller_d_down",
		value = "",
		value_id = "xbox_controller_d_down",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				30,
				-controller_image_height - 35 + 307 + 208,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "xbox_controller_d_right",
		value = "",
		value_id = "xbox_controller_d_right",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				30,
				-controller_image_height - 35 + 338 + 240,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "xbox_controller_start",
		value = "",
		value_id = "xbox_controller_start",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "right",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				controller_text_right_pos,
				-controller_image_height - 35 + 110,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "xbox_controller_right_trigger",
		value = "",
		value_id = "xbox_controller_right_trigger",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "right",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				controller_text_right_pos,
				-controller_image_height - 35 + 173,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "xbox_controller_right_shoulder",
		value = "",
		value_id = "xbox_controller_right_shoulder",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "right",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				controller_text_right_pos,
				-controller_image_height - 35 + 172 + 65,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "xbox_controller_y",
		value = "",
		value_id = "xbox_controller_y",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "right",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				controller_text_right_pos,
				-controller_image_height - 35 + 308,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "xbox_controller_b",
		value = "",
		value_id = "xbox_controller_b",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "right",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				controller_text_right_pos,
				-controller_image_height - 35 + 195 + 177,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "xbox_controller_a",
		value = "",
		value_id = "xbox_controller_a",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "right",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				controller_text_right_pos,
				-controller_image_height - 35 + 226 + 208,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "xbox_controller_x",
		value = "",
		value_id = "xbox_controller_x",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "right",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			offset = {
				controller_text_right_pos,
				-controller_image_height - 35 + 257 + 240,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})
	add_to_controller_template({
		pass_type = "text",
		style_id = "xbox_controller_right",
		value = "",
		value_id = "xbox_controller_right",
		style = {
			font_size = 18,
			font_type = "proxima_nova_bold",
			line_spacing = 1.2,
			text_horizontal_alignment = "right",
			text_vertical_alignment = "bottom",
			size = {
				controller_text_input_size,
			},
			additional_inputs = {
				"xbox_controller_right_thumb",
			},
			offset = {
				controller_text_right_pos,
				-controller_image_height - 35 + 338 + 240,
				3,
			},
			text_color = Color.text_default(255, true),
		},
	})

	_controller_pass_visibility = nil
end

blueprints.controller_image = {
	size_function = function (parent, entry)
		return {
			entry.size and entry.size[1] or settings_grid_width - 225,
			entry.size and entry.size[2] or controller_image_height,
		}
	end,
	pass_template = controller_image_pass_template,
	init = function (parent, widget, entry, callback_name)
		local content = widget.content
		local player = Managers.player:local_player(1)
		local save_manager = Managers.save

		if player and save_manager then
			local account_data = save_manager:account_data()
			local saved_layout_name = account_data.input_settings.controller_layout

			content.controller_layout = saved_layout_name
			content.custom_layout_revision = CustomControllerLayout.revision()

			controller_image_apply_text_function(widget)
		end
	end,
	update = function (parent, widget, input_service, dt, t)
		local content = widget.content
		local player = Managers.player:local_player(1)
		local save_manager = Managers.save

		if player and save_manager then
			local account_data = save_manager:account_data()
			local saved_layout_name = account_data.input_settings.controller_layout
			local custom_revision = CustomControllerLayout.revision()
			local layout_changed = content.controller_layout ~= saved_layout_name
			local custom_changed = saved_layout_name == "custom" and content.custom_layout_revision ~= custom_revision
			local device_type = InputUtils.last_gamepad_device_type()
			local device_changed = content.controller_image_device ~= device_type

			if layout_changed or custom_changed or device_changed then
				content.controller_layout = saved_layout_name
				content.custom_layout_revision = custom_revision

				controller_image_apply_text_function(widget)
			end
		end
	end,
}
blueprints.gamma_texture = {
	size_function = function (parent, entry)
		return {
			entry.size and entry.size[1] or settings_grid_width,
			entry.size and entry.size[2] or 250,
		}
	end,
	pass_template = {
		{
			pass_type = "rect",
			style_id = "background",
			style = {
				color = Color.black(255, true),
			},
		},
		{
			pass_type = "texture",
			style_id = "texture_dark",
			value = "content/ui/materials/patterns/brightness_comparison_dark_01",
			style = {
				horizontal_alignment = "left",
				vertical_alignment = "center",
				size = {
					400,
					200,
				},
				offset = {
					25,
					0,
				},
				material_values = {
					tonemap = 0.5,
				},
			},
		},
		{
			pass_type = "texture",
			style_id = "texture_light",
			value = "content/ui/materials/patterns/brightness_comparison_light_01",
			style = {
				horizontal_alignment = "right",
				vertical_alignment = "center",
				size = {
					400,
					200,
				},
				offset = {
					-25,
					0,
					0,
				},
				material_values = {
					tonemap = 0.5,
				},
			},
		},
	},
	init = function (parent, widget, entry, callback_name)
		local template = entry

		widget.entry = template
	end,
	update = function (parent, widget, input_service, dt, t)
		local template = widget.entry
		local tonemap = template.update(template)

		widget.style.texture_dark.material_values.tonemap = tonemap
		widget.style.texture_light.material_values.tonemap = tonemap
	end,
}
blueprints.large_value_slider = {
	size_function = function (parent, entry)
		return {
			entry.size and entry.size[1] or settings_grid_width,
			entry.size and entry.size[2] or settings_value_height,
		}
	end,
	pass_template_function = function (parent, entry, size)
		return SliderPassTemplates.value_slider(size[1], size[2], entry.value_width, true, entry.is_sub_setting)
	end,
	init = function (parent, widget, entry, callback_name)
		local content = widget.content

		content.entry = entry
		content.area_length = entry.size[1]
		content.step_size = entry.normalized_step_size
		content.apply_on_drag = entry.apply_on_drag and true

		local get_function = entry.get_function
		local value = get_function(entry)
		local slider_value = math.normalize_01(value, entry.min_value, entry.max_value)

		content.previous_slider_value = slider_value
		content.slider_value = slider_value
		content.pressed_callback = callback(parent, callback_name, widget, entry)
	end,
	update = function (parent, widget, input_service, dt, t)
		local using_gamepad = not parent:using_cursor_navigation()
		local content = widget.content
		local entry = content.entry
		local min_value = entry.min_value
		local max_value = entry.max_value
		local get_function = entry.get_function
		local explode_function = entry.explode_function
		local value = get_function(entry)
		local normalized_value = math.normalize_01(value, min_value, max_value)
		local on_activated = entry.on_activated
		local format_value_function = entry.format_value_function
		local drag_value, new_normalized_value
		local apply_on_drag = content.apply_on_drag
		local drag_active = content.drag_active
		local drag_previously_active = content.drag_previously_active
		local focused = content.exclusive_focus and using_gamepad

		if drag_active or focused then
			local slider_value = content.slider_value

			drag_value = slider_value and explode_function(slider_value, entry) or get_function(entry)
		elseif not focused or drag_previously_active then
			local previous_slider_value = content.previous_slider_value
			local slider_value = content.slider_value

			if drag_previously_active then
				if previous_slider_value ~= slider_value then
					new_normalized_value = slider_value
					drag_value = slider_value and explode_function(slider_value, entry) or get_function(entry)
				end
			elseif normalized_value ~= slider_value then
				content.slider_value = normalized_value
				content.previous_slider_value = normalized_value
				content.scroll_add = nil
			end

			content.previous_slider_value = slider_value
		end

		content.drag_previously_active = drag_active

		local display_value = format_value_function(drag_value or value)

		if display_value then
			content.value_text = display_value
		end

		local hotspot = content.hotspot

		if hotspot.on_pressed then
			if focused then
				new_normalized_value = content.slider_value
			elseif using_gamepad then
				content.pressed_callback()
			end
		end

		if focused and parent:can_exit() then
			parent:set_can_exit(false)
		end

		if apply_on_drag and drag_value and not new_normalized_value and content.slider_value ~= content.previous_slider_value then
			new_normalized_value = content.slider_value
		end

		if new_normalized_value then
			local new_value = explode_function(new_normalized_value, entry)

			if on_activated then
				on_activated(new_value, entry)
			end

			content.slider_value = new_normalized_value
			content.previous_slider_value = new_normalized_value
			content.scroll_add = nil
		end

		local pass_input = true

		return pass_input
	end,
}

return settings("OptionsViewContentBlueprints", blueprints)
