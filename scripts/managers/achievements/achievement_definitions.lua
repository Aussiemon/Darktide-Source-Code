-- chunkname: @scripts/managers/achievements/achievement_definitions.lua

local AchievementBreedGroups = require("scripts/settings/achievements/achievement_breed_groups")
local AchievementClassGroups = require("scripts/settings/achievements/achievement_class_groups")
local AchievementFlags = require("scripts/settings/achievements/achievement_flags")
local AchievementMissionGroups = require("scripts/settings/achievements/achievement_mission_groups")
local AchievementTweakData = require("scripts/managers/achievements/achievement_tweak_data")
local AchievementTypes = require("scripts/managers/achievements/achievement_types")
local AchievementWeaponGroups = require("scripts/settings/achievements/achievement_weapon_groups")
local MissionBuffsAllowed = require("scripts/managers/mission_buffs/mission_buffs_allowed_buffs")
local MissionTypes = require("scripts/settings/mission/mission_types")
local PsnPlatformAchievements = require("scripts/settings/achievements/psn_platform_achievements")
local SteamPlatformAchievements = require("scripts/settings/achievements/steam_platform_achievements")
local XboxLivePlatformAchievements = require("scripts/settings/achievements/xbox_live_platform_achievements")
local AchievementTypesLookup = table.enum(unpack(table.keys(AchievementTypes)))

local function _sort_adventure_missions()
	local sorted_list = {}

	for _, mission_type in pairs(MissionTypes) do
		local i = mission_type.index

		if i then
			sorted_list[i] = mission_type
		end
	end

	return sorted_list
end

local adventure_mission_types = _sort_adventure_missions()
local path = "content/ui/textures/icons/achievements/"
local _achievement_count = 0
local _achievement_data = {}
local achievement_definitions = setmetatable({}, {
	__index = function (_, key)
		return _achievement_data[key]
	end,
	__newindex = function (_, key, value)
		_achievement_count, _achievement_data[key] = _achievement_count + 1, value
		value.index, value.id = _achievement_count, key
	end,
})

local function string_replacement(pattern, index, config)
	return string.gsub(pattern, "{([%a%d_]*):*([%a%d%.%%]*)}", function (config_key, format)
		local value = config_key == "index" and index or config[config_key]

		return string.format(format or "%s", value)
	end)
end

local function _override_with_index(index, config)
	return index
end

local function _override_with_config(key)
	return function (index, config)
		local value = config[key]

		return value
	end
end

local function _override_with_value(value)
	return function ()
		return value
	end
end

local function _apply_overrides(index, definition, overrides, config)
	for key, override in pairs(overrides) do
		local override_type = type(override)

		if override_type == "function" then
			definition[key] = override(index, config, definition, key)
		elseif override_type == "string" then
			definition[key] = string_replacement(override, index, config)
		elseif override_type == "table" then
			definition[key] = definition[key] or {}

			_apply_overrides(index, definition[key], override, config)
		end
	end
end

local function family(base, overrides, configs)
	local prev_id

	for index, config in ipairs(configs) do
		local definition = table.clone(base)

		_apply_overrides(index, definition, overrides, config)

		definition.family_index = index
		definition.loc_title_variables = definition.loc_title_variables or {}
		definition.loc_title_variables.tier = definition.loc_title_variables.tier or index

		local id = definition.id

		if prev_id then
			definition.previous = prev_id
			achievement_definitions[prev_id].next = id
		end

		prev_id = id
		achievement_definitions[id] = definition
	end
end

local function old_numeric_target_family(id_pattern, base, targets)
	local configs = {}

	for i = 1, #targets do
		configs[i] = {
			target = targets[i],
		}
	end

	return family(base, {
		id = id_pattern,
		title = "loc_achievement_" .. id_pattern .. "_name",
		target = function (index, config)
			return config.target
		end,
	}, configs)
end

local function _generate_tier_localization()
	return function (index, config, definition, key)
		local loc_variables = definition[key]

		loc_variables = loc_variables or {}
		loc_variables.tier = tostring(index)

		return loc_variables
	end
end

local function tiered_target_family(id_pattern, base, targets)
	local configs = {}

	for i = 1, #targets do
		configs[i] = {
			target = targets[i],
		}
	end

	return family(base, {
		id = id_pattern,
		loc_title_variables = {
			tier = function (index, config)
				return index
			end,
		},
		target = function (index, config)
			return config.target
		end,
	}, configs)
end

local function target_family(id_pattern, base, targets)
	local configs = {}

	for i = 1, #targets do
		configs[i] = {
			target = targets[i],
		}
	end

	return family(base, {
		id = id_pattern,
		target = function (index, config)
			return config.target
		end,
	}, configs)
end

do
	local rank_targets = {
		5,
		10,
		15,
		20,
		25,
		30,
	}
	local generic_mission_targets = {
		5,
		25,
		50,
		75,
		100,
	}

	local function _generate_mission_difficulties(archetype_name)
		return function (index, config)
			local difficulty = config.difficulty
			local stats = {}

			for i = 1, #adventure_mission_types do
				local mission_type = adventure_mission_types[i]
				local stat_name = string.format("mission_type_%s_max_difficulty_%s", mission_type.index, archetype_name)

				stats[stat_name] = {
					increasing = true,
					target = difficulty,
				}
			end

			return stats
		end
	end

	local function _generate_mission_difficulties_sorting(archetype_name)
		return function (index, config)
			local stats_sorting = {}

			for i = 1, #adventure_mission_types do
				local mission_type = adventure_mission_types[i]
				local stat_name = string.format("mission_type_%s_max_difficulty_%s", mission_type.index, archetype_name)

				stats_sorting[#stats_sorting + 1] = stat_name
			end

			return stats_sorting
		end
	end

	local function _generate_base_archetype_penances(archetype_name, archetype_category_name, category_progression, category_abilities, achievement_icons, legacy_group_class_targets, group_class_targets)
		tiered_target_family(string.format("rank_%s_2", archetype_name) .. "_{index:%d}", {
			type = AchievementTypesLookup.increasing_stat,
			title = string.format("loc_achievement_rank_%s_2_x_name", archetype_name),
			description = string.format("loc_achievement_rank_%s_2_x_description", archetype_name),
			icon = achievement_icons.rank,
			stat_name = string.format("max_rank_%s", archetype_name),
			category = category_progression,
			flags = {},
		}, rank_targets)
		tiered_target_family(string.format("missions_%s_2", archetype_name) .. "_{index:%d}", {
			type = AchievementTypesLookup.increasing_stat,
			title = string.format("loc_achievement_missions_%s_2_x_name", archetype_name),
			description = string.format("loc_achievement_missions_%s_2_x_description", archetype_name),
			icon = achievement_icons.missions,
			stat_name = string.format("missions_%s_2", archetype_name),
			category = category_progression,
			flags = {},
		}, generic_mission_targets)
		family({
			type = AchievementTypesLookup.multi_stat,
			icon = achievement_icons.missions_objective,
			category = category_progression,
			target = #adventure_mission_types,
			flags = {
				AchievementFlags.use_checkboxes,
			},
		}, {
			id = string.format("missions_%s_2_objective", archetype_name) .. "_{index:%d}",
			title = string.format("loc_achievement_missions_%s_2_objective", archetype_name) .. "_{index:%d}_name",
			description = string.format("loc_achievement_missions_%s_2_objective", archetype_name) .. "_{index:%d}_description",
			stats = _generate_mission_difficulties(archetype_name),
			stats_sorting = _generate_mission_difficulties_sorting(archetype_name),
		}, {
			{
				difficulty = 1,
			},
			{
				difficulty = 3,
			},
			{
				difficulty = 4,
			},
		})
		family({
			target = 1,
			title = "loc_achievement_complete_missions_easy_difficulty_x_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = achievement_icons.mission_easy_difficulty,
			category = category_progression,
			flags = {
				AchievementFlags.hide_progress,
			},
		}, {
			description = "loc_achievement_complete_missions_difficulty_{index:%d}_description",
			id = string.format("missions_%s_2_easy_difficulty", archetype_name) .. "_{index:%d}",
			stat_name = string.format("missions_%s_2_difficulty", archetype_name) .. "_{index:%d}",
			loc_title_variables = _generate_tier_localization(),
		}, {
			{},
			{},
			{},
			{},
			{},
		})
		family({
			target = 5,
			title = "loc_achievement_complete_missions_medium_difficulty_x_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = achievement_icons.mission_medium_difficulty,
			category = category_progression,
			flags = {},
		}, {
			description = "loc_achievement_complete_missions_difficulty_{index:%d}_description",
			id = string.format("missions_%s_2_medium_difficulty", archetype_name) .. "_{index:%d}",
			stat_name = string.format("missions_%s_2_difficulty", archetype_name) .. "_{index:%d}",
			loc_title_variables = _generate_tier_localization(),
		}, {
			{},
			{},
			{},
			{},
			{},
		})
		family({
			target = 2,
			type = AchievementTypesLookup.meta,
			description = string.format("loc_achievement_group_%s_2_description", archetype_name),
			icon = achievement_icons.group_rank_and_difficulty,
			category = category_progression,
			flags = {},
		}, {
			title = "loc_achievement_group_rank_{rank:%d}_difficulty_{difficulty:%d}_name",
			id = "group_" .. archetype_name .. "_2_rank_{rank:%d}_difficulty_{difficulty:%d}",
			achievements = function (index, config, definition, key)
				return table.set({
					string.format("rank_%s_2_%d", archetype_name, config.rank),
					string.format("missions_%s_2_easy_difficulty_%d", archetype_name, config.difficulty),
				})
			end,
		}, {
			{
				difficulty = 1,
				rank = 1,
			},
			{
				difficulty = 2,
				rank = 2,
			},
		})
		family({
			target = 2,
			type = AchievementTypesLookup.meta,
			description = string.format("loc_achievement_group_%s_2_description", archetype_name),
			icon = achievement_icons.group_rank_and_difficulty_b,
			category = category_progression,
			flags = {},
		}, {
			title = "loc_achievement_group_rank_{rank:%d}_difficulty_{difficulty:%d}_name",
			id = "group_" .. archetype_name .. "_2_rank_{rank:%d}_difficulty_{difficulty:%d}",
			achievements = function (index, config, definition, key)
				return table.set({
					string.format("rank_%s_2_%d", archetype_name, config.rank),
					string.format("missions_%s_2_easy_difficulty_%d", archetype_name, config.difficulty),
				})
			end,
		}, {
			{
				difficulty = 3,
				rank = 4,
			},
			{
				difficulty = 4,
				rank = 5,
			},
		})

		if legacy_group_class_targets then
			family({
				title = "loc_achievement_group_class_challenges_x_name",
				type = AchievementTypesLookup.meta,
				description = string.format("loc_achievement_group_%s_2_description", archetype_name),
				icon = achievement_icons.class_group_legacy,
				category = category_progression,
				flags = {},
			}, {
				id = string.format("group_class_%s_2", archetype_name) .. "_{index:%d}",
				target = function (self, config)
					return #config
				end,
				achievements = function (self, config)
					return table.set(config)
				end,
				loc_title_variables = _generate_tier_localization(),
			}, legacy_group_class_targets)
		end

		if group_class_targets then
			family({
				type = AchievementTypesLookup.meta,
				description = string.format("loc_achievement_group_%s_2_description", archetype_name),
				icon = achievement_icons.class_group,
				category = category_progression,
				flags = {},
			}, {
				id = string.format("group_class_%s_2", archetype_name) .. "_{index:%d}_rework",
				title = string.format("loc_achievement_group_class_%s_2", archetype_name) .. "_{index:%d}_name",
				target = function (self, config)
					return #config
				end,
				achievements = function (self, config)
					return table.set(config)
				end,
			}, group_class_targets)
		end
	end

	do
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

		_generate_base_archetype_penances("veteran", category_name, category_progression, category_abilities, base_achievement_icons, legacy_group_class_targets)

		achievement_definitions.veteran_2_easy_1 = {
			description = "loc_achievement_veteran_2_easy_1_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_03",
			stat_name = "veteran_2_weakspot_kills",
			target = 350,
			title = "loc_achievement_veteran_2_easy_1_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			flags = {},
		}
		achievement_definitions.veteran_2_easy_2 = {
			description = "loc_achievement_veteran_2_easy_2_fix_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_04",
			stat_name = "veteran_2_ammo_given",
			target = 5000,
			title = "loc_achievement_veteran_2_easy_2_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.veteran_infiltrate_supress = {
			description = "loc_achievement_veteran_infiltrate_supress_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_18",
			stat_name = "veteran_infiltrate_stagger",
			target = 750,
			title = "loc_achievement_veteran_infiltrate_supress_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.veteran_voice_of_command_toughness_given = {
			description = "loc_achievement_veteran_voice_of_command_toughness_given_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_17",
			stat_name = "veteran_voice_of_command_toughness_given",
			target = 7500,
			title = "loc_achievement_veteran_voice_of_command_toughness_given_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.veteran_enemies_killed_with_max_focus_fire = {
			description = "loc_achievement_veteran_enemies_killed_with_max_focus_fire_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_19",
			stat_name = "kills_during_max_focus_fire_stack",
			target = 2500,
			title = "loc_achievement_veteran_enemies_killed_with_max_focus_fire_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.veteran_krak_grenade_kills = {
			description = "loc_achievement_veteran_krak_grenade_kills_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_13",
			stat_name = "veteran_krak_grenade_kills",
			target = 500,
			title = "loc_achievement_veteran_krak_grenade_kills_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.veteran_smoke_grenade_engulfed = {
			description = "loc_achievement_veteran_smoke_grenade_engulfed_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_14",
			stat_name = "veteran_smoke_grenade_engulfed",
			target = 2000,
			title = "loc_achievement_veteran_smoke_grenade_engulfed_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.veteran_kills_with_improved_tag = {
			description = "loc_achievement_veteran_kills_with_improved_tag_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_20",
			stat_name = "veteran_kills_with_improved_tag",
			target = 500,
			title = "loc_achievement_veteran_kills_with_improved_tag_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.veteran_weapon_switch_passive_keystone_kills = {
			description = "loc_achievement_veteran_weapon_switch_passive_keystone_kills_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_21",
			stat_name = "veteran_weapon_switch_passive_keystone_kills",
			target = 250,
			title = "loc_achievement_veteran_weapon_switch_passive_keystone_kills_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.veteran_team_damage_aura_amplified = {
			description = "loc_achievement_veteran_team_damage_amplified_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_15",
			stat_name = "veteran_team_damage_amplified",
			target = 7500,
			title = "loc_achievement_veteran_team_damage_amplified_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.veteran_team_movement_aura_amplified = {
			description = "loc_achievement_veteran_team_movement_amplifed_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_16",
			stat_name = "veteran_team_movement_amplifed",
			target = 10000,
			title = "loc_achievement_veteran_team_movement_amplifed_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.veteran_2_medium_1 = {
			description = "loc_achievement_veteran_2_medium_1_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_05",
			stat_name = "veteran_2_kill_volley_fire_target_malice",
			target = 150,
			title = "loc_achievement_veteran_2_medium_1_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.veteran_2_medium_2 = {
			description = "loc_achievement_veteran_2_medium_2_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_06",
			stat_name = "veteran_2_long_range_kills",
			target = 100,
			title = "loc_achievement_veteran_2_medium_2_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			flags = {},
			loc_variables = {
				distance = 30,
			},
		}
		achievement_definitions.veteran_2_hard_1 = {
			description = "loc_achievement_veteran_2_hard_1_fix_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_07",
			stat_name = "max_multiple_elite_or_special_kills_during_volley_fire_heresy",
			target = 50,
			title = "loc_achievement_veteran_2_hard_1_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				num_enemies = 2,
			},
		}
		achievement_definitions.veteran_2_hard_2 = {
			description = "loc_achievement_veteran_2_hard_2_fix_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_08",
			stat_name = "veteran_2_extended_volley_fire_duration",
			target = 5,
			title = "loc_achievement_veteran_2_hard_2_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				time = 20,
			},
		}

		family({
			description = "loc_achievement_group_class_veteran_2_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/veteran/class_veteran_achievement_12",
			type = AchievementTypesLookup.meta,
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
	end

	do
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

		_generate_base_archetype_penances("zealot", category_name, category_progression, category_abilities, base_achievement_icons, legacy_group_class_targets)

		achievement_definitions.zealot_2_easy_1 = {
			description = "loc_achievement_zealot_2_easy_1_fix_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_03",
			stat_name = "zealot_2_number_of_shocked_enemies",
			target = 1500,
			title = "loc_achievement_zealot_2_easy_1_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.zealot_2_easy_2 = {
			description = "loc_achievement_zealot_2_easy_2_fix_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_04",
			stat_name = "zealot_2_toughness_gained_from_chastise_the_wicked",
			target = 7500,
			title = "loc_achievement_zealot_2_easy_2_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.zealot_elite_or_special_kills_with_shroudfield = {
			description = "loc_achievement_zealot_elite_or_special_kills_with_shroudfield_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_19",
			stat_name = "zealot_elite_or_special_kills_with_shroudfield",
			target = 150,
			title = "loc_achievement_zealot_elite_or_special_kills_with_shroudfield_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.zealot_team_toughness_restored_with_chorus = {
			description = "loc_achievement_zealot_team_toughness_restored_with_chorus_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_18",
			stat_name = "zealot_team_toughness_restored_with_chorus",
			target = 7500,
			title = "loc_achievement_zealot_team_toughness_restored_with_chorus_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.zealot_elite_or_special_kills_during_fanatic_rage = {
			description = "loc_achievement_zealot_elite_or_special_kills_during_fanatic_rage_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_20",
			stat_name = "zealot_elite_or_special_kills_during_fanatic_rage",
			target = 2000,
			title = "loc_achievement_zealot_elite_or_special_kills_during_fanatic_rage_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.zealot_kills_during_movement_keystone_activated = {
			description = "loc_achievement_zealot_kills_during_movement_keystone_activated_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_21",
			stat_name = "zealot_kills_during_movement_keystone_activated",
			target = 250,
			title = "loc_achievement_zealot_kills_during_movement_keystone_activated_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.zealot_elite_or_special_kills_with_blade_of_faith = {
			description = "loc_achievement_zealot_elite_or_special_kills_with_blade_of_faith_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_14",
			stat_name = "zealot_elite_or_special_kills_with_blade_of_faith",
			target = 500,
			title = "loc_achievement_zealot_elite_or_special_kills_with_blade_of_faith_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.zealot_kills_with_fire_grenade = {
			description = "loc_achievement_zealot_kills_with_fire_grenade_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_13",
			stat_name = "zealot_kills_with_fire_grenade",
			target = 2000,
			title = "loc_achievement_zealot_kills_with_fire_grenade_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.zealot_aura_backstab_kills_while_alone = {
			description = "loc_achievement_zealot_aura_stamina_kills_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_17",
			stat_name = "zealot_aura_backstab_kills_while_alone",
			target = 7500,
			title = "loc_achievement_zealot_aura_backstab_kills_while_alone_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.zealot_aura_toughness_damage_reduced = {
			description = "loc_achievement_zealot_aura_toughness_damage_reduced_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_15",
			stat_name = "zealot_aura_toughness_damage_reduced",
			target = 1500,
			title = "loc_achievement_zealot_aura_toughness_damage_reduced_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.zealot_aura_corruption_healed = {
			description = "loc_achievement_zealot_aura_corruption_healed_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_16",
			stat_name = "zealot_aura_corruption_healed",
			target = 5000,
			title = "loc_achievement_zealot_aura_corruption_healed_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.zealot_2_medium_1 = {
			description = "loc_achievement_zealot_2_medium_1_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_05",
			stat_name = "zealot_2_number_of_critical_hits_kills_when_stunned",
			target = 75,
			title = "loc_achievement_zealot_2_medium_1_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.zealot_2_medium_2 = {
			description = "loc_achievement_zealot_2_medium_2_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_06",
			stat_name = "zealot_2_kills_with_martyrdoom_stacks",
			target = 1000,
			title = "loc_achievement_zealot_2_medium_2_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				stacks = 3,
			},
		}
		achievement_definitions.zealot_2_hard_1 = {
			description = "loc_achievement_zealot_2_hard_1_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_07",
			stat_name = "zealot_2_killed_elites_and_specials_with_activated_attacks",
			target = 75,
			title = "loc_achievement_zealot_2_hard_1_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			flags = {},
		}
		achievement_definitions.zealot_2_hard_2 = {
			description = "loc_achievement_zealot_2_hard_2_fix_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_08",
			stat_name = "zealot_2_charged_enemy_wielding_ranged_weapon",
			target = 40,
			title = "loc_achievement_zealot_2_hard_2_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}

		family({
			description = "loc_achievement_group_class_zealot_2_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/zealot/class_zealot_achievement_12",
			type = AchievementTypesLookup.meta,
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
	end

	do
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

		_generate_base_archetype_penances("psyker", category_name, category_progression, category_abilities, base_achievement_icons, legacy_group_class_targets)

		achievement_definitions.psyker_2_easy_1 = {
			description = "loc_achievement_psyker_2_easy_1_fix_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_03",
			stat_name = "psyker_2_elite_or_special_kills_with_smite",
			target = 200,
			title = "loc_achievement_psyker_2_easy_1_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.psyker_2_easy_2 = {
			description = "loc_achievement_psyker_2_easy_2_tweaked_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_04",
			stat_name = "psyker_2_survived_perils",
			target = 50,
			title = "loc_achievement_psyker_2_easy_2_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.psyker_2_medium_1 = {
			description = "loc_achievement_psyker_2_medium_1_fix_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_05",
			stat_name = "psyker_2_smite_kills_at_max_souls",
			target = 100,
			title = "loc_achievement_psyker_2_medium_1_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.psyker_2_medium_2 = {
			description = "loc_achievement_psyker_2_medium_2_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_06",
			stat_name = "psyker_2_warp_kills",
			target = 2500,
			title = "loc_achievement_psyker_2_medium_2_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			flags = {},
		}
		achievement_definitions.psyker_2_hard_1 = {
			description = "loc_achievement_psyker_2_hard_1_fix_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_07",
			stat_name = "psyker_2_killed_disablers_before_disabling",
			target = 25,
			title = "loc_achievement_psyker_2_hard_1_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.psyker_2_hard_2 = {
			description = "loc_achievement_psyker_2_hard_2_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_08",
			stat_name = "psyker_2_x_missions_no_elite_melee_damage_taken",
			target = 3,
			title = "loc_achievement_psyker_2_hard_2_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			flags = {},
		}
		achievement_definitions.psyker_elite_or_special_kills_with_assail = {
			description = "loc_achievement_psyker_elite_or_special_kills_with_assail_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_14",
			stat_name = "psyker_elite_or_special_kills_with_assail",
			target = 250,
			title = "loc_achievement_psyker_elite_or_special_kills_with_assail_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.psyker_kills_during_overcharge_stance = {
			description = "loc_achievement_psyker_kills_during_overcharge_stance_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_19",
			stat_name = "max_psyker_kills_during_overcharge_stance",
			target = 40,
			title = "loc_achievement_psyker_kills_during_overcharge_stance_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.psyker_kills_with_empowered_abilites = {
			description = "loc_achievement_psyker_kills_with_empowered_abilites_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_20",
			stat_name = "psyker_kills_with_empowered_abilites",
			target = 250,
			title = "loc_achievement_psyker_kills_with_empowered_abilites_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.psyker_time_at_max_unnatural = {
			description = "loc_achievement_psyker_time_at_max_unnatural_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_21",
			stat_name = "psyker_time_at_max_unnatural",
			target = 1800,
			title = "loc_achievement_psyker_time_at_max_unnatural_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.psyker_damage_blocked_with_shield = {
			description = "loc_achievement_psyker_damage_blocked_with_shield_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_18",
			stat_name = "psyker_shield_total_damage_taken",
			target = 150000,
			title = "loc_achievement_psyker_damage_blocked_with_shield_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.psyker_team_elite_aura_kills = {
			description = "loc_achievement_psyker_team_elite_aura_kills_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_15",
			stat_name = "psyker_team_elite_aura_kills",
			target = 2500,
			title = "loc_achievement_psyker_team_elite_aura_kills_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.psyker_team_cooldown_reduced = {
			description = "loc_achievement_psyker_team_cooldown_reduced_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_16",
			stat_name = "psyker_team_cooldown_reduced",
			target = 2000,
			title = "loc_achievement_psyker_team_cooldown_reduced_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.psyker_team_critical_hits = {
			description = "loc_achievement_psyker_team_critical_hits_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_17",
			stat_name = "psyker_team_critical_hits",
			target = 7500,
			title = "loc_achievement_psyker_team_critical_hits_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.psyker_threshold_kills_reached_with_grenade_chain = {
			description = "loc_achievement_psyker_threshold_kills_reached_with_grenade_chain_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_13",
			stat_name = "psyker_threshold_kills_reached_with_grenade_chain",
			target = 2500,
			title = "loc_achievement_psyker_threshold_kills_reached_with_grenade_chain_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}

		family({
			description = "loc_achievement_group_class_psyker_2_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/psyker/class_psyker_achievement_12",
			type = AchievementTypesLookup.meta,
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
	end

	do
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

		_generate_base_archetype_penances("ogryn", category_name, category_progression, category_abilities, base_achievement_icons, legacy_group_class_targets)

		achievement_definitions.ogryn_2_easy_1 = {
			description = "loc_achievement_ogryn_2_easy_1_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_03",
			stat_name = "ogryn_2_number_of_revived_or_assisted_allies",
			target = 40,
			title = "loc_achievement_ogryn_2_easy_1_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			flags = {},
		}
		achievement_definitions.ogryn_2_easy_2 = {
			description = "loc_achievement_ogryn_2_easy_2_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_04",
			stat_name = "ogryn_2_number_of_knocked_down_enemies",
			target = 5000,
			title = "loc_achievement_ogryn_2_easy_2_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			flags = {},
		}
		achievement_definitions.ogryn_2_medium_1 = {
			description = "loc_achievement_ogryn_2_medium_1_fix_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_05",
			stat_name = "ogryn_2_bullrushed_group_of_ranged_enemies",
			target = 25,
			title = "loc_achievement_ogryn_2_medium_1_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				num_enemies = 3,
			},
		}
		achievement_definitions.ogryn_2_medium_2 = {
			description = "loc_achievement_ogryn_2_medium_2_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_06",
			stat_name = "ogryn_2_killed_multiple_enemies_with_sweep",
			target = 250,
			title = "loc_achievement_ogryn_2_medium_2_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			flags = {},
			loc_variables = {
				amount = 2,
			},
		}
		achievement_definitions.ogryn_2_hard_1 = {
			description = "loc_achievement_ogryn_2_hard_1_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_07",
			stat_name = "ogryn_2_number_of_missions_with_no_deaths_and_all_revives_within_x_seconds",
			target = 3,
			title = "loc_achievement_ogryn_2_hard_1_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			flags = {},
			loc_variables = {
				time = 10,
			},
		}
		achievement_definitions.ogryn_2_hard_2 = {
			description = "loc_achievement_ogryn_2_hard_2_fix_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_08",
			stat_name = "ogryn_2_grenade_box_kills_without_missing",
			target = 5,
			title = "loc_achievement_ogryn_2_hard_2_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				amount = 4,
			},
		}
		achievement_definitions.ogryn_taunt_shout_hit = {
			description = "loc_achievement_ogryn_taunt_shout_hit_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_18",
			stat_name = "ogryn_taunt_shout_hit",
			target = 1000,
			title = "loc_achievement_ogryn_taunt_shout_hit_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.ogryn_grenade_rock_elites_or_specialists = {
			description = "loc_achievement_ogryn_grenade_rock_elites_or_specialists_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_13",
			stat_name = "ogryn_grenade_rock_elites_or_specialists",
			target = 75,
			title = "loc_achievement_ogryn_grenade_rock_elites_or_specialists_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.ogryn_grenade_frag_group_of_enemies = {
			description = "loc_achievement_ogryn_grenade_frag_group_of_enemies_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_14",
			stat_name = "ogryn_grenade_frag_group_of_enemies_killed",
			target = 25,
			title = "loc_achievement_ogryn_grenade_frag_group_of_enemies_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				amount = 25,
			},
		}
		achievement_definitions.ogryn_kills_during_max_stacks_heavy_hitter = {
			description = "loc_achievement_ogryn_kills_during_max_stacks_heavy_hitter_new_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_20",
			stat_name = "ogryn_kills_during_max_stacks_heavy_hitter",
			target = 5000,
			title = "loc_achievement_ogryn_kills_during_max_stacks_heavy_hitter_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.ogryn_kills_during_barrage_threshold = {
			description = "loc_achievement_ogryn_kills_during_barrage_threshold_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_19",
			stat_name = "kills_achieved_group_barrage_threshold",
			target = 50,
			title = "loc_achievement_ogryn_kills_during_barrage_threshold_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				amount = 25,
			},
		}
		achievement_definitions.ogryn_feel_no_pain_kills_at_max = {
			description = "loc_achievement_ogryn_feel_no_pain_kills_at_max_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_21",
			stat_name = "ogryn_feel_no_pain_kills_at_max",
			target = 2500,
			title = "loc_achievement_ogryn_ogryn_feel_no_pain_kills_at_max_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				amount = 7,
			},
		}
		achievement_definitions.ogryn_leadbelcher_free_shot = {
			description = "loc_achievement_ogryn_leadbelcher_free_shot_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_22",
			stat_name = "ogryn_leadbelcher_free_shot",
			target = 4500,
			title = "loc_achievement_ogryn_leadbelcher_free_shot_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.ogryn_team_heavy_aura_kills = {
			description = "loc_achievement_ogryn_team_heavy_aura_kills_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_15",
			stat_name = "ogryn_team_heavy_aura_kills",
			target = 5000,
			title = "loc_achievement_ogryn_team_heavy_aura_kills_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.ogryn_team_suppressed_aura_kills = {
			description = "loc_achievement_ogryn_team_suppressed_aura_kills_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_17",
			stat_name = "ogryn_team_suppressed_aura_kills",
			target = 7500,
			title = "loc_achievement_ogryn_team_suppressed_aura_kills_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.ogryn_team_toughness_restored_aura = {
			description = "loc_achievement_ogryn_team_toughness_restored_aura_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_16",
			stat_name = "ogryn_team_toughness_restored_aura",
			target = 15000,
			title = "loc_achievement_ogryn_team_toughness_restored_aura_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}

		family({
			description = "loc_achievement_group_class_ogryn_2_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/ogryn/class_ogryn_achievement_12",
			type = AchievementTypesLookup.meta,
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
	end

	do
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

		_generate_base_archetype_penances("adamant", category_name, category_progression, category_abilities, base_achievement_icons, legacy_group_class_targets, rework_group_class_targets)

		achievement_definitions.adamant_team_staggered_enemies_aura_kills = {
			description = "loc_achievement_adamant_team_staggered_enemies_aura_kills_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0010",
			stat_name = "adamant_team_staggered_enemies_aura_kills",
			target = 5000,
			title = "loc_achievement_adamant_team_staggered_enemies_aura_kills_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.adamant_team_wield_speed_aura_kills = {
			description = "loc_achievement_adamant_team_wield_speed_aura_kills_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0011",
			stat_name = "adamant_team_wield_speed_aura_kills",
			target = 7500,
			title = "loc_achievement_adamant_team_wield_speed_aura_kills_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.adamant_team_companion_in_coherency_kills = {
			description = "loc_achievement_adamant_team_companion_in_coherency_kills_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0012",
			stat_name = "adamant_team_companion_in_coherency_kills",
			target = 2500,
			title = "loc_achievement_adamant_team_companion_in_coherency_kills_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.adamant_time_enemies_electrocuted_by_shockmine = {
			description = "loc_achievement_adamant_time_enemies_electrocuted_by_shockmine_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0013",
			stat_name = "adamant_time_enemies_electrocuted_by_shockmine",
			target = 5000,
			title = "loc_achievement_adamant_time_enemies_electrocuted_by_shockmine_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.adamant_enemies_affected_by_buff_drone = {
			description = "loc_achievement_adamant_enemies_affected_by_buff_drone_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0014",
			stat_name = "adamant_enemies_affected_by_buff_drone",
			target = 2500,
			title = "loc_achievement_adamant_enemies_affected_by_buff_drone_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.adamant_time_allies_buffed_by_buff_drone = {
			description = "loc_achievement_adamant_time_allies_buffed_by_buff_drone_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0015",
			stat_name = "adamant_time_allies_buffed_by_buff_drone",
			target = 10000,
			title = "loc_achievement_adamant_time_allies_buffed_by_buff_drone_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.adamant_enemies_killed_during_stance = {
			description = "loc_achievement_adamant_kill_during_stance_desc",
			icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0016",
			stat_name = "adamant_enemies_killed_during_stance",
			target = 250,
			title = "loc_achievement_adamant_kill_during_stance",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				amount = 250,
				talent_name = Localize("loc_talent_adamant_stance_ability_name"),
			},
		}
		achievement_definitions.adamant_enemies_staggered_during_charge = {
			description = "loc_achievement_adamant_stagger_elites_with_bash_desc",
			icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0017",
			stat_name = "adamant_enemies_staggered_during_charge",
			target = 500,
			title = "loc_achievement_adamant_stagger_elites_with_bash",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				amount = 500,
				talent_name = Localize("loc_talent_adamant_charge_ability_name"),
			},
		}
		achievement_definitions.adamant_monsters_staggered_by_whistle_explosion = {
			description = "loc_achievement_adamant_stagger_monster_detonation_desc",
			icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0018",
			stat_name = "adamant_monsters_staggered_by_whistle_explosion",
			target = 50,
			title = "loc_achievement_adamant_stagger_monster_detonation",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				amount = 50,
				talent_name = Localize("loc_talent_ability_detonate"),
			},
		}
		achievement_definitions.adamant_cluster_of_enemies_killed_with_grenade = {
			description = "loc_achievement_adamant_kill_cluster_with_grenade_desc",
			icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0019",
			stat_name = "adamant_cluster_of_enemies_killed_with_grenade",
			target = 50,
			title = "loc_achievement_adamant_kill_cluster_with_grenade",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				amount = 50,
				cluster = 3,
				talent_name = Localize("loc_talent_ability_adamant_grenade_improved"),
			},
		}
		achievement_definitions.adamant_companion_pounced_special_enemies = {
			description = "loc_achievement_adamant_hunt_snipers_desc",
			icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0020",
			stat_name = "adamant_companion_pounced_special_enemies",
			target = 50,
			title = "loc_achievement_adamant_hunt_snipers",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			flags = {},
			loc_variables = {
				amount = 50,
			},
		}
		achievement_definitions.adamant_companion_knocked_away_special_enemies = {
			description = "loc_achievement_adamant_knock_chargers_desc",
			icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0021",
			stat_name = "adamant_companion_knocked_away_special_enemies",
			target = 50,
			title = "loc_achievement_adamant_knock_chargers",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			flags = {},
			loc_variables = {
				amount = 50,
			},
		}
		achievement_definitions.adamant_killed_enemies_pounced_by_companion = {
			description = "loc_achievement_adamant_kill_pounced_enemies_desc",
			icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0022",
			stat_name = "adamant_killed_enemies_pounced_by_companion",
			target = 750,
			title = "loc_achievement_adamant_kill_pounced_enemies",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			flags = {},
			loc_variables = {
				amount = 750,
			},
		}
		achievement_definitions.adamant_killed_electrocuted_enemies = {
			description = "loc_achievement_adamant_kill_electrocuted_desc",
			icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0023",
			stat_name = "adamant_killed_electrocuted_enemies",
			target = 500,
			title = "loc_achievement_adamant_kill_electrocuted",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			flags = {},
			loc_variables = {
				amount = 500,
			},
		}
		achievement_definitions.adamant_saved_by_companion_from_disabling_hound = {
			description = "loc_achievement_adamant_saved_from_dog_desc",
			icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0024",
			title = "loc_achievement_adamant_saved_from_dog",
			type = AchievementTypesLookup.direct_unlock,
			category = category_challenges,
			flags = {},
		}
		achievement_definitions.adamant_pet_companion = {
			description = "loc_achievement_adamant_pet_dog_desc",
			icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0025",
			title = "loc_achievement_adamant_pet_dog",
			type = AchievementTypesLookup.direct_unlock,
			category = category_challenges,
			flags = {},
		}
		achievement_definitions.adamant_blocked_attack_from_unique_enemies = {
			description = "loc_achievement_adamant_block_enemies_desc",
			icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0026",
			stat_name = "adamant_blocked_attack_from_unique_enemies",
			target = 250,
			title = "loc_achievement_adamant_block_enemies",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			flags = {},
			loc_variables = {
				amount = 250,
			},
		}
		achievement_definitions.adamant_killed_enemies_marked_by_execution_order = {
			description = "loc_achievement_adamant_kill_marked_enemies_desc",
			icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0027",
			stat_name = "adamant_killed_enemies_marked_by_execution_order",
			target = 750,
			title = "loc_achievement_adamant_kill_marked_enemies",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				amount = 750,
				talent_name = Localize("loc_talent_adamant_exterminator"),
			},
		}
		achievement_definitions.adamant_melee_kills_with_terminus_warrant = {
			description = "loc_achievement_adamant_kill_with_melee_desc",
			icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0028",
			stat_name = "adamant_melee_kills_with_terminus_warrant",
			target = 2000,
			title = "loc_achievement_adamant_kill_with_melee",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				amount = 2000,
				talent_name = Localize("loc_talent_adamant_bullet_rain"),
			},
		}
		achievement_definitions.adamant_ranged_kills_with_terminus_warrant = {
			description = "loc_achievement_adamant_kill_with_ranged_desc",
			icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0029",
			stat_name = "adamant_ranged_kills_with_terminus_warrant",
			target = 2000,
			title = "loc_achievement_adamant_kill_with_ranged",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				amount = 2000,
				talent_name = Localize("loc_talent_adamant_bullet_rain"),
			},
		}
		achievement_definitions.adamant_time_at_max_forceful_stacks = {
			description = "loc_achievement_adamant_time_in_forceful_desc",
			icon = "content/ui/textures/icons/achievements/class_achievements/adamant/achievement_icon_adamant_0030",
			stat_name = "adamant_time_at_max_forceful_stacks",
			target = 3500,
			title = "loc_achievement_adamant_time_in_forceful",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				time = 3500,
				talent_name = Localize("loc_talent_adamant_forceful"),
			},
		}
	end

	do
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

		_generate_base_archetype_penances("broker", category_name, category_progression, category_abilities, base_achievement_icons, legacy_group_class_targets, rework_group_class_targets)

		achievement_definitions.broker_gunslinger_aura = {
			description = "loc_achievement_broker_gunslinger_aura_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0010",
			stat_name = "broker_ammo_shared_through_aura",
			target = 3500,
			title = "loc_achievement_broker_gunslinger_aura_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			loc_variables = {
				target = 3500,
				aura_name = Localize("loc_talent_broker_aura_gunslinger"),
			},
			flags = {},
		}
		achievement_definitions.broker_ruffian_aura = {
			description = "loc_achievement_broker_ruffian_aura_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0011",
			stat_name = "broker_enemies_killed_ruffian_aura",
			target = 5000,
			title = "loc_achievement_broker_ruffian_aura_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			loc_variables = {
				target = 5000,
				aura_name = Localize("loc_talent_broker_aura_ruffian"),
			},
			flags = {},
		}
		achievement_definitions.broker_anarchist_aura = {
			description = "loc_achievement_broker_anarchist_aura_alt_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0012",
			stat_name = "broker_critical_hits_with_anarchist_aura",
			target = 1200,
			title = "loc_achievement_broker_anarchist_aura_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			loc_variables = {
				target = 1200,
				aura_name = Localize("loc_talent_broker_aura_anarchist"),
			},
			flags = {},
		}
		achievement_definitions.broker_enemies_hit_by_flash_grenade_1 = {
			description = "loc_achievement_broker_enemies_hit_by_flash_grenade_description",
			family_index = 1,
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0013",
			stat_name = "broker_enemies_staggered_by_flash_grenade",
			target = 50,
			title = "loc_achievement_broker_enemies_hit_by_flash_grenade_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				enemy_count = 3,
				target = 50,
				flash_grenade = Localize("loc_talent_broker_blitz_flash_grenade"),
			},
		}
		achievement_definitions.broker_enemies_hit_by_flash_grenade_2 = {
			description = "loc_achievement_broker_enemies_hit_by_flash_grenade_description",
			family_index = 2,
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0013",
			stat_name = "broker_enemies_staggered_by_flash_grenade",
			target = 100,
			title = "loc_achievement_broker_enemies_hit_by_flash_grenade_2_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				enemy_count = 3,
				target = 100,
				flash_grenade = Localize("loc_talent_broker_blitz_flash_grenade"),
			},
		}
		achievement_definitions.broker_enemies_killed_by_missile_launcher_1 = {
			description = "loc_achievement_broker_enemies_killed_by_missile_launcher_description",
			family_index = 1,
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0014",
			stat_name = "broker_enemies_killed_by_missile_launcher",
			target = 45,
			title = "loc_achievement_broker_enemies_killed_by_missile_launcher_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				target = 45,
				missile_launcher = Localize("loc_talent_broker_blitz_missile_launcher"),
			},
		}
		achievement_definitions.broker_enemies_killed_by_missile_launcher_2 = {
			description = "loc_achievement_broker_enemies_killed_by_missile_launcher_description",
			family_index = 2,
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0014",
			stat_name = "broker_enemies_killed_by_missile_launcher",
			target = 90,
			title = "loc_achievement_broker_enemies_killed_by_missile_launcher_2_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				target = 90,
				missile_launcher = Localize("loc_talent_broker_blitz_missile_launcher"),
			},
		}
		achievement_definitions.broker_enemies_affected_by_chem_bomb_1 = {
			description = "loc_achievement_broker_enemies_affected_by_chem_bomb_description",
			family_index = 1,
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0015",
			stat_name = "broker_enemies_affected_by_chem_bomb",
			target = 400,
			title = "loc_achievement_broker_enemies_affected_by_chem_bomb_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				target = 400,
				chem_bomb = Localize("loc_talent_broker_blitz_tox_grenade"),
			},
		}
		achievement_definitions.broker_enemies_affected_by_chem_bomb_2 = {
			description = "loc_achievement_broker_enemies_affected_by_chem_bomb_description",
			family_index = 2,
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0015",
			stat_name = "broker_enemies_affected_by_chem_bomb",
			target = 800,
			title = "loc_achievement_broker_enemies_affected_by_chem_bomb_2_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				target = 800,
				chem_bomb = Localize("loc_talent_broker_blitz_tox_grenade"),
			},
		}
		achievement_definitions.broker_enemies_killed_with_focus_mode = {
			description = "loc_achievement_broker_enemies_killed_with_focus_mode_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0016",
			stat_name = "broker_enemies_killed_with_focus_mode",
			target = 1000,
			title = "loc_achievement_broker_enemies_killed_with_focus_mode_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			loc_variables = {
				target = 1000,
				focus_mode = Localize("loc_talent_broker_ability_focus"),
			},
			flags = {},
		}
		achievement_definitions.broker_attacks_dodged_in_focus_mode = {
			description = "loc_achievement_broker_attacks_dodged_in_focus_mode_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0017",
			stat_name = "broker_attacks_dodged_in_focus_mode",
			target = 750,
			title = "loc_achievement_broker_attacks_dodged_in_focus_mode_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			loc_variables = {
				target = 750,
				focus_mode = Localize("loc_talent_broker_ability_focus"),
			},
			flags = {},
		}
		achievement_definitions.broker_deal_damage_in_punk_rage = {
			description = "loc_achievement_broker_deal_damage_in_punk_rage_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0018",
			stat_name = "broker_deal_damage_in_punk_rage",
			target = 60000,
			title = "loc_achievement_broker_deal_damage_in_punk_rage_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			loc_variables = {
				target = 60000,
				punk_rage = Localize("loc_talent_broker_ability_punk_rage"),
			},
			flags = {},
		}
		achievement_definitions.broker_stay_in_punk_rage = {
			description = "loc_achievement_broker_stay_in_punk_rage_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0019",
			stat_name = "broker_time_stay_in_punk_rage",
			target = 900,
			title = "loc_achievement_broker_stay_in_punk_rage_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			loc_variables = {
				target = 900,
				punk_rage = Localize("loc_talent_broker_ability_punk_rage"),
			},
			flags = {},
		}
		achievement_definitions.broker_deploy_stimm_field = {
			description = "loc_achievement_broker_deploy_stimm_field_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0020",
			stat_name = "broker_deploy_stimm_field",
			target = 45,
			title = "loc_achievement_broker_deploy_stimm_field_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			loc_variables = {
				target = 45,
				stimm_field = Localize("loc_talent_broker_ability_stimm_field"),
			},
			flags = {},
		}
		achievement_definitions.broker_buff_allies_chem_field = {
			description = "loc_achievement_broker_buff_allies_chem_field_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0021",
			stat_name = "broker_time_buff_allies_chem_field",
			target = 2400,
			title = "loc_achievement_broker_buff_allies_chem_field_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			loc_variables = {
				target = 2400,
				stimm_field = Localize("loc_talent_broker_ability_stimm_field"),
			},
			flags = {},
		}
		achievement_definitions.broker_gunslinger_keystone_a = {
			description = "loc_achievement_broker_gunslinger_keystone_a_description",
			family_index = 1,
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0022",
			stat_name = "broker_stacks_gained_of_vulture_keystone",
			target = 150,
			title = "loc_achievement_broker_gunslinger_keystone_a_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				target = 150,
				talent_name = Localize("loc_talent_broker_keystone_vultures_mark_on_kill"),
			},
		}
		achievement_definitions.broker_gunslinger_keystone_b = {
			description = "loc_achievement_broker_gunslinger_keystone_b_description",
			family_index = 2,
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0022",
			stat_name = "broker_stacks_gained_of_vulture_keystone",
			target = 300,
			title = "loc_achievement_broker_gunslinger_keystone_b_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				target = 300,
				talent_name = Localize("loc_talent_broker_keystone_vultures_mark_on_kill"),
			},
		}
		achievement_definitions.broker_ruffian_keystone_a = {
			description = "loc_achievement_broker_ruffian_keystone_a_description",
			family_index = 1,
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0023",
			stat_name = "broker_times_activated_max_stacks_of_adrenaline_keystone",
			target = 80,
			title = "loc_achievement_broker_ruffian_keystone_a_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				target = 80,
				talent_name = Localize("loc_talent_broker_keystone_adrenaline_junkie"),
			},
		}
		achievement_definitions.broker_ruffian_keystone_b = {
			description = "loc_achievement_broker_ruffian_keystone_b_description",
			family_index = 2,
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0023",
			stat_name = "broker_times_activated_max_stacks_of_adrenaline_keystone",
			target = 160,
			title = "loc_achievement_broker_ruffian_keystone_b_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				target = 160,
				talent_name = Localize("loc_talent_broker_keystone_adrenaline_junkie"),
			},
		}
		achievement_definitions.broker_anarchist_keystone_a = {
			description = "loc_achievement_broker_anarchist_keystone_a_description",
			family_index = 1,
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0024",
			stat_name = "broker_time_spent_max_stacks_chemical_dependency",
			target = 1000,
			title = "loc_achievement_broker_anarchist_keystone_a_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				target = 1000,
				talent_name = Localize("loc_talent_broker_keystone_chemical_dependency"),
			},
		}
		achievement_definitions.broker_anarchist_keystone_b = {
			description = "loc_achievement_broker_anarchist_keystone_b_description",
			family_index = 2,
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0024",
			stat_name = "broker_time_spent_max_stacks_chemical_dependency",
			target = 2000,
			title = "loc_achievement_broker_anarchist_keystone_b_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			flags = {},
			loc_variables = {
				target = 2000,
				talent_name = Localize("loc_talent_broker_keystone_chemical_dependency"),
			},
		}
		achievement_definitions.broker_stimm_celerity_potency = {
			description = "loc_achievement_broker_stimm_celerity_potency_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0025",
			stat_name = "broker_stimm_attack_speed_gained_from_stimm",
			target = 3000,
			title = "loc_achievement_broker_stimm_celerity_potency_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			loc_variables = {
				target = 3000,
				viscosity_target = AchievementTweakData.broker_stimm_celerity_potency.min_potency * 100,
				viscosity_name = Localize("loc_stimm_lab_viscosity"),
				broker_stimm = Localize("loc_talent_broker_stimm"),
			},
			flags = {},
		}
		achievement_definitions.broker_stimm_hit_weakspots = {
			description = "loc_achievement_broker_stimm_hit_weakspots_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0026",
			stat_name = "broker_stimm_hit_weakspots",
			target = 2000,
			title = "loc_achievement_broker_stimm_hit_weakspots_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			loc_variables = {
				target = 2000,
				broker_stimm = Localize("loc_talent_broker_stimm"),
			},
			flags = {},
		}
		achievement_definitions.broker_stimm_combat_potency = {
			description = "loc_achievement_broker_stimm_combat_potency_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0027",
			stat_name = "broker_stimm_powerl_level_gained_from_stimm",
			target = 2000,
			title = "loc_achievement_broker_stimm_combat_potency_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			loc_variables = {
				target = 2000,
				viscosity_target = AchievementTweakData.broker_stimm_combat_potency.min_potency * 100,
				viscosity_name = Localize("loc_stimm_lab_viscosity"),
				broker_stimm = Localize("loc_talent_broker_stimm"),
			},
			flags = {},
		}
		achievement_definitions.broker_stimm_heavy_attack_kills = {
			description = "loc_achievement_broker_stimm_heavy_attack_kills_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0028",
			stat_name = "broker_stimm_heavy_attack_kills",
			target = 650,
			title = "loc_achievement_broker_stimm_heavy_attack_kills_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			loc_variables = {
				target = 650,
				broker_stimm = Localize("loc_talent_broker_stimm"),
			},
			flags = {},
		}
		achievement_definitions.broker_stimm_durability_potency = {
			description = "loc_achievement_broker_stimm_durability_potency_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0029",
			stat_name = "broker_stimm_toughness_restored_from_stimm",
			target = 1500,
			title = "loc_achievement_broker_stimm_durability_potency_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			loc_variables = {
				target = 1500,
				viscosity_target = AchievementTweakData.broker_stimm_combat_potency.min_potency * 100,
				viscosity_name = Localize("loc_stimm_lab_viscosity"),
				broker_stimm = Localize("loc_talent_broker_stimm"),
			},
			flags = {},
		}
		achievement_definitions.broker_stimm_apply_toxin = {
			description = "loc_achievement_broker_stimm_apply_toxin_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/broker/achievement_icon_broker_0030",
			stat_name = "broker_stimm_apply_toxin",
			target = 1500,
			title = "loc_achievement_broker_stimm_apply_toxin_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			loc_variables = {
				target = 1500,
				broker_stimm = Localize("loc_talent_broker_stimm"),
			},
			flags = {},
		}
	end

	local function _generate_main_talent_stats(archetype, category_challenges, icon)
		local complete_mission_with_all_main_talents_stats = {}
		local num_complete_mission_with_all_main_talents_stats = 0

		for _, target_talent in ipairs(AchievementTweakData[archetype .. "_all_main_talents"]) do
			local stat_name = string.format(archetype .. "_completed_missions_using_%s", target_talent.talent_id)

			complete_mission_with_all_main_talents_stats[stat_name] = {
				increasing = true,
				target = 1,
			}
			num_complete_mission_with_all_main_talents_stats = num_complete_mission_with_all_main_talents_stats + 1
		end

		achievement_definitions[archetype .. "_complete_mission_with_all_main_talents"] = {
			type = AchievementTypesLookup.multi_stat,
			title = "loc_achievement_" .. archetype .. "_complete_mission_with_all_main_talents_name",
			description = "loc_achievement_" .. archetype .. "_complete_mission_with_all_main_talents_description",
			icon = icon,
			target = num_complete_mission_with_all_main_talents_stats,
			stats = complete_mission_with_all_main_talents_stats,
			category = category_challenges,
			flags = {
				AchievementFlags.use_checkboxes,
			},
			loc_variables = {},
		}
	end

	local function _generate_game_mode_stats(archetype, category_challenges, icon)
		achievement_definitions[archetype .. "_win_in_all_game_modes"] = {
			target = 3,
			type = AchievementTypesLookup.multi_stat,
			title = "loc_achievement_" .. archetype .. "_win_in_all_game_modes_name",
			description = "loc_achievement_" .. archetype .. "_win_in_all_game_modes_description",
			icon = icon,
			stats = {
				[archetype .. "_win_in_game_mode_coop"] = {
					increasing = true,
					target = 1,
				},
				[archetype .. "_win_in_game_mode_expeditions"] = {
					increasing = true,
					target = 1,
				},
				[archetype .. "_win_in_game_mode_hordes"] = {
					increasing = true,
					target = 1,
				},
			},
			category = category_challenges,
			flags = {
				AchievementFlags.use_checkboxes,
			},
			loc_variables = {},
		}
	end

	do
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

		_generate_base_archetype_penances("cryptic", category_name, category_progression, category_abilities, base_achievement_icons, legacy_group_class_targets, rework_group_class_targets)

		achievement_definitions.cryptic_medicae_saves = {
			description = "loc_achievement_cryptic_medicae_saves_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0010",
			target = 3,
			title = "loc_achievement_cryptic_medicae_saves_name",
			type = AchievementTypesLookup.multi_stat,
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
		}
		achievement_definitions.cryptic_hacking_solves = {
			description = "loc_achievement_cryptic_hacking_solves_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0011",
			target = 5,
			title = "loc_achievement_cryptic_hacking_solves_name",
			type = AchievementTypesLookup.multi_stat,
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
		}
		achievement_definitions.cryptic_flamethrower_kills = {
			description = "loc_achievement_cryptic_flamethrower_kills_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0012",
			stat_name = "cryptic_servo_skull_flamethrower_unique_kills_on_single_use",
			target = 80,
			title = "loc_achievement_cryptic_flamethrower_kills_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			loc_variables = {
				target = 80,
			},
			flags = {},
		}
		achievement_definitions.cryptic_overload_stacking = {
			description = "loc_achievement_cryptic_overload_stacking_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0013",
			stat_name = "cryptic_overload_keystone_triggers_in_session",
			target = 50,
			title = "loc_achievement_cryptic_overload_stacking_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			loc_variables = {
				target = 50,
			},
			flags = {},
		}
		achievement_definitions.cryptic_weapon_malfunction_on_elite_ranged = {
			description = "loc_achievement_cryptic_weapon_malfunction_on_elite_ranged_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0014",
			stat_name = "cryptic_weapon_malfunction_applied_on_elite_ranged",
			target = 75,
			title = "loc_achievement_cryptic_weapon_malfunction_on_elite_ranged_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			loc_variables = {
				target = 75,
			},
			flags = {},
		}
		achievement_definitions.cryptic_enemies_electrocuted = {
			description = "loc_achievement_cryptic_enemies_electrocuted_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0015",
			stat_name = "cryptic_enemies_electrocuted",
			target = 1500,
			title = "loc_achievement_cryptic_enemies_electrocuted_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			loc_variables = {
				target = 1500,
			},
			flags = {},
		}
		achievement_definitions.cryptic_arc_jumps = {
			description = "loc_achievement_cryptic_arc_jumps_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0016",
			stat_name = "cryptic_arc_jumps",
			target = 2500,
			title = "loc_achievement_cryptic_arc_jumps_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			loc_variables = {
				target = 2500,
			},
			flags = {},
		}
		achievement_definitions.cryptic_chordclaw_kills_combo = {
			description = "loc_achievement_cryptic_chordclaw_kills_combo_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0017",
			stat_name = "cryptic_chordclaw_kills_within_time",
			target = 5,
			title = "loc_achievement_cryptic_chordclaw_kills_combo_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			loc_variables = {
				target = 5,
				time = 10,
			},
			flags = {},
		}
		achievement_definitions.cryptic_melee_weapons_mastery = {
			description = "loc_achievement_weapons_mastery_group_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0018",
			target = 3,
			title = "loc_achievement_cryptic_melee_weapons_mastery_name",
			type = AchievementTypesLookup.multi_stat,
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
		}
		achievement_definitions.cryptic_ranged_weapons_mastery = {
			description = "loc_achievement_weapons_mastery_group_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0019",
			target = 3,
			title = "loc_achievement_cryptic_ranged_weapons_mastery_name",
			type = AchievementTypesLookup.multi_stat,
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
		}
		achievement_definitions.cryptic_use_three_ability_charges = {
			description = "loc_achievement_cryptic_use_min_num_ability_charges_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0020",
			stat_name = "cryptic_combat_ability_used_at_three_charges",
			target = 100,
			title = "loc_achievement_cryptic_use_min_num_ability_charges_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			loc_variables = {
				num_charges = 2,
				target = 100,
			},
			flags = {},
		}
		achievement_definitions.cryptic_use_one_ability_charge = {
			description = "loc_achievement_cryptic_use_one_ability_charge_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0021",
			stat_name = "cryptic_combat_ability_used_at_one_charge",
			target = 300,
			title = "loc_achievement_cryptic_use_one_ability_charge_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			loc_variables = {
				target = 300,
			},
			flags = {},
		}
		achievement_definitions.cryptic_precision_stance_weakspot_kills = {
			description = "loc_achievement_cryptic_precision_stance_weakspot_kills_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0022",
			stat_name = "cryptic_precision_stance_weakspot_kills",
			target = 500,
			title = "loc_achievement_cryptic_precision_stance_weakspot_kills_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			loc_variables = {
				target = 500,
			},
			flags = {},
		}

		_generate_main_talent_stats("cryptic", category_challenges, "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0023")

		achievement_definitions.cryptic_force_field_ranged_attacks_protection = {
			description = "loc_achievement_cryptic_force_field_ranged_attacks_protection_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0024",
			stat_name = "cryptic_force_field_ranged_attacks_blocked",
			target = 1500,
			title = "loc_achievement_cryptic_force_field_ranged_attacks_protection_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			loc_variables = {
				target = 1500,
			},
			flags = {},
		}

		_generate_game_mode_stats("cryptic", category_challenges, "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0025")

		achievement_definitions.cryptic_win_using_overload_keystone_and_abilities_combo = {
			description = "loc_achievement_cryptic_win_using_overload_keystone_and_abilities_combo_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0026",
			target = 3,
			title = "loc_achievement_cryptic_win_using_overload_keystone_and_abilities_combo_name",
			type = AchievementTypesLookup.multi_stat,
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
		}
		achievement_definitions.cryptic_win_using_power_generation_keystone_and_abilities_combo = {
			description = "loc_achievement_cryptic_win_using_power_generation_keystone_and_abilities_combo_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0027",
			target = 3,
			title = "loc_achievement_cryptic_win_using_power_generation_keystone_and_abilities_combo_name",
			type = AchievementTypesLookup.multi_stat,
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
		}
		achievement_definitions.cryptic_win_using_dissector_keystone_and_abilities_combo = {
			description = "loc_achievement_cryptic_win_using_dissector_keystone_and_abilities_combo_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0028",
			target = 3,
			title = "loc_achievement_cryptic_win_using_dissector_keystone_and_abilities_combo_name",
			type = AchievementTypesLookup.multi_stat,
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
		}
		achievement_definitions.cryptic_restore_ability_charges_using_power_generation = {
			description = "loc_achievement_cryptic_restore_ability_charges_using_power_generation_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0029",
			stat_name = "cryptic_ability_charges_gained_using_power_generation",
			target = 500,
			title = "loc_achievement_cryptic_restore_ability_charges_using_power_generation_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			loc_variables = {
				target = 500,
			},
			flags = {},
		}
		achievement_definitions.cryptic_percent_mission_won_with_dissector_stacks = {
			description = "loc_achievement_cryptic_percent_mission_won_with_dissector_stacks_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/cryptic/achievement_icon_cryptic_0030",
			stat_name = "cryptic_percent_mission_won_at_max_dissector_stacks",
			target = 1,
			title = "loc_achievement_cryptic_percent_mission_won_with_dissector_stacks_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			loc_variables = {
				mission_percentage = 90,
				num_stacks = 6,
			},
			flags = {
				AchievementFlags.hide_progress,
			},
		}
	end

	do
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

		_generate_base_archetype_penances("dauntless", category_name, category_progression, category_abilities, base_achievement_icons, legacy_group_class_targets, rework_group_class_targets)

		achievement_definitions.dauntless_keystone_spell_slinger = {
			description = "loc_achievement_dauntless_keystone_spell_slinger_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0010",
			target = 2,
			title = "loc_achievement_dauntless_keystone_spell_slinger_name",
			type = AchievementTypesLookup.multi_stat,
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
		}
		achievement_definitions.dauntless_keystone_radiance = {
			description = "loc_achievement_dauntless_keystone_radiance_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0011",
			stat_name = "dauntless_keystone_radiance_activated",
			target = 100,
			title = "loc_achievement_dauntless_keystone_radiance_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				keystone = Localize("loc_dauntless_keystone_radiance_name"),
			},
		}
		achievement_definitions.dauntless_keystone_auto_chastise = {
			description = "loc_achievement_dauntless_keystone_magic_shield_description_02",
			icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0012",
			stat_name = "dauntless_keystone_auto_chastise_time_spent",
			target = 1000,
			title = "loc_achievement_dauntless_keystone_magic_shield_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				keystone = Localize("loc_dauntless_keystone_magic_shield_name"),
			},
		}
		achievement_definitions.dauntless_melee_weapons_mastery = {
			description = "loc_achievement_weapons_mastery_group_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0013",
			target = 4,
			title = "loc_achievement_dauntless_melee_weapons_mastery_name",
			type = AchievementTypesLookup.multi_stat,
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
		}
		achievement_definitions.dauntless_ranged_weapons_mastery = {
			description = "loc_achievement_weapons_mastery_group_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0014",
			target = 2,
			title = "loc_achievement_dauntless_ranged_weapons_mastery_name",
			type = AchievementTypesLookup.multi_stat,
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
		}

		_generate_main_talent_stats("dauntless", category_challenges, "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0015")
		_generate_game_mode_stats("dauntless", category_challenges, "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0016")

		achievement_definitions.dauntless_whip_total_staggers = {
			description = "loc_achievement_dauntless_whip_total_staggers_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0017",
			stat_name = "dauntless_whip_total_staggers",
			target = 750,
			title = "loc_achievement_dauntless_whip_total_staggers_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.dauntless_banner_total_toughness_replenished = {
			description = "loc_achievement_dauntless_banner_total_toughness_replenished_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0018",
			stat_name = "dauntless_banner_total_toughness_replenished",
			target = 8000,
			title = "loc_achievement_dauntless_banner_total_toughness_replenished_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.dauntless_prayer_protect_allies = {
			description = "loc_achievement_dauntless_prayer_protect_allies_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0019",
			stat_name = "dauntless_prayer_protect_allies",
			target = 300,
			title = "loc_achievement_dauntless_prayer_protect_allies_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.dauntless_buff_drone_total_buffs_applied = {
			description = "loc_achievement_dauntless_buff_drone_total_buffs_applied_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0020",
			stat_name = "dauntless_buff_drone_total_buffs_applied",
			target = 80,
			title = "loc_achievement_dauntless_buff_drone_total_buffs_applied_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.dauntless_syringe_total_heal = {
			description = "loc_achievement_dauntless_syringe_total_heal_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0021",
			stat_name = "dauntless_syringe_total_heal",
			target = 1500,
			title = "loc_achievement_dauntless_syringe_total_heal_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.dauntless_holy_grenade_extinguish_fire = {
			description = "loc_achievement_dauntless_holy_grenade_extinguish_fire_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0022",
			stat_name = "dauntless_holy_grenade_extinguish_fire",
			target = 1,
			title = "loc_achievement_dauntless_holy_grenade_extinguish_fire_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.dauntless_devotion_aura = {
			description = "loc_achievement_dauntless_devotion_aura_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0023",
			stat_name = "dauntless_aura_restored_team_health",
			target = 7500,
			title = "loc_achievement_dauntless_devotion_aura_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				aura_name = Localize("loc_dauntless_aura_base_name"),
			},
		}
		achievement_definitions.dauntless_devotion_burn = {
			description = "loc_achievement_dauntless_devotion_burn_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0024",
			stat_name = "dauntless_devotion_burn_enemies",
			target = 2500,
			title = "loc_achievement_dauntless_devotion_burn_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.dauntless_devotion_holy = {
			description = "loc_achievement_dauntless_devotion_holy_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0025",
			stat_name = "dauntless_devotion_apply_holy",
			target = 2500,
			title = "loc_achievement_dauntless_devotion_holy_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				holy = Localize("loc_term_glossary_dauntless_holy_debuff"),
			},
		}
		achievement_definitions.dauntless_double_tag_taunt = {
			description = "loc_achievement_dauntless_double_tag_taunt_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0027",
			stat_name = "dauntless_double_tag_taunt",
			target = 100,
			title = "loc_achievement_dauntless_double_tag_taunt_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
			loc_variables = {
				double_tag_talent = Localize("loc_dauntless_passive_double_tag_taunt_name"),
			},
		}
		achievement_definitions.dauntless_ability_resource_regen = {
			description = "loc_achievement_dauntless_ability_resource_regen_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0029",
			stat_name = "dauntless_ability_resource_regen",
			target = 37500,
			title = "loc_achievement_dauntless_ability_resource_regen_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.dauntless_ability_resource_big_spender = {
			description = "loc_achievement_dauntless_ability_resource_big_spender_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0030",
			stat_name = "dauntless_ability_resource_big_spender",
			title = "loc_achievement_dauntless_ability_resource_big_spender_name",
			type = AchievementTypesLookup.increasing_stat,
			target = AchievementTweakData.dauntless_ability_resource_big_spender.target,
			category = category_abilities,
			flags = {},
			loc_variables = {
				max_faith_cost = AchievementTweakData.dauntless_ability_resource_big_spender.max_faith_cost,
			},
		}
		achievement_definitions.dauntless_ability_resource_small_spender = {
			description = "loc_achievement_dauntless_ability_resource_small_spender_description",
			icon = "content/ui/textures/icons/achievements/class_achievements/dauntless/achievement_icon_dauntless_0031",
			stat_name = "dauntless_ability_resource_small_spender",
			target = 45000,
			title = "loc_achievement_dauntless_ability_resource_small_spender_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
	end

	do
		local category_abilities = "veteran_abilites"
		local category_challenges = "veteran_challenges"

		achievement_definitions.veteran_2_weakspot_hits_during_volley_fire_alternate_fire = {
			description = "loc_achievement_veteran_2_weakspot_hits_during_volley_fire_alternate_fire_fix_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0015",
			stat_name = "max_weakspot_hit_during_volley_fire_alternate_fire",
			target = 4,
			title = "loc_achievement_veteran_2_weakspot_hits_during_volley_fire_alternate_fire_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {
				AchievementFlags.hide_from_carousel,
			},
		}
		achievement_definitions.veteran_2_unbounced_grenade_kills = {
			description = "loc_achievement_veteran_2_unbounced_grenade_kills_fix_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0014",
			title = "loc_achievement_veteran_2_unbounced_grenade_kills_name",
			type = AchievementTypesLookup.direct_unlock,
			category = category_abilities,
			flags = {},
			loc_variables = {
				target = 5,
			},
		}
		achievement_definitions.veteran_2_kills_with_last_round_in_mag = {
			description = "loc_achievement_veteran_2_kills_with_last_round_in_mag_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0017",
			stat_name = "max_veteran_2_kills_with_last_round_in_mag",
			target = 8,
			title = "loc_achievement_veteran_2_kills_with_last_round_in_mag_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			flags = {
				AchievementFlags.hide_from_carousel,
			},
		}
		achievement_definitions.veteran_2_no_melee_damage_taken = {
			description = "loc_achievement_veteran_2_no_melee_damage_taken_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0016",
			stat_name = "veteran_min_melee_damage_taken",
			target = 1,
			title = "loc_achievement_veteran_2_no_melee_damage_taken_name",
			type = AchievementTypesLookup.decreasing_stat,
			category = category_challenges,
			flags = {},
		}
		achievement_definitions.veteran_2_elite_weakspot_kills_during_volley_fire_alternate_fire = {
			description = "loc_achievement_veteran_2_elite_weakspot_kills_during_volley_fire_alternate_fire_fix_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0018",
			stat_name = "max_elite_weakspot_kill_during_volley_fire_alternate_fire",
			target = 5,
			title = "loc_achievement_veteran_2_elite_weakspot_kills_during_volley_fire_alternate_fire_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {
				AchievementFlags.hide_from_carousel,
			},
		}
		achievement_definitions.veteran_2_no_missed_shots_empty_ammo = {
			description = "loc_achievement_veteran_2_no_missed_shots_empty_ammo_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0019",
			stat_name = "veteran_accuracy_at_end_of_mission_with_no_ammo_left",
			target = 90,
			title = "loc_achievement_veteran_2_no_missed_shots_empty_ammo_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			flags = {
				AchievementFlags.hide_progress,
			},
			loc_variables = {
				accuracy = 90,
			},
		}
	end

	do
		local category_abilities = "zealot_abilites"
		local category_challenges = "zealot_challenges"

		achievement_definitions.zealot_2_stagger_sniper_with_grenade_distance = {
			description = "loc_achievement_zealot_2_stagger_sniper_with_grenade_distance_fix_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0035",
			stat_name = "max_zealot_2_stagger_sniper_with_grenade_distance",
			target = 40,
			title = "loc_achievement_zealot_2_stagger_sniper_with_grenade_distance_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {
				AchievementFlags.hide_from_carousel,
			},
		}
		achievement_definitions.zelot_2_kill_mutant_charger_with_melee_while_dashing = {
			description = "loc_achievement_zealot_2_kill_mutant_charger_with_melee_while_dashing_fix_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0039",
			stat_name = "zelot_2_kill_mutant_charger_with_melee_while_dashing",
			target = 1,
			title = "loc_achievement_zelot_2_kill_mutant_charger_with_melee_while_dashing_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {
				AchievementFlags.hide_progress,
			},
		}
		achievement_definitions.zealot_2_kills_of_shocked_enemies_last_15 = {
			description = "loc_achievement_zealot_2_kills_of_shocked_enemies_last_15_fix_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0037",
			stat_name = "max_zealot_2_kills_of_shocked_enemies_last_15",
			target = 40,
			title = "loc_achievement_zealot_2_kills_of_shocked_enemies_last_15_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {
				AchievementFlags.hide_from_carousel,
			},
			loc_variables = {
				time_window = 10,
			},
		}
		achievement_definitions.zealot_2_not_use_ranged_attacks = {
			description = "loc_achievement_zealot_2_not_use_ranged_attacks_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0038",
			stat_name = "zealot_2_not_use_ranged_attacks",
			target = 1,
			title = "loc_achievement_zealot_2_not_use_ranged_attacks_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			flags = {
				AchievementFlags.hide_progress,
			},
		}
		achievement_definitions.zealot_2_healed_up_after_resisting_death = {
			description = "loc_achievement_zealot_2_healed_up_after_resisting_death_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0036",
			stat_name = "max_zealot_2_health_healed_with_leech_during_resist_death",
			target = 25,
			title = "loc_achievement_zealot_2_healed_up_after_resisting_death_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {},
		}
		achievement_definitions.zealot_2_health_on_last_segment_enough_during_mission = {
			description = "loc_achievement_zealot_2_health_on_last_segment_enough_during_mission_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0034",
			stat_name = "zealot_2_fastest_mission_with_low_health",
			target = 1200,
			title = "loc_achievement_zealot_2_health_on_last_segment_enough_during_mission_name",
			type = AchievementTypesLookup.decreasing_stat,
			category = category_challenges,
			flags = {
				AchievementFlags.private_only,
			},
			loc_variables = {
				health = 75,
				time_window = 20,
			},
		}
	end

	do
		local category_abilities = "psyker_abilites"
		local category_challenges = "psyker_challenges"

		achievement_definitions.psyker_2_smite_hound_mid_leap = {
			description = "loc_achievement_psyker_2_smite_hound_mid_leap_fix_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0024",
			stat_name = "smite_hound_mid_leap",
			target = 1,
			title = "loc_achievement_psyker_2_smite_hound_mid_leap_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {
				AchievementFlags.hide_progress,
			},
		}
		achievement_definitions.psyker_2_edge_kills_last_2_sec = {
			description = "loc_achievement_psyker_2_edge_kills_last_2_sec_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0028",
			stat_name = "max_psyker_2_edge_kills_last_2_sec",
			target = 7,
			title = "loc_achievement_psyker_2_edge_kills_last_2_sec_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_challenges,
			flags = {
				AchievementFlags.hide_from_carousel,
			},
			loc_variables = {
				time_window = 2,
			},
		}
		achievement_definitions.psyker_2_stay_at_max_souls_for_duration = {
			description = "loc_achievement_psyker_2_stay_at_max_souls_for_duration_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0027",
			stat_name = "max_psyker_2_time_at_max_souls",
			target = 120,
			title = "loc_achievement_psyker_2_stay_at_max_souls_for_duration_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {
				AchievementFlags.hide_from_carousel,
			},
		}
		achievement_definitions.psyker_2_perils_of_the_warp_elite_kills = {
			description = "loc_achievement_psyker_2_perils_of_the_warp_elite_kills_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0025",
			title = "loc_achievement_psyker_2_perils_of_the_warp_elite_kills_name",
			type = AchievementTypesLookup.direct_unlock,
			category = category_abilities,
			flags = {},
			loc_variables = {
				target = 1,
			},
		}
		achievement_definitions.psyker_2_elite_or_special_kills_with_smite_last_10_sec = {
			description = "loc_achievement_psyker_2_elite_or_special_kills_with_smite_last_10_sec_description_rework",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0027",
			stat_name = "max_elite_or_special_kills_with_smite_last_12_sec",
			target = 4,
			title = "loc_achievement_psyker_2_elite_or_special_kills_with_smite_last_10_sec_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {
				AchievementFlags.hide_from_carousel,
			},
			loc_variables = {
				time_window = 12,
			},
		}
		achievement_definitions.psyker_2_kill_boss_solo_with_smite = {
			description = "loc_achievement_psyker_2_kill_boss_solo_with_smite_fix_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0029",
			stat_name = "max_smite_damage_done_to_boss",
			target = 50,
			title = "loc_achievement_psyker_2_kill_boss_solo_with_smite_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_abilities,
			flags = {
				AchievementFlags.private_only,
			},
		}
	end

	local category_abilities = "ogryn_abilites"
	local category_challenges = "ogryn_challenges"

	achievement_definitions.ogryn_2_bull_rushed_charging_ogryn = {
		description = "loc_achievement_ogryn_2_bull_rushed_charging_ogryn_fix_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0004",
		title = "loc_achievement_ogryn_2_bull_rushed_charging_ogryn_name",
		type = AchievementTypesLookup.direct_unlock,
		category = category_abilities,
		flags = {},
	}
	achievement_definitions.ogryn_2_killed_corruptor_with_grenade_impact = {
		description = "loc_achievement_ogryn_2_killed_corruptor_with_grenade_impact_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0008",
		stat_name = "ogryn_2_killed_corruptor_with_grenade_impact",
		target = 1,
		title = "loc_achievement_ogryn_2_killed_corruptor_with_grenade_impact_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_abilities,
		flags = {
			AchievementFlags.hide_progress,
		},
	}
	achievement_definitions.ogryn_2_win_with_coherency_all_alive_units = {
		description = "loc_achievement_ogryn_2_win_with_coherency_all_alive_units_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0009",
		stat_name = "ogryn_2_win_with_coherency_all_alive_units",
		target = 90,
		title = "loc_achievement_ogryn_2_win_with_coherency_all_alive_units_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_challenges,
		flags = {
			AchievementFlags.hide_progress,
		},
		loc_variables = {
			time = 90,
		},
	}
	achievement_definitions.ogryn_2_bull_rushed_100_enemies = {
		description = "loc_achievement_ogryn_2_bull_rushed_100_enemies_fix_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0006",
		stat_name = "max_ogryn_2_lunge_number_of_enemies_hit",
		target = 60,
		title = "loc_achievement_ogryn_2_bull_rushed_100_enemies_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_abilities,
		flags = {
			AchievementFlags.hide_from_carousel,
		},
	}
	achievement_definitions.ogryn_2_bull_rushed_70_within_25_seconds = {
		description = "loc_achievement_ogryn_2_bull_rushed_70_within_25_seconds_fix_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0007",
		stat_name = "max_ogryn_2_lunge_distance_last_x_seconds",
		target = 40,
		title = "loc_achievement_ogryn_2_bull_rushed_70_within_25_seconds_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_abilities,
		flags = {
			AchievementFlags.hide_from_carousel,
		},
		loc_variables = {
			time_window = 20,
		},
	}
	achievement_definitions.ogryn_2_bull_rushed_4_ogryns = {
		description = "loc_achievement_ogryn_2_bull_rushed_4_ogryns_fix_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0005",
		stat_name = "max_ogryns_bullrushed",
		target = 4,
		title = "loc_achievement_ogryn_2_bull_rushed_4_ogryns_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_abilities,
		flags = {
			AchievementFlags.hide_from_carousel,
		},
	}
end

do
	local category_name = "mastery"
	local weapons = AchievementWeaponGroups.weapons

	for _, weapon in ipairs(weapons) do
		local achievement_name = "mastery_complete_" .. weapon.pattern
		local pattern_name_string = weapon.pattern_name_string or string.format("loc_weapon_family_%s_m1", weapon.pattern)
		local localized_pattern_name = Localize(pattern_name_string)
		local icon_name = string.format("content/ui/textures/icons/achievements/weapon_achievements/%s_mastery", weapon.pattern)

		achievement_definitions[achievement_name] = {
			description = "loc_achievement_max_mastery_description",
			title = "loc_achievement_max_mastery_name",
			type = AchievementTypesLookup.direct_unlock,
			stat_name = "mastery_track_reached_20_" .. weapon.pattern,
			loc_title_variables = {
				weapon_name = localized_pattern_name,
			},
			loc_variables = {
				rank = 20,
				weapon_name = localized_pattern_name,
			},
			icon = icon_name,
			category = category_name,
			flags = {},
		}
	end
end

do
	local category_name = "weapons"

	family({
		description = "loc_achievement_total_mastery_description",
		icon = "content/ui/textures/icons/achievements/weapon_achievements/weapon_achievements_icon_0003",
		stat_name = "mastery_track_levels",
		title = "loc_achievement_total_mastery_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}, {
		id = "mastery_complete_total_mastery_levels_{index:%d}",
		loc_title_variables = {
			rank = _override_with_index,
		},
		loc_variables = {
			level = _override_with_config("target"),
		},
		target = _override_with_config("target"),
	}, {
		{
			target = 40,
		},
		{
			target = 80,
		},
		{
			target = 120,
		},
		{
			target = 160,
		},
		{
			target = 200,
		},
	})
	family({
		description = "loc_achievement_total_blessings_unlocked_description",
		icon = "content/ui/textures/icons/achievements/weapon_achievements/weapon_achievements_icon_0001",
		stat_name = "crafting_unique_traits_seen",
		title = "loc_achievement_total_blessings_unlocked_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}, {
		id = "blessings_unlocked_{index:%d}",
		loc_title_variables = {
			rank = _override_with_index,
		},
		loc_variables = {
			amount = _override_with_config("target"),
		},
		target = _override_with_config("target"),
	}, {
		{
			target = 20,
		},
		{
			target = 30,
		},
		{
			target = 40,
		},
		{
			target = 50,
		},
	})
	family({
		description = "loc_achievement_expertise_level_description",
		icon = "content/ui/textures/icons/achievements/weapon_achievements/weapon_achievements_icon_0005",
		title = "loc_achievement_expertise_level_name",
		type = AchievementTypesLookup.direct_unlock,
		category = category_name,
		flags = {},
	}, {
		id = "expertise_tiers_reached_{index:%d}",
		loc_title_variables = {
			rank = _override_with_index,
		},
		loc_variables = {
			level = _override_with_config("target"),
		},
	}, {
		{
			target = 300,
		},
		{
			target = 400,
		},
		{
			target = 500,
		},
	})

	achievement_definitions.primary_weapon_max_expertise = {
		description = "loc_achievement_primary_weapon_max_expertise_description",
		icon = "content/ui/textures/icons/achievements/weapon_achievements/weapon_achievements_icon_0004",
		stat_name = "expertise_reached_50_primary",
		title = "loc_achievement_primary_weapon_max_expertise_name",
		type = AchievementTypesLookup.direct_unlock,
		loc_variables = {
			level = 500,
		},
		category = category_name,
		flags = {},
	}
	achievement_definitions.secondary_weapon_max_expertise = {
		description = "loc_achievement_secondary_weapon_max_expertise_description",
		icon = "content/ui/textures/icons/achievements/weapon_achievements/weapon_achievements_icon_0002",
		stat_name = "expertise_reached_50_secondary",
		title = "loc_achievement_secondary_weapon_max_expertise_name",
		type = AchievementTypesLookup.direct_unlock,
		loc_variables = {
			level = 500,
		},
		category = category_name,
		flags = {},
	}
end

do
	local category_name = "heretics"
	local kill_all_target = 1
	local kill_all_specials_target = 10
	local kill_all_elites_target = 10

	local function stats_from_breeds(breeds, target)
		local stats = {}

		for i = 1, #breeds do
			local breed_name = breeds[i]
			local stat_name = string.format("total_%s_killed", breed_name)

			stats[stat_name] = {
				increasing = true,
				target = target,
			}
		end

		return stats
	end

	achievement_definitions.all_renegade_specials_killed = {
		description = "loc_achievement_all_renegade_specials_killed_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0041",
		title = "loc_achievement_all_renegade_specials_killed_name",
		type = AchievementTypesLookup.multi_stat,
		target = #AchievementBreedGroups.renegade_special,
		stats = stats_from_breeds(AchievementBreedGroups.renegade_special, kill_all_specials_target),
		category = category_name,
		flags = {},
		loc_variables = {
			target = kill_all_specials_target,
		},
	}
	achievement_definitions.all_renegade_elites_killed = {
		description = "loc_achievement_all_renegade_elites_killed_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0042",
		title = "loc_achievement_all_renegade_elites_killed_name",
		type = AchievementTypesLookup.multi_stat,
		target = #AchievementBreedGroups.renegade_elite,
		stats = stats_from_breeds(AchievementBreedGroups.renegade_elite, kill_all_elites_target),
		category = category_name,
		flags = {},
		loc_variables = {
			target = kill_all_elites_target,
		},
	}
	achievement_definitions.all_renegades_killed = {
		description = "loc_achievement_all_renegades_killed_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0043",
		title = "loc_achievement_all_renegades_killed_name",
		type = AchievementTypesLookup.multi_stat,
		target = #AchievementBreedGroups.renegade,
		stats = stats_from_breeds(AchievementBreedGroups.renegade, kill_all_target),
		category = category_name,
		flags = {
			AchievementFlags.use_checkboxes,
		},
		loc_variables = {
			target = kill_all_target,
		},
	}

	old_numeric_target_family("kill_renegades_{index:%d}", {
		description = "loc_achievement_kill_renegades_x_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0044",
		stat_name = "total_renegade_kills",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}, {
		500,
		2500,
		5000,
		7500,
		12500,
	})

	achievement_definitions.melee_renegade = {
		description = "loc_achievement_melee_renegade_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0045",
		stat_name = "total_renegade_grenadier_melee",
		target = 10,
		title = "loc_achievement_melee_renegade_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}
	achievement_definitions.executor_non_headshot = {
		description = "loc_achievement_executor_non_headshot_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0046",
		stat_name = "total_renegade_executors_non_headshot",
		target = 10,
		title = "loc_achievement_executor_non_headshot_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}
	achievement_definitions.group_enemies_renegades = {
		description = "loc_achievement_group_enemies_renegades_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0047",
		target = 6,
		title = "loc_achievement_group_enemies_renegades_name",
		type = AchievementTypesLookup.meta,
		achievements = table.set({
			"all_renegade_specials_killed",
			"all_renegade_elites_killed",
			"all_renegades_killed",
			"kill_renegades_5",
			"melee_renegade",
			"executor_non_headshot",
		}),
		category = category_name,
		flags = {},
	}
	achievement_definitions.all_cultist_specials_killed = {
		description = "loc_achievement_all_cultist_specials_killed_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0048",
		title = "loc_achievement_all_cultist_specials_killed_name",
		type = AchievementTypesLookup.multi_stat,
		target = #AchievementBreedGroups.cultist_special,
		stats = stats_from_breeds(AchievementBreedGroups.cultist_special, kill_all_specials_target),
		category = category_name,
		flags = {},
		loc_variables = {
			target = kill_all_specials_target,
		},
	}
	achievement_definitions.all_cultist_elites_killed = {
		description = "loc_achievement_all_cultist_elites_killed_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0049",
		title = "loc_achievement_all_cultist_elites_killed_name",
		type = AchievementTypesLookup.multi_stat,
		target = #AchievementBreedGroups.cultist_elite,
		stats = stats_from_breeds(AchievementBreedGroups.cultist_elite, kill_all_elites_target),
		category = category_name,
		flags = {},
		loc_variables = {
			target = kill_all_elites_target,
		},
	}
	achievement_definitions.all_cultists_killed = {
		description = "loc_achievement_all_cultists_killed_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0050",
		title = "loc_achievement_all_cultists_killed_name",
		type = AchievementTypesLookup.multi_stat,
		target = #AchievementBreedGroups.cultist,
		stats = stats_from_breeds(AchievementBreedGroups.cultist, kill_all_target),
		category = category_name,
		flags = {
			AchievementFlags.use_checkboxes,
		},
		loc_variables = {
			target = kill_all_target,
		},
	}

	old_numeric_target_family("kill_cultists_{index:%d}", {
		description = "loc_achievement_kill_cultists_x_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0051",
		stat_name = "total_cultist_kills",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}, {
		500,
		2500,
		5000,
		7500,
		12500,
	})

	achievement_definitions.cultist_berzerker_head = {
		description = "loc_achievement_cultist_berzerker_head_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0052",
		stat_name = "total_cultist_berzerker_head",
		target = 10,
		title = "loc_achievement_cultist_berzerker_head_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}
	achievement_definitions.group_enemies_cultists = {
		description = "loc_achievement_group_enemies_cultists_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0107",
		target = 5,
		title = "loc_achievement_group_enemies_cultists_name",
		type = AchievementTypesLookup.meta,
		achievements = table.set({
			"all_cultist_specials_killed",
			"all_cultist_elites_killed",
			"all_cultists_killed",
			"kill_cultists_5",
			"cultist_berzerker_head",
		}),
		category = category_name,
		flags = {},
	}
	achievement_definitions.all_chaos_specials_killed = {
		description = "loc_achievement_all_chaos_specials_killed_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0054",
		title = "loc_achievement_all_chaos_specials_killed_name",
		type = AchievementTypesLookup.multi_stat,
		target = #AchievementBreedGroups.chaos_special,
		stats = stats_from_breeds(AchievementBreedGroups.chaos_special, kill_all_specials_target),
		category = category_name,
		flags = {},
		loc_variables = {
			target = kill_all_specials_target,
		},
	}
	achievement_definitions.all_chaos_elites_killed = {
		description = "loc_achievement_all_chaos_elites_killed_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0055",
		title = "loc_achievement_all_chaos_elites_killed_name",
		type = AchievementTypesLookup.multi_stat,
		target = #AchievementBreedGroups.chaos_elite,
		stats = stats_from_breeds(AchievementBreedGroups.chaos_elite, kill_all_elites_target),
		category = category_name,
		flags = {},
		loc_variables = {
			target = kill_all_elites_target,
		},
	}
	achievement_definitions.all_chaos_killed = {
		description = "loc_achievement_all_chaos_killed_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0056",
		title = "loc_achievement_all_chaos_killed_name",
		type = AchievementTypesLookup.multi_stat,
		target = #AchievementBreedGroups.chaos,
		stats = stats_from_breeds(AchievementBreedGroups.chaos, kill_all_target),
		category = category_name,
		flags = {
			AchievementFlags.use_checkboxes,
		},
		loc_variables = {
			target = kill_all_target,
		},
	}

	old_numeric_target_family("kill_chaos_{index:%d}", {
		description = "loc_achievement_kill_chaos_x_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0057",
		stat_name = "total_chaos_kills",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}, {
		1000,
		5000,
		7500,
		10000,
		15000,
	})

	achievement_definitions.ogryn_gunner_melee = {
		description = "loc_achievement_ogryn_gunner_melee_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0109",
		stat_name = "total_ogryn_gunner_melee",
		target = 10,
		title = "loc_achievement_ogryn_gunner_melee_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}
	achievement_definitions.banish_daemonhost = {
		description = "loc_achievement_banish_daemonhost_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0110",
		stat_name = "kill_daemonhost",
		target = 1,
		title = "loc_achievement_banish_daemonhost_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_progress,
		},
	}
	achievement_definitions.group_enemies_chaos = {
		description = "loc_achievement_group_enemies_chaos_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0108",
		target = 5,
		title = "loc_achievement_group_enemies_chaos_name",
		type = AchievementTypesLookup.meta,
		achievements = table.set({
			"all_chaos_specials_killed",
			"all_chaos_elites_killed",
			"all_chaos_killed",
			"kill_chaos_5",
			"ogryn_gunner_melee",
		}),
		category = category_name,
		flags = {},
	}
	achievement_definitions.training_grounds_fully_unlocked = {
		description = "loc_achievement_training_grounds_fully_unlocked_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0120",
		target = 6,
		title = "loc_achievement_training_grounds_fully_unlocked_name",
		type = AchievementTypesLookup.meta,
		achievements = table.set({
			"all_renegade_specials_killed",
			"all_chaos_specials_killed",
			"all_renegade_elites_killed",
			"all_chaos_elites_killed",
			"all_cultist_specials_killed",
			"all_cultist_elites_killed",
		}),
		category = category_name,
		flags = {},
	}
	achievement_definitions.pox_hounds_pushed_midair = {
		description = "loc_achievement_pox_hounds_pushed_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0129",
		stat_name = "poxhound_pushed_mid_air",
		target = 50,
		title = "loc_achievement_pox_hounds_pushed_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}
	achievement_definitions.trappers_net_dodged = {
		description = "loc_achievement_trapper_net_dodged_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0130",
		stat_name = "trapper_net_dodged",
		target = 50,
		title = "loc_achievement_trapper_net_dodged_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}
	achievement_definitions.shotgunner_spread_dodged = {
		description = "loc_achievement_shotgunner_spread_dodged_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0132",
		stat_name = "shotgunner_spread_dodged",
		target = 50,
		title = "loc_achievement_shotgunner_spread_dodged_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}
	achievement_definitions.mutant_charge_dodged = {
		description = "loc_achievement_mutant_charge_dodged_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0135",
		stat_name = "mutant_charge_dodged",
		target = 50,
		title = "loc_achievement_mutant_charge_dodged_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}
	achievement_definitions.mauler_attack_dodged = {
		description = "loc_achievement_mauler_attack_dodged_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0139",
		stat_name = "mauler_attack_dodged",
		target = 50,
		title = "loc_achievement_mauler_attack_dodged_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}
	achievement_definitions.crusher_overhead_smash_dodged = {
		description = "loc_achievement_crusher_overhead_smash_dodged_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0140",
		stat_name = "crusher_overhead_smash_dodged",
		target = 50,
		title = "loc_achievement_crusher_overhead_smash_dodged_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}
	achievement_definitions.renegade_sniper_dodged = {
		description = "loc_achievement_sniper_dodged_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0138",
		stat_name = "sniper_dodged",
		target = 50,
		title = "loc_achievement_sniper_dodged_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}
	achievement_definitions.bulwark_backstab_damage_inflicted = {
		description = "loc_achievement_bulwark_backstab_damage_inflicted_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0141",
		stat_name = "bulwark_backstab_damage_inflicted",
		target = 25000,
		title = "loc_achievement_bulwark_backstab_damage_inflicted_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}
	achievement_definitions.cultist_gunner_shot_dodged = {
		description = "loc_achievement_cultist_gunner_shot_dodged_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0133",
		stat_name = "cultist_gunner_shot_dodged",
		target = 500,
		title = "loc_achievement_cultist_gunner_shot_dodged_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}
	achievement_definitions.ogryn_gunner_shot_dodged = {
		description = "loc_achievement_ogryn_gunner_shot_dodged_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0142",
		stat_name = "ogryn_gunner_shot_dodged",
		target = 500,
		title = "loc_achievement_ogryn_gunner_shot_dodged_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}
	achievement_definitions.team_poxburster_damage_avoided = {
		description = "loc_achievement_team_poxburster_damage_avoided_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0136",
		stat_name = "team_poxburster_damage_avoided",
		target = 50,
		title = "loc_achievement_team_poxburster_damage_avoided_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}
	achievement_definitions.grenadier_killed_before_attack_occurred = {
		description = "loc_achievement_grenadier_killed_before_attack_occurred_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0137",
		stat_name = "grenadier_killed_before_attack_occurred",
		target = 50,
		title = "loc_achievement_grenadier_killed_before_attack_occurred_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}
	achievement_definitions.flamer_killed_before_attack_occurred = {
		description = "loc_achievement_flamer_killed_before_attack_occurred_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0134",
		stat_name = "flamer_killed_before_attack_occurred",
		target = 50,
		title = "loc_achievement_flamer_killed_before_attack_occurred_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}
	achievement_definitions.team_chaos_spawned_killed_no_players_grabbed = {
		description = "loc_achievement_team_chaos_spawned_killed_no_players_grabbed_description",
		stat_name = "team_chaos_spawned_killed_no_players_grabbed",
		target = 1,
		title = "loc_achievement_team_chaos_spawned_killed_no_players_grabbed_name",
		type = AchievementTypesLookup.increasing_stat,
		icon = path .. "achievement_icon_0127",
		category = category_name,
		flags = {
			AchievementFlags.hide_progress,
		},
	}
	achievement_definitions.team_houndmaster_killed_no_one_pounced = {
		description = "loc_achievement_team_houndmaster_killed_no_one_pounced_description",
		stat_name = "team_houndmaster_killed_no_one_pounced",
		target = 1,
		title = "loc_achievement_team_houndmaster_killed_no_one_pounced_name",
		type = AchievementTypesLookup.increasing_stat,
		icon = path .. "achievement_icon_houndmaster",
		category = category_name,
		flags = {
			AchievementFlags.hide_progress,
		},
	}
	achievement_definitions.team_chaos_beast_of_nurgle_slain_no_corruption = {
		description = "loc_achievement_team_chaos_beast_of_nurgle_slain_no_corruption_description",
		stat_name = "team_chaos_beast_of_nurgle_slain_no_corruption",
		target = 1,
		title = "loc_achievement_team_team_chaos_beast_of_nurgle_slain_no_corruption_name",
		type = AchievementTypesLookup.increasing_stat,
		icon = path .. "achievement_icon_0124",
		category = category_name,
		flags = {
			AchievementFlags.hide_progress,
		},
	}
end

do
	local missions = AchievementMissionGroups.missions

	do
		local category_name = "missions_general"
		local excluded_maps = {
			psykhanium = true,
		}
		local excluded_zones = {
			horde = true,
		}
		local excluded_zones_for_destructible = {
			horde = true,
			operations = true,
		}

		do
			local function _add_mission_objective_family(id, icon)
				local pattern = "type_" .. id .. "_mission_{index:%d}"

				old_numeric_target_family(pattern, {
					type = AchievementTypesLookup.increasing_stat,
					description = "loc_achievement_type_" .. id .. "_mission_x_description",
					icon = icon,
					stat_name = "type_" .. id .. "_missions",
					category = category_name,
					flags = {},
				}, {
					10,
					25,
					50,
					75,
					100,
				})
			end

			_add_mission_objective_family("1", "content/ui/textures/icons/achievements/achievement_icon_0061")
			_add_mission_objective_family("2", "content/ui/textures/icons/achievements/achievement_icon_0062")
			_add_mission_objective_family("3", "content/ui/textures/icons/achievements/achievement_icon_0063")
			_add_mission_objective_family("4", "content/ui/textures/icons/achievements/achievement_icon_0064")
			_add_mission_objective_family("5", "content/ui/textures/icons/achievements/achievement_icon_0065")
			_add_mission_objective_family("6", "content/ui/textures/icons/achievements/achievement_icon_0066")
			_add_mission_objective_family("7", "content/ui/textures/icons/achievements/achievement_icon_0067")
		end

		local function _generate_difficulty_localization()
			local difficulty_name

			return function (index, config, definition, key)
				local loc_variables = definition[key]

				loc_variables = loc_variables or {}
				difficulty_name = "loc_achievement_difficulty_" .. string.format("%02d", index)
				loc_variables.difficulty = Localize(difficulty_name)

				return loc_variables
			end
		end

		for _, mission in ipairs(missions) do
			if not excluded_maps[mission.name] then
				family({
					target = 1,
					title = "loc_achievement_level_mission_name",
					type = AchievementTypesLookup.increasing_stat,
					category = mission.category.default,
					icon = mission.icon.mission_default,
					flags = {
						AchievementFlags.hide_progress,
					},
					loc_title_variables = {
						mission_name = Localize(mission.local_variable),
					},
					loc_variables = {
						mission_name = Localize(mission.local_variable),
					},
				}, {
					id = "level_" .. mission.name .. "_mission_{index:%d}",
					stat_name = "mission_" .. mission.name .. "_difficulty_{index:%d}",
					loc_title_variables = _generate_tier_localization(),
					loc_variables = _generate_difficulty_localization(),
					description = _override_with_config("description"),
				}, {
					{
						description = "loc_achievement_level_mission_description",
					},
					{
						description = "loc_achievement_level_mission_description",
					},
					{
						description = "loc_achievement_level_mission_description",
					},
					{
						description = "loc_achievement_level_mission_description",
					},
					{
						description = "loc_achievement_level_mission_description",
					},
				})
			end
		end

		local function _generate_auric_difficulty_stats(name)
			local stat_name

			return function (index, config)
				stat_name = string.format("mission_%s_difficulty_%s_auric", name, index + 3)

				return stat_name
			end
		end

		local function _generate_difficulty_auric_localization()
			local difficulty_name

			return function (index, config, definition, key)
				local loc_variables = definition[key]

				loc_variables = loc_variables or {}
				difficulty_name = "loc_achievement_difficulty_0" .. index + 3
				loc_variables.difficulty = Localize(difficulty_name)

				return loc_variables
			end
		end

		for _, mission in ipairs(missions) do
			local name = mission.name

			if not excluded_maps[name] then
				family({
					description = "loc_achievement_level_mission_auric_description",
					target = 1,
					title = "loc_achievement_level_mission_auric_name",
					type = AchievementTypesLookup.increasing_stat,
					category = mission.category.default,
					icon = mission.icon.auric,
					flags = {
						AchievementFlags.hide_progress,
					},
					loc_title_variables = {
						mission_name = Localize(mission.local_variable),
					},
					loc_variables = {
						mission_name = Localize(mission.local_variable),
					},
				}, {
					id = "level_" .. name .. "_mission_{index:%d}_auric",
					stat_name = _generate_auric_difficulty_stats(name),
					loc_title_variables = _generate_tier_localization(),
					loc_variables = _generate_difficulty_auric_localization(),
				}, {
					{},
					{},
				})
			end
		end

		for _, zone in ipairs(AchievementMissionGroups.zones) do
			if not excluded_zones[zone.name] then
				target_family("mission_zone_" .. zone.name .. "_{index:%d}", {
					description = "loc_achievement_zone_mission_x_description",
					title = "loc_achievement_zone_mission_x_name",
					type = AchievementTypesLookup.increasing_stat,
					icon = zone.icon.zone_default,
					stat_name = string.format("zone_%s_missions_completed", zone.name),
					category = zone.category,
					flags = {},
					loc_variables = {
						zone_name = Localize(zone.local_variable),
					},
					loc_title_variables = {
						zone_name = Localize(zone.local_variable),
					},
				}, {
					10,
					25,
					50,
				})
			end

			if not excluded_zones_for_destructible[zone.name] then
				target_family("mission_zone_" .. zone.name .. "_destructible_{index:%d}", {
					description = "loc_achievement_zone_mission_destructibles_description",
					title = "loc_achievement_zone_mission_destructibles_name",
					type = AchievementTypesLookup.increasing_stat,
					icon = zone.icon.destructible,
					stat_name = string.format("zone_%s_destructible", zone.name),
					category = zone.category,
					flags = {},
					loc_variables = {
						zone_name = Localize(zone.local_variable),
					},
					loc_title_variables = {
						zone_name = Localize(zone.local_variable),
					},
				}, {
					10,
					25,
					50,
				})
			end
		end

		tiered_target_family("missions_{index:%d}", {
			description = "loc_achievement_missions_x_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0068",
			stat_name = "missions",
			title = "loc_achievement_missions_x_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_name,
			flags = {},
		}, {
			25,
			50,
			150,
			250,
			500,
			750,
			1000,
		})
		old_numeric_target_family("scan_{index:%d}", {
			description = "loc_achievement_scan_x_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0069",
			stat_name = "total_scans",
			type = AchievementTypesLookup.increasing_stat,
			category = category_name,
			flags = {},
		}, {
			10,
			25,
			50,
			100,
			200,
		})
		old_numeric_target_family("hack_{index:%d}", {
			description = "loc_achievement_hack_x_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0070",
			stat_name = "total_hacks",
			type = AchievementTypesLookup.increasing_stat,
			category = category_name,
			flags = {},
		}, {
			10,
			25,
			50,
			100,
			200,
		})
		tiered_target_family("amount_of_chests_opened_{index:%d}", {
			description = "loc_achievement_amount_of_chests_opened_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0122",
			stat_name = "chest_opened",
			title = "loc_achievement_amount_of_chests_opened_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_name,
			flags = {},
		}, {
			100,
			250,
			500,
			1000,
			2500,
		})

		achievement_definitions.hack_perfect = {
			description = "loc_achievement_hack_perfect_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0072",
			stat_name = "perfect_hacks",
			target = 1,
			title = "loc_achievement_hack_perfect_name",
			type = AchievementTypesLookup.increasing_stat,
			category = category_name,
			flags = {},
		}

		old_numeric_target_family("mission_circumstace_{index:%d}", {
			description = "loc_achievement_mission_circumstace_x_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0071",
			stat_name = "mission_circumstance",
			type = AchievementTypesLookup.increasing_stat,
			category = category_name,
			flags = {},
		}, {
			1,
			25,
			50,
			100,
			250,
		})

		do
			local function _generate_mission_completion_per_difficulty_stats(index, config)
				local difficulty = config.difficulty
				local stats = {}

				for i = 1, #adventure_mission_types do
					local stat_name = string.format("max_difficulty_%s_mission", i)

					stats[stat_name] = {
						increasing = true,
						target = difficulty,
					}
				end

				return stats
			end

			family({
				icon = "content/ui/textures/icons/achievements/achievement_icon_0073",
				type = AchievementTypesLookup.multi_stat,
				category = category_name,
				target = #adventure_mission_types,
				flags = {
					AchievementFlags.use_checkboxes,
				},
			}, {
				description = "loc_achievement_mission_difficulty_objectives_{index:%d}_description",
				id = "mission_difficulty_objectives_{index:%d}",
				title = "loc_achievement_mission_difficulty_objectives_{index:%d}_name",
				stats = _generate_mission_completion_per_difficulty_stats,
			}, {
				{
					difficulty = 1,
				},
				{
					difficulty = 2,
				},
				{
					difficulty = 3,
				},
				{
					difficulty = 4,
				},
				{
					difficulty = 5,
				},
			})
		end

		achievement_definitions.group_missions = {
			description = "loc_achievement_group_missions_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0078",
			target = 7,
			title = "loc_achievement_group_missions_name",
			type = AchievementTypesLookup.meta,
			achievements = table.set({
				"type_1_mission_2",
				"type_2_mission_2",
				"type_3_mission_2",
				"type_4_mission_2",
				"type_5_mission_2",
				"type_6_mission_2",
				"type_7_mission_2",
			}),
			category = category_name,
			flags = {},
		}

		tiered_target_family("mission_auric_{index:%d}", {
			category = "mission_auric",
			description = "loc_achievement_mission_auric_x_description",
			icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_0012",
			stat_name = "auric_missions",
			title = "loc_achievement_mission_auric_x_name",
			type = AchievementTypesLookup.increasing_stat,
			flags = {},
		}, {
			1,
			20,
			50,
			100,
			250,
		})
		tiered_target_family("mission_auric_maelstrom_{index:%d}", {
			category = "mission_auric",
			description = "loc_achievement_mission_auric_maelstrom_x_description",
			icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_0013",
			stat_name = "mission_auric_maelstrom",
			title = "loc_achievement_mission_auric_maelstrom_x_name",
			type = AchievementTypesLookup.increasing_stat,
			flags = {},
		}, {
			1,
			5,
			30,
		})

		achievement_definitions.mission_auric_flawless_maelstrom = {
			category = "mission_auric",
			description = "loc_achievement_mission_auric_flawless_description",
			stat_name = "flawless_auric_maelstrom",
			target = 1,
			title = "loc_achievement_mission_auric_flawless_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = path .. "mission_achievements/missions_achievement_0012",
			flags = {
				AchievementFlags.hide_progress,
			},
		}
		achievement_definitions.mission_auric_flawless_maelstrom_won = {
			category = "mission_auric",
			description = "loc_achievement_mission_auric_flawless_maelstrom_x_description",
			stat_name = "flawless_auric_maelstrom_won",
			target = 1,
			title = "loc_achievement_mission_auric_flawless_maelstrom_x_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = path .. "mission_achievements/missions_achievement_0014",
			flags = {
				AchievementFlags.hide_progress,
			},
		}
		achievement_definitions.flawless_auric_maelstrom_consecutive = {
			category = "mission_auric",
			description = "loc_achievement_mission_consecutive_maelstrom_x_description",
			stat_name = "flawless_auric_maelstrom_consecutive",
			target = 5,
			title = "loc_achievement_mission_consecutive_maelstrom_x_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = path .. "mission_achievements/missions_achievement_0034",
			flags = {},
		}

		tiered_target_family("personal_mission_auric_flawless_{index:%d}", {
			category = "mission_auric",
			description = "loc_achievement_personal_flawless_auric_description",
			stat_name = "personal_flawless_auric",
			title = "loc_achievement_personal_flawless_auric_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = path .. "mission_achievements/missions_achievement_0033",
			flags = {},
		}, {
			5,
			10,
		})
		tiered_target_family("mission_maelstrom_{index:%d}", {
			category = "missions_general",
			description = "loc_achievement_mission_maelstrom_x_description",
			stat_name = "mission_maelstrom",
			title = "loc_achievement_mission_maelstrom_x_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = path .. "mission_achievements/missions_achievement_0015",
			flags = {},
		}, {
			10,
			25,
			50,
		})
		tiered_target_family("mission_tox_gas_{index:%d}", {
			category = "missions_general",
			description = "loc_achievement_mission_tox_gas_x_description",
			stat_name = "toxic_gas_circumstance_completed",
			title = "loc_achievement_mission_tox_gas_x_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = path .. "mission_achievements/missions_achievement_0037",
			flags = {},
		}, {
			1,
			10,
			50,
		})
		tiered_target_family("mission_ventilation_{index:%d}", {
			category = "missions_general",
			description = "loc_achievement_mission_ventilation_x_description",
			stat_name = "ventilation_circumstance_completed",
			title = "loc_achievement_mission_ventilation_x_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = path .. "mission_achievements/missions_achievement_0036",
			flags = {},
		}, {
			1,
			10,
			50,
		})
		tiered_target_family("mission_darkness_{index:%d}", {
			category = "missions_general",
			description = "loc_achievement_mission_darkness_x_description",
			stat_name = "darkness_circumstance_completed",
			title = "loc_achievement_mission_darkness_x_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = path .. "mission_achievements/missions_achievement_0035",
			flags = {},
		}, {
			1,
			10,
			50,
		})
		tiered_target_family("mission_havoc_{index:%d}", {
			category = "mission_havoc",
			description = "loc_achievement_havoc_veteran_desc",
			stat_name = "havoc_missions",
			title = "loc_achievement_havoc_veteran_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = path .. "havoc_achievements/havoc_missions_havoc_veteran",
			flags = {},
		}, {
			10,
			25,
			50,
			75,
			100,
		})
		tiered_target_family("havoc_win_assisted_{index:%d}", {
			category = "mission_havoc",
			description = "loc_achievement_havoc_clutch_description",
			stat_name = "havoc_win_assisted",
			title = "loc_achievement_havoc_clutch_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = path .. "havoc_achievements/havoc_missions_expedited_backup",
			flags = {},
		}, {
			10,
			25,
			50,
			75,
			100,
		})

		local function _generate_havoc_rank_name()
			local havoc_rank_name

			return function (index, config, definition, key)
				local loc_variables = definition[key]

				loc_variables = loc_variables or {}
				havoc_rank_name = "loc_havoc_militarium_rank_" .. string.format("%02d", index)
				loc_variables.rank = Localize(havoc_rank_name)

				return loc_variables
			end
		end

		local function _generate_havoc_rank()
			local havoc_rank_thresholds = {
				5,
				10,
				15,
				20,
				25,
				30,
				35,
				40,
			}
			local havoc_rank

			return function (index, config, definition, key)
				local loc_variables = definition[key]

				loc_variables = loc_variables or {}
				havoc_rank = havoc_rank_thresholds[index]
				loc_variables.rank = tostring(havoc_rank)

				return loc_variables
			end
		end

		family({
			category = "mission_havoc",
			description = "loc_achievement_havoc_tier_description",
			target = 1,
			title = "loc_achievement_havoc_tier_reached",
			type = AchievementTypesLookup.increasing_stat,
			icon = path .. "havoc_achievements/havoc_missions_adept_of_the_53rd",
			flags = {
				AchievementFlags.hide_progress,
			},
			loc_title_variables = {
				rank = Localize("loc_havoc_militarium_rank_01"),
			},
			loc_variables = {
				rank = Localize(40),
			},
		}, {
			id = "mission_havoc_rank_reached_0{index:%d}",
			stat_name = "havoc_rank_reached_0{index:%d}",
			loc_title_variables = _generate_havoc_rank_name(),
			loc_variables = _generate_havoc_rank(),
		}, {
			{},
			{},
			{},
			{},
			{},
			{},
			{},
			{},
		})
		tiered_target_family("mission_havoc_caches_earned_{index:%d}", {
			category = "mission_havoc",
			description = "loc_achievement_havoc_weekly_cache_description",
			stat_name = "havoc_weekly_rewards_received",
			title = "loc_achievement_havoc_weekly_cache_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = path .. "havoc_achievements/havoc_missions_the_militarium_giveth",
			flags = {},
		}, {
			1,
			5,
			10,
			15,
			20,
		})

		achievement_definitions.flawless_havoc_won = {
			category = "mission_havoc",
			description = "loc_achievement_havoc_flawless_win_description",
			stat_name = "flawless_havoc_won",
			target = 1,
			title = "loc_havoc_plus_flawless_win_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = path .. "havoc_achievements/havoc_missions_the_insane",
			flags = {
				AchievementFlags.hide_progress,
			},
			loc_variables = {
				rank = 35,
			},
		}

		tiered_target_family("horde_complete_{index:%d}_island", {
			category = "mission_survival",
			description = "loc_achievement_horde_complete_islands_description",
			icon = "content/ui/textures/icons/achievements/horde_achievements/horde_island_complete",
			stat_name = "game_mode_survival_islands_completed",
			title = "loc_achievement_horde_complete_islands_name",
			type = AchievementTypesLookup.increasing_stat,
			flags = {},
		}, {
			1,
			10,
			20,
			50,
		})

		achievement_definitions.horde_mortis_collect_one = {
			category = "mission_survival",
			description = "loc_achievement_horde_mortis_collect_one_description",
			stat_name = "game_mode_survival_mcguffin_returned",
			target = 1,
			title = "loc_achievement_horde_mortis_collect_one_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = path .. "horde_achievements/horde_memory_shard_one",
			flags = {
				AchievementFlags.hide_progress,
			},
		}
		achievement_definitions.horde_win_in_less_than_X = {
			category = "mission_survival",
			description = "loc_achievement_horde_win_in_less_than_X_description",
			stat_name = "game_mode_survival_game_end_flawless",
			target = 1,
			title = "loc_achievement_horde_win_in_less_than_X_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = path .. "horde_achievements/horde_speedrun_win",
			flags = {
				AchievementFlags.hide_progress,
			},
			loc_variables = {
				target = 25,
			},
		}
		achievement_definitions.horde_win_auric_no_ammo_pickups_or_health_station = {
			category = "mission_survival",
			description = "loc_achievement_horde_no_heal_description",
			title = "loc_achievement_horde_no_heal_title",
			type = AchievementTypesLookup.direct_unlock,
			icon = path .. "horde_achievements/horde_auric_win_no_ammo_pickup_or_health_station",
			flags = {
				AchievementFlags.hide_progress,
			},
		}
		achievement_definitions.horde_complete_all_maps = {
			category = "mission_survival",
			description = "loc_achievement_horde_complete_all_maps_description",
			target = 3,
			title = "loc_achievement_horde_complete_all_maps_name",
			type = AchievementTypesLookup.multi_stat,
			icon = path .. "horde_achievements/horde_island_complete_two_maps",
			stats = {
				horde_win_island_void = {
					increasing = true,
					target = 1,
				},
				horde_win_island_rooftops = {
					increasing = true,
					target = 1,
				},
				horde_win_island_machine = {
					increasing = true,
					target = 1,
				},
			},
			flags = {
				AchievementFlags.use_checkboxes,
			},
			loc_variables = {
				target = 3,
			},
		}

		local survival_classes = MissionBuffsAllowed.available_family_builds
		local icon_prefix = "content/ui/textures/icons/achievements/horde_achievements/horde_archetype_"

		for ii = 1, #survival_classes do
			local class_name = survival_classes[ii]
			local horde_win_all_archetype = string.format("horde_win_%s_archetype", class_name)
			local icon_name = string.format("%s%s", icon_prefix, class_name)
			local title = string.format("loc_achievement_horde_win_%s_archetype_name", class_name)
			local description = string.format("loc_achievement_horde_win_%s_archetype_description", class_name)

			achievement_definitions[horde_win_all_archetype] = {
				category = "mission_survival",
				target = 1,
				type = AchievementTypesLookup.increasing_stat,
				stat_name = horde_win_all_archetype,
				title = title,
				description = description,
				loc_variables = {
					class = class_name,
				},
				icon = icon_name,
				flags = {
					AchievementFlags.hide_progress,
				},
			}
		end

		achievement_definitions.horde_win_all_archetype = {
			category = "mission_survival",
			description = "loc_achievement_horde_win_families_group_x_description",
			icon = "content/ui/textures/icons/achievements/horde_achievements/horde_archetype_all",
			target = 5,
			title = "loc_achievement_horde_win_families_group_x_name",
			type = AchievementTypesLookup.meta,
			achievements = table.set({
				"horde_win_fire_archetype",
				"horde_win_electric_archetype",
				"horde_win_cowboy_archetype",
				"horde_win_elementalist_archetype",
				"horde_win_unkillable_archetype",
				"horde_win_critical_archetype",
				"horde_win_unstoppable_archetype",
			}),
			flags = {},
			loc_title_variables = {
				tier = 1,
			},
			loc_variables = {
				target = 5,
			},
		}
		achievement_definitions.horde_win_all_archetype_tier_two = {
			category = "mission_survival",
			description = "loc_achievement_horde_win_families_group_x_description",
			icon = "content/ui/textures/icons/achievements/horde_achievements/horde_archetype_all_2",
			target = 7,
			title = "loc_achievement_horde_win_families_group_x_name",
			type = AchievementTypesLookup.meta,
			achievements = table.set({
				"horde_win_fire_archetype",
				"horde_win_electric_archetype",
				"horde_win_cowboy_archetype",
				"horde_win_elementalist_archetype",
				"horde_win_unkillable_archetype",
				"horde_win_critical_archetype",
				"horde_win_unstoppable_archetype",
			}),
			flags = {},
			loc_title_variables = {
				tier = 2,
			},
			loc_variables = {
				target = 7,
			},
		}

		local function generate_vo_stats(name, num_vo, target)
			local stats = {}

			for i = 1, num_vo do
				local stat_name = string.format("backstory_%s_part_%s", name, i)

				stats[stat_name] = {
					increasing = true,
					target = target,
				}
			end

			return stats
		end

		local function generate_vo_stats_sorting(name, num_vo)
			local stats_sorting = {}

			for i = 1, num_vo do
				local stat_name = string.format("backstory_%s_part_%s", name, i)

				stats_sorting[#stats_sorting + 1] = stat_name
			end

			return stats_sorting
		end

		local vo_target = 1
		local morrow_num_vo = 11

		achievement_definitions.horde_morrow_story = {
			category = "mission_survival",
			description = "loc_horde_morrow_story_desc",
			icon = "content/ui/textures/icons/achievements/horde_achievements/horde_memo_morrow",
			title = "loc_horde_morrow_story_title",
			type = AchievementTypesLookup.multi_stat,
			target = morrow_num_vo,
			stats = generate_vo_stats("morrow", morrow_num_vo, vo_target),
			stats_sorting = generate_vo_stats_sorting("morrow", morrow_num_vo),
			flags = {
				AchievementFlags.use_checkboxes,
			},
			loc_variables = {
				target = vo_target,
			},
		}

		local zola_num_vo = 9

		achievement_definitions.horde_zola_story = {
			category = "mission_survival",
			description = "loc_horde_zola_story_desc",
			icon = "content/ui/textures/icons/achievements/horde_achievements/horde_memo_zola",
			title = "loc_horde_zola_story_title",
			type = AchievementTypesLookup.multi_stat,
			target = zola_num_vo,
			stats = generate_vo_stats("zola", zola_num_vo, vo_target),
			stats_sorting = generate_vo_stats_sorting("zola", zola_num_vo),
			flags = {
				AchievementFlags.use_checkboxes,
			},
			loc_variables = {
				target = vo_target,
			},
		}

		local brahms_num_vo = 10

		achievement_definitions.horde_brahms_story = {
			category = "mission_survival",
			description = "loc_horde_brahms_story_desc",
			icon = "content/ui/textures/icons/achievements/horde_achievements/horde_memo_brahms",
			title = "loc_horde_brahms_story_title",
			type = AchievementTypesLookup.multi_stat,
			target = brahms_num_vo,
			stats = generate_vo_stats("brahms", brahms_num_vo, vo_target),
			stats_sorting = generate_vo_stats_sorting("brahms", brahms_num_vo),
			flags = {
				AchievementFlags.use_checkboxes,
			},
			loc_variables = {
				target = vo_target,
			},
		}

		local zorin_num_vo = 2

		achievement_definitions.horde_zorin_story = {
			category = "mission_survival",
			description = "loc_horde_zorin_story_desc",
			icon = "content/ui/textures/icons/achievements/horde_achievements/horde_memo_zorin",
			title = "loc_horde_zorin_story_title",
			type = AchievementTypesLookup.multi_stat,
			target = zorin_num_vo,
			stats = generate_vo_stats("zorin", zorin_num_vo, vo_target),
			stats_sorting = generate_vo_stats_sorting("zorin", zorin_num_vo),
			flags = {
				AchievementFlags.use_checkboxes,
			},
			loc_variables = {
				target = vo_target,
			},
		}
		achievement_definitions.horde_mortis_collect_all = {
			category = "mission_survival",
			description = "loc_achievement_horde_mortis_collect_all_description",
			icon = "content/ui/textures/icons/achievements/horde_achievements/horde_memory_shard_collect_all",
			target = 4,
			title = "loc_achievement_horde_mortis_collect_all_name",
			type = AchievementTypesLookup.meta,
			achievements = table.set({
				"horde_morrow_story",
				"horde_zola_story",
				"horde_brahms_story",
				"horde_zorin_story",
			}),
			flags = {},
		}

		tiered_target_family("expeditions_extract_loot_total_{index:%d}", {
			category = "mission_expeditions",
			description = "loc_achievement_extract_loot_total_description",
			stat_name = "expedition_total_loot_extracted",
			title = "loc_achievement_extract_loot_total_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = path .. "expeditions_achievements/expeditions_extract_loot_total",
			flags = {},
		}, {
			40000,
			100000,
			250000,
		})
		tiered_target_family("expeditions_luggable_loot_deposit_{index:%d}", {
			category = "mission_expeditions",
			description = "loc_expeditions_luggable_loot_deposit_description",
			stat_name = "expedition_total_luggables_retrieved",
			title = "loc_expeditions_luggable_loot_deposit_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = path .. "expeditions_achievements/expeditions_luggable_loot_deposit",
			flags = {},
		}, {
			10,
			50,
			100,
		})

		achievement_definitions.expeditions_use_loot_converter = {
			category = "mission_expeditions",
			description = "loc_achievement_expeditions_use_loot_converter_description",
			title = "loc_achievement_expeditions_use_loot_converter_name",
			type = AchievementTypesLookup.direct_unlock,
			icon = path .. "expeditions_achievements/expeditions_use_loot_converter",
			flags = {},
		}
		achievement_definitions.expeditions_extract_with_luggable_loot = {
			category = "mission_expeditions",
			description = "loc_achievement_expeditions_extract_with_luggable_loot_description",
			title = "loc_achievement_expeditions_extract_with_luggable_loot_name",
			type = AchievementTypesLookup.direct_unlock,
			icon = path .. "expeditions_achievements/expeditions_extract_with_luggable_loot",
			flags = {},
		}
		achievement_definitions.expeditions_extract_at_last_location = {
			category = "mission_expeditions",
			description = "loc_achievement_expeditions_extract_at_last_location_description",
			stat_name = "expedition_last_location_extraction",
			target = 10,
			title = "loc_achievement_expeditions_extract_at_last_location_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = path .. "expeditions_achievements/expeditions_extract_at_last_location",
			flags = {},
		}
		achievement_definitions.expeditions_extract_at_last_location_full_team = {
			category = "mission_expeditions",
			description = "loc_achievement_expeditions_extract_at_last_location_full_team_description",
			stat_name = "expedition_last_location_extraction_full_team",
			target = 1,
			title = "loc_achievement_expeditions_extract_at_last_location_full_team_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = path .. "expeditions_achievements/expeditions_extract_at_last_location_full_team",
			flags = {
				AchievementFlags.hide_progress,
			},
		}
		achievement_definitions.expeditions_complete_exit_within = {
			category = "mission_expeditions",
			description = "loc_achievement_expeditions_complete_exit_within_description",
			title = "loc_achievement_expeditions_complete_exit_within_name",
			type = AchievementTypesLookup.direct_unlock,
			icon = path .. "expeditions_achievements/expeditions_complete_exit_within",
			flags = {},
		}
		achievement_definitions.expeditions_complete_extract_within = {
			category = "mission_expeditions",
			description = "loc_achievement_expeditions_complete_extract_within_description",
			title = "loc_achievement_expeditions_complete_extract_within_name",
			type = AchievementTypesLookup.direct_unlock,
			icon = path .. "expeditions_achievements/expeditions_complete_extract_within",
			flags = {},
		}

		tiered_target_family("expeditions_complete_opportunities_total_{index:%d}", {
			category = "mission_expeditions",
			description = "loc_achievement_expeditions_complete_opportunities_total_description",
			stat_name = "expedition_total_opportunities_completed",
			title = "loc_achievement_expeditions_complete_opportunities_total_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = path .. "expeditions_achievements/expeditions_complete_opportunities_total",
			flags = {},
		}, {
			5,
			25,
			50,
			200,
			500,
		})

		achievement_definitions.expeditions_return_stolen_loot = {
			category = "mission_expeditions",
			description = "loc_achievement_expeditions_return_stolen_loot_description",
			stat_name = "session_team_expedition_stolen_loot_recovered",
			target = 15,
			title = "loc_achievement_expeditions_return_stolen_loot_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = path .. "expeditions_achievements/expeditions_return_stolen_loot",
			flags = {},
		}
		achievement_definitions.expeditions_return_dropped_loot = {
			category = "mission_expeditions",
			description = "loc_achievement_expeditions_return_dropped_loot_description",
			stat_name = "session_team_expedition_dropped_loot_recovered",
			target = 15,
			title = "loc_achievement_expeditions_return_dropped_loot_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = path .. "expeditions_achievements/expeditions_return_dropped_loot",
			flags = {},
		}
		achievement_definitions.expeditions_complete_self_marked_opportunities = {
			category = "mission_expeditions",
			description = "loc_achievement_expeditions_complete_self_marked_opportunities_description",
			title = "loc_achievement_expeditions_complete_self_marked_opportunities_name",
			type = AchievementTypesLookup.direct_unlock,
			icon = path .. "expeditions_achievements/expeditions_complete_self_marked_opportunities",
			flags = {},
		}

		tiered_target_family("expeditions_spend_in_shop_{index:%d}", {
			category = "mission_expeditions",
			description = "loc_achievement_expeditions_spend_in_shop_description",
			stat_name = "expedition_total_spent_in_store",
			title = "loc_achievement_expeditions_spend_in_shop_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = path .. "expeditions_achievements/expeditions_spend_in_shop",
			flags = {},
		}, {
			100,
			500,
			1000,
			10000,
			20000,
		})
		tiered_target_family("expedition_unlock_nodes_{index:%d}", {
			category = "mission_expeditions",
			description = "loc_achievement_expeditions_unlock_nodes_description",
			stat_name = "expedition_meta_nodes_unlocked",
			title = "loc_achievement_expeditions_unlock_nodes_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = path .. "expeditions_achievements/expedition_unlock_nodes",
			flags = {},
		}, {
			1,
			6,
			18,
		})

		local expeditions_tutorial_penances = {
			expeditions_complete_exit_within = true,
			expeditions_complete_extract_within = true,
			expeditions_complete_opportunities_total_3 = true,
			expeditions_complete_self_marked_opportunities = true,
			expeditions_extract_at_last_location = true,
			expeditions_extract_at_last_location_full_team = true,
			expeditions_extract_with_luggable_loot = true,
			expeditions_luggable_loot_deposit_2 = true,
			expeditions_return_dropped_loot = true,
			expeditions_return_stolen_loot = true,
			expeditions_use_loot_converter = true,
		}

		family({
			category = "mission_expeditions",
			description = "loc_achievement_expeditions_expeditions_meta_tutorial_description",
			title = "loc_achievement_expeditions_meta_tutorial_name",
			type = AchievementTypesLookup.meta,
			icon = path .. "expeditions_achievements/expeditions_meta_tutorial",
			achievements = expeditions_tutorial_penances,
			flags = {},
		}, {
			id = "expeditions_meta_tutorial_{index:%d}",
			target = function (self, config)
				return config
			end,
		}, {
			6,
			10,
		})
	end

	achievement_definitions.mission_scavenge_samples = {
		category = "exploration_dust",
		description = "loc_achievement_mission_scavenge_samples_description",
		icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_challenge_0010",
		title = "loc_achievement_mission_scavenge_samples_name",
		type = AchievementTypesLookup.direct_unlock,
		flags = {},
		loc_variables = {
			target = 5,
		},
	}
	achievement_definitions.mission_propaganda_fan_kills = {
		category = "exploration_dust",
		description = "loc_achievement_mission_propganda_fan_kills_description",
		icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_challenge_0008",
		stat_name = "mission_propaganda_fan_kills",
		target = 10,
		title = "loc_achievement_mission_propganda_fan_kills_name",
		type = AchievementTypesLookup.increasing_stat,
		flags = {},
		loc_variables = {
			target = 10,
		},
	}
	achievement_definitions.mission_raid_bottles = {
		category = "exploration_entertainment",
		description = "loc_achievement_mission_raid_bottles_description",
		icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_challenge_0026",
		stat_name = "mission_raid_bottles_destroyed",
		target = 12,
		title = "loc_achievement_mission_raid_bottles_name",
		type = AchievementTypesLookup.increasing_stat,
		flags = {},
	}

	tiered_target_family("grimoire_recovered_{index:%d}", {
		category = "missions_general",
		description = "loc_achievement_mission_grimoire_recovery_description",
		icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_0031",
		stat_name = "grimoire_recovered_mission_won",
		title = "loc_achievement_mission_grimoire_recovery_name",
		type = AchievementTypesLookup.increasing_stat,
		flags = {},
	}, {
		1,
		10,
		25,
		45,
		75,
	})
	tiered_target_family("scripture_recovered_{index:%d}", {
		category = "missions_general",
		description = "loc_achievement_mission_scripture_recovery_description",
		icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_0030",
		stat_name = "scripture_recovered_mission_won",
		title = "loc_achievement_mission_scripture_recovery_name",
		type = AchievementTypesLookup.increasing_stat,
		flags = {},
	}, {
		1,
		10,
		30,
		60,
		100,
	})

	do
		local excluded_maps_for_puzzles = {
			core_research = true,
			op_no_mans_land = true,
			op_train = true,
			psykhanium = true,
			spillway = true,
		}

		for _, mission in ipairs(missions) do
			local mission_name = mission.name

			if not excluded_maps_for_puzzles[mission_name] then
				achievement_definitions["mission_zone_" .. mission.name .. "_mission_collectible_1"] = {
					description = "loc_achievement_level_collectible_description",
					target = 1,
					title = "loc_achievement_level_collectible_name",
					type = AchievementTypesLookup.increasing_stat,
					category = mission.category.puzzle,
					icon = mission.icon.collectible,
					flags = {
						AchievementFlags.hide_progress,
					},
					stat_name = string.format("mission_%s_collectible", mission.name),
					loc_title_variables = {
						mission_name = Localize(mission.local_variable),
					},
					loc_variables = {
						mission_name = Localize(mission.local_variable),
					},
				}
			end
		end

		local excluded_zones = {
			depths = true,
			horde = true,
			operations = true,
		}

		for _, zone in ipairs(AchievementMissionGroups.zone_meta) do
			if not excluded_zones[zone.name] then
				family({
					description = "loc_achievement_zone_wide_completion_description",
					type = AchievementTypesLookup.meta,
					icon = zone.icon,
					category = zone.category,
					flags = {},
					loc_title_variables = {
						zone_name = Localize(zone.local_variable),
					},
					loc_variables = {
						zone_name = Localize(zone.local_variable),
					},
				}, {
					title = "loc_achievement_zone_wide_completion_name",
					id = "group_mission_zone_wide_" .. zone.name .. "_completion",
					target = function (self, config)
						return #config
					end,
					achievements = function (self, config)
						return table.set(config)
					end,
				}, {
					zone.achievements,
				})
			end
		end
	end

	local category_name = "exploration_twins_mission"

	achievement_definitions.mission_twins_win = {
		description = "loc_achievement_mission_twins_win_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_twins_mission",
		stat_name = "mission_twins",
		target = 1,
		title = "loc_achievement_mission_twins_win_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_missing,
			AchievementFlags.hide_progress,
			AchievementFlags.hide_from_carousel,
		},
	}
	achievement_definitions.difficult_mission_twins_win = {
		description = "loc_achievement_difficult_mission_twins_win_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_twins_mission_level5",
		stat_name = "mission_twins",
		target = 5,
		title = "loc_achievement_difficult_mission_twins_win_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_missing,
			AchievementFlags.hide_progress,
			AchievementFlags.hide_from_carousel,
		},
	}
	achievement_definitions.difficult_mission_twins_hard_mode_win = {
		description = "loc_achievement_difficult_mission_twins_hard_mode_win_description",
		icon = nil,
		stat_name = "mission_twins_hard_mode",
		target = 1,
		title = "loc_achievement_difficult_mission_twins_hard_mode_win_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_missing,
			AchievementFlags.hide_progress,
			AchievementFlags.hide_from_carousel,
		},
	}
	achievement_definitions.mission_twins_secret = {
		description = "loc_achievement_mission_twins_unlocked_puzzle_description",
		icon = nil,
		stat_name = "mission_twins_secret_puzzle_trigger",
		target = 1,
		title = "loc_achievement_mission_twins_unlocked_puzzle_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_missing,
			AchievementFlags.hide_progress,
			AchievementFlags.hide_from_carousel,
		},
	}
	achievement_definitions.mission_twins_killed_successfully_within_x = {
		description = "loc_achievement_mission_twins_within_limit_name_description",
		icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_challenge_0023",
		stat_name = "mission_twins_killed_successfully_within_x",
		target = 1,
		title = "loc_achievement_mission_twins_within_limit_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_progress,
			AchievementFlags.hide_missing,
			AchievementFlags.hide_from_carousel,
		},
		loc_variables = {
			target = 5,
		},
	}
	achievement_definitions.mission_twins_killed_no_mines_triggered = {
		description = "loc_achievement_mission_twins_killed_no_mines_triggered_description",
		icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_challenge_0024",
		stat_name = "mission_twins_no_mines_triggered",
		target = 1,
		title = "loc_achievement_mission_twins_killed_no_mines_triggered_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_progress,
			AchievementFlags.hide_missing,
			AchievementFlags.hide_from_carousel,
		},
		loc_variables = {
			amount = 3,
		},
	}

	family({
		icon = "content/ui/textures/icons/achievements/campaigns/no_man_land_campaign_completed",
		target = 3,
		title = "loc_no_mans_land_completion_name",
		type = AchievementTypesLookup.multi_stat,
		category = category_name,
		flags = {
			AchievementFlags.use_checkboxes,
		},
	}, {
		id = "no_man_land_campaign_completed_{index:%d}",
		description = _override_with_config("description"),
		loc_variables = {
			difficulty = _override_with_config("difficulty"),
		},
		stats = {
			circumstance_story_nomansland_01_max_difficulty = {
				increasing = _override_with_value(true),
				target = _override_with_config("target"),
			},
			circumstance_story_nomansland_02_max_difficulty = {
				increasing = _override_with_value(true),
				target = _override_with_config("target"),
			},
			circumstance_story_nomansland_03_max_difficulty = {
				increasing = _override_with_value(true),
				target = _override_with_config("target"),
			},
		},
	}, {
		{
			description = "loc_no_mans_land_completion_easy_description",
			difficulty = "",
			target = 1,
		},
		{
			description = "loc_no_mans_land_completion_description",
			target = 4,
			difficulty = Localize("loc_achievement_difficulty_04"),
		},
		{
			description = "loc_no_mans_land_completion_description",
			target = 6,
			difficulty = Localize("loc_group_finder_difficulty_auric"),
		},
	})
	family({
		icon = "content/ui/textures/icons/achievements/campaigns/spillway_campaign_completed",
		target = 3,
		title = "loc_spillway_completion_name",
		type = AchievementTypesLookup.multi_stat,
		category = category_name,
		flags = {
			AchievementFlags.use_checkboxes,
		},
	}, {
		id = "spillway_campaign_completed_{index:%d}",
		description = _override_with_config("description"),
		loc_variables = {
			difficulty = _override_with_config("difficulty"),
		},
		stats = {
			circumstance_story_spillway_01_max_difficulty = {
				increasing = _override_with_value(true),
				target = _override_with_config("target"),
			},
			circumstance_story_spillway_02_max_difficulty = {
				increasing = _override_with_value(true),
				target = _override_with_config("target"),
			},
			circumstance_story_spillway_03_max_difficulty = {
				increasing = _override_with_value(true),
				target = _override_with_config("target"),
			},
		},
	}, {
		{
			description = "loc_spillway_completion_easy_description",
			difficulty = "",
			target = 1,
		},
		{
			description = "loc_spillway_completion_description",
			target = 4,
			difficulty = Localize("loc_achievement_difficulty_04"),
		},
		{
			description = "loc_spillway_completion_description",
			target = 6,
			difficulty = Localize("loc_group_finder_difficulty_auric"),
		},
	})
end

do
	local category_name = "account"

	old_numeric_target_family("multi_class_{index:%d}", {
		description = "loc_achievement_multi_class_x_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0079",
		type = AchievementTypesLookup.meta,
		achievements = table.set({
			"rank_veteran_2_6",
			"rank_zealot_2_6",
			"rank_psyker_2_6",
			"rank_ogryn_2_6",
			"rank_adamant_2_6",
			"rank_broker_2_6",
			"rank_cryptic_2_6",
			"rank_dauntless_2_6",
		}),
		category = category_name,
		flags = {},
	}, {
		2,
		4,
	})

	local function _generate_class_meta_targets(max_target)
		local target = {
			5,
			15,
			25,
			35,
			45,
		}

		for i = #target, 1, -1 do
			if max_target < target[i] then
				target[i] = max_target

				if target[i] == target[i + 1] then
					table.remove(target, i + 1)
				end
			else
				break
			end
		end

		return function (index)
			return target[index]
		end, #target
	end

	for _, class in ipairs(AchievementClassGroups.classes) do
		local target, num_targets = _generate_class_meta_targets(#class.achievements)
		local configs = {}

		for i = 1, num_targets do
			configs[i] = class.achievements
		end

		family({
			description = "loc_achievement_class_meta_description",
			title = "loc_achievement_class_meta_name",
			type = AchievementTypesLookup.meta,
			icon = class.icon,
			category = class.category,
			flags = {},
			loc_title_variables = {
				class_name = Localize(class.local_variable),
			},
			loc_variables = {
				class_name = Localize(class.local_variable),
			},
		}, {
			id = "group_mission_class_" .. class.name .. "_completion_{index:%d}",
			target = target,
			achievements = function (self, config)
				return table.set(config)
			end,
		}, {
			unpack(configs),
		})
	end
end

do
	local category_name = "account"

	achievement_definitions.prologue = {
		description = "loc_achievement_prologue_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0080",
		title = "loc_achievement_prologue_name",
		type = AchievementTypesLookup.direct_unlock,
		category = category_name,
		flags = {},
	}
	achievement_definitions.basic_training = {
		description = "loc_achievement_basic_training_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0081",
		title = "loc_achievement_basic_training_name",
		type = AchievementTypesLookup.direct_unlock,
		category = category_name,
		flags = {},
	}
	achievement_definitions.unlock_gadgets = {
		description = "loc_achievement_unlock_gadgets_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0077",
		title = "loc_achievement_unlock_gadgets_name",
		type = AchievementTypesLookup.direct_unlock,
		category = category_name,
		flags = {},
	}
	achievement_definitions.unlock_contracts = {
		description = "loc_achievement_unlock_contracts_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0104",
		title = "loc_achievement_unlock_contracts_name",
		type = AchievementTypesLookup.direct_unlock,
		category = category_name,
		flags = {},
	}
	achievement_definitions.unlock_crafting = {
		description = "loc_achievement_unlock_crafting_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0105",
		title = "loc_achievement_unlock_crafting_name",
		type = AchievementTypesLookup.direct_unlock,
		category = category_name,
		flags = {},
	}

	old_numeric_target_family("path_of_trust_{index:%d}", {
		description = "loc_achievement_path_of_trust_x_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0082",
		type = AchievementTypesLookup.direct_unlock,
		category = category_name,
		flags = {},
	}, {
		1,
		2,
		3,
		4,
		5,
		6,
	})
end

do
	local category_name = "teamplay"

	old_numeric_target_family("revive_{index:%d}", {
		description = "loc_achievement_revive_x_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0083",
		stat_name = "total_player_rescues",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}, {
		10,
		50,
		100,
		250,
		500,
	})
	old_numeric_target_family("assists_{index:%d}", {
		description = "loc_achievement_assists_x_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0084",
		stat_name = "total_player_assists",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}, {
		10,
		50,
		100,
		500,
		1000,
	})

	achievement_definitions.flawless_team = {
		description = "loc_achievement_flawless_team_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0085",
		stat_name = "team_flawless_missions",
		target = 100,
		title = "loc_achievement_flawless_team_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}
	achievement_definitions.coherency_toughness = {
		description = "loc_achievement_coherency_toughness_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0086",
		stat_name = "total_coherency_toughness",
		target = 2000,
		title = "loc_achievement_coherency_toughness_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}
	achievement_definitions.revive_all = {
		description = "loc_achievement_revive_all_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0087",
		stat_name = "max_different_players_rescued",
		target = 3,
		title = "loc_achievement_revive_all_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_from_carousel,
		},
	}

	old_numeric_target_family("deployables_{index:%d}", {
		description = "loc_achievement_deployables_x_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0076",
		stat_name = "total_deployables_placed",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}, {
		25,
		50,
		100,
		250,
		500,
	})

	achievement_definitions.group_cooperation = {
		description = "loc_achievement_group_cooperation_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0088",
		target = 5,
		title = "loc_achievement_group_cooperation_name",
		type = AchievementTypesLookup.meta,
		achievements = table.set({
			"revive_3",
			"assists_3",
			"flawless_team",
			"coherency_toughness",
			"deployables_3",
		}),
		category = category_name,
		flags = {},
	}
	achievement_definitions.total_syringes_used = {
		description = "loc_achievement_total_syringes_used_description",
		stat_name = "total_syringes_used",
		target = 20,
		title = "loc_achievement_total_syringes_used_name",
		type = AchievementTypesLookup.increasing_stat,
		icon = path .. "havoc_achievements/havoc_mission_total_syringes",
		category = category_name,
		flags = {},
	}
	achievement_definitions.elites_and_specials_killed_using_red_stimm = {
		description = "loc_achievement_elites_and_specials_killed_using_red_stimm_description",
		stat_name = "total_kills_gained_while_using_red_stimm",
		target = 50,
		title = "loc_achievement_elites_and_specials_killed_using_red_stimm_name",
		type = AchievementTypesLookup.increasing_stat,
		icon = path .. "havoc_achievements/havoc_mission_use_red_stim",
		category = category_name,
		flags = {},
	}
	achievement_definitions.corruption_healed_using_green_stimm = {
		description = "loc_achievement_corruption_healed_using_green_stimm_description",
		stat_name = "corruption_healed_with_green_stimm",
		target = 1000,
		title = "loc_achievement_corruption_healed_using_green_stimm_stimm_name",
		type = AchievementTypesLookup.increasing_stat,
		icon = path .. "havoc_achievements/havoc_mission_use_green_stim",
		category = category_name,
		flags = {},
	}
	achievement_definitions.ability_time_saved_using_yellow_stimm = {
		description = "loc_achievement_ability_time_saved_using_yellow_stimm_description",
		stat_name = "ability_time_saved_by_yellow_stimm",
		target = 1000,
		title = "loc_achievement_ability_time_saved_using_yellow_stimm_name",
		type = AchievementTypesLookup.increasing_stat,
		icon = path .. "havoc_achievements/havoc_mission_use_yellow_stim",
		category = category_name,
		flags = {},
	}
	achievement_definitions.horde_kills_during_blue_stimm = {
		description = "loc_achievement_horde_kills_during_blue_stimm_description",
		stat_name = "total_kills_gained_while_using_blue_stimm",
		target = 1000,
		title = "loc_achievement_horde_kills_during_blue_stimm_name",
		type = AchievementTypesLookup.increasing_stat,
		icon = path .. "havoc_achievements/havoc_mission_use_blue_stim",
		category = category_name,
		flags = {},
	}
end

do
	local category_name = "offensive"

	tiered_target_family("enemies_killed_by_barrels_{index:%d}", {
		description = "loc_achievement_enemies_killed_by_barrels_description",
		stat_name = "enemies_killed_with_barrels",
		title = "loc_achievement_enemies_killed_by_barrels_name",
		type = AchievementTypesLookup.increasing_stat,
		icon = path .. "achievement_icon_0128",
		category = category_name,
		flags = {},
	}, {
		100,
		250,
		500,
		1000,
		2500,
	})
	tiered_target_family("enemies_killed_by_poxburster_{index:%d}", {
		description = "loc_achievement_enemies_killed_by_poxburster_description",
		stat_name = "enemies_killed_with_poxburster_explosion",
		title = "loc_achievement_enemies_killed_by_poxburster_name",
		type = AchievementTypesLookup.increasing_stat,
		icon = path .. "achievement_icon_0123",
		category = category_name,
		flags = {},
	}, {
		10,
		50,
		100,
	})

	achievement_definitions.team_win_without_ally_downed_longer_then_x = {
		description = "loc_achievement_team_win_without_ally_downed_longer_then_x_description",
		icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_0029",
		stat_name = "team_win_without_ally_downed_longer_then_x",
		target = 1,
		title = "loc_achievement_team_win_without_ally_downed_longer_then_x_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_progress,
		},
		loc_variables = {
			downed_times = 5,
		},
	}

	for _, breed in ipairs(AchievementBreedGroups.special_and_elite_breed_lookup) do
		tiered_target_family("amount_of_" .. breed.name .. "_killed_{index:%d}", {
			category = "bestiary",
			description = "loc_achievement_amount_of_x_description",
			title = "loc_achievement_amount_of_x_name",
			type = AchievementTypesLookup.increasing_stat,
			icon = breed.icon,
			stat_name = string.format("x_amount_of_%s_killed", breed.name),
			flags = {},
			loc_variables = {
				breed = Localize(breed.local_variable),
			},
			loc_title_variables = {
				breed = Localize(breed.title_local_variable),
			},
		}, {
			breed.targets[1],
			breed.targets[2],
			breed.targets[3],
			breed.targets[4],
			breed.targets[5],
		})
	end

	tiered_target_family("enemies_{index:%d}", {
		description = "loc_achievement_enemies_x_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0089",
		stat_name = "total_kills",
		title = "loc_achievement_enemies_x_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}, {
		1000,
		40000,
		100000,
		250000,
		500000,
		750000,
		1000000,
	})

	achievement_definitions.consecutive_headshots = {
		description = "loc_achievement_consecutive_headshots_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0090",
		stat_name = "max_head_shot_in_a_row",
		target = 20,
		title = "loc_achievement_consecutive_headshots_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}

	old_numeric_target_family("boss_fast_{index:%d}", {
		description = "loc_achievement_boss_fast_x_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0091",
		stat_name = "fastest_boss_kill",
		type = AchievementTypesLookup.decreasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_from_carousel,
		},
	}, {
		60,
		20,
		5,
	})
	old_numeric_target_family("fast_enemies_{index:%d}", {
		description = "loc_achievement_fast_enemies_x_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0092",
		stat_name = "max_kills_last_60_sec",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_from_carousel,
		},
		loc_variables = {
			time_window = 30,
		},
	}, {
		60,
		90,
		120,
	})

	achievement_definitions.enemies_climbing = {
		description = "loc_achievement_enemies_climbing_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0093",
		stat_name = "kill_climbing",
		target = 50,
		title = "loc_achievement_enemies_climbing_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}

	old_numeric_target_family("fast_headshot_{index:%d}", {
		description = "loc_achievement_fast_headshot_x_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0094",
		stat_name = "max_head_shot_kills_last_10_sec",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_from_carousel,
		},
		loc_variables = {
			time_window = 10,
		},
	}, {
		3,
		7,
		15,
	})

	achievement_definitions.group_offence = {
		description = "loc_achievement_group_offence_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0088",
		target = 6,
		title = "loc_achievement_group_offence_name",
		type = AchievementTypesLookup.meta,
		achievements = table.set({
			"enemies_2",
			"consecutive_headshots",
			"boss_fast_2",
			"fast_enemies_2",
			"enemies_climbing",
			"fast_headshot_2",
		}),
		category = category_name,
		flags = {},
	}
end

do
	local category_name = "defensive"

	old_numeric_target_family("fast_blocks_{index:%d}", {
		description = "loc_achievement_fast_blocks_x_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0096",
		stat_name = "max_damage_blocked_last_20_sec",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_from_carousel,
		},
		loc_variables = {
			time_window = 10,
		},
	}, {
		400,
		600,
		900,
	})
	old_numeric_target_family("consecutive_dodge_{index:%d}", {
		description = "loc_achievement_consecutive_dodge_x_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0097",
		stat_name = "max_dodges_in_a_row",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_from_carousel,
		},
	}, {
		7,
		12,
		20,
	})
	old_numeric_target_family("flawless_mission_{index:%d}", {
		description = "loc_achievement_flawless_mission_x_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0098",
		stat_name = "max_flawless_mission_in_a_row",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}, {
		5,
		10,
		15,
	})

	achievement_definitions.total_sprint_dodges = {
		description = "loc_achievement_total_sprint_dodges_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0099",
		stat_name = "total_sprint_dodges",
		target = 99,
		title = "loc_achievement_total_sprint_dodges_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}
	achievement_definitions.slide_dodge = {
		description = "loc_achievement_slide_dodge_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0100",
		stat_name = "total_slide_dodges",
		target = 1,
		title = "loc_achievement_slide_dodge_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_progress,
		},
	}
	achievement_definitions.melee_toughness = {
		description = "loc_achievement_melee_toughness_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0101",
		stat_name = "total_melee_toughness_regen",
		target = 40000,
		title = "loc_achievement_melee_toughness_name",
		type = AchievementTypesLookup.increasing_stat,
		category = category_name,
		flags = {},
	}
	achievement_definitions.mission_no_damage = {
		description = "loc_achievement_mission_no_damage_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0102",
		stat_name = "lowest_damage_taken_on_win",
		target = 1,
		title = "loc_achievement_mission_no_damage_name",
		type = AchievementTypesLookup.decreasing_stat,
		category = category_name,
		flags = {},
	}
	achievement_definitions.group_defence = {
		description = "loc_achievement_group_defence_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0103",
		target = 7,
		title = "loc_achievement_group_defence_name",
		type = AchievementTypesLookup.meta,
		achievements = table.set({
			"fast_blocks_2",
			"consecutive_dodge_2",
			"flawless_mission_1",
			"total_sprint_dodges",
			"slide_dodge",
			"melee_toughness",
			"mission_no_damage",
		}),
		category = category_name,
		flags = {},
	}
end

achievement_definitions = _achievement_data

for _, definition in pairs(achievement_definitions) do
	definition.flags = table.set(definition.flags)
end

for id, definition in pairs(achievement_definitions) do
	local platform_id = XboxLivePlatformAchievements.backend_to_platform[id]

	if platform_id ~= nil then
		definition.xbox = {
			id = platform_id,
			show_progress = not not XboxLivePlatformAchievements.show_progress[platform_id],
		}
	end
end

for id, definition in pairs(achievement_definitions) do
	local platform_id = SteamPlatformAchievements.backend_to_platform[id]

	if platform_id ~= nil then
		definition.steam = {
			id = platform_id,
			stat_id = SteamPlatformAchievements.platform_to_stat[platform_id],
		}
	end
end

for id, definition in pairs(achievement_definitions) do
	local platform_id = PsnPlatformAchievements.backend_to_platform[id]

	if platform_id ~= nil then
		definition.psn = {
			id = platform_id,
			show_progress = not not PsnPlatformAchievements.show_progress[platform_id],
		}
	end
end

return settings("AchievementDefinitionsOld", achievement_definitions)
