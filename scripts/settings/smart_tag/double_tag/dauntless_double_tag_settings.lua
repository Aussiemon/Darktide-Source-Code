-- chunkname: @scripts/settings/smart_tag/double_tag/dauntless_double_tag_settings.lua

local SpecialRulesSettings = require("scripts/settings/ability/special_rules_settings")
local TalentSettings = require("scripts/settings/talent/talent_settings")
local special_rules = SpecialRulesSettings.special_rules
local dauntless_talent_settings = TalentSettings.dauntless
local COMBAT_ABILITY_TYPE = "combat_ability"

local function ability_resource_cost(talent_extension)
	local total_ability_resource_cost = 0

	if talent_extension and talent_extension:has_special_rule(special_rules.dauntless_passive_double_tag_co_strikes) then
		total_ability_resource_cost = total_ability_resource_cost + dauntless_talent_settings.dauntless_passive_double_tag_co_strikes.ability_resource_cost
	end

	if talent_extension and talent_extension:has_special_rule(special_rules.dauntless_passive_double_tag_oath) then
		total_ability_resource_cost = total_ability_resource_cost + dauntless_talent_settings.dauntless_passive_double_tag_oath.ability_resource_cost
	end

	if talent_extension and talent_extension:has_special_rule(special_rules.dauntless_passive_double_tag_taunt) then
		total_ability_resource_cost = total_ability_resource_cost + dauntless_talent_settings.dauntless_passive_double_tag_taunt.ability_resource_cost
	end

	if talent_extension and talent_extension:has_special_rule(special_rules.dauntless_passive_double_tag_stun) then
		total_ability_resource_cost = total_ability_resource_cost + dauntless_talent_settings.dauntless_passive_double_tag_stun.ability_resource_cost
	end

	return total_ability_resource_cost
end

local dauntless_double_tag_settings = {
	ability_resource_cost = ability_resource_cost,
	resolve = function (tagger_unit, target_unit, target_type)
		if target_type ~= "breed" then
			return nil
		end

		local talent_extension = ScriptUnit.has_extension(tagger_unit, "talent_system")
		local has_co_strikes = talent_extension and talent_extension:has_special_rule(special_rules.dauntless_passive_double_tag_co_strikes)
		local has_oath = talent_extension and talent_extension:has_special_rule(special_rules.dauntless_passive_double_tag_oath)
		local has_taunt = talent_extension and talent_extension:has_special_rule(special_rules.dauntless_passive_double_tag_taunt)
		local has_stun = talent_extension and talent_extension:has_special_rule(special_rules.dauntless_passive_double_tag_stun)

		if not has_co_strikes and not has_oath and not has_taunt and not has_stun then
			return nil
		end

		local ability_extension = ScriptUnit.has_extension(tagger_unit, "ability_system")

		if not ability_extension then
			return nil
		end

		local total_ability_resource_cost = ability_resource_cost(talent_extension)
		local has_enough_ability_resource = ability_extension:has_enough_ability_resource(COMBAT_ABILITY_TYPE, total_ability_resource_cost)

		if not has_enough_ability_resource then
			return nil
		end

		return "dauntless_enemy_companion_target"
	end,
}

return dauntless_double_tag_settings
