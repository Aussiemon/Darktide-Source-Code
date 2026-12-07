-- chunkname: @scripts/settings/equipment/weapon_templates/melta_guns/settings_templates/melta_gun_suppression_templates.lua

local suppression_templates = {}
local overrides = {}

table.make_unique(suppression_templates)
table.make_unique(overrides)

suppression_templates.meltagun_p1_m1_suppression = {
	still = {
		decay_time = 0.25,
		delay = 1,
		immediate_spread = {
			{
				pitch = 0.25,
				yaw = 0.25,
			},
		},
	},
	moving = {
		inherits = {
			"meltagun_p1_m1_suppression",
			"still",
		},
	},
	crouch_still = {
		inherits = {
			"meltagun_p1_m1_suppression",
			"still",
		},
	},
	crouch_moving = {
		inherits = {
			"meltagun_p1_m1_suppression",
			"still",
		},
	},
}

return {
	base_templates = suppression_templates,
	overrides = overrides,
}
