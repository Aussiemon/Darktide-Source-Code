-- chunkname: @scripts/settings/character/crimes_dauntless.lua

local UISoundEvents = require("scripts/settings/ui/ui_sound_events")
local crime_options = {
	{
		description = "loc_dauntless_devotion_offensive_description",
		display_name = "loc_dauntless_devotion_offensive_name",
		name = "Dauntless 1",
		sort_order = 1,
		story_snippet = "loc_dauntless_devotion_offensive_description_snippet",
		video = "content/videos/class_selection/dauntless_ability_nw_sg",
		rotation = {
			0,
			0,
			0,
		},
		on_pressed_sound = UISoundEvents.play_ui_character_create_select_doctrines_exactor,
		page_leave_sound = UISoundEvents.stop_ui_character_create_select_doctrines_loops,
		select_talents = {
			dauntless_ability_whip = {
				target_slot = "slot_combat_ability",
				tier = 1,
			},
			dauntless_ability_holy_grenade = {
				target_slot = "slot_grenade_ability",
				tier = 1,
			},
		},
		visibility = {
			archetypes = {
				"dauntless",
			},
		},
	},
	{
		description = "loc_dauntless_devotion_defensive_description",
		display_name = "loc_dauntless_devotion_defensive_name",
		name = "Dauntless 2",
		sort_order = 2,
		story_snippet = "loc_dauntless_devotion_defensive_description_snippet",
		video = "content/videos/class_selection/dauntless_ability_ab_iop",
		rotation = {
			0,
			0,
			120,
		},
		on_pressed_sound = UISoundEvents.play_ui_character_create_select_doctrines_reliquarius,
		page_leave_sound = UISoundEvents.stop_ui_character_create_select_doctrines_loops,
		select_talents = {
			dauntless_ability_banner = {
				target_slot = "slot_combat_ability",
				tier = 1,
			},
			dauntless_ability_buff_drone = {
				target_slot = "slot_grenade_ability",
				tier = 1,
			},
		},
		visibility = {
			archetypes = {
				"dauntless",
			},
		},
	},
	{
		description = "loc_dauntless_devotion_protective_description",
		display_name = "loc_dauntless_devotion_protective_name",
		name = "Dauntless 3",
		sort_order = 3,
		story_snippet = "loc_dauntless_devotion_protective_description_snippet",
		video = "content/videos/class_selection/dauntless_ability_pp_ct",
		rotation = {
			0,
			0,
			240,
		},
		on_pressed_sound = UISoundEvents.play_ui_character_create_select_doctrines_hospitaller,
		page_leave_sound = UISoundEvents.stop_ui_character_create_select_doctrines_loops,
		select_talents = {
			dauntless_ability_prayer = {
				target_slot = "slot_combat_ability",
				tier = 1,
			},
			dauntless_ability_syringe = {
				target_slot = "slot_grenade_ability",
				tier = 1,
			},
		},
		visibility = {
			archetypes = {
				"dauntless",
			},
		},
	},
}

return crime_options
