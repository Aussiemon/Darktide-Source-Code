-- chunkname: @scripts/settings/archetype/archetypes/zealot_archetype.lua

local ArchetypeDodgeTemplates = require("scripts/settings/dodge/archetype_dodge_templates")
local ArchetypeSprintTemplates = require("scripts/settings/sprint/archetype_sprint_templates")
local ArchetypeStaminaTemplates = require("scripts/settings/stamina/archetype_stamina_templates")
local ArchetypeTalents = require("scripts/settings/ability/archetype_talents/archetype_talents")
local ArchetypeToughnessTemplates = require("scripts/settings/toughness/archetype_toughness_templates")
local ArchetypeWarpChargeTemplates = require("scripts/settings/warp_charge/archetype_warp_charge_templates")
local UiSoundEvents = require("scripts/settings/ui/ui_sound_events")
local archetype_data = {
	archetype_background_large = "content/ui/materials/icons/classes/large/zealot",
	archetype_badge = "content/ui/textures/icons/class_badges/zealot_01",
	archetype_description = "loc_class_zealot_description",
	archetype_icon_large = "content/ui/materials/icons/classes/zealot",
	archetype_icon_selection_large = "content/ui/materials/icons/classes/zealot_terminal",
	archetype_icon_selection_large_unselected = "content/ui/materials/icons/classes/zealot_terminal_shadow",
	archetype_name = "loc_class_zealot_name",
	archetype_selection_highlight_icon = "content/ui/textures/frames/class_selection/windows/zealot/class_selection_top_zealot",
	archetype_selection_icon = "content/ui/textures/frames/class_selection/windows/zealot/class_selection_top_zealot_unselected",
	archetype_selection_level = "content/levels/ui/class_selection/class_selection_zealot/class_selection_zealot",
	archetype_title = "loc_class_zealot_title",
	archetype_video = "content/videos/class_selection/zealot",
	base_critical_strike_chance = 0.05,
	breed = "human",
	character_appearance_state_machine = "content/characters/player/human/third_person/animations/menu/state_machines/character_customization/character_customization_zealot",
	character_creation_state_machine = "content/characters/player/human/third_person/animations/menu/state_machines/character_customization/character_customization_zealot",
	companion_breed = nil,
	companion_name_limits = nil,
	deluxe_dlc = nil,
	golden_health = 0,
	health = 200,
	inventory_state_machine = "content/characters/player/human/third_person/animations/menu/state_machines/inventory/inventory_zealot",
	knocked_down_health = 1000,
	main_menu_state_machine = "content/characters/player/human/third_person/animations/menu/state_machines/character_customization/character_customization_zealot",
	max_golden_health = 100,
	mission_intro_state_machine = "content/characters/player/human/third_person/animations/menu/state_machines/mission_briefing/mission_briefing_zealot",
	num_companions = 0,
	portrait_state_machine = "content/characters/player/human/third_person/animations/menu/state_machines/portrait/portrait_zealot",
	requires_dlc = nil,
	requires_dlc_reconciliation = nil,
	spawn_companions_from_talent_func = nil,
	specialization_talent_layout_file_path = nil,
	specialization_talent_package_path = nil,
	talent_layout_file_path = "scripts/ui/views/talent_builder_view/layouts/zealot_tree",
	talents_package_path = "packages/ui/views/talent_builder_view/zealot",
	genders = {
		"female",
		"male",
	},
	body_builds = {
		"standard",
	},
	toughness = ArchetypeToughnessTemplates.zealot,
	dodge = ArchetypeDodgeTemplates.zealot,
	sprint = ArchetypeSprintTemplates.default,
	stamina = ArchetypeStaminaTemplates.zealot,
	warp_charge = ArchetypeWarpChargeTemplates.default,
	talents = ArchetypeTalents.zealot,
	base_talents = {
		zealot_dash = {
			target_slot = "slot_combat_ability",
			tier = 1,
		},
		zealot_shock_grenade = {
			target_slot = "slot_grenade_ability",
			tier = 1,
		},
		zealot_toughness_damage_coherency = {
			tier = 1,
		},
		zealot_more_toughness_on_melee = {
			tier = 1,
		},
	},
	main_menu_camera_offsets = {
		x = 0,
		z = -0.05,
		y = {
			0.2,
			-0.3,
		},
	},
	selection_sound_event = UiSoundEvents.character_create_archetype_zealot,
	name_limits = {
		max_digits = nil,
		max_length = 18,
	},
	defining_weapons = {
		{
			display_name = "loc_weapon_family_chainsword_2h_p1_m1",
			item = "content/items/weapons/player/melee/chainsword_2h_p1_m1",
		},
		{
			display_name = "loc_weapon_family_powersword_2h_p1_m1",
			item = "content/items/weapons/player/melee/powersword_2h_p1_m1",
		},
		{
			display_name = "loc_weapon_family_combataxe_p1_m1",
			item = "content/items/weapons/player/melee/combataxe_p1_m1",
		},
		{
			display_name = "loc_weapon_family_flamer_p1_m1",
			item = "content/items/weapons/player/ranged/flamer_p1_m1",
		},
		{
			display_name = "loc_weapon_family_autopistol_p1_m1",
			item = "content/items/weapons/player/ranged/autopistol_p1_m1",
		},
	},
}

return archetype_data
