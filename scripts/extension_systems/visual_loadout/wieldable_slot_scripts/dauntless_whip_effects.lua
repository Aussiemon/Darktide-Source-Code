-- chunkname: @scripts/extension_systems/visual_loadout/wieldable_slot_scripts/dauntless_whip_effects.lua

local WieldableSlotScriptInterface = require("scripts/extension_systems/visual_loadout/wieldable_slot_scripts/wieldable_slot_script_interface")
local ELECTRICITY_MATERIAL_LAYER = "electricity"
local DauntlessWhipEffects = class("DauntlessWhipEffects")

local function _set_electricity_material_layer(unit_1p, unit_3p, enabled)
	if unit_1p and Unit.alive(unit_1p) then
		Unit.set_material_layer(unit_1p, ELECTRICITY_MATERIAL_LAYER, enabled)
	end

	if unit_3p and Unit.alive(unit_3p) then
		Unit.set_material_layer(unit_3p, ELECTRICITY_MATERIAL_LAYER, enabled)
	end
end

DauntlessWhipEffects.init = function (self, context, slot, weapon_template, fx_sources, item, unit_1p, unit_3p)
	self._unit_1p = unit_1p
	self._unit_3p = unit_3p
end

DauntlessWhipEffects.destroy = function (self)
	_set_electricity_material_layer(self._unit_1p, self._unit_3p, false)
end

DauntlessWhipEffects.wield = function (self)
	_set_electricity_material_layer(self._unit_1p, self._unit_3p, true)
end

DauntlessWhipEffects.unwield = function (self)
	_set_electricity_material_layer(self._unit_1p, self._unit_3p, false)
end

implements(DauntlessWhipEffects, WieldableSlotScriptInterface)

return DauntlessWhipEffects
