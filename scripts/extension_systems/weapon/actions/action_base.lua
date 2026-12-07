-- chunkname: @scripts/extension_systems/weapon/actions/action_base.lua

local ItemSlotSettings = require("scripts/settings/item/item_slot_settings")
local UiSoundEvents = require("scripts/settings/ui/ui_sound_events")
local ActionBase = class("ActionBase")

ActionBase.init = function (self, action_context, action_params, action_settings)
	self._world = action_context.world
	self._physics_world = action_context.physics_world
	self._wwise_world = action_context.wwise_world
	self._first_person_unit = action_context.first_person_unit

	local player_unit = action_context.player_unit

	self._player_unit = player_unit

	local player_unit_spawn_manager = Managers.state.player_unit_spawn

	self._player = player_unit_spawn_manager:owner(player_unit)
	self._animation_extension = action_context.animation_extension
	self._camera_extension = action_context.camera_extension
	self._first_person_extension = action_context.first_person_extension
	self._fx_extension = action_context.fx_extension
	self._input_extension = action_context.input_extension
	self._visual_loadout_extension = action_context.visual_loadout_extension
	self._smart_targeting_extension = action_context.smart_targeting_extension
	self._unit_data_extension = action_context.unit_data_extension
	self._dialogue_input = action_context.dialogue_input

	local weapon_action_component = action_context.weapon_action_component

	self._weapon_action_component = weapon_action_component
	self._ability_extension = action_context.ability_extension
	self._first_person_component = action_context.first_person_component
	self._inair_state_component = action_context.inair_state_component
	self._inventory_component = action_context.inventory_component
	self._locomotion_component = action_context.locomotion_component
	self._movement_state_component = action_context.movement_state_component
	self._sprint_character_state_component = action_context.sprint_character_state_component
	self._action_settings = action_settings
	self._is_server = action_context.is_server
	self._is_local_unit = action_context.is_local_unit
	self._is_human_controlled = action_context.is_human_controlled
	self._buff_extension = ScriptUnit.extension(player_unit, "buff_system")
	self._talent_extension = ScriptUnit.extension(player_unit, "talent_system")
end

ActionBase.start = function (self, action_settings, t, time_scale, action_start_params)
	self:_set_ability_type(action_start_params)
end

ActionBase._set_ability_type = function (self, action_start_params)
	local action_settings = self._action_settings
	local ability_type

	if action_settings.ability_type_func then
		ability_type = action_settings.ability_type_func(action_start_params, nil)
	else
		ability_type = action_settings.ability_type or ItemSlotSettings[action_start_params.slot_name].ability_type
	end

	self._ability_type = ability_type
end

ActionBase.finish = function (self, reason, data, t, time_in_action)
	return
end

ActionBase.update = function (self, dt, t)
	return
end

ActionBase.fixed_update = function (self, dt, t, time_in_action)
	return
end

ActionBase.action_settings = function (self)
	return self._action_settings
end

ActionBase.server_correction_occurred = function (self, unit, from_frame, to_frame, correction_method, action_start_params)
	self:_set_ability_type(action_start_params)
end

ActionBase.trigger_anim_event = function (self, anim_event, anim_event_3p, action_time_offset, ...)
	local time_scale = self._weapon_action_component.time_scale
	local anim_ext = self._animation_extension

	action_time_offset = action_time_offset or 0

	anim_ext:anim_event_with_variable_floats_1p(anim_event, "attack_speed", time_scale, "action_time_offset", action_time_offset, ...)

	if anim_event_3p then
		anim_ext:anim_event_with_variable_floats(anim_event_3p, "attack_speed", time_scale, "action_time_offset", action_time_offset, ...)
	end

	local wielded_slot = self._inventory_component.wielded_slot

	self._visual_loadout_extension:send_slot_component_event(wielded_slot, "trigger_anim_event", anim_event, anim_event_3p, time_scale, action_time_offset)
end

ActionBase.running_action_state = function (self, t, time_in_action)
	return nil
end

ActionBase.allow_chain_actions = function (self)
	return true
end

ActionBase.sensitivity_modifier = function (self, t)
	local action_settings = self._action_settings
	local sensitivity_modifier = action_settings and action_settings.sensitivity_modifier or 1

	return sensitivity_modifier
end

local _constraints_return_table = {}

ActionBase.rotation_contraints = function (self, t)
	local action_settings = self._action_settings

	if not action_settings then
		return nil
	end

	local rotation_contraints_curve = action_settings.rotation_contraints_curve

	if rotation_contraints_curve then
		table.clear(_constraints_return_table)

		local start_t = self._weapon_action_component.start_t
		local constraint_curve_t = t - start_t
		local start_constraint = rotation_contraints_curve.start_constraint
		local p1, p2 = start_constraint, 1
		local segment_progress = 0

		for ii = 1, #rotation_contraints_curve do
			local segment = rotation_contraints_curve[ii]
			local segment_t = segment.t

			if constraint_curve_t <= segment_t then
				p2 = segment.constraint
				segment_progress = segment_t == 0 and 1 or constraint_curve_t / segment_t

				break
			else
				local constraint = segment.constraint

				p1 = constraint
				p2 = constraint
			end
		end

		local yaw = math.lerp(p1.yaw, p2.yaw, segment_progress)
		local pitch = math.lerp(p1.pitch, p2.pitch, segment_progress)

		_constraints_return_table.yaw = yaw
		_constraints_return_table.pitch = pitch

		return _constraints_return_table
	end

	return action_settings.rotation_contraints
end

ActionBase._consume_ability_usage_cost = function (self, optional_usage_cost_override, optional_usage_cost_multiplier)
	local ability_extension = self._ability_extension
	local target_cost, actual_consumption = ability_extension:consume_ability_usage_cost(self._ability_type, optional_usage_cost_override, optional_usage_cost_multiplier)

	if not DEDICATED_SERVER and self:_archetype_name() == "dauntless" and actual_consumption > 0 and ability_extension:can_use_ability(self._ability_type) then
		Managers.ui:play_2d_sound(UiSoundEvents.ability_used_and_still_ready_faith)
	end

	return target_cost, actual_consumption
end

ActionBase._archetype_name = function (self)
	local profile = self._player:profile()

	return profile.archetype.name
end

return ActionBase
