-- chunkname: @scripts/extension_systems/weapon/actions/action_shoot_flamer_gas.lua

require("scripts/extension_systems/weapon/actions/action_shoot")

local Ammo = require("scripts/utilities/ammo")
local AttackSettings = require("scripts/settings/damage/attack_settings")
local Breed = require("scripts/utilities/breed")
local BuffSettings = require("scripts/settings/buff/buff_settings")
local DamageProfile = require("scripts/utilities/attack/damage_profile")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local FlamerAction = require("scripts/utilities/action/flamer_action")
local FriendlyFire = require("scripts/utilities/attack/friendly_fire")
local HazardProp = require("scripts/utilities/level_props/hazard_prop")
local HitMass = require("scripts/utilities/attack/hit_mass")
local HitScan = require("scripts/utilities/attack/hit_scan")
local HitZone = require("scripts/utilities/attack/hit_zone")
local PowerLevelSettings = require("scripts/settings/damage/power_level_settings")
local Spread = require("scripts/utilities/spread")
local damage_types = DamageSettings.damage_types
local proc_events = BuffSettings.proc_events
local DEFAULT_POWER_LEVEL = PowerLevelSettings.default_power_level
local DEFAULT_DAMAGE_TYPE = damage_types.burning
local NUM_RAYS_PER_FRAME = 8
local ATTACK_TYPE = AttackSettings.attack_types.ranged
local ActionShootFlamerGas = class("ActionShootFlamerGas", "ActionShoot")

ActionShootFlamerGas.init = function (self, action_context, action_params, action_settings)
	ActionShootFlamerGas.super.init(self, action_context, action_params, action_settings)

	self._target_indexes = {}
	self._target_hit_mass_lerp_t = {}
	self._target_actors = {}
	self._target_damage_times = {}
	self._target_frame_counts = {}
	self._target_dot_stacks = {}

	local unit_data_extension = action_context.unit_data_extension

	self._action_module_position_finder_component = unit_data_extension:write_component("action_module_position_finder")
	self._action_shoot_flamer_gas_component = unit_data_extension:write_component("action_shoot_flamer_gas")

	local fire_config = action_settings.fire_configuration

	if fire_config.charge_duration then
		self._action_module_charge_component = unit_data_extension:write_component("action_module_charge")
	end

	self._damage_type = fire_config and fire_config.damage_type or DEFAULT_DAMAGE_TYPE
end

ActionShootFlamerGas._setup_flame_data = function (self, action_settings)
	local fire_config = action_settings.fire_configuration
	local flamer_gas_template = fire_config.flamer_gas_template
	local flamer_gas_template_special = fire_config.flamer_gas_template_special
	local special_active = self._inventory_slot_component.special_active

	if special_active and flamer_gas_template_special then
		flamer_gas_template = flamer_gas_template_special
	end

	local weapon_template = self._weapon_template
	local tweak_templates_component = self._weapon_tweak_templates_component

	if special_active and weapon_template.special_burninating_template then
		tweak_templates_component.burninating_template_name = weapon_template.special_burninating_template
	elseif weapon_template.burninating_template then
		tweak_templates_component.burninating_template_name = weapon_template.burninating_template
	end

	if special_active and weapon_template.special_size_of_flame_template then
		tweak_templates_component.size_of_flame_template_name = weapon_template.special_size_of_flame_template
	elseif weapon_template.size_of_flame_template then
		tweak_templates_component.size_of_flame_template_name = weapon_template.size_of_flame_template
	end

	self._flamer_gas_template = flamer_gas_template

	local weapon_extension = self._weapon_extension
	local burninating_template = weapon_extension:burninating_template()

	self._dot_max_stacks = math.ceil(burninating_template.max_stacks)
	self._dot_stack_application_rate = burninating_template.stack_application_rate

	local size_of_flame_template = weapon_extension:size_of_flame_template()

	self._size_of_flame_template = size_of_flame_template

	local weapon_handling_template = weapon_extension:weapon_handling_template()

	self._damage_times = weapon_handling_template.flamer_ramp_up_times or {
		weapon_handling_template.fire_rate.fire_time,
	}

	local damage_config = flamer_gas_template.damage
	local damage_profile = damage_config.impact.damage_profile
	local num_targets = table.size(damage_profile.targets)

	self._max_target_index = math.max(#self._damage_times, num_targets)

	local initial_burn_delay = burninating_template.initial_burn_delay or 0.25

	self._burn_time = self._dot_stack_application_rate + initial_burn_delay
	self._action_shoot_flamer_gas_component.range = size_of_flame_template.range
	self._killing_blow = false
end

ActionShootFlamerGas.start = function (self, action_settings, t, ...)
	ActionShootFlamerGas.super.start(self, action_settings, t, ...)
	table.clear(self._target_indexes)
	table.clear(self._target_hit_mass_lerp_t)
	table.clear(self._target_actors)
	table.clear(self._target_damage_times)
	table.clear(self._target_frame_counts)
	table.clear(self._target_dot_stacks)

	self._killing_blow = false

	self:_setup_flame_data(action_settings)
end

ActionShootFlamerGas.fixed_update = function (self, dt, t, time_in_action, frame)
	ActionShootFlamerGas.super.fixed_update(self, dt, t, time_in_action, frame)

	if not self._flamer_gas_template then
		self:_setup_flame_data(self._action_settings)
	end

	self:_acquire_targets(dt, t)

	if self._is_server then
		self:_damage_targets(dt, t, false)
		self:_burn_targets(dt, t, false)
	end
end

local INDEX_POSITION = 1
local INDEX_NORMAL = 3
local INDEX_ACTOR = 4

ActionShootFlamerGas._process_hits = function (self, t, hits, player_unit, player_pos, side_system, hit_units, hit_mass_budget_attack, hit_mass_budget_impact, is_server)
	if not hits then
		return false, nil, nil, hit_mass_budget_attack, hit_mass_budget_impact
	end

	local num_hits = #hits

	for ii = 1, num_hits do
		repeat
			local hit = hits[ii]
			local hit_pos = hit[INDEX_POSITION]
			local hit_actor = hit[INDEX_ACTOR]
			local hit_normal = hit[INDEX_NORMAL]
			local hit_unit = Actor.unit(hit_actor)
			local hit_zone_name_or_nil = HitZone.get_name(hit_unit, hit_actor)
			local hit_afro = hit_zone_name_or_nil == HitZone.hit_zone_names.afro
			local is_critical_strike = self._critical_strike_component.is_active

			if hit_units[hit_unit] then
				break
			end

			if hit_afro then
				break
			end

			if hit_unit == player_unit then
				break
			end

			local target_health_extension = ScriptUnit.has_extension(hit_unit, "health_system")
			local target_buff_extension = ScriptUnit.has_extension(hit_unit, "buff_system")

			if not target_health_extension and not target_buff_extension or FlamerAction.is_unit_blocking_flame(hit_unit, player_pos, hit_zone_name_or_nil) then
				return true, hit_pos, hit_normal, hit_mass_budget_attack, hit_mass_budget_impact
			end

			if side_system:is_ally(player_unit, hit_unit) and not FriendlyFire.is_enabled(player_unit, hit_unit) then
				break
			end

			if is_server then
				local max_hit_mass_budget = self._max_hit_mass_budget
				local hit_mass_lerp_t = math.max(hit_mass_budget_attack, hit_mass_budget_impact) / max_hit_mass_budget

				if target_health_extension then
					self:_hit_target(hit_unit, hit_actor, hit_pos, hit_mass_lerp_t)
				end

				if target_buff_extension then
					local flamer_gas_template = self._flamer_gas_template
					local num_stacks_base = flamer_gas_template.num_stacks_base
					local num_stacks_hit_mass_limit = flamer_gas_template.num_stacks_hit_mass_limit
					local num_extra_stacks_crit = flamer_gas_template.num_extra_stacks_crit
					local reached_hit_mass_limit = HitMass.hit_mass_limit_reached(hit_mass_budget_attack, hit_mass_budget_impact)
					local num_stacks_to_add = (not reached_hit_mass_limit and num_stacks_base or num_stacks_hit_mass_limit) + (is_critical_strike and num_extra_stacks_crit or 0)

					if num_stacks_to_add > 0 then
						self._target_dot_stacks[hit_unit] = num_stacks_to_add
					end
				end

				hit_mass_budget_attack, hit_mass_budget_impact = HitMass.consume_hit_mass(player_unit, hit_unit, hit_mass_budget_attack, hit_mass_budget_impact, false, is_critical_strike, ATTACK_TYPE, nil)
			end

			hit_units[hit_unit] = true
		until true
	end

	return false, nil, nil, hit_mass_budget_attack, hit_mass_budget_impact
end

ActionShootFlamerGas._do_raycast = function (self, t, ray_index, position, rotation, max_range, spread_angle, player_unit, player_pos, side_system, hit_units, hit_mass_budget_attack, hit_mass_budget_impact, is_server)
	local ray_rotation = rotation

	if ray_index > 1 then
		ray_rotation = Spread.uniform_circle(rotation, spread_angle, spread_angle, math.random_seed())
	end

	local direction = Quaternion.forward(ray_rotation)
	local rewind_ms = self:_rewind_ms(self._is_local_unit, self._player, position, direction, max_range)
	local hits = HitScan.raycast(self._physics_world, position, direction, max_range, nil, "filter_player_character_shooting_raycast", rewind_ms)

	return self:_process_hits(t, hits, player_unit, player_pos, side_system, hit_units, hit_mass_budget_attack, hit_mass_budget_impact, is_server)
end

local _hit_units = {}

ActionShootFlamerGas._acquire_targets = function (self, dt, t)
	table.clear(_hit_units)

	local is_server = self._is_server
	local player_unit = self._player_unit
	local player_pos = POSITION_LOOKUP[player_unit]
	local spread_angle = self._size_of_flame_template.spread_angle
	local max_range = self._size_of_flame_template.range
	local position = self._first_person_component.position
	local rotation = self._first_person_component.rotation
	local position_finder_component = self._action_module_position_finder_component
	local side_system = Managers.state.extension:system("side_system")
	local flamer_gas_template = self._flamer_gas_template
	local damage_config = flamer_gas_template.damage
	local damage_profile = damage_config.impact.damage_profile
	local is_critical_strike = self._critical_strike_component.is_active
	local damage_profile_lerp_values = DamageProfile.lerp_values(damage_profile, player_unit)
	local hit_mass_budget_attack, hit_mass_budget_impact = DamageProfile.max_hit_mass(damage_profile, DEFAULT_POWER_LEVEL, 1, damage_profile_lerp_values, is_critical_strike, player_unit, ATTACK_TYPE)

	self._max_hit_mass_budget = math.max(hit_mass_budget_attack, hit_mass_budget_impact)

	local stop, stop_position, stop_normal, _
	local remaining_hit_mass_budget_attack, remaining_hit_mass_budget_impact = hit_mass_budget_attack, hit_mass_budget_impact

	stop, stop_position, stop_normal, remaining_hit_mass_budget_attack, remaining_hit_mass_budget_impact = self:_do_raycast(t, 1, position, rotation, max_range, spread_angle, player_unit, player_pos, side_system, _hit_units, remaining_hit_mass_budget_attack, remaining_hit_mass_budget_impact, is_server)

	if stop then
		position_finder_component.very_low_precision_position = stop_position
		position_finder_component.normal = stop_normal
		position_finder_component.position_valid = true
	else
		position_finder_component.position_valid = false
	end

	if is_server then
		for ii = 2, NUM_RAYS_PER_FRAME do
			_, _, _, remaining_hit_mass_budget_attack, remaining_hit_mass_budget_impact = self:_do_raycast(t, ii, position, rotation, max_range, spread_angle, player_unit, player_pos, side_system, _hit_units, remaining_hit_mass_budget_attack, remaining_hit_mass_budget_impact, is_server)
		end
	end
end

ActionShootFlamerGas._hit_target = function (self, hit_unit, hit_actor, hit_pos, hit_mass_lerp_t)
	local damage_time = self._target_damage_times[hit_unit]
	local frame_count = self._target_frame_counts[hit_unit]
	local index = self._target_indexes[hit_unit]

	if not index then
		local player_pos = POSITION_LOOKUP[self._player_unit]
		local distance = Vector3.distance(hit_pos, player_pos)
		local max_range = self._size_of_flame_template.range

		index = 1
		damage_time = self._damage_times[index] + distance / max_range * 0.4
		frame_count = 1
	else
		frame_count = frame_count + 1
	end

	self._target_hit_mass_lerp_t[hit_unit] = hit_mass_lerp_t
	self._target_actors[hit_unit] = hit_actor
	self._target_damage_times[hit_unit] = damage_time
	self._target_frame_counts[hit_unit] = frame_count
	self._target_indexes[hit_unit] = index
end

ActionShootFlamerGas._damage_targets = function (self, dt, t, force_damage)
	local damage_times = self._damage_times
	local target_damage_times = self._target_damage_times
	local target_frame_counts = self._target_frame_counts
	local target_indexes = self._target_indexes
	local target_hit_mass_lerp_t = self._target_hit_mass_lerp_t
	local target_actors = self._target_actors
	local ALIVE = ALIVE
	local fixed_time_step = Managers.state.game_session.fixed_time_step

	for target_unit, current_index in pairs(target_indexes) do
		repeat
			local current_damage_time = target_damage_times[target_unit]
			local frame_count = target_frame_counts[target_unit]
			local hit_mass_lerp_t = target_hit_mass_lerp_t[target_unit]
			local hit_actor = target_actors[target_unit]
			local hit_zone_name_or_nil = HitZone.get_name(target_unit, hit_actor)
			local target_breed_or_nil = Breed.unit_breed_or_nil(target_unit)
			local target_is_hazard_prop, hazard_prop_is_active = HazardProp.status(target_unit)
			local is_breed_with_hit_zone = target_breed_or_nil and hit_zone_name_or_nil
			local should_deal_damage = target_is_hazard_prop and hazard_prop_is_active or not target_is_hazard_prop and is_breed_with_hit_zone or not target_breed_or_nil

			if not ALIVE[target_unit] or not ScriptUnit.has_extension(target_unit, "health_system") or not should_deal_damage then
				target_damage_times[target_unit] = nil
				target_frame_counts[target_unit] = nil
				target_indexes[target_unit] = nil
				target_hit_mass_lerp_t[target_unit] = nil
				target_actors[target_unit] = nil

				break
			end

			if current_damage_time <= 0 or force_damage then
				do
					local damage_time_index = math.min(current_index, #damage_times)
					local damage_time = damage_times[damage_time_index]
					local aim_at_percent = frame_count / (damage_time / fixed_time_step)
					local new_damage_time, new_frame_count, new_target_index, new_hit_mass_lerp_t, new_actor

					if aim_at_percent > 0.33 then
						local player_unit = self._player_unit
						local target_index = self._target_indexes[target_unit]
						local damage_type = self._damage_type
						local is_critical_strike = self._critical_strike_component.is_active
						local flamer_gas_template = self._flamer_gas_template
						local weapon = self._weapon
						local buff_extension = self._buff_extension
						local target_died = FlamerAction.damage_target(player_unit, target_unit, target_index, hit_mass_lerp_t, damage_type, is_critical_strike, flamer_gas_template, weapon, buff_extension)

						self._killing_blow = self._killing_blow or target_died

						local new_damage_time_index = math.min(current_index + 1, #damage_times)

						new_damage_time = damage_times[new_damage_time_index]
						new_frame_count = 0
						new_target_index = math.min(self._max_target_index, current_index + 1)
						new_actor = hit_actor
					elseif current_index > 1 then
						local new_damage_time_index = math.min(current_index - 1, #damage_times)

						new_damage_time = damage_times[new_damage_time_index]
						new_frame_count = 0
						new_target_index = current_index - 1
						new_hit_mass_lerp_t = hit_mass_lerp_t
						new_actor = hit_actor
					else
						new_damage_time = nil
						new_frame_count = nil
						new_target_index = nil
						new_hit_mass_lerp_t = nil
						new_actor = nil
					end

					target_damage_times[target_unit] = new_damage_time
					target_frame_counts[target_unit] = new_frame_count
					target_indexes[target_unit] = new_target_index
					target_hit_mass_lerp_t[target_unit] = new_hit_mass_lerp_t
					target_actors[target_unit] = new_actor
				end

				break
			end

			target_damage_times[target_unit] = current_damage_time - dt
		until true
	end
end

ActionShootFlamerGas._burn_targets = function (self, dt, t, force_burn)
	local player_unit = self._player_unit
	local weapon_item = self._weapon.item
	local burn_time = self._burn_time - dt
	local max_stacks = self._dot_max_stacks

	if burn_time <= 0 or force_burn then
		local targets_dot_stacks = self._target_dot_stacks
		local dot_buff_name = self._flamer_gas_template.dot_buff_name
		local ALIVE = ALIVE

		for hit_unit, num_stacks_to_add in pairs(targets_dot_stacks) do
			if ALIVE[hit_unit] and num_stacks_to_add > 0 then
				local buff_extension = ScriptUnit.has_extension(hit_unit, "buff_system")

				if buff_extension then
					local current_stacks = buff_extension:current_stacks(dot_buff_name)
					local start_time_with_offset = t + math.random() * 0.3

					if current_stacks < max_stacks then
						buff_extension:add_internally_controlled_buff_with_stacks(dot_buff_name, num_stacks_to_add, start_time_with_offset, "owner_unit", player_unit, "source_item", weapon_item)
					elseif current_stacks == max_stacks then
						buff_extension:refresh_duration_of_stacking_buff(dot_buff_name, start_time_with_offset)
					end
				end
			end
		end

		table.clear(targets_dot_stacks)

		burn_time = self._dot_stack_application_rate
	end

	self._burn_time = burn_time
end

ActionShootFlamerGas._shoot = function (self, dt, t, position, rotation, power_level, charge_level, fire_config)
	local player_unit = self._player_unit

	if self._is_server then
		FlamerAction.suppress_targets(t, player_unit, rotation, self._flamer_gas_template, self._size_of_flame_template)

		local killing_blow = self._killing_blow
		local has_targets = killing_blow or not table.is_empty(self._target_indexes) or not table.is_empty(self._target_dot_stacks)
		local shot_result = self._shot_result

		shot_result.data_valid = true
		shot_result.hit_minion = has_targets
		shot_result.hit_weakspot = false
		shot_result.killing_blow = killing_blow
	end

	local action_shoot_component = self._action_shoot_component
	local attacker_buff_extension = ScriptUnit.extension(player_unit, "buff_system")
	local param_table = attacker_buff_extension:request_proc_event_param_table()

	if param_table then
		param_table.attacking_unit = player_unit
		param_table.num_shots_fired = action_shoot_component.num_shots_fired
		param_table.combo_count = self._combo_count
		param_table.is_critical_strike = self._critical_strike_component.is_active

		attacker_buff_extension:add_proc_event(proc_events.on_shoot, param_table)
	end

	self._killing_blow = false
end

ActionShootFlamerGas.finish = function (self, reason, data, t, time_in_action)
	if self._is_server then
		self:_damage_targets(0, t, true)
		self:_burn_targets(0, t, true)
	end

	ActionShootFlamerGas.super.finish(self, reason, data, t, time_in_action)

	local position_finder_component = self._action_module_position_finder_component

	position_finder_component.very_low_precision_position = Vector3.zero()
	position_finder_component.position_valid = false

	local action_settings = self._action_settings
	local fire_config = action_settings.fire_configuration

	if fire_config.charge_cost then
		self._action_module_charge_component.charge_level = 0
	end
end

ActionShootFlamerGas.running_action_state = function (self, t, time_in_action)
	local action_settings = self._action_settings
	local fire_config = action_settings.fire_configuration

	if fire_config.charge_cost then
		local charge_component = self._action_module_charge_component

		if charge_component.charge_level <= 0 then
			return "charge_depleted"
		end
	else
		local inventory_slot_component = self._inventory_slot_component
		local current_ammo_clip = Ammo.current_ammo_in_clips(inventory_slot_component)
		local current_ammo_reserve = inventory_slot_component.current_ammunition_reserve

		if current_ammo_clip == 0 then
			if current_ammo_reserve > 0 then
				return "clip_empty"
			else
				return "reserve_empty"
			end
		end
	end

	return nil
end

return ActionShootFlamerGas
