-- chunkname: @scripts/managers/achievements/definitions/archetype/adamant_achievement_definitions.lua

local ArchetypeAchievements = require("scripts/managers/achievements/utility/archetype_achievements")
local AchievementTypes = require("scripts/managers/achievements/achievement_types")
local ACHIEVEMENT_TYPES_LOOKUP = table.enum(unpack(table.keys(AchievementTypes)))

local function _add_adamant_achievement_definitions(achievement_definition_data)
	local category_name = "adamant"
	local category_progression = "adamant_progression"
	local category_abilities = "adamant_abilites"
	local category_challenges = "adamant_challenges"
	local base_achievement_icons = {
		class_group = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0009",
		class_group_legacy = "content/ui/textures/icons/achievements/achievement_icon_0096",
		group_rank_and_difficulty = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0007",
		group_rank_and_difficulty_b = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0008",
		mission_easy_difficulty = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0005",
		mission_medium_difficulty = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0006",
		missions = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0003",
		missions_objective = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0004",
		rank = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0002",
	}
	local legacy_group_class_targets = {
		{
			"adamant_pet_companion",
			"adamant_saved_by_companion_from_disabling_hound",
		},
		{
			"group_class_adamant_2_1",
			"adamant_companion_pounced_special_enemies",
			"adamant_companion_knocked_away_special_enemies",
		},
		{
			"group_class_adamant_2_2",
			"adamant_killed_enemies_pounced_by_companion",
			"adamant_enemies_affected_by_buff_drone",
		},
	}
	local rework_group_class_targets = {
		{
			"rank_adamant_2_4",
			"missions_adamant_2_objective_1",
			"missions_adamant_2_1",
			"adamant_team_companion_in_coherency_kills",
			"adamant_blocked_attack_from_unique_enemies",
		},
		{
			"group_class_adamant_2_1_rework",
			"rank_adamant_2_5",
			"missions_adamant_2_objective_2",
			"missions_adamant_2_2",
			"adamant_companion_pounced_special_enemies",
			"adamant_killed_electrocuted_enemies",
		},
		{
			"group_class_adamant_2_2_rework",
			"rank_adamant_2_6",
			"missions_adamant_2_objective_3",
			"missions_adamant_2_3",
			"adamant_cluster_of_enemies_killed_with_grenade",
			"adamant_monsters_staggered_by_whistle_explosion",
		},
	}

	ArchetypeAchievements.generate_base_archetype_achievements(achievement_definition_data, "adamant", category_name, category_progression, category_abilities, base_achievement_icons, legacy_group_class_targets, rework_group_class_targets)
	achievement_definition_data:add_single_achievement("adamant_team_staggered_enemies_aura_kills", {
		description = "loc_achievement_adamant_team_staggered_enemies_aura_kills_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0010",
		stat_name = "adamant_team_staggered_enemies_aura_kills",
		target = 5000,
		title = "loc_achievement_adamant_team_staggered_enemies_aura_kills_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("adamant_team_wield_speed_aura_kills", {
		description = "loc_achievement_adamant_team_wield_speed_aura_kills_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0011",
		stat_name = "adamant_team_wield_speed_aura_kills",
		target = 7500,
		title = "loc_achievement_adamant_team_wield_speed_aura_kills_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("adamant_team_companion_in_coherency_kills", {
		description = "loc_achievement_adamant_team_companion_in_coherency_kills_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0012",
		stat_name = "adamant_team_companion_in_coherency_kills",
		target = 2500,
		title = "loc_achievement_adamant_team_companion_in_coherency_kills_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("adamant_time_enemies_electrocuted_by_shockmine", {
		description = "loc_achievement_adamant_time_enemies_electrocuted_by_shockmine_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0013",
		stat_name = "adamant_time_enemies_electrocuted_by_shockmine",
		target = 5000,
		title = "loc_achievement_adamant_time_enemies_electrocuted_by_shockmine_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("adamant_enemies_affected_by_buff_drone", {
		description = "loc_achievement_adamant_enemies_affected_by_buff_drone_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0014",
		stat_name = "adamant_enemies_affected_by_buff_drone",
		target = 2500,
		title = "loc_achievement_adamant_enemies_affected_by_buff_drone_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("adamant_time_allies_buffed_by_buff_drone", {
		description = "loc_achievement_adamant_time_allies_buffed_by_buff_drone_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0015",
		stat_name = "adamant_time_allies_buffed_by_buff_drone",
		target = 10000,
		title = "loc_achievement_adamant_time_allies_buffed_by_buff_drone_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("adamant_enemies_killed_during_stance", {
		description = "loc_achievement_adamant_kill_during_stance_desc",
		icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0016",
		stat_name = "adamant_enemies_killed_during_stance",
		target = 250,
		title = "loc_achievement_adamant_kill_during_stance",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			amount = 250,
			talent_name = Localize("loc_talent_adamant_stance_ability_name"),
		},
	})
	achievement_definition_data:add_single_achievement("adamant_enemies_staggered_during_charge", {
		description = "loc_achievement_adamant_stagger_elites_with_bash_desc",
		icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0017",
		stat_name = "adamant_enemies_staggered_during_charge",
		target = 500,
		title = "loc_achievement_adamant_stagger_elites_with_bash",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			amount = 500,
			talent_name = Localize("loc_talent_adamant_charge_ability_name"),
		},
	})
	achievement_definition_data:add_single_achievement("adamant_monsters_staggered_by_whistle_explosion", {
		description = "loc_achievement_adamant_stagger_monster_detonation_desc",
		icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0018",
		stat_name = "adamant_monsters_staggered_by_whistle_explosion",
		target = 50,
		title = "loc_achievement_adamant_stagger_monster_detonation",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			amount = 50,
			talent_name = Localize("loc_talent_ability_detonate"),
		},
	})
	achievement_definition_data:add_single_achievement("adamant_cluster_of_enemies_killed_with_grenade", {
		description = "loc_achievement_adamant_kill_cluster_with_grenade_desc",
		icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0019",
		stat_name = "adamant_cluster_of_enemies_killed_with_grenade",
		target = 50,
		title = "loc_achievement_adamant_kill_cluster_with_grenade",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			amount = 50,
			cluster = 3,
			talent_name = Localize("loc_talent_ability_adamant_grenade_improved"),
		},
	})
	achievement_definition_data:add_single_achievement("adamant_companion_pounced_special_enemies", {
		description = "loc_achievement_adamant_hunt_snipers_desc",
		icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0020",
		stat_name = "adamant_companion_pounced_special_enemies",
		target = 50,
		title = "loc_achievement_adamant_hunt_snipers",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		flags = {},
		loc_variables = {
			amount = 50,
		},
	})
	achievement_definition_data:add_single_achievement("adamant_companion_knocked_away_special_enemies", {
		description = "loc_achievement_adamant_knock_chargers_desc",
		icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0021",
		stat_name = "adamant_companion_knocked_away_special_enemies",
		target = 50,
		title = "loc_achievement_adamant_knock_chargers",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		flags = {},
		loc_variables = {
			amount = 50,
		},
	})
	achievement_definition_data:add_single_achievement("adamant_killed_enemies_pounced_by_companion", {
		description = "loc_achievement_adamant_kill_pounced_enemies_desc",
		icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0022",
		stat_name = "adamant_killed_enemies_pounced_by_companion",
		target = 750,
		title = "loc_achievement_adamant_kill_pounced_enemies",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		flags = {},
		loc_variables = {
			amount = 750,
		},
	})
	achievement_definition_data:add_single_achievement("adamant_killed_electrocuted_enemies", {
		description = "loc_achievement_adamant_kill_electrocuted_desc",
		icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0023",
		stat_name = "adamant_killed_electrocuted_enemies",
		target = 500,
		title = "loc_achievement_adamant_kill_electrocuted",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		flags = {},
		loc_variables = {
			amount = 500,
		},
	})
	achievement_definition_data:add_single_achievement("adamant_saved_by_companion_from_disabling_hound", {
		description = "loc_achievement_adamant_saved_from_dog_desc",
		icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0024",
		title = "loc_achievement_adamant_saved_from_dog",
		type = ACHIEVEMENT_TYPES_LOOKUP.direct_unlock,
		category = category_challenges,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("adamant_pet_companion", {
		description = "loc_achievement_adamant_pet_dog_desc",
		icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0025",
		title = "loc_achievement_adamant_pet_dog",
		type = ACHIEVEMENT_TYPES_LOOKUP.direct_unlock,
		category = category_challenges,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("adamant_blocked_attack_from_unique_enemies", {
		description = "loc_achievement_adamant_block_enemies_desc",
		icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0026",
		stat_name = "adamant_blocked_attack_from_unique_enemies",
		target = 250,
		title = "loc_achievement_adamant_block_enemies",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		flags = {},
		loc_variables = {
			amount = 250,
		},
	})
	achievement_definition_data:add_single_achievement("adamant_killed_enemies_marked_by_execution_order", {
		description = "loc_achievement_adamant_kill_marked_enemies_desc",
		icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0027",
		stat_name = "adamant_killed_enemies_marked_by_execution_order",
		target = 750,
		title = "loc_achievement_adamant_kill_marked_enemies",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			amount = 750,
			talent_name = Localize("loc_talent_adamant_exterminator"),
		},
	})
	achievement_definition_data:add_single_achievement("adamant_melee_kills_with_terminus_warrant", {
		description = "loc_achievement_adamant_kill_with_melee_desc",
		icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0028",
		stat_name = "adamant_melee_kills_with_terminus_warrant",
		target = 2000,
		title = "loc_achievement_adamant_kill_with_melee",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			amount = 2000,
			talent_name = Localize("loc_talent_adamant_bullet_rain"),
		},
	})
	achievement_definition_data:add_single_achievement("adamant_ranged_kills_with_terminus_warrant", {
		description = "loc_achievement_adamant_kill_with_ranged_desc",
		icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0029",
		stat_name = "adamant_ranged_kills_with_terminus_warrant",
		target = 2000,
		title = "loc_achievement_adamant_kill_with_ranged",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			amount = 2000,
			talent_name = Localize("loc_talent_adamant_bullet_rain"),
		},
	})
	achievement_definition_data:add_single_achievement("adamant_time_at_max_forceful_stacks", {
		description = "loc_achievement_adamant_time_in_forceful_desc",
		icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0030",
		stat_name = "adamant_time_at_max_forceful_stacks",
		target = 3500,
		title = "loc_achievement_adamant_time_in_forceful",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			time = 3500,
			talent_name = Localize("loc_talent_adamant_forceful"),
		},
	})
end

return _add_adamant_achievement_definitions
