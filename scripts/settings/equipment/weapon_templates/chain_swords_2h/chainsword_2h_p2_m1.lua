-- chunkname: @scripts/settings/equipment/weapon_templates/chain_swords_2h/chainsword_2h_p2_m1.lua

local ActionInputHierarchy = require("scripts/utilities/action/action_input_hierarchy")
local ActionSweepSettings = require("scripts/settings/equipment/action_sweep_settings")
local BaseTemplateSettings = require("scripts/settings/equipment/weapon_templates/base_template_settings")
local BuffSettings = require("scripts/settings/buff/buff_settings")
local ChainSpeedTemplates = require("scripts/settings/equipment/chain_speed_templates")
local DamageProfileTemplates = require("scripts/settings/damage/damage_profile_templates")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local FootstepIntervalsTemplates = require("scripts/settings/equipment/footstep/footstep_intervals_templates")
local HapticTriggerTemplates = require("scripts/settings/equipment/haptic_trigger_templates")
local PlayerCharacterConstants = require("scripts/settings/player_character/player_character_constants")
local HerdingTemplates = require("scripts/settings/damage/herding_templates")
local HitZone = require("scripts/utilities/attack/hit_zone")
local MeleeActionInputSetupMid = require("scripts/settings/equipment/weapon_templates/melee_action_input_setup_mid")
local SmartTargetingTemplates = require("scripts/settings/equipment/smart_targeting_templates")
local WeaponTraitsChainsword2hP2 = require("scripts/settings/equipment/weapon_traits/weapon_traits_bespoke_chainsword_2h_p2")
local WeaponTraitTemplates = require("scripts/settings/equipment/weapon_templates/weapon_trait_templates/weapon_trait_templates")
local WeaponTweakTemplateSettings = require("scripts/settings/equipment/weapon_templates/weapon_tweak_template_settings")
local WoundsSettings = require("scripts/settings/wounds/wounds_settings")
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
local weapon_template = {}
local _force_abort_breed_tags_default = {
	"elite",
	"special",
	"monster",
	"captain",
}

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
		buffer_time = 0.4,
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
				time_window = 1,
				value = false,
			},
		},
	},
	attack_release = {
		buffer_time = 0.3,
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
		buffer_time = 0.7,
		max_queue = 1,
		input_sequence = {
			{
				input = "weapon_extra_pressed",
				value = true,
			},
		},
	},
	special_action_release = {
		buffer_time = 0.65,
		clear_input_queue = true,
		max_queue = 1,
		input_sequence = {
			{
				hold_input = "weapon_extra_hold",
				input = "action_two_pressed",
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
		buffer_time = 0.9,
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
		buffer_time = 0.9,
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
				time_window = 1.6,
				value = false,
			},
		},
	},
	attack_release_special = {
		buffer_time = 0.3,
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

weapon_template.action_input_hierarchy = table.clone(MeleeActionInputSetupMid.action_input_hierarchy)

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

local new_start_attack_special_action_transition = {
	{
		input = "attack_cancel_special",
		transition = "base",
	},
	{
		input = "light_attack_special",
		transition = "base",
	},
	{
		input = "heavy_attack_special",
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

ActionInputHierarchy.update_hierarchy_entry(weapon_template.action_input_hierarchy, "special_action", new_start_attack_special_action_transition)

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

local _force_abort_breed_tags_special_active = {
	"elite",
	"special",
	"monster",
	"captain",
}
local chain_sword_sweep_box = {
	0.155,
	0.125,
	1.15,
}
local special_sweep_box = {
	0.25,
	0.15,
	1.15,
}
local melee_sticky_disallowed_hit_zones = {}
local melee_sticky_heavy_attack_disallowed_armor_types = {}
local hit_zone_priority = {
	[hit_zone_names.head] = 1,
	[hit_zone_names.torso] = 2,
	[hit_zone_names.upper_left_arm] = 3,
	[hit_zone_names.upper_right_arm] = 3,
	[hit_zone_names.upper_left_leg] = 3,
	[hit_zone_names.upper_right_leg] = 3,
}

table.add_missing(hit_zone_priority, default_hit_zone_priority)

local hit_stickyness_settings_heavy = {
	always_sticky = true,
	disallow_chain_actions = true,
	disallow_dodging = nil,
	duration = 0.235,
	min_sticky_time = 0.25,
	opposite_attack_direction_yaw_nudge_speed_multiplier = 0.8,
	sensitivity_modifier = 0.6,
	start_anim_event = "attack_hit_stick",
	stop_anim_event = "yank_out",
	towards_attack_direction_yaw_nudge_speed_multiplier = 0.8,
	yaw_nudge_speed_multiplier = 2,
	force_view_yaw_constraint_radians = math.degrees_to_radians(40),
	damage = {
		instances = 9,
		damage_profile = DamageProfileTemplates.heavy_chainsword_smiter_sticky_quick_2h_p2,
		damage_type = damage_types.sawing_stuck,
		last_damage_profile = DamageProfileTemplates.heavy_chainsword_smiter_sticky_quick_last_2h_p2,
	},
	disallowed_hit_zones = melee_sticky_disallowed_hit_zones,
	disallowed_armor_types = melee_sticky_heavy_attack_disallowed_armor_types,
	movement_curve = {
		{
			modifier = 0.3,
			t = 0.5,
		},
		{
			modifier = 0.45,
			t = 0.55,
		},
		{
			modifier = 0.5,
			t = 0.6,
		},
		{
			modifier = 0.6,
			t = 1,
		},
		{
			modifier = 0.5,
			t = 1.3,
		},
		start_modifier = 0.1,
	},
}
local hit_stickyness_settings_light = {
	always_sticky = true,
	disallow_chain_actions = true,
	disallow_dodging = nil,
	duration = 0.235,
	min_sticky_time = 0.2,
	sensitivity_modifier = 0.1,
	start_anim_event = "attack_hit_stick",
	stop_anim_event = "yank_out",
	force_view_yaw_constraint_radians = math.degrees_to_radians(50),
	damage = {
		instances = 6,
		damage_profile = DamageProfileTemplates.light_sticky_chainsword_2h_p2,
		damage_type = damage_types.sawing_stuck,
		last_damage_profile = DamageProfileTemplates.light_sticky_last_chainsword_2h_p2,
		dodge_damage_profile = DamageProfileTemplates.sticky_dodge_push,
	},
	disallowed_hit_zones = melee_sticky_disallowed_hit_zones,
	movement_curve = {
		{
			modifier = 0.3,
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
		start_modifier = 0.1,
	},
}
local hit_stickyness_settings_heavy_special = {
	always_sticky = true,
	disallow_chain_actions = true,
	disallow_dodging = nil,
	duration = 0.99,
	min_sticky_time = 0.45,
	opposite_attack_direction_yaw_nudge_speed_multiplier = 0.8,
	sensitivity_modifier = 0.1,
	start_anim_event = "attack_hit_stick",
	stop_anim_event = "yank_out",
	towards_attack_direction_yaw_nudge_speed_multiplier = 0.8,
	yaw_nudge_speed_multiplier = 0.7,
	force_view_yaw_constraint_radians = math.degrees_to_radians(40),
	damage = {
		instances = 12,
		damage_profile = DamageProfileTemplates.heavy_sticky_chainsword_2h_p2_special,
		damage_type = damage_types.sawing_stuck,
		last_damage_profile = DamageProfileTemplates.heavy_sticky_last_chainsword_2h_p2_special,
		dodge_damage_profile = DamageProfileTemplates.sticky_dodge_push,
	},
	disallowed_hit_zones = melee_sticky_disallowed_hit_zones,
	disallowed_armor_types = melee_sticky_heavy_attack_disallowed_armor_types,
	movement_curve = {
		{
			modifier = 0.3,
			t = 0.5,
		},
		{
			modifier = 0.45,
			t = 0.55,
		},
		{
			modifier = 0.5,
			t = 0.6,
		},
		{
			modifier = 0.6,
			t = 1,
		},
		{
			modifier = 0.5,
			t = 1.3,
		},
		start_modifier = 0.1,
	},
}

weapon_template.actions = {
	action_wield = {
		allowed_during_sprint = true,
		anim_event = "equip",
		kind = "wield",
		sprint_ready_up_time = 0,
		total_time = 0.3,
		uninterruptible = true,
		powered_weapon_intensity = {
			start_intensity = 0.1,
		},
		action_movement_curve = {
			{
				modifier = 1,
				t = 0.3,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			start_attack = {
				action_name = "action_melee_start_1",
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_special_start_1",
				chain_time = 0.1,
			},
		},
	},
	action_melee_start_1 = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_left",
		anim_event_3p = "heavy_charge_left",
		chain_anim_event = "heavy_charge_left_pose",
		chain_anim_event_3p = "heavy_charge_left",
		kind = "windup",
		start_input = "start_attack",
		total_time = 3,
		powered_weapon_intensity = {
			{
				intensity = 1,
				t = 0.15,
			},
			{
				intensity = 0.25,
				t = 0.25,
			},
			{
				intensity = 0.85,
				t = 0.3,
			},
			{
				intensity = 0.9,
				t = 0.65,
			},
			{
				intensity = 0.5,
				t = 1.25,
			},
			{
				intensity = 0.8,
				t = 2,
			},
			start_intensity = 0.3,
		},
		action_movement_curve = {
			{
				modifier = 0.75,
				t = 0.05,
			},
			{
				modifier = 0.65,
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
				modifier = 0.3,
				t = 1.2,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack = {
				action_name = "action_light_1",
				chain_time = 0.1,
			},
			heavy_attack = {
				action_name = "action_heavy_1",
				chain_time = 0.4,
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
		anim_end_event = "yank_out",
		anim_event = "attack_left_down",
		damage_window_end = 0.35,
		damage_window_start = 0.25,
		first_person_hit_anim = "hit_left_shake",
		hit_armor_anim = "attack_hit_shield",
		hit_stop_anim = "hit_stop",
		kind = "sweep",
		range_mod = 1.25,
		start_input = nil,
		total_time = 1.3,
		weapon_handling_template = "time_scale_1",
		powered_weapon_intensity = {
			{
				intensity = 0.75,
				t = 0.25,
			},
			{
				intensity = 0.9,
				t = 0.4,
			},
			{
				intensity = 0.3,
				t = 0.5,
			},
			{
				intensity = 0.2,
				t = 1,
			},
			start_intensity = 0.5,
		},
		action_movement_curve = {
			{
				modifier = 1.25,
				t = 0.2,
			},
			{
				modifier = 0.85,
				t = 0.35,
			},
			{
				modifier = 0.75,
				t = 0.5,
			},
			{
				modifier = 0.85,
				t = 0.6,
			},
			{
				modifier = 0.9,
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
				chain_time = 0.76,
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_special_start_2",
				chain_time = 0.76,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		hit_stickyness_settings = hit_stickyness_settings_light,
		hit_zone_priority = hit_zone_priority,
		weapon_box = chain_sword_sweep_box,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/2h_chain_sword/attack_down_left",
				anchor_point_offset = {
					0.2,
					0,
					-0.15,
				},
			},
		},
		damage_profile = DamageProfileTemplates.light_chainsword_2h_p2,
		damage_type = damage_types.sawing_2h,
		wounds_shape_special_active = wounds_shapes.default,
		wounds_shape = wounds_shapes.horizontal_slash_coarse,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
	},
	action_heavy_1 = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_attack_left",
		anim_event_3p = "heavy_attack_left",
		attack_direction_override = "left",
		damage_window_end = 0.2833333333333333,
		damage_window_start = 0.18333333333333332,
		hit_stop_anim = "hit_stop",
		kind = "sweep",
		range_mod = 1.25,
		start_input = nil,
		total_time = 1.5,
		powered_weapon_intensity = {
			{
				intensity = 1,
				t = 0.25,
			},
			{
				intensity = 1,
				t = 0.5,
			},
			{
				intensity = 0.2,
				t = 0.7,
			},
			start_intensity = 1,
		},
		action_movement_curve = {
			{
				modifier = 1.4,
				t = 0.15,
			},
			{
				modifier = 1.3,
				t = 0.5,
			},
			{
				modifier = 0.4,
				t = 0.75,
			},
			{
				modifier = 1,
				t = 1,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions({
				chain_time = 0.4,
			}),
			start_attack = {
				action_name = "action_melee_start_2",
				chain_time = 0.6,
			},
			block = {
				action_name = "action_block",
				chain_time = 0.66,
			},
			special_action = {
				action_name = "action_special_start_2",
				chain_time = 0.65,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		hit_stickyness_settings = hit_stickyness_settings_heavy,
		hit_zone_priority = hit_zone_priority,
		weapon_box = chain_sword_sweep_box,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/2h_chain_sword/heavy_attack_left",
				anchor_point_offset = {
					0,
					0,
					-0.1,
				},
			},
		},
		damage_profile = DamageProfileTemplates.heavy_linesman_chainsword_2h_p2,
		damage_type = damage_types.sawing_2h,
		wounds_shape_special_active = wounds_shapes.default,
		wounds_shape = wounds_shapes.horizontal_slash_coarse,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
	},
	action_melee_start_2 = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_right",
		anim_event_3p = "heavy_charge_right",
		kind = "windup",
		start_input = nil,
		total_time = 3,
		powered_weapon_intensity = {
			{
				intensity = 1,
				t = 0.15,
			},
			{
				intensity = 0.25,
				t = 0.25,
			},
			{
				intensity = 0.85,
				t = 0.3,
			},
			{
				intensity = 0.9,
				t = 0.65,
			},
			{
				intensity = 0.5,
				t = 1.25,
			},
			{
				intensity = 0.8,
				t = 2,
			},
			start_intensity = 0.3,
		},
		action_movement_curve = {
			{
				modifier = 0.75,
				t = 0.05,
			},
			{
				modifier = 0.65,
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
				modifier = 0.3,
				t = 1.2,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack = {
				action_name = "action_light_2",
				chain_time = 0,
			},
			heavy_attack = {
				action_name = "action_heavy_2",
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
	},
	action_light_2 = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "attack_right_down",
		damage_window_end = 0.43333333333333335,
		damage_window_start = 0.3,
		first_person_hit_anim = "hit_right_shake",
		hit_armor_anim = "attack_hit_shield",
		hit_stop_anim = "hit_stop",
		kind = "sweep",
		range_mod = 1.25,
		start_input = nil,
		total_time = 1.5,
		weapon_handling_template = "time_scale_0_9",
		powered_weapon_intensity = {
			{
				intensity = 0.75,
				t = 0.25,
			},
			{
				intensity = 0.9,
				t = 0.4,
			},
			{
				intensity = 0.3,
				t = 0.5,
			},
			{
				intensity = 0.2,
				t = 1,
			},
			start_intensity = 0.6,
		},
		action_movement_curve = {
			{
				modifier = 1.25,
				t = 0.2,
			},
			{
				modifier = 0.85,
				t = 0.35,
			},
			{
				modifier = 0.75,
				t = 0.5,
			},
			{
				modifier = 0.85,
				t = 0.6,
			},
			{
				modifier = 0.9,
				t = 1,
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
				action_name = "action_melee_start_1",
				chain_time = 0.77,
			},
			block = {
				action_name = "action_block",
			},
			special_action = {
				action_name = "action_special_start_1",
				chain_time = 0.8,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		hit_stickyness_settings = hit_stickyness_settings_light,
		hit_zone_priority = hit_zone_priority,
		weapon_box = chain_sword_sweep_box,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/2h_chain_sword/attack_down_right",
				anchor_point_offset = {
					0.05,
					0,
					0,
				},
			},
		},
		damage_profile = DamageProfileTemplates.light_chainsword_2h_p2,
		damage_type = damage_types.sawing_2h,
		wounds_shape_special_active = wounds_shapes.default,
		wounds_shape = wounds_shapes.vertical_slash_coarse,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
	},
	action_heavy_2 = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_attack_right",
		anim_event_3p = "heavy_attack_right",
		attack_direction_override = "right",
		damage_window_end = 0.36666666666666664,
		damage_window_start = 0.275,
		first_person_hit_anim = "hit_right_shake",
		hit_armor_anim = "attack_hit_shield",
		hit_stop_anim = "hit_stop",
		kind = "sweep",
		range_mod = 1.25,
		start_input = nil,
		total_time = 1.5,
		weapon_handling_template = "time_scale_1",
		powered_weapon_intensity = {
			{
				intensity = 1,
				t = 0.25,
			},
			{
				intensity = 1,
				t = 0.5,
			},
			{
				intensity = 0.2,
				t = 0.7,
			},
			start_intensity = 1,
		},
		action_movement_curve = {
			{
				modifier = 1.4,
				t = 0.15,
			},
			{
				modifier = 1.2,
				t = 0.5,
			},
			{
				modifier = 0.4,
				t = 0.7,
			},
			{
				modifier = 1,
				t = 1,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions({
				chain_time = 0.4,
			}),
			start_attack = {
				action_name = "action_melee_start_1",
				chain_time = 0.7,
			},
			block = {
				action_name = "action_block",
				chain_time = 0.6,
			},
			special_action = {
				action_name = "action_special_start_1",
				chain_time = 0.85,
			},
		},
		hit_stickyness_settings = hit_stickyness_settings_heavy,
		hit_zone_priority = hit_zone_priority,
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		weapon_box = chain_sword_sweep_box,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/2h_chain_sword/heavy_attack_right",
				anchor_point_offset = {
					0,
					0,
					-0.1,
				},
			},
		},
		damage_profile = DamageProfileTemplates.heavy_linesman_chainsword_2h_p2,
		damage_type = damage_types.sawing_2h,
		wounds_shape_special_active = wounds_shapes.default,
		wounds_shape = wounds_shapes.horizontal_slash_coarse,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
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
				modifier = 0.7,
				t = 0.2,
			},
			{
				modifier = 0.75,
				t = 0.5,
			},
			{
				modifier = 0.65,
				t = 1.5,
			},
			start_modifier = 0.9,
		},
		powered_weapon_intensity = {
			start_intensity = 0,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			push = {
				action_name = "action_push",
			},
		},
	},
	action_push = {
		anim_event = "attack_push",
		block_duration = 0.5,
		kind = "push",
		push_radius = 2.5,
		start_input = nil,
		total_time = 1,
		action_movement_curve = {
			{
				modifier = 1,
				t = 0.1,
			},
			{
				modifier = 1,
				t = 0.25,
			},
			{
				modifier = 1,
				t = 0.4,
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
				chain_time = 0.35,
			},
			push_follow_up = {
				action_name = "action_pushfollow",
				chain_time = 0.3,
			},
			block = {
				action_name = "action_block",
				chain_time = 0.4,
			},
		},
		inner_push_rad = math.pi * 0.25,
		outer_push_rad = math.pi * 1,
		inner_damage_profile = DamageProfileTemplates.default_push,
		inner_damage_type = damage_types.physical,
		outer_damage_profile = DamageProfileTemplates.light_push,
		outer_damage_type = damage_types.physical,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
	},
	action_pushfollow = {
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "attack_right",
		attack_direction_override = "right",
		damage_window_end = 0.4666666666666667,
		damage_window_start = 0.3,
		first_person_hit_anim = "hit_right_shake",
		hit_armor_anim = "attack_hit_shield",
		hit_stop_anim = "hit_stop",
		kind = "sweep",
		max_num_saved_entries = 20,
		num_frames_before_process = 0,
		range_mod = 1.25,
		start_input = nil,
		total_time = 1.5,
		uninterruptible = true,
		weapon_handling_template = "time_scale_1",
		action_movement_curve = {
			{
				modifier = 1.25,
				t = 0.2,
			},
			{
				modifier = 0.7,
				t = 0.35,
			},
			{
				modifier = 0.6,
				t = 0.5,
			},
			{
				modifier = 0.5,
				t = 0.55,
			},
			{
				modifier = 0.65,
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
		powered_weapon_intensity = {
			{
				intensity = 0.5,
				t = 0.25,
			},
			{
				intensity = 0.55,
				t = 0.4,
			},
			{
				intensity = 0.3,
				t = 0.5,
			},
			{
				intensity = 0.2,
				t = 1,
			},
			start_intensity = 0.2,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			start_attack = {
				action_name = "action_melee_start_1",
				chain_time = 0.77,
			},
			block = {
				action_name = "action_block",
				chain_time = 0.5,
			},
			special_action = {
				action_name = "action_special_start_1",
				chain_time = 0.8,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		hit_zone_priority = hit_zone_priority,
		weapon_box = chain_sword_sweep_box,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/2h_chain_sword/attack_right",
				anchor_point_offset = {
					0,
					0,
					-0.1,
				},
			},
		},
		damage_profile = DamageProfileTemplates.light_chainsword_2h_p2_tank,
		damage_type = damage_types.sawing_2h,
		damage_profile_on_abort = DamageProfileTemplates.light_chainsword_2h_tank,
		damage_type_on_abort = damage_types.sawing_2h,
		wounds_shape_special_active = wounds_shapes.default,
		wounds_shape = wounds_shapes.horizontal_slash_coarse,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
	},
	action_special_start_1 = {
		activate_special_during_windup = true,
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_left_special",
		anim_event_3p = "heavy_charge_left_special",
		chain_anim_event = "heavy_charge_left_special_pose",
		chain_anim_event_3p = "heavy_charge_left_special",
		keep_special_active_on_sweep_chain_from_windup = true,
		kind = "windup",
		start_input = "special_action",
		total_time = 3,
		powered_weapon_intensity = {
			{
				intensity = 1,
				t = 0.15,
			},
			{
				intensity = 0.25,
				t = 0.25,
			},
			{
				intensity = 0.85,
				t = 0.3,
			},
			{
				intensity = 0.9,
				t = 0.65,
			},
			{
				intensity = 0.5,
				t = 1.25,
			},
			start_intensity = 0.3,
		},
		action_movement_curve = {
			{
				modifier = 0.75,
				t = 0.05,
			},
			{
				modifier = 0.85,
				t = 0.1,
			},
			{
				modifier = 0.8,
				t = 0.25,
			},
			{
				modifier = 0.85,
				t = 0.4,
			},
			{
				modifier = 0.85,
				t = 0.5,
			},
			{
				modifier = 0.85,
				t = 0.55,
			},
			{
				modifier = 0.75,
				t = 1,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack_special = {
				action_name = "action_special_1",
				chain_time = 0.8,
			},
			heavy_attack_special = {
				action_name = "action_special_1",
				chain_time = 0.8,
			},
			block = {
				action_name = "action_block",
			},
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "heavy_attack_special",
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
	},
	action_special_1 = {
		activate_special_during_sweep = true,
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_attack_left_special",
		anim_event_3p = "heavy_attack_left_special",
		attack_direction_override = "left",
		damage_window_end = 0.25,
		damage_window_start = 0.15,
		first_person_hit_anim = "hit_right_shake",
		hit_armor_anim = "attack_hit_shield",
		hit_stop_anim = "hit_stop",
		kind = "sweep",
		range_mod = 1,
		start_input = nil,
		total_time = 1.75,
		powered_weapon_intensity = {
			{
				intensity = 1,
				t = 0.25,
			},
			{
				intensity = 0.6,
				t = 0.5,
			},
			{
				intensity = 0.2,
				t = 0.7,
			},
			start_intensity = 1,
		},
		action_movement_curve = {
			{
				modifier = 1.4,
				t = 0.15,
			},
			{
				modifier = 1.3,
				t = 0.5,
			},
			{
				modifier = 0.5,
				t = 0.7,
			},
			{
				modifier = 1,
				t = 1,
			},
			start_modifier = 1.4,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions({
				chain_time = 0.4,
			}),
			start_attack = {
				action_name = "action_melee_start_2",
				chain_time = 0.7,
			},
			block = {
				action_name = "action_block",
				chain_time = 0.66,
			},
			special_action = {
				action_name = "action_special_start_2",
				chain_time = 0.65,
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		hit_stickyness_settings = hit_stickyness_settings_heavy_special,
		force_abort_breed_tags_special_active = _force_abort_breed_tags_special_active,
		hit_zone_priority = hit_zone_priority,
		weapon_box = special_sweep_box,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/2h_chain_sword/heavy_attack_left_special",
				anchor_point_offset = {
					0,
					0.2,
					0.1,
				},
			},
		},
		damage_profile = DamageProfileTemplates.special_linesman_chainsword_2h_p2,
		damage_type = damage_types.sawing_2h,
		wounds_shape_special_active = wounds_shapes.default,
		wounds_shape = wounds_shapes.horizontal_slash_coarse,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
	},
	action_special_start_2 = {
		activate_special_during_windup = true,
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_charge_right_special",
		anim_event_3p = "heavy_charge_right_special",
		chain_anim_event = "heavy_charge_right_special",
		chain_anim_event_3p = "heavy_charge_right_special",
		keep_special_active_on_sweep_chain_from_windup = true,
		kind = "windup",
		start_input = nil,
		total_time = 3,
		powered_weapon_intensity = {
			{
				intensity = 1,
				t = 0.15,
			},
			{
				intensity = 0.25,
				t = 0.25,
			},
			{
				intensity = 0.85,
				t = 0.3,
			},
			{
				intensity = 0.9,
				t = 0.65,
			},
			{
				intensity = 0.5,
				t = 1.25,
			},
			start_intensity = 0.3,
		},
		action_movement_curve = {
			{
				modifier = 0.75,
				t = 0.05,
			},
			{
				modifier = 0.85,
				t = 0.1,
			},
			{
				modifier = 0.8,
				t = 0.25,
			},
			{
				modifier = 0.85,
				t = 0.4,
			},
			{
				modifier = 0.85,
				t = 0.5,
			},
			{
				modifier = 0.85,
				t = 0.55,
			},
			{
				modifier = 0.75,
				t = 1.2,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			light_attack_special = {
				action_name = "action_special_2",
				chain_time = 0.8,
			},
			heavy_attack_special = {
				action_name = "action_special_2",
				chain_time = 0.8,
			},
			block = {
				action_name = "action_block",
			},
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "heavy_attack_special",
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
	},
	action_special_2 = {
		activate_special_during_sweep = true,
		allowed_during_sprint = true,
		anim_end_event = "attack_finished",
		anim_event = "heavy_attack_right_special",
		anim_event_3p = "heavy_attack_right_special",
		attack_direction_override = "right",
		damage_window_end = 0.21666666666666667,
		damage_window_start = 0.15,
		first_person_hit_anim = "hit_right_shake",
		hit_armor_anim = "attack_hit_shield",
		hit_stop_anim = "hit_stop",
		kind = "sweep",
		range_mod = 1,
		start_input = nil,
		total_time = 1.75,
		weapon_handling_template = "time_scale_1",
		powered_weapon_intensity = {
			{
				intensity = 1,
				t = 0.25,
			},
			{
				intensity = 0.7,
				t = 0.5,
			},
			{
				intensity = 0.2,
				t = 0.7,
			},
			start_intensity = 1,
		},
		action_movement_curve = {
			{
				modifier = 1.4,
				t = 0.15,
			},
			{
				modifier = 1.3,
				t = 0.5,
			},
			{
				modifier = 0.5,
				t = 0.7,
			},
			{
				modifier = 1,
				t = 1,
			},
			start_modifier = 1.4,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions({
				chain_time = 0.4,
			}),
			start_attack = {
				action_name = "action_melee_start_1",
				chain_time = 0.7,
			},
			block = {
				action_name = "action_block",
				chain_time = 0.6,
			},
			special_action = {
				action_name = "action_special_start_1",
				chain_time = 0.65,
			},
		},
		hit_stickyness_settings = hit_stickyness_settings_heavy_special,
		force_abort_breed_tags_special_active = _force_abort_breed_tags_special_active,
		hit_zone_priority = hit_zone_priority,
		anim_end_event_condition_func = function (unit, data, end_reason)
			return end_reason ~= "new_interrupting_action" and end_reason ~= "action_complete"
		end,
		weapon_box = special_sweep_box,
		sweeps = {
			{
				matrices_data_location = "content/characters/player/human/first_person/animations/2h_chain_sword/heavy_attack_right_special",
				anchor_point_offset = {
					0,
					0.2,
					-0.05,
				},
			},
		},
		damage_profile = DamageProfileTemplates.special_linesman_chainsword_2h_p2,
		damage_type = damage_types.sawing_2h,
		wounds_shape_special_active = wounds_shapes.default,
		wounds_shape = wounds_shapes.horizontal_slash_coarse,
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.melee_attack_speed,
		},
	},
	action_inspect = BaseTemplateSettings.generate_inspect_action(),
	action_inspect_3p = BaseTemplateSettings.generate_inspect_3p_action(),
}

table.add_missing(weapon_template.actions, BaseTemplateSettings.actions)

weapon_template.traits = {}

local bespoke_chainsword_2h_p2_traits = table.ukeys(WeaponTraitsChainsword2hP2)

table.append(weapon_template.traits, bespoke_chainsword_2h_p2_traits)

weapon_template.anim_state_machine_3p = "content/characters/player/human/third_person/animations/dauntless_2h_chain_sword"
weapon_template.anim_state_machine_1p = "content/characters/player/human/first_person/animations/dauntless_2h_chain_sword"
weapon_template.weapon_box = chain_sword_sweep_box
weapon_template.chain_speed_template = ChainSpeedTemplates.chainsword_2h_p2
weapon_template.hud_configuration = {
	uses_ammunition = false,
	uses_overheat = false,
}
weapon_template.sprint_ready_up_time = 0.1
weapon_template.max_first_person_anim_movement_speed = 5.8
weapon_template.ammo_template = "no_ammo"
weapon_template.fx_sources = {
	_block = "fx_block",
	_special_active = "fx_weapon_special",
	_sticky = "fx_sawing",
	_sweep = "fx_sweep",
	_wielded_idling = "fx_engine",
}
weapon_template.crosshair = {
	crosshair_type = "dot",
}
weapon_template.hit_marker_type = "center"
weapon_template.buffs = {
	on_equip = {
		"chainsword_2h_p2_windup_increases_special_power_default_parent",
	},
}
weapon_template.keywords = {
	"melee",
	"chain_sword_2h",
	"p2",
	"activated",
}
weapon_template.damage_window_start_sweep_trail_offset = -0.45
weapon_template.damage_window_end_sweep_trail_offset = 0.45
weapon_template.dodge_template = "smiter"
weapon_template.sprint_template = "default"
weapon_template.stamina_template = "smiter"
weapon_template.toughness_template = "default"
weapon_template.movement_curve_modifier_template = "chainsword_p1_m1"
weapon_template.footstep_intervals = FootstepIntervalsTemplates.chainsword_2h
weapon_template.smart_targeting_template = SmartTargetingTemplates.default_melee
weapon_template.haptic_trigger_template = HapticTriggerTemplates.melee.chainsword_2h

local WeaponBarUIDescriptionTemplates = require("scripts/settings/equipment/weapon_bar_ui_description_templates")

weapon_template.base_stats = {
	chainsword_2h_dps_stat = {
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
			action_pushfollow = {
				damage_trait_templates.default_melee_dps_stat,
			},
			action_special_1 = {
				damage_trait_templates.default_melee_dps_stat,
			},
			action_special_2 = {
				damage_trait_templates.default_melee_dps_stat,
			},
		},
	},
	chainsword_2h_armor_pierce_stat = {
		display_name = "loc_stats_display_ap_stat",
		is_stat_trait = true,
		damage = {
			action_light_1 = {
				damage_trait_templates.default_armor_pierce_stat,
				display_data = {
					prefix = "loc_weapon_action_title_light",
					display_stats = {
						targets = {
							{
								armor_damage_modifier = {
									attack = WeaponBarUIDescriptionTemplates.armor_damage_modifiers,
								},
							},
						},
					},
				},
			},
			action_heavy_1 = {
				damage_trait_templates.default_armor_pierce_stat,
				display_data = {
					prefix = "loc_weapon_action_title_heavy",
					display_stats = {
						targets = {
							{
								armor_damage_modifier = {
									attack = WeaponBarUIDescriptionTemplates.armor_damage_modifiers,
								},
							},
						},
					},
				},
			},
			action_light_2 = {
				damage_trait_templates.default_armor_pierce_stat,
			},
			action_heavy_2 = {
				damage_trait_templates.default_armor_pierce_stat,
			},
			action_pushfollow = {
				damage_trait_templates.default_armor_pierce_stat,
			},
			action_special_1 = {
				damage_trait_templates.default_melee_dps_stat,
			},
			action_special_2 = {
				damage_trait_templates.default_melee_dps_stat,
			},
		},
	},
	chainsword_2h_cleave_targets_stat = {
		display_name = "loc_stats_display_cleave_targets_stat",
		is_stat_trait = true,
		damage = {
			action_light_1 = {
				damage_trait_templates.combatsword_cleave_targets_stat,
				display_data = {
					prefix = "loc_weapon_action_title_light",
					display_stats = {
						__all_basic_stats = true,
					},
				},
			},
			action_heavy_1 = {
				damage_trait_templates.combatsword_cleave_targets_stat,
				display_data = {
					prefix = "loc_weapon_action_title_heavy",
					display_stats = {
						__all_basic_stats = true,
					},
				},
			},
			action_light_2 = {
				damage_trait_templates.combatsword_cleave_targets_stat,
			},
			action_heavy_2 = {
				damage_trait_templates.combatsword_cleave_targets_stat,
			},
			action_pushfollow = {
				damage_trait_templates.combatsword_cleave_targets_stat,
			},
			action_special_1 = {
				damage_trait_templates.default_melee_dps_stat,
			},
			action_special_2 = {
				damage_trait_templates.default_melee_dps_stat,
			},
		},
	},
	chainsword_2h_sawing_stat = {
		display_name = "loc_stats_display_first_saw_damage",
		is_stat_trait = true,
		damage = {
			action_light_1 = {
				overrides = {
					light_sticky_chainsword_2h_p2 = {
						damage_trait_templates.default_melee_dps_stat,
						display_data = {
							prefix = "loc_weapon_action_title_light",
							damage_profile_path = {
								"hit_stickyness_settings",
								"damage",
								"damage_profile",
							},
							display_stats = {
								targets = {
									{
										power_distribution = {
											attack = {
												display_name = "loc_weapon_stats_display_sawing",
											},
										},
									},
								},
							},
						},
					},
					light_sticky_last_chainsword_2h_p2 = {
						damage_trait_templates.default_melee_dps_stat,
						display_data = {
							prefix = "loc_weapon_action_title_light",
							damage_profile_path = {
								"hit_stickyness_settings",
								"damage",
								"last_damage_profile",
							},
							display_stats = {
								targets = {
									{
										power_distribution = {
											attack = {
												display_name = "loc_weapon_stats_display_sawing_final",
											},
										},
									},
								},
							},
						},
					},
				},
			},
			action_heavy_1 = {
				overrides = {
					heavy_chainsword_smiter_sticky_quick_2h_p2 = {
						damage_trait_templates.default_melee_dps_stat,
						display_data = {
							prefix = "loc_weapon_action_title_heavy",
							damage_profile_path = {
								"hit_stickyness_settings",
								"damage",
								"damage_profile",
							},
							display_stats = {
								targets = {
									{
										power_distribution = {
											attack = {
												display_name = "loc_weapon_stats_display_sawing",
											},
										},
									},
								},
							},
						},
					},
					heavy_chainsword_smiter_sticky_quick_last_2h_p2 = {
						damage_trait_templates.default_melee_dps_stat,
						display_data = {
							prefix = "loc_weapon_action_title_heavy",
							damage_profile_path = {
								"hit_stickyness_settings",
								"damage",
								"last_damage_profile",
							},
							display_stats = {
								targets = {
									{
										power_distribution = {
											attack = {
												display_name = "loc_weapon_stats_display_sawing_final",
											},
										},
									},
								},
							},
						},
					},
				},
			},
			action_light_2 = {
				overrides = {
					light_sticky_chainsword_2h_p2 = {
						damage_trait_templates.default_melee_dps_stat,
					},
					light_sticky_last_chainsword_2h_p2 = {
						damage_trait_templates.default_melee_dps_stat,
					},
				},
			},
			action_heavy_2 = {
				overrides = {
					heavy_chainsword_smiter_sticky_quick_2h_p2 = {
						damage_trait_templates.default_melee_dps_stat,
					},
					heavy_chainsword_smiter_sticky_quick_last_2h_p2 = {
						damage_trait_templates.default_melee_dps_stat,
					},
				},
			},
			action_special_1 = {
				overrides = {
					heavy_sticky_chainsword_2h_p2 = {
						damage_trait_templates.default_melee_dps_stat,
					},
					heavy_sticky_last_chainsword_2h_p2 = {
						damage_trait_templates.default_melee_dps_stat,
					},
				},
			},
			action_special_2 = {
				overrides = {
					heavy_sticky_chainsword_2h_p2 = {
						damage_trait_templates.default_melee_dps_stat,
					},
					heavy_sticky_last_chainsword_2h_p2 = {
						damage_trait_templates.default_melee_dps_stat,
					},
				},
			},
		},
	},
	chainsword_2h_mobility_stat = {
		display_name = "loc_stats_display_mobility_stat",
		is_stat_trait = true,
		dodge = {
			base = {
				dodge_trait_templates.default_dodge_stat,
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
weapon_template.displayed_keywords = {
	{
		display_name = "loc_weapon_keyword_heavy_charge",
	},
	{
		description = "loc_weapon_stats_display_sawing_desc",
		display_name = "loc_weapon_keyword_sawing",
	},
}
weapon_template.displayed_attacks = {
	primary = {
		display_name = "loc_gestalt_smiter",
		type = "smiter",
		attack_chain = {
			"smiter",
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
		desc = "loc_stats_special_action_powerup_desc",
		display_name = "loc_weapon_special_special_attack",
		type = "special_attack",
	},
}
weapon_template.weapon_card_data = {
	main = {
		{
			header = "light",
			icon = "smiter",
			value_func = "primary_attack",
		},
		{
			header = "heavy",
			icon = "linesman",
			value_func = "secondary_attack",
		},
	},
	weapon_special = {
		header = "special_attack",
		icon = "special_attack",
	},
}
weapon_template.special_action_name = "action_special_1"

weapon_template.action_inspect_3p_screen_ui_validation = function (wielded_slot_id, item, current_action, current_action_name, player)
	return current_action_name == "action_inspect_3p"
end

weapon_template.action_inspect_3p_base_screen_ui_validation = function (wielded_slot_id, item, current_action, current_action_name, player)
	return current_action_name == "action_inspect"
end

return weapon_template
