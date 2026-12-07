-- chunkname: @scripts/ui/hud/elements/player_weapon_handler/hud_element_player_weapon_handler_settings.lua

local WEAPON_ICON_SIZE = {
	512,
	192,
}
local WEAPON_ICON_SCALE = 0.5
local SCALED_WEAPON_ICON_SIZE = {
	WEAPON_ICON_SIZE[1] * WEAPON_ICON_SCALE,
	WEAPON_ICON_SIZE[2] * WEAPON_ICON_SCALE,
}
local hud_element_player_weapon_handler_settings = {
	icon_shrink_scale = 0.25,
	scan_delay = 0,
	wield_anim_speed = 8,
	size = {
		200,
		80,
	},
	size_small = {
		150,
		50,
	},
	weapon_size = {
		200 + SCALED_WEAPON_ICON_SIZE[1],
		SCALED_WEAPON_ICON_SIZE[2],
	},
	weapon_size_small = {
		150,
		SCALED_WEAPON_ICON_SIZE[2] - 30,
	},
	icon_size = {
		84,
		84,
	},
	weapon_icon_size = SCALED_WEAPON_ICON_SIZE,
	weapon_spacing = {
		0,
		10,
	},
	ammo_offsets_icon = {
		default = {
			15,
			0,
		},
		small = {
			5,
			0,
		},
	},
	ammo_offsets_weapon = {
		default = {
			20,
			0,
		},
		small = {
			10,
			0,
		},
	},
	screen_offset = {
		-50,
		-40,
		1,
	},
	slots_settings = {
		slot_primary = {
			default_icon = "content/ui/materials/icons/weapons/flat/knife",
			order_index = 2,
		},
		slot_secondary = {
			default_icon = "content/ui/materials/icons/weapons/flat/rifle",
			default_wield_slot = true,
			order_index = 1,
		},
		slot_grenade_ability = {
			ability = true,
			default_icon = "content/ui/materials/icons/weapons/flat/grenade",
			order_index = 3,
		},
		slot_pocketable = {
			default_icon = "content/ui/materials/icons/weapons/flat/grenade",
			order_index = 4,
		},
		slot_pocketable_small = {
			default_icon = "content/ui/materials/icons/weapons/flat/grenade",
			order_index = 5,
		},
		slot_device = {
			default_icon = "content/ui/materials/icons/weapons/flat/grenade",
			order_index = 6,
		},
	},
}

return settings("HudElementPlayerWeaponHandlerSettings", hud_element_player_weapon_handler_settings)
