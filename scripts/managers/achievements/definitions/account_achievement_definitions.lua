-- chunkname: @scripts/managers/achievements/definitions/account_achievement_definitions.lua

local AchievementClassGroups = require("scripts/settings/achievements/achievement_class_groups")
local AchievementTypes = require("scripts/managers/achievements/achievement_types")
local ACHIEVEMENT_TYPES_LOOKUP = table.enum(unpack(table.keys(AchievementTypes)))

local function _add_account_achievement_definitions(achievement_definition_data)
	do
		local category_name = "account"

		achievement_definition_data:old_add_numeric_target_achievement_family("multi_class_{index:%d}", {
			description = "loc_achievement_multi_class_x_description",
			icon = "content/ui/textures/icons/achievements/achievement_icon_0079",
			type = ACHIEVEMENT_TYPES_LOOKUP.meta,
			achievements = table.set({
				"rank_veteran_2_6",
				"rank_zealot_2_6",
				"rank_psyker_2_6",
				"rank_ogryn_2_6",
				"rank_adamant_2_6",
				"rank_broker_2_6",
				"rank_cryptic_2_6",
				"rank_dauntless_2_6",
			}),
			category = category_name,
			flags = {},
		}, {
			2,
			4,
		})

		local function _generate_class_meta_targets(max_target)
			local target = {
				5,
				15,
				25,
				35,
				45,
			}

			for i = #target, 1, -1 do
				if max_target < target[i] then
					target[i] = max_target

					if target[i] == target[i + 1] then
						table.remove(target, i + 1)
					end
				else
					break
				end
			end

			return function (index)
				return target[index]
			end, #target
		end

		for _, class in ipairs(AchievementClassGroups.classes) do
			local target, num_targets = _generate_class_meta_targets(#class.achievements)
			local configs = {}

			for ii = 1, num_targets do
				configs[ii] = class.achievements
			end

			achievement_definition_data:add_achievement_family({
				description = "loc_achievement_class_meta_description",
				title = "loc_achievement_class_meta_name",
				type = ACHIEVEMENT_TYPES_LOOKUP.meta,
				icon = class.icon,
				category = class.category,
				flags = {},
				loc_title_variables = {
					class_name = Localize(class.local_variable),
				},
				loc_variables = {
					class_name = Localize(class.local_variable),
				},
			}, {
				id = "group_mission_class_" .. class.name .. "_completion_{index:%d}",
				target = target,
				achievements = function (self, config)
					return table.set(config)
				end,
			}, {
				unpack(configs),
			})
		end
	end

	local category_name = "account"

	achievement_definition_data:add_single_achievement("prologue", {
		description = "loc_achievement_prologue_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0080",
		title = "loc_achievement_prologue_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.direct_unlock,
		category = category_name,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("basic_training", {
		description = "loc_achievement_basic_training_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0081",
		title = "loc_achievement_basic_training_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.direct_unlock,
		category = category_name,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("unlock_gadgets", {
		description = "loc_achievement_unlock_gadgets_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0077",
		title = "loc_achievement_unlock_gadgets_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.direct_unlock,
		category = category_name,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("unlock_contracts", {
		description = "loc_achievement_unlock_contracts_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0104",
		title = "loc_achievement_unlock_contracts_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.direct_unlock,
		category = category_name,
		flags = {},
	})
	achievement_definition_data:add_single_achievement("unlock_crafting", {
		description = "loc_achievement_unlock_crafting_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0105",
		title = "loc_achievement_unlock_crafting_name",
		type = ACHIEVEMENT_TYPES_LOOKUP.direct_unlock,
		category = category_name,
		flags = {},
	})
	achievement_definition_data:old_add_numeric_target_achievement_family("path_of_trust_{index:%d}", {
		description = "loc_achievement_path_of_trust_x_description",
		icon = "content/ui/textures/icons/achievements/achievement_icon_0082",
		type = ACHIEVEMENT_TYPES_LOOKUP.direct_unlock,
		category = category_name,
		flags = {},
	}, {
		1,
		2,
		3,
		4,
		5,
		6,
	})
end

return _add_account_achievement_definitions
