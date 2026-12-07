-- chunkname: @scripts/managers/telemetry/reporters/load_times_reporter.lua

local ReporterInterface = require("scripts/managers/telemetry/reporters/reporter_interface")
local LoadTimesReporter = class("LoadTimesReporter")
local IO_STATS_READER = "ResourceLoader"

LoadTimesReporter.init = function (self)
	Managers.event:register(self, "event_loading_started", "_loading_started")
	Managers.event:register(self, "event_loading_finished", "_loading_finished")
	Managers.event:register(self, "event_loading_resources_started", "_loading_resources_started")
	Managers.event:register(self, "event_loading_resources_finished", "_loading_resources_finished")
	Managers.event:register(self, "event_mission_intro_started", "_mission_intro_started")
	Managers.event:register(self, "event_mission_intro_finished", "_mission_intro_finished")

	self._read_from_disk_time = 0
	self._is_loading = false
	self._resource_loader_open_time = 0
	self._resource_loader_read_time = 0
	self._io_stats_start = nil
end

LoadTimesReporter.destroy = function (self)
	Managers.event:unregister(self, "event_loading_started")
	Managers.event:unregister(self, "event_loading_finished")
	Managers.event:unregister(self, "event_loading_resources_started")
	Managers.event:unregister(self, "event_loading_resources_finished")
	Managers.event:unregister(self, "event_mission_intro_started")
	Managers.event:unregister(self, "event_mission_intro_finished")
end

LoadTimesReporter._loading_started = function (self)
	self._mission_name = nil
	self._resource_loader_open_time = 0
	self._resource_loader_read_time = 0
	self._io_stats_start = nil
	self._last_marker = nil

	self:reset_timers()
	self:start_timer("loading_timer")
	self:start_timer("wait_for_network_timer")
end

LoadTimesReporter._loading_resources_started = function (self, mission_name)
	self._mission_name = mission_name

	self:stop_timer("wait_for_network_timer")
	self:start_timer("resource_loading_timer")

	self._is_loading = true
	self._read_from_disk_time = 0
	self._io_stats_start = self:_read_io_stats()
end

LoadTimesReporter._loading_resources_finished = function (self)
	self:stop_timer("resource_loading_timer")
	self:start_timer("wait_for_spawn_timer")

	self._is_loading = false

	local io_stats_end = self:_read_io_stats()

	self._resource_loader_open_time = self:_io_stats_delta(self._io_stats_start, io_stats_end, "open_seconds")
	self._resource_loader_read_time = self:_io_stats_delta(self._io_stats_start, io_stats_end, "read_seconds")
end

LoadTimesReporter._mission_intro_started = function (self)
	self:start_timer("mission_intro_timer")
end

LoadTimesReporter._mission_intro_finished = function (self)
	if Managers.time:has_timer("mission_intro_timer") then
		self:stop_timer("mission_intro_timer")
	end
end

LoadTimesReporter._loading_finished = function (self)
	self._is_loading = false

	self:stop_timer("loading_timer")
	self:report()
end

LoadTimesReporter._read_io_stats = function (self)
	if not Application or not Application.io_stats_reader_totals then
		return nil
	end

	return Application.io_stats_reader_totals(IO_STATS_READER)
end

LoadTimesReporter._io_stats_delta = function (self, start_stats, end_stats, field)
	if not start_stats or not end_stats then
		return 0
	end

	return math.max(0, (end_stats[field] or 0) - (start_stats[field] or 0))
end

LoadTimesReporter.update = function (self, dt, t)
	if self._is_loading and Managers.package:is_anything_loading_now() then
		self._read_from_disk_time = self._read_from_disk_time + dt
	end
end

LoadTimesReporter.report = function (self, dt, t)
	local mission_name = self._mission_name
	local wait_for_network_time = self:time("wait_for_network_timer")
	local resource_loading_time = self:time("resource_loading_timer")
	local wait_for_spawn_time = self:time("wait_for_spawn_timer")
	local read_from_disk_time = self._read_from_disk_time
	local resource_loader_open_time = self._resource_loader_open_time
	local resource_loader_read_time = self._resource_loader_read_time
	local mission_intro_time = 0

	if Managers.time:has_timer("mission_intro_timer") then
		mission_intro_time = self:time("mission_intro_timer")
	end

	Managers.telemetry_events:performance_load_times(mission_name, wait_for_network_time, resource_loading_time, mission_intro_time, wait_for_spawn_time, read_from_disk_time)
end

LoadTimesReporter.start_timer = function (self, timer_name)
	Log.info("LoadTimesReporter", "Starting timer %s", timer_name)

	if Managers.time:has_timer(timer_name) then
		Managers.time:set_time(timer_name, 0)
		Managers.time:set_active(timer_name, true)
		Log.info("LoadTimesReporter", "Reseting timer %s", timer_name)
	else
		Managers.time:register_timer(timer_name, "main", 0)
	end
end

LoadTimesReporter.stop_timer = function (self, timer_name)
	Managers.time:set_active(timer_name, false)
	Log.info("LoadTimesReporter", "Stopping timer %s", timer_name)
end

LoadTimesReporter.time = function (self, timer_name)
	return Managers.time:time(timer_name, 0)
end

local TIMERS = {
	"loading_timer",
	"wait_for_network_timer",
	"resource_loading_timer",
	"wait_for_spawn_timer",
	"mission_intro_timer",
}

LoadTimesReporter.reset_timers = function (self)
	for _, timer_name in ipairs(TIMERS) do
		if Managers.time:has_timer(timer_name) then
			Managers.time:unregister_timer(timer_name)
		end
	end
end

implements(LoadTimesReporter, ReporterInterface)

return LoadTimesReporter
