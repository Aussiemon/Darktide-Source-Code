-- chunkname: @scripts/settings/boss/grudge_marks/live_event_saints_grudge_grudge_marks_templates.lua

local GrudgeMarksSettings = require("scripts/settings/boss/grudge_marks/grudge_marks_settings")
local rules = GrudgeMarksSettings.rules
local SET = rules.set
local CATEGORY = rules.category
local GrudgeMarksTemplates = {
	{
		buff_name = "live_event_grudge_mark_reckless_buff",
		loc_string = "loc_live_event_grudge_mark_reckless",
		min_challenge_rating = 0,
		name = "live_event_grudge_mark_reckless",
		set = SET.live_event_saints_grudge,
		category = CATEGORY.AOE,
	},
	{
		buff_name = "live_event_grudge_mark_deflective_buff",
		loc_string = "loc_live_event_grudge_mark_deflective",
		min_challenge_rating = 0,
		name = "live_event_grudge_mark_deflective",
		set = SET.live_event_saints_grudge,
		category = CATEGORY.AOE,
	},
	{
		buff_name = "live_event_grudge_mark_jinxed_buff",
		loc_string = "loc_live_event_grudge_mark_jinxed",
		min_challenge_rating = 0,
		name = "live_event_grudge_mark_jinxed",
		set = SET.live_event_saints_grudge,
		category = CATEGORY.AOE,
	},
	{
		buff_name = "live_event_grudge_mark_resistant_buff",
		loc_string = "loc_live_event_grudge_mark_resistant",
		min_challenge_rating = 0,
		name = "live_event_grudge_mark_resistant",
		set = SET.live_event_saints_grudge,
		category = CATEGORY.AOE,
	},
	{
		buff_name = "live_event_grudge_mark_quickened_buff",
		loc_string = "loc_live_event_grudge_mark_quickened",
		min_challenge_rating = 0,
		name = "live_event_grudge_mark_quickened",
		set = SET.live_event_saints_grudge,
		category = CATEGORY.self_buff,
	},
	{
		buff_name = "live_event_grudge_mark_lifesteal_buff",
		loc_string = "loc_live_event_grudge_mark_lifesteal",
		min_challenge_rating = 0,
		name = "live_event_grudge_mark_lifesteal",
		set = SET.live_event_saints_grudge,
		category = CATEGORY.self_buff,
	},
	{
		buff_name = "live_event_grudge_mark_regenerative_buff",
		loc_string = "loc_live_event_grudge_mark_regenerative",
		min_challenge_rating = 0,
		name = "live_event_grudge_mark_regenerative",
		set = SET.live_event_saints_grudge,
		category = CATEGORY.self_buff,
	},
	{
		buff_name = "live_event_grudge_mark_slowing_buff",
		loc_string = "loc_live_event_grudge_mark_slowing",
		min_challenge_rating = 0,
		name = "live_event_grudge_mark_slowing",
		set = SET.live_event_saints_grudge,
		category = CATEGORY.self_buff,
	},
	{
		buff_name = "live_event_grudge_mark_vengeful_buff",
		loc_string = "loc_live_event_grudge_mark_vengeful",
		min_challenge_rating = 0,
		name = "live_event_grudge_mark_vengeful",
		set = SET.live_event_saints_grudge,
		category = CATEGORY.self_buff,
	},
	{
		buff_name = "live_event_grudge_mark_steadfast_buff",
		loc_string = "loc_live_event_grudge_mark_steadfast",
		min_challenge_rating = 0,
		name = "live_event_grudge_mark_steadfast",
		set = SET.live_event_saints_grudge,
		category = CATEGORY.self_buff,
	},
}

return GrudgeMarksTemplates
