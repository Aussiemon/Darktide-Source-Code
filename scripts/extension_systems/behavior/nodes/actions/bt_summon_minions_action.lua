-- chunkname: @scripts/extension_systems/behavior/nodes/actions/bt_summon_minions_action.lua

require("scripts/extension_systems/behavior/nodes/bt_node")

local Animation = require("scripts/utilities/animation")
local Blackboard = require("scripts/extension_systems/blackboard/utilities/blackboard")
local MainPathQueries = require("scripts/utilities/main_path_queries")
local SpawnPointQueries = require("scripts/managers/main_path/utilities/spawn_point_queries")
local MinionMovement = require("scripts/utilities/minion_movement")
local NavQueries = require("scripts/utilities/nav_queries")
local Vo = require("scripts/utilities/vo")
local PerceptionSettings = require("scripts/settings/perception/perception_settings")
local aggro_states = PerceptionSettings.aggro_states
local BtSummonMinionsAction = class("BtSummonMinionsAction", "BtNode")
local _play_wwise, _has_active_minions_and_refill, _check_player_los

BtSummonMinionsAction.enter = function (self, unit, breed, blackboard, scratchpad, action_data, t)
	scratchpad.summoned_minions_extension = ScriptUnit.extension(unit, "summon_minions_system")
	scratchpad.perception_extension = ScriptUnit.extension(unit, "perception_system")
	scratchpad.perception_component = blackboard.perception
	scratchpad.locomotion_extension = ScriptUnit.extension(unit, "locomotion_system")

	local unit_aggro_state = scratchpad.perception_extension:aggro_state()
	local is_aggroed = unit_aggro_state == aggro_states.aggroed or unit_aggro_state == aggro_states.alerted
	local side_system = Managers.state.extension:system("side_system")
	local side = side_system:get_side_from_name("villains")
	local owner_in_player_view = _check_player_los(scratchpad, side)

	scratchpad.skip_anim_delay = is_aggroed and not owner_in_player_view

	local active_timer = _has_active_minions_and_refill(blackboard, action_data)

	if not active_timer and not scratchpad.skip_anim_delay then
		local events = action_data.anim_events
		local event = Animation.random_event(events)
		local animation_extension = ScriptUnit.extension(unit, "animation_system")

		animation_extension:anim_event(event)

		local vo_event = action_data.vo_event

		if vo_event then
			local breed_name = breed.name

			Vo.enemy_generic_vo_event(unit, vo_event, breed_name)
		end

		local shout_wwise_event_timing = action_data.shout_wwise_event_timing

		if shout_wwise_event_timing then
			scratchpad.shout_wwise_event_timing = t + shout_wwise_event_timing
		end
	end

	scratchpad.summon_component = Blackboard.write_component(blackboard, "summon")

	local navigation_extension = ScriptUnit.extension(unit, "navigation_system")

	scratchpad.nav_world = navigation_extension:nav_world()

	local summon_component = scratchpad.summon_component

	if summon_component.next_summon_t == 0 then
		summon_component.next_summon_t = t + action_data.initial_delay
	end
end

BtSummonMinionsAction.init_values = function (self, blackboard, action_data)
	local summon_component = Blackboard.write_component(blackboard, "summon")

	summon_component.next_summon_t = 0
	summon_component.amount = 0

	local has_additional_blackboard_values = action_data.additional_blackboard_values

	if has_additional_blackboard_values then
		for k, v in pairs(has_additional_blackboard_values) do
			if v == "number" then
				summon_component[k] = 0
			elseif v == "boolean" then
				summon_component[k] = false
			else
				Log.info("BtSummonMinionsAction", "Trying to init value %s but it is not a type known to the action", k)
			end
		end
	end
end

BtSummonMinionsAction.leave = function (self, unit, breed, blackboard, scratchpad, action_data, t, reason, destroy)
	local summoned_success = scratchpad.summoned_success

	if not summoned_success then
		self:_summon_minions(unit, breed, blackboard, scratchpad, action_data, nil, t)
	end
end

BtSummonMinionsAction.run = function (self, unit, breed, blackboard, scratchpad, action_data, dt, t)
	local stinger_delay = action_data.stinger_delay
	local summon_component = scratchpad.summon_component
	local interval_til_next_summon = action_data.interval_til_next_summon

	if not scratchpad.delay then
		scratchpad.delay = scratchpad.skip_anim_delay and t or t + stinger_delay

		return "running"
	end

	if not action_data.ignore_rotate_towards_target then
		MinionMovement.rotate_towards_target_unit(unit, scratchpad)
	end

	local active_timer = _has_active_minions_and_refill(blackboard, action_data)

	if not active_timer then
		if scratchpad.shout_wwise_event_timing and t >= scratchpad.shout_wwise_event_timing then
			local fx_system = Managers.state.extension:system("fx_system")
			local position = POSITION_LOOKUP[unit]
			local shout_wwise_event = action_data.shout_wwise_event

			fx_system:trigger_wwise_event(shout_wwise_event, position)

			scratchpad.shout_wwise_event_timing = nil
		end

		if not scratchpad.pre_stinger then
			local perception_extension = scratchpad.perception_extension
			local unit_aggro_state = perception_extension:aggro_state()

			if unit_aggro_state == aggro_states.aggroed or unit_aggro_state == aggro_states.alerted then
				scratchpad.pre_stinger = action_data.pre_stinger

				_play_wwise(unit, scratchpad.pre_stinger)
			end
		end
	end

	if t > scratchpad.delay and not scratchpad.summoned_success then
		scratchpad.summoned_success = true

		self:_summon_minions(unit, breed, blackboard, scratchpad, action_data, dt, t)

		summon_component.next_summon_t = t + math.random(interval_til_next_summon[1], interval_til_next_summon[2])

		if action_data.should_patrol then
			self:_patrol_setup(unit, breed, blackboard, scratchpad, action_data, dt, t)
		end

		return "done"
	end

	return "running"
end

BtSummonMinionsAction._patrol_setup = function (self, unit, breed, blackboard, scratchpad, action_data, dt, t)
	local summoned_minions = scratchpad.summoned_minions_extension:summoned_minions()

	if #summoned_minions == 0 then
		return
	end

	local owner_aggro_state = scratchpad.perception_extension:aggro_state()
	local owner_is_passive = owner_aggro_state == aggro_states.passive

	if not owner_is_passive then
		return
	end

	local owner_patrol_component = Blackboard.write_component(blackboard, "patrol")
	local owner_is_leader = owner_patrol_component.should_patrol and owner_patrol_component.patrol_index == 1

	if not owner_is_leader then
		if not ScriptUnit.has_extension(unit, "group_system") then
			return
		end

		local walk_position = self:_patrol_leader_walk_position(unit)

		if not walk_position then
			return
		end

		owner_patrol_component.walk_position:store(walk_position)

		owner_patrol_component.patrol_leader_unit = unit
		owner_patrol_component.patrol_index = 1
		owner_patrol_component.should_patrol = true
		owner_patrol_component.auto_patrol = true
	end

	for i = 1, #summoned_minions do
		local target_unit = summoned_minions[i]
		local unit_blackboard = BLACKBOARDS[target_unit]
		local patrol_component = Blackboard.write_component(unit_blackboard, "patrol")

		patrol_component.patrol_leader_unit = unit
		patrol_component.patrol_index = i + 1
		patrol_component.should_patrol = true
	end
end

local PATROL_LEADER_AHEAD_OFFSET = 15

BtSummonMinionsAction._patrol_leader_walk_position = function (self, unit)
	local main_path_manager = Managers.state.main_path

	if not main_path_manager:is_main_path_ready() then
		return nil
	end

	local _, ahead_travel_distance = main_path_manager:ahead_unit(1)

	if not ahead_travel_distance then
		return nil
	end

	local total_path_distance = MainPathQueries.total_path_distance()
	local wanted_distance = math.clamp(ahead_travel_distance + PATROL_LEADER_AHEAD_OFFSET, 0, total_path_distance)

	return MainPathQueries.position_from_distance(wanted_distance)
end

local TEMP_FLOOD_FILL_POSITONS = {}
local BREEDS_TO_SPAWN = {}
local MIN_DISTANCE_FROM_PLAYERS = 5
local DEFAULT_MAIN_PATH_OFFSET = 12
local DEFAULT_OCCLUSION_SPAWN_RANGE = {
	3,
	6,
	12,
	24,
	36,
	72,
}
local DEFAULT_TRIES = 6

BtSummonMinionsAction._summon_minions = function (self, unit, breed, blackboard, scratchpad, action_data, dt, t)
	if GameParameters.testify and Managers.state.minion_spawn:testify_summoning_disabled() then
		return
	end

	local side_system = Managers.state.extension:system("side_system")
	local side = side_system:get_side_from_name("villains")
	local enemy_side = side_system:get_side_from_name("heroes")
	local nav_world = scratchpad.nav_world
	local success, random_occluded_position, target_direction, spawn_rotation
	local players_in_los = _check_player_los(scratchpad, side)
	local should_close_spawn_outside_los = action_data.should_close_spawn_outside_los and not players_in_los
	local should_spawn_in_los = action_data.should_spawn_in_los

	if should_close_spawn_outside_los or should_spawn_in_los then
		random_occluded_position = POSITION_LOOKUP[unit]
		spawn_rotation = Quaternion.look(Vector3(0, 0, 0))
	else
		for i = 1, DEFAULT_TRIES do
			local occluded_spawn_range = DEFAULT_OCCLUSION_SPAWN_RANGE[i]

			success, random_occluded_position, target_direction = self:_try_find_occluded_position(nav_world, side, enemy_side, occluded_spawn_range, true, nil, nil)

			if success then
				spawn_rotation = Quaternion.look(Vector3(target_direction.x, target_direction.y, 0))

				break
			end
		end

		if not success then
			Log.warning("BtSummonMinionsAction", "Failed to find an occluded spot after %s tries, spawning at owner position", DEFAULT_TRIES)

			random_occluded_position = POSITION_LOOKUP[unit]
			spawn_rotation = Quaternion.look(Vector3(0, 0, 0))
		end
	end

	local owner_aggro_state = scratchpad.perception_extension:aggro_state()
	local owner_is_aggroed = owner_aggro_state == aggro_states.aggroed or owner_aggro_state == aggro_states.alerted
	local aggro_state = action_data.spawn_aggro_state

	if aggro_state ~= "aggroed" then
		aggro_state = owner_is_aggroed and "aggroed" or "passive"
	end

	local optional_target_unit

	if aggro_state == "aggroed" then
		local main_path_manager = Managers.state.main_path

		if main_path_manager:is_main_path_ready() then
			optional_target_unit = main_path_manager:ahead_unit(1)
		end
	end

	local breeds = action_data.breed_data
	local scale_breeds_by_resistance = action_data.scale_breeds_by_resistance

	if scale_breeds_by_resistance then
		breeds = Managers.state.difficulty:get_table_entry_by_resistance(breeds)
	end

	local amount_multiplier = scratchpad.summoned_minions_extension:amount_multiplier()
	local min_amount = 0

	for i = 1, #breeds do
		local breed_data = breeds[i]
		local breed_name, amount = breed_data.name, breed_data.amount
		local _num = math.random(amount[1], amount[2])

		if amount_multiplier ~= 1 and _num > 0 then
			_num = math.max(1, math.floor(_num * amount_multiplier + 0.5))
		end

		min_amount = min_amount + amount[1]

		for j = 1, _num do
			BREEDS_TO_SPAWN[#BREEDS_TO_SPAWN + 1] = breed_name
		end
	end

	if #BREEDS_TO_SPAWN == 0 then
		return
	end

	table.shuffle(BREEDS_TO_SPAWN)

	if action_data.should_refill then
		local minion_amount_spawned = blackboard.summon.amount or 0
		local num_to_spawn = math.max(0, min_amount - minion_amount_spawned)
		local breeds_to_keep = math.min(num_to_spawn, #BREEDS_TO_SPAWN)

		if breeds_to_keep < #BREEDS_TO_SPAWN then
			for i = #BREEDS_TO_SPAWN, breeds_to_keep + 1, -1 do
				table.remove(BREEDS_TO_SPAWN, i)
			end
		end
	end

	local below, above = 2, 2
	local num_to_spawn = #BREEDS_TO_SPAWN

	if num_to_spawn == 0 then
		table.clear(BREEDS_TO_SPAWN)

		return
	end

	local spawn_using_circle_placement = action_data.spawn_using_circle_placement
	local num_positions

	if spawn_using_circle_placement then
		local side_extension = ScriptUnit.extension(unit, "side_system")
		local side_id = side_extension.side_id

		self:_circle_placement(unit, random_occluded_position, action_data, scratchpad, num_to_spawn, BREEDS_TO_SPAWN, aggro_state, optional_target_unit, side_id)
	else
		num_positions = GwNavQueries.flood_fill_from_position(nav_world, random_occluded_position, above, below, num_to_spawn, TEMP_FLOOD_FILL_POSITONS)

		local side_extension = ScriptUnit.extension(unit, "side_system")
		local side_id = side_extension.side_id

		for i = 1, num_positions do
			local spawn_position = TEMP_FLOOD_FILL_POSITONS[i]
			local breed_name = BREEDS_TO_SPAWN[i]
			local minion_spawn_manager = Managers.state.minion_spawn
			local param_table = minion_spawn_manager:request_param_table()

			param_table.optional_aggro_state = aggro_state
			param_table.optional_target_unit = optional_target_unit

			local spawned_unit = minion_spawn_manager:spawn_minion(breed_name, spawn_position, spawn_rotation, side_id, param_table)

			scratchpad.summoned_minions_extension:add_new_summoned_unit(spawned_unit)
			Log.info("BtSummonMinionsAction", "Spawned summoned minion:  %s. Count:  %.3f /  %.3f", breed_name, i, num_positions)
		end

		table.clear_array(TEMP_FLOOD_FILL_POSITONS, num_positions)
		table.clear(BREEDS_TO_SPAWN)

		local perception_extension = scratchpad.perception_extension
		local unit_aggro_state = perception_extension:aggro_state()

		if unit_aggro_state == aggro_states.aggroed or unit_aggro_state == aggro_states.alerted then
			local stinger = action_data.stinger

			_play_wwise(unit, stinger)
		end
	end
end

BtSummonMinionsAction._try_find_occluded_position = function (self, nav_world, side, target_side, occluded_spawn_range, try_find_on_main_path, optional_main_path_offset, optional_disallowed_positions)
	local target_side_id = target_side.side_id
	local main_path_manager = Managers.state.main_path
	local nav_spawn_points = main_path_manager:nav_spawn_points()
	local target_unit, travel_distance, path_position = main_path_manager:ahead_unit(target_side_id)

	if not target_unit then
		return false, nil, nil, nil
	end

	local wanted_position

	if try_find_on_main_path then
		local main_path_offset = optional_main_path_offset or DEFAULT_MAIN_PATH_OFFSET

		if type(main_path_offset) == "table" then
			main_path_offset = math.random_range(optional_main_path_offset[1], optional_main_path_offset[2])
		end

		local main_path_distance = math.max(travel_distance + main_path_offset, 0)

		wanted_position = MainPathQueries.position_from_distance(main_path_distance)
	else
		wanted_position = path_position
	end

	local only_search_forward = false
	local random_occluded_position = SpawnPointQueries.get_random_occluded_position(nav_world, nav_spawn_points, wanted_position, side, occluded_spawn_range, 1, MIN_DISTANCE_FROM_PLAYERS, nil, nil, only_search_forward, optional_disallowed_positions)

	if not random_occluded_position then
		return false, nil, nil, nil
	end

	local to_target = wanted_position - random_occluded_position
	local target_direction = Vector3.normalize(to_target)

	return true, random_occluded_position, target_direction, target_unit
end

BtSummonMinionsAction._circle_placement = function (self, unit, spawn_position_boxed, action_data, scratchpad, num_to_spawn, breeds, aggro_state, optional_target_unit, side_id)
	local placement_settings = action_data.placement_settings
	local nav_world = scratchpad.nav_world
	local ABOVE, BELOW = 2, 3
	local TWO_PI = math.two_pi
	local spawned_slots = {}
	local num_slots = math.random(placement_settings.num_slots[1], placement_settings.num_slots[2])
	local radians_per_roamer_slot = TWO_PI / num_slots
	local current_radians = -(radians_per_roamer_slot / 2)
	local position_offset_range = placement_settings.position_offset_range
	local circle_radius = placement_settings.circle_radius
	local half_circle_radius = circle_radius * 0.5
	local spawn_position = spawn_position_boxed
	local max_tries = 10
	local navigation_extension = ScriptUnit.extension(unit, "navigation_system")
	local traverse_logic = navigation_extension:traverse_logic()

	for i = 1, num_slots do
		current_radians = current_radians + radians_per_roamer_slot

		local dir = Vector3(math.sin(current_radians), math.cos(current_radians), 0)
		local min_range, max_range = position_offset_range[1], position_offset_range[2]

		for j = 1, max_tries do
			local position_offset = math.random(min_range, max_range)
			local distance = math.min(position_offset + i % 2 * position_offset + math.random(0, position_offset), half_circle_radius)
			local pos = spawn_position + dir * distance
			local position_on_navmesh = NavQueries.position_on_mesh(nav_world, pos, ABOVE, BELOW, traverse_logic)

			if position_on_navmesh then
				local random_radians = math.random(0, TWO_PI)
				local random_direction = Vector3(math.sin(random_radians), math.cos(random_radians), 0)
				local roamer_slot = {
					position = Vector3Box(position_on_navmesh),
					rotation = QuaternionBox(Quaternion.look(random_direction)),
				}

				spawned_slots[#spawned_slots + 1] = roamer_slot

				break
			end
		end
	end

	local spawns_per_location = math.floor(num_to_spawn / #spawned_slots)

	for i = 1, #spawned_slots do
		local current_spawn_slot = spawned_slots[i]
		local fx_system = Managers.state.extension:system("fx_system")
		local vfx_name = "content/fx/particles/enemies/renegade_psyker/renegade_psyker_summoning_circle"

		fx_system:trigger_vfx(vfx_name, current_spawn_slot.position:unbox(), Unit.local_rotation(unit, 1))

		for ii = 1, spawns_per_location do
			local random_x = math.random(1, 10)
			local random_y = math.random(1, 10)
			local spawn_rotation = Quaternion.look(Vector3(random_x, random_y, 0))
			local breed_spawn_position = current_spawn_slot.position
			local breed_name = BREEDS_TO_SPAWN[i]
			local minion_spawn_manager = Managers.state.minion_spawn
			local param_table = minion_spawn_manager:request_param_table()

			param_table.optional_aggro_state = aggro_state
			param_table.optional_target_unit = optional_target_unit

			local unboxed_spawn_location = breed_spawn_position:unbox()
			local spawn_location = Vector3(unboxed_spawn_location[1], unboxed_spawn_location[2], unboxed_spawn_location[3] - 1)
			local spawned_unit = minion_spawn_manager:spawn_minion(breed_name, spawn_location, spawn_rotation, side_id, param_table)
			local blackboard = BLACKBOARDS[spawned_unit]
			local spawn_component = Blackboard.write_component(blackboard, "spawn")

			spawn_component.is_exiting_spawner = true

			scratchpad.summoned_minions_extension:add_new_summoned_unit(spawned_unit)

			local behavior_extension = ScriptUnit.extension(spawned_unit, "behavior_system")

			behavior_extension:behavior_state_event("exiting_spawner")
		end
	end

	table.clear(TEMP_FLOOD_FILL_POSITONS)
	table.clear(BREEDS_TO_SPAWN)

	local perception_extension = scratchpad.perception_extension
	local unit_aggro_state = perception_extension:aggro_state()

	if unit_aggro_state == aggro_states.aggroed or unit_aggro_state == aggro_states.alerted then
		local stinger = action_data.stinger

		_play_wwise(unit, stinger)
	end
end

function _play_wwise(unit, event)
	local fx_system = Managers.state.extension:system("fx_system")
	local position = Unit.world_position(unit, 1)

	fx_system:trigger_wwise_event(event, position)
end

function _has_active_minions_and_refill(blackboard, action_data)
	local should_refill = action_data.should_refill
	local summon_component = blackboard.summon
	local minion_amount = summon_component.amount

	if should_refill and minion_amount ~= 0 then
		return true
	else
		return false
	end
end

function _check_player_los(scratchpad, side)
	local valid_enemy_player_units = side.valid_enemy_player_units
	local perception_extension = scratchpad.perception_extension
	local num_enemies = #valid_enemy_player_units

	for i = 1, num_enemies do
		local target_unit = valid_enemy_player_units[i]
		local has_line_of_sight = perception_extension:has_line_of_sight(target_unit)

		if has_line_of_sight then
			return true
		end
	end

	return false
end

return BtSummonMinionsAction
