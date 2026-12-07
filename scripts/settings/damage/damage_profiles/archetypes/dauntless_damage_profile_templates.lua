-- chunkname: @scripts/settings/damage/damage_profiles/archetypes/dauntless_damage_profile_templates.lua

local ArmorSettings = require("scripts/settings/damage/armor_settings")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local GibbingSettings = require("scripts/settings/gibbing/gibbing_settings")
local PowerLevelSettings = require("scripts/settings/damage/power_level_settings")
local armor_types = ArmorSettings.types
local damage_types = DamageSettings.damage_types
local gib_push_force = GibbingSettings.gib_push_force
local gibbing_power = GibbingSettings.gibbing_power
local gibbing_types = GibbingSettings.gibbing_types
local damage_templates = {}
local overrides = {}

table.make_unique(damage_templates)
table.make_unique(overrides)

damage_templates.dauntless_buff_drone = {
	damage_type = "kinetic",
	ragdoll_push_force = 500,
	shield_override_stagger_strength = 0,
	stagger_category = "flamer",
	suppression_type = "ability",
	suppression_value = 0,
	armor_damage_modifier = {
		attack = {
			[armor_types.unarmored] = 0,
			[armor_types.armored] = 0,
			[armor_types.resistant] = 0,
			[armor_types.player] = 0,
			[armor_types.berserker] = 0,
			[armor_types.super_armor] = 0,
			[armor_types.disgustingly_resilient] = 0,
			[armor_types.void_shield] = 0,
		},
		impact = {
			[armor_types.unarmored] = 1,
			[armor_types.armored] = 1,
			[armor_types.resistant] = 3,
			[armor_types.player] = 1,
			[armor_types.berserker] = 1,
			[armor_types.super_armor] = 2,
			[armor_types.disgustingly_resilient] = 1,
			[armor_types.void_shield] = 1,
		},
	},
	power_distribution = {
		attack = 0,
		impact = 35,
	},
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
	no_immune_time_stagger_categories = {
		light = true,
		medium = true,
	},
}
damage_templates.dauntless_whip = {
	gibbing_power = 0,
	ignore_shield = true,
	ignore_stagger_reduction = true,
	stagger_category = "melee",
	stagger_duration_modifier = 1.5,
	suppression_type = "ability",
	suppression_value = 30,
	power_distribution = {
		attack = 75,
		impact = 75,
	},
	armor_damage_modifier = {
		attack = {
			[armor_types.unarmored] = 0.5,
			[armor_types.armored] = 0.75,
			[armor_types.resistant] = 1,
			[armor_types.player] = 1,
			[armor_types.berserker] = 0.75,
			[armor_types.super_armor] = 1,
			[armor_types.disgustingly_resilient] = 0.5,
			[armor_types.void_shield] = 1,
		},
		impact = {
			[armor_types.unarmored] = 0.5,
			[armor_types.armored] = 0.75,
			[armor_types.resistant] = 1,
			[armor_types.player] = 1,
			[armor_types.berserker] = 0.75,
			[armor_types.super_armor] = 1,
			[armor_types.disgustingly_resilient] = 0.5,
			[armor_types.void_shield] = 1,
		},
	},
	no_immune_time_stagger_categories = {
		light = true,
		medium = true,
	},
	damage_type = damage_types.dauntless_whip,
	targets = {
		default_target = {},
	},
}
damage_templates.dauntless_whip_flay = {
	gibbing_power = 0,
	ignore_shield = true,
	ignore_stagger_reduction = true,
	stagger_category = "melee",
	stagger_duration_modifier = 1.5,
	suppression_type = "ability",
	suppression_value = 30,
	power_distribution = {
		attack = 125,
		impact = 150,
	},
	armor_damage_modifier = {
		attack = {
			[armor_types.unarmored] = 0.5,
			[armor_types.armored] = 0.75,
			[armor_types.resistant] = 1,
			[armor_types.player] = 1,
			[armor_types.berserker] = 0.75,
			[armor_types.super_armor] = 1,
			[armor_types.disgustingly_resilient] = 0.5,
			[armor_types.void_shield] = 1,
		},
		impact = {
			[armor_types.unarmored] = 1,
			[armor_types.armored] = 1.25,
			[armor_types.resistant] = 1.75,
			[armor_types.player] = 1,
			[armor_types.berserker] = 1.25,
			[armor_types.super_armor] = 1,
			[armor_types.disgustingly_resilient] = 1,
			[armor_types.void_shield] = 1,
		},
	},
	no_immune_time_stagger_categories = {
		light = true,
		medium = true,
	},
	damage_type = damage_types.dauntless_whip,
	targets = {
		default_target = {},
	},
}
damage_templates.dauntless_whip_electrocution = {
	ignore_shield = true,
	stagger_category = "sticky",
	armor_damage_modifier = {
		attack = {
			[armor_types.unarmored] = 0.5,
			[armor_types.armored] = 1,
			[armor_types.resistant] = 1,
			[armor_types.player] = 0.75,
			[armor_types.berserker] = 1,
			[armor_types.super_armor] = 1,
			[armor_types.disgustingly_resilient] = 0.5,
			[armor_types.void_shield] = 0.75,
		},
		impact = {
			[armor_types.unarmored] = 1,
			[armor_types.armored] = 2,
			[armor_types.resistant] = 1,
			[armor_types.player] = 1,
			[armor_types.berserker] = 1,
			[armor_types.super_armor] = 1.5,
			[armor_types.disgustingly_resilient] = 1,
			[armor_types.void_shield] = 1,
		},
	},
	cleave_distribution = {
		attack = 5,
		impact = 20,
	},
	power_distribution = {
		attack = 25,
		impact = 100,
	},
	damage_type = damage_types.electrocution,
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
}
damage_templates.dauntless_generic_shout = {
	gibbing_power = 0,
	stagger_category = "melee",
	stagger_duration_modifier = 1.5,
	suppression_type = "ability",
	suppression_value = 30,
	power_distribution = {
		attack = 0,
		impact = 15,
	},
	armor_damage_modifier = {
		attack = {
			[armor_types.unarmored] = 1,
			[armor_types.armored] = 1,
			[armor_types.resistant] = 1,
			[armor_types.player] = 1,
			[armor_types.berserker] = 0.5,
			[armor_types.super_armor] = 0,
			[armor_types.disgustingly_resilient] = 0,
			[armor_types.void_shield] = 0,
		},
		impact = {
			[armor_types.unarmored] = 5,
			[armor_types.armored] = 5,
			[armor_types.resistant] = 5,
			[armor_types.player] = 5,
			[armor_types.berserker] = 5,
			[armor_types.super_armor] = 5,
			[armor_types.disgustingly_resilient] = 5,
			[armor_types.void_shield] = 5,
		},
	},
	targets = {
		default_target = {},
	},
}
damage_templates.dauntless_generic_explosion = {
	damage_type = "kinetic",
	ignore_stagger_reduction = true,
	ragdoll_push_force = 500,
	shield_override_stagger_strength = 0,
	stagger_category = "explosion",
	suppression_value = 500,
	cleave_distribution = {
		attack = 0,
		impact = 0.15,
	},
	armor_damage_modifier = {
		attack = {
			[armor_types.unarmored] = 0,
			[armor_types.armored] = 0,
			[armor_types.resistant] = 0,
			[armor_types.player] = 0,
			[armor_types.berserker] = 0,
			[armor_types.super_armor] = 0,
			[armor_types.disgustingly_resilient] = 0,
			[armor_types.void_shield] = 0,
		},
		impact = {
			[armor_types.unarmored] = 1,
			[armor_types.armored] = 1,
			[armor_types.resistant] = 3,
			[armor_types.player] = 1,
			[armor_types.berserker] = 2,
			[armor_types.super_armor] = 2,
			[armor_types.disgustingly_resilient] = 1,
			[armor_types.void_shield] = 1,
		},
	},
	power_distribution = {
		attack = 0,
		impact = 15,
	},
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
	gibbing_type = gibbing_types.explosion,
	gibbing_power = gibbing_power.light,
	gib_push_force = gib_push_force.explosive,
}
damage_templates.dauntless_keystone_radiance_aoe_push_explosion = {
	damage_type = "buff",
	ignore_stagger_reduction = true,
	ragdoll_push_force = 0,
	shield_override_stagger_strength = 0,
	stagger_category = "explosion",
	suppression_value = 10,
	cleave_distribution = {
		attack = 0,
		impact = 0.15,
	},
	armor_damage_modifier = {
		attack = {
			[armor_types.unarmored] = 0,
			[armor_types.armored] = 0,
			[armor_types.resistant] = 0,
			[armor_types.player] = 0,
			[armor_types.berserker] = 0,
			[armor_types.super_armor] = 0,
			[armor_types.disgustingly_resilient] = 0,
			[armor_types.void_shield] = 0,
		},
		impact = {
			[armor_types.unarmored] = 1,
			[armor_types.armored] = 1,
			[armor_types.resistant] = 3,
			[armor_types.player] = 1,
			[armor_types.berserker] = 2,
			[armor_types.super_armor] = 2,
			[armor_types.disgustingly_resilient] = 1,
			[armor_types.void_shield] = 1,
		},
	},
	power_distribution = {
		attack = 0,
		impact = 10,
	},
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
	gibbing_type = gibbing_types.explosion,
	gibbing_power = gibbing_power.medium,
}
damage_templates.dauntless_keystone_radiance_aoe_burn_explosion = {
	damage_type = "buff",
	ragdoll_push_force = 0,
	shield_override_stagger_strength = 0,
	stagger_category = "explosion",
	suppression_value = 0,
	cleave_distribution = {
		attack = 0,
		impact = 0,
	},
	armor_damage_modifier = {
		attack = {
			[armor_types.unarmored] = 0,
			[armor_types.armored] = 0,
			[armor_types.resistant] = 0,
			[armor_types.player] = 0,
			[armor_types.berserker] = 0,
			[armor_types.super_armor] = 0,
			[armor_types.disgustingly_resilient] = 0,
			[armor_types.void_shield] = 0,
		},
		impact = {
			[armor_types.unarmored] = 0,
			[armor_types.armored] = 0,
			[armor_types.resistant] = 0,
			[armor_types.player] = 0,
			[armor_types.berserker] = 0,
			[armor_types.super_armor] = 0,
			[armor_types.disgustingly_resilient] = 0,
			[armor_types.void_shield] = 0,
		},
	},
	power_distribution = {
		attack = 0,
		impact = 0,
	},
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
	gibbing_type = gibbing_types.explosion,
	gibbing_power = gibbing_power.medium,
}
damage_templates.hordes_buff_dauntless_prayer_explodes_on_expire = {
	damage_type = "buff",
	ignore_stagger_reduction = true,
	ragdoll_push_force = 0,
	shield_override_stagger_strength = 0,
	stagger_category = "explosion",
	suppression_value = 10,
	cleave_distribution = {
		attack = 0,
		impact = 0.15,
	},
	armor_damage_modifier = {
		attack = {
			[armor_types.unarmored] = 0,
			[armor_types.armored] = 0,
			[armor_types.resistant] = 0,
			[armor_types.player] = 0,
			[armor_types.berserker] = 0,
			[armor_types.super_armor] = 0,
			[armor_types.disgustingly_resilient] = 0,
			[armor_types.void_shield] = 0,
		},
		impact = {
			[armor_types.unarmored] = 1,
			[armor_types.armored] = 1,
			[armor_types.resistant] = 3,
			[armor_types.player] = 1,
			[armor_types.berserker] = 2,
			[armor_types.super_armor] = 2,
			[armor_types.disgustingly_resilient] = 1,
			[armor_types.void_shield] = 1,
		},
	},
	power_distribution = {
		attack = 0,
		impact = 15,
	},
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
	gibbing_type = gibbing_types.explosion,
	gibbing_power = gibbing_power.medium,
}

return {
	base_templates = damage_templates,
	overrides = overrides,
}
