-- chunkname: @scripts/extension_systems/visual_loadout/wieldable_slot_scripts/weapon_special_charges_material_effects.lua

local Component = require("scripts/utilities/component")
local WieldableSlotScriptInterface = require("scripts/extension_systems/visual_loadout/wieldable_slot_scripts/wieldable_slot_script_interface")
local WeaponSpecialChargesMaterialEffects = class("WeaponSpecialChargesMaterialEffects")
local _unit_components

WeaponSpecialChargesMaterialEffects.init = function (self, context, slot, weapon_template, fx_sources, item, unit_1p, unit_3p)
	self._world = context.world
	self._wwise_world = context.wwise_world
	self._is_husk = context.is_husk
	self._is_local_unit = context.is_local_unit
	self._first_person_unit = context.first_person_unit

	local unit_data_extension = context.unit_data_extension

	self._weapon_action_component = unit_data_extension:read_component("weapon_action")
	self._action_sweep_component = unit_data_extension:read_component("action_sweep")
	self._critical_strike_component = unit_data_extension:read_component("critical_strike")
	self._inventory_slot_component = unit_data_extension:read_component(slot.name)
	self._current_num_charges = -1
	self._max_num_charges = 1
	self._weapon_material_variables_1p = {}
	self._weapon_material_variables_3p = {}

	local target_attachements_1p = slot.attachments_by_unit_1p[unit_1p]
	local target_attachements_3p = slot.attachments_by_unit_3p[unit_3p]

	_unit_components(self._weapon_material_variables_1p, target_attachements_1p)
	_unit_components(self._weapon_material_variables_3p, target_attachements_3p)
end

WeaponSpecialChargesMaterialEffects.destroy = function (self)
	return
end

WeaponSpecialChargesMaterialEffects.wield = function (self)
	local num_special_charges = self._inventory_slot_component.num_special_charges
	local max_num_charges = self._inventory_slot_component.max_num_special_charges

	self:_update_charge_level(num_special_charges, max_num_charges)

	self._current_num_charges = num_special_charges
	self._max_num_charges = max_num_charges
end

WeaponSpecialChargesMaterialEffects.unwield = function (self)
	return
end

WeaponSpecialChargesMaterialEffects.fixed_update = function (self, unit, dt, t, frame)
	return
end

WeaponSpecialChargesMaterialEffects.update = function (self, unit, dt, t)
	local inventory_slot_component = self._inventory_slot_component
	local num_special_charges = inventory_slot_component.num_special_charges

	if self._current_num_charges ~= num_special_charges then
		self:_update_charge_level(num_special_charges, self._max_num_charges)

		self._current_num_charges = num_special_charges
	end
end

WeaponSpecialChargesMaterialEffects.update_first_person_mode = function (self, first_person_mode)
	return
end

WeaponSpecialChargesMaterialEffects._update_charge_level = function (self, num_special_charges, max_num_special_charges)
	if max_num_special_charges == 0 then
		return
	end

	local charge_level = math.clamp01(num_special_charges / max_num_special_charges)
	local variables_1p = self._weapon_material_variables_1p
	local variables_3p = self._weapon_material_variables_3p

	for ii = 1, #variables_1p do
		local weapon_material_variable = variables_1p[ii]

		weapon_material_variable.component:set_charge_level(charge_level, weapon_material_variable.unit)
	end

	for ii = 1, #variables_3p do
		local weapon_material_variable = variables_3p[ii]

		weapon_material_variable.component:set_charge_level(charge_level, weapon_material_variable.unit)
	end
end

function _unit_components(components, attachments)
	local num_attachments = #attachments

	for ii = 1, num_attachments do
		local attachment_unit = attachments[ii]
		local unit_components = Component.get_components_by_name(attachment_unit, "WeaponMaterialVariables")

		for _, component in ipairs(unit_components) do
			components[#components + 1] = {
				unit = attachment_unit,
				component = component,
			}
		end
	end
end

implements(WeaponSpecialChargesMaterialEffects, WieldableSlotScriptInterface)

return WeaponSpecialChargesMaterialEffects
