-- chunkname: @dialogues/generated/mission_vo_km_enforcer_twins_dauntless_a.lua

local mission_vo_km_enforcer_twins_dauntless_a = {
	enemy_kill_monster_twins = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_a__enemy_kill_monster_03",
			[2] = "loc_dauntless_a__enemy_kill_monster_04",
		},
		sound_events_duration = {
			[1] = 1.932854,
			[2] = 3.439771,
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
			[1] = "loc_dauntless_a__response_for_enemy_kill_monster_02",
			[2] = "loc_dauntless_a__response_for_enemy_kill_monster_03",
		},
		sound_events_duration = {
			[1] = 2.208438,
			[2] = 3.460583,
		},
		sound_event_weights = {
			[1] = 0.5,
			[2] = 0.5,
		},
		randomize_indexes = {},
	},
}

return settings("mission_vo_km_enforcer_twins_dauntless_a", mission_vo_km_enforcer_twins_dauntless_a)
