-- chunkname: @scripts/managers/mutator/mutators/mutator_spawner/mutator_spawner_location_sources.lua

local MutatorMonsterSpawnerSettings = require("scripts/settings/mutator/mutator_monster_spawner_settings")
local MainPathQueries = require("scripts/utilities/main_path_queries")
local Component = require("scripts/utilities/component")
local MutatorSpawnerLocationSources = {}
local MISSION_SKIP_TESTIFY = {
	km_enforcer_twins = true,
	op_no_mans_land = true,
	op_train = true,
	psykhanium = true,
}

MutatorSpawnerLocationSources.mission_provided_gizmo = function ()
	return function ()
		local component_system = Managers.state.extension:system("component_system")
		local mutator_spawners = component_system:get_units_from_component_name("MutatorSpawner")

		if not mutator_spawners or #mutator_spawners == 0 then
			Log.warning("MutatorSpawn", "No MutatorSpawner components found in the level.")

			return nil
		end

		local spawn_locations = {}

		for i = 1, #mutator_spawners do
			local unit = mutator_spawners[i]
			local components = Component.get_components_by_name(unit, "MutatorSpawner")

			for ii = 1, #components do
				local component = components[ii]
				local component_data = component:get_position_data()

				spawn_locations[#spawn_locations + 1] = {
					position = component_data.position,
					rotation = component_data.rotation,
					section = component_data.section,
					level_size = component_data.level_size,
				}
			end
		end

		return spawn_locations
	end
end

MutatorSpawnerLocationSources.prebaked_mission_locations = function (spawn_locations)
	return function ()
		spawn_locations = spawn_locations or "default_locations"

		local mission_name
		local game_mode_name = Managers.state.game_mode:game_mode_name()

		if game_mode_name == "expedition" then
			mission_name = Managers.state.game_mode:get_current_level_name()
		else
			mission_name = Managers.state.mission:mission_name()
		end

		if not MutatorMonsterSpawnerSettings[spawn_locations] then
			return
		end

		local locations = MutatorMonsterSpawnerSettings[spawn_locations][mission_name]

		if not locations then
			Log.exception("MutatorSpawnerLocationSources", "No spawn points defined in MutatorMonsterSpawnerSettings for category %s in mission %s.", spawn_locations, mission_name)
		end

		return table.clone(locations)
	end
end

MutatorSpawnerLocationSources.main_path_locations = function ()
	return function ()
		local main_path_manager = Managers.state.main_path
		local main_path_segments = main_path_manager:main_path_segments()
		local array_size = 0

		for i = 1, #main_path_segments do
			array_size = array_size + #main_path_segments[i].nodes
		end

		local processed_locations = Script.new_array(array_size)

		for i = 1, #main_path_segments do
			local segment = main_path_segments[i]

			for j = 1, #segment.nodes do
				local nodes = segment.nodes

				table.insert(processed_locations, {
					position = nodes[j],
					section = i,
				})
			end
		end

		return processed_locations
	end
end

return MutatorSpawnerLocationSources
