-- chunkname: @scripts/managers/pacing/pacing_manager.lua

local AutoEvent = require("scripts/managers/pacing/auto_event/auto_event")
local GrudgeMarksUtils = require("scripts/settings/boss/grudge_marks/grudge_marks_utils")
local GrudgeMarksSettings = require("scripts/settings/boss/grudge_marks/grudge_marks_settings")
local HordePacing = require("scripts/managers/pacing/horde_pacing/horde_pacing")
local HeatPacing = require("scripts/managers/pacing/heat_pacing/heat_pacing")
local MinionDifficultySettings = require("scripts/settings/difficulty/minion_difficulty_settings")
local MinionPerception = require("scripts/utilities/minion_perception")
local MonsterPacing = require("scripts/managers/pacing/monster_pacing/monster_pacing")
local PacingTemplates = require("scripts/managers/pacing/pacing_templates")
local PlayerUnitStatus = require("scripts/utilities/attack/player_unit_status")
local RoamerPacing = require("scripts/managers/pacing/roamer_pacing/roamer_pacing")
local SpecialsPacing = require("scripts/managers/pacing/specials_pacing/specials_pacing")
local PromiseContainer = require("scripts/utilities/ui/promise_container")
local PacingManager = class("PacingManager")
local grudge_marks_rules = GrudgeMarksSettings.rules

PacingManager.init = function (self, world, nav_world, level_seed, pacing_control, pacing_template)
	self._tension = 0
	self._total_challenge_rating = 0
	self._num_aggroed_minions = 0
	self._mission_progression = 0
	self._time_since_forward_mission_progressed = 0
	self._time_since_behind_mission_progressed = 0
	self._last_mission_progressed_time = 0
	self._previous_progression = 0
	self._aggroed_minions = {}
	self._ramp_up_enabled = true
	self._switch_state_conditions = {
		back = {},
		next = {},
	}
	self._world = world
	self._is_server = Managers.state.game_session:is_server()

	self:_init_grudge_marks()

	local template = PacingTemplates[pacing_template] or PacingTemplates.default
	local is_havoc = Managers.state.difficulty:get_parsed_havoc_data()

	if is_havoc then
		template = PacingTemplates.havoc
	end

	self._template = template

	local side_id, target_side_id = 2, 1
	local side_system = Managers.state.extension:system("side_system")
	local side_names = side_system:side_names()
	local side_name = side_names[side_id]

	self._side_id, self._side_name, self._target_side_id = side_id, side_name, target_side_id

	local game_mode_settings = Managers.state.game_mode:settings()
	local side_sub_faction_types = game_mode_settings.side_sub_faction_types
	local sub_faction_types = side_sub_faction_types[side_name]
	local mission_manager = Managers.state.mission
	local mission = mission_manager and mission_manager:mission()

	self._mission_sub_faction_override = mission and mission.forced_faction
	self._heat_pacing = HeatPacing:new(template, world, side_id, target_side_id)
	self._roamer_pacing = RoamerPacing:new(nav_world, template.roamer_pacing_template, level_seed, sub_faction_types, self._mission_sub_faction_override)
	self._horde_pacing = HordePacing:new(nav_world)
	self._specials_pacing = SpecialsPacing:new(nav_world)
	self._monster_pacing = MonsterPacing:new(nav_world)

	local auto_event_template = template.auto_event_template

	self._auto_event = AutoEvent:new(nav_world, world, side_id, target_side_id, auto_event_template)
	self._side_sub_faction_types = side_sub_faction_types
	self._side_system = side_system
	self._paused_spawn_types = {}
	self._pause_durations = {}
	self._player_tension = {}
	self._player_combat_states = {}
	self._current_combat_state = "low"
	self._disabled = false
	self._backend_pacing_control = pacing_control
	self._minions_listening_for_player_deaths = {}
	self._saved_challenge_ratings = {}
	self._ramp_duration_modifier = 1
	self._frozen_spawn_types = {}
	self._nav_world, self._level_seed, self._sub_faction_types = nav_world, level_seed, sub_faction_types
end

PacingManager._apply_template = function (self, template, level_name, t)
	self._template = template
	self._progression_type = template.progression_type
	self._combat_state_settings = Managers.state.difficulty:get_table_entry_by_challenge(template.combat_state_settings)
	self._state_settings = Managers.state.difficulty:get_table_entry_by_challenge(template.state_settings)
	self._next_state = template.starting_state
	self._state_orders = template.state_orders

	self:_change_state(t, template.starting_state)

	self._max_tension = Managers.state.difficulty:get_table_entry_by_challenge(template.max_tension)
	self._ramp_up_frequency_settings = Managers.state.difficulty:get_table_entry_by_challenge(template.ramp_up_frequency_modifiers)
	self._ramp_up_frequency_modifiers = {}

	local challenge_rating_thresholds = {}

	for spawn_type, challenge_table in pairs(template.challenge_rating_thresholds) do
		challenge_rating_thresholds[spawn_type] = Managers.state.difficulty:get_table_entry_by_challenge(challenge_table)
	end

	self._challenge_rating_thresholds = challenge_rating_thresholds
	self._min_wound_tension_requirement = Managers.state.difficulty:get_table_entry_by_challenge(template.min_wound_tension_requirement)

	self._roamer_pacing:on_gameplay_post_init(level_name)

	local horde_resistance_templates = template.horde_pacing_template.resistance_templates
	local horde_pacing_template = Managers.state.difficulty:get_table_entry_by_resistance(horde_resistance_templates)

	self._horde_pacing:on_gameplay_post_init(level_name, horde_pacing_template)
end

PacingManager.on_gameplay_post_init = function (self, level_name)
	self._level_name = level_name

	self._heat_pacing:on_gameplay_post_init()
	self:_apply_template(self._template, level_name, 0)

	local monster_challenge_templates = self._template.monster_pacing_template.challenge_templates
	local monster_challenge_template = Managers.state.difficulty:get_table_entry_by_challenge(monster_challenge_templates)

	self._monster_pacing:on_gameplay_post_init(level_name, monster_challenge_template)

	local main_path_available = Managers.state.main_path:is_main_path_available()
	local cinematic_playing = Managers.state.cinematic:is_playing()
	local cinematic_scene_system = Managers.state.extension:system("cinematic_scene_system")

	self._disabled = not main_path_available or cinematic_playing or not cinematic_scene_system:intro_played() or self._disabled

	Managers.event:register(self, "intro_cinematic_started", "_event_intro_cinematic_started")
	Managers.event:register(self, "intro_cinematic_played", "_event_intro_cinematic_played")

	self._first_aggro = true
end

PacingManager.on_spawn_points_generated = function (self)
	self._roamer_pacing:on_spawn_points_generated()

	local template = self._template
	local specials_resistance_templates = template.specials_pacing_template.resistance_templates
	local specials_pacing_template = Managers.state.difficulty:get_table_entry_by_resistance(specials_resistance_templates)

	self._specials_pacing:on_spawn_points_generated(specials_pacing_template)

	local pending_monster_template = self._pending_monster_template

	if pending_monster_template then
		self._pending_monster_template = nil

		local monster_challenge_templates = pending_monster_template.monster_pacing_template.challenge_templates
		local monster_challenge_template = Managers.state.difficulty:get_table_entry_by_challenge(monster_challenge_templates)

		self._monster_pacing:on_gameplay_post_init(self._level_name, monster_challenge_template)
	end
end

PacingManager.reset = function (self)
	self._roamer_pacing:delete()

	self._roamer_pacing = RoamerPacing:new(self._nav_world, self._template.roamer_pacing_template, self._level_seed, self._sub_faction_types, self._mission_sub_faction_override)
end

PacingManager.set_pacing_template = function (self, template_name, t)
	local template = PacingTemplates[template_name] or PacingTemplates.default

	if template == self._template then
		return
	end

	local new_uses_heat = template.heat_settings ~= nil

	self._roamer_pacing:delete()

	self._roamer_pacing = RoamerPacing:new(self._nav_world, template.roamer_pacing_template, self._level_seed, self._sub_faction_types, self._mission_sub_faction_override)

	self._auto_event:swap_auto_event_template(template.auto_event_template)
	self:_apply_template(template, self._level_name, t or 0)

	if new_uses_heat then
		self._heat_pacing:resume(template)
	else
		self._heat_pacing:suspend()
	end

	self._pending_monster_template = template
end

PacingManager.destroy = function (self)
	Managers.event:unregister(self, "intro_cinematic_started")
	Managers.event:unregister(self, "intro_cinematic_played")
	self._roamer_pacing:delete()
	self._monster_pacing:delete()
	self._heat_pacing:delete()

	if self._promise_container then
		self._promise_container:delete()
	end
end

PacingManager.update_auto_event_frame_tables = function (self)
	self._auto_event:update_auto_event_frame_tables()
end

PacingManager.remove_unit_from_auto_event_frame_tables = function (self, unit)
	self._auto_event:remove_unit_from_auto_event_frame_tables(unit)
end

PacingManager.update = function (self, dt, t)
	self:_poll_grudge_marks_backend_promise()

	local side_id, target_side_id = self._side_id, self._target_side_id

	self:_update_player_combat_state(dt, target_side_id)

	local tension = self._tension
	local decay_tension_rate = self._decay_tension_rate
	local delay_duration = self._decay_tension_delay_duration

	if not delay_duration or delay_duration and delay_duration < t then
		local new_tension = math.clamp(tension - dt * decay_tension_rate, 0, self._max_tension)

		self._tension = new_tension
		self._is_decaying_tension = new_tension > 0
	else
		self._is_decaying_tension = false
	end

	local pause_durations = self._pause_durations

	for spawn_type, duration in pairs(pause_durations) do
		pause_durations[spawn_type] = duration - dt

		if pause_durations[spawn_type] <= 0 then
			if self._paused_spawn_types[spawn_type] then
				self:pause_spawn_type(spawn_type, false, "pause_duration_over")
			end

			pause_durations[spawn_type] = nil

			break
		end
	end

	self._heat_pacing:update(dt, t, side_id, target_side_id)

	if not self._disabled then
		self:_update_mission_progression(dt, t, side_id, target_side_id)
		self._roamer_pacing:update(dt, t, side_id, target_side_id)
		self._horde_pacing:update(dt, t, side_id, target_side_id)
		self._specials_pacing:update(dt, t, side_id, target_side_id)
		self._monster_pacing:update(dt, t, side_id, target_side_id)

		if self._ramp_up_enabled then
			self:_update_ramp_up_frequency(dt, t, target_side_id)
		end

		self._auto_event:update(dt, t)
	end

	local switch_state_conditions = self._switch_state_conditions
	local state_order = self._state_order

	for name, conditions in pairs(switch_state_conditions) do
		local duration = conditions.duration

		if duration and duration < t then
			local state_name = name == "next" and state_order.next_state or state_order.back_state

			self:_change_state(t, state_name)

			return
		end

		local tension_threshold = conditions.tension_threshold
		local tension_min_threshold = conditions.tension_min_threshold

		if tension_threshold and tension_threshold <= tension or tension_min_threshold and tension <= tension_min_threshold then
			local state_name = name == "next" and state_order.next_state or state_order.back_state

			self:_change_state(t, state_name)

			return
		end
	end
end

PacingManager._set_switch_state_condition = function (self, conditions, condition_identifier, t)
	local duration_end_condition = conditions.duration
	local tension_threshold = conditions.tension_threshold
	local tension_min_threshold = conditions.tension_min_threshold
	local switch_state_condition = self._switch_state_conditions[condition_identifier]

	if duration_end_condition then
		switch_state_condition.duration = t + math.random_range(duration_end_condition[1], duration_end_condition[2])
	else
		switch_state_condition.duration = nil
	end

	switch_state_condition.tension_threshold = tension_threshold
	switch_state_condition.tension_min_threshold = tension_min_threshold
end

PacingManager._change_state = function (self, t, state_name)
	local state_settings = self._state_settings
	local state_setting = state_settings[state_name]
	local next_conditions = state_setting.next_conditions
	local back_conditions = state_setting.back_conditions
	local switch_state_conditions = self._switch_state_conditions

	if next_conditions then
		self:_set_switch_state_condition(next_conditions, "next", t)
	else
		table.clear(switch_state_conditions.next)
	end

	if back_conditions then
		self:_set_switch_state_condition(back_conditions, "back", t)
	else
		table.clear(switch_state_conditions.back)
	end

	local allowed_spawn_types = state_setting.allowed_spawn_types
	local override_allowed_spawn_type_settings = self._override_allowed_spawn_type_settings

	if override_allowed_spawn_type_settings then
		allowed_spawn_types = override_allowed_spawn_type_settings[state_name]
	end

	self._allowed_spawn_types = allowed_spawn_types

	if not self._in_safe_zone and t > 0 then
		if self._state ~= state_name then
			self._state_entered_t = t
		end

		local is_already_in_low = self._state == "build_up_tension" or self._state == "build_up_tension_low"

		if not is_already_in_low then
			if not self._low_state_entered_t and (state_name == "build_up_tension" or state_name == "build_up_tension_low") then
				self._low_state_entered_t = t
			else
				self._low_state_entered_t = nil
			end
		end
	end

	self._state = state_name
	self._state_setting = state_setting
	self._state_order = self._state_orders[state_name]
	self._decay_tension_rate = state_setting.decay_tension_rate

	if state_setting.decay_tension_delay then
		self._decay_tension_delay = state_setting.decay_tension_delay
	else
		self._decay_tension_delay = nil
		self._decay_tension_delay_duration = nil
	end
end

PacingManager.pause_spawn_type = function (self, spawn_type, paused, reason, optional_duration)
	if spawn_type == "all" then
		for type, _ in pairs(self._allowed_spawn_types) do
			self._paused_spawn_types[type] = paused
		end
	else
		self._paused_spawn_types[spawn_type] = paused
	end

	if optional_duration then
		self._pause_durations[spawn_type] = optional_duration
	elseif self._pause_durations[spawn_type] then
		self._pause_durations[spawn_type] = nil
	end
end

PacingManager.level_seed = function (self)
	return self._level_seed
end

PacingManager.override_allowed_spawn_types = function (self, override_settings)
	self._override_allowed_spawn_type_settings = override_settings
end

PacingManager.set_enabled = function (self, enabled)
	self._disabled = not enabled

	self._heat_pacing:update_paused(not enabled)
end

PacingManager.set_in_safe_zone = function (self, in_safe_zone)
	self._in_safe_zone = in_safe_zone
end

PacingManager.get_in_safe_zone = function (self)
	return self._in_safe_zone
end

PacingManager._event_intro_cinematic_started = function (self, cinematic_name)
	self._disabled = true
end

PacingManager.is_enabled = function (self)
	return not self._disabled
end

PacingManager.auto_event_active = function (self)
	return self._auto_event:auto_event_active()
end

PacingManager.request_auto_event = function (self, params)
	local uuid = self._auto_event:request_auto_event(params)

	return uuid
end

PacingManager.request_auto_event_end = function (self, uuid, optional_stop_spawning)
	self._auto_event:request_auto_event_end(uuid, optional_stop_spawning)
end

PacingManager.get_auto_event_data = function (self, uuid)
	return self._auto_event:get_auto_event_data(uuid)
end

PacingManager.highlight_remaining_enemies = function (self, uuid)
	return self._auto_event:highlight_remaining_enemies(uuid)
end

PacingManager.kill_remaining_enemies = function (self, uuid)
	return self._auto_event:kill_remaining_enemies(uuid)
end

PacingManager.get_all_valid_units_in_event = function (self, uuid)
	return self._auto_event:get_all_valid_units_in_event(uuid)
end

PacingManager._event_intro_cinematic_played = function (self, cinematic_name)
	if self._disabled then
		self._disabled = not Managers.state.main_path:is_main_path_available()
	end
end

PacingManager.progression_type = function (self)
	return self._progression_type
end

PacingManager.get_mission_progression = function (self)
	return self._mission_progression, self._time_since_forward_mission_progressed, self._time_since_behind_mission_progressed
end

PacingManager._update_mission_progression = function (self, dt, t, side_id, target_side_id)
	local main_path_manager = Managers.state.main_path
	local old_progress = self._mission_progression

	if self._progression_type == "main_path" then
		self._mission_progression = self._previous_progression + main_path_manager:furthest_travel_distance(target_side_id)
		self._time_since_forward_mission_progressed = main_path_manager:time_since_forward_travel_changed(target_side_id)
		self._time_since_behind_mission_progressed = main_path_manager:time_since_behind_travel_changed(target_side_id)
	elseif self._progression_type == "expedition" then
		self._time_since_forward_mission_progressed = t - self._last_mission_progressed_time
		self._time_since_behind_mission_progressed = t - self._last_mission_progressed_time

		local game_mode_manager = Managers.state.game_mode
		local game_mode = game_mode_manager:game_mode()

		self._mission_progression = self._mission_progression + game_mode:pacing_update(dt, t)

		if old_progress ~= self._mission_progression then
			self._last_mission_progressed_time = t
		end
	else
		Log.error("PacingManager", "Trying to update mission progression but there is no handeling of progressiontype: %s", self._progression_type)
	end
end

local HARD_ALLOCATED_LIMIT = 145

PacingManager.spawn_type_enabled = function (self, spawn_type)
	if self._disabled and spawn_type ~= "terror_events" then
		return false, "pacing_is_disabled"
	end

	local total_allocated_num_enemies = Managers.state.minion_spawn:total_allocated_num_enemies()

	if total_allocated_num_enemies > HARD_ALLOCATED_LIMIT then
		return false, "Hard_allocated_limit_reached"
	end

	local challenge_rating_thresholds = self._challenge_rating_thresholds
	local challenge_rating_threshold = challenge_rating_thresholds[spawn_type]
	local total_challenge_rating = self._total_challenge_rating

	if challenge_rating_threshold and challenge_rating_threshold < total_challenge_rating then
		return false, "disabled_by_challenge_rating"
	end

	if self._paused_spawn_types[spawn_type] then
		return false, "paused"
	end

	if not self._allowed_spawn_types or not self._allowed_spawn_types[spawn_type] and not self._heat_pacing:active() then
		return false, "not_allowed"
	end

	if self._heat_pacing:active() then
		local current_heat_stage_settings = self._heat_pacing:current_stage_settings()
		local allowed_spawn_types = current_heat_stage_settings.allowed_spawn_types

		if not allowed_spawn_types[spawn_type] then
			return false, "disabled_by_heat_stage"
		end
	end

	return true
end

PacingManager.spawn_type_allowed = function (self, spawn_type)
	if not self._allowed_spawn_types or not self._allowed_spawn_types[spawn_type] then
		return false
	end

	return true
end

PacingManager.add_tension = function (self, tension, optional_player_unit, reason)
	local decay_tension_delay = self._decay_tension_delay

	if decay_tension_delay then
		local t = Managers.time:time("gameplay")

		self._decay_tension_delay_duration = t + decay_tension_delay
	end

	if self._tension_modifier then
		tension = tension * self._tension_modifier
	end

	self._tension = math.min(self._tension + tension, self._max_tension)

	if optional_player_unit then
		local settings = self._combat_state_settings
		local current_player_tension = self._player_tension[optional_player_unit] or 0
		local tension_modifier = settings.tension_modifier
		local max_value = settings.max_value

		self._player_tension[optional_player_unit] = math.min(current_player_tension + tension * tension_modifier, max_value)
	end
end

PacingManager.add_damage_tension = function (self, tension_type, damage, attacked_unit)
	local target_unit_data_extension = ScriptUnit.extension(attacked_unit, "unit_data_system")
	local character_state_component = target_unit_data_extension:read_component("character_state")
	local is_disabled = PlayerUnitStatus.is_disabled(character_state_component)

	if is_disabled then
		return
	end

	local diff_table = MinionDifficultySettings.damage_tension_to_add[tension_type]
	local value = Managers.state.difficulty:get_table_entry_by_challenge(diff_table)
	local tension = damage * value
	local side_id = self._target_side_id
	local side = self._side_system:get_side(side_id)
	local valid_player_units = side.valid_player_units
	local num_valid_player_units = #valid_player_units

	tension = tension / num_valid_player_units

	self:add_tension(tension, attacked_unit, tension_type)
end

PacingManager.add_tension_type = function (self, tension_type, attacked_unit)
	local target_health_extension = ScriptUnit.has_extension(attacked_unit, "health_system")
	local num_wounds = 0

	if target_health_extension then
		num_wounds = target_health_extension:num_wounds()
	end

	local diff_table = MinionDifficultySettings.tension_to_add[tension_type]
	local value = Managers.state.difficulty:get_table_entry_by_challenge(diff_table)

	self:add_tension(value, attacked_unit, tension_type)

	if self._waiting_for_ramp_clear and (tension_type == "died" or num_wounds == 2 and tension_type == "knocked_down") then
		self._waiting_for_ramp_clear = nil
		self._clear_ramp = true
	end
end

local MAX_OUT_TENSION_BY_CHALLENGE = {
	{
		true,
		true,
		true,
		false,
	},
	{
		true,
		true,
		true,
		false,
	},
	{
		true,
		true,
		true,
		false,
	},
	{
		true,
		true,
		false,
		false,
	},
	{
		false,
		false,
		false,
		false,
	},
}

PacingManager.player_died = function (self, player_unit)
	if self._waiting_for_ramp_clear then
		self._waiting_for_ramp_clear = nil
		self._clear_ramp = true
	end

	local player_manager = Managers.player
	local players = player_manager:players()
	local alive_players = 0

	for _, player in pairs(players) do
		local unit = player.player_unit

		if HEALTH_ALIVE[unit] then
			local unit_data_extension = ScriptUnit.has_extension(unit, "unit_data_system")
			local character_state_component = unit_data_extension and unit_data_extension:read_component("character_state")
			local hogtied = character_state_component and PlayerUnitStatus.is_hogtied(character_state_component)

			if not hogtied then
				alive_players = alive_players + 1
			end
		end
	end

	local has_auric_mutator = false
	local mutator_manager = Managers.state.mutator

	if mutator_manager:mutator("mutator_auric_tension_modifier") then
		has_auric_mutator = true
	end

	if not has_auric_mutator then
		local max_out_tension_table = Managers.state.difficulty:get_table_entry_by_challenge(MAX_OUT_TENSION_BY_CHALLENGE)
		local max_out_tension = max_out_tension_table[alive_players]

		if max_out_tension then
			self:add_tension(math.huge)
		end
	end
end

PacingManager.player_tension = function (self, unit)
	local settings = self._combat_state_settings
	local max_value = settings.max_value
	local tension = self._player_tension[unit] or 0
	local value = tension / max_value

	return value
end

PacingManager.waiting_for_ramp_clear = function (self)
	return self._waiting_for_ramp_clear
end

PacingManager._update_player_combat_state = function (self, dt, side_id)
	local settings = self._combat_state_settings
	local combat_states = settings.combat_states
	local low_threshold, medium_threshold, high_threshold = settings.low_threshold, settings.medium_threshold, settings.high_threshold
	local max_value = settings.max_value
	local base_decay_rate = settings.base_decay_rate
	local player_combat_states = self._player_combat_states
	local player_tension = self._player_tension
	local decay_tension_rate = self._decay_tension_rate
	local total_challenge_rating = self._total_challenge_rating
	local side = self._side_system:get_side(side_id)
	local valid_player_units = side.valid_player_units
	local num_valid_player_units = #valid_player_units
	local num_low, num_high, num_medium = 0, 0, 0

	for i = 1, num_valid_player_units do
		local player_unit = valid_player_units[i]
		local tension = player_tension[player_unit] or 0
		local new_tension = math.max(tension - dt * (base_decay_rate + decay_tension_rate), 0)

		player_tension[player_unit] = new_tension

		local value = math.clamp(total_challenge_rating + new_tension, 0, max_value)
		local current_combat_state

		if low_threshold <= value and value < medium_threshold then
			current_combat_state = combat_states.low
			num_low = num_low + 1
		elseif medium_threshold <= value and value < high_threshold then
			current_combat_state = combat_states.medium
			num_medium = num_medium + 1
		elseif high_threshold <= value then
			current_combat_state = combat_states.high
			num_high = num_high + 1
		end

		player_combat_states[player_unit] = current_combat_state
	end

	if num_valid_player_units > 0 then
		if num_high == num_valid_player_units then
			self._current_combat_state = combat_states.high
		elseif num_medium == num_valid_player_units then
			self._current_combat_state = combat_states.medium
		elseif num_low == num_valid_player_units then
			self._current_combat_state = combat_states.low
		end
	end

	local ALIVE = ALIVE

	for unit, _ in pairs(player_tension) do
		if not ALIVE[unit] then
			player_tension[unit] = nil
		end
	end
end

PacingManager._update_ramp_up_frequency = function (self, dt, t, target_side_id)
	local state = self._state
	local ramp_up_frequency_settings = self._ramp_up_frequency_settings
	local ramp_up_frequency_modifiers = self._ramp_up_frequency_modifiers
	local ramp_modifiers = ramp_up_frequency_settings.ramp_modifiers
	local traveled_this_frame = self._horde_pacing:traveled_this_frame()
	local ramp_up_states = ramp_up_frequency_settings.ramp_up_states

	if not ramp_up_states[state] or self._in_safe_zone then
		if self._current_ramp_up_duration then
			for spawn_type, max_modifier in pairs(ramp_modifiers) do
				ramp_up_frequency_modifiers[spawn_type] = 1
			end
		end

		self._current_ramp_up_duration = nil
		self._max_ramp_up_duration = nil

		return
	end

	local ramp_duration = ramp_up_frequency_settings.ramp_duration * self._ramp_duration_modifier

	if not self._current_ramp_up_duration then
		self._current_ramp_up_duration = ramp_duration
	else
		local travel_change_pause_time = ramp_up_frequency_settings.travel_change_pause_time
		local time_since_forward_travel_changed = self._time_since_forward_mission_progressed

		if time_since_forward_travel_changed < travel_change_pause_time then
			self._current_ramp_up_duration = math.max(self._current_ramp_up_duration - (dt + traveled_this_frame), 0)
		end
	end

	local ramp_up_percentage = math.min(1 - self._current_ramp_up_duration / ramp_duration, 1)

	if ramp_up_percentage == 1 and not self._max_ramp_up_duration then
		local max_duration = ramp_up_frequency_settings.max_duration

		self._max_ramp_up_duration = max_duration
	elseif self._max_ramp_up_duration then
		self._max_ramp_up_duration = math.max(self._max_ramp_up_duration - (dt + traveled_this_frame), 0)

		if self._max_ramp_up_duration <= 0 then
			if ramp_up_frequency_settings.wait_for_ramp_clear then
				if self._waiting_for_ramp_clear and self._wait_for_ramp_clear_reset_t and t >= self._wait_for_ramp_clear_reset_t then
					self._clear_ramp = true
					self._wait_for_ramp_clear_reset_t = nil
				end

				if not self._waiting_for_ramp_clear then
					self._waiting_for_ramp_clear = true
					self._waiting_for_ramp_clear_t = t

					local wait_for_ramp_clear_reset_range = self._ramp_up_frequency_settings.wait_for_ramp_clear_reset

					self._wait_for_ramp_clear_reset_t = t + math.random_range(wait_for_ramp_clear_reset_range[1], wait_for_ramp_clear_reset_range[2])
				elseif self._clear_ramp then
					self._current_ramp_up_duration = ramp_duration
					self._max_ramp_up_duration = nil
					self._waiting_for_ramp_clear = nil
					self._clear_ramp = nil
					self._waiting_for_ramp_clear_t = nil
				end
			else
				self._current_ramp_up_duration = ramp_duration
				self._max_ramp_up_duration = nil
				self._waiting_for_ramp_clear = nil
				self._clear_ramp = nil
				self._waiting_for_ramp_clear_t = nil
			end
		end
	end

	for spawn_type, max_modifier in pairs(ramp_modifiers) do
		local diff = math.abs(1 - max_modifier)

		ramp_up_frequency_modifiers[spawn_type] = 1 + diff * ramp_up_percentage
	end
end

PacingManager.get_ramp_up_frequency_modifier = function (self, spawn_type)
	return self._ramp_up_frequency_modifiers[spawn_type] or 1
end

PacingManager.get_max_ramp_up_frequency_modifier = function (self, spawn_type)
	local ramp_up_frequency_settings = self._ramp_up_frequency_settings
	local max_ramp_modifier = ramp_up_frequency_settings.ramp_modifiers and ramp_up_frequency_settings.ramp_modifiers[spawn_type]

	return max_ramp_modifier
end

PacingManager.player_unit_combat_state = function (self, player_unit)
	return self._player_combat_states[player_unit]
end

PacingManager.combat_state = function (self)
	return self._current_combat_state
end

PacingManager.state = function (self)
	return self._state
end

PacingManager._get_challenge_rating = function (self, unit)
	if self._saved_challenge_ratings[unit] then
		return self._saved_challenge_ratings[unit]
	end

	local unit_data_extension = ScriptUnit.extension(unit, "unit_data_system")
	local breed = unit_data_extension:breed()
	local challenge_rating = breed.challenge_rating

	if not challenge_rating then
		return
	end

	if breed.is_boss then
		local boss_extension = ScriptUnit.has_extension(unit, "boss_system")
		local is_weakened = boss_extension and boss_extension:is_weakened()

		if is_weakened then
			challenge_rating = challenge_rating * 0.2
		end
	end

	return challenge_rating
end

PacingManager.add_aggroed_minion = function (self, unit)
	local aggroed_minions = self._aggroed_minions

	if not aggroed_minions[unit] then
		local challenge_rating = self:_get_challenge_rating(unit)

		if challenge_rating then
			self._total_challenge_rating = math.max(math.round_with_precision(self._total_challenge_rating + challenge_rating, 2), 0)
			self._saved_challenge_ratings[unit] = challenge_rating
		end

		self._num_aggroed_minions = self._num_aggroed_minions + 1
		aggroed_minions[unit] = true

		self._side_system:add_aggroed_minion(unit)

		if self._in_safe_zone then
			self:pause_spawn_type("specials", false)
			self:pause_spawn_type("hordes", false)
			self:pause_spawn_type("trickle_hordes", false)
			self:set_in_safe_zone(false)
		end

		if self._first_aggro then
			local t = Managers.time:time("gameplay")

			self._state_entered_t = t
			self._low_state_entered_t = t
			self._first_aggro = nil
		end

		if self._heat_pacing:active() then
			self:add_on_aggro_heat("Aggro", unit)
		end

		if self._should_send_aggro_event then
			Managers.event:trigger("minion_aggroed", unit)
		end
	end
end

PacingManager.remove_aggroed_minion = function (self, unit)
	local aggroed_minions = self._aggroed_minions

	if aggroed_minions[unit] then
		local challenge_rating = self:_get_challenge_rating(unit)

		if challenge_rating then
			self._total_challenge_rating = math.max(math.round_with_precision(self._total_challenge_rating - challenge_rating, 2), 0)
		end

		self._num_aggroed_minions = self._num_aggroed_minions - 1
		aggroed_minions[unit] = nil
		self._saved_challenge_ratings[unit] = nil

		self._side_system:remove_aggroed_minion(unit)
	end

	self._minions_listening_for_player_deaths[unit] = nil
end

PacingManager.total_challenge_rating = function (self)
	return self._total_challenge_rating
end

PacingManager.num_aggroed_minions = function (self)
	return self._num_aggroed_minions
end

PacingManager.aggroed_minions = function (self)
	return self._aggroed_minions
end

PacingManager.num_aggroed_monsters = function (self)
	return self._monster_pacing:num_aggroed_monsters()
end

PacingManager.tension = function (self)
	return self._tension
end

PacingManager.add_monster_spawn_point = function (self, unit, position, path_position, travel_distance, section, spawn_type)
	local success = self._monster_pacing:add_spawn_point(unit, position, path_position, travel_distance, section, spawn_type)

	return success
end

PacingManager.monster_spawn_point_sections = function (self, spawn_type)
	return self._monster_pacing:spawn_point_sections(spawn_type)
end

PacingManager.add_trickle_horde = function (self, template)
	self._horde_pacing:add_trickle_horde(template)
end

PacingManager.set_horde_rate_modifier = function (self, horde_rate_modifier)
	self._horde_pacing:set_rate_modifier(horde_rate_modifier)
end

PacingManager.set_travel_distance_spawning_override = function (self, travel_distance_spawning)
	self._specials_pacing:set_travel_distance_spawning_override(travel_distance_spawning)
end

PacingManager.override_horde_pacing = function (self, template)
	self._horde_pacing_overide_template = template
end

PacingManager.get_horde_pacing_override_tempate = function (self)
	return self._horde_pacing_overide_template
end

PacingManager.force_horde_pacing_spawn = function (self)
	self._horde_pacing:force_next_horde()
end

PacingManager.add_pacing_modifiers = function (self, modify_settings)
	local set_resistance = modify_settings.set_resistance

	if set_resistance then
		Managers.state.difficulty:set_resistance(set_resistance)
	end

	local set_challenge = modify_settings.set_challenge

	if set_challenge then
		Managers.state.difficulty:set_challenge(set_challenge)
	end

	local modify_resistance = modify_settings.modify_resistance

	if modify_resistance then
		Managers.state.difficulty:modify_resistance(modify_resistance)
	end

	local modify_challenge = modify_settings.modify_challenge

	if modify_challenge then
		Managers.state.difficulty:modify_challenge(modify_challenge)
	end

	local modify_challenge_resistance_scale = modify_settings.modify_challenge_resistance_scale

	if modify_challenge_resistance_scale then
		local challenge = Managers.state.difficulty:get_challenge()
		local new_challenge = modify_challenge_resistance_scale[challenge][1]
		local new_resistance = modify_challenge_resistance_scale[challenge][2]

		Managers.state.difficulty:set_challenge(new_challenge)
		Managers.state.difficulty:set_resistance(new_resistance)
	end

	local horde_timer_modifier = modify_settings.horde_timer_modifier

	if horde_timer_modifier then
		self._horde_pacing:set_timer_modifier(horde_timer_modifier)
	end

	local required_horde_travel_distance = modify_settings.required_horde_travel_distance

	if required_horde_travel_distance then
		self._horde_pacing:set_override_required_travel_distance(required_horde_travel_distance)
	end

	local specials_timer_modifier = modify_settings.specials_timer_modifier

	if specials_timer_modifier then
		self._specials_pacing:set_timer_modifier(specials_timer_modifier)
	end

	local max_alive_specials_multiplier = modify_settings.max_alive_specials_multiplier

	if max_alive_specials_multiplier then
		self._specials_pacing:set_max_alive_specials_multiplier(max_alive_specials_multiplier)
	end

	local chance_of_coordinated_strike = modify_settings.chance_of_coordinated_strike

	if chance_of_coordinated_strike then
		self._specials_pacing:set_chance_of_coordinated_strike(chance_of_coordinated_strike)
	end

	local specials_always_move_timer = modify_settings.specials_always_move_timer

	if specials_always_move_timer then
		self._specials_pacing:set_always_move_timer(specials_always_move_timer)
	end

	local specials_move_timer_when_challenge_rating_above = modify_settings.specials_move_timer_when_challenge_rating_above

	if specials_move_timer_when_challenge_rating_above then
		self._specials_pacing:set_move_timer_when_challenge_rating_above(specials_move_timer_when_challenge_rating_above)
	end

	local max_of_same_override = modify_settings.max_of_same_override

	if max_of_same_override then
		self._specials_pacing:set_max_of_same_override(max_of_same_override)
	end

	local monsters_per_travel_distance, monster_breed_name, monster_spawn_type = modify_settings.monsters_per_travel_distance, modify_settings.monster_breed_name, modify_settings.monster_spawn_type

	if monsters_per_travel_distance and monster_breed_name then
		self._monster_pacing:fill_spawns_by_travel_distance(monster_breed_name, monster_spawn_type, monsters_per_travel_distance)
	end

	local boss_patrols_per_travel_distance = modify_settings.boss_patrols_per_travel_distance

	if boss_patrols_per_travel_distance then
		self._monster_pacing:fill_boss_patrols_by_travel_distance(boss_patrols_per_travel_distance)
	end

	local override_faction = modify_settings.override_faction

	if override_faction then
		self._roamer_pacing:override_faction(override_faction)
	end

	local num_encampments_override = modify_settings.num_encampments_override
	local encampments_override_chance = modify_settings.encampments_override_chance

	if num_encampments_override and encampments_override_chance then
		self._roamer_pacing:num_encampments_override(num_encampments_override, encampments_override_chance)
	end

	local override_all_roamer_packs = modify_settings.override_all_roamer_packs

	if override_all_roamer_packs then
		self._roamer_pacing:override_all_roamer_packs(override_all_roamer_packs)
	end

	local override_num_roamer_range = modify_settings.override_num_roamer_range

	if override_num_roamer_range then
		self._roamer_pacing:override_num_roamer_range(override_num_roamer_range)
	end

	local override_roamer_packs = modify_settings.override_roamer_packs

	if override_roamer_packs then
		self._roamer_pacing:override_roamer_packs(override_roamer_packs)
	end

	local monster_health_modifier = modify_settings.monster_health_modifier

	if monster_health_modifier then
		self._monster_pacing:set_health_modifier(monster_health_modifier)
	end

	local override_trickle_horde_compositions = modify_settings.override_trickle_horde_compositions

	if override_trickle_horde_compositions then
		self._horde_pacing:override_trickle_horde_compositions(override_trickle_horde_compositions)
	end

	local replace_terror_event_tags = modify_settings.replace_terror_event_tags

	if replace_terror_event_tags then
		Managers.state.terror_event:replace_terror_event_tags(replace_terror_event_tags)
	end

	local replace_excluded_terror_event_tags = modify_settings.replace_excluded_terror_event_tags

	if replace_excluded_terror_event_tags then
		Managers.state.terror_event:replace_excluded_terror_event_tags(replace_excluded_terror_event_tags)
	end

	local specials_required_challenge_rating = modify_settings.specials_required_challenge_rating

	if specials_required_challenge_rating then
		self._specials_pacing:set_required_challenge_rating(specials_required_challenge_rating)
	end

	local specials_monster_spawn_config = modify_settings.specials_monster_spawn_config

	if specials_monster_spawn_config then
		self._specials_pacing:set_monster_spawn_config(specials_monster_spawn_config)
	end

	local require_aggro_event = modify_settings.require_aggro_event

	if require_aggro_event then
		self._should_send_aggro_event = true
	end

	local num_monsters_override = modify_settings.num_monsters_override

	if num_monsters_override then
		self._monster_pacing:set_num_monsters_override(num_monsters_override)
	end

	local num_witches_override = modify_settings.num_witches_override

	if num_witches_override then
		self._monster_pacing:set_num_witches_override(num_witches_override)
	end

	local num_boss_patrol_override = modify_settings.num_boss_patrol_override

	if num_boss_patrol_override then
		self._monster_pacing:set_num_boss_patrol_override(num_boss_patrol_override)
	end

	local num_captains_override = modify_settings.num_captains_override

	if num_captains_override then
		self._monster_pacing:set_num_captains_override(num_captains_override)
	end

	local tag_limit_bonus = modify_settings.tag_limit_bonus

	if tag_limit_bonus then
		self:set_roamer_tag_limit_bonus(tag_limit_bonus)
	end

	local terror_event_point_multiplier = modify_settings.terror_event_point_multiplier

	if terror_event_point_multiplier then
		Managers.state.terror_event:set_terror_event_point_modifier(terror_event_point_multiplier)
	end

	local terror_event_max_point_multiplier = modify_settings.terror_event_max_point_multiplier

	if terror_event_max_point_multiplier then
		Managers.state.terror_event:set_max_points_modifer(terror_event_max_point_multiplier)
	end

	local override_allowed_spawn_types = modify_settings.override_allowed_spawn_types

	if override_allowed_spawn_types then
		self:override_allowed_spawn_types(override_allowed_spawn_types)
	end

	local tension_modifier = modify_settings.tension_modifier

	if tension_modifier then
		self._tension_modifier = tension_modifier
	end

	local ramp_duration_modifier = modify_settings.ramp_duration_modifier

	if ramp_duration_modifier then
		self._ramp_duration_modifier = ramp_duration_modifier
	end

	local is_auric = modify_settings.is_auric

	if is_auric then
		self._is_auric = is_auric
	end

	local auto_event_template = modify_settings.auto_event_template

	if auto_event_template then
		self:set_auto_event_template(auto_event_template)
	end

	if modify_settings.grudge_marks_config then
		self._grudge_marks_config = modify_settings.grudge_marks_config
	end
end

PacingManager.aggro_roamer_zone_range = function (self, target_unit, range)
	self._roamer_pacing:aggro_zone_range(target_unit, range)
end

local RADIUS_RESULT = {}

PacingManager.aggro_all_within_radius = function (self, position, radius)
	local side_system = Managers.state.extension:system("side_system")
	local side = side_system:get_side_from_name("villains")
	local target_side_names = side:relation_side_names("allied")

	table.clear(RADIUS_RESULT)

	local broadphase_system = Managers.state.extension:system("broadphase_system")
	local broadphase = broadphase_system.broadphase
	local num_results = broadphase.query(broadphase, position, radius, RADIUS_RESULT, target_side_names)

	for i = 1, num_results do
		local enemy = RADIUS_RESULT[i]
		local perception_extension = ScriptUnit.has_extension(enemy, "perception_system")

		if perception_extension then
			MinionPerception.attempt_aggro(perception_extension)
		end
	end
end

PacingManager.allow_nav_tag_layer = function (self, layer_name, layer_allowed)
	local roamer_pacing = self._roamer_pacing

	if roamer_pacing:is_traverse_logic_initialized() then
		roamer_pacing:allow_nav_tag_layer(layer_name, layer_allowed)
	end
end

PacingManager.start_terror_trickle = function (self, template_name, spawner_group)
	self._horde_pacing:start_terror_trickle(template_name, spawner_group)
end

PacingManager.is_decaying_tension = function (self)
	return self._is_decaying_tension
end

PacingManager.current_faction = function (self, optional_side_name)
	local side_name = optional_side_name or self._side_name

	if side_name == self._side_name then
		return self._roamer_pacing:current_faction()
	else
		return self._side_sub_faction_types[side_name][1]
	end
end

PacingManager.current_density_type = function (self)
	return self._roamer_pacing:current_density_type()
end

PacingManager.try_inject_special = function (self, breed_name, optional_prefered_spawn_direction, optional_target_unit, optional_spawner_group, optional_ignore_allowance, optional_is_prevention, optional_is_loner_prevention, optional_auto_event_id)
	local success = self._specials_pacing:try_inject_special(breed_name, optional_prefered_spawn_direction, optional_target_unit, optional_spawner_group, optional_ignore_allowance, optional_is_prevention, optional_is_loner_prevention, optional_auto_event_id)

	return success
end

PacingManager.max_num_specials = function (self)
	return self._specials_pacing:max_num_specials()
end

PacingManager.get_num_specials_owned_by_auto_event = function (self, auto_event_id)
	return self._specials_pacing:get_num_specials_owned_by_auto_event(auto_event_id)
end

PacingManager.get_grudge_marks_config = function (self)
	return self._grudge_marks_config
end

PacingManager.should_use_grudge_marks_backend_data = function (self)
	return self._grudge_marks_backend_config ~= nil and self._grudge_marks_backend_templates ~= nil
end

PacingManager.grudge_marks_promise_pending = function (self)
	local promise = self._grudge_marks_backend_promise

	return promise and promise:is_pending()
end

PacingManager.get_grudge_marks_backend_data = function (self)
	return self._grudge_marks_backend_config, self._grudge_marks_backend_templates
end

PacingManager._init_grudge_marks = function (self)
	if not self._is_server then
		return
	end

	self._grudge_marks_config = GrudgeMarksUtils.get_config_by_difficulty()

	if not grudge_marks_rules.fetch_backend_settings then
		return
	end

	local grudge_marks_backend_key = GrudgeMarksUtils.get_config_key()

	if grudge_marks_backend_key then
		self._promise_container = PromiseContainer:new()
		self._grudge_marks_backend_promise = self:fetch_grudge_marks_template(grudge_marks_backend_key)
	end
end

PacingManager._poll_grudge_marks_backend_promise = function (self)
	local promise = self._grudge_marks_backend_promise

	if not promise or promise:is_pending() then
		return
	end

	self._grudge_marks_backend_promise = nil

	local backend_return_table = promise:is_fulfilled() and promise.value
	local use_backend, backend_config, backend_templates

	if backend_return_table and not table.is_empty(backend_return_table) then
		backend_config = backend_return_table.config
		backend_templates = backend_return_table.templates
		use_backend = not backend_return_table.use_local
	end

	if use_backend and backend_config and backend_templates then
		self._grudge_marks_backend_config = backend_config
		self._grudge_marks_backend_templates = backend_templates
	end
end

PacingManager.fetch_grudge_marks_template = function (self, template_name, version)
	return self._promise_container:cancel_on_destroy(Managers.data_service.grudge_marks:get_grudge_marks_settings_by_template(template_name, version)):catch(function (error)
		Log.error("PacingManager", "Failed retrieve grudge marks template from Backend. Error: %s", table.tostring(error, 3))
	end)
end

PacingManager.refund_special_slot = function (self)
	return self._specials_pacing:refund_special_slot()
end

PacingManager.freeze_specials_pacing = function (self, enabled)
	self._specials_pacing:freeze(enabled)

	self._frozen_spawn_types.specials = enabled
end

PacingManager.pause_special_surges = function (self, should_pause)
	self._specials_pacing:pause_surges(should_pause)
end

PacingManager.pause_monster_specials = function (self, should_pause)
	self._specials_pacing:pause_monster_specials(should_pause)
end

PacingManager.set_auto_event_template = function (self, auto_event_template_name)
	self._auto_event:swap_auto_event_template(auto_event_template_name)
end

PacingManager.restore_auto_event_template = function (self)
	self._auto_event:restore_auto_event_template()
end

PacingManager.update_only_injected_slots = function (self, should_update_only_injected)
	return self._specials_pacing:update_only_injected_slots(should_update_only_injected)
end

PacingManager.roamer_traverse_logic = function (self)
	return self._roamer_pacing:traverse_logic()
end

PacingManager.set_roamer_tag_limit_bonus = function (self, tag_limit_bonus)
	return self._roamer_pacing:set_tag_limit_bonus(tag_limit_bonus)
end

PacingManager.get_backend_pacing_control_flag = function (self, flag)
	return self._backend_pacing_control and self._backend_pacing_control[flag]
end

PacingManager.activate_hard_mode = function (self)
	self._hard_mode = true

	Managers.telemetry_events:hard_mode_activated()
end

PacingManager.has_hard_mode = function (self)
	return self._hard_mode
end

PacingManager.is_auric = function (self)
	return self._is_auric
end

PacingManager.set_minion_listening_for_player_deaths = function (self, unit, statistics_component, set)
	if set then
		self._minions_listening_for_player_deaths[unit] = statistics_component
	else
		self._minions_listening_for_player_deaths[unit] = nil
	end
end

PacingManager.get_minions_listening_for_player_deaths = function (self)
	return self._minions_listening_for_player_deaths
end

PacingManager.set_specials_timing_multiplier = function (self, modifier)
	return self._specials_pacing:set_timer_multiplier(modifier)
end

PacingManager.set_specials_force_move_timer = function (self, should_force_move_timer)
	return self._specials_pacing:set_force_move_timer(should_force_move_timer)
end

PacingManager.set_specials_max_alive_bonus_multiplier = function (self, multiplier)
	return self._specials_pacing:set_max_alive_specials_bonus_multiplier(multiplier)
end

PacingManager.set_ramp_up_enabled = function (self, is_enabled)
	self._ramp_up_enabled = is_enabled
end

PacingManager.force_coordinated_special_strike = function (self, timer, num_breeds)
	self._specials_pacing:force_coordinated_strike(timer, num_breeds)
end

PacingManager.state_duration = function (self)
	if not self._state_entered_t then
		return 0
	end

	local t = Managers.time:time("gameplay")
	local state_duration = t - self._state_entered_t

	return state_duration
end

PacingManager.low_state_duration = function (self)
	if not self._low_state_entered_t then
		return 0
	end

	local t = Managers.time:time("gameplay")
	local state_duration = t - self._low_state_entered_t

	return state_duration
end

PacingManager.set_specials_pacing_spawner_groups = function (self, spawner_groups)
	self._specials_pacing:set_spawner_groups(spawner_groups)
end

PacingManager.reset_specials_pacing_spawner_groups = function (self)
	self._specials_pacing:set_spawner_groups(nil)
end

PacingManager.remove_monsters_behind_pos = function (self, pos)
	self._monster_pacing:remove_monsters_behind_pos(pos)
end

PacingManager.reset_traveled_this_frame = function (self)
	self._horde_pacing:reset_traveled_this_frame()
	self._specials_pacing:reset_traveled_this_frame()
end

PacingManager.heat = function (self)
	return self._heat_pacing:heat()
end

PacingManager.max_heat = function (self)
	return self._heat_pacing:max_heat()
end

PacingManager.set_new_heat_stage = function (self, ...)
	self._heat_pacing:set_new_heat_stage(...)
end

PacingManager.disable_heat_decay = function (self)
	return self._heat_pacing:disable_heat_decay()
end

PacingManager.current_stage_name = function (self)
	return self._heat_pacing:current_stage_name()
end

PacingManager.set_heat_decay_rate = function (self, new_decay_rate)
	self._heat_pacing:set_heat_decay_rate(new_decay_rate)
end

PacingManager.request_extraction_wait_time = function (self, extraction_type)
	return self._heat_pacing:request_extraction_wait_time(extraction_type)
end

PacingManager.get_table_entry_by_heat_stage = function (self, t)
	return self._heat_pacing:get_table_entry_by_heat_stage(t)
end

PacingManager.add_heat_from_event = function (self, ...)
	self._heat_pacing:add_heat_from_event(...)
end

PacingManager.add_heat_by_type = function (self, ...)
	self._heat_pacing:add_heat_by_type(...)
end

PacingManager.add_on_aggro_heat = function (self, heat_type, unit)
	self._heat_pacing:add_on_aggro_heat(heat_type, unit)
end

PacingManager.get_random_heat_generating_player = function (self)
	return self._heat_pacing:get_random_heat_generating_player()
end

PacingManager.get_target_player_heat = function (self, target_unit)
	return self._heat_pacing:_get_target_player_heat(target_unit)
end

PacingManager.heat_active = function (self)
	return self._heat_pacing:active()
end

PacingManager.heat_horde_allowance = function (self)
	return self._heat_pacing:heat_horde_allowance()
end

PacingManager.expedition_extraction_status = function (self)
	return self._heat_pacing:expedition_extraction_status()
end

PacingManager.heat_trickle_should_patrol = function (self)
	local should_patrol = self._heat_pacing:heat_trickle_should_patrol()

	return should_patrol
end

PacingManager.exp_random_position_away_from_players = function (self, side_id)
	local furthest_location = self._heat_pacing:exp_random_position_away_from_players(1)

	return furthest_location
end

PacingManager.lower_heat_on_oppertunity = function (self, heat_reduction_type)
	self._heat_pacing:lower_heat_on_oppertunity(heat_reduction_type)
end

PacingManager.set_trickle_horde_modifers = function (self, params)
	self._horde_pacing:set_trickle_horde_modifers(params)
end

return PacingManager
