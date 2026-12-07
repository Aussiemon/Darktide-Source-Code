-- chunkname: @scripts/managers/achievements/utility/archetype_achievements.lua

local AchievementFlags = require("scripts/settings/achievements/achievement_flags")
local AchievementManipulation = require("scripts/managers/achievements/utility/achievement_manipulation")
local AchievementTweakData = require("scripts/managers/achievements/achievement_tweak_data")
local AchievementTypes = require("scripts/managers/achievements/achievement_types")
local MissionTypes = require("scripts/settings/mission/mission_types")
local ArchetypeAchievements = {}
local _generate_mission_difficulties, _generate_mission_difficulties_sorting

local function _sort_adventure_missions()
	local sorted_list = {}

	for _, mission_type in pairs(MissionTypes) do
		local ii = mission_type.index

		if ii then
			sorted_list[ii] = mission_type
		end
	end

	return sorted_list
end

local ACHIEVEMENT_TYPES_LOOKUP = table.enum(unpack(table.keys(AchievementTypes)))
local ADVENTURE_MISSION_TYPES = _sort_adventure_missions()
local GENERIC_MISSION_TARGETS = {
	5,
	25,
	50,
	75,
	100,
}
local RANK_TARGETS = {
	5,
	10,
	15,
	20,
	25,
	30,
}

ArchetypeAchievements.generate_base_archetype_achievements = function (achievement_definitions, archetype_name, archetype_category_name, category_progression, category_abilities, achievement_icons, legacy_group_class_targets, group_class_targets)
	achievement_definitions:add_tiered_target_achievement_family(string.format("rank_%s_2", archetype_name) .. "_{index:%d}", {
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		title = string.format("loc_achievement_rank_%s_2_x_name", archetype_name),
		description = string.format("loc_achievement_rank_%s_2_x_description", archetype_name),
		icon = achievement_icons.rank,
		stat_name = string.format("max_rank_%s", archetype_name),
		category = category_progression,
		flags = {},
	}, RANK_TARGETS)
	achievement_definitions:add_tiered_target_achievement_family(string.format("missions_%s_2", archetype_name) .. "_{index:%d}", {
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		title = string.format("loc_achievement_missions_%s_2_x_name", archetype_name),
		description = string.format("loc_achievement_missions_%s_2_x_description", archetype_name),
		icon = achievement_icons.missions,
		stat_name = string.format("missions_%s_2", archetype_name),
		category = category_progression,
		flags = {},
	}, GENERIC_MISSION_TARGETS)
	achievement_definitions:add_achievement_family({
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		icon = achievement_icons.missions_objective,
		category = category_progression,
		target = #ADVENTURE_MISSION_TYPES,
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
	achievement_definitions:add_achievement_family({
		target = 1,
		title = "loc_achievement_complete_missions_easy_difficulty_x_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		icon = achievement_icons.mission_easy_difficulty,
		category = category_progression,
		flags = {
			AchievementFlags.hide_progress,
		},
	}, {
		description = "loc_achievement_complete_missions_difficulty_{index:%d}_description",
		id = string.format("missions_%s_2_easy_difficulty", archetype_name) .. "_{index:%d}",
		stat_name = string.format("missions_%s_2_difficulty", archetype_name) .. "_{index:%d}",
		loc_title_variables = AchievementManipulation.generate_tier_localization(),
	}, {
		{},
		{},
		{},
		{},
		{},
	})
	achievement_definitions:add_achievement_family({
		target = 5,
		title = "loc_achievement_complete_missions_medium_difficulty_x_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		icon = achievement_icons.mission_medium_difficulty,
		category = category_progression,
		flags = {},
	}, {
		description = "loc_achievement_complete_missions_difficulty_{index:%d}_description",
		id = string.format("missions_%s_2_medium_difficulty", archetype_name) .. "_{index:%d}",
		stat_name = string.format("missions_%s_2_difficulty", archetype_name) .. "_{index:%d}",
		loc_title_variables = AchievementManipulation.generate_tier_localization(),
	}, {
		{},
		{},
		{},
		{},
		{},
	})
	achievement_definitions:add_achievement_family({
		target = 2,
		type = ACHIEVEMENT_TYPES_LOOKUP.meta,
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
	achievement_definitions:add_achievement_family({
		target = 2,
		type = ACHIEVEMENT_TYPES_LOOKUP.meta,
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
		achievement_definitions:add_achievement_family({
			title = "loc_achievement_group_class_challenges_x_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.meta,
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
			loc_title_variables = AchievementManipulation.generate_tier_localization(),
		}, legacy_group_class_targets)
	end

	if group_class_targets then
		achievement_definitions:add_achievement_family({
			type = ACHIEVEMENT_TYPES_LOOKUP.meta,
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

ArchetypeAchievements.generate_main_talent_stats = function (achievement_definitions, archetype, category_challenges, icon)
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

	achievement_definitions:add_single_achievement(archetype .. "_complete_mission_with_all_main_talents", {
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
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
	})
end

ArchetypeAchievements.generate_game_mode_stats = function (achievement_definitions, archetype, category_challenges, icon)
	achievement_definitions:add_single_achievement(archetype .. "_win_in_all_game_modes", {
		target = 3,
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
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
	})
end

function _generate_mission_difficulties(archetype_name)
	return function (index, config)
		local difficulty = config.difficulty
		local stats = {}

		for ii = 1, #ADVENTURE_MISSION_TYPES do
			local mission_type = ADVENTURE_MISSION_TYPES[ii]
			local stat_name = string.format("mission_type_%s_max_difficulty_%s", mission_type.index, archetype_name)

			stats[stat_name] = {
				increasing = true,
				target = difficulty,
			}
		end

		return stats
	end
end

function _generate_mission_difficulties_sorting(archetype_name)
	return function (index, config)
		local stats_sorting = {}

		for ii = 1, #ADVENTURE_MISSION_TYPES do
			local mission_type = ADVENTURE_MISSION_TYPES[ii]
			local stat_name = string.format("mission_type_%s_max_difficulty_%s", mission_type.index, archetype_name)

			stats_sorting[#stats_sorting + 1] = stat_name
		end

		return stats_sorting
	end
end

return ArchetypeAchievements
