-- chunkname: @scripts/managers/achievements/definitions/archetype/veteran_achievement_definitions.lua

local AchievementFlags = require("scripts/settings/achievements/achievement_flags")
local AchievementTypes = require("scripts/managers/achievements/achievement_types")
local ArchetypeAchievements = require("scripts/managers/achievements/utility/archetype_achievements")
local ACHIEVEMENT_TYPES_LOOKUP = table.enum(unpack(table.keys(AchievementTypes)))
local _add_legacy_veteran_achievements

local function _add_veteran_achievement_definitions(achievement_definition_data)
	local category_name = "veteran_2"
	local category_progression = "veteran_progression"
	local category_abilities = "veteran_abilites"
	local category_challenges = "veteran_challenges"
	local base_achievement_icons = {
		class_group = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_12",
		class_group_legacy = "content/ui/textures/icons/achievements/achievement_icon_0096",
		group_rank_and_difficulty = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_10",
		group_rank_and_difficulty_b = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_11",
		mission_easy_difficulty = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_02",
		mission_medium_difficulty = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_09",
		missions = "content/ui/textures/icons/achievements/achievement_icon_0012",
		missions_objective = "content/ui/textures/icons/achievements/achievement_icon_0013",
		rank = "content/ui/textures/icons/achievements/achievement_icon_0011",
	}
	local legacy_group_class_targets = {
		{
			"veteran_2_unbounced_grenade_kills",
			"veteran_2_weakspot_hits_during_volley_fire_alternate_fire",
		},
		{
			"group_class_veteran_2_1",
			"veteran_2_no_melee_damage_taken",
			"veteran_2_kills_with_last_round_in_mag",
		},
		{
			"group_class_veteran_2_2",
			"veteran_2_no_missed_shots_empty_ammo",
			"veteran_2_elite_weakspot_kills_during_volley_fire_alternate_fire",
		},
	}

	ArchetypeAchievements.generate_base_archetype_achievements(achievement_definition_data, "veteran", category_name, category_progression, category_abilities, base_achievement_icons, legacy_group_class_targets)
	achievement_definition_data:add_single_achievement("veteran_2_easy_1", {
		description = "loc_achievement_veteran_2_easy_1_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_03",
		stat_name = "veteran_2_weakspot_kills",
		target = 350,
		title = "loc_achievement_veteran_2_easy_1_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("veteran_2_easy_2", {
		description = "loc_achievement_veteran_2_easy_2_fix_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_04",
		stat_name = "veteran_2_ammo_given",
		target = 5000,
		title = "loc_achievement_veteran_2_easy_2_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("veteran_infiltrate_supress", {
		description = "loc_achievement_veteran_infiltrate_supress_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_18",
		stat_name = "veteran_infiltrate_stagger",
		target = 750,
		title = "loc_achievement_veteran_infiltrate_supress_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("veteran_voice_of_command_toughness_given", {
		description = "loc_achievement_veteran_voice_of_command_toughness_given_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_17",
		stat_name = "veteran_voice_of_command_toughness_given",
		target = 7500,
		title = "loc_achievement_veteran_voice_of_command_toughness_given_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("veteran_enemies_killed_with_max_focus_fire", {
		description = "loc_achievement_veteran_enemies_killed_with_max_focus_fire_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_19",
		stat_name = "kills_during_max_focus_fire_stack",
		target = 2500,
		title = "loc_achievement_veteran_enemies_killed_with_max_focus_fire_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("veteran_krak_grenade_kills", {
		description = "loc_achievement_veteran_krak_grenade_kills_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_13",
		stat_name = "veteran_krak_grenade_kills",
		target = 500,
		title = "loc_achievement_veteran_krak_grenade_kills_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("veteran_smoke_grenade_engulfed", {
		description = "loc_achievement_veteran_smoke_grenade_engulfed_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_14",
		stat_name = "veteran_smoke_grenade_engulfed",
		target = 2000,
		title = "loc_achievement_veteran_smoke_grenade_engulfed_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("veteran_kills_with_improved_tag", {
		description = "loc_achievement_veteran_kills_with_improved_tag_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_20",
		stat_name = "veteran_kills_with_improved_tag",
		target = 500,
		title = "loc_achievement_veteran_kills_with_improved_tag_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("veteran_weapon_switch_passive_keystone_kills", {
		description = "loc_achievement_veteran_weapon_switch_passive_keystone_kills_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_21",
		stat_name = "veteran_weapon_switch_passive_keystone_kills",
		target = 250,
		title = "loc_achievement_veteran_weapon_switch_passive_keystone_kills_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("veteran_team_damage_aura_amplified", {
		description = "loc_achievement_veteran_team_damage_amplified_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_15",
		stat_name = "veteran_team_damage_amplified",
		target = 7500,
		title = "loc_achievement_veteran_team_damage_amplified_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("veteran_team_movement_aura_amplified", {
		description = "loc_achievement_veteran_team_movement_amplifed_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_16",
		stat_name = "veteran_team_movement_amplifed",
		target = 10000,
		title = "loc_achievement_veteran_team_movement_amplifed_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("veteran_2_medium_1", {
		description = "loc_achievement_veteran_2_medium_1_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_05",
		stat_name = "veteran_2_kill_volley_fire_target_malice",
		target = 150,
		title = "loc_achievement_veteran_2_medium_1_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("veteran_2_medium_2", {
		description = "loc_achievement_veteran_2_medium_2_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_06",
		stat_name = "veteran_2_long_range_kills",
		target = 100,
		title = "loc_achievement_veteran_2_medium_2_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		flags = {},
		loc_variables = {
			distance = 30,
		},
	})
	achievement_definition_data:add_single_achievement("veteran_2_hard_1", {
		description = "loc_achievement_veteran_2_hard_1_fix_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_07",
		stat_name = "max_multiple_elite_or_special_kills_during_volley_fire_heresy",
		target = 50,
		title = "loc_achievement_veteran_2_hard_1_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			num_enemies = 2,
		},
	})
	achievement_definition_data:add_single_achievement("veteran_2_hard_2", {
		description = "loc_achievement_veteran_2_hard_2_fix_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_08",
		stat_name = "veteran_2_extended_volley_fire_duration",
		target = 5,
		title = "loc_achievement_veteran_2_hard_2_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			time = 20,
		},
	})
	achievement_definition_data:add_achievement_family({
		description = "loc_achievement_group_class_veteran_2_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_12",
		type = ACHIEVEMENT_TYPES_LOOKUP.meta,
		category = category_progression,
		flags = {},
	}, {
		id = "group_class_veteran_2_{index:%d}_rework",
		title = "loc_achievement_group_class_veteran_2_{index:%d}_name",
		target = function (self, config)
			return #config
		end,
		achievements = function (self, config)
			return table.set(config)
		end,
	}, {
		{
			"rank_veteran_2_4",
			"missions_veteran_2_objective_1",
			"missions_veteran_2_1",
			"veteran_2_easy_1",
			"veteran_2_easy_2",
		},
		{
			"group_class_veteran_2_1_rework",
			"rank_veteran_2_5",
			"missions_veteran_2_objective_2",
			"missions_veteran_2_2",
			"veteran_2_medium_1",
			"veteran_2_medium_2",
		},
		{
			"group_class_veteran_2_2_rework",
			"rank_veteran_2_6",
			"missions_veteran_2_objective_3",
			"missions_veteran_2_3",
			"veteran_2_hard_1",
			"veteran_2_hard_2",
		},
	})
	_add_legacy_veteran_achievements(achievement_definition_data)
end

function _add_legacy_veteran_achievements(achievement_definition_data)
	local category_abilities = "veteran_abilites"
	local category_challenges = "veteran_challenges"

	achievement_definition_data:add_single_achievement("veteran_2_weakspot_hits_during_volley_fire_alternate_fire", {
		description = "loc_achievement_veteran_2_weakspot_hits_during_volley_fire_alternate_fire_fix_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0015",
		stat_name = "max_weakspot_hit_during_volley_fire_alternate_fire",
		target = 4,
		title = "loc_achievement_veteran_2_weakspot_hits_during_volley_fire_alternate_fire_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {
			AchievementFlags.hide_from_carousel,
		},
	})
	achievement_definition_data:add_single_achievement("veteran_2_unbounced_grenade_kills", {
		description = "loc_achievement_veteran_2_unbounced_grenade_kills_fix_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0014",
		title = "loc_achievement_veteran_2_unbounced_grenade_kills_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.direct_unlock,
		category = category_abilities,
		flags = {},
		loc_variables = {
			target = 5,
		},
	})
	achievement_definition_data:add_single_achievement("veteran_2_kills_with_last_round_in_mag", {
		description = "loc_achievement_veteran_2_kills_with_last_round_in_mag_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0017",
		stat_name = "max_veteran_2_kills_with_last_round_in_mag",
		target = 8,
		title = "loc_achievement_veteran_2_kills_with_last_round_in_mag_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		flags = {
			AchievementFlags.hide_from_carousel,
		},
	})
	achievement_definition_data:add_single_achievement("veteran_2_no_melee_damage_taken", {
		description = "loc_achievement_veteran_2_no_melee_damage_taken_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0016",
		stat_name = "veteran_min_melee_damage_taken",
		target = 1,
		title = "loc_achievement_veteran_2_no_melee_damage_taken_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.decreasing_stat,
		category = category_challenges,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("veteran_2_elite_weakspot_kills_during_volley_fire_alternate_fire", {
		description = "loc_achievement_veteran_2_elite_weakspot_kills_during_volley_fire_alternate_fire_fix_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0018",
		stat_name = "max_elite_weakspot_kill_during_volley_fire_alternate_fire",
		target = 5,
		title = "loc_achievement_veteran_2_elite_weakspot_kills_during_volley_fire_alternate_fire_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {
			AchievementFlags.hide_from_carousel,
		},
	})
	achievement_definition_data:add_single_achievement("veteran_2_no_missed_shots_empty_ammo", {
		description = "loc_achievement_veteran_2_no_missed_shots_empty_ammo_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0019",
		stat_name = "veteran_accuracy_at_end_of_mission_with_no_ammo_left",
		target = 90,
		title = "loc_achievement_veteran_2_no_missed_shots_empty_ammo_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		flags = {
			AchievementFlags.hide_progress,
		},
		loc_variables = {
			accuracy = 90,
		},
	})
end

return _add_veteran_achievement_definitions
