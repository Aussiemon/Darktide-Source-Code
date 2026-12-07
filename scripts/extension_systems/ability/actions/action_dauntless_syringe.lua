-- chunkname: @scripts/extension_systems/ability/actions/action_dauntless_syringe.lua

require("scripts/extension_systems/weapon/actions/action_ability_base")

local Luggable = require("scripts/utilities/luggable")
local Vo = require("scripts/utilities/vo")
local ActionDauntlessSyringe = class("ActionDauntlessSyringe", "ActionAbilityBase")
local external_properties = {}

ActionDauntlessSyringe.init = function (self, action_context, action_params, action_settings)
	ActionDauntlessSyringe.super.init(self, action_context, action_params, action_settings)

	local unit_data_extension = action_context.unit_data_extension

	self._unit_data_extension = unit_data_extension
	self._combat_ability_component = unit_data_extension:write_component("combat_ability")
end

ActionDauntlessSyringe.start = function (self, action_settings, t, time_scale, action_start_params)
	local inventory_component = self._inventory_component

	if inventory_component.wielded_slot ~= "slot_combat_ability" and inventory_component.wielded_slot ~= "slot_grenade_ability" then
		return
	end

	ActionDauntlessSyringe.super.start(self, action_settings, t, time_scale, action_start_params)

	local visual_loadout_extension = self._visual_loadout_extension
	local player_unit = self._player_unit

	Luggable.drop_luggable(t, player_unit, inventory_component, visual_loadout_extension, true)

	local vo_tag = action_settings.vo_tag

	Vo.play_combat_ability_event(player_unit, vo_tag)
	table.clear(external_properties)

	local ability = self._ability

	external_properties.ability_template = ability and ability.ability_template
	self._combat_ability_component.active = true
end

ActionDauntlessSyringe.fixed_update = function (self, dt, t, time_in_action)
	return true
end

ActionDauntlessSyringe.finish = function (self, reason, data, t, time_in_action, action_settings)
	return
end

return ActionDauntlessSyringe
