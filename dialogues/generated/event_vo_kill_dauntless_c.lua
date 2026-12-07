-- chunkname: @dialogues/generated/event_vo_kill_dauntless_c.lua

local event_vo_kill_dauntless_c = {
	event_kill_target_damaged = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_c__event_kill_target_damaged_01",
			[2] = "loc_dauntless_c__event_kill_target_damaged_02",
		},
		sound_events_duration = {
			[1] = 1.539854,
			[2] = 2.2005,
		},
		randomize_indexes = {},
	},
	event_kill_target_destroyed_a = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_c__event_kill_target_destroyed_a_01",
			[2] = "loc_dauntless_c__event_kill_target_destroyed_a_02",
		},
		sound_events_duration = {
			[1] = 1.797833,
			[2] = 2.529188,
		},
		randomize_indexes = {},
	},
	event_kill_target_heavy_damage_a = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_c__event_kill_target_heavy_damage_a_01",
			[2] = "loc_dauntless_c__event_kill_target_heavy_damage_a_02",
		},
		sound_events_duration = {
			[1] = 1.888083,
			[2] = 2.629813,
		},
		randomize_indexes = {},
	},
}

return settings("event_vo_kill_dauntless_c", event_vo_kill_dauntless_c)
