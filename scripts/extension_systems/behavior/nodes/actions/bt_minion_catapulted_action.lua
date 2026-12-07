-- chunkname: @scripts/extension_systems/behavior/nodes/actions/bt_minion_catapulted_action.lua

require("scripts/extension_systems/behavior/nodes/bt_node")

local Attack = require("scripts/utilities/attack/attack")
local Blackboard = require("scripts/extension_systems/blackboard/utilities/blackboard")
local DamageProfileTemplates = require("scripts/settings/damage/damage_profile_templates")
local NavQueries = require("scripts/utilities/nav_queries")
local BASE_LAYER_EMPTY_EVENT = "base_layer_to_empty"
local DEFAULT_GRAVITY = 9.82
local DEFAULT_MIN_AIR_TIME = 0.15
local DEFAULT_MAX_AIR_TIME = 2
local BtMinionCatapultedAction = class("BtMinionCatapultedAction", "BtNode")

BtMinionCatapultedAction.enter = function (self, unit, breed, blackboard, scratchpad, action_data, t)
	local catapulted_component = Blackboard.write_component(blackboard, "catapulted")

	scratchpad.catapulted_component = catapulted_component
	scratchpad.can_land_t = t + (action_data.min_air_time or DEFAULT_MIN_AIR_TIME)
	scratchpad.force_land_t = t + (action_data.max_air_time or DEFAULT_MAX_AIR_TIME)
	scratchpad.gravity = action_data.gravity or DEFAULT_GRAVITY

	local navigation_extension = ScriptUnit.extension(unit, "navigation_system")

	navigation_extension:set_enabled(false)

	scratchpad.nav_world = navigation_extension:nav_world()

	local locomotion_extension = ScriptUnit.extension(unit, "locomotion_system")

	scratchpad.locomotion_extension = locomotion_extension

	local ignore_forced_mover_kill = true

	locomotion_extension:set_movement_type("constrained_by_mover", nil, ignore_forced_mover_kill)
	locomotion_extension:set_affected_by_gravity(false)

	local anim_event = action_data.anim_event

	if anim_event then
		local animation_extension = ScriptUnit.extension(unit, "animation_system")

		animation_extension:anim_event(BASE_LAYER_EMPTY_EVENT)
		animation_extension:anim_event(anim_event)
	end
end

BtMinionCatapultedAction.leave = function (self, unit, breed, blackboard, scratchpad, action_data, t, reason, destroy)
	local catapulted_component = Blackboard.write_component(blackboard, "catapulted")

	catapulted_component.is_catapulted = false

	if not HEALTH_ALIVE[unit] or destroy then
		return
	end

	local locomotion_extension = scratchpad.locomotion_extension

	locomotion_extension:set_wanted_velocity(Vector3.zero())
	locomotion_extension:set_affected_by_gravity(false)
	locomotion_extension:set_movement_type("snap_to_navmesh")

	local navigation_extension = ScriptUnit.extension(unit, "navigation_system")

	navigation_extension:set_enabled(true, breed.run_speed)
	navigation_extension:stop()
end

BtMinionCatapultedAction.run = function (self, unit, breed, blackboard, scratchpad, action_data, dt, t)
	local catapulted_component = scratchpad.catapulted_component
	local velocity = catapulted_component.velocity:unbox()

	velocity = velocity - Vector3.up() * (scratchpad.gravity * dt)

	local locomotion_extension = scratchpad.locomotion_extension

	locomotion_extension:set_wanted_velocity(velocity)
	catapulted_component.velocity:store(velocity)

	local mover = Unit.mover(unit)
	local can_land = t >= scratchpad.can_land_t
	local hit_ground = mover and Mover.collides_down(mover) and can_land
	local hit_wall = action_data.explode_on_impact and mover and Mover.collides_sides(mover) and can_land
	local has_landed = hit_ground or hit_wall or t >= scratchpad.force_land_t

	if not has_landed then
		return "running"
	end

	if action_data.explode_on_impact then
		local damage_profile = DamageProfileTemplates.poxwalker_bomber_instakill
		local hit_world_position = Unit.world_position(unit, 1)

		Attack.execute(unit, damage_profile, "instakill", true, "hit_world_position", hit_world_position)

		return "failed"
	end

	local position = POSITION_LOOKUP[unit]
	local nav_world = scratchpad.nav_world
	local nav_position = NavQueries.position_on_mesh(nav_world, position, 1, 1)

	if not nav_position then
		local vertical_range = 1
		local horizontal_tolerance = 1
		local distance_from_obstacle = 1.5

		nav_position = GwNavQueries.inside_position_from_outside_position(nav_world, position, vertical_range, vertical_range, horizontal_tolerance, distance_from_obstacle)
	end

	if not nav_position then
		local hit_world_position = Unit.world_position(unit, 1)

		Attack.execute(unit, DamageProfileTemplates.default, "instakill", true, "hit_world_position", hit_world_position)

		return "failed"
	end

	Unit.set_local_position(unit, 1, nav_position)

	return "done"
end

return BtMinionCatapultedAction
