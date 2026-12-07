-- chunkname: @dialogues/generated/mission_vo_km_enforcer_twins_dauntless_d.lua

local mission_vo_km_enforcer_twins_dauntless_d = {
	enemy_kill_monster_twins = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_d__enemy_kill_monster_03",
			[2] = "loc_dauntless_d__enemy_kill_monster_05",
		},
		sound_events_duration = {
			[1] = 3.104229,
			[2] = 3.722792,
		},
		sound_event_weights = {
			[1] = 0.5,
			[2] = 0.5,
		},
		randomize_indexes = {},
	},
	response_for_enemy_kill_monster_twins = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_d__response_for_enemy_kill_monster_01",
			[2] = "loc_dauntless_d__response_for_enemy_kill_monster_03",
		},
		sound_events_duration = {
			[1] = 3.567146,
			[2] = 2.916667,
		},
		sound_event_weights = {
			[1] = 0.5,
			[2] = 0.5,
		},
		randomize_indexes = {},
	},
}

return settings("mission_vo_km_enforcer_twins_dauntless_d", mission_vo_km_enforcer_twins_dauntless_d)
