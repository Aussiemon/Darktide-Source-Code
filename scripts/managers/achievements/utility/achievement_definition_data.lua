-- chunkname: @scripts/managers/achievements/utility/achievement_definition_data.lua

local AchievementFlags = require("scripts/settings/achievements/achievement_flags")
local AchievementTypes = require("scripts/managers/achievements/achievement_types")
local PsnPlatformAchievements = require("scripts/settings/achievements/psn_platform_achievements")
local SteamPlatformAchievements = require("scripts/settings/achievements/steam_platform_achievements")
local XboxLivePlatformAchievements = require("scripts/settings/achievements/xbox_live_platform_achievements")
local AchievementDefinitionData = class("AchievementDefinitionData")
local ACHIEVEMENT_TYPES_LOOKUP = table.enum(unpack(table.keys(AchievementTypes)))
local _add_family, _apply_overrides, _string_replacement

AchievementDefinitionData.init = function (self)
	local achievement_definitions = {
		__count = 0,
		__data = {},
	}

	setmetatable(achievement_definitions, {
		__index = function (t, k)
			return t.__data[k]
		end,
		__newindex = function (t, k, v)
			t.__count = t.__count + 1
			t.__data[k] = v
			v.index = t.__count
			v.id = k
		end,
	})

	self._achievement_definitions = achievement_definitions
end

AchievementDefinitionData.add_achievement_family = function (self, base, overrides, configs)
	_add_family(self._achievement_definitions, base, overrides, configs)
end

AchievementDefinitionData.add_target_achievement_family = function (self, id_pattern, base, targets)
	local configs = {}

	for ii = 1, #targets do
		configs[ii] = {
			target = targets[ii],
		}
	end

	return _add_family(self._achievement_definitions, base, {
		id = id_pattern,
		target = function (index, config)
			return config.target
		end,
	}, configs)
end

AchievementDefinitionData.add_tiered_target_achievement_family = function (self, id_pattern, base, targets)
	local configs = {}

	for ii = 1, #targets do
		configs[ii] = {
			target = targets[ii],
		}
	end

	return _add_family(self._achievement_definitions, base, {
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

AchievementDefinitionData.old_add_numeric_target_achievement_family = function (self, id_pattern, base, targets)
	local configs = {}

	for ii = 1, #targets do
		configs[ii] = {
			target = targets[ii],
		}
	end

	return _add_family(self._achievement_definitions, base, {
		id = id_pattern,
		title = string.format("loc_achievement_%s_name", id_pattern),
		target = function (index, config)
			return config.target
		end,
	}, configs)
end

AchievementDefinitionData.add_single_achievement = function (self, id, definition)
	self._achievement_definitions[id] = definition
end

AchievementDefinitionData.create_achievement_definitions_table = function (self)
	local achievement_definitions = rawget(self._achievement_definitions, "__data")

	for _, definition in pairs(achievement_definitions) do
		definition.flags = table.set(definition.flags)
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
		local platform_id = XboxLivePlatformAchievements.backend_to_platform[id]

		if platform_id ~= nil then
			definition.xbox = {
				id = platform_id,
				show_progress = not not XboxLivePlatformAchievements.show_progress[platform_id],
			}
		end
	end

	return achievement_definitions
end

function _add_family(achievement_definitions, base, overrides, configs)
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

function _apply_overrides(index, definition, overrides, config)
	for key, override in pairs(overrides) do
		local override_type = type(override)

		if override_type == "function" then
			definition[key] = override(index, config, definition, key)
		elseif override_type == "string" then
			definition[key] = _string_replacement(override, index, config)
		elseif override_type == "table" then
			definition[key] = definition[key] or {}

			_apply_overrides(index, definition[key], override, config)
		end
	end
end

local PATTERN = "{([%a%d_]*):*([%a%d%.%%]*)}"

function _string_replacement(s, index, config)
	return string.gsub(s, PATTERN, function (config_key, format)
		local value = config_key == "index" and index or config[config_key]

		return string.format(format or "%s", value)
	end)
end

return AchievementDefinitionData
