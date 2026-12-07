-- chunkname: @dialogues/generated/event_vo_kill_dauntless_b.lua

local event_vo_kill_dauntless_b = {
	event_kill_target_damaged = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_b__event_kill_target_damaged_01",
			[2] = "loc_dauntless_b__event_kill_target_damaged_02",
		},
		sound_events_duration = {
			[1] = 1.183,
			[2] = 1.501729,
		},
		randomize_indexes = {},
	},
	event_kill_target_destroyed_a = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_b__event_kill_target_destroyed_a_01",
			[2] = "loc_dauntless_b__event_kill_target_destroyed_a_02",
		},
		sound_events_duration = {
			[1] = 1.4495,
			[2] = 1.599563,
		},
		randomize_indexes = {},
	},
	event_kill_target_heavy_damage_a = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_b__event_kill_target_heavy_damage_a_01",
			[2] = "loc_dauntless_b__event_kill_target_heavy_damage_a_02",
		},
		sound_events_duration = {
			[1] = 2.379313,
			[2] = 1.509125,
		},
		randomize_indexes = {},
	},
}

return settings("event_vo_kill_dauntless_b", event_vo_kill_dauntless_b)
