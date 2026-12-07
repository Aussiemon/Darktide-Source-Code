-- chunkname: @scripts/settings/archetype/archetypes/broker_archetype.lua

local ArchetypeDodgeTemplates = require("scripts/settings/dodge/archetype_dodge_templates")
local ArchetypeSprintTemplates = require("scripts/settings/sprint/archetype_sprint_templates")
local ArchetypeStaminaTemplates = require("scripts/settings/stamina/archetype_stamina_templates")
local ArchetypeTalents = require("scripts/settings/ability/archetype_talents/archetype_talents")
local ArchetypeToughnessTemplates = require("scripts/settings/toughness/archetype_toughness_templates")
local ArchetypeWarpChargeTemplates = require("scripts/settings/warp_charge/archetype_warp_charge_templates")
local OnboardingSettings = require("scripts/settings/onboarding_settings")
local UiSoundEvents = require("scripts/settings/ui/ui_sound_events")
local archetype_data = {
	archetype_background_large = "content/ui/materials/icons/classes/large/broker",
	archetype_badge = "content/ui/textures/icons/class_badges/broker_01",
	archetype_description = "loc_class_broker_description",
	archetype_icon_large = "content/ui/materials/icons/classes/broker",
	archetype_icon_selection_large = "content/ui/materials/icons/classes/broker_terminal",
	archetype_icon_selection_large_unselected = "content/ui/materials/icons/classes/broker_terminal_shadow",
	archetype_name = "loc_class_broker_name",
	archetype_selection_highlight_icon = "content/ui/textures/frames/class_selection/windows/broker/class_selection_top_broker",
	archetype_selection_icon = "content/ui/textures/frames/class_selection/windows/broker/class_selection_top_broker_unselected",
	archetype_selection_level = "content/levels/ui/class_selection/class_selection_broker/class_selection_broker",
	archetype_title = "loc_class_broker_title",
	archetype_video = "content/videos/class_selection/broker",
	backstory_snippet = "loc_character_backstory_snippet_broker",
	base_critical_strike_chance = 0.1,
	breed = "human",
	character_appearance_state_machine = "content/characters/player/human/third_person/animations/menu/state_machines/character_customization/character_customization_broker",
	character_creation_state_machine = "content/characters/player/human/third_person/animations/menu/state_machines/character_customization/character_customization_broker",
	companion_breed = nil,
	companion_name_limits = nil,
	deluxe_dlc = "broker_deluxe",
	golden_health = 0,
	health = 150,
	inventory_state_machine = "content/characters/player/human/third_person/animations/menu/state_machines/inventory/inventory_broker",
	knocked_down_health = 1000,
	main_menu_state_machine = "content/characters/player/human/third_person/animations/menu/state_machines/character_customization/character_customization_broker",
	max_golden_health = 100,
	mission_intro_state_machine = "content/characters/player/human/third_person/animations/menu/state_machines/mission_briefing/mission_briefing_broker",
	num_companions = 0,
	onboarding_intro_video_template_name = "broker_intro",
	onboarding_skip_intro_video = false,
	portrait_state_machine = "content/characters/player/human/third_person/animations/menu/state_machines/portrait/portrait_broker",
	requires_dlc = "broker",
	spawn_companions_from_talent_func = nil,
	specialization_talent_layout_file_path = "scripts/ui/views/broker_stimm_builder_view/layouts/broker_stimm_tree",
	specialization_talent_package_path = "packages/ui/views/talent_builder_view/broker",
	talent_layout_file_path = "scripts/ui/views/talent_builder_view/layouts/broker_tree",
	talents_package_path = "packages/ui/views/talent_builder_view/broker",
	genders = {
		"female",
		"male",
	},
	body_builds = {
		"standard",
	},
	toughness = ArchetypeToughnessTemplates.broker,
	dodge = ArchetypeDodgeTemplates.broker,
	sprint = ArchetypeSprintTemplates.default,
	stamina = ArchetypeStaminaTemplates.broker,
	warp_charge = ArchetypeWarpChargeTemplates.default,
	talents = ArchetypeTalents.broker,
	base_talents = {
		broker_ability_focus = {
			target_slot = "slot_combat_ability",
			tier = 1,
		},
		broker_blitz_flash_grenade = {
			target_slot = "slot_grenade_ability",
			tier = 1,
		},
		broker_aura_gunslinger = {
			tier = 1,
		},
		broker_passive_improved_sprint_dodge = {
			tier = 1,
		},
		broker_stimm_description_talent = {
			tier = 1,
		},
	},
	conditional_base_talents = {
		broker_syringe = {
			target_slot = "slot_pocketable_small",
			tier = 1,
		},
	},
	conditional_base_talent_funcs = {
		broker_syringe = function (selected_talent_names)
			local TalentSettings = require("scripts/settings/talent/talent_settings")

			for talent_name in pairs(TalentSettings.broker_stimm) do
				if selected_talent_names[talent_name] then
					return true
				end
			end

			return false
		end,
	},
	main_menu_camera_offsets = {
		x = 0,
		z = -0.05,
		y = {
			0.2,
			-0.3,
		},
	},
	selection_sound_event = UiSoundEvents.character_create_archetype_broker,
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
	onboarding_hub_destination_id_after_intro_video = OnboardingSettings.onboarding_hub_destinations.mission_board,
	defining_weapons = {
		{
			display_name = "loc_weapon_family_dual_shivs_p1_m1",
			item = "content/items/weapons/player/melee/dual_shivs_p1_m1",
		},
		{
			display_name = "loc_weapon_family_saw_p1_m1",
			item = "content/items/weapons/player/melee/saw_p1_m1",
		},
		{
			display_name = "loc_weapon_family_crowbar_p1_m1",
			item = "content/items/weapons/player/melee/crowbar_p1_m1",
		},
		{
			display_name = "loc_weapon_family_dual_autopistols_p1_m1",
			item = "content/items/weapons/player/ranged/dual_autopistols_p1_m1",
		},
		{
			display_name = "loc_weapon_family_dual_stubpistols_p1_m1",
			item = "content/items/weapons/player/ranged/dual_stubpistols_p1_m1",
		},
		{
			display_name = "loc_weapon_family_needlepistol_p1_m1",
			item = "content/items/weapons/player/ranged/needlepistol_p1_m1",
		},
	},
	requires_dlc_reconciliation = {
		"broker_deluxe",
		"broker_cosmetic",
	},
}

return archetype_data
