-- chunkname: @scripts/settings/player_character/player_body/player_mannequin_items_ogryn.lua

local player_mannequin_items_ogryn = {
	male = {
		standard = {
			default = {
				slot_body_arms = "content/items/characters/player/ogryn/attachment_base/mannequin_arms",
				slot_body_face = "content/items/characters/player/ogryn/attachment_base/mannequin_face",
				slot_body_legs = "content/items/characters/player/ogryn/attachment_base/mannequin_legs",
				slot_body_torso = "content/items/characters/player/ogryn/attachment_base/mannequin_torso",
				slot_gear_upperbody = "content/items/characters/player/ogryn/gear_upperbody/empty_upperbody",
			},
			slot_gear_upperbody = {
				slot_body_arms = "content/items/characters/player/ogryn/attachment_base/mannequin_arms",
				slot_body_face = "content/items/characters/player/ogryn/attachment_base/mannequin_face",
				slot_body_legs = "content/items/characters/player/ogryn/attachment_base/mannequin_legs",
				slot_body_torso = "content/items/characters/player/ogryn/attachment_base/mannequin_torso",
			},
			slot_gear_lowerbody = {
				slot_body_arms = "content/items/characters/player/ogryn/attachment_base/mannequin_arms",
				slot_body_face = "content/items/characters/player/ogryn/attachment_base/mannequin_face",
				slot_body_legs = "content/items/characters/player/ogryn/attachment_base/mannequin_legs",
				slot_body_torso = "content/items/characters/player/ogryn/attachment_base/mannequin_torso",
				slot_gear_upperbody = "content/items/characters/player/ogryn/gear_upperbody/ogryn_preview_belt_mannequin",
			},
		},
	},
}

return settings("PlayerMannequinItemsOgryn", player_mannequin_items_ogryn)
