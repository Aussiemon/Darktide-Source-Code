-- chunkname: @scripts/settings/input/custom_controller_layout.lua

local InputUtils = require("scripts/managers/input/input_utils")
local default_ingame_input_settings = require("scripts/settings/input/default_ingame_input_settings")
local CustomControllerLayout = {}

CustomControllerLayout.SERVICE_TYPE = "Ingame"

local VIEW_SERVICE_TYPE = "View"
local VIEW_LINKED_ALIASES = {
	hotkey_inventory = "wield_3",
}
local SHARED_GROUPS = {
	{
		"jump",
		"dodge",
		"spectate_next",
	},
	{
		"interact",
		"weapon_reload",
		"tactical_overlay_swap",
	},
	{
		"wield_5",
		"weapon_inspect",
	},
	{
		"smart_tag",
		"com_wheel",
	},
	{
		"quick_wield",
		"interact_inspect",
	},
}
local SHARED_LOOKUP = {}
local LABEL_RANK = {}

for i = 1, #SHARED_GROUPS do
	local group = SHARED_GROUPS[i]

	for j = 1, #group do
		SHARED_LOOKUP[group[j]] = group
		LABEL_RANK[group[j]] = i * 100 + j
	end
end

local DIAGRAM_LABEL_GROUPS = {
	{
		"move_controller",
		"sprint",
	},
	{
		"look_raw_controller",
		"weapon_extra",
	},
}

for i = 1, #DIAGRAM_LABEL_GROUPS do
	local group = DIAGRAM_LABEL_GROUPS[i]

	for j = 1, #group do
		LABEL_RANK[group[j]] = (#SHARED_GROUPS + i) * 100 + j
	end
end

for view_alias_name in pairs(VIEW_LINKED_ALIASES) do
	LABEL_RANK[view_alias_name] = 2000
end

local _cached_default
local _revision = 0

local function _bump_revision()
	_revision = _revision + 1
end

local function _build_default_layout()
	if _cached_default then
		return _cached_default
	end

	local aliases = default_ingame_input_settings.aliases
	local layout = {
		xbox_controller = {},
		ps4_controller = {},
	}

	for alias_name, alias_row in pairs(aliases) do
		for _, element in ipairs(alias_row) do
			if type(element) == "string" then
				local device_type = InputUtils.key_device_type(element)

				if layout[device_type] then
					layout[device_type][alias_name] = element
				end
			end
		end
	end

	_cached_default = layout

	return layout
end

local function _queue_save()
	local save_manager = Managers.save

	if save_manager then
		save_manager:queue_save()
	end
end

local function _get_saved_layout()
	local defaults = _build_default_layout()
	local save_manager = Managers.save

	if not save_manager then
		return table.clone(defaults)
	end

	local account_data = save_manager:account_data()
	local input_settings = account_data and account_data.input_settings

	if not input_settings then
		return table.clone(defaults)
	end

	if not input_settings.custom_controller_layout then
		input_settings.custom_controller_layout = table.clone(defaults)
	end

	local layout = input_settings.custom_controller_layout

	layout.xbox_controller = layout.xbox_controller or {}
	layout.ps4_controller = layout.ps4_controller or {}

	table.add_missing(layout.xbox_controller, defaults.xbox_controller)
	table.add_missing(layout.ps4_controller, defaults.ps4_controller)

	return layout
end

CustomControllerLayout.default_layout = function ()
	return table.clone(_build_default_layout())
end

CustomControllerLayout.revision = function ()
	return _revision
end

CustomControllerLayout.layout_device_type = function ()
	return InputUtils.last_gamepad_device_type()
end

CustomControllerLayout.get_saved_layout = function ()
	return _get_saved_layout()
end

CustomControllerLayout.get_device_layout = function (device_type)
	local saved = _get_saved_layout()

	return saved[device_type]
end

CustomControllerLayout.shared_aliases = function (alias_name)
	return SHARED_LOOKUP[alias_name] or {
		alias_name,
	}
end

CustomControllerLayout.is_shared_secondary = function (alias_name)
	local group = SHARED_LOOKUP[alias_name]

	return group ~= nil and group[1] ~= alias_name
end

CustomControllerLayout.key_info_from_string = function (key_string)
	if not key_string then
		return nil
	end

	local key_info = {}

	InputUtils.split_key_to_table(key_string, key_info)

	return key_info
end

local function _main_key(key_string)
	if not key_string then
		return nil
	end

	local key_info = CustomControllerLayout.key_info_from_string(key_string)

	return key_info and key_info.main
end

local function _primary_alias(alias_name)
	local group = SHARED_LOOKUP[alias_name]

	if group then
		return group[1]
	end

	return alias_name
end

local function _same_shared_group(alias_a, alias_b)
	if alias_a == alias_b then
		return true
	end

	local group = SHARED_LOOKUP[alias_a]

	return group ~= nil and group == SHARED_LOOKUP[alias_b]
end

local function _set_alias_raw(device_layout, alias_name, key_string)
	local names = CustomControllerLayout.shared_aliases(alias_name)

	for i = 1, #names do
		device_layout[names[i]] = key_string
	end
end

CustomControllerLayout.set_alias = function (device_type, alias_name, key_string)
	local saved = _get_saved_layout()
	local device_layout = saved[device_type]

	if not device_layout then
		return
	end

	_set_alias_raw(device_layout, alias_name, key_string)
	_queue_save()
	_bump_revision()
end

CustomControllerLayout.swap_alias = function (device_type, alias_name, key_string)
	local saved = _get_saved_layout()
	local device_layout = saved[device_type]

	if not device_layout then
		return
	end

	local old_key = device_layout[alias_name]
	local new_main = _main_key(key_string)
	local old_main = _main_key(old_key)

	if new_main and new_main ~= old_main then
		local input_manager = Managers.input
		local alias = input_manager and input_manager:alias_object(CustomControllerLayout.SERVICE_TYPE)
		local occupants = {}

		for other_name, other_key in pairs(device_layout) do
			if _main_key(other_key) == new_main and not _same_shared_group(alias_name, other_name) and (not alias or alias:bindable(other_name)) then
				occupants[_primary_alias(other_name)] = true
			end
		end

		for occupant_name in pairs(occupants) do
			_set_alias_raw(device_layout, occupant_name, old_key)
		end
	end

	_set_alias_raw(device_layout, alias_name, key_string)
	_queue_save()
	_bump_revision()
end

CustomControllerLayout.reset = function (device_type)
	local saved = _get_saved_layout()
	local defaults = _build_default_layout()

	if device_type then
		saved[device_type] = table.clone(defaults[device_type])
	else
		saved.xbox_controller = table.clone(defaults.xbox_controller)
		saved.ps4_controller = table.clone(defaults.ps4_controller)
	end

	_queue_save()
	_bump_revision()
end

local function _apply_view_links(input_manager, saved, devices)
	local view_alias = input_manager:alias_object(VIEW_SERVICE_TYPE)

	if not view_alias then
		return
	end

	for i = 1, #devices do
		local device_table = devices[i]
		local device_layout = saved[device_table[1]]

		for view_alias_name, ingame_alias_name in pairs(VIEW_LINKED_ALIASES) do
			local key_string = device_layout and device_layout[ingame_alias_name]
			local key_info = CustomControllerLayout.key_info_from_string(key_string)

			view_alias:set_keys_for_alias(view_alias_name, device_table, key_info, i)
		end
	end

	input_manager:apply_alias_changes(VIEW_SERVICE_TYPE)
	input_manager:save_key_mappings(VIEW_SERVICE_TYPE)
end

CustomControllerLayout.apply = function ()
	local input_manager = Managers.input

	if not input_manager then
		return
	end

	local service_type = CustomControllerLayout.SERVICE_TYPE
	local alias = input_manager:alias_object(service_type)

	if not alias then
		return
	end

	local devices = {
		{
			"ps4_controller",
		},
		{
			"xbox_controller",
		},
	}
	local saved = _get_saved_layout()

	alias:restore_default_by_devices(nil, {
		"ps4_controller",
		"xbox_controller",
	})

	for i = 1, #devices do
		local device_table = devices[i]
		local device_type = device_table[1]
		local device_layout = saved[device_type]

		if device_layout then
			for alias_name, key_string in pairs(device_layout) do
				if alias:bindable(alias_name) then
					local key_info

					if key_string then
						key_info = CustomControllerLayout.key_info_from_string(key_string)
					end

					alias:set_keys_for_alias(alias_name, device_table, key_info, i)
				end
			end
		end
	end

	input_manager:apply_alias_changes(service_type)
	input_manager:save_key_mappings(service_type)
	_apply_view_links(input_manager, saved, devices)
	_bump_revision()
end

local function _concat_label_entries(list)
	table.sort(list, function (a, b)
		if a.rank ~= b.rank then
			return a.rank < b.rank
		end

		if a.sort_order ~= b.sort_order then
			return a.sort_order < b.sort_order
		end

		return a.alias_name < b.alias_name
	end)

	local seen = {}
	local parts = {}

	for i = 1, #list do
		local text = list[i].text

		if text ~= "" and not seen[text] then
			seen[text] = true
			parts[#parts + 1] = text
		end
	end

	if #parts > 0 then
		return table.concat(parts, "/")
	end

	return ""
end

local function _append_alias_label_entries(alias, alias_name, list)
	if alias:hide_in_controller_layout(alias_name) then
		return
	end

	local display_name = alias:description(alias_name)

	if not display_name then
		return
	end

	local sort_order = alias:sort_order(alias_name) or math.huge
	local rank = LABEL_RANK[alias_name] or 1000 + sort_order

	list[#list + 1] = {
		alias_name = alias_name,
		rank = rank,
		sort_order = sort_order,
		text = Localize(display_name),
	}

	local extra_descriptions = alias:controller_layout_extra_descriptions(alias_name)

	if extra_descriptions then
		for i = 1, #extra_descriptions do
			list[#list + 1] = {
				alias_name = alias_name,
				rank = rank + 0.01 * i,
				sort_order = sort_order,
				text = Localize(extra_descriptions[i]),
			}
		end
	end
end

CustomControllerLayout.append_label_entries = function (alias, alias_name, list)
	_append_alias_label_entries(alias, alias_name, list)
end

CustomControllerLayout.concat_labels = function (list)
	return _concat_label_entries(list)
end

CustomControllerLayout.append_view_label_entries = function (entries_by_button, device_type)
	local input_manager = Managers.input
	local view_alias = input_manager and input_manager:alias_object(VIEW_SERVICE_TYPE)

	if not view_alias then
		return
	end

	local device_types = {
		device_type,
	}

	for view_alias_name in pairs(VIEW_LINKED_ALIASES) do
		local key_info = view_alias:get_keys_for_alias(view_alias_name, device_types)
		local main = key_info and key_info.main

		if main then
			local list = entries_by_button[main]

			if not list then
				list = {}
				entries_by_button[main] = list
			end

			_append_alias_label_entries(view_alias, view_alias_name, list)
		end
	end
end

CustomControllerLayout.get_display_label_entries = function (device_type)
	local entries_by_button = {}
	local input_manager = Managers.input

	if not input_manager then
		return entries_by_button
	end

	local alias = input_manager:alias_object(CustomControllerLayout.SERVICE_TYPE)

	if not alias then
		return entries_by_button
	end

	local device_layout = CustomControllerLayout.get_device_layout(device_type)

	if not device_layout then
		return entries_by_button
	end

	for alias_name, key_string in pairs(device_layout) do
		local main = _main_key(key_string)

		if main then
			local list = entries_by_button[main]

			if not list then
				list = {}
				entries_by_button[main] = list
			end

			_append_alias_label_entries(alias, alias_name, list)
		end
	end

	CustomControllerLayout.append_view_label_entries(entries_by_button, device_type)

	return entries_by_button
end

CustomControllerLayout.get_display_labels = function (device_type)
	local labels = {}
	local entries_by_button = CustomControllerLayout.get_display_label_entries(device_type)

	for button_id, list in pairs(entries_by_button) do
		local text = _concat_label_entries(list)

		if text ~= "" then
			labels[button_id] = text
		end
	end

	return labels
end

CustomControllerLayout.customize_display_name = function (alias_name)
	local input_manager = Managers.input
	local alias = input_manager and input_manager:alias_object(CustomControllerLayout.SERVICE_TYPE)

	if not alias then
		return ""
	end

	local names = CustomControllerLayout.shared_aliases(alias_name)
	local list = {}

	for i = 1, #names do
		_append_alias_label_entries(alias, names[i], list)
	end

	local view_alias = input_manager:alias_object(VIEW_SERVICE_TYPE)

	if view_alias then
		for view_alias_name, ingame_alias_name in pairs(VIEW_LINKED_ALIASES) do
			if table.contains(names, ingame_alias_name) then
				_append_alias_label_entries(view_alias, view_alias_name, list)
			end
		end
	end

	local text = _concat_label_entries(list)

	if text ~= "" then
		return text
	end

	local display_name = alias:description(alias_name)

	if display_name then
		return Localize(display_name)
	end

	return ""
end

CustomControllerLayout.should_show_in_customize = function (alias_name, device_type)
	if CustomControllerLayout.is_shared_secondary(alias_name) then
		return false
	end

	local input_manager = Managers.input
	local alias = input_manager and input_manager:alias_object(CustomControllerLayout.SERVICE_TYPE)

	if not alias or not alias:bindable(alias_name) then
		return false
	end

	local device_layout = CustomControllerLayout.get_device_layout(device_type)

	return device_layout and device_layout[alias_name] ~= nil
end

return CustomControllerLayout
