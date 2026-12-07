-- chunkname: @scripts/extension_systems/mission_objective/mission_objective_system.lua

require("scripts/foundation/managers/extension/extension_system_base")

local BuffSettings = require("scripts/settings/buff/buff_settings")
local MissionObjectiveCollect = require("scripts/extension_systems/mission_objective/utilities/mission_objective_collect")
local MissionObjectiveDecode = require("scripts/extension_systems/mission_objective/utilities/mission_objective_decode")
local MissionObjectiveDemolition = require("scripts/extension_systems/mission_objective/utilities/mission_objective_demolition")
local MissionObjectiveGoal = require("scripts/extension_systems/mission_objective/utilities/mission_objective_goal")
local MissionObjectiveKill = require("scripts/extension_systems/mission_objective/utilities/mission_objective_kill")
local MissionObjectiveLuggable = require("scripts/extension_systems/mission_objective/utilities/mission_objective_luggable")
local MissionObjectiveSide = require("scripts/extension_systems/mission_objective/utilities/mission_objective_side")
local MissionObjectiveTemplates = require("scripts/settings/mission_objective/mission_objective_templates")
local MissionObjectiveTimed = require("scripts/extension_systems/mission_objective/utilities/mission_objective_timed")
local MissionObjectiveZone = require("scripts/extension_systems/mission_objective/utilities/mission_objective_zone")
local WwiseGameSyncSettings = require("scripts/settings/wwise_game_sync/wwise_game_sync_settings")
local WWISE_MUSIC_STATE_NONE = WwiseGameSyncSettings.state_groups.music_game_state.none
local GLOBAL_GROUP_ID = 0
local GROUP_LOCALITIES = table.enum("global", "level", "sub_level")
local LEVEL_ID_BITS = 9
local LEVEL_ID_RANGE = 2^LEVEL_ID_BITS
local SUBLEVEL_ID_BITS = 5
local SUBLEVEL_ID_RANGE = 2^SUBLEVEL_ID_BITS
local proc_events = BuffSettings.proc_events
local mission_objectives = {
	collect = MissionObjectiveCollect,
	goal = MissionObjectiveGoal,
	decode = MissionObjectiveDecode,
	kill = MissionObjectiveKill,
	timed = MissionObjectiveTimed,
	demolition = MissionObjectiveDemolition,
	luggable = MissionObjectiveLuggable,
	zone = MissionObjectiveZone,
	side = MissionObjectiveSide,
}
local MissionObjectiveSystem = class("MissionObjectiveSystem", "ExtensionSystemBase")
local CLIENT_RPCS = {
	"rpc_start_mission_objective",
	"rpc_start_mission_objective_stage",
	"rpc_update_mission_objective_progression",
	"rpc_update_mission_objective_progression_high_fidelity",
	"rpc_update_mission_objective_second_progression",
	"rpc_update_mission_objective_increment",
	"rpc_end_mission_objective",
	"rpc_reset_mission_objective",
	"rpc_add_objective_marker",
	"rpc_remove_objective_marker",
	"rpc_mission_objective_show_ui",
	"rpc_mission_objective_set_ui_state",
	"rpc_mission_objective_show_counter",
	"rpc_mission_objective_show_bar",
	"rpc_mission_objective_show_timer",
	"rpc_mission_objective_override_ui_string",
	"rpc_mission_sound_event",
}

local function create_objective_group()
	return {
		active_objectives = {},
		level_end_objectives = {},
		objective_registered_synchronizer = {},
		objective_registered_units = {},
	}
end

MissionObjectiveSystem.init = function (self, context, system_init_data, ...)
	MissionObjectiveSystem.super.init(self, context, system_init_data, ...)

	self._is_server = context.is_server
	self._default_group_locality = GROUP_LOCALITIES.global

	if Managers.mechanism:mechanism_name() == "expedition" then
		self._default_group_locality = GROUP_LOCALITIES.level
	end

	self._objective_groups = {
		[GLOBAL_GROUP_ID] = create_objective_group(),
	}
	self._objective_end_cb = {}
	self._active_objectives = {}
	self._synced_progressions = {}
	self._synced_second_progressions = {}
	self._synced_increments = {}
	self._synced_max_increments = {}
	self._game_session = Managers.state.game_session
	self._objective_definitions = {}
	self._new_ui_strings = {}
	self._music_event_listener = nil

	local network_event_delegate = context.network_event_delegate

	if not self._is_server then
		network_event_delegate:register_session_events(self, unpack(CLIENT_RPCS))
	end

	self._level_name = context.level_name

	local mission = system_init_data.mission

	self:_load_definitions(mission)
end

MissionObjectiveSystem.destroy = function (self, ...)
	if not self._is_server then
		self._network_event_delegate:unregister_events(unpack(CLIENT_RPCS))
	end

	MissionObjectiveSystem.super.destroy(self, ...)
end

MissionObjectiveSystem._load_definitions = function (self, mission)
	local objective_definitions = self._objective_definitions

	table.clear(objective_definitions)
	table.merge(objective_definitions, MissionObjectiveTemplates.common.objectives)

	if mission and mission.objectives then
		table.merge(objective_definitions, MissionObjectiveTemplates[mission.objectives].objectives)
	end

	local side_mission = Managers.state.mission:side_mission()

	if side_mission then
		table.merge(objective_definitions, MissionObjectiveTemplates.side_mission.objectives)
	end
end

MissionObjectiveSystem.objective_definition = function (self, objective_name)
	return self._objective_definitions[objective_name]
end

MissionObjectiveSystem.get_override_group_id_from_objective = function (self, objective_name)
	local objective_definitions = self._objective_definitions[objective_name]

	return objective_definitions and objective_definitions.group_id
end

MissionObjectiveSystem.group_locality = function (self, override_group_locality)
	return override_group_locality or self._default_group_locality
end

MissionObjectiveSystem.group_id_from_level = function (level, group_locality)
	if level and group_locality ~= GROUP_LOCALITIES.global then
		local level_id, sublevel_id = Managers.state.unit_spawner:index_by_level(level)

		if level_id then
			local packed_sublevel_id = 0

			if group_locality == GROUP_LOCALITIES.sub_level and sublevel_id then
				packed_sublevel_id = sublevel_id
			end

			return level_id + LEVEL_ID_RANGE * packed_sublevel_id
		end
	end

	return GLOBAL_GROUP_ID
end

MissionObjectiveSystem.get_objective_group_id_from_unit = function (self, unit, override_group_locality)
	local level = unit and Unit.level(unit)

	return MissionObjectiveSystem.group_id_from_level(level, self:group_locality(override_group_locality))
end

MissionObjectiveSystem.get_objective_group_id_from_level = function (self, level, override_group_locality)
	return MissionObjectiveSystem.group_id_from_level(level, self:group_locality(override_group_locality))
end

MissionObjectiveSystem._get_objective_group = function (self, group_id, add_if_new)
	group_id = group_id or GLOBAL_GROUP_ID

	if add_if_new and not self._objective_groups[group_id] then
		self._objective_groups[group_id] = create_objective_group()
	end

	return self._objective_groups[group_id]
end

MissionObjectiveSystem.pre_update = function (self, dt, t)
	if self._is_server then
		for _, objective_group in pairs(self._objective_groups) do
			local active_group_objectives = objective_group.active_objectives

			for _, objective in pairs(active_group_objectives) do
				objective:clear_invalid_units()
			end
		end
	end
end

MissionObjectiveSystem.update = function (self, system_context, dt, t)
	if self._is_server then
		for group_id, objective_group in pairs(self._objective_groups) do
			local active_group_objectives = objective_group.active_objectives

			for objective_name, objective in pairs(active_group_objectives) do
				if not objective:is_updated_externally() then
					objective:update(dt)
					objective:update_progression()
					self:_propagate_objective_progression(objective)

					local ready_to_end = objective:max_progression_achieved()

					if ready_to_end and not objective:evaluate_at_level_end() then
						self:end_mission_objective(objective_name, group_id)
					end
				end
			end
		end
	end
end

MissionObjectiveSystem.start_mission_objective = function (self, objective_name, group_id, progression, second_progression, increment, max_incremented, stage)
	group_id = group_id or self:get_override_group_id_from_objective(objective_name) or GLOBAL_GROUP_ID
	progression = progression or 0
	second_progression = second_progression or 0
	increment = increment or 0
	stage = stage or 1

	local mission_objective_data = self._objective_definitions[objective_name]

	if not mission_objective_data then
		return
	end

	if self:is_current_active_objective(objective_name, group_id) then
		return
	end

	if self._is_server then
		local objective_name_id = NetworkLookup.mission_objective_names[objective_name]

		self:send_rpc_to_clients("rpc_start_mission_objective", objective_name_id, group_id, progression, second_progression, increment, max_incremented or -1, stage)
	end

	local objective = self:_setup_mission_objective(objective_name, group_id)

	objective:start_stage(stage)
	objective:set_increment(increment)

	if max_incremented then
		objective:set_max_increment(max_incremented)
	end

	objective:set_progression(progression)
	objective:set_second_progression(second_progression)
	Managers.event:trigger("event_mission_objective_start", objective)

	if self._is_server then
		local players = Managers.player:players()

		for _, player in pairs(players) do
			Managers.telemetry_events:player_started_objective(player, objective_name)
		end
	end

	self._active_objectives[objective] = false

	local mission_objective_type = mission_objective_data.mission_objective_type

	return objective
end

MissionObjectiveSystem._setup_mission_objective = function (self, objective_name, group_id)
	local objective_group = self:_get_objective_group(group_id, true)
	local mission_objective_data = self._objective_definitions[objective_name]
	local mission_objective_type = mission_objective_data.mission_objective_type
	local active_objectives_group = objective_group.active_objectives
	local objective = active_objectives_group[objective_name]

	objective = mission_objectives[mission_objective_type]:new()
	active_objectives_group[objective_name] = objective

	if mission_objective_data.evaluate_at_level_end then
		objective_group.level_end_objectives[objective_name] = objective
	end

	local registered_units = objective_group.objective_registered_units[objective_name]
	local synchronizer_unit = objective_group.objective_registered_synchronizer[objective_name]

	objective:start_objective(mission_objective_data, group_id, registered_units, synchronizer_unit)

	return objective
end

MissionObjectiveSystem.start_mission_objective_stage = function (self, objective_name, group_id, stage)
	group_id = group_id or GLOBAL_GROUP_ID

	local objective_group = self:_get_objective_group(group_id)

	if self._is_server then
		local objective_name_id = NetworkLookup.mission_objective_names[objective_name]

		self:send_rpc_to_clients("rpc_start_mission_objective_stage", objective_name_id, group_id, stage)
	end

	local objective = objective_group.active_objectives[objective_name]

	objective:start_stage(stage)
end

MissionObjectiveSystem.evaluate_level_end_objectives = function (self)
	for group_id, objective_group in pairs(self._objective_groups) do
		local group_level_end_objectives = objective_group.level_end_objectives

		for objective_name, objective in pairs(group_level_end_objectives) do
			local completed = objective:max_progression_achieved()

			if completed then
				self:end_mission_objective(objective_name, group_id)
			end
		end
	end
end

MissionObjectiveSystem.evaluate_location_objectives = function (self)
	local objective_definitions = self._objective_definitions

	for group_id, objective_group in pairs(self._objective_groups) do
		local active_objectives = objective_group.active_objectives

		for objective_name, objective in pairs(active_objectives) do
			if not objective:persistent_between_locations() then
				self:end_mission_objective(objective_name, group_id)
			end
		end

		local objective_registered_synchronizer = objective_group.objective_registered_synchronizer

		for objective_name, objective_synchronizer_unit in pairs(objective_registered_synchronizer) do
			if not objective_definitions[objective_name].persistent_between_locations then
				objective_registered_synchronizer[objective_name] = nil
			end
		end

		local objective_registered_units = objective_group.objective_registered_units

		for objective_name, objective_units in pairs(objective_registered_units) do
			if not objective_definitions[objective_name].persistent_between_locations then
				table.clear(objective_registered_units[objective_name])
			end
		end
	end
end

MissionObjectiveSystem.end_mission_objective = function (self, objective_name, group_id)
	group_id = group_id or GLOBAL_GROUP_ID

	local objective_group = self:_get_objective_group(group_id)
	local active_objectives = objective_group.active_objectives
	local objective = active_objectives[objective_name]

	if not objective then
		return
	end

	local synchronizer_unit = objective_group.objective_registered_synchronizer[objective_name]

	if synchronizer_unit then
		local synchronizer_extension = ScriptUnit.extension(synchronizer_unit, "event_synchronizer_system")

		synchronizer_extension:stop()
	end

	local is_side_mission = objective:is_side_mission()

	if self._is_server then
		local objective_name_id = NetworkLookup.mission_objective_names[objective_name]

		self:send_rpc_to_clients("rpc_end_mission_objective", objective_name_id, group_id)
	end

	Managers.event:trigger("event_remove_mission_objective", objective, "completed")
	objective:end_objective()
	objective:delete()

	active_objectives[objective_name] = nil
	self._active_objectives[objective] = nil

	if self._objective_end_cb[objective] then
		self._objective_end_cb[objective]()

		self._objective_end_cb[objective] = nil
	end

	if self._is_server then
		local players = Managers.player:players()

		for _, player in pairs(players) do
			if is_side_mission then
				self:_proc_side_mission_objective_complete_buffs(player)
			end

			Managers.telemetry_events:player_completed_objective(player, objective_name)
		end
	end
end

MissionObjectiveSystem.reset_mission_objective = function (self, objective_name, group_id)
	group_id = group_id or GLOBAL_GROUP_ID

	local objective_group = self:_get_objective_group(group_id)
	local active_objectives = objective_group.active_objectives
	local objective = active_objectives[objective_name]
	local synchronizer_unit = objective_group.objective_registered_synchronizer[objective_name]

	if synchronizer_unit then
		local synchronizer_extension = ScriptUnit.extension(synchronizer_unit, "event_synchronizer_system")

		synchronizer_extension:reset()
	end

	if objective then
		if self._is_server then
			local objective_name_id = NetworkLookup.mission_objective_names[objective_name]

			self:send_rpc_to_clients("rpc_reset_mission_objective", objective_name_id, group_id)
		end

		Managers.event:trigger("event_remove_mission_objective", objective, "reset")
		objective:end_objective()
		objective:delete()

		active_objectives[objective_name] = nil
		self._active_objectives[objective] = nil

		if self._objective_end_cb[objective] then
			self._objective_end_cb[objective] = nil
		end
	end
end

MissionObjectiveSystem._proc_side_mission_objective_complete_buffs = function (self, player)
	local player_unit = player.player_unit

	if not player_unit then
		return
	end

	local buff_extension = ScriptUnit.extension(player_unit, "buff_system")
	local param_table = buff_extension:request_proc_event_param_table()

	if param_table then
		param_table.unit = player_unit

		buff_extension:add_proc_event(proc_events.on_side_mission_objective_complete, param_table)
	end
end

MissionObjectiveSystem.external_update_mission_objective = function (self, objective_name, group_id, dt, increment)
	group_id = group_id or GLOBAL_GROUP_ID

	local objective_group = self:_get_objective_group(group_id)

	if self._is_server then
		local objective = objective_group.active_objectives[objective_name]

		if not objective then
			return
		end

		objective:update(dt)
		objective:update_increment(increment)
		objective:update_progression()
		self:_propagate_objective_progression(objective)
		self:propagate_objective_increment(objective)

		if objective:max_progression_achieved() and not objective:evaluate_at_level_end() then
			self:end_mission_objective(objective_name, group_id)
		end
	end
end

MissionObjectiveSystem._propagate_objective_progression = function (self, objective)
	local objective_name = objective:name()
	local group_id = objective:group_id()
	local objective_name_id = NetworkLookup.mission_objective_names[objective_name]
	local progression_sync_granularity = objective:progression_sync_granularity()
	local progression = objective:progression()
	local synced_progress = self._synced_progressions[objective] or 0
	local delta = math.abs(progression - synced_progress)
	local should_sync_progression = not self._synced_progressions[objective] or progression_sync_granularity < delta

	if should_sync_progression then
		self._synced_progressions[objective] = progression

		local rpc_name = objective:progression_sync_high_fidelity() and "rpc_update_mission_objective_progression_high_fidelity" or "rpc_update_mission_objective_progression"

		self:send_rpc_to_clients(rpc_name, objective_name_id, group_id, progression)
		objective:progression_to_flow()
	end

	local second_progression = objective:second_progression()
	local synced_second_progression = self._synced_second_progressions[objective] or 0

	delta = math.abs(second_progression - synced_second_progression)

	local should_sync_second_progression = not self._synced_second_progressions[objective] or progression_sync_granularity < delta

	if should_sync_second_progression then
		self._synced_second_progressions[objective] = second_progression

		self:send_rpc_to_clients("rpc_update_mission_objective_second_progression", objective_name_id, group_id, second_progression)
	end
end

MissionObjectiveSystem.propagate_objective_increment = function (self, objective)
	local objective_name = objective:name()
	local group_id = objective:group_id()
	local objective_name_id = NetworkLookup.mission_objective_names[objective_name]
	local increment = objective:incremented_progression()
	local max_increment = objective:max_incremented_progression()
	local synced_increment = self._synced_increments[objective] or 0
	local synced_max_increment = self._synced_max_increments[objective] or 0
	local increment_delta = math.abs(increment - synced_increment)
	local max_increment_delta = math.abs(max_increment - synced_max_increment)
	local should_sync = increment_delta > 0 or max_increment_delta > 0

	if should_sync then
		self._synced_increments[objective] = increment
		self._synced_max_increments[objective] = max_increment

		self:send_rpc_to_clients("rpc_update_mission_objective_increment", objective_name_id, group_id, increment, max_increment)
	end
end

MissionObjectiveSystem.is_current_active_objective = function (self, objective_name, group_id)
	local objective_group = self:_get_objective_group(group_id)

	if not objective_group then
		return false
	end

	return objective_group.active_objectives[objective_name] ~= nil
end

MissionObjectiveSystem.active_objective = function (self, objective_name, group_id)
	local objective_group = self:_get_objective_group(group_id)

	if not objective_group then
		return nil
	end

	return objective_group.active_objectives[objective_name]
end

MissionObjectiveSystem.active_objectives = function (self)
	return self._active_objectives
end

MissionObjectiveSystem.objective_progress = function (self, objective_name, group_id)
	local progression = 0
	local max_progression = 0
	local objective_group = self:_get_objective_group(group_id)

	if objective_group then
		local objective = objective_group.active_objectives[objective_name]

		if objective then
			progression = objective:incremented_progression()
			max_progression = objective:max_incremented_progression()
		end
	end

	return progression, max_progression
end

MissionObjectiveSystem.override_ui_string = function (self, objective_name, group_id, new_ui_header, new_ui_description)
	if new_ui_header then
		local is_header = true

		self:_change_active_objective_ui_string(objective_name, group_id, is_header, new_ui_header)
	end

	if new_ui_description then
		local is_header = false

		self:_change_active_objective_ui_string(objective_name, group_id, is_header, new_ui_description)
	end

	if self._is_server then
		local ui_string_array = self._new_ui_strings[objective_name]

		if not ui_string_array then
			ui_string_array = {}
		else
			table.clear(ui_string_array)
		end

		if new_ui_header then
			ui_string_array[#ui_string_array + 1] = new_ui_header
		elseif new_ui_description then
			ui_string_array[#ui_string_array + 1] = new_ui_description
		end

		self._new_ui_strings[objective_name] = ui_string_array

		local objective_name_id = NetworkLookup.mission_objective_names[objective_name]
		local new_header_id = new_ui_header and NetworkLookup.mission_objective_ui_strings[new_ui_header] or 0
		local new_description_id = new_ui_description and NetworkLookup.mission_objective_ui_strings[new_ui_description] or 0

		self:send_rpc_to_clients("rpc_mission_objective_override_ui_string", objective_name_id, group_id, new_header_id, new_description_id)
	end
end

MissionObjectiveSystem._change_active_objective_ui_string = function (self, objective_name, group_id, is_header, new_ui_string)
	local objective_group = self:_get_objective_group(group_id)

	if not objective_group then
		return
	end

	local active_objective = objective_group.active_objectives[objective_name]

	if active_objective then
		local localized_new_ui_string

		if new_ui_string and new_ui_string ~= "empty_objective_string" then
			localized_new_ui_string = Managers.localization:localize(new_ui_string)
		end

		if is_header then
			active_objective:set_header(localized_new_ui_string)
		else
			active_objective:set_description(localized_new_ui_string)
		end
	end
end

MissionObjectiveSystem.set_objective_show_ui = function (self, objective_name, group_id, show)
	group_id = group_id or GLOBAL_GROUP_ID

	local objective_group = self:_get_objective_group(group_id)

	if not objective_group then
		return
	end

	local active_objective = objective_group.active_objectives[objective_name]

	if active_objective then
		active_objective:set_use_ui(show)
	end

	if self._is_server then
		local objective_name_id = NetworkLookup.mission_objective_names[objective_name]

		self:send_rpc_to_clients("rpc_mission_objective_show_ui", objective_name_id, group_id, show)
	end
end

MissionObjectiveSystem.set_objective_ui_state = function (self, objective_name, group_id, state)
	group_id = group_id or GLOBAL_GROUP_ID

	local objective_group = self:_get_objective_group(group_id)

	if not objective_group then
		return
	end

	local active_objective = objective_group.active_objectives[objective_name]

	if active_objective then
		active_objective:set_ui_state(state)
	end

	if self._is_server then
		local objective_name_id = NetworkLookup.mission_objective_names[objective_name]
		local state_id = NetworkLookup.mission_objective_ui_states[state]

		self:send_rpc_to_clients("rpc_mission_objective_set_ui_state", objective_name_id, group_id, state_id)
	end
end

MissionObjectiveSystem.set_objective_show_counter = function (self, objective_name, group_id, show)
	group_id = group_id or GLOBAL_GROUP_ID

	local objective_group = self:_get_objective_group(group_id)

	if not objective_group then
		return
	end

	local active_objective = objective_group.active_objectives[objective_name]

	if active_objective then
		active_objective:set_use_counter(show)
	end

	if self._is_server then
		local objective_name_id = NetworkLookup.mission_objective_names[objective_name]

		self:send_rpc_to_clients("rpc_mission_objective_show_counter", objective_name_id, group_id, show)
	end
end

MissionObjectiveSystem.set_objective_show_bar = function (self, objective_name, group_id, show)
	group_id = group_id or GLOBAL_GROUP_ID

	local objective_group = self:_get_objective_group(group_id)

	if not objective_group then
		return
	end

	local active_objective = objective_group.active_objectives[objective_name]

	if active_objective then
		active_objective:set_progress_bar(show)
	end

	if self._is_server then
		local objective_name_id = NetworkLookup.mission_objective_names[objective_name]

		self:send_rpc_to_clients("rpc_mission_objective_show_bar", objective_name_id, group_id, show)
	end
end

MissionObjectiveSystem.set_objective_show_timer = function (self, objective_name, group_id, show)
	group_id = group_id or GLOBAL_GROUP_ID

	local objective_group = self:_get_objective_group(group_id)

	if not objective_group then
		return
	end

	local active_objective = objective_group.active_objectives[objective_name]

	if active_objective then
		active_objective:set_progress_timer(show)
	end

	if self._is_server then
		local objective_name_id = NetworkLookup.mission_objective_names[objective_name]

		self:send_rpc_to_clients("rpc_mission_objective_show_timer", objective_name_id, group_id, show)
	end
end

MissionObjectiveSystem.on_player_unit_spawn = function (self, player, unit, is_respawn)
	local objective_group = self:_get_objective_group(GLOBAL_GROUP_ID)
	local active_objective = objective_group.active_objectives.side_mission_grimoire

	if not active_objective then
		return
	end

	local synchronizer_unit = self:objective_synchronizer_unit("side_mission_grimoire")
	local synchronizer_extension = ScriptUnit.extension(synchronizer_unit, "event_synchronizer_system")

	synchronizer_extension:grant_grimoire(unit)
end

MissionObjectiveSystem.store_grimoire = function (self)
	local objective_group = self:_get_objective_group(GLOBAL_GROUP_ID)
	local active_objective = objective_group.active_objectives.side_mission_grimoire

	if not active_objective then
		Log.error("objective", "trying to store a grimore with no active grimoire objective")

		return
	end

	local synchronizer_unit = self:objective_synchronizer_unit("side_mission_grimoire")
	local synchronizer_extension = ScriptUnit.extension(synchronizer_unit, "event_synchronizer_system")

	synchronizer_extension:store_grimoire()
end

MissionObjectiveSystem.objective_music_wwise_state = function (self)
	local active_objectives = self._active_objectives
	local highest_priority_found, target_music_wwise_state = -1

	for objective, _ in pairs(active_objectives) do
		local music_wwise_state = objective:music_wwise_state()
		local music_wwise_priority = objective:music_wwise_priority()

		if music_wwise_state ~= WWISE_MUSIC_STATE_NONE and highest_priority_found < music_wwise_priority then
			highest_priority_found = music_wwise_priority
			target_music_wwise_state = music_wwise_state
		end
	end

	return target_music_wwise_state
end

MissionObjectiveSystem.objective_event_type = function (self)
	local active_objectives = self._active_objectives

	for objective, _ in pairs(active_objectives) do
		local event_type = objective:event_type()

		if event_type ~= "None" then
			return event_type
		end
	end

	return nil
end

MissionObjectiveSystem.objective_event_music_progress = function (self)
	local active_objectives = self._active_objectives

	for objective, _ in pairs(active_objectives) do
		local event_type = objective:event_type()

		if event_type ~= "None" then
			return objective:total_progression()
		end
	end

	return 0
end

MissionObjectiveSystem.sound_event = function (self, sound_event)
	if self._is_server then
		local mission_sound_event_id = NetworkLookup.mission_sound_events[sound_event]

		Managers.state.game_session:send_rpc_clients("rpc_mission_sound_event", mission_sound_event_id)
		self:_distribute_sound_event(sound_event)
	end
end

MissionObjectiveSystem._distribute_sound_event = function (self, sound_event)
	local listener = self._music_event_listener

	if listener then
		listener:sound_event_triggered(sound_event)
	end
end

MissionObjectiveSystem.register_music_event_listener = function (self, listener)
	self._music_event_listener = listener
end

MissionObjectiveSystem.register_objective_synchronizer = function (self, objective_name, objective_unit, override_group_locality)
	if not self._objective_definitions[objective_name] then
		return
	end

	local group_id = self:get_override_group_id_from_objective(objective_name) or self:get_objective_group_id_from_unit(objective_unit, override_group_locality)
	local objective_group = self:_get_objective_group(group_id, true)

	if objective_group.objective_registered_synchronizer[objective_name] then
		Log.error("mission_objective", "Objective %q already has a synchronizer.", objective_name)
	end

	objective_group.objective_registered_synchronizer[objective_name] = objective_unit

	return group_id
end

MissionObjectiveSystem.objective_synchronizer_unit = function (self, objective_name, group_id)
	local objective_group = self:_get_objective_group(group_id)

	if not objective_group then
		return nil
	end

	return objective_group.objective_registered_synchronizer[objective_name]
end

MissionObjectiveSystem.register_objective_unit = function (self, objective_name, objective_unit, objective_stage, override_group_locality)
	objective_stage = objective_stage or 1

	if not self._objective_definitions[objective_name] then
		return
	end

	local group_id = self:get_override_group_id_from_objective(objective_name) or self:get_objective_group_id_from_unit(objective_unit, override_group_locality)
	local objective_group = self:_get_objective_group(group_id, true)
	local objective_units = objective_group.objective_registered_units[objective_name]

	if not objective_units then
		objective_units = {}
		objective_group.objective_registered_units[objective_name] = objective_units
	end

	local stage_units = objective_units[objective_stage]

	if not stage_units then
		stage_units = {}
		objective_units[objective_stage] = stage_units
	end

	table.insert(stage_units, objective_unit)

	local active_objective = objective_group.active_objectives[objective_name]

	if active_objective and active_objective:stage() == objective_stage then
		active_objective:register_unit(objective_unit)
	end
end

MissionObjectiveSystem.unregister_objective_unit = function (self, objective_name, objective_unit, objective_stage, override_group_locality)
	local group_id = self:get_override_group_id_from_objective(objective_name) or self:get_objective_group_id_from_unit(objective_unit, override_group_locality)
	local objective_group = self:_get_objective_group(group_id)

	if not self._objective_definitions[objective_name] then
		return
	end

	local active_objective = objective_group.active_objectives[objective_name]

	if active_objective and active_objective:stage() == objective_stage then
		active_objective:unregister_unit(objective_unit)
	end

	local objective_units = objective_group.objective_registered_units[objective_name]

	if not objective_units then
		return
	end

	local stage_units = objective_units[objective_stage]

	if stage_units then
		local index = table.find(stage_units, objective_unit)

		table.remove(stage_units, index)
	end
end

MissionObjectiveSystem.add_marker = function (self, objective_name, group_id, unit)
	group_id = group_id or GLOBAL_GROUP_ID

	local objective_group = self:_get_objective_group(group_id)

	if not objective_group then
		return
	end

	local objective = objective_group.active_objectives[objective_name]

	if objective then
		objective:add_marker(unit)
	end

	if self._is_server then
		local objective_name_id = NetworkLookup.mission_objective_names[objective_name]
		local is_level_unit, unit_id = Managers.state.unit_spawner:game_object_id_or_level_index(unit)

		self:send_rpc_to_clients("rpc_add_objective_marker", objective_name_id, group_id, is_level_unit, unit_id)
	end
end

MissionObjectiveSystem.remove_marker = function (self, objective_name, group_id, unit)
	group_id = group_id or GLOBAL_GROUP_ID

	local objective_group = self:_get_objective_group(group_id)

	if not objective_group then
		return
	end

	local objective = objective_group.active_objectives[objective_name]

	if objective then
		objective:remove_marker(unit)
	end

	if self._is_server then
		local objective_name_id = NetworkLookup.mission_objective_names[objective_name]
		local is_level_unit, unit_id = Managers.state.unit_spawner:game_object_id_or_level_index(unit)

		self:send_rpc_to_clients("rpc_remove_objective_marker", objective_name_id, group_id, is_level_unit, unit_id)
	end
end

MissionObjectiveSystem.enable_unit = function (self, objective_name, group_id, unit, stage)
	stage = stage or 1

	local objective_group = self:_get_objective_group(group_id)

	if not objective_group then
		return
	end

	local registered_units = objective_group.objective_registered_units[objective_name]
	local stage_units = registered_units[stage]

	if stage_units then
		for i = 1, #stage_units do
			local registered_unit = stage_units[i]

			if unit == registered_unit then
				local has_visibility_group = Unit.has_visibility_group(unit, "mission_objective")

				if has_visibility_group then
					Unit.set_visibility(unit, "mission_objective", true)
				end

				local interactee_extension = ScriptUnit.has_extension(unit, "interactee_system")

				if interactee_extension then
					interactee_extension:set_active(true)
				end
			end
		end
	end
end

MissionObjectiveSystem.disable_unit = function (self, objective_name, group_id, unit, stage)
	stage = stage or 1

	local objective_group = self:_get_objective_group(group_id)

	if not objective_group then
		return
	end

	local registered_units = objective_group.objective_registered_units[objective_name]
	local stage_units = registered_units[stage]

	if stage_units then
		for i = 1, #stage_units do
			local registered_unit = stage_units[i]

			if unit == registered_unit then
				local has_visibility_group = Unit.has_visibility_group(unit, "mission_objective")

				if has_visibility_group then
					Unit.set_visibility(unit, "mission_objective", false)
				end

				local interactee_extension = ScriptUnit.has_extension(unit, "interactee_system")

				if interactee_extension then
					interactee_extension:set_active(false)
				end
			end
		end
	end
end

local function _sort_ascending_order_of_activation_function(t, a, b)
	local order_a = a:order_of_activation()
	local order_b = b:order_of_activation()

	return order_a < order_b
end

MissionObjectiveSystem.hot_join_sync = function (self, sender, channel)
	local sorting_table = {}
	local active_objectives = self._active_objectives

	for objective, _ in table.sorted(active_objectives, sorting_table, _sort_ascending_order_of_activation_function) do
		local objective_name = objective:name()
		local objective_name_id = NetworkLookup.mission_objective_names[objective_name]
		local group_id = objective:group_id()
		local progression = objective:progression()
		local increment = objective:incremented_progression()
		local max_incremented = objective:max_incremented_progression()
		local second_progression = objective:second_progression()
		local stage = objective:stage()

		RPC.rpc_start_mission_objective(channel, objective_name_id, group_id, progression, second_progression, increment, max_incremented, stage)

		local objective_units = objective:objective_units()

		for unit, _ in pairs(objective_units) do
			local is_level_unit, unit_id = Managers.state.unit_spawner:game_object_id_or_level_index(unit)

			if objective:add_marker_on_hot_join(unit) then
				RPC.rpc_add_objective_marker(channel, objective_name_id, group_id, is_level_unit, unit_id)
			else
				RPC.rpc_remove_objective_marker(channel, objective_name_id, group_id, is_level_unit, unit_id)
			end
		end

		local ui_strings = self._new_ui_strings[objective_name]

		if ui_strings then
			local header_id = 0
			local description_id = 0

			for ii = 1, #ui_strings do
				local ui_string = ui_strings[ii]

				if ii == 1 then
					header_id = NetworkLookup.mission_objective_ui_strings[ui_string]
				else
					description_id = NetworkLookup.mission_objective_ui_strings[ui_string]
				end
			end

			RPC.rpc_mission_objective_override_ui_string(channel, objective_name_id, group_id, header_id, description_id)
		end

		local use_hud_new_state = objective:use_hud_changed_state()

		if use_hud_new_state ~= nil then
			RPC.rpc_mission_objective_show_ui(channel, objective_name_id, group_id, use_hud_new_state)
		end

		local use_counter_new_state = objective:use_counter_changed_state()

		if use_counter_new_state ~= nil then
			RPC.rpc_mission_objective_show_counter(channel, objective_name_id, group_id, use_counter_new_state)
		end

		local bar_new_state = objective:progress_bar_changed_state()

		if bar_new_state ~= nil then
			RPC.rpc_mission_objective_show_bar(channel, objective_name_id, group_id, bar_new_state)
		end

		local timer_new_state = objective:progress_timer_changed_state()

		if timer_new_state ~= nil then
			RPC.rpc_mission_objective_show_timer(channel, objective_name_id, group_id, timer_new_state)
		end
	end
end

MissionObjectiveSystem.flow_callback_register_objective_unit = function (self, objective_name, objective_unit, override_group_locality)
	local objective_target = ScriptUnit.has_extension(objective_unit, "mission_objective_target_system")

	if objective_target then
		objective_target:setup_from_external(objective_name, nil, nil, nil, nil, nil, false, override_group_locality)
	else
		self:register_objective_unit(objective_name, objective_unit, nil, override_group_locality)
	end
end

MissionObjectiveSystem.flow_callback_start_mission_objective = function (self, objective_name, group_id, end_callback)
	group_id = group_id or GLOBAL_GROUP_ID

	local objective_group = self:_get_objective_group(group_id, true)
	local active_objective = objective_group.active_objectives[objective_name]

	if active_objective then
		return
	end

	local objective = self:start_mission_objective(objective_name, group_id)

	if objective and end_callback then
		self._objective_end_cb[objective] = end_callback
	end
end

MissionObjectiveSystem.flow_callback_update_mission_objective = function (self, objective_name, group_id)
	group_id = group_id or GLOBAL_GROUP_ID

	local dt = Managers.time:delta_time("gameplay")
	local increment = 1

	self:external_update_mission_objective(objective_name, group_id, dt, increment)
end

MissionObjectiveSystem.flow_callback_end_mission_objective = function (self, objective_name, group_id)
	group_id = group_id or GLOBAL_GROUP_ID

	self:end_mission_objective(objective_name, group_id)
end

MissionObjectiveSystem.flow_callback_reset_mission_objective = function (self, objective_name, group_id)
	group_id = group_id or GLOBAL_GROUP_ID

	self:reset_mission_objective(objective_name, group_id)
end

MissionObjectiveSystem.flow_callback_set_objective_show_ui = function (self, objective_name, group_id, show)
	group_id = group_id or GLOBAL_GROUP_ID

	self:set_objective_show_ui(objective_name, group_id, show)
end

MissionObjectiveSystem.flow_callback_set_objective_ui_state = function (self, objective_name, group_id, state)
	group_id = group_id or GLOBAL_GROUP_ID

	self:set_objective_ui_state(objective_name, group_id, state)
end

MissionObjectiveSystem.flow_callback_override_ui_string = function (self, objective_name, group_id, new_ui_header, new_ui_description)
	group_id = group_id or GLOBAL_GROUP_ID

	self:override_ui_string(objective_name, group_id, new_ui_header, new_ui_description)
end

MissionObjectiveSystem.flow_callback_set_objective_show_counter = function (self, objective_name, group_id, show)
	group_id = group_id or GLOBAL_GROUP_ID

	self:set_objective_show_counter(objective_name, group_id, show)
end

MissionObjectiveSystem.flow_callback_set_objective_show_bar = function (self, objective_name, group_id, show)
	group_id = group_id or GLOBAL_GROUP_ID

	self:set_objective_show_bar(objective_name, group_id, show)
end

MissionObjectiveSystem.flow_callback_set_objective_show_timer = function (self, objective_name, group_id, show)
	group_id = group_id or GLOBAL_GROUP_ID

	self:set_objective_show_timer(objective_name, group_id, show)
end

MissionObjectiveSystem.send_rpc_to_clients = function (self, rpc_name, ...)
	local game_session = self._game_session

	game_session:send_rpc_clients(rpc_name, ...)
end

MissionObjectiveSystem.rpc_start_mission_objective = function (self, channel_id, objective_name_id, group_id, progression, second_progression, increment, max_incremented, stage)
	local objective_name = NetworkLookup.mission_objective_names[objective_name_id]

	if max_incremented == -1 then
		max_incremented = nil
	end

	self:start_mission_objective(objective_name, group_id, progression, second_progression, increment, max_incremented, stage)
end

MissionObjectiveSystem.rpc_start_mission_objective_stage = function (self, channel_id, objective_name_id, group_id, stage)
	local objective_name = NetworkLookup.mission_objective_names[objective_name_id]

	self:start_mission_objective_stage(objective_name, group_id, stage)
end

MissionObjectiveSystem.rpc_update_mission_objective_progression_high_fidelity = function (self, ...)
	self:rpc_update_mission_objective_progression(...)
end

MissionObjectiveSystem.rpc_update_mission_objective_progression = function (self, channel_id, objective_name_id, group_id, progression)
	local objective_name = NetworkLookup.mission_objective_names[objective_name_id]
	local objective_group = self:_get_objective_group(group_id)
	local objective = objective_group.active_objectives[objective_name]

	objective:set_progression(progression)
	objective:progression_to_flow()
end

MissionObjectiveSystem.rpc_update_mission_objective_second_progression = function (self, channel_id, objective_name_id, group_id, progression)
	local objective_name = NetworkLookup.mission_objective_names[objective_name_id]
	local objective_group = self:_get_objective_group(group_id)
	local objective = objective_group.active_objectives[objective_name]

	objective:set_second_progression(progression)
end

MissionObjectiveSystem.rpc_update_mission_objective_increment = function (self, channel_id, objective_name_id, group_id, increment, max_increment)
	local objective_name = NetworkLookup.mission_objective_names[objective_name_id]
	local objective_group = self:_get_objective_group(group_id)
	local objective = objective_group.active_objectives[objective_name]

	objective:set_increment(increment)
	objective:set_max_increment(max_increment)
end

MissionObjectiveSystem.rpc_end_mission_objective = function (self, channel_id, objective_name_id, group_id)
	local objective_name = NetworkLookup.mission_objective_names[objective_name_id]

	self:end_mission_objective(objective_name, group_id)
end

MissionObjectiveSystem.rpc_reset_mission_objective = function (self, channel_id, objective_name_id, group_id)
	local objective_name = NetworkLookup.mission_objective_names[objective_name_id]

	self:reset_mission_objective(objective_name, group_id)
end

MissionObjectiveSystem.rpc_add_objective_marker = function (self, channel_id, objective_name_id, group_id, is_level_unit, level_unit_id)
	local objective_name = NetworkLookup.mission_objective_names[objective_name_id]
	local unit = Managers.state.unit_spawner:unit(level_unit_id, is_level_unit)

	self:add_marker(objective_name, group_id, unit)
end

MissionObjectiveSystem.rpc_remove_objective_marker = function (self, channel_id, objective_name_id, group_id, is_level_unit, level_unit_id)
	local objective_name = NetworkLookup.mission_objective_names[objective_name_id]
	local unit = Managers.state.unit_spawner:unit(level_unit_id, is_level_unit)

	self:remove_marker(objective_name, group_id, unit)
end

MissionObjectiveSystem.rpc_mission_objective_override_ui_string = function (self, channel_id, objective_name_id, group_id, new_header_id, new_description_id)
	local objective_name = NetworkLookup.mission_objective_names[objective_name_id]
	local new_ui_header = new_header_id ~= 0 and NetworkLookup.mission_objective_ui_strings[new_header_id] or nil
	local new_ui_description = new_description_id ~= 0 and NetworkLookup.mission_objective_ui_strings[new_description_id] or nil

	self:override_ui_string(objective_name, group_id, new_ui_header, new_ui_description)
end

MissionObjectiveSystem.rpc_mission_objective_show_ui = function (self, channel_id, objective_name_id, group_id, show)
	local objective_name = NetworkLookup.mission_objective_names[objective_name_id]

	self:set_objective_show_ui(objective_name, group_id, show)
end

MissionObjectiveSystem.rpc_mission_objective_set_ui_state = function (self, channel_id, objective_name_id, group_id, state_id)
	local objective_name = NetworkLookup.mission_objective_names[objective_name_id]
	local state = NetworkLookup.mission_objective_ui_states[state_id]

	self:set_objective_ui_state(objective_name, group_id, state)
end

MissionObjectiveSystem.rpc_mission_objective_show_counter = function (self, channel_id, objective_name_id, group_id, show)
	local objective_name = NetworkLookup.mission_objective_names[objective_name_id]

	self:set_objective_show_counter(objective_name, group_id, show)
end

MissionObjectiveSystem.rpc_mission_objective_show_bar = function (self, channel_id, objective_name_id, group_id, show)
	local objective_name = NetworkLookup.mission_objective_names[objective_name_id]

	self:set_objective_show_bar(objective_name, group_id, show)
end

MissionObjectiveSystem.rpc_mission_objective_show_timer = function (self, channel_id, objective_name_id, group_id, show)
	local objective_name = NetworkLookup.mission_objective_names[objective_name_id]

	self:set_objective_show_timer(objective_name, group_id, show)
end

MissionObjectiveSystem.rpc_mission_sound_event = function (self, channel_id, music_event_id)
	local sound_event = NetworkLookup.mission_sound_events[music_event_id]

	self:_distribute_sound_event(sound_event)
end

return MissionObjectiveSystem
