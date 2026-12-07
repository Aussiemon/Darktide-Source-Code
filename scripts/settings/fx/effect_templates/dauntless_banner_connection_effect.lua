-- chunkname: @scripts/settings/fx/effect_templates/dauntless_banner_connection_effect.lua

local VFX = "content/fx/particles/abilities/dauntless/dauntless_banner_beam"
local effect_template = {
	name = "dauntless_banner_connection",
	resources = VFX,
	start = function (template_data, template_context)
		local world = template_context.world

		template_data.hit_distance_variable = World.find_particles_variable(world, VFX, "hit_distance")
	end,
	update = function (template_data, template_context, dt, t)
		local banner_unit = template_data.unit
		local target_unit = template_data.target_unit
		local from_position, target_position
		local valid = ALIVE[banner_unit] and ALIVE[target_unit]

		if valid then
			from_position = Unit.world_position(banner_unit, template_data.node)
			target_position = Unit.world_position(target_unit, template_data.target_node)

			local world = template_context.world
			local direction, length = Vector3.direction_length(target_position - from_position)
			local rotation = Quaternion.look(direction)
			local beam = template_data.beam
			local hit_distance_variable = template_data.hit_distance_variable

			if beam and World.are_particles_playing(world, beam) then
				World.move_particles(world, beam, from_position, rotation)
				World.set_particles_variable(world, beam, hit_distance_variable, Vector3(0.5, length, 0.5))
			else
				beam = World.create_particles(world, VFX, from_position, rotation)
				template_data.beam = beam

				World.set_particles_variable(world, beam, hit_distance_variable, Vector3(0.5, length, 0.5))
			end
		elseif template_data.beam then
			World.destroy_particles(template_context.world, template_data.beam)

			template_data.beam = nil
		end
	end,
	stop = function (template_data, template_context)
		if template_data.beam then
			World.destroy_particles(template_context.world, template_data.beam)

			template_data.beam = nil
		end
	end,
}

return effect_template
