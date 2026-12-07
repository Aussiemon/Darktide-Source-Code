-- chunkname: @scripts/managers/game_mode/game_modes/expedition/expedition_generation_testify.lua

local GameModeExpeditionTestify = {
	expedition_location_path = function (generation_handler)
		local coordinates = {}

		local function add_coordinate(position)
			coordinates[#coordinates + 1] = {
				x = position.x,
				y = position.y,
				z = position.z + 2,
			}
		end

		local location_index = generation_handler._current_section_index
		local location = generation_handler._expedition[location_index]
		local arrival_unit = location.arrival_unit

		if arrival_unit then
			add_coordinate(Unit.world_position(arrival_unit, 1))
		else
			local connector_entrance_unit = location.connector_entrance_unit

			if connector_entrance_unit then
				add_coordinate(Unit.world_position(connector_entrance_unit, 1))
			end
		end

		local connector_exit_unit = location.connector_exit_unit

		if connector_exit_unit then
			add_coordinate(Unit.world_position(connector_exit_unit, 1))
		else
			local extraction_unit = location.extraction_unit

			if extraction_unit then
				add_coordinate(Unit.world_position(extraction_unit, 1))
			end
		end

		return coordinates
	end,
	expedition_store_path = function (generation_handler)
		local coordinates = {}

		local function add_coordinate(position)
			coordinates[#coordinates + 1] = {
				x = position.x,
				y = position.y,
				z = position.z + 2,
			}
		end

		local location_index = generation_handler._current_section_index

		if location_index > 1 then
			local old_location = generation_handler._expedition[location_index - 1]
			local safe_zone_entrance_slot_unit = old_location.safe_zone_entrance_slot_unit

			add_coordinate(Unit.world_position(safe_zone_entrance_slot_unit, 1))

			local safe_zone_exit_slot_unit = old_location.safe_zone_exit_slot_unit

			if safe_zone_exit_slot_unit then
				add_coordinate(Unit.world_position(safe_zone_exit_slot_unit, 1))
			else
				add_coordinate(Vector3.zero())
			end
		end

		return coordinates
	end,
	expedition_is_on_last_location = function (generation_handler)
		return generation_handler._current_section_index >= #generation_handler._expedition
	end,
	expedition_wait_until_location_ready = function (generation_handler)
		if generation_handler._server_level_state ~= "idle" then
			return Testify.RETRY
		end
	end,
	expedition_start_next_location = function (generation_handler)
		local game_mode = Managers.state.game_mode:game_mode()

		game_mode:debug_teleport_players_to_safe_zone()
	end,
	expedition_get_layout_seed = function (generation_handler)
		local mechanism_manager = Managers.mechanism
		local mechanism = mechanism_manager:current_mechanism()
		local mechanism_data = mechanism:mechanism_data()

		return mechanism_data.layout_seed
	end,
	expedition_probe_level_door_through_leave = function (generation_handler)
		local expedition_levels = {}

		for _, section in ipairs(generation_handler._levels_spawner:expedition()) do
			for _, level_data in ipairs(section.levels_data) do
				if level_data.spawned and level_data.level then
					expedition_levels[level_data.level] = true
				end
			end
		end

		local extension_manager = Managers.state.extension
		local door_unit

		for unit in pairs(extension_manager:system("door_system")._unit_to_extension_map) do
			if expedition_levels[Unit.level(unit)] then
				door_unit = unit

				break
			end
		end

		if not door_unit then
			return nil
		end

		local probe = {
			num_updates_after_leave = 0,
			door_unit = door_unit,
		}
		local behavior_system = extension_manager:system("behavior_system")
		local update = behavior_system.update

		behavior_system.update = function (system, ...)
			if Managers.mechanism:mechanism_name() ~= "expedition" then
				probe.num_updates_after_leave = probe.num_updates_after_leave + 1
			end

			ScriptUnit.extension(door_unit, "door_system")

			return update(system, ...)
		end

		return probe
	end,
}

return GameModeExpeditionTestify
