-- chunkname: @dialogues/generated/mission_vo_cm_raid_dauntless_c.lua

local mission_vo_cm_raid_dauntless_c = {
	mission_raid_first_objective_response = {
		randomize_indexes_n = 0,
		sound_events_n = 5,
		sound_events = {
			"loc_dauntless_c__guidance_starting_area_01",
			"loc_dauntless_c__guidance_starting_area_02",
			"loc_dauntless_c__guidance_starting_area_03",
			"loc_dauntless_c__guidance_starting_area_04",
			"loc_dauntless_c__guidance_starting_area_05",
		},
		sound_events_duration = {
			3.239208,
			3.899583,
			4.291688,
			3.718854,
			4.327521,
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
			[1] = "loc_dauntless_c__mission_raid_trapped_a_01",
		},
		sound_events_duration = {
			[1] = 1.778896,
		},
		randomize_indexes = {},
	},
	mission_raid_trapped_b = {
		randomize_indexes_n = 0,
		sound_events_n = 1,
		sound_events = {
			[1] = "loc_dauntless_c__mission_raid_trapped_b_01",
		},
		sound_events_duration = {
			[1] = 3.049625,
		},
		randomize_indexes = {},
	},
}

return settings("mission_vo_cm_raid_dauntless_c", mission_vo_cm_raid_dauntless_c)
