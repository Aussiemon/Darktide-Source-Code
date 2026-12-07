-- chunkname: @scripts/settings/equipment/weapon_templates/combat_abilities/dauntless_area_buff_drone.lua

local ActionInputHierarchy = require("scripts/utilities/action/action_input_hierarchy")
local BaseTemplateSettings = require("scripts/settings/equipment/weapon_templates/base_template_settings")
local FootstepIntervalsTemplates = require("scripts/settings/equipment/footstep/footstep_intervals_templates")
local SmartTargetingTemplates = require("scripts/settings/equipment/smart_targeting_templates")
local TalentSettings = require("scripts/settings/talent/talent_settings")
local talent_settings = TalentSettings.dauntless
local weapon_template = {}

weapon_template.action_inputs = {
	place_aim_start = {
		buffer_time = 0,
		input_sequence = nil,
	},
	place_aim_end = {
		buffer_time = 0.6,
		input_sequence = {
			{
				input_alias = "wielded_input_hold",
				value = false,
				time_window = math.huge,
			},
		},
	},
	unwield_to_previous = {
		buffer_time = 0,
		input_sequence = nil,
	},
	no_running_action_unwield_to_previous = {
		buffer_time = 0,
		input_sequence = nil,
	},
	cancel = {
		buffer_time = 0,
		clear_input_queue = true,
		input_sequence = {
			{
				input = "action_two_pressed",
				value = true,
			},
		},
	},
}

table.add_missing(weapon_template.action_inputs, BaseTemplateSettings.action_inputs)

weapon_template.action_input_hierarchy = {
	{
		input = "place_aim_start",
		transition = {
			{
				input = "place_aim_end",
				transition = "stay",
			},
			{
				input = "wield",
				transition = "base",
			},
			{
				input = "unwield_to_previous",
				transition = "base",
			},
			{
				input = "cancel",
				transition = "base",
			},
		},
	},
	{
		input = "wield",
		transition = "base",
	},
	{
		input = "unwield_to_previous",
		transition = "base",
	},
	{
		input = "no_running_action_unwield_to_previous",
		transition = "base",
	},
	{
		input = "cancel",
		transition = "base",
	},
}

ActionInputHierarchy.add_missing(weapon_template.action_input_hierarchy, BaseTemplateSettings.action_input_hierarchy)

weapon_template.actions = {
	action_unwield_to_previous = {
		allowed_during_sprint = true,
		kind = "unwield_to_previous",
		skip_ability_chain_action_check = true,
		start_input = "no_running_action_unwield_to_previous",
		total_time = 0,
		uninterruptible = true,
		allowed_chain_actions = {},
	},
	action_wield = {
		allowed_during_sprint = true,
		anim_event = "equip",
		anim_event_3p = "to_grenade_stumm",
		kind = "wield",
		skip_ability_chain_action_check = true,
		sprint_ready_up_time = 0,
		total_time = 0.3,
		uninterruptible = true,
		weapon_handling_template = "time_scale_1",
		conditional_state_to_action_input = {
			action_end = {
				input_name = "place_aim_start",
			},
		},
		finish_reason_to_action_input = {
			ledge_vaulting = {
				input_name = "unwield_to_previous",
			},
			stunned = {
				input_name = "unwield_to_previous",
			},
			push = {
				input_name = "unwield_to_previous",
			},
		},
		allowed_chain_actions = {
			place_aim_start = {
				action_name = "action_place_aim",
				chain_time = 0.2,
			},
			unwield_to_previous = {
				action_name = "action_unwield_to_previous",
			},
			cancel = {
				action_name = "action_place_aim_cancel",
			},
		},
	},
	action_place_aim = {
		abort_sprint = true,
		allowed_during_sprint = true,
		anim_end_event = "to_unaim_arc",
		anim_event = "to_aim_arc",
		kind = "dummy",
		prevent_sprint = true,
		skip_ability_chain_action_check = true,
		start_input = nil,
		uninterruptible = true,
		total_time = math.huge,
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason == "hold_input_released"
		end,
		action_movement_curve = {
			{
				modifier = 0.75,
				t = 0.25,
			},
			{
				modifier = 0.5,
				t = 1,
			},
			start_modifier = 1,
		},
		finish_reason_to_action_input = {
			ledge_vaulting = {
				input_name = "unwield_to_previous",
			},
			stunned = {
				input_name = "unwield_to_previous",
			},
			push = {
				input_name = "unwield_to_previous",
			},
		},
		allowed_chain_actions = {
			place_aim_end = {
				action_name = "action_place",
			},
			cancel = {
				action_name = "action_place_aim_cancel",
			},
			unwield_to_previous = {
				action_name = "action_unwield_to_previous",
			},
		},
	},
	action_place = {
		abort_sprint = true,
		anim_end_event = "equip",
		anim_event = "quick_throw",
		anim_event_3p = "throw_underhand",
		consume_ability_usage_cost = true,
		exit_speed = 4,
		game_object_name = "predicted_projectile_unit",
		inherit_velocity_modifier = 1,
		kind = "place_predicted_unit",
		place_sfx = "wwise/events/player/play_dauntless_ability_auto_broadcaster_start",
		prevent_sprint = true,
		spawn_at_time = 0.6,
		start_input = nil,
		total_time = 0.7,
		uninterruptible = true,
		unit_name = "content/items/weapons/player/dauntless_drone_area_buff",
		unit_template_name = "dauntless_buff_drone",
		vo_tag = "ability_broadcaster_a",
		anim_end_event_condition_func = function (unit, data, end_reason)
			local ability_extension = ScriptUnit.has_extension(unit, "ability_system")
			local ability_type = "combat_ability"

			return ability_extension and ability_extension:can_use_ability(ability_type)
		end,
		network_life_time_restored = talent_settings.abilities.banner.network_life_time_restored,
		action_movement_curve = {
			{
				modifier = 0.15,
				t = 0.1,
			},
			{
				modifier = 0,
				t = 0.2,
			},
			{
				modifier = 0.2,
				t = 0.3,
			},
			{
				modifier = 0.8,
				t = 0.4,
			},
			{
				modifier = 1,
				t = 0.5,
			},
			start_modifier = 0.1,
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "unwield_to_previous",
			},
		},
		finish_reason_to_action_input = {
			ledge_vaulting = {
				input_name = "unwield_to_previous",
			},
			stunned = {
				input_name = "unwield_to_previous",
			},
			push = {
				input_name = "unwield_to_previous",
			},
		},
		allowed_chain_actions = {
			unwield_to_previous = {
				action_name = "action_unwield_to_previous",
			},
		},
	},
	action_place_aim_cancel = {
		allowed_during_sprint = true,
		anim_time_scale = 1,
		kind = "dummy",
		skip_ability_chain_action_check = true,
		start_input = nil,
		total_time = 0.22,
		uninterruptible = true,
		action_movement_curve = {
			{
				modifier = 0.5,
				t = 0.2,
			},
			{
				modifier = 0.4,
				t = 0.3,
			},
			{
				modifier = 1,
				t = 0.5,
			},
			start_modifier = 0.8,
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "unwield_to_previous",
			},
		},
		finish_reason_to_action_input = {
			ledge_vaulting = {
				input_name = "unwield_to_previous",
			},
			stunned = {
				input_name = "unwield_to_previous",
			},
			push = {
				input_name = "unwield_to_previous",
			},
		},
		allowed_chain_actions = {
			unwield_to_previous = {
				action_name = "action_unwield_to_previous",
			},
		},
	},
}

table.add_missing(weapon_template.actions, BaseTemplateSettings.actions)

weapon_template.keywords = {}
weapon_template.ammo_template = "no_ammo"
weapon_template.hud_configuration = {
	uses_ammunition = false,
	uses_overheat = false,
}
weapon_template.anim_state_machine_3p = "content/characters/player/human/third_person/animations/adamant_drone"
weapon_template.anim_state_machine_1p = "content/characters/player/human/first_person/animations/dauntless_drone"
weapon_template.smart_targeting_template = SmartTargetingTemplates.default_melee
weapon_template.fx_sources = {}
weapon_template.dodge_template = "default"
weapon_template.sprint_template = "default"
weapon_template.stamina_template = "default"
weapon_template.toughness_template = "default"
weapon_template.hud_icon = "content/ui/materials/icons/pocketables/hud/scripture"
weapon_template.hud_icon_small = "content/ui/materials/icons/throwables/hud/small/party_grenade"
weapon_template.footstep_intervals = FootstepIntervalsTemplates.default
weapon_template.hide_slot = true
weapon_template.not_scroll_wieldable = true

weapon_template.action_aim_screen_ui_validation = function (wielded_slot_id, item, current_action, current_action_name, player)
	return current_action_name == "action_aim"
end

weapon_template.action_aim_underhand_screen_ui_validation = function (wielded_slot_id, item, current_action, current_action_name, player)
	return current_action_name == "action_aim_underhand"
end

weapon_template.action_none_screen_ui_validation = function (wielded_slot_id, item, current_action, current_action_name, player)
	return not current_action_name or current_action_name == "none"
end

return weapon_template
