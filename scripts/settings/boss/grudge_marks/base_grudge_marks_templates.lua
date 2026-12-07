-- chunkname: @scripts/settings/boss/grudge_marks/base_grudge_marks_templates.lua

local GrudgeMarksSettings = require("scripts/settings/boss/grudge_marks/grudge_marks_settings")
local rules = GrudgeMarksSettings.rules
local SET = rules.set
local CATEGORY = rules.category
local APPLICABLE_BREED = rules.applicable_breed
local MISSION_TYPE = rules.mission_type
local GrudgeMarksTemplates = {
	{
		buff_name = "grudge_mark_life_steal",
		loc_string = "loc_grudge_marks_life_steal",
		min_challenge_rating = 0,
		name = "grudge_mark_life_steal",
		set = SET.default,
		category = CATEGORY.self_buff,
		mutually_exclusive_with = {
			"grudge_mark_sacrificial_link",
			"grudge_mark_houndmaster_pack_alpha",
		},
	},
	{
		buff_name = "grudge_mark_ranged_damage_immunity",
		loc_string = "loc_grudge_marks_ranged_damage_immunity",
		min_challenge_rating = 0,
		name = "grudge_mark_ranged_damage_immunity",
		set = SET.not_in_use,
		category = CATEGORY.self_buff,
	},
	{
		buff_name = "grudge_mark_stagger_immunity",
		loc_string = "loc_grudge_marks_stagger_immunity",
		min_challenge_rating = 5,
		name = "grudge_mark_stagger_immunity",
		set = SET.default,
		category = CATEGORY.self_buff,
		required_mission_types = {
			MISSION_TYPE.maelstrom,
		},
	},
	{
		buff_name = "grudge_mark_health_regeneration",
		loc_string = "loc_grudge_marks_health_regeneration",
		min_challenge_rating = 1,
		name = "grudge_mark_health_regeneration",
		set = SET.default,
		category = CATEGORY.self_buff,
		forbidden_breeds = {
			APPLICABLE_BREED.renegade_captain,
			APPLICABLE_BREED.cultist_captain,
			APPLICABLE_BREED.renegade_twin_captain,
			APPLICABLE_BREED.renegade_twin_captain_two,
		},
	},
	{
		buff_name = "grudge_mark_sacrificial_link",
		loc_string = "loc_grudge_marks_sacrificial_link",
		min_challenge_rating = 0,
		name = "grudge_mark_sacrificial_link",
		set = SET.default,
		category = CATEGORY.self_buff,
		mutually_exclusive_with = {
			"grudge_mark_life_steal",
		},
	},
	{
		buff_name = "grudge_mark_crippling",
		loc_string = "loc_grudge_marks_crippling",
		min_challenge_rating = 0,
		name = "grudge_mark_crippling",
		set = SET.not_in_use,
		category = CATEGORY.single_target,
	},
	{
		buff_name = "grudge_mark_hex_of_weakness",
		loc_string = "loc_grudge_marks_hex_of_weakness",
		min_challenge_rating = 0,
		name = "grudge_mark_hex_of_weakness",
		set = SET.not_in_use,
		category = CATEGORY.single_target,
	},
	{
		buff_name = "grudge_mark_frenzy",
		loc_string = "loc_grudge_marks_frenzy",
		min_challenge_rating = 0,
		name = "grudge_mark_frenzy",
		set = SET.not_in_use,
		category = CATEGORY.single_target,
	},
	{
		buff_name = "grudge_mark_dread",
		loc_string = "loc_grudge_marks_dread",
		min_challenge_rating = 0,
		name = "grudge_mark_dread",
		set = SET.not_in_use,
		category = CATEGORY.AOE,
	},
	{
		buff_name = "grudge_mark_cursed_aura",
		loc_string = "loc_grudge_marks_cursed_aura",
		min_challenge_rating = 0,
		name = "grudge_mark_cursed_aura",
		set = SET.default,
		category = CATEGORY.AOE,
	},
	{
		buff_name = "grudge_mark_rotflies_aura",
		loc_string = "loc_grudge_marks_rotflies_aura",
		min_challenge_rating = 0,
		name = "grudge_mark_rotflies_aura",
		set = SET.default,
		category = CATEGORY.AOE,
	},
	{
		buff_name = "grudge_mark_repulsive",
		loc_string = "loc_grudge_marks_repulsive",
		min_challenge_rating = 0,
		name = "grudge_mark_repulsive",
		set = SET.not_in_use,
		category = CATEGORY.AOE,
	},
	{
		buff_name = "grudge_mark_captain_stimmed",
		loc_string = "loc_grudge_marks_captain_stimmed",
		min_challenge_rating = 0,
		name = "grudge_mark_captain_stimmed",
		set = SET.default,
		category = CATEGORY.self_buff,
		required_breeds = {
			APPLICABLE_BREED.renegade_captain,
			APPLICABLE_BREED.cultist_captain,
		},
	},
	{
		buff_name = "grudge_mark_captain_tactical",
		loc_string = "loc_grudge_marks_captain_tactical",
		min_challenge_rating = 0,
		name = "grudge_mark_captain_tactical",
		set = SET.default,
		category = CATEGORY.self_buff,
		required_breeds = {
			APPLICABLE_BREED.renegade_captain,
			APPLICABLE_BREED.cultist_captain,
		},
	},
	{
		buff_name = "grudge_mark_protector_aura",
		loc_string = "loc_grudge_marks_protector_aura",
		min_challenge_rating = 0,
		name = "grudge_mark_protector_aura",
		set = SET.not_in_use,
		category = CATEGORY.AOE,
		required_breeds = {
			APPLICABLE_BREED.renegade_captain,
			APPLICABLE_BREED.cultist_captain,
		},
	},
	{
		buff_name = "grudge_mark_shared_flesh",
		loc_string = "loc_grudge_marks_shared_flesh",
		min_challenge_rating = 0,
		name = "grudge_mark_shared_flesh",
		set = SET.default,
		category = CATEGORY.paired,
		required_breeds = {
			APPLICABLE_BREED.renegade_twin_captain,
			APPLICABLE_BREED.renegade_twin_captain_two,
		},
	},
	{
		buff_name = "grudge_mark_mirror_step",
		loc_string = "loc_grudge_marks_mirror_step",
		min_challenge_rating = 0,
		name = "grudge_mark_mirror_step",
		set = SET.default,
		category = CATEGORY.paired,
		required_breeds = {
			APPLICABLE_BREED.renegade_twin_captain,
			APPLICABLE_BREED.renegade_twin_captain_two,
		},
	},
	{
		buff_name = "grudge_mark_sibling_rivalry",
		loc_string = "loc_grudge_marks_sibling_rivalry",
		min_challenge_rating = 0,
		name = "grudge_mark_sibling_rivalry",
		set = SET.not_in_use,
		category = CATEGORY.paired,
		required_breeds = {
			APPLICABLE_BREED.renegade_twin_captain,
			APPLICABLE_BREED.renegade_twin_captain_two,
		},
	},
	{
		buff_name = "grudge_mark_separation_anxiety",
		loc_string = "loc_grudge_marks_separation_anxiety",
		min_challenge_rating = 0,
		name = "grudge_mark_separation_anxiety",
		set = SET.default,
		category = CATEGORY.paired,
		required_breeds = {
			APPLICABLE_BREED.renegade_twin_captain,
			APPLICABLE_BREED.renegade_twin_captain_two,
		},
	},
	{
		buff_name = "grudge_mark_houndmaster_pack_alpha",
		loc_string = "loc_grudge_marks_houndmaster_pack_alpha",
		min_challenge_rating = 0,
		name = "grudge_mark_houndmaster_pack_alpha",
		set = SET.default,
		category = CATEGORY.self_buff,
		required_breeds = {
			APPLICABLE_BREED.chaos_ogryn_houndmaster,
		},
		mutually_exclusive_with = {
			"grudge_mark_life_steal",
		},
	},
	{
		buff_name = "grudge_mark_houndmaster_short_leash",
		loc_string = "loc_grudge_marks_houndmaster_short_leash",
		min_challenge_rating = 0,
		name = "grudge_mark_houndmaster_short_leash",
		set = SET.default,
		category = CATEGORY.self_buff,
		required_breeds = {
			APPLICABLE_BREED.chaos_ogryn_houndmaster,
		},
	},
	{
		buff_name = "grudge_mark_upset_stomach",
		loc_string = "loc_grudge_marks_upset_stomach",
		min_challenge_rating = 0,
		name = "grudge_mark_upset_stomach",
		set = SET.default,
		category = CATEGORY.self_buff,
		required_breeds = {
			APPLICABLE_BREED.chaos_beast_of_nurgle,
		},
	},
	{
		buff_name = "grudge_mark_fuming",
		loc_string = "loc_grudge_marks_fuming",
		min_challenge_rating = 0,
		name = "grudge_mark_fuming",
		set = SET.default,
		category = CATEGORY.AOE,
		required_breeds = {
			APPLICABLE_BREED.chaos_plague_ogryn,
		},
	},
	{
		buff_name = "grudge_mark_combustion",
		loc_string = "loc_grudge_marks_combustion",
		min_challenge_rating = 0,
		name = "grudge_mark_combustion",
		set = SET.default,
		category = CATEGORY.AOE,
		required_breeds = {
			APPLICABLE_BREED.chaos_plague_ogryn,
		},
	},
	{
		buff_name = "grudge_mark_malign_influence",
		loc_string = "loc_grudge_marks_malign_influence",
		min_challenge_rating = 0,
		name = "grudge_mark_malign_influence",
		set = SET.default,
		category = CATEGORY.AOE,
		required_breeds = {
			APPLICABLE_BREED.chaos_spawn,
		},
	},
}

return GrudgeMarksTemplates
