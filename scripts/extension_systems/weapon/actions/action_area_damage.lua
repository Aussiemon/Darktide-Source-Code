-- chunkname: @scripts/extension_systems/weapon/actions/action_area_damage.lua

require("scripts/extension_systems/weapon/actions/action_weapon_base")

local BuffSettings = require("scripts/settings/buff/buff_settings")
local LagCompensation = require("scripts/utilities/lag_compensation")
local PowerLevelSettings = require("scripts/settings/damage/power_level_settings")
local PushAttack = require("scripts/utilities/attack/push_attack")
local Stamina = require("scripts/utilities/attack/stamina")
local DEFAULT_POWER_LEVEL = PowerLevelSettings.default_power_level
local proc_events = BuffSettings.proc_events
local ActionAreaDamage = class("ActionAreaDamage", "ActionWeaponBase")

ActionAreaDamage.init = function (self, action_context, ...)
	ActionAreaDamage.super.init(self, action_context, ...)

	local unit_data_extension = action_context.unit_data_extension

	self._block_component = unit_data_extension:write_component("block")
	self._action_area_damage_component = unit_data_extension:write_component("action_area_damage")
	self._action_module_charge_component = unit_data_extension:write_component("action_module_charge")
end

ActionAreaDamage.start = function (self, action_settings, t, time_scale, action_start_params)
	ActionAreaDamage.super.start(self, action_settings, t, time_scale, action_start_params)

	self._action_area_damage_component.has_started = false
	self._action_area_damage_component.last_damage_t = t

	if action_settings.block_during_action then
		self._block_component.is_blocking = true
	end
end

ActionAreaDamage.fixed_update = function (self, dt, t, time_in_action)
	local action_settings = self._action_settings

	if self._block_component.is_blocking and time_in_action >= action_settings.block_duration then
		self._block_component.is_blocking = false
	end

	local damage_time = action_settings.damage_time or 0
	local damage_interval = action_settings.damage_interval or nil
	local should_trigger_damage_tick = damage_time <= time_in_action and not self._action_area_damage_component.has_started

	if damage_interval then
		local next_damage_t = self._action_area_damage_component.last_damage_t + damage_interval

		should_trigger_damage_tick = damage_time <= time_in_action and next_damage_t <= t
	end

	if should_trigger_damage_tick then
		self:_do_damage(t)

		self._action_area_damage_component.has_started = true
		self._action_area_damage_component.last_damage_t = t
	end

	self:_update_delta_charge(dt)
end

ActionAreaDamage.running_action_state = function (self, t, time_in_action)
	local action_settings = self._action_settings

	if action_settings.charge_cost then
		local charge_component = self._action_module_charge_component

		if charge_component.charge_level <= 0 then
			return "charge_depleted"
		end
	end

	return nil
end

ActionAreaDamage.finish = function (self, ...)
	ActionAreaDamage.super.finish(self, ...)

	local action_settings = self._action_settings

	if self._block_component.is_blocking and not action_settings.keep_block then
		self._block_component.is_blocking = false
	end

	self._action_area_damage_component.has_started = false

	if action_settings.charge_cost then
		self._action_module_charge_component.charge_level = 0
	end
end

ActionAreaDamage._update_delta_charge = function (self, dt)
	local action_settings = self._action_settings

	if action_settings.charge_cost then
		local charge_component = self._action_module_charge_component
		local charge_template = self._weapon_extension:charge_template()
		local charge_cost = charge_template.charge_cost or 0
		local new_charge = charge_component.charge_level - charge_cost * dt

		charge_component.charge_level = math.clamp01(new_charge)
	end
end

ActionAreaDamage._do_damage = function (self, t)
	local action_settings = self._action_settings
	local number_of_units_hit = 0
	local weapon_stamina_template = self._weapon_extension:stamina_template()
	local raw_push_cost = weapon_stamina_template and weapon_stamina_template.push_cost or math.huge
	local buff_extension = self._buff_extension
	local stat_buffs = buff_extension:stat_buffs()
	local push_cost_multiplier = stat_buffs.push_cost_multiplier or 1
	local push_cost = raw_push_cost * push_cost_multiplier

	if not self._unit_data_extension.is_resimulating then
		local locomotion_component = self._locomotion_component
		local locomotion_position = locomotion_component.position
		local player_position = locomotion_position
		local rewind_ms = LagCompensation.rewind_miliseconds(self._is_server, self._is_local_unit, self._player)
		local power_level = action_settings.power_level or DEFAULT_POWER_LEVEL
		local fp_rotation = self._first_person_component.rotation
		local right = Quaternion.right(fp_rotation)
		local player_direction = Vector3.cross(right, Vector3.down())
		local player_unit = self._player_unit
		local weapon_item = self._weapon.item
		local is_predicted = true
		local push_offset = action_settings.push_offset or 0
		local push_position = player_position + player_direction * push_offset

		number_of_units_hit = PushAttack.push(self._physics_world, push_position, player_direction, rewind_ms, power_level, action_settings, player_unit, is_predicted, false)

		if number_of_units_hit > 0 and action_settings.anim_event_on_damage then
			local anim_event = action_settings.anim_event_on_damage
			local anim_event_3p = action_settings.anim_event_on_damage_3p or action_settings.anim_event_on_damage

			self:trigger_anim_event(anim_event, anim_event_3p)
		end

		self:_play_push_rumble(number_of_units_hit)
	end

	self:_play_push_particles(t)

	if not self._unit_data_extension.is_resimulating and buff_extension then
		local param_table = buff_extension:request_proc_event_param_table()

		if param_table then
			param_table.num_hit_units = number_of_units_hit

			buff_extension:add_proc_event(proc_events.on_push_finish, param_table)
		end
	end
end

ActionAreaDamage._play_push_particles = function (self, t)
	if self._unit_data_extension.is_resimulating then
		return
	end

	local fx = self._action_settings.fx

	if not fx then
		return
	end

	local effect_name = fx.vfx_effect

	if not effect_name then
		return
	end

	local spawner_name = fx.fx_source
	local fx_extension = self._fx_extension
	local link = true
	local orphaned_policy = "stop"
	local position_offset = fx.fx_position_offset and fx.fx_position_offset:unbox()
	local rotation_offset = fx.fx_rotation_offset and fx.fx_rotation_offset:unbox()

	fx_extension:spawn_unit_particles(effect_name, spawner_name, link, orphaned_policy, position_offset, rotation_offset)
end

local _external_properties = {}

ActionAreaDamage._play_push_rumble = function (self, number_of_units_hit)
	local hit_enemies = number_of_units_hit > 0

	table.clear(_external_properties)

	_external_properties.hit_enemies = hit_enemies and "true" or "false"

	self._fx_extension:trigger_exclusive_gear_wwise_event("rumble_push", _external_properties)
end

return ActionAreaDamage
