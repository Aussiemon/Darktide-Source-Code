-- chunkname: @scripts/ui/views/custom_settings_view/custom_settings_view_pages.lua

local render_settings = require("scripts/settings/options/render_settings")
local sound_settings = require("scripts/settings/options/sound_settings")
local interface_settings = require("scripts/settings/options/interface_settings")
local InputUtils = require("scripts/managers/input/input_utils")
local CustomControllerLayout = require("scripts/settings/input/custom_controller_layout")
local custom_settings_view_settings = require("scripts/ui/views/custom_settings_view/custom_settings_view_settings")
local settings_grid_width = custom_settings_view_settings.settings_grid_width
local keybind_grid_width = custom_settings_view_settings.keybind_grid_width
local keybind_value_width = custom_settings_view_settings.keybind_value_width
local controller_image_size = custom_settings_view_settings.controller_image_size
local gamma_settings = {
	{
		default_value = 1,
		id = "checker",
		widget_type = "gamma_texture",
		update = function (template)
			return (Application.user_setting("gamma") or 0) + 1 or template.default_value
		end,
	},
	{
		widget_type = "extra_large_spacing",
	},
	{
		display_name = "loc_setting_brightness_gamma_description",
		shrink_to_fit = true,
		widget_type = "description",
		size = {
			settings_grid_width,
		},
		style = {
			text_horizontal_alignment = "center",
			offset = {
				0,
				0,
				3,
			},
		},
	},
	{
		apply_on_drag = true,
		default_value = 0,
		focusable = true,
		id = "brightness_value",
		max_value = 1,
		min_value = -1,
		num_decimals = 2,
		step_size_value = 0.01,
		value_width = 200,
		widget_type = "large_value_slider",
		get_function = function (template)
			return Application.user_setting("gamma") or template.default_value
		end,
		on_value_changed = function (value, template)
			if not (value >= template.min_value) or not (value <= template.max_value) then
				Application.set_user_setting("gamma", template.default_value)
			else
				Application.set_user_setting("gamma", value)
			end

			if template.changed_callback then
				template.changed_callback(value)
			end

			render_settings.settings_utilities.save_user_settings()
		end,
		on_activated = function (value, template)
			template.on_changed(value, template)
		end,
		on_changed = function (value, template)
			return template.on_value_changed(value, template)
		end,
		explode_function = function (normalized_value, template)
			local value_range = template.max_value - template.min_value
			local exploded_value = template.min_value + normalized_value * value_range
			local step_size = template.step_size_value or 0.1

			exploded_value = math.round(exploded_value / step_size) * step_size

			return exploded_value
		end,
		format_value_function = function (value)
			local number_format = string.format("%%.%sf", 2)

			return string.format(number_format, value)
		end,
		validation_function = function ()
			return true
		end,
		size = {
			settings_grid_width - 200,
		},
		alignment = {
			horizontal_alignment = "left",
			size = {
				400,
			},
		},
		dependent_focus_ids = {
			"checker",
		},
	},
}

local function _build_customize_controller_widgets()
	local widgets = {
		{
			display_name = "setting_controller_image_layout",
			id = "controller_layout_image",
			widget_type = "controller_image",
			size = controller_image_size,
		},
	}
	local service_type = CustomControllerLayout.SERVICE_TYPE
	local device_type = CustomControllerLayout.layout_device_type()
	local devices = {
		device_type,
	}
	local input_manager = Managers.input
	local alias = input_manager and input_manager:alias_object(service_type)

	if not alias then
		return widgets
	end

	local keybind_settings = {}
	local alias_table = alias:alias_table()

	for alias_name in pairs(alias_table) do
		if CustomControllerLayout.should_show_in_customize(alias_name, device_type) then
			local captured_alias_name = alias_name
			local display_name = alias:description(captured_alias_name)
			local display_text = CustomControllerLayout.customize_display_name(captured_alias_name)

			keybind_settings[#keybind_settings + 1] = {
				widget_type = "keybind",
				alias = alias,
				alias_name = captured_alias_name,
				service_type = service_type,
				display_name = display_name,
				display_text = display_text,
				group_name = alias:group(captured_alias_name),
				sort_order = alias:sort_order(captured_alias_name),
				devices = devices,
				size = {
					keybind_grid_width,
				},
				value_width = keybind_value_width,
				on_activated = function (new_value)
					local new_key = new_value and InputUtils.make_string(new_value)
					local saved_layout = CustomControllerLayout.get_saved_layout()
					local device_layout = saved_layout[device_type]
					local old_key = device_layout and device_layout[captured_alias_name]

					CustomControllerLayout.swap_alias(device_type, captured_alias_name, new_key)

					if Managers.telemetry_events then
						Managers.telemetry_events:custom_controller_binding_changed(captured_alias_name, device_type, old_key, new_key, display_name)
					end

					CustomControllerLayout.apply()

					return true
				end,
				get_function = function ()
					local device_layout = CustomControllerLayout.get_device_layout(device_type)
					local key_string = device_layout and device_layout[captured_alias_name]

					return CustomControllerLayout.key_info_from_string(key_string)
				end,
			}
		end
	end

	table.sort(keybind_settings, function (a, b)
		local a_group = a.group_name or ""
		local b_group = b.group_name or ""

		if a_group == b_group then
			return (a.sort_order or math.huge) < (b.sort_order or math.huge)
		end

		return a_group < b_group
	end)

	for i = 1, #keybind_settings do
		widgets[#widgets + 1] = keybind_settings[i]
	end

	return widgets
end

local page_templates = {}

page_templates.first_run_page_settings = {
	{
		grid_alignment = "center",
		next_button_alignment = "right",
		widgets = gamma_settings,
		on_enter = function (parent)
			parent._widgets_by_name.background.content.visible = false
			parent._widgets_by_name.gamma_background.content.visible = true
		end,
		on_leave = function (parent)
			parent._widgets_by_name.background.content.visible = true
			parent._widgets_by_name.gamma_background.content.visible = false
		end,
	},
	{
		grid_alignment = "left",
		next_button_alignment = "right",
		widgets = {
			interface_settings.settings_by_id.subtitle_enabled,
			interface_settings.settings_by_id.subtitle_speaker_enabled,
			sound_settings.settings_by_id.option_master_slider,
			sound_settings.settings_by_id.sound_device,
			sound_settings.settings_by_id.speaker_settings,
		},
	},
}
page_templates.brightness_render_option_settings = {
	{
		grid_alignment = "center",
		next_button_alignment = "right",
		widgets = gamma_settings,
		on_enter = function (parent)
			parent._widgets_by_name.background.content.visible = false
			parent._widgets_by_name.gamma_background.content.visible = true
		end,
		on_leave = function (parent)
			parent._widgets_by_name.background.content.visible = true
			parent._widgets_by_name.gamma_background.content.visible = false
		end,
	},
}

page_templates.customize_controller_option_settings = function ()
	CustomControllerLayout.apply()

	return {
		{
			grid_alignment = "center",
			hide_next_button = true,
			title = Localize("loc_setting_customize_controller_title"),
			widgets = _build_customize_controller_widgets(),
		},
	}
end

return page_templates
