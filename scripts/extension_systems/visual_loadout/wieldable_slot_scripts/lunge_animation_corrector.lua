-- chunkname: @scripts/extension_systems/visual_loadout/wieldable_slot_scripts/lunge_animation_corrector.lua

local WieldableSlotScriptInterface = require("scripts/extension_systems/visual_loadout/wieldable_slot_scripts/wieldable_slot_script_interface")
local LungeAnimationCorrector = class("LungeAnimationCorrector")

LungeAnimationCorrector.init = function (self, context, slot, weapon_template, fx_sources, item, unit_1p, unit_3p)
	self._is_server = context.is_server
	self._is_local_unit = context.is_local_unit

	local owner_unit = context.owner_unit

	self._owner_unit = owner_unit
	self._animation_extension = ScriptUnit.extension(owner_unit, "animation_system")

	local unit_data_extension = ScriptUnit.extension(owner_unit, "unit_data_system")

	self._character_sate_component = unit_data_extension:read_component("character_state")
	self._old_state = ""
end

LungeAnimationCorrector.server_correction_occurred = function (self, unit, from_frame)
	self._server_correction_occurred = true
end

LungeAnimationCorrector.fixed_update = function (self, unit, dt, t, frame)
	return
end

local activate_anim_event = "attack_finished"
local lunging_state_name = "lunging"

LungeAnimationCorrector.update = function (self, unit, dt, t)
	local character_sate_component = self._character_sate_component
	local state_name = character_sate_component and character_sate_component.state_name

	if not self._is_server and self._wielded and self._server_correction_occurred and self._old_state == lunging_state_name and state_name ~= lunging_state_name then
		local anim_ext = self._animation_extension

		anim_ext:anim_event_with_variable_floats_1p(activate_anim_event)
	end

	self._server_correction_occurred = false
	self._old_state = state_name
end

LungeAnimationCorrector.wield = function (self)
	self._wielded = true
end

LungeAnimationCorrector.unwield = function (self)
	self._wielded = false
end

LungeAnimationCorrector.update_first_person_mode = function (self, first_person_mode)
	return
end

LungeAnimationCorrector.destroy = function (self)
	return
end

implements(LungeAnimationCorrector, WieldableSlotScriptInterface)

return LungeAnimationCorrector
