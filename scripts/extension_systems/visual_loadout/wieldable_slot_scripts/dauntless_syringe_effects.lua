-- chunkname: @scripts/extension_systems/visual_loadout/wieldable_slot_scripts/dauntless_syringe_effects.lua

local WieldableSlotScriptInterface = require("scripts/extension_systems/visual_loadout/wieldable_slot_scripts/wieldable_slot_script_interface")
local DauntlessSyringeEffects = class("DauntlessSyringeEffects")
local SLOT_AND_NODE_SCALING = {
	{
		node_name = "j_rightforearmroll1",
		slot_name = "slot_gear_upperbody",
		scaling_1p = {
			disabled = 1,
			enabled = 0.85,
		},
		scaling_3p = {
			disabled = 1,
			enabled = 0.8,
		},
	},
	{
		node_name = "j_rightforearmroll2",
		slot_name = "slot_gear_upperbody",
		scaling_1p = {
			disabled = 1,
			enabled = 0.97,
		},
		scaling_3p = {
			disabled = 1,
			enabled = 0.8,
		},
	},
}

local function _enable_scaleable_joint(owner_unit, enabled)
	local first_person_unit = owner_unit

	if HEALTH_ALIVE[first_person_unit] then
		local visual_loadout_extension = ScriptUnit.has_extension(first_person_unit, "visual_loadout_system")

		if visual_loadout_extension then
			for _, node_scaling_data in ipairs(SLOT_AND_NODE_SCALING) do
				local node_unit_1p, node_index_1p, node_unit_3p, node_index_3p = visual_loadout_extension:_unit_and_node_from_node_name(node_scaling_data.slot_name, node_scaling_data.node_name)

				if node_unit_1p and node_index_1p then
					local scaling_data_1p, scaling_data_3p = node_scaling_data.scaling_1p, node_scaling_data.scaling_3p

					if enabled then
						Unit.set_local_scale(node_unit_1p, node_index_1p, Vector3(scaling_data_1p.enabled, scaling_data_1p.enabled, scaling_data_1p.enabled))
						Unit.set_local_scale(node_unit_3p, node_index_3p, Vector3(scaling_data_3p.enabled, scaling_data_3p.enabled, scaling_data_3p.enabled))
					else
						Unit.set_local_scale(node_unit_1p, node_index_1p, Vector3(scaling_data_1p.disabled, scaling_data_1p.disabled, scaling_data_1p.disabled))
						Unit.set_local_scale(node_unit_3p, node_index_3p, Vector3(scaling_data_3p.disabled, scaling_data_3p.disabled, scaling_data_3p.disabled))
					end
				end
			end
		end
	end
end

DauntlessSyringeEffects.init = function (self, context, slot, weapon_template, fx_sources, item, unit_1p, unit_3p)
	self._unit_1p = unit_1p
	self._unit_3p = unit_3p
	self._owner_unit = context.owner_unit
end

DauntlessSyringeEffects.destroy = function (self)
	_enable_scaleable_joint(self._owner_unit, false)
end

DauntlessSyringeEffects.wield = function (self)
	_enable_scaleable_joint(self._owner_unit, true)
end

DauntlessSyringeEffects.unwield = function (self)
	_enable_scaleable_joint(self._owner_unit, false)
end

implements(DauntlessSyringeEffects, WieldableSlotScriptInterface)

return DauntlessSyringeEffects
