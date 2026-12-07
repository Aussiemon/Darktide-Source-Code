-- chunkname: @scripts/settings/impact_fx/impact_fx_crossbow_p1_stake_stopped_holy.lua

local ArmorSettings = require("scripts/settings/damage/armor_settings")
local ImpactFxHelper = require("scripts/utilities/impact_fx_helper")
local SurfaceMaterialSettings = require("scripts/settings/surface_material_settings")
local NO_SURFACE_DECAL = false
local armor_types = ArmorSettings.types
local hit_types = SurfaceMaterialSettings.hit_types
local default_armor_decal
local default_stake_unit_decal = {
	allow_on_surface = true,
	extents = {
		min = {
			x = 1,
			y = 1,
			z = 1,
		},
		max = {
			x = 1,
			y = 1,
			z = 1,
		},
	},
	units = {
		"content/fx/units/weapons/crossbow_stake_01",
	},
}
local blood_ball = {
	"content/decals/blood_ball/blood_ball",
}
local disgusting_blood_ball = {
	"content/decals/blood_ball/blood_ball_poxwalker",
}
local unarmored = {
	sfx = {
		blocked = nil,
		shove = nil,
		weakspot_died = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_unarmored_death",
			},
			{
				event = "wwise/events/weapon/play_indicator_weakspot",
				only_1p = true,
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		died = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_unarmored_death",
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		weakspot_damage = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_unarmored",
			},
			{
				event = "wwise/events/weapon/play_indicator_weakspot",
				only_1p = true,
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		damage = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_unarmored",
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		damage_reduced = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_unarmored",
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		damage_negated = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_damage_negated",
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		shield_blocked = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_damage_negated",
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		dead = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_unarmored",
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
	},
	vfx = {
		blocked = nil,
		shield_blocked = nil,
		shove = nil,
		weakspot_died = {
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_impact_player",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/flesh/blood_splatter_weakspot_ranged_01",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/flesh/gib_flesh_bits_01",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/generic_dust_unarmored",
				},
			},
		},
		died = {
			{
				effects = {
					"content/fx/particles/impacts/flesh/blood_splatter_01",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_impact_player",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/generic_dust_unarmored",
				},
			},
		},
		weakspot_damage = {
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_impact_player",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/flesh/blood_splatter_weakspot_ranged_01",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/flesh/gib_flesh_bits_01",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/generic_dust_unarmored",
				},
			},
		},
		damage = {
			{
				effects = {
					"content/fx/particles/impacts/flesh/blood_splatter_small_01",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_impact_player",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/generic_dust_unarmored",
				},
			},
		},
		damage_reduced = {
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_impact_player",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/generic_dust_unarmored",
				},
			},
		},
		damage_negated = {
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_impact_player",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/armor_ricochet",
				},
			},
		},
		dead = {
			{
				effects = {
					"content/fx/particles/impacts/flesh/blood_splatter_small_01",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/generic_dust_unarmored",
				},
			},
		},
	},
	linked_decal = {
		blocked = nil,
		damage_negated = nil,
		shove = nil,
		weakspot_died = default_stake_unit_decal,
		died = default_stake_unit_decal,
		weakspot_damage = default_stake_unit_decal,
		damage = default_stake_unit_decal,
		damage_reduced = default_stake_unit_decal,
		shield_blocked = default_stake_unit_decal,
		dead = default_stake_unit_decal,
	},
	blood_ball = {
		blocked = nil,
		damage = nil,
		damage_negated = nil,
		damage_reduced = nil,
		shield_blocked = nil,
		shove = nil,
		weakspot_damage = nil,
		weakspot_died = blood_ball,
		died = blood_ball,
		dead = blood_ball,
	},
}
local armored = {
	sfx = {
		blocked = nil,
		dead = nil,
		shove = nil,
		weakspot_died = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_unarmored",
			},
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_armored_death",
			},
			{
				event = "wwise/events/weapon/play_indicator_weakspot",
				only_1p = true,
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		died = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_unarmored",
			},
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_armored_death",
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		weakspot_damage = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_unarmored",
			},
			{
				event = "wwise/events/weapon/play_indicator_weakspot",
				only_1p = true,
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		damage = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_armored_reduced",
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		damage_reduced = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_armored_reduced",
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		damage_negated = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_damage_negated",
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		shield_blocked = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_damage_negated_large",
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
	},
	vfx = {
		blocked = nil,
		dead = nil,
		shield_blocked = nil,
		shove = nil,
		weakspot_died = {
			{
				effects = {
					"content/fx/particles/impacts/flesh/blood_splatter_weakspot_ranged_01",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_impact_player",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_sparks_armor_player",
				},
			},
		},
		died = {
			{
				effects = {
					"content/fx/particles/impacts/flesh/blood_splatter_01",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_impact_player",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_sparks_armor_player",
				},
			},
		},
		weakspot_damage = {
			{
				effects = {
					"content/fx/particles/impacts/flesh/blood_splatter_weakspot_ranged_01",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_impact_player",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_sparks_armor_player",
				},
			},
		},
		damage = {
			{
				effects = {
					"content/fx/particles/impacts/flesh/blood_splatter_small_01",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_impact_player",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_sparks_armor_player",
				},
			},
		},
		damage_reduced = {
			{
				effects = {
					"content/fx/particles/impacts/flesh/blood_splatter_reduced_damage_01",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_impact_player",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_sparks_armor_player",
				},
			},
		},
		damage_negated = {
			{
				effects = {
					"content/fx/particles/impacts/armor_ricochet",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/lasgun/super_armor_lasgun",
				},
			},
		},
	},
	linked_decal = {
		blocked = nil,
		damage_negated = nil,
		shove = nil,
		weakspot_died = default_stake_unit_decal,
		died = default_stake_unit_decal,
		weakspot_damage = default_stake_unit_decal,
		damage = default_stake_unit_decal,
		damage_reduced = default_stake_unit_decal,
		shield_blocked = default_stake_unit_decal,
		dead = default_stake_unit_decal,
	},
	blood_ball = {
		blocked = nil,
		damage = nil,
		damage_negated = nil,
		damage_reduced = nil,
		dead = nil,
		shield_blocked = nil,
		shove = nil,
		weakspot_damage = nil,
		weakspot_died = blood_ball,
		died = blood_ball,
	},
}
local super_armor = {
	sfx = {
		blocked = nil,
		dead = nil,
		shove = nil,
		weakspot_died = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_unarmored",
			},
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_armored_death",
			},
			{
				event = "wwise/events/weapon/play_indicator_weakspot",
				only_1p = true,
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		died = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_unarmored",
			},
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_armored_death",
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		weakspot_damage = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_unarmored",
			},
			{
				event = "wwise/events/weapon/play_indicator_weakspot",
				only_1p = true,
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		damage = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_armored_reduced",
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		damage_reduced = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_armored_reduced",
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		damage_negated = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_damage_negated",
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		shield_blocked = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_damage_negated",
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
	},
	vfx = {
		shove = nil,
		weakspot_died = {
			{
				effects = {
					"content/fx/particles/impacts/flesh/blood_splatter_weakspot_ranged_01",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_impact_player",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_sparks_armor_player",
				},
			},
		},
		died = {
			{
				effects = {
					"content/fx/particles/impacts/flesh/blood_splatter_01",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_impact_player",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_sparks_armor_player",
				},
			},
		},
		weakspot_damage = {
			{
				effects = {
					"content/fx/particles/impacts/flesh/blood_splatter_weakspot_ranged_01",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/lasgun/super_armor_lasgun",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_sparks_armor_player",
				},
			},
		},
		damage = {
			{
				effects = {
					"content/fx/particles/impacts/flesh/blood_splatter_small_01",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_impact_player",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_sparks_armor_player",
				},
			},
		},
		damage_reduced = {
			{
				effects = {
					"content/fx/particles/impacts/flesh/blood_splatter_reduced_damage_01",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_impact_player",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_sparks_armor_player",
				},
			},
		},
		damage_negated = {
			{
				effects = {
					"content/fx/particles/impacts/armor_ricochet",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/lasgun/super_armor_lasgun",
				},
			},
		},
		shield_blocked = {
			{
				effects = {
					"content/fx/particles/impacts/armor_ricochet",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/lasgun/super_armor_lasgun",
				},
			},
		},
		blocked = {
			{
				effects = {
					"content/fx/particles/impacts/armor_ricochet",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/lasgun/super_armor_lasgun",
				},
			},
		},
		dead = {
			{
				effects = {
					"content/fx/particles/impacts/flesh/blood_splatter_reduced_damage_01",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_sparks_armor_player",
				},
			},
		},
	},
	linked_decal = {
		blocked = nil,
		damage_negated = nil,
		shove = nil,
		weakspot_died = default_stake_unit_decal,
		died = default_stake_unit_decal,
		weakspot_damage = default_stake_unit_decal,
		damage = default_stake_unit_decal,
		damage_reduced = default_stake_unit_decal,
		shield_blocked = default_stake_unit_decal,
		dead = default_stake_unit_decal,
	},
	blood_ball = {
		blocked = nil,
		damage = nil,
		damage_negated = nil,
		damage_reduced = nil,
		dead = nil,
		shield_blocked = nil,
		shove = nil,
		weakspot_damage = nil,
		weakspot_died = blood_ball,
		died = blood_ball,
	},
}
local disgustingly_resilient = {
	sfx = {
		blocked = nil,
		shove = nil,
		weakspot_died = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_unarmored",
			},
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_unarmored_death",
			},
			{
				event = "wwise/events/weapon/play_indicator_weakspot",
				only_1p = true,
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		died = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_unarmored",
			},
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_unarmored_death",
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		weakspot_damage = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_unarmored",
			},
			{
				event = "wwise/events/weapon/play_indicator_weakspot",
				only_1p = true,
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		damage = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_gen_unarmored",
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		damage_reduced = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_throwing_knife_armored",
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		damage_negated = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_throwing_knife_negate",
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		shield_blocked = {
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_bullet_hits_throwing_knife_negate",
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
		dead = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_throwing_knife",
			},
			{
				append_husk_to_event_name = false,
				event = "wwise/events/weapon/play_crossbow_p1_impact_special",
			},
		},
	},
	vfx = {
		blocked = nil,
		shield_blocked = nil,
		shove = nil,
		weakspot_died = {
			{
				effects = {
					"content/fx/particles/impacts/flesh/poxwalker_blood_splatter_weakspot_ranged_01",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/flesh/gib_flesh_bits_01",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_impact_player",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/generic_dust_unarmored",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/flesh/poxwalker_maggots_small_01",
				},
			},
		},
		died = {
			{
				effects = {
					"content/fx/particles/impacts/flesh/poxwalker_blood_splatter_01",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_impact_player",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/generic_dust_unarmored",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/flesh/poxwalker_maggots_small_01",
				},
			},
		},
		weakspot_damage = {
			{
				effects = {
					"content/fx/particles/impacts/flesh/poxwalker_blood_splatter_weakspot_ranged_01",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/flesh/gib_flesh_bits_01",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_impact_player",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/generic_dust_unarmored",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/flesh/poxwalker_maggots_small_01",
				},
			},
		},
		damage = {
			{
				effects = {
					"content/fx/particles/impacts/flesh/poxwalker_blood_splatter_small_01",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_impact_player",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/generic_dust_unarmored",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/flesh/poxwalker_maggots_small_01",
				},
			},
		},
		damage_reduced = {
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_impact_player",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/generic_dust_unarmored",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/flesh/poxwalker_maggots_small_01",
				},
			},
		},
		damage_negated = {
			{
				effects = {
					"content/fx/particles/impacts/armor_ricochet",
				},
			},
		},
		dead = {
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_impact_player",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/generic_dust_unarmored",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/flesh/poxwalker_maggots_small_01",
				},
			},
		},
	},
	linked_decal = {
		blocked = nil,
		damage_negated = nil,
		shove = nil,
		weakspot_died = default_stake_unit_decal,
		died = default_stake_unit_decal,
		weakspot_damage = default_stake_unit_decal,
		damage = default_stake_unit_decal,
		damage_reduced = default_stake_unit_decal,
		shield_blocked = default_stake_unit_decal,
		dead = default_stake_unit_decal,
	},
	blood_ball = {
		blocked = nil,
		damage_negated = nil,
		damage_reduced = nil,
		dead = nil,
		shield_blocked = nil,
		shove = nil,
		weakspot_died = disgusting_blood_ball,
		died = disgusting_blood_ball,
		weakspot_damage = disgusting_blood_ball,
		damage = disgusting_blood_ball,
	},
}
local resistant = table.clone(unarmored)
local berserker = table.clone(unarmored)
local player = {
	sfx = {
		blocked = nil,
		damage_reduced = nil,
		dead = nil,
		died = nil,
		shield_blocked = nil,
		shove = nil,
		weakspot_damage = nil,
		weakspot_died = nil,
		damage = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_laser_unarmored",
			},
		},
		damage_negated = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_combat_lasgun_ricochet",
			},
		},
	},
	vfx = {
		blocked = nil,
		damage_reduced = nil,
		dead = nil,
		died = nil,
		shield_blocked = nil,
		shove = nil,
		weakspot_damage = nil,
		weakspot_died = nil,
		damage = {
			{
				effects = {
					"content/fx/particles/impacts/flesh/blood_splatter_small_01",
				},
			},
			{
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_impact_player",
				},
			},
		},
		damage_negated = {
			{
				effects = {
					"content/fx/particles/impacts/weapons/lasgun/super_armor_lasgun",
				},
			},
		},
	},
	linked_decal = {
		blocked = nil,
		damage_negated = nil,
		shove = nil,
		weakspot_died = default_stake_unit_decal,
		died = default_stake_unit_decal,
		weakspot_damage = default_stake_unit_decal,
		damage = default_stake_unit_decal,
		damage_reduced = default_stake_unit_decal,
		shield_blocked = default_stake_unit_decal,
		dead = default_stake_unit_decal,
	},
	blood_ball = {
		blocked = nil,
		damage = nil,
		damage_negated = nil,
		damage_reduced = nil,
		dead = nil,
		died = nil,
		shield_blocked = nil,
		shove = nil,
		weakspot_damage = nil,
		weakspot_died = nil,
	},
}
local surface_fx = {}
local surface_fx_overrides = {
	concrete = {
		[hit_types.stop] = {
			sfx = nil,
			vfx = {
				{
					normal_rotation = true,
					effects = {
						"content/fx/particles/impacts/surfaces/impact_concrete_needlepistol",
					},
				},
			},
		},
		[hit_types.penetration_entry] = {
			vfx = {
				{
					effects = {
						"content/fx/particles/impacts/covers/cover_generic_penetration_01",
					},
				},
			},
			sfx = {
				{
					event = "wwise/events/weapon/play_bullet_hits_needle_pistol",
				},
				append_husk_to_event_name = false,
				normal_rotation = true,
			},
		},
		[hit_types.penetration_exit] = {
			vfx = {
				{
					effects = {
						"content/fx/particles/impacts/covers/cover_generic_exit_01",
					},
				},
			},
			sfx = {
				{
					event = "wwise/events/weapon/play_bullet_hits_needle_pistol",
				},
				append_husk_to_event_name = false,
				normal_rotation = true,
			},
		},
	},
}
local default_surface_fx = {
	[hit_types.stop] = {
		sfx = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_needle_pistol",
				group = "surface_material",
				normal_rotation = true,
			},
		},
		vfx = {
			{
				normal_rotation = true,
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_impact_primary_m1",
				},
			},
		},
	},
	[hit_types.penetration_entry] = {
		sfx = {
			{
				append_husk_to_event_name = true,
				event = "wwise/events/weapon/play_bullet_hits_needle_pistol",
				group = "surface_material",
				normal_rotation = true,
			},
		},
		vfx = {
			{
				normal_rotation = true,
				effects = {
					"content/fx/particles/impacts/weapons/needlepistol/needlepistol_impact_primary_m1",
				},
			},
		},
	},
	[hit_types.penetration_exit] = nil,
}

ImpactFxHelper.create_missing_surface_fx(surface_fx, default_surface_fx)

local surface_decal = {
	brick = {
		[hit_types.stop] = nil,
		[hit_types.penetration_entry] = nil,
		[hit_types.penetration_exit] = nil,
	},
	concrete = {
		[hit_types.stop] = nil,
		[hit_types.penetration_entry] = nil,
		[hit_types.penetration_exit] = nil,
	},
	metal_solid = {
		[hit_types.stop] = nil,
		[hit_types.penetration_entry] = nil,
		[hit_types.penetration_exit] = nil,
	},
	metal_sheet = {
		[hit_types.stop] = nil,
		[hit_types.penetration_entry] = nil,
		[hit_types.penetration_exit] = nil,
	},
	metal_catwalk = {
		[hit_types.stop] = nil,
		[hit_types.penetration_entry] = nil,
		[hit_types.penetration_exit] = nil,
	},
	nurgle_flesh = NO_SURFACE_DECAL,
}

ImpactFxHelper.create_missing_surface_decals(surface_decal)

local surface_linked_decal = {
	brick = {
		[hit_types.stop] = default_stake_unit_decal,
		[hit_types.penetration_entry] = nil,
		[hit_types.penetration_exit] = nil,
	},
	concrete = {
		[hit_types.stop] = default_stake_unit_decal,
		[hit_types.penetration_entry] = nil,
		[hit_types.penetration_exit] = nil,
	},
	metal_solid = {
		[hit_types.stop] = default_stake_unit_decal,
		[hit_types.penetration_entry] = nil,
		[hit_types.penetration_exit] = nil,
	},
	metal_sheet = {
		[hit_types.stop] = default_stake_unit_decal,
		[hit_types.penetration_entry] = nil,
		[hit_types.penetration_exit] = nil,
	},
	metal_catwalk = {
		[hit_types.stop] = default_stake_unit_decal,
		[hit_types.penetration_entry] = nil,
		[hit_types.penetration_exit] = nil,
	},
	nurgle_flesh = {
		[hit_types.stop] = default_stake_unit_decal,
		[hit_types.penetration_entry] = nil,
		[hit_types.penetration_exit] = nil,
	},
}

ImpactFxHelper.create_missing_surface_decals(surface_linked_decal)

return {
	armor = {
		[armor_types.armored] = armored,
		[armor_types.berserker] = berserker,
		[armor_types.disgustingly_resilient] = disgustingly_resilient,
		[armor_types.player] = player,
		[armor_types.resistant] = resistant,
		[armor_types.super_armor] = super_armor,
		[armor_types.unarmored] = unarmored,
	},
	surface = surface_fx,
	surface_overrides = surface_fx_overrides,
	surface_decal = surface_decal,
	surface_linked_decal = surface_linked_decal,
}
