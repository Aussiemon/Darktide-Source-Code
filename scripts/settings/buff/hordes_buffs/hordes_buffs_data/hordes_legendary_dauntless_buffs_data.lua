-- chunkname: @scripts/settings/buff/hordes_buffs/hordes_buffs_data/hordes_legendary_dauntless_buffs_data.lua

local MissionBuffsSettings = require("scripts/managers/mission_buffs/mission_buffs_settings")
local filtering_categories = MissionBuffsSettings.filtering_categories
local hordes_legendary_dauntless_buffs_data = {}

table.make_unique(hordes_legendary_dauntless_buffs_data)

hordes_legendary_dauntless_buffs_data.hordes_buff_dauntless_extra_ability_resource = {
	description = "Increases your maximum Faith by {faith_amount:%s}.",
	gradient = "content/ui/textures/color_ramps/talent_ability",
	icon = "content/ui/textures/icons/buffs/hud/horde_buffs/big_buffs/hordes_buff_extra_ability_charge",
	title = "Empowered",
	filter_category = filtering_categories.regular,
	buff_stats = {
		faith_amount = {
			format_type = "number",
			value = 100,
		},
	},
}
hordes_legendary_dauntless_buffs_data.hordes_buff_dauntless_holy_grenade_infininte_smoke_fog = {
	description = "The Sanctification vapor cloud stays until you throw another Sanctification grenade.",
	gradient = "content/ui/textures/color_ramps/talent_ability",
	icon = "content/ui/textures/icons/buffs/hud/horde_buffs/big_buffs/hordes_buff_dauntless_holy_grenade_infininte_smoke_fog",
	title = "Atmospheric Vapor",
	filter_category = filtering_categories.regular,
	buff_stats = {},
}
hordes_legendary_dauntless_buffs_data.hordes_buff_dauntless_prayer_explodes_on_expire = {
	description = "When Shield of Aversion wears off, unleash a powerful explosion of sanctified energy. Enemies hit are inflicted by {stacks:%s} stacks of Burn.",
	gradient = "content/ui/textures/color_ramps/talent_ability",
	icon = "content/ui/textures/icons/buffs/hud/horde_buffs/big_buffs/hordes_buff_dauntless_prayer_explodes_on_expire",
	title = "Pressurized prayer",
	filter_category = filtering_categories.regular,
	buff_stats = {
		explosion_range = {
			format_type = "number",
			value = 8,
		},
		stacks = {
			format_type = "number",
			value = 5,
		},
	},
}
hordes_legendary_dauntless_buffs_data.hordes_buff_dauntless_whip_replenish_faith_on_hit = {
	description = "Replenish {faith_amount:%s} Faith for every Enemy you hit with the Neural Whip.",
	gradient = "content/ui/textures/color_ramps/talent_ability",
	icon = "content/ui/textures/icons/buffs/hud/horde_buffs/big_buffs/hordes_buff_dauntless_whip_replenish_faith_on_hit",
	title = "Whipping up a discount",
	filter_category = filtering_categories.regular,
	buff_stats = {
		faith_amount = {
			format_type = "number",
			value = 2,
		},
	},
}
hordes_legendary_dauntless_buffs_data.hordes_buff_dauntless_syringe_heals_corruption = {
	description = "Allies healed by your Chirurgeon's Tools also heal Health equal to {heal_amount:%s} of Golden Health granted. This includes Corruption.",
	gradient = "content/ui/textures/color_ramps/talent_ability",
	icon = "content/ui/textures/icons/buffs/hud/horde_buffs/big_buffs/hordes_buff_dauntless_syringe_heals_corruption",
	title = "The doctor is in",
	filter_category = filtering_categories.regular,
	buff_stats = {
		heal_amount = {
			format_type = "percentage",
			value = 0.5,
		},
	},
}
hordes_legendary_dauntless_buffs_data.hordes_buff_dauntless_buff_drone_gives_strength_over_time = {
	description = "Over its duration, the Auto-Broadcaster grants up to {strength:%s} Strength for all Allies within {range:%s}m of it.",
	gradient = "content/ui/textures/color_ramps/talent_ability",
	icon = "content/ui/textures/icons/buffs/hud/horde_buffs/big_buffs/hordes_buff_dauntless_buff_drone_gives_strength_over_time",
	title = "Crescendo",
	filter_category = filtering_categories.regular,
	buff_stats = {
		strength = {
			format_type = "percentage",
			value = 0.5,
		},
		range = {
			format_type = "number",
			value = 12,
		},
	},
}
hordes_legendary_dauntless_buffs_data.hordes_buff_dauntless_banner_kills_ogryns_after_time = {
	description = "The heads of Ogryn-sized Elite enemies that stay in line of sight of the Icon of Purity for {duration:%s} continuous seconds explode into a blood mist.",
	gradient = "content/ui/textures/color_ramps/talent_ability",
	icon = "content/ui/textures/icons/buffs/hud/horde_buffs/big_buffs/hordes_buff_dauntless_banner_kills_ogryns_after_time",
	title = "Crescendo",
	filter_category = filtering_categories.regular,
	buff_stats = {
		duration = {
			format_type = "number",
			value = 8,
		},
	},
}

return hordes_legendary_dauntless_buffs_data
