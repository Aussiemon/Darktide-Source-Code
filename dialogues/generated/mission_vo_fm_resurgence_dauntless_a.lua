-- chunkname: @dialogues/generated/mission_vo_fm_resurgence_dauntless_a.lua

local mission_vo_fm_resurgence_dauntless_a = {
	luggable_mission_pick_up_fm_resurgence = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_a__luggable_mission_pick_up_01",
			[2] = "loc_dauntless_a__luggable_mission_pick_up_02",
		},
		sound_events_duration = {
			[1] = 2.052417,
			[2] = 2.893271,
		},
		sound_event_weights = {
			[1] = 0.5,
			[2] = 0.5,
		},
		randomize_indexes = {},
	},
	mission_resurgence_first_objective_response = {
		randomize_indexes_n = 0,
		sound_events_n = 5,
		sound_events = {
			"loc_dauntless_a__guidance_starting_area_01",
			"loc_dauntless_a__guidance_starting_area_02",
			"loc_dauntless_a__guidance_starting_area_03",
			"loc_dauntless_a__guidance_starting_area_04",
			"loc_dauntless_a__guidance_starting_area_05",
		},
		sound_events_duration = {
			3.784542,
			2.801958,
			3.097833,
			3.735521,
			4.208938,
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
}

return settings("mission_vo_fm_resurgence_dauntless_a", mission_vo_fm_resurgence_dauntless_a)
