-- chunkname: @scripts/settings/player_character/player_body/player_mannequin_items_human.lua

local player_mannequin_items_human = {
	female = {
		standard = {
			default = {
				slot_body_arms = "content/items/characters/player/human/attachment_base/female_mannequin_arms",
				slot_body_face = "content/items/characters/player/human/attachment_base/female_mannequin_face",
				slot_body_legs = "content/items/characters/player/human/attachment_base/female_mannequin_legs",
				slot_body_torso = "content/items/characters/player/human/attachment_base/female_mannequin_torso",
				slot_gear_upperbody = "content/items/characters/player/human/gear_upperbody/empty_upperbody",
			},
			slot_gear_upperbody = {
				slot_body_arms = "content/items/characters/player/human/attachment_base/female_mannequin_arms",
				slot_body_face = "content/items/characters/player/human/attachment_base/female_mannequin_face",
				slot_body_legs = "content/items/characters/player/human/attachment_base/female_mannequin_legs",
				slot_body_torso = "content/items/characters/player/human/attachment_base/female_mannequin_torso",
			},
			slot_gear_lowerbody = {
				slot_body_arms = "content/items/characters/player/human/attachment_base/female_mannequin_arms",
				slot_body_face = "content/items/characters/player/human/attachment_base/female_mannequin_face",
				slot_body_legs = "content/items/characters/player/human/attachment_base/female_mannequin_legs",
				slot_body_torso = "content/items/characters/player/human/attachment_base/female_mannequin_torso",
				slot_gear_upperbody = "content/items/characters/player/human/gear_upperbody/preview_belt_mannequin",
			},
		},
		muscular = {
			default = {
				slot_body_arms = "content/items/characters/player/human/attachment_base/female_mannequin_arms_02",
				slot_body_face = "content/items/characters/player/human/attachment_base/female_mannequin_face",
				slot_body_legs = "content/items/characters/player/human/attachment_base/female_mannequin_legs_02",
				slot_body_torso = "content/items/characters/player/human/attachment_base/female_mannequin_torso_02",
				slot_gear_upperbody = "content/items/characters/player/human/gear_upperbody/empty_upperbody",
			},
			slot_gear_upperbody = {
				slot_body_arms = "content/items/characters/player/human/attachment_base/female_mannequin_arms_02",
				slot_body_face = "content/items/characters/player/human/attachment_base/female_mannequin_face",
				slot_body_legs = "content/items/characters/player/human/attachment_base/female_mannequin_legs_02",
				slot_body_torso = "content/items/characters/player/human/attachment_base/female_mannequin_torso_02",
			},
			slot_gear_lowerbody = {
				slot_body_arms = "content/items/characters/player/human/attachment_base/female_mannequin_arms_02",
				slot_body_face = "content/items/characters/player/human/attachment_base/female_mannequin_face",
				slot_body_legs = "content/items/characters/player/human/attachment_base/female_mannequin_legs_02",
				slot_body_torso = "content/items/characters/player/human/attachment_base/female_mannequin_torso_02",
				slot_gear_upperbody = "content/items/characters/player/human/gear_upperbody/preview_belt_mannequin_02",
			},
		},
	},
	male = {
		standard = {
			default = {
				slot_body_arms = "content/items/characters/player/human/attachment_base/male_mannequin_arms",
				slot_body_face = "content/items/characters/player/human/attachment_base/male_mannequin_face",
				slot_body_legs = "content/items/characters/player/human/attachment_base/male_mannequin_legs",
				slot_body_torso = "content/items/characters/player/human/attachment_base/male_mannequin_torso",
				slot_gear_upperbody = "content/items/characters/player/human/gear_upperbody/empty_upperbody",
			},
			slot_gear_upperbody = {
				slot_body_arms = "content/items/characters/player/human/attachment_base/male_mannequin_arms",
				slot_body_face = "content/items/characters/player/human/attachment_base/male_mannequin_face",
				slot_body_legs = "content/items/characters/player/human/attachment_base/male_mannequin_legs",
				slot_body_torso = "content/items/characters/player/human/attachment_base/male_mannequin_torso",
			},
			slot_gear_lowerbody = {
				slot_body_arms = "content/items/characters/player/human/attachment_base/male_mannequin_arms",
				slot_body_face = "content/items/characters/player/human/attachment_base/male_mannequin_face",
				slot_body_legs = "content/items/characters/player/human/attachment_base/male_mannequin_legs",
				slot_body_torso = "content/items/characters/player/human/attachment_base/male_mannequin_torso",
				slot_gear_upperbody = "content/items/characters/player/human/gear_upperbody/preview_belt_mannequin",
			},
		},
	},
}

return settings("PlayerMannequinItemsHuman", player_mannequin_items_human)
