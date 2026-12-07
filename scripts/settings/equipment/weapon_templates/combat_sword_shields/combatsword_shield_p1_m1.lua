-- chunkname: @scripts/settings/equipment/weapon_templates/combat_sword_shields/combatsword_shield_p1_m1.lua

local ActionInputHierarchy = require("scripts/utilities/action/action_input_hierarchy")
local ActionSweepSettings = require("scripts/settings/equipment/action_sweep_settings")
local ArmorSettings = require("scripts/settings/damage/armor_settings")
local AttackSettings = require("scripts/settings/damage/attack_settings")
local BaseTemplateSettings = require("scripts/settings/equipment/weapon_templates/base_template_settings")
local BuffSettings = require("scripts/settings/buff/buff_settings")
local DamageProfileTemplates = require("scripts/settings/damage/damage_profile_templates")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local FootstepIntervalsTemplates = require("scripts/settings/equipment/footstep/footstep_intervals_templates")
local HapticTriggerTemplates = require("scripts/settings/equipment/haptic_trigger_templates")
local HitZone = require("scripts/utilities/attack/hit_zone")
local MeleeActionInputSetupMid = require("scripts/settings/equipment/weapon_templates/melee_action_input_setup_mid")
local SmartTargetingTemplates = require("scripts/settings/equipment/smart_targeting_templates")
local WeaponTraitsBespokeCombatSwordShieldP1 = require("scripts/settings/equipment/weapon_traits/weapon_traits_bespoke_combatsword_shield_p1")
local WeaponTraitTemplates = require("scripts/settings/equipment/weapon_templates/weapon_trait_templates/weapon_trait_templates")
local WeaponTweakTemplateSettings = require("scripts/settings/equipment/weapon_templates/weapon_tweak_template_settings")
local WoundsSettings = require("scripts/settings/wounds/wounds_settings")
local armor_types = ArmorSettings.types
local attack_types = AttackSettings.attack_types
local buff_stat_buffs = BuffSettings.stat_buffs
local damage_types = DamageSettings.damage_types
local default_hit_zone_priority = ActionSweepSettings.default_hit_zone_priority
local hit_zone_names = HitZone.hit_zone_names
local template_types = WeaponTweakTemplateSettings.template_types
local wounds_shapes = WoundsSettings.shapes
local damage_trait_templates = WeaponTraitTemplates[template_types.damage]
local dodge_trait_templates = WeaponTraitTemplates[template_types.dodge]
local stamina_trait_templates = WeaponTraitTemplates[template_types.stamina]
local weapon_template = {}
local SPECIAL_RESOURCE_COST = 20
local action_inputs = table.clone(MeleeActionInputSetupMid.action_inputs)

action_inputs.special_action = {
	buffer_time = 0.4,
	input_sequence = {
		{
			input = "weapon_extra_pressed",
			value = true,
		},
	},
}
action_inputs.special_action_hold = {
	buffer_time = 0.2,
	input_sequence = {
		{
			hold_input = "weapon_extra_hold",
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

local action_input_hierarchy = table.clone(MeleeActionInputSetupMid.action_input_hierarchy)
local new_block_hold_transition = {
	{
		input = "block_hold",
		transition = {
			{
				input = "block_release",
				transition = "base",
			},
			{
				input = "special_action",
				transition = "base",
			},
			{
				input = "wield",
				transition = "base",
			},
		},
	},
}

ActionInputHierarchy.update_hierarchy_entry(action_input_hierarchy, "block_hold", new_block_hold_transition)

weapon_template.action_inputs = action_inputs
weapon_template.action_input_hierarchy = action_input_hierarchy

table.add_missing(weapon_template.action_inputs, BaseTemplateSettings.action_inputs)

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
ActionInputHierarchy.add_missing(weapon_template.action_input_hierarchy, BaseTemplateSettings.action_input_hierarchy)

weapon_template.action_inputs.start_attack.buffer_time = 0.4

local hit_zone_priority = {
	[hit_zone_names.head] = 1,
	[hit_zone_names.torso] = 2,
	[hit_zone_names.upper_left_arm] = 3,
	[hit_zone_names.upper_right_arm] = 3,
	[hit_zone_names.upper_left_leg] = 3,
	[hit_zone_names.upper_right_leg] = 3,
}

table.add_missing(hit_zone_priority, default_hit_zone_priority)

local default_weapon_box = {
	0.15,
	0.15,
	1.15,
}

weapon_template.actions = {
	action_wield = {
		allowed_during_sprint = true,
		anim_event = "equip",
		kind = "wield",
		sprint_ready_up_time = 0,
		total_time = 0.43,
		uninterruptible = true,
		action_movement_curve = {
			{
				modifier = 1,
				t = 0.3,
			},
			start_modifier = 0.9,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			start_attack = {
				{
					action_name = "action_melee_start_1",
				},
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_bless",
				chain_time = 0.4,
			},
		},
	},
	action_melee_start_1 = {
		action_priority = 1,
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_shield_bash",
		anim_event_3p = "heavy_charge_shield_left",
		chain_anim_event = "heavy_charge_shield_bash",
		chain_anim_event_3p = "heavy_charge_shield_left_pose",
		first_person_hit_anim = "attack_hit",
		hit_stop_anim = "attack_hit",
		kind = "block_windup",
		start_input = "start_attack",
		total_time = 2,
		uninterruptible = true,
		action_movement_curve = {
			{
				modifier = 0.7,
				t = 0.05,
			},
			{
				modifier = 0.8,
				t = 0.1,
			},
			{
				modifier = 0.9,
				t = 0.25,
			},
			{
				modifier = 1.1,
				t = 0.4,
			},
			{
				modifier = 1.2,
				t = 0.5,
			},
			{
				modifier = 1,
				t = 1.2,
			},
			start_modifier = 1,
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
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "heavy_attack",
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		block_attack_types = {
			[attack_types.melee] = true,
			[attack_types.ranged] = true,
		},
		action_condition_func = function (action_settings, condition_func_params, used_input, t, time_in_action)
			if not condition_func_params then
				return true
			end

			local weapon_extension = condition_func_params.weapon_extension
			local last_sweep_action_t = weapon_extension.last_sweep_action_t
			local next_allowed_sweep_action_t = last_sweep_action_t + 0.55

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
	action_melee_start_2 = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_shield_stab",
		anim_event_3p = "heavy_charge_shield_slam",
		first_person_hit_anim = "attack_hit",
		hit_stop_anim = "attack_hit",
		kind = "block_windup",
		start_input = nil,
		total_time = 2,
		action_movement_curve = {
			{
				modifier = 0.75,
				t = 0.05,
			},
			{
				modifier = 0.35,
				t = 0.1,
			},
			{
				modifier = 0.5,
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
				modifier = 0.8,
				t = 1.2,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack = {
				action_name = "action_light_2",
			},
			heavy_attack = {
				action_name = "action_heavy_2",
				chain_time = 0.51,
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
	action_melee_start_3 = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_shield_bash",
		anim_event_3p = "heavy_charge_shield_left",
		kind = "block_windup",
		start_input = nil,
		total_time = 2,
		uninterruptible = true,
		action_movement_curve = {
			{
				modifier = 0.7,
				t = 0.05,
			},
			{
				modifier = 0.8,
				t = 0.1,
			},
			{
				modifier = 0.9,
				t = 0.25,
			},
			{
				modifier = 1.1,
				t = 0.4,
			},
			{
				modifier = 1.2,
				t = 0.5,
			},
			{
				modifier = 1,
				t = 1.2,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack = {
				action_name = "action_light_3",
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
		block_attack_types = {
			[attack_types.melee] = true,
			[attack_types.ranged] = true,
		},
	},
	action_melee_start_1_alt = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_shield_stab",
		anim_event_3p = "heavy_charge_shield_slam",
		first_person_hit_anim = "attack_hit",
		hit_stop_anim = "attack_hit",
		kind = "block_windup",
		start_input = nil,
		total_time = 2,
		action_movement_curve = {
			{
				modifier = 0.75,
				t = 0.05,
			},
			{
				modifier = 0.35,
				t = 0.1,
			},
			{
				modifier = 0.5,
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
				modifier = 0.8,
				t = 1.2,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack = {
				action_name = "action_light_1",
			},
			heavy_attack = {
				action_name = "action_heavy_2",
				chain_time = 0.51,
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
	action_melee_start_slide = {
		action_priority = 2,
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_shield_bash",
		anim_event_3p = "heavy_charge_shield_bash",
		chain_anim_event = "heavy_charge_shield_bash_pose",
		chain_anim_event_3p = "heavy_charge_shield_bash_pose",
		first_person_hit_anim = "attack_hit",
		hit_stop_anim = "attack_hit",
		invalid_start_action_for_stat_calculation = true,
		kind = "block_windup",
		start_input = "start_attack",
		total_time = 2,
		uninterruptible = true,
		action_movement_curve = {
			{
				modifier = 0.7,
				t = 0.05,
			},
			{
				modifier = 0.8,
				t = 0.1,
			},
			{
				modifier = 0.9,
				t = 0.25,
			},
			{
				modifier = 1.1,
				t = 0.4,
			},
			{
				modifier = 1.2,
				t = 0.5,
			},
			{
				modifier = 1,
				t = 1.2,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack = {
				action_name = "action_light_slide",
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
		block_attack_types = {
			[attack_types.melee] = true,
			[attack_types.ranged] = true,
		},
		action_condition_func = function (action_settings, condition_func_params, used_input, t, time_in_action)
			return condition_func_params.movement_state_component.method == "sliding"
		end,
	},
	action_light_1 = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "attack_left_diagonal_down",
		anim_event_3p = "attack_swing_left_diagonal",
		attack_direction_override = "left",
		damage_window_end = 0.5,
		damage_window_start = 0.38333333333333336,
		first_person_hit_stop_anim = "hit_stop",
		hit_armor_anim = "attack_hit_shield",
		kind = "sweep",
		range_mod = 1.2,
		start_input = nil,
		total_time = 2,
		weapon_handling_template = "time_scale_1",
		action_movement_curve = {
			{
				modifier = 1.25,
				t = 0.2,
			},
			{
				modifier = 0.8,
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
				modifier = 0.7,
				t = 1,
			},
			{
				modifier = 1,
				t = 1.3,
			},
			start_modifier = 1.1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			start_attack = {
				action_name = "action_melee_start_2",
				chain_time = 0.57,
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_bless",
				chain_time = 0.65,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		weapon_box = default_weapon_box,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/combat_sword_shield/attack_left_diagonal_down",
				anchor_point_offset = {
					0,
					0,
					-0.05,
				},
			},
		},
		damage_profile = DamageProfileTemplates.light_combatsword_linesman,
		damage_type = damage_types.metal_slashing_light,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
		wounds_shape = wounds_shapes.horizontal_slash,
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
	action_light_2 = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "attack_right_diagonal_down",
		anim_event_3p = "attack_swing_right_diagonal",
		attack_direction_override = "right",
		damage_window_end = 0.5166666666666667,
		damage_window_start = 0.4,
		first_person_hit_stop_anim = "hit_stop",
		hit_armor_anim = "attack_hit_shield",
		kind = "sweep",
		range_mod = 1.22,
		start_input = nil,
		total_time = 2,
		weapon_handling_template = "time_scale_1",
		action_movement_curve = {
			{
				modifier = 1.25,
				t = 0.2,
			},
			{
				modifier = 0.8,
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
				modifier = 0.75,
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
			start_modifier = 1.1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			start_attack = {
				action_name = "action_melee_start_1",
				chain_time = 0.57,
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_bless",
				chain_time = 0.65,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		hit_zone_priority = hit_zone_priority,
		weapon_box = default_weapon_box,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/combat_sword_shield/attack_right_diagonal_down",
				anchor_point_offset = {
					0,
					0,
					0,
				},
			},
		},
		damage_profile = DamageProfileTemplates.light_combatsword_linesman,
		damage_type = damage_types.metal_slashing_light,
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
	action_light_3 = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "attack_left_down",
		anim_event_3p = "attack_swing_down_left",
		attack_direction_override = "down",
		damage_window_end = 0.5,
		damage_window_start = 0.4,
		first_person_hit_stop_anim = "hit_stop",
		hit_armor_anim = "attack_hit_shield",
		kind = "sweep",
		range_mod = 1.25,
		start_input = nil,
		total_time = 2,
		weapon_handling_template = "time_scale_1",
		action_movement_curve = {
			{
				modifier = 1,
				t = 0.15,
			},
			{
				modifier = 0.8,
				t = 0.2,
			},
			{
				modifier = 1.5,
				t = 0.25,
			},
			{
				modifier = 1.4,
				t = 0.4,
			},
			{
				modifier = 1,
				t = 0.5,
			},
			start_modifier = 0.2,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			block = {
				action_name = "action_block",
				chain_time = 0.4,
			},
			start_attack = {
				action_name = "action_melee_start_2",
				chain_time = 0.69,
			},
			special_action = {
				action_name = "action_bless",
				chain_time = 0.75,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		weapon_box = default_weapon_box,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/combat_sword_shield/attack_down_left",
				anchor_point_offset = {
					0.05,
					0,
					0,
				},
			},
		},
		damage_profile = DamageProfileTemplates.light_combatsword_smiter,
		damage_type = damage_types.metal_slashing_light,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
		wounds_shape = wounds_shapes.vertical_slash,
	},
	action_light_slide = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "attack_left_diagonal_up",
		anim_event_3p = "attack_swing_up_left",
		damage_window_end = 0.4666666666666667,
		damage_window_start = 0.36666666666666664,
		first_person_hit_stop_anim = "hit_stop",
		hit_armor_anim = "attack_hit_shield",
		kind = "sweep",
		range_mod = 1.2,
		start_input = nil,
		total_time = 2,
		uninterruptible = true,
		weapon_handling_template = "time_scale_1",
		action_movement_curve = {
			{
				modifier = 1.25,
				t = 0.2,
			},
			{
				modifier = 0.8,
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
				modifier = 0.7,
				t = 1,
			},
			{
				modifier = 1,
				t = 1.3,
			},
			start_modifier = 1.1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			start_attack = {
				action_name = "action_melee_start_2",
				chain_time = 0.61,
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_bless",
				chain_time = 0.675,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		weapon_box = default_weapon_box,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/combat_sword_shield/attack_left_diagonal_up",
				anchor_point_offset = {
					0,
					0,
					0,
				},
			},
		},
		damage_profile = DamageProfileTemplates.light_combatsword_linesman,
		damage_type = damage_types.metal_slashing_light,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
		wounds_shape = wounds_shapes.horizontal_slash,
	},
	action_heavy_1 = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_attack_shield_bash",
		anim_event_3p = "heavy_attack_shield_left",
		attack_direction_override = "push",
		block_duration = 0.3,
		block_during_sweep = true,
		damage_window_end = 0.175,
		damage_window_start = 0.1,
		kind = "sweep",
		range_mod = 1.5,
		start_input = nil,
		total_time = 1.5,
		uninterruptible = true,
		weapon_handling_template = "time_scale_1",
		action_movement_curve = {
			{
				modifier = 1.1,
				t = 0.15,
			},
			{
				modifier = 1.2,
				t = 0.4,
			},
			{
				modifier = 0.8,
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
				action_name = "action_melee_start_1_alt",
				chain_time = 0.45,
			},
			block = {
				action_name = "action_block",
				chain_time = 0.3,
			},
			special_action = {
				action_name = "action_bless",
				chain_time = 0.5,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		weapon_box = {
			1.65,
			0.85,
			0.3,
		},
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/combat_sword_shield/heavy_attack_shield_bash_offhand_sweep",
				anchor_point_offset = {
					-0.15,
					0.9,
					-0.2,
				},
			},
		},
		damage_profile = DamageProfileTemplates.combatsword_shield_heavy_tank_shield,
		damage_type = damage_types.blunt,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
	},
	action_heavy_2 = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_attack_shield_stab",
		anim_event_3p = "heavy_attack_shield_slam",
		attack_direction_override = "push",
		damage_window_end = 0.2,
		damage_window_start = 0.10833333333333334,
		first_person_hit_stop_anim = "attack_hit",
		hit_armor_anim = "attack_hit_shield",
		kind = "sweep",
		range_mod = 1.275,
		start_input = nil,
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
				chain_time = 0.4,
			}),
			start_attack = {
				action_name = "action_melee_start_3",
				chain_time = 0.6,
			},
			block = {
				action_name = "action_block",
				chain_time = 0.45,
			},
			special_action = {
				action_name = "action_bless",
				chain_time = 0.65,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		weapon_box = {
			0.4,
			1.45,
			0.4,
		},
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/combat_sword_shield/heavy_attack_shield_stab_offhand_sweep",
				anchor_point_offset = {
					-0.2,
					0.9,
					0,
				},
			},
		},
		damage_profile = DamageProfileTemplates.combatsword_shield_heavy_smiter_shield,
		damage_type = damage_types.blunt,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
	},
	action_block = {
		anim_end_event = "parry_finished",
		anim_event = "parry_pose",
		block_unblockable = true,
		kind = "block",
		minimum_hold_time = 0.3,
		start_input = "block",
		stop_input = "block_release",
		uninterruptible = true,
		weapon_handling_template = "time_scale_1_4",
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
				modifier = 0.4,
				t = 0.325,
			},
			{
				modifier = 0.45,
				t = 0.35,
			},
			{
				modifier = 0.55,
				t = 0.5,
			},
			{
				modifier = 0.75,
				t = 0.7,
			},
			{
				modifier = 0.8,
				t = 1,
			},
			{
				modifier = 0.85,
				t = 1.5,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			special_action = {
				action_name = "action_bless",
				chain_time = 0.3,
			},
			push = {
				action_name = "action_push",
			},
		},
		block_attack_types = {
			[attack_types.melee] = true,
			[attack_types.ranged] = true,
		},
	},
	action_push = {
		anim_event = "attack_push",
		block_duration = 0.2,
		kind = "push",
		push_radius = 3.25,
		start_input = nil,
		total_time = 0.8,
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
				chain_time = 0.4,
			},
			start_attack = {
				action_name = "action_melee_start_1_alt",
				chain_time = 0.4,
			},
			special_action = {
				action_name = "action_bless",
				chain_time = 0.5,
			},
		},
		inner_push_rad = math.pi * 0.55,
		outer_push_rad = math.pi * 1,
		inner_damage_profile = DamageProfileTemplates.human_shield_push,
		inner_damage_type = damage_types.physical,
		outer_damage_profile = DamageProfileTemplates.default_shield_push,
		outer_damage_type = damage_types.physical,
		block_attack_types = {
			[attack_types.melee] = true,
			[attack_types.ranged] = true,
		},
		haptic_trigger_template = HapticTriggerTemplates.melee.push,
	},
	action_pushfollow = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "attack_stab_01",
		anim_event_3p = "attack_swing_stab",
		attack_direction_override = "push",
		damage_window_end = 0.2833333333333333,
		damage_window_start = 0.21666666666666667,
		first_person_hit_stop_anim = "attack_hit",
		hit_armor_anim = "attack_hit_shield",
		kind = "sweep",
		power_level = 550,
		range_mod = 1.25,
		start_input = nil,
		total_time = 2,
		weapon_handling_template = "time_scale_1",
		action_movement_curve = {
			{
				modifier = 1,
				t = 0.15,
			},
			{
				modifier = 0.8,
				t = 0.2,
			},
			{
				modifier = 1.5,
				t = 0.25,
			},
			{
				modifier = 1.4,
				t = 0.4,
			},
			{
				modifier = 1,
				t = 0.5,
			},
			start_modifier = 0.2,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			block = {
				action_name = "action_block",
				chain_time = 0.45,
			},
			start_attack = {
				action_name = "action_melee_start_pushfollow_combo",
				chain_time = 0.5,
			},
			special_action = {
				action_name = "action_bless",
				chain_time = 0.6,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		weapon_box = default_weapon_box,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/combat_sword_shield/pushfollow",
				anchor_point_offset = {
					-0.05,
					0,
					-0.15,
				},
			},
		},
		damage_profile = DamageProfileTemplates.light_combatsword_smiter,
		damage_type = damage_types.metal_slashing_light,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
	},
	action_melee_start_pushfollow_combo = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_stab",
		anim_event_3p = "attack_swing_charge_stab",
		kind = "block_windup",
		start_input = nil,
		total_time = 2,
		action_movement_curve = {
			{
				modifier = 0.75,
				t = 0.05,
			},
			{
				modifier = 0.35,
				t = 0.1,
			},
			{
				modifier = 0.5,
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
				modifier = 0.8,
				t = 1.2,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack = {
				action_name = "action_light_1",
			},
			heavy_attack = {
				action_name = "action_heavy_pushfollow_combo",
				chain_time = 0.65,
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
		block_attack_types = {
			[attack_types.melee] = true,
			[attack_types.ranged] = true,
		},
	},
	action_heavy_pushfollow_combo = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_attack_stab",
		anim_event_3p = "attack_swing_heavy_stab",
		attack_direction_override = "push",
		block_duration = 0.15,
		damage_window_end = 0.2,
		damage_window_start = 0.13333333333333333,
		first_person_hit_stop_anim = "attack_hit",
		hit_armor_anim = "attack_hit_shield",
		kind = "sweep",
		range_mod = 1.25,
		start_input = nil,
		total_time = 1.5,
		weapon_handling_template = "time_scale_1",
		action_movement_curve = {
			{
				modifier = 1.1,
				t = 0.15,
			},
			{
				modifier = 1.2,
				t = 0.4,
			},
			{
				modifier = 0.8,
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
				chain_time = 0.4,
			}),
			start_attack = {
				action_name = "action_melee_start_3",
				chain_time = 0.4,
			},
			block = {
				action_name = "action_block",
				chain_time = 0.3,
			},
			special_action = {
				action_name = "action_bless",
				chain_time = 0.5,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		weapon_box = default_weapon_box,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/combat_sword_shield/heavy_attack_stab_special",
				anchor_point_offset = {
					0.1,
					0,
					-0.1,
				},
			},
		},
		damage_profile = DamageProfileTemplates.combatsword_shield_heavy_smiter,
		damage_type = damage_types.metal_slashing_light,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
	},
	action_bless = {
		abort_sprint = true,
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "attack_special",
		buff_duration = 40,
		buff_to_add = "block_cost_reduction_on_bless",
		buff_trigger_time = 1.65,
		is_blessed_effect_action = true,
		kind = "block",
		prevent_sprint = true,
		resource_cost_consumption_time = 1.65,
		start_input = "special_action",
		total_time = 2,
		uninterruptible = true,
		weapon_handling_template = "time_scale_0_8",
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
				action_name = "action_melee_start_2",
				chain_time = 1.7,
			},
			block = {
				action_name = "action_block",
				chain_time = 1.7,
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
	action_inspect = {
		anim_end_event = "inspect_end",
		anim_event = "inspect_start",
		chain_anim_event = "alternative_inspect_stop",
		kind = "inspect",
		lock_view = true,
		skip_3p_anims = false,
		start_input = "inspect_start",
		stop_input = "inspect_stop",
		total_time = math.huge,
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete" or data.new_action_kind == "inspect_3p"
		end,
		crosshair = {
			crosshair_type = "inspect",
		},
		allowed_chain_actions = {
			inspect_alt_start = {
				action_name = "action_inspect_alt",
				chain_time = 0.75,
			},
			inspect_3p_start = {
				action_name = "action_inspect_3p",
				chain_time = 0.75,
			},
		},
		haptic_trigger_template = HapticTriggerTemplates.ranged.none,
	},
	action_inspect_alt = {
		anim_end_event = "inspect_end",
		anim_event = "alternative_inspect_start",
		kind = "inspect",
		lock_view = true,
		skip_3p_anims = false,
		stop_input = "inspect_stop",
		total_time = math.huge,
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		crosshair = {
			crosshair_type = "inspect",
		},
		allowed_chain_actions = {
			inspect_alt_stop = {
				action_name = "action_inspect",
				chain_time = 1.1,
			},
		},
		haptic_trigger_template = HapticTriggerTemplates.ranged.none,
	},
	action_inspect_3p = BaseTemplateSettings.generate_inspect_3p_action(nil, "inspect_start"),
}

table.add_missing(weapon_template.actions, BaseTemplateSettings.actions)

weapon_template.anim_state_machine_3p = "content/characters/player/human/third_person/animations/combat_sword_shield"
weapon_template.anim_state_machine_1p = "content/characters/player/human/first_person/animations/combat_sword_shield"
weapon_template.weapon_box = {
	0.15,
	0.65,
	0.15,
}
weapon_template.hud_configuration = {
	uses_ammunition = false,
	uses_overheat = false,
}
weapon_template.sprint_ready_up_time = 0.1
weapon_template.max_first_person_anim_movement_speed = 5.8
weapon_template.damage_window_start_sweep_trail_offset = -0.45
weapon_template.damage_window_end_sweep_trail_offset = 0.45
weapon_template.ammo_template = "no_ammo"
weapon_template.fx_sources = {
	_bless = "fx_shield_bless",
	_block = "fx_block",
	_sweep = "fx_sweep",
}
weapon_template.crosshair = {
	crosshair_type = "dot",
}
weapon_template.hit_marker_type = "center"
weapon_template.keywords = {
	"melee",
	"combatsword_shield",
	"p1",
}
weapon_template.dodge_template = "smiter"
weapon_template.sprint_template = "support"
weapon_template.stamina_template = "powermaul_shield_p1_m1"
weapon_template.toughness_template = "default"
weapon_template.movement_curve_modifier_template = "default"
weapon_template.footstep_intervals = FootstepIntervalsTemplates.combat_sword_shield
weapon_template.smart_targeting_template = SmartTargetingTemplates.default_melee
weapon_template.haptic_trigger_template = HapticTriggerTemplates.melee.medium
weapon_template.wieldable_slot_script_tweak_data = {
	dual_wield_target_attachement_name = "left",
	effect_duration_mode = "buff_time",
	effect_fade_in_time = 2,
	effect_fade_out_time = 5,
	effect_trigger_offset = 0,
	fx_source_name = "_bless",
}
weapon_template.weapon_special_tweak_data = {
	special_ability_resource_cost = SPECIAL_RESOURCE_COST,
}

local WeaponBarUIDescriptionTemplates = require("scripts/settings/equipment/weapon_bar_ui_description_templates")

weapon_template.base_stats = {
	combatsword_shield_p1_m1_dps_stat = {
		display_name = "loc_stats_display_damage_stat",
		is_stat_trait = true,
		damage = {
			action_light_1 = {
				damage_trait_templates.default_melee_dps_stat,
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
				damage_trait_templates.default_melee_dps_stat,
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
				damage_trait_templates.default_melee_dps_stat,
			},
			action_heavy_2 = {
				damage_trait_templates.default_melee_dps_stat,
			},
			action_light_3 = {
				damage_trait_templates.default_melee_dps_stat,
			},
			action_pushfollow = {
				damage_trait_templates.default_melee_dps_stat,
			},
			action_light_slide = {
				damage_trait_templates.default_melee_dps_stat,
			},
			action_heavy_pushfollow_combo = {
				damage_trait_templates.default_melee_dps_stat,
			},
		},
	},
	combatsword_shield_p1_m1_armor_pierce_stat = {
		display_name = "loc_stats_display_ap_stat",
		is_stat_trait = true,
		damage = {
			action_light_1 = {
				damage_trait_templates.combatsword_shield_p1_armor_pierce_stat,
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
				damage_trait_templates.combatsword_shield_p1_armor_pierce_stat,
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
				damage_trait_templates.combatsword_shield_p1_armor_pierce_stat,
			},
			action_heavy_2 = {
				damage_trait_templates.combatsword_shield_p1_armor_pierce_stat,
			},
			action_light_3 = {
				damage_trait_templates.combatsword_shield_p1_armor_pierce_stat,
			},
			action_pushfollow = {
				damage_trait_templates.combatsword_shield_p1_armor_pierce_stat,
			},
			action_light_slide = {
				damage_trait_templates.combatsword_shield_p1_armor_pierce_stat,
			},
			action_heavy_pushfollow_combo = {
				damage_trait_templates.combatsword_shield_p1_armor_pierce_stat,
			},
		},
	},
	combatsword_shield_p1_m1_control_stat = {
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
			action_pushfollow = {
				damage_trait_templates.thunderhammer_control_stat,
			},
			action_light_slide = {
				damage_trait_templates.thunderhammer_control_stat,
			},
			action_heavy_pushfollow_combo = {
				damage_trait_templates.thunderhammer_control_stat,
			},
		},
	},
	combatsword_shield_p1_m1_defence_stat = {
		display_name = "loc_stats_display_defense_stat",
		is_stat_trait = true,
		stamina = {
			base = {
				stamina_trait_templates.thunderhammer_p1_m1_defence_stat,
				display_data = WeaponBarUIDescriptionTemplates.all_basic_stats,
			},
		},
		dodge = {
			base = {
				dodge_trait_templates.default_dodge_stat,
				display_data = WeaponBarUIDescriptionTemplates.all_basic_stats,
			},
		},
	},
	combatsword_shield_p1_m1_first_target_stat = {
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
			action_pushfollow = {
				damage_trait_templates.default_first_target_stat,
			},
			action_light_slide = {
				damage_trait_templates.default_first_target_stat,
			},
			action_heavy_pushfollow_combo = {
				damage_trait_templates.default_first_target_stat,
			},
		},
	},
}
weapon_template.traits = {}

local weapon_traits_bespoke_combatsword_shield_p1 = table.ukeys(WeaponTraitsBespokeCombatSwordShieldP1)

table.append(weapon_template.traits, weapon_traits_bespoke_combatsword_shield_p1)

weapon_template.displayed_keywords = {
	{
		description = "loc_weapon_keyword_windup_block_mouseover",
		display_name = "loc_weapon_keyword_windup_block",
	},
	{
		description = "loc_weapon_stats_display_defensive_desc",
		display_name = "loc_achievement_category_defensive_label",
	},
}
weapon_template.displayed_attacks = {
	primary = {
		display_name = "loc_gestalt_linesman",
		type = "linesman",
		attack_chain = {
			"linesman",
			"linesman",
		},
	},
	secondary = {
		display_name = "loc_gestalt_tank",
		type = "tank",
		attack_chain = {
			"tank",
			"smiter",
		},
	},
	special = {
		desc = "loc_weapon_special_activate_combatsword_shield_p1_alt_desc",
		display_name = "loc_weapon_keyword_block_cost_reduction_on_bless",
		type = "defence",
		loc_variables = {
			resource_cost = SPECIAL_RESOURCE_COST,
		},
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
			icon = "tank",
			value_func = "secondary_attack",
		},
	},
	weapon_special = {
		header = "defence_stance",
		icon = "defence",
	},
}

weapon_template.action_inspect_3p_screen_ui_validation = function (wielded_slot_id, item, current_action, current_action_name, player)
	return current_action_name == "action_inspect_3p"
end

weapon_template.action_inspect_3p_base_screen_ui_validation = function (wielded_slot_id, item, current_action, current_action_name, player)
	return current_action_name == "action_inspect"
end

return weapon_template
