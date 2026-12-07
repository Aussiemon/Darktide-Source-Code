-- chunkname: @scripts/settings/options/input_settings.lua

local OptionsUtilities = require("scripts/utilities/ui/options")
local SaveData = require("scripts/managers/save/save_data")
local SettingsUtilitiesFunction = require("scripts/settings/options/settings_utils")
local SettingsUtilities = {}

local function construct_interface_settings_boolean(template)
	local entry = {}

	entry.default_value = template.default_value
	entry.display_name = template.display_name
	entry.on_value_changed = template.on_value_changed
	entry.indentation_level = template.indentation_level
	entry.validation_function = template.validation_function
	entry.tooltip_text = template.tooltip_text
	entry.disable_rules = template.disable_rules
	entry.id = template.id
	entry.apply_on_startup = template.apply_on_startup

	local id = template.id
	local save_location = template.save_location
	local default_value = template.default_value

	entry.get_function = function ()
		local old_value = SettingsUtilities.get_account_settings(save_location, id)

		if old_value == nil then
			return default_value
		else
			return old_value
		end
	end

	entry.on_activated = function (new_value)
		local current_value = SettingsUtilities.get_account_settings(save_location, id)

		if current_value == nil then
			current_value = default_value
		end

		if not SettingsUtilities.is_same(current_value, new_value) then
			SettingsUtilities.save_account_settings(save_location, id, new_value)

			if entry.on_value_changed then
				entry.on_value_changed(new_value)
			end
		end
	end

	return entry
end

local function construct_interface_settings_percent_slider(template)
	local min_value = template.min_value or 0
	local max_value = template.max_value or 100
	local value_range = max_value - min_value
	local convertion_value = value_range / 100
	local step_size = template.step_size_value or 1
	local percent_step_size = step_size / convertion_value
	local default_value = ((template.default_value or min_value) - min_value) / convertion_value
	local id = template.id
	local save_location = template.save_location

	local function explode_value(percent_value)
		local exploded_value = min_value + percent_value * convertion_value

		exploded_value = math.round(exploded_value / step_size) * step_size

		return exploded_value
	end

	local on_value_changed = template.on_value_changed

	local function on_value_changed_function(percent_value)
		local exploded_value = explode_value(percent_value)

		SettingsUtilities.save_account_settings(save_location, id, exploded_value)

		if on_value_changed then
			on_value_changed(exploded_value)
		end
	end

	local value_get_function = template.get_function or function ()
		local exploded_value = SettingsUtilities.get_account_settings(save_location, id)

		if exploded_value == nil then
			exploded_value = default_value
		end

		local percent_value = (exploded_value - min_value) / convertion_value

		return percent_value
	end
	local format_value_function = template.format_value_function or function (current_value)
		local exploded_value = explode_value(current_value)
		local result = string.format("%d %%", exploded_value)

		return result
	end
	local params = {
		apply_on_drag = true,
		display_name = template.display_name,
		default_value = default_value,
		step_size_value = percent_step_size,
		value_get_function = value_get_function,
		on_value_changed_function = on_value_changed_function,
		format_value_function = format_value_function,
		indentation_level = template.indentation_level,
		validation_function = template.validation_function,
		tooltip_text = template.tooltip_text,
		disable_rules = template.disable_rules,
		apply_on_startup = template.apply_on_startup,
	}

	return OptionsUtilities.create_percent_slider_template(params)
end

local function construct_interface_settings_value_slider(template)
	local min_value = template.min_value or 0
	local max_value = template.max_value or 100
	local default_value = template.default_value or min_value
	local step_size_value = template.step_size_value
	local num_decimals = template.num_decimals
	local on_value_changed = template.on_value_changed
	local id = template.id
	local save_location = template.save_location

	local function on_value_changed_function(value)
		SettingsUtilities.save_account_settings(save_location, id, value)

		if on_value_changed then
			on_value_changed(value)
		end
	end

	local function value_get_function()
		return SettingsUtilities.get_account_settings(save_location, id) or default_value
	end

	local params = {
		min_value = min_value,
		max_value = max_value,
		display_name = template.display_name,
		default_value = default_value,
		num_decimals = num_decimals,
		step_size_value = step_size_value,
		value_get_function = value_get_function,
		on_value_changed_function = on_value_changed_function,
		apply_on_drag = template.apply_on_drag,
		indentation_level = template.indentation_level,
		validation_function = template.validation_function,
		id = template.id,
		tooltip_text = template.tooltip_text,
		disable_rules = template.disable_rules,
		apply_on_startup = template.apply_on_startup,
	}

	return OptionsUtilities.create_value_slider_template(params)
end

local function construct_interface_settings_dropdown(template)
	local on_value_changed = template.on_value_changed
	local id = template.id
	local save_location = template.save_location

	local function value_get_function()
		return SettingsUtilities.get_account_settings(save_location, id)
	end

	local options = {}

	for i = 1, #template.options do
		local value = template.options[i]

		options[#options + 1] = {
			id = value.name,
			value = value.name,
			display_name = value.display_name,
		}
	end

	local function on_activated(value, template)
		SettingsUtilities.save_account_settings(save_location, id, value)

		if on_value_changed then
			on_value_changed(value)
		end
	end

	local params = {
		display_name = template.display_name,
		get_function = value_get_function,
		options = options,
		on_activated = on_activated,
		indentation_level = template.indentation_level,
		validation_function = template.validation_function,
		id = template.id,
		tooltip_text = template.tooltip_text,
		disable_rules = template.disable_rules,
		apply_on_startup = template.apply_on_startup,
		default_value = template.default_value,
	}

	return params
end

local function _com_wheel_tap_options()
	local options = {
		{
			display_name = "loc_setting_com_wheel_tap_none",
			name = "none",
		},
		{
			display_name = "loc_setting_com_wheel_tap_ping",
			name = "location_ping",
		},
		{
			display_name = "loc_setting_com_wheel_tap_threat",
			name = "location_threat",
		},
		{
			display_name = "loc_setting_com_wheel_tap_attention",
			name = "location_attention",
		},
	}

	return options
end

local settings_definitions = {
	{
		display_name = "loc_settings_menu_group_gameplay_settings",
		group_name = "gameplay_settings",
		widget_type = "group_header",
	},
	{
		display_name = "loc_setting_weapon_switch_scroll_wrap",
		id = "weapon_switch_scroll_wrap",
		save_location = "input_settings",
		tooltip_text = "loc_setting_weapon_switch_scroll_wrap_desc",
		widget_type = "boolean",
		validation_function = function ()
			return IS_WINDOWS or IS_XBS and Managers.ui.using_cursor_navigation()
		end,
	},
	{
		display_name = "loc_setting_toggle_ads",
		id = "toggle_ads",
		save_location = "input_settings",
		tooltip_text = "loc_setting_toggle_ads_desc",
		widget_type = "boolean",
	},
	{
		display_name = "loc_settings_menu_group_movement_settings",
		group_name = "movement_settings",
		widget_type = "group_header",
	},
	{
		display_name = "loc_setting_hold_to_crouch",
		id = "hold_to_crouch",
		save_location = "input_settings",
		tooltip_text = "loc_setting_hold_to_crouch_desc",
		widget_type = "boolean",
	},
	{
		display_name = "loc_setting_hold_to_sprint",
		id = "hold_to_sprint",
		save_location = "input_settings",
		tooltip_text = "loc_setting_hold_to_sprint_desc",
		widget_type = "boolean",
	},
	{
		display_name = "loc_setting_stationary_dodge",
		id = "stationary_dodge",
		save_location = "input_settings",
		tooltip_text = "loc_setting_stationary_dodge_desc",
		widget_type = "boolean",
	},
	{
		display_name = "loc_setting_diagonal_forward_dodge",
		id = "diagonal_forward_dodge",
		save_location = "input_settings",
		tooltip_text = "loc_setting_diagonal_forward_dodge_mouseover",
		widget_type = "boolean",
	},
	{
		display_name = "loc_setting_always_dodge",
		id = "always_dodge",
		save_location = "input_settings",
		tooltip_text = "loc_setting_always_dodge_desc",
		widget_type = "boolean",
	},
	{
		display_name = "loc_settings_input_disable_non_forward_dodges",
		id = "disable_non_forward_dodges",
		save_location = "input_settings",
		tooltip_text = "loc_settings_input_disable_non_forward_dodges_desc",
		widget_type = "boolean",
	},
	{
		display_name = "loc_settings_menu_group_mouse_settings",
		group_name = "mouse_settings",
		widget_type = "group_header",
		validation_function = function ()
			return IS_WINDOWS or IS_XBS and Managers.ui.using_cursor_navigation()
		end,
	},
	{
		display_name = "loc_input_setting_mouse_sensitivity",
		id = "mouse_look_scale",
		max_value = 10,
		min_value = 0.1,
		num_decimals = 1,
		save_location = "input_settings",
		step_size_value = 0.1,
		widget_type = "value_slider",
		validation_function = function ()
			return IS_WINDOWS or IS_XBS and Managers.ui.using_cursor_navigation()
		end,
	},
	{
		display_name = "loc_input_setting_mouse_sensitivity_ranged",
		id = "mouse_look_scale_ranged",
		max_value = 10,
		min_value = 0.1,
		num_decimals = 1,
		save_location = "input_settings",
		step_size_value = 0.1,
		widget_type = "value_slider",
		validation_function = function ()
			return IS_WINDOWS or IS_XBS and Managers.ui.using_cursor_navigation()
		end,
	},
	{
		display_name = "loc_input_setting_mouse_sensitivity_ranged_alternate_fire",
		id = "mouse_look_scale_ranged_alternate_fire",
		max_value = 10,
		min_value = 0.1,
		num_decimals = 1,
		save_location = "input_settings",
		step_size_value = 0.1,
		widget_type = "value_slider",
		validation_function = function ()
			return IS_WINDOWS or IS_XBS and Managers.ui.using_cursor_navigation()
		end,
	},
	{
		display_name = "loc_input_setting_invert_mouse",
		id = "mouse_invert_look_y",
		save_location = "input_settings",
		widget_type = "boolean",
		validation_function = function ()
			return IS_WINDOWS or IS_XBS and Managers.ui.using_cursor_navigation()
		end,
	},
	{
		display_name = "loc_settings_menu_group_com_wheel_settings",
		group_name = "other_settings",
		widget_type = "group_header",
	},
	{
		display_name = "loc_input_com_wheel_delay_new",
		id = "com_wheel_delay",
		max_value = 1,
		min_value = 0,
		num_decimals = 1,
		save_location = "input_settings",
		step_size_value = 0.1,
		widget_type = "value_slider",
	},
	{
		default_value = "none",
		display_name = "loc_setting_com_wheel_single_tap",
		id = "com_wheel_single_tap",
		save_location = "input_settings",
		widget_type = "dropdown",
		options = _com_wheel_tap_options(),
	},
	{
		default_value = "none",
		display_name = "loc_setting_com_wheel_double_tap",
		id = "com_wheel_double_tap",
		save_location = "input_settings",
		widget_type = "dropdown",
		options = _com_wheel_tap_options(),
	},
	{
		default_value = "double",
		display_name = "loc_interface_setting_companion_tag_in_mission",
		id = "companion_command_tap",
		save_location = "input_settings",
		tooltip_text = "loc_interface_setting_companion_tag_in_mission_mouseover",
		widget_type = "dropdown",
		options = {
			{
				display_name = "loc_interface_setting_companion_tag_in_mission_double",
				name = "double",
			},
			{
				display_name = "loc_interface_setting_companion_tag_in_mission_single",
				name = "single",
			},
		},
	},
}
local template_functions = {
	group_header = nil,
	boolean = construct_interface_settings_boolean,
	value_slider = construct_interface_settings_value_slider,
	percent_slider = construct_interface_settings_percent_slider,
	dropdown = construct_interface_settings_dropdown,
}
local settings = {}

for i = 1, #settings_definitions do
	local definition = settings_definitions[i]
	local widget_type = definition.widget_type
	local template_function = template_functions[widget_type]

	if not definition.default_value then
		local save_location = definition.save_location
		local id = definition.id

		if save_location then
			definition.default_value = SaveData.default_account_data[save_location][id]
		else
			definition.default_value = SaveData.default_account_data[id]
		end
	end

	if template_function then
		settings[#settings + 1] = template_function(definition)
		settings[#settings].id = definition.id
	else
		settings[#settings + 1] = definition
	end
end

SettingsUtilities = SettingsUtilitiesFunction(settings)

return {
	display_name = "loc_settings_menu_category_input",
	icon = "content/ui/materials/icons/system/settings/category_gameplay",
	settings_utilities = SettingsUtilities,
	settings_by_id = SettingsUtilities.settings_by_id,
	settings = settings,
}
