-- chunkname: @scripts/extension_systems/visual_loadout/wieldable_slot_scripts/blessed_weapon_effects.lua

local Action = require("scripts/utilities/action/action")
local Component = require("scripts/utilities/component")
local WieldableSlotScriptInterface = require("scripts/extension_systems/visual_loadout/wieldable_slot_scripts/wieldable_slot_script_interface")
local BlessedWeaponEffects = class("BlessedWeaponEffects")
local SPECIAL_ACTIVATE_VFX_ALIAS = "weapon_special_start"
local SPECIAL_ACTIVATE_SFX_ALIAS = "sfx_special_activate"
local SPECIAL_ACTIVE_LOOPING_SFX_ALIAS = "weapon_special_loop"
local DEFAULT_EFFECT_FADE_IN_TIME = 2
local DEFAULT_EFFECT_FADE_OUT_TIME = 5
local _unit_components
local _sfx_external_properties = {}
local _vfx_external_properties = {}
local _temp_target_weapon_attachements_1p = {}
local _temp_target_weapon_attachements_3p = {}

BlessedWeaponEffects.init = function (self, context, slot, weapon_template, fx_sources, item, unit_1p, unit_3p)
	local is_husk = context.is_husk
	local owner_unit = context.owner_unit

	if GameParameters.destroy_unmanaged_particles then
		self._particle_group_id = context.player_particle_group_id
	end

	self._is_husk = is_husk
	self._is_local_unit = context.is_local_unit
	self._slot_name = slot.name
	self._world = context.world
	self._wwise_world = context.wwise_world
	self._weapon_template = weapon_template

	local wieldable_slot_script_tweak_data = weapon_template.wieldable_slot_script_tweak_data

	self._wieldable_slot_script_tweak_data = wieldable_slot_script_tweak_data
	self._buff_extension = ScriptUnit.extension(owner_unit, "buff_system")
	self._fx_extension = ScriptUnit.extension(owner_unit, "fx_system")
	self._visual_loadout_extension = context.visual_loadout_extension

	local unit_data_extension = context.unit_data_extension

	self._weapon_action_component = unit_data_extension:read_component("weapon_action")
	self._inventory_slot_component = unit_data_extension:read_component(slot.name)
	self._weapon_actions = weapon_template.actions

	local fx_source_name = wieldable_slot_script_tweak_data.fx_source_name

	self._special_active_fx_source_name = fx_sources[fx_source_name]
	self._is_in_first_person = nil
	self._is_active = false
	self._is_effects_active = false
	self._effects_start_t = 0
	self._effects_end_t = 0
	self._intensity_fade_done = false
	self._looping_playing_id = nil
	self._looping_stop_event_name = nil
	self._activation_effect_id = nil
	self._weapon_material_variables_1p = {}
	self._weapon_material_variables_3p = {}

	table.clear(_temp_target_weapon_attachements_1p)
	table.clear(_temp_target_weapon_attachements_3p)

	local target_attachements_1p = slot.attachments_by_unit_1p[unit_1p]
	local target_attachements_3p = slot.attachments_by_unit_3p[unit_3p]
	local dual_wield_target_attachement_name = self._wieldable_slot_script_tweak_data and self._wieldable_slot_script_tweak_data.dual_wield_target_attachement_name

	if dual_wield_target_attachement_name then
		local dual_wield_weapon_attachements_1p = slot.attachment_map_by_unit_1p[unit_1p]
		local dual_wield_target_weapon_1p = dual_wield_weapon_attachements_1p and dual_wield_weapon_attachements_1p[dual_wield_target_attachement_name]
		local target_weapon_attachements_1p = dual_wield_target_weapon_1p and slot.attachments_by_unit_1p[dual_wield_target_weapon_1p]
		local dual_wield_weapon_attachements_3p = slot.attachment_map_by_unit_3p[unit_3p]
		local dual_wield_target_weapon_3p = dual_wield_weapon_attachements_3p and dual_wield_weapon_attachements_3p[dual_wield_target_attachement_name]
		local target_weapon_attachements_3p = dual_wield_target_weapon_3p and slot.attachments_by_unit_3p[dual_wield_target_weapon_3p]

		if target_weapon_attachements_1p and target_weapon_attachements_3p then
			if #target_weapon_attachements_1p == 0 then
				table.insert(_temp_target_weapon_attachements_1p, dual_wield_target_weapon_1p)

				target_weapon_attachements_1p = _temp_target_weapon_attachements_1p
			end

			if #target_weapon_attachements_3p == 0 then
				table.insert(_temp_target_weapon_attachements_3p, dual_wield_target_weapon_3p)

				target_weapon_attachements_3p = _temp_target_weapon_attachements_3p
			end

			_unit_components(self._weapon_material_variables_1p, target_weapon_attachements_1p)
			_unit_components(self._weapon_material_variables_3p, target_weapon_attachements_3p)
		end
	else
		_unit_components(self._weapon_material_variables_1p, target_attachements_1p)
		_unit_components(self._weapon_material_variables_3p, target_attachements_3p)
	end
end

BlessedWeaponEffects.destroy = function (self)
	if self._activation_effect_id then
		World.destroy_particles(self._world, self._activation_effect_id)

		self._activation_effect_id = nil
	end
end

BlessedWeaponEffects.wield = function (self)
	self:_set_first_and_third_person_variable()
end

BlessedWeaponEffects.unwield = function (self)
	local t = Managers.time:time("gameplay")

	if self._is_active and self:_should_end(t) then
		self._is_active = false
		self._is_effects_active = false

		self:_set_on_off(false)
		self:_set_charge_level(0)
		self:_set_intensity(0)
	end

	self:_stop_sfx_loop()
end

BlessedWeaponEffects.fixed_update = function (self, unit, dt, t, frame)
	return
end

BlessedWeaponEffects.update = function (self, unit, dt, t)
	local weapon_action_component = self._weapon_action_component
	local action_settings = Action.current_action_settings_from_component(weapon_action_component, self._weapon_actions)
	local is_valid_action = not not action_settings and not not action_settings.is_blessed_effect_action
	local time_in_action = t - weapon_action_component.start_t

	if is_valid_action and not self._is_active and self:_should_start(t, action_settings, time_in_action) then
		local action_start_time = weapon_action_component.start_t
		local effects_start_t_offset = self:_effects_start_t_offset(action_settings)
		local effect_duration_mode = self._wieldable_slot_script_tweak_data.effect_duration_mode

		if effect_duration_mode == "buff_time" then
			local special_buff_duration = action_settings.buff_duration

			self._effects_end_t = action_start_time + special_buff_duration + effects_start_t_offset
		else
			self._effects_end_t = math.huge
		end

		self._effects_start_t = action_start_time + effects_start_t_offset
		self._is_active = true
		self._intensity_fade_done = false

		self:_set_on_off(true)
		self:_set_charge_level(1)
		self:_set_intensity(0)
	elseif not is_valid_action and self._is_active and self:_should_end(t) then
		self._is_active = false
		self._is_effects_active = false

		self:_stop_sfx_loop()
		self:_set_on_off(false)
		self:_set_charge_level(0)
		self:_set_intensity(0)
	end

	local was_effects_active = self._is_effects_active

	if self._is_active and not self._looping_playing_id then
		self._is_effects_active = true

		if not was_effects_active then
			self:_trigger_activation_sfx()
			self:_trigger_activation_vfx()
		end

		self:_start_sfx_loop()
	end

	if self._is_active then
		local time_since_effect_start = t - self._effects_start_t
		local intensity_lerp_t = time_since_effect_start / (self._wieldable_slot_script_tweak_data.effect_fade_in_time or DEFAULT_EFFECT_FADE_IN_TIME)

		if not self._intensity_fade_done then
			self._intensity_fade_done = intensity_lerp_t > 1

			self:_set_intensity(math.clamp01(intensity_lerp_t))
		end

		local time_until_effect_end = self._effects_end_t - t
		local charge_level_lerp_t = math.clamp01(time_until_effect_end / (self._wieldable_slot_script_tweak_data.effect_fade_out_time or DEFAULT_EFFECT_FADE_OUT_TIME))

		if charge_level_lerp_t < 1 then
			self:_set_charge_level(charge_level_lerp_t)
		end
	end
end

BlessedWeaponEffects.update_first_person_mode = function (self, first_person_mode)
	self._is_in_first_person = first_person_mode
end

BlessedWeaponEffects._set_charge_level = function (self, charge_level)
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

BlessedWeaponEffects._set_on_off = function (self, is_on)
	local variables_1p = self._weapon_material_variables_1p
	local variables_3p = self._weapon_material_variables_3p

	for ii = 1, #variables_1p do
		local weapon_material_variable = variables_1p[ii]

		weapon_material_variable.component:toggle_on_off(is_on, weapon_material_variable.unit)
	end

	for ii = 1, #variables_3p do
		local weapon_material_variable = variables_3p[ii]

		weapon_material_variable.component:toggle_on_off(is_on, weapon_material_variable.unit)
	end
end

BlessedWeaponEffects._set_first_and_third_person_variable = function (self)
	local variables_1p = self._weapon_material_variables_1p
	local variables_3p = self._weapon_material_variables_3p

	for ii = 1, #variables_1p do
		local weapon_material_variable = variables_1p[ii]

		weapon_material_variable.component:set_stance_trigger(0, weapon_material_variable.unit)
	end

	for ii = 1, #variables_3p do
		local weapon_material_variable = variables_3p[ii]

		weapon_material_variable.component:set_stance_trigger(1, weapon_material_variable.unit)
	end
end

BlessedWeaponEffects._set_intensity = function (self, intensity)
	local variables_1p = self._weapon_material_variables_1p
	local variables_3p = self._weapon_material_variables_3p

	for ii = 1, #variables_1p do
		local weapon_material_variable = variables_1p[ii]

		weapon_material_variable.component:set_intensity(intensity, weapon_material_variable.unit)
	end

	for ii = 1, #variables_3p do
		local weapon_material_variable = variables_3p[ii]

		weapon_material_variable.component:set_intensity(intensity, weapon_material_variable.unit)
	end
end

BlessedWeaponEffects._start_sfx_loop = function (self)
	if self._looping_playing_id then
		return
	end

	local wwise_world = self._wwise_world
	local sfx_source_id = self._fx_extension:sound_source(self._special_active_fx_source_name)
	local visual_loadout_extension = self._visual_loadout_extension
	local should_play_husk_effect = self._fx_extension:should_play_husk_effect()

	table.clear(_sfx_external_properties)

	local resolved, event_name, resolved_stop, stop_event_name = visual_loadout_extension:resolve_looping_gear_sound(SPECIAL_ACTIVE_LOOPING_SFX_ALIAS, should_play_husk_effect, _sfx_external_properties)

	if resolved then
		local new_playing_id = WwiseWorld.trigger_resource_event(wwise_world, event_name, sfx_source_id)

		self._looping_playing_id = new_playing_id

		if resolved_stop then
			self._looping_stop_event_name = stop_event_name
		end
	end
end

BlessedWeaponEffects._trigger_activation_sfx = function (self)
	local sfx_source_id = self._fx_extension:sound_source(self._special_active_fx_source_name)

	table.clear(_sfx_external_properties)

	local sound_resolved, sound_event_name, has_husk_events = self._visual_loadout_extension:resolve_gear_sound(SPECIAL_ACTIVATE_SFX_ALIAS, _sfx_external_properties)

	if sound_resolved then
		local wwise_world = self._wwise_world
		local should_play_husk_effect = self._fx_extension:should_play_husk_effect()

		sound_event_name = should_play_husk_effect and has_husk_events and sound_event_name .. "_husk" or sound_event_name

		local new_playing_id = WwiseWorld.trigger_resource_event(wwise_world, sound_event_name, sfx_source_id)

		self._sound_id = new_playing_id
	end
end

BlessedWeaponEffects._trigger_activation_vfx = function (self)
	table.clear(_vfx_external_properties)

	local resolved, effect_name = self._visual_loadout_extension:resolve_gear_particle(SPECIAL_ACTIVATE_VFX_ALIAS, _vfx_external_properties)

	if resolved then
		local world = self._world
		local from_unit, from_node = self._fx_extension:vfx_spawner_unit_and_node(self._special_active_fx_source_name)
		local spawn_pos = Unit.world_position(from_unit, from_node)
		local new_effect_id = World.create_particles(world, effect_name, spawn_pos, nil, nil, self._particle_group_id)

		World.link_particles(self._world, new_effect_id, from_unit, from_node, Matrix4x4.identity(), "stop")

		self._activation_effect_id = new_effect_id
	end
end

BlessedWeaponEffects._stop_sfx_loop = function (self)
	local current_playing_id = self._looping_playing_id

	if not current_playing_id then
		return
	end

	local wwise_world = self._wwise_world
	local sfx_source_id = self._fx_extension:sound_source(self._special_active_fx_source_name)
	local stop_event_name = self._looping_stop_event_name

	if stop_event_name and sfx_source_id then
		WwiseWorld.trigger_resource_event(wwise_world, stop_event_name, sfx_source_id)
	else
		WwiseWorld.stop_event(wwise_world, current_playing_id)
	end

	self._looping_playing_id = nil
	self._looping_stop_event_name = nil
end

BlessedWeaponEffects._should_start = function (self, t, action_settings, time_in_action)
	if not action_settings then
		return false
	end

	return time_in_action >= self:_effects_start_t_offset(action_settings)
end

BlessedWeaponEffects._effects_start_t_offset = function (self, action_settings)
	if not action_settings then
		return 0
	end

	local tweak_data = self._wieldable_slot_script_tweak_data
	local effect_duration_mode = tweak_data.effect_duration_mode

	if effect_duration_mode == "buff_time" then
		local offset = tweak_data.effect_trigger_offset or 0

		return action_settings.buff_trigger_time + offset
	else
		local offset = tweak_data.effect_trigger_offset or 0

		return action_settings.activation_time + offset
	end
end

BlessedWeaponEffects._should_end = function (self, t)
	local tweak_data = self._wieldable_slot_script_tweak_data
	local effect_duration_mode = tweak_data.effect_duration_mode

	if effect_duration_mode == "buff_time" then
		return t >= self._effects_end_t
	else
		return not self._inventory_slot_component.special_active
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

implements(BlessedWeaponEffects, WieldableSlotScriptInterface)

return BlessedWeaponEffects
