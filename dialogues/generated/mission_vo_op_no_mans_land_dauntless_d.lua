-- chunkname: @dialogues/generated/mission_vo_op_no_mans_land_dauntless_d.lua

local mission_vo_op_no_mans_land_dauntless_d = {
	mission_trenches_first_objective_response = {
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

return settings("mission_vo_op_no_mans_land_dauntless_d", mission_vo_op_no_mans_land_dauntless_d)
