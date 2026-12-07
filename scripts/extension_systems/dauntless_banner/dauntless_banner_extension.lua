-- chunkname: @scripts/extension_systems/dauntless_banner/dauntless_banner_extension.lua

local DauntlessBannerExtension = class("DauntlessBannerExtension")

DauntlessBannerExtension.init = function (self, extension_init_context, unit, extension_init_data, ...)
	self._unit = unit
	self._owner_unit = extension_init_data.owner_unit
	self._owner_player = extension_init_data.owner_player
	self._owner_system = extension_init_context.owner_system
end

DauntlessBannerExtension.extensions_ready = function (self)
	local unit = self._unit

	self._proximity_extension = ScriptUnit.extension(unit, "proximity_system")
	self._predicted_unit_spawner_extension = ScriptUnit.extension(unit, "predicted_unit_spawner_system")

	local owner_talent_extension = ScriptUnit.extension(self._owner_unit, "talent_system")

	self._has_faith_return_talent = owner_talent_extension:has_special_rule("dauntless_banner_returns_faith_on_damage_taken")

	if self._has_faith_return_talent then
		self._faith_return_buff_index_by_player_unit = Script.new_map(4)

		Managers.event:register(self, "mission_buffs_event_player_spawned", "on_player_unit_spawn")

		local t = Managers.time:time("gameplay")
		local alive_players = Managers.state.player_unit_spawn:alive_players()

		for i = 1, #alive_players do
			local target_player = alive_players[i]
			local target_player_unit = target_player.player_unit

			self:_give_faith_return_buff_to_player(target_player_unit, t)
		end
	end

	self._proximity_extension:subscribe_proximity_notifications(unit, callback(self, "on_unit_entered_line_of_sight"), callback(self, "on_unit_exited_line_of_sight"))
end

DauntlessBannerExtension.on_unit_id_resolved = function (self)
	return
end

DauntlessBannerExtension.destroy = function (self)
	self._proximity_extension:unsubscribe_proximity_notifications(self._unit)

	if self._has_faith_return_talent then
		self:_remove_faith_return_buff_from_players()
		Managers.event:unregister(self, "mission_buffs_event_player_spawned")
	end
end

DauntlessBannerExtension.update = function (self, unit, dt, t)
	return
end

DauntlessBannerExtension.on_player_unit_spawn = function (self, player, is_respawn, player_unit)
	local t = Managers.time:time("gameplay")

	self:_give_faith_return_buff_to_player(player_unit, t)
end

DauntlessBannerExtension.on_unit_entered_line_of_sight = function (self, relation_name, t, entering_unit)
	if relation_name == "allied" then
		self._owner_system:on_ally_entered_line_of_sight(self._unit, entering_unit)
	end
end

DauntlessBannerExtension.on_unit_exited_line_of_sight = function (self, relation_name, t, exiting_unit)
	if relation_name == "allied" then
		self._owner_system:on_ally_exited_line_of_sight(self._unit, exiting_unit)
	end
end

DauntlessBannerExtension._give_faith_return_buff_to_player = function (self, player_unit, t)
	local player_buff_extension = ScriptUnit.has_extension(player_unit, "buff_system")

	if not player_buff_extension then
		return
	end

	local _, buff_index, _ = player_buff_extension:add_externally_controlled_buff("dauntless_ability_banner_faith_return", t, "owner_unit", HEALTH_ALIVE[self._owner_unit] and self._owner_unit or self._unit)

	self._faith_return_buff_index_by_player_unit[player_unit] = buff_index
end

DauntlessBannerExtension._remove_faith_return_buff_from_players = function (self)
	for player_unit, buff_index in pairs(self._faith_return_buff_index_by_player_unit) do
		local player_buff_extension = HEALTH_ALIVE[player_unit] and ScriptUnit.has_extension(player_unit, "buff_system")

		if player_buff_extension then
			player_buff_extension:remove_externally_controlled_buff(buff_index)
		end
	end

	table.clear(self._faith_return_buff_index_by_player_unit)
end

return DauntlessBannerExtension
