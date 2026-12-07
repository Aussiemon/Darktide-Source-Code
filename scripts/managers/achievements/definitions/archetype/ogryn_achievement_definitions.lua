-- chunkname: @scripts/managers/achievements/definitions/archetype/ogryn_achievement_definitions.lua

local AchievementFlags = require("scripts/settings/achievements/achievement_flags")
local AchievementTypes = require("scripts/managers/achievements/achievement_types")
local ArchetypeAchievements = require("scripts/managers/achievements/utility/archetype_achievements")
local ACHIEVEMENT_TYPES_LOOKUP = table.enum(unpack(table.keys(AchievementTypes)))
local _add_legacy_ogryn_achievements

local function _add_ogryn_achievement_definitions(achievement_definition_data)
	local category_name = "ogryn_2"
	local category_progression = "ogryn_progression"
	local category_abilities = "ogryn_abilites"
	local category_challenges = "ogryn_challenges"
	local base_achievement_icons = {
		class_group = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_12",
		class_group_legacy = "content/ui/textures/icons/achievements/achievement_icon_0096",
		group_rank_and_difficulty = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_10",
		group_rank_and_difficulty_b = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_11",
		mission_easy_difficulty = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_02",
		mission_medium_difficulty = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_09",
		missions = "content/ui/textures/icons/achievements/achievement_icon_0002",
		missions_objective = "content/ui/textures/icons/achievements/achievement_icon_0003",
		rank = "content/ui/textures/icons/achievements/achievement_icon_0001",
	}
	local legacy_group_class_targets = {
		{
			"ogryn_2_killed_corruptor_with_grenade_impact",
			"ogryn_2_bull_rushed_charging_ogryn",
		},
		{
			"group_class_ogryn_2_1",
			"ogryn_2_bull_rushed_100_enemies",
			"ogryn_2_win_with_coherency_all_alive_units",
		},
		{
			"group_class_ogryn_2_2",
			"ogryn_2_bull_rushed_70_within_25_seconds",
			"ogryn_2_bull_rushed_4_ogryns",
		},
	}

	ArchetypeAchievements.generate_base_archetype_achievements(achievement_definition_data, "ogryn", category_name, category_progression, category_abilities, base_achievement_icons, legacy_group_class_targets)
	achievement_definition_data:add_single_achievement("ogryn_2_easy_1", {
		description = "loc_achievement_ogryn_2_easy_1_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_03",
		stat_name = "ogryn_2_number_of_revived_or_assisted_allies",
		target = 40,
		title = "loc_achievement_ogryn_2_easy_1_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("ogryn_2_easy_2", {
		description = "loc_achievement_ogryn_2_easy_2_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_04",
		stat_name = "ogryn_2_number_of_knocked_down_enemies",
		target = 5000,
		title = "loc_achievement_ogryn_2_easy_2_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("ogryn_2_medium_1", {
		description = "loc_achievement_ogryn_2_medium_1_fix_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_05",
		stat_name = "ogryn_2_bullrushed_group_of_ranged_enemies",
		target = 25,
		title = "loc_achievement_ogryn_2_medium_1_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			num_enemies = 3,
		},
	})
	achievement_definition_data:add_single_achievement("ogryn_2_medium_2", {
		description = "loc_achievement_ogryn_2_medium_2_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_06",
		stat_name = "ogryn_2_killed_multiple_enemies_with_sweep",
		target = 250,
		title = "loc_achievement_ogryn_2_medium_2_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		flags = {},
		loc_variables = {
			amount = 2,
		},
	})
	achievement_definition_data:add_single_achievement("ogryn_2_hard_1", {
		description = "loc_achievement_ogryn_2_hard_1_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_07",
		stat_name = "ogryn_2_number_of_missions_with_no_deaths_and_all_revives_within_x_seconds",
		target = 3,
		title = "loc_achievement_ogryn_2_hard_1_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		flags = {},
		loc_variables = {
			time = 10,
		},
	})
	achievement_definition_data:add_single_achievement("ogryn_2_hard_2", {
		description = "loc_achievement_ogryn_2_hard_2_fix_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_08",
		stat_name = "ogryn_2_grenade_box_kills_without_missing",
		target = 5,
		title = "loc_achievement_ogryn_2_hard_2_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			amount = 4,
		},
	})
	achievement_definition_data:add_single_achievement("ogryn_taunt_shout_hit", {
		description = "loc_achievement_ogryn_taunt_shout_hit_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_18",
		stat_name = "ogryn_taunt_shout_hit",
		target = 1000,
		title = "loc_achievement_ogryn_taunt_shout_hit_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("ogryn_grenade_rock_elites_or_specialists", {
		description = "loc_achievement_ogryn_grenade_rock_elites_or_specialists_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_13",
		stat_name = "ogryn_grenade_rock_elites_or_specialists",
		target = 75,
		title = "loc_achievement_ogryn_grenade_rock_elites_or_specialists_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("ogryn_grenade_frag_group_of_enemies", {
		description = "loc_achievement_ogryn_grenade_frag_group_of_enemies_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_14",
		stat_name = "ogryn_grenade_frag_group_of_enemies_killed",
		target = 25,
		title = "loc_achievement_ogryn_grenade_frag_group_of_enemies_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			amount = 25,
		},
	})
	achievement_definition_data:add_single_achievement("ogryn_kills_during_max_stacks_heavy_hitter", {
		description = "loc_achievement_ogryn_kills_during_max_stacks_heavy_hitter_new_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_20",
		stat_name = "ogryn_kills_during_max_stacks_heavy_hitter",
		target = 5000,
		title = "loc_achievement_ogryn_kills_during_max_stacks_heavy_hitter_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("ogryn_kills_during_barrage_threshold", {
		description = "loc_achievement_ogryn_kills_during_barrage_threshold_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_19",
		stat_name = "kills_achieved_group_barrage_threshold",
		target = 50,
		title = "loc_achievement_ogryn_kills_during_barrage_threshold_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			amount = 25,
		},
	})
	achievement_definition_data:add_single_achievement("ogryn_feel_no_pain_kills_at_max", {
		description = "loc_achievement_ogryn_feel_no_pain_kills_at_max_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_21",
		stat_name = "ogryn_feel_no_pain_kills_at_max",
		target = 2500,
		title = "loc_achievement_ogryn_ogryn_feel_no_pain_kills_at_max_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			amount = 7,
		},
	})
	achievement_definition_data:add_single_achievement("ogryn_leadbelcher_free_shot", {
		description = "loc_achievement_ogryn_leadbelcher_free_shot_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_22",
		stat_name = "ogryn_leadbelcher_free_shot",
		target = 4500,
		title = "loc_achievement_ogryn_leadbelcher_free_shot_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("ogryn_team_heavy_aura_kills", {
		description = "loc_achievement_ogryn_team_heavy_aura_kills_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_15",
		stat_name = "ogryn_team_heavy_aura_kills",
		target = 5000,
		title = "loc_achievement_ogryn_team_heavy_aura_kills_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("ogryn_team_suppressed_aura_kills", {
		description = "loc_achievement_ogryn_team_suppressed_aura_kills_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_17",
		stat_name = "ogryn_team_suppressed_aura_kills",
		target = 7500,
		title = "loc_achievement_ogryn_team_suppressed_aura_kills_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("ogryn_team_toughness_restored_aura", {
		description = "loc_achievement_ogryn_team_toughness_restored_aura_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_16",
		stat_name = "ogryn_team_toughness_restored_aura",
		target = 15000,
		title = "loc_achievement_ogryn_team_toughness_restored_aura_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_achievement_family({
		description = "loc_achievement_group_class_ogryn_2_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_12",
		type = ACHIEVEMENT_TYPES_LOOKUP.meta,
		category = category_progression,
		flags = {},
	}, {
		id = "group_class_ogryn_2_{index:%d}_rework",
		title = "loc_achievement_group_class_ogryn_2_{index:%d}_name",
		target = function (self, config)
			return #config
		end,
		achievements = function (self, config)
			return table.set(config)
		end,
	}, {
		{
			"rank_ogryn_2_4",
			"missions_ogryn_2_objective_1",
			"missions_ogryn_2_1",
			"ogryn_2_easy_1",
			"ogryn_2_easy_2",
		},
		{
			"group_class_ogryn_2_1_rework",
			"rank_ogryn_2_5",
			"missions_ogryn_2_objective_2",
			"missions_ogryn_2_2",
			"ogryn_2_medium_1",
			"ogryn_2_medium_2",
		},
		{
			"group_class_ogryn_2_2_rework",
			"rank_ogryn_2_6",
			"missions_ogryn_2_objective_3",
			"missions_ogryn_2_3",
			"ogryn_2_hard_1",
			"ogryn_2_hard_2",
		},
	})
	_add_legacy_ogryn_achievements(achievement_definition_data)
end

function _add_legacy_ogryn_achievements(achievement_definition_data)
	local category_abilities = "ogryn_abilites"
	local category_challenges = "ogryn_challenges"

	achievement_definition_data:add_single_achievement("ogryn_2_bull_rushed_charging_ogryn", {
		description = "loc_achievement_ogryn_2_bull_rushed_charging_ogryn_fix_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0004",
		title = "loc_achievement_ogryn_2_bull_rushed_charging_ogryn_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.direct_unlock,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("ogryn_2_killed_corruptor_with_grenade_impact", {
		description = "loc_achievement_ogryn_2_killed_corruptor_with_grenade_impact_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0008",
		stat_name = "ogryn_2_killed_corruptor_with_grenade_impact",
		target = 1,
		title = "loc_achievement_ogryn_2_killed_corruptor_with_grenade_impact_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {
			AchievementFlags.hide_progress,
		},
	})
	achievement_definition_data:add_single_achievement("ogryn_2_win_with_coherency_all_alive_units", {
		description = "loc_achievement_ogryn_2_win_with_coherency_all_alive_units_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0009",
		stat_name = "ogryn_2_win_with_coherency_all_alive_units",
		target = 90,
		title = "loc_achievement_ogryn_2_win_with_coherency_all_alive_units_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		flags = {
			AchievementFlags.hide_progress,
		},
		loc_variables = {
			time = 90,
		},
	})
	achievement_definition_data:add_single_achievement("ogryn_2_bull_rushed_100_enemies", {
		description = "loc_achievement_ogryn_2_bull_rushed_100_enemies_fix_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0006",
		stat_name = "max_ogryn_2_lunge_number_of_enemies_hit",
		target = 60,
		title = "loc_achievement_ogryn_2_bull_rushed_100_enemies_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {
			AchievementFlags.hide_from_carousel,
		},
	})
	achievement_definition_data:add_single_achievement("ogryn_2_bull_rushed_70_within_25_seconds", {
		description = "loc_achievement_ogryn_2_bull_rushed_70_within_25_seconds_fix_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0007",
		stat_name = "max_ogryn_2_lunge_distance_last_x_seconds",
		target = 40,
		title = "loc_achievement_ogryn_2_bull_rushed_70_within_25_seconds_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {
			AchievementFlags.hide_from_carousel,
		},
		loc_variables = {
			time_window = 20,
		},
	})
	achievement_definition_data:add_single_achievement("ogryn_2_bull_rushed_4_ogryns", {
		description = "loc_achievement_ogryn_2_bull_rushed_4_ogryns_fix_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0005",
		stat_name = "max_ogryns_bullrushed",
		target = 4,
		title = "loc_achievement_ogryn_2_bull_rushed_4_ogryns_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {
			AchievementFlags.hide_from_carousel,
		},
	})
end

return _add_ogryn_achievement_definitions
