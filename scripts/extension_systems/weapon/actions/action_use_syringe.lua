-- chunkname: @scripts/extension_systems/weapon/actions/action_use_syringe.lua

require("scripts/extension_systems/weapon/actions/action_weapon_base")

local ActionUtility = require("scripts/extension_systems/weapon/actions/utilities/action_utility")
local BuffSettings = require("scripts/settings/buff/buff_settings")
local PlayerAssistNotifications = require("scripts/utilities/player_assist_notifications")
local PlayerUnitStatus = require("scripts/utilities/attack/player_unit_status")
local PlayerUnitVisualLoadout = require("scripts/extension_systems/visual_loadout/utilities/player_unit_visual_loadout")
local SpecialRulesSettings = require("scripts/settings/ability/special_rules_settings")
local Vo = require("scripts/utilities/vo")
local special_rules = SpecialRulesSettings.special_rules
local ActionUseSyringe = class("ActionUseSyringe", "ActionWeaponBase")

ActionUseSyringe.init = function (self, action_context, action_params, action_settings)
	ActionUseSyringe.super.init(self, action_context, action_params, action_settings)

	self._talent_extension = ScriptUnit.extension(self._player_unit, "talent_system")

	local unit_data_extension = self._unit_data_extension

	self._action_module_target_finder_component = unit_data_extension:write_component("action_module_target_finder")
	self._lunge_character_state_component = unit_data_extension:write_component("lunge_character_state")
end

ActionUseSyringe.start = function (self, action_settings, t, time_scale, action_start_params)
	ActionUseSyringe.super.start(self, action_settings, t, time_scale, action_start_params)

	if action_settings.use_lunge_target then
		local lunge_character_state_component = self._lunge_character_state_component

		if not lunge_character_state_component.lunge_target then
			lunge_character_state_component.lunge_target = self._action_module_target_finder_component.target_unit_1
		end
	end

	local is_resimulating = self._unit_data_extension.is_resimulating
	local target_unit = self:_target_unit()
	local anim_event = not target_unit and action_settings.no_target_cast_anim_event or action_settings.has_target_anim_event
	local anim_event_3p = not target_unit and action_settings.no_target_cast_anim_event_3p or action_settings.has_target_anim_event_3p

	if anim_event then
		self:trigger_anim_event(anim_event, anim_event_3p)
	end

	local vo_tag = action_settings.vo_tag

	if vo_tag and not is_resimulating then
		Vo.play_combat_ability_event(self._player_unit, vo_tag)
	end

	local gear_sound_alias = action_settings.gear_sound_alias

	if gear_sound_alias and not is_resimulating then
		self._fx_extension:trigger_gear_wwise_event_with_source(gear_sound_alias, nil, "head", true, false)
	end

	self._did_use = false
end

ActionUseSyringe.finish = function (self, reason, data, t, time_in_action)
	ActionUseSyringe.super.finish(self, reason, data, t, time_in_action)

	local action_settings = self._action_settings
	local action_module_target_finder_component = self._action_module_target_finder_component

	action_module_target_finder_component.target_unit_1 = nil
	action_module_target_finder_component.target_unit_2 = nil
	action_module_target_finder_component.target_unit_3 = nil

	if action_settings.use_lunge_target then
		self._lunge_character_state_component.lunge_target = nil
	end

	if self._did_use then
		local inventory_slot_component = self._inventory_slot_component

		if action_settings.remove_item_from_inventory then
			inventory_slot_component.unequip_slot = true
		else
			inventory_slot_component.unwield_slot = true
		end
	end
end

ActionUseSyringe.running_action_state = function (self, t, time_in_action)
	if self:_should_exit_without_target(time_in_action) then
		return "exit_without_target"
	end
end

ActionUseSyringe.fixed_update = function (self, dt, t, time_in_action)
	if self._unit_data_extension.is_resimulating then
		return
	end

	local time_scale = self._weapon_action_component.time_scale
	local action_settings = self._action_settings
	local use_time = action_settings.use_time / time_scale
	local target_unit = self:_target_unit()
	local should_use = ActionUtility.is_within_trigger_time(time_in_action, dt, use_time) and target_unit

	if should_use then
		self._did_use = true

		local action_module_target_finder_component = self._action_module_target_finder_component

		action_module_target_finder_component.target_unit_1 = nil
		action_module_target_finder_component.target_unit_2 = nil
		action_module_target_finder_component.target_unit_3 = nil

		local lunge_character_state_component = self._lunge_character_state_component

		lunge_character_state_component.lunge_target = nil

		local consume_ability_usage_cost = action_settings.consume_ability_usage_cost

		if consume_ability_usage_cost then
			self:_consume_ability_usage_cost()
		end

		local pause_ability_resource_regen = action_settings.pause_ability_resource_regen

		if pause_ability_resource_regen and self._ability_type then
			local ability_extension = self._ability_extension

			ability_extension:pause_ability_resource_regen(self._ability_type)
		end

		local has_override_buff_rule = self._talent_extension:has_special_rule(special_rules.buff_target_buff_name_override_one)
		local has_override_buff_rule_two = self._talent_extension:has_special_rule(special_rules.buff_target_buff_name_override_two)
		local buff_name = has_override_buff_rule and action_settings.override_buff_name_one or has_override_buff_rule_two and action_settings.override_buff_name_two or action_settings.buff_name
		local target_buff_extension = ScriptUnit.has_extension(target_unit, "buff_system")

		if target_buff_extension and buff_name then
			if target_unit == self._player_unit or self._is_server then
				target_buff_extension:add_internally_controlled_buff(buff_name, t, "owner_unit", self._player_unit)
			end

			local assist_notification_type = action_settings.assist_notification_type

			if self._is_server and assist_notification_type and ALIVE[target_unit] then
				if action_settings.team_notification then
					PlayerAssistNotifications.show_team_notification(target_unit, self._player_unit, assist_notification_type)
				else
					PlayerAssistNotifications.show_notification(target_unit, self._player_unit, assist_notification_type)
				end
			end
		end

		local owner_buff_extension = ScriptUnit.extension(self._player_unit, "buff_system")
		local param_table = owner_buff_extension:request_proc_event_param_table()

		if param_table then
			owner_buff_extension:add_proc_event(BuffSettings.proc_events.on_syringe_used, param_table)
		end

		if action_settings.on_target_hit_func then
			action_settings.on_target_hit_func(self._player_unit, target_unit, self._is_server, action_settings)
		end

		if self._is_server then
			local player = Managers.player:player_by_unit(self._player_unit)

			if player then
				local telemetry_reporter_manager = Managers.telemetry_reporters

				telemetry_reporter_manager:reporter("used_items"):register_event(player, "syringe")
			end

			if player then
				local visual_loadout_extension = ScriptUnit.has_extension(self._player_unit, "visual_loadout_system")
				local weapon_template = visual_loadout_extension and visual_loadout_extension:weapon_template_from_slot("slot_pocketable_small")
				local pickup_name = weapon_template and weapon_template.name
				local picked_up_at_t = visual_loadout_extension and visual_loadout_extension:equipped_t_from_slot("slot_pocketable_small") or t
				local time_hoarded = t - picked_up_at_t
				local tension = Managers.state.pacing:tension()
				local combat_state = Managers.state.pacing:combat_state()
				local data = {
					pickup_name = pickup_name,
					used_on_ally = not action_settings.self_use,
					time_held = time_hoarded,
					tension = tension,
					combat_state = combat_state,
				}

				Managers.telemetry_events:player_used_stimm(player, data)
			end
		end

		self:_report_use_to_stat_system(target_unit)

		if self._is_server or target_unit == self._player_unit then
			self:_play_hit_react_anim(action_settings, target_unit)

			local hit_reaction_sound_event = action_settings.hit_reaction_sound_event

			if hit_reaction_sound_event then
				local fx_extension = ScriptUnit.extension(target_unit, "fx_system")

				fx_extension:trigger_exclusive_wwise_event(hit_reaction_sound_event)
			end
		end
	end

	if self._did_use then
		local remove_time = action_settings.remove_item_from_inventory_time or action_settings.total_time
		local should_unequip = remove_time <= time_in_action

		if should_unequip then
			local inventory_component = self._inventory_component
			local player_unit = self._player_unit

			PlayerUnitVisualLoadout.wield_previous_weapon_slot(inventory_component, player_unit, t)
		end
	end

	if self:_should_exit_without_target(time_in_action) then
		local running_action_state_to_action_input = action_settings.running_action_state_to_action_input
		local chains_exit = running_action_state_to_action_input and running_action_state_to_action_input.exit_without_target

		if not chains_exit then
			return true
		end
	end
end

ActionUseSyringe._should_exit_without_target = function (self, time_in_action)
	local action_settings = self._action_settings

	return not self._did_use and not self:_target_unit() and action_settings.exit_without_target and time_in_action > action_settings.minimum_time
end

ActionUseSyringe._play_hit_react_anim = function (self, action_settings, target_unit)
	local unit_data_extension = ScriptUnit.has_extension(target_unit, "unit_data_system")
	local character_state_component = unit_data_extension and unit_data_extension:read_component("character_state")

	if character_state_component and PlayerUnitStatus.is_disabled(character_state_component) then
		return
	end

	local animation_extension = ScriptUnit.extension(target_unit, "animation_system")
	local hit_react_anim_1p = action_settings.hit_reaction_anim_event
	local hit_react_anim_3p = action_settings.hit_reaction_anim_event_3p

	if hit_react_anim_1p then
		animation_extension:anim_event_1p(hit_react_anim_1p)
	end

	if hit_react_anim_3p then
		animation_extension:anim_event(hit_react_anim_3p)
	end
end

ActionUseSyringe._target_unit = function (self)
	local action_settings = self._action_settings
	local target_unit

	if action_settings.use_lunge_target then
		target_unit = self._lunge_character_state_component.lunge_target or self._action_module_target_finder_component.target_unit_1
	else
		target_unit = self._action_module_target_finder_component.target_unit_1
	end

	local self_use = action_settings.self_use or action_settings.self_use_if_no_target and not target_unit
	local target = self_use and self._player_unit or target_unit
	local validate_target_func = action_settings.validate_target_func

	if validate_target_func and not validate_target_func(target) then
		return nil
	end

	return target
end

ActionUseSyringe._report_use_to_stat_system = function (self, target)
	local syringe_data = {}
	local action_settings = self._action_settings
	local player = Managers.player:player_by_unit(self._player_unit)

	if player then
		local visual_loadout_extension = ScriptUnit.has_extension(self._player_unit, "visual_loadout_system")
		local weapon_template = visual_loadout_extension and visual_loadout_extension:weapon_template_from_slot("slot_pocketable_small")
		local pickup_name = weapon_template and weapon_template.name
		local used_on_ally = not action_settings.self_use
		local target_player = Managers.player:player_by_unit(target)

		syringe_data.target_player = target_player
		syringe_data.pickup_name = pickup_name
		syringe_data.used_on_ally = used_on_ally

		Managers.stats:record_private("hook_on_syringe_use", player, syringe_data)
		Managers.event:trigger("event_player_action_use_syringe", player, syringe_data)
	end
end

return ActionUseSyringe
