-- chunkname: @scripts/settings/fx/effect_templates/dauntless_banner_loop_effect.lua

local sfx = {
	banner_loop = "wwise/events/player/play_player_ability_dauntless_banner_loop_normal",
	banner_loop_stop = "wwise/events/player/stop_player_ability_dauntless_banner_loop_normal",
	dauntless_banner_loop = "wwise/events/player/play_player_ability_dauntless_banner_loop",
	dauntless_banner_loop_stop = "wwise/events/player/stop_player_ability_dauntless_banner_loop",
	non_dauntless_banner_loop = "wwise/events/player/play_dauntless_ability_banner_buff_loop_other_classes",
	non_dauntless_banner_loop_stop = "wwise/events/player/stop_dauntless_ability_banner_buff_loop_other_classes",
}
local resources = {
	resources_sfx = sfx,
}

local function _initialize_shared_data(shared_template_data, template_context, local_player_unit, archetype_name)
	shared_template_data.initialized_data = true

	local buff_extension = ScriptUnit.extension(local_player_unit, "buff_system")
	local music_parameter_extension = ScriptUnit.has_extension(local_player_unit, "music_parameter_system")

	shared_template_data.buff_extension = buff_extension
	shared_template_data.music_parameter_extension = music_parameter_extension
	shared_template_data.local_player_unit = local_player_unit
	shared_template_data.archetype_name = archetype_name
end

local function _start_unique_looping_sfx(shared_template_data, template_context)
	local wwise_world = template_context.wwise_world
	local source_id = WwiseWorld.make_manual_source(wwise_world, Vector3(0, 0, 1), nil)

	WwiseWorld.set_source_parameter(wwise_world, source_id, "dauntless_banner_intensity", 0)

	local archetype_name = shared_template_data.archetype_name
	local event = archetype_name == "dauntless" and sfx.dauntless_banner_loop or sfx.non_dauntless_banner_loop

	WwiseWorld.trigger_resource_event(wwise_world, event, source_id)

	shared_template_data.unique_looop_source_id = source_id
end

local function _start_looping_sfx(shared_template_data, template_data, template_context)
	local unit = template_data.unit
	local wwise_world = template_context.wwise_world
	local vfx_node = Unit.node(unit, "fx_head")
	local source_id = WwiseWorld.make_manual_source(wwise_world, unit, vfx_node)

	WwiseWorld.set_source_parameter(wwise_world, source_id, "dauntless_banner_intensity", 0)

	template_data.state = "no_buff"

	local player_id, event_source_id = WwiseWorld.trigger_resource_event(wwise_world, sfx.banner_loop, source_id)

	template_data.player_id = player_id
	template_data.source_id = event_source_id
end

local effect_template = {
	name = "dauntless_banner_loop",
	resources = resources,
	on_first_instance_start = function (shared_template_data, template_context)
		if DEDICATED_SERVER then
			return
		end

		shared_template_data.state = "no_buff"

		local local_player = Managers.player:local_player(1)
		local local_player_unit = local_player and local_player.player_unit

		if not HEALTH_ALIVE[local_player_unit] then
			return
		end

		local local_profile = local_player and local_player:profile()
		local archetype_name = local_profile and local_profile.archetype.name

		_initialize_shared_data(shared_template_data, template_context, local_player_unit, archetype_name)
		_start_unique_looping_sfx(shared_template_data, template_context)
	end,
	start = function (template_data, template_context, owner_unit_or_nil, shared_template_data)
		if DEDICATED_SERVER then
			return
		end

		local unit = template_data.unit

		if not Unit.is_valid(unit) then
			return
		end

		local local_player_unit = shared_template_data.local_player_unit

		if not HEALTH_ALIVE[local_player_unit] then
			return
		end

		_start_looping_sfx(shared_template_data, template_data, template_context)
	end,
	update = function (template_data, template_context, dt, t, shared_template_data)
		local local_player_unit = shared_template_data.local_player_unit
		local unit = template_data.unit

		if DEDICATED_SERVER or not HEALTH_ALIVE[local_player_unit] or not Unit.is_valid(unit) then
			return
		end

		if shared_template_data.initialized_data and not template_data.source_id then
			_start_looping_sfx(shared_template_data, template_data, template_context)
		end

		if template_data.state == shared_template_data.state then
			return
		end

		local wwise_world = template_context.wwise_world

		template_data.state = shared_template_data.state

		local intensity_value = 0

		if template_data.state == "out_of_combat" then
			intensity_value = 50
		elseif template_data.state == "in_combat" then
			intensity_value = 100
		end

		WwiseWorld.set_source_parameter(wwise_world, template_data.source_id, "dauntless_banner_intensity", intensity_value)
	end,
	unique_update = function (shared_template_data, template_context, dt, t)
		if DEDICATED_SERVER then
			return
		end

		if not shared_template_data.initialized_data then
			local local_player = Managers.player:local_player(1)
			local local_player_unit = local_player and local_player.player_unit

			if local_player_unit and HEALTH_ALIVE[local_player_unit] then
				local local_profile = local_player and local_player:profile()
				local archetype_name = local_profile and local_profile.archetype.name

				_initialize_shared_data(shared_template_data, template_context, local_player_unit, archetype_name)
				_start_unique_looping_sfx(shared_template_data, template_context)
			end
		end

		local local_player_unit = shared_template_data.local_player_unit

		if not HEALTH_ALIVE[local_player_unit] then
			return
		end

		local old_state = shared_template_data.state
		local buff_extension = shared_template_data.buff_extension
		local music_parameter_extension = shared_template_data.music_parameter_extension

		if buff_extension and buff_extension:has_keyword("dauntless_banner") then
			local in_combat = music_parameter_extension and music_parameter_extension:intensity_percent() > 0

			if in_combat and (not shared_template_data.state or shared_template_data.state ~= "in_combat") then
				shared_template_data.state = "in_combat"
			elseif not in_combat and (not shared_template_data.state or shared_template_data.state ~= "out_of_combat") then
				shared_template_data.state = "out_of_combat"
			end
		elseif not shared_template_data.state or shared_template_data.state ~= "no_buff" then
			shared_template_data.state = "no_buff"
		end

		if old_state ~= shared_template_data.state and shared_template_data.unique_looop_source_id then
			local wwise_world = template_context.wwise_world
			local intensity_value = 0

			if shared_template_data.state == "out_of_combat" then
				intensity_value = 50
			elseif shared_template_data.state == "in_combat" then
				intensity_value = 100
			end

			WwiseWorld.set_source_parameter(wwise_world, shared_template_data.unique_looop_source_id, "dauntless_banner_intensity", intensity_value)
		end
	end,
	on_last_instance_stop = function (shared_template_data, template_context)
		if DEDICATED_SERVER then
			return
		end

		local wwise_world = template_context.wwise_world
		local source_id = shared_template_data.unique_looop_source_id

		if source_id then
			local archetype_name = shared_template_data.archetype_name
			local event = archetype_name == "dauntless" and sfx.dauntless_banner_loop_stop or sfx.non_dauntless_banner_loop_stop

			WwiseWorld.trigger_resource_event(wwise_world, event, source_id)
			WwiseWorld.destroy_manual_source(wwise_world, source_id)
		end
	end,
	stop = function (template_data, template_context, shared_template_data)
		if DEDICATED_SERVER then
			return
		end

		local unit = template_data.unit

		if not Unit.is_valid(unit) then
			return
		end

		local wwise_world = template_context.wwise_world
		local source_id = template_data.source_id

		if source_id then
			WwiseWorld.trigger_resource_event(wwise_world, sfx.banner_loop_stop, source_id)
			WwiseWorld.destroy_manual_source(wwise_world, source_id)
		end
	end,
}

return effect_template
