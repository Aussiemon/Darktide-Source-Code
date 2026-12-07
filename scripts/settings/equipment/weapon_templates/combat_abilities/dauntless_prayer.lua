-- chunkname: @scripts/settings/equipment/weapon_templates/combat_abilities/dauntless_prayer.lua

local BaseTemplateSettings = require("scripts/settings/equipment/weapon_templates/base_template_settings")
local FootstepIntervalsTemplates = require("scripts/settings/equipment/footstep/footstep_intervals_templates")
local SmartTargetingTemplates = require("scripts/settings/equipment/smart_targeting_templates")
local weapon_template = {}

weapon_template.action_inputs = {
	channel = {
		buffer_time = 0.5,
		input_sequence = {
			{
				input_alias = "wielded_input_pressed",
				value = true,
			},
		},
	},
	wield_previous = {
		buffer_time = 1,
		clear_input_queue = true,
		input_sequence = nil,
	},
}

table.add_missing(weapon_template.action_inputs, BaseTemplateSettings.action_inputs)

weapon_template.action_input_hierarchy = {
	{
		input = "wield",
		transition = "stay",
	},
	{
		input = "wield_previous",
		transition = "stay",
	},
	{
		input = "channel",
		transition = {
			{
				input = "wield_previous",
				transition = "base",
			},
			{
				input = "wield",
				transition = "base",
			},
		},
	},
}
weapon_template.actions = {
	action_wield = {
		abort_sprint = true,
		allowed_during_sprint = true,
		anim_event = "equip_relic",
		kind = "wield",
		sprint_requires_press_to_interrupt = true,
		total_time = 0,
		uninterruptible = true,
		allowed_chain_actions = {
			channel = {
				action_name = "action_pray",
			},
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "channel",
			},
		},
	},
	action_pray = {
		abort_sprint = false,
		allowed_during_sprint = true,
		anim = "ability_shout",
		block_weapon_actions = false,
		consume_ability_usage_cost = true,
		consume_usage_cost_at_start = true,
		has_husk_sound = true,
		kind = "dauntless_prayer",
		prevent_sprint = false,
		sprint_ready_up_time = 0,
		start_input = "ability_pressed",
		total_time = 1,
		uninterruptible = true,
		vo_tag = "ability_shield_a",
		vfx = {
			"content/fx/particles/abilities/dauntless/dauntless_prayer_pulse",
		},
		buffs = {
			buff_to_add_to_allies = "dauntless_prayer",
			buff_to_add_to_self = "dauntless_prayer",
			empowering_prayer_buff = "dauntless_empowering_prayer",
			prayer_healing_buff = "dauntless_ability_prayer_healing",
			prayer_holy_buff = "dauntless_prayer_holy",
		},
		allowed_chain_actions = {
			wield_previous = {
				action_name = "action_unwield_to_previous",
				chain_time = 0.5,
			},
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "wield_previous",
			},
		},
	},
	action_unwield_to_previous = {
		allowed_during_sprint = true,
		kind = "unwield_to_previous",
		start_input = "wield_previous",
		total_time = 0,
		uninterruptible = true,
		allowed_chain_actions = {},
	},
}

table.add_missing(weapon_template.actions, BaseTemplateSettings.actions)

weapon_template.keywords = {}
weapon_template.conditional_state_to_action_input = {
	{
		conditional_state = "combat_ability_charges_left",
		input_name = "channel",
	},
	{
		conditional_state = "no_combat_ability_charges_left",
		input_name = "wield_previous",
	},
	{
		conditional_state = "no_running_action",
		input_name = "wield_previous",
	},
}
weapon_template.anim_state_machine_3p = "content/characters/player/human/third_person/animations/pocketables"
weapon_template.anim_state_machine_1p = "content/characters/player/human/first_person/animations/prayer_beads"
weapon_template.smart_targeting_template = SmartTargetingTemplates.default_melee
weapon_template.can_use_while_vaulting = false
weapon_template.spread_template = "no_spread"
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
weapon_template.fx_sources = {
	_emit = "fx_emit",
}
weapon_template.not_scroll_wieldable = true
weapon_template.dodge_template = "default"
weapon_template.sprint_template = "default"
weapon_template.stamina_template = "default"
weapon_template.toughness_template = "default"
weapon_template.footstep_intervals = FootstepIntervalsTemplates.default

return weapon_template
