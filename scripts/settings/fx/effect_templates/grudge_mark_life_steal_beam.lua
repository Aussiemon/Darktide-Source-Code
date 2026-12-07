-- chunkname: @scripts/settings/fx/effect_templates/grudge_mark_life_steal_beam.lua

local FX_NODE_NAME = "j_spine"
local BEAM_PARTICLE_NAME = "content/fx/particles/enemies/grudgemarks/grudge_mark_life_steal_beam"
local BEAM_LENGTH_VARIABLE_INDEX = 1
local BURST_PARTICLE_NAME = "content/fx/particles/enemies/grudgemarks/grudge_marks_regeneration_burst"
local BEAM_DURATION = 1.6
local resources = {
	beam_particle_name = BEAM_PARTICLE_NAME,
	burst_particle_name = BURST_PARTICLE_NAME,
}

local function _fx_node_position(unit)
	local node_index = Unit.has_node(unit, FX_NODE_NAME) and Unit.node(unit, FX_NODE_NAME) or 1

	return Unit.world_position(unit, node_index)
end

local function _beam_transform(template_data)
	local start_pos = _fx_node_position(template_data.target_unit)
	local end_pos = _fx_node_position(template_data.unit)
	local direction, length = Vector3.direction_length(end_pos - start_pos)

	return start_pos, Quaternion.look(direction, Vector3.up()), length
end

local function _update_beam(template_data, template_context, t)
	template_data.end_t = template_data.end_t or t + BEAM_DURATION

	local effect_id = template_data.effect_id

	if not effect_id then
		return
	end

	local world = template_context.world
	local can_follow = ALIVE[template_data.unit] and ALIVE[template_data.target_unit] and World.are_particles_playing(world, effect_id)

	if not can_follow then
		return
	end

	local start_pos, rotation, length = _beam_transform(template_data)

	World.move_particles(world, effect_id, start_pos, rotation)
	World.set_particles_variable(world, effect_id, BEAM_LENGTH_VARIABLE_INDEX, Vector3(length, 0, 0))
end

local effect_template = {
	name = "grudge_mark_life_steal_beam",
	resources = resources,
	start = function (template_data, template_context)
		if DEDICATED_SERVER then
			return
		end

		if not ALIVE[template_data.unit] or not ALIVE[template_data.target_unit] then
			return
		end

		local world = template_context.world
		local start_pos, rotation, length = _beam_transform(template_data)
		local effect_id = World.create_particles(world, BEAM_PARTICLE_NAME, start_pos, rotation, nil, template_data.particle_group)

		World.set_particles_variable(world, effect_id, BEAM_LENGTH_VARIABLE_INDEX, Vector3(length, 0, 0))

		template_data.effect_id = effect_id

		local end_pos = start_pos + Quaternion.forward(rotation) * length

		World.create_particles(world, BURST_PARTICLE_NAME, end_pos, nil, nil, template_data.particle_group)
	end,
	update = function (template_data, template_context, dt, t)
		_update_beam(template_data, template_context, t)
	end,
	exiting = function (template_data, template_context, dt, t)
		_update_beam(template_data, template_context, t)

		return t >= template_data.end_t
	end,
	stop = function (template_data, template_context)
		local effect_id = template_data.effect_id

		if not effect_id then
			return
		end

		local world = template_context.world

		if World.are_particles_playing(world, effect_id) then
			World.stop_spawning_particles(world, effect_id)
		end
	end,
}

return effect_template
