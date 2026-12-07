-- chunkname: @dialogues/generated/mission_vo_km_enforcer_twins_dauntless_b.lua

local mission_vo_km_enforcer_twins_dauntless_b = {
	enemy_kill_monster_twins = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_b__enemy_kill_monster_03",
			[2] = "loc_dauntless_b__enemy_kill_monster_05",
		},
		sound_events_duration = {
			[1] = 1.564583,
			[2] = 2.972208,
		},
		sound_event_weights = {
			[1] = 0.5,
			[2] = 0.5,
		},
		randomize_indexes = {},
	},
	response_for_enemy_kill_monster_twins = {
		randomize_indexes_n = 0,
		sound_events_n = 3,
		sound_events = {
			"loc_dauntless_b__response_for_enemy_kill_monster_01",
			"loc_dauntless_b__response_for_enemy_kill_monster_02",
			"loc_dauntless_b__response_for_enemy_kill_monster_03",
		},
		sound_events_duration = {
			1.907417,
			1.721417,
			1.930813,
		},
		sound_event_weights = {
			0.3333333,
			0.3333333,
			0.3333333,
		},
		randomize_indexes = {},
	},
}

return settings("mission_vo_km_enforcer_twins_dauntless_b", mission_vo_km_enforcer_twins_dauntless_b)
