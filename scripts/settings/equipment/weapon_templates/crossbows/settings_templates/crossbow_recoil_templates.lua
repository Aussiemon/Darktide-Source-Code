-- chunkname: @scripts/settings/equipment/weapon_templates/crossbows/settings_templates/crossbow_recoil_templates.lua

local RecoilTemplate = require("scripts/utilities/recoil_template")
local AIM_ASSIST_MULTIPLIER_FUNCTIONS = RecoilTemplate.AIM_ASSIST_MULTIPLIER_FUNCTIONS
local recoil_templates = {}
local overrides = {}

table.make_unique(recoil_templates)
table.make_unique(overrides)

recoil_templates.default_crossbow_hip = {
	still = {
		camera_recoil_percentage = 0.7,
		decay_grace = 0.12,
		rise_duration = 0.075,
		rise = {
			1.3,
			1.4,
			1.5,
			1.4,
			1.3,
		},
		decay = {
			idle = 1,
			shooting = 0.1,
		},
		offset = {
			{
				pitch = 0.055,
				yaw = 0.01,
			},
		},
		offset_random_range = {
			{
				pitch = 0.035,
				yaw = 0.0075,
			},
		},
		offset_limit = {
			pitch = 1.7,
			yaw = 1.7,
		},
		new_influence_percent = {
			lerp_basic = 0.5,
			lerp_perfect = 0.25,
		},
		aim_assist = {
			multiplier_function = AIM_ASSIST_MULTIPLIER_FUNCTIONS.unmodified_inverted_unsteadiness,
		},
		visual_recoil_settings = {
			intensity = 4,
			lerp_scalar = 0.5,
			yaw_intensity = 4,
		},
	},
	moving = {
		inherits = {
			"default_crossbow_hip",
			"still",
		},
		new_influence_percent = {
			lerp_basic = 0.6,
			lerp_perfect = 0.4,
		},
	},
	crouch_still = {
		inherits = {
			"default_crossbow_hip",
			"still",
		},
		new_influence_percent = {
			lerp_basic = 0.25,
			lerp_perfect = 0.15,
		},
	},
	crouch_moving = {
		inherits = {
			"default_crossbow_hip",
			"still",
		},
		new_influence_percent = {
			lerp_basic = 0.4,
			lerp_perfect = 0.2,
		},
	},
}
recoil_templates.default_crossbow_ads = {
	still = {
		camera_recoil_percentage = 0.2,
		decay_grace = 0.015,
		new_influence_percent = 0.27,
		rise_duration = 0.065,
		rise = {
			1.3,
			1.3,
			1.4,
		},
		decay = {
			idle = 2.5,
			shooting = 2.15,
		},
		offset = {
			{
				pitch = 0.035,
				yaw = 0.005,
			},
		},
		offset_random_range = {
			{
				pitch = 0.035,
				yaw = 0.004,
			},
		},
		offset_limit = {
			pitch = 1.25,
			yaw = 0.15,
		},
		visual_recoil_settings = {
			intensity = 2.8,
			lerp_scalar = 0.8,
			yaw_intensity = 2.1,
		},
	},
	moving = {
		inherits = {
			"default_crossbow_ads",
			"still",
		},
		new_influence_percent = {
			lerp_basic = 0.5,
			lerp_perfect = 0.3,
		},
	},
	crouch_still = {
		inherits = {
			"default_crossbow_ads",
			"still",
		},
		new_influence_percent = {
			lerp_basic = 0.4,
			lerp_perfect = 0.2,
		},
	},
	crouch_moving = {
		inherits = {
			"default_crossbow_ads",
			"still",
		},
		new_influence_percent = {
			lerp_basic = 0.4,
			lerp_perfect = 0.2,
		},
	},
}

return {
	base_templates = recoil_templates,
	overrides = overrides,
}
