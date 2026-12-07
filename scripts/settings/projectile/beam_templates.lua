-- chunkname: @scripts/settings/projectile/beam_templates.lua

local DamageProfileTemplates = require("scripts/settings/damage/damage_profile_templates")
local beam_templates = {}
local MELTA_DAMAGE_RADIUS = 0.1
local MELTA_BURN_RADIUS = 0.4

beam_templates.default_melta_gun_bfg_primary = {
	billboard_range = 9,
	range = 20,
	damage = {
		impact = {
			radius = MELTA_DAMAGE_RADIUS,
			damage_profile = DamageProfileTemplates.default_meltagun_primary,
			buffs_to_add_on_kill = {
				melting = 1,
			},
		},
		proximity = {
			radius = MELTA_BURN_RADIUS,
			buffs_to_add = {
				flamer_assault = 1,
			},
		},
	},
}
beam_templates.default_melta_gun_bfg_secondary = {
	billboard_range = 9,
	range = 20,
	damage = {
		impact = {
			radius = MELTA_DAMAGE_RADIUS,
			damage_profile = DamageProfileTemplates.default_meltagun_secondary,
			buffs_to_add_on_kill = {
				melting = 1,
			},
		},
		proximity = {
			radius = MELTA_BURN_RADIUS,
			buffs_to_add = {
				flamer_assault = 1,
			},
		},
	},
}

return settings("BeamTemplates", beam_templates)
