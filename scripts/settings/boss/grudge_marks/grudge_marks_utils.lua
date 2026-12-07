-- chunkname: @scripts/settings/boss/grudge_marks/grudge_marks_utils.lua

local Blackboard = require("scripts/extension_systems/blackboard/utilities/blackboard")
local FixedFrame = require("scripts/utilities/fixed_frame")
local GrudgeMarksConfigs = require("scripts/settings/boss/grudge_marks/grudge_marks_configs")
local GrudgeMarksSettings = require("scripts/settings/boss/grudge_marks/grudge_marks_settings")
local GrudgeMarksTemplates = require("scripts/settings/boss/grudge_marks/grudge_marks_templates")
local NavQueries = require("scripts/utilities/nav_queries")
local PerceptionSettings = require("scripts/settings/perception/perception_settings")
local SpawnPointQueries = require("scripts/managers/main_path/utilities/spawn_point_queries")
local Breed = require("scripts/utilities/breed")
local GrudgeMarksUtils = {}
local rules = GrudgeMarksSettings.rules
local CATEGORY = rules.category
local MISSION_TYPE = rules.mission_type
local RESTRICTIONS = rules.restrictions
local aggro_states = PerceptionSettings.aggro_states
local spawn_settings = GrudgeMarksSettings.minion_spawning
local _scratch_results = {}

local function _havoc_rank()
	local parsed_havoc_data = Managers.state.difficulty:get_parsed_havoc_data()

	return parsed_havoc_data and parsed_havoc_data.havoc_rank
end

GrudgeMarksUtils.current_mission_type = function ()
	if _havoc_rank() then
		return MISSION_TYPE.havoc
	end

	local mechanism_data = Managers.mechanism:mechanism_data()

	if mechanism_data and mechanism_data.is_flash then
		return MISSION_TYPE.maelstrom
	end

	return nil
end

GrudgeMarksUtils.get_config_key = function (optional_mission_type, optional_difficulty)
	local mission_type = optional_mission_type or GrudgeMarksUtils.current_mission_type()

	if not mission_type then
		return nil
	end

	local prefix = mission_type == MISSION_TYPE.havoc and "havoc_" or "maelstrom_"
	local difficulty = optional_difficulty or _havoc_rank() or Managers.state.difficulty:get_challenge()

	for i = difficulty, 1, -1 do
		local config_key = prefix .. i

		if GrudgeMarksConfigs[config_key] then
			return config_key
		end
	end

	return nil
end

GrudgeMarksUtils.get_config_by_difficulty = function ()
	local config_key = GrudgeMarksUtils.get_config_key()

	return config_key and GrudgeMarksConfigs[config_key]
end

GrudgeMarksUtils.num_grudge_marks_text = function (mission_type, difficulty)
	local config_key = difficulty and GrudgeMarksUtils.get_config_key(mission_type, difficulty)
	local config = config_key and GrudgeMarksConfigs[config_key]

	if not config then
		return nil
	end

	local min_num = config.min_num_grudge_marks
	local max_num = math.min(config.max_num_grudge_marks, RESTRICTIONS.max_grudge_marks_applied)

	if max_num <= 0 then
		return nil
	end

	return min_num == max_num and tostring(max_num) or string.format("%d-%d", min_num, max_num)
end

local function _partner_paired_mark(unit, available_paired_marks)
	local partner_unit = GrudgeMarksUtils.paired_partner_unit(unit)
	local buff_extension = partner_unit and ScriptUnit.has_extension(partner_unit, "buff_system")

	if not buff_extension then
		return nil
	end

	for i = 1, #available_paired_marks do
		local template = available_paired_marks[i]

		if buff_extension:has_buff_using_buff_template(template.buff_name) then
			return template
		end
	end

	return nil
end

local function _is_mutually_exclusive_with_any(grudge_mark, selected_grudge_marks)
	local mutually_exclusive_with = grudge_mark.mutually_exclusive_with

	if not mutually_exclusive_with then
		return false
	end

	for i = 1, #selected_grudge_marks do
		if table.contains(mutually_exclusive_with, selected_grudge_marks[i].name) then
			return true
		end
	end

	return false
end

local function _is_applicable(grudge_mark, num_aoe_buffs_applied, selected_grudge_marks)
	local is_aoe = grudge_mark.category == CATEGORY.AOE
	local is_within_aoe_limit = not is_aoe or num_aoe_buffs_applied < RESTRICTIONS.max_num_aoe_buffs_applied
	local is_applicable = is_within_aoe_limit and not _is_mutually_exclusive_with_any(grudge_mark, selected_grudge_marks)

	return is_applicable, is_aoe
end

local function _is_breed_allowed(grudge_mark, breed_name)
	local required_breeds = grudge_mark.required_breeds
	local is_applicable = not required_breeds or table.is_empty(required_breeds) or table.contains(required_breeds, breed_name)
	local forbidden_breeds = grudge_mark.forbidden_breeds
	local is_forbidden = forbidden_breeds and table.contains(forbidden_breeds, breed_name)

	return is_applicable and not is_forbidden
end

local function _is_mission_type_allowed(grudge_mark, mission_type)
	local required_mission_types = grudge_mark.required_mission_types

	if not required_mission_types or table.is_empty(required_mission_types) then
		return true
	end

	return mission_type ~= nil and table.contains(required_mission_types, mission_type)
end

local available_grudge_marks = {}
local available_paired_marks = {}

local function _select_grudge_marks(unit, breed, grudge_marks_config, seed, optional_backend_templates)
	table.clear(available_grudge_marks)
	table.clear(available_paired_marks)

	local sets = grudge_marks_config.sets
	local num_grudge_marks_by_difficulty = grudge_marks_config.num_grudge_marks_by_difficulty
	local num_grudge_marks_for_difficulty = num_grudge_marks_by_difficulty and Managers.state.difficulty:get_table_entry_by_difficulty(num_grudge_marks_by_difficulty)
	local min_num_grudge_marks = num_grudge_marks_for_difficulty or grudge_marks_config.min_num_grudge_marks
	local max_num_grudge_marks = math.min(num_grudge_marks_for_difficulty or grudge_marks_config.max_num_grudge_marks, RESTRICTIONS.max_grudge_marks_applied)

	if max_num_grudge_marks <= 0 then
		return
	end

	local current_challenge = Managers.state.difficulty:get_challenge()
	local mission_type = GrudgeMarksUtils.current_mission_type()
	local partner_breed_name = GrudgeMarksSettings.paired_breeds[breed.name]
	local grudge_marks_templates = optional_backend_templates or GrudgeMarksTemplates

	for i = 1, #grudge_marks_templates do
		local template = grudge_marks_templates[i]
		local min_challenge_rating = template.min_challenge_rating
		local meets_challenge = not min_challenge_rating or min_challenge_rating <= current_challenge
		local meets_mission_type = _is_mission_type_allowed(template, mission_type)

		if table.contains(sets, template.set) and meets_challenge and meets_mission_type and _is_breed_allowed(template, breed.name) then
			if template.category == CATEGORY.paired then
				if partner_breed_name then
					available_paired_marks[#available_paired_marks + 1] = template
				end
			else
				available_grudge_marks[#available_grudge_marks + 1] = template
			end
		end
	end

	local paired_mark

	if #available_paired_marks > 0 then
		paired_mark = _partner_paired_mark(unit, available_paired_marks)

		if not paired_mark then
			local paired_index

			seed, paired_index = math.next_random(seed, 1, #available_paired_marks)
			paired_mark = available_paired_marks[paired_index]
		end
	end

	local num_paired = paired_mark and 1 or 0
	local num_available = #available_grudge_marks + num_paired

	if num_available == 0 then
		return
	end

	local selected_grudge_marks = {}
	local num_aoe_buffs_applied = 0

	if paired_mark then
		selected_grudge_marks[1] = paired_mark
	end

	local max_num = math.min(max_num_grudge_marks, num_available)
	local min_num = math.max(math.min(min_num_grudge_marks, max_num), num_paired)
	local num_to_apply

	seed, num_to_apply = math.next_random(seed, min_num, max_num)

	table.shuffle(available_grudge_marks, seed)

	for i = 1, #available_grudge_marks do
		if num_to_apply <= #selected_grudge_marks then
			break
		end

		local is_applicable, is_aoe = _is_applicable(available_grudge_marks[i], num_aoe_buffs_applied, selected_grudge_marks)

		if is_applicable then
			selected_grudge_marks[#selected_grudge_marks + 1] = available_grudge_marks[i]
			num_aoe_buffs_applied = is_aoe and num_aoe_buffs_applied + 1 or num_aoe_buffs_applied
		end
	end

	return selected_grudge_marks
end

local function _apply(unit, selected_grudge_marks)
	if not selected_grudge_marks or table.is_empty(selected_grudge_marks) then
		return
	end

	local buff_extension = ScriptUnit.extension(unit, "buff_system")
	local t = Managers.time:time("gameplay")

	for i = 1, #selected_grudge_marks do
		local data = selected_grudge_marks[i]

		buff_extension:add_internally_controlled_buff(data.buff_name, t)
	end

	local visual_buff_name = GrudgeMarksSettings.marked_visual_buff_name
	local attach_nodes = GrudgeMarksSettings.buffs[visual_buff_name].attach_nodes

	if GrudgeMarksUtils.has_any_node(unit, attach_nodes) then
		buff_extension:add_internally_controlled_buff(visual_buff_name, t)
	end

	return selected_grudge_marks
end

GrudgeMarksUtils.apply_grudge_marks = function (unit, breed, grudge_marks_config, seed, optional_backend_templates)
	if not grudge_marks_config then
		return
	end

	local selected_grudge_marks = _select_grudge_marks(unit, breed, grudge_marks_config, seed, optional_backend_templates)

	return _apply(unit, selected_grudge_marks)
end

GrudgeMarksUtils.add_buff = function (unit, buff_name, t)
	local buff_extension = HEALTH_ALIVE[unit] and ScriptUnit.has_extension(unit, "buff_system")

	if buff_extension then
		buff_extension:add_internally_controlled_buff(buff_name, t)
	end
end

GrudgeMarksUtils.add_buff_to_player = function (player_unit, buff_name)
	local unit_data_extension = player_unit and ScriptUnit.has_extension(player_unit, "unit_data_system")
	local breed = unit_data_extension and unit_data_extension:breed()

	if not Breed.is_player(breed) then
		return
	end

	local t = FixedFrame.get_latest_fixed_time()

	GrudgeMarksUtils.add_buff(player_unit, buff_name, t)
end

GrudgeMarksUtils.add_buff_to_units = function (unit_array, start_index, processing_limit, buff_name, t)
	local last_index = math.min(start_index + processing_limit - 1, #unit_array)

	for i = start_index, last_index do
		local unit = unit_array[i]

		GrudgeMarksUtils.add_buff(unit, buff_name, t)
	end

	return last_index + 1
end

GrudgeMarksUtils.add_buff_to_enemy_players_in_radius = function (source_unit, radius, max_height_difference, buff_name, t)
	table.clear(_scratch_results)

	local num_results = GrudgeMarksUtils.enemy_players_in_radius(source_unit, radius, max_height_difference, _scratch_results)

	for i = 1, num_results do
		GrudgeMarksUtils.add_buff(_scratch_results[i], buff_name, t)
	end
end

GrudgeMarksUtils.has_buff = function (unit, buff_name)
	local buff_extension = ScriptUnit.has_extension(unit, "buff_system")

	return buff_extension and buff_extension:has_buff_using_buff_template(buff_name) or false
end

GrudgeMarksUtils.finish_buff = function (unit, buff_name)
	local buff_extension = ScriptUnit.has_extension(unit, "buff_system")

	if not buff_extension then
		return
	end

	local buffs = buff_extension:buffs()

	for i = 1, #buffs do
		local buff = buffs[i]

		if buff:template().name == buff_name and not buff:finished() then
			buff:force_finish()
		end
	end
end

GrudgeMarksUtils.set_server_buff = function (unit, buff_name, should_have, t)
	if not unit or should_have == GrudgeMarksUtils.has_buff(unit, buff_name) then
		return
	end

	if should_have then
		ScriptUnit.extension(unit, "buff_system"):add_internally_controlled_buff(buff_name, t)
	else
		GrudgeMarksUtils.finish_buff(unit, buff_name)
	end
end

GrudgeMarksUtils.get_node_index_safe = function (unit, node_name)
	return Unit.has_node(unit, node_name) and Unit.node(unit, node_name) or 1
end

GrudgeMarksUtils.new_target_cache = function ()
	return {
		next_check_t = 0,
		unit = nil,
	}
end

GrudgeMarksUtils.has_any_node = function (unit, node_names)
	for i = 1, #node_names do
		if Unit.has_node(unit, node_names[i]) then
			return true
		end
	end

	return false
end

GrudgeMarksUtils.flat_forward = function (unit, node_index_or_nil, is_worldspace)
	local node = node_index_or_nil or 1
	local rotation = is_worldspace and Unit.world_rotation(unit, node) or Unit.local_rotation(unit, node)
	local forward = Quaternion.forward(rotation)

	return Vector3.normalize(Vector3.flat(forward))
end

GrudgeMarksUtils.enemy_players_in_radius = function (source_unit, radius, max_height_difference, results)
	local side = Managers.state.extension:system("side_system").side_by_unit[source_unit]

	if not side or not results then
		return 0
	end

	local player_units = side.valid_enemy_player_units
	local position = POSITION_LOOKUP[source_unit]
	local radius_squared = radius^2

	for i = 1, #player_units do
		local player_unit = player_units[i]
		local offset = POSITION_LOOKUP[player_unit] - position
		local is_in_range = HEALTH_ALIVE[player_unit] and max_height_difference >= math.abs(offset.z) and radius_squared >= Vector3.length_squared(Vector3.flat(offset))

		if is_in_range then
			results[#results + 1] = player_unit
		end
	end

	return #results
end

local _broadphase_results = {}

GrudgeMarksUtils.allied_minions_in_radius = function (source_unit, radius, max_height_difference, results)
	local side = Managers.state.extension:system("side_system").side_by_unit[source_unit]

	if not side or not results then
		return 0
	end

	local broadphase = Managers.state.extension:system("broadphase_system").broadphase
	local position = POSITION_LOOKUP[source_unit]
	local side_names = side:relation_side_names("allied")
	local radius_squared = radius^2
	local query_radius = math.sqrt(radius_squared + max_height_difference^2)
	local num_results = broadphase.query(broadphase, position, query_radius, _broadphase_results, side_names, "minion")

	for i = 1, num_results do
		local unit = _broadphase_results[i]

		if unit ~= source_unit and HEALTH_ALIVE[unit] then
			local offset = POSITION_LOOKUP[unit] - position
			local is_in_range = max_height_difference >= math.abs(offset.z) and radius_squared >= Vector3.length_squared(Vector3.flat(offset))

			if is_in_range then
				results[#results + 1] = unit
			end
		end
	end

	table.clear_array(_broadphase_results, num_results)

	return #results
end

GrudgeMarksUtils.closest_allied_minion_in_radius = function (source_unit, radius, max_height_difference)
	table.clear(_scratch_results)

	local num_minions = GrudgeMarksUtils.allied_minions_in_radius(source_unit, radius, max_height_difference, _scratch_results)
	local position = POSITION_LOOKUP[source_unit]
	local closest_unit, closest_distance_squared = nil, math.huge

	for i = 1, num_minions do
		local unit = _scratch_results[i]
		local unit_data_extension = ScriptUnit.has_extension(unit, "unit_data_system")
		local breed = unit_data_extension and unit_data_extension:breed()

		if breed and not breed.is_boss then
			local distance_squared = Vector3.length_squared(Vector3.flat(POSITION_LOOKUP[unit] - position))

			if distance_squared < closest_distance_squared then
				closest_unit, closest_distance_squared = unit, distance_squared
			end
		end
	end

	return closest_unit
end

GrudgeMarksUtils.paired_partner_unit = function (unit)
	local unit_data_extension = ScriptUnit.has_extension(unit, "unit_data_system")
	local partner_breed_name = unit_data_extension and GrudgeMarksSettings.paired_breeds[unit_data_extension:breed_name()]

	if not partner_breed_name then
		return nil
	end

	local side = Managers.state.extension:system("side_system").side_by_unit[unit]
	local captains = side and side:alive_units_by_tag("allied", "captain")

	if not captains then
		return nil
	end

	for i = 1, captains.size do
		local candidate = captains[i]
		local is_other_living_captain = candidate ~= unit and HEALTH_ALIVE[candidate]
		local candidate_data_extension = is_other_living_captain and ScriptUnit.has_extension(candidate, "unit_data_system")

		if candidate_data_extension and candidate_data_extension:breed_name() == partner_breed_name then
			return candidate
		end
	end

	return nil
end

GrudgeMarksUtils.new_target_cache = function ()
	return {
		next_check_t = 0,
		unit = nil,
	}
end

GrudgeMarksUtils.update_target_cache = function (cache, t, interval, find_func, ...)
	local target_unit = cache.unit
	local target_lost = target_unit ~= nil and not HEALTH_ALIVE[target_unit]

	if not target_lost and t < cache.next_check_t then
		return target_unit, false
	end

	cache.next_check_t = t + interval
	target_unit = find_func(...)
	cache.unit = target_unit

	return target_unit, true
end

GrudgeMarksUtils.has_line_of_sight = function (physics_world, from_position, to_position)
	local to_target = to_position - from_position
	local distance = Vector3.length(to_target)

	if distance <= 0.01 then
		return true
	end

	local hit = PhysicsWorld.raycast(physics_world, from_position, to_target / distance, distance, "any", "types", "both", "collision_filter", spawn_settings.los_filter)

	return not hit
end

GrudgeMarksUtils.units_have_line_of_sight = function (physics_world, unit_a, unit_b, node_name, fallback_height)
	local from_position = GrudgeMarksUtils.beam_anchor_position(unit_a, node_name, fallback_height)
	local to_position = GrudgeMarksUtils.beam_anchor_position(unit_b, node_name, fallback_height)

	return GrudgeMarksUtils.has_line_of_sight(physics_world, from_position, to_position)
end

GrudgeMarksUtils.deal_direct_minion_damage = function (unit, amount, attacking_unit, optional_owner_unit)
	local AttackSettings = require("scripts/settings/damage/attack_settings")
	local Damage = require("scripts/utilities/attack/damage")
	local DamageProfileTemplates = require("scripts/settings/damage/damage_profile_templates")
	local breed = ScriptUnit.extension(unit, "unit_data_system"):breed()
	local direction = Vector3.normalize(Vector3.flat(POSITION_LOOKUP[unit] - POSITION_LOOKUP[attacking_unit]))
	local damage_result = AttackSettings.attack_results.damaged
	local attack_type = AttackSettings.attack_types.buff
	local damage_profile = DamageProfileTemplates.default
	local owner_unit = optional_owner_unit or attacking_unit

	if not ALIVE[owner_unit] then
		owner_unit = attacking_unit
	end

	Damage.deal_damage(unit, breed, attacking_unit, owner_unit, damage_result, attack_type, damage_profile, amount, 0, 0, nil, direction, "torso", nil, false, nil, nil, nil, false, 0, 0, 0)
end

GrudgeMarksUtils.deal_non_lethal_health_damage = function (unit, amount)
	local health_extension = ScriptUnit.has_extension(unit, "health_system")

	if not health_extension then
		return 0
	end

	local damage = math.min(amount, health_extension:current_health() - 1)

	if damage <= 0 then
		return 0
	end

	health_extension:add_damage(damage, 0)

	return damage
end

GrudgeMarksUtils.create_explosion = function (world, physics_world, unit, position, explosion_template_name, power_level)
	local Explosion = require("scripts/utilities/attack/explosion")
	local ExplosionTemplates = require("scripts/settings/damage/explosion_templates")
	local explosion_template = ExplosionTemplates[explosion_template_name]
	local rotation = Quaternion.look(Vector3.up())

	Explosion.create_explosion(world, physics_world, position, rotation, unit, explosion_template, power_level, 1, nil)
end

GrudgeMarksUtils.can_teleport_minion = function (unit)
	local locomotion_extension = ScriptUnit.has_extension(unit, "locomotion_system")

	if not locomotion_extension or locomotion_extension:get_movement_type() ~= "snap_to_navmesh" then
		return false
	end

	local navigation_extension = ScriptUnit.has_extension(unit, "navigation_system")

	return not navigation_extension or not navigation_extension:is_using_smart_object()
end

GrudgeMarksUtils.teleport_minion = function (unit, position, rotation)
	local navigation_extension = ScriptUnit.has_extension(unit, "navigation_system")

	if navigation_extension then
		navigation_extension:set_nav_bot_position(position)
	end

	ScriptUnit.extension(unit, "locomotion_system"):teleport_to(position, rotation)
end

GrudgeMarksUtils.roll_weighted_breed = function (breed_names, breed_weights, total_weight)
	local roll = math.random() * total_weight
	local accumulated = 0

	for i = 1, #breed_names do
		local breed_name = breed_names[i]

		accumulated = accumulated + breed_weights[breed_name]

		if roll <= accumulated then
			return breed_name
		end
	end

	return breed_names[#breed_names]
end

local _spawn_player_units = {}
local _spawn_used_positions = {}

local function _collect_enemy_players(source_unit, out_player_units)
	table.clear(out_player_units)

	local side = Managers.state.extension:system("side_system").side_by_unit[source_unit]
	local player_units = side and side.valid_enemy_player_units

	if not player_units then
		return
	end

	for i = 1, #player_units do
		local player_unit = player_units[i]

		if HEALTH_ALIVE[player_unit] then
			out_player_units[#out_player_units + 1] = player_unit
		end
	end

	return side
end

local function _spawn_aim_position(player_unit)
	local position

	if Unit.has_node(player_unit, spawn_settings.aim_node) then
		position = Unit.world_position(player_unit, Unit.node(player_unit, spawn_settings.aim_node))
	else
		position = POSITION_LOOKUP[player_unit] + Vector3.up() * spawn_settings.eye_height
	end

	return Vector3Box(position)
end

local function _spawn_position_too_close(position_box, used_positions)
	for i = 1, #used_positions do
		local distance_sq = Vector3.distance_squared(position_box:unbox(), used_positions[i]:unbox())

		if distance_sq < spawn_settings.min_separation_sq then
			return true
		end
	end

	return false
end

local function _spawn_has_los(physics_world, position_box, aim_position_box)
	local from_box = Vector3Box(position_box:unbox() + Vector3.up() * spawn_settings.eye_height)
	local to_aim = aim_position_box:unbox() - from_box:unbox()
	local distance = Vector3.length(to_aim)

	if distance <= 0.1 then
		return false
	end

	local direction = Vector3.normalize(to_aim)
	local hit = PhysicsWorld.raycast(physics_world, from_box:unbox(), direction, distance, "any", "types", "both", "collision_filter", spawn_settings.los_filter)

	return not hit
end

local function _spawn_look_rotation(position_box, target_position_box)
	local to_target = Vector3.flat(target_position_box:unbox() - position_box:unbox())

	if Vector3.length_squared(to_target) <= 0.01 then
		return QuaternionBox(Quaternion.identity())
	end

	return QuaternionBox(Quaternion.look(Vector3.normalize(to_target)))
end

local function _find_firing_position(nav_world, traverse_logic, physics_world, target_position_box, aim_position_box, preferred_angle, min_distance, max_distance, num_tries, used_positions)
	local distances = {
		max_distance,
		(min_distance + max_distance) * 0.5,
		min_distance,
	}
	local angle_step = math.pi * 2 / num_tries

	for distance_index = 1, #distances do
		local distance = distances[distance_index]

		for try_index = 0, num_tries - 1 do
			local angle = preferred_angle + angle_step * try_index
			local direction = Vector3(math.sin(angle), math.cos(angle), 0)
			local wanted_position = target_position_box:unbox() + direction * distance
			local nav_position = NavQueries.position_on_mesh(nav_world, wanted_position, spawn_settings.nav_above, spawn_settings.nav_below, traverse_logic)

			if nav_position then
				local position_box = Vector3Box(nav_position)
				local has_room = not _spawn_position_too_close(position_box, used_positions)
				local has_los = has_room and _spawn_has_los(physics_world, position_box, aim_position_box)

				if has_los then
					return position_box, _spawn_look_rotation(position_box, target_position_box), true
				end
			end
		end
	end
end

local function _find_occluded_position(nav_world, target_position_box, side, min_distance, max_distance, occluded_group_range)
	local nav_spawn_points = Managers.state.main_path:nav_spawn_points()

	if not nav_spawn_points then
		return nil
	end

	local num_groups = GwNavSpawnPoints.get_count(nav_spawn_points)
	local position = SpawnPointQueries.get_random_occluded_position(nav_world, nav_spawn_points, target_position_box:unbox(), side, occluded_group_range, num_groups, min_distance, max_distance)

	if not position then
		return nil
	end

	local position_box = Vector3Box(position)

	return position_box, _spawn_look_rotation(position_box, target_position_box), false
end

local function _seed_spawn_line_of_sight(spawned_unit, target_unit, aim_position_box, position_box, target_position_box)
	local perception_extension = ScriptUnit.has_extension(spawned_unit, "perception_system")
	local blackboard = BLACKBOARDS[spawned_unit]

	if not perception_extension or not blackboard or not Blackboard.has_component(blackboard, "perception") then
		return
	end

	perception_extension:set_last_los_position(target_unit, aim_position_box:unbox())

	local perception_component = Blackboard.write_component(blackboard, "perception")

	perception_component.has_good_last_los_position = true
	perception_component.target_distance = Vector3.distance(position_box:unbox(), target_position_box:unbox())
end

local function _seed_spawn_line_of_sight(spawned_unit, target_unit, aim_position_box, position_box, target_position_box)
	local perception_extension = ScriptUnit.has_extension(spawned_unit, "perception_system")
	local blackboard = BLACKBOARDS[spawned_unit]

	if not perception_extension or not blackboard or not Blackboard.has_component(blackboard, "perception") then
		return
	end

	perception_extension:set_last_los_position(target_unit, aim_position_box:unbox())

	local perception_component = Blackboard.write_component(blackboard, "perception")

	perception_component.has_good_last_los_position = true
	perception_component.target_distance = Vector3.distance(position_box:unbox(), target_position_box:unbox())
end

local function _spawn_aggroed_minion(side_id, breed_name, position_box, rotation_box, target_unit, debug_source)
	local minion_spawn_manager = Managers.state.minion_spawn
	local param_table = minion_spawn_manager:request_param_table()

	param_table.optional_aggro_state = aggro_states.aggroed
	param_table.optional_target_unit = target_unit

	local spawn_position = position_box:unbox()
	local spawn_rotation = rotation_box:unbox()

	return minion_spawn_manager:spawn_minion(breed_name, spawn_position, spawn_rotation, side_id, param_table)
end

GrudgeMarksUtils.spawn_minions_around_players = function (source_unit, breed_name, num_minions, min_spawn_distance, max_spawn_distance, spawn_tries, occluded_group_range, debug_source)
	local source_name = debug_source or breed_name
	local spawned_units = {}

	if num_minions <= 0 then
		return spawned_units
	end

	local side = _collect_enemy_players(source_unit, _spawn_player_units)
	local num_players = #_spawn_player_units

	if not side or num_players == 0 then
		Log.warning("GrudgeMarks", "%s found no players to target", source_name)

		return spawned_units
	end

	local navigation_extension = ScriptUnit.has_extension(source_unit, "navigation_system")
	local blackboard = BLACKBOARDS[source_unit]
	local has_spawn_component = blackboard and Blackboard.has_component(blackboard, "spawn")

	if not navigation_extension or not has_spawn_component then
		Log.warning("GrudgeMarks", "%s missing navigation, skipped minion spawn", source_name)

		return spawned_units
	end

	local nav_world = navigation_extension:nav_world()
	local traverse_logic = navigation_extension:traverse_logic()
	local physics_world = blackboard.spawn.physics_world
	local side_id = side.side_id
	local base_angle = math.random() * math.pi * 2
	local angle_step = math.pi * 2 / num_minions

	table.clear(_spawn_used_positions)

	local num_with_los = 0

	for i = 1, num_minions do
		local target_unit = _spawn_player_units[(i - 1) % num_players + 1]
		local target_position_box = Vector3Box(POSITION_LOOKUP[target_unit])
		local aim_position_box = _spawn_aim_position(target_unit)
		local preferred_angle = base_angle + angle_step * (i - 1)
		local position_box, rotation_box, has_los = _find_firing_position(nav_world, traverse_logic, physics_world, target_position_box, aim_position_box, preferred_angle, min_spawn_distance, max_spawn_distance, spawn_tries, _spawn_used_positions)

		if not position_box then
			position_box, rotation_box, has_los = _find_occluded_position(nav_world, target_position_box, side, min_spawn_distance, max_spawn_distance, occluded_group_range)
		end

		if position_box then
			local spawned_unit = _spawn_aggroed_minion(side_id, breed_name, position_box, rotation_box, target_unit, debug_source)

			_spawn_used_positions[#_spawn_used_positions + 1] = position_box

			if has_los then
				_seed_spawn_line_of_sight(spawned_unit, target_unit, aim_position_box, position_box, target_position_box)

				num_with_los = num_with_los + 1
			end

			spawned_units[#spawned_units + 1] = spawned_unit
		else
			Log.warning("GrudgeMarks", "%s failed to place minion %d/%d", source_name, i, num_minions)
		end
	end

	Log.info("GrudgeMarks", "%s spawned %d/%d minions, %d with line of sight", source_name, #spawned_units, num_minions, num_with_los)

	return spawned_units
end

GrudgeMarksUtils.with_ground_aura = function (template, settings, hooks)
	local on_start, on_stop, on_player_tick, on_minion_tick = hooks.on_start, hooks.on_stop, hooks.on_player_tick, hooks.on_minion_tick

	template.start_func = function (template_data, template_context)
		local world = template_context.world

		template_data.world = world
		template_data.effect_id = GrudgeMarksUtils.spawn_ground_decal(world, template_context.unit, settings.decal_particle_name, settings.radius)
		template_data.next_tick_t = FixedFrame.get_latest_fixed_time() + settings.tick_interval
		template_data.units_in_range = {}

		if on_start then
			on_start(template_data, template_context)
		end
	end

	template.update_func = function (template_data, template_context, dt, t)
		local unit = template_context.unit

		GrudgeMarksUtils.update_ground_decal(template_data.world, template_data.effect_id, unit)

		if not template_context.is_server or not HEALTH_ALIVE[unit] then
			return
		end

		local fixed_t = FixedFrame.get_latest_fixed_time()

		if fixed_t < template_data.next_tick_t then
			return
		end

		template_data.next_tick_t = fixed_t + settings.tick_interval

		local units_in_range = template_data.units_in_range

		if on_player_tick then
			table.clear(units_in_range)

			local num_players = GrudgeMarksUtils.enemy_players_in_radius(unit, settings.radius, settings.max_height_difference, units_in_range)

			for i = 1, num_players do
				on_player_tick(units_in_range[i], template_context, fixed_t)
			end
		end

		if on_minion_tick then
			table.clear(units_in_range)

			local num_minions = GrudgeMarksUtils.allied_minions_in_radius(unit, settings.radius, settings.max_height_difference, units_in_range)

			for i = 1, num_minions do
				on_minion_tick(units_in_range[i], template_context, fixed_t)
			end
		end
	end

	template.stop_func = function (template_data, template_context)
		GrudgeMarksUtils.stop_ground_decal(template_data.world, template_data.effect_id)

		template_data.effect_id = nil

		if on_stop then
			on_stop(template_data, template_context)
		end
	end

	return template
end

GrudgeMarksUtils.spawn_ground_decal = function (world, parent_unit, particle_name, radius)
	if DEDICATED_SERVER then
		return nil
	end

	local effect_id = World.create_particles(world, particle_name, Unit.world_position(parent_unit, 1), Quaternion.identity())
	local diameter = Vector3(radius * 2, 0, 0)
	local size_x_index = World.find_particles_variable(world, particle_name, "size_x")
	local size_z_index = World.find_particles_variable(world, particle_name, "size_z")

	World.set_particles_variable(world, effect_id, size_x_index, diameter)
	World.set_particles_variable(world, effect_id, size_z_index, diameter)

	return effect_id
end

GrudgeMarksUtils.update_ground_decal = function (world, effect_id, parent_unit)
	if effect_id and ALIVE[parent_unit] then
		World.move_particles(world, effect_id, POSITION_LOOKUP[parent_unit], Quaternion.identity())
	end
end

GrudgeMarksUtils.stop_ground_decal = function (world, effect_id)
	if world and effect_id then
		World.stop_spawning_particles(world, effect_id)
	end
end

GrudgeMarksUtils.beam_anchor_position = function (unit, node_name, fallback_height)
	if node_name and Unit.has_node(unit, node_name) then
		return Unit.world_position(unit, Unit.node(unit, node_name))
	end

	return POSITION_LOOKUP[unit] + Vector3.up() * fallback_height
end

GrudgeMarksUtils.update_beam = function (world, effect_id, particle_name, from_position, to_position)
	effect_id = effect_id or World.create_particles(world, particle_name, from_position, Quaternion.identity())

	GrudgeMarksUtils.move_beam(world, effect_id, particle_name, from_position, to_position)

	return effect_id
end

GrudgeMarksUtils.move_beam = function (world, effect_id, particle_name, from_position, to_position)
	local to_target = to_position - from_position
	local distance = Vector3.length(to_target)

	if distance > 0.001 then
		World.move_particles(world, effect_id, from_position, Quaternion.look(to_target / distance))
	end

	local length_index = World.find_particles_variable(world, particle_name, "length")

	World.set_particles_variable(world, effect_id, length_index, Vector3(distance, distance, distance))
end

GrudgeMarksUtils.destroy_beam = function (world, effect_id)
	if world and effect_id then
		World.destroy_particles(world, effect_id)
	end
end

local GLOWING_EYES_PARTICLE_NAME = "content/fx/particles/enemies/red_glowing_eyes"
local EYE_NODE_NAMES = {
	"j_lefteye",
	"j_righteye",
}

local function _glowing_eye_material_variables(color)
	return {
		{
			material_name = "eye_flash_init",
			variable_name = "material_variable_21872256",
			value = color,
		},
		{
			material_name = "eye_glow",
			variable_name = "trail_color",
			value = color,
		},
		{
			material_name = "eye_socket",
			variable_name = "material_variable_21872256",
			value = color,
		},
	}
end

GrudgeMarksUtils.glowing_eye_node_effects = function (color)
	local node_effects = {}

	for i = 1, #EYE_NODE_NAMES do
		node_effects[i] = {
			node_name = EYE_NODE_NAMES[i],
			vfx = {
				orphaned_policy = "stop",
				stop_type = "destroy",
				particle_effect = GLOWING_EYES_PARTICLE_NAME,
				material_variables = _glowing_eye_material_variables(color),
			},
		}
	end

	return node_effects
end

GrudgeMarksUtils.spawn_player_glowing_eyes = function (world, player_unit, player, is_local_unit, color)
	local is_own_first_person_unit = is_local_unit and player and player:is_human_controlled()

	if is_own_first_person_unit then
		return nil
	end

	local visual_loadout_extension = ScriptUnit.has_extension(player_unit, "visual_loadout_system")
	local face_unit = visual_loadout_extension and visual_loadout_extension:unit_3p_from_slot("slot_body_face")

	if not face_unit then
		return nil
	end

	local material_variables = _glowing_eye_material_variables(color)
	local particle_ids = {}

	for i = 1, #EYE_NODE_NAMES do
		local node_name = EYE_NODE_NAMES[i]

		if Unit.has_node(face_unit, node_name) then
			local node_index = Unit.node(face_unit, node_name)
			local position = Unit.world_position(face_unit, node_index)
			local particle_id = World.create_particles(world, GLOWING_EYES_PARTICLE_NAME, position)

			World.link_particles(world, particle_id, face_unit, node_index, Matrix4x4.identity(), "destroy")

			for j = 1, #material_variables do
				local entry = material_variables[j]
				local value = Vector3(entry.value[1], entry.value[2], entry.value[3])

				World.set_particles_material_vector3(world, particle_id, entry.material_name, entry.variable_name, value)
			end

			particle_ids[#particle_ids + 1] = particle_id
		end
	end

	return particle_ids
end

GrudgeMarksUtils.destroy_player_glowing_eyes = function (world, particle_ids)
	if not particle_ids then
		return
	end

	for i = 1, #particle_ids do
		World.destroy_particles(world, particle_ids[i])
	end
end

GrudgeMarksUtils.spawn_player_attached_particle = function (world, player_unit, player, is_local_unit, particle_name, node_name, fallback_height)
	local is_own_first_person_unit = is_local_unit and player and player:is_human_controlled()

	if is_own_first_person_unit or not ALIVE[player_unit] then
		return nil
	end

	local has_node = node_name and Unit.has_node(player_unit, node_name)
	local node_index = has_node and Unit.node(player_unit, node_name) or 1
	local offset = has_node and Vector3.zero() or Vector3.up() * fallback_height
	local particle_id = World.create_particles(world, particle_name, Unit.world_position(player_unit, node_index) + offset)

	World.link_particles(world, particle_id, player_unit, node_index, Matrix4x4.from_translation(offset), "destroy")

	return particle_id
end

GrudgeMarksUtils.stop_player_attached_particle = function (world, particle_id)
	if world and particle_id then
		World.stop_spawning_particles(world, particle_id)
	end
end

GrudgeMarksUtils.attach_units = function (world, parent_unit, attach_settings, optional_breed_name)
	local units_by_breed = attach_settings.units_by_breed
	local units = units_by_breed and optional_breed_name and units_by_breed[optional_breed_name] or attach_settings.units
	local num_units = #units
	local attach_nodes = attach_settings.attach_nodes
	local local_rotation = attach_settings.local_rotation
	local attached_units = {}

	for i = 1, #attach_nodes do
		local node_name = attach_nodes[i]

		if Unit.has_node(parent_unit, node_name) then
			local unit_settings = units[#attached_units % num_units + 1]
			local attached_unit = World.spawn_unit_ex(world, unit_settings.unit_name, nil, Unit.world_position(parent_unit, 1))

			World.link_unit(world, attached_unit, 1, parent_unit, Unit.node(parent_unit, node_name))

			local embed_depth_by_breed = unit_settings.embed_depth_by_breed
			local embed_depth = embed_depth_by_breed and optional_breed_name and embed_depth_by_breed[optional_breed_name] or unit_settings.embed_depth

			Unit.set_local_position(attached_unit, 1, Vector3(0, 0, -embed_depth))

			if local_rotation then
				Unit.set_local_rotation(attached_unit, 1, local_rotation:unbox())
			end

			attached_units[#attached_units + 1] = attached_unit
		end
	end

	return attached_units
end

GrudgeMarksUtils.destroy_attached_units = function (world, attached_units)
	if not attached_units then
		return
	end

	for i = 1, #attached_units do
		local attached_unit = attached_units[i]

		if Unit.alive(attached_unit) then
			World.destroy_unit(world, attached_unit)
		end
	end
end

return GrudgeMarksUtils
