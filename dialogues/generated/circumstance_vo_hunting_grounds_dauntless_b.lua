-- chunkname: @dialogues/generated/circumstance_vo_hunting_grounds_dauntless_b.lua

local circumstance_vo_hunting_grounds_dauntless_b = {
	disabled_by_chaos_hound_mutator = {
		randomize_indexes_n = 0,
		sound_events_n = 5,
		sound_events = {
			"loc_dauntless_b__disabled_by_chaos_hound_01",
			"loc_dauntless_b__disabled_by_chaos_hound_02",
			"loc_dauntless_b__disabled_by_chaos_hound_03",
			"loc_dauntless_b__disabled_by_chaos_hound_04",
			"loc_dauntless_b__disabled_by_chaos_hound_05",
		},
		sound_events_duration = {
			3.315271,
			1.784896,
			2.355708,
			3.12075,
			5.555792,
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
			"loc_dauntless_b__heard_enemy_chaos_hound_01",
			"loc_dauntless_b__heard_enemy_chaos_hound_02",
			"loc_dauntless_b__heard_enemy_chaos_hound_03",
			"loc_dauntless_b__heard_enemy_chaos_hound_04",
			"loc_dauntless_b__heard_enemy_chaos_hound_05",
		},
		sound_events_duration = {
			1.299563,
			1.513563,
			1.697688,
			1.208875,
			1.665396,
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
			[1] = "loc_dauntless_b__smart_tag_vo_enemy_chaos_hound_01",
			[2] = "loc_dauntless_b__smart_tag_vo_enemy_chaos_hound_02",
		},
		sound_events_duration = {
			[1] = 0.617792,
			[2] = 0.678208,
		},
		sound_event_weights = {
			[1] = 0.5,
			[2] = 0.5,
		},
		randomize_indexes = {},
	},
}

return settings("circumstance_vo_hunting_grounds_dauntless_b", circumstance_vo_hunting_grounds_dauntless_b)
