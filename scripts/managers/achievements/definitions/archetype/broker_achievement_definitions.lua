-- chunkname: @scripts/managers/achievements/definitions/archetype/broker_achievement_definitions.lua

local AchievementTweakData = require("scripts/managers/achievements/achievement_tweak_data")
local AchievementTypes = require("scripts/managers/achievements/achievement_types")
local ArchetypeAchievements = require("scripts/managers/achievements/utility/archetype_achievements")
local ACHIEVEMENT_TYPES_LOOKUP = table.enum(unpack(table.keys(AchievementTypes)))

local function _add_broker_achievement_definitions(achievement_definition_data)
	local category_name = "broker"
	local category_progression = "broker_progression"
	local category_abilities = "broker_abilites"
	local category_challenges = "broker_challenges"
	local base_achievement_icons = {
		class_group = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0009",
		class_group_legacy = "content/ui/textures/icons/achievements/achievement_icon_0096",
		group_rank_and_difficulty = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0007",
		group_rank_and_difficulty_b = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0008",
		mission_easy_difficulty = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0005",
		mission_medium_difficulty = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0006",
		missions = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0003",
		missions_objective = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0004",
		rank = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0002",
	}
	local legacy_group_class_targets = {
		{
			"broker_enemies_hit_by_flash_grenade_1",
			"broker_enemies_killed_with_focus_mode",
		},
		{
			"group_class_broker_2_1",
			"broker_stimm_durability_potency",
			"broker_gunslinger_aura",
		},
		{
			"group_class_broker_2_2",
			"broker_gunslinger_keystone_a",
			"broker_deal_damage_in_punk_rage",
		},
	}
	local rework_group_class_targets = {
		{
			"rank_broker_2_4",
			"missions_broker_2_objective_1",
			"missions_broker_2_1",
			"broker_gunslinger_aura",
			"broker_enemies_affected_by_chem_bomb_1",
		},
		{
			"group_class_broker_2_1_rework",
			"rank_broker_2_5",
			"missions_broker_2_objective_2",
			"missions_broker_2_2",
			"broker_stimm_apply_toxin",
			"broker_stimm_hit_weakspots",
		},
		{
			"group_class_broker_2_2_rework",
			"rank_broker_2_6",
			"missions_broker_2_objective_3",
			"missions_broker_2_3",
			"broker_enemies_killed_by_missile_launcher_2",
			"broker_enemies_affected_by_chem_bomb_2",
		},
	}

	ArchetypeAchievements.generate_base_archetype_achievements(achievement_definition_data, "broker", category_name, category_progression, category_abilities, base_achievement_icons, legacy_group_class_targets, rework_group_class_targets)
	achievement_definition_data:add_single_achievement("broker_gunslinger_aura", {
		description = "loc_achievement_broker_gunslinger_aura_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0010",
		stat_name = "broker_ammo_shared_through_aura",
		target = 3500,
		title = "loc_achievement_broker_gunslinger_aura_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		loc_variables = {
			target = 3500,
			aura_name = Localize("loc_talent_broker_aura_gunslinger"),
		},
		flags = {},
	})
	achievement_definition_data:add_single_achievement("broker_ruffian_aura", {
		description = "loc_achievement_broker_ruffian_aura_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0011",
		stat_name = "broker_enemies_killed_ruffian_aura",
		target = 5000,
		title = "loc_achievement_broker_ruffian_aura_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		loc_variables = {
			target = 5000,
			aura_name = Localize("loc_talent_broker_aura_ruffian"),
		},
		flags = {},
	})
	achievement_definition_data:add_single_achievement("broker_anarchist_aura", {
		description = "loc_achievement_broker_anarchist_aura_alt_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0012",
		stat_name = "broker_critical_hits_with_anarchist_aura",
		target = 1200,
		title = "loc_achievement_broker_anarchist_aura_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		loc_variables = {
			target = 1200,
			aura_name = Localize("loc_talent_broker_aura_anarchist"),
		},
		flags = {},
	})
	achievement_definition_data:add_single_achievement("broker_enemies_hit_by_flash_grenade_1", {
		description = "loc_achievement_broker_enemies_hit_by_flash_grenade_description",
		family_index = 1,
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0013",
		stat_name = "broker_enemies_staggered_by_flash_grenade",
		target = 50,
		title = "loc_achievement_broker_enemies_hit_by_flash_grenade_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			enemy_count = 3,
			target = 50,
			flash_grenade = Localize("loc_talent_broker_blitz_flash_grenade"),
		},
	})
	achievement_definition_data:add_single_achievement("broker_enemies_hit_by_flash_grenade_2", {
		description = "loc_achievement_broker_enemies_hit_by_flash_grenade_description",
		family_index = 2,
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0013",
		stat_name = "broker_enemies_staggered_by_flash_grenade",
		target = 100,
		title = "loc_achievement_broker_enemies_hit_by_flash_grenade_2_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			enemy_count = 3,
			target = 100,
			flash_grenade = Localize("loc_talent_broker_blitz_flash_grenade"),
		},
	})
	achievement_definition_data:add_single_achievement("broker_enemies_killed_by_missile_launcher_1", {
		description = "loc_achievement_broker_enemies_killed_by_missile_launcher_description",
		family_index = 1,
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0014",
		stat_name = "broker_enemies_killed_by_missile_launcher",
		target = 45,
		title = "loc_achievement_broker_enemies_killed_by_missile_launcher_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			target = 45,
			missile_launcher = Localize("loc_talent_broker_blitz_missile_launcher"),
		},
	})
	achievement_definition_data:add_single_achievement("broker_enemies_killed_by_missile_launcher_2", {
		description = "loc_achievement_broker_enemies_killed_by_missile_launcher_description",
		family_index = 2,
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0014",
		stat_name = "broker_enemies_killed_by_missile_launcher",
		target = 90,
		title = "loc_achievement_broker_enemies_killed_by_missile_launcher_2_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			target = 90,
			missile_launcher = Localize("loc_talent_broker_blitz_missile_launcher"),
		},
	})
	achievement_definition_data:add_single_achievement("broker_enemies_affected_by_chem_bomb_1", {
		description = "loc_achievement_broker_enemies_affected_by_chem_bomb_description",
		family_index = 1,
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0015",
		stat_name = "broker_enemies_affected_by_chem_bomb",
		target = 400,
		title = "loc_achievement_broker_enemies_affected_by_chem_bomb_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			target = 400,
			chem_bomb = Localize("loc_talent_broker_blitz_tox_grenade"),
		},
	})
	achievement_definition_data:add_single_achievement("broker_enemies_affected_by_chem_bomb_2", {
		description = "loc_achievement_broker_enemies_affected_by_chem_bomb_description",
		family_index = 2,
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0015",
		stat_name = "broker_enemies_affected_by_chem_bomb",
		target = 800,
		title = "loc_achievement_broker_enemies_affected_by_chem_bomb_2_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			target = 800,
			chem_bomb = Localize("loc_talent_broker_blitz_tox_grenade"),
		},
	})
	achievement_definition_data:add_single_achievement("broker_enemies_killed_with_focus_mode", {
		description = "loc_achievement_broker_enemies_killed_with_focus_mode_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0016",
		stat_name = "broker_enemies_killed_with_focus_mode",
		target = 1000,
		title = "loc_achievement_broker_enemies_killed_with_focus_mode_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		loc_variables = {
			target = 1000,
			focus_mode = Localize("loc_talent_broker_ability_focus"),
		},
		flags = {},
	})
	achievement_definition_data:add_single_achievement("broker_attacks_dodged_in_focus_mode", {
		description = "loc_achievement_broker_attacks_dodged_in_focus_mode_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0017",
		stat_name = "broker_attacks_dodged_in_focus_mode",
		target = 750,
		title = "loc_achievement_broker_attacks_dodged_in_focus_mode_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		loc_variables = {
			target = 750,
			focus_mode = Localize("loc_talent_broker_ability_focus"),
		},
		flags = {},
	})
	achievement_definition_data:add_single_achievement("broker_deal_damage_in_punk_rage", {
		description = "loc_achievement_broker_deal_damage_in_punk_rage_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0018",
		stat_name = "broker_deal_damage_in_punk_rage",
		target = 60000,
		title = "loc_achievement_broker_deal_damage_in_punk_rage_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		loc_variables = {
			target = 60000,
			punk_rage = Localize("loc_talent_broker_ability_punk_rage"),
		},
		flags = {},
	})
	achievement_definition_data:add_single_achievement("broker_stay_in_punk_rage", {
		description = "loc_achievement_broker_stay_in_punk_rage_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0019",
		stat_name = "broker_time_stay_in_punk_rage",
		target = 900,
		title = "loc_achievement_broker_stay_in_punk_rage_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		loc_variables = {
			target = 900,
			punk_rage = Localize("loc_talent_broker_ability_punk_rage"),
		},
		flags = {},
	})
	achievement_definition_data:add_single_achievement("broker_deploy_stimm_field", {
		description = "loc_achievement_broker_deploy_stimm_field_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0020",
		stat_name = "broker_deploy_stimm_field",
		target = 45,
		title = "loc_achievement_broker_deploy_stimm_field_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		loc_variables = {
			target = 45,
			stimm_field = Localize("loc_talent_broker_ability_stimm_field"),
		},
		flags = {},
	})
	achievement_definition_data:add_single_achievement("broker_buff_allies_chem_field", {
		description = "loc_achievement_broker_buff_allies_chem_field_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0021",
		stat_name = "broker_time_buff_allies_chem_field",
		target = 2400,
		title = "loc_achievement_broker_buff_allies_chem_field_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		loc_variables = {
			target = 2400,
			stimm_field = Localize("loc_talent_broker_ability_stimm_field"),
		},
		flags = {},
	})
	achievement_definition_data:add_single_achievement("broker_gunslinger_keystone_a", {
		description = "loc_achievement_broker_gunslinger_keystone_a_description",
		family_index = 1,
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0022",
		stat_name = "broker_stacks_gained_of_vulture_keystone",
		target = 150,
		title = "loc_achievement_broker_gunslinger_keystone_a_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			target = 150,
			talent_name = Localize("loc_talent_broker_keystone_vultures_mark_on_kill"),
		},
	})
	achievement_definition_data:add_single_achievement("broker_gunslinger_keystone_b", {
		description = "loc_achievement_broker_gunslinger_keystone_b_description",
		family_index = 2,
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0022",
		stat_name = "broker_stacks_gained_of_vulture_keystone",
		target = 300,
		title = "loc_achievement_broker_gunslinger_keystone_b_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			target = 300,
			talent_name = Localize("loc_talent_broker_keystone_vultures_mark_on_kill"),
		},
	})
	achievement_definition_data:add_single_achievement("broker_ruffian_keystone_a", {
		description = "loc_achievement_broker_ruffian_keystone_a_description",
		family_index = 1,
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0023",
		stat_name = "broker_times_activated_max_stacks_of_adrenaline_keystone",
		target = 80,
		title = "loc_achievement_broker_ruffian_keystone_a_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			target = 80,
			talent_name = Localize("loc_talent_broker_keystone_adrenaline_junkie"),
		},
	})
	achievement_definition_data:add_single_achievement("broker_ruffian_keystone_b", {
		description = "loc_achievement_broker_ruffian_keystone_b_description",
		family_index = 2,
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0023",
		stat_name = "broker_times_activated_max_stacks_of_adrenaline_keystone",
		target = 160,
		title = "loc_achievement_broker_ruffian_keystone_b_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			target = 160,
			talent_name = Localize("loc_talent_broker_keystone_adrenaline_junkie"),
		},
	})
	achievement_definition_data:add_single_achievement("broker_anarchist_keystone_a", {
		description = "loc_achievement_broker_anarchist_keystone_a_description",
		family_index = 1,
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0024",
		stat_name = "broker_time_spent_max_stacks_chemical_dependency",
		target = 1000,
		title = "loc_achievement_broker_anarchist_keystone_a_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			target = 1000,
			talent_name = Localize("loc_talent_broker_keystone_chemical_dependency"),
		},
	})
	achievement_definition_data:add_single_achievement("broker_anarchist_keystone_b", {
		description = "loc_achievement_broker_anarchist_keystone_b_description",
		family_index = 2,
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0024",
		stat_name = "broker_time_spent_max_stacks_chemical_dependency",
		target = 2000,
		title = "loc_achievement_broker_anarchist_keystone_b_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		flags = {},
		loc_variables = {
			target = 2000,
			talent_name = Localize("loc_talent_broker_keystone_chemical_dependency"),
		},
	})
	achievement_definition_data:add_single_achievement("broker_stimm_celerity_potency", {
		description = "loc_achievement_broker_stimm_celerity_potency_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0025",
		stat_name = "broker_stimm_attack_speed_gained_from_stimm",
		target = 3000,
		title = "loc_achievement_broker_stimm_celerity_potency_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		loc_variables = {
			target = 3000,
			viscosity_target = AchievementTweakData.broker_stimm_celerity_potency.min_potency * 100,
			viscosity_name = Localize("loc_stimm_lab_viscosity"),
			broker_stimm = Localize("loc_talent_broker_stimm"),
		},
		flags = {},
	})
	achievement_definition_data:add_single_achievement("broker_stimm_hit_weakspots", {
		description = "loc_achievement_broker_stimm_hit_weakspots_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0026",
		stat_name = "broker_stimm_hit_weakspots",
		target = 2000,
		title = "loc_achievement_broker_stimm_hit_weakspots_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		loc_variables = {
			target = 2000,
			broker_stimm = Localize("loc_talent_broker_stimm"),
		},
		flags = {},
	})
	achievement_definition_data:add_single_achievement("broker_stimm_combat_potency", {
		description = "loc_achievement_broker_stimm_combat_potency_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0027",
		stat_name = "broker_stimm_powerl_level_gained_from_stimm",
		target = 2000,
		title = "loc_achievement_broker_stimm_combat_potency_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		loc_variables = {
			target = 2000,
			viscosity_target = AchievementTweakData.broker_stimm_combat_potency.min_potency * 100,
			viscosity_name = Localize("loc_stimm_lab_viscosity"),
			broker_stimm = Localize("loc_talent_broker_stimm"),
		},
		flags = {},
	})
	achievement_definition_data:add_single_achievement("broker_stimm_heavy_attack_kills", {
		description = "loc_achievement_broker_stimm_heavy_attack_kills_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0028",
		stat_name = "broker_stimm_heavy_attack_kills",
		target = 650,
		title = "loc_achievement_broker_stimm_heavy_attack_kills_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		loc_variables = {
			target = 650,
			broker_stimm = Localize("loc_talent_broker_stimm"),
		},
		flags = {},
	})
	achievement_definition_data:add_single_achievement("broker_stimm_durability_potency", {
		description = "loc_achievement_broker_stimm_durability_potency_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0029",
		stat_name = "broker_stimm_toughness_restored_from_stimm",
		target = 1500,
		title = "loc_achievement_broker_stimm_durability_potency_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		loc_variables = {
			target = 1500,
			viscosity_target = AchievementTweakData.broker_stimm_combat_potency.min_potency * 100,
			viscosity_name = Localize("loc_stimm_lab_viscosity"),
			broker_stimm = Localize("loc_talent_broker_stimm"),
		},
		flags = {},
	})
	achievement_definition_data:add_single_achievement("broker_stimm_apply_toxin", {
		description = "loc_achievement_broker_stimm_apply_toxin_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0030",
		stat_name = "broker_stimm_apply_toxin",
		target = 1500,
		title = "loc_achievement_broker_stimm_apply_toxin_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_challenges,
		loc_variables = {
			target = 1500,
			broker_stimm = Localize("loc_talent_broker_stimm"),
		},
		flags = {},
	})
end

return _add_broker_achievement_definitions
