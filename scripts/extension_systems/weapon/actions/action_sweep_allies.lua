-- chunkname: @scripts/extension_systems/weapon/actions/action_sweep_allies.lua

require("scripts/extension_systems/weapon/actions/action_weapon_base")

local Health = require("scripts/utilities/health")
local HitZone = require("scripts/utilities/attack/hit_zone")
local PlayerAssistNotifications = require("scripts/utilities/player_assist_notifications")
local WieldableSlotScripts = require("scripts/extension_systems/visual_loadout/utilities/wieldable_slot_scripts")
local ActionSweepAllies = class("ActionSweepAllies", "ActionSweep")

ActionSweepAllies.init = function (self, action_context, action_params, action_settings)
	ActionSweepAllies.super.init(self, action_context, action_params, action_settings)

	self._buff_to_add = action_settings.buff_to_add
	self._stop_sweep_at_first_ally = action_settings.stop_sweep_at_first_ally
	self._impact_vfx = action_settings.impact_vfx
end

ActionSweepAllies.start = function (self, action_settings, t, time_scale, action_start_params)
	ActionSweepAllies.super.start(self, action_settings, t, time_scale, action_start_params)

	self._did_consume_ability_usage_cost = false
end

ActionSweepAllies._process_sweep_results = function (self, t, sweep_results, num_sweep_results, action_settings, attack_direction, sweep_index)
	local hit_units = self._hit_units[sweep_index]
	local unit_best_result, actor_to_unit = self:_pick_best_sweep_result_per_unit(sweep_results, num_sweep_results, hit_units)
	local ordered_units = self:_order_by_significance(unit_best_result, sweep_results, actor_to_unit, action_settings)
	local num_ordered_units = #ordered_units
	local already_partially_aborted = self:_any_sweep_aborted()
	local abort_attack, armor_aborted_attack = false, false

	for i = 1, num_ordered_units do
		local result = ordered_units[i]
		local hit_actor = result.actor
		local hit_unit = actor_to_unit[hit_actor]
		local hit_position = result.position
		local hit_normal = result.normal

		if not self._ignore_self_on_collision or self._ignore_self_on_collision and hit_unit ~= self._player_unit then
			local hit_zone_name
			local hit_zone = HitZone.get(hit_unit, hit_actor)

			if hit_zone then
				hit_zone_name = hit_zone.name
			end

			abort_attack, armor_aborted_attack = self:_process_hit(t, hit_unit, hit_actor, hit_units, action_settings, hit_position, attack_direction, hit_zone_name, hit_normal, sweep_index)

			if abort_attack then
				local assist_notification_type = action_settings.assist_notification_type

				if self._is_server and assist_notification_type and ALIVE[hit_unit] then
					if action_settings.team_notification then
						PlayerAssistNotifications.show_team_notification(hit_unit, self._player_unit, assist_notification_type)
					else
						PlayerAssistNotifications.show_notification(hit_unit, self._player_unit, assist_notification_type)
					end
				end

				if action_settings.on_target_hit_func then
					action_settings.on_target_hit_func(self._player_unit, hit_unit, self._is_server)
				end

				self:_abort_sweep(sweep_index, t, hit_unit, hit_actor)

				break
			end
		end
	end

	local special_active_at_start = self._weapon_action_component.special_active_at_start
	local hit_stickyness_settings = special_active_at_start and action_settings.hit_stickyness_settings_special_active or action_settings.hit_stickyness_settings

	if self:_can_start_stickyness(hit_stickyness_settings, abort_attack or already_partially_aborted, special_active_at_start) then
		self:_start_hit_stickyness(hit_stickyness_settings, t, attack_direction)
	elseif not already_partially_aborted then
		self:_play_hit_animations(action_settings, abort_attack, armor_aborted_attack, special_active_at_start)

		if self._wieldable_slot_scripts then
			WieldableSlotScripts.on_sweep_hit(self._wieldable_slot_scripts)
		end
	end
end

ActionSweepAllies._process_hit = function (self, t, hit_unit, hit_actor, hit_units, action_settings, hit_position, attack_direction, hit_zone_name_or_nil, hit_normal, sweep_index)
	local hit_unit_buff_extension = ScriptUnit.has_extension(hit_unit, "buff_system")

	if hit_unit_buff_extension then
		if self._is_server then
			local attacking_unit = self._player_unit

			hit_unit_buff_extension:add_internally_controlled_buff(self._buff_to_add, t, "owner_unit", attacking_unit)
		end

		if action_settings.consume_ability_usage_cost and not self._did_consume_ability_usage_cost then
			self._did_consume_ability_usage_cost = true

			self:_consume_ability_usage_cost()
		end

		self:_play_hit_effects(hit_unit, nil, hit_position, attack_direction, 0, nil, nil)

		if self._stop_sweep_at_first_ally then
			return true, false
		end
	end

	return false, false
end

local external_properties = {}

ActionSweepAllies._play_hit_effects = function (self, hit_unit, damage_profile, hit_position, attack_direction, damage, result, damage_efficiency)
	local sweep_hit_alias = "melee_sweep_hit"
	local sync_to_clients = false
	local sweep_fx_source_name = self._sweep_fx_source_name

	if sweep_fx_source_name then
		self._fx_extension:trigger_gear_wwise_event_with_source(sweep_hit_alias, external_properties, sweep_fx_source_name, sync_to_clients, false)
	end

	self._fx_extension:spawn_particles(self._impact_vfx, hit_position, Quaternion.identity())
end

return ActionSweepAllies
