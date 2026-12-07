-- chunkname: @scripts/managers/achievements/definitions/game_mode/expedition_achievement_definitions.lua

local AchievementFlags = require("scripts/settings/achievements/achievement_flags")
local AchievementTypes = require("scripts/managers/achievements/achievement_types")
local ACHIEVEMENT_TYPES_LOOKUP = table.enum(unpack(table.keys(AchievementTypes)))

local function _add_mission_achievement_definitions(achievement_definition_data)
	achievement_definition_data:add_tiered_target_achievement_family("expeditions_extract_loot_total_{index:%d}", {
		category = "mission_expeditions",
		description = "loc_achievement_extract_loot_total_description",
		icon = "content/ui/textures/icons/achievements/expeditions_achievements/expeditions_extract_loot_total",
		stat_name = "expedition_total_loot_extracted",
		title = "loc_achievement_extract_loot_total_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		flags = {},
	}, {
		40000,
		100000,
		250000,
	})
	achievement_definition_data:add_tiered_target_achievement_family("expeditions_luggable_loot_deposit_{index:%d}", {
		category = "mission_expeditions",
		description = "loc_expeditions_luggable_loot_deposit_description",
		icon = "content/ui/textures/icons/achievements/expeditions_achievements/expeditions_luggable_loot_deposit",
		stat_name = "expedition_total_luggables_retrieved",
		title = "loc_expeditions_luggable_loot_deposit_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		flags = {},
	}, {
		10,
		50,
		100,
	})
	achievement_definition_data:add_single_achievement("expeditions_use_loot_converter", {
		category = "mission_expeditions",
		description = "loc_achievement_expeditions_use_loot_converter_description",
		icon = "content/ui/textures/icons/achievements/expeditions_achievements/expeditions_use_loot_converter",
		title = "loc_achievement_expeditions_use_loot_converter_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.direct_unlock,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("expeditions_extract_with_luggable_loot", {
		category = "mission_expeditions",
		description = "loc_achievement_expeditions_extract_with_luggable_loot_description",
		icon = "content/ui/textures/icons/achievements/expeditions_achievements/expeditions_extract_with_luggable_loot",
		title = "loc_achievement_expeditions_extract_with_luggable_loot_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.direct_unlock,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("expeditions_extract_at_last_location", {
		category = "mission_expeditions",
		description = "loc_achievement_expeditions_extract_at_last_location_description",
		icon = "content/ui/textures/icons/achievements/expeditions_achievements/expeditions_extract_at_last_location",
		stat_name = "expedition_last_location_extraction",
		target = 10,
		title = "loc_achievement_expeditions_extract_at_last_location_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("expeditions_extract_at_last_location_full_team", {
		category = "mission_expeditions",
		description = "loc_achievement_expeditions_extract_at_last_location_full_team_description",
		icon = "content/ui/textures/icons/achievements/expeditions_achievements/expeditions_extract_at_last_location_full_team",
		stat_name = "expedition_last_location_extraction_full_team",
		target = 1,
		title = "loc_achievement_expeditions_extract_at_last_location_full_team_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		flags = {
			AchievementFlags.hide_progress,
		},
	})
	achievement_definition_data:add_single_achievement("expeditions_complete_exit_within", {
		category = "mission_expeditions",
		description = "loc_achievement_expeditions_complete_exit_within_description",
		icon = "content/ui/textures/icons/achievements/expeditions_achievements/expeditions_complete_exit_within",
		title = "loc_achievement_expeditions_complete_exit_within_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.direct_unlock,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("expeditions_complete_extract_within", {
		category = "mission_expeditions",
		description = "loc_achievement_expeditions_complete_extract_within_description",
		icon = "content/ui/textures/icons/achievements/expeditions_achievements/expeditions_complete_extract_within",
		title = "loc_achievement_expeditions_complete_extract_within_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.direct_unlock,
		flags = {},
	})
	achievement_definition_data:add_tiered_target_achievement_family("expeditions_complete_opportunities_total_{index:%d}", {
		category = "mission_expeditions",
		description = "loc_achievement_expeditions_complete_opportunities_total_description",
		icon = "content/ui/textures/icons/achievements/expeditions_achievements/expeditions_complete_opportunities_total",
		stat_name = "expedition_total_opportunities_completed",
		title = "loc_achievement_expeditions_complete_opportunities_total_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		flags = {},
	}, {
		5,
		25,
		50,
		200,
		500,
	})
	achievement_definition_data:add_single_achievement("expeditions_return_stolen_loot", {
		category = "mission_expeditions",
		description = "loc_achievement_expeditions_return_stolen_loot_description",
		icon = "content/ui/textures/icons/achievements/expeditions_achievements/expeditions_return_stolen_loot",
		stat_name = "session_team_expedition_stolen_loot_recovered",
		target = 15,
		title = "loc_achievement_expeditions_return_stolen_loot_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("expeditions_return_dropped_loot", {
		category = "mission_expeditions",
		description = "loc_achievement_expeditions_return_dropped_loot_description",
		icon = "content/ui/textures/icons/achievements/expeditions_achievements/expeditions_return_dropped_loot",
		stat_name = "session_team_expedition_dropped_loot_recovered",
		target = 15,
		title = "loc_achievement_expeditions_return_dropped_loot_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("expeditions_complete_self_marked_opportunities", {
		category = "mission_expeditions",
		description = "loc_achievement_expeditions_complete_self_marked_opportunities_description",
		icon = "content/ui/textures/icons/achievements/expeditions_achievements/expeditions_complete_self_marked_opportunities",
		title = "loc_achievement_expeditions_complete_self_marked_opportunities_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.direct_unlock,
		flags = {},
	})
	achievement_definition_data:add_tiered_target_achievement_family("expeditions_spend_in_shop_{index:%d}", {
		category = "mission_expeditions",
		description = "loc_achievement_expeditions_spend_in_shop_description",
		icon = "content/ui/textures/icons/achievements/expeditions_achievements/expeditions_spend_in_shop",
		stat_name = "expedition_total_spent_in_store",
		title = "loc_achievement_expeditions_spend_in_shop_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		flags = {},
	}, {
		100,
		500,
		1000,
		10000,
		20000,
	})
	achievement_definition_data:add_tiered_target_achievement_family("expedition_unlock_nodes_{index:%d}", {
		category = "mission_expeditions",
		description = "loc_achievement_expeditions_unlock_nodes_description",
		icon = "content/ui/textures/icons/achievements/expeditions_achievements/expedition_unlock_nodes",
		stat_name = "expedition_meta_nodes_unlocked",
		title = "loc_achievement_expeditions_unlock_nodes_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.increasing_stat,
		flags = {},
	}, {
		1,
		6,
		18,
	})

	local expeditions_tutorial_penances = {
		expeditions_complete_exit_within = true,
		expeditions_complete_extract_within = true,
		expeditions_complete_opportunities_total_3 = true,
		expeditions_complete_self_marked_opportunities = true,
		expeditions_extract_at_last_location = true,
		expeditions_extract_at_last_location_full_team = true,
		expeditions_extract_with_luggable_loot = true,
		expeditions_luggable_loot_deposit_2 = true,
		expeditions_return_dropped_loot = true,
		expeditions_return_stolen_loot = true,
		expeditions_use_loot_converter = true,
	}

	achievement_definition_data:add_achievement_family({
		category = "mission_expeditions",
		description = "loc_achievement_expeditions_expeditions_meta_tutorial_description",
		icon = "content/ui/textures/icons/achievements/expeditions_achievements/expeditions_meta_tutorial",
		title = "loc_achievement_expeditions_meta_tutorial_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.meta,
		achievements = expeditions_tutorial_penances,
		flags = {},
	}, {
		id = "expeditions_meta_tutorial_{index:%d}",
		target = function (self, config)
			return config
		end,
	}, {
		6,
		10,
	})
end

return _add_mission_achievement_definitions
