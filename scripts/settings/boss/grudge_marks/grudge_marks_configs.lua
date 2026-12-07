-- chunkname: @scripts/settings/boss/grudge_marks/grudge_marks_configs.lua

local GrudgeMarksSettings = require("scripts/settings/boss/grudge_marks/grudge_marks_settings")
local SET = GrudgeMarksSettings.rules.set
local GrudgeMarksConfigs = {
	maelstrom_4 = {
		max_num_grudge_marks = 1,
		min_num_grudge_marks = 0,
		sets = {
			SET.default,
		},
	},
	maelstrom_5 = {
		max_num_grudge_marks = 2,
		min_num_grudge_marks = 0,
		sets = {
			SET.default,
		},
	},
	havoc_40 = {
		max_num_grudge_marks = 3,
		min_num_grudge_marks = 0,
		sets = {
			SET.default,
		},
	},
	havoc_30 = {
		max_num_grudge_marks = 2,
		min_num_grudge_marks = 0,
		sets = {
			SET.default,
		},
	},
	havoc_16 = {
		max_num_grudge_marks = 1,
		min_num_grudge_marks = 0,
		sets = {
			SET.default,
		},
	},
	live_event_saints_grudge = {
		max_num_grudge_marks = 1,
		min_num_grudge_marks = 1,
		sets = {
			SET.live_event_saints_grudge,
		},
		num_grudge_marks_by_difficulty = {
			1,
			1,
			2,
			2,
			3,
			3,
		},
	},
}

return GrudgeMarksConfigs
