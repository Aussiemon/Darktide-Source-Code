-- chunkname: @scripts/managers/achievements/achievement_tweak_data.lua

local TalentSettings = require("scripts/settings/talent/talent_settings")
local dauntless_talent_settings = TalentSettings.dauntless
local achievement_tweak_data = {}

achievement_tweak_data.broker_stimm_durability_potency = {
	min_potency = 0.5,
}
achievement_tweak_data.broker_stimm_combat_potency = {
	min_potency = 0.5,
}
achievement_tweak_data.broker_stimm_celerity_potency = {
	min_potency = 0.5,
}
achievement_tweak_data.cryptic_main_talents = {
	combat_abilities = {
		{
			talent_id = "discharge",
			talent_name = "cryptic_discharge",
		},
		{
			talent_id = "precision_stance",
			talent_name = "cryptic_precision_stance",
		},
		{
			talent_id = "chordclaw",
			talent_name = "cryptic_chordclaw",
		},
	},
	grenade_abilities = {
		{
			talent_id = "servo_skull",
			talent_name = "cryptic_servo_skull_improved",
		},
		{
			talent_id = "force_field",
			talent_name = "cryptic_grenade_ability_force_field",
		},
		{
			talent_id = "arc_grenade",
			talent_name = "cryptic_grenade_ability_arc_grenade",
		},
	},
	keystones = {
		{
			talent_id = "power_generation_keystone",
			talent_name = "cryptic_redline",
		},
		{
			talent_id = "dissector_keystone",
			talent_name = "cryptic_dissector",
		},
		{
			talent_id = "overload_keystone",
			talent_name = "cryptic_overload_keystone",
		},
	},
	auras = {
		{
			talent_id = "toughness_regen_aura",
			talent_name = "cryptic_coherency_regen_aura_improved",
		},
		{
			talent_id = "blitz_aura",
			talent_name = "cryptic_ammo_aura",
		},
		{
			talent_id = "weapon_improved_aura",
			talent_name = "cryptic_aura_weapon_improved",
		},
	},
}
achievement_tweak_data.cryptic_all_main_talents = {}

table.append(achievement_tweak_data.cryptic_all_main_talents, achievement_tweak_data.cryptic_main_talents.combat_abilities)
table.append(achievement_tweak_data.cryptic_all_main_talents, achievement_tweak_data.cryptic_main_talents.grenade_abilities)
table.append(achievement_tweak_data.cryptic_all_main_talents, achievement_tweak_data.cryptic_main_talents.keystones)
table.append(achievement_tweak_data.cryptic_all_main_talents, achievement_tweak_data.cryptic_main_talents.auras)

local _, max_faith_cost = table.max(table.select_map(dauntless_talent_settings.abilities, function (k, v)
	return v.faith_cost
end))

achievement_tweak_data.dauntless_ability_resource_big_spender = {
	target = 40,
	max_faith_cost = max_faith_cost * 0.75,
}
achievement_tweak_data.dauntless_main_talents = {
	abilities = {
		{
			talent_id = "prayer",
			talent_name = "dauntless_ability_prayer",
		},
		{
			talent_id = "banner",
			talent_name = "dauntless_ability_banner",
		},
		{
			talent_id = "buff_drone",
			talent_name = "dauntless_ability_buff_drone",
		},
		{
			talent_id = "holy_grenade",
			talent_name = "dauntless_ability_holy_grenade",
		},
		{
			talent_id = "syringe",
			talent_name = "dauntless_ability_syringe",
		},
		{
			talent_id = "whip",
			talent_name = "dauntless_ability_whip",
		},
	},
	keystones = {
		{
			talent_id = "spell_slinger",
			talent_name = "dauntless_keystone_spell_slinger",
		},
		{
			talent_id = "radiance",
			talent_name = "dauntless_keystone_radiance",
		},
		{
			talent_id = "auto_chastise",
			talent_name = "dauntless_keystone_auto_chastise",
		},
	},
}
achievement_tweak_data.dauntless_all_main_talents = {}

table.append(achievement_tweak_data.dauntless_all_main_talents, achievement_tweak_data.dauntless_main_talents.abilities)
table.append(achievement_tweak_data.dauntless_all_main_talents, achievement_tweak_data.dauntless_main_talents.keystones)

return settings("AchievementTweakData", achievement_tweak_data)
