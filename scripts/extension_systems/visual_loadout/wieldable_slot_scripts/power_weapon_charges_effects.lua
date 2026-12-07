-- chunkname: @scripts/extension_systems/visual_loadout/wieldable_slot_scripts/power_weapon_charges_effects.lua

local Action = require("scripts/utilities/action/action")
local WieldableSlotScriptInterface = require("scripts/extension_systems/visual_loadout/wieldable_slot_scripts/wieldable_slot_script_interface")
local PowerWeaponChargesEffects = class("PowerWeaponChargesEffects")
local THRESHOLD_VFX_ALIAS = "weapon_special_charges"
local THRESHOLD_SFX_ALIAS = "weapon_special_charges"
local THRESHOLD_FX_SOURCE = "_special_active"
local STATE = table.enum("on_cooldown", "charges_available", "activated")
local EFFECTS_TYPES = table.enum("on_cooldown", "charges_available", "sweep_trail")
local LOOPING_VFX_THRESHOLDS_PROGRESS_VARIABLE_NAME = "charge_progress"
local NON_ACTIVATED_VFX_LOOP = "power_weapon_charges_loop"
local NON_ACTIVATED_SFX_LOOP = "power_weapon_charges_loop"
local SWEEP_VFX_START_DELAY = 0.2
local SWEEP_VFX_DURATION = 0.5
local SWEEP_VFX_LOOP_ALIAS = "power_weapon_sweep_loop"
local SWEEP_END_VFX_ALIAS = "power_weapon_sweep_end"
local SWEEP_END_ATTACK_DIRECTION_VARIABLE_NAME = "attack_direction"
local _sfx_external_properties = {}
local _vfx_external_properties = {}

PowerWeaponChargesEffects.init = function (self, context, slot, weapon_template, fx_sources, item, unit_1p, unit_3p)
	self._world = context.world
	self._wwise_world = context.wwise_world
	self._is_husk = context.is_husk
	self._is_local_unit = context.is_local_unit
	self._first_person_unit = context.first_person_unit

	if GameParameters.destroy_unmanaged_particles then
		self._particle_group_id = context.player_particle_group_id
	end

	local unit_data_extension = context.unit_data_extension

	self._weapon_action_component = unit_data_extension:read_component("weapon_action")
	self._action_sweep_component = unit_data_extension:read_component("action_sweep")
	self._critical_strike_component = unit_data_extension:read_component("critical_strike")
	self._inventory_slot_component = unit_data_extension:read_component(slot.name)
	self._weapon_actions = weapon_template.actions
	self._fx_extension = context.fx_extension
	self._visual_loadout_extension = context.visual_loadout_extension
	self._fx_sources = fx_sources
	self._state = STATE.charges_available
	self._current_state = nil
	self._current_looping_effect_type = nil
	self._current_num_charges = self._inventory_slot_component.num_special_charges
	self._is_in_first_person = nil
	self._is_playing_in_first_person = nil
	self._looping_effect_ids = {}
	self._looping_playing_ids = {}
	self._looping_stop_event_names = {}
	self._current_threshold_index = 0
	self._special_charges_thresholds = nil
	self._looping_effect_threshold_progress_variable_index = nil

	local weapon_special_tweak_data = weapon_template.weapon_special_tweak_data
	local special_charges_thresholds = weapon_special_tweak_data.thresholds

	if special_charges_thresholds then
		self._special_charges_thresholds = weapon_special_tweak_data.thresholds
	end

	Managers.event:register(self, "event_on_swing_hit_stop_end", "cb_swing_hit_stop_end")
end

PowerWeaponChargesEffects.cb_swing_hit_stop_end = function (self, unit)
	if self._current_state == nil or self._is_husk or unit ~= self._first_person_unit then
		return
	end

	self:_trigger_sweep_end_effect(self._current_state)
end

PowerWeaponChargesEffects.destroy = function (self)
	self:_stop_looping_effect(EFFECTS_TYPES.on_cooldown, true)
	self:_stop_looping_effect(EFFECTS_TYPES.charges_available, true)
	Managers.event:unregister(self, "event_on_swing_hit_stop_end")
end

PowerWeaponChargesEffects._get_target_charges_threshold = function (self, num_special_charges)
	local thresholds = self._special_charges_thresholds

	for threshold_index = #thresholds, 1, -1 do
		local threshold_data = thresholds[threshold_index]

		if num_special_charges >= threshold_data.threshold then
			return threshold_index
		end
	end

	return 1
end

PowerWeaponChargesEffects._get_next_threshold_num_charges = function (self, current_threshold_index)
	if not current_threshold_index then
		return nil
	end

	local thresholds = self._special_charges_thresholds
	local num_thresholds = #thresholds
	local next_threshold = math.min(current_threshold_index + 1, num_thresholds)
	local next_threshold_data = thresholds[next_threshold]

	return next_threshold_data.threshold
end

PowerWeaponChargesEffects.wield = function (self)
	self._current_num_charges = self._inventory_slot_component.num_special_charges

	if self._special_charges_thresholds then
		self._current_threshold_index = self:_get_target_charges_threshold(self._current_num_charges)
	else
		self._current_threshold_index = 0
	end
end

PowerWeaponChargesEffects.unwield = function (self)
	self._state = nil
	self._current_state = nil

	self:_stop_looping_effect(EFFECTS_TYPES.on_cooldown, true)
	self:_stop_looping_effect(EFFECTS_TYPES.charges_available, true)
	self:_stop_vfx_loop(EFFECTS_TYPES.sweep_trail, false)
end

PowerWeaponChargesEffects.fixed_update = function (self, unit, dt, t, frame)
	return
end

PowerWeaponChargesEffects.update = function (self, unit, dt, t)
	local inventory_slot_component = self._inventory_slot_component
	local num_special_charges = inventory_slot_component.num_special_charges
	local special_active = inventory_slot_component.special_active
	local state = self._state
	local current_state = self._current_state
	local current_num_charges = self._current_num_charges

	if special_active then
		state = STATE.activated
	elseif num_special_charges == 0 then
		state = STATE.on_cooldown
	elseif num_special_charges > 0 then
		state = STATE.charges_available
	end

	if not state then
		return
	end

	local previous_threshold_index = self._current_threshold_index
	local new_threshold_index = self:_get_target_charges_threshold(self._current_num_charges)

	_vfx_external_properties.step = new_threshold_index

	local threshold_changed = previous_threshold_index ~= new_threshold_index
	local state_changed = current_state ~= state

	self:_update_looping_effects(state, state_changed, threshold_changed)
	self:_update_threshold_effects(threshold_changed, previous_threshold_index, new_threshold_index, num_special_charges)
	self:_update_sweep_effects(state, t)

	self._current_state = state
	self._current_num_charges = num_special_charges
	self._current_threshold_index = new_threshold_index
end

PowerWeaponChargesEffects._trigger_sweep_end_effect = function (self, state)
	local visual_loadout_extension = self._visual_loadout_extension
	local resolved_vfx, sweep_end_effect_name = visual_loadout_extension:resolve_gear_particle(SWEEP_END_VFX_ALIAS, _vfx_external_properties)

	if resolved_vfx then
		local world = self._world
		local fx_source_name = self._fx_sources[THRESHOLD_FX_SOURCE]
		local attack_direction = self._action_sweep_component.attack_direction or Vector3.up()
		local source_unit, source_node = self._fx_extension:vfx_spawner_unit_and_node(fx_source_name)
		local source_pos = Unit.world_position(source_unit, source_node)
		local rotation = Quaternion.look(attack_direction)
		local particle_id = World.create_particles(world, sweep_end_effect_name, source_pos, rotation, nil, self._particle_group_id)
		local threshold_progress_variable_index = World.find_particles_variable(self._world, sweep_end_effect_name, SWEEP_END_ATTACK_DIRECTION_VARIABLE_NAME)

		World.set_particles_variable(world, particle_id, threshold_progress_variable_index, attack_direction)
	end
end

PowerWeaponChargesEffects._update_sweep_effects = function (self, state, t)
	local action_settings = Action.current_action_settings_from_component(self._weapon_action_component, self._weapon_actions)
	local is_sweep_action = action_settings and action_settings.kind == "sweep" or false
	local is_after_damage_window = self._action_sweep_component.sweep_state == "after_damage_window"
	local action_start_t = self._weapon_action_component.start_t

	if not self._looping_effect_ids[EFFECTS_TYPES.sweep_trail] and is_sweep_action and t >= action_start_t + SWEEP_VFX_START_DELAY and t < action_start_t + SWEEP_VFX_START_DELAY + SWEEP_VFX_DURATION then
		self._sweep_effect_end_t = t + SWEEP_VFX_DURATION

		self:_start_vfx_loop(state, EFFECTS_TYPES.sweep_trail, SWEEP_VFX_LOOP_ALIAS)
	elseif self._looping_effect_ids[EFFECTS_TYPES.sweep_trail] and (not is_sweep_action or self._sweep_effect_end_t and t >= self._sweep_effect_end_t) then
		self:_stop_vfx_loop(EFFECTS_TYPES.sweep_trail, false)
	end
end

PowerWeaponChargesEffects._update_looping_effects = function (self, state, state_changed, threshold_changed)
	local is_in_first_person = self._is_in_first_person

	if self._is_playing_in_first_person ~= is_in_first_person then
		self:_restart_looping_vfx(state)
	end

	self._is_playing_in_first_person = is_in_first_person

	if not state_changed and threshold_changed and state == STATE.charges_available then
		self:_stop_looping_effect(EFFECTS_TYPES.charges_available, false)
		self:_start_looping_effect(state, EFFECTS_TYPES.charges_available)

		return
	elseif not state_changed then
		return
	end

	if state == STATE.activated then
		self:_stop_looping_effect(EFFECTS_TYPES.on_cooldown, false)
		self:_stop_looping_effect(EFFECTS_TYPES.charges_available, false)
	elseif state == STATE.on_cooldown then
		self:_stop_looping_effect(EFFECTS_TYPES.charges_available, false)
		self:_start_looping_effect(state, EFFECTS_TYPES.on_cooldown)
	elseif state == STATE.charges_available then
		self:_stop_looping_effect(EFFECTS_TYPES.on_cooldown, false)
		self:_start_looping_effect(state, EFFECTS_TYPES.charges_available)
	end
end

PowerWeaponChargesEffects._restart_looping_vfx = function (self, state)
	local current_state = self._current_state

	if current_state == STATE.on_cooldown then
		self:_stop_vfx_loop(EFFECTS_TYPES.on_cooldown, true)
		self:_start_vfx_loop(state, EFFECTS_TYPES.on_cooldown, NON_ACTIVATED_VFX_LOOP)
	elseif current_state == STATE.charges_available then
		self:_stop_vfx_loop(EFFECTS_TYPES.charges_available, true)
		self:_start_vfx_loop(state, EFFECTS_TYPES.charges_available, NON_ACTIVATED_VFX_LOOP)
	end
end

PowerWeaponChargesEffects._update_threshold_effects = function (self, threshold_changed, previous_threshold_index, new_threshold_index, num_special_charges)
	local visual_loadout_extension = self._visual_loadout_extension
	local world = self._world
	local current_effect_type = self._current_looping_effect_type
	local current_looping_effect_id = self._looping_effect_ids[current_effect_type]
	local threshold_progress_variable_index = self._looping_effect_threshold_progress_variable_index
	local target_num_charges = self:_get_next_threshold_num_charges(new_threshold_index)

	if current_looping_effect_id and threshold_progress_variable_index and target_num_charges and target_num_charges > 0 then
		local progress = num_special_charges / target_num_charges
		local particle_progress = Vector3(progress, progress, progress)

		World.set_particles_variable(world, current_looping_effect_id, self._looping_effect_threshold_progress_variable_index, particle_progress)
	end

	if threshold_changed and previous_threshold_index < new_threshold_index then
		local resolved_vfx, effect_name = visual_loadout_extension:resolve_gear_particle(THRESHOLD_VFX_ALIAS, _vfx_external_properties)

		if resolved_vfx then
			local fx_source_name = self._fx_sources[THRESHOLD_FX_SOURCE]
			local vfx_link_unit, vfx_link_node = self._fx_extension:vfx_spawner_unit_and_node(fx_source_name)
			local new_effect_id = World.create_particles(world, effect_name, Vector3.zero(), nil, nil, self._particle_group_id)

			World.link_particles(world, new_effect_id, vfx_link_unit, vfx_link_node, Matrix4x4.identity(), "stop")
		end

		local resolved_sfx, event_name, has_husk_events = visual_loadout_extension:resolve_gear_sound(THRESHOLD_SFX_ALIAS, _sfx_external_properties)

		if resolved_sfx then
			local wwise_world = self._wwise_world
			local fx_source_name = self._fx_sources[THRESHOLD_FX_SOURCE]
			local sfx_source_id = self._fx_extension:sound_source(fx_source_name)
			local should_play_husk_effect = self._fx_extension:should_play_husk_effect()

			event_name = should_play_husk_effect and has_husk_events and event_name .. "_husk" or event_name

			WwiseWorld.trigger_resource_event(wwise_world, event_name, sfx_source_id)
		end
	end
end

PowerWeaponChargesEffects._start_looping_effect = function (self, state, effect_type)
	self:_start_sfx_loop(effect_type)
	self:_start_vfx_loop(state, effect_type, NON_ACTIVATED_VFX_LOOP)

	self._current_looping_effect_type = effect_type
end

PowerWeaponChargesEffects._stop_looping_effect = function (self, effect_type, force_stop)
	self:_stop_sfx_loop(effect_type)
	self:_stop_vfx_loop(effect_type, force_stop)

	self._current_looping_effect_type = nil
end

PowerWeaponChargesEffects._start_sfx_loop = function (self, effect_type)
	local wwise_world = self._wwise_world
	local fx_source_name = self._fx_sources[THRESHOLD_FX_SOURCE]
	local sfx_source_id = self._fx_extension:sound_source(fx_source_name)
	local visual_loadout_extension = self._visual_loadout_extension
	local should_play_husk_effect = self._fx_extension:should_play_husk_effect()

	if effect_type == EFFECTS_TYPES.on_cooldown and should_play_husk_effect then
		return
	end

	_sfx_external_properties.state = effect_type

	local resolved, event_name, resolved_stop, stop_event_name = visual_loadout_extension:resolve_looping_gear_sound(NON_ACTIVATED_SFX_LOOP, should_play_husk_effect, _sfx_external_properties)

	if resolved then
		local new_playing_id = WwiseWorld.trigger_resource_event(wwise_world, event_name, sfx_source_id)

		self._looping_playing_ids[effect_type] = new_playing_id

		if resolved_stop then
			self._looping_stop_event_names[effect_type] = stop_event_name
		end
	end
end

PowerWeaponChargesEffects._stop_sfx_loop = function (self, effect_type)
	local wwise_world = self._wwise_world
	local fx_source_name = self._fx_sources[THRESHOLD_FX_SOURCE]
	local sfx_source_id = self._fx_extension:sound_source(fx_source_name)
	local current_playing_id = self._looping_playing_ids[effect_type]
	local stop_event_name = self._looping_stop_event_names[effect_type]

	if stop_event_name and sfx_source_id then
		WwiseWorld.trigger_resource_event(wwise_world, stop_event_name, sfx_source_id)
	else
		WwiseWorld.stop_event(wwise_world, current_playing_id)
	end

	self._looping_playing_ids[effect_type] = nil
	self._looping_stop_event_names[effect_type] = nil
end

PowerWeaponChargesEffects._start_vfx_loop = function (self, state, effect_type, particle_alias)
	local visual_loadout_extension = self._visual_loadout_extension
	local fx_extension = self._fx_extension
	local looping_effect_id = self._looping_effect_ids[effect_type]

	if looping_effect_id then
		return
	end

	_vfx_external_properties.state = state
	_vfx_external_properties.effect_type = effect_type

	local resolved, effect_name = visual_loadout_extension:resolve_gear_particle(particle_alias, _vfx_external_properties)

	if resolved then
		local world = self._world
		local fx_source_name = self._fx_sources[THRESHOLD_FX_SOURCE]
		local vfx_link_unit, vfx_link_node = fx_extension:vfx_spawner_unit_and_node(fx_source_name)
		local new_effect_id = fx_extension:spawn_particles_local(effect_name, Vector3.zero())

		World.link_particles(world, new_effect_id, vfx_link_unit, vfx_link_node, Matrix4x4.identity(), "stop")

		self._looping_effect_ids[effect_type] = new_effect_id

		local threshold_progress_variable_index = World.find_particles_variable(self._world, effect_name, LOOPING_VFX_THRESHOLDS_PROGRESS_VARIABLE_NAME)

		self._looping_effect_threshold_progress_variable_index = threshold_progress_variable_index
	end
end

PowerWeaponChargesEffects._stop_vfx_loop = function (self, effect_type, force_stop)
	local looping_effect_id = self._looping_effect_ids[effect_type]

	if not looping_effect_id then
		return
	end

	if force_stop then
		World.destroy_particles(self._world, looping_effect_id)
	else
		World.stop_spawning_particles(self._world, looping_effect_id)
	end

	self._looping_effect_ids[effect_type] = nil
	self._looping_effect_threshold_progress_variable_index = nil
end

PowerWeaponChargesEffects.update_first_person_mode = function (self, first_person_mode)
	self._is_in_first_person = first_person_mode
end

implements(PowerWeaponChargesEffects, WieldableSlotScriptInterface)

return PowerWeaponChargesEffects
