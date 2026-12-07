-- chunkname: @scripts/settings/equipment/weapon_templates/melta_guns/settings_templates/melta_gun_spread_templates.lua

local spread_templates = {}
local overrides = {}

table.make_unique(spread_templates)
table.make_unique(overrides)

spread_templates.meltagun_p1_hip_spread = {
	still = {
		max_spread = {
			pitch = 0.35,
			yaw = 0.35,
		},
		decay = {
			from_shooting_grace_time = 0.1,
			shooting = {
				pitch = 1,
				yaw = 1,
			},
			idle = {
				pitch = 2.75,
				yaw = 2.75,
			},
		},
		continuous_spread = {
			min_pitch = 0.35,
			min_yaw = 0.35,
		},
		immediate_spread = {
			num_shots_clear_time = 0.01,
			damage_hit = {
				{
					pitch = 0.02,
					yaw = 0.02,
				},
			},
			shooting = {
				{
					pitch = 0.5,
					yaw = 0.5,
				},
				{
					pitch = 0.15,
					yaw = 0.15,
				},
				{
					pitch = 0.25,
					yaw = 0.25,
				},
				{
					pitch = 0.3,
					yaw = 0.3,
				},
				{
					pitch = 0.275,
					yaw = 0.275,
				},
				{
					pitch = 0.25,
					yaw = 0.25,
				},
				{
					pitch = 0.225,
					yaw = 0.225,
				},
				{
					pitch = 0.2,
					yaw = 0.2,
				},
			},
		},
	},
	moving = {
		inherits = {
			"meltagun_p1_hip_spread",
			"still",
		},
	},
	crouch_still = {
		inherits = {
			"meltagun_p1_hip_spread",
			"still",
		},
	},
	crouch_moving = {
		inherits = {
			"meltagun_p1_hip_spread",
			"still",
		},
	},
}

return {
	base_templates = spread_templates,
	overrides = overrides,
}
