-- chunkname: @scripts/settings/damage/damage_bracket_settings.lua

local damage_bracket_settings = {}

damage_bracket_settings.brackets_by_keyword = {
	saints_grudge_boss_damage_brackets = {
		{
			multiplier = 0.8,
			threshold = 0.05,
		},
		{
			multiplier = 0.6,
			threshold = 0.1,
		},
		{
			multiplier = 0.4,
			threshold = 0.15,
		},
		{
			multiplier = 0.25,
			threshold = 0.2,
		},
		{
			multiplier = 0.1,
			threshold = 0.3,
		},
		{
			multiplier = 0.02,
			threshold = 0.5,
		},
	},
}

return settings("DamageBracketSettings", damage_bracket_settings)
