-- chunkname: @scripts/settings/damage/damage_profiles/buff_damage_profile_templates.lua

local ArmorSettings = require("scripts/settings/damage/armor_settings")
local DamageProfileSettings = require("scripts/settings/damage/damage_profile_settings")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local GibbingSettings = require("scripts/settings/gibbing/gibbing_settings")
local PowerLevelSettings = require("scripts/settings/damage/power_level_settings")
local armor_types = ArmorSettings.types
local damage_types = DamageSettings.damage_types
local damage_lerp_values = DamageProfileSettings.damage_lerp_values
local gibbing_power = GibbingSettings.gibbing_power
local gibbing_types = GibbingSettings.gibbing_types
local damage_templates = {}
local overrides = {}

table.make_unique(damage_templates)
table.make_unique(overrides)

local burninating_adm = {
	[armor_types.unarmored] = 1.5,
	[armor_types.armored] = 1,
	[armor_types.resistant] = 1.5,
	[armor_types.player] = 0.125,
	[armor_types.berserker] = 1,
	[armor_types.super_armor] = 0.2,
	[armor_types.disgustingly_resilient] = 1.25,
	[armor_types.void_shield] = 1,
}
local burninating_warp_adm = {
	[armor_types.unarmored] = 1.5,
	[armor_types.armored] = 1.5,
	[armor_types.resistant] = 1.5,
	[armor_types.player] = 0.125,
	[armor_types.berserker] = 1,
	[armor_types.super_armor] = 0.25,
	[armor_types.disgustingly_resilient] = 1.25,
	[armor_types.void_shield] = 1,
}
local burninating_barrel_adm = {
	[armor_types.unarmored] = 2,
	[armor_types.armored] = 1.75,
	[armor_types.resistant] = 1.5,
	[armor_types.player] = 0.5,
	[armor_types.berserker] = 2,
	[armor_types.super_armor] = 0.1,
	[armor_types.disgustingly_resilient] = 2.25,
	[armor_types.void_shield] = 2,
}
local phosphor_burninating_adm = {
	[armor_types.unarmored] = 1,
	[armor_types.armored] = 1,
	[armor_types.resistant] = 1,
	[armor_types.player] = 0.125,
	[armor_types.berserker] = 1,
	[armor_types.super_armor] = 0.1,
	[armor_types.disgustingly_resilient] = 1,
	[armor_types.void_shield] = 1,
}
local bleeding_adm = {
	[armor_types.unarmored] = 0.5,
	[armor_types.armored] = 0.75,
	[armor_types.resistant] = 0.75,
	[armor_types.player] = 1,
	[armor_types.berserker] = 1,
	[armor_types.super_armor] = 0.25,
	[armor_types.disgustingly_resilient] = 0.5,
	[armor_types.void_shield] = 1,
}
local corruptor_corruption_adm = {
	[armor_types.unarmored] = 0,
	[armor_types.armored] = 0,
	[armor_types.resistant] = 0,
	[armor_types.player] = 0.1,
	[armor_types.berserker] = 0,
	[armor_types.super_armor] = 0,
	[armor_types.disgustingly_resilient] = 0,
	[armor_types.void_shield] = 0,
}
local toxin_adm = {
	[armor_types.unarmored] = 2.5,
	[armor_types.armored] = 1.5,
	[armor_types.resistant] = 0.9,
	[armor_types.player] = 0.125,
	[armor_types.berserker] = 2,
	[armor_types.super_armor] = 0.9,
	[armor_types.disgustingly_resilient] = 0.9,
	[armor_types.void_shield] = 0.1,
}

damage_templates.liquid_area_fire_burning = {
	ignore_shield = true,
	ignore_toughness = true,
	override_allow_friendly_fire = true,
	stagger_category = "melee",
	armor_damage_modifier = {
		attack = burninating_adm,
		impact = burninating_adm,
	},
	power_distribution = {
		attack = 40,
		impact = 0,
	},
	cleave_distribution = {
		attack = 0.125,
		impact = 0,
	},
	suppression_value = {
		100,
		100,
	},
	on_kill_area_suppression = {
		suppression_value = {
			1,
			2,
		},
		distance = {
			3,
			5,
		},
	},
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
}
damage_templates.liquid_area_fire_burning_barrel = {
	disorientation_type = "burninating",
	ignore_shield = true,
	ignore_toughness = true,
	ogryn_disorientation_type = "burninating",
	override_allow_friendly_fire = true,
	stagger_category = "melee",
	armor_damage_modifier = {
		attack = burninating_barrel_adm,
		impact = burninating_barrel_adm,
	},
	power_distribution = {
		attack = 20,
		impact = 0,
	},
	cleave_distribution = {
		attack = 0.125,
		impact = 0,
	},
	suppression_value = {
		100,
		100,
	},
	on_kill_area_suppression = {
		suppression_value = {
			1,
			2,
		},
		distance = {
			3,
			5,
		},
	},
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
}
damage_templates.flame_grenade_liquid_area_fire_burning = {
	ignore_shield = true,
	ignore_toughness = true,
	override_allow_friendly_fire = true,
	stagger_category = "melee",
	armor_damage_modifier = {
		attack = {
			[armor_types.unarmored] = 2,
			[armor_types.armored] = 1.5,
			[armor_types.resistant] = 3.5,
			[armor_types.player] = 0.125,
			[armor_types.berserker] = 2,
			[armor_types.super_armor] = 0.1,
			[armor_types.disgustingly_resilient] = 2,
			[armor_types.void_shield] = 1,
		},
		impact = burninating_adm,
	},
	power_distribution = {
		attack = 50,
		impact = 0,
	},
	cleave_distribution = {
		attack = 0.125,
		impact = 0,
	},
	suppression_value = {
		100,
		100,
	},
	on_kill_area_suppression = {
		suppression_value = {
			1,
			2,
		},
		distance = {
			3,
			5,
		},
	},
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
}
damage_templates.grenadier_liquid_fire_burning = {
	disorientation_type = "burninating",
	ignore_shield = true,
	ogryn_disorientation_type = "burninating",
	stagger_category = "melee",
	toughness_disorientation_type = "toughness_burning",
	toughness_multiplier = 4,
	armor_damage_modifier = {
		attack = DamageProfileSettings.flat_one_armor_mod,
		impact = DamageProfileSettings.flat_one_armor_mod,
	},
	power_distribution = {
		attack = 30,
		impact = 0,
	},
	cleave_distribution = {
		attack = 0.125,
		impact = 0,
	},
	suppression_value = {
		5,
		10,
	},
	on_kill_area_suppression = {
		suppression_value = {
			1,
			2,
		},
		distance = {
			3,
			5,
		},
	},
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
}
damage_templates.cultist_flamer_liquid_fire_burning = {
	disorientation_type = "burninating",
	ignore_shield = true,
	ogryn_disorientation_type = "burninating",
	stagger_category = "melee",
	toughness_disorientation_type = "toughness_burning",
	toughness_multiplier = 4,
	armor_damage_modifier = {
		attack = DamageProfileSettings.flat_one_armor_mod,
		impact = DamageProfileSettings.flat_one_armor_mod,
	},
	power_distribution = {
		attack = 30,
		impact = 0,
	},
	cleave_distribution = {
		attack = 0.125,
		impact = 0,
	},
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
}
damage_templates.renegade_flamer_liquid_fire_burning = {
	disorientation_type = "burninating",
	ignore_shield = true,
	ogryn_disorientation_type = "burninating",
	stagger_category = "melee",
	toughness_disorientation_type = "toughness_burning",
	toughness_multiplier = 4,
	armor_damage_modifier = {
		attack = DamageProfileSettings.flat_one_armor_mod,
		impact = DamageProfileSettings.flat_one_armor_mod,
	},
	power_distribution = {
		attack = 30,
		impact = 0,
	},
	cleave_distribution = {
		attack = 0.125,
		impact = 0,
	},
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
}
damage_templates.burning = {
	disorientation_type = "burninating",
	ignore_shield = true,
	is_buff_damage = true,
	ogryn_disorientation_type = "burninating",
	stagger_category = "flamer",
	toughness_multiplier = 3,
	armor_damage_modifier = {
		attack = burninating_adm,
		impact = burninating_adm,
	},
	power_distribution = {
		attack = 400,
		impact = 0,
	},
	cleave_distribution = {
		attack = 0.125,
		impact = 0,
	},
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
	stat_buffs = {
		"burning_damage",
	},
}
damage_templates.phosphor_burning = {
	disorientation_type = "burninating",
	ignore_shield = true,
	is_buff_damage = true,
	ogryn_disorientation_type = "burninating",
	stagger_category = "flamer",
	toughness_multiplier = 3,
	armor_damage_modifier = {
		attack = phosphor_burninating_adm,
		impact = phosphor_burninating_adm,
	},
	power_distribution = {
		attack = 20,
		impact = 0,
	},
	cleave_distribution = {
		attack = 0.125,
		impact = 0,
	},
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
	stat_buffs = {
		"burning_damage",
	},
}

local PROMETHIUM_ADM = burninating_adm

damage_templates.promethium = {
	ignore_shield = true,
	stagger_category = "flamer",
	armor_damage_modifier = {
		attack = PROMETHIUM_ADM,
		impact = PROMETHIUM_ADM,
	},
	power_distribution = {
		attack = 450,
		impact = 0,
	},
	cleave_distribution = {
		attack = 0.125,
		impact = 0,
	},
	suppression_value = {
		100,
		100,
	},
	on_kill_area_suppression = {
		suppression_value = {
			1,
			2,
		},
		distance = {
			3,
			5,
		},
	},
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
}
damage_templates.corruptor_liquid_corruption = {
	ignore_toughness = true,
	permanent_damage_ratio = 1,
	stagger_category = "melee",
	armor_damage_modifier = {
		attack = corruptor_corruption_adm,
		impact = corruptor_corruption_adm,
	},
	power_distribution = {
		attack = 1,
		impact = 0,
	},
	cleave_distribution = {
		attack = 1,
		impact = 0,
	},
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
}
damage_templates.warpfire = {
	disorientation_type = "burninating",
	ignore_shield = true,
	is_buff_damage = true,
	ogryn_disorientation_type = "burninating",
	stagger_category = "flamer",
	toughness_multiplier = 3,
	armor_damage_modifier = {
		attack = burninating_warp_adm,
		impact = burninating_warp_adm,
	},
	power_distribution = {
		attack = 255,
		impact = 0,
	},
	cleave_distribution = {
		attack = 0.125,
		impact = 0,
	},
	damage_type = damage_types.warpfire,
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
}
damage_templates.bleeding = {
	ignore_shield = true,
	is_buff_damage = true,
	skip_minion_toughness = true,
	stagger_category = "flamer",
	toughness_multiplier = 3,
	armor_damage_modifier = {
		attack = bleeding_adm,
		impact = bleeding_adm,
	},
	power_distribution = {
		attack = 175,
		impact = 0,
	},
	cleave_distribution = {
		attack = 0.125,
		impact = 0,
	},
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
}
damage_templates.protectorate_force_field = {
	ignore_shield = true,
	stagger_category = "force_field",
	power_distribution = {
		attack = 0.15,
		impact = 0.01,
	},
	armor_damage_modifier = {
		attack = {
			[armor_types.unarmored] = 1,
			[armor_types.armored] = 1,
			[armor_types.resistant] = 1,
			[armor_types.player] = 1,
			[armor_types.berserker] = 1,
			[armor_types.super_armor] = 1,
			[armor_types.disgustingly_resilient] = 1,
			[armor_types.void_shield] = 0,
		},
		impact = {
			[armor_types.unarmored] = 1,
			[armor_types.armored] = 1,
			[armor_types.resistant] = 1,
			[armor_types.player] = 1,
			[armor_types.berserker] = 1,
			[armor_types.super_armor] = 1,
			[armor_types.disgustingly_resilient] = 1,
			[armor_types.void_shield] = 1,
		},
	},
	targets = {
		default_target = {},
	},
}
damage_templates.ogryn_bonebreaker_ally_damage = {
	ignore_toughness = true,
	stagger_category = "melee",
	power_distribution = {
		attack = 500,
		impact = 0,
	},
	targets = {
		default_target = {},
	},
}
damage_templates.ogryn_bonebreaker_ally_damage_permanent = {
	ignore_toughness = true,
	permanent_damage_ratio = 1,
	stagger_category = "melee",
	power_distribution = {
		attack = 500,
		impact = 0,
	},
	targets = {
		default_target = {},
	},
}
damage_templates.killing_blow = {
	ignore_shield = true,
	stagger_category = "melee",
	power_distribution = {
		attack = 0,
		impact = 0,
	},
	targets = {
		default_target = {},
	},
}
damage_templates.chain_lightning_killing_blow = {
	ignore_shield = true,
	random_gib_hitzone = true,
	stagger_category = "sticky",
	power_distribution = {
		attack = 0,
		impact = 0,
	},
	targets = {
		default_target = {},
	},
	damage_type = damage_types.electrocution,
	gibbing_power = gibbing_power.infinite,
	gibbing_type = gibbing_types.warp_lightning,
	gib_push_force = GibbingSettings.gib_push_force.ranged_heavy,
}
damage_templates.trait_powersword_2h_p1_trade_overheat_lockout_for_damage = {
	disorientation_type = "trait_bespoke_powersword_2h_p1_trade_overheat_lockout_for_damage",
	ignore_shield = true,
	ogryn_disorientation_type = "trait_bespoke_powersword_2h_p1_trade_overheat_lockout_for_damage",
	stagger_category = "melee",
	toughness_disorientation_type = "trait_bespoke_powersword_2h_p1_trade_overheat_lockout_for_damage",
	toughness_multiplier = 2.5,
	armor_damage_modifier = {
		attack = {
			[armor_types.unarmored] = 0,
			[armor_types.armored] = 0,
			[armor_types.resistant] = 0,
			[armor_types.player] = 0.1,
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
		attack = 10,
		impact = 0,
	},
	cleave_distribution = {
		attack = 1,
		impact = 0,
	},
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
}
damage_templates.hordes_buff_damage_reflection_hit = {
	is_push = true,
	shield_override_stagger_strength = 20,
	stagger_category = "melee",
	power_distribution = {
		attack = 0.5,
		impact = {
			5,
			9,
		},
	},
	armor_damage_modifier = {
		attack = {
			[armor_types.unarmored] = 1,
			[armor_types.armored] = 1,
			[armor_types.resistant] = 1,
			[armor_types.player] = 0,
			[armor_types.berserker] = 1,
			[armor_types.super_armor] = 1,
			[armor_types.disgustingly_resilient] = 1,
			[armor_types.void_shield] = 1,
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
	targets = {
		default_target = {},
	},
}
damage_templates.hordes_buff_damage_reflection_push_hit = table.clone(damage_templates.hordes_buff_damage_reflection_hit)
damage_templates.hordes_buff_damage_reflection_push_hit.power_distribution.attack = 0
damage_templates.hordes_buff_high_damage_reflection_hit = table.clone(damage_templates.hordes_buff_damage_reflection_hit)
damage_templates.hordes_buff_high_damage_reflection_hit.power_distribution.attack = 120
damage_templates.live_event_saints_out_of_area_debuff_damage_template = {
	ignore_shield = true,
	ignore_toughness = true,
	permanent_damage_ratio = 1,
	skip_on_hit_proc = true,
	stagger_category = "melee",
	unblockable = true,
	power_distribution = {
		attack = 1,
		impact = 0,
	},
	damage_type = damage_types.corruption,
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
}
damage_templates.toxin_variant_1 = {
	disorientation_type = "burninating",
	ignore_rending = true,
	ignore_shield = true,
	is_buff_damage = true,
	ogryn_disorientation_type = "burninating",
	stagger_category = "flamer",
	toughness_multiplier = 3,
	armor_damage_modifier = {
		attack = toxin_adm,
		impact = toxin_adm,
	},
	power_distribution = {
		attack = 400,
		impact = 0,
	},
	cleave_distribution = {
		attack = 0.125,
		impact = 0,
	},
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
	stat_buffs = {
		"burning_damage",
	},
	power_stat_buffs = {
		"toxin_power",
	},
}
damage_templates.toxin_variant_2 = {
	disorientation_type = "burninating",
	ignore_rending = true,
	ignore_shield = true,
	is_buff_damage = true,
	ogryn_disorientation_type = "burninating",
	stagger_category = "flamer",
	toughness_multiplier = 3,
	armor_damage_modifier = {
		attack = toxin_adm,
		impact = toxin_adm,
	},
	power_distribution = {
		attack = 500,
		impact = 0,
	},
	cleave_distribution = {
		attack = 0.125,
		impact = 0,
	},
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
	stat_buffs = {
		"burning_damage",
	},
	power_stat_buffs = {
		"toxin_power",
	},
}
damage_templates.toxin_variant_3 = {
	disorientation_type = "burninating",
	ignore_rending = true,
	ignore_shield = false,
	is_buff_damage = true,
	ogryn_disorientation_type = "burninating",
	ragdoll_push_force = 10,
	stagger_category = "flamer",
	toughness_multiplier = 3,
	armor_damage_modifier = {
		attack = toxin_adm,
		impact = toxin_adm,
	},
	power_distribution = {
		attack = 350,
		impact = 0,
	},
	cleave_distribution = {
		attack = 0.125,
		impact = 0,
	},
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
	stat_buffs = {
		"burning_damage",
	},
	power_stat_buffs = {
		"toxin_power",
	},
}
damage_templates.horde_mode_self_propagating_toxin = {
	disorientation_type = "burninating",
	ignore_rending = true,
	ignore_shield = true,
	is_buff_damage = true,
	ogryn_disorientation_type = "burninating",
	stagger_category = "flamer",
	toughness_multiplier = 3,
	armor_damage_modifier = {
		attack = toxin_adm,
		impact = toxin_adm,
	},
	power_distribution = {
		attack = 200,
		impact = 0,
	},
	cleave_distribution = {
		attack = 0.125,
		impact = 0,
	},
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
	stat_buffs = {
		"burning_damage",
	},
	power_stat_buffs = {
		"toxin_power",
	},
}
damage_templates.broker_toxin_stacks_stun_interval = {
	ignore_shield = true,
	stagger_category = "sticky",
	armor_damage_modifier = {
		attack = {
			[armor_types.unarmored] = damage_lerp_values.lerp_0_5,
			[armor_types.armored] = damage_lerp_values.lerp_1,
			[armor_types.resistant] = damage_lerp_values.lerp_1,
			[armor_types.player] = damage_lerp_values.lerp_0_75,
			[armor_types.berserker] = damage_lerp_values.lerp_1,
			[armor_types.super_armor] = damage_lerp_values.lerp_1,
			[armor_types.disgustingly_resilient] = damage_lerp_values.lerp_0_5,
			[armor_types.void_shield] = damage_lerp_values.lerp_0_75,
		},
		impact = {
			[armor_types.unarmored] = damage_lerp_values.lerp_1,
			[armor_types.armored] = damage_lerp_values.lerp_2,
			[armor_types.resistant] = damage_lerp_values.lerp_1,
			[armor_types.player] = damage_lerp_values.lerp_1,
			[armor_types.berserker] = damage_lerp_values.lerp_1,
			[armor_types.super_armor] = damage_lerp_values.lerp_1_5,
			[armor_types.disgustingly_resilient] = damage_lerp_values.lerp_1,
			[armor_types.void_shield] = damage_lerp_values.lerp_1,
		},
	},
	cleave_distribution = {
		attack = 5,
		impact = 20,
	},
	power_distribution = {
		attack = 8,
		impact = 100,
	},
	damage_type = damage_types.electrocution,
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
	power_stat_buffs = {
		"toxin_power",
	},
}

local HOLY_ADMS = {
	[armor_types.unarmored] = 1,
	[armor_types.armored] = 1,
	[armor_types.resistant] = 1,
	[armor_types.player] = 1,
	[armor_types.berserker] = 1,
	[armor_types.super_armor] = 1,
	[armor_types.disgustingly_resilient] = 1,
	[armor_types.void_shield] = 1,
}

damage_templates.dauntless_holy_damage = {
	ignore_shield = true,
	is_buff_damage = true,
	stagger_category = "flamer",
	suppression_value = 100,
	cleave_distribution = {
		attack = 1,
		impact = 1,
	},
	armor_damage_modifier = {
		attack = HOLY_ADMS,
		impact = HOLY_ADMS,
	},
	power_distribution = {
		attack = 500,
		impact = 0,
	},
	on_kill_area_suppression = {
		suppression_value = {
			1,
			2,
		},
		distance = {
			3,
			5,
		},
	},
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
	stat_buffs = {
		"burning_damage",
	},
}
damage_templates.dauntless_holy_stun = {
	ignore_shield = true,
	ignore_stagger_reduction = true,
	stagger_category = "melee",
	armor_damage_modifier = {
		attack = {
			[armor_types.unarmored] = damage_lerp_values.lerp_0_8,
			[armor_types.armored] = damage_lerp_values.lerp_1_25,
			[armor_types.resistant] = damage_lerp_values.lerp_0_8,
			[armor_types.player] = damage_lerp_values.lerp_0_75,
			[armor_types.berserker] = damage_lerp_values.lerp_0_8,
			[armor_types.super_armor] = damage_lerp_values.lerp_1_25,
			[armor_types.disgustingly_resilient] = damage_lerp_values.lerp_0_75,
			[armor_types.void_shield] = damage_lerp_values.lerp_0_1,
		},
		impact = {
			[armor_types.unarmored] = damage_lerp_values.lerp_1,
			[armor_types.armored] = damage_lerp_values.lerp_2,
			[armor_types.resistant] = damage_lerp_values.lerp_1,
			[armor_types.player] = damage_lerp_values.lerp_1,
			[armor_types.berserker] = damage_lerp_values.lerp_1,
			[armor_types.super_armor] = damage_lerp_values.lerp_1_5,
			[armor_types.disgustingly_resilient] = damage_lerp_values.lerp_1,
			[armor_types.void_shield] = damage_lerp_values.lerp_1,
		},
	},
	cleave_distribution = {
		attack = 5,
		impact = 20,
	},
	power_distribution = {
		attack = 75,
		impact = 100,
	},
	damage_type = damage_types.burning,
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
}
damage_templates.hordes_dauntless_banner_ogryn_instakill = {
	damage_type = "grenade",
	ragdoll_push_force = 1250,
	stagger_category = "explosion",
	suppression_value = 10,
	armor_damage_modifier = {
		attack = DamageProfileSettings.default_armor_mod,
		impact = DamageProfileSettings.default_armor_mod,
	},
	power_distribution = {
		attack = 0.1,
		impact = 0.5,
	},
	cleave_distribution = {
		attack = 0.25,
		impact = 0.25,
	},
	gibbing_type = gibbing_types.explosion_holy,
	gibbing_power = gibbing_power.infinite,
	gib_push_force = GibbingSettings.gib_push_force.explosive_heavy,
	targets = {
		default_target = {
			boost_curve = PowerLevelSettings.boost_curves.default,
		},
	},
}

return {
	base_templates = damage_templates,
	overrides = overrides,
}
