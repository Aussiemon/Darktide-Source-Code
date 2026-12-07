-- chunkname: @dialogues/generated/event_vo_survive_dauntless_d.lua

local event_vo_survive_dauntless_d = {
	event_survive_almost_done = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_d__event_survive_almost_done_01",
			[2] = "loc_dauntless_d__event_survive_almost_done_02",
		},
		sound_events_duration = {
			[1] = 5.062313,
			[2] = 3.315146,
		},
		randomize_indexes = {},
	},
	event_survive_keep_coming_a = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_d__event_survive_keep_coming_a_01",
			[2] = "loc_dauntless_d__event_survive_keep_coming_a_02",
		},
		sound_events_duration = {
			[1] = 3.530021,
			[2] = 4.823521,
		},
		randomize_indexes = {},
	},
}

return settings("event_vo_survive_dauntless_d", event_vo_survive_dauntless_d)
