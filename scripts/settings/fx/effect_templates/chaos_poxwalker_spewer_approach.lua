-- chunkname: @scripts/settings/fx/effect_templates/chaos_poxwalker_spewer_approach.lua

local Effect = require("scripts/extension_systems/fx/utilities/effect")
local MinionPerception = require("scripts/utilities/minion_perception")
local START_SOUND_EVENT = "wwise/events/minions/play_enemy_poxwalker_spewer_vce_target_approach"
local STOP_SOUND_EVENT = "wwise/events/minions/stop_enemy_poxwalker_spewer_vce_target_approach"
local SOURCE_NODE_NAME = "ap_voice"
local resources = {
	start_sound_event = START_SOUND_EVENT,
	stop_sound_event = STOP_SOUND_EVENT,
}
local effect_template = {
	name = "chaos_poxwalker_spewer_approach",
	resources = resources,
	start = function (template_data, template_context)
		local unit = template_data.unit

		template_data.game_object_id = Managers.state.unit_spawner:game_object_id(unit)
	end,
	update = function (template_data, template_context, dt, t)
		local game_session, game_object_id = template_context.game_session, template_data.game_object_id
		local target_unit = MinionPerception.target_unit(game_session, game_object_id)

		if not ALIVE[target_unit] then
			return
		end

		local wwise_world = template_context.wwise_world
		local source_id = template_data.source_id

		if not source_id then
			local unit = template_data.unit

			source_id = WwiseWorld.make_manual_source(wwise_world, unit, Unit.node(unit, SOURCE_NODE_NAME))

			WwiseWorld.trigger_resource_event(wwise_world, START_SOUND_EVENT, source_id)

			template_data.source_id = source_id
		else
			local was_following = template_data.was_camera_following_target
			local unit = template_data.unit
			local is_following = Effect.update_targeted_by_special_wwise_parameters(target_unit, wwise_world, source_id, was_following, unit)

			template_data.was_camera_following_target = is_following
		end
	end,
	stop = function (template_data, template_context)
		local source_id = template_data.source_id

		if source_id then
			WwiseWorld.trigger_resource_event(template_context.wwise_world, STOP_SOUND_EVENT, source_id)
		end
	end,
}

return effect_template
