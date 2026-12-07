-- chunkname: @scripts/managers/achievements/definitions/gameplay_achievement_definitions.lua

local AchievementBreedGroups = require("scripts/settings/achievements/achievement_breed_groups")
local AchievementFlags = require("scripts/settings/achievements/achievement_flags")
local AchievementTypes = require("scripts/managers/achievements/achievement_types")
local ACHIEVEMENT_TYPES_LOOKUP = table.enum(unpack(table.keys(AchievementTypes)))

local function _add_gameplay_achievement_definitions(achievement_definition_data)
	do
		local category_name = "teamplay"

		achievement_definition_data:old_add_numeric_target_achievement_family("revive_{index:%d}", {
			description = "loc_achievement_revive_x_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0083",
			stat_name = "total_player_rescues",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {},
		}, {
			10,
			50,
			100,
			250,
			500,
		})
		achievement_definition_data:old_add_numeric_target_achievement_family("assists_{index:%d}", {
			description = "loc_achievement_assists_x_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0084",
			stat_name = "total_player_assists",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {},
		}, {
			10,
			50,
			100,
			500,
			1000,
		})
		achievement_definition_data:add_single_achievement("flawless_team", {
			description = "loc_achievement_flawless_team_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0085",
			stat_name = "team_flawless_missions",
			target = 100,
			title = "loc_achievement_flawless_team_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {},
		})
		achievement_definition_data:add_single_achievement("coherency_toughness", {
			description = "loc_achievement_coherency_toughness_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0086",
			stat_name = "total_coherency_toughness",
			target = 2000,
			title = "loc_achievement_coherency_toughness_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {},
		})
		achievement_definition_data:add_single_achievement("revive_all", {
			description = "loc_achievement_revive_all_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0087",
			stat_name = "max_different_players_rescued",
			target = 3,
			title = "loc_achievement_revive_all_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {
				AchievementFlags.hide_from_carousel,
			},
		})
		achievement_definition_data:old_add_numeric_target_achievement_family("deployables_{index:%d}", {
			description = "loc_achievement_deployables_x_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0076",
			stat_name = "total_deployables_placed",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {},
		}, {
			25,
			50,
			100,
			250,
			500,
		})

		local group_cooperation_requirements = {
			"revive_3",
			"assists_3",
			"flawless_team",
			"coherency_toughness",
			"deployables_3",
		}

		achievement_definition_data:add_single_achievement("group_cooperation", {
			description = "loc_achievement_group_cooperation_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0088",
			title = "loc_achievement_group_cooperation_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.meta,
			target = #group_cooperation_requirements,
			achievements = table.set(group_cooperation_requirements),
			category = category_name,
			flags = {},
		})
		achievement_definition_data:add_single_achievement("total_syringes_used", {
			description = "loc_achievement_total_syringes_used_description",
			icon = "content/ui/textures/icons/achievements/havoc_achievements/havoc_mission_total_syringes",
			stat_name = "total_syringes_used",
			target = 20,
			title = "loc_achievement_total_syringes_used_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {},
		})
		achievement_definition_data:add_single_achievement("elites_and_specials_killed_using_red_stimm", {
			description = "loc_achievement_elites_and_specials_killed_using_red_stimm_description",
			icon = "content/ui/textures/icons/achievements/havoc_achievements/havoc_mission_use_red_stim",
			stat_name = "total_kills_gained_while_using_red_stimm",
			target = 50,
			title = "loc_achievement_elites_and_specials_killed_using_red_stimm_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {},
		})
		achievement_definition_data:add_single_achievement("corruption_healed_using_green_stimm", {
			description = "loc_achievement_corruption_healed_using_green_stimm_description",
			icon = "content/ui/textures/icons/achievements/havoc_achievements/havoc_mission_use_green_stim",
			stat_name = "corruption_healed_with_green_stimm",
			target = 1000,
			title = "loc_achievement_corruption_healed_using_green_stimm_stimm_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {},
		})
		achievement_definition_data:add_single_achievement("ability_time_saved_using_yellow_stimm", {
			description = "loc_achievement_ability_time_saved_using_yellow_stimm_description",
			icon = "content/ui/textures/icons/achievements/havoc_achievements/havoc_mission_use_yellow_stim",
			stat_name = "ability_time_saved_by_yellow_stimm",
			target = 1000,
			title = "loc_achievement_ability_time_saved_using_yellow_stimm_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {},
		})
		achievement_definition_data:add_single_achievement("horde_kills_during_blue_stimm", {
			description = "loc_achievement_horde_kills_during_blue_stimm_description",
			icon = "content/ui/textures/icons/achievements/havoc_achievements/havoc_mission_use_blue_stim",
			stat_name = "total_kills_gained_while_using_blue_stimm",
			target = 1000,
			title = "loc_achievement_horde_kills_during_blue_stimm_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {},
		})
	end

	do
		local category_name = "offensive"

		achievement_definition_data:add_tiered_target_achievement_family("enemies_killed_by_barrels_{index:%d}", {
			description = "loc_achievement_enemies_killed_by_barrels_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0128",
			stat_name = "enemies_killed_with_barrels",
			title = "loc_achievement_enemies_killed_by_barrels_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {},
		}, {
			100,
			250,
			500,
			1000,
			2500,
		})
		achievement_definition_data:add_tiered_target_achievement_family("enemies_killed_by_poxburster_{index:%d}", {
			description = "loc_achievement_enemies_killed_by_poxburster_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0123",
			stat_name = "enemies_killed_with_poxburster_explosion",
			title = "loc_achievement_enemies_killed_by_poxburster_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {},
		}, {
			10,
			50,
			100,
		})
		achievement_definition_data:add_single_achievement("team_win_without_ally_downed_longer_then_x", {
			description = "loc_achievement_team_win_without_ally_downed_longer_then_x_description",
			icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_0029",
			stat_name = "team_win_without_ally_downed_longer_then_x",
			target = 1,
			title = "loc_achievement_team_win_without_ally_downed_longer_then_x_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {
				AchievementFlags.hide_progress,
			},
			loc_variables = {
				downed_times = 5,
			},
		})

		for _, breed in ipairs(AchievementBreedGroups.special_and_elite_breed_lookup) do
			achievement_definition_data:add_tiered_target_achievement_family("amount_of_" .. breed.name .. "_killed_{index:%d}", {
				category = "bestiary",
				description = "loc_achievement_amount_of_x_description",
				title = "loc_achievement_amount_of_x_name",
				type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
				icon = breed.icon,
				stat_name = string.format("x_amount_of_%s_killed", breed.name),
				flags = {},
				loc_variables = {
					breed = Localize(breed.local_variable),
				},
				loc_title_variables = {
					breed = Localize(breed.title_local_variable),
				},
			}, {
				breed.targets[1],
				breed.targets[2],
				breed.targets[3],
				breed.targets[4],
				breed.targets[5],
			})
		end

		achievement_definition_data:add_tiered_target_achievement_family("enemies_{index:%d}", {
			description = "loc_achievement_enemies_x_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0089",
			stat_name = "total_kills",
			title = "loc_achievement_enemies_x_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {},
		}, {
			1000,
			40000,
			100000,
			250000,
			500000,
			750000,
			1000000,
		})
		achievement_definition_data:add_single_achievement("consecutive_headshots", {
			description = "loc_achievement_consecutive_headshots_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0090",
			stat_name = "max_head_shot_in_a_row",
			target = 20,
			title = "loc_achievement_consecutive_headshots_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {},
		})
		achievement_definition_data:old_add_numeric_target_achievement_family("boss_fast_{index:%d}", {
			description = "loc_achievement_boss_fast_x_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0091",
			stat_name = "fastest_boss_kill",
			type = ACHIEVEMENT_TYPES_LOOKUP.decreasing_stat,
			category = category_name,
			flags = {
				AchievementFlags.hide_from_carousel,
			},
		}, {
			60,
			20,
			5,
		})
		achievement_definition_data:old_add_numeric_target_achievement_family("fast_enemies_{index:%d}", {
			description = "loc_achievement_fast_enemies_x_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0092",
			stat_name = "max_kills_last_60_sec",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {
				AchievementFlags.hide_from_carousel,
			},
			loc_variables = {
				time_window = 30,
			},
		}, {
			60,
			90,
			120,
		})
		achievement_definition_data:add_single_achievement("enemies_climbing", {
			description = "loc_achievement_enemies_climbing_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0093",
			stat_name = "kill_climbing",
			target = 50,
			title = "loc_achievement_enemies_climbing_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {},
		})
		achievement_definition_data:old_add_numeric_target_achievement_family("fast_headshot_{index:%d}", {
			description = "loc_achievement_fast_headshot_x_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0094",
			stat_name = "max_head_shot_kills_last_10_sec",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {
				AchievementFlags.hide_from_carousel,
			},
			loc_variables = {
				time_window = 10,
			},
		}, {
			3,
			7,
			15,
		})

		local group_offence_requirements = {
			"enemies_2",
			"consecutive_headshots",
			"boss_fast_2",
			"fast_enemies_2",
			"enemies_climbing",
			"fast_headshot_2",
		}

		achievement_definition_data:add_single_achievement("group_offence", {
			description = "loc_achievement_group_offence_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0088",
			title = "loc_achievement_group_offence_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.meta,
			target = #group_offence_requirements,
			achievements = table.set(group_offence_requirements),
			category = category_name,
			flags = {},
		})
	end

	local category_name = "defensive"

	achievement_definition_data:old_add_numeric_target_achievement_family("fast_blocks_{index:%d}", {
		description = "loc_achievement_fast_blocks_x_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0096",
		stat_name = "max_damage_blocked_last_20_sec",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_from_carousel,
		},
		loc_variables = {
			time_window = 10,
		},
	}, {
		400,
		600,
		900,
	})
	achievement_definition_data:old_add_numeric_target_achievement_family("consecutive_dodge_{index:%d}", {
		description = "loc_achievement_consecutive_dodge_x_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0097",
		stat_name = "max_dodges_in_a_row",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_from_carousel,
		},
	}, {
		7,
		12,
		20,
	})
	achievement_definition_data:old_add_numeric_target_achievement_family("flawless_mission_{index:%d}", {
		description = "loc_achievement_flawless_mission_x_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0098",
		stat_name = "max_flawless_mission_in_a_row",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {},
	}, {
		5,
		10,
		15,
	})
	achievement_definition_data:add_single_achievement("total_sprint_dodges", {
		description = "loc_achievement_total_sprint_dodges_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0099",
		stat_name = "total_sprint_dodges",
		target = 99,
		title = "loc_achievement_total_sprint_dodges_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("slide_dodge", {
		description = "loc_achievement_slide_dodge_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0100",
		stat_name = "total_slide_dodges",
		target = 1,
		title = "loc_achievement_slide_dodge_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {
			AchievementFlags.hide_progress,
		},
	})
	achievement_definition_data:add_single_achievement("melee_toughness", {
		description = "loc_achievement_melee_toughness_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0101",
		stat_name = "total_melee_toughness_regen",
		target = 40000,
		title = "loc_achievement_melee_toughness_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		category = category_name,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("mission_no_damage", {
		description = "loc_achievement_mission_no_damage_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0102",
		stat_name = "lowest_damage_taken_on_win",
		target = 1,
		title = "loc_achievement_mission_no_damage_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.decreasing_stat,
		category = category_name,
		flags = {},
	})

	local group_defence_requirements = {
		"fast_blocks_2",
		"consecutive_dodge_2",
		"flawless_mission_1",
		"total_sprint_dodges",
		"slide_dodge",
		"melee_toughness",
		"mission_no_damage",
	}

	achievement_definition_data:add_single_achievement("group_defence", {
		description = "loc_achievement_group_defence_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0103",
		title = "loc_achievement_group_defence_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.meta,
		target = #group_defence_requirements,
		achievements = table.set(group_defence_requirements),
		category = category_name,
		flags = {},
	})
end

return _add_gameplay_achievement_definitions
