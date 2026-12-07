-- chunkname: @scripts/components/animation_variable_setter.lua

local AnimationVariableSetter = component("AnimationVariableSetter")
local ROOT_NODE = 1
local START_SPEED = 1.5
local STOP_SPEED = 0.8
local MAX_SPEED = 10
local START_MOVE_EVENT = "start_move"
local STOP_MOVE_EVENT = "stop_move"

AnimationVariableSetter.editor_init = function (self, unit)
	return false
end

AnimationVariableSetter.init = function (self, unit)
	self._unit = unit
	self._enabled = false
	self._is_moving = false
	self._last_position = nil

	if not Unit.has_animation_state_machine(unit) then
		Log.error("AnimationVariableSetter", "Unit has no animation state machine")

		return false
	end

	local variable_name = self:get_data(unit, "variable_name")

	self._variable_index = Unit.animation_find_variable(unit, variable_name)

	if not self._variable_index then
		Log.error("AnimationVariableSetter", "Could not find animation variable: %s", variable_name)

		return false
	end

	self:enable(unit)

	return true
end

AnimationVariableSetter.enable = function (self, unit)
	self._enabled = true
	self._is_moving = false
	self._last_position = nil
end

AnimationVariableSetter.disable = function (self, unit)
	self._enabled = false
end

AnimationVariableSetter.destroy = function (self, unit)
	self._enabled = false
	self._last_position = nil
	self._unit = nil
end

AnimationVariableSetter.editor_validate = function (self, unit)
	return true, ""
end

AnimationVariableSetter.update = function (self, unit, dt, t)
	if not self._enabled or dt <= 0 then
		return true
	end

	local position = Unit.world_position(unit, ROOT_NODE)
	local last_position = self._last_position

	if not last_position then
		self._last_position = Vector3Box(position)

		return true
	end

	local speed = Vector3.length(position - last_position:unbox()) / dt

	speed = math.min(MAX_SPEED, speed)

	last_position:store(position)
	Unit.animation_set_variable(unit, self._variable_index, speed)

	if not self._is_moving and speed > START_SPEED then
		self._is_moving = true

		self:_send_event(unit, START_MOVE_EVENT)
	elseif self._is_moving and speed <= STOP_SPEED then
		self._is_moving = false

		self:_send_event(unit, STOP_MOVE_EVENT)
	end

	return true
end

AnimationVariableSetter._send_event = function (self, unit, event)
	if Unit.has_animation_event(unit, event) then
		Unit.animation_event(unit, event)
	end
end

AnimationVariableSetter.component_data = {
	variable_name = {
		ui_name = "Variable Name",
		ui_type = "text_box",
		value = "",
	},
}

return AnimationVariableSetter
