-- chunkname: @dialogues/generated/event_vo_fortification_dauntless_d.lua

local event_vo_fortification_dauntless_d = {
	event_fortification_beacon_deployed = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_d__event_fortification_beacon_deployed_01",
			[2] = "loc_dauntless_d__event_fortification_beacon_deployed_02",
		},
		sound_events_duration = {
			[1] = 1.099375,
			[2] = 2.294854,
		},
		randomize_indexes = {},
	},
	event_fortification_skyfire_disabled = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_d__event_fortification_skyfire_disabled_01",
			[2] = "loc_dauntless_d__event_fortification_skyfire_disabled_02",
		},
		sound_events_duration = {
			[1] = 2.3485,
			[2] = 2.419979,
		},
		randomize_indexes = {},
	},
}

return settings("event_vo_fortification_dauntless_d", event_vo_fortification_dauntless_d)
