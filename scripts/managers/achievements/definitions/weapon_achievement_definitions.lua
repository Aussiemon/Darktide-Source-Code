-- chunkname: @scripts/managers/achievements/definitions/weapon_achievement_definitions.lua

local AchievementManipulation = require("scripts/managers/achievements/utility/achievement_manipulation")
local AchievementTypes = require("scripts/managers/achievements/achievement_types")
local AchievementWeaponGroups = require("scripts/settings/achievements/achievement_weapon_groups")
local ACHIEVEMENT_TYPES_LOOKUP = table.enum(unpack(table.keys(AchievementTypes)))

local function _add_weapon_achievement_definitions(achievement_definition_data)
	do
		local category_name = "weapons"

		achievement_definition_data:add_achievement_family({
			description = "loc_achievement_total_mastery_description",
			icon = "content/ui/textures/icons/achievements/weapon_achievements/weapon_achievements_icon_0003",
			stat_name = "mastery_track_levels",
			title = "loc_achievement_total_mastery_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {},
		}, {
			id = "mastery_complete_total_mastery_levels_{index:%d}",
			loc_title_variables = {
				rank = AchievementManipulation.override_with_index,
			},
			loc_variables = {
				level = AchievementManipulation.override_with_config("target"),
			},
			target = AchievementManipulation.override_with_config("target"),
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
		achievement_definition_data:add_achievement_family({
			description = "loc_achievement_total_blessings_unlocked_description",
			icon = "content/ui/textures/icons/achievements/weapon_achievements/weapon_achievements_icon_0001",
			stat_name = "crafting_unique_traits_seen",
			title = "loc_achievement_total_blessings_unlocked_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {},
		}, {
			id = "blessings_unlocked_{index:%d}",
			loc_title_variables = {
				rank = AchievementManipulation.override_with_index,
			},
			loc_variables = {
				amount = AchievementManipulation.override_with_config("target"),
			},
			target = AchievementManipulation.override_with_config("target"),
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
		achievement_definition_data:add_achievement_family({
			description = "loc_achievement_expertise_level_description",
			icon = "content/ui/textures/icons/achievements/weapon_achievements/weapon_achievements_icon_0005",
			title = "loc_achievement_expertise_level_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.direct_unlock,
			category = category_name,
			flags = {},
		}, {
			id = "expertise_tiers_reached_{index:%d}",
			loc_title_variables = {
				rank = AchievementManipulation.override_with_index,
			},
			loc_variables = {
				level = AchievementManipulation.override_with_config("target"),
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
		achievement_definition_data:add_single_achievement("primary_weapon_max_expertise", {
			description = "loc_achievement_primary_weapon_max_expertise_description",
			icon = "content/ui/textures/icons/achievements/weapon_achievements/weapon_achievements_icon_0004",
			stat_name = "expertise_reached_50_primary",
			title = "loc_achievement_primary_weapon_max_expertise_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.direct_unlock,
			loc_variables = {
				level = 500,
			},
			category = category_name,
			flags = {},
		})
		achievement_definition_data:add_single_achievement("secondary_weapon_max_expertise", {
			description = "loc_achievement_secondary_weapon_max_expertise_description",
			icon = "content/ui/textures/icons/achievements/weapon_achievements/weapon_achievements_icon_0002",
			stat_name = "expertise_reached_50_secondary",
			title = "loc_achievement_secondary_weapon_max_expertise_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.direct_unlock,
			loc_variables = {
				level = 500,
			},
			category = category_name,
			flags = {},
		})
	end

	local category_name = "mastery"
	local weapons = AchievementWeaponGroups.weapons

	for _, weapon in ipairs(weapons) do
		local achievement_name = "mastery_complete_" .. weapon.pattern
		local pattern_name_string = weapon.pattern_name_string or string.format("loc_weapon_family_%s_m1", weapon.pattern)
		local localized_pattern_name = Localize(pattern_name_string)
		local icon_name = string.format("content/ui/textures/icons/achievements/weapon_achievements/%s_mastery", weapon.pattern)

		achievement_definition_data:add_single_achievement(achievement_name, {
			description = "loc_achievement_max_mastery_description",
			title = "loc_achievement_max_mastery_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.direct_unlock,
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
		})
	end
end

return _add_weapon_achievement_definitions
