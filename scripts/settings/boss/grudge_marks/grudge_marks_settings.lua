-- chunkname: @scripts/settings/boss/grudge_marks/grudge_marks_settings.lua

local BreedSettings = require("scripts/settings/breed/breed_settings")
local Breeds = require("scripts/settings/breed/breeds")
local LiquidAreaTemplates = require("scripts/settings/liquid_area/liquid_area_templates")
local breed_tags = BreedSettings.tags
local GRUDGE_SPEARS_BIG = {
	{
		embed_depth = 0.4,
		unit_name = "content/characters/enemy/shared/grudge_marks_spear/grudge_spear_big_01",
		embed_depth_by_breed = {
			chaos_beast_of_nurgle = -0.3,
			chaos_spawn = -0.3,
		},
	},
	{
		embed_depth = 0.2,
		unit_name = "content/characters/enemy/shared/grudge_marks_spear/grudge_spear_big_02",
		embed_depth_by_breed = {
			chaos_beast_of_nurgle = -0.3,
			chaos_spawn = -0.3,
		},
	},
}
local GRUDGE_SPEARS_SMALL = {
	{
		embed_depth = 0.1,
		unit_name = "content/characters/enemy/shared/grudge_marks_spear/grudge_spear_small_01",
	},
	{
		embed_depth = 0.1,
		unit_name = "content/characters/enemy/shared/grudge_marks_spear/grudge_spear_small_02",
	},
}

local function _applicable_breed_enum()
	local breed_names = {}

	for _, breed in pairs(Breeds) do
		local tags = breed.tags
		local has_required_tag = tags and (tags[breed_tags.monster] or tags[breed_tags.captain] or tags[breed_tags.cultist_captain] or tags[breed_tags.witch])

		if has_required_tag then
			breed_names[#breed_names + 1] = breed.name
		end
	end

	table.sort(breed_names)

	return table.enum_from_array(breed_names)
end

local settings = {}

settings.rules = {
	fetch_backend_settings = true,
	restrictions = {
		max_grudge_marks_applied = 3,
		max_num_aoe_buffs_applied = 1,
	},
	set = table.enum_from_array({
		"default",
		"not_in_use",
		"live_event_saints_grudge",
	}),
	category = table.enum_from_array({
		"AOE",
		"single_target",
		"self_buff",
		"paired",
	}),
	applicable_breed = _applicable_breed_enum(),
	mission_type = table.enum_from_array({
		"havoc",
		"maelstrom",
	}),
}
settings.marked_visual_buff_name = "grudge_marked_visual"
settings.paired_breeds = {
	renegade_twin_captain = "renegade_twin_captain_two",
	renegade_twin_captain_two = "renegade_twin_captain",
}
settings.minion_spawning = {
	aim_node = "enemy_aim_target_03",
	eye_height = 1.6,
	los_filter = "filter_minion_line_of_sight_check",
	min_separation_sq = 64,
	nav_above = 4,
	nav_below = 4,
}
settings.buffs = {
	grudge_marked_visual = {
		units = GRUDGE_SPEARS_BIG,
		units_by_breed = {
			renegade_captain = GRUDGE_SPEARS_SMALL,
			cultist_captain = GRUDGE_SPEARS_SMALL,
			renegade_twin_captain = GRUDGE_SPEARS_SMALL,
			renegade_twin_captain_two = GRUDGE_SPEARS_SMALL,
			renegade_wizard = GRUDGE_SPEARS_SMALL,
		},
		local_rotation = QuaternionBox(Quaternion.axis_angle(Vector3(0, 1, 0), math.pi * 0.5)),
		attach_nodes = {
			"ap_grudge_01",
			"ap_grudge_02",
			"ap_grudge_03",
			"ap_grudge_04",
		},
	},
	grudge_mark_life_steal = {
		beam_interval = 0.5,
		lifesteal_multiplier_by_challenge = {
			10,
			12,
			15,
			20,
			25,
		},
	},
	grudge_mark_ranged_damage_immunity = {
		ranged_damage_taken_multiplier = 0,
	},
	grudge_mark_health_regeneration = {
		interval = 1,
		regeneration_multiplier = 0.02,
		time_until_regen = 2,
		vfx_large = "content/fx/particles/enemies/grudgemarks/grudge_marks_regeneration_big",
		vfx_small = "content/fx/particles/enemies/grudgemarks/grudge_marks_regeneration",
		large_vfx_breeds = {
			chaos_beast_of_nurgle = true,
			chaos_ogryn_houndmaster = true,
			chaos_plague_ogryn = true,
			chaos_spawn = true,
			renegade_wizard = true,
		},
	},
	grudge_mark_sacrificial_link = {
		damage_taken_multiplier = 0.5,
		gib_buff_name = "grudge_mark_sacrificial_link_gib",
		link_check_interval = 0.25,
		max_height_difference = 3,
		pulse_buff_name = "grudge_mark_sacrificial_link_pulse",
		pulse_interval = 0.4,
		radius = 12,
	},
	grudge_mark_sacrificial_link_pulse = {
		beam_fallback_height = 1.2,
		beam_node_name = "j_spine1",
		beam_particle_name = "content/fx/particles/enemies/grudgemarks/grudge_mark_link_sacrificial",
		duration = 0.8,
	},
	grudge_mark_sacrificial_link_gib = {
		duration = 0.5,
	},
	grudge_mark_crippling = {
		debuff_name = "grudge_mark_crippling_debuff",
		dodge_distance_multiplier = 0.5,
		duration = 5,
		jump_height_multiplier = 0.6,
		movement_speed_multiplier = 0.6,
	},
	grudge_mark_hex_of_weakness = {
		debuff_name = "grudge_mark_hex_of_weakness_debuff",
	},
	grudge_mark_hex_of_weakness_debuff = {
		attack_speed = -0.1,
		damage_vs_hex_source_multiplier = 0.75,
		duration = 8,
		eye_color = {
			0.6,
			0,
			1,
		},
	},
	grudge_mark_frenzy = {
		frenzy_buff_name = "grudge_mark_frenzy_debuff",
		hits_required = 10,
		max_hit_gap = 3,
		eye_color = {
			1,
			0,
			0,
		},
	},
	grudge_mark_frenzy_debuff = {
		duration = 5,
		melee_attack_speed = 0.25,
		melee_power_level_modifier = 0.2,
		movement_speed = 0.25,
		self_damage_per_hit = 10,
		eye_color = {
			1,
			0,
			0,
		},
	},
	grudge_mark_dread = {
		debuff_name = "grudge_mark_dread_debuff",
		decal_particle_name = "content/fx/particles/enemies/grudgemarks/grudge_mark_aura_dread",
		max_height_difference = 2.5,
		radius = 8,
		suppression_per_tick = 3,
		tick_interval = 0.5,
		toughness_damage_per_tick = 1,
	},
	grudge_mark_dread_debuff = {
		duration = 1,
	},
	grudge_mark_cursed_aura = {
		curse_buff_name = "grudge_mark_cursed_aura_curse",
		decal_particle_name = "content/fx/particles/enemies/grudgemarks/grudge_mark_aura_cursed",
		max_height_difference = 2.5,
		radius = 5,
		tick_interval = 2,
	},
	grudge_mark_cursed_aura_curse = {
		duration = 5,
		max_health_modifier_per_stack = -0.05,
		max_stacks = 15,
	},
	grudge_mark_rotflies_aura = {
		death_explosion_height = 1,
		death_explosion_power_level = 1,
		death_explosion_template_name = "beast_of_nurgle_death",
		debuff_name = "grudge_mark_rotflies_aura_debuff",
		decal_particle_name = "content/fx/particles/enemies/grudgemarks/grudge_mark_aura_rot_flies",
		max_height_difference = 2.5,
		radius = 6,
		tick_interval = 0.5,
		skip_death_explosion_breeds = {
			chaos_beast_of_nurgle = true,
		},
	},
	grudge_mark_rotflies_aura_debuff = {
		dot_damage_clearance = 5,
		dot_interval = 0.75,
		duration = 1,
		flies_fallback_height = 1.2,
		flies_node_name = "j_spine",
		flies_particle_name = "content/fx/particles/enemies/flies_1m",
		movement_speed = -0.15,
		on_screen_effect = "content/fx/particles/screenspace/player_nurgle_flies_debuff",
		ranged_damage = -0.25,
		dot_power_level = {
			8,
			10,
			12,
			15,
			20,
		},
	},
	grudge_mark_repulsive = {
		angle = 45,
		catapult_force = 3,
		catapult_z_multiplier = 2,
		height = 1,
		max_targets = 10,
		push_force_multiplier = 1,
		stagger_duration = 2,
		stagger_immune_t = 1,
		stagger_length = 3,
		broadphase_categories = {
			"villains",
		},
	},
	grudge_mark_captain_stimmed = {
		health_percent_threshold = 0.5,
		use_delay = 0.5,
	},
	grudge_mark_captain_tactical = {
		breed_name = "renegade_sniper",
		dissolve_in = 1.65,
		flare_duration = 4,
		flare_height = 0.15,
		flare_sfx = "wwise/events/minions/play_grudge_mark_tactical_flare",
		flare_unit = "content/environment/artsets/imperial/entertainment/props/flare/flare_01",
		flare_vfx = "content/fx/particles/weapons/flare/flare_smoke_red",
		max_spawn_distance = 45,
		min_spawn_distance = 28,
		occluded_group_range = 24,
		spawn_sfx = "wwise/events/minions/play_minion_special_sniper_spawn_circumstance",
		spawn_tries = 8,
		num_snipers = {
			1,
			1,
			2,
			2,
			3,
		},
	},
	grudge_mark_protector_aura = {
		decal_particle_name = "content/fx/particles/enemies/grudgemarks/grudge_mark_aura_protector",
		interval = 0.5,
		max_height_difference = 2.5,
		minion_buff_name = "grudge_mark_minion_protected",
		processing_limit = 4,
		radius = 5,
	},
	minion_protected = {
		duration = 5,
		stimm_color = {
			1,
			0.5490196078431373,
			1,
		},
	},
	grudge_mark_shared_flesh = {
		beam_break_sfx = "wwise/events/minions/play_grudge_mark_link_break",
		beam_break_vfx_center = "content/fx/particles/enemies/grudgemarks/grudge_mark_link_break",
		beam_break_vfx_side = "content/fx/particles/enemies/grudgemarks/grudge_mark_link_break_small",
		beam_fallback_height = 1.2,
		beam_node_name = "j_spine",
		beam_owner_breed_name = "renegade_twin_captain",
		beam_particle_name = "content/fx/particles/enemies/grudgemarks/grudge_mark_link_shared_flesh",
		beam_return_particle_name = "content/fx/particles/enemies/grudgemarks/grudge_mark_link_shared_flesh",
		damage = 0.25,
		damage_taken_multiplier = 0.5,
		los_node_name = "j_head",
		partner_check_interval = 0.25,
	},
	grudge_mark_mirror_step = {
		blocked_retry_interval = 0.5,
		driver_breed_name = "renegade_twin_captain",
		flash_explosion_template_name = "twin_disappear_explosion",
		flash_fallback_height = 1.2,
		flash_node_name = "j_spine",
		flash_power_level = 5,
		partner_check_interval = 0.25,
		swap_interval = 20,
	},
	grudge_mark_sibling_rivalry = {
		deficit_for_max_bonus = 150,
		jealous_buff_name = "grudge_mark_sibling_rivalry_jealous",
		jealous_start_fraction = 0.4,
		jealous_stop_fraction = 0.2,
		max_damage_bonus = 0.5,
		partner_check_interval = 0.25,
		score_half_life = 20,
	},
	grudge_mark_sibling_rivalry_jealous = {
		eye_color = {
			1,
			0,
			0,
		},
	},
	grudge_mark_separation_anxiety = {
		beam_break_sfx = "wwise/events/minions/play_grudge_mark_link_break",
		beam_break_vfx_center = "content/fx/particles/enemies/grudgemarks/grudge_mark_link_break",
		beam_break_vfx_side = "content/fx/particles/enemies/grudgemarks/grudge_mark_link_break_small",
		beam_fallback_height = 1.2,
		beam_node_name = "j_spine",
		beam_owner_breed_name = "renegade_twin_captain",
		beam_particle_name = "content/fx/particles/enemies/grudgemarks/grudge_mark_link_separation_anxiety",
		beam_return_particle_name = "content/fx/particles/enemies/grudgemarks/grudge_mark_link_separation_anxiety",
		break_distance = 20,
		enrage_delay = 1.5,
		enraged_buff_name = "grudge_mark_separation_anxiety_enraged",
		los_node_name = "j_head",
		partner_check_interval = 0.25,
		reunite_distance = 16,
	},
	grudge_mark_separation_anxiety_enraged = {
		damage = 0.5,
		eye_color = {
			1,
			0,
			0,
		},
	},
	grudge_mark_houndmaster_pack_alpha = {
		damage_reduction_per_hound = 0.1,
		enrage_buff_name = "grudge_mark_houndmaster_pack_alpha_enraged",
		max_hounds_counted = 5,
	},
	grudge_mark_houndmaster_pack_alpha_enraged = {
		allow_all_attacks_duration = 999,
		damage = 0.5,
		eye_color = {
			1,
			0.05,
			0,
		},
	},
	grudge_mark_houndmaster_short_leash = {
		amount_multiplier = 0.5,
		interval_multiplier = 0.5,
	},
	grudge_mark_upset_stomach = {
		beep_buff_name = "grudge_mark_upset_stomach_beep",
		beep_node = "j_spine",
		beep_obstruction = 0.5,
		beep_occlusion = 0,
		beep_start_event = "wwise/events/minions/play_enemy_combat_poxwalker_bomber_beep_loop",
		beep_stop_event = "wwise/events/minions/stop_enemy_combat_poxwalker_bomber_beep_loop",
		death_spawn_radius = 1.5,
		duration = 2.5,
		from_node = "j_tongue_mouth",
		immune_time = 2,
		length_scale = 3,
		minion_buff_name = "grudge_mark_upset_stomach_acid",
		poxwalker_bomber_breed_name = "chaos_poxwalker_bomber",
		spawn_forward_offset = -0.75,
		spawn_vertical_offset = -0.8,
		breed_weights = {
			chaos_poxwalker_bomber = 0.1,
			cultist_berzerker = 1,
			renegade_berzerker = 1,
		},
		min_num_minions_by_challenge = {
			2,
			2,
			3,
			4,
			5,
		},
		max_num_minions_by_challenge = {
			2,
			3,
			4,
			6,
			8,
		},
		spawn_rotation_offset = {
			0,
			30,
			-20,
		},
	},
	grudge_mark_fuming = {
		brush_size = 1,
		chimney_node = "j_vent",
		chimney_smoke_vfx = "content/fx/particles/enemies/plague_ogryn/fuming_chimney_smoke",
		fuming_paint_interval = 0.2,
		offset_multiplier = 2,
		paint_distance = 1,
		fuming_liquid_template = LiquidAreaTemplates.grudge_mark_fuming_gas,
	},
	grudge_mark_combustion = {
		aura_radius = 1.5,
		aura_vfx = "content/fx/particles/enemies/renegade_flamer/renegade_flamer_fire_lingering",
		burn_buff_name = "grudge_mark_combustion_burn",
		burn_duration = 4,
		burn_interval = 0.5,
		chimney_node = "j_vent",
		chimney_smoke_vfx = "content/fx/particles/enemies/plague_ogryn/combustion_chimney_smoke",
		ember_vfx = "content/fx/particles/enemies/buff_burning_stack_lvl03",
		extinguished_buff_name = "grudge_mark_combustion_extinguished",
		extinguished_vapor_node = "j_spine",
		extinguished_vapor_vfx = "content/fx/particles/enemies/grudgemarks/grudge_marks_combustion_extinguish_vapors",
		eye_vfx = "content/fx/particles/enemies/red_glowing_eyes",
		liquid_area_template_name = "grudge_mark_combustion_fire",
		liquid_height_offset = 0.5,
		liquid_paint_brush_size = 2,
		max_liquid_paint_distance = 4,
		num_aura_flames = 4,
		paint_interval = 0.2,
		self_damage_interval = 1,
		self_damage_max_health_percent = 0.005,
		trail_back_offset = 3,
		body_color = {
			0.95,
			0.1,
			0.02,
		},
		eye_color = {
			1,
			0.5,
			0.05,
		},
		ember_local_offset = {
			3,
			0,
			0.5,
		},
	},
	grudge_mark_malign_influence = {
		audio_queue_interval = 3,
		decal_particle_name = "content/fx/particles/enemies/grudgemarks/grudge_mark_aura_malign",
		lightning_particle_effect = "content/fx/particles/enemies/buff_arclightning",
		max_height_difference = 2.5,
		proc_sfx = "wwise/events/minions/play_grudge_mark_malign_influence_start",
		radius = 8,
		tick_interval = 0.5,
		body_color = {
			0.0684,
			0.0182,
			0.032,
		},
		hit_charge_template = {
			warp_charge_percent = 0.075,
		},
		tick_charge_template = {
			warp_charge_percent = 0.0075,
		},
	},
}

local function _extract_grudge_marks_settings(path)
	local buffs = require(path)

	for buff_name, buff_settings in pairs(buffs) do
		settings.buffs[buff_name] = buff_settings
	end
end

_extract_grudge_marks_settings("scripts/settings/boss/grudge_marks/live_event_saints_grudge_grudge_marks_settings")

return settings
