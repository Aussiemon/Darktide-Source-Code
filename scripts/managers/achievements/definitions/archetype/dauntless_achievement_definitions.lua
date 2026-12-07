-- chunkname: @scripts/managers/achievements/definitions/archetype/dauntless_achievement_definitions.lua

local AchievementFlags = require("scripts/settings/achievements/achievement_flags")
local AchievementTweakData = require("scripts/managers/achievements/achievement_tweak_data")
local AchievementTypes = require("scripts/managers/achievements/achievement_types")
local ArchetypeAchievements = require("scripts/managers/achievements/utility/archetype_achievements")
local ACHIEVEMENT_TYPES_LOOKUP = table.enum(unpack(table.keys(AchievementTypes)))

local function _add_dauntless_achievement_definitions(achievement_definition_data)
	local category_name = "dauntless"
	local category_progression = "dauntless_progression"
	local category_abilities = "dauntless_abilites"
	local category_challenges = "dauntless_challenges"
	local base_achievement_icons = {
		class_group = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0009",
		class_group_legacy = "content/ui/textures/icons/achievements/achievement_icon_0096",
		group_rank_and_difficulty = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0007",
		group_rank_and_difficulty_b = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0008",
		mission_easy_difficulty = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0005",
		mission_medium_difficulty = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0006",
		missions = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0003",
		missions_objective = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0004",
		rank = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0002",
	}
	local legacy_group_class_targets = {
		{
			"dauntless_whip_total_staggers",
			"dauntless_devotion_holy",
		},
		{
			"dauntless_double_tag_taunt",
			"dauntless_win_in_all_game_modes",
			"group_class_dauntless_2_1",
		},
		{
			"dauntless_devotion_burn",
			"dauntless_ability_resource_big_spender",
			"group_class_dauntless_2_2",
		},
	}
	local rework_group_class_targets = {
		{
			"rank_dauntless_2_4",
			"missions_dauntless_2_objective_1",
			"missions_dauntless_2_1",
		},
		{
			"group_class_dauntless_2_1_rework",
			"rank_dauntless_2_5",
			"missions_dauntless_2_objective_2",
			"missions_dauntless_2_2",
		},
		{
			"group_class_dauntless_2_2_rework",
			"rank_dauntless_2_6",
			"missions_dauntless_2_objective_3",
			"missions_dauntless_2_3",
			"dauntless_melee_weapons_mastery",
			"dauntless_ranged_weapons_mastery",
		},
	}

	ArchetypeAchievements.generate_base_archetype_achievements(achievement_definition_data, "dauntless", category_name, category_progression, category_abilities, base_achievement_icons, legacy_group_class_targets, rework_group_class_targets)
	achievement_definition_data:add_single_achievement("dauntless_keystone_spell_slinger", {
		description = "loc_achievement_dauntless_keystone_spell_slinger_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0010",
		target = 2,
		title = "loc_achievement_dauntless_keystone_spell_slinger_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		stats = {
			dauntless_spell_slinger_primary = {
				increasing = true,
				target = 70,
			},
			dauntless_spell_slinger_secondary = {
				increasing = true,
				target = 30,
			},
		},
		category = category_abilities,
		flags = {},
		loc_variables = {
			primary_target = 70,
			secondary_target = 30,
			keystone = Localize("loc_dauntless_keystone_spell_slinger_name"),
		},
	})
	achievement_definition_data:add_single_achievement("dauntless_keystone_radiance", {
		description = "loc_achievement_dauntless_keystone_radiance_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0011",
		stat_name = "dauntless_keystone_radiance_activated",
		target = 100,
		title = "loc_achievement_dauntless_keystone_radiance_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			keystone = Localize("loc_dauntless_keystone_radiance_name"),
		},
	})
	achievement_definition_data:add_single_achievement("dauntless_keystone_auto_chastise", {
		description = "loc_achievement_dauntless_keystone_magic_shield_description_02",
		icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0012",
		stat_name = "dauntless_keystone_auto_chastise_time_spent",
		target = 1000,
		title = "loc_achievement_dauntless_keystone_magic_shield_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			keystone = Localize("loc_dauntless_keystone_magic_shield_name"),
		},
	})
	achievement_definition_data:add_single_achievement("dauntless_melee_weapons_mastery", {
		description = "loc_achievement_weapons_mastery_group_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0013",
		target = 4,
		title = "loc_achievement_dauntless_melee_weapons_mastery_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		stats = {
			mastery_track_reached_20_combatsword_p4 = {
				increasing = true,
				target = 1,
			},
			mastery_track_reached_20_combatsword_shield_p1 = {
				increasing = true,
				target = 1,
			},
			mastery_track_reached_20_maul_2h_p1 = {
				increasing = true,
				target = 1,
			},
			mastery_track_reached_20_chainsword_2h_p2 = {
				increasing = true,
				target = 1,
			},
		},
		category = category_challenges,
		flags = {
			AchievementFlags.use_checkboxes,
		},
	})
	achievement_definition_data:add_single_achievement("dauntless_ranged_weapons_mastery", {
		description = "loc_achievement_weapons_mastery_group_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0014",
		target = 2,
		title = "loc_achievement_dauntless_ranged_weapons_mastery_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		stats = {
			mastery_track_reached_20_crossbow_p1 = {
				increasing = true,
				target = 1,
			},
			mastery_track_reached_20_flamer_pistol_p1 = {
				increasing = true,
				target = 1,
			},
		},
		category = category_challenges,
		flags = {
			AchievementFlags.use_checkboxes,
		},
	})
	ArchetypeAchievements.generate_main_talent_stats(achievement_definition_data, "dauntless", category_challenges, "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0015")
	ArchetypeAchievements.generate_game_mode_stats(achievement_definition_data, "dauntless", category_challenges, "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0016")
	achievement_definition_data:add_single_achievement("dauntless_whip_total_staggers", {
		description = "loc_achievement_dauntless_whip_total_staggers_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0017",
		stat_name = "dauntless_whip_total_staggers",
		target = 750,
		title = "loc_achievement_dauntless_whip_total_staggers_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("dauntless_banner_total_toughness_replenished", {
		description = "loc_achievement_dauntless_banner_total_toughness_replenished_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0018",
		stat_name = "dauntless_banner_total_toughness_replenished",
		target = 8000,
		title = "loc_achievement_dauntless_banner_total_toughness_replenished_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("dauntless_prayer_protect_allies", {
		description = "loc_achievement_dauntless_prayer_protect_allies_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0019",
		stat_name = "dauntless_prayer_protect_allies",
		target = 300,
		title = "loc_achievement_dauntless_prayer_protect_allies_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("dauntless_buff_drone_total_buffs_applied", {
		description = "loc_achievement_dauntless_buff_drone_total_buffs_applied_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0020",
		stat_name = "dauntless_buff_drone_total_buffs_applied",
		target = 80,
		title = "loc_achievement_dauntless_buff_drone_total_buffs_applied_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("dauntless_syringe_total_heal", {
		description = "loc_achievement_dauntless_syringe_total_heal_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0021",
		stat_name = "dauntless_syringe_total_heal",
		target = 1500,
		title = "loc_achievement_dauntless_syringe_total_heal_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("dauntless_holy_grenade_extinguish_fire", {
		description = "loc_achievement_dauntless_holy_grenade_extinguish_fire_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0022",
		stat_name = "dauntless_holy_grenade_extinguish_fire",
		target = 1,
		title = "loc_achievement_dauntless_holy_grenade_extinguish_fire_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("dauntless_devotion_aura", {
		description = "loc_achievement_dauntless_devotion_aura_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0023",
		stat_name = "dauntless_aura_restored_team_health",
		target = 7500,
		title = "loc_achievement_dauntless_devotion_aura_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			aura_name = Localize("loc_dauntless_aura_base_name"),
		},
	})
	achievement_definition_data:add_single_achievement("dauntless_devotion_burn", {
		description = "loc_achievement_dauntless_devotion_burn_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0024",
		stat_name = "dauntless_devotion_burn_enemies",
		target = 2500,
		title = "loc_achievement_dauntless_devotion_burn_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("dauntless_devotion_holy", {
		description = "loc_achievement_dauntless_devotion_holy_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0025",
		stat_name = "dauntless_devotion_apply_holy",
		target = 2500,
		title = "loc_achievement_dauntless_devotion_holy_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			holy = Localize("loc_term_glossary_dauntless_holy_debuff"),
		},
	})
	achievement_definition_data:add_single_achievement("dauntless_double_tag_taunt", {
		description = "loc_achievement_dauntless_double_tag_taunt_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0027",
		stat_name = "dauntless_double_tag_taunt",
		target = 100,
		title = "loc_achievement_dauntless_double_tag_taunt_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
		loc_variables = {
			double_tag_talent = Localize("loc_dauntless_passive_double_tag_taunt_name"),
		},
	})
	achievement_definition_data:add_single_achievement("dauntless_ability_resource_regen", {
		description = "loc_achievement_dauntless_ability_resource_regen_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0029",
		stat_name = "dauntless_ability_resource_regen",
		target = 37500,
		title = "loc_achievement_dauntless_ability_resource_regen_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("dauntless_ability_resource_big_spender", {
		description = "loc_achievement_dauntless_ability_resource_big_spender_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0030",
		stat_name = "dauntless_ability_resource_big_spender",
		title = "loc_achievement_dauntless_ability_resource_big_spender_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		target = AchievementTweakData.dauntless_ability_resource_big_spender.target,
		category = category_abilities,
		flags = {},
		loc_variables = {
			max_faith_cost = AchievementTweakData.dauntless_ability_resource_big_spender.max_faith_cost,
		},
	})
	achievement_definition_data:add_single_achievement("dauntless_ability_resource_small_spender", {
		description = "loc_achievement_dauntless_ability_resource_small_spender_description",
		icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0031",
		stat_name = "dauntless_ability_resource_small_spender",
		target = 45000,
		title = "loc_achievement_dauntless_ability_resource_small_spender_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_abilities,
		flags = {},
	})
end

return _add_dauntless_achievement_definitions
