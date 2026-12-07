-- chunkname: @scripts/settings/fx/effect_templates/dauntless_buff_drone_indicator.lua

local TalentSettings = require("scripts/settings/talent/talent_settings")
local talent_settings = TalentSettings.dauntless
local VFX = {
	decal = "content/fx/particles/abilities/dauntless/dauntless_auto_broadcaster_decal",
	sound_waves = "content/fx/particles/abilities/dauntless/dauntless_auto_broadcaster_soundswaves",
}
local SFX = {
	push = "wwise/events/player/play_dauntless_ability_auto_broadcaster_push",
}
local resources = {
	resources_vfx = VFX,
	resources_sfx = SFX,
}
local sound_source_node = "speaker"

local function _decal_position(template_data, template_context)
	local check_params = template_data.proximity_check_params
	local rotation = Quaternion.flat_no_roll(Unit.local_rotation(template_data.unit, 1))
	local position = Unit.local_position(template_data.unit, 1) + Quaternion.forward(rotation) * check_params.broadphase_origin_forward_offset
	local _, raycast_pos = PhysicsWorld.raycast(template_context.physics_world, position, Vector3(0, 0, -10), "closest", "types", "statics")

	position = raycast_pos or position

	return position, rotation
end

local function _unit_when_ready(template_data, template_context)
	local decal_unit = template_data.decal_unit

	if decal_unit then
		return decal_unit
	end

	local drone_unit = template_data.unit
	local prediction_extension = ScriptUnit.extension(drone_unit, "predicted_unit_spawner_system")
	local resolved = prediction_extension:resolved_transform() ~= nil

	if not resolved then
		return nil
	end

	local check_params = template_data.proximity_check_params
	local position, rotation = _decal_position(template_data, template_context)

	decal_unit = World.spawn_unit_ex(template_context.world, "content/empty_unit", nil, position, rotation)
	template_data.decal_unit = decal_unit
	template_data.effect_id = World.create_particles(template_context.world, VFX.decal, position, Quaternion.identity())

	World.link_particles(template_context.world, template_data.effect_id, decal_unit, 1, Matrix4x4.identity(), "destroy")
	Unit.set_local_scale(decal_unit, 1, Vector3(check_params.max_sideways_distance * 2, check_params.proximity_radius * 2, 1))

	local speaker_node = Unit.node(drone_unit, "speaker")
	local node_pos = Unit.world_position(drone_unit, speaker_node)
	local node_rot = Unit.world_rotation(drone_unit, speaker_node)

	template_data.sound_wave_id = World.create_particles(template_context.world, VFX.sound_waves, node_pos, node_rot)

	World.link_particles(template_context.world, template_data.sound_wave_id, drone_unit, speaker_node, Matrix4x4.identity(), "destroy")

	return decal_unit
end

local effect_template = {
	name = "dauntless_buff_drone_indicator",
	resources = resources,
	start = function (template_data, template_context)
		local is_server = template_context.is_server

		template_data.proximity_check_params = talent_settings.abilities.buff_drone.proximity_check_params

		local fx_system = Managers.state.extension:system("fx_system")
		local node = Unit.has_node(template_data.unit, sound_source_node) and Unit.node(template_data.unit, sound_source_node) or nil

		if is_server and fx_system then
			fx_system:trigger_wwise_event(SFX.push, nil, template_data.unit, node)
		end
	end,
	update = function (template_data, template_context, dt, t)
		local decal_unit = _unit_when_ready(template_data, template_context)

		if decal_unit then
			local position, rotation = _decal_position(template_data, template_context)

			Unit.set_local_position(decal_unit, 1, position)
			Unit.set_local_rotation(decal_unit, 1, rotation)
			World.move_particles(template_context.world, template_data.effect_id, position, rotation)

			local effect_id = template_data.effect_id
			local sound_wave_id = template_data.sound_wave_id

			if not World.are_particles_playing(template_context.world, effect_id) and not World.are_particles_playing(template_context.world, sound_wave_id) then
				return true
			end
		end
	end,
	stop = function (template_data, template_context)
		if template_data.decal_unit then
			World.destroy_unit(template_context.world, template_data.decal_unit)

			template_data.decal_unit = nil
		end

		if template_data.effect_id then
			World.destroy_particles(template_context.world, template_data.effect_id)

			template_data.effect_id = nil
		end

		if template_data.sound_wave_id then
			World.destroy_particles(template_context.world, template_data.sound_wave_id)

			template_data.sound_wave_id = nil
		end
	end,
}

return effect_template
