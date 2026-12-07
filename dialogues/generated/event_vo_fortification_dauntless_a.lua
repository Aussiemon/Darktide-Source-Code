-- chunkname: @dialogues/generated/event_vo_fortification_dauntless_a.lua

local event_vo_fortification_dauntless_a = {
	event_fortification_beacon_deployed = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_a__event_fortification_beacon_deployed_01",
			[2] = "loc_dauntless_a__event_fortification_beacon_deployed_02",
		},
		sound_events_duration = {
			[1] = 2.716146,
			[2] = 1.585938,
		},
		randomize_indexes = {},
	},
	event_fortification_skyfire_disabled = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_a__event_fortification_skyfire_disabled_01",
			[2] = "loc_dauntless_a__event_fortification_skyfire_disabled_02",
		},
		sound_events_duration = {
			[1] = 2.338646,
			[2] = 2.192292,
		},
		randomize_indexes = {},
	},
}

return settings("event_vo_fortification_dauntless_a", event_vo_fortification_dauntless_a)
