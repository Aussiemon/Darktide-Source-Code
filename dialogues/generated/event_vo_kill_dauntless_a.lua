-- chunkname: @dialogues/generated/event_vo_kill_dauntless_a.lua

local event_vo_kill_dauntless_a = {
	event_kill_target_damaged = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_a__event_kill_target_damaged_01",
			[2] = "loc_dauntless_a__event_kill_target_damaged_02",
		},
		sound_events_duration = {
			[1] = 1.25025,
			[2] = 1.558479,
		},
		randomize_indexes = {},
	},
	event_kill_target_destroyed_a = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_a__event_kill_target_destroyed_a_01",
			[2] = "loc_dauntless_a__event_kill_target_destroyed_a_02",
		},
		sound_events_duration = {
			[1] = 1.514104,
			[2] = 1.285875,
		},
		randomize_indexes = {},
	},
	event_kill_target_heavy_damage_a = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_a__event_kill_target_heavy_damage_a_01",
			[2] = "loc_dauntless_a__event_kill_target_heavy_damage_a_02",
		},
		sound_events_duration = {
			[1] = 2.363063,
			[2] = 2.314063,
		},
		randomize_indexes = {},
	},
}

return settings("event_vo_kill_dauntless_a", event_vo_kill_dauntless_a)
