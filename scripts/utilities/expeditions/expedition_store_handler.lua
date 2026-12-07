-- chunkname: @scripts/utilities/expeditions/expedition_store_handler.lua

local BuffTemplates = require("scripts/settings/buff/buff_templates")
local Text = require("scripts/utilities/ui/text")
local CLIENT_RPCS = {
	"rpc_register_safe_zone_store_unit",
	"rpc_register_safe_zone_pickup_unit_by_pickup_spawner_unit",
	"rpc_client_expedition_on_purchase_performed",
}
local SERVER_RPCS = {}
local ExpeditionStoreHandler = class("ExpeditionStoreHandler")

ExpeditionStoreHandler.init = function (self, expedition, is_server, network_event_delegate, currency_handler, game_mode)
	self._expedition = expedition
	self._is_server = is_server
	self._network_event_delegate = network_event_delegate
	self._currency_handler = currency_handler
	self._game_mode = game_mode

	if self._is_server then
		network_event_delegate:register_session_events(self, unpack(SERVER_RPCS))
	else
		network_event_delegate:register_session_events(self, unpack(CLIENT_RPCS))
	end
end

ExpeditionStoreHandler.destroy = function (self)
	if self._is_server then
		self._network_event_delegate:unregister_events(unpack(SERVER_RPCS))
	else
		self._network_event_delegate:unregister_events(unpack(CLIENT_RPCS))
	end
end

ExpeditionStoreHandler.hot_join_sync = function (self, channel_id)
	local safe_zone_section = self._game_mode:get_active_safe_zone_section()

	if not safe_zone_section then
		return
	end

	local safe_zone_section_index = safe_zone_section.index
	local purchase_data_by_store_unit = safe_zone_section.purchase_data_by_store_unit

	if not purchase_data_by_store_unit then
		return
	end

	local unit_spawner_manager = Managers.state.unit_spawner

	for store_unit, pickup_data in pairs(purchase_data_by_store_unit) do
		local pickup_unit = pickup_data.pickup_unit
		local pickup_info = pickup_data.info
		local num_charges_left = pickup_info and pickup_info.charges or -1

		if pickup_unit then
			local pickup_spawner_level_id = unit_spawner_manager:level_index(store_unit)
			local pickup_game_object_id = unit_spawner_manager:game_object_id(pickup_unit)

			RPC.rpc_register_safe_zone_pickup_unit_by_pickup_spawner_unit(channel_id, safe_zone_section_index, pickup_game_object_id, pickup_spawner_level_id, num_charges_left)
		else
			local store_unit_level_id = unit_spawner_manager:level_index(store_unit)

			RPC.rpc_register_safe_zone_store_unit(channel_id, safe_zone_section_index, store_unit_level_id, num_charges_left)
		end
	end
end

ExpeditionStoreHandler.update = function (self, dt, t)
	if self._is_server then
		self:_server_update_safe_zone()
	else
		self:_client_update_safe_zone()
	end
end

ExpeditionStoreHandler._server_update_safe_zone = function (self, force_update)
	local safe_zone_section = self._game_mode:get_active_safe_zone_section()

	if not safe_zone_section then
		return
	end

	local safe_zone_section_index = safe_zone_section.index
	local update_products_presentation = false
	local collected_team_currency = self._currency_handler:collected_team_currency()

	if not safe_zone_section.latest_currency_update or safe_zone_section.latest_currency_update ~= collected_team_currency or force_update then
		safe_zone_section.latest_currency_update = collected_team_currency
		update_products_presentation = true
	end

	local expedition = self._expedition
	local current_section = expedition[safe_zone_section_index]
	local store_info = current_section.store_info
	local store_product_info = store_info.pickups
	local store_units = safe_zone_section.store_units

	if store_units and (not safe_zone_section.store_stocked or force_update) then
		local game_session_manager = Managers.state.game_session
		local unit_spawner_manager = Managers.state.unit_spawner
		local purchase_data_by_store_unit = safe_zone_section.purchase_data_by_store_unit or {}
		local pickup_spawner_index = 1
		local random_pickup_spawners = {}

		for i = 1, #store_units do
			local store_unit = store_units[i]
			local pickup_type = Unit.get_data(store_unit, "pickup_type")
			local interactee_extension = ScriptUnit.has_extension(store_unit, "interactee_system")
			local interaction_type = interactee_extension and interactee_extension:interaction_type()
			local interaction_only = (store_product_info[interaction_type] or store_product_info[pickup_type]) ~= nil
			local store_unit_pickup_extension = ScriptUnit.has_extension(store_unit, "pickup_system")
			local has_next_item = not interaction_only and store_unit_pickup_extension:has_next_item()
			local has_pickups_to_spawn = has_next_item and store_unit_pickup_extension:spawnable_pickups_amount() > 0

			if has_pickups_to_spawn or interaction_only then
				local existing_pickup_data = purchase_data_by_store_unit[store_unit]
				local pickup_info = existing_pickup_data and existing_pickup_data.info
				local has_charges_left = pickup_info and (not pickup_info.charges or pickup_info.charges ~= 0)
				local num_charges_left = pickup_info and pickup_info.charges or -1

				if not existing_pickup_data or not interaction_only and not Unit.alive(existing_pickup_data.pickup_unit) and has_charges_left then
					if interaction_only then
						local success = self:_register_safe_zone_pickup_unit_by_pickup_spawner_unit(safe_zone_section_index, nil, store_unit)

						if success then
							local store_unit_level_id = unit_spawner_manager:level_index(store_unit)

							game_session_manager:send_rpc_clients("rpc_register_safe_zone_store_unit", safe_zone_section_index, store_unit_level_id, num_charges_left)
						end
					else
						local pickup_unit = not interaction_only and store_unit_pickup_extension:spawn_item()
						local success = self:_register_safe_zone_pickup_unit_by_pickup_spawner_unit(safe_zone_section_index, pickup_unit, store_unit)

						if success then
							local pickup_spawner_level_id = unit_spawner_manager:level_index(store_unit)
							local pickup_game_object_id = unit_spawner_manager:game_object_id(pickup_unit)

							game_session_manager:send_rpc_clients("rpc_register_safe_zone_pickup_unit_by_pickup_spawner_unit", safe_zone_section_index, pickup_game_object_id, pickup_spawner_level_id, num_charges_left)
						end
					end
				end
			else
				random_pickup_spawners[#random_pickup_spawners + 1] = store_unit
			end
		end

		local random_store_products_to_spawn = safe_zone_section.random_store_products_to_spawn

		for i = 1, #random_store_products_to_spawn do
			local store_product_to_spawn = random_store_products_to_spawn[i]

			if pickup_spawner_index > #random_pickup_spawners then
				break
			end

			local store_unit = random_pickup_spawners[pickup_spawner_index]
			local store_unit_pickup_extension = ScriptUnit.has_extension(store_unit, "pickup_system")
			local unit_interaction_extension = ScriptUnit.has_extension(store_unit, "interaction_system")
			local interaction_only = not store_unit_pickup_extension and unit_interaction_extension
			local existing_pickup_data = purchase_data_by_store_unit[store_unit]
			local pickup_info = existing_pickup_data and existing_pickup_data.info
			local has_charges_left = pickup_info and (not pickup_info.charges or pickup_info.charges ~= 0)
			local num_charges_left = pickup_info and pickup_info.charges or -1

			if not existing_pickup_data or not interaction_only and not Unit.alive(existing_pickup_data.pickup_unit) and has_charges_left then
				local component_index
				local pickup_name = store_product_to_spawn
				local check_reserve = false

				if interaction_only then
					local success = self:_register_safe_zone_pickup_unit_by_pickup_spawner_unit(safe_zone_section_index, nil, store_unit)

					if success then
						local store_unit_level_id = unit_spawner_manager:level_index(store_unit)

						game_session_manager:send_rpc_clients("rpc_register_safe_zone_store_unit", safe_zone_section_index, store_unit_level_id, num_charges_left)
					end
				else
					local pickup_unit = store_unit_pickup_extension:spawn_specific_item(component_index, pickup_name, check_reserve)
					local success = self:_register_safe_zone_pickup_unit_by_pickup_spawner_unit(safe_zone_section_index, pickup_unit, store_unit)

					if success then
						local pickup_spawner_level_id = unit_spawner_manager:level_index(store_unit)
						local pickup_game_object_id = unit_spawner_manager:game_object_id(pickup_unit)

						game_session_manager:send_rpc_clients("rpc_register_safe_zone_pickup_unit_by_pickup_spawner_unit", safe_zone_section_index, pickup_game_object_id, pickup_spawner_level_id, num_charges_left)
					end
				end
			end

			pickup_spawner_index = pickup_spawner_index + 1
		end

		update_products_presentation = true
		safe_zone_section.store_stocked = true
	end

	if update_products_presentation then
		local purchase_data_by_store_unit = safe_zone_section.purchase_data_by_store_unit or {}

		for _, pickup_data in pairs(purchase_data_by_store_unit) do
			self:_refresh_safe_zone_unit_store_data_presentation(pickup_data)
		end
	end
end

ExpeditionStoreHandler._client_update_safe_zone = function (self)
	local safe_zone_section = self._game_mode:get_active_safe_zone_section()

	if not safe_zone_section then
		return
	end

	local collected_team_currency = self._currency_handler:collected_team_currency()

	if not safe_zone_section.latest_currency_update or safe_zone_section.latest_currency_update ~= collected_team_currency then
		safe_zone_section.latest_currency_update = collected_team_currency

		local purchase_data_by_store_unit = safe_zone_section.purchase_data_by_store_unit

		if purchase_data_by_store_unit then
			for _, pickup_data in pairs(purchase_data_by_store_unit) do
				self:_refresh_safe_zone_unit_store_data_presentation(pickup_data)
			end
		end
	end
end

ExpeditionStoreHandler.rpc_register_safe_zone_store_unit = function (self, channel_id, section_index, store_unit_level_id, num_charges_left)
	local unit_spawner_manager = Managers.state.unit_spawner
	local store_unit = unit_spawner_manager:unit(store_unit_level_id, true)

	self:_register_safe_zone_pickup_unit_by_pickup_spawner_unit(section_index, nil, store_unit, num_charges_left)
end

ExpeditionStoreHandler.rpc_register_safe_zone_pickup_unit_by_pickup_spawner_unit = function (self, channel_id, section_index, pickup_game_object_id, pickup_spawner_level_id, num_charges_left)
	local unit_spawner_manager = Managers.state.unit_spawner
	local pickup_spawner_unit = unit_spawner_manager:unit(pickup_spawner_level_id, true)
	local pickup_unit = unit_spawner_manager:unit(pickup_game_object_id) or pickup_spawner_unit

	self:_register_safe_zone_pickup_unit_by_pickup_spawner_unit(section_index, pickup_unit, pickup_spawner_unit, num_charges_left)
end

ExpeditionStoreHandler._register_safe_zone_pickup_unit_by_pickup_spawner_unit = function (self, section_index, pickup_unit, spawner_unit, num_charges_left)
	local expedition = self._expedition
	local current_section = expedition[section_index]
	local purchase_data_by_store_unit = current_section.purchase_data_by_store_unit or {}

	current_section.purchase_data_by_store_unit = purchase_data_by_store_unit

	local pickup_name = pickup_unit and Unit.get_data(pickup_unit, "pickup_type") or Unit.get_data(spawner_unit, "pickup_type")
	local is_pickup = pickup_name ~= nil
	local name

	if is_pickup then
		name = pickup_name
	else
		local interactee_extension = ScriptUnit.has_extension(spawner_unit, "interactee_system")
		local interaction_type = interactee_extension and interactee_extension:interaction_type()

		name = interaction_type
	end

	local unit_interactee_extension = ScriptUnit.has_extension(pickup_unit or spawner_unit, "interactee_system")
	local store_info = current_section.store_info
	local store_product_info = store_info.pickups
	local product_info = store_product_info[name]

	if product_info then
		local product_data = {
			is_pickup = is_pickup,
			name = name,
			pickup_name = name,
			spawner_unit = spawner_unit,
			pickup_unit = is_pickup and pickup_unit or nil,
			original_description = unit_interactee_extension:description(),
			original_extra_description = unit_interactee_extension:extra_description(),
			info = product_info,
		}

		if num_charges_left and num_charges_left > -1 then
			local pickup_info = product_data.info

			pickup_info.charges = num_charges_left
		end

		purchase_data_by_store_unit[spawner_unit] = product_data

		self:_refresh_safe_zone_unit_store_data_presentation(product_data)

		return true
	end
end

ExpeditionStoreHandler._refresh_safe_zone_unit_store_data_presentation = function (self, data)
	local expedition_currency_amount = self:_expedition_currency()
	local unit = data.pickup_unit or data.spawner_unit

	if unit and Unit.alive(unit) then
		local info = data.info
		local purchase_price = info.price
		local original_description = data.original_description
		local original_extra_description = data.original_extra_description
		local can_afford = purchase_price <= expedition_currency_amount
		local unit_interactee_extension = ScriptUnit.has_extension(unit, "interactee_system")

		if unit_interactee_extension then
			local price_text_color = can_afford and Color.terminal_icon(255, true) or Color.ui_red_light(255, true)
			local price_text = Text.apply_color_to_text(purchase_price, price_text_color)

			unit_interactee_extension:set_description("loc_game_mode_expedition_pickup_price_desc", {
				description = Localize(original_description),
				price = price_text,
			})

			local num_charges = info.charges

			if num_charges and num_charges > 0 then
				local charges_text = Localize("loc_game_mode_expedition_pickup_charges_desc", true, {
					charges = num_charges,
				})

				charges_text = Text.apply_color_to_text(charges_text, Color.terminal_icon(255, true))

				if original_extra_description then
					charges_text = charges_text .. "\n\n" .. Localize(original_extra_description)
				end

				unit_interactee_extension:set_extra_description(nil, charges_text)
			elseif num_charges and num_charges == 0 then
				unit_interactee_extension:set_extra_description(nil)
			end
		end
	end
end

ExpeditionStoreHandler.rpc_client_expedition_on_purchase_performed = function (self, channel_id, peer_id, is_level_unit, pickup_unit_id, charges_left, original_description, original_extra_description)
	local pickup_unit = Managers.state.unit_spawner:unit(pickup_unit_id, is_level_unit)
	local product_data = self:_get_safe_zone_product_data_by_purchase_unit(pickup_unit)
	local local_player_id = 1
	local player_manager = Managers.player
	local player = player_manager:player(peer_id, local_player_id)

	if player and player:is_human_controlled() then
		local current_section = self._game_mode:get_active_safe_zone_section()
		local players_purchases = current_section.players_purchases
		local name = product_data.name
		local character_id = player:character_id()

		if not players_purchases[character_id] then
			players_purchases[character_id] = {}
		end

		local current_player_purchases = players_purchases[character_id]
		local current_player_product_purchases = current_player_purchases[name] or 0

		current_player_purchases[name] = (current_player_product_purchases or 0) + 1

		local fx_extension = ScriptUnit.has_extension(player.player_unit, "fx_system")

		if fx_extension then
			fx_extension:trigger_wwise_event("wwise/events/player/play_expeditions_loot_buy", true)
		end
	end

	if charges_left > -1 then
		local pickup_info = product_data.info

		pickup_info.charges = charges_left
	end

	product_data.unit = nil

	if original_extra_description == "" then
		original_extra_description = nil
	end

	if not product_data.is_pickup then
		self:_refresh_safe_zone_unit_store_data_presentation(product_data)
	else
		self:_reset_safe_zone_pickup_unit_presentation(pickup_unit, original_description, original_extra_description)
	end

	Managers.event:trigger("expedition_player_purchase_performed", player)

	local local_player = Managers.player:local_player(local_player_id)

	if local_player == player and product_data.is_pickup then
		self:_client_purchase_flow_event()
	end
end

ExpeditionStoreHandler._client_purchase_flow_event = function (self)
	local safe_zone_section = self._game_mode:get_active_safe_zone_section()
	local safe_zone_level = safe_zone_section.safe_zone_level

	Level.trigger_event(safe_zone_level, "client_purchase")
end

ExpeditionStoreHandler._reset_safe_zone_pickup_unit_presentation = function (self, pickup_unit, original_description, original_extra_description)
	local unit_interactee_extension = ScriptUnit.has_extension(pickup_unit, "interactee_system")

	unit_interactee_extension:set_description(original_description)
	unit_interactee_extension:set_extra_description(original_extra_description)
end

ExpeditionStoreHandler._get_safe_zone_product_data_by_purchase_unit = function (self, unit)
	local current_section = self._game_mode:get_active_safe_zone_section()

	if not current_section then
		return
	end

	local purchase_data_by_store_unit = current_section.purchase_data_by_store_unit

	if not purchase_data_by_store_unit then
		return
	end

	local unit_pickup_data = purchase_data_by_store_unit[unit]

	if unit_pickup_data then
		return unit_pickup_data
	end

	for _, pickup_data in pairs(purchase_data_by_store_unit) do
		if pickup_data.pickup_unit == unit then
			return pickup_data
		end
	end
end

ExpeditionStoreHandler.is_store_product = function (self, unit)
	return self:_get_safe_zone_product_data_by_purchase_unit(unit) ~= nil
end

ExpeditionStoreHandler.can_purchase_product = function (self, interactee_unit, interactor_unit)
	local player = Managers.state.player_unit_spawn:owner(interactor_unit)

	if player then
		local pickup_data = self:_get_safe_zone_product_data_by_purchase_unit(interactee_unit)

		if pickup_data then
			local pickup_name = pickup_data.pickup_name
			local pickup_store_data = self:get_unit_store_data(interactee_unit)
			local pickup_info = pickup_store_data.info
			local player_purchase_limit_per_store = pickup_info.player_purchase_limit_per_store

			if player_purchase_limit_per_store then
				local current_section = self._game_mode:current_section()
				local players_purchases = current_section.players_purchases
				local character_id = player:character_id()
				local current_player_purchases = players_purchases[character_id]
				local current_player_product_purchases = current_player_purchases and current_player_purchases[pickup_name] or 0

				if player_purchase_limit_per_store <= current_player_product_purchases then
					return false, "loc_expeditions_store_purchase_limit_reached"
				end
			end

			local buff_name = pickup_data.buff_name

			if buff_name then
				local buff_extension = ScriptUnit.has_extension(interactor_unit, "buff_system")
				local has_buff = buff_extension and buff_extension:has_buff_using_buff_templates(buff_name)

				if has_buff then
					local current_stacks = buff_extension:current_stacks(buff_name)
					local buff_template = BuffTemplates[buff_name]
					local max_stacks = buff_template.max_stacks

					if max_stacks and max_stacks <= current_stacks then
						return false, "loc_game_mode_expedition_pickup_buff_maxed_out"
					end
				end
			end

			local peer_id = player:peer_id()
			local expedition_currency_amount = self:_expedition_currency(peer_id)
			local purchase_price = self:get_unit_store_product_price(interactee_unit)
			local can_afford = purchase_price <= expedition_currency_amount

			if not can_afford then
				local blocked_text = "loc_game_mode_expedition_pickup_insufficient_funds"

				return false, blocked_text
			end

			return true
		end
	end

	return false
end

ExpeditionStoreHandler.get_unit_store_product_price = function (self, unit)
	local pickup_data = self:_get_safe_zone_product_data_by_purchase_unit(unit)

	if pickup_data then
		local pickup_info = pickup_data.info
		local purchase_price = pickup_info.price

		return purchase_price
	end

	return nil
end

ExpeditionStoreHandler.get_unit_store_data = function (self, unit)
	local pickup_data = self:_get_safe_zone_product_data_by_purchase_unit(unit)

	return pickup_data
end

ExpeditionStoreHandler.server_perform_purchase = function (self, pickup_unit, player)
	local pickup_data = self:_get_safe_zone_product_data_by_purchase_unit(pickup_unit)
	local pickup_info = pickup_data.info
	local purchase_price = pickup_info.price
	local pickup_name = pickup_data.pickup_name

	if pickup_info.charges and pickup_info.charges > 0 then
		pickup_info.charges = pickup_info.charges - 1
	end

	local peer_id = player:peer_id()

	if player:is_human_controlled() then
		self._currency_handler:server_deduct_player_currency(peer_id, purchase_price)
		Managers.stats:record_private("hook_expedition_spent_in_store", player, purchase_price)

		local current_section = self._game_mode:current_section()
		local players_purchases = current_section.players_purchases
		local character_id = player:character_id()

		if not players_purchases[character_id] then
			players_purchases[character_id] = {}
		end

		local current_player_purchases = players_purchases[character_id]
		local current_player_product_purchases = current_player_purchases[pickup_name] or 0

		current_player_purchases[pickup_name] = (current_player_product_purchases or 0) + 1

		local fx_extension = ScriptUnit.has_extension(player.player_unit, "fx_system")

		if fx_extension then
			fx_extension:trigger_wwise_event("wwise/events/player/play_expeditions_loot_buy", true)
		end

		if Managers.telemetry_events then
			local active_safe_zone_section = self._game_mode:get_active_safe_zone_section()
			local safe_zone_section_index = active_safe_zone_section.index

			Managers.telemetry_events:expedition_store_purchase(player, pickup_name, purchase_price, safe_zone_section_index)
		end
	end

	if pickup_data.is_pickup then
		pickup_data.pickup_unit = nil
	end

	local original_description = pickup_data.original_description
	local original_extra_description = pickup_data.original_extra_description
	local is_level_unit, pickup_unit_game_object_id = Managers.state.unit_spawner:game_object_id_or_level_index(pickup_unit)
	local charges_to_send_to_client = pickup_info.charges or -1

	Managers.state.game_session:send_rpc_clients("rpc_client_expedition_on_purchase_performed", peer_id, is_level_unit, pickup_unit_game_object_id, charges_to_send_to_client, original_description, original_extra_description or "")

	if not DEDICATED_SERVER then
		self:_reset_safe_zone_pickup_unit_presentation(pickup_unit, original_description, original_extra_description)

		if pickup_data.is_pickup then
			self:_client_purchase_flow_event()
		end
	end

	local force_update = true

	self:_server_update_safe_zone(force_update)
end

ExpeditionStoreHandler._expedition_currency = function (self, optional_peer_id)
	local peer_id = optional_peer_id or Network.peer_id()

	return self._currency_handler:collected_player_currency(peer_id)
end

return ExpeditionStoreHandler
