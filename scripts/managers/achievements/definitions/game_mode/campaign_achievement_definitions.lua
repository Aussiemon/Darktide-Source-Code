-- chunkname: @scripts/managers/achievements/definitions/game_mode/campaign_achievement_definitions.lua

local AchievementFlags = require("scripts/settings/achievements/achievement_flags")
local AchievementManipulation = require("scripts/managers/achievements/utility/achievement_manipulation")
local AchievementTypes = require("scripts/managers/achievements/achievement_types")
local ACHIEVEMENT_TYPES_LOOKUP = table.enum(unpack(table.keys(AchievementTypes)))

local function _add_campaign_mission_achievement_definitions(achievement_definition_data)
	local category_name = "exploration_twins_mission"

	achievement_definition_data:add_single_achievement("mission_twins_win", {
		description = "loc_achievement_mission_twins_win_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_twins_mission",
		stat_name = "mission_twins",
		target = 1,
		title = "loc_achievement_mission_twins_win_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_missing,
			AchievementFlags.hide_progress,
			AchievementFlags.hide_from_carousel,
		},
	})
	achievement_definition_data:add_single_achievement("difficult_mission_twins_win", {
		description = "loc_achievement_difficult_mission_twins_win_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_twins_mission_level5",
		stat_name = "mission_twins",
		target = 5,
		title = "loc_achievement_difficult_mission_twins_win_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_missing,
			AchievementFlags.hide_progress,
			AchievementFlags.hide_from_carousel,
		},
	})
	achievement_definition_data:add_single_achievement("difficult_mission_twins_hard_mode_win", {
		description = "loc_achievement_difficult_mission_twins_hard_mode_win_description",
		icon = nil,
		stat_name = "mission_twins_hard_mode",
		target = 1,
		title = "loc_achievement_difficult_mission_twins_hard_mode_win_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_missing,
			AchievementFlags.hide_progress,
			AchievementFlags.hide_from_carousel,
		},
	})
	achievement_definition_data:add_single_achievement("mission_twins_secret", {
		description = "loc_achievement_mission_twins_unlocked_puzzle_description",
		icon = nil,
		stat_name = "mission_twins_secret_puzzle_trigger",
		target = 1,
		title = "loc_achievement_mission_twins_unlocked_puzzle_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_missing,
			AchievementFlags.hide_progress,
			AchievementFlags.hide_from_carousel,
		},
	})
	achievement_definition_data:add_single_achievement("mission_twins_killed_successfully_within_x", {
		description = "loc_achievement_mission_twins_within_limit_name_description",
		icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_challenge_0023",
		stat_name = "mission_twins_killed_successfully_within_x",
		target = 1,
		title = "loc_achievement_mission_twins_within_limit_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_progress,
			AchievementFlags.hide_missing,
			AchievementFlags.hide_from_carousel,
		},
		loc_variables = {
			target = 5,
		},
	})
	achievement_definition_data:add_single_achievement("mission_twins_killed_no_mines_triggered", {
		description = "loc_achievement_mission_twins_killed_no_mines_triggered_description",
		icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_challenge_0024",
		stat_name = "mission_twins_no_mines_triggered",
		target = 1,
		title = "loc_achievement_mission_twins_killed_no_mines_triggered_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_progress,
			AchievementFlags.hide_missing,
			AchievementFlags.hide_from_carousel,
		},
		loc_variables = {
			amount = 3,
		},
	})
	achievement_definition_data:add_achievement_family({
		icon = "content/ui/textures/icons/achievements/campaigns/no_man_land_campaign_completed",
		target = 3,
		title = "loc_no_mans_land_completion_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		category = category_name,
		flags = {
			AchievementFlags.use_checkboxes,
		},
	}, {
		id = "no_man_land_campaign_completed_{index:%d}",
		description = AchievementManipulation.override_with_config("description"),
		loc_variables = {
			difficulty = AchievementManipulation.override_with_config("difficulty"),
		},
		stats = {
			circumstance_story_nomansland_01_max_difficulty = {
				increasing = AchievementManipulation.override_with_value(true),
				target = AchievementManipulation.override_with_config("target"),
			},
			circumstance_story_nomansland_02_max_difficulty = {
				increasing = AchievementManipulation.override_with_value(true),
				target = AchievementManipulation.override_with_config("target"),
			},
			circumstance_story_nomansland_03_max_difficulty = {
				increasing = AchievementManipulation.override_with_value(true),
				target = AchievementManipulation.override_with_config("target"),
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
	achievement_definition_data:add_achievement_family({
		icon = "content/ui/textures/icons/achievements/campaigns/spillway_campaign_completed",
		target = 3,
		title = "loc_spillway_completion_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		category = category_name,
		flags = {
			AchievementFlags.use_checkboxes,
		},
	}, {
		id = "spillway_campaign_completed_{index:%d}",
		description = AchievementManipulation.override_with_config("description"),
		loc_variables = {
			difficulty = AchievementManipulation.override_with_config("difficulty"),
		},
		stats = {
			circumstance_story_spillway_01_max_difficulty = {
				increasing = AchievementManipulation.override_with_value(true),
				target = AchievementManipulation.override_with_config("target"),
			},
			circumstance_story_spillway_02_max_difficulty = {
				increasing = AchievementManipulation.override_with_value(true),
				target = AchievementManipulation.override_with_config("target"),
			},
			circumstance_story_spillway_03_max_difficulty = {
				increasing = AchievementManipulation.override_with_value(true),
				target = AchievementManipulation.override_with_config("target"),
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

return _add_campaign_mission_achievement_definitions
