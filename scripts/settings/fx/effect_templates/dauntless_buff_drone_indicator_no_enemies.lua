-- chunkname: @scripts/settings/fx/effect_templates/dauntless_buff_drone_indicator_no_enemies.lua

local VFX = {
	effect = "content/fx/particles/abilities/dauntless/dauntless_auto_broadcaster_no_enemies",
}
local SFX = {
	push = "wwise/events/player/play_dauntless_ability_auto_broadcaster_push",
}
local resources = {
	resources_vfx = VFX,
	resources_sfx = SFX,
}
local effect_template = {
	name = "dauntless_buff_drone_indicator_no_enemies",
	resources = resources,
	start = function (template_data, template_context)
		local unit = template_data.unit
		local world = template_context.world
		local vfx_name = VFX.effect
		local target_node_index = 1
		local speaker_node = Unit.node(unit, "speaker")
		local node_pos = Unit.world_position(unit, speaker_node)
		local node_rot = Unit.world_rotation(unit, speaker_node)
		local effect_id = World.create_particles(world, vfx_name, node_pos, node_rot)
		local orphaned_policy = "destroy"

		World.link_particles(world, effect_id, unit, target_node_index, Matrix4x4.identity(), orphaned_policy)

		template_data.effect_id = effect_id
	end,
	update = function (template_data, template_context, dt, t)
		return
	end,
	stop = function (template_data, template_context)
		if template_data.effect_id then
			World.destroy_particles(template_context.world, template_data.effect_id)

			template_data.effect_id = nil
		end
	end,
}

return effect_template
