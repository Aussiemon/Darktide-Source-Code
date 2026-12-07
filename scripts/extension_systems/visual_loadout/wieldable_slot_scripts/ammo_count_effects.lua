-- chunkname: @scripts/extension_systems/visual_loadout/wieldable_slot_scripts/ammo_count_effects.lua

local Ammo = require("scripts/utilities/ammo")
local WieldableSlotScriptInterface = require("scripts/extension_systems/visual_loadout/wieldable_slot_scripts/wieldable_slot_script_interface")
local AmmoCountEffects = class("AmmoCountEffects")
local WWISE_PARAMETER_NAME = "weapon_ammo_count"

AmmoCountEffects.init = function (self, context, slot, weapon_template, fx_sources, item, unit_1p, unit_3p)
	local unit_data_extension = context.unit_data_extension

	self._owner_unit = context.owner_unit
	self._is_husk = context.is_husk
	self._is_local_unit = context.is_local_unit
	self._slot = slot
	self._world = context.world
	self._wwise_world = context.wwise_world
	self._fx_extension = context.fx_extension
	self._muzzle_fx_source_name = fx_sources._muzzle
	self._clip_size = 0
	self._ammo_percentage = 1
	self._inventory_slot_component = unit_data_extension:read_component(slot.name)
end

AmmoCountEffects.destroy = function (self)
	return
end

AmmoCountEffects.fixed_update = function (self, unit, dt, t, frame)
	return
end

AmmoCountEffects.update = function (self, unit, dt, t)
	local current_ammo_percentage = self._ammo_percentage
	local new_ammo_percentage = self:_source_parameter_value(dt, t)

	if new_ammo_percentage and current_ammo_percentage ~= new_ammo_percentage then
		local muzzle_source, wwise_world = self._fx_extension:sound_source(self._muzzle_fx_source_name), self._wwise_world

		WwiseWorld.set_global_parameter(wwise_world, WWISE_PARAMETER_NAME, new_ammo_percentage)
		WwiseWorld.set_source_parameter(wwise_world, muzzle_source, WWISE_PARAMETER_NAME, new_ammo_percentage)

		if IS_PLAYSTATION and self._is_local_unit then
			Managers.input.haptic_trigger_effects:set_ammo_count_percentage(new_ammo_percentage)
		end
	end

	self._ammo_percentage = new_ammo_percentage
end

AmmoCountEffects.update_first_person_mode = function (self, first_person_mode)
	return
end

AmmoCountEffects.wield = function (self)
	return
end

AmmoCountEffects.unwield = function (self)
	return
end

AmmoCountEffects._source_parameter_value = function (self, dt, t)
	local inventory_slot_component = self._inventory_slot_component
	local current_clip_size = Ammo.current_ammo_in_clips(inventory_slot_component)

	if self._clip_size ~= current_clip_size then
		local max_clip = Ammo.max_ammo_in_clips(inventory_slot_component)
		local ammo_percentage = max_clip > 0 and current_clip_size / max_clip * 100 or 0

		self._clip_size = current_clip_size

		return ammo_percentage
	end

	return nil
end

implements(AmmoCountEffects, WieldableSlotScriptInterface)

return AmmoCountEffects
