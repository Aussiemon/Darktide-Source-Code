-- chunkname: @scripts/settings/equipment/weapon_templates/combat_abilities/dauntless_whip.lua

local AttackSettings = require("scripts/settings/damage/attack_settings")
local BaseTemplateSettings = require("scripts/settings/equipment/weapon_templates/base_template_settings")
local DamageProfileTemplates = require("scripts/settings/damage/damage_profile_templates")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local FootstepIntervalsTemplates = require("scripts/settings/equipment/footstep/footstep_intervals_templates")
local PlayerCharacterConstants = require("scripts/settings/player_character/player_character_constants")
local SmartTargetingTemplates = require("scripts/settings/equipment/smart_targeting_templates")
local TalentSettings = require("scripts/settings/talent/talent_settings")
local wield_inputs = PlayerCharacterConstants.wield_inputs
local attack_types = AttackSettings.attack_types
local damage_types = DamageSettings.damage_types
local talent_settings = TalentSettings.dauntless
local whip_talent_settings = talent_settings.abilities.whip
local weapon_template = {}
local WHIP_AIM_MIN_ACTION_TIME = 0.075
local WHIP_ACTION_TIME = 0.75
local WHIP_WAVE_TIME = 0.26
local MIN_CHARGE_TIME = 0.4
local MIN_WHIP_TIME = 0.36
local WHIP_HIT_TIME = 0
local ACTION_MOVEMENT_CURVE_AIM = {
	{
		modifier = 0.4,
		t = 0,
	},
	{
		modifier = 0.8,
		t = WHIP_AIM_MIN_ACTION_TIME / 2,
	},
	{
		modifier = 1,
		t = WHIP_AIM_MIN_ACTION_TIME,
	},
	start_modifier = 1,
}
local ACTION_MOVEMENT_CURVE_ATTACK = {
	{
		modifier = 0.4,
		t = 0,
	},
	{
		modifier = 0.8,
		t = MIN_WHIP_TIME,
	},
	{
		modifier = 1,
		t = WHIP_ACTION_TIME,
	},
	start_modifier = 1,
}
local FOCUSED_ATTACK_LEFT = {
	anim = "attack_whip_left_narrow",
	anim_3p = "attack_whip_left",
	damage_profile = DamageProfileTemplates.dauntless_whip_flay,
	power_level = whip_talent_settings.power_level,
	attack_type = attack_types.melee,
	damage_type = damage_types.dauntless_whip,
	shout_range = whip_talent_settings.total_distance,
	shout_dot = whip_talent_settings.narrow_dot,
	wave_time = WHIP_WAVE_TIME / 2,
	total_time = WHIP_ACTION_TIME,
}
local FOCUSED_ATTACK_RIGHT = {
	anim = "attack_whip_right_narrow",
	anim_3p = "attack_whip_right",
	damage_profile = DamageProfileTemplates.dauntless_whip_flay,
	power_level = whip_talent_settings.power_level,
	attack_type = attack_types.melee,
	damage_type = damage_types.dauntless_whip,
	shout_range = whip_talent_settings.total_distance,
	shout_dot = whip_talent_settings.narrow_dot,
	wave_time = WHIP_WAVE_TIME / 2,
	total_time = WHIP_ACTION_TIME,
}

local function can_use_ability_func(_, condition_func_params)
	local ability_extension = condition_func_params.ability_extension
	local ability_type = ability_extension:ability_type_by_ability_name("dauntless_whip")

	return ability_extension and ability_extension:can_use_ability(ability_type)
end

weapon_template.action_inputs = {
	wield = {
		clear_input_queue = true,
		input_sequence = {
			{
				inputs = wield_inputs,
			},
		},
		buffer_time = WHIP_WAVE_TIME,
	},
	unwield_to_previous = {
		buffer_time = 0,
		input_sequence = nil,
	},
	ability_pressed = {
		buffer_time = 0.4,
		input_sequence = {
			{
				input_alias = "wielded_input_hold",
				value = true,
				time_window = math.huge,
			},
		},
	},
	ability_released = {
		buffer_time = 0.1,
		input_sequence = {
			{
				input_alias = "wielded_input_hold",
				value = false,
				time_window = math.huge,
			},
		},
	},
	cancel = {
		buffer_time = 0.1,
		input_sequence = {
			{
				hold_input_alias = "wielded_input_hold",
				input = "action_two_pressed",
				value = true,
			},
		},
	},
}

table.add_missing(weapon_template.action_inputs, BaseTemplateSettings.action_inputs)

weapon_template.action_input_hierarchy = {
	{
		input = "ability_pressed",
		transition = "base",
	},
	{
		input = "ability_released",
		transition = "base",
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
}
weapon_template.actions = {
	action_wield = {
		anim_event = "equip",
		kind = "wield",
		total_time = 0.1,
		uninterruptible = true,
		conditional_state_to_action_input = {
			action_end = {
				input_name = "ability_pressed",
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
			ability_pressed = {
				action_name = "action_aim_left",
			},
			wield = {
				action_name = "action_unwield",
			},
			unwield_to_previous = {
				action_name = "action_unwield_to_previous",
			},
			cancel = {
				action_name = "action_aim_cancel",
			},
		},
	},
	action_unwield_to_previous = {
		allowed_during_sprint = true,
		kind = "unwield_to_previous",
		start_input = "unwield_to_previous",
		total_time = 0,
		uninterruptible = true,
		allowed_chain_actions = {},
	},
	action_aim_left = {
		abort_sprint = true,
		allowed_during_lunge = true,
		allowed_during_sprint = true,
		hold_combo = true,
		kind = "dummy",
		prevent_sprint = true,
		shout_ready_up_time = 0,
		sprint_ready_up_time = 0,
		start_input = nil,
		stop_input = "cancel",
		uninterruptible = true,
		minimum_hold_time = WHIP_AIM_MIN_ACTION_TIME,
		action_movement_curve = ACTION_MOVEMENT_CURVE_AIM,
		action_condition_func = can_use_ability_func,
		total_time = math.huge,
		conditional_state_to_action_input = {
			auto_chain = {
				input_name = "ability_pressed",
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
			ability_pressed = {
				{
					action_name = "action_whip_left",
					chain_time = MIN_CHARGE_TIME,
				},
				{
					action_name = "action_unwield_to_previous",
					chain_time = MIN_CHARGE_TIME,
				},
			},
			wield = {
				action_name = "action_unwield",
			},
			unwield_to_previous = {
				action_name = "action_unwield_to_previous",
			},
			cancel = {
				action_name = "action_aim_cancel",
			},
		},
	},
	action_aim_right = {
		abort_sprint = true,
		allowed_during_lunge = true,
		allowed_during_sprint = true,
		hold_combo = true,
		kind = "dummy",
		prevent_sprint = true,
		shout_ready_up_time = 0,
		sprint_ready_up_time = 0,
		start_input = nil,
		stop_input = "cancel",
		uninterruptible = true,
		minimum_hold_time = WHIP_AIM_MIN_ACTION_TIME,
		action_movement_curve = ACTION_MOVEMENT_CURVE_AIM,
		action_condition_func = can_use_ability_func,
		total_time = math.huge,
		conditional_state_to_action_input = {
			auto_chain = {
				input_name = "ability_pressed",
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
			ability_pressed = {
				{
					action_name = "action_whip_right",
					chain_time = MIN_CHARGE_TIME,
				},
				{
					action_name = "action_unwield_to_previous",
					chain_time = MIN_CHARGE_TIME,
				},
			},
			wield = {
				action_name = "action_unwield",
			},
			unwield_to_previous = {
				action_name = "action_unwield_to_previous",
			},
			cancel = {
				action_name = "action_aim_cancel",
			},
		},
	},
	action_whip_left = {
		allowed_during_lunge = true,
		allowed_during_sprint = true,
		ally_hit_by_shout_buff_template = "dauntless_ally_hit_by_whip",
		ally_hit_reaction_anim_event = "shake_light",
		ally_hit_reaction_anim_event_3p = "hit_stun",
		anim = "attack_whip_left",
		anim_3p = "attack_whip_left",
		attack_direction = "left",
		consume_ability_usage_cost = true,
		consume_usage_cost_at_start = true,
		focused_attacks_buff_template = "bleed",
		holy_buff_template = "holy",
		impact_vfx_on_allies = "content/fx/particles/weapons/whip/whip_holy_impact_effect_allies",
		impact_vfx_on_enemies = "content/fx/particles/weapons/whip/whip_impact_effect",
		increase_combo = true,
		kind = "dauntless_whip",
		prevent_sprint = true,
		rending_buff_template = "rending_debuff",
		shocked_buff_template = "dauntless_whip_electrocution",
		shocked_buff_template_upgraded = "dauntless_whip_electrocution_upgraded",
		shout_direction = "forward",
		sprint_ready_up_time = 0,
		target_allies = true,
		target_enemies = true,
		uninterruptible = true,
		total_time = WHIP_ACTION_TIME,
		wave_time = WHIP_WAVE_TIME,
		action_movement_curve = ACTION_MOVEMENT_CURVE_ATTACK,
		action_condition_func = can_use_ability_func,
		damage_profile = DamageProfileTemplates.dauntless_whip,
		damage_type = damage_types.dauntless_whip,
		attack_type = attack_types.melee,
		power_level = whip_talent_settings.power_level,
		focused_attack = FOCUSED_ATTACK_LEFT,
		shout_range = whip_talent_settings.total_distance,
		shout_dot = whip_talent_settings.dot,
		shout_time = WHIP_HIT_TIME,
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
			ability_pressed = {
				{
					action_name = "action_aim_right",
					chain_time = MIN_WHIP_TIME,
				},
				{
					action_name = "action_unwield_to_previous",
					chain_time = MIN_WHIP_TIME,
				},
			},
			wield = {
				action_name = "action_unwield",
			},
			unwield_to_previous = {
				action_name = "action_unwield_to_previous",
			},
			cancel = {
				action_name = "action_aim_cancel",
			},
		},
	},
	action_whip_right = {
		allowed_during_lunge = true,
		allowed_during_sprint = true,
		ally_hit_by_shout_buff_template = "dauntless_ally_hit_by_whip",
		ally_hit_reaction_anim_event = "shake_light",
		ally_hit_reaction_anim_event_3p = "hit_stun",
		anim = "attack_whip_right",
		anim_3p = "attack_whip_right",
		attack_direction = "right",
		consume_ability_usage_cost = true,
		consume_usage_cost_at_start = true,
		focused_attacks_buff_template = "bleed",
		holy_buff_template = "holy",
		impact_vfx_on_allies = "content/fx/particles/weapons/whip/whip_holy_impact_effect_allies",
		impact_vfx_on_enemies = "content/fx/particles/weapons/whip/whip_impact_effect",
		increase_combo = true,
		kind = "dauntless_whip",
		prevent_sprint = true,
		rending_buff_template = "rending_debuff",
		shocked_buff_template = "dauntless_whip_electrocution",
		shocked_buff_template_upgraded = "dauntless_whip_electrocution_upgraded",
		shout_direction = "forward",
		sprint_ready_up_time = 0,
		target_allies = true,
		target_enemies = true,
		uninterruptible = true,
		total_time = WHIP_ACTION_TIME,
		wave_time = WHIP_WAVE_TIME,
		action_movement_curve = ACTION_MOVEMENT_CURVE_ATTACK,
		action_condition_func = can_use_ability_func,
		damage_profile = DamageProfileTemplates.dauntless_whip,
		damage_type = damage_types.dauntless_whip,
		attack_type = attack_types.melee,
		power_level = whip_talent_settings.power_level,
		focused_attack = FOCUSED_ATTACK_RIGHT,
		shout_range = whip_talent_settings.total_distance,
		shout_dot = whip_talent_settings.dot,
		shout_time = WHIP_HIT_TIME,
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
			ability_pressed = {
				{
					action_name = "action_aim_left",
					chain_time = MIN_WHIP_TIME,
				},
				{
					action_name = "action_unwield_to_previous",
					chain_time = MIN_WHIP_TIME,
				},
			},
			wield = {
				action_name = "action_unwield",
			},
			unwield_to_previous = {
				action_name = "action_unwield_to_previous",
			},
			cancel = {
				action_name = "action_aim_cancel",
			},
		},
	},
	action_aim_cancel = {
		allowed_during_sprint = true,
		anim_event = nil,
		anim_time_scale = 1,
		kind = "dummy",
		skip_ability_chain_action_check = true,
		start_input = nil,
		total_time = 0.22,
		uninterruptible = true,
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
weapon_template.anim_state_machine_3p = "content/characters/player/human/third_person/animations/neural_whip"
weapon_template.anim_state_machine_1p = "content/characters/player/human/first_person/animations/neural_whip"
weapon_template.smart_targeting_template = SmartTargetingTemplates.default_melee
weapon_template.can_use_while_vaulting = true
weapon_template.spread_template = "no_spread"
weapon_template.ammo_template = "no_ammo"
weapon_template.hud_configuration = {
	uses_ammunition = false,
	uses_overheat = false,
}
weapon_template.sprint_ready_up_time = 0.1
weapon_template.max_first_person_anim_movement_speed = 5.8
weapon_template.crosshair = {
	crosshair_type = "dot",
}
weapon_template.hit_marker_type = "center"
weapon_template.fx_sources = {}
weapon_template.wieldable_slot_scripts = {
	"DauntlessWhipEffects",
}
weapon_template.conditional_state_to_action_input = {
	{
		conditional_state = "no_running_action",
		input_name = "unwield_to_previous",
	},
}
weapon_template.dodge_template = "default"
weapon_template.sprint_template = "default"
weapon_template.stamina_template = "default"
weapon_template.toughness_template = "default"
weapon_template.footstep_intervals = FootstepIntervalsTemplates.default

weapon_template.action_inspect_3p_screen_ui_validation = function (wielded_slot_id, item, current_action, current_action_name, player)
	return current_action_name == "action_inspect_3p"
end

weapon_template.action_inspect_3p_base_screen_ui_validation = function (wielded_slot_id, item, current_action, current_action_name, player)
	return current_action_name == "action_inspect"
end

weapon_template.hide_slot = true
weapon_template.not_scroll_wieldable = true

return weapon_template
