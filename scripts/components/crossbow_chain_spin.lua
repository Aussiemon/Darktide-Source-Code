-- chunkname: @scripts/components/crossbow_chain_spin.lua

local CrossbowChainSpin = component("CrossbowChainSpin")
local DEFAULT_SPEED = 1

CrossbowChainSpin.init = function (self, unit)
	if not Unit.has_animation_state_machine(unit) then
		self._initialized = false

		return
	end

	self._initialized = true
	self._unit = unit
	self._speed_variable_name = self:get_data(unit, "speed_variable_name")
	self._start_anim_event = self:get_data(unit, "start_anim_event")
	self._stop_anim_event = self:get_data(unit, "stop_anim_event")
	self._speed_variable_index = Unit.animation_find_variable(unit, self._speed_variable_name)
	self._attack_speed_variable_index = Unit.animation_find_variable(unit, "attack_speed")
	self._action_time_offset_variable_index = Unit.animation_find_variable(unit, "action_time_offset")

	self:_set_speed()
end

CrossbowChainSpin.editor_validate = function (self, unit)
	return true, ""
end

CrossbowChainSpin._set_speed = function (self, speed)
	Unit.animation_set_variable(self._unit, self._speed_variable_index, speed or DEFAULT_SPEED)
end

CrossbowChainSpin.enable = function (self, unit)
	return
end

CrossbowChainSpin.disable = function (self, unit)
	return
end

CrossbowChainSpin.destroy = function (self, unit)
	return
end

CrossbowChainSpin.events.crossbow_chain_start = function (self)
	if not self._initialized then
		Log.error("CrossbowChainSpin", "Trying to set speed for a unit without an animation state machine")

		return
	end

	Unit.animation_event(self._unit, self._start_anim_event)
end

CrossbowChainSpin.events.crossbow_chain_stop = function (self)
	if not self._initialized then
		Log.error("CrossbowChainSpin", "Trying to set speed for a unit without an animation state machine")

		return
	end

	Unit.animation_event(self._unit, self._stop_anim_event)
end

CrossbowChainSpin.events.set_speed = function (self, speed)
	if not self._initialized then
		Log.error("CrossbowChainSpin", "Trying to set speed for a unit without an animation state machine")

		return
	end

	self:_set_speed(speed)
end

CrossbowChainSpin.events.trigger_anim_event = function (self, anim_event, anim_event_3p, time_scale, action_time_offset)
	if not self._initialized then
		Log.error("CrossbowChainSpin", "Trying to set speed for a unit without an animation state machine")

		return
	end

	if self._attack_speed_variable_index then
		Unit.animation_set_variable(self._unit, self._attack_speed_variable_index, time_scale or 1)
	end

	if self._action_time_offset_variable_index then
		Unit.animation_set_variable(self._unit, self._action_time_offset_variable_index, action_time_offset or 1)
	end
end

CrossbowChainSpin.component_data = {
	speed_variable_name = {
		ui_name = "Speed Variable Name",
		ui_type = "text_box",
		value = "anim_speed",
	},
	start_anim_event = {
		ui_name = "Start Anim Event",
		ui_type = "text_box",
		value = "start_move",
	},
	stop_anim_event = {
		ui_name = "Stop Anim Event",
		ui_type = "text_box",
		value = "stop_move",
	},
	inputs = {
		crossbow_chain_start = {
			accessibility = "public",
			type = "event",
		},
		crossbow_chain_stop = {
			accessibility = "public",
			type = "event",
		},
		set_speed = {
			accessibility = "public",
			type = "event",
		},
		trigger_anim_event = {
			accessibility = "public",
			type = "event",
		},
	},
}

return CrossbowChainSpin
