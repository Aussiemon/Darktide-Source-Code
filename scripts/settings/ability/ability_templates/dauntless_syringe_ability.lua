-- chunkname: @scripts/settings/ability/ability_templates/dauntless_syringe_ability.lua

local ability_template = {}

ability_template.action_inputs = {
	aim_pressed = {
		buffer_time = 0,
		input_sequence = {
			{
				input_alias = "wielded_input_pressed",
				value = true,
			},
		},
	},
	aim_released = {
		buffer_time = 0,
		input_sequence = {
			{
				input_alias = "wielded_input_hold",
				value = false,
				time_window = math.huge,
			},
		},
	},
	block_cancel = {
		buffer_time = 0,
		input_sequence = {
			{
				hold_input_alias = "wielded_input_hold",
				input = "action_two_pressed",
				value = true,
			},
		},
	},
}
ability_template.action_input_hierarchy = {
	{
		input = "aim_pressed",
		transition = {
			{
				input = "aim_released",
				transition = "base",
			},
			{
				input = "block_cancel",
				transition = "base",
			},
		},
	},
}
ability_template.actions = {
	action_activate = {
		allowed_during_sprint = true,
		block_weapon_actions = false,
		consume_ability_usage_cost = false,
		kind = "dauntless_syringe",
		no_interruption_for_sprint = true,
		sprint_ready_up_time = 0,
		uninterruptible = true,
		total_time = math.huge,
	},
}
ability_template.allowed_during_sprint = true
ability_template.equipped_ability_effect_scripts = {
	"LungeEffects",
}

return ability_template
