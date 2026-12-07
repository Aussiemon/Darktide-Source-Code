-- chunkname: @dialogues/generated/circumstance_vo_hunting_grounds_dauntless_a.lua

local circumstance_vo_hunting_grounds_dauntless_a = {
	disabled_by_chaos_hound_mutator = {
		randomize_indexes_n = 0,
		sound_events_n = 5,
		sound_events = {
			"loc_dauntless_a__disabled_by_chaos_hound_01",
			"loc_dauntless_a__disabled_by_chaos_hound_02",
			"loc_dauntless_a__disabled_by_chaos_hound_03",
			"loc_dauntless_a__disabled_by_chaos_hound_04",
			"loc_dauntless_a__disabled_by_chaos_hound_05",
		},
		sound_events_duration = {
			3.030833,
			2.466875,
			3.326375,
			4.0995,
			3.446208,
		},
		sound_event_weights = {
			0.2,
			0.2,
			0.2,
			0.2,
			0.2,
		},
		randomize_indexes = {},
	},
	heard_enemy_chaos_hound_mutator = {
		randomize_indexes_n = 0,
		sound_events_n = 5,
		sound_events = {
			"loc_dauntless_a__heard_enemy_chaos_hound_01",
			"loc_dauntless_a__heard_enemy_chaos_hound_02",
			"loc_dauntless_a__heard_enemy_chaos_hound_03",
			"loc_dauntless_a__heard_enemy_chaos_hound_04",
			"loc_dauntless_a__heard_enemy_chaos_hound_05",
		},
		sound_events_duration = {
			1.288313,
			1.335208,
			1.784021,
			1.777167,
			1.2,
		},
		sound_event_weights = {
			0.2,
			0.2,
			0.2,
			0.2,
			0.2,
		},
		randomize_indexes = {},
	},
	smart_tag_vo_enemy_chaos_hound_mutator = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_a__smart_tag_vo_enemy_chaos_hound_01",
			[2] = "loc_dauntless_a__smart_tag_vo_enemy_chaos_hound_02",
		},
		sound_events_duration = {
			[1] = 0.545896,
			[2] = 0.596771,
		},
		sound_event_weights = {
			[1] = 0.5,
			[2] = 0.5,
		},
		randomize_indexes = {},
	},
}

return settings("circumstance_vo_hunting_grounds_dauntless_a", circumstance_vo_hunting_grounds_dauntless_a)
