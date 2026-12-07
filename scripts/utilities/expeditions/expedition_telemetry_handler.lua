-- chunkname: @scripts/utilities/expeditions/expedition_telemetry_handler.lua

local PlayerUnitStatus = require("scripts/utilities/attack/player_unit_status")

local function _player_health_percentage(player)
	local player_unit = player.player_unit
	local player_health = 0

	if player_unit then
		local unit_data_extension = ScriptUnit.has_extension(player.player_unit, "unit_data_system")

		if unit_data_extension then
			local character_state_component = unit_data_extension:read_component("character_state")

			if not PlayerUnitStatus.is_hogtied(character_state_component) then
				player_health = ScriptUnit.extension(player_unit, "health_system"):current_health_percent()
			end
		end
	end

	return player_health
end

local ExpeditionTelemetryHandler = class("ExpeditionTelemetryHandler")

ExpeditionTelemetryHandler.init = function (self, expedition, loot_handler, currency_handler, timer_handler, objectives_handler)
	self._expedition = expedition
	self._loot_handler = loot_handler
	self._currency_handler = currency_handler
	self._timer_handler = timer_handler
	self._objectives_handler = objectives_handler
	self._end_game_result = nil
	self._list_started_any_objective_by_level_index = {}
	self._list_completed_objectives_by_level_index = {}

	local event_manager = Managers.event

	event_manager:register(self, "event_mission_objective_start", "event_mission_objective_start")
	event_manager:register(self, "expedition_mark_level_complete", "event_mark_level_complete")
end

ExpeditionTelemetryHandler.destroy = function (self)
	local event_manager = Managers.event

	event_manager:unregister(self, "event_mission_objective_start")
	event_manager:unregister(self, "expedition_mark_level_complete")
end

ExpeditionTelemetryHandler.set_end_game_result = function (self, extracted_players, extracted_loot_amount, lost_loot_amount)
	self._end_game_result = {
		extracted_players = extracted_players,
		extracted_loot_amount = extracted_loot_amount,
		lost_loot_amount = lost_loot_amount,
	}
end

ExpeditionTelemetryHandler.send_gamemode_finished = function (self, result, reason, location_index)
	self:_send_report_for_dsl_levels_completion_status(location_index)

	local end_reason = reason or result == "won" and "victory_default" or "loss_default"
	local loot_handler = self._loot_handler
	local gameplay_time = Managers.time:time("gameplay")
	local time_remaining = self._timer_handler:get_remaining_duration()
	local end_game_result = self._end_game_result or {
		extracted_loot_amount = 0,
		extracted_players = {},
		lost_loot_amount = loot_handler:collected_team_loot(),
	}
	local player_manager = Managers.player
	local players = player_manager:players()

	for _, player in pairs(players) do
		local player_health = _player_health_percentage(player)

		Managers.telemetry_events:expedition_finished(player, end_reason, location_index, gameplay_time, time_remaining, end_game_result.extracted_loot_amount, end_game_result.lost_loot_amount, end_game_result.extracted_players[player] ~= nil, loot_handler:collected_player_loot_telemetry_only(player:peer_id()), player_health)
	end
end

ExpeditionTelemetryHandler.send_reached_location = function (self, location_index)
	local loot_handler = self._loot_handler
	local currency_handler = self._currency_handler
	local gameplay_time = Managers.time:time("gameplay")
	local time_remaining = self._timer_handler:get_remaining_duration()
	local total_loot = loot_handler:collected_team_loot()
	local player_manager = Managers.player
	local players = player_manager:players()

	for _, player in pairs(players) do
		local player_health = _player_health_percentage(player)
		local peer_id = player:peer_id()

		Managers.telemetry_events:expedition_reached_location_index(player, location_index, gameplay_time, time_remaining, total_loot, loot_handler:collected_player_loot_telemetry_only(peer_id), currency_handler:collected_player_currency(peer_id), player_health)
	end
end

ExpeditionTelemetryHandler.send_exited_location = function (self, location_index)
	local loot_handler = self._loot_handler
	local currency_handler = self._currency_handler
	local gameplay_time = Managers.time:time("gameplay")
	local time_remaining = self._timer_handler:get_remaining_duration()
	local total_loot = loot_handler:collected_team_loot()
	local player_manager = Managers.player
	local players = player_manager:players()

	for _, player in pairs(players) do
		local player_health = _player_health_percentage(player)
		local peer_id = player:peer_id()

		Managers.telemetry_events:expedition_exited_location_index(player, location_index, gameplay_time, time_remaining, total_loot, loot_handler:collected_player_loot_telemetry_only(peer_id), currency_handler:collected_player_currency(peer_id), player_health)
	end
end

ExpeditionTelemetryHandler.event_mission_objective_start = function (self, objective)
	local group_id = objective:group_id()
	local objectives_handler = self._objectives_handler

	if objective:use_hud() then
		local level_data = objectives_handler:level_data_by_level_id(group_id)

		if level_data then
			local level = level_data.level
			local level_index = Managers.state.unit_spawner:index_by_level(level)

			self._list_started_any_objective_by_level_index[level_index] = level_data
		end
	end
end

ExpeditionTelemetryHandler.event_mark_level_complete = function (self, level_index)
	local level_data = self._list_started_any_objective_by_level_index[level_index]

	self._list_completed_objectives_by_level_index[level_index] = level_data
end

ExpeditionTelemetryHandler._get_status_by_level_data = function (self, level_data)
	local level_id = level_data.level_id
	local started = self._list_started_any_objective_by_level_index[level_id] ~= nil
	local completed = started and self._list_completed_objectives_by_level_index[level_id] ~= nil

	return started, completed
end

ExpeditionTelemetryHandler._send_report_for_dsl_levels_completion_status = function (self, current_section_index)
	local send_telemetry_data_by_template_type = {
		"opportunity_level",
		"connector_exit_level",
		"main_objective_level",
	}

	local function validate_level_data(level_data)
		local template_type = level_data.template_type

		return table.find(send_telemetry_data_by_template_type, template_type)
	end

	local template_type_key_points = {
		"arrival_level",
		"extraction_level",
		"connector_entrance_level",
		"connector_exit_level",
	}
	local expedition = self._expedition

	for section_index = 1, current_section_index do
		local next_section = expedition[section_index]
		local levels_data = next_section.levels_data
		local key_positions_by_template_type = {}

		for j = 1, #template_type_key_points do
			local key_point_template_type = template_type_key_points[j]

			for k = 1, #levels_data do
				local level_data = levels_data[k]
				local template_type = level_data.template_type

				if template_type == key_point_template_type then
					local boxed_position = level_data.position
					local position = boxed_position:unbox()
					local flattened_position = Vector3(position.x, position.y, 0)

					key_positions_by_template_type[template_type] = flattened_position

					break
				end
			end
		end

		for j = 1, #levels_data do
			local level_data = levels_data[j]
			local is_valid = validate_level_data(level_data)

			if is_valid then
				local level_name = level_data.level_name
				local started, completed = self:_get_status_by_level_data(level_data)
				local custom_data = level_data.custom_data
				local level_slot_id = custom_data.level_slot_id
				local template_type = level_data.template_type
				local boxed_position = level_data.position
				local position = boxed_position:unbox()
				local flattened_level_position = Vector3(position.x, position.y, 0)
				local distances_to_key_points = {}

				for key_point_template_type, key_point_position in pairs(key_positions_by_template_type) do
					local distance = math.round_with_precision(Vector3.distance(flattened_level_position, key_point_position), 0)

					distances_to_key_points[key_point_template_type] = distance
				end

				Managers.telemetry_events:report_dsl_levels_completion_status(level_name, template_type, level_slot_id, section_index, started, completed, distances_to_key_points)
			end
		end
	end
end

return ExpeditionTelemetryHandler
