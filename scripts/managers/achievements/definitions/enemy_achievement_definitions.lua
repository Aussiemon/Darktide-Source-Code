-- chunkname: @scripts/managers/achievements/definitions/enemy_achievement_definitions.lua

local AchievementBreedGroups = require("scripts/settings/achievements/achievement_breed_groups")
local AchievementFlags = require("scripts/settings/achievements/achievement_flags")
local AchievementTypes = require("scripts/managers/achievements/achievement_types")
local ACHIEVEMENT_TYPES_LOOKUP = table.enum(unpack(table.keys(AchievementTypes)))
local KILL_ALL_TARGET = 1
local KILL_ALL_SPECIALS_TARGET = 10
local KILL_ALL_ELITES_TARGET = 10
local _stats_from_breeds, _add_renegade_achievement_definitions, _add_cultist_achievement_definitions, _add_chaos_achievement_definitions

local function _add_enemy_achievement_definitions(achievement_definition_data)
	local category_name = "heretics"

	_add_renegade_achievement_definitions(category_name, achievement_definition_data)
	_add_chaos_achievement_definitions(category_name, achievement_definition_data)
	_add_cultist_achievement_definitions(category_name, achievement_definition_data)

	local training_grounds_fully_unlocked_requirements = {
		"all_renegade_specials_killed",
		"all_chaos_specials_killed",
		"all_renegade_elites_killed",
		"all_chaos_elites_killed",
		"all_cultist_specials_killed",
		"all_cultist_elites_killed",
	}

	achievement_definition_data:add_single_achievement("training_grounds_fully_unlocked", {
		description = "loc_achievement_training_grounds_fully_unlocked_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0120",
		title = "loc_achievement_training_grounds_fully_unlocked_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.meta,
		target = #training_grounds_fully_unlocked_requirements,
		achievements = table.set(training_grounds_fully_unlocked_requirements),
		category = category_name,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("pox_hounds_pushed_midair", {
		description = "loc_achievement_pox_hounds_pushed_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0129",
		stat_name = "poxhound_pushed_mid_air",
		target = 50,
		title = "loc_achievement_pox_hounds_pushed_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("trappers_net_dodged", {
		description = "loc_achievement_trapper_net_dodged_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0130",
		stat_name = "trapper_net_dodged",
		target = 50,
		title = "loc_achievement_trapper_net_dodged_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("shotgunner_spread_dodged", {
		description = "loc_achievement_shotgunner_spread_dodged_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0132",
		stat_name = "shotgunner_spread_dodged",
		target = 50,
		title = "loc_achievement_shotgunner_spread_dodged_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("mutant_charge_dodged", {
		description = "loc_achievement_mutant_charge_dodged_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0135",
		stat_name = "mutant_charge_dodged",
		target = 50,
		title = "loc_achievement_mutant_charge_dodged_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("mauler_attack_dodged", {
		description = "loc_achievement_mauler_attack_dodged_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0139",
		stat_name = "mauler_attack_dodged",
		target = 50,
		title = "loc_achievement_mauler_attack_dodged_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("crusher_overhead_smash_dodged", {
		description = "loc_achievement_crusher_overhead_smash_dodged_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0140",
		stat_name = "crusher_overhead_smash_dodged",
		target = 50,
		title = "loc_achievement_crusher_overhead_smash_dodged_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("renegade_sniper_dodged", {
		description = "loc_achievement_sniper_dodged_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0138",
		stat_name = "sniper_dodged",
		target = 50,
		title = "loc_achievement_sniper_dodged_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("bulwark_backstab_damage_inflicted", {
		description = "loc_achievement_bulwark_backstab_damage_inflicted_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0141",
		stat_name = "bulwark_backstab_damage_inflicted",
		target = 25000,
		title = "loc_achievement_bulwark_backstab_damage_inflicted_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("cultist_gunner_shot_dodged", {
		description = "loc_achievement_cultist_gunner_shot_dodged_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0133",
		stat_name = "cultist_gunner_shot_dodged",
		target = 500,
		title = "loc_achievement_cultist_gunner_shot_dodged_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("ogryn_gunner_shot_dodged", {
		description = "loc_achievement_ogryn_gunner_shot_dodged_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0142",
		stat_name = "ogryn_gunner_shot_dodged",
		target = 500,
		title = "loc_achievement_ogryn_gunner_shot_dodged_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("team_poxburster_damage_avoided", {
		description = "loc_achievement_team_poxburster_damage_avoided_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0136",
		stat_name = "team_poxburster_damage_avoided",
		target = 50,
		title = "loc_achievement_team_poxburster_damage_avoided_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("grenadier_killed_before_attack_occurred", {
		description = "loc_achievement_grenadier_killed_before_attack_occurred_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0137",
		stat_name = "grenadier_killed_before_attack_occurred",
		target = 50,
		title = "loc_achievement_grenadier_killed_before_attack_occurred_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("flamer_killed_before_attack_occurred", {
		description = "loc_achievement_flamer_killed_before_attack_occurred_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0134",
		stat_name = "flamer_killed_before_attack_occurred",
		target = 50,
		title = "loc_achievement_flamer_killed_before_attack_occurred_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("team_chaos_spawned_killed_no_players_grabbed", {
		description = "loc_achievement_team_chaos_spawned_killed_no_players_grabbed_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0127",
		stat_name = "team_chaos_spawned_killed_no_players_grabbed",
		target = 1,
		title = "loc_achievement_team_chaos_spawned_killed_no_players_grabbed_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_progress,
		},
	})
	achievement_definition_data:add_single_achievement("team_houndmaster_killed_no_one_pounced", {
		description = "loc_achievement_team_houndmaster_killed_no_one_pounced_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_houndmaster",
		stat_name = "team_houndmaster_killed_no_one_pounced",
		target = 1,
		title = "loc_achievement_team_houndmaster_killed_no_one_pounced_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_progress,
		},
	})
	achievement_definition_data:add_single_achievement("team_chaos_beast_of_nurgle_slain_no_corruption", {
		description = "loc_achievement_team_chaos_beast_of_nurgle_slain_no_corruption_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0124",
		stat_name = "team_chaos_beast_of_nurgle_slain_no_corruption",
		target = 1,
		title = "loc_achievement_team_team_chaos_beast_of_nurgle_slain_no_corruption_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_progress,
		},
	})
end

function _stats_from_breeds(breeds, target)
	local stats = {}

	for ii = 1, #breeds do
		local breed_name = breeds[ii]
		local stat_name = string.format("total_%s_killed", breed_name)

		stats[stat_name] = {
			increasing = true,
			target = target,
		}
	end

	return stats
end

function _add_renegade_achievement_definitions(category_name, achievement_definition_data)
	achievement_definition_data:add_single_achievement("all_renegade_specials_killed", {
		description = "loc_achievement_all_renegade_specials_killed_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0041",
		title = "loc_achievement_all_renegade_specials_killed_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		target = #AchievementBreedGroups.renegade_special,
		stats = _stats_from_breeds(AchievementBreedGroups.renegade_special, KILL_ALL_SPECIALS_TARGET),
		category = category_name,
		flags = {},
		loc_variables = {
			target = KILL_ALL_SPECIALS_TARGET,
		},
	})
	achievement_definition_data:add_single_achievement("all_renegade_elites_killed", {
		description = "loc_achievement_all_renegade_elites_killed_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0042",
		title = "loc_achievement_all_renegade_elites_killed_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		target = #AchievementBreedGroups.renegade_elite,
		stats = _stats_from_breeds(AchievementBreedGroups.renegade_elite, KILL_ALL_ELITES_TARGET),
		category = category_name,
		flags = {},
		loc_variables = {
			target = KILL_ALL_ELITES_TARGET,
		},
	})
	achievement_definition_data:add_single_achievement("all_renegades_killed", {
		description = "loc_achievement_all_renegades_killed_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0043",
		title = "loc_achievement_all_renegades_killed_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		target = #AchievementBreedGroups.renegade,
		stats = _stats_from_breeds(AchievementBreedGroups.renegade, KILL_ALL_TARGET),
		category = category_name,
		flags = {
			AchievementFlags.use_checkboxes,
		},
		loc_variables = {
			target = KILL_ALL_TARGET,
		},
	})
	achievement_definition_data:old_add_numeric_target_achievement_family("kill_renegades_{index:%d}", {
		description = "loc_achievement_kill_renegades_x_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0044",
		stat_name = "total_renegade_kills",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {},
	}, {
		500,
		2500,
		5000,
		7500,
		12500,
	})
	achievement_definition_data:add_single_achievement("melee_renegade", {
		description = "loc_achievement_melee_renegade_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0045",
		stat_name = "total_renegade_grenadier_melee",
		target = 10,
		title = "loc_achievement_melee_renegade_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("executor_non_headshot", {
		description = "loc_achievement_executor_non_headshot_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0046",
		stat_name = "total_renegade_executors_non_headshot",
		target = 10,
		title = "loc_achievement_executor_non_headshot_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {},
	})

	local group_enemies_renegades_requirements = {
		"all_renegade_specials_killed",
		"all_renegade_elites_killed",
		"all_renegades_killed",
		"kill_renegades_5",
		"melee_renegade",
		"executor_non_headshot",
	}

	achievement_definition_data:add_single_achievement("group_enemies_renegades", {
		description = "loc_achievement_group_enemies_renegades_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0047",
		title = "loc_achievement_group_enemies_renegades_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.meta,
		target = #group_enemies_renegades_requirements,
		achievements = table.set(group_enemies_renegades_requirements),
		category = category_name,
		flags = {},
	})
end

function _add_cultist_achievement_definitions(category_name, achievement_definition_data)
	achievement_definition_data:add_single_achievement("all_cultist_specials_killed", {
		description = "loc_achievement_all_cultist_specials_killed_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0048",
		title = "loc_achievement_all_cultist_specials_killed_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		target = #AchievementBreedGroups.cultist_special,
		stats = _stats_from_breeds(AchievementBreedGroups.cultist_special, KILL_ALL_SPECIALS_TARGET),
		category = category_name,
		flags = {},
		loc_variables = {
			target = KILL_ALL_SPECIALS_TARGET,
		},
	})
	achievement_definition_data:add_single_achievement("all_cultist_elites_killed", {
		description = "loc_achievement_all_cultist_elites_killed_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0049",
		title = "loc_achievement_all_cultist_elites_killed_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		target = #AchievementBreedGroups.cultist_elite,
		stats = _stats_from_breeds(AchievementBreedGroups.cultist_elite, KILL_ALL_ELITES_TARGET),
		category = category_name,
		flags = {},
		loc_variables = {
			target = KILL_ALL_ELITES_TARGET,
		},
	})
	achievement_definition_data:add_single_achievement("all_cultists_killed", {
		description = "loc_achievement_all_cultists_killed_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0050",
		title = "loc_achievement_all_cultists_killed_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		target = #AchievementBreedGroups.cultist,
		stats = _stats_from_breeds(AchievementBreedGroups.cultist, KILL_ALL_TARGET),
		category = category_name,
		flags = {
			AchievementFlags.use_checkboxes,
		},
		loc_variables = {
			target = KILL_ALL_TARGET,
		},
	})
	achievement_definition_data:old_add_numeric_target_achievement_family("kill_cultists_{index:%d}", {
		description = "loc_achievement_kill_cultists_x_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0051",
		stat_name = "total_cultist_kills",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {},
	}, {
		500,
		2500,
		5000,
		7500,
		12500,
	})
	achievement_definition_data:add_single_achievement("cultist_berzerker_head", {
		description = "loc_achievement_cultist_berzerker_head_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0052",
		stat_name = "total_cultist_berzerker_head",
		target = 10,
		title = "loc_achievement_cultist_berzerker_head_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {},
	})

	local group_enemies_cultists_requirements = {
		"all_cultist_specials_killed",
		"all_cultist_elites_killed",
		"all_cultists_killed",
		"kill_cultists_5",
		"cultist_berzerker_head",
	}

	achievement_definition_data:add_single_achievement("group_enemies_cultists", {
		description = "loc_achievement_group_enemies_cultists_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0107",
		title = "loc_achievement_group_enemies_cultists_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.meta,
		target = #group_enemies_cultists_requirements,
		achievements = table.set(group_enemies_cultists_requirements),
		category = category_name,
		flags = {},
	})
end

function _add_chaos_achievement_definitions(category_name, achievement_definition_data)
	achievement_definition_data:add_single_achievement("all_chaos_specials_killed", {
		description = "loc_achievement_all_chaos_specials_killed_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0054",
		title = "loc_achievement_all_chaos_specials_killed_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		target = #AchievementBreedGroups.chaos_special,
		stats = _stats_from_breeds(AchievementBreedGroups.chaos_special, KILL_ALL_SPECIALS_TARGET),
		category = category_name,
		flags = {},
		loc_variables = {
			target = KILL_ALL_SPECIALS_TARGET,
		},
	})
	achievement_definition_data:add_single_achievement("all_chaos_elites_killed", {
		description = "loc_achievement_all_chaos_elites_killed_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0055",
		title = "loc_achievement_all_chaos_elites_killed_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		target = #AchievementBreedGroups.chaos_elite,
		stats = _stats_from_breeds(AchievementBreedGroups.chaos_elite, KILL_ALL_ELITES_TARGET),
		category = category_name,
		flags = {},
		loc_variables = {
			target = KILL_ALL_ELITES_TARGET,
		},
	})
	achievement_definition_data:add_single_achievement("all_chaos_killed", {
		description = "loc_achievement_all_chaos_killed_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0056",
		title = "loc_achievement_all_chaos_killed_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		target = #AchievementBreedGroups.chaos,
		stats = _stats_from_breeds(AchievementBreedGroups.chaos, KILL_ALL_TARGET),
		category = category_name,
		flags = {
			AchievementFlags.use_checkboxes,
		},
		loc_variables = {
			target = KILL_ALL_TARGET,
		},
	})
	achievement_definition_data:old_add_numeric_target_achievement_family("kill_chaos_{index:%d}", {
		description = "loc_achievement_kill_chaos_x_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0057",
		stat_name = "total_chaos_kills",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {},
	}, {
		1000,
		5000,
		7500,
		10000,
		15000,
	})
	achievement_definition_data:add_single_achievement("ogryn_gunner_melee", {
		description = "loc_achievement_ogryn_gunner_melee_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0109",
		stat_name = "total_ogryn_gunner_melee",
		target = 10,
		title = "loc_achievement_ogryn_gunner_melee_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("banish_daemonhost", {
		description = "loc_achievement_banish_daemonhost_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0110",
		stat_name = "kill_daemonhost",
		target = 1,
		title = "loc_achievement_banish_daemonhost_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_progress,
		},
	})

	local group_enemies_chaos_requirements = {
		"all_chaos_specials_killed",
		"all_chaos_elites_killed",
		"all_chaos_killed",
		"kill_chaos_5",
		"ogryn_gunner_melee",
	}

	achievement_definition_data:add_single_achievement("group_enemies_chaos", {
		description = "loc_achievement_group_enemies_chaos_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0108",
		title = "loc_achievement_group_enemies_chaos_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.meta,
		target = #group_enemies_chaos_requirements,
		achievements = table.set(group_enemies_chaos_requirements),
		category = category_name,
		flags = {},
	})
end

return _add_enemy_achievement_definitions
