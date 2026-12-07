-- chunkname: @scripts/managers/achievements/utility/achievement_manipulation.lua

local AchievementManipulation = {}

AchievementManipulation.generate_tier_localization = function ()
	return function (index, config, definition, key)
		local loc_variables = definition[key]

		loc_variables = loc_variables or {}
		loc_variables.tier = tostring(index)

		return loc_variables
	end
end

AchievementManipulation.override_with_config = function (key)
	return function (index, config)
		local value = config[key]

		return value
	end
end

AchievementManipulation.override_with_index = function (index, config)
	return index
end

AchievementManipulation.override_with_value = function (value)
	return function ()
		return value
	end
end

return AchievementManipulation
