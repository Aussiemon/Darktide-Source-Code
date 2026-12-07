-- chunkname: @dialogues/generated/mission_vo_fm_resurgence_dauntless_d.lua

local mission_vo_fm_resurgence_dauntless_d = {
	luggable_mission_pick_up_fm_resurgence = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_d__luggable_mission_pick_up_01",
			[2] = "loc_dauntless_d__luggable_mission_pick_up_02",
		},
		sound_events_duration = {
			[1] = 3.713042,
			[2] = 3.031229,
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
			"loc_dauntless_d__guidance_starting_area_01",
			"loc_dauntless_d__guidance_starting_area_02",
			"loc_dauntless_d__guidance_starting_area_03",
			"loc_dauntless_d__guidance_starting_area_04",
			"loc_dauntless_d__guidance_starting_area_05",
		},
		sound_events_duration = {
			4.097,
			4.443229,
			4.180646,
			2.687104,
			3.222458,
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

return settings("mission_vo_fm_resurgence_dauntless_d", mission_vo_fm_resurgence_dauntless_d)
