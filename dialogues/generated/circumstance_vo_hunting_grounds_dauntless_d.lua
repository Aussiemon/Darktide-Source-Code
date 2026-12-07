-- chunkname: @dialogues/generated/circumstance_vo_hunting_grounds_dauntless_d.lua

local circumstance_vo_hunting_grounds_dauntless_d = {
	disabled_by_chaos_hound_mutator = {
		randomize_indexes_n = 0,
		sound_events_n = 5,
		sound_events = {
			"loc_dauntless_d__disabled_by_chaos_hound_01",
			"loc_dauntless_d__disabled_by_chaos_hound_02",
			"loc_dauntless_d__disabled_by_chaos_hound_03",
			"loc_dauntless_d__disabled_by_chaos_hound_04",
			"loc_dauntless_d__disabled_by_chaos_hound_05",
		},
		sound_events_duration = {
			3.064125,
			3.118083,
			3.762708,
			3.289542,
			3.727271,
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
			"loc_dauntless_d__heard_enemy_chaos_hound_01",
			"loc_dauntless_d__heard_enemy_chaos_hound_02",
			"loc_dauntless_d__heard_enemy_chaos_hound_03",
			"loc_dauntless_d__heard_enemy_chaos_hound_04",
			"loc_dauntless_d__heard_enemy_chaos_hound_05",
		},
		sound_events_duration = {
			1.651042,
			1.663479,
			1.481188,
			2.191229,
			2.000771,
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
			[1] = "loc_dauntless_d__smart_tag_vo_enemy_chaos_hound_01",
			[2] = "loc_dauntless_d__smart_tag_vo_enemy_chaos_hound_02",
		},
		sound_events_duration = {
			[1] = 0.669396,
			[2] = 0.689625,
		},
		sound_event_weights = {
			[1] = 0.5,
			[2] = 0.5,
		},
		randomize_indexes = {},
	},
}

return settings("circumstance_vo_hunting_grounds_dauntless_d", circumstance_vo_hunting_grounds_dauntless_d)
