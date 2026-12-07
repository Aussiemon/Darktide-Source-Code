-- chunkname: @scripts/settings/player_character/player_body/player_body_build_items.lua

local by_breed_and_gender = {
	cryptic = nil,
	ogryn = {
		female = nil,
		male = {
			muscular = nil,
			standard = {
				slot_body_arms = "content/items/characters/player/ogryn/attachment_base/male_arms",
				slot_body_legs = "content/items/characters/player/ogryn/attachment_base/male_legs",
				slot_body_torso = "content/items/characters/player/ogryn/attachment_base/male_torso",
			},
		},
	},
	human = {
		female = {
			standard = {
				slot_body_arms = "content/items/characters/player/human/attachment_base/female_arms",
				slot_body_legs = "content/items/characters/player/human/attachment_base/female_legs",
				slot_body_torso = "content/items/characters/player/human/attachment_base/female_torso",
			},
			muscular = {
				slot_body_arms = "content/items/characters/player/human/attachment_base/female_arms_02",
				slot_body_legs = "content/items/characters/player/human/attachment_base/female_legs_02",
				slot_body_torso = "content/items/characters/player/human/attachment_base/female_torso_02",
			},
		},
		male = {
			muscular = nil,
			standard = {
				slot_body_arms = "content/items/characters/player/human/attachment_base/male_arms",
				slot_body_legs = "content/items/characters/player/human/attachment_base/male_legs",
				slot_body_torso = "content/items/characters/player/human/attachment_base/male_torso",
			},
		},
	},
}
local player_body_build_items = {
	by_breed_and_gender = by_breed_and_gender,
}

return settings("PlayerBodyBuildItems", player_body_build_items)
