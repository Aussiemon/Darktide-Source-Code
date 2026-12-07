-- chunkname: @scripts/settings/fx/effect_templates/chaos_poxwalker_spewer_vomit.lua

local ChaosPoxwalkerSpewerSettings = require("scripts/settings/specials/chaos_poxwalker_spewer_settings")
local SpewerVomitCone = require("scripts/utilities/spewer_vomit_cone")
local STATES = ChaosPoxwalkerSpewerSettings.states
local cone = ChaosPoxwalkerSpewerSettings.cone
local vfx = ChaosPoxwalkerSpewerSettings.vfx
local sfx = ChaosPoxwalkerSpewerSettings.sfx
local SFX_TAIL_DURATION = ChaosPoxwalkerSpewerSettings.sfx_tail_duration
local CONE_RANGE_SCALE = cone.range / vfx.cone_particle_base_range
local PARTICLE_FORWARD_OFFSET = QuaternionBox(Quaternion.axis_angle(Vector3.up(), math.pi * 0.5))
local _get_state_and_aim_position, _switch_state, _cone_direction, _cone_pose, _start_aiming, _stop_aiming, _start_shooting, _update_shooting, _stop_shooting, _update_impact_sfx, _stop_impact_sfx, _get_or_create_source, _update_source, _destroy_source
local resources = {
	resources_vfx = vfx,
	resources_sfx = sfx,
}
local effect_template = {
	name = "chaos_poxwalker_spewer_vomit",
	resources = resources,
	start = function (template_data, template_context)
		local world = template_context.world
		local physics_world = World.physics_world(world)

		template_data.physics_world = physics_world
		template_data.force_field_system = Managers.state.extension:system("force_field_system")

		local unit = template_data.unit
		local game_session, game_object_id = Managers.state.game_session:game_session(), Managers.state.unit_spawner:game_object_id(unit)

		template_data.game_session, template_data.game_object_id = game_session, game_object_id
		template_data.from_node = Unit.node(unit, vfx.from_node)
		template_data.cone_velocity_variable = World.find_particles_variable(world, vfx.cone_particle, vfx.cone_velocity_variable_name)

		local state, aim_position = _get_state_and_aim_position(game_session, game_object_id)
		local t = Managers.time:time("gameplay")

		_switch_state(nil, state, aim_position, template_data, template_context, t)
	end,
	update = function (template_data, template_context, dt, t)
		local state, aim_position = _get_state_and_aim_position(template_data.game_session, template_data.game_object_id)

		if state ~= template_data.state then
			_switch_state(template_data.state, state, aim_position, template_data, template_context, t)
		elseif state == STATES.shooting then
			_update_shooting(template_data, template_context, aim_position)
		end

		_update_source(template_data, template_context, t)
	end,
	stop = function (template_data, template_context)
		_stop_aiming(template_data, template_context)
		_stop_shooting(template_data, template_context)
		_destroy_source(template_data, template_context)
	end,
}

function _get_state_and_aim_position(game_session, game_object_id)
	local state = GameSession.game_object_field(game_session, game_object_id, "state")
	local aim_position = GameSession.game_object_field(game_session, game_object_id, "aim_position")

	return state, aim_position
end

function _switch_state(previous_state, new_state, aim_position, template_data, template_context, t)
	if previous_state == STATES.aiming then
		_stop_aiming(template_data, template_context)
	elseif previous_state == STATES.shooting then
		_stop_shooting(template_data, template_context)
	end

	if new_state == STATES.aiming then
		_start_aiming(template_data, template_context)
	elseif new_state == STATES.shooting then
		_start_shooting(template_data, template_context, aim_position)
	end

	template_data.source_release_t = new_state == STATES.passive and template_data.source_id and t + SFX_TAIL_DURATION or nil
	template_data.state = new_state
end

function _cone_direction(unit, position, aim_position)
	local flat_direction = Vector3.flat(aim_position - position)

	if Vector3.length_squared(flat_direction) < 0.0001 then
		flat_direction = Vector3.flat(Quaternion.forward(Unit.world_rotation(unit, 1)))
	end

	return Vector3.normalize(flat_direction)
end

function _cone_pose(template_data, aim_position)
	local unit = template_data.unit
	local position = Unit.world_position(unit, template_data.from_node)
	local direction = _cone_direction(unit, position, aim_position)
	local rotation = Quaternion.multiply(Quaternion.look(direction), PARTICLE_FORWARD_OFFSET:unbox())
	local range = cone.range
	local reach = SpewerVomitCone.reach(template_data.physics_world, template_data.force_field_system, position, direction, range)
	local reach_fraction = reach / range
	local horizontal_scale = CONE_RANGE_SCALE * reach_fraction
	local velocity_scale = Vector3(horizontal_scale, horizontal_scale, vfx.cone_particle_height_scale * reach_fraction)
	local impact_position = SpewerVomitCone.landing_position(position, direction, reach)

	return position, rotation, velocity_scale, impact_position
end

function _start_aiming(template_data, template_context)
	local aim_particle_name = vfx.aim_particle

	if aim_particle_name then
		local world = template_context.world
		local unit, from_node = template_data.unit, template_data.from_node
		local position = Unit.world_position(unit, from_node)
		local particle_id = World.create_particles(world, aim_particle_name, position, Quaternion.identity(), nil, template_data.particle_group)

		World.link_particles(world, particle_id, unit, from_node, Matrix4x4.identity(), "stop")

		template_data.aim_particle_id = particle_id
	end

	local aim_sfx_event = sfx.aim_sfx_event

	if aim_sfx_event then
		local source_id = _get_or_create_source(template_data, template_context)

		WwiseWorld.trigger_resource_event(template_context.wwise_world, aim_sfx_event, source_id)
	end
end

function _stop_aiming(template_data, template_context)
	local particle_id = template_data.aim_particle_id

	if particle_id then
		World.stop_spawning_particles(template_context.world, particle_id)

		template_data.aim_particle_id = nil
	end
end

function _start_shooting(template_data, template_context, aim_position)
	local world = template_context.world
	local position, rotation, velocity_scale, impact_position = _cone_pose(template_data, aim_position)
	local particle_id = World.create_particles(world, vfx.cone_particle, position, rotation, nil, template_data.particle_group)

	World.set_particles_variable(world, particle_id, template_data.cone_velocity_variable, velocity_scale)

	template_data.cone_particle_id = particle_id

	local source_id = _get_or_create_source(template_data, template_context)

	WwiseWorld.trigger_resource_event(template_context.wwise_world, sfx.looping_sfx_start_event, source_id)

	template_data.is_looping_sfx_playing = true

	_update_impact_sfx(template_data, template_context, impact_position)
end

function _update_shooting(template_data, template_context, aim_position)
	local world = template_context.world
	local particle_id = template_data.cone_particle_id
	local position, rotation, velocity_scale, impact_position = _cone_pose(template_data, aim_position)

	World.move_particles(world, particle_id, position, rotation)
	World.set_particles_variable(world, particle_id, template_data.cone_velocity_variable, velocity_scale)
	_update_impact_sfx(template_data, template_context, impact_position)
end

function _stop_shooting(template_data, template_context)
	local particle_id = template_data.cone_particle_id

	if particle_id then
		World.stop_spawning_particles(template_context.world, particle_id)

		template_data.cone_particle_id = nil
	end

	if template_data.is_looping_sfx_playing then
		WwiseWorld.trigger_resource_event(template_context.wwise_world, sfx.looping_sfx_stop_event, template_data.source_id)

		template_data.is_looping_sfx_playing = nil
	end

	_stop_impact_sfx(template_data, template_context)
end

function _update_impact_sfx(template_data, template_context, impact_position)
	local impact_sfx_event = sfx.impact_sfx_start_event

	if not impact_sfx_event then
		return
	end

	local source_id = template_data.impact_source_id

	if not impact_position then
		_stop_impact_sfx(template_data, template_context)
	elseif source_id then
		WwiseWorld.set_source_position(template_context.wwise_world, source_id, impact_position)
	else
		local wwise_world = template_context.wwise_world

		source_id = WwiseWorld.make_manual_source(wwise_world, impact_position)

		WwiseWorld.trigger_resource_event(wwise_world, impact_sfx_event, source_id)

		template_data.impact_source_id = source_id
	end
end

function _stop_impact_sfx(template_data, template_context)
	local source_id = template_data.impact_source_id

	if source_id then
		WwiseWorld.destroy_manual_source(template_context.wwise_world, source_id)

		template_data.impact_source_id = nil
	end
end

function _get_or_create_source(template_data, template_context)
	local source_id = template_data.source_id

	if not source_id then
		local position = Unit.world_position(template_data.unit, template_data.from_node)

		source_id = WwiseWorld.make_manual_source(template_context.wwise_world, position)
		template_data.source_id = source_id
	end

	return source_id
end

function _update_source(template_data, template_context, t)
	local source_id = template_data.source_id

	if not source_id then
		return
	end

	local release_t = template_data.source_release_t

	if release_t and release_t <= t then
		_destroy_source(template_data, template_context)
	else
		local position = Unit.world_position(template_data.unit, template_data.from_node)

		WwiseWorld.set_source_position(template_context.wwise_world, source_id, position)
	end
end

function _destroy_source(template_data, template_context)
	local source_id = template_data.source_id

	if source_id then
		WwiseWorld.destroy_manual_source(template_context.wwise_world, source_id)

		template_data.source_id = nil
	end

	template_data.source_release_t = nil
end

return effect_template
