-- chunkname: @dialogues/generated/event_vo_kill_dauntless_d.lua

local event_vo_kill_dauntless_d = {
	event_kill_target_damaged = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_d__event_kill_target_damaged_01",
			[2] = "loc_dauntless_d__event_kill_target_damaged_02",
		},
		sound_events_duration = {
			[1] = 1.775021,
			[2] = 2.7435,
		},
		randomize_indexes = {},
	},
	event_kill_target_destroyed_a = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_d__event_kill_target_destroyed_a_01",
			[2] = "loc_dauntless_d__event_kill_target_destroyed_a_02",
		},
		sound_events_duration = {
			[1] = 2.189313,
			[2] = 2.642792,
		},
		randomize_indexes = {},
	},
	event_kill_target_heavy_damage_a = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_d__event_kill_target_heavy_damage_a_01",
			[2] = "loc_dauntless_d__event_kill_target_heavy_damage_a_02",
		},
		sound_events_duration = {
			[1] = 1.574604,
			[2] = 1.65175,
		},
		randomize_indexes = {},
	},
}

return settings("event_vo_kill_dauntless_d", event_vo_kill_dauntless_d)
