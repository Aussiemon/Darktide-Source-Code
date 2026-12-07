-- chunkname: @scripts/settings/breed/breeds/chaos/chaos_armored_hound_breed.lua

local ArmorSettings = require("scripts/settings/damage/armor_settings")
local BreedBlackboardComponentTemplates = require("scripts/settings/breed/breed_blackboard_component_templates")
local BreedCombatRanges = require("scripts/settings/breed/breed_combat_ranges")
local BreedSettings = require("scripts/settings/breed/breed_settings")
local BreedTerrorEventSettings = require("scripts/settings/breed/breed_terror_event_settings")
local CompanionAdditionalLeapingCondition = require("scripts/extension_systems/behavior/utilities/companion/companion_additional_leaping_condition")
local DamageProfileTemplates = require("scripts/settings/damage/damage_profile_templates")
local HitZone = require("scripts/utilities/attack/hit_zone")
local MinionDifficultySettings = require("scripts/settings/difficulty/minion_difficulty_settings")
local MinionGibbingTemplates = require("scripts/managers/minion/minion_gibbing_templates")
local MinionVisualLoadoutTemplates = require("scripts/settings/minion_visual_loadout/minion_visual_loadout_templates")
local PerceptionSettings = require("scripts/settings/perception/perception_settings")
local SmartObjectSettings = require("scripts/settings/navigation/smart_object_settings")
local StaggerSettings = require("scripts/settings/damage/stagger_settings")
local TargetSelectionTemplates = require("scripts/extension_systems/perception/target_selection_templates")
local TargetSelectionWeights = require("scripts/settings/minion_target_selection/minion_target_selection_weights")
local WeakspotSettings = require("scripts/settings/damage/weakspot_settings")
local armor_types = ArmorSettings.types
local breed_tags = BreedSettings.tags
local breed_types = BreedSettings.types
local hit_zone_names = HitZone.hit_zone_names
local stagger_types = StaggerSettings.stagger_types
local weakspot_types = WeakspotSettings.types
local breed_name = "chaos_armored_hound"
local breed_data = {
	base_height = 1.5,
	base_unit = "content/characters/enemy/chaos_hound/third_person/base",
	bone_lod_radius = 1.5,
	broadphase_radius = 1,
	can_be_used_for_all_factions = true,
	challenge_rating = 6,
	detection_radius = 20,
	display_name = "loc_breed_display_name_chaos_armored_hound",
	explosion_power_multiplier = 2,
	faction_name = "chaos",
	fx_proximity_culling_weight = 6,
	game_object_type = "minion_chaos_hound",
	half_extent_forward = 0.8,
	half_extent_right = 0.3,
	heat = 0.2,
	line_of_sight_collision_filter = "filter_minion_line_of_sight_check",
	look_at_distance = 20,
	navigation_propagation_box_extent = 200,
	player_locomotion_constrain_radius = 0.7,
	ragdoll_can_be_pinned = true,
	run_speed = 6,
	smart_tag_target_type = "breed",
	spawn_aggro_state = "aggroed",
	stagger_resistance = 2,
	sub_faction_name = "chaos",
	target_stickiness_distance = 10,
	unit_template_name = "minion",
	use_avoidance = true,
	use_bone_lod = false,
	use_death_velocity = true,
	use_navigation_path_splines = true,
	use_wounds = true,
	uses_wwise_special_targeting_parameter = true,
	volley_fire_target = true,
	walk_speed = 2.3,
	name = breed_name,
	breed_type = breed_types.minion,
	tags = {
		[breed_tags.special] = true,
		[breed_tags.disabler] = true,
		[breed_tags.minion] = true,
	},
	point_cost = BreedTerrorEventSettings[breed_name].point_cost,
	armor_type = armor_types.armored,
	hit_mass = MinionDifficultySettings.hit_mass[breed_name],
	gib_template = MinionGibbingTemplates.chaos_armored_hound,
	stagger_durations = {
		[stagger_types.light] = 1,
		[stagger_types.medium] = 1,
		[stagger_types.heavy] = 2,
		[stagger_types.light_ranged] = 1,
		[stagger_types.explosion] = 1,
		[stagger_types.killshot] = 1,
		[stagger_types.sticky] = 1,
	},
	stagger_immune_times = {
		[stagger_types.light] = 0.5,
		[stagger_types.medium] = 0.5,
		[stagger_types.heavy] = 0.5,
		[stagger_types.light_ranged] = 0.5,
		[stagger_types.killshot] = 0.5,
	},
	inventory = MinionVisualLoadoutTemplates.chaos_armored_hound,
	sounds = require("scripts/settings/breed/breeds/chaos/chaos_armored_hound_sounds"),
	vfx = require("scripts/settings/breed/breeds/chaos/chaos_common_vfx"),
	look_at_tag = breed_name,
	behavior_tree_name = breed_name,
	animation_variables = {
		"gallop_lean",
		"anim_move_speed",
	},
	attack_intensity_cooldowns = {
		disabling = {
			1.7,
			2.8,
		},
	},
	target_changed_attack_intensities = {
		disabling = 5,
	},
	line_of_sight_data = {
		{
			from_node = "j_head",
			id = "eyes",
			to_node = "enemy_aim_target_03",
			offsets = PerceptionSettings.default_minion_line_of_sight_offsets,
		},
	},
	target_selection_template = TargetSelectionTemplates.chaos_hound,
	target_selection_weights = TargetSelectionWeights.chaos_hound,
	threat_config = {
		max_threat = 50,
		threat_decay_per_second = 2.5,
		threat_multiplier = 1,
	},
	aim_config = {
		distance = 5,
		lerp_speed = 200,
		node = "j_neck",
		target = "head_aim_target",
		target_node = "enemy_aim_target_03",
	},
	combat_range_data = BreedCombatRanges.chaos_hound,
	combat_vector_config = {
		choose_furthest_away = true,
		default_combat_range = "far",
		valid_combat_ranges = {
			far = true,
		},
	},
	navigation_path_spline_config = {
		channel_smoothing_angle = 15,
		max_distance_between_gates = 5,
		max_distance_to_spline_position = 5,
		min_distance_between_gates = 0.25,
		navigation_channel_radius = 6,
		spline_distance_to_borders = 2,
		spline_length = 100,
		spline_recomputation_ratio = 0.5,
		turn_sampling_angle = 30,
	},
	nav_tag_allowed_layers = {
		cover_ledges = 40,
		cover_vaults = 0.5,
		jumps = 40,
		ledges = 40,
		ledges_with_fence = 40,
	},
	smart_object_template = SmartObjectSettings.templates.chaos_hound,
	size_variation_range = {
		1.11,
		1.15,
	},
	fade = {
		max_distance = 0.7,
		max_height_difference = 1,
		min_distance = 0.2,
	},
	hit_zones = {
		{
			name = hit_zone_names.head,
			actors = {
				"c_head",
				"c_neck",
				"c_neck1",
			},
		},
		{
			name = hit_zone_names.torso,
			actors = {
				"c_spine",
				"c_spine1",
				"c_spine2",
			},
		},
		{
			name = hit_zone_names.hound_tail,
			actors = {
				"c_hips",
			},
		},
		{
			name = hit_zone_names.upper_left_arm,
			actors = {
				"c_leftarm",
			},
		},
		{
			name = hit_zone_names.lower_left_arm,
			actors = {
				"c_leftforearm",
				"c_lefthand",
				"c_leftfingerbase",
			},
		},
		{
			name = hit_zone_names.upper_right_arm,
			actors = {
				"c_rightarm",
			},
		},
		{
			name = hit_zone_names.lower_right_arm,
			actors = {
				"c_rightforearm",
				"c_righthand",
				"c_rightfingerbase",
			},
		},
		{
			name = hit_zone_names.upper_left_leg,
			actors = {
				"c_leftupleg",
			},
		},
		{
			name = hit_zone_names.lower_left_leg,
			actors = {
				"c_leftleg",
				"c_leftfoot",
				"c_lefttoebase",
			},
		},
		{
			name = hit_zone_names.upper_right_leg,
			actors = {
				"c_rightupleg",
			},
		},
		{
			name = hit_zone_names.lower_right_leg,
			actors = {
				"c_rightleg",
				"c_rightfoot",
				"c_righttoebase",
			},
		},
		{
			name = hit_zone_names.afro,
			actors = {
				"r_afro",
			},
		},
		{
			name = hit_zone_names.center_mass,
			actors = {
				"c_spine",
				"c_spine1",
				"c_spine2",
			},
		},
	},
	hit_zone_ragdoll_actors = {
		[hit_zone_names.head] = {
			"j_head",
			"j_neck",
			"j_jaw",
		},
		[hit_zone_names.torso] = {
			"j_spine1",
			"j_spine2",
			"j_head",
			"j_neck",
			"j_leftarm",
			"j_leftforearm",
			"j_lefthand",
			"j_leftfingerbase",
			"j_rightarm",
			"j_rightforearm",
			"j_righthand",
			"j_rightfingerbase",
		},
		[hit_zone_names.upper_left_arm] = {
			"j_leftarm",
			"j_leftforearm",
			"j_lefthand",
			"j_leftfingerbase",
		},
		[hit_zone_names.lower_left_arm] = {
			"j_leftforearm",
			"j_lefthand",
			"j_leftfingerbase",
		},
		[hit_zone_names.upper_right_arm] = {
			"j_rightarm",
			"j_rightforearm",
			"j_righthand",
			"j_rightfingerbase",
		},
		[hit_zone_names.lower_right_arm] = {
			"j_rightforearm",
			"j_righthand",
			"j_rightfingerbase",
		},
		[hit_zone_names.upper_left_leg] = {
			"j_leftupleg",
			"j_leftleg",
			"j_leftfoot",
			"j_lefttoebase",
		},
		[hit_zone_names.lower_left_leg] = {
			"j_leftleg",
			"j_leftfoot",
			"j_lefttoebase",
		},
		[hit_zone_names.upper_right_leg] = {
			"j_rightupleg",
			"j_rightleg",
			"j_rightfoot",
			"j_righttoebase",
		},
		[hit_zone_names.lower_right_leg] = {
			"j_rightleg",
			"j_rightfoot",
			"j_righttoebase",
		},
	},
	hit_zone_ragdoll_pushes = {
		[hit_zone_names.head] = {
			j_head = 0.15,
			j_neck = 0.1,
			j_spine = 0.4,
			j_spine1 = 0.4,
		},
		[hit_zone_names.torso] = {
			j_head = 0.1,
			j_neck = 0.1,
			j_spine = 0.4,
			j_spine1 = 0.4,
		},
		[hit_zone_names.upper_left_arm] = {
			j_head = 0.1,
			j_neck = 0.1,
			j_spine = 0.4,
			j_spine1 = 0.4,
		},
		[hit_zone_names.upper_right_arm] = {
			j_head = 0.1,
			j_neck = 0.1,
			j_spine = 0.4,
			j_spine1 = 0.4,
		},
		[hit_zone_names.upper_left_leg] = {
			j_hips = 0.25,
			j_leftfoot = 0.2,
			j_leftleg = 0.4,
			j_leftupleg = 0.25,
			j_spine = 0.3,
			j_spine1 = 0.3,
		},
		[hit_zone_names.upper_right_leg] = {
			j_hips = 0.25,
			j_rightfoot = 0.2,
			j_rightleg = 0.4,
			j_rightupleg = 0.25,
			j_spine = 0.3,
			j_spine1 = 0.3,
		},
		[hit_zone_names.lower_left_arm] = {
			j_head = 0.1,
			j_neck = 0.1,
			j_spine = 0.4,
			j_spine1 = 0.4,
		},
		[hit_zone_names.lower_right_arm] = {
			j_head = 0.1,
			j_neck = 0.1,
			j_spine = 0.4,
			j_spine1 = 0.4,
		},
		[hit_zone_names.lower_left_leg] = {
			j_hips = 0.25,
			j_leftfoot = 0.2,
			j_leftleg = 0.4,
			j_leftupleg = 0.25,
			j_spine = 0.3,
			j_spine1 = 0.3,
		},
		[hit_zone_names.lower_right_leg] = {
			j_hips = 0.25,
			j_rightfoot = 0.2,
			j_rightleg = 0.4,
			j_rightupleg = 0.25,
			j_spine = 0.3,
			j_spine1 = 0.3,
		},
		[hit_zone_names.center_mass] = {
			j_hips = 0.5,
			j_spine = 0.5,
		},
		[hit_zone_names.hound_tail] = {
			j_hips = 0.5,
			j_spine = 0.5,
		},
	},
	ragdoll_pinnable_hit_zone_names = {
		[hit_zone_names.head] = true,
		[hit_zone_names.torso] = true,
		[hit_zone_names.upper_left_arm] = true,
		[hit_zone_names.lower_left_arm] = true,
		[hit_zone_names.upper_right_arm] = true,
		[hit_zone_names.lower_right_arm] = true,
		[hit_zone_names.upper_left_leg] = true,
		[hit_zone_names.lower_left_leg] = true,
		[hit_zone_names.upper_right_leg] = true,
		[hit_zone_names.lower_right_leg] = true,
		[hit_zone_names.center_mass] = true,
	},
	actors_to_ragdoll_actors = {
		c_head = "j_head",
		c_hips = "j_hips",
		c_leftarm = "j_leftarm",
		c_leftfingerbase = "j_leftfingerbase",
		c_leftfoot = "j_leftfoot",
		c_leftforearm = "j_leftforearm",
		c_lefthand = "j_lefthand",
		c_leftleg = "j_leftleg",
		c_lefttoebase = "j_lefttoebase",
		c_leftupleg = "j_leftupleg",
		c_neck = "j_neck",
		c_neck1 = "j_neck",
		c_rightarm = "j_rightarm",
		c_rightfingerbase = "j_rightfingerbase",
		c_rightfoot = "j_rightfoot",
		c_rightforearm = "j_rightforearm",
		c_righthand = "j_righthand",
		c_rightleg = "j_rightleg",
		c_righttoebase = "j_righttoebase",
		c_rightupleg = "j_rightupleg",
		c_spine = "j_spine1",
		c_spine1 = "j_spine1",
		c_spine2 = "j_spine2",
	},
	default_ragdoll_actor_per_hit_zone = {
		[hit_zone_names.head] = "j_head",
		[hit_zone_names.torso] = "j_spine2",
		[hit_zone_names.upper_left_arm] = "j_leftarm",
		[hit_zone_names.lower_left_arm] = "j_leftforearm",
		[hit_zone_names.upper_right_arm] = "j_rightarm",
		[hit_zone_names.lower_right_arm] = "j_rightforearm",
		[hit_zone_names.upper_left_leg] = "j_leftupleg",
		[hit_zone_names.lower_left_leg] = "j_leftleg",
		[hit_zone_names.upper_right_leg] = "j_rightupleg",
		[hit_zone_names.lower_right_leg] = "j_rightleg",
		[hit_zone_names.center_mass] = "j_hips",
	},
	hit_zone_weakspot_types = {
		[hit_zone_names.hound_tail] = weakspot_types.weakspot,
	},
	hitzone_damage_multiplier = {
		melee = {
			[hit_zone_names.lower_left_arm] = 3,
			[hit_zone_names.lower_right_arm] = 3,
			[hit_zone_names.lower_left_leg] = 3,
			[hit_zone_names.lower_right_leg] = 3,
			[hit_zone_names.upper_left_arm] = 3,
			[hit_zone_names.upper_right_arm] = 3,
			[hit_zone_names.upper_left_leg] = 3,
			[hit_zone_names.upper_right_leg] = 3,
			[hit_zone_names.torso] = 1.5,
			[hit_zone_names.center_mass] = 1.5,
			[hit_zone_names.hound_tail] = 5,
		},
	},
	hitzone_armor_override = {
		[hit_zone_names.lower_left_arm] = armor_types.disgustingly_resilient,
		[hit_zone_names.lower_right_arm] = armor_types.disgustingly_resilient,
		[hit_zone_names.lower_left_leg] = armor_types.disgustingly_resilient,
		[hit_zone_names.lower_right_leg] = armor_types.disgustingly_resilient,
		[hit_zone_names.hound_tail] = armor_types.disgustingly_resilient,
		[hit_zone_names.head] = armor_types.super_armor,
	},
	outline_config = {},
	blackboard_component_config = BreedBlackboardComponentTemplates.chaos_hound,
	companion_pounce_setting = {
		companion_pounce_action = "stagger_and_leap_away",
		on_target_hit = {
			anim_event = "attack_leap_nonhuman_start",
			animation_driven_duration = 0.5333333333333333,
		},
		land_anim_events = {
			{
				duration = 0.8333333333333334,
				name = "attack_leap_nonhuman_land_02",
			},
		},
		companion_additional_leaping_condition = CompanionAdditionalLeapingCondition.is_target_leaping,
		damage_profile = DamageProfileTemplates.adamant_companion_ogryn_pounce,
		force_stagger_settings = {
			duration = 2.5,
			immune_time = 2.5,
			length_scale = 1,
			stagger_type = "heavy",
		},
	},
}

return breed_data
