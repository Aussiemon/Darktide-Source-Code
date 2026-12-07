-- chunkname: @scripts/extension_systems/behavior/nodes/actions/bt_spewer_retreat_action.lua

require("scripts/extension_systems/behavior/nodes/bt_node")

local Blackboard = require("scripts/extension_systems/blackboard/utilities/blackboard")
local EffectTemplates = require("scripts/settings/fx/effect_templates")
local MinionMovement = require("scripts/utilities/minion_movement")
local NavQueries = require("scripts/utilities/nav_queries")
local SlotSystemSettings = require("scripts/settings/slot/slot_system_settings")
local BtSpewerRetreatAction = class("BtSpewerRetreatAction", "BtNode")

BtSpewerRetreatAction.TIME_TO_FIRST_EVALUATE = {
	0.25,
	0.5,
}
BtSpewerRetreatAction.CONSECUTIVE_EVALUATE_INTERVAL = {
	0.4,
	0.7,
}

local RETREAT_ANGLES = {
	0,
	25,
	-25,
	50,
	-50,
	80,
	-80,
	115,
	-115,
}
local NAV_ABOVE, NAV_BELOW = 2, 2
local REPICK_TARGET_MOVE_SQ = 9
local CORNERED_REPICK_INTERVAL = 0.3
local NAV_BORDER_HORIZONTAL_LIMIT = 1
local NAV_BORDER_DISTANCE = 0.05

BtSpewerRetreatAction.enter = function (self, unit, breed, blackboard, scratchpad, action_data, t)
	scratchpad.behavior_component = Blackboard.write_component(blackboard, "behavior")
	scratchpad.perception_component = blackboard.perception
	scratchpad.perception_extension = ScriptUnit.extension(unit, "perception_system")

	local navigation_extension = ScriptUnit.extension(unit, "navigation_system")

	scratchpad.navigation_extension = navigation_extension
	scratchpad.animation_extension = ScriptUnit.extension(unit, "animation_system")
	scratchpad.locomotion_extension = ScriptUnit.extension(unit, "locomotion_system")

	navigation_extension:set_enabled(true, action_data.speed)

	scratchpad.has_destination = false
	scratchpad.goal_position = Vector3Box()
	scratchpad.last_target_position = Vector3Box()
	scratchpad.time_to_next_evaluate = t + math.random_range(BtSpewerRetreatAction.TIME_TO_FIRST_EVALUATE[1], BtSpewerRetreatAction.TIME_TO_FIRST_EVALUATE[2])

	if action_data.flee_anim_event then
		self:_try_start_flee_anim(unit, scratchpad, action_data, t)
	end

	if action_data.effect_template_name then
		scratchpad.fx_system = Managers.state.extension:system("fx_system")
	end
end

BtSpewerRetreatAction.leave = function (self, unit, breed, blackboard, scratchpad, action_data, t, reason, destroy)
	if scratchpad.is_anim_driven then
		MinionMovement.set_anim_driven(scratchpad, false)
	end

	scratchpad.navigation_extension:set_enabled(false)

	local effect_id = scratchpad.effect_id

	if effect_id then
		scratchpad.fx_system:stop_template_effect(effect_id)

		scratchpad.effect_id = nil
	end
end

BtSpewerRetreatAction._update_effect_template = function (self, unit, scratchpad, action_data)
	local navigation_extension = scratchpad.navigation_extension

	if not navigation_extension:is_following_path() then
		return
	end

	local effect_id = scratchpad.effect_id

	if effect_id then
		local remaining_path_distance = navigation_extension:remaining_distance_from_progress_to_end_of_path()

		if remaining_path_distance >= action_data.effect_template_stop_distance then
			scratchpad.fx_system:stop_template_effect(effect_id)

			scratchpad.effect_id = nil
		end

		return
	end

	local start_distance = action_data.effect_template_start_distance
	local has_upcoming_smart_object = navigation_extension:path_distance_to_next_smart_object(start_distance)

	if has_upcoming_smart_object then
		return
	end

	local remaining_path_distance = navigation_extension:remaining_distance_from_progress_to_end_of_path()

	if remaining_path_distance <= start_distance then
		local effect_template = EffectTemplates[action_data.effect_template_name]

		scratchpad.effect_id = scratchpad.fx_system:start_template_effect(effect_template, unit)
	end
end

BtSpewerRetreatAction._try_start_flee_anim = function (self, unit, scratchpad, action_data, t)
	local perception_component = scratchpad.perception_component
	local target_unit = perception_component.target_unit

	if not ALIVE[target_unit] then
		return
	end

	local retreat_distance = action_data.retreat_distance

	if retreat_distance and retreat_distance <= perception_component.target_distance then
		return
	end

	local goal_position = self:_find_retreat_position(unit, scratchpad, action_data, target_unit)

	if not goal_position then
		return
	end

	local flat_to_goal_direction = Vector3.normalize(Vector3.flat(goal_position - POSITION_LOOKUP[unit]))
	local flat_forward = Vector3.normalize(Vector3.flat(Quaternion.forward(Unit.local_rotation(unit, 1))))
	local goal_is_behind = Vector3.dot(flat_to_goal_direction, flat_forward) <= action_data.flee_anim_max_dot

	if not goal_is_behind then
		return
	end

	scratchpad.navigation_extension:move_to(goal_position)
	scratchpad.goal_position:store(goal_position)
	scratchpad.last_target_position:store(POSITION_LOOKUP[target_unit])

	scratchpad.has_destination = true

	local flee_anim_event = action_data.flee_anim_event

	scratchpad.animation_extension:anim_event(flee_anim_event)

	scratchpad.behavior_component.move_state = "moving"

	MinionMovement.set_anim_driven(scratchpad, true)

	scratchpad.move_start_anim_event_name = flee_anim_event
	scratchpad.start_rotation_timing = t + action_data.start_move_rotation_timings[flee_anim_event]
	scratchpad.flee_anim_end_t = t + action_data.flee_anim_duration
end

BtSpewerRetreatAction._update_flee_anim = function (self, unit, scratchpad, action_data, dt, t)
	if scratchpad.is_anim_driven then
		if t >= scratchpad.start_rotation_timing then
			local goal_position = scratchpad.goal_position:unbox()

			MinionMovement.update_anim_driven_start_rotation(unit, scratchpad, action_data, t, goal_position)
		end

		return
	end

	local navigation_extension = scratchpad.navigation_extension

	if t < scratchpad.flee_anim_end_t then
		MinionMovement.apply_animation_wanted_movement_speed(unit, navigation_extension, dt)

		return
	end

	scratchpad.flee_anim_end_t = nil

	navigation_extension:set_max_speed(action_data.speed)

	local move_anim_event = action_data.move_anim_event

	if move_anim_event then
		scratchpad.animation_extension:anim_event(move_anim_event)
	end
end

BtSpewerRetreatAction._move_destination = function (self, scratchpad)
	local navigation_extension = scratchpad.navigation_extension

	if navigation_extension:has_path() then
		local current_node, next_node_in_path = navigation_extension:current_and_next_node_positions_in_path()

		return next_node_in_path or current_node or scratchpad.goal_position:unbox()
	end

	return scratchpad.goal_position:unbox()
end

BtSpewerRetreatAction._start_move_anim = function (self, unit, scratchpad, action_data, t)
	local destination = self:_move_destination(scratchpad)
	local moving_direction_name = MinionMovement.get_moving_direction_name(unit, scratchpad, destination)
	local start_move_event = action_data.start_move_anim_events[moving_direction_name]

	scratchpad.animation_extension:anim_event(start_move_event)

	if moving_direction_name ~= "fwd" then
		MinionMovement.set_anim_driven(scratchpad, true)

		scratchpad.start_rotation_timing = t + action_data.start_move_rotation_timings[start_move_event]
		scratchpad.move_start_anim_event_name = start_move_event
	else
		scratchpad.start_rotation_timing = nil
		scratchpad.move_start_anim_event_name = nil
	end

	local anim_speed_duration = action_data.start_move_event_anim_speed_durations[start_move_event]

	scratchpad.start_move_anim_speed_end_t = anim_speed_duration and t + anim_speed_duration
	scratchpad.behavior_component.move_state = "moving"
end

BtSpewerRetreatAction._update_start_move_anim = function (self, unit, scratchpad, action_data, dt, t)
	local start_rotation_timing = scratchpad.start_rotation_timing

	if scratchpad.is_anim_driven and start_rotation_timing and start_rotation_timing <= t then
		local destination = self:_move_destination(scratchpad)

		MinionMovement.update_anim_driven_start_rotation(unit, scratchpad, action_data, t, destination)
	end

	local anim_speed_end_t = scratchpad.start_move_anim_speed_end_t

	if not anim_speed_end_t then
		return
	end

	local navigation_extension = scratchpad.navigation_extension

	if t < anim_speed_end_t then
		MinionMovement.apply_animation_wanted_movement_speed(unit, navigation_extension, dt)
	else
		navigation_extension:set_max_speed(action_data.speed)

		scratchpad.start_move_anim_speed_end_t = nil
	end
end

BtSpewerRetreatAction.run = function (self, unit, breed, blackboard, scratchpad, action_data, dt, t)
	local perception_component = scratchpad.perception_component
	local target_unit = perception_component.target_unit

	if not ALIVE[target_unit] then
		return "done"
	end

	local navigation_extension = scratchpad.navigation_extension
	local behavior_component = scratchpad.behavior_component

	if scratchpad.flee_anim_end_t then
		self:_update_flee_anim(unit, scratchpad, action_data, dt, t)

		if scratchpad.flee_anim_end_t then
			return "running"
		end
	end

	local retreat_distance = action_data.retreat_distance

	if retreat_distance then
		local target_distance = perception_component.target_distance

		if scratchpad.is_holding_position then
			scratchpad.is_holding_position = target_distance >= action_data.retreat_resume_distance
		elseif retreat_distance <= target_distance then
			scratchpad.is_holding_position = true
			scratchpad.has_destination = false

			navigation_extension:stop()
		end
	end

	local target_position = POSITION_LOOKUP[target_unit]
	local target_moved_sq = Vector3.distance_squared(target_position, scratchpad.last_target_position:unbox())
	local needs_new_destination = not scratchpad.has_destination or navigation_extension:has_reached_destination() or not navigation_extension:has_path() or target_moved_sq > REPICK_TARGET_MOVE_SQ
	local can_repick = scratchpad.has_destination or t >= (scratchpad.next_cornered_repick_t or 0)

	if needs_new_destination and can_repick and not scratchpad.is_holding_position then
		local goal_position

		if action_data.beeline then
			goal_position = self:_find_approach_position(scratchpad, target_unit)
		else
			goal_position = self:_find_retreat_position(unit, scratchpad, action_data, target_unit)
		end

		if goal_position then
			navigation_extension:move_to(goal_position)
			scratchpad.goal_position:store(goal_position)
			scratchpad.last_target_position:store(target_position)

			scratchpad.has_destination = true
		else
			scratchpad.has_destination = false
			scratchpad.next_cornered_repick_t = t + CORNERED_REPICK_INTERVAL
		end
	end

	if scratchpad.has_destination then
		if behavior_component.move_state ~= "moving" then
			if action_data.start_move_anim_events then
				if navigation_extension:is_following_path() then
					self:_start_move_anim(unit, scratchpad, action_data, t)
				end
			else
				local move_anim_event = action_data.move_anim_event

				if move_anim_event then
					scratchpad.animation_extension:anim_event(move_anim_event)
				end

				behavior_component.move_state = "moving"
			end
		end

		self:_update_start_move_anim(unit, scratchpad, action_data, dt, t)
	else
		local is_starting_idle = behavior_component.move_state ~= "idle"

		if is_starting_idle then
			MinionMovement.start_idle(scratchpad, behavior_component, action_data)

			if scratchpad.start_move_anim_speed_end_t then
				navigation_extension:set_max_speed(action_data.speed)

				scratchpad.start_move_anim_speed_end_t = nil
			end
		end

		if not scratchpad.is_holding_position then
			MinionMovement.rotate_towards_target_unit(unit, scratchpad)
		elseif is_starting_idle then
			local flat_forward = Vector3.normalize(Vector3.flat(Quaternion.forward(Unit.local_rotation(unit, 1))))

			scratchpad.locomotion_extension:set_wanted_rotation(Quaternion.look(flat_forward))
		end
	end

	if action_data.effect_template_name then
		self:_update_effect_template(unit, scratchpad, action_data)
	end

	local should_evaluate = t >= scratchpad.time_to_next_evaluate

	if should_evaluate then
		scratchpad.time_to_next_evaluate = t + math.random_range(BtSpewerRetreatAction.CONSECUTIVE_EVALUATE_INTERVAL[1], BtSpewerRetreatAction.CONSECUTIVE_EVALUATE_INTERVAL[2])
	end

	return "running", should_evaluate
end

local function _target_position_on_nav_mesh(nav_world, traverse_logic, target_position)
	local position_on_mesh = NavQueries.position_on_mesh(nav_world, target_position, NAV_ABOVE, NAV_BELOW, traverse_logic)

	if position_on_mesh then
		return position_on_mesh
	end

	local border_position = GwNavQueries.inside_position_from_outside_position(nav_world, target_position, NAV_ABOVE, NAV_BELOW, NAV_BORDER_HORIZONTAL_LIMIT, NAV_BORDER_DISTANCE, traverse_logic)

	if border_position and GwNavQueries.triangle_from_position(nav_world, border_position, NAV_ABOVE, NAV_BELOW, traverse_logic) then
		return border_position
	end

	return NavQueries.position_on_mesh(nav_world, target_position, NAV_ABOVE, SlotSystemSettings.slot_z_max_down, traverse_logic)
end

BtSpewerRetreatAction._find_approach_position = function (self, scratchpad, target_unit)
	local navigation_extension = scratchpad.navigation_extension
	local nav_world = navigation_extension:nav_world()
	local traverse_logic = navigation_extension:traverse_logic()
	local target_position = POSITION_LOOKUP[target_unit]

	return _target_position_on_nav_mesh(nav_world, traverse_logic, target_position)
end

BtSpewerRetreatAction._find_retreat_position = function (self, unit, scratchpad, action_data, target_unit)
	local navigation_extension = scratchpad.navigation_extension
	local nav_world = navigation_extension:nav_world()
	local traverse_logic = navigation_extension:traverse_logic()
	local self_position = POSITION_LOOKUP[unit]
	local target_position = POSITION_LOOKUP[target_unit]
	local from_position = NavQueries.position_on_mesh(nav_world, self_position, NAV_ABOVE, NAV_BELOW, traverse_logic) or self_position
	local away_direction = Vector3.flat(from_position - target_position)

	if Vector3.length_squared(away_direction) < 0.01 then
		away_direction = Vector3.flat(Quaternion.forward(Unit.local_rotation(unit, 1)))
	end

	away_direction = Vector3.normalize(away_direction)

	local current_distance = Vector3.distance(from_position, target_position)
	local step = action_data.retreat_step
	local min_progress = action_data.min_retreat_progress or 1.5
	local up = Vector3.up()

	for i = 1, #RETREAT_ANGLES do
		local radians = math.rad(RETREAT_ANGLES[i])
		local direction = Quaternion.rotate(Quaternion.axis_angle(up, radians), away_direction)
		local wanted_position = from_position + direction * step
		local _, hit_position = GwNavQueries.raycast(nav_world, from_position, wanted_position, traverse_logic)

		if hit_position then
			local moved = Vector3.distance(hit_position, from_position)
			local new_distance = Vector3.distance(hit_position, target_position)

			if min_progress <= moved and current_distance < new_distance then
				return hit_position
			end
		end
	end

	return nil
end

return BtSpewerRetreatAction
