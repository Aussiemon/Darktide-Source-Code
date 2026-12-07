-- chunkname: @scripts/ui/hud/elements/player_ability_handler/hud_element_player_ability_handler.lua

local Definitions = require("scripts/ui/hud/elements/player_ability_handler/hud_element_player_ability_handler_definitions")
local HudElementPlayerAbility = require("scripts/ui/hud/elements/player_ability/hud_element_player_ability")
local HudElementPlayerAbilityResourceBar = require("scripts/ui/hud/elements/player_ability/hud_element_player_ability_resource_bar")
local HudElementAbilityResourceBarSettings = require("scripts/ui/hud/elements/player_ability/hud_element_player_ability_resource_bar_settings")
local HudElementPlayerAbilityResourceCrosshairBar = require("scripts/ui/hud/elements/player_ability/hud_element_player_ability_resource_crosshair_bar")
local HudElementPlayerSlotItemAbility = require("scripts/ui/hud/elements/player_ability/hud_element_player_slot_item_ability")
local HudElementPlayerAbilityHandlerSettings = require("scripts/ui/hud/elements/player_ability_handler/hud_element_player_ability_handler_settings")
local PlayerCharacterConstants = require("scripts/settings/player_character/player_character_constants")
local ability_configuration = PlayerCharacterConstants.ability_configuration
local HudElementPlayerAbilityHandler = class("HudElementPlayerAbilityHandler", "HudElementBase")

local function _dauntless_crosshair_bar_enabled()
	local save_manager = Managers.save
	local account_data = save_manager and save_manager:account_data()
	local interface_settings = account_data and account_data.interface_settings
	local enabled = interface_settings and interface_settings.dauntless_ability_resource_crosshair_bar_enabled

	return enabled == nil or enabled
end

HudElementPlayerAbilityHandler.init = function (self, parent, draw_layer, start_scale)
	HudElementPlayerAbilityHandler.super.init(self, parent, draw_layer, start_scale, Definitions)

	self._parent = parent
	self._instance_data_tables = {}
	self._ability_resource_bar_instance_data_tables = {}
	self._slot_names_array = self:_setup_slot_name_list()
	self._num_slots = 0
	self._max_slots = #self._slot_names_array
	self._scan_delay = HudElementPlayerAbilityHandlerSettings.scan_delay
	self._scan_delay_duration = 0
	self._ability_resource_bar_crosshair_enabled = _dauntless_crosshair_bar_enabled()

	self:_register_event("event_update_dauntless_crosshair_bar_enabled", "event_update_dauntless_crosshair_bar_enabled")
end

HudElementPlayerAbilityHandler.event_update_dauntless_crosshair_bar_enabled = function (self, enabled)
	self._ability_resource_bar_crosshair_enabled = enabled
	self._scan_delay_duration = 0
end

HudElementPlayerAbilityHandler._setup_slot_name_list = function (self)
	local slot_names_array = {}
	local ui_scenegraph = self._ui_scenegraph

	for scenegraph_id, _ in pairs(ui_scenegraph) do
		if scenegraph_id ~= "screen" then
			slot_names_array[#slot_names_array + 1] = scenegraph_id
		end
	end

	return slot_names_array
end

HudElementPlayerAbilityHandler._player_scan = function (self, ui_renderer)
	local scale = ui_renderer.scale
	local draw_layer = self._draw_layer
	local parent = self._parent
	local player = parent:player()
	local instance_data_tables = self._instance_data_tables
	local num_slots = 0
	local should_show_ability_resource_bar = false
	local ability_resource_bar_instance_data_tables = self._ability_resource_bar_instance_data_tables
	local extensions = parent:player_extensions()
	local ability_extension = extensions.ability
	local equipped_abilities = ability_extension:equipped_abilities()
	local setup_settings_by_slot = HudElementPlayerAbilityHandlerSettings.setup_settings_by_slot
	local unit = player.player_unit
	local is_player_alive = ALIVE[unit]
	local force_alignment_update = false

	if is_player_alive then
		for ability_id, ability_settings in pairs(equipped_abilities) do
			local slot_id = ability_configuration[ability_id]

			should_show_ability_resource_bar = should_show_ability_resource_bar or ability_settings.show_ability_resource_bar

			local setup_settings = setup_settings_by_slot[slot_id]
			local has_scenegraph = setup_settings ~= nil
			local should_show = has_scenegraph

			should_show = should_show and (not setup_settings.requires_ability_settings_flag or ability_settings.show_in_ability_hud) and not ability_settings.hide_in_ability_hud

			if should_show then
				local hud_icon = ability_settings.hud_icon
				local hud_icon_ramp = ability_settings.hud_icon_ramp
				local hud_icon_mask = ability_settings.hud_icon_mask
				local hud_icon_frame = ability_settings.hud_icon_frame
				local hud_icon_frame_glow = ability_settings.hud_icon_frame_glow
				local hud_icon_frame_glow_spin = ability_settings.hud_icon_frame_glow_spin
				local ability_name = ability_settings.name
				local instance_data = instance_data_tables[ability_id]
				local name_differs = instance_data and instance_data.ability_name ~= ability_name

				if not instance_data then
					local can_add_abilities = num_slots < self._max_slots

					if can_add_abilities then
						force_alignment_update = true

						local definition_path = setup_settings.definition_path
						local data = {
							synced = true,
							ability_name = ability_name,
							player = player,
							scenegraph_id = slot_id,
							slot_id = slot_id,
							ability_id = ability_id,
							icon = hud_icon,
							icon_ramp = hud_icon_ramp,
							icon_mask = hud_icon_mask,
							frame = hud_icon_frame,
							frame_glow = hud_icon_frame_glow,
							frame_glow_spin = hud_icon_frame_glow_spin,
							definition_path = definition_path,
						}

						data.is_empty = ability_settings.show_empty_in_ability_hud
						instance_data_tables[ability_id] = data
						data.instance = HudElementPlayerAbility:new(parent, draw_layer, scale, data)
					end
				elseif not name_differs or instance_data_tables[ability_id].ability_name == ability_name then
					instance_data_tables[ability_id].synced = true
				end

				num_slots = num_slots + 1
			end
		end

		local use_ability_resource_crosshair_bar = self._ability_resource_bar_crosshair_enabled
		local current_resource_bar_data = ability_resource_bar_instance_data_tables.combat_ability
		local current_ability_resource_bar_style_changed = current_resource_bar_data and current_resource_bar_data.uses_crosshair_bar ~= use_ability_resource_crosshair_bar

		if current_ability_resource_bar_style_changed then
			current_resource_bar_data.instance:destroy(ui_renderer)

			ability_resource_bar_instance_data_tables.combat_ability = nil
			force_alignment_update = true
		end

		if should_show_ability_resource_bar and not ability_resource_bar_instance_data_tables.combat_ability then
			local data = {
				ability_type = "combat_ability",
				player = player,
				uses_crosshair_bar = use_ability_resource_crosshair_bar,
			}
			local resource_bar_class = use_ability_resource_crosshair_bar and HudElementPlayerAbilityResourceCrosshairBar or HudElementPlayerAbilityResourceBar

			data.instance = resource_bar_class:new(parent, draw_layer, scale, data)
			ability_resource_bar_instance_data_tables.combat_ability = data
			force_alignment_update = true
		elseif not should_show_ability_resource_bar and ability_resource_bar_instance_data_tables.combat_ability then
			local instance = ability_resource_bar_instance_data_tables.combat_ability.instance

			instance:destroy(ui_renderer)

			ability_resource_bar_instance_data_tables.combat_ability = nil
			force_alignment_update = true
		end

		local unit_data = extensions.unit_data
		local visual_loadout_extension = extensions.visual_loadout
		local item_slots = HudElementPlayerAbilityHandlerSettings.item_slots

		for i = 1, #item_slots do
			local slot_id = item_slots[i]
			local setup_settings = setup_settings_by_slot[slot_id]
			local has_scenegraph = setup_settings ~= nil

			if has_scenegraph then
				local inventory_component = unit_data:read_component("inventory")
				local weapon_name = inventory_component[slot_id]
				local weapon_template = weapon_name and visual_loadout_extension:weapon_template_from_slot(slot_id)

				if weapon_template then
					local hud_icon = weapon_template.hud_icon

					if not instance_data_tables[weapon_name] then
						local can_add_abilities = num_slots < self._max_slots

						if can_add_abilities then
							local definition_path = setup_settings.definition_path
							local data = {
								synced = true,
								player = player,
								scenegraph_id = slot_id,
								weapon_name = weapon_name,
								weapon_template = weapon_template,
								slot_id = slot_id,
								icon = hud_icon,
								definition_path = definition_path,
							}

							instance_data_tables[weapon_name] = data
							data.instance = HudElementPlayerSlotItemAbility:new(parent, draw_layer, scale, data)
						end
					else
						instance_data_tables[weapon_name].synced = true
					end

					num_slots = num_slots + 1
				end
			end
		end
	end

	local ability_removed = false

	for id, data in pairs(instance_data_tables) do
		if not data.synced then
			local instance = data.instance

			instance:destroy(ui_renderer)

			instance_data_tables[id] = nil
			ability_removed = true
			force_alignment_update = true
		else
			data.synced = false
		end
	end

	if ability_removed then
		self:_on_abilities_removed()
	end

	self:_update_ability_count(num_slots, force_alignment_update)
end

HudElementPlayerAbilityHandler._on_abilities_removed = function (self)
	return
end

HudElementPlayerAbilityHandler._update_ability_count = function (self, new_ability_count, force_alignment_update)
	if new_ability_count ~= self._num_slots or force_alignment_update then
		self._num_slots = new_ability_count

		self:_align_abilities()
	end
end

HudElementPlayerAbilityHandler.set_scenegraph_position = function (self, scenegraph_id, x, y, z, horizontal_alignment, vertical_alignment)
	HudElementPlayerAbilityHandler.super.set_scenegraph_position(self, scenegraph_id, x, y, z, horizontal_alignment, vertical_alignment)

	local instance_data_tables = self._instance_data_tables

	for _, data in pairs(instance_data_tables) do
		if data.scenegraph_id == scenegraph_id then
			local instance = data.instance

			instance:set_scenegraph_position("slot", x, y, z, horizontal_alignment, vertical_alignment)
		end
	end
end

HudElementPlayerAbilityHandler._is_showing_bottom_resource_bar = function (self)
	local resource_bar_data = self._ability_resource_bar_instance_data_tables.combat_ability

	return resource_bar_data ~= nil and not resource_bar_data.uses_crosshair_bar
end

HudElementPlayerAbilityHandler._align_abilities_under_resource_bar = function (self)
	local ui_scenegraph = self._ui_scenegraph
	local sorted_data = {}

	for _, data in pairs(self._instance_data_tables) do
		sorted_data[#sorted_data + 1] = data
	end

	table.sort(sorted_data, function (a, b)
		return ui_scenegraph[a.scenegraph_id].position[1] < ui_scenegraph[b.scenegraph_id].position[1]
	end)

	local bar_center_x = HudElementAbilityResourceBarSettings.position_offset[1] - HudElementAbilityResourceBarSettings.area_size[1] * 0.5
	local spacing = HudElementPlayerAbilityHandlerSettings.resource_bar_ability_spacing
	local num_abilities = #sorted_data

	for i = 1, num_abilities do
		local data = sorted_data[i]
		local scenegraph_settings = ui_scenegraph[data.scenegraph_id]
		local slot_width = scenegraph_settings.size[1]
		local center_x = bar_center_x + (i - (num_abilities + 1) * 0.5) * spacing
		local x = center_x + slot_width * 0.5

		data.instance:set_scenegraph_position("slot", x, scenegraph_settings.position[2], nil, "right", scenegraph_settings.vertical_alignment)
	end
end

HudElementPlayerAbilityHandler._align_abilities = function (self)
	if self:_is_showing_bottom_resource_bar() then
		self:_align_abilities_under_resource_bar()

		return
	end

	local ui_scenegraph = self._ui_scenegraph
	local instance_data_tables = self._instance_data_tables

	for _, data in pairs(instance_data_tables) do
		local scenegraph_id = data.scenegraph_id
		local instance = data.instance
		local scenegraph_settings = ui_scenegraph[scenegraph_id]
		local position = scenegraph_settings.position
		local x = position[1]
		local y = position[2]
		local horizontal_alignment = scenegraph_settings.horizontal_alignment
		local vertical_alignment = scenegraph_settings.vertical_alignment

		instance:set_scenegraph_position("slot", x, y, nil, horizontal_alignment, vertical_alignment)
	end
end

HudElementPlayerAbilityHandler.destroy = function (self, ui_renderer)
	local instance_data_tables = self._instance_data_tables

	for _, data in pairs(instance_data_tables) do
		local instance = data.instance

		instance:destroy(ui_renderer)
	end

	local ability_resource_bar_instance_data_tables = self._ability_resource_bar_instance_data_tables

	for _, data in pairs(ability_resource_bar_instance_data_tables) do
		local instance = data.instance

		instance:destroy(ui_renderer)
	end

	self._instance_data_tables = nil
	self._ability_resource_bar_instance_data_tables = nil

	HudElementPlayerAbilityHandler.super.destroy(self, ui_renderer)
end

HudElementPlayerAbilityHandler.set_visible = function (self, visible, ui_renderer, use_retained_mode)
	HudElementPlayerAbilityHandler.super.set_visible(self, visible, ui_renderer, use_retained_mode)

	for _, data in pairs(self._instance_data_tables) do
		local instance = data.instance

		if instance.set_visible then
			instance:set_visible(visible, ui_renderer, use_retained_mode)
		end
	end

	for id, data in pairs(self._ability_resource_bar_instance_data_tables) do
		local instance = data.instance

		if instance.set_visible then
			instance:set_visible(visible, ui_renderer, use_retained_mode)
		end
	end
end

HudElementPlayerAbilityHandler.on_resolution_modified = function (self)
	HudElementPlayerAbilityHandler.super.on_resolution_modified(self)

	for _, data in pairs(self._instance_data_tables) do
		local instance = data.instance

		instance:on_resolution_modified()
	end

	for id, data in pairs(self._ability_resource_bar_instance_data_tables) do
		local instance = data.instance

		instance:on_resolution_modified()
	end
end

HudElementPlayerAbilityHandler.update = function (self, dt, t, ui_renderer, render_settings, input_service)
	HudElementPlayerAbilityHandler.super.update(self, dt, t, ui_renderer, render_settings, input_service)

	if self._scan_delay_duration > 0 then
		self._scan_delay_duration = self._scan_delay_duration - dt
	else
		self:_player_scan(ui_renderer)

		self._scan_delay_duration = self._scan_delay
	end

	local instance_data_tables = self._instance_data_tables

	for id, data in pairs(instance_data_tables) do
		local instance = data.instance

		instance:update(dt, t, ui_renderer, render_settings, input_service)
	end

	for id, data in pairs(self._ability_resource_bar_instance_data_tables) do
		local instance = data.instance

		instance:update(dt, t, ui_renderer, render_settings, input_service)
	end
end

HudElementPlayerAbilityHandler.draw = function (self, dt, t, ui_renderer, render_settings, input_service)
	HudElementPlayerAbilityHandler.super.draw(self, dt, t, ui_renderer, render_settings, input_service)

	for _, data in pairs(self._instance_data_tables) do
		local instance = data.instance

		instance:draw(dt, t, ui_renderer, render_settings, input_service)
	end

	for id, data in pairs(self._ability_resource_bar_instance_data_tables) do
		local instance = data.instance

		instance:draw(dt, t, ui_renderer, render_settings, input_service)
	end
end

return HudElementPlayerAbilityHandler
