-- chunkname: @scripts/extension_systems/ability/actions/action_cryptic_chordclaw.lua

require("scripts/extension_systems/weapon/actions/action_ability_base")

local Luggable = require("scripts/utilities/luggable")
local Vo = require("scripts/utilities/vo")
local ActionCrypticChordclaw = class("ActionCrypticChordclaw", "ActionAbilityBase")
local external_properties = {}

ActionCrypticChordclaw.init = function (self, action_context, action_params, action_settings)
	ActionCrypticChordclaw.super.init(self, action_context, action_params, action_settings)

	local unit_data_extension = action_context.unit_data_extension

	self._unit_data_extension = unit_data_extension
	self._character_sate_component = unit_data_extension:read_component("character_state")
	self._combat_ability_component = unit_data_extension:write_component("combat_ability")
	self._lunge_character_state_component = unit_data_extension:read_component("lunge_character_state")
	self._weapon_action_component = unit_data_extension:read_component("weapon_action")
	self._talent_extension = ScriptUnit.extension(self._player_unit, "talent_system")
end

ActionCrypticChordclaw.start = function (self, action_settings, t, time_scale, action_start_params)
	local inventory_component = self._inventory_component

	if inventory_component.wielded_slot ~= "slot_combat_ability" then
		return
	end

	ActionCrypticChordclaw.super.start(self, action_settings, t, time_scale, action_start_params)

	local visual_loadout_extension = self._visual_loadout_extension
	local player_unit = self._player_unit

	Luggable.drop_luggable(t, player_unit, inventory_component, visual_loadout_extension, true)

	local vo_tag = action_settings.vo_tag

	Vo.play_combat_ability_event(player_unit, vo_tag)
	table.clear(external_properties)

	local ability = self._ability

	external_properties.ability_template = ability and ability.ability_template
end

ActionCrypticChordclaw.fixed_update = function (self, dt, t, time_in_action)
	return true
end

ActionCrypticChordclaw.finish = function (self, reason, data, t, time_in_action, action_settings)
	return
end

return ActionCrypticChordclaw
