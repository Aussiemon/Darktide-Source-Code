-- chunkname: @scripts/extension_systems/cutscene_character/cutscene_character_extension.lua

local Breeds = require("scripts/settings/breed/breeds")
local CinematicSceneSettings = require("scripts/settings/cinematic_scene/cinematic_scene_settings")
local CinematicSceneTemplates = require("scripts/settings/cinematic_scene/cinematic_scene_templates")
local CutsceneCharacterExtensionInterface = require("scripts/extension_systems/cutscene_character/cutscene_character_extension_interface")
local MasterItems = require("scripts/backend/master_items")
local UiProfileSpawner = require("scripts/managers/ui/ui_profile_spawner")
local UiUnitSpawner = require("scripts/managers/ui/ui_unit_spawner")
local WeaponTemplate = require("scripts/utilities/weapon/weapon_template")
local WeaponTemplates = require("scripts/settings/equipment/weapon_templates/weapon_templates")
local CutsceneCharacterExtension = class("CutsceneCharacterExtension")
local STATE_MACHINE_TYPES = {
	inventory = 1,
	none = 0,
	weapon = 2,
}

CutsceneCharacterExtension.init = function (self, extension_init_context, unit, extension_init_data, ...)
	self._extension_manager = extension_init_context.extension_manager
	self._unit = unit
	self._is_server = extension_init_context.is_server
	self._cinematic_name = CinematicSceneSettings.CINEMATIC_NAMES.none
	self._character_type = "none"
	self._companion_inclusion_setting = "any"
	self._player_unique_id = nil
	self._prop_items = {}
	self._equip_slot_on_loadout_assign = ""

	local mission_manager = Managers.state.mission
	local mission_template = mission_manager and mission_manager:mission()

	self._mission_template = mission_template
	self._is_loading_profile = false
	self._activate_post_spawn_weapon_specific_walk_animation = false
	self._activate_post_spawn_inventory_specific_walk_animation = false

	local world = extension_init_context.world
	local unit_spawner = UiUnitSpawner:new(world)
	local level_unit_id = Unit.id_string(unit)
	local camera
	local force_highest_lod_step = true

	self._profile_spawner = UiProfileSpawner:new("CutsceneCharacterExtension_" .. level_unit_id, world, camera, unit_spawner, force_highest_lod_step, mission_template)
	self._inventory_animation_event = nil
	self._weapon_animation_event = nil
	self._current_state_machine_type = STATE_MACHINE_TYPES.none
end

CutsceneCharacterExtension.destroy = function (self)
	self._profile_spawner:destroy()

	local cutscene_character_system = self._extension_manager:system("cutscene_character_system")

	cutscene_character_system:unregister_cutscene_character(self)
end

CutsceneCharacterExtension.setup_from_component = function (self, cinematic_name, character_type, body_size, prop_items, slot, inventory_animation_event, equip_slot_on_loadout_assign, companion_inclusion_setting)
	self._cinematic_name = cinematic_name
	self._character_type = character_type
	self._body_size = body_size
	self._companion_inclusion_setting = companion_inclusion_setting
	self._prop_items = prop_items
	self._slot = slot
	self._equip_slot_on_loadout_assign = equip_slot_on_loadout_assign

	if cinematic_name ~= "none" and self:_check_valid_animation(cinematic_name, inventory_animation_event, STATE_MACHINE_TYPES.inventory) then
		self._inventory_animation_event = inventory_animation_event
	end

	local cutscene_character_system = self._extension_manager:system("cutscene_character_system")

	cutscene_character_system:register_cutscene_character(self)
end

CutsceneCharacterExtension.update = function (self, unit, dt, t)
	self._profile_spawner:update(dt, t)

	if self._is_loading_profile then
		local bypass_check_streaming = true

		if self._profile_spawner:spawned(bypass_check_streaming) then
			self._is_loading_profile = false

			if self._activate_post_spawn_weapon_specific_walk_animation then
				self:_start_weapon_specific_walk_animation()

				self._activate_post_spawn_weapon_specific_walk_animation = false
			end

			if self._activate_post_spawn_inventory_specific_walk_animation then
				self:_start_inventory_specific_walk_animation()

				self._activate_post_spawn_inventory_specific_walk_animation = false
			end
		end
	end
end

CutsceneCharacterExtension.cinematic_name = function (self)
	return self._cinematic_name
end

CutsceneCharacterExtension.character_type = function (self)
	return self._character_type
end

CutsceneCharacterExtension.player_profile = function (self)
	return self._profile
end

CutsceneCharacterExtension.body_size = function (self)
	return self._body_size
end

CutsceneCharacterExtension.companion_inclusion_setting = function (self)
	return self._companion_inclusion_setting
end

CutsceneCharacterExtension.slot = function (self)
	return self._slot
end

CutsceneCharacterExtension._check_valid_animation = function (self, cinematic_name, animation_event, animation_type)
	if not animation_event or animation_event == "none" then
		return false
	end

	local available_animation_events
	local cinematic_template = CinematicSceneTemplates[cinematic_name]

	if animation_type == STATE_MACHINE_TYPES.inventory then
		available_animation_events = cinematic_template.available_inventory_animation_events
	elseif animation_type == STATE_MACHINE_TYPES.weapon then
		available_animation_events = cinematic_template.available_weapon_animation_events
	end

	local valid_animation = table.contains(available_animation_events, animation_event)

	return valid_animation
end

local NUM_CPT_PER_UNIT = 1

local function _validate_component_amount(unit, components, component_name)
	if table.size(components) ~= NUM_CPT_PER_UNIT then
		Log.warning("[CutsceneCharacterExtension]", "Incorrect amount(%d/%d) of ScriptComponent(%q) for Unit(%q. %q)", table.size(components), NUM_CPT_PER_UNIT, component_name, unit, Unit.id_string(unit))

		return false
	end

	return true
end

CutsceneCharacterExtension._clear_loadout = function (self)
	local extension_manager = self._extension_manager
	local player_character_unit = self._unit
	local component_system = extension_manager:system("component_system")
	local player_customization_components = component_system:get_components(player_character_unit, "PlayerCustomization")

	self._equipped_weapon = nil

	if _validate_component_amount(player_character_unit, player_customization_components, "PlayerCustomization") then
		local player_customization_component = player_customization_components[1]

		player_customization_component:unspawn_items()
	end
end

CutsceneCharacterExtension.has_player_assigned = function (self)
	return self._player_unique_id ~= nil or self._profile_spawner:loading()
end

CutsceneCharacterExtension.assign_player_loadout = function (self, player_unique_id, items, cutscene_companion_extension)
	local cinematic_name = self._cinematic_name
	local cinematic_template = CinematicSceneTemplates[cinematic_name]
	local ignored_slots = cinematic_template.ignored_slots
	local equip_slot = self._equip_slot_on_loadout_assign
	local ignore_wield_on_assigned = equip_slot == ""

	for ii = 1, #ignored_slots do
		local ignored_slot_name = ignored_slots[ii]

		self._profile_spawner:ignore_slot(ignored_slot_name)

		if equip_slot ~= "" and ignored_slot_name == equip_slot then
			ignore_wield_on_assigned = true
		end
	end

	if equip_slot ~= "" and not ignore_wield_on_assigned then
		self._profile_spawner:wield_slot(equip_slot)
	end

	local companion_unit

	if cutscene_companion_extension then
		companion_unit = cutscene_companion_extension:unit()

		cutscene_companion_extension:assign_player_unique_id(player_unique_id)

		self._cutscene_companion_extension = cutscene_companion_extension
	end

	local profile_spawner_companion_data = {
		attach_to_character = false,
		optional_unit_3p = companion_unit,
		ignore = cutscene_companion_extension == nil,
	}
	local profile = Managers.player:player_from_unique_id(player_unique_id):profile()
	local unit = self._unit
	local position = Unit.world_position(unit, 1)
	local rotation = Unit.world_rotation(unit, 1)
	local scale = Unit.world_scale(unit, 1)
	local animation_event, face_animation_event
	local force_highest_mip = true
	local disable_hair_state_machine = false
	local state_machine
	local ignore_state_machine = true
	local mission_template = self._mission_template
	local face_state_machine_key = mission_template and mission_template.face_state_machine_key

	if cinematic_name == CinematicSceneSettings.CINEMATIC_NAMES.intro_abc then
		local loadout = profile.loadout

		if loadout then
			for slot_name, item in pairs(loadout) do
				if item and item.ignore_item_on_mission_intro then
					self._profile_spawner:ignore_slot(slot_name)
				end
			end
		end
	end

	self._profile = profile

	self._profile_spawner:spawn_profile(profile, position, rotation, scale, state_machine, animation_event, face_state_machine_key, face_animation_event, force_highest_mip, disable_hair_state_machine, unit, ignore_state_machine, profile_spawner_companion_data)
	self:_load_props()

	self._player_unique_id = player_unique_id
	self._is_loading_profile = true
end

local _prop_items_temp = {}

CutsceneCharacterExtension._load_props = function (self)
	table.clear(_prop_items_temp)

	local prop_item_names = self._prop_items
	local item_definitions = MasterItems.get_cached()

	for ii = 1, #prop_item_names do
		local item_name = prop_item_names[ii]

		_prop_items_temp[ii] = rawget(item_definitions, item_name)
	end

	local extension_manager = self._extension_manager
	local component_system = extension_manager:system("component_system")
	local player_character_unit = self._unit
	local player_customization_components = component_system:get_components(player_character_unit, "PlayerCustomization")

	if _validate_component_amount(player_character_unit, player_customization_components, "PlayerCustomization") then
		local player_customization_component = player_customization_components[1]
		local mission_manager = Managers.state.mission
		local mission_template = mission_manager and mission_manager:mission()

		player_customization_component:spawn_items(_prop_items_temp, mission_template)
	end
end

CutsceneCharacterExtension.unassign_player_loadout = function (self)
	if self._current_state_machine_type ~= STATE_MACHINE_TYPES.none then
		local unit = self._unit

		Unit.disable_animation_state_machine(unit)

		self._current_state_machine_type = STATE_MACHINE_TYPES.none
	end

	self:_clear_loadout()
	self._profile_spawner:reset()

	self._player_unique_id = nil
	self._cutscene_companion_extension = nil
end

CutsceneCharacterExtension.set_equipped_weapon = function (self, weapon)
	self._equipped_weapon = weapon
end

CutsceneCharacterExtension.wield_slot = function (self, slot_name)
	self._profile_spawner:wield_slot(slot_name)
end

CutsceneCharacterExtension.wield_slot_set_visibility = function (self, state)
	if self._profile_spawner._character_spawn_data ~= nil then
		local slot = self._profile_spawner._character_spawn_data.wielded_slot

		slot.wants_hidden_by_gameplay_1p = not state
		slot.wants_hidden_by_gameplay_3p = not state

		self._profile_spawner:_update_items_visibility()
	end
end

CutsceneCharacterExtension.set_visibility = function (self, state)
	self._profile_spawner:set_visibility(state)
end

CutsceneCharacterExtension.set_weapon_animation_event = function (self, animation_event)
	if not self._equipped_weapon then
		return
	end

	if self:_check_valid_animation(self._cinematic_name, animation_event, STATE_MACHINE_TYPES.weapon) then
		self._weapon_animation_event = animation_event
	end
end

CutsceneCharacterExtension.start_weapon_specific_walk_animation = function (self)
	if self._weapon_animation_event and self:has_player_assigned() then
		local bypass_check_streaming = true

		if self._profile_spawner:spawned(bypass_check_streaming) then
			self:_start_weapon_specific_walk_animation()

			self._activate_post_spawn_weapon_specific_walk_animation = false
		else
			self._activate_post_spawn_weapon_specific_walk_animation = true
		end
	end
end

CutsceneCharacterExtension._start_weapon_specific_walk_animation = function (self)
	if self._cutscene_companion_extension then
		self._cutscene_companion_extension:trigger_walk_animation_event()
	end

	local unit = self._unit

	if self._current_state_machine_type ~= STATE_MACHINE_TYPES.weapon then
		local weapon_template = WeaponTemplates[self._equipped_weapon.weapon_template]
		local breed_name = self._profile.archetype.breed
		local state_machine_3p, _, initialization_variables_or_nil = WeaponTemplate.state_machines(weapon_template, breed_name)

		Unit.set_animation_state_machine(unit, state_machine_3p)

		if initialization_variables_or_nil then
			for variable_name, value in pairs(initialization_variables_or_nil) do
				local variable_id = Unit.animation_find_variable(unit, variable_name)

				if variable_id then
					value = type(value) == "function" and value(unit) or value

					Unit.animation_set_variable(unit, variable_id, value)
				end
			end
		end

		self._current_state_machine_type = STATE_MACHINE_TYPES.weapon
	end

	local anim_event = self._weapon_animation_event

	if Unit.has_animation_event(unit, anim_event) then
		Unit.animation_event(unit, anim_event)
	end
end

CutsceneCharacterExtension.start_inventory_specific_walk_animation = function (self)
	if not self._inventory_animation_event or not self:has_player_assigned() then
		return
	end

	local bypass_check_streaming = true

	if self._profile_spawner:spawned(bypass_check_streaming) then
		self:_start_inventory_specific_walk_animation()

		self._activate_post_spawn_inventory_specific_walk_animation = false
	else
		self._activate_post_spawn_inventory_specific_walk_animation = true
	end
end

CutsceneCharacterExtension._start_inventory_specific_walk_animation = function (self)
	local unit = self._unit

	if self._current_state_machine_type ~= STATE_MACHINE_TYPES.inventory then
		local archetype = self._profile.archetype
		local inventory_state_machine = archetype.inventory_state_machine

		Unit.set_animation_state_machine(unit, inventory_state_machine)
		Unit.enable_animation_state_machine(unit)
		Unit.animation_event(unit, self._equipped_weapon.inventory_animation_event)

		self._current_state_machine_type = STATE_MACHINE_TYPES.inventory
	end

	if self._inventory_animation_event ~= "unready_idle" then
		Unit.animation_event(unit, self._inventory_animation_event)
	end
end

CutsceneCharacterExtension.unit_3p_from_slot = function (self, slot_id)
	return self._profile_spawner:unit_3p_from_slot(slot_id)
end

implements(CutsceneCharacterExtension, CutsceneCharacterExtensionInterface)

return CutsceneCharacterExtension
