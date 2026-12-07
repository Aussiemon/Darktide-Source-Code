-- chunkname: @scripts/utilities/player_character_body.lua

local MasterItems = require("scripts/backend/master_items")
local PlayerBodyBuildItems = require("scripts/settings/player_character/player_body/player_body_build_items")
local PlayerMannequinItems = require("scripts/settings/player_character/player_body/player_mannequin_items_new")
local BODY_BUILD_ITEMS_BY_BREED_AND_GENDER = PlayerBodyBuildItems.by_breed_and_gender
local PlayerCharacterBody = {}
local BREED_OR_ARCHETYPE_WRAP_DEFORMS = {
	human = {
		female = {
			standard = "content/items/material_overrides/player_wrap_deform/human_body_female_01",
		},
	},
	dauntless = {
		female = {
			muscular = "content/items/material_overrides/player_wrap_deform/human_body_female_02_from_female",
		},
	},
}

PlayerCharacterBody.body_wrap_deform_item_name = function (profile)
	if not profile then
		return nil
	end

	local archetype = profile.archetype
	local archetype_name = archetype and archetype.name
	local breed_name = archetype and archetype.breed

	if not archetype_name or not breed_name then
		return nil
	end

	local gender_wrap_deforms = BREED_OR_ARCHETYPE_WRAP_DEFORMS[archetype_name] or BREED_OR_ARCHETYPE_WRAP_DEFORMS[breed_name]

	if not gender_wrap_deforms then
		return nil
	end

	local gender = profile.gender
	local body_build_wrap_deforms = gender_wrap_deforms[gender] or gender_wrap_deforms.male

	if not body_build_wrap_deforms then
		return nil
	end

	local body_build = profile.body_build
	local wrap_deform_item_name = body_build_wrap_deforms[body_build] or body_build_wrap_deforms.default

	return wrap_deform_item_name
end

local _face_wrap_deform_item_names = {}

local function _add_deform_override(deform_override_item)
	if deform_override_item and deform_override_item ~= "" then
		_face_wrap_deform_item_names[#_face_wrap_deform_item_names + 1] = deform_override_item
	end
end

PlayerCharacterBody.face_wrap_deform_item_names = function (item, profile)
	local loadout = profile and profile.loadout

	if not loadout then
		return nil
	end

	table.clear(_face_wrap_deform_item_names)
	_add_deform_override(item.facial_hair_deform_item)
	_add_deform_override(item.scar_deform_item)

	local headgear_deform_items = item.headgear_deform_items

	if headgear_deform_items then
		local slot_gear_head_item = loadout.slot_gear_head
		local wanted_deform_mesh_source = slot_gear_head_item and slot_gear_head_item.deform_mesh_source

		for ii = 1, #headgear_deform_items do
			local headgear_deform_item_data = headgear_deform_items[ii]

			if headgear_deform_item_data.deform_mesh_source == wanted_deform_mesh_source then
				_add_deform_override(headgear_deform_item_data.deform_override_item)

				break
			end
		end
	end

	return _face_wrap_deform_item_names
end

PlayerCharacterBody.body_build_item_names_from_profile = function (profile)
	local archetype = profile.archetype
	local gender = profile.gender
	local breed_name = archetype and archetype.breed
	local body_build = profile.body_build or "standard"

	if not breed_name then
		return nil
	end

	local breed_body_build_items = BODY_BUILD_ITEMS_BY_BREED_AND_GENDER[breed_name]

	if not breed_body_build_items then
		return nil
	end

	local gender_body_build_items = breed_body_build_items[gender]

	if not gender_body_build_items then
		return nil
	end

	local body_build_items = gender_body_build_items[body_build]

	if not body_build_items then
		return nil
	end

	return body_build_items
end

PlayerCharacterBody.fill_mannequin_loadout = function (loadout, optional_item, optional_item_slot_name, mannequin_archetype_name, mannequin_gender, mannequin_body_build)
	local archetype_mannequin_item_names = PlayerMannequinItems[mannequin_archetype_name]
	local gender_mannequin_item_names = archetype_mannequin_item_names and archetype_mannequin_item_names[mannequin_gender]
	local body_build_mannequin_item_names = gender_mannequin_item_names and gender_mannequin_item_names[mannequin_body_build]
	local mannequin_item_names = body_build_mannequin_item_names and optional_item_slot_name and body_build_mannequin_item_names[optional_item_slot_name] or body_build_mannequin_item_names.default

	if mannequin_item_names then
		for slot_name, slot_item_name in pairs(mannequin_item_names) do
			local item_definition = MasterItems.get_item(slot_item_name)

			if item_definition then
				local slot_item = table.clone(item_definition)

				loadout[slot_name] = slot_item
			end
		end
	end

	if optional_item and optional_item.companion_state_machine then
		if mannequin_archetype_name == "adamant" then
			loadout.slot_companion_gear_full = MasterItems.get_item("content/items/characters/companion/companion_dog/gear_full/companion_dog_set_02_var_01")
		elseif mannequin_archetype_name == "cryptic" then
			loadout.slot_companion_gear_full = MasterItems.get_item("content/items/characters/companion/companion_servo_skull/gear_full/cryptic_servo_skull_scanning_var_01")
		end
	end
end

return PlayerCharacterBody
