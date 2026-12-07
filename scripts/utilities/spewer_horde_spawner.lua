-- chunkname: @scripts/utilities/spewer_horde_spawner.lua

local Breed = require("scripts/utilities/breed")
local MainPathQueries = require("scripts/utilities/main_path_queries")
local MinionPerception = require("scripts/utilities/minion_perception")
local NavQueries = require("scripts/utilities/nav_queries")
local PerceptionSettings = require("scripts/settings/perception/perception_settings")
local ScriptUnit = require("scripts/foundation/utilities/script_unit")
local SpawnPointQueries = require("scripts/managers/main_path/utilities/spawn_point_queries")
local aggro_states = PerceptionSettings.aggro_states
local SpewerHordeSpawner = {}
local ENEMY_SIDE_ID = 2
local NAV_ABOVE, NAV_BELOW, NAV_HORIZONTAL = 1, 1, 1
local MAIN_PATH_GROUP_OFFSET_RANGE = 3
local FOCUS_NAV_BELOW = 3

SpewerHordeSpawner.snap_to_nav_mesh = function (nav_world, position)
	return NavQueries.position_on_mesh_with_outside_position(nav_world, nil, position, NAV_HORIZONTAL, NAV_ABOVE, NAV_BELOW)
end

SpewerHordeSpawner.find_occluded_position = function (nav_world, nav_spawn_points, minion_side, focus_position, offset_range, min_distance, max_distance)
	local num_groups = GwNavSpawnPoints.get_count(nav_spawn_points)
	local occluded_position = SpawnPointQueries.get_random_occluded_position(nav_world, nav_spawn_points, focus_position, minion_side, offset_range, num_groups, min_distance, max_distance, nil, nil, nil)

	if not occluded_position then
		return nil
	end

	return SpewerHordeSpawner.snap_to_nav_mesh(nav_world, occluded_position)
end

local function _occluded_positions_ahead_on_main_path(nav_world, nav_spawn_points, minion_side, travel_distance, main_path_offset, min_distance, max_distance)
	local main_path_distance = math.max(travel_distance + main_path_offset, 0)
	local wanted_position = MainPathQueries.position_from_distance(main_path_distance)

	if not wanted_position then
		return nil
	end

	local only_search_forward = true
	local player_positions = minion_side.valid_enemy_player_units_positions
	local num_groups = GwNavSpawnPoints.get_count(nav_spawn_points)

	return SpawnPointQueries.get_occluded_positions(nav_world, nav_spawn_points, wanted_position, player_positions, MAIN_PATH_GROUP_OFFSET_RANGE, num_groups, min_distance, max_distance, nil, only_search_forward, nil)
end

SpewerHordeSpawner.find_main_path_ahead_positions = function (nav_world, nav_spawn_points, minion_side, focus_position, main_path_offset, min_distance, max_distance)
	local query_position = NavQueries.position_on_mesh(nav_world, focus_position, NAV_ABOVE, FOCUS_NAV_BELOW) or focus_position
	local return_on_no_index = true
	local travel_distance = Managers.state.main_path:travel_distance_from_position(query_position, return_on_no_index)

	if not travel_distance then
		return nil
	end

	return _occluded_positions_ahead_on_main_path(nav_world, nav_spawn_points, minion_side, travel_distance, main_path_offset, min_distance, max_distance)
end

local FALLBACK_NUM_ATTEMPTS = 8
local FALLBACK_HALF_ARC = math.pi * 0.5

SpewerHordeSpawner.find_fallback_position = function (nav_world, focus_position, optional_away_from_position, min_distance, max_distance)
	local from_position = NavQueries.position_on_mesh(nav_world, focus_position, NAV_ABOVE, NAV_BELOW)

	if not from_position then
		return nil
	end

	local base_direction, half_arc = Vector3.forward(), math.pi

	if optional_away_from_position then
		local away_direction = Vector3.flat(focus_position - optional_away_from_position)

		if Vector3.length_squared(away_direction) > 0.01 then
			base_direction, half_arc = Vector3.normalize(away_direction), FALLBACK_HALF_ARC
		end
	end

	local up = Vector3.up()
	local min_distance_sq = min_distance * min_distance

	for _ = 1, FALLBACK_NUM_ATTEMPTS do
		local direction = Quaternion.rotate(Quaternion.axis_angle(up, math.random_range(-half_arc, half_arc)), base_direction)
		local wanted_position = from_position + direction * math.random_range(min_distance, max_distance)
		local _, hit_position = GwNavQueries.raycast(nav_world, from_position, wanted_position)

		if hit_position and min_distance_sq <= Vector3.distance_squared(hit_position, from_position) then
			return hit_position
		end
	end

	return nil
end

SpewerHordeSpawner.find_main_path_ahead_position = function (nav_world, nav_spawn_points, minion_side, heroes_side, main_path_offset, min_distance)
	local main_path_manager = Managers.state.main_path
	local ahead_unit, travel_distance = main_path_manager:ahead_unit(heroes_side.side_id)

	if not ahead_unit then
		return nil, nil
	end

	local occluded_positions, num_occluded_positions = _occluded_positions_ahead_on_main_path(nav_world, nav_spawn_points, minion_side, travel_distance, main_path_offset, min_distance, nil)

	if not occluded_positions then
		return nil, ahead_unit
	end

	local occluded_position = occluded_positions[math.random(1, num_occluded_positions)]

	return SpewerHordeSpawner.snap_to_nav_mesh(nav_world, occluded_position), ahead_unit
end

local function _look_rotation(from_position, target_unit)
	if ALIVE[target_unit] then
		local to_target = POSITION_LOOKUP[target_unit] - from_position
		local flat = Vector3.flat(to_target)

		if Vector3.length_squared(flat) > 0.001 then
			return Quaternion.look(Vector3.normalize(flat))
		end
	end

	return Quaternion.identity()
end

SpewerHordeSpawner.spawn_hunting_minion = function (breed_name, position, target_unit, hunt_buff, t)
	local minion_spawn_manager = Managers.state.minion_spawn
	local rotation = _look_rotation(position, target_unit)
	local param_table = minion_spawn_manager:request_param_table()

	param_table.optional_aggro_state = aggro_states.aggroed

	if ALIVE[target_unit] then
		param_table.optional_target_unit = target_unit
	end

	local unit = minion_spawn_manager:spawn_minion(breed_name, position, rotation, ENEMY_SIDE_ID, param_table)

	if unit and hunt_buff and ALIVE[target_unit] and BLACKBOARDS[unit] then
		local buff_extension = ScriptUnit.extension(unit, "buff_system")

		if buff_extension then
			buff_extension:add_internally_controlled_buff(hunt_buff, t, "owner_unit", target_unit)
		end
	end

	return unit
end

SpewerHordeSpawner.redirect_minion = function (minion_unit, target_unit, hunt_buff, t)
	if not ALIVE[minion_unit] or not HEALTH_ALIVE[minion_unit] or not ALIVE[target_unit] or not BLACKBOARDS[minion_unit] then
		return false
	end

	local buff_extension = ScriptUnit.has_extension(minion_unit, "buff_system")

	if not buff_extension then
		return false
	end

	buff_extension:add_internally_controlled_buff(hunt_buff, t, "owner_unit", target_unit)

	local perception_extension = ScriptUnit.has_extension(minion_unit, "perception_system")

	if perception_extension then
		MinionPerception.attempt_aggro(perception_extension)
	end

	return true
end

local BROADPHASE_RESULTS = {}

SpewerHordeSpawner.find_nearby_minions = function (minion_side, position, radius, breed_lookup, results)
	local broadphase = Managers.state.extension:system("broadphase_system").broadphase
	local side_names = minion_side:relation_side_names("allied")

	table.clear(BROADPHASE_RESULTS)

	local num_hits = broadphase.query(broadphase, position, radius, BROADPHASE_RESULTS, side_names)
	local num_results = 0

	for i = 1, num_hits do
		local minion_unit = BROADPHASE_RESULTS[i]
		local breed = HEALTH_ALIVE[minion_unit] and Breed.unit_breed_or_nil(minion_unit)

		if breed and breed_lookup[breed.name] then
			num_results = num_results + 1
			results[num_results] = minion_unit
		end
	end

	table.clear(BROADPHASE_RESULTS)

	return num_results
end

return SpewerHordeSpawner
