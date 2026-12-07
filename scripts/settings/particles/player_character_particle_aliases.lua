-- chunkname: @scripts/settings/particles/player_character_particle_aliases.lua

local ArmorSettings = require("scripts/settings/damage/armor_settings")
local armor_types = ArmorSettings.types
local hit_effect_types = ArmorSettings.hit_effect_types
local particles = {
	melee_sticky_loop = {
		switch = {
			"wielded_weapon_template",
			"armor_type",
		},
		particles = {
			default = "content/fx/particles/impacts/weapons/force_sword/force_sword_stuck_looping",
			chainsword_p1_m1 = {
				default = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.unarmored] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.resistant] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.player] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.berserker] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.armored] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.super_armor] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[armor_types.disgustingly_resilient] = "content/fx/particles/impacts/flesh/poxwalker_blood_chainsword_loop_01",
				[armor_types.void_shield] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_void_shield_01",
				[hit_effect_types.prop_druglab_tank] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_ice_chunk] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_train_cogitator] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_electrical_fusebox_01] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
			},
			chainsword_p1_m2 = {
				default = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.unarmored] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.resistant] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.player] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.berserker] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.armored] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.super_armor] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[armor_types.disgustingly_resilient] = "content/fx/particles/impacts/flesh/poxwalker_blood_chainsword_loop_01",
				[armor_types.void_shield] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_void_shield_01",
				[hit_effect_types.prop_druglab_tank] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_ice_chunk] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_train_cogitator] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_electrical_fusebox_01] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
			},
			chainsword_p1_m3 = {
				default = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.unarmored] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.resistant] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.player] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.berserker] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.armored] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.super_armor] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[armor_types.disgustingly_resilient] = "content/fx/particles/impacts/flesh/poxwalker_blood_chainsword_loop_01",
				[armor_types.void_shield] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_void_shield_01",
				[hit_effect_types.prop_druglab_tank] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_ice_chunk] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_train_cogitator] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_electrical_fusebox_01] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
			},
			chainsword_2h_p1_m1 = {
				default = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.unarmored] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.resistant] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.player] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.berserker] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.armored] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.super_armor] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[armor_types.disgustingly_resilient] = "content/fx/particles/impacts/flesh/poxwalker_blood_chainsword_loop_01",
				[armor_types.void_shield] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_void_shield_01",
				[hit_effect_types.prop_druglab_tank] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_ice_chunk] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_train_cogitator] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_electrical_fusebox_01] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
			},
			chainsword_2h_p1_m2 = {
				default = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.unarmored] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.resistant] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.player] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.berserker] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.armored] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.super_armor] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[armor_types.disgustingly_resilient] = "content/fx/particles/impacts/flesh/poxwalker_blood_chainsword_loop_01",
				[armor_types.void_shield] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_void_shield_01",
				[hit_effect_types.prop_druglab_tank] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_ice_chunk] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_train_cogitator] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_electrical_fusebox_01] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
			},
			chainsword_2h_p1_m3 = {
				default = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.unarmored] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.resistant] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.player] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.berserker] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.armored] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.super_armor] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[armor_types.disgustingly_resilient] = "content/fx/particles/impacts/flesh/poxwalker_blood_chainsword_loop_01",
				[armor_types.void_shield] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_void_shield_01",
				[hit_effect_types.prop_druglab_tank] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_ice_chunk] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_train_cogitator] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_electrical_fusebox_01] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
			},
			chainsword_2h_p2_m1 = {
				default = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.unarmored] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.resistant] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.player] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.berserker] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.armored] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.super_armor] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[armor_types.disgustingly_resilient] = "content/fx/particles/impacts/flesh/poxwalker_blood_chainsword_loop_01",
				[armor_types.void_shield] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_void_shield_01",
				[hit_effect_types.prop_druglab_tank] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_ice_chunk] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_train_cogitator] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_electrical_fusebox_01] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
			},
			chainaxe_p1_m1 = {
				default = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.unarmored] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.resistant] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.player] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.berserker] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.armored] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.super_armor] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[armor_types.disgustingly_resilient] = "content/fx/particles/impacts/flesh/poxwalker_blood_chainsword_loop_01",
				[armor_types.void_shield] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_void_shield_01",
				[hit_effect_types.prop_druglab_tank] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_ice_chunk] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_train_cogitator] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_electrical_fusebox_01] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
			},
			chainaxe_p1_m2 = {
				default = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.unarmored] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.resistant] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.player] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.berserker] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.armored] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.super_armor] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[armor_types.disgustingly_resilient] = "content/fx/particles/impacts/flesh/poxwalker_blood_chainsword_loop_01",
				[armor_types.void_shield] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_void_shield_01",
				[hit_effect_types.prop_druglab_tank] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_ice_chunk] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_train_cogitator] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_electrical_fusebox_01] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
			},
			chainaxe_p1_m3 = {
				default = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.unarmored] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.resistant] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.player] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.berserker] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.armored] = "content/fx/particles/impacts/flesh/blood_chainsword_loop_01",
				[armor_types.super_armor] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[armor_types.disgustingly_resilient] = "content/fx/particles/impacts/flesh/poxwalker_blood_chainsword_loop_01",
				[armor_types.void_shield] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_void_shield_01",
				[hit_effect_types.prop_druglab_tank] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_ice_chunk] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_train_cogitator] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
				[hit_effect_types.prop_electrical_fusebox_01] = "content/fx/particles/impacts/weapons/chainsword/chainsword_grinding_sparks_loop_01",
			},
			powermaul_p1_m1 = {
				default = "content/fx/particles/enemies/buff_chainlightning",
			},
			powermaul_p1_m2 = {
				default = "content/fx/particles/enemies/buff_chainlightning",
			},
			powermaul_p2_m1 = {
				default = "content/fx/particles/enemies/buff_chainlightning",
			},
			powermaul_p3_m1 = {
				default = "content/fx/particles/enemies/buff_arclightning",
			},
		},
	},
	clip_out = {
		no_default = true,
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			bot_zola_laspistol = "content/fx/particles/weapons/rifles/lasgun/lasgun_reload",
			lasgun_p1_m1 = "content/fx/particles/weapons/rifles/lasgun/lasgun_reload",
			lasgun_p1_m2 = "content/fx/particles/weapons/rifles/lasgun/lasgun_reload",
			lasgun_p1_m3 = "content/fx/particles/weapons/rifles/lasgun/lasgun_reload",
			lasgun_p2_m1 = "content/fx/particles/weapons/rifles/lasgun/lasgun_reload",
			lasgun_p2_m2 = "content/fx/particles/weapons/rifles/lasgun/lasgun_reload",
			lasgun_p2_m3 = "content/fx/particles/weapons/rifles/lasgun/lasgun_reload",
			lasgun_p3_m1 = "content/fx/particles/weapons/rifles/lasgun/lasgun_reload",
			lasgun_p3_m2 = "content/fx/particles/weapons/rifles/lasgun/lasgun_reload",
			lasgun_p3_m3 = "content/fx/particles/weapons/rifles/lasgun/lasgun_reload",
			laspistol_p1_m1 = "content/fx/particles/weapons/rifles/lasgun/lasgun_reload",
			ogryn_thumper_p1_m2 = "content/fx/particles/weapons/rifles/ogryn_thumper/ogryn_thumper_reload_smoke",
			plasmagun_p1_m1 = "content/fx/particles/weapons/rifles/plasma_gun/plasma_reload",
			plasmagun_p1_m2 = "content/fx/particles/weapons/rifles/plasma_gun/plasma_reload",
		},
	},
	ranged_charging_loop = {
		no_default = true,
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			forcestaff_p2_m1 = "content/fx/particles/weapons/flame_staff/psyker_flame_staff_charge",
			forcestaff_p3_m1 = "content/fx/particles/weapons/force_staff/force_staff_chainlightning_charging_hands",
			forcestaff_p4_m1 = "content/fx/particles/weapons/bfg_staff/psyker_bfg_projectile_charge_01",
			lasgun_p2_m1 = "content/fx/particles/weapons/rifles/lasgun/lasgun_chargeup",
			lasgun_p2_m2 = "content/fx/particles/weapons/rifles/lasgun/lasgun_chargeup",
			lasgun_p2_m3 = "content/fx/particles/weapons/rifles/lasgun/lasgun_chargeup",
			plasmagun_p1_m1 = "content/fx/particles/weapons/rifles/plasma_gun/plasma_gun_charge",
			plasmagun_p1_m2 = "content/fx/particles/weapons/rifles/plasma_gun/plasma_gun_charge",
			psyker_chain_lightning = "content/fx/particles/abilities/chainlightning_charge_loop",
			psyker_smite = "content/fx/particles/abilities/psyker_smite_chargeup_hands_01",
		},
	},
	ranged_charging_start = {
		no_default = true,
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			meltagun_p1_m1 = "content/fx/particles/weapons/rifles/meltagun/meltagun_charge_start",
		},
	},
	ranged_post_fire = {
		no_default = true,
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			meltagun_p1_m1 = "content/fx/particles/weapons/rifles/meltagun/meltagun_post_fire_exhaust",
		},
	},
	ranged_charging_done = {
		no_default = true,
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			forcestaff_p4_m1 = "content/fx/particles/weapons/bfg_staff/psyker_bfg_projectile_charge_done_01",
			lasgun_p2_m1 = "content/fx/particles/weapons/rifles/lasgun/lasgun_chargefull",
			lasgun_p2_m2 = "content/fx/particles/weapons/rifles/lasgun/lasgun_chargefull",
			lasgun_p2_m3 = "content/fx/particles/weapons/rifles/lasgun/lasgun_chargefull",
			psyker_chain_lightning = "content/fx/particles/abilities/chainlightning/protectorate_chainlightning_charge_done",
		},
	},
	psyker_biomancer_soul = {
		switch = {},
		particles = {
			default = "content/fx/particles/abilities/biomancer_soul",
		},
	},
	plasma_venting = {
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			default = "content/fx/particles/weapons/rifles/plasma_gun/plasma_vent_valve",
			plasmagun_p1_m1 = "content/fx/particles/weapons/rifles/plasma_gun/plasma_vent_valve",
			plasmagun_p1_m2 = "content/fx/particles/weapons/rifles/plasma_gun/plasma_vent_valve",
		},
	},
	critical_health = {
		switch = {},
		particles = {
			default = "content/fx/particles/screenspace/toughness",
		},
	},
	psyker_smite_buildup = {
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			default = "content/fx/particles/abilities/psyker_smite_rmb_buildup",
		},
	},
	force_weapon_block = {
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			default = "content/fx/particles/weapons/swords/forcesword/psyker_block",
		},
	},
	psyker_hand_effects_arm_cage = {
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			default = "content/fx/particles/abilities/chainlightning/protectorate_chainlightning_hands_charge",
			forcesword_2h_p1_m1 = "content/fx/particles/weapons/foce_sword/forcesword_2h_charge",
			forcesword_2h_p1_m2 = "content/fx/particles/weapons/foce_sword/forcesword_2h_charge",
			psyker_chain_lightning = "content/fx/particles/abilities/chainlightning/protectorate_chainlightning_hands_charge",
		},
	},
	psyker_hand_effects_fingers = {
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			default = "content/fx/particles/abilities/chainlightning/chainlightning_fingertips",
			forcesword_2h_p1_m1 = "content/fx/particles/weapons/foce_sword/forcesword_2h_wisps_fingerstips",
			forcesword_2h_p1_m2 = "content/fx/particles/weapons/foce_sword/forcesword_2h_wisps_fingerstips",
			psyker_chain_lightning = "content/fx/particles/abilities/chainlightning/chainlightning_fingertips",
		},
	},
	weapon_special_start = {
		no_default = true,
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			combatsword_p4_m1 = "content/fx/particles/abilities/dauntless/dauntless_blessing_sword_glow",
			combatsword_shield_p1_m1 = "content/fx/particles/abilities/dauntless/dauntless_blessing_shield_glow",
			combatsword_shield_p1_m2 = "content/fx/particles/abilities/dauntless/dauntless_blessing_shield_glow",
			crossbow_p1_m1 = "content/fx/particles/abilities/dauntless/dauntless_blessing_crossbow_bolt_glow",
			powermaul_p1_m1 = "content/fx/particles/weapons/shock_maul/powermaul_1h_activate_mesh",
			powermaul_p1_m2 = "content/fx/particles/weapons/shock_maul/powermaul_1h_activate_mesh",
			powermaul_p2_m1 = "content/fx/particles/weapons/shock_maul/powermaul_1h_activate_mesh",
			powermaul_p3_m1 = "content/fx/particles/weapons/arc/arc_maul/arc_maul_weapon_special_01",
			powersword_2h_p1_m1 = "content/fx/particles/weapons/swords/powersword_2h/powersword_2h_activate_mesh",
			powersword_2h_p1_m2 = "content/fx/particles/weapons/swords/powersword_2h/powersword_2h_activate_mesh",
			powersword_p1_m1 = "content/fx/particles/weapons/swords/powersword_1h_activate_mesh",
			powersword_p1_m2 = "content/fx/particles/weapons/swords/powersword_1h_activate_mesh",
			powersword_p3_m1 = "content/fx/particles/weapons/swords/powersword_p3_activate_oneoff",
			thunderhammer_2h_p1_m1 = "content/fx/particles/weapons/hammers/thunder_hammer_activate_oneoff",
			thunderhammer_2h_p1_m2 = "content/fx/particles/weapons/hammers/thunder_hammer_activate_oneoff",
		},
	},
	weapon_special_end = {
		no_default = true,
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			powermaul_p3_m1 = "content/fx/particles/weapons/arc/arc_maul/arc_maul_weapon_special_off",
			powersword_2h_p1_m1 = "content/fx/particles/weapons/swords/powersword_2h/powersword_2h_decharge_01",
			powersword_2h_p1_m2 = "content/fx/particles/weapons/swords/powersword_2h/powersword_2h_decharge_01",
			powersword_p2_m1 = "content/fx/particles/weapons/swords/powersword_2h/powersword_2h_decharge_01",
			powersword_p2_m2 = "content/fx/particles/weapons/swords/powersword_2h/powersword_2h_decharge_01",
		},
	},
	weapon_special_custom = {
		no_default = true,
		switch = {
			"wielded_weapon_template",
			"special_active",
		},
		particles = {
			powermaul_p3_m1 = "content/fx/particles/weapons/power_maul/arc_maul_push_followup_01",
			powermaul_shield_p1_m1 = "content/fx/particles/weapons/shields/arbites_shield_weapon_special_01",
			powermaul_shield_p1_m2 = "content/fx/particles/weapons/shields/arbites_shield_weapon_special_01",
			saw_p1_m1 = {
				["false"] = "content/fx/particles/weapons/saw/saw_coating_01_idle",
				["true"] = "content/fx/particles/weapons/saw/saw_coating_02_idle",
			},
			thunderhammer_2h_p1_m1 = {
				["true"] = "content/fx/particles/weapons/hammers/thunder_hammer_activate_peak_discharge",
			},
			thunderhammer_2h_p1_m2 = {
				["true"] = "content/fx/particles/weapons/hammers/thunder_hammer_activate_peak_discharge",
			},
		},
	},
	weapon_special_custom_sweep = {
		no_default = true,
		switch = {
			"wielded_weapon_template",
			"special_active",
		},
		particles = {
			saw_p1_m1 = {
				["false"] = "content/fx/particles/weapons/saw/saw_coating_01_slash_01",
				["true"] = "content/fx/particles/weapons/saw/saw_coating_02_slash_01",
			},
		},
	},
	saw_drips = {
		no_default = true,
		switch = {
			"wielded_weapon_template",
			"special_active",
		},
		particles = {
			saw_p1_m1 = {
				["false"] = "content/fx/particles/weapons/saw/saw_coating_01_drips",
				["true"] = "content/fx/particles/weapons/saw/saw_coating_02_drips",
			},
		},
	},
	wind_slash = {
		no_default = true,
		switch = {
			"wielded_weapon_template",
			"level",
		},
		particles = {
			forcesword_2h_p1_m1 = {
				high = "content/fx/particles/weapons/foce_sword/forcesword_2h_special_high",
				low = "content/fx/particles/weapons/foce_sword/forcesword_2h_special_low",
				middle = "content/fx/particles/weapons/foce_sword/forcesword_2h_special_middle",
			},
			forcesword_2h_p1_m2 = {
				high = "content/fx/particles/weapons/foce_sword/forcesword_2h_special_high",
				low = "content/fx/particles/weapons/foce_sword/forcesword_2h_special_low",
				middle = "content/fx/particles/weapons/foce_sword/forcesword_2h_special_middle",
			},
		},
	},
	weapon_special_stage_interfacing = {
		no_default = true,
		switch = {
			"wielded_weapon_template",
			"stage",
		},
		particles = {
			forcesword_2h_p1_m1 = {
				high = "content/fx/particles/weapons/foce_sword/forcesword_2h_stage2",
				middle = "content/fx/particles/weapons/foce_sword/forcesword_2h_stage2",
			},
			forcesword_2h_p1_m2 = {
				high = "content/fx/particles/weapons/foce_sword/forcesword_2h_stage2",
				middle = "content/fx/particles/weapons/foce_sword/forcesword_2h_stage2",
			},
		},
	},
	wind_slash_stage_screen_space = {
		no_default = true,
		switch = {
			"wielded_weapon_template",
			"stage",
		},
		particles = {
			forcesword_2h_p1_m1 = {
				high = "content/fx/particles/weapons/screenspace/forcesword_2h_screenspace_stage3",
				middle = "content/fx/particles/weapons/screenspace/forcesword_2h_screenspace_stage2",
			},
			forcesword_2h_p1_m2 = {
				high = "content/fx/particles/weapons/screenspace/forcesword_2h_screenspace_stage3",
				middle = "content/fx/particles/weapons/screenspace/forcesword_2h_screenspace_stage2",
			},
		},
	},
	weapon_special_stage_loop = {
		no_default = true,
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			forcesword_2h_p1_m1 = "content/fx/particles/weapons/foce_sword/forcesword_2h_stage2_loop",
			forcesword_2h_p1_m2 = "content/fx/particles/weapons/foce_sword/forcesword_2h_stage2_loop",
		},
	},
	power_weapon_sweep_loop = {
		no_default = true,
		switch = {
			"wielded_weapon_template",
			"state",
			"step",
		},
		particles = {
			maul_2h_p1_m1 = {
				on_cooldown = {
					[1] = "content/fx/particles/weapons/mace/mace_maul_smoke_sweep_trail",
				},
				charges_available = {
					"content/fx/particles/weapons/mace/mace_maul_smoke_sweep_trail",
					"content/fx/particles/weapons/mace/mace_maul_smoke_sweep_trail_02",
					"content/fx/particles/weapons/mace/mace_maul_smoke_sweep_trail_02",
					"content/fx/particles/weapons/mace/mace_maul_smoke_sweep_trail_02",
				},
			},
		},
	},
	power_weapon_sweep_end = {
		no_default = true,
		switch = {
			"wielded_weapon_template",
			"state",
			"step",
		},
		particles = {
			maul_2h_p1_m1 = {
				on_cooldown = {
					[1] = "content/fx/particles/weapons/mace/mace_maul_smoke_sweep_end",
				},
				charges_available = {
					"content/fx/particles/weapons/mace/mace_maul_smoke_sweep_end",
					"content/fx/particles/weapons/mace/mace_maul_smoke_sweep_end_02",
					"content/fx/particles/weapons/mace/mace_maul_smoke_sweep_end_03",
					"content/fx/particles/weapons/mace/mace_maul_smoke_sweep_end_04",
				},
			},
		},
	},
	power_weapon_charges_loop = {
		no_default = true,
		switch = {
			"wielded_weapon_template",
			"state",
			"step",
		},
		particles = {
			ogryn_powermaul_p1_m1 = {
				on_cooldown = {
					[1] = "content/fx/particles/weapons/power_maul/power_maul_ogryn_special_sparks_smoke",
				},
				charges_available = {
					[1] = "content/fx/particles/weapons/hammers/thunder_hammer_activate_linger",
					[2] = "content/fx/particles/weapons/hammers/thunder_hammer_activate_linger",
				},
			},
			powermaul_2h_p1_m2 = {
				on_cooldown = {
					[1] = "content/fx/particles/weapons/power_maul/power_maul_ogryn_special_sparks_smoke",
				},
				charges_available = {
					[1] = "content/fx/particles/weapons/power_maul/2h_power_maul_activated_linger",
					[2] = "content/fx/particles/weapons/power_maul/2h_power_maul_activated_linger",
				},
			},
			maul_2h_p1_m1 = {
				on_cooldown = {
					[1] = "content/fx/particles/weapons/mace/mace_maul_smoke_loop_1",
				},
				charges_available = {
					"content/fx/particles/weapons/mace/mace_maul_smoke_loop_1",
					"content/fx/particles/weapons/mace/mace_maul_smoke_loop_2",
					"content/fx/particles/weapons/mace/mace_maul_smoke_loop_3",
					"content/fx/particles/weapons/mace/mace_maul_smoke_loop_4",
				},
			},
		},
	},
	weapon_special_loop = {
		no_default = true,
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			chainaxe_p1_m1 = "content/fx/particles/weapons/swords/chainsword/chain_axe_special_weapon_activate_sparks_smoke",
			chainaxe_p1_m2 = "content/fx/particles/weapons/swords/chainsword/chain_axe_special_weapon_activate_sparks_smoke",
			chainaxe_p1_m3 = "content/fx/particles/weapons/swords/chainsword/chain_axe_special_weapon_activate_sparks_smoke",
			chainsword_2h_p1_m1 = "content/fx/particles/weapons/swords/chainsword/chainsword_weapon_special_activate_smoke",
			chainsword_2h_p1_m2 = "content/fx/particles/weapons/swords/chainsword/chainsword_weapon_special_activate_smoke",
			chainsword_2h_p1_m3 = "content/fx/particles/weapons/swords/chainsword/chainsword_weapon_special_activate_smoke",
			chainsword_2h_p2_m1 = "content/fx/particles/weapons/swords/chainsword/chainsword_weapon_special_activate_smoke",
			chainsword_p1_m1 = "content/fx/particles/weapons/swords/chainsword/chainsword_weapon_special_activate_smoke",
			chainsword_p1_m2 = "content/fx/particles/weapons/swords/chainsword/chainsword_weapon_special_activate_smoke",
			chainsword_p1_m3 = "content/fx/particles/weapons/swords/chainsword/chainsword_weapon_special_activate_smoke",
			ogryn_powermaul_p1_m1 = "content/fx/particles/weapons/power_maul/power_maul_activated",
			powermaul_2h_p1_m1 = "content/fx/particles/weapons/power_maul/power_maul_activated_2hand",
			powermaul_p2_m1 = "content/fx/particles/weapons/power_maul/power_maul_p2_weapon_special_01",
			powermaul_p3_m1 = "content/fx/particles/weapons/arc/arc_maul/arc_maul_weapon_special_01",
			powermaul_shield_p1_m1 = "content/fx/particles/abilities/chainlightning/protectorate_chainlightning_attack_hands_fp",
			powermaul_shield_p1_m2 = "content/fx/particles/abilities/chainlightning/protectorate_chainlightning_attack_hands_fp",
			powersword_2h_p1_m1 = "content/fx/particles/weapons/swords/powersword_2h/powersword_2h_activate_mesh_loop",
			powersword_2h_p1_m2 = "content/fx/particles/weapons/swords/powersword_2h/powersword_2h_activate_mesh_loop",
			powersword_p1_m1 = "content/fx/particles/weapons/swords/powersword_1h_activate_mesh_loop",
			powersword_p1_m2 = "content/fx/particles/weapons/swords/powersword_1h_activate_mesh_loop",
			powersword_p3_m1 = "content/fx/particles/weapons/swords/powersword_p3_weapon_special_01",
			thunderhammer_2h_p1_m1 = "content/fx/particles/weapons/hammers/thunder_hammer_activate_linger",
			thunderhammer_2h_p1_m2 = "content/fx/particles/weapons/hammers/thunder_hammer_activate_linger",
		},
	},
	weapon_special_extra_loop = {
		no_default = true,
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			powersword_p1_m1 = "content/fx/particles/weapons/swords/powersword_energy_node_loop",
			powersword_p1_m2 = "content/fx/particles/weapons/swords/powersword_energy_node_loop",
			powersword_p2_m1 = "content/fx/particles/weapons/swords/powersword_energy_node_loop",
			powersword_p2_m2 = "content/fx/particles/weapons/swords/powersword_energy_node_loop",
			powersword_p3_m1 = "content/fx/particles/weapons/swords/powersword_energy_node_loop",
		},
	},
	weapon_overload_loop = {
		no_default = true,
		switch = {
			"wielded_weapon_template",
			"stage",
		},
		particles = {
			plasmagun_p1_m1 = {
				critical = "content/fx/particles/weapons/rifles/plasma_gun/plasma_overcharge_level03",
				high = "content/fx/particles/weapons/rifles/plasma_gun/plasma_overcharge_level02",
				low = "content/fx/particles/weapons/rifles/plasma_gun/plasma_overcharge_level01",
			},
			plasmagun_p1_m2 = {
				critical = "content/fx/particles/weapons/rifles/plasma_gun/plasma_overcharge_level03",
				high = "content/fx/particles/weapons/rifles/plasma_gun/plasma_overcharge_level02",
				low = "content/fx/particles/weapons/rifles/plasma_gun/plasma_overcharge_level01",
			},
			powersword_2h_p1_m1 = {
				critical = "content/fx/particles/weapons/swords/powersword_2h/powersword_2h_overload_critical_01",
				high = "content/fx/particles/weapons/swords/powersword_2h/powersword_2h_overload_01",
			},
			powersword_2h_p1_m2 = {
				critical = "content/fx/particles/weapons/swords/powersword_2h/powersword_2h_overload_critical_01",
				high = "content/fx/particles/weapons/swords/powersword_2h/powersword_2h_overload_01",
			},
			powersword_p2_m1 = {
				critical = "content/fx/particles/weapons/swords/powersword_2h/powersword_2h_overload_critical_01",
				high = "content/fx/particles/weapons/swords/powersword_2h/powersword_2h_overload_01",
			},
			powersword_p2_m2 = {
				critical = "content/fx/particles/weapons/swords/powersword_2h/powersword_2h_overload_critical_01",
				high = "content/fx/particles/weapons/swords/powersword_2h/powersword_2h_overload_01",
			},
		},
	},
	weapon_special_charges = {
		no_default = true,
		switch = {
			"wielded_weapon_template",
			"step",
		},
		particles = {
			ogryn_powermaul_p1_m1 = {
				[1] = "content/fx/particles/weapons/power_maul/power_maul_ogryn_cooldown_ready_01",
				[2] = "content/fx/particles/weapons/power_maul/power_maul_ogryn_cooldown_ready_01",
			},
			powermaul_2h_p1_m2 = {
				[1] = "content/fx/particles/weapons/power_maul/2h_power_maul_cooldown_ready",
				[2] = "content/fx/particles/weapons/power_maul/2h_power_maul_cooldown_ready",
			},
			maul_2h_p1_m1 = {
				"content/fx/particles/weapons/mace/mace_maul_smoke_threshold_reached",
				"content/fx/particles/weapons/mace/mace_maul_smoke_threshold_reached",
				"content/fx/particles/weapons/mace/mace_maul_smoke_threshold_reached",
				"content/fx/particles/weapons/mace/mace_maul_smoke_threshold_reached",
			},
		},
	},
	chain_lightning_hand = {
		switch = {
			"wielded_weapon_template",
			"power",
		},
		particles = {
			default = "content/fx/particles/weapons/force_staff/force_staff_chainlightning_attacking_hands",
			forcestaff_p3_m1 = "content/fx/particles/weapons/force_staff/force_staff_chainlightning_attacking_hands",
		},
	},
	chain_lightning_to_target = {
		switch = {
			"wielded_weapon_template",
			"power",
		},
		particles = {
			default = "content/fx/particles/abilities/chainlightning/protectorate_chainlightning_attack_hands_fp",
			psyker_chain_lightning = "content/fx/particles/abilities/chainlightning/protectorate_chainlightning_attack_hands_fp",
		},
	},
	chain_lightning_link = {
		switch = {
			"wielded_weapon_template",
			"power",
		},
		particles = {
			default = "content/fx/particles/weapons/force_staff/force_staff_chainlightning_attacking_link_03",
			forcestaff_p3_m1 = {
				high = "content/fx/particles/weapons/force_staff/force_staff_chainlightning_attacking_link_03",
				low = "content/fx/particles/weapons/force_staff/force_staff_chainlightning_attacking_link_01",
				mid = "content/fx/particles/weapons/force_staff/force_staff_chainlightning_attacking_link_02",
				no_target = "content/fx/particles/weapons/force_staff/force_staff_chainlightning_attacking_link_01",
			},
			psyker_chain_lightning = {
				high = "content/fx/particles/abilities/chainlightning/protectorate_chainlightning_attack_looping_01",
				low = "content/fx/particles/abilities/chainlightning/protectorate_chainlightning_attack_looping_01",
				no_target = "content/fx/particles/abilities/chainlightning/protectorate_chainlightning_attack_looping_no_target",
			},
			arc_rifle_p1_m1 = {
				high = "content/fx/particles/abilities/chainlightning/cryptic_arc_chainlightning_attack_looping",
				low = "content/fx/particles/abilities/chainlightning/cryptic_arc_chainlightning_attack_looping",
			},
			powermaul_p3_m1 = {
				high = "content/fx/particles/abilities/chainlightning/cryptic_arc_chainlightning_attack_looping",
				low = "content/fx/particles/abilities/chainlightning/cryptic_arc_chainlightning_attack_looping",
			},
		},
	},
	chain_lightning_impact = {
		no_default = true,
		switch = {
			"wielded_weapon_template",
			"power",
		},
		particles = {
			arc_rifle_p1_m1 = "content/fx/particles/abilities/chainlightning/cryptic_arc_chainlightning_impact_looping",
			forcestaff_p3_m1 = "content/fx/particles/weapons/force_staff/force_staff_chainlightning_impact_looping",
			powermaul_p3_m1 = "content/fx/particles/abilities/chainlightning/cryptic_arc_chainlightning_impact_looping",
			psyker_chain_lightning = "content/fx/particles/abilities/chainlightning/protectorate_chainlightning_impact_looping",
		},
	},
	beam_body_main = {
		switch = {
			"wielded_weapon_template",
			"camera_mode",
		},
		particles = {
			default = {
				default = "content/fx/particles/weapons/rifles/meltagun/meltagun_beam_3p",
				first_person = "content/fx/particles/weapons/rifles/meltagun/meltagun_beam_1p",
				third_person = "content/fx/particles/weapons/rifles/meltagun/meltagun_beam_3p",
			},
			meltagun_p1_m1 = {
				default = "content/fx/particles/weapons/rifles/meltagun/meltagun_beam_3p",
				first_person = "content/fx/particles/weapons/rifles/meltagun/meltagun_beam_1p",
				third_person = "content/fx/particles/weapons/rifles/meltagun/meltagun_beam_3p",
			},
		},
	},
	beam_body_start = {
		switch = {
			"wielded_weapon_template",
			"camera_mode",
		},
		particles = {
			default = {
				default = "content/fx/particles/weapons/rifles/meltagun/meltagun_beam_muzzle_3p",
				first_person = "content/fx/particles/weapons/rifles/meltagun/meltagun_beam_muzzle_1p",
				third_person = "content/fx/particles/weapons/rifles/meltagun/meltagun_beam_muzzle_3p",
			},
			meltagun_p1_m1 = {
				default = "content/fx/particles/weapons/rifles/meltagun/meltagun_beam_muzzle_3p",
				first_person = "content/fx/particles/weapons/rifles/meltagun/meltagun_beam_muzzle_1p",
				third_person = "content/fx/particles/weapons/rifles/meltagun/meltagun_beam_muzzle_3p",
			},
		},
	},
	beam_impact_surface = {
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			default = "content/fx/particles/weapons/rifles/meltagun/meltagun_beam_end",
			meltagun_p1_m1 = "content/fx/particles/weapons/rifles/meltagun/meltagun_beam_end",
		},
	},
	beam_impact_minion = {
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			default = "content/fx/particles/weapons/rifles/meltagun/meltagun_beam_end",
			meltagun_p1_m1 = "content/fx/particles/weapons/rifles/meltagun/meltagun_beam_end",
		},
	},
	sweep_trail_extra = {
		no_default = true,
		switch = {
			"wielded_weapon_template",
			"special_active",
		},
		particles = {
			powersword_p1_m1 = {
				["true"] = "content/fx/particles/weapons/swords/powersword_p1_m1_trail",
			},
			powersword_p1_m2 = {
				["true"] = "content/fx/particles/weapons/swords/powersword_p1_m1_trail",
			},
			powersword_p3_m1 = {
				["true"] = "content/fx/particles/weapons/swords/powersword_p1_m1_trail",
			},
			powersword_2h_p1_m1 = {
				["true"] = "content/fx/particles/weapons/swords/powersword_p1_m1_trail",
			},
			powersword_2h_p1_m2 = {
				["true"] = "content/fx/particles/weapons/swords/powersword_p1_m1_trail",
			},
			thunderhammer_2h_p1_m1 = {
				["true"] = "content/fx/particles/weapons/hammers/thunder_hammer_trail",
			},
			thunderhammer_2h_p1_m2 = {
				["true"] = "content/fx/particles/weapons/hammers/thunder_hammer_trail",
			},
		},
	},
	equipped_item_passive = {
		no_default = true,
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			dauntless_prayer = "content/fx/particles/abilities/dauntless/dauntless_prayer_ability_hands_glow",
			flamer_p1_m1 = "content/fx/particles/weapons/rifles/zealot_flamer/zealot_flamer_pilot_light",
			flamer_pistol_p1_m1 = "content/fx/particles/weapons/rifles/zealot_flamer/zealot_flamer_pilot_light",
			grimoire_pocketable = "content/fx/particles/interacts/grimoire_idle",
			powermaul_p1_m1 = "content/fx/particles/weapons/shock_maul/powermaul_1h_looping_mesh",
			powermaul_p1_m2 = "content/fx/particles/weapons/shock_maul/powermaul_1h_looping_mesh",
			powermaul_p2_m1 = "content/fx/particles/weapons/shock_maul/powermaul_1h_looping_mesh",
			powermaul_p3_m1 = "content/fx/particles/weapons/shock_maul/arc_maul_looping_mesh",
			powermaul_shield_p1_m1 = "content/fx/particles/weapons/shock_maul/powermaul_1h_looping_mesh",
			powermaul_shield_p1_m2 = "content/fx/particles/weapons/shock_maul/powermaul_1h_looping_mesh",
			psyker_throwing_knives = "content/fx/particles/abilities/psyker_throwing_knife_idle",
			servo_skull = "content/fx/particles/interacts/servoskull_visibility_hover",
			syringe_ability_boost_pocketable = "content/fx/particles/pocketables/syringe_ability_boost_bubbles",
			syringe_corruption_pocketable = "content/fx/particles/pocketables/syringe_corruption_heal_bubbles",
			syringe_power_boost_pocketable = "content/fx/particles/pocketables/syringe_power_boost_bubbles",
			syringe_speed_boost_pocketable = "content/fx/particles/pocketables/syringe_speed_boost_bubbles",
			tox_grenade = "content/fx/particles/weapons/grenades/chem_grenade/chem_grenade_holding_idle",
			zealot_relic = "content/fx/particles/abilities/zealot_relic_emit_01",
		},
	},
	conditional_equipped_item_passive = {
		no_default = true,
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			powermaul_shield_p1_m1 = "content/fx/particles/weapons/shields/arbites_shield_chargeup_lightnings_01",
			powermaul_shield_p1_m2 = "content/fx/particles/weapons/shields/arbites_shield_chargeup_lightnings_01",
		},
	},
	melee_blocked_attack = {
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			chainsword_p1_m1 = "content/fx/particles/weapons/swords/chainsword/impact_metal_parry_01",
			chainsword_p1_m2 = "content/fx/particles/weapons/swords/chainsword/impact_metal_parry_01",
			chainsword_p1_m3 = "content/fx/particles/weapons/swords/chainsword/impact_metal_parry_01",
			default = "content/fx/particles/weapons/swords/chainsword/impact_metal_parry_01",
			forcesword_2h_p1_m1 = "content/fx/particles/abilities/psyker_block_impact_01",
			forcesword_2h_p1_m2 = "content/fx/particles/abilities/psyker_block_impact_01",
			forcesword_p1_m1 = "content/fx/particles/abilities/psyker_block_impact_01",
			forcesword_p1_m2 = "content/fx/particles/abilities/psyker_block_impact_01",
			forcesword_p1_m3 = "content/fx/particles/abilities/psyker_block_impact_01",
			thunderhammer_2h_p1_m1 = "content/fx/particles/weapons/swords/chainsword/impact_metal_parry_01",
			thunderhammer_2h_p1_m2 = "content/fx/particles/weapons/swords/chainsword/impact_metal_parry_01",
		},
	},
	ranged_blocked_attack = {
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			default = "content/fx/particles/weapons/swords/chainsword/impact_metal_parry_01",
			forcesword_2h_p1_m1 = "content/fx/particles/abilities/psyker_block_impact_01",
			forcesword_2h_p1_m2 = "content/fx/particles/abilities/psyker_block_impact_01",
			forcesword_p1_m1 = "content/fx/particles/abilities/psyker_block_impact_01",
			forcesword_p1_m2 = "content/fx/particles/abilities/psyker_block_impact_01",
			forcesword_p1_m3 = "content/fx/particles/abilities/psyker_block_impact_01",
		},
	},
	grimoire_smoke = {
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			default = "content/fx/particles/interacts/grimoire_idle",
		},
	},
	grimoire_throw = {
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			default = "content/fx/particles/interacts/grimoire_throw",
		},
	},
	grimoire_ogryn_throw = {
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			default = "content/fx/particles/interacts/grimoire_ogryn_throw",
		},
	},
	grimoire_discard = {
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			default = "content/fx/particles/interacts/grimoire_discard",
		},
	},
	grimoire_destroy = {
		switch = {
			"wielded_weapon_template",
		},
		particles = {
			default = "content/fx/particles/interacts/grimoire_destroyed",
		},
	},
}

return particles
