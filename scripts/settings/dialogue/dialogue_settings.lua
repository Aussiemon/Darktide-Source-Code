-- chunkname: @scripts/settings/dialogue/dialogue_settings.lua

local DialogueSettings = {}

DialogueSettings.default_voice_template = "empty_voice_template"
DialogueSettings.default_rule_path = "dialogues/generated/"
DialogueSettings.default_voSources_path = "dialogues/generated/"
DialogueSettings.default_lookup_path = "dialogues/generated/"
DialogueSettings.auto_load_files = {
	"asset_vo",
	"class_rework",
	"enemy_vo",
	"event_vo_fortification",
	"event_vo_kill",
	"event_vo_demolition",
	"event_vo_delivery",
	"event_vo_survive",
	"event_vo_hacking",
	"event_vo_scan",
	"gameplay_vo",
	"guidance_vo",
	"mission_giver_vo",
	"on_demand_vo",
}
DialogueSettings.menu_vo_files = {
	"conversations_hub",
	"mission_briefing",
}
DialogueSettings.level_specific_load_files = {
	om_hub_01 = {
		"mission_vo_om_hub_01",
		"cutscenes_vo",
	},
	om_hub_02 = {
		"mission_vo_om_hub_02",
		"cutscenes_vo",
	},
	om_basic_combat_01 = {
		"on_demand_vo",
		"training_grounds",
	},
	hub_ship = {
		"cutscenes_vo",
		"conversations_hub",
	},
	prologue = {
		"cutscenes_vo",
		"enemy_vo",
		"mission_vo_prologue",
	},
	dm_forge = {
		"mission_vo_dm_forge",
		"conversations_core",
	},
	lm_rails = {
		"mission_vo_lm_rails",
		"conversations_core",
	},
	lm_cooling = {
		"mission_vo_lm_cooling",
		"conversations_core",
	},
	fm_cargo = {
		"mission_vo_fm_cargo",
		"conversations_core",
	},
	fm_armoury = {
		"mission_vo_fm_armoury",
		"conversations_core",
	},
	cm_raid = {
		"mission_vo_cm_raid",
		"conversations_core",
	},
	fm_resurgence = {
		"mission_vo_fm_resurgence",
		"conversations_core",
	},
	hm_complex = {
		"mission_vo_hm_complex",
		"conversations_core",
	},
	cm_archives = {
		"mission_vo_cm_archives",
		"conversations_core",
	},
	km_station = {
		"mission_vo_km_station",
		"conversations_core",
	},
	hm_strain = {
		"mission_vo_hm_strain",
		"conversations_core",
	},
	lm_scavenge = {
		"mission_vo_lm_scavenge",
		"conversations_core",
	},
	dm_propaganda = {
		"mission_vo_dm_propaganda",
		"conversations_core",
	},
	dm_stockpile = {
		"mission_vo_dm_stockpile",
		"conversations_core",
	},
	km_enforcer = {
		"mission_vo_km_enforcer",
		"conversations_core",
	},
	hm_cartel = {
		"mission_vo_hm_cartel",
		"conversations_core",
	},
	cm_habs = {
		"mission_vo_cm_habs_remake",
		"conversations_core",
	},
	dm_rise = {
		"mission_vo_dm_rise",
		"conversations_core",
	},
	km_enforcer_twins = {
		"mission_vo_km_enforcer_twins",
	},
	tg_shooting_range = {
		"on_demand_vo",
		"meat_grinder_vo",
		"mission_vo_psykhanium",
	},
	core_research = {
		"mission_vo_core_research",
		"conversations_core",
	},
	op_no_mans_land = {
		"mission_vo_op_no_mans_land",
	},
	op_train = {
		"mission_vo_op_train",
	},
	km_heresy = {
		"mission_vo_km_heresy",
		"conversations_core",
	},
	psykhanium = {
		"mission_vo_psykhanium",
		"adamant",
		"broker",
		"cryptic",
		"dauntless",
	},
	spillway = {
		"mission_vo_spillway",
	},
}
DialogueSettings.player_load_files = {
	ogryn_a = {
		"ogryn_a",
	},
	ogryn_b = {
		"ogryn_b",
	},
	ogryn_c = {
		"ogryn_c",
	},
	ogryn_d = {
		"ogryn_d",
	},
	psyker_female_a = {
		"psyker_a",
		"psyker_female_a",
	},
	psyker_female_b = {
		"psyker_b",
		"psyker_female_b",
	},
	psyker_female_c = {
		"psyker_c",
		"psyker_female_c",
	},
	psyker_male_a = {
		"psyker_a",
		"psyker_male_a",
	},
	psyker_male_b = {
		"psyker_b",
		"psyker_male_b",
	},
	psyker_male_c = {
		"psyker_c",
		"psyker_male_c",
	},
	veteran_female_a = {
		"veteran_a",
		"veteran_female_a",
	},
	veteran_female_b = {
		"veteran_b",
		"veteran_female_b",
	},
	veteran_female_c = {
		"veteran_c",
		"veteran_female_c",
	},
	veteran_male_a = {
		"veteran_a",
		"veteran_male_a",
	},
	veteran_male_b = {
		"veteran_b",
		"veteran_male_b",
	},
	veteran_male_c = {
		"veteran_c",
		"veteran_male_c",
	},
	zealot_female_a = {
		"zealot_a",
		"zealot_female_a",
	},
	zealot_female_b = {
		"zealot_b",
		"zealot_female_b",
	},
	zealot_female_c = {
		"zealot_c",
		"zealot_female_c",
	},
	zealot_male_a = {
		"zealot_a",
		"zealot_male_a",
	},
	zealot_male_b = {
		"zealot_b",
		"zealot_male_b",
	},
	zealot_male_c = {
		"zealot_c",
		"zealot_male_c",
	},
	adamant_female_a = {
		"adamant",
		"adamant_a",
		"adamant_female_a",
	},
	adamant_female_b = {
		"adamant",
		"adamant_b",
		"adamant_female_b",
	},
	adamant_female_c = {
		"adamant",
		"adamant_c",
		"adamant_female_c",
	},
	adamant_male_a = {
		"adamant",
		"adamant_a",
		"adamant_male_a",
	},
	adamant_male_b = {
		"adamant",
		"adamant_b",
		"adamant_male_b",
	},
	adamant_male_c = {
		"adamant",
		"adamant_c",
		"adamant_male_c",
	},
	broker_female_a = {
		"broker",
		"broker_a",
		"broker_female_a",
	},
	broker_female_b = {
		"broker",
		"broker_b",
		"broker_female_b",
	},
	broker_female_c = {
		"broker",
		"broker_c",
		"broker_female_c",
	},
	broker_male_a = {
		"broker",
		"broker_a",
		"broker_male_a",
	},
	broker_male_b = {
		"broker",
		"broker_b",
		"broker_male_b",
	},
	broker_male_c = {
		"broker",
		"broker_c",
		"broker_male_c",
	},
	cryptic_a = {
		"cryptic",
		"cryptic_a",
	},
	cryptic_b = {
		"cryptic",
		"cryptic_b",
	},
	cryptic_c = {
		"cryptic",
		"cryptic_c",
	},
	cryptic_d = {
		"cryptic",
		"cryptic_d",
	},
	dauntless_a = {
		"dauntless",
		"dauntless_a",
	},
	dauntless_b = {
		"dauntless",
		"dauntless_b",
	},
	dauntless_c = {
		"dauntless",
		"dauntless_c",
	},
	dauntless_d = {
		"dauntless",
		"dauntless_d",
	},
}
DialogueSettings.blocked_auto_load_files = {
	hub_ship = true,
	om_basic_combat_01 = true,
	prologue = true,
	tg_shooting_range = true,
	tutorial = true,
}
DialogueSettings.player_load_files_game_modes = {
	coop_complete_objective = true,
	expedition = true,
}
DialogueSettings.ranged_special_kill_threshold = 20
DialogueSettings.friends_close_distance = 25
DialogueSettings.friends_distant_distance = 40
DialogueSettings.enemies_close_distance = 10
DialogueSettings.enemies_distant_distance = 40
DialogueSettings.dialogue_level_start_delay = 120
DialogueSettings.story_tickers_intensity_cooldown = 2
DialogueSettings.store_npc_cooldown_time = 5
DialogueSettings.sound_event_default_length = 3.4567
DialogueSettings.knocked_down_vo_interval = 11
DialogueSettings.netted_vo_start_delay_t = 1
DialogueSettings.netted_vo_interval_t = 3
DialogueSettings.pounced_vo_start_delay_t = 0.2
DialogueSettings.pounced_vo_interval_t = 3
DialogueSettings.monster_tough_to_kill_vo_health_percent = 0.6
DialogueSettings.monster_critical_health_percent_vo = 0.3
DialogueSettings.monster_near_death_health_percent_vo = 0.2
DialogueSettings.heavy_land_on_air_threshold = 0.7
DialogueSettings.raycast_enemy_check_interval = 0.25
DialogueSettings.hear_enemy_check_interval = 10
DialogueSettings.enemy_proximity_distance = 30
DialogueSettings.enemy_proximity_distance_heard = 30
DialogueSettings.seen_enemy_precision = 0.999
DialogueSettings.health_hog_health_before_healing = 0.8
DialogueSettings.ammo_hog_pickup_share = 0.7
DialogueSettings.friendly_fire_bullet_counter = 4
DialogueSettings.heard_speak_distance = 25
DialogueSettings.default_voice_switch_group = "voice_profile"
DialogueSettings.player_vce_light_damage_threshold = 55
DialogueSettings.surrounded_vo_slot_percent = 0.3
DialogueSettings.decaying_tension_delay = 3
DialogueSettings.mission_dialogue_settings = {
	npc_story_tick_time = 10,
	npc_story_ticker_enabled = false,
	npc_story_ticker_start_delay = 127,
	short_story_start_delay = 98.1,
	short_story_tick_time = 2.9,
	short_story_ticker_enabled = true,
	story_start_delay = 77.3,
	story_tick_time = 13.1,
	story_ticker_enabled = true,
}
DialogueSettings.distance_culled_wwise_routes = {
	[19] = 20,
	[45] = 15,
	[50] = 25,
	[52] = 30,
}
DialogueSettings.dynamic_smart_tags = table.enum("aggroed", "renegade_netgunner", "seen_netgunner_flee")
DialogueSettings.manual_subtitles = table.enum("loc_captain_twin_male_a__mission_twins_arrival_04_a_01")
DialogueSettings.manual_subtitle_data = {
	{
		duration = 9.26,
		speaker_name = "captain_twin_male_a",
	},
}
DialogueSettings.backend_vo_groups = table.enum("horde_mode")
DialogueSettings.horde_mode = table.enum("story_echo_morrow_01_a", "story_echo_morrow_05_a", "story_echo_morrow_09_a", "story_echo_morrow_13_a", "story_echo_morrow_17_a", "story_echo_morrow_21_a", "story_echo_morrow_25_a", "story_echo_morrow_29_a", "story_echo_morrow_33_a", "story_echo_morrow_39_a", "story_echo_morrow_43_a", "story_echo_zola_01_a", "story_echo_zola_05_a", "story_echo_zola_09_a", "story_echo_zola_13_a", "story_echo_zola_17_a", "story_echo_zola_21_a", "story_echo_zola_25_a", "story_echo_zola_31_a", "story_echo_zola_35_a", "story_echo_brahms_00_a", "story_echo_brahms_04_a", "story_echo_brahms_07_a", "story_echo_brahms_11_a", "story_echo_brahms_12_a", "story_echo_brahms_16_a", "story_echo_brahms_20_a", "story_echo_brahms_23a_a", "story_echo_brahms_26_a", "story_echo_brahms_28_a", "story_echo_marshal_01_a", "story_echo_marshal_05_a")
DialogueSettings.stats = {
	horde_mode = {
		story_echo_brahms_00_a = "hook_backstory_brahms_part_1",
		story_echo_brahms_04_a = "hook_backstory_brahms_part_2",
		story_echo_brahms_07_a = "hook_backstory_brahms_part_3",
		story_echo_brahms_11_a = "hook_backstory_brahms_part_4",
		story_echo_brahms_12_a = "hook_backstory_brahms_part_5",
		story_echo_brahms_16_a = "hook_backstory_brahms_part_6",
		story_echo_brahms_20_a = "hook_backstory_brahms_part_7",
		story_echo_brahms_23a_a = "hook_backstory_brahms_part_8",
		story_echo_brahms_26_a = "hook_backstory_brahms_part_9",
		story_echo_brahms_28_a = "hook_backstory_brahms_part_10",
		story_echo_marshal_01_a = "hook_backstory_zorin_part_1",
		story_echo_marshal_05_a = "hook_backstory_zorin_part_2",
		story_echo_morrow_01_a = "hook_backstory_morrow_part_1",
		story_echo_morrow_05_a = "hook_backstory_morrow_part_2",
		story_echo_morrow_09_a = "hook_backstory_morrow_part_3",
		story_echo_morrow_13_a = "hook_backstory_morrow_part_4",
		story_echo_morrow_17_a = "hook_backstory_morrow_part_5",
		story_echo_morrow_21_a = "hook_backstory_morrow_part_6",
		story_echo_morrow_25_a = "hook_backstory_morrow_part_7",
		story_echo_morrow_29_a = "hook_backstory_morrow_part_8",
		story_echo_morrow_33_a = "hook_backstory_morrow_part_9",
		story_echo_morrow_39_a = "hook_backstory_morrow_part_10",
		story_echo_morrow_43_a = "hook_backstory_morrow_part_11",
		story_echo_zola_01_a = "hook_backstory_zola_part_1",
		story_echo_zola_05_a = "hook_backstory_zola_part_2",
		story_echo_zola_09_a = "hook_backstory_zola_part_3",
		story_echo_zola_13_a = "hook_backstory_zola_part_4",
		story_echo_zola_17_a = "hook_backstory_zola_part_5",
		story_echo_zola_21_a = "hook_backstory_zola_part_6",
		story_echo_zola_25_a = "hook_backstory_zola_part_7",
		story_echo_zola_31_a = "hook_backstory_zola_part_8",
		story_echo_zola_35_a = "hook_backstory_zola_part_9",
	},
}
DialogueSettings.grouped_heard_speak_rules = {
	start_zone_direction_01_b = "start_zone_direction_b",
	start_zone_direction_02_b = "start_zone_direction_b",
	start_zone_direction_03_b = "start_zone_direction_b",
	start_zone_direction_04_b = "start_zone_direction_b",
	start_zone_direction_05_b = "start_zone_direction_b",
	start_zone_direction_06_b = "start_zone_direction_b",
	start_zone_direction_07_b = "start_zone_direction_b",
	start_zone_direction_08_b = "start_zone_direction_b",
	start_zone_direction_09_b = "start_zone_direction_b",
	start_zone_direction_10_b = "start_zone_direction_b",
	start_zone_direction_11_b = "start_zone_direction_b",
	start_zone_direction_12_b = "start_zone_direction_b",
	start_zone_direction_13_b = "start_zone_direction_b",
	start_zone_direction_14_b = "start_zone_direction_b",
	start_zone_direction_15_b = "start_zone_direction_b",
	start_zone_direction_16_b = "start_zone_direction_b",
	start_zone_direction_17_b = "start_zone_direction_b",
	start_zone_direction_18_b = "start_zone_direction_b",
	start_zone_direction_19_b = "start_zone_direction_b",
	start_zone_direction_20_b = "start_zone_direction_b",
	start_zone_direction_21_b = "start_zone_direction_b",
	start_zone_direction_22_b = "start_zone_direction_b",
	start_zone_direction_23_b = "start_zone_direction_b",
	start_zone_direction_24_b = "start_zone_direction_b",
	start_zone_direction_25_b = "start_zone_direction_b",
	start_zone_direction_26_b = "start_zone_direction_b",
	start_zone_direction_27_b = "start_zone_direction_b",
	start_zone_direction_28_b = "start_zone_direction_b",
	start_zone_direction_29_b = "start_zone_direction_b",
	start_zone_direction_30_b = "start_zone_direction_b",
	start_zone_direction_31_b = "start_zone_direction_b",
	start_zone_direction_32_b = "start_zone_direction_b",
	start_zone_direction_33_b = "start_zone_direction_b",
	start_zone_direction_34_b = "start_zone_direction_b",
	start_zone_direction_35_b = "start_zone_direction_b",
	start_zone_direction_36_b = "start_zone_direction_b",
	start_zone_direction_37_b = "start_zone_direction_b",
	start_zone_direction_38_b = "start_zone_direction_b",
	start_zone_direction_39_b = "start_zone_direction_b",
	start_zone_direction_40_b = "start_zone_direction_b",
	start_zone_direction_41_b = "start_zone_direction_b",
	start_zone_direction_42_b = "start_zone_direction_b",
	start_zone_direction_43_b = "start_zone_direction_b",
	start_zone_direction_44_b = "start_zone_direction_b",
	start_zone_direction_45_b = "start_zone_direction_b",
}
DialogueSettings.self_events = {
	play_ability_dauntless_choir_shouts_defensive = true,
	play_ability_dauntless_choir_shouts_offensive = true,
}

return DialogueSettings
