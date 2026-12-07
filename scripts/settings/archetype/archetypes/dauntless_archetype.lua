-- chunkname: @scripts/settings/archetype/archetypes/dauntless_archetype.lua

local ArchetypeDodgeTemplates = require("scripts/settings/dodge/archetype_dodge_templates")
local ArchetypeSprintTemplates = require("scripts/settings/sprint/archetype_sprint_templates")
local ArchetypeStaminaTemplates = require("scripts/settings/stamina/archetype_stamina_templates")
local ArchetypeTalents = require("scripts/settings/ability/archetype_talents/archetype_talents")
local ArchetypeToughnessTemplates = require("scripts/settings/toughness/archetype_toughness_templates")
local ArchetypeWarpChargeTemplates = require("scripts/settings/warp_charge/archetype_warp_charge_templates")
local OnboardingSettings = require("scripts/settings/onboarding_settings")
local UiSoundEvents = require("scripts/settings/ui/ui_sound_events")
local BASE_COMBAT_ABILITY = "dauntless_ability_prayer"
local BASE_GRENADE_ABILITY = "dauntless_ability_holy_grenade"
local archetype_data = {
	archetype_background_large = "content/ui/materials/icons/classes/large/dauntless",
	archetype_badge = "content/ui/textures/icons/class_badges/dauntless_01",
	archetype_description = "loc_class_dauntless_description",
	archetype_icon_large = "content/ui/materials/icons/classes/dauntless",
	archetype_icon_selection_large = "content/ui/materials/icons/classes/dauntless_terminal",
	archetype_icon_selection_large_unselected = "content/ui/materials/icons/classes/dauntless_terminal_shadow",
	archetype_name = "loc_class_dauntless_name",
	archetype_selection_highlight_icon = "content/ui/textures/frames/class_selection/windows/dauntless/class_selection_top_dauntless",
	archetype_selection_icon = "content/ui/textures/frames/class_selection/windows/dauntless/class_selection_top_dauntless_unselected",
	archetype_selection_level = "content/levels/ui/class_selection/class_selection_dauntless/class_selection_dauntless",
	archetype_title = "loc_class_dauntless_title",
	archetype_video = "content/videos/class_selection/dauntless",
	backstory_snippet = "loc_character_backstory_snippet_dauntless",
	base_critical_strike_chance = 0.05,
	breed = "human",
	character_appearance_state_machine = "content/characters/player/human/third_person/animations/menu/state_machines/character_customization/character_customization_dauntless",
	character_creation_intro_video_template_name = nil,
	character_creation_state_machine = "content/characters/player/human/third_person/animations/menu/state_machines/character_customization/character_customization_dauntless",
	companion_breed = nil,
	companion_name_limits = nil,
	deluxe_dlc = "dauntless_deluxe",
	golden_health = 0,
	health = 200,
	inventory_state_machine = "content/characters/player/human/third_person/animations/menu/state_machines/inventory/inventory_dauntless",
	knocked_down_health = 1000,
	main_menu_state_machine = "content/characters/player/human/third_person/animations/menu/state_machines/character_customization/character_customization_dauntless",
	max_golden_health = 100,
	mission_intro_state_machine = "content/characters/player/human/third_person/animations/menu/state_machines/mission_briefing/mission_briefing_dauntless",
	num_companions = 0,
	onboarding_intro_video_template_name = "dauntless_intro",
	onboarding_skip_intro_video = true,
	portrait_state_machine = "content/characters/player/human/third_person/animations/menu/state_machines/portrait/portrait_dauntless",
	requires_dlc = "dauntless",
	spawn_companions_from_talent_func = nil,
	specialization_talent_layout_file_path = nil,
	specialization_talent_package_path = nil,
	talent_layout_file_path = "scripts/ui/views/talent_builder_view/layouts/dauntless_tree",
	talents_package_path = "packages/ui/views/talent_builder_view/dauntless",
	genders = {
		"female",
	},
	body_builds = {
		"standard",
		"muscular",
	},
	toughness = ArchetypeToughnessTemplates.dauntless,
	dodge = ArchetypeDodgeTemplates.default,
	sprint = ArchetypeSprintTemplates.default,
	stamina = ArchetypeStaminaTemplates.dauntless,
	warp_charge = ArchetypeWarpChargeTemplates.default,
	talents = ArchetypeTalents.dauntless,
	base_talents = {
		dauntless_aura_base_02 = {
			tier = 1,
		},
		dauntless_iconic_faith = {
			tier = 1,
		},
		dauntless_iconic_holy_debuff = {
			tier = 1,
		},
		dauntless_dummy_combat_ability_pool = {
			target_slot = "slot_combat_ability",
			tier = 1,
		},
		dauntless_dummy_grenade_ability_pool = {
			target_slot = "slot_grenade_ability",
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
	selection_sound_event = UiSoundEvents.character_create_archetype_dauntless,
	name_limits = {
		max_digits = nil,
		max_length = 18,
	},
	skip_onboarding_chapters = {
		inventory_popup = true,
		play_prologue = true,
		speak_to_morrow = true,
		training_reward = true,
		visit_chapel = true,
	},
	onboarding_hub_destination_id_after_intro_video = OnboardingSettings.onboarding_hub_destinations.adventure,
	defining_weapons = {
		{
			display_name = "loc_weapon_family_chainsword_2h_p2_m1",
			item = "content/items/weapons/player/melee/chainsword_2h_p2_m1",
		},
		{
			display_name = "loc_weapon_family_combatsword_shield_p1_m1",
			item = "content/items/weapons/player/melee/combatsword_shield_p1_m1",
		},
		{
			display_name = "loc_weapon_family_combatsword_p4_m1",
			item = "content/items/weapons/player/melee/combatsword_p4_m1",
		},
		{
			display_name = "loc_weapon_family_maul_2h_p1_m1",
			item = "content/items/weapons/player/melee/maul_2h_p1_m1",
		},
		{
			display_name = "loc_weapon_family_crossbow_p1_m1",
			item = "content/items/weapons/player/ranged/crossbow_p1_m1",
		},
		{
			display_name = "loc_weapon_family_flamer_pistol_p1_m1",
			item = "content/items/weapons/player/ranged/flamer_pistol_p1_m1",
		},
		{
			display_name = "loc_weapon_family_meltagun_p1_m1",
			item = "content/items/weapons/player/ranged/meltagun_p1_m1",
		},
	},
	requires_dlc_reconciliation = {
		"dauntless_deluxe",
		"dauntless_cosmetic",
	},
}

return archetype_data
