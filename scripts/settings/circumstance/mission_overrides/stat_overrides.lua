-- chunkname: @scripts/settings/circumstance/mission_overrides/stat_overrides.lua

local StatOverrides = {}

local function add_override(name)
	StatOverrides["stats_" .. name] = {
		stat_settings = {
			[name] = true,
		},
	}
end

add_override("saints")
add_override("saints_grudge")
add_override("live_event_broker_stimms")
add_override("live_event_play_expeditions")
add_override("live_event_skulls_guns")
add_override("live_event_barren")
add_override("live_event_endless_hordes")
add_override("live_event_endless_hordes_grudge")
add_override("live_event_leftover")
add_override("live_event_torment")
add_override("live_event_spillway")
add_override("live_event_nurgle_explosion_2026")
add_override("live_event_barren_elites")
add_override("default")
add_override("story")

return StatOverrides
