-- chunkname: @scripts/settings/achievements/achievement_categories.lua

local ACHIEVEMENT_CATEGORIES_INTERFACE = {
	"name",
	"display_name",
	"parent_name",
	"sort_index",
}
local achievement_categories = {}
local sort_index = 0

local function _add_category(name, loc_key, optional_parent_name)
	sort_index = sort_index + 1
	achievement_categories[name] = {
		name = name,
		display_name = loc_key,
		parent_name = optional_parent_name,
		sort_index = sort_index,
	}

	table.make_strict_with_interface(achievement_categories[name], string.format("AchievementCategories[%s]", name), ACHIEVEMENT_CATEGORIES_INTERFACE)
end

_add_category("account", "loc_achievement_category_account_label")
_add_category("veteran_2", "loc_class_veteran_title")
_add_category("veteran_progression", "loc_class_progression_title", "veteran_2")
_add_category("veteran_challenges", "loc_achievement_category_class_feats_label", "veteran_2")
_add_category("veteran_abilites", "loc_class_abilities_title", "veteran_2")
_add_category("zealot_2", "loc_class_zealot_title")
_add_category("zealot_progression", "loc_class_progression_title", "zealot_2")
_add_category("zealot_challenges", "loc_achievement_category_class_feats_label", "zealot_2")
_add_category("zealot_abilites", "loc_class_abilities_title", "zealot_2")
_add_category("psyker_2", "loc_class_psyker_title")
_add_category("psyker_progression", "loc_class_progression_title", "psyker_2")
_add_category("psyker_challenges", "loc_achievement_category_class_feats_label", "psyker_2")
_add_category("psyker_abilites", "loc_class_abilities_title", "psyker_2")
_add_category("ogryn_2", "loc_class_ogryn_title")
_add_category("ogryn_progression", "loc_class_progression_title", "ogryn_2")
_add_category("ogryn_challenges", "loc_achievement_category_class_feats_label", "ogryn_2")
_add_category("ogryn_abilites", "loc_class_abilities_title", "ogryn_2")
_add_category("adamant", "loc_class_adamant_title")
_add_category("adamant_progression", "loc_class_progression_title", "adamant")
_add_category("adamant_challenges", "loc_achievement_category_class_feats_label", "adamant")
_add_category("adamant_abilites", "loc_class_abilities_title", "adamant")
_add_category("broker", "loc_class_broker_title")
_add_category("broker_progression", "loc_class_progression_title", "broker")
_add_category("broker_challenges", "loc_achievement_category_class_feats_label", "broker")
_add_category("broker_abilites", "loc_class_abilities_title", "broker")
_add_category("cryptic", "loc_class_cryptic_title")
_add_category("cryptic_progression", "loc_class_progression_title", "cryptic")
_add_category("cryptic_challenges", "loc_achievement_category_class_feats_label", "cryptic")
_add_category("cryptic_abilites", "loc_class_abilities_title", "cryptic")
_add_category("dauntless", "loc_class_dauntless_title")
_add_category("dauntless_progression", "loc_class_progression_title", "dauntless")
_add_category("dauntless_challenges", "loc_achievement_category_class_feats_label", "dauntless")
_add_category("dauntless_abilites", "loc_class_abilities_title", "dauntless")
_add_category("tactical", "loc_achievement_category_tactical_label")
_add_category("offensive", "loc_achievement_category_offensive_label", "tactical")
_add_category("defensive", "loc_achievement_category_defensive_label", "tactical")
_add_category("teamplay", "loc_achievement_category_teamplay_label", "tactical")
_add_category("heretics", "loc_achievement_category_heretics_label")
_add_category("bestiary", "loc_achievement_category_bestiary_label", "heretics")
_add_category("missions", "loc_achievement_category_missions_label")
_add_category("missions_general", "loc_achievement_subcategory_missions_general_label", "missions")
_add_category("mission_auric", "loc_achievement_subcategory_missions_auric_label", "missions")
_add_category("mission_havoc", "loc_achievement_subcategory_missions_havoc_label", "missions")
_add_category("mission_survival", "loc_achievement_subcategory_missions_survival_label", "missions")
_add_category("mission_expeditions", "loc_achievement_subcategory_missions_expeditions_label", "missions")
_add_category("exploration", "loc_achievement_category_exploration_label")
_add_category("exploration_transit", "loc_achievement_subcategory_missions_transit_label", "exploration")
_add_category("exploration_watertown", "loc_achievement_subcategory_missions_watertown_label", "exploration")
_add_category("exploration_foundry", "loc_achievement_subcategory_missions_tankfoundry_label", "exploration")
_add_category("exploration_dust", "loc_achievement_subcategory_missions_dust_label", "exploration")
_add_category("exploration_throneside", "loc_achievement_subcategory_missions_throneside_label", "exploration")
_add_category("exploration_entertainment", "loc_achievement_subcategory_missions_entertainment_label", "exploration")
_add_category("exploration_void", "loc_achievement_subcategory_missions_void_label", "exploration")
_add_category("exploration_depths", "loc_achievement_subcategory_missions_depths_label", "exploration")
_add_category("exploration_operations", "loc_zone_name_operations_short", "exploration")
_add_category("exploration_twins_mission", "loc_achievement_subcategory_twins_mission_label", "exploration")
_add_category("endeavours", "loc_achievement_category_endeavours_label")
_add_category("endeavours_transit", "loc_achievement_subcategory_missions_transit_label", "endeavours")
_add_category("endeavours_watertown", "loc_achievement_subcategory_missions_watertown_label", "endeavours")
_add_category("endeavours_foundry", "loc_achievement_subcategory_missions_tankfoundry_label", "endeavours")
_add_category("endeavours_dust", "loc_achievement_subcategory_missions_dust_label", "endeavours")
_add_category("endeavours_throneside", "loc_achievement_subcategory_missions_throneside_label", "endeavours")
_add_category("endeavours_entertainment", "loc_achievement_subcategory_missions_entertainment_label", "endeavours")
_add_category("endeavours_twins_mission", "loc_achievement_subcategory_twins_mission_label", "endeavours")
_add_category("endeavours_void", "loc_achievement_subcategory_missions_void_label", "endeavours")
_add_category("endeavours_depths", "loc_achievement_subcategory_missions_depths_label", "endeavours")
_add_category("endeavours_operations", "loc_zone_name_operations_short", "endeavours")
_add_category("weapons", "loc_achievement_category_weapons_label")
_add_category("mastery", "loc_weapon_progression_mastery", "weapons")

return settings("AchievementCategories", achievement_categories)
