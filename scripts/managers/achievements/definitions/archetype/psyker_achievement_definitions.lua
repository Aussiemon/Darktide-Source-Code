-- chunkname: @scripts/managers/achievements/definitions/archetype/psyker_achievement_definitions.lua

local AchievementFlags = require("scripts/settings/achievements/achievement_flags")
local AchievementTypes = require("scripts/managers/achievements/achievement_types")
local ArchetypeAchievements = require("scripts/managers/achievements/utility/archetype_achievements")
local ACHIEVEMENT_TYPES_LOOKUP = table.enum(unpack(table.keys(AchievementTypes)))
local _add_legacy_psyker_achievements

local function _add_psyker_achievement_definitions(achievement_definition_data)
	local category_name = "psyker_2"
	local category_progression = "psyker_progression"
	local category_abilities = "psyker_abilites"
	local category_challenges = "psyker_challenges"
	local base_achievement_icons = {
		class_group = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_12",
		class_group_legacy = "content/ui/textures/icons/achievements/achievement_icon_0096",
		group_rank_and_difficulty = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_10",
		group_rank_and_difficulty_b = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_11",
		mission_easy_difficulty = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_02",
		mission_medium_difficulty = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_09",
		missions = "content/ui/textures/icons/achievements/achievement_icon_0022",
		missions_objective = "content/ui/textures/icons/achievements/achievement_icon_0023",
		rank = "content/ui/textures/icons/achievements/achievement_icon_0021",
	}
	local legacy_group_class_targets = {
		{
			"psyker_2_edge_kills_last_2_sec",
			"psyker_2_smite_hound_mid_leap",
		},
		{
			"group_class_psyker_2_1",
			"psyker_2_perils_of_the_warp_elite_kills",
			"psyker_2_stay_at_max_souls_for_duration",
		},
		{
			"group_class_psyker_2_2",
			"psyker_2_elite_or_special_kills_with_smite_last_10_sec",
			"psyker_2_kill_boss_solo_with_smite",
		},
	}

	ArchetypeAchievements.generate_base_archetype_achievements(achievement_definition_data, "psyker", category_name, category_progression, category_abilities, base_achievement_icons, legacy_group_class_targets)
	achievement_definition_data:add_single_achievement("psyker_2_easy_1", {
		description = "loc_achievement_psyker_2_easy_1_fix_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_03",
		stat_name = "psyker_2_elite_or_special_kills_with_smite",
		target = 200,
		title = "loc_achievement_psyker_2_easy_1_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("psyker_2_easy_2", {
		description = "loc_achievement_psyker_2_easy_2_tweaked_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_04",
		stat_name = "psyker_2_survived_perils",
		target = 50,
		title = "loc_achievement_psyker_2_easy_2_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("psyker_2_medium_1", {
		description = "loc_achievement_psyker_2_medium_1_fix_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_05",
		stat_name = "psyker_2_smite_kills_at_max_souls",
		target = 100,
		title = "loc_achievement_psyker_2_medium_1_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("psyker_2_medium_2", {
		description = "loc_achievement_psyker_2_medium_2_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_06",
		stat_name = "psyker_2_warp_kills",
		target = 2500,
		title = "loc_achievement_psyker_2_medium_2_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("psyker_2_hard_1", {
		description = "loc_achievement_psyker_2_hard_1_fix_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_07",
		stat_name = "psyker_2_killed_disablers_before_disabling",
		target = 25,
		title = "loc_achievement_psyker_2_hard_1_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("psyker_2_hard_2", {
		description = "loc_achievement_psyker_2_hard_2_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_08",
		stat_name = "psyker_2_x_missions_no_elite_melee_damage_taken",
		target = 3,
		title = "loc_achievement_psyker_2_hard_2_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("psyker_elite_or_special_kills_with_assail", {
		description = "loc_achievement_psyker_elite_or_special_kills_with_assail_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_14",
		stat_name = "psyker_elite_or_special_kills_with_assail",
		target = 250,
		title = "loc_achievement_psyker_elite_or_special_kills_with_assail_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("psyker_kills_during_overcharge_stance", {
		description = "loc_achievement_psyker_kills_during_overcharge_stance_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_19",
		stat_name = "max_psyker_kills_during_overcharge_stance",
		target = 40,
		title = "loc_achievement_psyker_kills_during_overcharge_stance_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("psyker_kills_with_empowered_abilites", {
		description = "loc_achievement_psyker_kills_with_empowered_abilites_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_20",
		stat_name = "psyker_kills_with_empowered_abilites",
		target = 250,
		title = "loc_achievement_psyker_kills_with_empowered_abilites_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("psyker_time_at_max_unnatural", {
		description = "loc_achievement_psyker_time_at_max_unnatural_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_21",
		stat_name = "psyker_time_at_max_unnatural",
		target = 1800,
		title = "loc_achievement_psyker_time_at_max_unnatural_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("psyker_damage_blocked_with_shield", {
		description = "loc_achievement_psyker_damage_blocked_with_shield_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_18",
		stat_name = "psyker_shield_total_damage_taken",
		target = 150000,
		title = "loc_achievement_psyker_damage_blocked_with_shield_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("psyker_team_elite_aura_kills", {
		description = "loc_achievement_psyker_team_elite_aura_kills_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_15",
		stat_name = "psyker_team_elite_aura_kills",
		target = 2500,
		title = "loc_achievement_psyker_team_elite_aura_kills_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("psyker_team_cooldown_reduced", {
		description = "loc_achievement_psyker_team_cooldown_reduced_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_16",
		stat_name = "psyker_team_cooldown_reduced",
		target = 2000,
		title = "loc_achievement_psyker_team_cooldown_reduced_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("psyker_team_critical_hits", {
		description = "loc_achievement_psyker_team_critical_hits_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_17",
		stat_name = "psyker_team_critical_hits",
		target = 7500,
		title = "loc_achievement_psyker_team_critical_hits_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("psyker_threshold_kills_reached_with_grenade_chain", {
		description = "loc_achievement_psyker_threshold_kills_reached_with_grenade_chain_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_13",
		stat_name = "psyker_threshold_kills_reached_with_grenade_chain",
		target = 2500,
		title = "loc_achievement_psyker_threshold_kills_reached_with_grenade_chain_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_achievement_family({
		description = "loc_achievement_group_class_psyker_2_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_12",
		type = ACHIEVEMENT_TYPES_LOOKUP.meta,
		category = category_progression,
		flags = {},
	}, {
		id = "group_class_psyker_2_{index:%d}_rework",
		title = "loc_achievement_group_class_psyker_2_{index:%d}_name",
		target = function (self, config)
			return #config
		end,
		achievements = function (self, config)
			return table.set(config)
		end,
	}, {
		{
			"rank_psyker_2_4",
			"missions_psyker_2_objective_1",
			"missions_psyker_2_1",
			"psyker_2_easy_1",
			"psyker_2_easy_2",
		},
		{
			"group_class_psyker_2_1_rework",
			"rank_psyker_2_5",
			"missions_psyker_2_objective_2",
			"missions_psyker_2_2",
			"psyker_2_medium_1",
			"psyker_2_medium_2",
		},
		{
			"group_class_psyker_2_2_rework",
			"rank_psyker_2_6",
			"missions_psyker_2_objective_3",
			"missions_psyker_2_3",
			"psyker_2_hard_1",
			"psyker_2_hard_2",
		},
	})
	_add_legacy_psyker_achievements(achievement_definition_data)
end

function _add_legacy_psyker_achievements(achievement_definition_data)
	local category_abilities = "psyker_abilites"
	local category_challenges = "psyker_challenges"

	achievement_definition_data:add_single_achievement("psyker_2_smite_hound_mid_leap", {
		description = "loc_achievement_psyker_2_smite_hound_mid_leap_fix_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0024",
		stat_name = "smite_hound_mid_leap",
		target = 1,
		title = "loc_achievement_psyker_2_smite_hound_mid_leap_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {
			AchievementFlags.hide_progress,
		},
	})
	achievement_definition_data:add_single_achievement("psyker_2_edge_kills_last_2_sec", {
		description = "loc_achievement_psyker_2_edge_kills_last_2_sec_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0028",
		stat_name = "max_psyker_2_edge_kills_last_2_sec",
		target = 7,
		title = "loc_achievement_psyker_2_edge_kills_last_2_sec_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		flags = {
			AchievementFlags.hide_from_carousel,
		},
		loc_variables = {
			time_window = 2,
		},
	})
	achievement_definition_data:add_single_achievement("psyker_2_stay_at_max_souls_for_duration", {
		description = "loc_achievement_psyker_2_stay_at_max_souls_for_duration_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0027",
		stat_name = "max_psyker_2_time_at_max_souls",
		target = 120,
		title = "loc_achievement_psyker_2_stay_at_max_souls_for_duration_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {
			AchievementFlags.hide_from_carousel,
		},
	})
	achievement_definition_data:add_single_achievement("psyker_2_perils_of_the_warp_elite_kills", {
		description = "loc_achievement_psyker_2_perils_of_the_warp_elite_kills_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0025",
		title = "loc_achievement_psyker_2_perils_of_the_warp_elite_kills_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.direct_unlock,
		category = category_abilities,
		flags = {},
		loc_variables = {
			target = 1,
		},
	})
	achievement_definition_data:add_single_achievement("psyker_2_elite_or_special_kills_with_smite_last_10_sec", {
		description = "loc_achievement_psyker_2_elite_or_special_kills_with_smite_last_10_sec_description_rework",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0027",
		stat_name = "max_elite_or_special_kills_with_smite_last_12_sec",
		target = 4,
		title = "loc_achievement_psyker_2_elite_or_special_kills_with_smite_last_10_sec_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {
			AchievementFlags.hide_from_carousel,
		},
		loc_variables = {
			time_window = 12,
		},
	})
	achievement_definition_data:add_single_achievement("psyker_2_kill_boss_solo_with_smite", {
		description = "loc_achievement_psyker_2_kill_boss_solo_with_smite_fix_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0029",
		stat_name = "max_smite_damage_done_to_boss",
		target = 50,
		title = "loc_achievement_psyker_2_kill_boss_solo_with_smite_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {
			AchievementFlags.private_only,
		},
	})
end

return _add_psyker_achievement_definitions
