-- chunkname: @dialogues/generated/mission_vo_cm_raid_dauntless_d.lua

local mission_vo_cm_raid_dauntless_d = {
	mission_raid_first_objective_response = {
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
	mission_raid_trapped_a = {
		randomize_indexes_n = 0,
		sound_events_n = 1,
		sound_events = {
			[1] = "loc_dauntless_d__mission_raid_trapped_a_01",
		},
		sound_events_duration = {
			[1] = 1.906979,
		},
		randomize_indexes = {},
	},
	mission_raid_trapped_b = {
		randomize_indexes_n = 0,
		sound_events_n = 1,
		sound_events = {
			[1] = "loc_dauntless_d__mission_raid_trapped_b_01",
		},
		sound_events_duration = {
			[1] = 2.788771,
		},
		randomize_indexes = {},
	},
}

return settings("mission_vo_cm_raid_dauntless_d", mission_vo_cm_raid_dauntless_d)
