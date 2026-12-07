-- chunkname: @scripts/settings/equipment/weapon_templates/flamer_pistols/settings_templates/flamer_pistol_damage_profile_templates.lua

local ArmorSettings = require("scripts/settings/damage/armor_settings")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local GibbingSettings = require("scripts/settings/gibbing/gibbing_settings")
local PowerLevelSettings = require("scripts/settings/damage/power_level_settings")
local armor_types = ArmorSettings.types
local damage_types = DamageSettings.damage_types
local gibbing_power = GibbingSettings.gibbing_power
local gibbing_types = GibbingSettings.gibbing_types
local damage_templates = {}
local overrides = {}

table.make_unique(damage_templates)
table.make_unique(overrides)

local assault_flamer_armor_mod = {
	near = {
		attack = {
			[armor_types.unarmored] = 2,
			[armor_types.armored] = 1,
			[armor_types.resistant] = 2,
			[armor_types.player] = 1,
			[armor_types.berserker] = 2.5,
			[armor_types.super_armor] = 0.1,
			[armor_types.disgustingly_resilient] = 1.5,
			[armor_types.void_shield] = 1,
		},
		impact = {
			[armor_types.unarmored] = 1,
			[armor_types.armored] = 0.75,
			[armor_types.resistant] = 0.75,
			[armor_types.player] = 1,
			[armor_types.berserker] = 1,
			[armor_types.super_armor] = 0.1,
			[armor_types.disgustingly_resilient] = 1,
			[armor_types.void_shield] = 1,
		},
	},
	far = {
		attack = {
			[armor_types.unarmored] = 1,
			[armor_types.armored] = 0.5,
			[armor_types.resistant] = 1,
			[armor_types.player] = 1,
			[armor_types.berserker] = 1,
			[armor_types.super_armor] = 0,
			[armor_types.disgustingly_resilient] = 0.7,
			[armor_types.void_shield] = 1,
		},
		impact = {
			[armor_types.unarmored] = 0.75,
			[armor_types.armored] = 0.1,
			[armor_types.resistant] = 0.3,
			[armor_types.player] = 0,
			[armor_types.berserker] = 0.5,
			[armor_types.super_armor] = 0.01,
			[armor_types.disgustingly_resilient] = 0.75,
			[armor_types.void_shield] = 0.5,
		},
	},
}
local assault_flamer_double_armor_mod = {
	near = {
		attack = {
			[armor_types.unarmored] = 3,
			[armor_types.armored] = 2,
			[armor_types.resistant] = 3,
			[armor_types.player] = 1,
			[armor_types.berserker] = 3.5,
			[armor_types.super_armor] = 0.75,
			[armor_types.disgustingly_resilient] = 2.5,
			[armor_types.void_shield] = 1,
		},
		impact = {
			[armor_types.unarmored] = 1.4,
			[armor_types.armored] = 1.25,
			[armor_types.resistant] = 1.25,
			[armor_types.player] = 1,
			[armor_types.berserker] = 1.25,
			[armor_types.super_armor] = 0.5,
			[armor_types.disgustingly_resilient] = 1.25,
			[armor_types.void_shield] = 1,
		},
	},
	far = {
		attack = {
			[armor_types.unarmored] = 1.2,
			[armor_types.armored] = 0.9,
			[armor_types.resistant] = 1.2,
			[armor_types.player] = 1,
			[armor_types.berserker] = 1.2,
			[armor_types.super_armor] = 0.4,
			[armor_types.disgustingly_resilient] = 1.1,
			[armor_types.void_shield] = 1,
		},
		impact = {
			[armor_types.unarmored] = 0.9,
			[armor_types.armored] = 0.5,
			[armor_types.resistant] = 0.75,
			[armor_types.player] = 0,
			[armor_types.berserker] = 0.75,
			[armor_types.super_armor] = 0.1,
			[armor_types.disgustingly_resilient] = 0.9,
			[armor_types.void_shield] = 0.5,
		},
	},
}
local assault_flamer_burst_armor_mod = {
	near = {
		attack = {
			[armor_types.unarmored] = 1,
			[armor_types.armored] = 1.75,
			[armor_types.resistant] = 1,
			[armor_types.player] = 1,
			[armor_types.berserker] = 1.5,
			[armor_types.super_armor] = 0.25,
			[armor_types.disgustingly_resilient] = 1.5,
			[armor_types.void_shield] = 1,
		},
		impact = {
			[armor_types.unarmored] = 1,
			[armor_types.armored] = 1,
			[armor_types.resistant] = 0.75,
			[armor_types.player] = 1,
			[armor_types.berserker] = 1,
			[armor_types.super_armor] = 0.1,
			[armor_types.disgustingly_resilient] = 1,
			[armor_types.void_shield] = 1,
		},
	},
	far = {
		attack = {
			[armor_types.unarmored] = 0.75,
			[armor_types.armored] = 0.75,
			[armor_types.resistant] = 0.5,
			[armor_types.player] = 1,
			[armor_types.berserker] = 1,
			[armor_types.super_armor] = 0,
			[armor_types.disgustingly_resilient] = 0.7,
			[armor_types.void_shield] = 1,
		},
		impact = {
			[armor_types.unarmored] = 1,
			[armor_types.armored] = 1,
			[armor_types.resistant] = 0.75,
			[armor_types.player] = 0.5,
			[armor_types.berserker] = 0.5,
			[armor_types.super_armor] = 0.01,
			[armor_types.disgustingly_resilient] = 1,
			[armor_types.void_shield] = 1,
		},
	},
}
local assault_flamer_burst_double_armor_mod = {
	near = {
		attack = {
			[armor_types.unarmored] = 1.2,
			[armor_types.armored] = 1.75,
			[armor_types.resistant] = 1.2,
			[armor_types.player] = 1,
			[armor_types.berserker] = 1.5,
			[armor_types.super_armor] = 0.5,
			[armor_types.disgustingly_resilient] = 1.75,
			[armor_types.void_shield] = 1,
		},
		impact = {
			[armor_types.unarmored] = 1.2,
			[armor_types.armored] = 1,
			[armor_types.resistant] = 1,
			[armor_types.player] = 1,
			[armor_types.berserker] = 1.2,
			[armor_types.super_armor] = 0.1,
			[armor_types.disgustingly_resilient] = 1.2,
			[armor_types.void_shield] = 1,
		},
	},
	far = {
		attack = {
			[armor_types.unarmored] = 0.9,
			[armor_types.armored] = 0.9,
			[armor_types.resistant] = 0.8,
			[armor_types.player] = 1,
			[armor_types.berserker] = 1.1,
			[armor_types.super_armor] = 0,
			[armor_types.disgustingly_resilient] = 0.9,
			[armor_types.void_shield] = 1,
		},
		impact = {
			[armor_types.unarmored] = 1,
			[armor_types.armored] = 1,
			[armor_types.resistant] = 0.8,
			[armor_types.player] = 0.5,
			[armor_types.berserker] = 0.9,
			[armor_types.super_armor] = 0.01,
			[armor_types.disgustingly_resilient] = 1,
			[armor_types.void_shield] = 1,
		},
	},
}

damage_templates.default_flamer_pistol_assault = {
	accumulative_stagger_strength_multiplier = 0.5,
	duration_scale_bonus = 0.5,
	gibbing_power = 0,
	ragdoll_push_force = 10,
	stagger_category = "flamer",
	suppression_value = 10,
	cleave_distribution = {
		attack = 0.1,
		impact = 0.1,
	},
	ranges = {
		max = 15,
		min = 5,
	},
	armor_damage_modifier_ranged = assault_flamer_armor_mod,
	damage_type = damage_types.burning,
	gibbing_type = gibbing_types.plasma,
	targets = {
		{
			power_distribution = {
				attack = {
					16,
					24,
				},
				impact = {
					1,
					2,
				},
			},
		},
		{
			power_distribution = {
				attack = {
					20,
					32,
				},
				impact = {
					2,
					4,
				},
			},
		},
		{
			power_distribution = {
				attack = {
					24,
					40,
				},
				impact = {
					3,
					6,
				},
			},
		},
		{
			power_distribution = {
				attack = {
					30,
					60,
				},
				impact = {
					4,
					8,
				},
			},
		},
		{
			power_distribution = {
				attack = {
					35,
					70,
				},
				impact = {
					6,
					12,
				},
			},
		},
		{
			power_distribution = {
				attack = {
					40,
					80,
				},
				impact = {
					10,
					15,
				},
			},
		},
		default_target = {
			power_distribution = {
				attack = {
					60,
					100,
				},
				impact = {
					10,
					15,
				},
			},
		},
	},
}
damage_templates.default_flamer_pistol_assault_double = {
	accumulative_stagger_strength_multiplier = 0.5,
	duration_scale_bonus = 0.5,
	gibbing_power = 0,
	ignore_stagger_reduction = true,
	ragdoll_push_force = 10,
	stagger_category = "flamer",
	suppression_value = 10,
	cleave_distribution = {
		attack = 0.1,
		impact = 0.1,
	},
	ranges = {
		max = 20,
		min = 10,
	},
	armor_damage_modifier_ranged = assault_flamer_double_armor_mod,
	damage_type = damage_types.burning,
	gibbing_type = gibbing_types.plasma,
	targets = {
		{
			power_distribution = {
				attack = {
					50,
					80,
				},
				impact = {
					2,
					4,
				},
			},
		},
		{
			power_distribution = {
				attack = {
					70,
					120,
				},
				impact = {
					3,
					5,
				},
			},
		},
		{
			power_distribution = {
				attack = {
					80,
					150,
				},
				impact = {
					4,
					7,
				},
			},
		},
		{
			power_distribution = {
				attack = {
					100,
					180,
				},
				impact = {
					5,
					9,
				},
			},
		},
		{
			power_distribution = {
				attack = {
					130,
					210,
				},
				impact = {
					7,
					14,
				},
			},
		},
		{
			power_distribution = {
				attack = {
					145,
					240,
				},
				impact = {
					11,
					16,
				},
			},
		},
		default_target = {
			power_distribution = {
				attack = {
					160,
					260,
				},
				impact = {
					12,
					18,
				},
			},
		},
	},
}
damage_templates.default_flamer_pistol_assault_burst = {
	duration_scale_bonus = 0.1,
	gibbing_power = 0,
	ignore_stagger_reduction = true,
	ragdoll_push_force = 12,
	stagger_category = "flamer",
	suppression_value = 5,
	cleave_distribution = {
		attack = 0.1,
		impact = 0.1,
	},
	ranges = {
		max = 15,
		min = 5,
	},
	armor_damage_modifier_ranged = assault_flamer_burst_armor_mod,
	damage_type = damage_types.burning,
	gibbing_type = gibbing_types.plasma,
	power_distribution = {
		attack = {
			5,
			15,
		},
		impact = {
			5,
			10,
		},
	},
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
			power_distribution = {
				attack = {
					15,
					30,
				},
				impact = {
					10,
					15,
				},
			},
		},
	},
}
damage_templates.default_flamer_pistol_assault_burst_double = {
	duration_scale_bonus = 0.1,
	gibbing_power = 0,
	ignore_stagger_reduction = true,
	ragdoll_push_force = 12,
	stagger_category = "flamer",
	suppression_value = 5,
	cleave_distribution = {
		attack = 0.1,
		impact = 0.1,
	},
	ranges = {
		max = 24,
		min = 14,
	},
	armor_damage_modifier_ranged = assault_flamer_burst_double_armor_mod,
	damage_type = damage_types.burning,
	gibbing_type = gibbing_types.plasma,
	power_distribution = {
		attack = {
			5,
			15,
		},
		impact = {
			5,
			10,
		},
	},
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
			power_distribution = {
				attack = {
					45,
					90,
				},
				impact = {
					25,
					45,
				},
			},
		},
	},
}
damage_templates.flamer_pistol_weapon_special_push = {
	is_push = true,
	stagger_category = "melee",
	weapon_special = true,
	power_distribution = {
		attack = 30,
		impact = 15,
	},
	armor_damage_modifier = {
		attack = {
			[armor_types.unarmored] = 0.8,
			[armor_types.armored] = 0.3,
			[armor_types.resistant] = 0.5,
			[armor_types.player] = 0,
			[armor_types.berserker] = 0.6,
			[armor_types.super_armor] = 0,
			[armor_types.disgustingly_resilient] = 1,
			[armor_types.void_shield] = 0.1,
		},
		impact = {
			[armor_types.unarmored] = 1.25,
			[armor_types.armored] = 1,
			[armor_types.resistant] = 1,
			[armor_types.player] = 0,
			[armor_types.berserker] = 0.5,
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
damage_templates.flamer_pistol_weapon_special_push_outer = {
	is_push = true,
	stagger_category = "melee",
	power_distribution = {
		attack = 10,
		impact = 10,
	},
	armor_damage_modifier = {
		attack = {
			[armor_types.unarmored] = 0,
			[armor_types.armored] = 0,
			[armor_types.resistant] = 0,
			[armor_types.player] = 0,
			[armor_types.berserker] = 0,
			[armor_types.super_armor] = 0,
			[armor_types.disgustingly_resilient] = 1,
			[armor_types.void_shield] = 0,
		},
		impact = {
			[armor_types.unarmored] = 1,
			[armor_types.armored] = 1,
			[armor_types.resistant] = 1,
			[armor_types.player] = 0,
			[armor_types.berserker] = 0.5,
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
