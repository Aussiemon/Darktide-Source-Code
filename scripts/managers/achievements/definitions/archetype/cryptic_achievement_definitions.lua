-- chunkname: @scripts/managers/achievements/definitions/archetype/cryptic_achievement_definitions.lua

local AchievementFlags = require("scripts/settings/achievements/achievement_flags")
local AchievementTypes = require("scripts/managers/achievements/achievement_types")
local ArchetypeAchievements = require("scripts/managers/achievements/utility/archetype_achievements")
local ACHIEVEMENT_TYPES_LOOKUP = table.enum(unpack(table.keys(AchievementTypes)))

local function _add_cryptic_achievement_definitions(achievement_definition_data)
	local category_name = "cryptic"
	local category_progression = "cryptic_progression"
	local category_abilities = "cryptic_abilites"
	local category_challenges = "cryptic_challenges"
	local base_achievement_icons = {
		class_group = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0009",
		class_group_legacy = "content/ui/textures/icons/achievements/achievement_icon_0096",
		group_rank_and_difficulty = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0007",
		group_rank_and_difficulty_b = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0008",
		mission_easy_difficulty = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0005",
		mission_medium_difficulty = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0006",
		missions = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0003",
		missions_objective = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0004",
		rank = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0002",
	}
	local legacy_group_class_targets = {
		{
			"cryptic_enemies_electrocuted",
			"cryptic_use_three_ability_charges",
		},
		{
			"group_class_cryptic_2_1",
			"cryptic_use_one_ability_charge",
			"cryptic_win_in_all_game_modes",
		},
		{
			"group_class_cryptic_2_2",
			"cryptic_arc_jumps",
			"cryptic_weapon_malfunction_on_elite_ranged",
		},
	}
	local rework_group_class_targets = {
		{
			"rank_cryptic_2_4",
			"missions_cryptic_2_objective_1",
			"missions_cryptic_2_1",
			"cryptic_weapon_malfunction_on_elite_ranged",
			"cryptic_complete_mission_with_all_main_talents",
		},
		{
			"group_class_cryptic_2_1_rework",
			"rank_cryptic_2_5",
			"missions_cryptic_2_objective_2",
			"missions_cryptic_2_2",
			"cryptic_precision_stance_weakspot_kills",
			"cryptic_chordclaw_kills_combo",
		},
		{
			"group_class_cryptic_2_2_rework",
			"rank_cryptic_2_6",
			"missions_cryptic_2_objective_3",
			"missions_cryptic_2_3",
			"cryptic_melee_weapons_mastery",
			"cryptic_ranged_weapons_mastery",
		},
	}

	ArchetypeAchievements.generate_base_archetype_achievements(achievement_definition_data, "cryptic", category_name, category_progression, category_abilities, base_achievement_icons, legacy_group_class_targets, rework_group_class_targets)
	achievement_definition_data:add_single_achievement("cryptic_medicae_saves", {
		description = "loc_achievement_cryptic_medicae_saves_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0010",
		target = 3,
		title = "loc_achievement_cryptic_medicae_saves_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		stats = {
			cryptic_servo_skull_medicae_helps_hogtied_ally = {
				increasing = true,
				target = 1,
			},
			cryptic_servo_skull_medicae_helps_knocked_down_ally = {
				increasing = true,
				target = 1,
			},
			cryptic_servo_skull_medicae_helps_netted_ally = {
				increasing = true,
				target = 1,
			},
		},
		category = category_abilities,
		flags = {
			AchievementFlags.use_checkboxes,
		},
		loc_variables = {},
	})
	achievement_definition_data:add_single_achievement("cryptic_hacking_solves", {
		description = "loc_achievement_cryptic_hacking_solves_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0011",
		target = 5,
		title = "loc_achievement_cryptic_hacking_solves_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		stats = {
			cryptic_servo_skull_hacking_on_expeditions = {
				increasing = true,
				target = 1,
			},
			cryptic_servo_skull_hacking_on_mission_cm_habs = {
				increasing = true,
				target = 1,
			},
			cryptic_servo_skull_hacking_on_mission_op_train = {
				increasing = true,
				target = 1,
			},
			cryptic_servo_skull_hacking_on_mission_lm_cooling = {
				increasing = true,
				target = 1,
			},
			cryptic_servo_skull_hacking_on_mission_cm_raid = {
				increasing = true,
				target = 1,
			},
		},
		category = category_abilities,
		flags = {
			AchievementFlags.use_checkboxes,
		},
		loc_variables = {},
	})
	achievement_definition_data:add_single_achievement("cryptic_flamethrower_kills", {
		description = "loc_achievement_cryptic_flamethrower_kills_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0012",
		stat_name = "cryptic_servo_skull_flamethrower_unique_kills_on_single_use",
		target = 80,
		title = "loc_achievement_cryptic_flamethrower_kills_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		loc_variables = {
			target = 80,
		},
		flags = {},
	})
	achievement_definition_data:add_single_achievement("cryptic_overload_stacking", {
		description = "loc_achievement_cryptic_overload_stacking_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0013",
		stat_name = "cryptic_overload_keystone_triggers_in_session",
		target = 50,
		title = "loc_achievement_cryptic_overload_stacking_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		loc_variables = {
			target = 50,
		},
		flags = {},
	})
	achievement_definition_data:add_single_achievement("cryptic_weapon_malfunction_on_elite_ranged", {
		description = "loc_achievement_cryptic_weapon_malfunction_on_elite_ranged_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0014",
		stat_name = "cryptic_weapon_malfunction_applied_on_elite_ranged",
		target = 75,
		title = "loc_achievement_cryptic_weapon_malfunction_on_elite_ranged_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		loc_variables = {
			target = 75,
		},
		flags = {},
	})
	achievement_definition_data:add_single_achievement("cryptic_enemies_electrocuted", {
		description = "loc_achievement_cryptic_enemies_electrocuted_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0015",
		stat_name = "cryptic_enemies_electrocuted",
		target = 1500,
		title = "loc_achievement_cryptic_enemies_electrocuted_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		loc_variables = {
			target = 1500,
		},
		flags = {},
	})
	achievement_definition_data:add_single_achievement("cryptic_arc_jumps", {
		description = "loc_achievement_cryptic_arc_jumps_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0016",
		stat_name = "cryptic_arc_jumps",
		target = 2500,
		title = "loc_achievement_cryptic_arc_jumps_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		loc_variables = {
			target = 2500,
		},
		flags = {},
	})
	achievement_definition_data:add_single_achievement("cryptic_chordclaw_kills_combo", {
		description = "loc_achievement_cryptic_chordclaw_kills_combo_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0017",
		stat_name = "cryptic_chordclaw_kills_within_time",
		target = 5,
		title = "loc_achievement_cryptic_chordclaw_kills_combo_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		loc_variables = {
			target = 5,
			time = 10,
		},
		flags = {},
	})
	achievement_definition_data:add_single_achievement("cryptic_melee_weapons_mastery", {
		description = "loc_achievement_weapons_mastery_group_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0018",
		target = 3,
		title = "loc_achievement_cryptic_melee_weapons_mastery_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		stats = {
			mastery_track_reached_20_transonic_sword_transonic_knife_p1 = {
				increasing = true,
				target = 1,
			},
			mastery_track_reached_20_powersword_p3 = {
				increasing = true,
				target = 1,
			},
			mastery_track_reached_20_powermaul_p3 = {
				increasing = true,
				target = 1,
			},
		},
		category = category_challenges,
		flags = {
			AchievementFlags.use_checkboxes,
		},
		loc_variables = {},
	})
	achievement_definition_data:add_single_achievement("cryptic_ranged_weapons_mastery", {
		description = "loc_achievement_weapons_mastery_group_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0019",
		target = 3,
		title = "loc_achievement_cryptic_ranged_weapons_mastery_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		stats = {
			mastery_track_reached_20_galvanic_rifle_p1 = {
				increasing = true,
				target = 1,
			},
			mastery_track_reached_20_arc_rifle_p1 = {
				increasing = true,
				target = 1,
			},
			mastery_track_reached_20_phosphor_pistol_p1 = {
				increasing = true,
				target = 1,
			},
		},
		category = category_challenges,
		flags = {
			AchievementFlags.use_checkboxes,
		},
		loc_variables = {},
	})
	achievement_definition_data:add_single_achievement("cryptic_use_three_ability_charges", {
		description = "loc_achievement_cryptic_use_min_num_ability_charges_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0020",
		stat_name = "cryptic_combat_ability_used_at_three_charges",
		target = 100,
		title = "loc_achievement_cryptic_use_min_num_ability_charges_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		loc_variables = {
			num_charges = 2,
			target = 100,
		},
		flags = {},
	})
	achievement_definition_data:add_single_achievement("cryptic_use_one_ability_charge", {
		description = "loc_achievement_cryptic_use_one_ability_charge_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0021",
		stat_name = "cryptic_combat_ability_used_at_one_charge",
		target = 300,
		title = "loc_achievement_cryptic_use_one_ability_charge_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		loc_variables = {
			target = 300,
		},
		flags = {},
	})
	achievement_definition_data:add_single_achievement("cryptic_precision_stance_weakspot_kills", {
		description = "loc_achievement_cryptic_precision_stance_weakspot_kills_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0022",
		stat_name = "cryptic_precision_stance_weakspot_kills",
		target = 500,
		title = "loc_achievement_cryptic_precision_stance_weakspot_kills_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		loc_variables = {
			target = 500,
		},
		flags = {},
	})
	ArchetypeAchievements.generate_main_talent_stats(achievement_definition_data, "cryptic", category_challenges, "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0023")
	achievement_definition_data:add_single_achievement("cryptic_force_field_ranged_attacks_protection", {
		description = "loc_achievement_cryptic_force_field_ranged_attacks_protection_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0024",
		stat_name = "cryptic_force_field_ranged_attacks_blocked",
		target = 1500,
		title = "loc_achievement_cryptic_force_field_ranged_attacks_protection_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		loc_variables = {
			target = 1500,
		},
		flags = {},
	})
	ArchetypeAchievements.generate_game_mode_stats(achievement_definition_data, "cryptic", category_challenges, "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0025")
	achievement_definition_data:add_single_achievement("cryptic_win_using_overload_keystone_and_abilities_combo", {
		description = "loc_achievement_cryptic_win_using_overload_keystone_and_abilities_combo_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0026",
		target = 3,
		title = "loc_achievement_cryptic_win_using_overload_keystone_and_abilities_combo_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		stats = {
			cryptic_completed_missions_using_overload_keystone_and_chordclaw = {
				increasing = true,
				target = 1,
			},
			cryptic_completed_missions_using_overload_keystone_and_discharge = {
				increasing = true,
				target = 1,
			},
			cryptic_completed_missions_using_overload_keystone_and_precision_stance = {
				increasing = true,
				target = 1,
			},
		},
		category = category_abilities,
		flags = {
			AchievementFlags.use_checkboxes,
		},
		loc_variables = {},
	})
	achievement_definition_data:add_single_achievement("cryptic_win_using_power_generation_keystone_and_abilities_combo", {
		description = "loc_achievement_cryptic_win_using_power_generation_keystone_and_abilities_combo_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0027",
		target = 3,
		title = "loc_achievement_cryptic_win_using_power_generation_keystone_and_abilities_combo_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		stats = {
			cryptic_completed_missions_using_power_generation_keystone_and_chordclaw = {
				increasing = true,
				target = 1,
			},
			cryptic_completed_missions_using_power_generation_keystone_and_discharge = {
				increasing = true,
				target = 1,
			},
			cryptic_completed_missions_using_power_generation_keystone_and_precision_stance = {
				increasing = true,
				target = 1,
			},
		},
		category = category_abilities,
		flags = {
			AchievementFlags.use_checkboxes,
		},
		loc_variables = {},
	})
	achievement_definition_data:add_single_achievement("cryptic_win_using_dissector_keystone_and_abilities_combo", {
		description = "loc_achievement_cryptic_win_using_dissector_keystone_and_abilities_combo_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0028",
		target = 3,
		title = "loc_achievement_cryptic_win_using_dissector_keystone_and_abilities_combo_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		stats = {
			cryptic_completed_missions_using_dissector_keystone_and_chordclaw = {
				increasing = true,
				target = 1,
			},
			cryptic_completed_missions_using_dissector_keystone_and_discharge = {
				increasing = true,
				target = 1,
			},
			cryptic_completed_missions_using_dissector_keystone_and_precision_stance = {
				increasing = true,
				target = 1,
			},
		},
		category = category_abilities,
		flags = {
			AchievementFlags.use_checkboxes,
		},
		loc_variables = {},
	})
	achievement_definition_data:add_single_achievement("cryptic_restore_ability_charges_using_power_generation", {
		description = "loc_achievement_cryptic_restore_ability_charges_using_power_generation_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0029",
		stat_name = "cryptic_ability_charges_gained_using_power_generation",
		target = 500,
		title = "loc_achievement_cryptic_restore_ability_charges_using_power_generation_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		loc_variables = {
			target = 500,
		},
		flags = {},
	})
	achievement_definition_data:add_single_achievement("cryptic_percent_mission_won_with_dissector_stacks", {
		description = "loc_achievement_cryptic_percent_mission_won_with_dissector_stacks_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0030",
		stat_name = "cryptic_percent_mission_won_at_max_dissector_stacks",
		target = 1,
		title = "loc_achievement_cryptic_percent_mission_won_with_dissector_stacks_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		loc_variables = {
			mission_percentage = 90,
			num_stacks = 6,
		},
		flags = {
			AchievementFlags.hide_progress,
		},
	})
end

return _add_cryptic_achievement_definitions
