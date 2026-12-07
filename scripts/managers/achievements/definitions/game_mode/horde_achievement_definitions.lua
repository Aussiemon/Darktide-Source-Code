-- chunkname: @scripts/managers/achievements/definitions/game_mode/horde_achievement_definitions.lua

local AchievementFlags = require("scripts/settings/achievements/achievement_flags")
local AchievementTypes = require("scripts/managers/achievements/achievement_types")
local MissionBuffsAllowed = require("scripts/managers/mission_buffs/mission_buffs_allowed_buffs")
local ACHIEVEMENT_TYPES_LOOKUP = table.enum(unpack(table.keys(AchievementTypes)))

local function _add_horde_mission_achievement_definitions(achievement_definition_data)
	achievement_definition_data:add_tiered_target_achievement_family("horde_complete_{index:%d}_island", {
		category = "mission_survival",
		description = "loc_achievement_horde_complete_islands_description",
		icon = "content/ui/textures/icons/achievements/horde_achievements/horde_island_complete",
		stat_name = "game_mode_survival_islands_completed",
		title = "loc_achievement_horde_complete_islands_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		flags = {},
	}, {
		1,
		10,
		20,
		50,
	})
	achievement_definition_data:add_single_achievement("horde_mortis_collect_one", {
		category = "mission_survival",
		description = "loc_achievement_horde_mortis_collect_one_description",
		icon = "content/ui/textures/icons/achievements/horde_achievements/horde_memory_shard_one",
		stat_name = "game_mode_survival_mcguffin_returned",
		target = 1,
		title = "loc_achievement_horde_mortis_collect_one_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		flags = {
			AchievementFlags.hide_progress,
		},
	})
	achievement_definition_data:add_single_achievement("horde_win_in_less_than_X", {
		category = "mission_survival",
		description = "loc_achievement_horde_win_in_less_than_X_description",
		icon = "content/ui/textures/icons/achievements/horde_achievements/horde_speedrun_win",
		stat_name = "game_mode_survival_game_end_flawless",
		target = 1,
		title = "loc_achievement_horde_win_in_less_than_X_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		flags = {
			AchievementFlags.hide_progress,
		},
		loc_variables = {
			target = 25,
		},
	})
	achievement_definition_data:add_single_achievement("horde_win_auric_no_ammo_pickups_or_health_station", {
		category = "mission_survival",
		description = "loc_achievement_horde_no_heal_description",
		icon = "content/ui/textures/icons/achievements/horde_achievements/horde_auric_win_no_ammo_pickup_or_health_station",
		title = "loc_achievement_horde_no_heal_title",
		type = ACHIEVEMENT_TYPES_LOOKUP.direct_unlock,
		flags = {
			AchievementFlags.hide_progress,
		},
	})
	achievement_definition_data:add_single_achievement("horde_complete_all_maps", {
		category = "mission_survival",
		description = "loc_achievement_horde_complete_all_maps_description",
		icon = "content/ui/textures/icons/achievements/horde_achievements/horde_island_complete_two_maps",
		target = 3,
		title = "loc_achievement_horde_complete_all_maps_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		stats = {
			horde_win_island_void = {
				increasing = true,
				target = 1,
			},
			horde_win_island_rooftops = {
				increasing = true,
				target = 1,
			},
			horde_win_island_machine = {
				increasing = true,
				target = 1,
			},
		},
		flags = {
			AchievementFlags.use_checkboxes,
		},
		loc_variables = {
			target = 3,
		},
	})

	local survival_classes = MissionBuffsAllowed.available_family_builds
	local icon_prefix = "content/ui/textures/icons/achievements/horde_achievements/horde_archetype_"

	for ii = 1, #survival_classes do
		local class_name = survival_classes[ii]
		local horde_win_all_archetype = string.format("horde_win_%s_archetype", class_name)
		local icon_name = string.format("%s%s", icon_prefix, class_name)
		local title = string.format("loc_achievement_horde_win_%s_archetype_name", class_name)
		local description = string.format("loc_achievement_horde_win_%s_archetype_description", class_name)

		achievement_definition_data:add_single_achievement(horde_win_all_archetype, {
			category = "mission_survival",
			target = 1,
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			stat_name = horde_win_all_archetype,
			title = title,
			description = description,
			loc_variables = {
				class = class_name,
			},
			icon = icon_name,
			flags = {
				AchievementFlags.hide_progress,
			},
		})
	end

	local horde_win_all_archetype_requirements = {
		"horde_win_fire_archetype",
		"horde_win_electric_archetype",
		"horde_win_cowboy_archetype",
		"horde_win_elementalist_archetype",
		"horde_win_unkillable_archetype",
		"horde_win_critical_archetype",
		"horde_win_unstoppable_archetype",
	}
	local horde_win_all_archetype_target = 5

	achievement_definition_data:add_single_achievement("horde_win_all_archetype", {
		category = "mission_survival",
		description = "loc_achievement_horde_win_families_group_x_description",
		icon = "content/ui/textures/icons/achievements/horde_achievements/horde_archetype_all",
		title = "loc_achievement_horde_win_families_group_x_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.meta,
		target = horde_win_all_archetype_target,
		achievements = table.set(horde_win_all_archetype_requirements),
		flags = {},
		loc_title_variables = {
			tier = 1,
		},
		loc_variables = {
			target = horde_win_all_archetype_target,
		},
	})

	local horde_win_all_archetype_tier_two_target = 7

	achievement_definition_data:add_single_achievement("horde_win_all_archetype_tier_two", {
		category = "mission_survival",
		description = "loc_achievement_horde_win_families_group_x_description",
		icon = "content/ui/textures/icons/achievements/horde_achievements/horde_archetype_all_2",
		title = "loc_achievement_horde_win_families_group_x_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.meta,
		target = horde_win_all_archetype_tier_two_target,
		achievements = table.set(horde_win_all_archetype_requirements),
		flags = {},
		loc_title_variables = {
			tier = 2,
		},
		loc_variables = {
			target = horde_win_all_archetype_tier_two_target,
		},
	})

	local function generate_vo_stats(name, num_vo, target)
		local stats = {}

		for ii = 1, num_vo do
			local stat_name = string.format("backstory_%s_part_%s", name, ii)

			stats[stat_name] = {
				increasing = true,
				target = target,
			}
		end

		return stats
	end

	local function generate_vo_stats_sorting(name, num_vo)
		local stats_sorting = {}

		for ii = 1, num_vo do
			local stat_name = string.format("backstory_%s_part_%s", name, ii)

			stats_sorting[#stats_sorting + 1] = stat_name
		end

		return stats_sorting
	end

	local VO_TARGET = 1
	local MORROW_NUM_VO = 11

	achievement_definition_data:add_single_achievement("horde_morrow_story", {
		category = "mission_survival",
		description = "loc_horde_morrow_story_desc",
		icon = "content/ui/textures/icons/achievements/horde_achievements/horde_memo_morrow",
		title = "loc_horde_morrow_story_title",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		target = MORROW_NUM_VO,
		stats = generate_vo_stats("morrow", MORROW_NUM_VO, VO_TARGET),
		stats_sorting = generate_vo_stats_sorting("morrow", MORROW_NUM_VO),
		flags = {
			AchievementFlags.use_checkboxes,
		},
		loc_variables = {
			target = VO_TARGET,
		},
	})

	local ZOLA_NUM_VO = 9

	achievement_definition_data:add_single_achievement("horde_zola_story", {
		category = "mission_survival",
		description = "loc_horde_zola_story_desc",
		icon = "content/ui/textures/icons/achievements/horde_achievements/horde_memo_zola",
		title = "loc_horde_zola_story_title",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		target = ZOLA_NUM_VO,
		stats = generate_vo_stats("zola", ZOLA_NUM_VO, VO_TARGET),
		stats_sorting = generate_vo_stats_sorting("zola", ZOLA_NUM_VO),
		flags = {
			AchievementFlags.use_checkboxes,
		},
		loc_variables = {
			target = VO_TARGET,
		},
	})

	local BRAHMS_NUM_VO = 10

	achievement_definition_data:add_single_achievement("horde_brahms_story", {
		category = "mission_survival",
		description = "loc_horde_brahms_story_desc",
		icon = "content/ui/textures/icons/achievements/horde_achievements/horde_memo_brahms",
		title = "loc_horde_brahms_story_title",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		target = BRAHMS_NUM_VO,
		stats = generate_vo_stats("brahms", BRAHMS_NUM_VO, VO_TARGET),
		stats_sorting = generate_vo_stats_sorting("brahms", BRAHMS_NUM_VO),
		flags = {
			AchievementFlags.use_checkboxes,
		},
		loc_variables = {
			target = VO_TARGET,
		},
	})

	local ZORIN_NUM_VO = 2

	achievement_definition_data:add_single_achievement("horde_zorin_story", {
		category = "mission_survival",
		description = "loc_horde_zorin_story_desc",
		icon = "content/ui/textures/icons/achievements/horde_achievements/horde_memo_zorin",
		title = "loc_horde_zorin_story_title",
		type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
		target = ZORIN_NUM_VO,
		stats = generate_vo_stats("zorin", ZORIN_NUM_VO, VO_TARGET),
		stats_sorting = generate_vo_stats_sorting("zorin", ZORIN_NUM_VO),
		flags = {
			AchievementFlags.use_checkboxes,
		},
		loc_variables = {
			target = VO_TARGET,
		},
	})

	local horde_mortis_collect_all_requirements = {
		"horde_morrow_story",
		"horde_zola_story",
		"horde_brahms_story",
		"horde_zorin_story",
	}

	achievement_definition_data:add_single_achievement("horde_mortis_collect_all", {
		category = "mission_survival",
		description = "loc_achievement_horde_mortis_collect_all_description",
		icon = "content/ui/textures/icons/achievements/horde_achievements/horde_memory_shard_collect_all",
		title = "loc_achievement_horde_mortis_collect_all_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.meta,
		target = #horde_mortis_collect_all_requirements,
		achievements = table.set(horde_mortis_collect_all_requirements),
		flags = {},
	})
end

return _add_horde_mission_achievement_definitions
