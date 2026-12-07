-- chunkname: @scripts/settings/equipment/weapon_templates/mauls_2h/maul_2h_p1_m1.lua

local ActionInputHierarchy = require("scripts/utilities/action/action_input_hierarchy")
local ActionSweepSettings = require("scripts/settings/equipment/action_sweep_settings")
local AimAssistTemplates = require("scripts/settings/equipment/aim_assist_templates")
local ArmorSettings = require("scripts/settings/damage/armor_settings")
local BaseTemplateSettings = require("scripts/settings/equipment/weapon_templates/base_template_settings")
local BuffSettings = require("scripts/settings/buff/buff_settings")
local DamageProfileTemplates = require("scripts/settings/damage/damage_profile_templates")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local FootstepIntervalsTemplates = require("scripts/settings/equipment/footstep/footstep_intervals_templates")
local HapticTriggerTemplates = require("scripts/settings/equipment/haptic_trigger_templates")
local HitZone = require("scripts/utilities/attack/hit_zone")
local MeleeActionInputSetupSlow = require("scripts/settings/equipment/weapon_templates/melee_action_input_setup_slow")
local PlayerCharacterConstants = require("scripts/settings/player_character/player_character_constants")
local SmartTargetingTemplates = require("scripts/settings/equipment/smart_targeting_templates")
local WeaponTraitsBespokeMaul2hP1 = require("scripts/settings/equipment/weapon_traits/weapon_traits_bespoke_maul_2h_p1")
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
local burninating_trait_templates = WeaponTraitTemplates[template_types.burninating]
local damage_trait_templates = WeaponTraitTemplates[template_types.damage]
local dodge_trait_templates = WeaponTraitTemplates[template_types.dodge]
local stamina_trait_templates = WeaponTraitTemplates[template_types.stamina]
local weapon_handling_trait_templates = WeaponTraitTemplates[template_types.weapon_handling]
local weapon_template = {}
local action_inputs = table.clone(MeleeActionInputSetupSlow.action_inputs)

action_inputs.special_action = {
	buffer_time = 0.5,
	input_sequence = {
		{
			input = "weapon_extra_hold",
			value = true,
		},
	},
}
action_inputs.special_action_release = {
	buffer_time = 0.4,
	input_sequence = {
		{
			duration = 0.25,
			input = "weapon_extra_hold",
			value = true,
		},
		{
			auto_complete = true,
			input = "weapon_extra_hold",
			time_window = 1.25,
			value = false,
		},
	},
}
action_inputs.special_action_cancel = {
	buffer_time = 0.1,
	input_sequence = {
		{
			hold_input = "weapon_extra_hold",
			input = "action_two_pressed",
			value = true,
		},
	},
}
action_inputs.block_hold = {
	buffer_time = 0.1,
	input_sequence = {
		{
			input = "action_two_hold",
			value = true,
		},
	},
}
action_inputs.block_pressed = {
	buffer_time = 0.1,
	input_sequence = {
		{
			input = "action_two_pressed",
			value = true,
		},
	},
}
action_inputs.block_release = {
	buffer_time = 0.35,
	max_queue = 1,
	input_sequence = {
		{
			input = "action_two_hold",
			value = false,
			time_window = math.huge,
		},
	},
}
action_inputs.wield = {
	buffer_time = 0.4,
	clear_input_queue = true,
	input_sequence = {
		{
			inputs = wield_inputs,
		},
	},
}
weapon_template.action_inputs = action_inputs

table.add_missing(weapon_template.action_inputs, BaseTemplateSettings.action_inputs)

weapon_template.action_input_hierarchy = table.clone(MeleeActionInputSetupSlow.action_input_hierarchy)

local new_start_attack_action_transition = {
	{
		input = "attack_cancel",
		transition = "base",
	},
	{
		input = "light_attack",
		transition = "base",
	},
	{
		input = "heavy_attack",
		transition = "base",
	},
	{
		input = "wield",
		transition = "base",
	},
	{
		input = "block",
		transition = "base",
	},
}

ActionInputHierarchy.update_hierarchy_entry(weapon_template.action_input_hierarchy, "start_attack", new_start_attack_action_transition)

local new_special_action_transition = {
	{
		input = "special_action_release",
		transition = "base",
	},
	{
		input = "special_action_cancel",
		transition = "base",
	},
	{
		input = "special_action",
		transition = "base",
	},
	{
		input = "start_attack",
		transition = "base",
	},
	{
		input = "attack_cancel",
		transition = "base",
	},
	{
		input = "wield",
		transition = "base",
	},
	{
		input = "block",
		transition = "base",
	},
}

ActionInputHierarchy.update_hierarchy_entry(weapon_template.action_input_hierarchy, "special_action", new_special_action_transition)

local new_block_action_transition = {
	{
		input = "block_release",
		transition = "base",
	},
	{
		input = "push",
		transition = {
			{
				input = "push_follow_up",
				transition = {
					{
						input = "push_follow_up_release",
						transition = "base",
					},
					{
						input = "wield",
						transition = "base",
					},
					{
						input = "special_action",
						transition = "base",
					},
					{
						input = "block",
						transition = "base",
					},
				},
			},
			{
				input = "push_follow_up_early_release",
				transition = "base",
			},
			{
				input = "special_action",
				transition = "base",
			},
		},
	},
	{
		input = "wield",
		transition = "base",
	},
}

ActionInputHierarchy.update_hierarchy_entry(weapon_template.action_input_hierarchy, "block", new_block_action_transition)
ActionInputHierarchy.add_missing(weapon_template.action_input_hierarchy, BaseTemplateSettings.action_input_hierarchy)

local hit_zone_priority = {
	[hit_zone_names.head] = 1,
	[hit_zone_names.torso] = 2,
	[hit_zone_names.upper_left_arm] = 3,
	[hit_zone_names.upper_right_arm] = 3,
	[hit_zone_names.upper_left_leg] = 3,
	[hit_zone_names.upper_right_leg] = 3,
}

table.add_missing(hit_zone_priority, default_hit_zone_priority)

local light_hitbox = {
	0.2,
	0.15,
	1.35,
}
local heavy_hitbox = {
	0.25,
	0.15,
	1.35,
}

weapon_template.actions = {
	action_wield = {
		allowed_during_sprint = true,
		anim_event = "equip_2h_powermaul",
		kind = "wield",
		sprint_ready_up_time = 0,
		total_time = 0.3,
		uninterruptible = true,
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			start_attack = {
				action_name = "action_melee_start_1",
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_special_activation_1",
			},
		},
	},
	action_melee_start_1 = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_left_diagonal_up",
		anim_event_3p = "attack_swing_charge_left",
		chain_anim_event = "heavy_charge_left_diagonal_up_pose",
		chain_anim_event_3p = "attack_swing_charge_left",
		kind = "windup",
		start_input = "start_attack",
		total_time = 3,
		action_movement_curve = {
			{
				modifier = 1,
				t = 0.05,
			},
			{
				modifier = 0.95,
				t = 0.1,
			},
			{
				modifier = 0.68,
				t = 0.25,
			},
			{
				modifier = 0.65,
				t = 0.4,
			},
			{
				modifier = 0.65,
				t = 0.5,
			},
			{
				modifier = 0.635,
				t = 0.55,
			},
			{
				modifier = 0.3,
				t = 1.2,
			},
			{
				modifier = 0.1,
				t = 3,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack = {
				action_name = "action_light_1",
			},
			heavy_attack = {
				action_name = "action_heavy_1",
				chain_time = 0.53,
			},
			block = {
				action_name = "action_block",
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
	action_light_1 = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "attack_left_diagonal_down",
		anim_event_3p = "attack_swing_left_diagonal",
		damage_window_end = 0.4166666666666667,
		damage_window_start = 0.35,
		first_person_hit_anim = "hit_left_shake",
		hit_armor_anim = "attack_hit",
		hit_stop_anim = "attack_hit",
		kind = "sweep",
		range_mod = 1.2,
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
				modifier = 0.65,
				t = 0.4,
			},
			{
				modifier = 0.6,
				t = 0.45,
			},
			{
				modifier = 0.6,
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
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			start_attack = {
				action_name = "action_melee_start_2",
				chain_time = 0.68,
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_special_activation_1",
				chain_time = 0.55,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		hit_zone_priority = hit_zone_priority,
		weapon_box = light_hitbox,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/2h_maul/attack_left_diagonal_down",
				anchor_point_offset = {
					0.35,
					0,
					-0.35,
				},
			},
		},
		damage_profile = DamageProfileTemplates.maul_2h_light_tank,
		damage_type = damage_types.maul_2h_p1_blunt,
		damage_type_special_thresholds_override = {
			damage_types.maul_2h_p1_blunt,
			damage_types.maul_2h_p1_blunt_fire,
			damage_types.maul_2h_p1_blunt_fire,
			damage_types.maul_2h_p1_blunt_fire,
		},
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
		aim_assist_ramp_template = AimAssistTemplates.tank_swing,
		wounds_shape = wounds_shapes.horizontal_slash_coarse,
	},
	action_heavy_1 = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_attack_left_diagonal_up",
		anim_event_3p = "attack_swing_heavy_left",
		damage_window_end = 0.425,
		damage_window_start = 0.3458333333333333,
		first_person_hit_anim = "hit_left_shake",
		hit_armor_anim = "attack_hit",
		hit_stop_anim = "attack_hit",
		kind = "sweep",
		range_mod = 1.125,
		start_input = nil,
		total_time = 2,
		weapon_handling_template = "time_scale_1",
		action_movement_curve = {
			{
				modifier = 0.5,
				t = 0.1,
			},
			{
				modifier = 1.15,
				t = 0.15,
			},
			{
				modifier = 1.25,
				t = 0.25,
			},
			{
				modifier = 1.3,
				t = 0.35,
			},
			{
				modifier = 1.25,
				t = 0.45,
			},
			{
				modifier = 0.5,
				t = 0.47,
			},
			{
				modifier = 0.45,
				t = 0.6,
			},
			{
				modifier = 0.45,
				t = 0.65,
			},
			{
				modifier = 0.9,
				t = 0.8,
			},
			{
				modifier = 1,
				t = 1,
			},
			start_modifier = 0.4,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions({
				chain_time = 0.5,
			}),
			start_attack = {
				action_name = "action_melee_start_2",
				chain_time = 0.68,
			},
			block = {
				action_name = "action_block",
				chain_time = 0.5,
				chain_until = 0.2,
			},
			special_action = {
				action_name = "action_special_activation_1",
				chain_time = 0.68,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		weapon_box = heavy_hitbox,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/2h_maul/attack_heavy_left_diagonal_up",
				anchor_point_offset = {
					-0.1,
					0,
					-0.1,
				},
			},
		},
		damage_profile = DamageProfileTemplates.maul_2h_heavy_tank,
		damage_type = damage_types.maul_2h_p1_blunt_heavy,
		damage_type_special_thresholds_override = {
			damage_types.maul_2h_p1_blunt_heavy,
			damage_types.maul_2h_p1_blunt_heavy_fire,
			damage_types.maul_2h_p1_blunt_heavy_fire,
			damage_types.maul_2h_p1_blunt_heavy_fire,
		},
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
		aim_assist_ramp_template = AimAssistTemplates.tank_swing_heavy,
		wounds_shape = wounds_shapes.horizontal_slash_coarse,
	},
	action_melee_start_2 = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_right_diagonal_up",
		anim_event_3p = "attack_swing_charge_right_pose",
		kind = "windup",
		start_input = nil,
		total_time = 3,
		action_movement_curve = {
			{
				modifier = 1,
				t = 0.05,
			},
			{
				modifier = 0.95,
				t = 0.1,
			},
			{
				modifier = 0.68,
				t = 0.25,
			},
			{
				modifier = 0.65,
				t = 0.4,
			},
			{
				modifier = 0.65,
				t = 0.5,
			},
			{
				modifier = 0.635,
				t = 0.55,
			},
			{
				modifier = 0.3,
				t = 1.2,
			},
			{
				modifier = 0.3,
				t = 3,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack = {
				action_name = "action_light_2",
				chain_time = 0.1,
			},
			heavy_attack = {
				action_name = "action_heavy_2",
				chain_time = 0.6,
			},
			block = {
				action_name = "action_block",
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
		anim_event = "attack_right_down",
		anim_event_3p = "attack_swing_right_diagonal",
		damage_window_end = 0.5083333333333333,
		damage_window_start = 0.45,
		first_person_hit_anim = "hit_right_shake",
		hit_armor_anim = "attack_hit",
		hit_stop_anim = "attack_hit",
		kind = "sweep",
		range_mod = 1.1,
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
				modifier = 0.65,
				t = 0.4,
			},
			{
				modifier = 0.6,
				t = 0.45,
			},
			{
				modifier = 0.6,
				t = 0.6,
			},
			{
				modifier = 0.9,
				t = 0.7,
			},
			{
				modifier = 0.95,
				t = 0.75,
			},
			{
				modifier = 0.94,
				t = 0.8,
			},
			{
				modifier = 1,
				t = 1,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			start_attack = {
				action_name = "action_melee_start_3_alt",
				chain_time = 0.65,
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_special_activation_1",
				chain_time = 0.5,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		weapon_box = light_hitbox,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/2h_maul/attack_right_down",
				anchor_point_offset = {
					-0.05,
					0,
					0,
				},
			},
		},
		damage_profile = DamageProfileTemplates.maul_2h_light_smiter,
		damage_type = damage_types.maul_2h_p1_blunt,
		damage_type_special_thresholds_override = {
			damage_types.maul_2h_p1_blunt,
			damage_types.maul_2h_p1_blunt_fire,
			damage_types.maul_2h_p1_blunt_fire,
			damage_types.maul_2h_p1_blunt_fire,
		},
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
		aim_assist_ramp_template = AimAssistTemplates.tank_swing,
		wounds_shape = wounds_shapes.vertical_slash_coarse,
	},
	action_heavy_2 = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_attack_right_diagonal_up",
		anim_event_3p = "attack_swing_heavy_right",
		damage_window_end = 0.42083333333333334,
		damage_window_start = 0.3458333333333333,
		first_person_hit_anim = "hit_right_shake",
		hit_armor_anim = "attack_hit",
		hit_stop_anim = "attack_hit",
		kind = "sweep",
		range_mod = 1.15,
		start_input = nil,
		total_time = 2,
		weapon_handling_template = "time_scale_1",
		action_movement_curve = {
			{
				modifier = 0.5,
				t = 0.1,
			},
			{
				modifier = 1.15,
				t = 0.15,
			},
			{
				modifier = 1.25,
				t = 0.25,
			},
			{
				modifier = 1.3,
				t = 0.35,
			},
			{
				modifier = 1.25,
				t = 0.45,
			},
			{
				modifier = 0.5,
				t = 0.47,
			},
			{
				modifier = 0.45,
				t = 0.6,
			},
			{
				modifier = 0.45,
				t = 0.65,
			},
			{
				modifier = 0.9,
				t = 0.8,
			},
			{
				modifier = 1,
				t = 1,
			},
			start_modifier = 0.4,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions({
				chain_time = 0.5,
			}),
			start_attack = {
				action_name = "action_melee_start_3",
				chain_time = 0.58,
			},
			block = {
				action_name = "action_block",
				chain_time = 0.55,
				chain_until = 0.2,
			},
			special_action = {
				action_name = "action_special_activation_1",
				chain_time = 0.58,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		hit_zone_priority = hit_zone_priority,
		weapon_box = heavy_hitbox,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/2h_maul/attack_heavy_right_diagonal_up",
				anchor_point_offset = {
					0.1,
					0,
					-0.05,
				},
			},
		},
		damage_profile = DamageProfileTemplates.maul_2h_heavy_tank,
		damage_type = damage_types.maul_2h_p1_blunt_heavy,
		damage_type_special_thresholds_override = {
			damage_types.maul_2h_p1_blunt_heavy,
			damage_types.maul_2h_p1_blunt_heavy_fire,
			damage_types.maul_2h_p1_blunt_heavy_fire,
			damage_types.maul_2h_p1_blunt_heavy_fire,
		},
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
		aim_assist_ramp_template = AimAssistTemplates.tank_swing_heavy,
		wounds_shape = wounds_shapes.horizontal_slash_coarse,
	},
	action_melee_start_3 = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_left_diagonal_up",
		anim_event_3p = "attack_swing_charge_left",
		chain_anim_event = "heavy_charge_left_diagonal_up_pose",
		chain_anim_event_3p = "attack_swing_charge_left",
		kind = "windup",
		start_input = nil,
		total_time = 3,
		action_movement_curve = {
			{
				modifier = 1,
				t = 0.05,
			},
			{
				modifier = 0.95,
				t = 0.1,
			},
			{
				modifier = 0.68,
				t = 0.25,
			},
			{
				modifier = 0.65,
				t = 0.4,
			},
			{
				modifier = 0.65,
				t = 0.5,
			},
			{
				modifier = 0.635,
				t = 0.55,
			},
			{
				modifier = 0.3,
				t = 1.2,
			},
			{
				modifier = 0.3,
				t = 3,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack = {
				action_name = "action_light_3",
				chain_time = 0.1,
			},
			heavy_attack = {
				action_name = "action_heavy_1",
				chain_time = 0.55,
			},
			block = {
				action_name = "action_block",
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
	action_melee_start_3_alt = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_left_down",
		anim_event_3p = "attack_swing_charge_left_down",
		chain_anim_event = "heavy_charge_left_down_pose",
		chain_anim_event_3p = "attack_swing_charge_left_down",
		kind = "windup",
		start_input = nil,
		total_time = 3,
		action_movement_curve = {
			{
				modifier = 1,
				t = 0.05,
			},
			{
				modifier = 0.95,
				t = 0.1,
			},
			{
				modifier = 0.68,
				t = 0.25,
			},
			{
				modifier = 0.65,
				t = 0.4,
			},
			{
				modifier = 0.65,
				t = 0.5,
			},
			{
				modifier = 0.635,
				t = 0.55,
			},
			{
				modifier = 0.3,
				t = 1.2,
			},
			{
				modifier = 0.1,
				t = 3,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack = {
				action_name = "action_light_3",
			},
			heavy_attack = {
				action_name = "action_heavy_3",
				chain_time = 0.53,
			},
			block = {
				action_name = "action_block",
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
		anim_event = "attack_left",
		anim_event_3p = "attack_swing_left",
		damage_window_end = 0.49583333333333335,
		damage_window_start = 0.4125,
		first_person_hit_anim = "hit_left_shake",
		hit_armor_anim = "attack_hit",
		hit_stop_anim = "attack_hit",
		kind = "sweep",
		range_mod = 1.1,
		start_input = nil,
		total_time = 2,
		weapon_handling_template = "time_scale_1",
		action_movement_curve = {
			{
				modifier = 1.15,
				t = 0.21,
			},
			{
				modifier = 1.05,
				t = 0.35,
			},
			{
				modifier = 0.65,
				t = 0.4,
			},
			{
				modifier = 0.6,
				t = 0.45,
			},
			{
				modifier = 0.5,
				t = 0.7,
			},
			{
				modifier = 1,
				t = 0.9,
			},
			{
				modifier = 1.05,
				t = 0.95,
			},
			{
				modifier = 1.04,
				t = 1.1,
			},
			{
				modifier = 1,
				t = 1.3,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			start_attack = {
				action_name = "action_melee_start_2",
				chain_time = 0.6,
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_special_activation_1",
				chain_time = 0.55,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		hit_zone_priority = hit_zone_priority,
		weapon_box = light_hitbox,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/2h_maul/attack_left",
				anchor_point_offset = {
					0,
					0,
					-0.05,
				},
			},
		},
		damage_profile = DamageProfileTemplates.maul_2h_light_tank,
		damage_type = damage_types.maul_2h_p1_blunt,
		damage_type_special_thresholds_override = {
			damage_types.maul_2h_p1_blunt,
			damage_types.maul_2h_p1_blunt_fire,
			damage_types.maul_2h_p1_blunt_fire,
			damage_types.maul_2h_p1_blunt_fire,
		},
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
		aim_assist_ramp_template = AimAssistTemplates.tank_swing,
		wounds_shape = wounds_shapes.horizontal_slash_coarse,
	},
	action_heavy_3 = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_attack_left_down",
		anim_event_3p = "attack_swing_heavy_left_down",
		damage_window_end = 0.475,
		damage_window_start = 0.36666666666666664,
		first_person_hit_anim = "hit_left_shake",
		hit_armor_anim = "attack_hit",
		hit_stop_anim = "attack_hit",
		kind = "sweep",
		range_mod = 1.1,
		start_input = nil,
		total_time = 2,
		weapon_handling_template = "time_scale_1",
		action_movement_curve = {
			{
				modifier = 0.5,
				t = 0.1,
			},
			{
				modifier = 1.15,
				t = 0.15,
			},
			{
				modifier = 1.25,
				t = 0.25,
			},
			{
				modifier = 1.3,
				t = 0.35,
			},
			{
				modifier = 1.25,
				t = 0.45,
			},
			{
				modifier = 0.5,
				t = 0.47,
			},
			{
				modifier = 0.45,
				t = 0.6,
			},
			{
				modifier = 0.45,
				t = 0.65,
			},
			{
				modifier = 0.9,
				t = 0.8,
			},
			{
				modifier = 1,
				t = 1,
			},
			start_modifier = 0.4,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions({
				chain_time = 0.5,
			}),
			start_attack = {
				action_name = "action_melee_start_2",
				chain_time = 0.68,
			},
			block = {
				action_name = "action_block",
				chain_time = 0.5,
				chain_until = 0.2,
			},
			special_action = {
				action_name = "action_special_activation_1",
				chain_time = 0.68,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		weapon_box = heavy_hitbox,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/2h_maul/attack_heavy_left_down",
				anchor_point_offset = {
					0.1,
					0,
					0,
				},
			},
		},
		damage_profile = DamageProfileTemplates.maul_2h_heavy_smiter,
		damage_type = damage_types.maul_2h_p1_blunt_heavy,
		damage_type_special_thresholds_override = {
			damage_types.maul_2h_p1_blunt_heavy,
			damage_types.maul_2h_p1_blunt_heavy_fire,
			damage_types.maul_2h_p1_blunt_heavy_fire,
			damage_types.maul_2h_p1_blunt_heavy_fire,
		},
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
		aim_assist_ramp_template = AimAssistTemplates.tank_swing_heavy,
		wounds_shape = wounds_shapes.vertical_slash_coarse,
	},
	action_block = {
		anim_end_event = "parry_finished",
		anim_event = "parry_pose",
		kind = "block",
		minimum_hold_time = 0.3,
		start_input = "block",
		stop_input = "block_release",
		total_time = math.huge,
		action_movement_curve = {
			{
				modifier = 0.75,
				t = 0.2,
			},
			{
				modifier = 0.32,
				t = 0.3,
			},
			{
				modifier = 0.3,
				t = 0.325,
			},
			{
				modifier = 0.31,
				t = 0.35,
			},
			{
				modifier = 0.55,
				t = 0.5,
			},
			{
				modifier = 0.75,
				t = 1,
			},
			{
				modifier = 0.7,
				t = 2,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			push = {
				action_name = "action_push",
				chain_time = 0.15,
			},
			special_action = {
				action_name = "action_special_activation_1",
				chain_time = 0.68,
			},
		},
	},
	action_push = {
		anim_event = "attack_push",
		block_duration = 0.5,
		kind = "push",
		push_radius = 2.75,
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
				chain_time = 0.3,
			},
			start_attack = {
				action_name = "action_melee_start_3",
				chain_time = 0.3,
			},
			block = {
				action_name = "action_block",
				chain_time = 0.35,
			},
			special_action = {
				action_name = "action_special_activation_1",
				chain_time = 0.3,
			},
		},
		inner_push_rad = math.pi * 0.35,
		outer_push_rad = math.pi * 1,
		inner_damage_profile = DamageProfileTemplates.default_push,
		inner_damage_type = damage_types.physical,
		outer_damage_profile = DamageProfileTemplates.light_push,
		outer_damage_type = damage_types.physical,
		haptic_trigger_template = HapticTriggerTemplates.melee.push,
	},
	action_pushfollow = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "attack_left_down",
		anim_event_3p = "attack_swing_left_down",
		damage_window_end = 0.4666666666666667,
		damage_window_start = 0.39166666666666666,
		first_person_hit_anim = "hit_left_shake",
		hit_armor_anim = "attack_hit",
		hit_stop_anim = "attack_hit",
		kind = "sweep",
		range_mod = 1.125,
		start_input = nil,
		total_time = 2,
		weapon_handling_template = "time_scale_1",
		action_movement_curve = {
			{
				modifier = 1.2,
				t = 0.2,
			},
			{
				modifier = 1.15,
				t = 0.4,
			},
			{
				modifier = 0.55,
				t = 0.45,
			},
			{
				modifier = 0.7,
				t = 0.65,
			},
			{
				modifier = 1,
				t = 1,
			},
			start_modifier = 1.4,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			start_attack = {
				action_name = "action_melee_start_pushfollow_combo",
				chain_time = 0.55,
			},
			block = {
				action_name = "action_block",
				chain_time = 0.55,
			},
			special_action = {
				action_name = "action_special_activation_1",
				chain_time = 0.55,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		weapon_box = light_hitbox,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/2h_maul/attack_left_down",
				anchor_point_offset = {
					0.05,
					0,
					0.1,
				},
			},
		},
		damage_profile = DamageProfileTemplates.maul_2h_light_pushfollow,
		damage_type = damage_types.maul_2h_p1_blunt,
		damage_type_special_thresholds_override = {
			damage_types.maul_2h_p1_blunt,
			damage_types.maul_2h_p1_blunt_fire,
			damage_types.maul_2h_p1_blunt_fire,
			damage_types.maul_2h_p1_blunt_fire,
		},
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
		aim_assist_ramp_template = AimAssistTemplates.tank_swing,
	},
	action_melee_start_pushfollow_combo = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_right_down",
		anim_event_3p = "attack_swing_charge_right_down",
		kind = "windup",
		start_input = nil,
		total_time = 3,
		action_movement_curve = {
			{
				modifier = 1,
				t = 0.05,
			},
			{
				modifier = 0.95,
				t = 0.1,
			},
			{
				modifier = 0.68,
				t = 0.25,
			},
			{
				modifier = 0.65,
				t = 0.4,
			},
			{
				modifier = 0.65,
				t = 0.5,
			},
			{
				modifier = 0.635,
				t = 0.55,
			},
			{
				modifier = 0.3,
				t = 1.2,
			},
			{
				modifier = 0.3,
				t = 3,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack = {
				action_name = "action_light_2",
				chain_time = 0.1,
			},
			heavy_attack = {
				action_name = "action_heavy_pushfollow_combo",
				chain_time = 0.6,
			},
			block = {
				action_name = "action_block",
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
	action_heavy_pushfollow_combo = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_attack_right_down",
		anim_event_3p = "attack_swing_heavy_right_diagonal",
		damage_window_end = 0.45,
		damage_window_start = 0.38333333333333336,
		first_person_hit_anim = "hit_left_shake",
		hit_armor_anim = "attack_hit",
		hit_stop_anim = "attack_hit",
		kind = "sweep",
		power_level = 600,
		range_mod = 1.1,
		start_input = nil,
		total_time = 2,
		weapon_handling_template = "time_scale_1",
		action_movement_curve = {
			{
				modifier = 0.5,
				t = 0.1,
			},
			{
				modifier = 1.15,
				t = 0.15,
			},
			{
				modifier = 1.25,
				t = 0.25,
			},
			{
				modifier = 1.3,
				t = 0.35,
			},
			{
				modifier = 1.25,
				t = 0.45,
			},
			{
				modifier = 0.5,
				t = 0.47,
			},
			{
				modifier = 0.45,
				t = 0.6,
			},
			{
				modifier = 0.45,
				t = 0.65,
			},
			{
				modifier = 0.9,
				t = 0.8,
			},
			{
				modifier = 1,
				t = 1,
			},
			start_modifier = 0.4,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions({
				chain_time = 0.5,
			}),
			start_attack = {
				action_name = "action_melee_start_3_alt",
				chain_time = 0.68,
			},
			block = {
				action_name = "action_block",
				chain_time = 0.5,
				chain_until = 0.2,
			},
			special_action = {
				action_name = "action_special_activation_1",
				chain_time = 0.68,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		weapon_box = heavy_hitbox,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/2h_power_maul/heavy_swing_right_diagonal",
				anchor_point_offset = {
					-0.1,
					0,
					0,
				},
			},
		},
		damage_profile = DamageProfileTemplates.maul_2h_heavy_smiter,
		damage_type = damage_types.maul_2h_p1_blunt_heavy,
		damage_type_special_thresholds_override = {
			damage_types.maul_2h_p1_blunt_heavy,
			damage_types.maul_2h_p1_blunt_heavy_fire,
			damage_types.maul_2h_p1_blunt_heavy_fire,
			damage_types.maul_2h_p1_blunt_heavy_fire,
		},
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
		aim_assist_ramp_template = AimAssistTemplates.tank_swing_heavy,
		wounds_shape = wounds_shapes.vertical_slash_coarse,
	},
	action_special_activation_1 = {
		abort_sprint = true,
		anim_end_event = "parry_finished",
		anim_event = "activate",
		kind = "weapon_shout",
		prevent_sprint = true,
		reset_weapon_effect_on_different_action = true,
		shout_at_time = 0.3,
		start_input = "special_action",
		total_time = 1.2,
		uninterruptible = true,
		weapon_handling_template = "time_scale_1",
		weapon_shout_template = "maul_2h_p1_m1_special",
		action_movement_curve = {
			{
				modifier = 0.8,
				t = 0.15,
			},
			{
				modifier = 0.5,
				t = 0.2,
			},
			{
				modifier = 0.3,
				t = 0.3,
			},
			{
				modifier = 0.6,
				t = 0.6,
			},
			{
				modifier = 0.8,
				t = 1,
			},
			{
				modifier = 1,
				t = 1.3,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions({
				chain_time = 0.45,
			}),
			start_attack = {
				action_name = "action_melee_start_2",
				chain_time = 0.55,
			},
			block = {
				action_name = "action_block",
				chain_time = 0.45,
			},
			special_action = {
				action_name = "action_special_activation_2",
				chain_time = 0.55,
			},
			special_action_release = {
				action_name = "action_special_activation_end",
				chain_time = 1.19,
			},
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "special_action_release",
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action"
		end,
		damage_profile = DamageProfileTemplates.maul_2h_p1_m1_special_shout,
		damage_type = damage_types.shield_push,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
		fx = {
			weapon_shout_effect = "content/fx/particles/weapons/mace/mace_maul_special_smoke_burst",
		},
		action_condition_func = function (action_settings, condition_func_params, used_input, t, time_in_action)
			local inventory_slot_component = condition_func_params.inventory_slot_component

			if not inventory_slot_component then
				return false
			end

			local weapon_special_tweak_data = weapon_template.weapon_special_tweak_data
			local num_charges_to_consume_on_activation = weapon_special_tweak_data.num_charges_to_consume_on_activation
			local num_special_charges = inventory_slot_component.num_special_charges
			local enough_charges = num_charges_to_consume_on_activation <= num_special_charges

			return enough_charges
		end,
	},
	action_special_activation_2 = {
		abort_sprint = true,
		additional_stacks_on_proc = 2,
		anim_end_event = "parry_finished",
		anim_event = "activate_02",
		anim_event_3p = "activate",
		kind = "weapon_shout",
		prevent_sprint = true,
		reset_weapon_effect_on_different_action = true,
		shout_at_time = 0.33,
		start_input = nil,
		total_time = 1.5,
		uninterruptible = true,
		weapon_handling_template = "time_scale_0_9",
		weapon_shout_template = "maul_2h_p1_m1_special",
		action_movement_curve = {
			{
				modifier = 0.9,
				t = 0.15,
			},
			{
				modifier = 0.8,
				t = 0.2,
			},
			{
				modifier = 0.7,
				t = 0.3,
			},
			{
				modifier = 0.8,
				t = 0.6,
			},
			{
				modifier = 1,
				t = 1.2,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions({
				chain_time = 0.45,
			}),
			start_attack = {
				action_name = "action_melee_start_1",
				chain_time = 0.55,
			},
			block = {
				action_name = "action_block",
				chain_time = 0.45,
			},
			special_action = {
				action_name = "action_special_activation_3",
				chain_time = 0.8,
			},
			special_action_release = {
				action_name = "action_special_activation_end",
				chain_time = 1.49,
			},
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "special_action_release",
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action"
		end,
		damage_profile = DamageProfileTemplates.maul_2h_p1_m1_special_shout,
		damage_type = damage_types.shield_push,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
		fx = {
			weapon_shout_effect = "content/fx/particles/weapons/mace/mace_maul_special_smoke_burst",
		},
		action_condition_func = function (action_settings, condition_func_params, used_input, t, time_in_action)
			local inventory_slot_component = condition_func_params.inventory_slot_component

			if not inventory_slot_component then
				return false
			end

			local weapon_special_tweak_data = weapon_template.weapon_special_tweak_data
			local num_charges_to_consume_on_activation = weapon_special_tweak_data.num_charges_to_consume_on_activation
			local num_special_charges = inventory_slot_component.num_special_charges
			local enough_charges = num_charges_to_consume_on_activation <= num_special_charges

			return enough_charges
		end,
	},
	action_special_activation_3 = {
		abort_sprint = true,
		additional_stacks_on_proc = 5,
		anim_end_event = "parry_finished",
		anim_event = "activate_03",
		anim_event_3p = "activate",
		kind = "weapon_shout",
		prevent_sprint = true,
		reset_weapon_effect_on_different_action = true,
		shout_at_time = 0.33,
		start_input = nil,
		total_time = 1.5,
		uninterruptible = true,
		weapon_handling_template = "time_scale_0_9",
		weapon_shout_template = "maul_2h_p1_m1_special",
		action_movement_curve = {
			{
				modifier = 0.9,
				t = 0.15,
			},
			{
				modifier = 0.8,
				t = 0.2,
			},
			{
				modifier = 0.7,
				t = 0.3,
			},
			{
				modifier = 0.8,
				t = 0.6,
			},
			{
				modifier = 1,
				t = 1.2,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions({
				chain_time = 0.45,
			}),
			start_attack = {
				action_name = "action_melee_start_1",
				chain_time = 0.55,
			},
			block = {
				action_name = "action_block",
				chain_time = 0.45,
			},
			special_action_release = {
				action_name = "action_special_activation_end",
				chain_time = 1.49,
			},
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "special_action_release",
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action"
		end,
		damage_profile = DamageProfileTemplates.maul_2h_p1_m1_special_shout,
		damage_type = damage_types.shield_push,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
		fx = {
			weapon_shout_effect = "content/fx/particles/weapons/mace/mace_maul_special_smoke_burst",
		},
		action_condition_func = function (action_settings, condition_func_params, used_input, t, time_in_action)
			local inventory_slot_component = condition_func_params.inventory_slot_component

			if not inventory_slot_component then
				return false
			end

			local weapon_special_tweak_data = weapon_template.weapon_special_tweak_data
			local num_charges_to_consume_on_activation = weapon_special_tweak_data.num_charges_to_consume_on_activation
			local num_special_charges = inventory_slot_component.num_special_charges
			local enough_charges = num_charges_to_consume_on_activation <= num_special_charges

			return enough_charges
		end,
	},
	action_special_activation_end = {
		allowed_during_sprint = true,
		kind = "dummy",
		start_input = nil,
		total_time = 0.005,
		total_time_deactivate = 0.005,
		weapon_handling_template = "time_scale_1",
		allowed_chain_actions = {},
	},
	action_inspect = BaseTemplateSettings.generate_inspect_action(),
	action_inspect_3p = BaseTemplateSettings.generate_inspect_3p_action(),
}

table.add_missing(weapon_template.actions, BaseTemplateSettings.actions)

weapon_template.anim_state_machine_3p = "content/characters/player/human/third_person/animations/2h_maul"
weapon_template.anim_state_machine_1p = "content/characters/player/human/first_person/animations/2h_maul"
weapon_template.weapon_box = {
	0.2,
	1,
	0.25,
}
weapon_template.hud_configuration = {
	uses_ammunition = false,
	uses_overheat = false,
}
weapon_template.fx_sources = {
	_block = "fx_block",
	_shout_special_active = "fx_special_active",
	_special_active = "fx_special_active",
	_sweep = "fx_sweep",
	_weapon_shout = "fx_weapon_shout",
	_wielded_idling = "fx_special_active",
}
weapon_template.crosshair = {
	crosshair_type = "dot",
}
weapon_template.hit_marker_type = "center"
weapon_template.weapon_counter = {
	show_when_unwielded = false,
	weapon_counter_type = "cooldown_charges",
}
weapon_template.buffs = {
	on_equip = {
		"burn_scaled_on_special_charges",
		"burn_on_special_hit",
	},
}
weapon_template.keywords = {
	"melee",
	"maul_2h",
	"p1",
}
weapon_template.dodge_template = "maul_2h"
weapon_template.sprint_template = "support"
weapon_template.stamina_template = "tank_maul_2h_p1"
weapon_template.toughness_template = "default"
weapon_template.movement_curve_modifier_template = "default"
weapon_template.footstep_intervals = FootstepIntervalsTemplates.maul_2h
weapon_template.smart_targeting_template = SmartTargetingTemplates.tank
weapon_template.haptic_trigger_template = HapticTriggerTemplates.melee.heavy
weapon_template.burninating_template = "maul_2h_p1_m1"
weapon_template.damage_window_start_sweep_trail_offset = -0.45
weapon_template.damage_window_end_sweep_trail_offset = 0.45
weapon_template.ammo_template = "no_ammo"
weapon_template.sprint_ready_up_time = 0.3
weapon_template.max_first_person_anim_movement_speed = 4.8
weapon_template.weapon_special_class = "WeaponSpecialHitChargesDecreaseWithTime"
weapon_template.weapon_special_tweak_data = {
	activation_cost_divisor = 3,
	charge_remove_time = 8,
	hit_num_charges_to_add = 3,
	keep_active_on_sprint = true,
	keep_active_on_stun = true,
	keep_active_on_vault = true,
	max_charges = 120,
	num_charges_to_remove = 3,
	thresholds = {
		{
			name = "empty",
			threshold = 0,
		},
		{
			name = "one",
			threshold = 40,
		},
		{
			name = "two",
			threshold = 80,
		},
		{
			name = "full",
			threshold = 120,
		},
	},
}
weapon_template.weapon_special_tweak_data.num_charges_to_consume_on_activation = weapon_template.weapon_special_tweak_data.max_charges / weapon_template.weapon_special_tweak_data.activation_cost_divisor
weapon_template.weapon_shout_spawn_unit = {
	spawn_unit = {
		unit_name = "content/characters/player/human/attachments_combat/smoke_fog/smoke_fog_volume_maul_2h_p1_m1",
		unit_template = "smoke_fog",
		unit_template_parameters = {
			block_line_of_sight = true,
			duration = 5,
			effect_fade_duration = 1,
			in_fog_buff_template_name = "in_smoke_fog",
			inner_radius = 2.5,
			leaving_fog_buff_template_name = "left_smoke_fog",
			outer_radius = 3.5,
			smoke_fog_template_name = "maul_2h_p1_m1_smoke_fog",
		},
	},
}

local WeaponBarUIDescriptionTemplates = require("scripts/settings/equipment/weapon_bar_ui_description_templates")

weapon_template.base_stats = {
	maul_2h_p1_m1_dps_stat = {
		display_name = "loc_stats_display_damage_stat",
		is_stat_trait = true,
		damage = {
			action_light_1 = {
				damage_trait_templates.thunderhammer_dps_stat,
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
				damage_trait_templates.thunderhammer_dps_stat,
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
				damage_trait_templates.thunderhammer_dps_stat,
			},
			action_heavy_2 = {
				damage_trait_templates.thunderhammer_dps_stat,
			},
			action_light_3 = {
				damage_trait_templates.thunderhammer_dps_stat,
			},
			action_heavy_3 = {
				damage_trait_templates.thunderhammer_dps_stat,
			},
			action_heavy_pushfollow_combo = {
				damage_trait_templates.thunderhammer_dps_stat,
			},
			action_pushfollow = {
				damage_trait_templates.thunderhammer_dps_stat,
			},
		},
	},
	maul_2h_p1_m1_control_stat = {
		description = "loc_stats_display_control_stat_melee_mouseover",
		display_name = "loc_stats_display_control_stat_melee",
		is_stat_trait = true,
		damage = {
			action_light_1 = {
				damage_trait_templates.thunderhammer_control_stat,
				display_data = {
					prefix = "loc_weapon_action_title_light",
					display_stats = {
						targets = {
							{
								power_distribution = {
									impact = {
										display_name = "loc_weapon_stats_display_stagger",
									},
								},
							},
						},
						cleave_distribution = {
							attack = {},
							impact = {},
						},
					},
				},
			},
			action_heavy_1 = {
				damage_trait_templates.thunderhammer_control_stat,
				display_data = {
					prefix = "loc_weapon_action_title_heavy",
					display_stats = {
						targets = {
							{
								power_distribution = {
									impact = {
										display_name = "loc_weapon_stats_display_stagger",
									},
								},
							},
						},
						cleave_distribution = {
							attack = {},
							impact = {},
						},
					},
				},
			},
			action_light_2 = {
				damage_trait_templates.thunderhammer_control_stat,
			},
			action_heavy_2 = {
				damage_trait_templates.thunderhammer_control_stat,
			},
			action_light_3 = {
				damage_trait_templates.thunderhammer_control_stat,
			},
			action_heavy_3 = {
				damage_trait_templates.thunderhammer_control_stat,
			},
			action_heavy_pushfollow_combo = {
				damage_trait_templates.thunderhammer_control_stat,
			},
			action_pushfollow = {
				damage_trait_templates.thunderhammer_control_stat,
			},
		},
		weapon_handling = {
			action_light_1 = {
				weapon_handling_trait_templates.default_finesse_stat,
				display_data = {
					prefix = "loc_weapon_action_title_light",
					display_stats = {
						time_scale = {},
					},
				},
			},
			action_heavy_1 = {
				weapon_handling_trait_templates.default_finesse_stat,
				display_data = {
					prefix = "loc_weapon_action_title_heavy",
					display_stats = {
						time_scale = {},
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
			action_heavy_3 = {
				weapon_handling_trait_templates.default_finesse_stat,
			},
			action_heavy_pushfollow_combo = {
				weapon_handling_trait_templates.default_finesse_stat,
			},
			action_pushfollow = {
				weapon_handling_trait_templates.default_finesse_stat,
			},
		},
	},
	maul_2h_p1_m1_armor_pierce_stat = {
		display_name = "loc_stats_display_ap_stat",
		is_stat_trait = true,
		damage = {
			action_light_1 = {
				damage_trait_templates.thunderhammer_armor_pierce_stat,
				display_data = {
					prefix = "loc_weapon_action_title_light",
					display_stats = {
						armor_damage_modifier = {
							attack = {
								[armor_types.armored] = {},
								[armor_types.super_armor] = {},
							},
						},
					},
				},
			},
			action_heavy_1 = {
				damage_trait_templates.thunderhammer_armor_pierce_stat,
				display_data = {
					prefix = "loc_weapon_action_title_heavy",
					display_stats = {
						armor_damage_modifier = {
							attack = {
								[armor_types.armored] = {},
								[armor_types.super_armor] = {},
							},
						},
					},
				},
			},
			action_light_2 = {
				damage_trait_templates.thunderhammer_armor_pierce_stat,
			},
			action_heavy_2 = {
				damage_trait_templates.thunderhammer_armor_pierce_stat,
			},
			action_light_3 = {
				damage_trait_templates.thunderhammer_armor_pierce_stat,
			},
			action_heavy_3 = {
				damage_trait_templates.thunderhammer_armor_pierce_stat,
			},
			action_heavy_pushfollow_combo = {
				damage_trait_templates.thunderhammer_armor_pierce_stat,
			},
			action_pushfollow = {
				damage_trait_templates.thunderhammer_armor_pierce_stat,
			},
		},
	},
	maul_2h_p1_m1_capacity_stat = {
		description = "loc_stats_display_capacity_stat_maul_2h_p1_desc",
		display_name = "loc_stats_display_capacity_stat",
		is_stat_trait = true,
		burninating = {
			base = {
				burninating_trait_templates.maul_2h_p1_m1_burninating_stat,
				display_data = {
					display_stats = {
						hit_num_charges_to_add_multiplier = {},
						charge_remove_time_multiplier = {},
					},
				},
			},
		},
	},
	maul_2h_p1_m1_defence_stat = {
		display_name = "loc_stats_display_defense_stat",
		is_stat_trait = true,
		stamina = {
			base = {
				stamina_trait_templates.thunderhammer_p1_m1_defence_stat,
				display_data = {
					display_stats = {
						sprint_cost_per_second = {},
						block_cost = {},
						push_cost = {},
					},
				},
			},
		},
		dodge = {
			base = {
				dodge_trait_templates.eighty_percent_mobility_extra_dodge_stat,
				display_data = WeaponBarUIDescriptionTemplates.all_basic_stats,
			},
		},
	},
}
weapon_template.traits = {}

local weapon_traits_bespoke_maul_2h_p1 = table.ukeys(WeaponTraitsBespokeMaul2hP1)

table.append(weapon_template.traits, weapon_traits_bespoke_maul_2h_p1)

weapon_template.displayed_keywords = {
	{
		display_name = "loc_weapon_keyword_crowd_control",
	},
	{
		display_name = "loc_weapon_keyword_heavy_charge",
	},
}
weapon_template.displayed_attacks = {
	primary = {
		display_name = "loc_gestalt_tank",
		type = "tank",
		attack_chain = {
			"tank",
			"smiter",
			"tank",
		},
	},
	secondary = {
		display_name = "loc_gestalt_tank",
		type = "tank",
		attack_chain = {
			"tank",
			"tank",
		},
	},
	special = {
		desc = "loc_weapon_special_activate_maul_2h_p1_desc",
		display_name = "loc_weapon_special_activate_maul_2h_p1",
		type = "activate",
	},
}
weapon_template.weapon_card_data = {
	main = {
		{
			header = "light",
			icon = "tank",
			value_func = "primary_attack",
		},
		{
			header = "heavy",
			icon = "tank",
			value_func = "secondary_attack",
		},
	},
	weapon_special = {
		header = "activate",
		icon = "activate",
	},
}

weapon_template.action_inspect_3p_screen_ui_validation = function (wielded_slot_id, item, current_action, current_action_name, player)
	return current_action_name == "action_inspect_3p"
end

weapon_template.action_inspect_3p_base_screen_ui_validation = function (wielded_slot_id, item, current_action, current_action_name, player)
	return current_action_name == "action_inspect"
end

return weapon_template
