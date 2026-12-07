-- chunkname: @scripts/extension_systems/visual_loadout/wieldable_slot_scripts/burning_maul_wielded_idling_effects.lua

require("scripts/extension_systems/visual_loadout/wieldable_slot_scripts/wielded_idling_effects")

local WieldableSlotScriptInterface = require("scripts/extension_systems/visual_loadout/wieldable_slot_scripts/wieldable_slot_script_interface")
local BurningMaulWieldedIdlingEffects = class("BurningMaulWieldedIdlingEffects", "WieldedIdlingEffects")
local SOUND_STAGE_ALIAS_FX = "weapon_special_stage_interfacing"
local STAGE_RANKING = {
	empty = 1,
	full = 4,
	one = 2,
	two = 3,
}

BurningMaulWieldedIdlingEffects.init = function (self, context, slot, weapon_template, fx_sources, item, unit_1p, unit_3p)
	BurningMaulWieldedIdlingEffects.super.init(self, context, slot, weapon_template, fx_sources, item, unit_1p, unit_3p)

	local unit_data_extension = context.unit_data_extension

	self._weapon_special_tweak_data = weapon_template.weapon_special_tweak_data
	self._inventory_slot_component = unit_data_extension:read_component(slot.name)

	local sweep_source_name = fx_sources._sweep

	self._sweep_source_name = sweep_source_name
	self._current_stage = "empty"
end

BurningMaulWieldedIdlingEffects.wield = function (self)
	BurningMaulWieldedIdlingEffects.super.wield(self)
	self:_update_threshold_sfx(false)
end

BurningMaulWieldedIdlingEffects.update = function (self, unit, dt, t)
	BurningMaulWieldedIdlingEffects.super.update(self, unit, dt, t)

	local num_special_charges = self._inventory_slot_component.num_special_charges
	local max_charges = self._weapon_special_tweak_data.max_charges
	local charge_level = num_special_charges / max_charges
	local wielded_idling_source_id = self._fx_extension:sound_source(self._sfx_source_name)
	local sweep_source_id = self._fx_extension:sound_source(self._sweep_source_name)

	WwiseWorld.set_source_parameter(self._wwise_world, wielded_idling_source_id, "charge_level", charge_level)
	WwiseWorld.set_source_parameter(self._wwise_world, sweep_source_id, "charge_level", charge_level)
	self:_update_threshold_sfx(true)
end

BurningMaulWieldedIdlingEffects._update_threshold_sfx = function (self, update_stage_interfacing)
	local current_stage = self._current_stage
	local num_charges = self._inventory_slot_component.num_special_charges
	local tweak_data = self._weapon_special_tweak_data
	local thresholds = tweak_data.thresholds
	local wanted_stage = "empty"

	for ii = #thresholds, 1, -1 do
		if num_charges >= thresholds[ii].threshold then
			wanted_stage = thresholds[ii].name

			break
		end
	end

	local stage_changed = current_stage ~= wanted_stage

	if stage_changed and update_stage_interfacing then
		self:_update_stage_interfacing(current_stage, wanted_stage)
	end

	self._current_stage = wanted_stage
end

local _external_properties = {}

BurningMaulWieldedIdlingEffects._update_stage_interfacing = function (self, current_stage, wanted_stage)
	if wanted_stage == "empty" then
		return
	end

	local trigger_fx = STAGE_RANKING[wanted_stage] > STAGE_RANKING[current_stage]

	if trigger_fx then
		local visual_loadout_extension = self._visual_loadout_extension
		local should_play_husk_effect = self._fx_extension:should_play_husk_effect()

		if not should_play_husk_effect then
			_external_properties.stage = wanted_stage

			local resolved, event_name, has_husk_events = visual_loadout_extension:resolve_gear_sound(SOUND_STAGE_ALIAS_FX, _external_properties)

			if resolved then
				event_name = should_play_husk_effect and has_husk_events and event_name .. "_husk" or event_name

				local sfx_source_id = self._fx_extension:sound_source(self._sfx_source_name)

				WwiseWorld.trigger_resource_event(self._wwise_world, event_name, sfx_source_id)
			end
		end
	end
end

implements(BurningMaulWieldedIdlingEffects, WieldableSlotScriptInterface)

return BurningMaulWieldedIdlingEffects
