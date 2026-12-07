-- chunkname: @scripts/extension_systems/weapon/actions/utilities/action_utility.lua

local Ammo = require("scripts/utilities/ammo")
local FixedFrame = require("scripts/utilities/fixed_frame")
local MasterItems = require("scripts/backend/master_items")
local WeaponTemplate = require("scripts/utilities/weapon/weapon_template")
local ActionUtility = {}

ActionUtility.has_ammunition = function (inventory_slot_component, action_settings, optional_ammo_pool_index)
	local ammunition_usage = action_settings.ammunition_usage

	if ammunition_usage then
		local current_ammo = Ammo.current_ammo_in_clips(inventory_slot_component, optional_ammo_pool_index)

		if ammunition_usage <= current_ammo then
			return true
		elseif current_ammo > 0 and action_settings.allow_shots_with_less_than_required_ammo then
			return true
		else
			return false
		end
	else
		return true
	end
end

local EPSILON = 1e-05

ActionUtility.is_within_trigger_time = function (time_in_action, dt, first_trigger_time, trigger_interval)
	local first_trigger_time_fixed = FixedFrame.clamp_to_fixed_time(first_trigger_time)
	local first_trigger_diff = math.abs(time_in_action - first_trigger_time_fixed)
	local first_trigger_frame = first_trigger_diff < EPSILON
	local past_first_trigger = not first_trigger_frame and first_trigger_time_fixed < time_in_action

	if first_trigger_frame then
		return true
	elseif past_first_trigger and trigger_interval then
		if trigger_interval == math.huge then
			return true
		end

		local trigger_interval_fixed = FixedFrame.clamp_to_fixed_time(trigger_interval)
		local time_since_first_trigger_fixed = time_in_action - first_trigger_time_fixed
		local time_since_last_trigger = time_since_first_trigger_fixed % (trigger_interval_fixed + dt)
		local trigger_diff = math.abs(time_since_last_trigger - trigger_interval_fixed)
		local interval_trigger_frame = trigger_diff < EPSILON

		if interval_trigger_frame then
			return true
		end
	end

	return false
end

ActionUtility.projectile_template = function (ability_type, action_settings, weapon_template, ability_extension)
	local fire_config = action_settings and action_settings.fire_configuration
	local fire_config_projectile_template = fire_config and fire_config.projectile

	if fire_config_projectile_template then
		return fire_config_projectile_template
	end

	local weapon_template_projectile_template = weapon_template and weapon_template.projectile_template

	if weapon_template_projectile_template then
		return weapon_template_projectile_template
	end

	local ability_item = ability_type and ability_extension and ActionUtility.ability_item(ability_type, ability_extension)
	local ability_weapon_template = ability_item and WeaponTemplate.weapon_template_from_item(ability_item)
	local ability_weapon_template_projectile_template = ability_weapon_template.projectile_template

	if ability_weapon_template_projectile_template then
		return ability_weapon_template_projectile_template
	end

	return nil
end

ActionUtility.ability_item = function (ability_type, ability_extension)
	local equipped_abilities = ability_extension:equipped_abilities()
	local ability = equipped_abilities[ability_type]
	local inventory_item_name = ability.inventory_item_name or ability.inventory_item_reference
	local slot_name = ability_extension:get_slot_name(ability_type)
	local item_definitions = MasterItems.get_cached()
	local item = item_definitions[inventory_item_name]

	return item, slot_name
end

return ActionUtility
