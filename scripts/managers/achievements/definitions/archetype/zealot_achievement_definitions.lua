-- chunkname: @scripts/managers/achievements/definitions/archetype/zealot_achievement_definitions.lua

local AchievementFlags = require("scripts/settings/achievements/achievement_flags")
local AchievementTypes = require("scripts/managers/achievements/achievement_types")
local ArchetypeAchievements = require("scripts/managers/achievements/utility/archetype_achievements")
local ACHIEVEMENT_TYPES_LOOKUP = table.enum(unpack(table.keys(AchievementTypes)))
local _add_legacy_zealot_achievements

local function _add_zealot_achievement_definitions(achievement_definition_data)
	local category_name = "zealot_2"
	local category_progression = "zealot_progression"
	local category_abilities = "zealot_abilites"
	local category_challenges = "zealot_challenges"
	local base_achievement_icons = {
		class_group = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_12",
		class_group_legacy = "content/ui/textures/icons/achievements/achievement_icon_0096",
		group_rank_and_difficulty = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_10",
		group_rank_and_difficulty_b = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_11",
		mission_easy_difficulty = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_02",
		mission_medium_difficulty = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_09",
		missions = "content/ui/textures/icons/achievements/achievement_icon_0032",
		missions_objective = "content/ui/textures/icons/achievements/achievement_icon_0033",
		rank = "content/ui/textures/icons/achievements/achievement_icon_0031",
	}
	local legacy_group_class_targets = {
		{
			"zelot_2_kill_mutant_charger_with_melee_while_dashing",
			"zealot_2_stagger_sniper_with_grenade_distance",
		},
		{
			"group_class_zealot_2_1",
			"zealot_2_kills_of_shocked_enemies_last_15",
			"zealot_2_not_use_ranged_attacks",
		},
		{
			"group_class_zealot_2_2",
			"zealot_2_health_on_last_segment_enough_during_mission",
			"zealot_2_healed_up_after_resisting_death",
		},
	}

	ArchetypeAchievements.generate_base_archetype_achievements(achievement_definition_data, "zealot", category_name, category_progression, category_abilities, base_achievement_icons, legacy_group_class_targets)
	achievement_definition_data:add_single_achievement("zealot_2_easy_1", {
		description = "loc_achievement_zealot_2_easy_1_fix_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_03",
		stat_name = "zealot_2_number_of_shocked_enemies",
		target = 1500,
		title = "loc_achievement_zealot_2_easy_1_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("zealot_2_easy_2", {
		description = "loc_achievement_zealot_2_easy_2_fix_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_04",
		stat_name = "zealot_2_toughness_gained_from_chastise_the_wicked",
		target = 7500,
		title = "loc_achievement_zealot_2_easy_2_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("zealot_elite_or_special_kills_with_shroudfield", {
		description = "loc_achievement_zealot_elite_or_special_kills_with_shroudfield_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_19",
		stat_name = "zealot_elite_or_special_kills_with_shroudfield",
		target = 150,
		title = "loc_achievement_zealot_elite_or_special_kills_with_shroudfield_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("zealot_team_toughness_restored_with_chorus", {
		description = "loc_achievement_zealot_team_toughness_restored_with_chorus_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_18",
		stat_name = "zealot_team_toughness_restored_with_chorus",
		target = 7500,
		title = "loc_achievement_zealot_team_toughness_restored_with_chorus_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("zealot_elite_or_special_kills_during_fanatic_rage", {
		description = "loc_achievement_zealot_elite_or_special_kills_during_fanatic_rage_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_20",
		stat_name = "zealot_elite_or_special_kills_during_fanatic_rage",
		target = 2000,
		title = "loc_achievement_zealot_elite_or_special_kills_during_fanatic_rage_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("zealot_kills_during_movement_keystone_activated", {
		description = "loc_achievement_zealot_kills_during_movement_keystone_activated_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_21",
		stat_name = "zealot_kills_during_movement_keystone_activated",
		target = 250,
		title = "loc_achievement_zealot_kills_during_movement_keystone_activated_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("zealot_elite_or_special_kills_with_blade_of_faith", {
		description = "loc_achievement_zealot_elite_or_special_kills_with_blade_of_faith_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_14",
		stat_name = "zealot_elite_or_special_kills_with_blade_of_faith",
		target = 500,
		title = "loc_achievement_zealot_elite_or_special_kills_with_blade_of_faith_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("zealot_kills_with_fire_grenade", {
		description = "loc_achievement_zealot_kills_with_fire_grenade_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_13",
		stat_name = "zealot_kills_with_fire_grenade",
		target = 2000,
		title = "loc_achievement_zealot_kills_with_fire_grenade_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("zealot_aura_backstab_kills_while_alone", {
		description = "loc_achievement_zealot_aura_stamina_kills_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_17",
		stat_name = "zealot_aura_backstab_kills_while_alone",
		target = 7500,
		title = "loc_achievement_zealot_aura_backstab_kills_while_alone_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("zealot_aura_toughness_damage_reduced", {
		description = "loc_achievement_zealot_aura_toughness_damage_reduced_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_15",
		stat_name = "zealot_aura_toughness_damage_reduced",
		target = 1500,
		title = "loc_achievement_zealot_aura_toughness_damage_reduced_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("zealot_aura_corruption_healed", {
		description = "loc_achievement_zealot_aura_corruption_healed_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_16",
		stat_name = "zealot_aura_corruption_healed",
		target = 5000,
		title = "loc_achievement_zealot_aura_corruption_healed_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("zealot_2_medium_1", {
		description = "loc_achievement_zealot_2_medium_1_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_05",
		stat_name = "zealot_2_number_of_critical_hits_kills_when_stunned",
		target = 75,
		title = "loc_achievement_zealot_2_medium_1_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("zealot_2_medium_2", {
		description = "loc_achievement_zealot_2_medium_2_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_06",
		stat_name = "zealot_2_kills_with_martyrdoom_stacks",
		target = 1000,
		title = "loc_achievement_zealot_2_medium_2_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			stacks = 3,
		},
	})
	achievement_definition_data:add_single_achievement("zealot_2_hard_1", {
		description = "loc_achievement_zealot_2_hard_1_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_07",
		stat_name = "zealot_2_killed_elites_and_specials_with_activated_attacks",
		target = 75,
		title = "loc_achievement_zealot_2_hard_1_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("zealot_2_hard_2", {
		description = "loc_achievement_zealot_2_hard_2_fix_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_08",
		stat_name = "zealot_2_charged_enemy_wielding_ranged_weapon",
		target = 40,
		title = "loc_achievement_zealot_2_hard_2_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_achievement_family({
		description = "loc_achievement_group_class_zealot_2_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_12",
		type = ACHIEVEMENT_TYPES_LOOKUP.meta,
		category = category_progression,
		flags = {},
	}, {
		id = "group_class_zealot_2_{index:%d}_rework",
		title = "loc_achievement_group_class_zealot_2_{index:%d}_name",
		target = function (self, config)
			return #config
		end,
		achievements = function (self, config)
			return table.set(config)
		end,
	}, {
		{
			"rank_zealot_2_4",
			"missions_zealot_2_objective_1",
			"missions_zealot_2_1",
			"zealot_2_easy_1",
			"zealot_2_easy_2",
		},
		{
			"group_class_zealot_2_1_rework",
			"rank_zealot_2_5",
			"missions_zealot_2_objective_2",
			"missions_zealot_2_2",
			"zealot_2_medium_1",
			"zealot_2_medium_2",
		},
		{
			"group_class_zealot_2_2_rework",
			"rank_zealot_2_6",
			"missions_zealot_2_objective_3",
			"missions_zealot_2_3",
			"zealot_2_hard_1",
			"zealot_2_hard_2",
		},
	})
	_add_legacy_zealot_achievements(achievement_definition_data)
end

function _add_legacy_zealot_achievements(achievement_definition_data)
	local category_abilities = "zealot_abilites"
	local category_challenges = "zealot_challenges"

	achievement_definition_data:add_single_achievement("zealot_2_stagger_sniper_with_grenade_distance", {
		description = "loc_achievement_zealot_2_stagger_sniper_with_grenade_distance_fix_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0035",
		stat_name = "max_zealot_2_stagger_sniper_with_grenade_distance",
		target = 40,
		title = "loc_achievement_zealot_2_stagger_sniper_with_grenade_distance_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {
			AchievementFlags.hide_from_carousel,
		},
	})
	achievement_definition_data:add_single_achievement("zelot_2_kill_mutant_charger_with_melee_while_dashing", {
		description = "loc_achievement_zealot_2_kill_mutant_charger_with_melee_while_dashing_fix_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0039",
		stat_name = "zelot_2_kill_mutant_charger_with_melee_while_dashing",
		target = 1,
		title = "loc_achievement_zelot_2_kill_mutant_charger_with_melee_while_dashing_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {
			AchievementFlags.hide_progress,
		},
	})
	achievement_definition_data:add_single_achievement("zealot_2_kills_of_shocked_enemies_last_15", {
		description = "loc_achievement_zealot_2_kills_of_shocked_enemies_last_15_fix_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0037",
		stat_name = "max_zealot_2_kills_of_shocked_enemies_last_15",
		target = 40,
		title = "loc_achievement_zealot_2_kills_of_shocked_enemies_last_15_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {
			AchievementFlags.hide_from_carousel,
		},
		loc_variables = {
			time_window = 10,
		},
	})
	achievement_definition_data:add_single_achievement("zealot_2_not_use_ranged_attacks", {
		description = "loc_achievement_zealot_2_not_use_ranged_attacks_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0038",
		stat_name = "zealot_2_not_use_ranged_attacks",
		target = 1,
		title = "loc_achievement_zealot_2_not_use_ranged_attacks_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		flags = {
			AchievementFlags.hide_progress,
		},
	})
	achievement_definition_data:add_single_achievement("zealot_2_healed_up_after_resisting_death", {
		description = "loc_achievement_zealot_2_healed_up_after_resisting_death_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0036",
		stat_name = "max_zealot_2_health_healed_with_leech_during_resist_death",
		target = 25,
		title = "loc_achievement_zealot_2_healed_up_after_resisting_death_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("zealot_2_health_on_last_segment_enough_during_mission", {
		description = "loc_achievement_zealot_2_health_on_last_segment_enough_during_mission_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0034",
		stat_name = "zealot_2_fastest_mission_with_low_health",
		target = 1200,
		title = "loc_achievement_zealot_2_health_on_last_segment_enough_during_mission_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.decreasing_stat,
		category = category_challenges,
		flags = {
			AchievementFlags.private_only,
		},
		loc_variables = {
			health = 75,
			time_window = 20,
		},
	})
end

return _add_zealot_achievement_definitions
