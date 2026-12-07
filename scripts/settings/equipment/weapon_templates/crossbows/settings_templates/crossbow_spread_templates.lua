-- chunkname: @scripts/settings/equipment/weapon_templates/crossbows/settings_templates/crossbow_spread_templates.lua

local spread_templates = {}
local overrides = {}

table.make_unique(spread_templates)
table.make_unique(overrides)

spread_templates.crossbow_p1_m1_spread_assault = {
	still = {
		randomized_spread = {
			first_shot_min_ratio = 0.125,
			first_shot_random_ratio = 0.125,
			max_pitch_delta = 1,
			max_yaw_delta = 1,
			min_ratio = 0.1,
			random_ratio = 0.25,
		},
		max_spread = {
			pitch = {
				lerp_basic = 4.5,
				lerp_perfect = 3.5,
			},
			yaw = {
				lerp_basic = 4.5,
				lerp_perfect = 3.5,
			},
		},
		decay = {
			from_shooting_grace_time = 0.25,
			shooting = {
				pitch = 0.325,
				yaw = 0.325,
			},
			idle = {
				pitch = 1,
				yaw = 1,
			},
		},
		continuous_spread = {
			min_pitch = {
				lerp_basic = 1.1,
				lerp_perfect = 0.75,
			},
			min_yaw = {
				lerp_basic = 1.1,
				lerp_perfect = 0.75,
			},
		},
		immediate_spread = {
			num_shots_clear_time = 0.25,
			damage_hit = {
				{
					pitch = {
						lerp_basic = 0.4,
						lerp_perfect = 0.1,
					},
					yaw = {
						lerp_basic = 0.4,
						lerp_perfect = 0.1,
					},
				},
			},
			shooting = {
				{
					pitch = {
						lerp_basic = 4,
						lerp_perfect = 3.75,
					},
					yaw = {
						lerp_basic = 4.5,
						lerp_perfect = 4,
					},
				},
			},
		},
	},
	moving = {
		inherits = {
			"crossbow_p1_m1_spread_assault",
			"still",
		},
		continuous_spread = {
			min_pitch = {
				lerp_basic = 1.1,
				lerp_perfect = 1,
			},
			min_yaw = {
				lerp_basic = 1.1,
				lerp_perfect = 1,
			},
		},
	},
	crouch_still = {
		inherits = {
			"crossbow_p1_m1_spread_assault",
			"still",
		},
		continuous_spread = {
			min_pitch = {
				lerp_basic = 1.1,
				lerp_perfect = 0.1,
			},
			min_yaw = {
				lerp_basic = 1.1,
				lerp_perfect = 0.1,
			},
		},
	},
	crouch_moving = {
		inherits = {
			"crossbow_p1_m1_spread_assault",
			"still",
		},
		continuous_spread = {
			min_pitch = {
				lerp_basic = 1,
				lerp_perfect = 1,
			},
			min_yaw = {
				lerp_basic = 1,
				lerp_perfect = 1,
			},
		},
	},
}
spread_templates.crossbow_p1_m1_spread_killshot = {
	still = {
		max_spread = {
			pitch = 2.5,
			yaw = 2.5,
		},
		decay = {
			crouch_transition_grace_time = 0.1,
			enter_alternate_fire_grace_time = 0.1,
			from_shooting_grace_time = 0.15,
			shooting = {
				pitch = 0.35,
				yaw = 0.35,
			},
			idle = {
				pitch = 1.5,
				yaw = 1.5,
			},
			player_event = {
				pitch = 4,
				yaw = 4,
			},
		},
		continuous_spread = {
			min_pitch = 0.4,
			min_yaw = 0.4,
		},
		immediate_spread = {
			num_shots_clear_time = 0.6,
			alternate_fire_start = {
				{
					pitch = 0,
					yaw = 0,
				},
			},
			crouching_transition = {
				{
					pitch = 0,
					yaw = 0,
				},
			},
			damage_hit = {
				{
					pitch = 0,
					yaw = 0,
				},
			},
			shooting = {
				{
					pitch = 0.75,
					yaw = 0.75,
				},
			},
		},
		visual_spread_settings = {
			horizontal_speed = 1,
			intensity = 0.4,
			rotation_speed = 0.5,
			speed_change_frequency = 1,
			speed_variance_max = 1.25,
			speed_variance_min = 0.75,
		},
	},
	moving = {
		inherits = {
			"crossbow_p1_m1_spread_killshot",
			"still",
		},
		continuous_spread = {
			min_pitch = 0.4,
			min_yaw = 0.4,
		},
		decay = {
			crouch_transition_grace_time = 0.5,
			enter_alternate_fire_grace_time = 0.5,
			from_shooting_grace_time = 0.15,
			shooting = {
				pitch = 0.5,
				yaw = 0.5,
			},
			idle = {
				pitch = 1.5,
				yaw = 1.5,
			},
			player_event = {
				pitch = 3,
				yaw = 3,
			},
		},
		visual_spread_settings = {
			horizontal_speed = 2,
			intensity = 0.5,
			rotation_speed = 0.5,
			speed_change_frequency = 1,
			speed_variance_max = 1.25,
			speed_variance_min = 0.75,
		},
	},
	crouch_still = {
		inherits = {
			"crossbow_p1_m1_spread_killshot",
			"still",
		},
		continuous_spread = {
			min_pitch = 0,
			min_yaw = 0,
		},
		decay = {
			from_shooting_grace_time = 0.15,
			shooting = {
				pitch = 0.5,
				yaw = 0.5,
			},
			idle = {
				pitch = 1.75,
				yaw = 1.75,
			},
		},
	},
	crouch_moving = {
		continuous_spread = {
			min_pitch = 0,
			min_yaw = 0,
		},
		inherits = {
			"crossbow_p1_m1_spread_killshot",
			"still",
		},
	},
}

return {
	base_templates = spread_templates,
	overrides = overrides,
}
