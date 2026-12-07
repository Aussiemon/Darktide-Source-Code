-- chunkname: @scripts/managers/mechanism/mechanisms/mechanism_expedition.lua

local CircumstanceTemplates = require("scripts/settings/circumstance/circumstance_templates")
local Expedition = require("scripts/utilities/expedition")
local ExpeditionSpawner = require("scripts/loading/expedition_spawner")
local ExpeditionTemplates = require("scripts/settings/expeditions/expedition_templates")
local MatchmakingConstants = require("scripts/settings/network/matchmaking_constants")
local MechanismBase = require("scripts/managers/mechanism/mechanisms/mechanism_base")
local Missions = require("scripts/settings/mission/mission_templates")
local PromiseContainer = require("scripts/utilities/ui/promise_container")
local StateGameplay = require("scripts/game_states/game/state_gameplay")
local StateLoading = require("scripts/game_states/game/state_loading")
local ThemePackage = require("scripts/foundation/managers/package/utilities/theme_package")
local HOST_TYPES = MatchmakingConstants.HOST_TYPES
local MechanismExpedition = class("MechanismExpedition", "MechanismBase")
local READY_FOR_SCORE_TIMEOUT = 400
local ALLOWED_PROFILE_CHANGES_EXTRA_TIME = 5

MechanismExpedition.init = function (self, ...)
	MechanismExpedition.super.init(self, ...)

	self._promise_container = PromiseContainer:new()
	self._pending_state_change = false

	Expedition.start_fetch_slot_data_from_location()
	Expedition.start_fetch_dsl_data_from_levels()

	local context = self._context

	if context.server_channel then
		self._is_owner = false
		self._is_syncing = true
		self._game_session_id = Managers.connection:matched_game_session_id()
		self._party_id = Managers.connection:initial_party_id()

		Log.info("MechanismExpedition", "Entered mechanism with party_id: %s, game_session_id: %s", self._party_id, self._game_session_id)
		self._network_event_delegate:register_connection_channel_events(self, context.server_channel, "rpc_sync_mechanism_data_expedition")
	else
		self._is_owner = true
		self._is_owner_mission_server = Managers.connection:is_dedicated_mission_server()

		local mission_name = context.mission_name
		local challenge, resistance, circumstance_name, side_mission, backend_mission_id
		local host_type = Managers.connection:host_type()
		local expedition_step, layout_seed, layout_config_name, node_id

		if self._is_owner_mission_server then
			challenge = context.challenge
			resistance = context.resistance
			circumstance_name = context.circumstance_name
			side_mission = context.side_mission
			backend_mission_id = context.backend_mission_id
			expedition_step = context.current_location_index or 1
			layout_seed = GameParameters.expedition_layout_seed or math.random_seed()
			layout_config_name = GameParameters.expedition_layout_config_name or nil
			node_id = context.expedition_node_id or nil

			Log.info("MechanismExpedition", "Using mission backend data for challenge(%s), resistance (%s), circumstance(%s), side_mission(%s)", challenge, resistance, circumstance_name, side_mission)
		else
			challenge = context.challenge or DevParameters.challenge
			resistance = context.resistance or DevParameters.resistance
			circumstance_name = context.circumstance_name or GameParameters.circumstance or DevParameters.circumstance
			side_mission = context.side_mission or GameParameters.side_mission or DevParameters.side_mission
			expedition_step = context.current_location_index or GameParameters.expedition_step or tonumber(DevParameters.expedition_step)
			layout_seed = context.layout_seed or GameParameters.expedition_layout_seed or tonumber(DevParameters.expedition_layout_seed) or math.random_seed()
			backend_mission_id = nil
			layout_config_name = context.layout_config_name or GameParameters.expedition_layout_config_name or DevParameters.expedition_layout_config_name or nil
			node_id = context.expedition_node_id or nil

			Log.info("MechanismExpedition", "Using context or dev parameters for challenge(%s), resistance (%s), circumstance(%s), side_mission(%s)", challenge, resistance, circumstance_name, side_mission)
		end

		if not CircumstanceTemplates[circumstance_name] then
			Log.error("MechanismExpedition", "[init] circumstance_name '%s' does not exists. Fallback to 'default'", circumstance_name)

			circumstance_name = "default"
		end

		local data = self._mechanism_data
		local mission_template = Missions[mission_name]

		data.mission_name = mission_name
		data.circumstance_name = circumstance_name
		data.side_mission = side_mission
		data.level_name = mission_template.level
		data.end_result = nil
		data.ready_for_transition = false
		data.level_load_initiated = false
		data.victory_defeat_done = false
		data.game_score_done = false
		data.challenge = challenge
		data.resistance = resistance
		data.mission_giver_vo_override = context.mission_giver_vo_override or "none"
		data.backend_mission_id = backend_mission_id
		data.ready_voting_completed = false
		data.pacing_control = context.pacing_control
		data.current_location_index = expedition_step
		data.layout_seed = layout_seed
		data.level_seed = layout_seed
		data.layout_config_name = layout_config_name

		ThemePackage.level_resource_disable_theme(data.level_name)

		local expedition_template_name = mission_template.expedition_template

		data.expedition_template_name = expedition_template_name
		data.node_id = node_id

		local settings_version

		self:_setup_expeditions_template(expedition_template_name, layout_seed, circumstance_name, node_id, settings_version)

		local do_vote = self._is_owner_mission_server

		if do_vote then
			local voting_params = {
				mission_data = data,
			}

			Managers.voting:start_voting("mission_lobby_ready", voting_params):next(function (voting_id)
				self._mission_ready_voting_id = voting_id
			end):catch(function (error)
				Log.error("MechanismExpedition", "Failed start voting 'mission_lobby_ready', skipping voting. Error: %s", table.tostring(error, 3))
				self:_on_vote_finished("approved")

				data.ready_for_transition = true
			end)
		end
	end
end

MechanismExpedition._fetch_expedition_template = function (self, template_name, node_id, version)
	self._waiting_for_expedition_template_from_backend = true

	return self._promise_container:cancel_on_destroy(Managers.data_service.expedition:get_expedition_settings_by_template(template_name, node_id, version)):next(function (expedition_template)
		self._waiting_for_expedition_template_from_backend = false

		return expedition_template
	end):catch(function (error)
		Log.error("MechanismExpedition", "Failed retrieve expedition settings template from Backend. Error: %s", table.tostring(error, 3))

		local peer_id = Network.peer_id()

		Managers.connection:disconnect(peer_id)
	end)
end

MechanismExpedition._setup_expeditions_template = function (self, template_name, layout_seed, circumstance_name, node_id, optional_settings_version)
	self:_fetch_expedition_template(template_name, node_id, optional_settings_version):next(function (backend_template)
		self:_convert_backend_template(backend_template)

		local local_template = ExpeditionTemplates[template_name]
		local use_local_expedition_template = not backend_template or backend_template.use_local == nil or backend_template.use_local

		if use_local_expedition_template then
			self._expedition_template = local_template

			Log.info("MechanismExpedition", "Using local expedition template for template name: %s", template_name)
		else
			local expedition_template

			expedition_template = backend_template
			self._expedition_template = expedition_template
			self._mechanism_data.settings_version = backend_template.version

			Log.info("MechanismExpedition", "Using backend expedition template for template name: %s, version %s, node_id: %s", template_name, expedition_template.version or "unknown", tostring(node_id or "nil"))
		end
	end)
end

MechanismExpedition._convert_backend_template = function (self, backend_template)
	if not backend_template then
		return
	end

	local pacing_settings = backend_template.pacing_settings

	if pacing_settings then
		local progress_base_rate = pacing_settings.progress_base_rate

		if type(progress_base_rate) == "table" then
			pacing_settings.progress_base_rate = progress_base_rate.numerator / progress_base_rate.denominator
		end

		local progress_rate_per_second = pacing_settings.progress_rate_per_second

		if type(progress_rate_per_second) == "table" then
			pacing_settings.progress_rate_per_second = progress_rate_per_second.numerator / progress_rate_per_second.denominator
		end
	end

	local section_location_levels = backend_template.section_location_levels

	if section_location_levels then
		local converted = {}

		for key, value in pairs(section_location_levels) do
			if type(key) == "string" then
				local index = tonumber(key)

				if index then
					section_location_levels[key] = nil
					converted[index] = value
				end
			else
				converted[key] = value
			end
		end

		backend_template.section_location_levels = converted
	end

	local section_level_slot_distributions = backend_template.section_level_slot_distributions

	if section_level_slot_distributions then
		local converted = {}

		for key, value in pairs(section_level_slot_distributions) do
			if type(key) == "string" then
				local index = tonumber(key)

				if index then
					section_level_slot_distributions[key] = nil
					converted[index] = value
				end
			else
				converted[key] = value
			end
		end

		backend_template.section_level_slot_distributions = converted
	end

	local loot_settings = backend_template.loot_settings

	if loot_settings then
		if loot_settings.reward_tag_budget_value_modifiers then
			loot_settings.reward_tag_budget_modifiers = loot_settings.reward_tag_budget_value_modifiers
		elseif loot_settings.reward_tag_budget_modifiers then
			local reward_tag_budget_modifiers = loot_settings.reward_tag_budget_modifiers

			for tag, array in pairs(reward_tag_budget_modifiers) do
				reward_tag_budget_modifiers[tag] = array.max
			end
		end
	end

	local scrap_settings = backend_template.scrap_settings

	if scrap_settings then
		if scrap_settings.reward_tag_budget_value_modifiers then
			scrap_settings.reward_tag_budget_modifiers = scrap_settings.reward_tag_budget_value_modifiers
		elseif scrap_settings.reward_tag_budget_modifiers then
			local reward_tag_budget_modifiers = scrap_settings.reward_tag_budget_modifiers

			for tag, array in pairs(reward_tag_budget_modifiers) do
				reward_tag_budget_modifiers[tag] = array.max
			end
		end
	end
end

MechanismExpedition._setup_levels_spawner = function (self, expedition_template, layout_seed, optional_layout_config_name, circumstance_name)
	if not expedition_template then
		Log.error("MechanismExpedition", "_setup_levels_spawner called with nil expedition_template. Stack trace: %s", debug.traceback())
	end

	local layout_config

	if optional_layout_config_name then
		Log.info("MechanismExpedition", "setup with config: %q", optional_layout_config_name)

		layout_config = Expedition.get_expedition_config_layout(optional_layout_config_name)

		if not layout_config then
			Log.error("MechanismExpedition", "Failed to load config: %s", optional_layout_config_name)
		end
	else
		Log.info("MechanismExpedition", "setup with layout seed: %s", layout_seed)

		layout_config = Expedition.generate_expedition_layout(expedition_template, layout_seed, nil, nil, circumstance_name)
	end

	local expedition = Expedition.initialize_layout_instance(layout_config)

	self._expedition = expedition

	local levels_spawner = ExpeditionSpawner:new(expedition_template, expedition)

	levels_spawner:acquire()

	self._levels_spawner = levels_spawner
end

MechanismExpedition.destroy = function (self)
	if self._is_syncing then
		self._network_event_delegate:unregister_channel_events(self._context.server_channel, "rpc_sync_mechanism_data_expedition")
	end

	self._joining_party_game_session = nil

	if self._retry_popup_id then
		Managers.event:trigger("event_remove_ui_popup", self._retry_popup_id)

		self._retry_popup_id = nil
	end

	self._promise_container:delete()

	if self._levels_spawner then
		self._levels_spawner:release()

		self._levels_spawner = nil
	end
end

MechanismExpedition.sync_data = function (self, channel_id)
	local data = self._mechanism_data

	RPC.rpc_sync_mechanism_data_expedition(channel_id, NetworkLookup.missions[data.mission_name], NetworkLookup.circumstance_templates[data.circumstance_name], NetworkLookup.mission_objective_names[data.side_mission], self._state_index, NetworkLookup.game_mode_outcomes[data.end_result or "n/a"], data.ready_for_transition, data.victory_defeat_done, data.game_score_done, self._is_owner_mission_server, data.challenge, data.resistance, NetworkLookup.mission_giver_vo_overrides[data.mission_giver_vo_override], data.backend_mission_id, data.ready_voting_completed, data.current_location_index, data.layout_seed, data.node_id, data.settings_version)
end

MechanismExpedition.rpc_sync_mechanism_data_expedition = function (self, channel_id, mission_name_id, circumstance_name_id, side_mission_id, state_index, end_result_id, ready_for_transition, victory_defeat_done, game_score_done, is_owner_mission_server, challenge, resistance, mission_giver_vo_override_id, backend_mission_id, ready_voting_completed, current_location_index, layout_seed, node_id, settings_version)
	local mission_name = NetworkLookup.missions[mission_name_id]
	local circumstance_name = NetworkLookup.circumstance_templates[circumstance_name_id]
	local side_mission = NetworkLookup.mission_objective_names[side_mission_id]
	local mission_giver_vo_override = NetworkLookup.mission_giver_vo_overrides[mission_giver_vo_override_id]

	self._is_syncing = false
	self._state_index = state_index
	self._state = self._states_lookup[state_index]

	local end_result = NetworkLookup.game_mode_outcomes[end_result_id]

	if end_result == "n/a" then
		end_result = nil
	end

	local data = self._mechanism_data
	local mission_template = Missions[mission_name]

	data.level_name = mission_template.level
	data.mission_name = mission_name
	data.circumstance_name = circumstance_name
	data.side_mission = side_mission
	data.end_result = end_result
	data.ready_for_transition = ready_for_transition
	data.victory_defeat_done = victory_defeat_done
	data.game_score_done = game_score_done
	data.challenge = challenge
	data.resistance = resistance
	data.mission_giver_vo_override = mission_giver_vo_override
	data.backend_mission_id = backend_mission_id
	data.ready_voting_completed = ready_voting_completed
	data.current_location_index = current_location_index
	data.layout_seed = layout_seed
	data.level_seed = layout_seed

	local expedition_template_name = mission_template.expedition_template

	data.expedition_template_name = expedition_template_name
	data.node_id = node_id
	data.settings_version = settings_version

	self:_setup_expeditions_template(expedition_template_name, layout_seed, circumstance_name, node_id, settings_version)
	self._network_event_delegate:unregister_channel_events(self._context.server_channel, "rpc_sync_mechanism_data_expedition")

	self._is_owner_mission_server = is_owner_mission_server
	self._pending_state_change = true

	if ready_voting_completed then
		Managers.party_immaterium:ready_voting_completed()
	end
end

MechanismExpedition.levels_spawner = function (self)
	return self._levels_spawner
end

MechanismExpedition.set_current_location_index = function (self, index)
	self._mechanism_data.current_location_index = index
end

MechanismExpedition.current_location_index = function (self)
	return self._mechanism_data.current_location_index
end

MechanismExpedition.all_players_ready = function (self)
	self._mechanism_data.ready_for_transition = true
end

MechanismExpedition.victory_defeat_done = function (self)
	self._mechanism_data.victory_defeat_done = true
end

MechanismExpedition.game_score_done = function (self)
	self._mechanism_data.game_score_done = true
end

MechanismExpedition.game_mode_end = function (self, reason, session_id)
	self._mechanism_data.end_result = reason
	self._mechanism_data.session_id = session_id

	if self._is_owner then
		self._peers_ready_for_score = {}
		self._peers_ready_for_score_timeout = Managers.time:time("main") + READY_FOR_SCORE_TIMEOUT

		local peer_ids = {}

		for channel_id, _ in pairs(Managers.mechanism:clients()) do
			peer_ids[#peer_ids + 1] = Network.peer_id(channel_id)
		end

		Log.info("MechanismExpedition", "Mechanism host is waiting for peers to get ready for state 'score': %s", table.tostring(peer_ids))
	end
end

MechanismExpedition.client_exit_gameplay = function (self)
	if Managers.state.game_session:is_client() then
		self:_set_state("client_exit_gameplay")
	end
end

MechanismExpedition.failed_fetching_session_report = function (self, peer_id)
	Log.info("MechanismExpedition", "Peer %s failed fetching session report", peer_id)
end

MechanismExpedition.profile_changes_are_allowed = function (self)
	if self._mission_ready_voting_id then
		return true
	elseif self._profiles_allowed_changes_end_time then
		if self._profiles_allowed_changes_end_time > Managers.time:time("main") then
			return true
		end

		self._profiles_allowed_changes_end_time = nil

		return false
	else
		return false
	end
end

MechanismExpedition._on_vote_finished = function (self, result)
	if result == "approved" then
		Managers.mechanism:trigger_event("all_players_ready")

		self._profiles_allowed_changes_end_time = Managers.time:time("main") + ALLOWED_PROFILE_CHANGES_EXTRA_TIME
	elseif result == "empty" then
		Log.warning("MechanismExpedition", "_on_vote_finished: Empty lobby")

		if Managers.mission_server then
			Managers.mission_server:on_failed_to_init()
		end
	end

	self._mission_ready_voting_id = nil
	self._mechanism_data.ready_voting_completed = true
end

MechanismExpedition._check_state_change = function (self, state, data)
	local changed, done

	if state == "expedition_selected" then
		if self._mission_ready_voting_id then
			local finished, result, abort_reason = Managers.voting:voting_result(self._mission_ready_voting_id)

			if finished then
				self:_on_vote_finished(result)
			end
		end

		if data.ready_for_transition then
			self:_set_state("expedition")

			changed = true
			done = false
		end
	elseif state == "expedition" then
		if data.end_result then
			self:_set_state("score")

			changed = true
			done = false

			if self._retry_popup_id then
				Managers.event:trigger("event_remove_ui_popup", self._retry_popup_id)

				self._retry_popup_id = nil
				self._retrying = nil
			end

			if GameParameters.enable_stay_in_party_feature and self._is_owner and self._is_owner_mission_server then
				Managers.grpc:create_empty_party(Managers.connection.combined_hash):next(function (response)
					Log.info("MechanismExpedition", "response:%s", table.tostring(response))

					return Managers.voting:start_voting("stay_in_party", {
						new_party_id = response.party_id,
						new_party_invite_token = response.invite_token,
					}):next(function (voting_id)
						Log.info("MechanismExpedition", "stay_in_party_voting_id:%s", voting_id)

						self._stay_in_party_voting_id = voting_id
					end)
				end)
			end
		end

		if not changed and self._is_owner == false then
			if self._joining_party_game_session then
				if self._joining_party_game_session:is_dead() then
					self._joining_party_game_session = nil

					self:_show_retry_popup()
				end
			elseif not self._retrying and not Managers.multiplayer_session:is_leaving() then
				local party_immaterium = Managers.party_immaterium
				local has_game_state = party_immaterium and party_immaterium:have_recieved_game_state() or false

				if has_game_state then
					local game_state = party_immaterium:party_game_state()
					local party_id = game_state.party_id

					if self._party_id ~= party_id then
						Log.info("MechanismExpedition", "Changed party %s -> %s", self._party_id, party_id)

						local game_session_id = party_immaterium:current_game_session_id()

						if self._game_session_id ~= game_session_id then
							if game_session_id then
								Log.info("MechanismExpedition", "New party is in another game session %s, joining it...", game_session_id)

								self._joining_party_game_session = Managers.party_immaterium:join_game_session()
							else
								Log.info("MechanismExpedition", "New party is not in a game session, leaving to hub...")
								Managers.multiplayer_session:leave("leave_mission_stay_in_party")
							end
						else
							Log.info("MechanismExpedition", "New party is my current game session, staying in mission")
						end

						self._party_id = party_id
					end
				end
			end
		end
	elseif state == "score" then
		if data.game_score_done then
			self:_set_state("mission_server_exit")

			changed = true
			done = false

			if GameParameters.enable_stay_in_party_feature and self._is_owner and self._is_owner_mission_server then
				local stay_in_party_voting_id = self._stay_in_party_voting_id

				if stay_in_party_voting_id and Managers.voting:voting_exists(stay_in_party_voting_id) then
					Managers.voting:complete_vote(stay_in_party_voting_id)
				end
			end
		end
	elseif state == "mission_server_exit" then
		changed = false
		done = false
	elseif state == "client_exit_gameplay" then
		changed = true
		done = false
	end

	return self._state, changed, done
end

MechanismExpedition.wanted_transition = function (self)
	if self._is_syncing then
		return false
	end

	if self._waiting_for_expedition_template_from_backend then
		return false
	end

	if not self._expedition then
		if self._expedition_template and Expedition.is_slot_data_from_location_fetched() and Expedition.is_dsl_data_from_levels_fetched() then
			local data = self._mechanism_data

			self:_setup_levels_spawner(self._expedition_template, data.layout_seed, data.layout_config_name, data.circumstance_name)
		else
			return false
		end
	end

	local data = self._mechanism_data
	local state = self._state
	local state_change = self._pending_state_change
	local done
	local needs_load = false

	if state_change then
		self._pending_state_change = false
		needs_load = true
	else
		state, state_change, done = self:_check_state_change(state, data)
	end

	if done then
		return true
	elseif state_change then
		if state == "expedition_selected" then
			local next_state_context = {
				level = data.level_name,
				mission_name = data.mission_name,
				circumstance_name = data.circumstance_name,
				mission_giver_vo = data.mission_giver_vo_override,
				side_mission = data.side_mission,
			}

			return false, StateLoading, next_state_context
		elseif state == "expedition" then
			local next_state_context = {
				level = data.level_name,
				mission_name = data.mission_name,
				circumstance_name = data.circumstance_name,
				mission_giver_vo = data.mission_giver_vo_override,
				side_mission = data.side_mission,
				next_state = StateGameplay,
				next_state_params = {
					mechanism_data = self._mechanism_data,
				},
			}

			return false, StateLoading, next_state_context
		elseif state == "client_exit_gameplay" then
			self:_set_state("client_wait_for_server")

			return false, StateLoading, {}
		elseif needs_load then
			local next_state_context = {
				next_state = self._game_states[state],
				next_state_params = {
					mission_name = data.mission_name,
					mechanism_data = self._mechanism_data,
				},
			}

			return false, StateLoading, next_state_context
		else
			local next_state_context = {
				mission_name = data.mission_name,
				mechanism_data = self._mechanism_data,
			}

			return false, self._game_states[state], next_state_context
		end
	elseif state == "client_wait_for_server" then
		return false
	else
		return false
	end
end

MechanismExpedition.game_score_end_time = function (self, end_time)
	if self._is_owner then
		return
	end

	Managers.progression:set_game_score_end_time(end_time)
	Log.info("MechanismExpedition", "set_game_score_end_time: %s", end_time)
end

MechanismExpedition.is_allowed_to_reserve_slots = function (self, peer_ids)
	return true
end

MechanismExpedition.peers_reserved_slots = function (self, peer_ids)
	return
end

MechanismExpedition.peer_freed_slot = function (self, peer_id)
	return
end

MechanismExpedition._show_retry_popup = function (self)
	self._retrying = true

	local context = {
		description_text = "loc_popup_description_failed_joining_session",
		title_text = "loc_popup_header_failed_joining_session",
		options = {
			{
				close_on_pressed = true,
				text = "loc_popup_failed_joining_session_retry_button",
				callback = function ()
					self._retry_popup_id = nil
					self._retrying = nil

					if Managers.party_immaterium:game_session_in_progress() then
						self._joining_party_game_session = Managers.party_immaterium:join_game_session()
					else
						Managers.multiplayer_session:leave("leave_mission_stay_in_party")

						self._joining_party_game_session = nil
					end
				end,
			},
			{
				close_on_pressed = true,
				hotkey = "back",
				text = "loc_popup_failed_joining_session_stay_button",
				callback = function ()
					self._retry_popup_id = nil
					self._joining_party_game_session = nil

					Managers.party_immaterium:join_party({
						party_id = "",
						current_game_session_id = self._game_session_id,
					}):next(function ()
						self._retrying = nil
					end):catch(function (error)
						Log.info("MechanismExpedition", "Failed joining party in old game session, leaving to hub")
						Managers.multiplayer_session:leave("leave_mission")
					end)
				end,
			},
		},
	}

	Managers.event:trigger("event_show_ui_popup", context, function (id)
		self._retry_popup_id = id
	end)
end

implements(MechanismExpedition, MechanismBase.INTERFACE)

return MechanismExpedition
