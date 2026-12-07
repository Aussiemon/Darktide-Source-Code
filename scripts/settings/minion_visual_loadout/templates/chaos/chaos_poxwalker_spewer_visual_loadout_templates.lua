-- chunkname: @scripts/settings/minion_visual_loadout/templates/chaos/chaos_poxwalker_spewer_visual_loadout_templates.lua

local MissionSettings = require("scripts/settings/mission/mission_settings")
local zone_ids = MissionSettings.mission_zone_ids
local templates = {
	chaos_poxwalker_spewer = {},
}
local base_visual_loadout_template = {
	gib_variations = nil,
	slots = {
		slot_body = {
			use_outline = true,
			items = {
				"content/items/characters/minions/chaos_poxwalker_spewer/attachments_base/body",
			},
		},
		slot_horn = {
			use_outline = true,
			items = {
				"content/items/characters/minions/chaos_traitor_guard/attachments_gear/helmet_moebian_01",
			},
		},
		environmental_override = {
			is_material_override_slot = true,
			items = {
				"content/items/characters/minions/generic_items/empty_minion_item",
			},
		},
		slot_variation_gear = {
			items = {
				"content/items/characters/minions/chaos_traitor_guard/attachments_base/shoulderpads_01_armored_infected",
			},
		},
		slot_decal = {
			items = {
				"content/items/characters/minions/decal_material_overrides/enemy_21st_decals_01",
			},
		},
	},
}
local default_1 = table.clone(base_visual_loadout_template)

templates.chaos_poxwalker_spewer.default = {
	default_1,
}

local foundry_1 = table.clone(base_visual_loadout_template)

foundry_1.slots.environmental_override.items = {
	"content/items/characters/minions/environment_overrides/dirt_02",
}
templates.chaos_poxwalker_spewer[zone_ids.tank_foundry] = {
	foundry_1,
}

local dust_1 = table.clone(base_visual_loadout_template)

dust_1.slots.environmental_override.items = {
	"content/items/characters/minions/environment_overrides/sand_02",
}
templates.chaos_poxwalker_spewer[zone_ids.dust] = {
	dust_1,
}

local watertown_1 = table.clone(base_visual_loadout_template)

watertown_1.slots.environmental_override.items = {
	"content/items/characters/minions/environment_overrides/acid_02",
}
templates.chaos_poxwalker_spewer[zone_ids.watertown] = {
	watertown_1,
}

local void_1 = table.clone(base_visual_loadout_template)

void_1.slots.environmental_override.items = {
	"content/items/characters/minions/environment_overrides/snow_01",
}
templates.chaos_poxwalker_spewer[zone_ids.void] = {
	void_1,
}

local depths_1 = table.clone(base_visual_loadout_template)

depths_1.slots.environmental_override.items = {
	"content/items/characters/minions/environment_overrides/acid_01",
}
templates.chaos_poxwalker_spewer[zone_ids.depths] = {
	depths_1,
}

local horde_1 = table.clone(base_visual_loadout_template)

horde_1.slots.environmental_override.items = {
	"content/items/characters/minions/environment_overrides/snow_01",
}
templates.chaos_poxwalker_spewer[zone_ids.horde] = {
	horde_1,
}

return templates
