-- chunkname: @scripts/settings/equipment/weapon_templates/melta_guns/settings_templates/melta_gun_recoil_templates.lua

local recoil_templates = {}
local overrides = {}

table.make_unique(recoil_templates)
table.make_unique(overrides)

recoil_templates.melta_gun_hip_recoil = {
	still = {
		camera_recoil_percentage = 0.75,
		new_influence_percent = 0.25,
		rise_duration = 0.025,
		rise = {
			0.25,
			0.15,
			0.05,
		},
		decay = {
			idle = 1.5,
			shooting = 0.05,
		},
		offset = {},
		offset_random_range = {},
		offset_limit = {
			pitch = 0.375,
			yaw = 0.275,
		},
		visual_recoil_settings = {
			intensity = 0,
			lerp_scalar = 1,
		},
	},
	moving = {
		inherits = {
			"melta_gun_hip_recoil",
			"still",
		},
	},
	crouch_still = {
		inherits = {
			"melta_gun_hip_recoil",
			"still",
		},
	},
	crouch_moving = {
		inherits = {
			"melta_gun_hip_recoil",
			"still",
		},
	},
}
recoil_templates.default_melta_rifle_primary = {
	still = {
		camera_recoil_percentage = 0.75,
		new_influence_percent = 0.25,
		rise_duration = 0.11,
		rise = {
			0.01,
		},
		decay = {
			idle = 1.5,
			shooting = 0.1,
		},
		offset_range = {
			{
				pitch = {
					0.25,
					0.3,
				},
				yaw = {
					-0.025,
					0.025,
				},
			},
		},
		offset = {
			{
				pitch = 0.1,
				yaw = 0.1,
			},
			{
				pitch = 0.07,
				yaw = 0.1,
			},
			{
				pitch = 0.05,
				yaw = 0.1,
			},
			{
				pitch = 0.015,
				yaw = 0,
			},
		},
		offset_random_range = {
			{
				pitch = 0.025,
				yaw = 0.04,
			},
			{
				pitch = 0.025,
				yaw = 0.05,
			},
			{
				pitch = 0.025,
				yaw = 0.065,
			},
		},
		offset_limit = {
			pitch = 0.175,
			yaw = 0.175,
		},
		visual_recoil_settings = {
			intensity = 0,
			lerp_scalar = 1,
		},
	},
	moving = {
		inherits = {
			"default_melta_rifle_primary",
			"still",
		},
	},
	crouch_still = {
		inherits = {
			"default_melta_rifle_primary",
			"still",
		},
	},
	crouch_moving = {
		inherits = {
			"default_melta_rifle_primary",
			"still",
		},
	},
}

local PITCH = 0.00725
local PITCH_RANGE = 0.00725
local YAW = 0.01
local YAW_RANGE = 0.01

local function _target_yaw(num_shot)
	return math.sign(math.sin(num_shot * 0.1))
end

for num_shot = 1, 150 do
	local yaw_offset = YAW * _target_yaw(num_shot)

	table.insert(recoil_templates.melta_gun_hip_recoil.still.offset, {
		pitch = PITCH,
		yaw = yaw_offset,
	})
	table.insert(recoil_templates.melta_gun_hip_recoil.still.offset_random_range, {
		pitch = PITCH_RANGE,
		yaw = YAW_RANGE,
	})
	table.insert(recoil_templates.default_melta_rifle_primary.still.offset, {
		pitch = PITCH,
		yaw = yaw_offset,
	})
	table.insert(recoil_templates.default_melta_rifle_primary.still.offset_random_range, {
		pitch = PITCH_RANGE,
		yaw = YAW_RANGE,
	})
end

return {
	base_templates = recoil_templates,
	overrides = overrides,
}
