-- chunkname: @scripts/managers/achievements/achievement_definitions_new.lua

local AchievementDefinitionData = require("scripts/managers/achievements/utility/achievement_definition_data")
local ArchetypeSettings = require("scripts/settings/archetype/archetype_settings")
local BASE_PATH = "scripts/managers/achievements/definitions/"

local function _create_achievement_definitions()
	local definition_functions = {
		require(BASE_PATH .. "account_achievement_definitions"),
		require(BASE_PATH .. "enemy_achievement_definitions"),
		require(BASE_PATH .. "gameplay_achievement_definitions"),
		require(BASE_PATH .. "weapon_achievement_definitions"),
		require(BASE_PATH .. "game_mode/adventure_achievement_definitions"),
		require(BASE_PATH .. "game_mode/campaign_achievement_definitions"),
		require(BASE_PATH .. "game_mode/expedition_achievement_definitions"),
		require(BASE_PATH .. "game_mode/horde_achievement_definitions"),
	}
	local archetype_names = ArchetypeSettings.archetype_names_array

	for ii = 1, #archetype_names do
		local archetype_name = archetype_names[ii]
		local path = string.format(BASE_PATH .. "archetype/%s_achievement_definitions", archetype_name)
		local exists = Application.can_get_resource("lua", path)

		definition_functions[#definition_functions + 1] = require(path)
	end

	local achievement_definition_data = AchievementDefinitionData:new()

	for ii = 1, #definition_functions do
		definition_functions[ii](achievement_definition_data)
	end

	return achievement_definition_data:create_achievement_definitions_table()
end

local achievement_definitions = _create_achievement_definitions()

return settings("AchievementDefinitions", achievement_definitions)
