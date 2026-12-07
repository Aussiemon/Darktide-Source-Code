-- chunkname: @scripts/settings/equipment/weapon_templates/melta_guns/meltagun_p1_m1.lua

local ActionInputHierarchy = require("scripts/utilities/action/action_input_hierarchy")
local Ammo = require("scripts/utilities/ammo")
local BaseTemplateSettings = require("scripts/settings/equipment/weapon_templates/base_template_settings")
local BeamTemplates = require("scripts/settings/projectile/beam_templates")
local BuffSettings = require("scripts/settings/buff/buff_settings")
local DamageProfileTemplates = require("scripts/settings/damage/damage_profile_templates")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local FootstepIntervalsTemplates = require("scripts/settings/equipment/footstep/footstep_intervals_templates")
local HapticTriggerTemplates = require("scripts/settings/equipment/haptic_trigger_templates")
local PlayerCharacterConstants = require("scripts/settings/player_character/player_character_constants")
local ReloadTemplates = require("scripts/settings/equipment/reload_templates/reload_templates")
local SmartTargetingTemplates = require("scripts/settings/equipment/smart_targeting_templates")
local WeaponTraitsBespokeMeltagunP1 = require("scripts/settings/equipment/weapon_traits/weapon_traits_bespoke_meltagun_p1")
local WeaponTraitTemplates = require("scripts/settings/equipment/weapon_templates/weapon_trait_templates/weapon_trait_templates")
local WeaponTweakTemplateSettings = require("scripts/settings/equipment/weapon_templates/weapon_tweak_template_settings")
local buff_stat_buffs = BuffSettings.stat_buffs
local damage_types = DamageSettings.damage_types
local wield_inputs = PlayerCharacterConstants.wield_inputs
local template_types = WeaponTweakTemplateSettings.template_types
local damage_trait_templates = WeaponTraitTemplates[template_types.damage]
local dodge_trait_templates = WeaponTraitTemplates[template_types.dodge]
local recoil_trait_templates = WeaponTraitTemplates[template_types.recoil]
local spread_trait_templates = WeaponTraitTemplates[template_types.spread]
local sprint_trait_templates = WeaponTraitTemplates[template_types.sprint]
local weapon_handling_trait_templates = WeaponTraitTemplates[template_types.weapon_handling]
local AMMO_USAGE_FOR_SHORT_LENGTH_SHOT = 4
local AMMO_USAGE_FOR_FULL_LENGTH_SHOT = 5
local TO_RAD = math.pi / 180

local function _degrees_to_radians(degrees)
	return degrees * TO_RAD
end

local weapon_template = {}

weapon_template.action_inputs = {
	shoot_pressed = {
		buffer_time = 0.5,
		input_sequence = {
			{
				input = "action_one_pressed",
				value = true,
			},
		},
	},
	charged_enough = {
		buffer_time = 0.3,
		input_sequence = nil,
	},
	brace_held = {
		buffer_time = 0.2,
		input_sequence = {
			{
				input = "action_two_hold",
				value = true,
				input_setting = {
					input = "action_two_pressed",
					setting = "toggle_ads",
					setting_value = true,
					value = true,
				},
			},
		},
	},
	brace_release = {
		buffer_time = 0.1,
		input_sequence = {
			{
				input = "action_two_hold",
				value = false,
				time_window = math.huge,
				input_setting = {
					input = "action_two_pressed",
					setting = "toggle_ads",
					setting_value = true,
					value = true,
					time_window = math.huge,
				},
			},
		},
	},
	shoot_brace_pressed = {
		buffer_time = 0.1,
		input_sequence = {
			{
				input = "action_one_pressed",
				value = true,
			},
		},
	},
	shoot_brace_winddown = {
		buffer_time = 0,
		input_sequence = nil,
	},
	special_action = {
		buffer_time = 0.3,
		input_sequence = {
			{
				input = "weapon_extra_pressed",
				value = true,
			},
		},
	},
	reload = {
		buffer_time = 0.3,
		clear_input_queue = true,
		input_sequence = {
			{
				input = "weapon_reload_pressed",
				value = true,
			},
		},
	},
	wield = {
		buffer_time = 0.3,
		clear_input_queue = true,
		input_sequence = {
			{
				inputs = wield_inputs,
			},
		},
	},
}

table.add_missing(weapon_template.action_inputs, BaseTemplateSettings.action_inputs)

weapon_template.action_input_hierarchy = {
	{
		input = "shoot_pressed",
		transition = {
			{
				input = "charged_enough",
				transition = "stay",
			},
			{
				input = "wield",
				transition = "base",
			},
			{
				input = "reload",
				transition = "base",
			},
			{
				input = "shoot_brace_winddown",
				transition = "base",
			},
		},
	},
	{
		input = "brace_held",
		transition = {
			{
				input = "brace_release",
				transition = "base",
			},
			{
				input = "shoot_brace_winddown",
				transition = "stay",
			},
			{
				input = "reload",
				transition = "base",
			},
			{
				input = "shoot_brace_pressed",
				transition = {
					{
						input = "charged_enough",
						transition = "previous",
					},
					{
						input = "wield",
						transition = "base",
					},
				},
			},
			{
				input = "wield",
				transition = "base",
			},
		},
	},
	{
		input = "reload",
		transition = "stay",
	},
	{
		input = "special_action",
		transition = "base",
	},
	{
		input = "wield",
		transition = "stay",
	},
}

ActionInputHierarchy.add_missing(weapon_template.action_input_hierarchy, BaseTemplateSettings.action_input_hierarchy)

weapon_template.actions = {
	action_wield = {
		allowed_during_sprint = true,
		anim_event = "equip",
		kind = "wield",
		total_time = 1.5,
		uninterruptible = true,
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			brace_held = {
				action_name = "action_brace",
				chain_time = 0.85,
			},
			shoot_pressed = {
				action_name = "action_charge_short",
				chain_time = 1.05,
			},
		},
	},
	action_charge_short = {
		abort_sprint = true,
		allowed_during_sprint = false,
		anim_end_event = "attack_charge_cancel",
		anim_event = "attack_charge",
		charge_module_class_name = "action_time_charge",
		charge_template = "meltagun_p1_m1_charge_short",
		hold_combo = true,
		kind = "charge",
		prevent_sprint = true,
		reset_charge = true,
		sprint_ready_up_time = 0.2,
		start_input = "shoot_pressed",
		total_time = 0.3,
		uninterruptible = true,
		action_movement_curve = {
			{
				modifier = 0.4,
				t = 0.1,
			},
			{
				modifier = 0.4,
				t = 0.15,
			},
			{
				modifier = 0.6,
				t = 0.2,
			},
			{
				modifier = 0.4,
				t = 1,
			},
			start_modifier = 1,
		},
		charge_module_max_charge_func = function (action_settings, condition_func_params)
			if not condition_func_params then
				return 1
			end

			local current_ammo = Ammo.current_ammo_in_clips(condition_func_params.inventory_slot_component)

			return math.clamp01(current_ammo / AMMO_USAGE_FOR_SHORT_LENGTH_SHOT)
		end,
		charge_effects = {
			charge_start_effect_alias = "ranged_charging_start",
			charge_start_source_name = "_muzzle",
			looping_sound_alias = "ranged_charging_loop",
			sfx_parameter = "charge_level",
			sfx_source_name = "_muzzle",
			vfx_source_name = "_muzzle",
		},
		reset_charge_action_kinds = {
			shoot_beam = true,
			unwield = true,
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "charged_enough",
			},
		},
		action_condition_func = function (action_settings, condition_func_params, used_input, t, time_in_action)
			if not condition_func_params then
				return true
			end

			local current_ammo = Ammo.current_ammo_in_clips(condition_func_params.inventory_slot_component)

			return current_ammo > 0
		end,
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			charged_enough = {
				action_name = "action_shoot_short_beam",
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			if end_reason == "hold_input_released" or end_reason == "stunned" then
				return true
			end

			return false
		end,
	},
	action_shoot_short_beam = {
		abort_sprint = true,
		allow_shots_with_less_than_required_ammo = true,
		allowed_during_sprint = true,
		anim_end_event = "attack_charge_shoot_end",
		anim_event = "attack_charge_shoot",
		kind = "shoot_beam",
		only_consume_ammo_on_first_shot = true,
		prevent_sprint = true,
		recoil_template = "melta_gun_hip_recoil",
		total_time = 1.66,
		uninterruptible = true,
		weapon_handling_template = "melta_gun",
		total_time_func = function (action_settings, action_params, condition_func_params)
			local base_time = action_settings.total_time

			if not condition_func_params then
				return base_time
			end

			local current_ammo = Ammo.current_ammo_in_clips(condition_func_params.inventory_slot_component)

			return base_time * math.clamp01(current_ammo / AMMO_USAGE_FOR_SHORT_LENGTH_SHOT)
		end,
		rotation_contraints_curve = {
			start_constraint = {
				pitch = _degrees_to_radians(180),
				yaw = _degrees_to_radians(180),
			},
			{
				t = 0.2,
				constraint = {
					pitch = _degrees_to_radians(66),
					yaw = _degrees_to_radians(68.5),
				},
			},
			{
				t = 0.7,
				constraint = {
					pitch = _degrees_to_radians(48),
					yaw = _degrees_to_radians(43),
				},
			},
			{
				t = 1.7,
				constraint = {
					pitch = _degrees_to_radians(48),
					yaw = _degrees_to_radians(43),
				},
			},
			{
				t = 1.8,
				constraint = {
					pitch = _degrees_to_radians(66),
					yaw = _degrees_to_radians(68.5),
				},
			},
			{
				t = 2,
				constraint = {
					pitch = _degrees_to_radians(180),
					yaw = _degrees_to_radians(180),
				},
			},
		},
		action_movement_curve = {
			{
				modifier = 0.25,
				t = 0.2,
			},
			{
				modifier = 0.4,
				t = 0.3,
			},
			start_modifier = 0.15,
		},
		fx = {
			looping_shoot_sfx_alias = "ranged_shooting",
			pre_shoot_abort_sfx_alias = "ranged_abort",
		},
		fire_configuration = {
			allow_looping_sound_without_ammo = true,
			only_action_anim_event = true,
			same_side_suppression_enabled = false,
			state_machine_variables = {
				target_distance = {
					variable_name = "target_distance",
					easing_func = math.easeOutCubic,
				},
			},
			beam_template = BeamTemplates.default_melta_gun_bfg_secondary,
			damage_type = damage_types.laser,
		},
		ammunition_usage = AMMO_USAGE_FOR_SHORT_LENGTH_SHOT,
		conditional_state_to_action_input = {
			action_end = {
				input_name = "shoot_brace_winddown",
			},
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			shoot_brace_winddown = {
				action_name = "action_shoot_braced_winddown",
			},
		},
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.ranged_attack_speed,
		},
	},
	action_charge_long = {
		abort_sprint = true,
		allowed_during_sprint = false,
		anim_end_event = "attack_charge_cancel",
		anim_event = "attack_charge",
		charge_module_class_name = "action_time_charge",
		charge_template = "meltagun_p1_m1_charge_long",
		hold_combo = true,
		kind = "charge",
		prevent_sprint = true,
		sprint_ready_up_time = 0.4,
		start_input = "shoot_brace_pressed",
		total_time = 0.2,
		uninterruptible = true,
		action_movement_curve = {
			{
				modifier = 0.4,
				t = 0.1,
			},
			{
				modifier = 0.4,
				t = 0.15,
			},
			{
				modifier = 0.6,
				t = 0.2,
			},
			{
				modifier = 0.4,
				t = 1,
			},
			start_modifier = 1,
		},
		charge_module_max_charge_func = function (action_settings, condition_func_params)
			if not condition_func_params then
				return 1
			end

			local current_ammo = Ammo.current_ammo_in_clips(condition_func_params.inventory_slot_component)

			return math.clamp01(current_ammo / AMMO_USAGE_FOR_FULL_LENGTH_SHOT)
		end,
		charge_effects = {
			charge_start_effect_alias = "ranged_charging_start",
			charge_start_source_name = "_muzzle",
			effect_alias = "ranged_charging_loop",
			looping_sound_alias = "ranged_charging_loop",
			sfx_parameter = "charge_level",
			sfx_source_name = "_muzzle",
			vfx_source_name = "_muzzle",
		},
		reset_charge_action_kinds = {
			shoot_beam = true,
			unwield = true,
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "charged_enough",
			},
		},
		finish_reason_to_action_input = {
			stunned = {
				input_name = "charged_enough",
			},
		},
		action_condition_func = function (action_settings, condition_func_params, used_input, t, time_in_action)
			if not condition_func_params then
				return true
			end

			local current_ammo = Ammo.current_ammo_in_clips(condition_func_params.inventory_slot_component)

			return current_ammo > 0
		end,
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			charged_enough = {
				action_name = "action_shoot_long_beam",
			},
		},
		anim_end_event_condition_func = function (unit, data, end_reason)
			if end_reason == "hold_input_released" or end_reason == "stunned" then
				return true
			end

			return false
		end,
	},
	action_shoot_long_beam = {
		abort_sprint = false,
		allow_shots_with_less_than_required_ammo = true,
		allowed_during_sprint = false,
		anim_end_event = "attack_charge_shoot_end",
		anim_event = "attack_charge_shoot",
		kind = "shoot_beam",
		only_consume_ammo_on_first_shot = true,
		recoil_template = "melta_gun_hip_recoil",
		total_time = 2.5,
		uninterruptible = true,
		weapon_handling_template = "melta_gun",
		total_time_func = function (action_settings, action_params, condition_func_params)
			local base_time = action_settings.total_time

			if not condition_func_params then
				return base_time
			end

			local current_ammo = Ammo.current_ammo_in_clips(condition_func_params.inventory_slot_component)

			return base_time * math.clamp01(current_ammo / AMMO_USAGE_FOR_FULL_LENGTH_SHOT)
		end,
		rotation_contraints_curve = {
			start_constraint = {
				pitch = _degrees_to_radians(180),
				yaw = _degrees_to_radians(180),
			},
			{
				t = 0.2,
				constraint = {
					pitch = _degrees_to_radians(66),
					yaw = _degrees_to_radians(68.5),
				},
			},
			{
				t = 0.7,
				constraint = {
					pitch = _degrees_to_radians(48),
					yaw = _degrees_to_radians(43),
				},
			},
			{
				t = 2.1,
				constraint = {
					pitch = _degrees_to_radians(48),
					yaw = _degrees_to_radians(43),
				},
			},
			{
				t = 2.3,
				constraint = {
					pitch = _degrees_to_radians(66),
					yaw = _degrees_to_radians(68.5),
				},
			},
			{
				t = 2.5,
				constraint = {
					pitch = _degrees_to_radians(180),
					yaw = _degrees_to_radians(180),
				},
			},
		},
		action_movement_curve = {
			{
				modifier = 0.25,
				t = 0.2,
			},
			{
				modifier = 0.4,
				t = 0.3,
			},
			start_modifier = 0.15,
		},
		fx = {
			looping_shoot_sfx_alias = "ranged_shooting",
			pre_shoot_abort_sfx_alias = "ranged_abort",
		},
		fire_configuration = {
			allow_looping_sound_without_ammo = true,
			only_action_anim_event = true,
			same_side_suppression_enabled = false,
			state_machine_variables = {
				target_distance = {
					variable_name = "target_distance",
					easing_func = math.easeOutCubic,
				},
			},
			beam_template = BeamTemplates.default_melta_gun_bfg_secondary,
			damage_type = damage_types.laser,
		},
		ammunition_usage = AMMO_USAGE_FOR_FULL_LENGTH_SHOT,
		running_action_state_to_action_input = {
			charge_depleted = {
				input_name = "shoot_brace_winddown",
			},
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "shoot_brace_winddown",
			},
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			shoot_brace_winddown = {
				action_name = "action_shoot_braced_winddown",
			},
		},
		time_scale_stat_buffs = {
			buff_stat_buffs.attack_speed,
			buff_stat_buffs.ranged_attack_speed,
		},
	},
	action_shoot_braced_winddown = {
		allowed_during_sprint = true,
		anim_time_scale = 1,
		kind = "dummy",
		start_input = nil,
		total_time = 0.35,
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
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
		},
	},
	action_brace = {
		kind = "aim",
		start_input = "brace_held",
		total_time = 0.3,
		smart_targeting_template = SmartTargetingTemplates.alternate_fire_killshot,
		crosshair = {
			crosshair_type = "bfg",
			spread_scalar = 10,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
		},
		action_keywords = {
			"braced",
		},
	},
	action_unbrace = {
		kind = "unaim",
		start_input = "brace_release",
		total_time = 0.2,
		crosshair = {
			crosshair_type = "bfg",
			spread_scalar = 10,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
		},
	},
	action_push = {
		anim_event = "attack_push",
		block_duration = 0.5,
		damage_time = 0.2,
		kind = "push",
		push_radius = 1.5,
		start_input = "special_action",
		total_time = 1,
		crosshair = {
			crosshair_type = "dot",
		},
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
		},
		inner_push_rad = math.pi * 0.1,
		outer_push_rad = math.pi * 0.2,
		inner_damage_profile = DamageProfileTemplates.weapon_special_push,
		inner_damage_type = damage_types.weapon_butt,
		outer_damage_profile = DamageProfileTemplates.weapon_special_push_outer,
		outer_damage_type = damage_types.weapon_butt,
		haptic_trigger_template = HapticTriggerTemplates.ranged.none,
	},
	action_reload = {
		abort_sprint = true,
		allowed_during_sprint = true,
		kind = "reload_state",
		sprint_requires_press_to_interrupt = true,
		start_input = "reload",
		stop_alternate_fire = true,
		total_time = 5,
		weapon_handling_template = "time_scale_1",
		crosshair = {
			crosshair_type = "none",
		},
		action_movement_curve = {
			{
				modifier = 0.775,
				t = 0.05,
			},
			{
				modifier = 0.75,
				t = 0.075,
			},
			{
				modifier = 0.59,
				t = 0.25,
			},
			{
				modifier = 0.6,
				t = 0.3,
			},
			{
				modifier = 0.85,
				t = 0.8,
			},
			{
				modifier = 0.9,
				t = 0.9,
			},
			{
				modifier = 1,
				t = 2,
			},
			start_modifier = 1,
		},
		allowed_chain_actions = {
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			shoot_pressed = {
				action_name = "action_charge_short",
				chain_time = 4.8,
			},
		},
		time_scale_stat_buffs = {
			buff_stat_buffs.reload_speed,
		},
		haptic_trigger_template = HapticTriggerTemplates.ranged.none,
	},
	action_inspect = BaseTemplateSettings.generate_inspect_action(),
	action_inspect_3p = BaseTemplateSettings.generate_inspect_3p_action(),
}

table.add_missing(weapon_template.actions, BaseTemplateSettings.actions)

weapon_template.anim_state_machine_3p = "content/characters/player/human/third_person/animations/melta_gun"
weapon_template.anim_state_machine_1p = "content/characters/player/human/first_person/animations/melta_gun"
weapon_template.reload_template = ReloadTemplates.melta_gun
weapon_template.spread_template = "meltagun_p1_hip_spread"
weapon_template.recoil_template = "melta_gun_hip_recoil"
weapon_template.ammo_template = "meltagun_p1_m1_ammo"
weapon_template.no_ammo_delay = 0.45
weapon_template.conditional_state_to_action_input = {
	{
		conditional_state = "no_ammo_and_started_reload",
		input_name = "reload",
	},
	{
		conditional_state = "no_ammo_with_delay",
		input_name = "reload",
	},
}
weapon_template.hud_configuration = {
	uses_ammunition = true,
}
weapon_template.sprint_ready_up_time = 0.1
weapon_template.max_first_person_anim_movement_speed = 5.8
weapon_template.fx_sources = {
	_mag_well = "fx_reload",
	_muzzle = "fx_muzzle",
}
weapon_template.crosshair = {
	crosshair_type = "bfg",
	spread_scalar = 10,
}
weapon_template.hit_marker_type = "center"
weapon_template.alternate_fire_settings = {
	look_delta_template = "lasgun_holo_aiming",
	recoil_template = "melta_gun_hip_recoil",
	spread_template = "meltagun_p1_hip_spread",
	start_anim_event = "to_braced",
	stop_anim_event = "to_unaim_braced",
	stop_anim_event_3p = "to_unaim_braced",
	toughness_template = "killshot_zoomed",
	uninterruptible = true,
	crosshair = {
		crosshair_type = "bfg",
		spread_scalar = 10,
	},
	camera = {
		custom_vertical_fov = 60,
		near_range = 0.025,
		vertical_fov = 55,
	},
	movement_speed_modifier = {
		{
			modifier = 0.475,
			t = 0.45,
		},
		{
			modifier = 0.45,
			t = 0.47500000000000003,
		},
		{
			modifier = 0.39,
			t = 0.65,
		},
		{
			modifier = 0.4,
			t = 0.7,
		},
		{
			modifier = 0.55,
			t = 0.8,
		},
		{
			modifier = 0.6,
			t = 0.9,
		},
		{
			modifier = 0.7,
			t = 2,
		},
	},
}
weapon_template.weapon_temperature_settings = {
	barrel_threshold = 0,
	charge_increase_rate = 0.25,
	decay_rate = 0.05,
	grace_time = 0.8,
	increase_rate = 0.25,
}
weapon_template.keywords = {
	"ranged",
	"melta_gun",
	"p1",
}
weapon_template.can_use_while_vaulting = false
weapon_template.dodge_template = "plasma_rifle"
weapon_template.sprint_template = "support"
weapon_template.stamina_template = "default"
weapon_template.toughness_template = "default"
weapon_template.footstep_intervals = FootstepIntervalsTemplates.meltagun
weapon_template.smart_targeting_template = SmartTargetingTemplates.assault
weapon_template.haptic_trigger_template = HapticTriggerTemplates.ranged.killshot_semiauto
weapon_template.traits = {}

local bespoke_meltagun_p1_traits = table.ukeys(WeaponTraitsBespokeMeltagunP1)
local WeaponBarUIDescriptionTemplates = require("scripts/settings/equipment/weapon_bar_ui_description_templates")

table.append(weapon_template.traits, bespoke_meltagun_p1_traits)

weapon_template.displayed_weapon_stats = "meltagun_p1_m1"
weapon_template.base_stats = {
	meltagun_p1_m1_dps_stat = {
		display_name = "loc_stats_display_damage_stat",
		is_stat_trait = true,
		damage = {
			action_shoot_short_beam = {
				damage_trait_templates.default_dps_stat,
				display_data = WeaponBarUIDescriptionTemplates.all_basic_stats,
			},
			action_shoot_long_beam = {
				damage_trait_templates.default_dps_stat,
			},
		},
	},
	meltagun_p1_m1_stability_stat = {
		display_name = "loc_stats_display_stability_stat",
		is_stat_trait = true,
		recoil = {
			base = {
				recoil_trait_templates.default_recoil_stat,
				display_data = WeaponBarUIDescriptionTemplates.create_template("stability_recoil", "loc_weapon_stats_display_hip_fire"),
			},
			alternate_fire = {
				recoil_trait_templates.default_recoil_stat,
				display_data = WeaponBarUIDescriptionTemplates.create_template("stability_recoil", "loc_weapon_stats_display_ads"),
			},
		},
		spread = {
			base = {
				spread_trait_templates.default_spread_stat,
				display_data = WeaponBarUIDescriptionTemplates.create_template("stability_spread"),
			},
		},
	},
	meltagun_p1_m1_mobility_stat = {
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
		recoil = {
			base = {
				recoil_trait_templates.default_mobility_recoil_stat,
				display_data = WeaponBarUIDescriptionTemplates.create_template("mobility_recoil", "loc_weapon_stats_display_hip_fire"),
			},
			alternate_fire = {
				recoil_trait_templates.default_mobility_recoil_stat,
				display_data = WeaponBarUIDescriptionTemplates.create_template("mobility_recoil", "loc_weapon_stats_display_ads"),
			},
		},
		spread = {
			base = {
				spread_trait_templates.default_mobility_spread_stat,
				display_data = WeaponBarUIDescriptionTemplates.create_template("mobility_spread"),
			},
		},
	},
	meltagun_p1_m1_reload_speed_stat = {
		display_name = "loc_stats_display_reload_speed_stat",
		is_stat_trait = true,
		weapon_handling = {
			action_reload = {
				weapon_handling_trait_templates.max_reload_speed_modify,
				display_data = {
					display_stats = {
						__all_basic_stats = true,
						time_scale = {
							display_name = "loc_weapon_stats_display_reload_speed",
						},
					},
				},
			},
		},
	},
	meltagun_p1_m1_control_stat = {
		display_name = "loc_stats_display_control_stat_ranged",
		is_stat_trait = true,
		damage = {
			action_shoot_short_beam = {
				damage_trait_templates.autopistol_control_stat,
				display_data = WeaponBarUIDescriptionTemplates.all_basic_stats,
			},
			action_shoot_long_beam = {
				damage_trait_templates.autopistol_control_stat,
			},
		},
	},
}
weapon_template.displayed_keywords = {
	{
		display_name = "loc_weapon_keyword_high_damage",
	},
	{
		display_name = "loc_weapon_keyword_close_combat",
	},
}
weapon_template.displayed_attacks = {
	primary = {
		display_name = "loc_ranged_attack_primary",
		fire_mode = "semi_auto",
		type = "hipfire",
	},
	secondary = {
		display_name = "loc_ranged_attack_secondary_braced",
		fire_mode = "full_auto",
		type = "brace",
	},
	special = {
		desc = "loc_stats_special_action_melee_weapon_bash_desc",
		display_name = "loc_weapon_special_weapon_bash",
		type = "melee_hand",
	},
}
weapon_template.weapon_card_data = {
	main = {
		{
			header = "hipfire",
			icon = "hipfire",
			sub_icon = "semi_auto",
			value_func = "primary_attack",
		},
		{
			header = "brace",
			icon = "brace",
			sub_icon = "full_auto",
			value_func = "secondary_attack",
		},
		{
			header = "ammo",
			value_func = "ammo",
		},
	},
	weapon_special = {
		header = "weapon_bash",
		icon = "melee_hand",
	},
}
weapon_template.explicit_combo = {
	{
		"action_shoot_short_beam",
	},
	{
		"action_shoot_long_beam",
	},
}
weapon_template.special_action_name = "action_push"

weapon_template.action_inspect_3p_screen_ui_validation = function (wielded_slot_id, item, current_action, current_action_name, player)
	return current_action_name == "action_inspect_3p"
end

weapon_template.action_inspect_3p_base_screen_ui_validation = function (wielded_slot_id, item, current_action, current_action_name, player)
	return current_action_name == "action_inspect"
end

return weapon_template
