-- chunkname: @scripts/settings/breed/breed_actions/chaos/chaos_poxwalker_spewer_actions.lua

local BreedShootTemplates = require("scripts/settings/breed/breed_shoot_templates")
local ChaosPoxwalkerSpewerSettings = require("scripts/settings/specials/chaos_poxwalker_spewer_settings")
local DamageProfileTemplates = require("scripts/settings/damage/damage_profile_templates")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local ExplosionTemplates = require("scripts/settings/damage/explosion_templates")
local HitZone = require("scripts/utilities/attack/hit_zone")
local LiquidAreaTemplates = require("scripts/settings/liquid_area/liquid_area_templates")
local UtilityConsiderations = require("scripts/extension_systems/behavior/utility_considerations")
local damage_types = DamageSettings.damage_types
local hit_zone_names = HitZone.hit_zone_names
local START_MOVE_ANIM_EVENTS = {
	bwd = "move_start_bwd",
	fwd = "move_start_fwd",
	left = "move_start_left",
	right = "move_start_right",
}
local START_MOVE_ANIM_DATA = {
	move_start_bwd = {
		sign = -1,
		rad = math.pi,
	},
	move_start_left = {
		sign = 1,
		rad = math.pi / 2,
	},
	move_start_right = {
		sign = -1,
		rad = math.pi / 2,
	},
}
local START_MOVE_ROTATION_TIMINGS = {
	move_start_bwd = 0,
	move_start_left = 0,
	move_start_right = 0,
}
local START_ROTATION_DURATIONS = {
	move_start_bwd = 1.6666666666666667,
	move_start_left = 1.6666666666666667,
	move_start_right = 1.6666666666666667,
}
local START_MOVE_EVENT_ANIM_SPEED_DURATIONS = {
	move_start_bwd = 3.7,
	move_start_fwd = 3.3333333333333335,
	move_start_left = 3.3666666666666667,
	move_start_right = 4.766666666666667,
}
local action_data = {
	name = "chaos_poxwalker_spewer",
	idle = {
		rotate_towards_target = true,
		vo_event = "passive_idle",
		anim_events = {
			"idle",
		},
	},
	death = {
		instant_ragdoll_chance = 0.5,
		death_animations = {
			[hit_zone_names.head] = {
				"death_shot_head_front",
				"death_shot_head_fwd",
				"death_shot_head_left",
				"death_shot_head_right",
				"death_shot_head_bwd",
				"death_decapitate_3",
			},
			[hit_zone_names.torso] = {
				"death_stab_chest_front",
				"death_stab_chest_back",
				"death_slash_left",
				"death_slash_right",
				"death_strike_chest_front",
				"death_strike_chest_back",
				"death_strike_chest_left",
				"death_strike_chest_right",
			},
			[hit_zone_names.upper_left_arm] = {
				"death_arm_left",
				"death_arm_left_2",
				"death_arm_left_3",
			},
			[hit_zone_names.lower_left_arm] = {
				"death_arm_left",
				"death_arm_left_2",
				"death_arm_left_3",
			},
			[hit_zone_names.upper_right_arm] = {
				"death_arm_right",
				"death_arm_right_2",
				"death_arm_right_3",
			},
			[hit_zone_names.lower_right_arm] = {
				"death_arm_right",
				"death_arm_right_2",
				"death_arm_right_3",
			},
			[hit_zone_names.upper_left_leg] = {
				"death_leg_left",
			},
			[hit_zone_names.lower_left_leg] = {
				"death_leg_left",
			},
			[hit_zone_names.upper_right_leg] = {
				"death_leg_right",
			},
			[hit_zone_names.lower_right_leg] = {
				"death_leg_right",
			},
		},
		ragdoll_timings = {
			death_arm_left = 3.033333333333333,
			death_arm_left_2 = 4,
			death_arm_left_3 = 3.9,
			death_arm_right = 5.1,
			death_arm_right_2 = 4.233333333333333,
			death_arm_right_3 = 2.566666666666667,
			death_decapitate_3 = 1.4,
			death_leg_left = 3.066666666666667,
			death_leg_right = 4.5,
			death_shot_head_bwd = 3.3333333333333335,
			death_shot_head_front = 1.4666666666666666,
			death_shot_head_fwd = 2.3666666666666667,
			death_shot_head_left = 2.1,
			death_shot_head_right = 4.566666666666666,
			death_slash_left = 3.2666666666666666,
			death_slash_right = 2.6666666666666665,
			death_stab_chest_back = 2.5,
			death_stab_chest_front = 3.6333333333333333,
			death_strike_chest_back = 3.1666666666666665,
			death_strike_chest_front = 1.6666666666666667,
			death_strike_chest_left = 3.2,
			death_strike_chest_right = 1.2666666666666666,
		},
	},
	combat_idle = {
		rotate_towards_target = true,
		utility_weight = 2,
		vo_event = "melee_idle",
		considerations = UtilityConsiderations.melee_combat_idle,
		anim_events = {
			"idle",
		},
	},
	climb = {
		rotation_duration = 0.1,
		stagger_immune = true,
		anim_timings = {
			jump_down_fence_land_1m = 0.13333333333333333,
			jump_down_land = 6.166666666666667,
			jump_down_land_1m = 1.1666666666666667,
			jump_down_land_3m = 1.3333333333333333,
			jump_up_1m = 1.6666666666666667,
			jump_up_3m = 4,
			jump_up_5m = 5,
			jump_up_fence_1m = 0.4666666666666667,
			jump_up_fence_3m = 1.4,
			jump_up_fence_5m = 1.2,
		},
		ending_move_states = {
			jump_down_fence_land_1m = "jumping",
			jump_down_land = "jumping",
			jump_down_land_1m = "jumping",
			jump_down_land_3m = "jumping",
			jump_down_land_5m = "jumping",
			jump_up_1m = "jumping",
			jump_up_3m = "jumping",
			jump_up_5m = "jumping",
		},
		blend_timings = {
			jump_down = 0.2,
			jump_down_1m = 0.2,
			jump_down_2 = 0,
			jump_down_fence_land_1m = 0,
			jump_down_land = 0,
			jump_down_land_1m = 0,
			jump_down_land_3m = 0,
			jump_up_1m = 0,
			jump_up_3m = 0,
			jump_up_5m = 0,
			jump_up_fence_1m = 0.2,
			jump_up_fence_3m = 0.1,
			jump_up_fence_5m = 0.1,
		},
	},
	disable = {
		disable_anims = {
			pounced = {
				fwd = {
					"dog_leap_pinned",
				},
				bwd = {
					"dog_leap_pinned",
				},
				left = {
					"dog_leap_pinned",
				},
				right = {
					"dog_leap_pinned",
				},
			},
		},
		stand_anim = {
			duration = 4,
			name = "dog_leap_pinned_stand",
		},
	},
	jump_across = {
		rotation_duration = 0.1,
		stagger_immune = true,
		anim_timings = {
			jump_over_gap_4m = 1.2333333333333334,
			jump_over_gap_4m_2 = 1.4,
		},
		ending_move_states = {
			jump_over_gap_4m = "jumping",
			jump_over_gap_4m_2 = "jumping",
		},
	},
	assault_follow = {
		controlled_stagger = true,
		controlled_stagger_ignored_combat_range = "melee",
		controlled_stagger_min_speed = 2,
		enter_walk_distance = 4,
		follow_vo_interval_t = 2,
		force_move_anim_event = "move_fwd",
		idle_anim_events = "idle",
		ignore_running_stagger_combat_range_lock = true,
		is_assaulting = true,
		leave_walk_distance = 7,
		move_speed = 6.2,
		rotation_speed = 5,
		run_anim_event = "move_fwd",
		use_animation_running_stagger_speed = true,
		utility_weight = 1,
		vo_event = "assault",
		walk_anim_event = "walk_fwd",
		considerations = UtilityConsiderations.melee_follow,
		running_stagger_anim_left = {
			"run_stagger_1",
			"run_stagger_2",
			"run_stagger_3",
		},
		running_stagger_anim_right = {
			"run_stagger_1",
			"run_stagger_2",
			"run_stagger_3",
		},
		running_stagger_duration = {
			run_stagger_1 = 1.3666666666666667,
			run_stagger_2 = 1.4333333333333333,
			run_stagger_3 = 1.4333333333333333,
		},
	},
	vomit = {
		aim_lock_duration = 0.4,
		aoe_bot_threat_duration = 1.5,
		aoe_bot_threat_timing = 0.05,
		collision_filter = "filter_minion_shooting_no_friendly_fire",
		effect_template_name = "chaos_poxwalker_spewer_vomit",
		from_node = "j_head",
		ground_normal_rotation = true,
		hit_frequency = 0.2,
		moving_anim_event = "vomit",
		moving_windup_speed = 3.5,
		on_hit_buff = "poxwalker_spewer_puked_on",
		rotation_speed = 5,
		spew_duration = 2.2,
		still_anim_event = "vomit_still",
		still_vomit_distance = 3,
		vo_event = "start_shooting",
		vomit_cooldown = 15,
		windup_duration = 1,
		cone = ChaosPoxwalkerSpewerSettings.cone,
		shoot_template = BreedShootTemplates.chaos_beast_of_nurgle_default,
		attack_intensities = {
			elite_ranged = 50,
			ranged = 50,
		},
		stagger_type_reduction = {
			killshot = 20,
			ranged = 20,
		},
		aoe_bot_threat_size = Vector3Box(2, 4, 2),
	},
	retreat = {
		flee_anim_duration = 2,
		flee_anim_event = "flee",
		flee_anim_max_dot = 0,
		idle_anim_events = "idle",
		min_retreat_progress = 2,
		move_anim_event = "move_fwd",
		retreat_distance = 20,
		retreat_resume_distance = 17,
		retreat_step = 10,
		speed = 3.5,
		start_move_anim_events = START_MOVE_ANIM_EVENTS,
		start_move_anim_data = table.merge(table.clone(START_MOVE_ANIM_DATA), {
			flee = {
				sign = -1,
				rad = math.pi,
			},
		}),
		start_move_rotation_timings = table.merge(table.clone(START_MOVE_ROTATION_TIMINGS), {
			flee = 0,
		}),
		start_rotation_durations = table.merge(table.clone(START_ROTATION_DURATIONS), {
			flee = 1.4,
		}),
		start_move_event_anim_speed_durations = START_MOVE_EVENT_ANIM_SPEED_DURATIONS,
	},
	approach = {
		beeline = true,
		effect_template_name = "chaos_poxwalker_spewer_approach",
		effect_template_start_distance = 20,
		effect_template_stop_distance = 25,
		idle_anim_events = "idle",
		move_anim_event = "move_fwd",
		speed = 6.2,
		start_move_anim_events = START_MOVE_ANIM_EVENTS,
		start_move_anim_data = START_MOVE_ANIM_DATA,
		start_move_rotation_timings = START_MOVE_ROTATION_TIMINGS,
		start_rotation_durations = START_ROTATION_DURATIONS,
		start_move_event_anim_speed_durations = START_MOVE_EVENT_ANIM_SPEED_DURATIONS,
	},
	melee_attack = {
		utility_weight = 1,
		weapon_reach = 3.5,
		considerations = UtilityConsiderations.melee_attack,
		attack_anim_events = {
			normal = {
				"attack_melee_01",
				"attack_melee_02",
				"attack_melee_03",
				"attack_melee_04",
				"attack_melee_05",
				"attack_melee_06",
				"attack_melee_07",
			},
		},
		attack_anim_damage_timings = {
			attack_melee_01 = 0.6666666666666666,
			attack_melee_02 = 0.7,
			attack_melee_03 = 0.7,
			attack_melee_04 = 0.5,
			attack_melee_05 = 0.5,
			attack_melee_06 = 0.8,
			attack_melee_07 = 0.5333333333333333,
		},
		attack_anim_durations = {
			attack_melee_01 = 2.033333333333333,
			attack_melee_02 = 2.466666666666667,
			attack_melee_03 = 1.7333333333333334,
			attack_melee_04 = 2.533333333333333,
			attack_melee_05 = 2.6333333333333333,
			attack_melee_06 = 3.1666666666666665,
			attack_melee_07 = 3.466666666666667,
		},
		attack_intensities = {
			melee = 0.25,
			ranged = 1,
		},
		stagger_type_reduction = {
			killshot = 20,
			ranged = 20,
		},
		damage_profile = DamageProfileTemplates.melee_bruiser_default,
		damage_type = damage_types.minion_melee_blunt,
	},
	moving_melee_attack = {
		catch_up_movementspeed = true,
		move_speed = 4,
		move_speed_variable_lerp_speed = 4,
		move_speed_variable_name = "moving_attack_fwd_speed",
		moving_attack = true,
		utility_weight = 1,
		weapon_reach = 3.25,
		considerations = UtilityConsiderations.renegade_melee_moving_melee_attack,
		attack_anim_events = {
			"attack_move_01",
			"attack_move_02",
			"attack_move_03",
			"attack_move_04",
		},
		attack_anim_damage_timings = {
			attack_move_01 = 0.9382716049382716,
			attack_move_02 = 1.1111111111111112,
			attack_move_03 = 1.1111111111111112,
			attack_move_04 = 1.0617283950617284,
		},
		attack_anim_durations = {
			attack_move_01 = 2.123456790123457,
			attack_move_02 = 2.049382716049383,
			attack_move_03 = 2.2222222222222223,
			attack_move_04 = 1.9259259259259258,
		},
		attack_intensities = {
			melee = 0.25,
			moving_melee = 0.5,
			ranged = 1,
			running_melee = 1,
		},
		move_start_timings = {
			attack_move_01 = 0.12345679012345678,
			attack_move_02 = 0.12345679012345678,
			attack_move_03 = 0.12345679012345678,
			attack_move_04 = 0.12345679012345678,
		},
		damage_profile = DamageProfileTemplates.melee_bruiser_default,
		damage_type = damage_types.minion_melee_blunt,
		stagger_type_reduction = {
			killshot = 60,
			ranged = 60,
		},
		animation_move_speed_configs = {
			attack_move_01 = {
				{
					distance = 4.61,
					value = 4,
				},
				{
					distance = 3.39,
					value = 3,
				},
				{
					distance = 2.12,
					value = 2,
				},
				{
					distance = 1.12,
					value = 1,
				},
				{
					distance = 0.35,
					value = 0,
				},
			},
			attack_move_02 = {
				{
					distance = 4.64,
					value = 4,
				},
				{
					distance = 3.31,
					value = 3,
				},
				{
					distance = 2.14,
					value = 2,
				},
				{
					distance = 1.13,
					value = 1,
				},
				{
					distance = 0.35,
					value = 0,
				},
			},
			attack_move_03 = {
				{
					distance = 4.53,
					value = 4,
				},
				{
					distance = 3.02,
					value = 3,
				},
				{
					distance = 2.12,
					value = 2,
				},
				{
					distance = 1.09,
					value = 1,
				},
				{
					distance = 0.35,
					value = 0,
				},
			},
			attack_move_04 = {
				{
					distance = 4.5,
					value = 4,
				},
				{
					distance = 3.42,
					value = 3,
				},
				{
					distance = 2.12,
					value = 2,
				},
				{
					distance = 1,
					value = 1,
				},
				{
					distance = 0.35,
					value = 0,
				},
			},
		},
	},
	running_melee_attack = {
		assault_vo_interval_t = 1,
		catch_up_movementspeed = true,
		move_speed = 4,
		move_speed_variable_lerp_speed = 4,
		move_speed_variable_name = "moving_attack_fwd_speed",
		moving_attack = true,
		utility_weight = 1,
		vo_event = "assault",
		weapon_reach = 3.25,
		considerations = UtilityConsiderations.renegade_melee_running_melee_attack,
		attack_anim_events = {
			"attack_run_01",
			"attack_run_02",
			"attack_run_03",
		},
		attack_anim_damage_timings = {
			attack_run_01 = 0.7333333333333333,
			attack_run_02 = 1.5666666666666667,
			attack_run_03 = 1.5,
		},
		attack_anim_durations = {
			attack_run_01 = 2,
			attack_run_02 = 2.8666666666666667,
			attack_run_03 = 2.6666666666666665,
		},
		attack_intensities = {
			melee = 0.25,
			moving_melee = 0.5,
			ranged = 1,
			running_melee = 1,
		},
		move_start_timings = {
			attack_run_01 = 0,
			attack_run_02 = 0,
			attack_run_03 = 0,
		},
		damage_profile = DamageProfileTemplates.melee_bruiser_default,
		damage_type = damage_types.minion_melee_blunt,
		stagger_type_reduction = {
			killshot = 60,
			ranged = 60,
		},
		animation_move_speed_configs = {
			attack_run_01 = {
				{
					distance = 5,
					value = 4,
				},
				{
					distance = 3.9,
					value = 3,
				},
				{
					distance = 2.5,
					value = 2,
				},
				{
					distance = 1.5,
					value = 1,
				},
				{
					distance = 0.5,
					value = 0,
				},
			},
			attack_run_02 = {
				{
					distance = 5,
					value = 4,
				},
				{
					distance = 4,
					value = 3,
				},
				{
					distance = 2,
					value = 2,
				},
				{
					distance = 0.25,
					value = 1,
				},
				{
					distance = 0.1,
					value = 0,
				},
			},
			attack_run_03 = {
				{
					distance = 4.2,
					value = 4,
				},
				{
					distance = 2.9,
					value = 3,
				},
				{
					distance = 1.5,
					value = 2,
				},
				{
					distance = 0.4,
					value = 1,
				},
				{
					distance = 0.2,
					value = 0,
				},
			},
		},
	},
	blocked = {
		blocked_duration = 1.6666666666666667,
		blocked_anims = {
			"blocked",
		},
	},
	explode = {
		explode_position_node = "j_spine2",
		hit_player_buff = "poxwalker_spewer_puked_on",
		utility_weight = 1,
		considerations = UtilityConsiderations.chaos_poxwalker_bomber_explode,
		explosion_template = ExplosionTemplates.poxwalker_spewer,
		explosion_template_mild = ExplosionTemplates.poxwalker_spewer_mild,
	},
	stagger = {
		ignore_extra_stagger_duration = true,
		melee_push_stagger_duration = 0.65,
		stagger_anims = {
			light = {
				fwd = {
					"stagger_fwd",
				},
				bwd = {
					"stagger_bwd",
				},
				left = {
					"stagger_left",
				},
				right = {
					"stagger_right",
				},
				dwn = {
					"stun_down",
				},
			},
			medium = {
				fwd = {
					"stagger_fwd",
				},
				bwd = {
					"stagger_bwd",
				},
				left = {
					"stagger_left",
				},
				right = {
					"stagger_right",
				},
				dwn = {
					"stun_down",
				},
			},
			heavy = {
				fwd = {
					"stagger_fwd",
				},
				bwd = {
					"stagger_bwd",
				},
				left = {
					"stagger_left",
				},
				right = {
					"stagger_right",
				},
				dwn = {
					"stun_down",
				},
			},
			light_ranged = {
				fwd = {
					"stagger_fwd",
				},
				bwd = {
					"stagger_bwd",
				},
				left = {
					"stagger_left",
				},
				right = {
					"stagger_right",
				},
				dwn = {
					"stun_down",
				},
			},
			explosion = {
				fwd = {
					"stagger_fwd",
				},
				bwd = {
					"stagger_bwd",
				},
				left = {
					"stagger_left",
				},
				right = {
					"stagger_right",
				},
			},
			killshot = {
				fwd = {
					"stagger_fwd",
				},
				bwd = {
					"stagger_bwd",
				},
				left = {
					"stagger_left",
				},
				right = {
					"stagger_right",
				},
				dwn = {
					"stun_down",
				},
			},
			sticky = {
				fwd = {
					"stagger_fwd",
				},
				bwd = {
					"stagger_bwd",
				},
				left = {
					"stagger_left",
				},
				right = {
					"stagger_right",
				},
				dwn = {
					"stun_down",
				},
			},
			electrocuted = {
				fwd = {
					"stagger_fwd",
				},
				bwd = {
					"stagger_bwd",
				},
				left = {
					"stagger_left",
				},
				right = {
					"stagger_right",
				},
				dwn = {
					"stun_down",
				},
			},
			blinding = {
				fwd = {
					"stagger_fwd",
				},
				bwd = {
					"stagger_bwd",
				},
				left = {
					"stagger_left",
				},
				right = {
					"stagger_right",
				},
				dwn = {
					"stun_down",
				},
			},
		},
	},
	smash_obstacle = {
		rotation_duration = 0.1,
		attack_anim_events = {
			"attack_01",
			"attack_02",
			"attack_03",
		},
		attack_anim_damage_timings = {
			attack_01 = 1.264367816091954,
			attack_02 = 1.264367816091954,
			attack_03 = 1.1954022988505748,
			attack_04 = 0.6,
			attack_05 = 0.6,
			attack_06 = 0.6,
			attack_07 = 0.6,
		},
		attack_anim_durations = {
			attack_01 = 2.413793103448276,
			attack_02 = 2.5977011494252875,
			attack_03 = 2.9885057471264367,
			attack_04 = 1.728395061728395,
			attack_05 = 2.0987654320987654,
			attack_06 = 1.7241379310344827,
			attack_07 = 2.0987654320987654,
		},
		damage_profile = DamageProfileTemplates.melee_bruiser_default,
		damage_type = damage_types.minion_melee_blunt,
	},
	open_door = {
		open_door_time = 2.5,
		rotation_duration = 0.1,
		stagger_immune = true,
	},
	exit_spawner = {
		run_anim_event = "move_fwd",
	},
	use_stim = {
		anim_event = "use_syringe",
		duration = 1.6666666666666667,
		effect_template_name = "minion_stim_effect",
		exit_state = "to_melee",
		stim_buffs = {
			"mutator_stimmed_minion_red",
			"mutator_stimmed_minion_yellow",
			"mutator_stimmed_minion_green",
			"mutator_stimmed_minion_blue",
		},
	},
	vortex_grabbed = {
		ignore_rotate_towards_target = false,
		anim_events = {
			loop = {
				"vortex_loop",
			},
			landing = {
				"vortex_landing",
			},
		},
		anim_durations = {
			vortex_landing = 5.666666666666667,
			vortex_loop = 0.3333333333333333,
		},
	},
}

return action_data
