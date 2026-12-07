-- chunkname: @scripts/utilities/attack/armor.lua

local ArmorSettings = require("scripts/settings/damage/armor_settings")
local HavocMutatorLocalSettings = require("scripts/settings/havoc/havoc_mutator_local_settings")
local rotten_armor_config_settings = HavocMutatorLocalSettings.mutator_havoc_rotten_armor.breed_armor_type_overrides
local Armor = {}
local armor_types = ArmorSettings.types
local default_armor = armor_types.unarmored
local _check_toughness, _character_armor_type

Armor.armor_type = function (unit, breed_or_nil, hit_zone_name_or_nil, attack_type)
	if breed_or_nil then
		return _character_armor_type(unit, breed_or_nil, hit_zone_name_or_nil, attack_type)
	else
		return default_armor
	end
end

Armor.aborts_attack = function (unit, breed_or_nil, hit_zone_name_or_nil)
	local armor_type = Armor.armor_type(unit, breed_or_nil, hit_zone_name_or_nil)

	return ArmorSettings.aborts_attack[armor_type] or false
end

function _character_armor_type(unit, breed, hit_zone_name_or_nil, attack_type_or_nil)
	local buff_extension = ScriptUnit.has_extension(unit, "buff_system")

	if hit_zone_name_or_nil ~= "captain_void_shield" then
		local buff_armor_override = buff_extension and buff_extension:has_keyword("super_armor_override")

		if buff_armor_override then
			return armor_types.super_armor
		end

		local havoc_infested_override = buff_extension and buff_extension:has_keyword("infested_head_armor_override")

		if havoc_infested_override and hit_zone_name_or_nil == "head" then
			return armor_types.disgustingly_resilient
		end

		local is_rotten_armor_equipped = buff_extension and buff_extension:has_keyword("rotten_armor")

		if is_rotten_armor_equipped then
			local hitzone = hit_zone_name_or_nil

			if hitzone then
				local override_type = rotten_armor_config_settings[hitzone]

				if override_type then
					return armor_types[override_type]
				end
			end
		end
	end

	local armor_type
	local has_toughess, toughness_armor_type = _check_toughness(unit, breed)

	if has_toughess and toughness_armor_type then
		armor_type = toughness_armor_type
	elseif hit_zone_name_or_nil then
		armor_type = breed.hitzone_armor_override and attack_type_or_nil ~= "impact" and breed.hitzone_armor_override[hit_zone_name_or_nil] or breed.armor_type
	else
		armor_type = breed.armor_type
	end

	local armored_armor_override = buff_extension and buff_extension:has_keyword("armored_armor_increase")

	if armored_armor_override and armor_type == armor_types.unarmored then
		armor_type = armor_types.armored
	end

	return armor_type
end

function _check_toughness(unit, breed)
	local toughness_extension = ScriptUnit.has_extension(unit, "toughness_system")
	local has_toughess = toughness_extension and toughness_extension:current_toughness_percent() > 0
	local toughness_armor_type = breed.toughness_armor_type

	return has_toughess, toughness_armor_type
end

return Armor
