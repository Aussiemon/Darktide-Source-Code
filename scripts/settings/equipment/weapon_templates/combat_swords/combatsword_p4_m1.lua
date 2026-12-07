-- chunkname: @scripts/settings/equipment/weapon_templates/combat_swords/combatsword_p4_m1.lua

local ActionSweepSettings = require("scripts/settings/equipment/action_sweep_settings")
local ArmorSettings = require("scripts/settings/damage/armor_settings")
local BaseTemplateSettings = require("scripts/settings/equipment/weapon_templates/base_template_settings")
local BuffSettings = require("scripts/settings/buff/buff_settings")
local DamageProfileTemplates = require("scripts/settings/damage/damage_profile_templates")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local FootstepIntervalsTemplates = require("scripts/settings/equipment/footstep/footstep_intervals_templates")
local HapticTriggerTemplates = require("scripts/settings/equipment/haptic_trigger_templates")
local HitZone = require("scripts/utilities/attack/hit_zone")
local MeleeActionInputSetupMid = require("scripts/settings/equipment/weapon_templates/melee_action_input_setup_mid")
local PlayerCharacterConstants = require("scripts/settings/player_character/player_character_constants")
local SmartTargetingTemplates = require("scripts/settings/equipment/smart_targeting_templates")
local WeaponTraitsBespokeCombatSwordP4 = require("scripts/settings/equipment/weapon_traits/weapon_traits_bespoke_combatsword_p4")
local WeaponTraitTemplates = require("scripts/settings/equipment/weapon_templates/weapon_trait_templates/weapon_trait_templates")
local WeaponTweakTemplateSettings = require("scripts/settings/equipment/weapon_templates/weapon_tweak_template_settings")
local WoundsSettings = require("scripts/settings/wounds/wounds_settings")
local armor_types = ArmorSettings.types
local buff_stat_buffs = BuffSettings.stat_buffs
local damage_types = DamageSettings.damage_types
local default_hit_zone_priority = ActionSweepSettings.default_hit_zone_priority
local hit_zone_names = HitZone.hit_zone_names
local template_types = WeaponTweakTemplateSettings.template_types
local wield_inputs = PlayerCharacterConstants.wield_inputs
local wounds_shapes = WoundsSettings.shapes
local damage_trait_templates = WeaponTraitTemplates[template_types.damage]
local dodge_trait_templates = WeaponTraitTemplates[template_types.dodge]
local movement_curve_modifier_trait_templates = WeaponTraitTemplates[template_types.movement_curve_modifier]
local sprint_trait_templates = WeaponTraitTemplates[template_types.sprint]
local weapon_handling_trait_templates = WeaponTraitTemplates[template_types.weapon_handling]
local weapon_template = {}
local SPECIAL_RESOURCE_COST = 20

weapon_template.action_inputs = {
	wield = {
		buffer_time = 0.4,
		input_sequence = {
			{
				inputs = wield_inputs,
			},
		},
	},
	start_attack = {
		buffer_time = 0.35,
		max_queue = 1,
		reevaluation_time = 0.18,
		input_sequence = {
			{
				input = "action_one_hold",
				value = true,
			},
		},
	},
	attack_cancel = {
		buffer_time = 0.1,
		input_sequence = {
			{
				hold_input = "action_one_hold",
				input = "action_two_pressed",
				value = true,
			},
		},
	},
	light_attack = {
		buffer_time = 0.3,
		max_queue = 1,
		input_sequence = {
			{
				input = "action_one_hold",
				time_window = 0.35,
				value = false,
			},
		},
	},
	heavy_attack = {
		buffer_time = 0.5,
		max_queue = 1,
		input_sequence = {
			{
				duration = 0.35,
				input = "action_one_hold",
				value = true,
			},
			{
				auto_complete = true,
				input = "action_one_hold",
				time_window = 2.5,
				value = false,
			},
		},
	},
	attack_release = {
		buffer_time = 0,
		dont_queue = true,
		input_sequence = {
			{
				input = "action_one_hold",
				value = false,
				time_window = math.huge,
			},
		},
	},
	block = {
		buffer_time = 0.1,
		input_sequence = {
			{
				input = "action_two_hold",
				value = true,
			},
		},
	},
	block_release = {
		buffer_time = 0.35,
		max_queue = 1,
		input_sequence = {
			{
				input = "action_two_hold",
				value = false,
				time_window = math.huge,
			},
		},
	},
	push = {
		buffer_time = 0.2,
		input_sequence = {
			{
				hold_input = "action_two_hold",
				input = "action_one_pressed",
				value = true,
			},
		},
	},
	push_follow_up = {
		buffer_time = 0.3,
		input_sequence = {
			{
				duration = 0.3,
				hold_input = "action_two_hold",
				input = "action_one_hold",
				value = true,
			},
		},
	},
	push_follow_up_release = {
		buffer_time = 0,
		dont_queue = true,
		input_sequence = {
			{
				inputs = {
					{
						input = "action_one_hold",
						value = false,
					},
					{
						input = "action_two_hold",
						value = false,
					},
				},
				time_window = math.huge,
			},
		},
	},
	push_follow_up_early_release = {
		buffer_time = 0,
		dont_queue = true,
		input_sequence = {
			{
				input = "action_one_hold",
				value = false,
				time_window = math.huge,
			},
		},
	},
	special_action = {
		buffer_time = 0.4,
		max_queue = 1,
		input_sequence = {
			{
				input = "weapon_extra_pressed",
				value = true,
			},
		},
	},
	start_attack_special = {
		buffer_time = 0.4,
		max_queue = 1,
		reevaluation_time = 0.18,
		input_sequence = {
			{
				input = "weapon_extra_hold",
				value = true,
			},
		},
	},
	attack_cancel_special = {
		buffer_time = 0.1,
		input_sequence = {
			{
				hold_input = "weapon_extra_hold",
				input = "action_two_pressed",
				value = true,
			},
		},
	},
	light_attack_special = {
		buffer_time = 0.3,
		max_queue = 1,
		input_sequence = {
			{
				input = "weapon_extra_hold",
				time_window = 0.35,
				value = false,
			},
		},
	},
	heavy_attack_special = {
		buffer_time = 0.5,
		max_queue = 1,
		input_sequence = {
			{
				duration = 0.35,
				input = "weapon_extra_hold",
				value = true,
			},
			{
				auto_complete = true,
				input = "weapon_extra_hold",
				time_window = 1,
				value = false,
			},
		},
	},
	attack_release_special = {
		buffer_time = 0,
		dont_queue = true,
		input_sequence = {
			{
				input = "weapon_extra_hold",
				value = false,
				time_window = math.huge,
			},
		},
	},
}

table.add_missing(weapon_template.action_inputs, BaseTemplateSettings.action_inputs)

local action_input_hierarchy = table.clone(MeleeActionInputSetupMid.action_input_hierarchy)

weapon_template.action_input_hierarchy = action_input_hierarchy

local default_weapon_box = {
	0.13,
	0.13,
	1.1,
}
local hit_zone_priority = {
	[hit_zone_names.head] = 1,
	[hit_zone_names.torso] = 2,
	[hit_zone_names.upper_left_arm] = 3,
	[hit_zone_names.upper_right_arm] = 3,
	[hit_zone_names.upper_left_leg] = 3,
	[hit_zone_names.upper_right_leg] = 3,
}

table.add_missing(hit_zone_priority, default_hit_zone_priority)

weapon_template.actions = {
	action_wield = {
		allowed_during_sprint = true,
		anim_event = "equip",
		kind = "wield",
		sprint_ready_up_time = 0,
		total_time = 0.2,
		uninterruptible = true,
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			start_attack = {
				{
					action_name = "action_melee_start_1_special",
				},
				{
					action_name = "action_melee_start_1",
				},
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_special_bless",
			},
		},
	},
	action_melee_start_1 = {
		action_priority = 1,
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_left_diagonal_down",
		anim_event_3p = "heavy_charge_left_diagonal_down",
		kind = "block_windup",
		start_input = "start_attack",
		total_time = 4,
		action_movement_curve = {
			{
				modifier = 0.65,
				t = 0.05,
			},
			{
				modifier = 0.7,
				t = 0.1,
			},
			{
				modifier = 0.6,
				t = 0.25,
			},
			{
				modifier = 0.5,
				t = 0.4,
			},
			{
				modifier = 0.45,
				t = 0.5,
			},
			{
				modifier = 0.5,
				t = 0.55,
			},
			{
				modifier = 0.6,
				t = 3,
			},
			start_modifier = 0.75,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack = {
				action_name = "action_light_1",
				chain_time = 0,
			},
			heavy_attack = {
				action_name = "action_heavy_1",
				chain_time = 0.55,
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_heavy_1_special",
				chain_time = 0.575,
			},
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "heavy_attack",
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		action_condition_func = function (action_settings, condition_func_params, used_input, t, time_in_action)
			if not condition_func_params then
				return true
			end

			local weapon_extension = condition_func_params.weapon_extension
			local last_sweep_action_t = weapon_extension.last_sweep_action_t
			local next_allowed_sweep_action_t = last_sweep_action_t + 0.5

			if next_allowed_sweep_action_t <= t then
				return true
			end

			return false
		end,
		action_finish_func = function (reason, data, condition_func_params, t)
			if not condition_func_params then
				return
			end

			local weapon_extension = condition_func_params.weapon_extension
			local weapon_action_component = condition_func_params.weapon_action_component
			local start_t = weapon_action_component.start_t

			weapon_extension.last_sweep_action_t = start_t
		end,
	},
	action_melee_start_slide = {
		action_priority = 3,
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_left_diagonal_down",
		anim_event_3p = "heavy_charge_left_diagonal_down",
		invalid_start_action_for_stat_calculation = true,
		kind = "block_windup",
		start_input = "start_attack",
		total_time = 4,
		action_movement_curve = {
			{
				modifier = 0.65,
				t = 0.05,
			},
			{
				modifier = 0.7,
				t = 0.1,
			},
			{
				modifier = 0.6,
				t = 0.25,
			},
			{
				modifier = 0.5,
				t = 0.4,
			},
			{
				modifier = 0.45,
				t = 0.5,
			},
			{
				modifier = 0.5,
				t = 0.55,
			},
			{
				modifier = 0.6,
				t = 3,
			},
			start_modifier = 0.75,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack = {
				action_name = "action_light_3",
				chain_time = 0,
			},
			heavy_attack = {
				action_name = "action_heavy_1",
				chain_time = 0.55,
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_heavy_1_special",
				chain_time = 0.625,
			},
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "heavy_attack",
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		action_condition_func = function (action_settings, condition_func_params, used_input, t, time_in_action)
			return condition_func_params.movement_state_component.method == "sliding"
		end,
	},
	action_light_1 = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "attack_left_diagonal_down",
		anim_event_3p = "attack_swing_left_diagonal",
		damage_window_end = 0.38333333333333336,
		damage_window_start = 0.325,
		hit_armor_anim = "attack_hit_shield",
		hit_stop_anim = "hit_stop",
		kind = "sweep",
		range_mod = 1.25,
		start_input = nil,
		total_time = 2,
		weapon_handling_template = "time_scale_1",
		action_movement_curve = {
			{
				modifier = 1.15,
				t = 0.2,
			},
			{
				modifier = 1.05,
				t = 0.35,
			},
			{
				modifier = 0.7,
				t = 0.5,
			},
			{
				modifier = 0.65,
				t = 0.55,
			},
			{
				modifier = 0.65,
				t = 0.6,
			},
			{
				modifier = 1,
				t = 0.7,
			},
			{
				modifier = 1.05,
				t = 0.75,
			},
			{
				modifier = 1.04,
				t = 0.8,
			},
			{
				modifier = 1,
				t = 1,
			},
			start_modifier = 1.3,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			start_attack = {
				{
					action_name = "action_melee_start_2_special",
					chain_time = 0.4,
				},
				{
					action_name = "action_melee_start_2",
					chain_time = 0.4,
				},
			},
			block = {
				action_name = "action_block",
				chain_time = 0,
			},
			special_action = {
				action_name = "action_special_bless",
				chain_time = 0.6,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		hit_zone_priority = hit_zone_priority,
		weapon_box = default_weapon_box,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/combat_sword/swing_left_diagonal",
				anchor_point_offset = {
					0,
					0,
					-0.2,
				},
			},
		},
		damage_profile = DamageProfileTemplates.light_combatsword_linesman,
		damage_type = damage_types.metal_slashing_light,
		wounds_shape = wounds_shapes.left_45_slash,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
		action_finish_func = function (reason, data, condition_func_params, t)
			if not condition_func_params then
				return
			end

			local weapon_extension = condition_func_params.weapon_extension
			local weapon_action_component = condition_func_params.weapon_action_component
			local start_t = weapon_action_component.start_t

			weapon_extension.last_sweep_action_t = start_t
		end,
	},
	action_heavy_1 = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_attack_left_diagonal_down",
		anim_event_3p = "heavy_attack_left_diagonal_down",
		block_duration = 0.1,
		block_during_sweep = true,
		damage_window_end = 0.2833333333333333,
		damage_window_start = 0.16666666666666666,
		hit_armor_anim = "attack_hit_shield",
		hit_stop_anim = "hit_stop",
		kind = "sweep",
		range_mod = 1.275,
		start_input = nil,
		toggle_special_off_during_sweep = true,
		total_time = 1.5,
		weapon_handling_template = "time_scale_1",
		action_movement_curve = {
			{
				modifier = 1.3,
				t = 0.15,
			},
			{
				modifier = 1.25,
				t = 0.4,
			},
			{
				modifier = 0.5,
				t = 0.6,
			},
			{
				modifier = 1,
				t = 1,
			},
			start_modifier = 1.5,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions({
				chain_time = 0.3,
			}),
			start_attack = {
				{
					action_name = "action_melee_start_2_special",
					chain_time = 0.4,
				},
				{
					action_name = "action_melee_start_2",
					chain_time = 0.4,
				},
			},
			block = {
				action_name = "action_block",
				chain_time = 0.4,
				chain_until = 0.1,
			},
			special_action = {
				action_name = "action_special_bless",
				chain_time = 0.6,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		hit_zone_priority = hit_zone_priority,
		weapon_box = default_weapon_box,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/combat_sword/heavy_swing_left_diagonal_alt",
				anchor_point_offset = {
					0,
					0,
					-0.1,
				},
			},
		},
		damage_profile = DamageProfileTemplates.heavy_combatsword,
		damage_type = damage_types.metal_slashing_medium,
		wounds_shape = wounds_shapes.left_45_slash,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
	},
	action_melee_start_2 = {
		action_priority = 1,
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_right_diagonal",
		anim_event_3p = "heavy_charge_right_diagonal_down",
		hit_stop_anim = "attack_hit",
		kind = "block_windup",
		start_input = nil,
		total_time = 4,
		action_movement_curve = {
			{
				modifier = 0.65,
				t = 0.05,
			},
			{
				modifier = 0.7,
				t = 0.1,
			},
			{
				modifier = 0.6,
				t = 0.25,
			},
			{
				modifier = 0.5,
				t = 0.4,
			},
			{
				modifier = 0.45,
				t = 0.5,
			},
			{
				modifier = 0.5,
				t = 0.55,
			},
			{
				modifier = 0.6,
				t = 3,
			},
			start_modifier = 0.75,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack = {
				action_name = "action_light_2",
				chain_time = 0,
			},
			heavy_attack = {
				action_name = "action_heavy_2",
				chain_time = 0.55,
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_heavy_2_special",
				chain_time = 0.575,
			},
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "heavy_attack",
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
	},
	action_light_2 = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "attack_right_diagonal_down",
		anim_event_3p = "attack_swing_right_diagonal",
		damage_window_end = 0.48,
		damage_window_start = 0.35,
		hit_armor_anim = "attack_hit_shield",
		hit_stop_anim = "hit_stop",
		kind = "sweep",
		range_mod = 1.25,
		start_input = nil,
		total_time = 2,
		weapon_handling_template = "time_scale_1",
		action_movement_curve = {
			{
				modifier = 1.15,
				t = 0.2,
			},
			{
				modifier = 1.05,
				t = 0.35,
			},
			{
				modifier = 0.7,
				t = 0.5,
			},
			{
				modifier = 0.65,
				t = 0.55,
			},
			{
				modifier = 0.65,
				t = 0.6,
			},
			{
				modifier = 0.9,
				t = 0.8,
			},
			{
				modifier = 0.975,
				t = 0.85,
			},
			{
				modifier = 1,
				t = 1,
			},
			start_modifier = 1.3,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			start_attack = {
				{
					action_name = "action_melee_start_3_special",
					chain_time = 0.6,
				},
				{
					action_name = "action_melee_start_3",
					chain_time = 0.6,
				},
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_special_bless",
				chain_time = 0.7,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		hit_zone_priority = hit_zone_priority,
		weapon_box = default_weapon_box,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/combat_sword/swing_right_diagonal",
				anchor_point_offset = {
					0,
					0,
					-0.2,
				},
			},
		},
		damage_profile = DamageProfileTemplates.light_combatsword_linesman,
		damage_type = damage_types.metal_slashing_light,
		wounds_shape = wounds_shapes.right_45_slash,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
	},
	action_heavy_2 = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_attack_right_diagonal_down",
		anim_event_3p = "heavy_attack_right_diagonal_down",
		block_duration = 0.1,
		block_during_sweep = true,
		damage_window_end = 0.29,
		damage_window_start = 0.19,
		hit_armor_anim = "attack_hit_shield",
		hit_stop_anim = "hit_stop",
		kind = "sweep",
		range_mod = 1.275,
		start_input = nil,
		toggle_special_off_during_sweep = true,
		total_time = 1.5,
		weapon_handling_template = "time_scale_1",
		action_movement_curve = {
			{
				modifier = 1.3,
				t = 0.15,
			},
			{
				modifier = 1.25,
				t = 0.4,
			},
			{
				modifier = 0.5,
				t = 0.6,
			},
			{
				modifier = 1,
				t = 1,
			},
			start_modifier = 1.5,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions({
				chain_time = 0.3,
			}),
			start_attack = {
				{
					action_name = "action_melee_start_1_special",
					chain_time = 0.5,
				},
				{
					action_name = "action_melee_start_1",
					chain_time = 0.5,
				},
			},
			block = {
				action_name = "action_block",
				chain_time = 0.45,
				chain_until = 0.05,
			},
			special_action = {
				action_name = "action_special_bless",
				chain_time = 0.6,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		hit_zone_priority = hit_zone_priority,
		weapon_box = default_weapon_box,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/combat_sword/heavy_swing_right_diagonal",
				anchor_point_offset = {
					0,
					0,
					0,
				},
			},
		},
		damage_profile = DamageProfileTemplates.heavy_combatsword,
		damage_type = damage_types.metal_slashing_medium,
		wounds_shape = wounds_shapes.right_45_slash,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
	},
	action_melee_start_3 = {
		action_priority = 1,
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_left_diagonal_down",
		anim_event_3p = "heavy_charge_left_diagonal_down",
		kind = "block_windup",
		start_input = nil,
		total_time = 4,
		action_movement_curve = {
			{
				modifier = 0.65,
				t = 0.05,
			},
			{
				modifier = 0.7,
				t = 0.1,
			},
			{
				modifier = 0.6,
				t = 0.25,
			},
			{
				modifier = 0.5,
				t = 0.4,
			},
			{
				modifier = 0.45,
				t = 0.5,
			},
			{
				modifier = 0.5,
				t = 0.55,
			},
			{
				modifier = 0.6,
				t = 3,
			},
			start_modifier = 0.75,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack = {
				action_name = "action_light_3",
				chain_time = 0,
			},
			heavy_attack = {
				action_name = "action_heavy_1",
				chain_time = 0.55,
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_heavy_1_special",
				chain_time = 0.575,
			},
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "heavy_attack",
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
	},
	action_light_3 = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "attack_left_diagonal_up",
		anim_event_3p = "attack_swing_up_left",
		damage_window_end = 0.34,
		damage_window_start = 0.275,
		hit_armor_anim = "attack_hit_shield",
		hit_stop_anim = "hit_stop",
		kind = "sweep",
		power_level = 550,
		range_mod = 1.27,
		start_input = nil,
		total_time = 2,
		weapon_handling_template = "time_scale_1",
		action_movement_curve = {
			{
				modifier = 1.25,
				t = 0.2,
			},
			{
				modifier = 1.05,
				t = 0.35,
			},
			{
				modifier = 0.5,
				t = 0.5,
			},
			{
				modifier = 0.45,
				t = 0.55,
			},
			{
				modifier = 0.65,
				t = 0.6,
			},
			{
				modifier = 0.9,
				t = 0.8,
			},
			{
				modifier = 0.975,
				t = 0.85,
			},
			{
				modifier = 1,
				t = 1,
			},
			start_modifier = 1.3,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			start_attack = {
				{
					action_name = "action_melee_start_4_special",
					chain_time = 0.5,
				},
				{
					action_name = "action_melee_start_4",
					chain_time = 0.5,
				},
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_special_bless",
				chain_time = 0.6,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		hit_zone_priority = hit_zone_priority,
		weapon_box = default_weapon_box,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/combat_sword/swing_left_diagonal_up",
				anchor_point_offset = {
					0,
					0,
					-0.1,
				},
			},
		},
		damage_profile = DamageProfileTemplates.light_combatsword_linesman,
		damage_type = damage_types.metal_slashing_light,
		wounds_shape = wounds_shapes.right_45_slash,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
	},
	action_melee_start_4 = {
		action_priority = 1,
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_right_diagonal",
		anim_event_3p = "heavy_charge_right_diagonal_down",
		hit_stop_anim = "attack_hit",
		kind = "block_windup",
		start_input = nil,
		total_time = 4,
		action_movement_curve = {
			{
				modifier = 0.65,
				t = 0.05,
			},
			{
				modifier = 0.7,
				t = 0.1,
			},
			{
				modifier = 0.6,
				t = 0.25,
			},
			{
				modifier = 0.5,
				t = 0.4,
			},
			{
				modifier = 0.45,
				t = 0.5,
			},
			{
				modifier = 0.5,
				t = 0.55,
			},
			{
				modifier = 0.6,
				t = 3,
			},
			start_modifier = 0.75,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack = {
				action_name = "action_light_4",
				chain_time = 0,
			},
			heavy_attack = {
				action_name = "action_heavy_2",
				chain_time = 0.55,
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_heavy_2_special",
				chain_time = 0.575,
			},
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "heavy_attack",
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
	},
	action_light_4 = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "attack_down_right",
		anim_event_3p = "attack_swing_down",
		attack_direction_override = "down",
		damage_window_end = 0.45,
		damage_window_start = 0.355,
		hit_armor_anim = "attack_hit_shield",
		hit_stop_anim = "hit_stop",
		kind = "sweep",
		range_mod = 1.25,
		start_input = nil,
		total_time = 2,
		weapon_handling_template = "time_scale_1",
		action_movement_curve = {
			{
				modifier = 1.15,
				t = 0.2,
			},
			{
				modifier = 1.05,
				t = 0.35,
			},
			{
				modifier = 0.7,
				t = 0.5,
			},
			{
				modifier = 0.65,
				t = 0.55,
			},
			{
				modifier = 0.65,
				t = 0.6,
			},
			{
				modifier = 0.9,
				t = 0.8,
			},
			{
				modifier = 0.975,
				t = 0.85,
			},
			{
				modifier = 1,
				t = 1,
			},
			start_modifier = 1.3,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			start_attack = {
				{
					action_name = "action_melee_start_5_special",
					chain_time = 0.6,
				},
				{
					action_name = "action_melee_start_5",
					chain_time = 0.6,
				},
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_special_bless",
				chain_time = 0.7,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		hit_zone_priority = hit_zone_priority,
		weapon_box = default_weapon_box,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/combat_sword/swing_down_right",
				anchor_point_offset = {
					0,
					0,
					0,
				},
			},
		},
		damage_profile = DamageProfileTemplates.light_combatsword_smiter,
		damage_type = damage_types.metal_slashing_light,
		wounds_shape = wounds_shapes.vertical_slash,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
	},
	action_melee_start_5 = {
		action_priority = 1,
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_left_diagonal_down",
		anim_event_3p = "heavy_charge_left_diagonal_down",
		invalid_start_action_for_stat_calculation = true,
		kind = "block_windup",
		start_input = nil,
		total_time = 4,
		action_movement_curve = {
			{
				modifier = 0.65,
				t = 0.05,
			},
			{
				modifier = 0.7,
				t = 0.1,
			},
			{
				modifier = 0.6,
				t = 0.25,
			},
			{
				modifier = 0.5,
				t = 0.4,
			},
			{
				modifier = 0.45,
				t = 0.5,
			},
			{
				modifier = 0.5,
				t = 0.55,
			},
			{
				modifier = 0.6,
				t = 3,
			},
			start_modifier = 0.75,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack = {
				action_name = "action_light_1",
				chain_time = 0,
			},
			heavy_attack = {
				action_name = "action_heavy_1",
				chain_time = 0.55,
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_heavy_combo_special",
				chain_time = 0.575,
			},
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "heavy_attack",
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
	},
	action_block = {
		anim_end_event = "parry_finished",
		anim_event = "parry_pose",
		kind = "block",
		minimum_hold_time = 0.225,
		start_input = "block",
		stop_input = "block_release",
		total_time = math.huge,
		action_movement_curve = {
			{
				modifier = 0.75,
				t = 0.2,
			},
			{
				modifier = 0.82,
				t = 0.3,
			},
			{
				modifier = 0.8,
				t = 0.325,
			},
			{
				modifier = 0.81,
				t = 0.35,
			},
			{
				modifier = 0.85,
				t = 0.5,
			},
			{
				modifier = 0.85,
				t = 1,
			},
			{
				modifier = 0.8,
				t = 2,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			push = {
				action_name = "action_push",
			},
			special_action = {
				action_name = "action_special_bless",
			},
		},
	},
	action_push = {
		activation_cooldown = 0.2,
		anim_event = "attack_push",
		block_duration = 0.5,
		kind = "push",
		push_radius = 2.5,
		start_input = nil,
		total_time = 1,
		action_movement_curve = {
			{
				modifier = 1.4,
				t = 0.1,
			},
			{
				modifier = 0.5,
				t = 0.25,
			},
			{
				modifier = 0.5,
				t = 0.4,
			},
			{
				modifier = 1,
				t = 1,
			},
			start_modifier = 1.4,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			push_follow_up = {
				action_name = "action_pushfollow",
				chain_time = 0.25,
			},
			block = {
				action_name = "action_block",
				chain_time = 0.3,
			},
			start_attack = {
				{
					action_name = "action_melee_start_1_special",
					chain_time = 0.3,
				},
				{
					action_name = "action_melee_start_1",
					chain_time = 0.3,
				},
			},
			special_action = {
				action_name = "action_special_bless",
				chain_time = 0.45,
			},
		},
		inner_push_rad = math.pi * 0.25,
		outer_push_rad = math.pi * 1,
		inner_damage_profile = DamageProfileTemplates.default_push,
		inner_damage_type = damage_types.punch,
		outer_damage_profile = DamageProfileTemplates.light_push,
		outer_damage_type = damage_types.punch,
		haptic_trigger_template = HapticTriggerTemplates.melee.push,
	},
	action_pushfollow = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "attack_down_left",
		anim_event_3p = "attack_swing_down_left",
		attack_direction_override = "down",
		damage_window_end = 0.45,
		damage_window_start = 0.35,
		hit_armor_anim = "attack_hit_shield",
		kind = "sweep",
		range_mod = 1.28,
		start_input = nil,
		total_time = 2,
		weapon_handling_template = "time_scale_1",
		action_movement_curve = {
			{
				modifier = 1,
				t = 0.2,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			start_attack = {
				{
					action_name = "action_melee_start_4_special",
					chain_time = 0.5,
				},
				{
					action_name = "action_melee_start_4",
					chain_time = 0.5,
				},
			},
			block = {
				action_name = "action_block",
				chain_time = 0.5,
			},
			special_action = {
				action_name = "action_special_bless",
				chain_time = 0.6,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		hit_zone_priority = hit_zone_priority,
		weapon_box = default_weapon_box,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/combat_sword/swing_down_left",
				anchor_point_offset = {
					0.075,
					0,
					0,
				},
			},
		},
		damage_profile = DamageProfileTemplates.light_combatsword_smiter,
		damage_type = damage_types.metal_slashing_light,
		wounds_shape = wounds_shapes.vertical_slash,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
	},
	action_special_bless = {
		abort_sprint = true,
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "bless_special",
		anim_event_3p = "activate",
		buff_duration = 40,
		buff_to_add = "melee_power_bonus_on_bless",
		buff_trigger_time = 1.2,
		is_blessed_effect_action = true,
		kind = "block",
		prevent_sprint = true,
		resource_cost_consumption_time = 1.2,
		start_input = "special_action",
		total_time = 2,
		uninterruptible = true,
		weapon_handling_template = "time_scale_1",
		ability_resource_cost = SPECIAL_RESOURCE_COST,
		action_movement_curve = {
			{
				modifier = 0.4,
				t = 0.1,
			},
			{
				modifier = 0.3,
				t = 0.15,
			},
			{
				modifier = 0.5,
				t = 0.4,
			},
			{
				modifier = 0.85,
				t = 5,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions({
				chain_time = 0,
			}),
			start_attack = {
				{
					action_name = "action_melee_start_5_special",
					chain_time = 1.225,
				},
				{
					action_name = "action_melee_start_5",
					chain_time = 1.225,
				},
			},
			block = {
				action_name = "action_block",
				chain_time = 1.225,
			},
		},
		haptic_trigger_template = HapticTriggerTemplates.melee.none,
		action_condition_func = function (action_settings, condition_func_params, used_input, t, time_in_action)
			local ability_extension = condition_func_params.ability_extension

			if not ability_extension then
				return false
			end

			local buff_extension = condition_func_params.buff_extension
			local is_buff_active = buff_extension:has_buff_using_buff_template(action_settings.buff_to_add)

			if is_buff_active then
				return false
			end

			local ability_resource_cost = action_settings.ability_resource_cost
			local has_enough_ability_resource = ability_extension:has_enough_ability_resource("combat_ability", ability_resource_cost)

			return has_enough_ability_resource
		end,
	},
	action_melee_start_1_special = {
		action_priority = 2,
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_left_stab",
		anim_event_3p = "heavy_charge_stab_left",
		chain_anim_event = "heavy_charge_left_stab_pose",
		chain_anim_event_3p = "heavy_charge_stab_left",
		invalid_start_action_for_stat_calculation = true,
		kind = "block_windup",
		start_input = "start_attack",
		total_time = 4,
		action_movement_curve = {
			{
				modifier = 0.65,
				t = 0.05,
			},
			{
				modifier = 0.7,
				t = 0.1,
			},
			{
				modifier = 0.6,
				t = 0.25,
			},
			{
				modifier = 0.5,
				t = 0.4,
			},
			{
				modifier = 0.45,
				t = 0.5,
			},
			{
				modifier = 0.5,
				t = 0.55,
			},
			{
				modifier = 0.6,
				t = 3,
			},
			start_modifier = 0.75,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack = {
				action_name = "action_light_1",
				chain_time = 0,
			},
			heavy_attack = {
				action_name = "action_heavy_1_special",
				chain_time = 0.575,
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_heavy_1",
				chain_time = 0.55,
			},
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "heavy_attack",
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		action_condition_func = function (action_settings, condition_func_params, used_input, t, time_in_action)
			if not condition_func_params then
				return true
			end

			local weapon_extension = condition_func_params.weapon_extension
			local last_sweep_action_t = weapon_extension.last_sweep_action_t
			local next_allowed_sweep_action_t = last_sweep_action_t + 0.5

			if next_allowed_sweep_action_t <= t and condition_func_params.inventory_slot_component.special_active then
				return true
			end

			return false
		end,
		action_finish_func = function (reason, data, condition_func_params, t)
			if not condition_func_params then
				return
			end

			local weapon_extension = condition_func_params.weapon_extension
			local weapon_action_component = condition_func_params.weapon_action_component
			local start_t = weapon_action_component.start_t

			weapon_extension.last_sweep_action_t = start_t
		end,
	},
	action_melee_start_slide_special = {
		action_priority = 4,
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_left_stab",
		anim_event_3p = "heavy_charge_stab_left",
		chain_anim_event = "heavy_charge_left_stab_pose",
		chain_anim_event_3p = "heavy_charge_stab_left",
		invalid_start_action_for_stat_calculation = true,
		kind = "block_windup",
		start_input = "start_attack",
		total_time = 4,
		action_movement_curve = {
			{
				modifier = 0.65,
				t = 0.05,
			},
			{
				modifier = 0.7,
				t = 0.1,
			},
			{
				modifier = 0.6,
				t = 0.25,
			},
			{
				modifier = 0.5,
				t = 0.4,
			},
			{
				modifier = 0.45,
				t = 0.5,
			},
			{
				modifier = 0.5,
				t = 0.55,
			},
			{
				modifier = 0.6,
				t = 3,
			},
			start_modifier = 0.75,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack = {
				action_name = "action_light_3",
				chain_time = 0,
			},
			heavy_attack = {
				action_name = "action_heavy_1_special",
				chain_time = 0.55,
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_heavy_1",
				chain_time = 0.625,
			},
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "heavy_attack",
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		action_condition_func = function (action_settings, condition_func_params, used_input, t, time_in_action)
			return condition_func_params.movement_state_component.method == "sliding" and condition_func_params.inventory_slot_component.special_active
		end,
	},
	action_heavy_1_special = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_attack_left_stab_special",
		anim_event_3p = "heavy_attack_stab_left",
		attack_direction_override = "push",
		block_duration = 0.1,
		block_during_sweep = true,
		damage_window_end = 0.25,
		damage_window_start = 0.20833333333333334,
		hit_armor_anim = "attack_hit_shield",
		hit_stop_anim = "hit_stop",
		invalid_start_action_for_stat_calculation = true,
		kind = "sweep",
		range_mod = 1.275,
		start_input = nil,
		toggle_special_on_during_sweep = true,
		total_time = 1.5,
		weapon_handling_template = "time_scale_1",
		action_movement_curve = {
			{
				modifier = 1.3,
				t = 0.15,
			},
			{
				modifier = 1.25,
				t = 0.4,
			},
			{
				modifier = 0.5,
				t = 0.6,
			},
			{
				modifier = 1,
				t = 1,
			},
			start_modifier = 1.5,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions({
				chain_time = 0.3,
			}),
			start_attack = {
				action_name = "action_melee_start_4_special",
				chain_time = 0.6,
			},
			block = {
				action_name = "action_block",
				chain_time = 0.5,
				chain_until = 0.1,
			},
			special_action = {
				action_name = "action_special_bless",
				chain_time = 0.6,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		hit_zone_priority = hit_zone_priority,
		weapon_box = default_weapon_box,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/combat_sword/heavy_swing_left_stab_special",
				anchor_point_offset = {
					0.2,
					0,
					-0.1,
				},
			},
		},
		damage_profile = DamageProfileTemplates.heavy_combatsword_smiter_stab,
		damage_type = damage_types.metal_slashing_medium,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
	},
	action_melee_start_2_special = {
		action_priority = 2,
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_right_stab",
		anim_event_3p = "heavy_charge_stab_right",
		chain_anim_event = "heavy_charge_right_stab_pose",
		chain_anim_event_3p = "heavy_charge_stab_right",
		hit_stop_anim = "attack_hit",
		invalid_start_action_for_stat_calculation = true,
		kind = "block_windup",
		start_input = nil,
		total_time = 4,
		action_movement_curve = {
			{
				modifier = 0.65,
				t = 0.05,
			},
			{
				modifier = 0.7,
				t = 0.1,
			},
			{
				modifier = 0.6,
				t = 0.25,
			},
			{
				modifier = 0.5,
				t = 0.4,
			},
			{
				modifier = 0.45,
				t = 0.5,
			},
			{
				modifier = 0.5,
				t = 0.55,
			},
			{
				modifier = 0.6,
				t = 3,
			},
			start_modifier = 0.75,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack = {
				action_name = "action_light_2",
				chain_time = 0,
			},
			heavy_attack = {
				action_name = "action_heavy_2_special",
				chain_time = 0.575,
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_heavy_2",
				chain_time = 0.55,
			},
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "heavy_attack",
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		action_condition_func = function (action_settings, condition_func_params, used_input, t, time_in_action)
			return condition_func_params.inventory_slot_component.special_active
		end,
	},
	action_heavy_2_special = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_attack_right_stab_special",
		anim_event_3p = "heavy_attack_stab_right",
		attack_direction_override = "push",
		block_duration = 0.1,
		block_during_sweep = true,
		damage_window_end = 0.26666666666666666,
		damage_window_start = 0.23333333333333334,
		hit_armor_anim = "attack_hit_shield",
		hit_stop_anim = "hit_stop",
		invalid_start_action_for_stat_calculation = true,
		kind = "sweep",
		range_mod = 1.275,
		start_input = nil,
		sweep_trail_window_end = 0.9166666666666666,
		sweep_trail_window_start = 0.15,
		toggle_special_on_during_sweep = true,
		total_time = 1.5,
		weapon_handling_template = "time_scale_1",
		action_movement_curve = {
			{
				modifier = 1.3,
				t = 0.15,
			},
			{
				modifier = 1.25,
				t = 0.4,
			},
			{
				modifier = 0.5,
				t = 0.6,
			},
			{
				modifier = 1,
				t = 1,
			},
			start_modifier = 1.5,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions({
				chain_time = 0.3,
			}),
			start_attack = {
				action_name = "action_melee_start_3_special",
				chain_time = 0.6,
			},
			block = {
				action_name = "action_block",
				chain_time = 0.5,
				chain_until = 0.05,
			},
			special_action = {
				action_name = "action_special_bless",
				chain_time = 0.6,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		hit_zone_priority = hit_zone_priority,
		weapon_box = default_weapon_box,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/combat_sword/heavy_swing_right_stab_special",
				anchor_point_offset = {
					-0.15,
					0,
					-0.05,
				},
			},
		},
		damage_profile = DamageProfileTemplates.heavy_combatsword_smiter_stab,
		damage_type = damage_types.metal_slashing_medium,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
	},
	action_melee_start_3_special = {
		action_priority = 2,
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_left_stab",
		anim_event_3p = "heavy_charge_stab_left",
		chain_anim_event = "heavy_charge_left_stab_pose",
		chain_anim_event_3p = "heavy_charge_stab_left",
		invalid_start_action_for_stat_calculation = true,
		kind = "block_windup",
		start_input = nil,
		total_time = 4,
		action_movement_curve = {
			{
				modifier = 0.65,
				t = 0.05,
			},
			{
				modifier = 0.7,
				t = 0.1,
			},
			{
				modifier = 0.6,
				t = 0.25,
			},
			{
				modifier = 0.5,
				t = 0.4,
			},
			{
				modifier = 0.45,
				t = 0.5,
			},
			{
				modifier = 0.5,
				t = 0.55,
			},
			{
				modifier = 0.6,
				t = 3,
			},
			start_modifier = 0.75,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack = {
				action_name = "action_light_3",
				chain_time = 0,
			},
			heavy_attack = {
				action_name = "action_heavy_1_special",
				chain_time = 0.55,
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_heavy_1",
				chain_time = 0.575,
			},
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "heavy_attack",
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		action_condition_func = function (action_settings, condition_func_params, used_input, t, time_in_action)
			return condition_func_params.inventory_slot_component.special_active
		end,
	},
	action_melee_start_4_special = {
		action_priority = 2,
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_right_stab",
		anim_event_3p = "heavy_charge_stab_right",
		chain_anim_event = "heavy_charge_right_stab_pose",
		chain_anim_event_3p = "heavy_charge_stab_right",
		hit_stop_anim = "attack_hit",
		invalid_start_action_for_stat_calculation = true,
		kind = "block_windup",
		start_input = nil,
		total_time = 4,
		action_movement_curve = {
			{
				modifier = 0.65,
				t = 0.05,
			},
			{
				modifier = 0.7,
				t = 0.1,
			},
			{
				modifier = 0.6,
				t = 0.25,
			},
			{
				modifier = 0.5,
				t = 0.4,
			},
			{
				modifier = 0.45,
				t = 0.5,
			},
			{
				modifier = 0.5,
				t = 0.55,
			},
			{
				modifier = 0.6,
				t = 3,
			},
			start_modifier = 0.75,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack = {
				action_name = "action_light_4",
				chain_time = 0,
			},
			heavy_attack = {
				action_name = "action_heavy_2_special",
				chain_time = 0.55,
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_heavy_2",
				chain_time = 0.575,
			},
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "heavy_attack",
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		action_condition_func = function (action_settings, condition_func_params, used_input, t, time_in_action)
			return condition_func_params.inventory_slot_component.special_active
		end,
	},
	action_melee_start_5_special = {
		action_priority = 2,
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_left_stab",
		anim_event_3p = "heavy_charge_stab_left",
		chain_anim_event = "heavy_charge_left_stab_pose",
		chain_anim_event_3p = "heavy_charge_stab_left",
		invalid_start_action_for_stat_calculation = true,
		kind = "block_windup",
		start_input = nil,
		total_time = 4,
		action_movement_curve = {
			{
				modifier = 0.65,
				t = 0.05,
			},
			{
				modifier = 0.7,
				t = 0.1,
			},
			{
				modifier = 0.6,
				t = 0.25,
			},
			{
				modifier = 0.5,
				t = 0.4,
			},
			{
				modifier = 0.45,
				t = 0.5,
			},
			{
				modifier = 0.5,
				t = 0.55,
			},
			{
				modifier = 0.6,
				t = 3,
			},
			start_modifier = 0.75,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack = {
				action_name = "action_light_1",
				chain_time = 0,
			},
			heavy_attack = {
				action_name = "action_heavy_combo_special",
				chain_time = 0.55,
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_heavy_1",
				chain_time = 0.575,
			},
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "heavy_attack",
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		action_condition_func = function (action_settings, condition_func_params, used_input, t, time_in_action)
			return condition_func_params.inventory_slot_component.special_active
		end,
	},
	action_heavy_combo_special = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_attack_down_left",
		anim_event_3p = "heavy_attack_left_diagonal_down",
		attack_direction_override = "down",
		block_duration = 0.1,
		block_during_sweep = true,
		damage_window_end = 0.31666666666666665,
		damage_window_start = 0.20833333333333334,
		hit_armor_anim = "attack_hit_shield",
		hit_stop_anim = "hit_stop",
		invalid_start_action_for_stat_calculation = true,
		kind = "sweep",
		power_level = 550,
		range_mod = 1.275,
		start_input = nil,
		toggle_special_on_during_sweep = true,
		total_time = 1.5,
		weapon_handling_template = "time_scale_1",
		action_movement_curve = {
			{
				modifier = 1.3,
				t = 0.15,
			},
			{
				modifier = 1.25,
				t = 0.4,
			},
			{
				modifier = 0.5,
				t = 0.6,
			},
			{
				modifier = 1,
				t = 1,
			},
			start_modifier = 1.5,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions({
				chain_time = 0.3,
			}),
			start_attack = {
				action_name = "action_melee_start_2_special",
				chain_time = 0.6,
			},
			block = {
				action_name = "action_block",
				chain_time = 0.5,
				chain_until = 0.1,
			},
			special_action = {
				action_name = "action_special_bless",
				chain_time = 0.6,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		hit_zone_priority = hit_zone_priority,
		weapon_box = default_weapon_box,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/combat_sword/heavy_swing_down_left",
				anchor_point_offset = {
					0.1,
					0,
					0,
				},
			},
		},
		damage_profile = DamageProfileTemplates.heavy_combatsword_smiter_stab,
		damage_type = damage_types.metal_slashing_medium,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
	},
	action_inspect = BaseTemplateSettings.generate_inspect_action(),
	action_inspect_3p = BaseTemplateSettings.generate_inspect_3p_action(),
}

table.add_missing(weapon_template.actions, BaseTemplateSettings.actions)

weapon_template.anim_state_machine_3p = "content/characters/player/human/third_person/animations/dauntless_combat_sword"
weapon_template.anim_state_machine_1p = "content/characters/player/human/first_person/animations/dauntless_combat_sword"
weapon_template.weapon_box = {
	0.1,
	0.7,
	0.02,
}
weapon_template.hud_configuration = {
	uses_ammunition = false,
	uses_overheat = false,
}
weapon_template.sprint_ready_up_time = 0.3
weapon_template.max_first_person_anim_movement_speed = 5.8
weapon_template.damage_window_start_sweep_trail_offset = -0.45
weapon_template.damage_window_end_sweep_trail_offset = 0.45
weapon_template.ammo_template = "no_ammo"
weapon_template.weapon_special_class = "WeaponSpecialActivateToggle"
weapon_template.weapon_special_tweak_data = {
	deactivation_animation = "deactivate_automatic",
	deactivation_animation_delay = 0.4,
	deactivation_animation_on_abort = true,
	special_ability_resource_cost = SPECIAL_RESOURCE_COST,
	set_inactive_func = function (inventory_slot_component, reason, tweak_data)
		local disable_special_active = reason == "manual_toggle"

		if disable_special_active then
			inventory_slot_component.special_active = false
			inventory_slot_component.num_special_charges = 0
		end

		return true
	end,
}
weapon_template.fx_sources = {
	_bless = "fx_sword_bless",
	_block = "fx_block",
	_sweep = "fx_sweep",
}
weapon_template.crosshair = {
	crosshair_type = "dot",
}
weapon_template.hit_marker_type = "center"
weapon_template.keywords = {
	"melee",
	"combat_sword",
	"p4",
}
weapon_template.buffs = {
	on_equip = {
		"melee_power_bonus_on_block",
	},
}
weapon_template.dodge_template = "smiter_plus_eighty_percent_mobility_extra_dodge"
weapon_template.sprint_template = "default"
weapon_template.stamina_template = "default"
weapon_template.toughness_template = "default"
weapon_template.movement_curve_modifier_template = "chainsword_p1_m1"
weapon_template.footstep_intervals = FootstepIntervalsTemplates.combatsword
weapon_template.smart_targeting_template = SmartTargetingTemplates.default_melee
weapon_template.haptic_trigger_template = HapticTriggerTemplates.melee.medium
weapon_template.wieldable_slot_script_tweak_data = {
	effect_duration_mode = "buff_time",
	effect_fade_in_time = 2,
	effect_fade_out_time = 5,
	fx_source_name = "_bless",
}

local WeaponBarUIDescriptionTemplates = require("scripts/settings/equipment/weapon_bar_ui_description_templates")

weapon_template.base_stats = {
	combatsword_p4_m1_dps_stat = {
		display_name = "loc_stats_display_damage_stat",
		is_stat_trait = true,
		damage = {
			action_light_1 = {
				damage_trait_templates.combatsword_dps_stat,
				display_data = {
					prefix = "loc_weapon_action_title_light",
					display_stats = {
						targets = {
							{
								power_distribution = {
									attack = {
										display_name = "loc_weapon_stats_display_base_damage",
									},
								},
							},
						},
					},
				},
			},
			action_heavy_1 = {
				damage_trait_templates.combatsword_dps_stat,
				display_data = {
					prefix = "loc_weapon_action_title_heavy",
					display_stats = {
						targets = {
							{
								power_distribution = {
									attack = {
										display_name = "loc_weapon_stats_display_base_damage",
									},
								},
							},
						},
					},
				},
			},
			action_light_2 = {
				damage_trait_templates.combatsword_dps_stat,
			},
			action_heavy_2 = {
				damage_trait_templates.combatsword_dps_stat,
			},
			action_light_3 = {
				damage_trait_templates.combatsword_dps_stat,
			},
			action_light_4 = {
				damage_trait_templates.combatsword_dps_stat,
			},
			action_heavy_1_special = {
				damage_trait_templates.combatsword_dps_stat,
			},
			action_heavy_2_special = {
				damage_trait_templates.combatsword_dps_stat,
			},
			action_heavy_combo_special = {
				damage_trait_templates.combatsword_dps_stat,
			},
			action_pushfollow = {
				damage_trait_templates.combatsword_dps_stat,
			},
		},
	},
	combatsword_p4_m1_cleave_damage_and_targets_stat = {
		display_name = "loc_stats_display_cleave_damage_and_targets_stat",
		is_stat_trait = true,
		damage = {
			action_light_1 = {
				damage_trait_templates.combatsword_p4_m1_cleave_damage_and_targets_stat,
				display_data = {
					prefix = "loc_weapon_action_title_light",
					display_stats = {
						__all_basic_stats = true,
						targets = {
							[2] = {
								armor_damage_modifier = {
									attack = {
										[armor_types.unarmored] = {
											display_name = "loc_weapon_stats_display_cleave_unarmored",
										},
										[armor_types.disgustingly_resilient] = {
											display_name = "loc_weapon_stats_display_cleave_disgustingly_resilient",
										},
										[armor_types.resistant] = {
											display_name = "loc_weapon_stats_display_cleave_resistant",
										},
										[armor_types.berserker] = {
											display_name = "loc_weapon_stats_display_cleave_berserker",
										},
									},
								},
							},
						},
					},
				},
			},
			action_heavy_1 = {
				damage_trait_templates.combatsword_p4_m1_cleave_damage_and_targets_stat,
				display_data = {
					prefix = "loc_weapon_action_title_heavy",
					display_stats = {
						__all_basic_stats = true,
						targets = {
							[2] = {
								armor_damage_modifier = {
									attack = {
										[armor_types.unarmored] = {
											display_name = "loc_weapon_stats_display_cleave_unarmored",
										},
										[armor_types.disgustingly_resilient] = {
											display_name = "loc_weapon_stats_display_cleave_disgustingly_resilient",
										},
										[armor_types.resistant] = {
											display_name = "loc_weapon_stats_display_cleave_resistant",
										},
										[armor_types.berserker] = {
											display_name = "loc_weapon_stats_display_cleave_berserker",
										},
									},
								},
							},
						},
					},
				},
			},
			action_light_2 = {
				damage_trait_templates.combatsword_p4_m1_cleave_damage_and_targets_stat,
			},
			action_heavy_2 = {
				damage_trait_templates.combatsword_p4_m1_cleave_damage_and_targets_stat,
			},
			action_light_3 = {
				damage_trait_templates.combatsword_p4_m1_cleave_damage_and_targets_stat,
			},
			action_light_4 = {
				damage_trait_templates.combatsword_p4_m1_cleave_damage_and_targets_stat,
			},
			action_heavy_1_special = {
				damage_trait_templates.combatsword_p4_m1_cleave_damage_and_targets_stat,
			},
			action_heavy_2_special = {
				damage_trait_templates.combatsword_p4_m1_cleave_damage_and_targets_stat,
			},
			action_heavy_combo_special = {
				damage_trait_templates.combatsword_p4_m1_cleave_damage_and_targets_stat,
			},
			action_pushfollow = {
				damage_trait_templates.combatsword_p4_m1_cleave_damage_and_targets_stat,
			},
		},
	},
	combatsword_p4_m1_finesse_stat = {
		display_name = "loc_stats_display_finesse_stat",
		is_stat_trait = true,
		damage = {
			action_light_1 = {
				damage_trait_templates.combatsword_finesse_stat,
				display_data = {
					prefix = "loc_weapon_action_title_light",
					display_stats = {
						targets = {
							{
								boost_curve_multiplier_finesse = {},
							},
						},
					},
				},
			},
			action_heavy_1 = {
				damage_trait_templates.combatsword_finesse_stat,
				display_data = {
					prefix = "loc_weapon_action_title_heavy",
					display_stats = {
						targets = {
							{
								boost_curve_multiplier_finesse = {},
							},
						},
					},
				},
			},
			action_light_2 = {
				damage_trait_templates.combatsword_finesse_stat,
			},
			action_heavy_2 = {
				damage_trait_templates.combatsword_finesse_stat,
			},
			action_light_3 = {
				damage_trait_templates.combatsword_finesse_stat,
			},
			action_light_4 = {
				damage_trait_templates.combatsword_finesse_stat,
			},
			action_heavy_1_special = {
				damage_trait_templates.combatsword_finesse_stat,
			},
			action_heavy_2_special = {
				damage_trait_templates.combatsword_finesse_stat,
			},
			action_heavy_combo_special = {
				damage_trait_templates.combatsword_finesse_stat,
			},
			action_pushfollow = {
				damage_trait_templates.combatsword_finesse_stat,
			},
		},
		weapon_handling = {
			action_light_1 = {
				weapon_handling_trait_templates.default_finesse_stat,
				display_data = {
					prefix = "loc_weapon_action_title_light",
					display_stats = {
						__all_basic_stats = true,
					},
				},
			},
			action_heavy_1 = {
				weapon_handling_trait_templates.default_finesse_stat,
				display_data = {
					prefix = "loc_weapon_action_title_heavy",
					display_stats = {
						__all_basic_stats = true,
					},
				},
			},
			action_light_2 = {
				weapon_handling_trait_templates.default_finesse_stat,
			},
			action_heavy_2 = {
				weapon_handling_trait_templates.default_finesse_stat,
			},
			action_light_3 = {
				weapon_handling_trait_templates.default_finesse_stat,
			},
			action_light_4 = {
				weapon_handling_trait_templates.default_finesse_stat,
			},
			action_heavy_1_special = {
				weapon_handling_trait_templates.default_finesse_stat,
			},
			action_heavy_2_special = {
				weapon_handling_trait_templates.default_finesse_stat,
			},
			action_heavy_combo_special = {
				weapon_handling_trait_templates.default_finesse_stat,
			},
			action_pushfollow = {
				weapon_handling_trait_templates.default_finesse_stat,
			},
		},
	},
	combatsword_p4_m1_first_target_stat = {
		display_name = "loc_stats_display_first_target_stat",
		is_stat_trait = true,
		damage = {
			action_light_1 = {
				damage_trait_templates.default_first_target_stat,
				display_data = {
					prefix = "loc_weapon_action_title_light",
					display_stats = {
						__all_basic_stats = true,
					},
				},
			},
			action_heavy_1 = {
				damage_trait_templates.default_first_target_stat,
				display_data = {
					prefix = "loc_weapon_action_title_heavy",
					display_stats = {
						__all_basic_stats = true,
					},
				},
			},
			action_light_2 = {
				damage_trait_templates.default_first_target_stat,
			},
			action_heavy_2 = {
				damage_trait_templates.default_first_target_stat,
			},
			action_light_3 = {
				damage_trait_templates.default_first_target_stat,
			},
			action_light_4 = {
				damage_trait_templates.default_first_target_stat,
			},
			action_heavy_1_special = {
				damage_trait_templates.default_first_target_stat,
			},
			action_heavy_2_special = {
				damage_trait_templates.default_first_target_stat,
			},
			action_heavy_combo_special = {
				damage_trait_templates.default_first_target_stat,
			},
			action_pushfollow = {
				damage_trait_templates.default_first_target_stat,
			},
		},
	},
	combatsword_p4_m1_mobility_stat = {
		display_name = "loc_stats_display_mobility_stat",
		is_stat_trait = true,
		dodge = {
			base = {
				dodge_trait_templates.eighty_percent_mobility_extra_dodge_stat,
				display_data = WeaponBarUIDescriptionTemplates.all_basic_stats,
			},
		},
		sprint = {
			base = {
				sprint_trait_templates.default_sprint_stat,
				display_data = WeaponBarUIDescriptionTemplates.all_basic_stats,
			},
		},
		movement_curve_modifier = {
			base = {
				movement_curve_modifier_trait_templates.default_movement_curve_modifier_stat,
				display_data = WeaponBarUIDescriptionTemplates.all_basic_stats,
			},
		},
	},
}
weapon_template.traits = {}

local weapon_traits_bespoke_combatsword_p4 = table.ukeys(WeaponTraitsBespokeCombatSwordP4)

table.append(weapon_template.traits, weapon_traits_bespoke_combatsword_p4)

weapon_template.displayed_keywords = {
	{
		description = "loc_weapon_keyword_windup_block_mouseover",
		display_name = "loc_weapon_keyword_windup_block",
	},
	{
		display_name = "loc_weapon_keyword_melee_power_bonus_on_block",
	},
}
weapon_template.displayed_attacks = {
	primary = {
		display_name = "loc_gestalt_linesman",
		type = "linesman",
		attack_chain = {
			"linesman",
			"linesman",
			"linesman",
			"smiter",
		},
	},
	secondary = {
		display_name = "loc_gestalt_linesman",
		type = "linesman",
		attack_chain = {
			"linesman",
			"linesman",
		},
	},
	special = {
		desc = "loc_weapon_special_activate_combatsword_p4_alt_desc",
		display_name = "loc_weapon_keyword_melee_power_bonus_on_bless",
		type = "special_attack",
		loc_variables = {
			resource_cost = SPECIAL_RESOURCE_COST,
		},
	},
}
weapon_template.explicit_combo = {
	{
		"action_light_1",
		"action_light_2",
		"action_light_3",
		"action_light_4",
	},
	{
		"action_heavy_1",
		"action_heavy_2",
	},
}
weapon_template.weapon_card_data = {
	main = {
		{
			header = "light",
			icon = "linesman",
			value_func = "primary_attack",
		},
		{
			header = "heavy",
			icon = "smiter",
			value_func = "secondary_attack",
		},
	},
	weapon_special = {
		header = "special_attack",
		icon = "special_attack",
	},
}
weapon_template.special_action_name = "action_heavy_1_special"

weapon_template.action_inspect_3p_screen_ui_validation = function (wielded_slot_id, item, current_action, current_action_name, player)
	return current_action_name == "action_inspect_3p"
end

weapon_template.action_inspect_3p_base_screen_ui_validation = function (wielded_slot_id, item, current_action, current_action_name, player)
	return current_action_name == "action_inspect"
end

return weapon_template
