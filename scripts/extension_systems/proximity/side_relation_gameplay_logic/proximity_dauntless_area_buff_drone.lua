-- chunkname: @scripts/extension_systems/proximity/side_relation_gameplay_logic/proximity_dauntless_area_buff_drone.lua

local Attack = require("scripts/utilities/attack/attack")
local AttackSettings = require("scripts/settings/damage/attack_settings")
local BuffSettings = require("scripts/settings/buff/buff_settings")
local Component = require("scripts/utilities/component")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local EffectTemplates = require("scripts/settings/fx/effect_templates")
local FixedFrame = require("scripts/utilities/fixed_frame")
local HordesBuffsData = require("scripts/settings/buff/hordes_buffs/hordes_buffs_data")
local JobInterface = require("scripts/managers/unit_job/job_interface")
local PowerLevelSettings = require("scripts/settings/damage/power_level_settings")
local SharedBuffFunctions = require("scripts/settings/buff/helper_functions/shared_buff_functions")
local Suppression = require("scripts/utilities/attack/suppression")
local TalentSettings = require("scripts/settings/talent/talent_settings")
local dauntless_buff_drone_talent_settings = TalentSettings.dauntless.abilities.buff_drone
local STOP_EVENT_TIME_OFFSET = 1
local ProximityDauntlessAreaBuffDrone = class("ProximityDauntlessAreaBuffDrone")
local attack_types = AttackSettings.attack_types
local buff_keywords = BuffSettings.keywords
local damage_types = DamageSettings.damage_types
local BROADPHASE_RESULTS = {}
local COMPONENT_STATES = table.enum("none", "active", "deployed", "deployed_about_to_expire")
local TRAINING_GROUNDS_GAME_MODE_NAME = "training_grounds"
local HORDES_ALLY_BUFFING_RANGE = HordesBuffsData.hordes_buff_dauntless_buff_drone_gives_strength_over_time.buff_stats.range.value
local HORDES_PROXIMITY_CHECK_INTERVAL = 0.25

ProximityDauntlessAreaBuffDrone.init = function (self, logic_context, init_data, owner_unit_or_nil)
	local unit = logic_context.unit

	self._world = logic_context.world
	self._physics_world = logic_context.physics_world
	self._unit = unit
	self._side_name = logic_context.side_name
	self._charges = dauntless_buff_drone_talent_settings.charges
	self._units_in_proximity = {}
	self._units_to_hit = {}
	self._added_buffs = {}
	self._units_affected_during_lifetime = {}
	self._allies_proximity_enter_time = {}
	self._pulse_interval = dauntless_buff_drone_talent_settings.pulse_interval_t
	self._pulse_travel_time = dauntless_buff_drone_talent_settings.pulse_travel_t

	local settings = init_data

	self._settings = settings
	self._owner_unit_or_nil = owner_unit_or_nil
	self._owner_player = Managers.state.player_unit_spawn:owner(owner_unit_or_nil)

	local talent_extension = ScriptUnit.has_extension(owner_unit_or_nil, "talent_system")
	local improved_version_special_rule = settings.improved_special_rule
	local improved_version = improved_version_special_rule and talent_extension:has_special_rule(improved_version_special_rule) or false

	self._buff_to_add = improved_version and settings.improved_buff_to_add or settings.buff_to_add.buff
	self._stacks_to_add = settings.buff_to_add.stacks
	self._damage_profile = settings.damage_profile
	self._brittleness_buff_to_add = settings.brittleness_buff_to_add.buff
	self._brittleness_stacks_to_add = settings.brittleness_buff_to_add.stacks
	self._suppression_settings = settings.suppression_settings
	self._start_time = nil
	self._current_t = nil

	local improved_life_time_special_rule = settings.improved_life_time_special_rule
	local improved_life_time_version = talent_extension:has_special_rule(improved_life_time_special_rule)

	self._life_time = improved_life_time_version and settings.improved_life_time or settings.life_time

	local has_holy_debuff_special_rule = settings.holy_debuff_special_rule and talent_extension and talent_extension:has_special_rule(settings.holy_debuff_special_rule)

	self._special_rule_holy_buff = has_holy_debuff_special_rule and settings.holy_debuff_special_rule

	local has_brittleness_special_rule = settings.brittleness_special_rule and talent_extension and talent_extension:has_special_rule(settings.brittleness_special_rule)

	self._special_rule_brittleness = has_brittleness_special_rule and settings.brittleness_special_rule

	local has_suppression_special_rule = settings.suppression_special_rule and talent_extension and talent_extension:has_special_rule(settings.suppression_special_rule)

	self._special_rule_suppression = has_suppression_special_rule and settings.suppression_special_rule

	local buff_extension = ScriptUnit.has_extension(owner_unit_or_nil, "buff_system")

	self._has_hordes_buff_allies_in_proximity_keyword = buff_extension and buff_extension:has_keyword(buff_keywords.dauntless_buff_drone_gives_strength_over_time)

	if self._has_hordes_buff_allies_in_proximity_keyword then
		self._hordes_buff_proximity_check_interval_t = 0
		self._hordes_buff_buff_stacks_interval_t = 0
		self._hordes_buff_allies_in_proximity = Script.new_map(4)
		self._hordes_buff_allies_currently_in_proximity = Script.new_map(4)
		self._hordes_buff_indexes_per_player_unit = Script.new_map(4)
		self._hordes_buff_max_stacks_at_full_life_time = math.round(self._life_time)
		self._broadphase, self._allied_side_names = SharedBuffFunctions.get_broadphase_and_allied_side_names(owner_unit_or_nil)
	end

	local fx_system = Managers.state.extension:system("fx_system")

	self._fx_system = fx_system

	local has_special_rule = settings.special_rule and talent_extension and talent_extension:has_special_rule(settings.special_rule)

	self._special_rule_buff = has_special_rule and settings.buff_to_add_special_rule
	self._component_state = COMPONENT_STATES.none
end

ProximityDauntlessAreaBuffDrone.destroy = function (self)
	local buffed_units = self._added_buffs

	for unit in pairs(buffed_units) do
		self:_remove_buff_from_unit(unit)
	end

	self:_handle_end_of_lifetime_triggers()

	if self._has_hordes_buff_allies_in_proximity_keyword then
		Managers.event:trigger("hordes_dauntless_drone_finished", self._unit)
	end

	table.clear(self._units_affected_during_lifetime)
	table.clear(self._allies_proximity_enter_time)

	self._units_affected_during_lifetime = nil
	self._allies_proximity_enter_time = nil

	if self._decal_unit then
		World.destroy_unit(self._world, self._decal_unit)
	end
end

ProximityDauntlessAreaBuffDrone.unit_entered_proximity = function (self, t, unit)
	self._units_in_proximity[unit] = true
end

ProximityDauntlessAreaBuffDrone.unit_left_proximity = function (self, t, unit)
	self:_remove_buff_from_unit(unit)

	self._units_in_proximity[unit] = nil
end

ProximityDauntlessAreaBuffDrone.unit_in_proximity_deleted = function (self, unit)
	self._units_in_proximity[unit] = nil
end

ProximityDauntlessAreaBuffDrone.update = function (self, dt, t)
	self._current_t = t

	if not self._drone_components or not self._particle_components then
		self._drone_components = Component.get_components_by_name(self._unit, "AreaBuffDrone")
		self._particle_components = Component.get_components_by_name(self._unit, "GyroscopeParticleEffect")
	end

	if self._component_state == COMPONENT_STATES.none then
		for ii = 1, #self._drone_components do
			Component.trigger_event_on_clients(self._drone_components[ii], "area_buff_drone_set_active")
		end

		if not DEDICATED_SERVER then
			Component.event(self._unit, "area_buff_drone_set_active")
		end

		self._component_state = COMPONENT_STATES.active
	end

	if self._started then
		if self._has_hordes_buff_allies_in_proximity_keyword and t >= self._hordes_buff_proximity_check_interval_t then
			local drone_position = POSITION_LOOKUP[self._unit]

			self:_update_hordes_allies_proximity(drone_position, dt, t)

			self._hordes_buff_proximity_check_interval_t = t + HORDES_PROXIMITY_CHECK_INTERVAL
		end

		local had_units_in_proximity = self._had_units_in_proximity
		local has_units_in_proximity = next(self._units_in_proximity)

		if has_units_in_proximity then
			if self._buff_drone_no_enemies_vfx_id then
				self._fx_system:stop_template_effect(self._buff_drone_no_enemies_vfx_id)

				self._buff_drone_no_enemies_vfx_id = nil
			end

			if not had_units_in_proximity then
				self._next_pulse_t = t + dauntless_buff_drone_talent_settings.first_pulse_delay
			end

			self._life_time = self._life_time + dt

			if t >= self._next_pulse_t then
				if self._last_pulse_t then
					self:_trigger_pulse(t, 1)
				end

				if self._charges > 0 then
					self._last_pulse_t = self._next_pulse_t
					self._next_pulse_end_t = self._next_pulse_t + self._pulse_travel_time
					self._next_pulse_t = self._next_pulse_t + self._pulse_interval

					table.clear(self._units_to_hit)
					table.merge(self._units_to_hit, self._units_in_proximity)

					self._charges = self._charges - 1
					self._should_suppress = true

					self._fx_system:start_template_effect(EffectTemplates.dauntless_buff_drone_indicator, self._unit)
				else
					self._life_time = 0
				end
			end

			if self._last_pulse_t then
				local pulse_progress = math.ilerp(self._last_pulse_t, self._next_pulse_end_t, t)

				self:_trigger_pulse(t, pulse_progress)
			end
		elseif self._had_units_in_proximity == nil or self._had_units_in_proximity then
			self._buff_drone_no_enemies_vfx_id = self._fx_system:start_template_effect(EffectTemplates.dauntless_buff_drone_indicator_no_enemies, self._unit)
		end

		self._had_units_in_proximity = has_units_in_proximity and true or false

		if self._component_state == COMPONENT_STATES.deployed then
			local life_time = self._life_time

			if life_time then
				local about_to_expire = t - self._start_time >= self._life_time - STOP_EVENT_TIME_OFFSET

				if about_to_expire then
					for ii = 1, #self._drone_components do
						Component.trigger_event_on_clients(self._drone_components[ii], "area_buff_drone_stop_deployed_loop")
					end

					if not DEDICATED_SERVER then
						Component.event(self._unit, "area_buff_drone_stop_deployed_loop")
					end

					self._component_state = COMPONENT_STATES.deployed_about_to_expire
				end
			end
		end
	end
end

ProximityDauntlessAreaBuffDrone._handle_end_of_lifetime_triggers = function (self)
	if not self:is_job_completed() then
		return
	end

	if dauntless_buff_drone_talent_settings.trigger_pulse_at_end_of_duration then
		local t = Managers.time:time("gameplay")

		self:_trigger_pulse(t)
	end
end

ProximityDauntlessAreaBuffDrone.start_job = function (self, is_job)
	if self:is_job_completed() or self:is_job_canceled() then
		return
	end

	local t = Managers.time:time("gameplay")

	self._start_time = t
	self._current_t = t
	self._next_pulse_t = t + dauntless_buff_drone_talent_settings.first_pulse_delay
	self._last_pulse_t = nil
	self._started = true

	local game_mode_name = Managers.state.game_mode:game_mode_name()

	if game_mode_name == TRAINING_GROUNDS_GAME_MODE_NAME then
		Managers.event:trigger("tg_adamant_on_buff_drone_deployed")
	end

	if is_job then
		if self._particle_components then
			for ii = 1, #self._particle_components do
				Component.trigger_event_on_clients(self._particle_components[ii], "create_particle")
			end
		end

		if self._drone_components then
			for ii = 1, #self._drone_components do
				Component.trigger_event_on_clients(self._drone_components[ii], "area_buff_drone_deploy")
			end
		end

		if not DEDICATED_SERVER then
			Component.event(self._unit, "create_particle")
			Component.event(self._unit, "area_buff_drone_deploy")
		end

		self._component_state = COMPONENT_STATES.deployed
	end
end

ProximityDauntlessAreaBuffDrone.is_job_completed = function (self)
	if not self._started then
		return false
	end

	local life_time_expired = false
	local life_time = self._life_time

	if life_time then
		local life_span = self._current_t - self._start_time

		life_time_expired = life_span >= self._life_time
	end

	return life_time_expired
end

ProximityDauntlessAreaBuffDrone.cancel_job = function (self)
	self._is_canceled = true
end

ProximityDauntlessAreaBuffDrone.is_job_canceled = function (self)
	return not not self._is_canceled
end

ProximityDauntlessAreaBuffDrone._trigger_pulse = function (self, t, progress)
	local units_to_hit = self._units_to_hit

	progress = progress or 1

	for unit, data in pairs(units_to_hit) do
		if not HEALTH_ALIVE[unit] then
			units_to_hit[unit] = nil
		else
			local drone_position = Unit.world_position(self._unit, 1)
			local unit_position = Unit.world_position(unit, 1)
			local distance = Vector3.distance(drone_position, unit_position)
			local radius = dauntless_buff_drone_talent_settings.proximity_check_params.proximity_radius * 2
			local normalized_distance = math.normalize_01(distance, 0, radius)

			if normalized_distance <= progress then
				self:_add_buff_to_unit(t, unit)

				if self._damage_profile then
					local damage_template = self._damage_profile
					local damage_type = damage_types.burning
					local attacking_unit = self._unit
					local power_level = PowerLevelSettings.default_power_level * math.lerp(0.25, 1, normalized_distance)
					local drone_rotation = Unit.world_rotation(self._unit, 1)
					local attack_direction = Quaternion.forward(drone_rotation)

					Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_type, "attack_direction", attack_direction, "attacking_unit", attacking_unit, "attack_type", attack_types.buff)
				end

				units_to_hit[unit] = nil
			end
		end
	end

	if self._special_rule_suppression and self._should_suppress then
		local drone_position = POSITION_LOOKUP[self._unit]
		local relation = "enemy"

		Suppression.apply_area_minion_suppression(self._unit, self._suppression_settings, drone_position, relation)

		self._should_suppress = false
	end
end

ProximityDauntlessAreaBuffDrone._add_buff_to_unit = function (self, t, unit)
	if not self._started then
		return
	end

	local buff_extension = ScriptUnit.has_extension(unit, "buff_system")
	local unit_data_extension = ScriptUnit.has_extension(unit, "unit_data_system")
	local breed = unit_data_extension and unit_data_extension:breed()
	local breed_tags = breed and breed.tags

	if not buff_extension or not HEALTH_ALIVE[unit] or not breed_tags then
		return
	end

	if self._buff_to_add and self._stacks_to_add and self._special_rule_holy_buff then
		buff_extension:add_internally_controlled_buff_with_stacks(self._buff_to_add, self._stacks_to_add, t, "owner_unit", self._owner_unit_or_nil)

		self._allies_proximity_enter_time[unit] = FixedFrame.get_latest_fixed_time()

		self:_handle_buffs_applied_to_unit_stats(unit)
	end

	if self._brittleness_buff_to_add and self._brittleness_stacks_to_add and self._special_rule_brittleness and breed_tags.elite then
		buff_extension:add_internally_controlled_buff_with_stacks(self._brittleness_buff_to_add, self._brittleness_stacks_to_add, t, "owner_unit", self._owner_unit_or_nil)

		self._allies_proximity_enter_time[unit] = FixedFrame.get_latest_fixed_time()

		self:_handle_buffs_applied_to_unit_stats(unit)
	end

	local _, special_rule_index, special_rule_component_index

	if self._special_rule_buff then
		_, special_rule_index, special_rule_component_index = buff_extension:add_externally_controlled_buff(self._special_rule_buff, t, "owner_unit", self._owner_unit_or_nil)
	end

	local added_buffs = self._added_buffs[unit] or {}

	self._added_buffs[unit] = added_buffs
	added_buffs[#added_buffs + 1] = {
		buff_extension = buff_extension,
		special_rule_index = special_rule_index,
		special_rule_component_index = special_rule_component_index,
	}
end

ProximityDauntlessAreaBuffDrone._remove_buff_from_unit = function (self, unit)
	if not self._started then
		self._units_in_proximity[unit] = nil

		return
	end

	local added_buffs = self._added_buffs[unit]

	if not added_buffs then
		return
	end

	if HEALTH_ALIVE[unit] then
		for i = 1, #added_buffs do
			local buff_data = added_buffs[i]
			local index = buff_data.local_index
			local buff_extension = buff_data.buff_extension

			if index and buff_extension then
				local component_index = buff_data.component_index

				buff_extension:remove_externally_controlled_buff(index, component_index)
			end

			local special_rule_index = buff_data.special_rule_index

			if special_rule_index and buff_extension then
				local special_rule_component_index = buff_data.special_rule_component_index

				buff_extension:remove_externally_controlled_buff(special_rule_index, special_rule_component_index)
			end
		end
	end

	added_buffs[unit] = nil
end

ProximityDauntlessAreaBuffDrone._handle_buffs_applied_to_unit_stats = function (self, buffed_unit)
	local unit_was_buffed_before = self._units_affected_during_lifetime[buffed_unit]

	if unit_was_buffed_before or not self._owner_player then
		return
	end

	self._units_affected_during_lifetime[buffed_unit] = true

	local stat_hook_name = "hook_dauntless_buff_drone_total_buffs_applied"

	Managers.stats:record_private(stat_hook_name, self._owner_player)
end

ProximityDauntlessAreaBuffDrone._update_hordes_allies_proximity = function (self, drone_position, dt, t)
	local currently_in_proximity = self._hordes_buff_allies_currently_in_proximity
	local previously_in_proximity = self._hordes_buff_allies_in_proximity

	table.clear(currently_in_proximity)

	local broadphase, allied_side_names = self._broadphase, self._allied_side_names
	local num_hits = broadphase.query(broadphase, drone_position, HORDES_ALLY_BUFFING_RANGE, BROADPHASE_RESULTS, allied_side_names)

	for i = 1, num_hits do
		local ally_unit = BROADPHASE_RESULTS[i]

		if not previously_in_proximity[ally_unit] then
			Managers.event:trigger("hordes_dauntless_drone_player_proximity_status_change", self._unit, self._owner_unit_or_nil, ally_unit, self._start_time, true)
		end

		currently_in_proximity[ally_unit] = true
	end

	for ally_unit, _ in pairs(previously_in_proximity) do
		if not currently_in_proximity[ally_unit] then
			Managers.event:trigger("hordes_dauntless_drone_player_proximity_status_change", self._unit, self._owner_unit_or_nil, ally_unit, self._start_time, false)
		end
	end

	table.clear(previously_in_proximity)

	self._hordes_buff_allies_in_proximity = currently_in_proximity
	self._hordes_buff_allies_currently_in_proximity = previously_in_proximity
end

implements(ProximityDauntlessAreaBuffDrone, JobInterface)

return ProximityDauntlessAreaBuffDrone
