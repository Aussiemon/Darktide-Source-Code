-- chunkname: @scripts/settings/training_grounds/training_grounds_actions_lookup.lua

local ArchetypeTalents = require("scripts/settings/ability/archetype_talents/archetype_talents")
local PlayerTalents = require("scripts/utilities/player_talents/player_talents")
local actions_lookup = {
	attack_chains = {
		{
			description = "loc_weapon_action_title_light",
			input_action = "action_one_pressed",
		},
	},
	weapon_special_chainsword = {
		{
			description = "loc_tg_weapon_special_chainsword",
			input_action = "weapon_extra_pressed",
		},
	},
	weapon_special_dual_shivs = {
		{
			description = "loc_tg_weapon_special_shivs",
			input_action = "weapon_extra_pressed",
		},
	},
	weapon_special_forcesword = {
		{
			description = "loc_tg_input_description_melee_special_force_sword",
			input_action = "weapon_extra_pressed",
		},
	},
	weapon_special_ogrynknife = {
		{
			description = "loc_tg_weapon_special_combatblade",
			input_action = "weapon_extra_pressed",
		},
	},
	weapon_special_powermaul_p3 = {
		{
			description = "loc_tg_weapon_special_powermaul_p3",
			input_action = "weapon_extra_pressed",
		},
	},
	weapon_special_chainsword_2h_p2_m1 = {
		{
			description = "loc_tg_weapon_special_chainsword",
			input_action = "weapon_extra_pressed",
		},
	},
	attack_chains_heavy = {
		{
			description = "loc_heavy_attack",
			input_action = "action_one_hold",
		},
	},
	wield_psyker_ability = {
		{
			description = "loc_talents_category_tactical",
			input_action = "grenade_ability_pressed",
		},
	},
	activate_servo_skull_blitz_ability = {
		{
			description = "loc_talents_category_tactical",
			input_action = "grenade_ability_pressed",
		},
	},
	activate_servo_skull_tag_order = {
		{
			description = "loc_setting_com_wheel_double_tap",
			input_action = "smart_tag",
		},
	},
	wield_grenade = {
		{
			description = "loc_talents_category_tactical",
			input_action = "grenade_ability_pressed",
		},
	},
	activate_combat_ability = {
		{
			description = "loc_combat_ability_input",
			input_action = "combat_ability_pressed",
		},
	},
	activate_combat_ability_dauntless = {
		{
			description = "loc_ability_tutorial_dauntless_primary",
			input_action = "combat_ability_pressed",
			localization_context = function (player)
				local ability_extension = ScriptUnit.extension(player.player_unit, "ability_system")
				local abilities = ability_extension:equipped_abilities()
				local combat_ability = abilities.combat_ability

				for talent_name, talent in pairs(ArchetypeTalents.dauntless) do
					if table.safe_get(talent, "player_ability", "ability", "name") == combat_ability.name then
						return {
							ability = Localize(talent.display_name),
						}
					end
				end
			end,
		},
		{
			description = "loc_ability_tutorial_dauntless_secondary",
			input_action = "grenade_ability_pressed",
			localization_context = function (player)
				local ability_extension = ScriptUnit.extension(player.player_unit, "ability_system")
				local abilities = ability_extension:equipped_abilities()
				local grenade_ability = abilities.grenade_ability

				for talent_name, talent in pairs(ArchetypeTalents.dauntless) do
					if table.safe_get(talent, "player_ability", "ability", "name") == grenade_ability.name then
						return {
							ability = Localize(talent.display_name),
						}
					end
				end
			end,
		},
	},
	health_and_ammo_kits = {
		{
			description = "loc_utility_input_description",
			input_action = "wield_3",
		},
	},
	tag_and_world_markers = {
		{
			description = "loc_tag_input_description",
			input_action = "smart_tag",
		},
		{
			description = "loc_world_marker_input_description",
			input_action = "com_wheel",
		},
	},
	adamant_companion_targeting = {
		{
			description = "loc_talent_adamant_tagging_command",
			input_action = "smart_tag",
		},
	},
	sprint_and_slide = {
		{
			description = "loc_input_sprint",
			input_action = "sprint",
		},
		{
			description = "loc_input_slide",
			input_action = "crouch",
		},
	},
	push = {
		{
			description = "loc_block",
			input_action = "action_two_hold",
		},
		{
			description = "loc_pushf",
			input_action = "action_one_pressed",
		},
	},
	armor_heavy_attack = {
		{
			description = "loc_tg_armor_heavy_attack",
			input_action = "action_one_hold",
		},
	},
	push_follow_up = {
		{
			description = "loc_block",
			input_action = "action_two_hold",
		},
		{
			description = "loc_tg_push_follow",
			input_action = "action_one_hold",
		},
	},
	dodge = {
		{
			description = "loc_training_ground_move_left_description",
			input_action = {
				controller = "move_controller",
				keyboard = "keyboard_move_left",
			},
		},
		{
			description = "loc_training_ground_move_right_description",
			input_action = {
				controller = "move_controller",
				keyboard = "keyboard_move_right",
			},
		},
		{
			description = "loc_training_ground_move_backward_description",
			input_action = {
				controller = "move_controller",
				keyboard = "keyboard_move_backward",
			},
		},
		{
			description = "loc_training_ground_dodge_description",
			input_action = "dodge",
		},
	},
}

return actions_lookup
