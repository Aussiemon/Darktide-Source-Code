-- chunkname: @dialogues/generated/event_vo_scan_dauntless_b.lua

local event_vo_scan_dauntless_b = {
	event_scan_first_target_scanned = {
		randomize_indexes_n = 0,
		sound_events_n = 2,
		sound_events = {
			[1] = "loc_dauntless_b__event_scan_first_target_scanned_01",
			[2] = "loc_dauntless_b__event_scan_first_target_scanned_02",
		},
		sound_events_duration = {
			[1] = 2.734229,
			[2] = 1.859646,
		},
		randomize_indexes = {},
	},
}

return settings("event_vo_scan_dauntless_b", event_vo_scan_dauntless_b)
