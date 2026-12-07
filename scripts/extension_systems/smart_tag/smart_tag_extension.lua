-- chunkname: @scripts/extension_systems/smart_tag/smart_tag_extension.lua

local BuffSettings = require("scripts/settings/buff/buff_settings")
local DoubleTagSettings = require("scripts/settings/smart_tag/double_tag_settings")
local SmartTag = require("scripts/extension_systems/smart_tag/smart_tag")
local SmartTagSettings = require("scripts/settings/smart_tag/smart_tag_settings")
local buff_keywords = BuffSettings.keywords
local smart_tag_templates = SmartTagSettings.templates
local SmartTagExtension = class("SmartTagExtension")

SmartTagExtension.init = function (self, extension_init_context, unit, extension_init_data, ...)
	self._unit = unit
	self._is_server = extension_init_context.is_server

	local target_type = extension_init_data.target_type

	if target_type then
		self._target_type = target_type

		Unit.set_data(unit, "smart_tag_target_type", target_type)

		self._target_actor = Unit.actor(unit, "smart_tagging")
		self._auto_tag_on_spawn = extension_init_data.auto_tag_on_spawn
		self._origin_player = extension_init_data.origin_player
	end

	self._owned_tag_ids = {}
	self._tag_ids = {}
	self._display_name = nil
	self._replied_tag_ids = {}
end

SmartTagExtension.setup_from_component = function (self, target_type)
	if target_type then
		self._target_type = target_type

		Unit.set_data(self._unit, "smart_tag_target_type", target_type)

		self._target_actor = Unit.actor(self._unit, "smart_tagging")
	end
end

SmartTagExtension.destroy = function (self)
	self._unit = nil
	self._owned_tag_ids = nil
	self._tag_ids = nil
	self._replied_tag_ids = nil
end

SmartTagExtension.extensions_ready = function (self, world, unit)
	if self._target_type then
		self:_setup_display_name(unit)
	end
end

SmartTagExtension.game_object_initialized = function (self, session, object_id)
	if self._is_server and self._auto_tag_on_spawn then
		self:_set_tag_on_spawn()
	end
end

SmartTagExtension._set_tag_on_spawn = function (self)
	local player = self._origin_player
	local player_unit = player and player.player_unit
	local tagger_unit = ALIVE[player_unit] and player_unit
	local tag_template = self:contextual_tag_template(tagger_unit)

	if tag_template then
		local target_unit = self._unit
		local target_location
		local smart_tag_system = Managers.state.extension:system("smart_tag_system")

		smart_tag_system:set_tag(tag_template.name, tagger_unit, target_unit, target_location)
	end
end

local NON_BREED_TARGET_TYPES = {
	hack = true,
	health_station = true,
	medical_crate_deployable = true,
	pickup = true,
}
local BREED_TARGET_TYPES = {
	breed = true,
}

SmartTagExtension._setup_display_name = function (self, unit)
	local target_type = self._target_type

	if NON_BREED_TARGET_TYPES[target_type] then
		local interactee_extension = ScriptUnit.has_extension(unit, "interactee_system")

		if interactee_extension then
			self._display_name = interactee_extension:description()
		end
	elseif BREED_TARGET_TYPES[target_type] then
		local unit_data_extension = ScriptUnit.extension(unit, "unit_data_system")
		local breed = unit_data_extension:breed()

		self._breed = breed
		self._display_name = breed.display_name
	end
end

SmartTagExtension.can_tag = function (self, tagger_unit, is_double_tag)
	local template_name = self:_contextual_tag_template_name(tagger_unit, is_double_tag)

	return template_name ~= nil
end

SmartTagExtension.contextual_tag_template = function (self, tagger_unit, is_double_tag)
	local template_name = self:_contextual_tag_template_name(tagger_unit, is_double_tag)
	local template = template_name and smart_tag_templates[template_name]

	return template
end

local _pickup_name_to_tag_template_name = {
	ammo_cache_deployable = "deployed_ammo_cache_over_here",
	ammo_cache_pocketable = "pocketable_ammo_cache_over_here",
	battery_01_luggable = "luggable_battery_over_here",
	battery_02_luggable = "luggable_battery_over_here",
	communications_hack_device = "side_mission_communication_device_over_here",
	consumable = "side_mission_consumable_over_here",
	container_01_luggable = "luggable_container_over_here",
	container_02_luggable = "luggable_container_over_here",
	container_03_luggable = "luggable_container_over_here",
	control_rod_01_luggable = "luggable_control_rod_over_here",
	expedition_currency_small_tier_1 = "expeditions_salvage_pickup_over_here",
	expedition_currency_small_tier_2 = "expeditions_salvage_pickup_over_here",
	expedition_deployable_force_field_pocketable_pickup = "expedition_expedition_deployable_force_field_pocketable_pickup_over_here",
	expedition_explosive_luggable_01 = "expedition_expedition_explosive_luggable_01_over_here",
	expedition_grenade_airstrike_pocketable = "expedition_expedition_grenade_airstrike_pocketable_over_here",
	expedition_grenade_artillery_strike_pocketable = "expedition_expedition_grenade_artillery_strike_pocketable_over_here",
	expedition_grenade_big_pocketable = "expedition_expedition_grenade_big_pocketable_over_here",
	expedition_grenade_valkyrie_hover_pocketable = "expedition_expedition_grenade_valkyrie_hover_pocketable_over_here",
	expedition_loot_heavy_tier_1 = "expeditions_loot_pickup_over_here",
	expedition_loot_heavy_tier_2 = "expeditions_loot_pickup_over_here",
	expedition_loot_heavy_tier_3 = "expeditions_loot_pickup_over_here",
	expedition_loot_small_tier_1 = "expeditions_loot_pickup_over_here",
	expedition_loot_small_tier_2 = "expeditions_loot_pickup_over_here",
	expedition_loot_small_tier_3 = "expeditions_loot_pickup_over_here",
	expedition_time_syringe_timed = "expedition_expedition_time_syringe_timed_over_here",
	grimoire = "side_mission_grimoire_over_here",
	large_ammunition_crate = "expedition_large_ammunition_crate_over_here",
	large_clip = "large_clip_over_here",
	large_metal = "large_metal_pickup_over_here",
	large_platinum = "large_platinum_pickup_over_here",
	live_event_leftover_01_pickup_large = "event_pickup_over_here",
	live_event_leftover_01_pickup_medium = "event_pickup_over_here",
	live_event_leftover_01_pickup_small = "event_pickup_over_here",
	medical_crate_deployable = "deployed_medical_crate_over_here",
	medical_crate_pocketable = "pocketable_medical_crate_over_here",
	motion_detection_mine_explosive_pocketable_pickup = "expedition_motion_detection_mine_explosive_pocketable_pickup_over_here",
	motion_detection_mine_fire_pocketable = "expedition_motion_detection_mine_fire_pocketable_over_here",
	motion_detection_mine_shock_pocketable = "expedition_motion_detection_mine_shock_pocketable_over_here",
	skulls_01_pickup = "event_pickup_over_here",
	small_clip = "small_clip_over_here",
	small_grenade = "small_grenade_over_here",
	small_metal = "small_metal_pickup_over_here",
	small_platinum = "small_platinum_pickup_over_here",
	syringe_ability_boost_pocketable = "syringe_ability_boost_over_here",
	syringe_corruption_pocketable = "syringe_corruption_over_here",
	syringe_power_boost_pocketable = "syringe_power_boost_over_here",
	syringe_speed_boost_pocketable = "syringe_speed_boost_over_here",
	tome = "side_mission_tome_over_here",
}

SmartTagExtension._contextual_tag_template_name = function (self, tagger_unit, is_double_tag)
	local target_type = self._target_type

	if not target_type then
		return nil
	end

	local unit = self._unit

	if tagger_unit == unit then
		return nil
	end

	local is_valid, _ = SmartTag.validate_target_unit(unit)

	if not is_valid then
		return nil
	end

	if is_double_tag then
		local double_tag_template_name = self:_double_tag_template_name(tagger_unit)

		if double_tag_template_name then
			return double_tag_template_name
		end
	end

	if target_type == "pickup" then
		local pickup_name = Unit.get_data(unit, "pickup_type")
		local template_name = _pickup_name_to_tag_template_name[pickup_name]

		if template_name then
			return template_name
		end
	elseif target_type == "medical_crate_deployable" then
		return "deployed_medical_crate_over_here"
	elseif target_type == "breed" then
		local side_system = Managers.state.extension:system("side_system")

		if side_system:is_enemy(tagger_unit, unit) then
			local buff_extension = ScriptUnit.has_extension(tagger_unit, "buff_system")
			local veteran_tag = buff_extension and buff_extension:has_keyword(buff_keywords.veteran_tag)

			if veteran_tag then
				return "enemy_over_here_veteran"
			end

			return "enemy_over_here"
		else
			return nil
		end
	elseif target_type == "health_station" then
		local health_station_extension = ScriptUnit.extension(unit, "health_station_system")
		local has_battery = health_station_extension:battery_in_slot()

		if has_battery then
			return "health_station_over_here"
		else
			return "health_station_without_battery_over_here"
		end
	elseif target_type == "hack" then
		return "hacking_over_here"
	elseif target_type == "live_event_objective" then
		return "live_event_objective_over_here"
	elseif target_type == "live_event_interest_point" then
		return "live_event_objective_over_here"
	end
end

SmartTagExtension._double_tag_template_name = function (self, tagger_unit)
	local target_type = self._target_type
	local unit = self._unit

	if target_type == "breed" then
		local side_system = Managers.state.extension:system("side_system")

		if not side_system:is_enemy(tagger_unit, unit) then
			return nil
		end
	end

	local unit_data_extension = ScriptUnit.has_extension(tagger_unit, "unit_data_system")
	local archetype_name = unit_data_extension and unit_data_extension:archetype_name()
	local double_tag_settings = archetype_name and DoubleTagSettings[archetype_name]

	if not double_tag_settings then
		return nil
	end

	return double_tag_settings.resolve(tagger_unit, unit, target_type)
end

SmartTagExtension.register_owned_tag = function (self, tag_id)
	local owned_tag_ids = self._owned_tag_ids

	owned_tag_ids[#owned_tag_ids + 1] = tag_id
end

SmartTagExtension.unregister_owned_tag = function (self, tag_id)
	local owned_tag_ids = self._owned_tag_ids
	local remove_index = table.index_of(owned_tag_ids, tag_id)

	table.remove(owned_tag_ids, remove_index)
end

SmartTagExtension.owned_tag_ids = function (self)
	return self._owned_tag_ids
end

SmartTagExtension.register_tag = function (self, tag_id)
	local tag_ids = self._tag_ids

	if not self:can_add_tag() then
		return false
	end

	tag_ids[#tag_ids + 1] = tag_id
end

SmartTagExtension.unregister_tag = function (self, tag_id)
	local tag_ids = self._tag_ids
	local remove_index = table.index_of(tag_ids, tag_id)

	table.remove(tag_ids, remove_index)
end

SmartTagExtension.tag_ids = function (self)
	return self._tag_ids
end

SmartTagExtension.display_name = function (self, tagger_unit)
	if self._display_name then
		return self._display_name
	end

	local template = self:contextual_tag_template(tagger_unit)

	return template and template.display_name or "n/a"
end

SmartTagExtension.register_reply = function (self, tag_id)
	self._replied_tag_ids[tag_id] = true
end

SmartTagExtension.unregister_reply = function (self, tag_id)
	self._replied_tag_ids[tag_id] = nil
end

SmartTagExtension.replied_tag_ids = function (self)
	return self._replied_tag_ids
end

SmartTagExtension.target_actor = function (self)
	return self._target_actor
end

SmartTagExtension.max_number_of_tags = function (self, target_type)
	local config = SmartTagSettings.max_number_of_tags
	local default = config and config.default or 1

	if target_type == "breed" then
		return config and config.breed or default
	end

	return default
end

SmartTagExtension.can_add_tag = function (self)
	local tag_ids = self._tag_ids
	local max_number_of_tags = self:max_number_of_tags(self._target_type)

	if max_number_of_tags <= #tag_ids then
		return false
	end

	return true
end

return SmartTagExtension
