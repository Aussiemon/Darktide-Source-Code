-- chunkname: @scripts/extension_systems/weapon/actions/action_shoot_beam.lua

require("scripts/extension_systems/weapon/actions/action_shoot")

local AttackSettings = require("scripts/settings/damage/attack_settings")
local Breed = require("scripts/utilities/breed")
local DamageProfile = require("scripts/utilities/attack/damage_profile")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local HazardProp = require("scripts/utilities/level_props/hazard_prop")
local Health = require("scripts/utilities/health")
local HitScan = require("scripts/utilities/attack/hit_scan")
local HitZone = require("scripts/utilities/attack/hit_zone")
local MinionDeath = require("scripts/utilities/minion_death")
local RangedAction = require("scripts/utilities/action/ranged_action")
local Suppression = require("scripts/utilities/attack/suppression")
local attack_results = AttackSettings.attack_results
local damage_types = DamageSettings.damage_types
local DEFAULT_DAMAGE_TYPE = damage_types.burning
local DEFAULT_LENGTH = 25
local _debuffed_units_temp = {}
local _on_kill_debuffed_units_temp = {}
local _suppressed_units_temp = {}
local ActionShootBeam = class("ActionShootBeam", "ActionShoot")

ActionShootBeam.init = function (self, action_context, action_params, action_settings)
	ActionShootBeam.super.init(self, action_context, action_params, action_settings)

	local unit_data_extension = action_context.unit_data_extension

	self._action_module_position_finder_component = unit_data_extension:write_component("action_module_position_finder")

	local side_system = Managers.state.extension:system("side_system")

	self._side_system = side_system
end

ActionShootBeam.start = function (self, action_settings, t, time_scale, action_start_params)
	ActionShootBeam.super.start(self, action_settings, t, time_scale, action_start_params)
	table.clear(_debuffed_units_temp)
	table.clear(_on_kill_debuffed_units_temp)
	table.clear(_suppressed_units_temp)
end

ActionShootBeam._shoot = function (self, dt, t, position, rotation, power_level, charge_level, fire_config)
	self:_do_sphere_sweeps(position, rotation, power_level, charge_level, dt, t)
end

local function _sphere_sweep(physics_world, position, direction, max_range, rewind_ms, radius)
	local hits = HitScan.sphere_sweep(physics_world, position, direction, max_range, "both", "filter_player_character_shooting_raycast", rewind_ms, radius)

	return hits
end

ActionShootBeam._do_sphere_sweeps = function (self, position, rotation, power_level, charge_level, dt, t)
	local action_settings = self._action_settings
	local fire_config = action_settings.fire_configuration
	local beam_template = fire_config.beam_template
	local max_range = beam_template.range or DEFAULT_LENGTH
	local direction = Quaternion.forward(rotation)
	local player = self._player
	local player_unit = self._player_unit
	local is_server = self._is_server
	local is_local_unit = self._is_local_unit
	local physics_world = self._physics_world
	local side_system = self._side_system
	local damage_settings = beam_template.damage
	local main_beam = damage_settings.impact
	local proximity_beam = damage_settings.proximity
	local rewind_ms = self:_rewind_ms(is_local_unit, player, position, direction, max_range)
	local main_beam_hits = _sphere_sweep(physics_world, position, direction, max_range, rewind_ms, main_beam.radius)
	local stop, stop_position, stop_normal, hit_distance
	local num_main_beam_hits = main_beam_hits and #main_beam_hits or 0

	if main_beam_hits and num_main_beam_hits > 0 then
		for ii = 1, num_main_beam_hits do
			local hit = main_beam_hits[ii]

			stop, stop_position, stop_normal, hit_distance = self:_process_main_hit(dt, t, main_beam, hit, player_unit, direction, side_system, power_level, charge_level, is_server)

			if stop then
				break
			end
		end
	end

	local damage_profile = main_beam.damage_profile
	local closest_hit_distance = stop and hit_distance or math.huge

	self:_set_target_distance_animation_variable(closest_hit_distance, damage_profile)

	local position_finder_component = self._action_module_position_finder_component

	if stop then
		position_finder_component.very_low_precision_position = stop_position
		position_finder_component.position_valid = true
	else
		position_finder_component.position_valid = false
	end

	if proximity_beam then
		local proximity_hits = _sphere_sweep(physics_world, position, direction, hit_distance or max_range, rewind_ms, proximity_beam.radius)
		local num_proximity_hits = proximity_hits and #proximity_hits or 0

		if proximity_hits and num_proximity_hits > 0 then
			for ii = 1, num_proximity_hits do
				local hit = proximity_hits[ii]

				self:_process_proximity_hit(dt, t, proximity_beam, hit, player_unit, is_server)
			end
		end
	end
end

local INDEX_POSITION = 1
local INDEX_DISTANCE = 2
local INDEX_NORMAL = 3
local INDEX_ACTOR = 4

ActionShootBeam._process_main_hit = function (self, dt, t, main_beam, hit, player_unit, direction, side_system, power_level, charge_level, is_server)
	local hit_position = hit.position or hit[INDEX_POSITION]
	local hit_actor = hit.actor or hit[INDEX_ACTOR]
	local hit_normal = hit.normal or hit[INDEX_NORMAL]
	local hit_distance = hit.distance or hit[INDEX_DISTANCE]
	local hit_unit = Actor.unit(hit_actor)
	local hit_zone_name_or_nil = HitZone.get_name(hit_unit, hit_actor)
	local hit_afro = hit_zone_name_or_nil == HitZone.hit_zone_names.afro
	local target_breed_or_nil = Breed.unit_breed_or_nil(hit_unit)
	local action_settings = self._action_settings
	local fire_configuration = action_settings.fire_configuration
	local damage_profile = main_beam.damage_profile
	local damage_type = fire_configuration.damage_type or DEFAULT_DAMAGE_TYPE
	local is_critical_strike = self._critical_strike_component.is_active

	if hit_afro then
		if is_server and not _suppressed_units_temp[hit_unit] and HEALTH_ALIVE[hit_unit] then
			Suppression.apply_suppression(hit_unit, player_unit, damage_profile, hit_position)

			_suppressed_units_temp[hit_unit] = true
		end

		return false
	end

	if hit_unit == player_unit then
		return false
	end

	if side_system:is_ally(player_unit, hit_unit) then
		return false
	end

	if Health.is_ragdolled(hit_unit) then
		MinionDeath.attack_ragdoll(hit_unit, direction, damage_profile, damage_type, hit_zone_name_or_nil, hit_position, player_unit, hit_actor, nil, is_critical_strike, true)

		return false
	end

	local is_damagable = Health.is_damagable(hit_unit)

	if not is_damagable then
		return true, hit_position, hit_normal, hit_distance
	end

	local target_is_hazard_prop, hazard_prop_is_active = HazardProp.status(hit_unit)
	local is_breed_with_hit_zone = target_breed_or_nil and hit_zone_name_or_nil
	local is_damagable_hazard_prop = target_is_hazard_prop and hazard_prop_is_active
	local should_deal_damage = target_is_hazard_prop and hazard_prop_is_active or not target_is_hazard_prop and is_breed_with_hit_zone or not target_breed_or_nil

	if should_deal_damage then
		self:_damage_target(dt, t, main_beam, damage_profile, damage_type, is_critical_strike, hit_unit, hit_actor, hit_position, direction, hit_normal, hit_distance, power_level, charge_level, is_server)

		local hit_zone_is_shield = hit_zone_name_or_nil == "shield"

		if hit_zone_is_shield then
			return false
		end

		return true, hit_position, hit_normal, hit_distance
	elseif target_is_hazard_prop then
		return true, hit_position, hit_normal, hit_distance
	end

	return false
end

ActionShootBeam._process_proximity_hit = function (self, dt, t, proximity_beam, hit, player_unit, is_server)
	local hit_actor = hit.actor or hit[INDEX_ACTOR]
	local hit_unit = Actor.unit(hit_actor)
	local hit_zone_name_or_nil = HitZone.get_name(hit_unit, hit_actor)
	local hit_afro = hit_zone_name_or_nil == HitZone.hit_zone_names.afro
	local buffs_to_add = proximity_beam.buffs_to_add

	if is_server and not hit_afro and not _debuffed_units_temp[hit_unit] then
		local target_buff_extension = ScriptUnit.has_extension(hit_unit, "buff_system")

		if buffs_to_add and target_buff_extension then
			for buff_name, num_stacks in pairs(buffs_to_add) do
				local start_time_with_offset = t + math.random() * 0.3

				target_buff_extension:add_internally_controlled_buff_with_stacks(buff_name, num_stacks, start_time_with_offset, "owner_unit", player_unit)

				_debuffed_units_temp[hit_unit] = true
			end
		end
	end
end

ActionShootBeam._is_unit_blocking = function (self, unit, player_pos, hit_zone_name_or_nil)
	local shield_extension = ScriptUnit.has_extension(unit, "shield_system")

	if shield_extension then
		return shield_extension:can_block_from_position(player_pos, hit_zone_name_or_nil)
	end
end

ActionShootBeam._damage_target = function (self, dt, t, main_beam, damage_profile, damage_type, is_critical_strike, hit_unit, hit_actor, hit_position, hit_direction, hit_normal, hit_distance, power_level, charge_level, is_server)
	local player_unit = self._player_unit
	local damage_profile_lerp_values = DamageProfile.lerp_values(damage_profile, player_unit)
	local hit_zone_name_or_nil = HitZone.get_name(hit_unit, hit_actor)
	local hit_charge
	local target_index = 1
	local penetrated = false
	local instakill = false
	local weapon_item = self._weapon.item
	local _, attack_result, _, _ = RangedAction.execute_attack(target_index, player_unit, hit_unit, hit_actor, hit_position, hit_distance, hit_direction, hit_normal, hit_zone_name_or_nil, damage_profile, damage_profile_lerp_values, power_level, hit_charge, penetrated, instakill, damage_type, is_critical_strike, weapon_item)

	if attack_result == attack_results.died then
		local buffs_to_add_on_kill = main_beam.buffs_to_add_on_kill

		if buffs_to_add_on_kill and is_server and not _on_kill_debuffed_units_temp[hit_unit] then
			local target_buff_extension = ScriptUnit.has_extension(hit_unit, "buff_system")

			if buffs_to_add_on_kill and target_buff_extension then
				for buff_name, num_stacks in pairs(buffs_to_add_on_kill) do
					target_buff_extension:add_internally_controlled_buff_with_stacks(buff_name, num_stacks, t, "owner_unit", player_unit)

					_on_kill_debuffed_units_temp[hit_unit] = true
				end
			end
		end
	end
end

ActionShootBeam.finish = function (self, reason, data, t, time_in_action)
	ActionShootBeam.super.finish(self, reason, data, t, time_in_action)

	local position_finder_component = self._action_module_position_finder_component

	position_finder_component.very_low_precision_position = Vector3.zero()
	position_finder_component.position_valid = false
end

return ActionShootBeam
