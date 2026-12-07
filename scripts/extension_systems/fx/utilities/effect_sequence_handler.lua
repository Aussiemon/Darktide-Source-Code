-- chunkname: @scripts/extension_systems/fx/utilities/effect_sequence_handler.lua

local sequence_definitions = require("scripts/settings/fx/effect_sequence_definitions")
local EffectSequenceHandler = class("EffectSequenceHandler")

EffectSequenceHandler.init = function (self)
	self._sequences = {}
	self._t = 0
	self._is_clearing = false
end

EffectSequenceHandler.update = function (self, context, dt, t)
	self._t = t

	local sequences = self._sequences
	local num_sequences = #sequences

	if num_sequences == 0 then
		return
	end

	for i = 1, num_sequences do
		local instance = sequences[i]

		if instance.is_running then
			local finished

			if Unit.alive(instance.unit) then
				finished = instance.definition.update(instance, dt, t, context)
			else
				instance.unit_alive = false
				finished = true
			end

			if finished and instance.is_running then
				self:_exit(instance)
			end
		end
	end

	local num_total = #sequences
	local write_index = 0

	for read_index = 1, num_total do
		local instance = sequences[read_index]

		if instance.is_running then
			write_index = write_index + 1
			sequences[write_index] = instance
		end
	end

	for i = num_total, write_index + 1, -1 do
		sequences[i] = nil
	end
end

EffectSequenceHandler.clear = function (self, context)
	self._is_clearing = true

	local sequences = self._sequences

	for i = 1, #sequences do
		local instance = sequences[i]

		if instance.is_running then
			instance.unit_alive = Unit.alive(instance.unit)

			self:_exit(instance)
		end
	end

	table.clear(sequences)

	self._is_clearing = false
end

EffectSequenceHandler.force_exit_all_on_unit = function (self, unit)
	local sequences = self._sequences

	for i = 1, #sequences do
		local instance = sequences[i]

		if instance.is_running and instance.unit == unit then
			self:_exit(instance)
		end
	end
end

EffectSequenceHandler.start_sequence = function (self, unit, sequence_name, ...)
	return self:_start(unit, sequence_name, self._t, ...)
end

EffectSequenceHandler.start_sequence_at_time = function (self, unit, sequence_name, start_t, ...)
	return self:_start(unit, sequence_name, start_t, ...)
end

EffectSequenceHandler.release_sequence = function (self, unit, sequence_name, ...)
	local instance = self:_find(unit, sequence_name)

	if not instance then
		return false
	end

	local release = instance.definition.release

	if not release then
		self:_exit(instance)

		return true
	end

	instance.is_released = true

	release(instance, ...)

	return true
end

EffectSequenceHandler.force_exit = function (self, unit, sequence_name)
	local instance = self:_find(unit, sequence_name)

	if not instance then
		return false
	end

	self:_exit(instance)

	return true
end

EffectSequenceHandler.is_sequence_running = function (self, sequence_name, optional_unit)
	local sequences = self._sequences

	for i = 1, #sequences do
		local instance = sequences[i]

		if instance.is_running and instance.name == sequence_name and (not optional_unit or instance.unit == optional_unit) then
			return true
		end
	end

	return false
end

EffectSequenceHandler.get_instance = function (self, unit, sequence_name)
	return self:_find(unit, sequence_name)
end

EffectSequenceHandler._start = function (self, unit, sequence_name, start_t, ...)
	local definition = sequence_definitions[sequence_name]

	if self._is_clearing or not definition or not Unit.alive(unit) then
		return false
	end

	if self:_find(unit, sequence_name) then
		Log.warning("EffectSequenceHandler", "Unit %s is already running the %s sequence", unit, sequence_name)

		return false
	end

	local instance = {
		is_released = false,
		is_running = true,
		unit_alive = true,
		unit = unit,
		name = sequence_name,
		definition = definition,
		start_t = start_t,
	}
	local sequences = self._sequences

	sequences[#sequences + 1] = instance

	definition.init(instance, ...)

	return true
end

EffectSequenceHandler._find = function (self, unit, sequence_name)
	local sequences = self._sequences

	for i = 1, #sequences do
		local instance = sequences[i]

		if instance.is_running and instance.unit == unit and instance.name == sequence_name then
			return instance
		end
	end

	return nil
end

EffectSequenceHandler._exit = function (self, instance)
	instance.is_running = false

	instance.definition.exit(instance)
end

return EffectSequenceHandler
