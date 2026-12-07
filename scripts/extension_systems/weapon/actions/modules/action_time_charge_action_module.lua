-- chunkname: @scripts/extension_systems/weapon/actions/modules/action_time_charge_action_module.lua

require("scripts/extension_systems/weapon/actions/modules/charge_action_module")

local ActionTimeChargeActionModule = class("ActionTimeChargeActionModule", "ChargeActionModule")

ActionTimeChargeActionModule.init = function (self, is_server, physics_world, player_unit, first_person_unit, action_module_charge_component, action_context, action_params, action_settings)
	ActionTimeChargeActionModule.super.init(self, is_server, physics_world, player_unit, first_person_unit, action_module_charge_component, action_context, action_params, action_settings)

	local unit_data_extension = action_context.unit_data_extension

	self._inventory_component = unit_data_extension:write_component("inventory")
end

ActionTimeChargeActionModule.fixed_update = function (self, dt, t, time_in_action, charge_duration_override, chained_charge_value)
	local first_person_unit = self._first_person_unit
	local action_module_charge_component = self._action_module_charge_component
	local action_settings = self._action_settings
	local charge_template = self._weapon_extension:charge_template()
	local charge_at_total_time = charge_template.charge_at_total_time or 1
	local charge_duration = action_settings.total_time
	local charge_level = math.clamp01(time_in_action / charge_duration)

	charge_level = math.lerp(0, charge_at_total_time, charge_level)

	local charge_module_max_charge_func = self._action_settings.charge_module_max_charge_func

	if charge_module_max_charge_func then
		local wielded_slot = self._inventory_component.wielded_slot
		local condition_func_params = self._weapon_extension:condition_func_params(wielded_slot)
		local max_charge = charge_module_max_charge_func(action_settings, condition_func_params)

		charge_level = math.min(charge_level, max_charge)
	end

	action_module_charge_component.charge_level = charge_level

	local charge_variable = Unit.animation_find_variable(first_person_unit, "charge")

	if charge_variable then
		Unit.animation_set_variable(first_person_unit, charge_variable, charge_level)
	end
end

ActionTimeChargeActionModule.finish = function (self, reason, data, t, time_in_action, force_reset, ignore_reset, reset_action_kinds)
	local action_module_charge_component = self._action_module_charge_component
	local charge_template = self._weapon_extension:charge_template()
	local charge_at_total_time = charge_template.charge_at_total_time or 1
	local charge_duration = self._action_settings.total_time
	local charge_level = math.clamp01(time_in_action / charge_duration)

	charge_level = math.lerp(0, charge_at_total_time, charge_level)

	local charge_module_max_charge_func = self._action_settings.charge_module_max_charge_func

	if charge_module_max_charge_func then
		local wielded_slot = self._inventory_component.wielded_slot
		local condition_func_params = self._weapon_extension:condition_func_params(wielded_slot)
		local max_charge = charge_module_max_charge_func(self._action_settings, condition_func_params)

		charge_level = math.min(charge_level, max_charge)
	end

	action_module_charge_component.charge_level = charge_level

	ActionTimeChargeActionModule.super.finish(self, reason, data, t, time_in_action, force_reset, ignore_reset, reset_action_kinds)
end

return ActionTimeChargeActionModule
