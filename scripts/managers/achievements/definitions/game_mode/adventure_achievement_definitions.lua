-- chunkname: @scripts/managers/achievements/definitions/game_mode/adventure_achievement_definitions.lua

local AchievementFlags = require("scripts/settings/achievements/achievement_flags")
local AchievementManipulation = require("scripts/managers/achievements/utility/achievement_manipulation")
local AchievementMissionGroups = require("scripts/settings/achievements/achievement_mission_groups")
local AchievementTypes = require("scripts/managers/achievements/achievement_types")
local MissionTypes = require("scripts/settings/mission/mission_types")

local function _sort_adventure_missions()
	local sorted_list = {}

	for _, mission_type in pairs(MissionTypes) do
		local ii = mission_type.index

		if ii then
			sorted_list[ii] = mission_type
		end
	end

	return sorted_list
end

local ACHIEVEMENT_TYPES_LOOKUP = table.enum(unpack(table.keys(AchievementTypes)))
local ADVENTURE_MISSION_TYPES = _sort_adventure_missions()

local function _add_mission_achievement_definitions(achievement_definition_data)
	local missions = AchievementMissionGroups.missions

	do
		local category_name = "missions_general"
		local excluded_maps = {
			psykhanium = true,
		}
		local excluded_zones = {
			horde = true,
		}
		local excluded_zones_for_destructible = {
			horde = true,
			operations = true,
		}

		do
			local function _add_mission_objective_family(id, icon)
				local pattern = "type_" .. id .. "_mission_{index:%d}"

				achievement_definition_data:old_add_numeric_target_achievement_family(pattern, {
					type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
					description = "loc_achievement_type_" .. id .. "_mission_x_description",
					icon = icon,
					stat_name = "type_" .. id .. "_missions",
					category = category_name,
					flags = {},
				}, {
					10,
					25,
					50,
					75,
					100,
				})
			end

			_add_mission_objective_family("1", "content/ui/textures/icons/achievements/achievement_icon_0061")
			_add_mission_objective_family("2", "content/ui/textures/icons/achievements/achievement_icon_0062")
			_add_mission_objective_family("3", "content/ui/textures/icons/achievements/achievement_icon_0063")
			_add_mission_objective_family("4", "content/ui/textures/icons/achievements/achievement_icon_0064")
			_add_mission_objective_family("5", "content/ui/textures/icons/achievements/achievement_icon_0065")
			_add_mission_objective_family("6", "content/ui/textures/icons/achievements/achievement_icon_0066")
			_add_mission_objective_family("7", "content/ui/textures/icons/achievements/achievement_icon_0067")
		end

		local function _generate_difficulty_localization()
			local difficulty_name

			return function (index, config, definition, key)
				local loc_variables = definition[key]

				loc_variables = loc_variables or {}
				difficulty_name = "loc_achievement_difficulty_" .. string.format("%02d", index)
				loc_variables.difficulty = Localize(difficulty_name)

				return loc_variables
			end
		end

		for _, mission in ipairs(missions) do
			if not excluded_maps[mission.name] then
				achievement_definition_data:add_achievement_family({
					target = 1,
					title = "loc_achievement_level_mission_name",
					type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
					category = mission.category.default,
					icon = mission.icon.mission_default,
					flags = {
						AchievementFlags.hide_progress,
					},
					loc_title_variables = {
						mission_name = Localize(mission.local_variable),
					},
					loc_variables = {
						mission_name = Localize(mission.local_variable),
					},
				}, {
					id = "level_" .. mission.name .. "_mission_{index:%d}",
					stat_name = "mission_" .. mission.name .. "_difficulty_{index:%d}",
					loc_title_variables = AchievementManipulation.generate_tier_localization(),
					loc_variables = _generate_difficulty_localization(),
					description = AchievementManipulation.override_with_config("description"),
				}, {
					{
						description = "loc_achievement_level_mission_description",
					},
					{
						description = "loc_achievement_level_mission_description",
					},
					{
						description = "loc_achievement_level_mission_description",
					},
					{
						description = "loc_achievement_level_mission_description",
					},
					{
						description = "loc_achievement_level_mission_description",
					},
				})
			end
		end

		local function _generate_auric_difficulty_stats(name)
			local stat_name

			return function (index, config)
				stat_name = string.format("mission_%s_difficulty_%s_auric", name, index + 3)

				return stat_name
			end
		end

		local function _generate_difficulty_auric_localization()
			local difficulty_name

			return function (index, config, definition, key)
				local loc_variables = definition[key]

				loc_variables = loc_variables or {}
				difficulty_name = "loc_achievement_difficulty_0" .. index + 3
				loc_variables.difficulty = Localize(difficulty_name)

				return loc_variables
			end
		end

		for _, mission in ipairs(missions) do
			local name = mission.name

			if not excluded_maps[name] then
				achievement_definition_data:add_achievement_family({
					description = "loc_achievement_level_mission_auric_description",
					target = 1,
					title = "loc_achievement_level_mission_auric_name",
					type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
					category = mission.category.default,
					icon = mission.icon.auric,
					flags = {
						AchievementFlags.hide_progress,
					},
					loc_title_variables = {
						mission_name = Localize(mission.local_variable),
					},
					loc_variables = {
						mission_name = Localize(mission.local_variable),
					},
				}, {
					id = "level_" .. name .. "_mission_{index:%d}_auric",
					stat_name = _generate_auric_difficulty_stats(name),
					loc_title_variables = AchievementManipulation.generate_tier_localization(),
					loc_variables = _generate_difficulty_auric_localization(),
				}, {
					{},
					{},
				})
			end
		end

		for _, zone in ipairs(AchievementMissionGroups.zones) do
			if not excluded_zones[zone.name] then
				achievement_definition_data:add_target_achievement_family("mission_zone_" .. zone.name .. "_{index:%d}", {
					description = "loc_achievement_zone_mission_x_description",
					title = "loc_achievement_zone_mission_x_name",
					type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
					icon = zone.icon.zone_default,
					stat_name = string.format("zone_%s_missions_completed", zone.name),
					category = zone.category,
					flags = {},
					loc_variables = {
						zone_name = Localize(zone.local_variable),
					},
					loc_title_variables = {
						zone_name = Localize(zone.local_variable),
					},
				}, {
					10,
					25,
					50,
				})
			end

			if not excluded_zones_for_destructible[zone.name] then
				achievement_definition_data:add_target_achievement_family("mission_zone_" .. zone.name .. "_destructible_{index:%d}", {
					description = "loc_achievement_zone_mission_destructibles_description",
					title = "loc_achievement_zone_mission_destructibles_name",
					type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
					icon = zone.icon.destructible,
					stat_name = string.format("zone_%s_destructible", zone.name),
					category = zone.category,
					flags = {},
					loc_variables = {
						zone_name = Localize(zone.local_variable),
					},
					loc_title_variables = {
						zone_name = Localize(zone.local_variable),
					},
				}, {
					10,
					25,
					50,
				})
			end
		end

		achievement_definition_data:add_tiered_target_achievement_family("missions_{index:%d}", {
			description = "loc_achievement_missions_x_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0068",
			stat_name = "missions",
			title = "loc_achievement_missions_x_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {},
		}, {
			25,
			50,
			150,
			250,
			500,
			750,
			1000,
		})
		achievement_definition_data:old_add_numeric_target_achievement_family("scan_{index:%d}", {
			description = "loc_achievement_scan_x_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0069",
			stat_name = "total_scans",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {},
		}, {
			10,
			25,
			50,
			100,
			200,
		})
		achievement_definition_data:old_add_numeric_target_achievement_family("hack_{index:%d}", {
			description = "loc_achievement_hack_x_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0070",
			stat_name = "total_hacks",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {},
		}, {
			10,
			25,
			50,
			100,
			200,
		})
		achievement_definition_data:add_tiered_target_achievement_family("amount_of_chests_opened_{index:%d}", {
			description = "loc_achievement_amount_of_chests_opened_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0122",
			stat_name = "chest_opened",
			title = "loc_achievement_amount_of_chests_opened_name",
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
		achievement_definition_data:add_single_achievement("hack_perfect", {
			description = "loc_achievement_hack_perfect_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0072",
			stat_name = "perfect_hacks",
			target = 1,
			title = "loc_achievement_hack_perfect_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {},
		})
		achievement_definition_data:old_add_numeric_target_achievement_family("mission_circumstace_{index:%d}", {
			description = "loc_achievement_mission_circumstace_x_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0071",
			stat_name = "mission_circumstance",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			category = category_name,
			flags = {},
		}, {
			1,
			25,
			50,
			100,
			250,
		})

		do
			local function _generate_mission_completion_per_difficulty_stats(index, config)
				local difficulty = config.difficulty
				local stats = {}

				for i = 1, #ADVENTURE_MISSION_TYPES do
					local stat_name = string.format("max_difficulty_%s_mission", i)

					stats[stat_name] = {
						increasing = true,
						target = difficulty,
					}
				end

				return stats
			end

			achievement_definition_data:add_achievement_family({
				icon = "content/ui/textures/icons/achievements/achievement_icon_0073",
				type = ACHIEVEMENT_TYPES_LOOKUP.multi_stat,
				category = category_name,
				target = #ADVENTURE_MISSION_TYPES,
				flags = {
					AchievementFlags.use_checkboxes,
				},
			}, {
				description = "loc_achievement_mission_difficulty_objectives_{index:%d}_description",
				id = "mission_difficulty_objectives_{index:%d}",
				title = "loc_achievement_mission_difficulty_objectives_{index:%d}_name",
				stats = _generate_mission_completion_per_difficulty_stats,
			}, {
				{
					difficulty = 1,
				},
				{
					difficulty = 2,
				},
				{
					difficulty = 3,
				},
				{
					difficulty = 4,
				},
				{
					difficulty = 5,
				},
			})
		end

		local group_missions_requirements = {
			"type_1_mission_2",
			"type_2_mission_2",
			"type_3_mission_2",
			"type_4_mission_2",
			"type_5_mission_2",
			"type_6_mission_2",
			"type_7_mission_2",
		}

		achievement_definition_data:add_single_achievement("group_missions", {
			description = "loc_achievement_group_missions_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0078",
			title = "loc_achievement_group_missions_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.meta,
			target = #group_missions_requirements,
			achievements = table.set(group_missions_requirements),
			category = category_name,
			flags = {},
		})
		achievement_definition_data:add_tiered_target_achievement_family("mission_auric_{index:%d}", {
			category = "mission_auric",
			description = "loc_achievement_mission_auric_x_description",
			icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_0012",
			stat_name = "auric_missions",
			title = "loc_achievement_mission_auric_x_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			flags = {},
		}, {
			1,
			20,
			50,
			100,
			250,
		})
		achievement_definition_data:add_tiered_target_achievement_family("mission_auric_maelstrom_{index:%d}", {
			category = "mission_auric",
			description = "loc_achievement_mission_auric_maelstrom_x_description",
			icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_0013",
			stat_name = "mission_auric_maelstrom",
			title = "loc_achievement_mission_auric_maelstrom_x_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			flags = {},
		}, {
			1,
			5,
			30,
		})
		achievement_definition_data:add_single_achievement("mission_auric_flawless_maelstrom", {
			category = "mission_auric",
			description = "loc_achievement_mission_auric_flawless_description",
			icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_0012",
			stat_name = "flawless_auric_maelstrom",
			target = 1,
			title = "loc_achievement_mission_auric_flawless_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			flags = {
				AchievementFlags.hide_progress,
			},
		})
		achievement_definition_data:add_single_achievement("mission_auric_flawless_maelstrom_won", {
			category = "mission_auric",
			description = "loc_achievement_mission_auric_flawless_maelstrom_x_description",
			icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_0014",
			stat_name = "flawless_auric_maelstrom_won",
			target = 1,
			title = "loc_achievement_mission_auric_flawless_maelstrom_x_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			flags = {
				AchievementFlags.hide_progress,
			},
		})
		achievement_definition_data:add_single_achievement("flawless_auric_maelstrom_consecutive", {
			category = "mission_auric",
			description = "loc_achievement_mission_consecutive_maelstrom_x_description",
			icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_0034",
			stat_name = "flawless_auric_maelstrom_consecutive",
			target = 5,
			title = "loc_achievement_mission_consecutive_maelstrom_x_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			flags = {},
		})
		achievement_definition_data:add_tiered_target_achievement_family("personal_mission_auric_flawless_{index:%d}", {
			category = "mission_auric",
			description = "loc_achievement_personal_flawless_auric_description",
			icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_0033",
			stat_name = "personal_flawless_auric",
			title = "loc_achievement_personal_flawless_auric_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			flags = {},
		}, {
			5,
			10,
		})
		achievement_definition_data:add_tiered_target_achievement_family("mission_maelstrom_{index:%d}", {
			category = "missions_general",
			description = "loc_achievement_mission_maelstrom_x_description",
			icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_0015",
			stat_name = "mission_maelstrom",
			title = "loc_achievement_mission_maelstrom_x_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			flags = {},
		}, {
			10,
			25,
			50,
		})
		achievement_definition_data:add_tiered_target_achievement_family("mission_tox_gas_{index:%d}", {
			category = "missions_general",
			description = "loc_achievement_mission_tox_gas_x_description",
			icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_0037",
			stat_name = "toxic_gas_circumstance_completed",
			title = "loc_achievement_mission_tox_gas_x_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			flags = {},
		}, {
			1,
			10,
			50,
		})
		achievement_definition_data:add_tiered_target_achievement_family("mission_ventilation_{index:%d}", {
			category = "missions_general",
			description = "loc_achievement_mission_ventilation_x_description",
			icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_0036",
			stat_name = "ventilation_circumstance_completed",
			title = "loc_achievement_mission_ventilation_x_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			flags = {},
		}, {
			1,
			10,
			50,
		})
		achievement_definition_data:add_tiered_target_achievement_family("mission_darkness_{index:%d}", {
			category = "missions_general",
			description = "loc_achievement_mission_darkness_x_description",
			icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_0035",
			stat_name = "darkness_circumstance_completed",
			title = "loc_achievement_mission_darkness_x_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			flags = {},
		}, {
			1,
			10,
			50,
		})
		achievement_definition_data:add_tiered_target_achievement_family("mission_havoc_{index:%d}", {
			category = "mission_havoc",
			description = "loc_achievement_havoc_veteran_desc",
			icon = "content/ui/textures/icons/achievements/havoc_achievements/havoc_missions_havoc_veteran",
			stat_name = "havoc_missions",
			title = "loc_achievement_havoc_veteran_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			flags = {},
		}, {
			10,
			25,
			50,
			75,
			100,
		})
		achievement_definition_data:add_tiered_target_achievement_family("havoc_win_assisted_{index:%d}", {
			category = "mission_havoc",
			description = "loc_achievement_havoc_clutch_description",
			icon = "content/ui/textures/icons/achievements/havoc_achievements/havoc_missions_expedited_backup",
			stat_name = "havoc_win_assisted",
			title = "loc_achievement_havoc_clutch_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			flags = {},
		}, {
			10,
			25,
			50,
			75,
			100,
		})

		local function _generate_havoc_rank_name()
			local havoc_rank_name

			return function (index, config, definition, key)
				local loc_variables = definition[key]

				loc_variables = loc_variables or {}
				havoc_rank_name = "loc_havoc_militarium_rank_" .. string.format("%02d", index)
				loc_variables.rank = Localize(havoc_rank_name)

				return loc_variables
			end
		end

		local function _generate_havoc_rank()
			local havoc_rank_thresholds = {
				5,
				10,
				15,
				20,
				25,
				30,
				35,
				40,
			}
			local havoc_rank

			return function (index, config, definition, key)
				local loc_variables = definition[key]

				loc_variables = loc_variables or {}
				havoc_rank = havoc_rank_thresholds[index]
				loc_variables.rank = tostring(havoc_rank)

				return loc_variables
			end
		end

		achievement_definition_data:add_achievement_family({
			category = "mission_havoc",
			description = "loc_achievement_havoc_tier_description",
			icon = "content/ui/textures/icons/achievements/havoc_achievements/havoc_missions_adept_of_the_53rd",
			target = 1,
			title = "loc_achievement_havoc_tier_reached",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			flags = {
				AchievementFlags.hide_progress,
			},
			loc_title_variables = {
				rank = Localize("loc_havoc_militarium_rank_01"),
			},
			loc_variables = {
				rank = Localize(40),
			},
		}, {
			id = "mission_havoc_rank_reached_0{index:%d}",
			stat_name = "havoc_rank_reached_0{index:%d}",
			loc_title_variables = _generate_havoc_rank_name(),
			loc_variables = _generate_havoc_rank(),
		}, {
			{},
			{},
			{},
			{},
			{},
			{},
			{},
			{},
		})
		achievement_definition_data:add_tiered_target_achievement_family("mission_havoc_caches_earned_{index:%d}", {
			category = "mission_havoc",
			description = "loc_achievement_havoc_weekly_cache_description",
			icon = "content/ui/textures/icons/achievements/havoc_achievements/havoc_missions_the_militarium_giveth",
			stat_name = "havoc_weekly_rewards_received",
			title = "loc_achievement_havoc_weekly_cache_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			flags = {},
		}, {
			1,
			5,
			10,
			15,
			20,
		})
		achievement_definition_data:add_single_achievement("flawless_havoc_won", {
			category = "mission_havoc",
			description = "loc_achievement_havoc_flawless_win_description",
			icon = "content/ui/textures/icons/achievements/havoc_achievements/havoc_missions_the_insane",
			stat_name = "flawless_havoc_won",
			target = 1,
			title = "loc_havoc_plus_flawless_win_name",
			type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
			flags = {
				AchievementFlags.hide_progress,
			},
			loc_variables = {
				rank = 35,
			},
		})
	end

	achievement_definition_data:add_single_achievement("mission_scavenge_samples", {
		category = "exploration_dust",
		description = "loc_achievement_mission_scavenge_samples_description",
		icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_challenge_0010",
		title = "loc_achievement_mission_scavenge_samples_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.direct_unlock,
		flags = {},
		loc_variables = {
			target = 5,
		},
	})
	achievement_definition_data:add_single_achievement("mission_propaganda_fan_kills", {
		category = "exploration_dust",
		description = "loc_achievement_mission_propganda_fan_kills_description",
		icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_challenge_0008",
		stat_name = "mission_propaganda_fan_kills",
		target = 10,
		title = "loc_achievement_mission_propganda_fan_kills_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		flags = {},
		loc_variables = {
			target = 10,
		},
	})
	achievement_definition_data:add_single_achievement("mission_raid_bottles", {
		category = "exploration_entertainment",
		description = "loc_achievement_mission_raid_bottles_description",
		icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_challenge_0026",
		stat_name = "mission_raid_bottles_destroyed",
		target = 12,
		title = "loc_achievement_mission_raid_bottles_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		flags = {},
	})
	achievement_definition_data:add_tiered_target_achievement_family("grimoire_recovered_{index:%d}", {
		category = "missions_general",
		description = "loc_achievement_mission_grimoire_recovery_description",
		icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_0031",
		stat_name = "grimoire_recovered_mission_won",
		title = "loc_achievement_mission_grimoire_recovery_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		flags = {},
	}, {
		1,
		10,
		25,
		45,
		75,
	})
	achievement_definition_data:add_tiered_target_achievement_family("scripture_recovered_{index:%d}", {
		category = "missions_general",
		description = "loc_achievement_mission_scripture_recovery_description",
		icon = "content/ui/textures/icons/achievements/mission_achievements/missions_achievement_0030",
		stat_name = "scripture_recovered_mission_won",
		title = "loc_achievement_mission_scripture_recovery_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		flags = {},
	}, {
		1,
		10,
		30,
		60,
		100,
	})

	local excluded_maps_for_puzzles = {
		core_research = true,
		op_no_mans_land = true,
		op_train = true,
		psykhanium = true,
		spillway = true,
	}

	for _, mission in ipairs(missions) do
		local mission_name = mission.name

		if not excluded_maps_for_puzzles[mission_name] then
			achievement_definition_data:add_single_achievement("mission_zone_" .. mission.name .. "_mission_collectible_1", {
				description = "loc_achievement_level_collectible_description",
				target = 1,
				title = "loc_achievement_level_collectible_name",
				type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
				category = mission.category.puzzle,
				icon = mission.icon.collectible,
				flags = {
					AchievementFlags.hide_progress,
				},
				stat_name = string.format("mission_%s_collectible", mission.name),
				loc_title_variables = {
					mission_name = Localize(mission.local_variable),
				},
				loc_variables = {
					mission_name = Localize(mission.local_variable),
				},
			})
		end
	end

	local excluded_zones = {
		depths = true,
		horde = true,
		operations = true,
	}

	for _, zone in ipairs(AchievementMissionGroups.zone_meta) do
		if not excluded_zones[zone.name] then
			achievement_definition_data:add_achievement_family({
				description = "loc_achievement_zone_wide_completion_description",
				type = ACHIEVEMENT_TYPES_LOOKUP.meta,
				icon = zone.icon,
				category = zone.category,
				flags = {},
				loc_title_variables = {
					zone_name = Localize(zone.local_variable),
				},
				loc_variables = {
					zone_name = Localize(zone.local_variable),
				},
			}, {
				title = "loc_achievement_zone_wide_completion_name",
				id = "group_mission_zone_wide_" .. zone.name .. "_completion",
				target = function (self, config)
					return #config
				end,
				achievements = function (self, config)
					return table.set(config)
				end,
			}, {
				zone.achievements,
			})
		end
	end
end

return _add_mission_achievement_definitions
