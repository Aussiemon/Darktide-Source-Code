-- chunkname: @scripts/managers/live_event/live_event_manager.lua

local Items = require("scripts/utilities/items")
local LiveEvents = require("scripts/settings/live_event/live_events")
local Promise = require("scripts/foundation/utilities/promise")
local UISoundEvents = require("scripts/settings/ui/ui_sound_events")
local LiveEventManager = class("LiveEventManager")
local REFRESH_TIMER_SUCCESS = 300
local REFRESH_TIMER_FAILURE = 60
local STATE_FAIL_DELAY = 60
local CLIENT_RPCS = {
	"rpc_live_event_trigger_combat_feed",
	"rpc_live_event_pledge_result",
}

LiveEventManager.init = function (self, is_host, event_delegate)
	self._events = {}
	self._backend_events = {}
	self._events_by_name = {}
	self._listener_ids = {}
	self._hub_mutators = {}
	self._is_host = not not is_host
	self._event_delegate = event_delegate

	if not is_host then
		self._event_delegate:register_connection_events(self, unpack(CLIENT_RPCS))
	end

	self._players = {}
	self._time_since_update = 0
end

LiveEventManager.destroy = function (self)
	local refresh_promise = self._refresh_promise

	if refresh_promise and refresh_promise:is_pending() then
		refresh_promise:cancel()
	end

	self:_stop_all_active_events()

	if not self._is_host then
		self._event_delegate:unregister_events(unpack(CLIENT_RPCS))
	end
end

LiveEventManager.add_player = function (self, id, account_id, is_local)
	local player_data = {
		id = id,
		account_id = account_id,
		is_local = is_local,
		progress = {},
	}

	self._players[id] = player_data
end

LiveEventManager.has_player = function (self, id)
	return self._players[id] ~= nil
end

LiveEventManager.remove_player = function (self, id)
	local player_data = self._players[id]
	local active_events = self:get_active_events()
	local promises = self:_register_player_progress(player_data, active_events)

	self._players[id] = nil

	return promises
end

LiveEventManager._register_player_progress = function (self, player_data, active_events)
	local promises = {}

	if not player_data or table.is_empty(active_events) then
		return promises
	end

	local account_id = player_data.account_id

	if not self._is_host or not account_id then
		return promises
	end

	local id = player_data.id

	for event_id, _ in pairs(active_events) do
		local has_data = player_data.progress[event_id] ~= nil

		if event_id and has_data then
			self:_update_player_xp(id, event_id)

			local event_xp = table.nested_get(player_data, "progress", event_id, "xp")

			if event_xp and event_xp ~= 0 then
				local promise = Managers.backend.interfaces.tracks:modify_track_account_state(account_id, event_id, event_xp):catch(function (error)
					if type(error) == "string" then
						Log.error("LiveEventManager", "Failed to modify track account state:\n%s\n-------", error)
					else
						Log.error("LiveEventManager", "Failed to modify track account state:\n%s\n-------", table.tostring(error, 5))
					end
				end)

				table.insert(promises, promise)
			end
		end
	end

	return promises
end

LiveEventManager._player_in_session = function (self, id)
	for _, player in pairs(Managers.player:players()) do
		local player_id = player.remote and player.stat_id or player:local_player_id()

		if player_id == id then
			return true
		end
	end

	return false
end

LiveEventManager.remove_all = function (self)
	local active_events = self:get_active_events()
	local players = self._players
	local promises = {}

	for id, player_data in pairs(players) do
		if self:_player_in_session(id) then
			local register_promises = self:_register_player_progress(player_data, active_events)

			if #register_promises > 0 then
				promises = table.append(promises, register_promises)
			end
		end
	end

	table.clear(players)

	if #promises == 0 then
		return Promise.resolved()
	end

	return Promise.all(unpack(promises))
end

LiveEventManager._on_tier_claimed_success = function (self, id, event_id, completed_tier, result)
	local event_data = self._events[event_id]
	local player_data = self._players[id]

	if not event_data or not player_data then
		return Promise.resolved()
	end

	local progress_data = table.nested_get(player_data, "progress", event_id)

	if not progress_data then
		return Promise.resolved()
	end

	local rewards = result.body.rewards

	for _, reward in pairs(rewards) do
		if reward.type == "currency" then
			local reason = Localize("loc_event_tier_completed")

			Managers.event:trigger("event_add_notification_message", "currency", {
				reason = reason,
				currency = reward.currency,
				amount = reward.amount,
			})
		elseif reward.type == "item" then
			local rewarded_master_item = Items.register_track_reward(reward)
			local sound_event = UISoundEvents.character_news_feed_new_item
			local reason = Localize("loc_item_rewarded_from_live_event")

			Managers.event:trigger("event_add_notification_message", "item_granted", {
				reason = reason,
				item = rewarded_master_item,
			}, nil, sound_event)
		end
	end

	progress_data.tier = progress_data.tier + 1

	return Managers.data_service.store:on_event_tier_completed(result):next(callback(self, "_claim_next_tier", id, event_id))
end

LiveEventManager._on_tier_claimed_fail = function (self, id, event_id, completed_tier, error)
	Log.warning("LiveEventManager", "Failed to claim reward for tier %s with error: %s", completed_tier, type(error) == "table" and table.tostring(error, 3) or error)
	Managers.data_service.store:invalidate_wallets_cache()

	return Promise.rejected(error)
end

LiveEventManager._claim_next_tier = function (self, id, event_id)
	local event_data = self._events[event_id]
	local player_data = self._players[id]

	if not event_data or not player_data then
		return Promise.resolved()
	end

	local progress_data = table.nested_get(player_data, "progress", event_id)

	if not progress_data then
		return Promise.resolved()
	end

	local tier = progress_data.tier
	local value = progress_data.value
	local tier_data = event_data.tiers[tier + 2]

	if not tier_data or value < tier_data.target then
		return Promise.resolved()
	end

	local account_id = player_data.account_id

	if not account_id then
		return
	end

	return Managers.backend.interfaces.tracks:claim_track_tier(event_id, tier + 1, account_id):next(callback(self, "_on_tier_claimed_success", id, event_id, tier + 1), callback(self, "_on_tier_claimed_fail", id, event_id, tier + 1))
end

LiveEventManager._on_track_state_success = function (self, id, event_id, backend_data)
	if backend_data == nil then
		backend_data = {
			state = {
				rewarded = -1,
				xpTracked = 0,
			},
		}
	end

	local player_data = self._players[id]

	if not player_data then
		return
	end

	local progress_data = player_data.progress[event_id]

	if not progress_data then
		return
	end

	progress_data.promise = nil
	progress_data.backend_data = backend_data

	local backend_state = backend_data.state

	if not backend_state.rewarded then
		Log.warning("LiveEventManager", "on_track_state_success bad data")
	end

	progress_data.value = backend_state.xpTracked
	progress_data.tier = backend_state.rewarded
	progress_data.update_timer = nil

	return self:_claim_next_tier(id, event_id)
end

LiveEventManager._on_track_state_fail = function (self, id, event_id, error)
	if math.floor(error.code / 100) == 4 then
		Log.info("LiveEventManager", "Backend failed with error %d for user '%s' and event '%s'. Using dummy data.", error.code, id, event_id)

		return self:_on_track_state_success(id, event_id)
	end

	local player_data = self._players[id]
	local progress_data = player_data and player_data.progress[event_id]

	if progress_data then
		progress_data.promise = nil
		progress_data.update_timer = 0
	end

	return Promise.rejected(error)
end

LiveEventManager._update_player_xp = function (self, id, event_id)
	local is_host = self._is_host

	if not is_host then
		return
	end

	local player_data = self._players[id]
	local event_data = player_data.progress[event_id]

	event_data.xp = math.max(self:_get_current_xp(id, event_id), event_data.xp or 0)
end

LiveEventManager._update_player = function (self, dt, id)
	local player_data = self._players[id]
	local account_id = player_data.account_id

	for event_id, _ in pairs(self._events) do
		if not player_data.progress[event_id] then
			player_data.progress[event_id] = {}
		end

		local event_data = player_data.progress[event_id]
		local has_timer = event_data.update_timer ~= nil

		if has_timer then
			event_data.update_timer = event_data.update_timer + dt
		end

		local should_write = account_id and (player_data.is_local or self._is_host)
		local has_data = event_data.value ~= nil
		local can_write = not event_data.promise and (not has_timer or event_data.update_timer >= STATE_FAIL_DELAY)
		local should_update = should_write and not has_data and can_write

		if should_update then
			event_data.promise = Managers.backend.interfaces.tracks:get_track_state(event_id, account_id):next(callback(self, "_on_track_state_success", id, event_id), callback(self, "_on_track_state_fail", id, event_id))
		end

		self:_update_player_xp(id, event_id)
	end
end

LiveEventManager.refresh_progress = function (self)
	for _, player_data in pairs(self._players) do
		local progress = player_data.progress

		for event_id, _ in pairs(self._events) do
			if progress[event_id] and not progress[event_id].promise then
				progress[event_id] = nil
			end
		end
	end
end

LiveEventManager._needs_update = function (self, dt, t)
	return self._time_since_update > REFRESH_TIMER_SUCCESS
end

LiveEventManager._start_event = function (self, event_id)
	local event_data = self._events[event_id]

	if not self._listener_ids[event_id] then
		self._listener_ids[event_id] = {}
	end

	local template = self:get_event_template(event_id)
	local combat_feed = template.combat_feed

	if combat_feed and self._is_host then
		if combat_feed.stat_id then
			if not self._listener_ids[event_id] then
				self._listener_ids[event_id] = {}
			end

			local event_listener_ids = self._listener_ids[event_id]

			event_listener_ids[#event_listener_ids + 1] = Managers.stats:add_listener("TEAM", {
				combat_feed.stat_id,
			}, callback(self, "_trigger_combat_feed", event_id))
		end

		if combat_feed.stats then
			if not self._listener_ids[event_id] then
				self._listener_ids[event_id] = {}
			end

			local event_listener_ids = self._listener_ids[event_id]

			for i = 1, #combat_feed.stats do
				event_listener_ids[#event_listener_ids + 1] = Managers.stats:add_listener("TEAM", {
					combat_feed.stats[i].stat_id,
				}, callback(self, "_trigger_combat_feed", event_id))
			end
		end
	end
end

LiveEventManager._stop_event = function (self, event_id)
	if not self._listener_ids or not self._listener_ids[event_id] then
		Log.warning("LiveEventManager", "Trying to stop event '%s' that doesn't have any listeners.", event_id)

		return
	end

	local event_listener_ids = self._listener_ids[event_id]

	for i = 1, #event_listener_ids do
		Managers.stats:remove_listener(event_listener_ids[i])
	end

	self._listener_ids[event_id] = nil
end

LiveEventManager._stop_all_active_events = function (self)
	if not self._listener_ids then
		return
	end

	local event_ids = table.keys(self._listener_ids)

	for i = 1, #event_ids do
		self:_stop_event(event_ids[i])
	end

	self._listener_ids = nil
end

LiveEventManager._update_events = function (self, dt, t)
	local server_time = Managers.backend:get_server_time(t)

	for event_id, event_data in pairs(self._events) do
		local starts_at, ends_at = event_data.starts_at, event_data.ends_at
		local has_values = starts_at and ends_at
		local is_active = has_values and starts_at <= server_time and server_time <= ends_at

		if event_data.is_active ~= is_active then
			if event_data.is_active and not is_active then
				self:_stop_event(event_id)
				Managers.event:trigger("event_live_event_deactivated", event_id)
			elseif not event_data.is_active and is_active then
				self:_start_event(event_id)
				Managers.event:trigger("event_live_event_activated", event_id)
			end
		end

		event_data.is_active = is_active
	end
end

LiveEventManager.update = function (self, dt, t)
	local is_refreshing = self._refresh_promise

	if not is_refreshing then
		self._time_since_update = self._time_since_update + dt
	end

	local needs_update = self:_needs_update(dt, t)

	if needs_update and not is_refreshing then
		self:refresh()
	end

	for id, _ in pairs(self._players) do
		if self:_player_in_session(id) then
			self:_update_player(dt, id)
		end
	end

	self:_update_events(dt, t)
	self:_reconcile_hub_mutators()
end

local function _is_in_hub()
	local game_mode = Managers.state and Managers.state.game_mode

	return game_mode ~= nil and game_mode:game_mode_name() == "hub"
end

LiveEventManager._reconcile_hub_mutators = function (self)
	local hub_mutators = self._hub_mutators
	local mutator_manager = Managers.state and Managers.state.mutator

	if not mutator_manager then
		if next(hub_mutators) then
			table.clear(hub_mutators)
		end

		return
	end

	local desired

	if self._is_host and _is_in_hub() then
		for _, event_template in pairs(LiveEvents) do
			local event_hub_mutators = type(event_template) == "table" and event_template.hub_mutators

			if event_hub_mutators then
				for i = 1, #event_hub_mutators do
					desired = desired or {}
					desired[event_hub_mutators[i]] = true
				end
			end
		end
	end

	for mutator_name, _ in pairs(hub_mutators) do
		if not desired or not desired[mutator_name] then
			mutator_manager:unload_mutator_from_name(mutator_name)

			hub_mutators[mutator_name] = nil
		end
	end

	if desired then
		for mutator_name, _ in pairs(desired) do
			if not hub_mutators[mutator_name] then
				mutator_manager:load_mutator_from_name(mutator_name)

				hub_mutators[mutator_name] = true
			end
		end
	end
end

LiveEventManager.hub_mutator_for_event = function (self, event_id)
	local mutator_manager = Managers.state and Managers.state.mutator

	if not mutator_manager then
		return nil
	end

	local event_template = LiveEvents[event_id]
	local event_hub_mutators = event_template and event_template.hub_mutators

	if not event_hub_mutators or #event_hub_mutators == 0 then
		return nil
	end

	return mutator_manager:mutator(event_hub_mutators[1])
end

local function get_template_name_from_old_category(str)
	if type(str) ~= "string" then
		return
	end

	local parts = string.split(str, "-")

	if #parts < 2 or parts[1] ~= "event" then
		return
	end

	return table.concat(table.slice(parts, 2, #parts - 2), "-")
end

local function get_template_name_from_track_name(str)
	if type(str) ~= "string" then
		return
	end

	str = string.gsub(str, "-", "_")

	local parts = string.split(str, "_")

	return table.concat(table.slice(parts, 1, #parts - 1), "_")
end

local function get_template_name(backend_data)
	local name = backend_data.name
	local template_name = get_template_name_from_track_name(name)

	if LiveEvents[template_name] then
		return template_name
	end

	local category = backend_data.category

	template_name = get_template_name_from_old_category(category)

	if LiveEvents[template_name] then
		return template_name
	end

	local id = backend_data.id
end

LiveEventManager._clear_events = function (self)
	table.clear(self._events)
	table.clear(self._backend_events)
end

local TEMP_KEYS = {}

LiveEventManager._add_event = function (self, backend_data, ids)
	local id = backend_data.id
	local template_name = get_template_name(backend_data)

	if not template_name then
		return
	end

	local tiers = {}
	local backend_tiers = backend_data.tiers
	local tier_count = backend_tiers and #backend_tiers or 0

	for i = 1, tier_count do
		local tier = backend_tiers[i]

		if tier.xpLimit > 0 then
			local rewards = {}

			for _, reward in table.sorted(tier.rewards, TEMP_KEYS) do
				rewards[#rewards + 1] = {
					id = reward.id,
					type = reward.type,
					amount = reward.amount,
					currency = reward.currency,
				}
			end

			table.clear(TEMP_KEYS)

			tiers[i] = {
				backend_index = i - 1,
				target = tier.xpLimit,
				rewards = rewards,
			}
		end
	end

	local starts_at = tonumber(backend_data.validFrom)
	local ends_at = tonumber(backend_data.validTo)

	if not ids or not ids[id] then
		Log.info("LiveEventManager", "Adding new event '%s' with template '%s'.", id, template_name)
	end

	local events = self._events
	local event_data = {
		is_active = false,
		id = id,
		template_name = template_name,
		starts_at = starts_at,
		ends_at = ends_at,
		tiers = tiers,
		backend_tiers = backend_tiers,
	}

	events[id] = event_data
	self._events_by_name[template_name] = event_data
end

LiveEventManager._on_refresh_success = function (self, backend_events)
	self._refresh_promise = nil
	self._time_since_update = 0

	local ids = table.set(table.keys(self._events or {}))

	self:_clear_events()

	self._backend_events = backend_events

	for i = 1, #backend_events do
		local event_data = backend_events[i]

		self:_add_event(event_data, ids)
	end

	table.sort(self._events, function (a, b)
		return a.starts_at > b.starts_at
	end)
end

LiveEventManager._on_refresh_fail = function (self, error)
	self._refresh_promise = nil
	self._time_since_update = REFRESH_TIMER_SUCCESS - REFRESH_TIMER_FAILURE

	return Promise.rejected(error)
end

LiveEventManager.refresh = function (self)
	if self._refresh_promise then
		return self._refresh_promise
	end

	self._refresh_promise = Managers.backend.interfaces.tracks:get_event_tracks():next(callback(self, "_on_refresh_success"), callback(self, "_on_refresh_fail"))
end

LiveEventManager.events = function (self)
	return self._events
end

LiveEventManager.get_raw_backend_events = function (self)
	return self._backend_events
end

LiveEventManager._active_event = function (self)
	local active_events = self:get_active_events()
	local _, event_data = next(active_events)

	return event_data
end

LiveEventManager.active_template = function (self)
	local active_event = self:_active_event()

	return active_event and LiveEvents[active_event.template_name]
end

LiveEventManager.active_event_id = function (self)
	local active_events = self:get_active_events()
	local event_id = next(active_events)

	return event_id
end

LiveEventManager._get_current_xp = function (self, id, event_id)
	local event = self._events[event_id]

	if not event then
		return 0
	end

	local segments, stat_values, banked = self:_get_segmented_progress(id, event_id)
	local total = LiveEventManager.combine_progress(segments, stat_values, banked)

	return total - banked
end

LiveEventManager.active_progress = function (self, optional_id)
	local id = optional_id or 1
	local player_data = self._players[id]

	if not player_data then
		return 0
	end

	local event_id = self:active_event_id()
	local progress_data = player_data.progress[event_id]

	if not progress_data or not progress_data.value then
		return 0
	end

	return (progress_data.value or 0) + self:_get_current_xp(id, event_id)
end

LiveEventManager.active_completion_rate = function (self, optional_id)
	local event_id = self:active_event_id()

	if not event_id then
		return nil
	end

	local player_progress = self:active_progress(optional_id)
	local event_data = self._events[event_id]
	local tiers = event_data and event_data.tiers
	local max_tier = tiers and tiers[#tiers]
	local max_progress = max_tier and max_tier.target

	if not max_progress or max_progress <= 0 then
		return 0
	end

	local active_completion_rate = player_progress / max_progress

	return active_completion_rate
end

LiveEventManager.active_time_left = function (self, optional_t)
	local event_data = self:_active_event()

	if not event_data or not event_data.ends_at then
		return 0
	end

	return self:event_time_left(optional_t, event_data.id)
end

LiveEventManager._show_combat_feed_message = function (self, amount, stat_id, optional_caused_by_peer_id)
	local event_data = self:_active_event()

	if not event_data then
		return
	end

	local template = LiveEvents[event_data.template_name]
	local combat_feed = template.combat_feed

	if not combat_feed then
		return
	end

	local loc_key = combat_feed.loc_key

	if not loc_key and combat_feed.stats then
		for i = 1, #combat_feed.stats do
			if combat_feed.stats[i].stat_id == stat_id then
				loc_key = combat_feed.stats[i].loc_key
			end
		end
	end

	local localization_data = {
		amount = amount,
	}

	localization_data.player_name = optional_caused_by_peer_id and Managers.player:player(optional_caused_by_peer_id, 1):name()

	local message = Localize(loc_key, true, localization_data)
	local notification_type = table.nested_get(Managers.save:account_data(), "interface_settings", "crafting_pickup_notification_type")

	if notification_type == "combat_feed" then
		Managers.event:trigger("event_add_combat_feed_message", message)
	elseif notification_type == "notification" then
		Managers.event:trigger("event_add_notification_message", "default", message)
	end
end

LiveEventManager.rpc_live_event_pledge_result = function (self, channel_id, success, amount, faction_lookup)
	Managers.event:trigger("event_leftover_pledge_result", success, amount, faction_lookup)
end

LiveEventManager.rpc_live_event_trigger_combat_feed = function (self, channel_id, amount, stat_id, optional_caused_by_peer_id)
	self:_show_combat_feed_message(amount, stat_id, optional_caused_by_peer_id)
end

LiveEventManager._trigger_combat_feed = function (self, event_id, listener_id, stat_id, amount, optional_caused_by_player)
	local peer_id = optional_caused_by_player and optional_caused_by_player:peer_id()

	if self._is_host then
		Managers.state.game_session:send_rpc_clients("rpc_live_event_trigger_combat_feed", amount, stat_id, peer_id)
	end
end

LiveEventManager.get_event_data = function (self, event_id)
	return self._events[event_id]
end

LiveEventManager.get_event_name = function (self, event_id)
	local event_template = self:get_event_template(event_id)

	return event_template and event_template.name
end

LiveEventManager.get_event_wallet_settings = function (self, event_id)
	local event_template = self:get_event_template(event_id)

	return event_template and event_template.event_material_wallet_settings
end

LiveEventManager.get_active_events = function (self)
	local active_events = {}

	for event_id, event_data in pairs(self._events) do
		if event_data.is_active then
			active_events[event_id] = event_data
		end
	end

	return active_events
end

LiveEventManager.get_event_template = function (self, event_id)
	if not event_id then
		return nil
	end

	local event_data = self._events[event_id]

	if not event_data then
		return nil
	end

	local template_name = event_data.template_name
	local event_template = LiveEvents[template_name]

	return event_template
end

LiveEventManager.get_event_tiers = function (self, event_id)
	local event_data = self._events[event_id]

	return event_data and event_data.tiers
end

LiveEventManager.event_progress = function (self, optional_player_id, event_id)
	local id = optional_player_id or 1
	local player_data = self._players[id]

	if not player_data then
		return 0
	end

	local progress_data = player_data.progress[event_id]

	if not progress_data or not progress_data.value then
		return 0
	end

	return (progress_data.value or 0) + self:_get_current_xp(id, event_id)
end

LiveEventManager.event_completion_rate = function (self, optional_player_id, event_id)
	local player_progress = self:event_progress(optional_player_id, event_id)
	local event_tiers = self:get_event_tiers(event_id)
	local event_data = self._events[event_id]
	local max_tier = event_tiers and event_tiers[#event_tiers]
	local max_progress = max_tier and max_tier.target

	if not max_progress or max_progress <= 0 then
		return 0
	end

	local active_completion_rate = player_progress / max_progress

	return active_completion_rate
end

LiveEventManager.event_time_left = function (self, optional_t, event_id)
	local live_events = self:get_active_events()

	if not live_events or not live_events[event_id] then
		return 0
	end

	local event_data = live_events[event_id]

	if not event_data or not event_data.ends_at then
		return 0
	end

	local t = Managers.backend:get_server_time(optional_t or Managers.time:time("main"))

	return (event_data.ends_at - t) / 1000
end

LiveEventManager.is_event_active = function (self, event_id)
	local event_data = self._events[event_id]

	return event_data and event_data.is_active
end

LiveEventManager.get_event_data_by_name = function (self, template_name)
	return self._events_by_name[template_name]
end

LiveEventManager.get_event_by_track_name = function (self, track_name)
	local backend_events = self:get_raw_backend_events() or {}

	for i = 1, #backend_events do
		local event = backend_events[i]

		if event.name == track_name then
			return event
		end
	end

	return nil
end

LiveEventManager.get_tier_guards = function (self, track_name, stat_category, stat_name)
	local tier_guards = {}
	local event = self:get_event_by_track_name(track_name)

	if not event then
		return nil
	end

	for j = 1, #event.tiers do
		local guards = event.tiers[j].guards and event.tiers[j].guards.global

		if guards then
			for k = 1, #guards do
				local guard = guards[k]

				if guard.type == "stat" and guard.category == stat_category and guard.name == stat_name then
					tier_guards[#tier_guards + 1] = guard
				end
			end
		end
	end

	return tier_guards
end

LiveEventManager.objective_segments = function (template, tiers)
	local tier_count = tiers and #tiers or 0
	local objectives = template.objectives

	if not objectives then
		local ceiling = tier_count > 0 and tiers[tier_count].target or 0

		return {
			{
				first_tier = 1,
				stat = template.stat,
				condition = template.condition,
				last_tier = tier_count,
				ceiling = ceiling,
				span = ceiling,
			},
		}
	end

	local segments = {}
	local cursor = 1
	local prev_ceiling = 0
	local count = #objectives

	for i = 1, count do
		local objective = objectives[i]
		local is_last = i == count
		local last_tier

		if is_last then
			last_tier = tier_count
		else
			last_tier = cursor + (objective.tiers or 0) - 1

			if tier_count <= last_tier then
				last_tier = tier_count
			end
		end

		local ceiling = last_tier >= 1 and last_tier <= tier_count and tiers[last_tier].target or prev_ceiling

		segments[#segments + 1] = {
			stat = objective.stat,
			condition = objective.condition,
			first_tier = cursor,
			last_tier = last_tier,
			ceiling = ceiling,
			span = ceiling - prev_ceiling,
		}
		prev_ceiling = ceiling
		cursor = last_tier + 1
	end

	return segments
end

LiveEventManager.combine_progress = function (segments, stat_values, banked_progress)
	local banked = banked_progress or 0
	local total = 0
	local prev_ceiling = 0
	local count = #segments

	for i = 1, count do
		local value = stat_values[i] or 0
		local banked_in_segment = math.max(banked - prev_ceiling, 0)

		if i == count then
			total = total + banked_in_segment + value
		else
			local span = segments[i].span
			local segment_progress = math.min(math.min(banked_in_segment, span) + value, span)

			total = total + segment_progress

			if segment_progress < span then
				break
			end

			prev_ceiling = prev_ceiling + span
		end
	end

	return total
end

LiveEventManager.segment_progress = function (segments, stat_values, banked_progress)
	local banked = banked_progress or 0
	local results = {}
	local prev_ceiling = 0
	local locked = false
	local count = #segments

	for i = 1, count do
		local segment = segments[i]
		local span = segment.span
		local value = stat_values and stat_values[i] or 0
		local banked_in_segment = math.max(banked - prev_ceiling, 0)
		local progress = banked_in_segment + value

		if i < count then
			progress = math.min(progress, span)
		end

		local complete = span <= 0 or span <= progress
		local result = table.clone(segment)

		result.prev_ceiling = prev_ceiling
		result.progress = locked and 0 or progress
		result.complete = not locked and complete
		result.locked = locked
		results[i] = result
		locked = locked or not complete
		prev_ceiling = prev_ceiling + span
	end

	return results
end

LiveEventManager._get_segmented_progress = function (self, id, event_id)
	local event = self._events[event_id]
	local template = event and LiveEvents[event.template_name]

	if not template then
		return {}, {}, 0
	end

	local segments = LiveEventManager.objective_segments(template, event.tiers)
	local stat_values = {}

	for i = 1, #segments do
		local stat_id = segments[i].stat

		stat_values[i] = stat_id and Managers.stats:read_user_stat(id, stat_id) or 0
	end

	local player_data = self._players[id]
	local progress_data = player_data and player_data.progress[event_id]

	return segments, stat_values, progress_data and progress_data.value or 0
end

LiveEventManager.event_segment_progress = function (self, optional_player_id, event_id)
	return LiveEventManager.segment_progress(self:_get_segmented_progress(optional_player_id or 1, event_id))
end

LiveEventManager.sorted_active_event_ids = function (active_events)
	if not active_events then
		return {}
	end

	local ids = {}

	for event_id, _ in pairs(active_events) do
		ids[#ids + 1] = event_id
	end

	if #ids < 2 then
		return ids
	end

	table.sort(ids, function (a, b)
		local a_starts_at = active_events[a] and active_events[a].starts_at
		local b_starts_at = active_events[b] and active_events[b].starts_at

		if a_starts_at and b_starts_at and a_starts_at ~= b_starts_at then
			return b_starts_at < a_starts_at
		end

		return tostring(a) < tostring(b)
	end)

	return ids
end

return LiveEventManager
