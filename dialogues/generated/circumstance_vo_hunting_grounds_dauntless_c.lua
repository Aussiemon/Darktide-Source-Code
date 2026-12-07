-- chunkname: @dialogues/generated/circumstance_vo_hunting_grounds_dauntless_c.lua

local circumstance_vo_hunting_grounds_dauntless_c = {
	disabled_by_chaos_hound_mutator = {
		randomize_indexes_n = 0,
		sound_events_n = 5,
		sound_events = {
			"loc_dauntless_c__disabled_by_chaos_hound_01",
			"loc_dauntless_c__disabled_by_chaos_hound_02",
			"loc_dauntless_c__disabled_by_chaos_hound_03",
			"loc_dauntless_c__disabled_by_chaos_hound_04",
			"loc_dauntless_c__disabled_by_chaos_hound_05",
		},
		sound_events_duration = {
			3.679125,
			2.854333,
			4.339688,
			4.145229,
			4.079604,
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
			"loc_dauntless_c__heard_enemy_chaos_hound_01",
			"loc_dauntless_c__heard_enemy_chaos_hound_02",
			"loc_dauntless_c__heard_enemy_chaos_hound_03",
			"loc_dauntless_c__heard_enemy_chaos_hound_04",
			"loc_dauntless_c__heard_enemy_chaos_hound_05",
		},
		sound_events_duration = {
			0.989625,
			1.360417,
			1.739438,
			1.270625,
			1.980813,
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
			[1] = "loc_dauntless_c__smart_tag_vo_enemy_chaos_hound_01",
			[2] = "loc_dauntless_c__smart_tag_vo_enemy_chaos_hound_02",
		},
		sound_events_duration = {
			[1] = 0.607167,
			[2] = 0.658729,
		},
		sound_event_weights = {
			[1] = 0.5,
			[2] = 0.5,
		},
		randomize_indexes = {},
	},
}

return settings("circumstance_vo_hunting_grounds_dauntless_c", circumstance_vo_hunting_grounds_dauntless_c)
