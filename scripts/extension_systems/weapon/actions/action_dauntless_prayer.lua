-- chunkname: @scripts/extension_systems/weapon/actions/action_dauntless_prayer.lua

require("scripts/extension_systems/weapon/actions/action_ability_base")

local BuffSettings = require("scripts/settings/buff/buff_settings")
local TalentSettings = require("scripts/settings/talent/talent_settings")
local SpecialRulesSettings = require("scripts/settings/ability/special_rules_settings")
local Vo = require("scripts/utilities/vo")
local proc_events = BuffSettings.proc_events
local special_rules = SpecialRulesSettings.special_rules
local prayer_talent_settings = TalentSettings.dauntless.abilities.prayer
local ActionDauntlessPrayer = class("ActionDauntlessPrayer", "ActionAbilityBase")
local external_properties = {}

ActionDauntlessPrayer.init = function (self, action_context, action_params, action_settings)
	ActionDauntlessPrayer.super.init(self, action_context, action_params, action_settings)

	local unit_data_extension = action_context.unit_data_extension

	self._unit_data_extension = unit_data_extension
	self._weapon_action_component = unit_data_extension:read_component("weapon_action")
	self._combat_ability_component = unit_data_extension:write_component("combat_ability")
	self._squared_radius = prayer_talent_settings.radius * prayer_talent_settings.radius
	self._dot_threshold = prayer_talent_settings.dot
end

ActionDauntlessPrayer.start = function (self, action_settings, t, time_scale, action_start_params)
	ActionDauntlessPrayer.super.start(self, action_settings, t, time_scale, action_start_params)

	self._combat_ability_component.active = true

	local buff_extension = self._buff_extension
	local locomotion_component = self._locomotion_component
	local locomotion_position = locomotion_component.position
	local player_position = locomotion_position
	local player_unit = self._player_unit
	local vo_tag = action_settings.vo_tag

	Vo.play_combat_ability_event(player_unit, vo_tag)

	local talent_extension = ScriptUnit.has_extension(player_unit, "talent_system")
	local has_empowering_prayer = talent_extension and talent_extension:has_special_rule(special_rules.dauntless_empowering_prayer)
	local has_prayer_holy = talent_extension and talent_extension:has_special_rule(special_rules.dauntless_prayer_holy)
	local has_prayer_healing = talent_extension and talent_extension:has_special_rule(special_rules.dauntless_prayer_healing)
	local source_name = action_settings.sound_source or "head"
	local sync_to_clients = action_settings.has_husk_sound
	local include_client = false

	table.clear(external_properties)
	self._fx_extension:trigger_gear_wwise_event_with_source("dauntless_ability_prayer", nil, source_name, sync_to_clients, include_client)

	local anim = action_settings.anim
	local anim_3p = action_settings.anim_3p or anim

	if anim then
		self:trigger_anim_event(anim, anim_3p)
	end

	self:_play_vfx(player_position, action_settings.vfx)

	if not self._is_server then
		return
	end

	if not buff_extension then
		return
	end

	local buffs = action_settings.buffs
	local buff_to_add_to_self = buffs.buff_to_add_to_self

	if buff_to_add_to_self then
		buff_extension:add_internally_controlled_buff(buff_to_add_to_self, t, "owner_unit", player_unit)
	end

	local empowering_prayer_buff = buffs.empowering_prayer_buff

	if has_empowering_prayer and empowering_prayer_buff then
		buff_extension:add_internally_controlled_buff(empowering_prayer_buff, t, "owner_unit", player_unit)
	end

	local prayer_holy_buff = buffs.prayer_holy_buff

	if has_prayer_holy and prayer_holy_buff then
		buff_extension:add_internally_controlled_buff(prayer_holy_buff, t, "owner_unit", player_unit)
	end

	local prayer_healing_buff = buffs.prayer_healing_buff

	if has_prayer_healing and prayer_healing_buff then
		buff_extension:add_internally_controlled_buff(prayer_healing_buff, t, "owner_unit", player_unit)
	end

	local buff_to_add_to_allies = buffs.buff_to_add_to_allies

	if buff_to_add_to_allies then
		local look_rot = self._first_person_component.rotation
		local look_dir = Quaternion.forward(look_rot)
		local look_flat = Vector3.normalize(Vector3.flat(look_dir))
		local alive_players = Managers.state.player_unit_spawn:alive_players()

		for i = 1, #alive_players do
			local target_player = alive_players[i]
			local target_player_unit = target_player.player_unit

			if target_player_unit ~= player_unit then
				local capsule_bottom = POSITION_LOOKUP[target_player_unit]
				local dist_squared = Vector3.distance_squared(capsule_bottom, player_position)
				local offset_flat = Vector3.flat(capsule_bottom - player_position)
				local dot = 1

				if Vector3.length_squared(offset_flat) > 0 then
					dot = Vector3.dot(look_flat, Vector3.normalize(offset_flat))
				end

				if dist_squared <= self._squared_radius and dot >= self._dot_threshold then
					local target_player_buff_extension = ScriptUnit.has_extension(target_player_unit, "buff_system")

					if target_player_buff_extension then
						target_player_buff_extension:add_internally_controlled_buff(buff_to_add_to_allies, t, "owner_unit", player_unit)

						if has_empowering_prayer and empowering_prayer_buff then
							target_player_buff_extension:add_internally_controlled_buff(empowering_prayer_buff, t, "owner_unit", player_unit)
						end

						if has_prayer_holy and prayer_holy_buff then
							target_player_buff_extension:add_internally_controlled_buff(prayer_holy_buff, t, "owner_unit", player_unit)
						end

						if has_prayer_healing and prayer_healing_buff then
							target_player_buff_extension:add_internally_controlled_buff(prayer_healing_buff, t, "owner_unit", player_unit)
						end
					end
				end
			end
		end
	end

	local param_table = buff_extension:request_proc_event_param_table()

	if param_table then
		param_table.unit = player_unit
		param_table.ability_cost = self._ability_cost_at_start

		buff_extension:add_proc_event(proc_events.on_combat_ability, param_table)
	end
end

ActionDauntlessPrayer.finish = function (self, reason, data, t, time_in_action, action_settings)
	ActionDauntlessPrayer.super.finish(self, reason, data, t, time_in_action, action_settings)

	self._combat_ability_component.active = false
end

ActionDauntlessPrayer._play_vfx = function (self, player_position, vfx)
	local vfx_pos = player_position + Vector3.up()
	local rotation, scale

	for i = 1, #vfx do
		self._fx_extension:spawn_particles(vfx[i], vfx_pos, rotation, scale)
	end
end

return ActionDauntlessPrayer
