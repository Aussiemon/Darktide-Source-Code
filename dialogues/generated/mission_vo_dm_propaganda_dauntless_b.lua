-- chunkname: @dialogues/generated/mission_vo_dm_propaganda_dauntless_b.lua

local mission_vo_dm_propaganda_dauntless_b = {
	mission_propaganda_first_objective_response = {
		randomize_indexes_n = 0,
		sound_events_n = 5,
		sound_events = {
			"loc_dauntless_b__guidance_starting_area_01",
			"loc_dauntless_b__guidance_starting_area_02",
			"loc_dauntless_b__guidance_starting_area_03",
			"loc_dauntless_b__guidance_starting_area_04",
			"loc_dauntless_b__guidance_starting_area_05",
		},
		sound_events_duration = {
			3.551417,
			2.917708,
			2.434042,
			3.111896,
			1.411708,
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

return settings("mission_vo_dm_propaganda_dauntless_b", mission_vo_dm_propaganda_dauntless_b)
