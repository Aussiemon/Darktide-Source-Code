-- chunkname: @scripts/utilities/profile_utils.lua

local Archetypes = require("scripts/settings/archetype/archetypes")
local ArchetypeSettings = require("scripts/settings/archetype/archetype_settings")
local ArchetypeTalents = require("scripts/settings/ability/archetype_talents/archetype_talents")
local BotCharacterProfiles = require("scripts/settings/bot_character_profiles")
local BotSettings = require("scripts/settings/bot/bot_settings")
local Breeds = require("scripts/settings/breed/breeds")
local DialogueSettings = require("scripts/settings/dialogue/dialogue_settings")
local ItemSlotSettings = require("scripts/settings/item/item_slot_settings")
local MasterItems = require("scripts/backend/master_items")
local Personalities = require("scripts/settings/character/personalities")
local PersonalitiesCompatibilityMapping = require("scripts/settings/character/personalities_compatibility_mapping")
local PlayerCharacterBody = require("scripts/utilities/player_character_body")
local PlayerTalents = require("scripts/utilities/player_talents/player_talents")
local PrologueCharacterProfileOverride = require("scripts/settings/prologue_character_profile_override")
local RaritySettings = require("scripts/settings/item/rarity_settings")
local SaveData = require("scripts/managers/save/save_data")
local SpecialRulesSettings = require("scripts/settings/ability/special_rules_settings")
local TalentLayoutParser = require("scripts/ui/views/talent_builder_view/utilities/talent_layout_parser")
local TestifyCharacterProfiles = not EDITOR and DevParameters.use_testify_profiles and require("scripts/settings/testify_character_profiles")
local UISettings = require("scripts/settings/ui/ui_settings")
local ViewElementProfilePresetsSettings = require("scripts/ui/view_elements/view_element_profile_presets/view_element_profile_presets_settings")
local BOT_NAMES = BotSettings.bot_names
local SPECIAL_RULES = SpecialRulesSettings.special_rules
local ProfileUtils = {}

local function _validate_profile_from_backend_data(backend_profile_data)
	local character = backend_profile_data.character
	local archetype_name = character.archetype

	if not Archetypes[archetype_name] then
		return false, "Archetype not found: " .. tostring(archetype_name)
	end

	return true
end

local function _fill_talents_and_selected_nodes(profile, character, archetype_name)
	local archetype = Archetypes[archetype_name]
	local talents = profile.talents
	local selected_nodes = profile.selected_nodes
	local talents_path = archetype.talent_layout_file_path

	if talents_path then
		local active_layout = require(talents_path)
		local backend_talents = character.vocation and character.vocation.talents or ""

		TalentLayoutParser.unpack_backend_data(active_layout, backend_talents, selected_nodes)
		TalentLayoutParser.selected_talents_from_selected_nodes(active_layout, selected_nodes, talents)
	end

	local specialization_talents_path = archetype.specialization_talent_layout_file_path

	if specialization_talents_path then
		local active_layout = require(specialization_talents_path)
		local backend_talents = character.vocation and character.vocation.expertise or ""

		TalentLayoutParser.unpack_backend_data(active_layout, backend_talents, selected_nodes)
		TalentLayoutParser.selected_talents_from_selected_nodes(active_layout, selected_nodes, talents)
	end

	PlayerTalents.add_archetype_base_talents(profile, talents)

	local active_layouts = TalentLayoutParser.archetype_layouts(archetype)

	TalentLayoutParser.validate_talent_layouts(talents, active_layouts, false)
end

local function _profile_from_backend_data(backend_profile_data)
	local profile_valid, not_valid_reason = _validate_profile_from_backend_data(backend_profile_data)

	if not profile_valid then
		Log.info("ProfileUtils", "Ignoring profile due to validation failure: '%s'", not_valid_reason)

		return nil
	end

	local profile_data = table.clone(backend_profile_data)
	local character = profile_data.character
	local archetype_name = character.archetype
	local progression = backend_profile_data.progression
	local current_level = progression and progression.currentLevel or 1
	local talent_points = progression and progression.talentPoints or 0
	local expertise_points = progression and progression.expertisePoints or 0
	local item_ids = character.inventory
	local personality = table.safe_get(character, "lore", "backstory", "personality")

	personality = PersonalitiesCompatibilityMapping[personality] or personality

	local selected_voice = table.safe_get(Personalities, personality, "character_voice") or DialogueSettings.default_voice_template
	local backend_profile = {
		loadout = nil,
		visual_loadout = nil,
		character_id = character.id,
		archetype = archetype_name,
		current_level = current_level,
		talent_points = talent_points,
		expertise_points = expertise_points,
		gender = character.gender,
		selected_voice = selected_voice,
		voice_effects = character.voice_effects,
		loadout_item_ids = item_ids,
		loadout_item_data = {},
		lore = character.lore,
		selected_nodes = {},
		talents = {},
		runtime_talents = {},
		name = character.name,
		character_height = character.character_height,
		body_build = character.body_build,
		companion = character.companion,
		narrative = character.narrative,
	}
	local items = profile_data.items
	local loadout_item_data = backend_profile.loadout_item_data

	for slot_name, item_id in pairs(item_ids) do
		if not items[item_id] then
			Log.error("ProfileUtil", "Equipped item %s was not present in the backend inventory", item_id)

			local master_id = MasterItems.find_fallback_item_id(slot_name)

			loadout_item_data[slot_name] = {
				id = master_id,
			}
		else
			local data = items[item_id].masterDataInstance

			loadout_item_data[slot_name] = {
				id = data.id,
			}

			local overrides = data.overrides

			if overrides then
				loadout_item_data[slot_name].overrides = overrides
			end
		end
	end

	_fill_talents_and_selected_nodes(backend_profile, character, archetype_name)

	return backend_profile
end

local _fetch_propagated_fields

function _fetch_propagated_fields(item, voice_fx_presets, hide_facial_hair, stabilize_neck, mask_facial_hair_item, mask_hair_item, mask_hair_override, mask_face_item, mask_face_accessory_item)
	if item.voice_fx_preset then
		voice_fx_presets[#voice_fx_presets + 1] = item.voice_fx_preset
	end

	if item.hide_eyebrows then
		hide_facial_hair.hide_eyebrows = hide_facial_hair.hide_eyebrows or item.hide_eyebrows
	end

	if item.hide_beard then
		hide_facial_hair.hide_beard = hide_facial_hair.hide_beard or item.hide_beard
	end

	if item.stabilize_neck and item.stabilize_neck > (stabilize_neck[1] or -math.huge) then
		stabilize_neck[1] = item.stabilize_neck
	end

	if item.mask_facial_hair_item then
		mask_facial_hair_item[1] = mask_facial_hair_item[1] or item.mask_facial_hair_item
	end

	if item.mask_hair_item then
		mask_hair_item[1] = mask_hair_item[1] or item.mask_hair_item
	end

	if item.mask_hair_override then
		mask_hair_override[1] = mask_hair_override[1] or item.mask_hair_override
	end

	if item.mask_face_item then
		mask_face_item[1] = mask_face_item[1] or item.mask_face_item
	end

	if item.mask_face_accessory_item then
		mask_face_accessory_item[1] = mask_face_accessory_item[1] or item.mask_face_accessory_item
	end

	local attachments = item.attachments

	if attachments then
		for _, attachment in pairs(attachments) do
			local attachment_item = MasterItems.get_cached()[attachment.item]

			if attachment_item then
				_fetch_propagated_fields(attachment_item, voice_fx_presets, hide_facial_hair, stabilize_neck, mask_facial_hair_item, mask_hair_item, mask_hair_override, mask_face_item, mask_face_accessory_item)
			end
		end
	end

	local children = item.children

	if children then
		for _, child in pairs(children) do
			local child_item = MasterItems.get_cached()[child.item]

			if child_item then
				_fetch_propagated_fields(child_item, voice_fx_presets, hide_facial_hair, stabilize_neck, mask_facial_hair_item, mask_hair_item, mask_hair_override, mask_face_item, mask_face_accessory_item)
			end
		end
	end
end

local _combine_item

function _combine_item(slot_name, entry, attachments, visual_items, voice_fx_presets, hide_facial_hair, stabilize_neck, mask_facial_hair_item, mask_hair_item, mask_hair_override, mask_face_item, mask_face_accessory_item)
	local data = visual_items[slot_name]
	local visual_item = data.item

	_fetch_propagated_fields(visual_item, voice_fx_presets, hide_facial_hair, stabilize_neck, mask_facial_hair_item, mask_hair_item, mask_hair_override, mask_face_item, mask_face_accessory_item)

	for child_slot_name, child_entry in pairs(entry) do
		if child_slot_name ~= "parent_slot_names" then
			local child_attachments = {}

			_combine_item(child_slot_name, child_entry, child_attachments, visual_items, voice_fx_presets, hide_facial_hair, stabilize_neck, mask_facial_hair_item, mask_hair_item, mask_hair_override, mask_face_item, mask_face_accessory_item)

			local child_data = visual_items[child_slot_name]

			attachments[child_slot_name] = {
				item = child_data.item,
				children = child_attachments,
			}
		end
	end
end

local function _generate_visual_loadout(visual_items)
	local structure = {}
	local visual_loadout = {}

	for slot_name, data in pairs(visual_items) do
		local entry = {}
		local parent_slot_names = ItemSlotSettings[slot_name].forced_parent_slot_names or data.item.parent_slot_names

		if parent_slot_names and next(parent_slot_names) then
			entry.parent_slot_names = parent_slot_names
		end

		structure[slot_name] = entry
	end

	for _, data in pairs(visual_items) do
		local hidden_slots = data.item.hide_slots

		if hidden_slots then
			for ii = 1, #hidden_slots do
				local hidden_slot_name = hidden_slots[ii]

				structure[hidden_slot_name] = nil
			end
		end
	end

	for slot_name, entry in pairs(structure) do
		local parent_slot_names = entry.parent_slot_names

		if parent_slot_names then
			for ii = 1, #parent_slot_names do
				local parent_slot_name = parent_slot_names[ii]
				local parent = structure[parent_slot_name]

				if parent then
					parent[slot_name] = entry
				end
			end
		end
	end

	for slot_name, entry in pairs(structure) do
		local parent_slot_names = entry.parent_slot_names

		if not parent_slot_names then
			local attachments = {}
			local voice_fx_presets = {}
			local hide_facial_hair = {
				hide_beard = false,
				hide_eyebrows = false,
			}
			local stabilize_neck = {}
			local mask_facial_hair_item = {}
			local mask_hair_item = {}
			local mask_hair_override = {}
			local mask_face_item = {}
			local mask_face_accessory_item = {}

			_combine_item(slot_name, entry, attachments, visual_items, voice_fx_presets, hide_facial_hair, stabilize_neck, mask_facial_hair_item, mask_hair_item, mask_hair_override, mask_face_item, mask_face_accessory_item)

			local data = visual_items[slot_name]
			local gear = data.gear
			local item_id = data.item_id
			local overrides = gear.masterDataInstance.overrides

			if next(attachments) then
				overrides = overrides or {}
				overrides.attachments = overrides.attachments or {}

				for index, attachment_data in pairs(attachments) do
					overrides.attachments[index] = attachment_data
				end
			end

			if voice_fx_presets[1] then
				overrides = overrides or {}
				overrides.voice_fx_preset = voice_fx_presets[1]
			end

			if hide_facial_hair.hide_eyebrows then
				overrides = overrides or {}
				overrides.hide_eyebrows = hide_facial_hair.hide_eyebrows
			end

			if hide_facial_hair.hide_beard then
				overrides = overrides or {}
				overrides.hide_beard = hide_facial_hair.hide_beard
			end

			if stabilize_neck[1] then
				overrides = overrides or {}
				overrides.stabilize_neck = stabilize_neck[1]
			end

			if mask_facial_hair_item[1] then
				overrides = overrides or {}
				overrides.mask_facial_hair_item = mask_facial_hair_item[1]
			end

			if mask_hair_item[1] then
				overrides = overrides or {}
				overrides.mask_hair_item = mask_hair_item[1]
			end

			if mask_hair_override[1] then
				overrides = overrides or {}
				overrides.mask_hair_override = mask_hair_override[1]
			end

			if mask_face_item[1] then
				overrides = overrides or {}
				overrides.mask_face_item = mask_face_item[1]
			end

			if mask_face_accessory_item[1] then
				overrides = overrides or {}
				overrides.mask_face_accessory_item = mask_face_accessory_item[1]
			end

			gear.masterDataInstance.overrides = overrides

			local item = MasterItems.get_item_instance(gear, item_id)

			visual_loadout[slot_name] = item
		end
	end

	return visual_loadout
end

local function _generate_loadout_from_data(loadout_item_ids, loadout_item_data)
	local loadout = {}

	for slot_name, item_id in pairs(loadout_item_ids) do
		local item_data = loadout_item_data[slot_name]

		if item_data then
			local gear = {
				masterDataInstance = {
					id = item_data.id,
					overrides = item_data.overrides,
				},
				slots = {
					slot_name,
				},
			}
			local item = MasterItems.get_item_instance(gear, item_id)

			loadout[slot_name] = item
		end
	end

	return loadout
end

local function _has_breed_base_unit(item)
	if item.breed_base_unit then
		for _, resource in pairs(item.breed_base_unit) do
			if resource ~= "" then
				return true
			end
		end
	end

	return false
end

local function _generate_visual_loadout_from_data(loadout_item_ids, loadout_item_data)
	local visual_items = {}

	for slot_name, item_id in pairs(loadout_item_ids) do
		local item_data = loadout_item_data[slot_name]

		if item_data then
			local gear = {
				masterDataInstance = {
					id = item_data.id,
					overrides = item_data.overrides and table.clone_instance(item_data.overrides),
				},
				slots = {
					slot_name,
				},
			}
			local item = MasterItems.get_item_instance(gear, item_id)

			if item and (item.base_unit or _has_breed_base_unit(item)) then
				visual_items[slot_name] = {
					item = item,
					gear = gear,
					item_id = item_id,
				}
			end
		end
	end

	local visual_loadout = _generate_visual_loadout(visual_items)

	return visual_loadout
end

local function _validate_talent_items(talents, archetype_name)
	local talent_definitions = ArchetypeTalents[archetype_name]
	local item_definitions = MasterItems.get_cached()

	for talent_name, _ in pairs(talents) do
		local talent_definition = talent_definitions[talent_name]

		if talent_definition then
			local player_ability = talent_definition and talent_definition.player_ability
			local ability = player_ability and player_ability.ability
			local inventory_item_name = ability and ability.inventory_item_name

			if inventory_item_name and not item_definitions[inventory_item_name] then
				talents[talent_name] = nil
			end
		else
			talents[talent_name] = nil
		end
	end
end

local function _convert_profile_from_lookups_to_data(profile)
	local archetype_name = profile.archetype
	local archetype = Archetypes[archetype_name]

	profile.archetype = archetype

	local loadout_item_ids = profile.loadout_item_ids
	local loadout_item_data = profile.loadout_item_data
	local loadout = _generate_loadout_from_data(loadout_item_ids, loadout_item_data)

	profile.loadout = loadout

	local visual_loadout = _generate_visual_loadout_from_data(loadout_item_ids, loadout_item_data)

	profile.visual_loadout = visual_loadout

	local talents = profile.talents
	local active_layouts = TalentLayoutParser.archetype_layouts(archetype)

	talents = TalentLayoutParser.validate_talent_layouts(talents, active_layouts, false)

	_validate_talent_items(talents, archetype_name)
end

local function _item_title_text(item, profile)
	local gender = profile.gender
	local archetype_name = profile and profile.archetype.name
	local item_titles = item.titles
	local archetype_title_data, default_title_data

	if item_titles then
		for ii = 1, #item_titles do
			local title_data = item_titles[ii]

			if title_data.archetype == "default" then
				default_title_data = title_data
			elseif title_data.archetype == archetype_name then
				archetype_title_data = title_data
			end
		end
	end

	local title_text = ""

	if archetype_title_data then
		if gender == "male" then
			title_text = archetype_title_data.title_male
		elseif gender == "female" then
			title_text = archetype_title_data.title_female
		end
	elseif default_title_data then
		if gender == "male" then
			title_text = default_title_data.title_male
		elseif gender == "female" then
			title_text = default_title_data.title_female
		end
	end

	return title_text
end

ProfileUtils.process_backend_body = function (body)
	local items_by_uuid

	if body._embedded.items then
		local items = body._embedded.items

		items_by_uuid = {}

		for _, item_data in pairs(items) do
			local uuid = item_data.uuid

			items_by_uuid[uuid] = item_data
		end
	end

	return {
		character = body.character,
		items = items_by_uuid,
		progression = body._embedded.progression,
	}
end

ProfileUtils.backend_profile_data_to_profile = function (backend_profile_data)
	local profile = _profile_from_backend_data(backend_profile_data)

	if profile then
		_convert_profile_from_lookups_to_data(profile)
	end

	return profile
end

ProfileUtils.pack_backend_profile_data = function (backend_profile_data)
	local profile = _profile_from_backend_data(backend_profile_data)
	local profile_json = cjson.encode(profile)

	return profile_json
end

ProfileUtils.pack_profile = function (profile)
	local profile_with_lookups = table.clone_instance(profile)
	local archetype = profile_with_lookups.archetype

	profile_with_lookups.archetype = archetype.name
	profile_with_lookups.loadout = nil
	profile_with_lookups.visual_loadout = nil

	local profile_json = cjson.encode(profile_with_lookups)

	return profile_json
end

ProfileUtils.unpack_profile = function (profile_json)
	local profile = cjson.decode(profile_json)

	_convert_profile_from_lookups_to_data(profile)

	return profile
end

ProfileUtils.split_for_network = function (profile_json, chunk_array)
	local max_string_length = 400
	local length = #profile_json
	local num_chunks = math.ceil(length / max_string_length)
	local remaining_json = profile_json

	for ii = 1, num_chunks do
		local remaining_length = #remaining_json
		local chunk_length = math.min(max_string_length, remaining_length)
		local chunk = string.sub(remaining_json, 1, chunk_length)

		chunk_array[ii] = chunk
		remaining_json = string.sub(remaining_json, chunk_length + 1, remaining_length)
	end
end

ProfileUtils.combine_network_chunks = function (chunk_array)
	local profile_json = ""

	for ii = 1, #chunk_array do
		local profile_chunk = chunk_array[ii]

		profile_json = profile_json .. profile_chunk
	end

	return profile_json
end

ProfileUtils.get_bot_profile = function (identifier)
	local item_definitions = MasterItems.get_cached()
	local bot_profiles = BotCharacterProfiles(item_definitions)
	local bot_profile = bot_profiles[identifier]
	local profile = table.shallow_copy(bot_profile)

	_convert_profile_from_lookups_to_data(profile)

	return profile
end

ProfileUtils.replace_profile_for_prologue = function (profile)
	local item_definitions = MasterItems.get_cached()
	local override_profiles = PrologueCharacterProfileOverride(item_definitions)
	local archetype = profile.archetype
	local override_table = override_profiles[archetype.name]

	if not override_table then
		return profile
	end

	local new_profile = table.clone_instance(profile)
	local loadout_item_ids = new_profile.loadout_item_ids
	local loadout_item_data = new_profile.loadout_item_data
	local override_loadout = override_table.loadout

	for slot_name, item_data in pairs(override_loadout) do
		new_profile.loadout[slot_name] = item_data
		new_profile.visual_loadout[slot_name] = item_data

		local item_name = item_data.name

		loadout_item_ids[slot_name] = item_name .. slot_name
		loadout_item_data[slot_name] = {
			id = item_name,
		}
	end

	return new_profile
end

ProfileUtils.replace_profile_for_training_grounds = function (profile)
	return ProfileUtils.replace_profile_for_prologue(profile)
end

ProfileUtils._override_table = function (new, override)
	for key, value in pairs(override) do
		if type(value) == "table" then
			ProfileUtils._override_table(new[key], value)
		else
			new[key] = override[key]
		end
	end
end

ProfileUtils.character_to_profile = function (character, gear_list, progression)
	local archetype_name = character.archetype
	local archetype = Archetypes[archetype_name]
	local current_level = progression and progression.currentLevel or 1
	local talent_points = progression and progression.talentPoints or 0
	local expertise_points = progression and progression.expertisePoints or 0
	local item_ids = character.inventory
	local personality = table.safe_get(character, "lore", "backstory", "personality")

	personality = PersonalitiesCompatibilityMapping[personality] or personality

	local selected_voice = table.safe_get(Personalities, personality, "character_voice") or DialogueSettings.default_voice_template
	local profile = {
		character_id = character.id,
		archetype = archetype,
		current_level = current_level,
		talent_points = talent_points,
		expertise_points = expertise_points,
		gender = character.gender,
		selected_voice = selected_voice,
		voice_effects = character.voice_effects,
		loadout = {},
		visual_loadout = {},
		loadout_item_ids = item_ids,
		loadout_item_data = {},
		lore = character.lore,
		selected_nodes = {},
		talents = {},
		runtime_talents = {},
		name = character.name,
		character_height = character.character_height,
		body_build = character.body_build,
		companion = character.companion,
		narrative = character.narrative,
	}

	for slot, gear_id in pairs(item_ids) do
		if ItemSlotSettings[slot] then
			local gear = gear_list[gear_id]
			local player_item = MasterItems.get_item_instance(gear, gear_id)

			if player_item then
				profile.loadout[slot] = player_item
				profile.loadout_item_ids[slot] = gear_id

				local data = gear.masterDataInstance

				profile.loadout_item_data[slot] = {
					id = data.id,
				}

				local overrides = data.overrides

				if overrides then
					profile.loadout_item_data[slot].overrides = overrides
				end
			end
		else
			Log.error("ProfileUtil", string.format("Unknown gear slot %s(%s)", slot, gear_id))
		end
	end

	local visual_loadout = _generate_visual_loadout_from_data(profile.loadout_item_ids, profile.loadout_item_data)

	profile.visual_loadout = visual_loadout

	_fill_talents_and_selected_nodes(profile, character, archetype_name)

	local profile_talents = profile.talents

	_validate_talent_items(profile_talents, archetype_name)

	return profile
end

ProfileUtils.character_name = function (profile)
	return profile.name or "<profile_character_name>"
end

ProfileUtils.character_companion_name = function (profile)
	return profile.companion and profile.companion.name or "<profile_companion_name>"
end

ProfileUtils.bot_character_name = function (profile)
	local archetype = profile.archetype
	local breed = archetype.breed
	local gender = profile.gender
	local breed_name_list = BOT_NAMES[breed]
	local gender_name_list = breed_name_list and breed_name_list[gender]

	if not gender_name_list or #gender_name_list == 0 then
		return "<bot_character_name>"
	end

	local name = gender_name_list[math.random(1, #gender_name_list)]

	return name
end

ProfileUtils.character_archetype_title = function (profile, exclude_symbol)
	if not profile or table.is_empty(profile) then
		Log.error("ProfileUtils", "Empty argument profile in function character_archetype_title")

		return "???"
	end

	local archetype = profile.archetype
	local text

	if UISettings.archetype_font_icon[archetype.name] and not exclude_symbol then
		text = string.format("%s %s", UISettings.archetype_font_icon[archetype.name], Localize(archetype.archetype_name))
	else
		text = Localize(archetype.archetype_name)
	end

	return text
end

ProfileUtils.title_item_name_no_color = function (title_item, profile)
	local title_text = ""

	if profile then
		title_text = _item_title_text(title_item, profile)
	end

	if not title_text or title_text == "" then
		title_text = title_item.title_default or title_item.display_name
	end

	if title_text == "" then
		return title_text
	end

	title_text = Localize(title_text)

	return title_text
end

ProfileUtils.character_title_no_color = function (profile)
	local text = ""
	local loadout = profile.loadout

	if loadout then
		local title_item = loadout.slot_character_title

		if title_item then
			local title_text = _item_title_text(title_item, profile)

			title_text = title_text or title_item.title_default or title_item.display_name

			if title_text == "" then
				return title_text
			end

			title_text = Localize(title_text)

			return title_text
		end
	end

	return text
end

ProfileUtils.character_title = function (profile)
	local text = ""
	local loadout = profile.loadout

	if loadout then
		local title_item = loadout.slot_character_title

		if title_item then
			local save_manager = Managers.save
			local color_type = "no_colors"

			if save_manager then
				local save_data = save_manager:account_data()
				local interface_settings = save_data.interface_settings
				local game_mode_name = Managers.state.game_mode and Managers.state.game_mode:game_mode_name()
				local is_in_hub = not game_mode_name or game_mode_name == "hub"

				if is_in_hub then
					color_type = interface_settings.character_titles_color_type
				else
					color_type = interface_settings.character_titles_in_mission_color_type
				end
			end

			if color_type == "rarity_colors" then
				local item_rarity = title_item.rarity

				if item_rarity and item_rarity > 0 then
					local rarity_color = RaritySettings[item_rarity].color_desaturated

					if rarity_color then
						local color_string = "{#color(" .. rarity_color[2] .. "," .. rarity_color[3] .. "," .. rarity_color[4] .. ")}"

						text = color_string
					end
				end
			end

			local title_text = _item_title_text(title_item, profile)

			if not title_item then
				title_text = title_item.title_default or title_item.display_name
			end

			if title_text == "" then
				return title_text
			end

			title_text = Localize(title_text)
			text = text .. title_text
		end
	end

	return text
end

local function _character_save_data()
	local local_player_id = 1
	local player_manager = Managers.player
	local player = player_manager and player_manager:local_player(local_player_id)
	local character_id = player and player:character_id()
	local save_manager = Managers.save
	local character_data = character_id and save_manager and save_manager:character_data(character_id)

	return character_data
end

ProfileUtils.save_active_profile_preset_id = function (profile_preset_id)
	local character_data = _character_save_data()

	if not character_data then
		return
	end

	character_data.active_profile_preset_id = profile_preset_id

	Managers.save:queue_save()
end

ProfileUtils.get_available_profile_preset_id = function ()
	return math.uuid()
end

ProfileUtils.add_profile_preset = function ()
	local profile_presets = ProfileUtils.get_profile_presets()
	local num_profile_presets = #profile_presets
	local optional_preset_icon_reference_keys = ViewElementProfilePresetsSettings.optional_preset_icon_reference_keys
	local icon_index = math.index_wrapper(num_profile_presets + 1, #optional_preset_icon_reference_keys)
	local icon_key = optional_preset_icon_reference_keys[icon_index]
	local profile_preset_id = ProfileUtils.get_available_profile_preset_id()
	local new_index = num_profile_presets + 1

	profile_presets[new_index] = {
		loadout = {},
		talents = {},
		custom_icon_key = icon_key,
		id = profile_preset_id,
	}

	Managers.save:queue_save()

	return profile_preset_id, profile_presets[new_index]
end

ProfileUtils.remove_profile_preset = function (profile_preset_id)
	local profile_preset = profile_preset_id and ProfileUtils.get_profile_preset(profile_preset_id)

	if not profile_preset then
		return
	end

	local profile_presets = ProfileUtils.get_profile_presets()

	for ii = 1, #profile_presets do
		if profile_presets[ii].id == profile_preset_id then
			table.remove(profile_presets, ii)

			if profile_preset_id == ProfileUtils.get_active_profile_preset_id() then
				ProfileUtils.save_active_profile_preset_id(nil)
			end

			break
		end
	end

	Managers.save:queue_save()
end

ProfileUtils.get_active_profile_preset_id = function ()
	local character_data = _character_save_data()

	if not character_data then
		return
	end

	return character_data.active_profile_preset_id
end

ProfileUtils.save_item_id_for_profile_preset = function (profile_preset_id, slot_id, item_gear_id)
	local character_data = _character_save_data()

	if not character_data then
		return
	end

	if not character_data.profile_presets then
		character_data.profile_presets = table.clone_instance(SaveData.default_character_data.profile_presets)
	end

	local profile_preset = ProfileUtils.get_profile_preset(profile_preset_id)

	if not profile_preset then
		Log.error("ProfileUtils", "Tried to save item in preset id %s, but it does not exist", profile_preset_id)

		return
	end

	if not profile_preset.loadout then
		profile_preset.loadout = {}
	end

	local loadout = profile_preset.loadout

	loadout[slot_id] = item_gear_id

	Managers.save:queue_save()
end

ProfileUtils.save_talent_id_for_profile_preset = function (profile_preset_id, talent_name, activated)
	local character_data = _character_save_data()

	if not character_data then
		return
	end

	if not character_data.profile_presets then
		character_data.profile_presets = table.clone_instance(SaveData.default_character_data.profile_presets)
	end

	local profile_preset = ProfileUtils.get_profile_preset(profile_preset_id)

	if not profile_preset then
		Log.error("ProfileUtils", "Tried to save talents in preset id %s, but it does not exist", profile_preset_id)

		return
	end

	if not profile_preset.talents then
		profile_preset.talents = {}
	end

	Managers.save:queue_save()
end

ProfileUtils.save_talent_nodes_for_profile_preset = function (profile_preset_id, talent_nodes, talents_version)
	local character_data = _character_save_data()

	if not character_data then
		return
	end

	if not character_data.profile_presets then
		character_data.profile_presets = table.clone_instance(SaveData.default_character_data.profile_presets)

		return
	end

	local profile_preset = ProfileUtils.get_profile_preset(profile_preset_id)

	if not profile_preset then
		return
	end

	if not profile_preset.talents then
		profile_preset.talents = {}
	elseif profile_preset.talents ~= talent_nodes then
		table.clear(profile_preset.talents)
	end

	Log.info("ProfileUtils", "Saving talent changes for profile preset: %s. Currently running preset version: %s", tostring(profile_preset_id), tostring(character_data.profile_presets and character_data.profile_presets.profile_presets_version))

	local talents = profile_preset.talents

	if talent_nodes then
		for talent_node_name, selection_data in pairs(talent_nodes) do
			talents[talent_node_name] = selection_data and selection_data.tier > 0 and table.clone_instance(selection_data) or nil
		end

		profile_preset.talents_version = talents_version
	end

	Managers.save:queue_save()
end

ProfileUtils.save_talent_node_for_profile_preset = function (profile_preset_id, talent_node_name, selection_data)
	local character_data = _character_save_data()

	if not character_data then
		return
	end

	if selection_data and type(selection_data) ~= "table" then
		return
	end

	if not character_data.profile_presets then
		character_data.profile_presets = table.clone_instance(SaveData.default_character_data.profile_presets)

		return
	end

	local profile_preset = ProfileUtils.get_profile_preset(profile_preset_id)

	if not profile_preset then
		return
	end

	if not profile_preset.talents then
		profile_preset.talents = {}
	end

	local talents = profile_preset.talents

	talents[talent_node_name] = selection_data and selection_data.tier > 0 and table.clone_instance(selection_data) or nil

	Managers.save:queue_save()
end

ProfileUtils.clear_layout_talent_nodes_for_profile_preset = function (profile_preset_id, layout)
	local character_data = _character_save_data()

	if not character_data then
		return
	end

	if not character_data.profile_presets then
		character_data.profile_presets = table.clone_instance(SaveData.default_character_data.profile_presets)
	end

	local profile_preset = ProfileUtils.get_profile_preset(profile_preset_id)

	if not profile_preset then
		Log.error("ProfileUtils", "Tried to clear all talents in preset id %s, but it does not exist", profile_preset_id)

		return
	end

	local preset_talents = profile_preset.talents

	if not preset_talents then
		profile_preset.talents = {}
	else
		local nodes = layout.nodes

		for ii = 1, #nodes do
			local node_name = nodes[ii].widget_name

			preset_talents[node_name] = nil
		end
	end

	Managers.save:queue_save()
end

ProfileUtils.get_profile_preset = function (profile_preset_id)
	local character_data = _character_save_data()

	if not character_data then
		return
	end

	local profile_presets = character_data.profile_presets

	if not profile_presets then
		return
	end

	local profile_preset

	for ii = 1, #profile_presets do
		local preset = profile_presets[ii]

		if preset.id == profile_preset_id then
			profile_preset = preset

			break
		end
	end

	return profile_preset
end

ProfileUtils.get_profile_presets = function ()
	local character_data = _character_save_data()

	if not character_data then
		return
	end

	local profile_presets = character_data.profile_presets

	if not profile_presets then
		profile_presets = table.clone_instance(SaveData.default_character_data.profile_presets)
		character_data.profile_presets = profile_presets

		Managers.save:queue_save()
	end

	return profile_presets
end

ProfileUtils.generate_visual_loadout = function (loadout)
	local ui_loadout = {}

	for slot_name, item in pairs(loadout) do
		local visual_item = ProfileUtils.generate_visual_item(item)

		if visual_item then
			ui_loadout[slot_name] = visual_item
		end
	end

	return _generate_visual_loadout(ui_loadout)
end

ProfileUtils.generate_visual_item = function (item)
	local visual_item

	if not item.is_ui_item_preview then
		visual_item = item and item.name and MasterItems.get_ui_item_instance(item)
	else
		visual_item = item
	end

	if visual_item and (visual_item.base_unit or _has_breed_base_unit(visual_item)) then
		return {
			item = visual_item,
			gear = visual_item.gear,
			item_id = visual_item.gear_id,
		}
	end
end

ProfileUtils.has_companion = function (profile)
	local equipped_talents = profile.talents
	local archetype = profile.archetype
	local archetype_talents = archetype.talents
	local companion_breed = archetype.companion_breed

	if not companion_breed then
		return false, nil
	end

	if equipped_talents then
		for talent_name, _ in pairs(equipped_talents) do
			local talent_data = archetype_talents[talent_name]
			local special_rule = talent_data and talent_data.special_rule

			if special_rule then
				local special_rule_name = special_rule.special_rule_name

				if type(special_rule_name) == "table" then
					for ii = 1, #special_rule_name do
						if special_rule_name[ii] == SPECIAL_RULES.disable_companion then
							return false, companion_breed
						end
					end
				elseif special_rule_name == SPECIAL_RULES.disable_companion then
					return false, companion_breed
				end
			end
		end
	end

	return true, companion_breed
end

local function _create_lookup(...)
	local lookup = {}

	for ii = 1, select("#", ...) do
		lookup[select(ii, ...)] = ii
	end

	return lookup
end

local MANNEQUIN_BREED_SORT_ORDER = _create_lookup("human", "cryptic", "ogryn")
local available_archetypes = {}
local archetype_selection_order = ArchetypeSettings.archetype_ui_selection_order

for ii = 1, #archetype_selection_order do
	available_archetypes[ii] = archetype_selection_order[ii]
end

available_archetypes[#available_archetypes + 1] = "npc"

local MANNEQUIN_ARCHETYPE_SORT_ORDER = _create_lookup(unpack(available_archetypes))
local MANNEQUIN_GENDER_SORT_ORDER = _create_lookup("female", "male")
local MANNEQUIN_DEFAULT_GENDER = "male"
local MANNEQUIN_BODY_BUILD_SORT_ORDER = _create_lookup("standard", "muscular")
local MANNEQUIN_DEFAULT_BODY_BUILD = "standard"

local function _mannequin_sort_function(sort_order)
	return function (a, b)
		local sort_order_a = sort_order[a]
		local sort_order_b = sort_order[b]

		if not sort_order_a or not sort_order_b then
			return false
		end

		return sort_order_a < sort_order_b
	end
end

local function _mannequin_breed(item, profile)
	local mannequin_breed_name
	local profile_archetype = profile and profile.archetype
	local profile_breed_name = profile_archetype and profile_archetype.breed
	local item_breeds = item.breeds

	if item_breeds and not table.is_empty(item_breeds) then
		table.sort(item_breeds, _mannequin_sort_function(MANNEQUIN_BREED_SORT_ORDER))

		if profile_breed_name and table.find(item_breeds, profile_breed_name) then
			mannequin_breed_name = profile_breed_name
		end

		if not mannequin_breed_name then
			for ii = 1, #item_breeds do
				local item_breed_name = item_breeds[ii]

				if Breeds[item_breed_name] then
					mannequin_breed_name = item_breed_name

					break
				end
			end
		end
	end

	return mannequin_breed_name or profile_breed_name
end

local function _mannequin_archetype(item, profile, mannequin_breed_name)
	local mannequin_archetype_name
	local profile_archetype = profile and profile.archetype
	local profile_archetype_name = profile_archetype and profile_archetype.name
	local item_archetypes = item.archetypes

	if item_archetypes and not table.is_empty(item_archetypes) then
		table.sort(item_archetypes, _mannequin_sort_function(MANNEQUIN_ARCHETYPE_SORT_ORDER))

		if profile_archetype_name and table.find(item_archetypes, profile_archetype_name) then
			mannequin_archetype_name = profile_archetype_name
		end
	end

	local archetypes_by_breed = {}
	local archetypes_by_breed_size = 0

	if not mannequin_archetype_name then
		local compatible_archetype = false

		for archetype_name, archetype in pairs(Archetypes) do
			if archetype.breed == mannequin_breed_name then
				archetypes_by_breed[#archetypes_by_breed + 1] = archetype_name
				archetypes_by_breed_size = archetypes_by_breed_size + 1

				if archetype_name == profile_archetype_name then
					compatible_archetype = true
				end
			end
		end

		if compatible_archetype then
			mannequin_archetype_name = profile_archetype_name
		elseif archetypes_by_breed_size == 1 then
			mannequin_archetype_name = archetypes_by_breed[1]
		end
	end

	local archetypes_by_item = {}
	local archetypes_by_item_size = 0

	if not mannequin_archetype_name and item_archetypes then
		local item_archetype
		local num_archetypes = #item_archetypes
		local compatible_archetype = false

		for i = 1, num_archetypes do
			local item_archetype_name = item_archetypes[i]

			item_archetype = Archetypes[item_archetype_name]

			if item_archetype then
				archetypes_by_item[#archetypes_by_item + 1] = item_archetype_name
				archetypes_by_item_size = archetypes_by_item_size + 1

				if item_archetype_name == profile_archetype_name then
					compatible_archetype = true
				end
			end
		end

		if compatible_archetype then
			mannequin_archetype_name = profile_archetype_name
		end
	end

	if not mannequin_archetype_name and archetypes_by_breed_size > 1 then
		local archetype_index = math.random(1, archetypes_by_breed_size)

		mannequin_archetype_name = archetypes_by_breed[archetype_index]
	end

	if not mannequin_archetype_name and archetypes_by_item_size > 1 then
		local archetype_index = math.random(1, archetypes_by_item_size)

		mannequin_archetype_name = archetypes_by_item[archetype_index]
	end

	return mannequin_archetype_name or profile_archetype_name
end

local function _mannequin_gender(item, profile, mannequin_archetype_name)
	local mannequin_gender
	local profile_gender = profile and profile.gender
	local profile_archetype = profile and profile.archetype
	local profile_breed_name = profile_archetype and profile_archetype.breed
	local item_genders = item.genders
	local mannequin_archetype = Archetypes[mannequin_archetype_name]

	if mannequin_archetype then
		local archetype_breed_name = mannequin_archetype.breed
		local archetype_genders = mannequin_archetype.genders

		if archetype_breed_name == profile_breed_name and table.find(archetype_genders, profile_gender) then
			mannequin_gender = profile_gender
		end

		if not mannequin_gender then
			table.sort(archetype_genders, _mannequin_sort_function(MANNEQUIN_GENDER_SORT_ORDER))

			mannequin_gender = archetype_genders[1]
		end
	else
		mannequin_gender = MANNEQUIN_DEFAULT_GENDER
	end

	return mannequin_gender
end

local function _mannequin_body_build(item, profile, mannequin_archetype_name)
	local mannequin_body_build
	local profile_body_build = profile and profile.body_build
	local profile_archetype = profile and profile.archetype
	local profile_breed_name = profile_archetype and profile_archetype.breed
	local mannequin_archetype = Archetypes[mannequin_archetype_name]

	if mannequin_archetype then
		local archetype_breed_name = mannequin_archetype.breed
		local archetype_body_builds = mannequin_archetype.body_builds

		if archetype_breed_name == profile_breed_name and table.find(archetype_body_builds, profile_body_build) then
			mannequin_body_build = profile_body_build
		end

		if not mannequin_body_build then
			table.sort(archetype_body_builds, _mannequin_sort_function(MANNEQUIN_BODY_BUILD_SORT_ORDER))

			mannequin_body_build = archetype_body_builds[1]
		end
	end

	return mannequin_body_build or MANNEQUIN_DEFAULT_BODY_BUILD
end

ProfileUtils.create_mannequin_profile = function (item, profile)
	local mannequin_breed_name = _mannequin_breed(item, profile)
	local mannequin_archetype_name = _mannequin_archetype(item, profile, mannequin_breed_name)
	local mannequin_gender = _mannequin_gender(item, profile, mannequin_archetype_name)
	local mannequin_body_build = _mannequin_body_build(item, profile, mannequin_archetype_name)
	local item_slot_name

	if item.slots and not table.is_empty(item.slots) then
		item_slot_name = item.slots[1]
	end

	local loadout = {}

	PlayerCharacterBody.fill_mannequin_loadout(loadout, item, item_slot_name, mannequin_archetype_name, mannequin_gender, mannequin_body_build)

	return {
		breed = Breeds[mannequin_breed_name],
		archetype = Archetypes[mannequin_archetype_name],
		gender = mannequin_gender,
		body_build = mannequin_body_build,
		loadout = loadout,
	}
end

return ProfileUtils
