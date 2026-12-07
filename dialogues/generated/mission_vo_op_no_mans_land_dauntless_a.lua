-- chunkname: @dialogues/generated/mission_vo_op_no_mans_land_dauntless_a.lua

local mission_vo_op_no_mans_land_dauntless_a = {
	mission_trenches_first_objective_response = {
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

return settings("mission_vo_op_no_mans_land_dauntless_a", mission_vo_op_no_mans_land_dauntless_a)
