-- chunkname: @scripts/extension_systems/buff/buffs/synched_interval_buff.lua

require("scripts/extension_systems/buff/buffs/buff")

local FixedFrame = require("scripts/utilities/fixed_frame")
local SynchedIntervalBuff = class("SynchedIntervalBuff", "Buff")

local function _get_interval_synchronization(last_synch_interval_time, interval_t)
	local current_fixed_t = FixedFrame.get_latest_fixed_time()
	local time_passed = current_fixed_t - last_synch_interval_time

	if time_passed > 0 then
		local intervals_passed = math.floor(time_passed / interval_t)
		local latest_interval_tick_t = last_synch_interval_time + intervals_passed * interval_t

		return latest_interval_tick_t + interval_t
	else
		return last_synch_interval_time + interval_t
	end
end

SynchedIntervalBuff.init = function (self, context, template, start_time, instance_id, ...)
	SynchedIntervalBuff.super.init(self, context, template, start_time, instance_id, ...)

	self._interval_t = template.interval
	self._next_interval_t = _get_interval_synchronization(start_time, self._interval_t)

	if context.is_server then
		self:set_need_to_sync_start_time(true)
	end
end

SynchedIntervalBuff.set_start_time = function (self, start_time)
	SynchedIntervalBuff.super.set_start_time(self, start_time)

	self._next_interval_t = _get_interval_synchronization(start_time, self._interval_t)
end

SynchedIntervalBuff.update = function (self, dt, t, portable_random)
	SynchedIntervalBuff.super.update(self, dt, t, portable_random)

	local next_interval_t = self._next_interval_t

	if next_interval_t < t then
		local template = self._template
		local interval_func = template.interval_func
		local time_since_start = t - self:start_time()

		interval_func(self._template_data, self._template_context, template, time_since_start, t, dt)

		if self._finished and template.interval_stack_removal then
			self._should_remove_stack = true
		end

		self._next_interval_t = t + template.interval
	end
end

SynchedIntervalBuff.finished = function (self)
	local template = self._template

	if not template.interval_stack_removal then
		return self._finished
	end

	return false
end

return SynchedIntervalBuff
