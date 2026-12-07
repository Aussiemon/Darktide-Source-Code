-- chunkname: @scripts/managers/mutator/mutators/mutator_gameplay/mutator_gameplay_live_event_saints_grudge.lua

require("scripts/managers/mutator/mutators/mutator_gameplay/mutator_gameplay_base")

local FixedFrame = require("scripts/utilities/fixed_frame")
local EnemyCompositions = require("scripts/settings/live_event/live_event_enemy_compositions/live_event_saints_grudge_enemy_compositions")
local MainPathQueries = require("scripts/utilities/main_path_queries")
local NavQueries = require("scripts/utilities/nav_queries")
local PerceptionSettings = require("scripts/settings/perception/perception_settings")
local GrudgeMarksConfigs = require("scripts/settings/boss/grudge_marks/grudge_marks_configs")
local aggro_states = PerceptionSettings.aggro_states
local TARGET_SIDE_ID = 1
local ENEMY_SIDE_ID = 2
local SPAWN_AHEAD_DISTANCE = {
	30,
	40,
}
local SPAWN_AHEAD_DISTANCE_STEP = 2
local MONSTER_SPAWNER_AHEAD_DISTANCE = {
	20,
	60,
}
local MONSTER_SPAWNER_SPAWN_TYPE = "monsters"
local NAV_MESH_ABOVE, NAV_MESH_BELOW = 5, 5
local MAIN_PATH_NAV_ABOVE, MAIN_PATH_NAV_BELOW, MAIN_PATH_NAV_LATERAL = 2, 2, 3
local MAIN_PATH_DISTANCE_FROM_NAV_MESH_EDGE = 1
local HORDE_TEMPLATE_KEY = "flood_horde"
local OPTIONAL_HEALTH_MODIFIER = 1.5
local SHRINE_COMPLETED_LEVEL_EVENT = "saints_grudge_shrine_completed"
local SHRINE_START_NOTIFICATION_KEY = "shrine_event_start_notification"
local BOSS_SPAWN_RETRY_INTERVAL = 1
local BOSS_DAMAGE_BRACKETS_BUFF = "live_event_saints_grudge_boss_damage_brackets"
local BOSS_POOL = {
	"renegade_captain",
	"cultist_captain",
	"chaos_plague_ogryn",
	"chaos_spawn",
	"chaos_beast_of_nurgle",
}
local _temp_spawner_positions = {}
local MutatorGameplayLiveEventSaintsGrudge = class("MutatorGameplayLiveEventSaintsGrudge", "MutatorGameplayBase")

MutatorGameplayLiveEventSaintsGrudge.init = function (self, owner, settings, triggered_by_level)
	MutatorGameplayLiveEventSaintsGrudge.super.init(self, owner, settings, triggered_by_level)

	self._level_translation = Vector3Box(Matrix4x4.translation(Level.pose(self._level)))

	if not self._is_server then
		return
	end

	Managers.event:register(self, "saints_shrine_interact_success", "_shrine_interaction_success")
end

MutatorGameplayLiveEventSaintsGrudge.destroy = function (self)
	if self._is_server then
		Managers.event:unregister(self, "saints_shrine_interact_success")
		Managers.event:unregister(self, "on_minion_death_event")
		self:_end_auto_event()
	end

	MutatorGameplayLiveEventSaintsGrudge.super.destroy(self)
end

MutatorGameplayLiveEventSaintsGrudge._shrine_interaction_success = function (self, triggered_on_level)
	if self._level ~= triggered_on_level then
		return
	end

	if not self._is_server then
		return
	end

	Managers.event:unregister(self, "saints_shrine_interact_success")
	self:show_objective_popup_notification(SHRINE_START_NOTIFICATION_KEY)
	self:_spawn_enemy_composition(self:_get_enemy_composition())

	self._owner.scratchpad.shrines_completed = (self._owner.scratchpad.shrines_completed or 0) + 1

	if not self:_try_start_boss_fight() then
		self._waiting_for_boss_spawn = true
	end
end

MutatorGameplayLiveEventSaintsGrudge._try_start_boss_fight = function (self)
	local boss_unit = self:_spawn_event_boss()

	if not boss_unit then
		return false
	end

	self._waiting_for_boss_spawn = false
	self._boss_unit = boss_unit

	Managers.event:register(self, "on_minion_death_event", "_on_minion_death_event")

	self._auto_event_id = Managers.state.pacing:request_auto_event({
		node_id = math.uuid(),
		worldposition = self._level_translation:unbox(),
	})

	return true
end

MutatorGameplayLiveEventSaintsGrudge._on_minion_death_event = function (self, unit, breed)
	if not self._boss_unit or unit ~= self._boss_unit then
		return
	end

	self:_on_boss_dead()
end

MutatorGameplayLiveEventSaintsGrudge._on_boss_dead = function (self)
	self._boss_unit = nil

	self:_end_auto_event()
	Managers.event:trigger("saints_grudge_shrine_challenge_completed")
	Level.trigger_event(self._level, SHRINE_COMPLETED_LEVEL_EVENT)
	Managers.event:unregister(self, "on_minion_death_event")
	Managers.stats:record_team("hook_saints_grudge_shrine_challenge_completed")
	Managers.event:trigger("mutator_gameplay_stop_module", self._level)
end

MutatorGameplayLiveEventSaintsGrudge._end_auto_event = function (self)
	local auto_event_id = self._auto_event_id

	if not auto_event_id then
		return
	end

	self._auto_event_id = nil

	local pacing_manager = Managers.state.pacing

	if pacing_manager then
		pacing_manager:request_auto_event_end(auto_event_id, true)
	end
end

MutatorGameplayLiveEventSaintsGrudge._get_enemy_composition = function (self)
	local keys = self:_get_composition_keys()
	local key, _, index = math.random_array_entry(keys)

	table.swap_delete(keys, index)

	return EnemyCompositions[key]
end

MutatorGameplayLiveEventSaintsGrudge._get_composition_keys = function (self)
	local keys = self._owner.scratchpad.enemy_composition_keys

	if keys and #keys > 0 then
		return keys
	end

	local enemy_composition_keys = {}

	for k, _ in pairs(EnemyCompositions) do
		enemy_composition_keys[#enemy_composition_keys + 1] = k
	end

	self._owner.scratchpad.enemy_composition_keys = enemy_composition_keys

	return enemy_composition_keys
end

MutatorGameplayLiveEventSaintsGrudge.update = function (self, dt, t)
	if self._waiting_for_boss_spawn and t >= (self._next_boss_spawn_attempt_t or 0) then
		self._next_boss_spawn_attempt_t = t + BOSS_SPAWN_RETRY_INTERVAL

		self:_try_start_boss_fight()
	end
end

MutatorGameplayLiveEventSaintsGrudge._spawn_enemy_composition = function (self, composition_template)
	if not self._is_server then
		return
	end

	local current_faction = Managers.state.pacing:current_faction()
	local compositions = composition_template[current_faction]

	if not compositions or #compositions < 1 then
		return
	end

	local random_index = math.random(1, #compositions)
	local chosen_compositions = compositions[random_index]
	local chosen_compositions_by_resistance = Managers.state.difficulty:get_table_entry_by_resistance(chosen_compositions)

	Managers.state.horde:horde(HORDE_TEMPLATE_KEY, HORDE_TEMPLATE_KEY, ENEMY_SIDE_ID, TARGET_SIDE_ID, chosen_compositions_by_resistance)
end

MutatorGameplayLiveEventSaintsGrudge._find_spawn_position = function (self, ahead_unit, ahead_travel_distance)
	local nav_world = Managers.state.nav_mesh:nav_world()

	if ahead_unit then
		local spawner_position = self:_find_monster_spawner_position(ahead_travel_distance)

		if spawner_position then
			return spawner_position
		end

		local min_offset, max_offset = SPAWN_AHEAD_DISTANCE[1], SPAWN_AHEAD_DISTANCE[2]
		local range = max_offset - min_offset
		local start_step = math.random(0, range)

		for step = 0, range, SPAWN_AHEAD_DISTANCE_STEP do
			local offset = min_offset + (start_step + step) % (range + 1)
			local ahead_position = MainPathQueries.position_from_distance(ahead_travel_distance + offset)
			local on_mesh = ahead_position and self:_main_path_position_on_mesh(nav_world, ahead_position)

			if on_mesh then
				return on_mesh
			end
		end
	end

	local shrine_position = self._level_translation:unbox()
	local shrine_main_path_position = Managers.state.main_path:closest_main_path_position(shrine_position, true)
	local on_mesh = shrine_main_path_position and self:_main_path_position_on_mesh(nav_world, shrine_main_path_position)

	if on_mesh then
		return on_mesh
	end

	return NavQueries.position_on_mesh(nav_world, shrine_position, NAV_MESH_ABOVE, NAV_MESH_BELOW)
end

MutatorGameplayLiveEventSaintsGrudge._find_monster_spawner_position = function (self, ahead_travel_distance)
	local spawn_point_sections = Managers.state.pacing:monster_spawn_point_sections(MONSTER_SPAWNER_SPAWN_TYPE)

	if not spawn_point_sections then
		return
	end

	local min_distance = ahead_travel_distance + MONSTER_SPAWNER_AHEAD_DISTANCE[1]
	local max_distance = ahead_travel_distance + MONSTER_SPAWNER_AHEAD_DISTANCE[2]
	local positions = _temp_spawner_positions

	table.clear(positions)

	for _, section in pairs(spawn_point_sections) do
		for i = 1, #section do
			local spawn_point = section[i]
			local travel_distance = spawn_point.spawn_point_travel_distance

			if min_distance <= travel_distance and travel_distance <= max_distance then
				positions[#positions + 1] = spawn_point.position
			end
		end
	end

	local num_positions = #positions

	if num_positions == 0 then
		return
	end

	local position = positions[math.random(num_positions)]:unbox()

	table.clear(positions)

	return position
end

MutatorGameplayLiveEventSaintsGrudge._main_path_position_on_mesh = function (self, nav_world, main_path_position)
	return NavQueries.position_on_mesh_with_outside_position(nav_world, nil, main_path_position, MAIN_PATH_NAV_ABOVE, MAIN_PATH_NAV_BELOW, MAIN_PATH_NAV_LATERAL, MAIN_PATH_DISTANCE_FROM_NAV_MESH_EDGE)
end

MutatorGameplayLiveEventSaintsGrudge._spawn_event_boss = function (self)
	if not self._is_server then
		return
	end

	local ahead_target_unit, ahead_travel_distance = Managers.state.main_path:ahead_unit(TARGET_SIDE_ID)
	local spawn_position = self:_find_spawn_position(ahead_target_unit, ahead_travel_distance)

	if not spawn_position then
		return
	end

	local minion_spawn_manager = Managers.state.minion_spawn
	local param_table = minion_spawn_manager:request_param_table()

	param_table.optional_target_unit = ahead_target_unit
	param_table.optional_health_modifier = OPTIONAL_HEALTH_MODIFIER
	param_table.optional_aggro_state = aggro_states.aggroed
	param_table.optional_grudge_marks_config = GrudgeMarksConfigs.live_event_saints_grudge

	local boss_breed = math.random_array_entry(BOSS_POOL)
	local boss_unit = minion_spawn_manager:spawn_minion(boss_breed, spawn_position, Quaternion.identity(), ENEMY_SIDE_ID, param_table)

	if not boss_unit then
		return
	end

	local buff_extension = ScriptUnit.has_extension(boss_unit, "buff_system")

	if buff_extension then
		buff_extension:add_internally_controlled_buff(BOSS_DAMAGE_BRACKETS_BUFF, FixedFrame.get_latest_fixed_time())
	end

	return boss_unit
end

return MutatorGameplayLiveEventSaintsGrudge
