-- chunkname: @scripts/settings/equipment/weapon_templates/crossbows/settings_templates/crossbow_damage_profile_templates.lua

local ArmorSettings = require("scripts/settings/damage/armor_settings")
local PowerLevelSettings = require("scripts/settings/damage/power_level_settings")
local DamageProfileSettings = require("scripts/settings/damage/damage_profile_settings")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local GibbingSettings = require("scripts/settings/gibbing/gibbing_settings")
local WoundsTemplates = require("scripts/settings/damage/wounds_templates")
local armor_types = ArmorSettings.types
local damage_lerp_values = DamageProfileSettings.damage_lerp_values
local damage_types = DamageSettings.damage_types
local gibbing_power = GibbingSettings.gibbing_power
local gibbing_types = GibbingSettings.gibbing_types
local large_cleave = DamageProfileSettings.large_cleave
local single_plus_cleave = DamageProfileSettings.single_plus_cleave
local light_cleave = DamageProfileSettings.light_cleave
local damage_templates = {}
local overrides = {}

table.make_unique(damage_templates)
table.make_unique(overrides)

damage_templates.default_crossbow_damage = {
	can_pin_ragdoll = true,
	dead_ragdoll_mod = 0.7,
	ragdoll_only = true,
	ragdoll_push_force = 1000,
	stagger_category = "ranged",
	suppression_value = 3,
	cleave_distribution = single_plus_cleave,
	ranges = {
		max = 40,
		min = 12,
	},
	armor_damage_modifier_ranged = {
		near = {
			attack = {
				[armor_types.unarmored] = damage_lerp_values.lerp_1_1,
				[armor_types.armored] = damage_lerp_values.lerp_0_7,
				[armor_types.resistant] = damage_lerp_values.lerp_1,
				[armor_types.player] = damage_lerp_values.lerp_1,
				[armor_types.berserker] = damage_lerp_values.lerp_0_8,
				[armor_types.super_armor] = damage_lerp_values.lerp_0_5,
				[armor_types.disgustingly_resilient] = damage_lerp_values.lerp_0_9,
				[armor_types.void_shield] = damage_lerp_values.lerp_0_25,
			},
			impact = {
				[armor_types.unarmored] = damage_lerp_values.lerp_1_1,
				[armor_types.armored] = damage_lerp_values.lerp_0_7,
				[armor_types.resistant] = damage_lerp_values.lerp_1,
				[armor_types.player] = damage_lerp_values.lerp_1,
				[armor_types.berserker] = damage_lerp_values.lerp_0_9,
				[armor_types.super_armor] = damage_lerp_values.lerp_0_5,
				[armor_types.disgustingly_resilient] = damage_lerp_values.lerp_0_9,
				[armor_types.void_shield] = damage_lerp_values.lerp_0_25,
			},
		},
		far = {
			attack = {
				[armor_types.unarmored] = damage_lerp_values.lerp_1,
				[armor_types.armored] = damage_lerp_values.lerp_0_65,
				[armor_types.resistant] = damage_lerp_values.lerp_0_8,
				[armor_types.player] = damage_lerp_values.lerp_1,
				[armor_types.berserker] = damage_lerp_values.lerp_0_65,
				[armor_types.super_armor] = damage_lerp_values.lerp_0_3,
				[armor_types.disgustingly_resilient] = damage_lerp_values.lerp_0_8,
				[armor_types.void_shield] = damage_lerp_values.lerp_0_25,
			},
			impact = {
				[armor_types.unarmored] = damage_lerp_values.lerp_1,
				[armor_types.armored] = damage_lerp_values.lerp_0_65,
				[armor_types.resistant] = damage_lerp_values.lerp_0_8,
				[armor_types.player] = damage_lerp_values.lerp_1,
				[armor_types.berserker] = damage_lerp_values.lerp_0_7,
				[armor_types.super_armor] = damage_lerp_values.lerp_1,
				[armor_types.disgustingly_resilient] = damage_lerp_values.lerp_1,
				[armor_types.void_shield] = damage_lerp_values.lerp_0_25,
			},
		},
	},
	power_distribution = {
		attack = {
			450,
			900,
		},
		impact = {
			10,
			20,
		},
	},
	damage_type = damage_types.crossbow_p1_stake,
	gibbing_power = gibbing_power.always,
	gibbing_type = gibbing_types.ballistic,
	wounds_template = WoundsTemplates.crossbow_bolt,
	on_kill_area_suppression = {
		distance = 5,
		suppression_value = 2,
	},
	gib_push_force = GibbingSettings.gib_push_force.ranged_heavy,
	pinning_configuration = {
		pin_listening_time = 2,
		pin_direction_to_surface_normal_margin = math.cos(1.571),
	},
	targets = {
		default_target = {
			crit_boost = 0.5,
			boost_curve = PowerLevelSettings.boost_curves.default,
			finesse_boost = {
				[armor_types.unarmored] = 0.85,
				[armor_types.armored] = 0.85,
				[armor_types.resistant] = 0.85,
				[armor_types.player] = 0.85,
				[armor_types.berserker] = 0.85,
				[armor_types.super_armor] = 0.85,
				[armor_types.disgustingly_resilient] = 0.85,
				[armor_types.void_shield] = 0.5,
			},
			boost_curve_multiplier_finesse = {
				0.5,
				1,
			},
		},
	},
}
damage_templates.crossbow_special_bolt = {
	can_pin_ragdoll = true,
	dead_ragdoll_mod = 0.7,
	ragdoll_only = true,
	ragdoll_push_force = 1500,
	stagger_category = "ranged",
	suppression_value = 3,
	cleave_distribution = large_cleave,
	buffs = {
		on_damage_dealt = {
			holy = 8,
		},
	},
	ranges = {
		max = 40,
		min = 12,
	},
	armor_damage_modifier_ranged = {
		near = {
			attack = {
				[armor_types.unarmored] = damage_lerp_values.lerp_1_1,
				[armor_types.armored] = damage_lerp_values.lerp_0_8,
				[armor_types.resistant] = damage_lerp_values.lerp_1_5,
				[armor_types.player] = damage_lerp_values.lerp_1,
				[armor_types.berserker] = damage_lerp_values.lerp_1,
				[armor_types.super_armor] = damage_lerp_values.lerp_0_6,
				[armor_types.disgustingly_resilient] = damage_lerp_values.lerp_1_5,
				[armor_types.void_shield] = damage_lerp_values.lerp_0_25,
			},
			impact = {
				[armor_types.unarmored] = damage_lerp_values.lerp_1_1,
				[armor_types.armored] = damage_lerp_values.lerp_0_7,
				[armor_types.resistant] = damage_lerp_values.lerp_1_5,
				[armor_types.player] = damage_lerp_values.lerp_1,
				[armor_types.berserker] = damage_lerp_values.lerp_0_9,
				[armor_types.super_armor] = damage_lerp_values.lerp_0_5,
				[armor_types.disgustingly_resilient] = damage_lerp_values.lerp_1_25,
				[armor_types.void_shield] = damage_lerp_values.lerp_0_25,
			},
		},
		far = {
			attack = {
				[armor_types.unarmored] = damage_lerp_values.lerp_1,
				[armor_types.armored] = damage_lerp_values.lerp_0_7,
				[armor_types.resistant] = damage_lerp_values.lerp_1_25,
				[armor_types.player] = damage_lerp_values.lerp_1,
				[armor_types.berserker] = damage_lerp_values.lerp_0_7,
				[armor_types.super_armor] = damage_lerp_values.lerp_0_5,
				[armor_types.disgustingly_resilient] = damage_lerp_values.lerp_1_25,
				[armor_types.void_shield] = damage_lerp_values.lerp_0_25,
			},
			impact = {
				[armor_types.unarmored] = damage_lerp_values.lerp_1,
				[armor_types.armored] = damage_lerp_values.lerp_0_65,
				[armor_types.resistant] = damage_lerp_values.lerp_1,
				[armor_types.player] = damage_lerp_values.lerp_1,
				[armor_types.berserker] = damage_lerp_values.lerp_0_7,
				[armor_types.super_armor] = damage_lerp_values.lerp_0_3,
				[armor_types.disgustingly_resilient] = damage_lerp_values.lerp_1,
				[armor_types.void_shield] = damage_lerp_values.lerp_0_25,
			},
		},
	},
	damage_type = damage_types.crossbow_p1_stake_holy,
	gibbing_power = gibbing_power.always,
	gibbing_type = gibbing_types.ballistic,
	wounds_template = WoundsTemplates.crossbow_bolt,
	on_kill_area_suppression = {
		distance = 5,
		suppression_value = 2,
	},
	gib_push_force = GibbingSettings.gib_push_force.ranged_heavy,
	pinning_configuration = {
		pin_listening_time = 2,
		pin_direction_to_surface_normal_margin = math.cos(1.571),
	},
	power_distribution = {
		attack = {
			650,
			1200,
		},
		impact = {
			10,
			18,
		},
	},
	targets = {
		{
			power_distribution = {
				attack = {
					1300,
					2500,
				},
				impact = {
					15,
					25,
				},
			},
		},
		{
			power_distribution = {
				attack = {
					800,
					1800,
				},
				impact = {
					14,
					23,
				},
			},
		},
		{
			power_distribution = {
				attack = {
					700,
					1400,
				},
				impact = {
					12,
					20,
				},
			},
		},
		default_target = {
			crit_boost = 0.5,
			boost_curve = PowerLevelSettings.boost_curves.default,
			finesse_boost = {
				[armor_types.unarmored] = 0.85,
				[armor_types.armored] = 0.85,
				[armor_types.resistant] = 0.85,
				[armor_types.player] = 0.85,
				[armor_types.berserker] = 0.85,
				[armor_types.super_armor] = 0.85,
				[armor_types.disgustingly_resilient] = 0.85,
				[armor_types.void_shield] = 0.5,
			},
			boost_curve_multiplier_finesse = {
				0.5,
				1,
			},
		},
	},
}
damage_templates.crossbow_weapon_special = {
	is_push = true,
	stagger_category = "melee",
	stagger_override = "medium",
	power_distribution = {
		attack = 20,
		impact = 11,
	},
	cleave_distribution = light_cleave,
	armor_damage_modifier = {
		attack = {
			[armor_types.unarmored] = 1.3,
			[armor_types.armored] = 0.3,
			[armor_types.resistant] = 0.5,
			[armor_types.player] = 0,
			[armor_types.berserker] = 0.8,
			[armor_types.super_armor] = 0,
			[armor_types.disgustingly_resilient] = 1,
			[armor_types.void_shield] = 0.5,
		},
		impact = {
			[armor_types.unarmored] = 1.25,
			[armor_types.armored] = 1,
			[armor_types.resistant] = 1,
			[armor_types.player] = 0,
			[armor_types.berserker] = 0.7,
			[armor_types.super_armor] = 0.5,
			[armor_types.disgustingly_resilient] = 1,
			[armor_types.void_shield] = 0,
		},
	},
	gibbing_power = gibbing_power.always,
	gibbing_type = gibbing_types.default,
	targets = {
		default_target = {},
	},
}

return {
	base_templates = damage_templates,
	overrides = overrides,
}
