-- chunkname: @scripts/utilities/expeditions/expedition_generation_handler.lua

local ExpeditionLevelTemplates = require("scripts/settings/expeditions/expedition_level_templates")
local ExpeditionGenerationSettings = require("scripts/managers/game_mode/game_modes/expedition/expedition_generation_settings")
local SingleLevelLoader = require("scripts/loading/loaders/single_level_loader")
local ExpeditionGenerationTestify = GameParameters.testify and require("scripts/managers/game_mode/game_modes/expedition/expedition_generation_testify")
local SERVER_LEVEL_STATES = table.enum("blocked", "idle", "load_next_location", "wait_on_clients_level_despawn", "wait_on_server_level_despawn", "wait_on_clients_level_loading_and_spawn", "wait_on_clients_before_registration", "wait_on_server_levels_spawned", "registering_levels", "start_procgen_location", "generating_procgen_location", "finalizing_procgen_location", "wait_on_server_sparse_graph_connected", "server_spawn_loaded_levels")

local function _log(...)
	Log.info("ExpeditionGenerationHandler", ...)
end

local ExpeditionGenerationHandler = class("ExpeditionGenerationHandler")

ExpeditionGenerationHandler.init = function (self, is_server, network_event_delegate)
	self._network_event_delegate = network_event_delegate
	self._is_server = is_server

	local mechanism_manager = Managers.mechanism
	local mechanism = mechanism_manager:current_mechanism()
	local mechanism_data = mechanism:mechanism_data()

	self._delayed_notifications = {}
	self._current_section_index = mechanism_data.current_location_index
	self._current_safe_zone_section_index = 1

	local levels_spawner = mechanism:levels_spawner()

	levels_spawner:acquire()

	self._levels_spawner = levels_spawner

	self._levels_spawner:assign_is_sever(is_server)

	self._expedition = levels_spawner:expedition()

	local expedition_template = levels_spawner:settings_template()

	self._expedition_template = expedition_template

	if is_server then
		self._blocked_start_time = nil
		self._is_blocked = false
		self._players_spawned_next_location = {}
		self._players_started_despawning = {}
	end

	local event_manager = Managers.event

	event_manager:register(self, "event_on_hud_created", "event_on_hud_created")

	local rpcs = is_server and ExpeditionGenerationSettings.server_rpcs or ExpeditionGenerationSettings.client_rpcs

	network_event_delegate:register_session_events(self, unpack(rpcs))
end

ExpeditionGenerationHandler.on_gameplay_init = function (self)
	local nav_mesh_manager = Managers.state.nav_mesh
	local nav_world = nav_mesh_manager:nav_world()

	self._nav_world = nav_world

	self._levels_spawner:assign_nav_world(nav_world)
	self._levels_spawner:generate_navdata()
end

ExpeditionGenerationHandler.on_gameplay_post_init = function (self)
	if not self._is_server then
		return
	end

	local current_level_id = Managers.state.unit_spawner:current_level_id()

	self._levels_spawner:server_assign_register_spawned_levels(current_level_id)

	repeat
		-- Nothing
	until self._levels_spawner:register_spawned_levels_sliced()

	self:_set_server_level_state(SERVER_LEVEL_STATES.idle)
end

ExpeditionGenerationHandler.can_player_enter_game = function (self)
	local levels_spawner = self._levels_spawner

	if levels_spawner:is_post_levels_spawned_done() then
		return true
	end

	return false
end

ExpeditionGenerationHandler.is_ready_for_hot_join = function (self)
	return true
end

ExpeditionGenerationHandler.in_safe_zone = function (self)
	return self._in_safe_zone
end

ExpeditionGenerationHandler.update = function (self, dt, t)
	if self._is_server then
		self:server_update(dt, t)
	else
		self:client_update(dt, t)
	end

	self:_update_levels_visibility()

	if GameParameters.testify then
		Testify:poll_requests_through_handler(ExpeditionGenerationTestify, self)
	end
end

ExpeditionGenerationHandler.server_update = function (self, dt, t)
	if self._levels_spawner then
		self._levels_spawner:update(dt)
	end

	local connection = Managers.connection
	local social_service = Managers.data_service.social
	local num_connections = 0

	if not social_service:is_in_singleplay() and connection:is_host() then
		num_connections = connection:num_connections()
	end

	local num_clients_in_session = Managers.state.game_session:num_clients_in_session()
	local wait_for_joining_players = num_connections ~= num_clients_in_session
	local state = self._server_level_state

	if wait_for_joining_players then
		if self._blocked_start_time == nil then
			self._blocked_start_time = t

			_log("[WaitForPlayers] Start wait. Block state progression.")
		end

		state = SERVER_LEVEL_STATES.blocked
	elseif self._blocked_start_time then
		_log("[WaitForPlayers] End wait. Took %.2f seconds. Resume state progression.", t - self._blocked_start_time)

		self._blocked_start_time = nil
	end

	self._is_blocked = state == SERVER_LEVEL_STATES.blocked

	if state == SERVER_LEVEL_STATES.load_next_location then
		local expedition = self._expedition
		local current_section_index = self._current_section_index

		if current_section_index < #expedition then
			local next_section_index = current_section_index + 1

			self:_load_location_by_index(next_section_index)
			self._levels_spawner:start_level_loading()
			table.clear(self._players_spawned_next_location)
			self:_set_server_level_state(SERVER_LEVEL_STATES.wait_on_clients_level_loading_and_spawn)
		else
			self:_set_server_level_state(SERVER_LEVEL_STATES.idle)
		end
	elseif state == SERVER_LEVEL_STATES.wait_on_clients_level_loading_and_spawn then
		self:_server_request_clients_load_and_spawn_location()

		if self:_server_all_clients_spawned_next_location() then
			self:_set_server_level_state(SERVER_LEVEL_STATES.server_spawn_loaded_levels)
		end
	elseif state == SERVER_LEVEL_STATES.server_spawn_loaded_levels then
		if self._levels_spawner:is_all_level_loading_done() then
			self._levels_spawner:unload_despawned_levels()
			self:_spawn_loaded_levels()
			self:_set_server_level_state(SERVER_LEVEL_STATES.wait_on_server_levels_spawned)
		end
	elseif state == SERVER_LEVEL_STATES.wait_on_server_levels_spawned then
		local levels_spawner = self._levels_spawner

		if levels_spawner:done() then
			levels_spawner:clear_done()

			local start_procgen = false

			if start_procgen then
				self:_set_server_level_state(SERVER_LEVEL_STATES.start_procgen_location)
			else
				self:_server_enter_level_registration()
			end
		end
	elseif state == SERVER_LEVEL_STATES.registering_levels then
		local done = self._levels_spawner:register_spawned_levels_sliced()

		if done then
			local next_state = SERVER_LEVEL_STATES.wait_on_server_sparse_graph_connected

			self:_set_server_level_state(next_state)
		end
	elseif state == SERVER_LEVEL_STATES.wait_on_server_sparse_graph_connected then
		local nav_mesh_manager = Managers.state.nav_mesh

		if nav_mesh_manager:is_sparse_graph_connected() then
			local game_mode = Managers.state.game_mode:game_mode()

			game_mode:server_on_location_levels_spawned()
			self._levels_spawner:setup_main_path_for_level()
			Managers.state.extension:on_location_setup()
			Managers.state.game_session:send_rpc_clients("rpc_expedition_on_location_setup")
			game_mode:server_on_location_ready()
			self:_set_server_level_state(SERVER_LEVEL_STATES.idle)
		end
	elseif state == SERVER_LEVEL_STATES.wait_on_server_level_despawn then
		local despawn_in_progress = self._levels_spawner:despawning()

		if not despawn_in_progress then
			table.clear(self._players_started_despawning)
			self:_set_server_level_state(SERVER_LEVEL_STATES.wait_on_clients_level_despawn)
		end
	elseif state == SERVER_LEVEL_STATES.wait_on_clients_level_despawn then
		local player_manager = Managers.player
		local players = player_manager:players()
		local all_clients_done = true
		local players_started_despawning = self._players_started_despawning

		for _, player in pairs(players) do
			local valid_player = player:is_human_controlled()
			local unique_id = player:unique_id()

			if valid_player then
				if players_started_despawning[unique_id] == nil then
					players_started_despawning[unique_id] = false

					local peer_id = player:peer_id()

					Managers.state.game_session:send_rpc_client("rpc_expedition_start_despawning_levels", peer_id)

					all_clients_done = false
				elseif players_started_despawning[unique_id] == false then
					all_clients_done = false
				end
			end
		end

		if all_clients_done then
			self:_set_server_level_state(SERVER_LEVEL_STATES.load_next_location)
		end
	end
end

ExpeditionGenerationHandler.client_update = function (self, dt, t)
	local levels_spawner = self._levels_spawner

	levels_spawner:update(dt)

	if self._report_after_despawning_levels then
		if not self._levels_spawner:despawning() then
			self._report_after_despawning_levels = false

			Managers.state.game_session:send_rpc_server("rpc_server_expedition_levels_despawned_by_player")
		end
	elseif self._report_when_section_spawned and levels_spawner:is_all_level_loading_done() then
		if levels_spawner:done() then
			local spawn_ready = true

			if spawn_ready then
				levels_spawner:clear_done()

				self._report_when_section_spawned = false

				local current_section_index = self._current_section_index

				Managers.state.game_session:send_rpc_server("rpc_server_location_loaded_and_spawned_by_player", current_section_index)
			end
		elseif levels_spawner:loading() then
			self._levels_spawner:unload_despawned_levels()
			self:_spawn_loaded_levels()
		end
	end
end

ExpeditionGenerationHandler.get_level_data = function (self, check_level)
	local level_id = Level.get_data(check_level, "server_level_id")
	local expedition = self._expedition

	if expedition then
		for _, section in ipairs(expedition) do
			local levels_data = section.levels_data

			for _, level_data in ipairs(levels_data) do
				local level = level_data.level

				if level and level_data.spawned then
					local server_level_id = Level.get_data(level, "server_level_id")

					if server_level_id == level_id then
						return level_data
					end
				end
			end
		end
	end
end

ExpeditionGenerationHandler.get_all_levels_of_specified_tag = function (self, index, valid_types)
	local level_data_by_choosen_type = {}
	local expedition = self._expedition

	if expedition then
		local selected_section = expedition[index]
		local selected_section_levels_data = selected_section.levels_data

		for _, level_data in ipairs(selected_section_levels_data) do
			local level = level_data.level

			if level and level_data.spawned and level_data.tags then
				for i = 1, #level_data.tags do
					local tag = level_data.tags[i]

					if valid_types[tag] then
						level_data_by_choosen_type[#level_data_by_choosen_type + 1] = level_data
					end
				end
			end
		end
	end

	return level_data_by_choosen_type
end

ExpeditionGenerationHandler.current_location_index = function (self)
	return self._current_section_index
end

ExpeditionGenerationHandler.set_current_safe_zone_section_index = function (self, safe_zone_section_index)
	self._current_safe_zone_section_index = safe_zone_section_index
end

ExpeditionGenerationHandler.on_gameplay_paused = function (self, is_hotjoin)
	_log("Gameplay Pause", is_hotjoin)

	local current_safe_zone_section_index = self._current_safe_zone_section_index

	self._in_safe_zone = true

	Managers.event:trigger("in_safe_zone")
	self._levels_spawner:apply_safe_zone_themes()

	local expedition = self._expedition

	for section_index, section in ipairs(expedition) do
		local belongs_to_current_safe_zone_section = current_safe_zone_section_index == section_index
		local levels_data = section.levels_data

		for _, level_data in ipairs(levels_data) do
			if level_data.level and level_data.spawned then
				local template_type = level_data.template_type
				local template = ExpeditionLevelTemplates[template_type]
				local on_gameplay_pause_function = template and template.on_gameplay_pause_function

				if on_gameplay_pause_function then
					on_gameplay_pause_function(level_data, belongs_to_current_safe_zone_section, is_hotjoin)
				end
			end
		end
	end
end

ExpeditionGenerationHandler.rpc_expedition_on_location_setup = function (self)
	Managers.state.extension:on_location_setup()
end

ExpeditionGenerationHandler._update_levels_visibility = function (self)
	local in_safe_zone = self._in_safe_zone
	local current_safe_zone_section_index = self._current_safe_zone_section_index
	local expedition = self._expedition

	for section_index, section in ipairs(expedition) do
		local belongs_to_current_safe_zone_section = current_safe_zone_section_index == section_index
		local levels_data = section.levels_data

		for _, level_data in ipairs(levels_data) do
			local level = level_data.level

			if level and level_data.spawned then
				local template_type = level_data.template_type
				local template = ExpeditionLevelTemplates[template_type]
				local visibility_function = template.visibility_function

				if visibility_function then
					local visible = visibility_function(level_data, belongs_to_current_safe_zone_section, in_safe_zone)

					if visible ~= level_data.visible then
						level_data.visible = visible

						Level.set_lod_level_type(level, visible and LodLevelType.SHOW_LEVEL or LodLevelType.HIDE)
					end
				end
			end
		end
	end
end

ExpeditionGenerationHandler.on_gameplay_resumed = function (self)
	_log("Gameplay Resume")

	self._in_safe_zone = false

	Managers.event:trigger("left_safe_zone")

	local current_safe_zone_section_index = self._current_safe_zone_section_index
	local expedition = self._expedition

	for section_index, section in ipairs(expedition) do
		local belongs_to_current_safe_zone_section = current_safe_zone_section_index == section_index
		local levels_data = section.levels_data

		for _, level_data in ipairs(levels_data) do
			if level_data.level and level_data.spawned then
				local template_type = level_data.template_type
				local template = ExpeditionLevelTemplates[template_type]
				local on_gameplay_resume_function = template and template.on_gameplay_resume_function

				if on_gameplay_resume_function then
					on_gameplay_resume_function(level_data, belongs_to_current_safe_zone_section)
				end
			end
		end
	end

	Managers.state.rooms_and_portals:reset()
	self._levels_spawner:apply_location_themes()

	local world = self:game_world()

	World.set_data(world, "shadow_baked", false)
end

ExpeditionGenerationHandler.on_location_resumed = function (self)
	return
end

ExpeditionGenerationHandler.rpc_expedition_start_despawning_levels = function (self, channel_id)
	local levels_spawner = self._levels_spawner

	levels_spawner:start_despawning()

	self._report_after_despawning_levels = true
end

ExpeditionGenerationHandler.rpc_load_and_spawn_location = function (self, channel_id, new_index)
	Log.info("ExpeditionGenerationHandler", "Server changed current level location (%i)", new_index)

	self._report_when_section_spawned = true

	self:_load_location_by_index(new_index)

	local levels_spawner = self._levels_spawner

	levels_spawner:start_level_loading()
end

ExpeditionGenerationHandler.event_on_hud_created = function (self)
	Managers.event:unregister(self, "event_on_hud_created")
	self._levels_spawner:apply_location_themes()
end

ExpeditionGenerationHandler._set_server_level_state = function (self, new_state)
	local previous_state = self._server_level_state or "n/a"

	_log("CHANGING STATE: %s - OLD STATE: %s", new_state, previous_state)

	self._server_level_state = new_state
end

ExpeditionGenerationHandler.hot_join_sync = function (self, sender, channel)
	local player = Managers.player:player_from_channel_id(channel)
	local unique_id = player:unique_id()

	self._players_spawned_next_location[unique_id] = true

	self:_server_sync_registered_levels_with_clients(channel)
	RPC.rpc_expedition_on_location_setup(channel)
end

ExpeditionGenerationHandler._load_location_by_index = function (self, new_index)
	self._current_section_index = new_index

	local mechanism_manager = Managers.mechanism
	local mechanism = mechanism_manager:current_mechanism()

	mechanism:set_current_location_index(new_index)

	local expedition = self._expedition
	local next_section = expedition[new_index]
	local levels_data = next_section.levels_data
	local theme_tag = next_section.theme_tag

	for _, level_data in ipairs(levels_data) do
		local level_name = level_data.level_name
		local level_loader = SingleLevelLoader:new()

		level_loader:start_loading({
			level_name = level_name,
			theme_tag = theme_tag,
			dont_load_theme = not level_data.is_location and not level_data.is_safe_zone,
		})

		level_data.level_loader = level_loader
	end
end

ExpeditionGenerationHandler.rpc_register_expedition_level = function (self, channel_id, expedition_level_id, level_id)
	local levels_spawner = self._levels_spawner

	levels_spawner:register_spawned_level_by_expedition_level_id(expedition_level_id, level_id)
end

ExpeditionGenerationHandler._spawn_loaded_levels = function (self)
	local levels_spawner = self._levels_spawner
	local levels_added = false
	local expedition = self._expedition

	for _, section in ipairs(expedition) do
		local levels_data = section.levels_data

		for _, level_data in ipairs(levels_data) do
			local level_loader = level_data.level_loader

			if level_loader and level_loader:is_loading_done() and not level_data.spawned and not level_data.was_spawned then
				levels_spawner:add_level_to_queue(level_data)

				levels_added = true
			end
		end
	end

	if levels_added then
		local force_spawn = true

		levels_spawner:spawn_queued_levels(force_spawn)
	end
end

ExpeditionGenerationHandler.get_active_safe_zone_section = function (self)
	local current_safe_zone_section_index = self._current_safe_zone_section_index
	local expedition = self._expedition
	local section = expedition[current_safe_zone_section_index]

	return section
end

ExpeditionGenerationHandler.game_world = function (self)
	local world_name = "level_world"
	local world = Managers.world:world(world_name)

	return world, self._nav_world
end

ExpeditionGenerationHandler.get_additional_nav_group_points = function (self)
	local current_section = self:current_section()

	local function get_entrance_position(section)
		local safe_zone_entrance = section.safe_zone_entrance_slot_unit
		local entrance_position = safe_zone_entrance and Unit.world_position(safe_zone_entrance, 1)

		return entrance_position and Vector3Box(entrance_position) or nil
	end

	local previous_section = self:current_section(-1)
	local prepend_nav_points = previous_section and {
		get_entrance_position(previous_section),
	}
	local append_nav_points = current_section and {
		get_entrance_position(current_section),
	}

	return prepend_nav_points, append_nav_points
end

ExpeditionGenerationHandler.get_mission_level_name = function (self)
	local current_section_index = self._current_section_index
	local level_name_untruncated = self._expedition[current_section_index].location_level_name
	local mission_name = level_name_untruncated:match("([^/]+)$")

	return mission_name
end

ExpeditionGenerationHandler.can_transition = function (self)
	return self._server_level_state == SERVER_LEVEL_STATES.idle and not self._is_blocked
end

ExpeditionGenerationHandler.is_idle = function (self)
	return self._server_level_state == SERVER_LEVEL_STATES.idle
end

ExpeditionGenerationHandler.server_start_despawning_levels = function (self)
	self:_set_server_level_state(SERVER_LEVEL_STATES.wait_on_server_level_despawn)
	self._levels_spawner:start_despawning()
end

ExpeditionGenerationHandler._server_sync_registered_levels_with_clients = function (self, optional_channel)
	local game_session_manager = Managers.state.game_session
	local expedition = self._expedition

	for _, section in ipairs(expedition) do
		local levels_data = section.levels_data

		for _, level_data in ipairs(levels_data) do
			local spawned = level_data.spawned
			local level_id = level_data.level_id
			local wanted_level_id = level_data.wanted_level_id

			if spawned and (level_id or wanted_level_id) then
				local expedition_level_id = level_data.expedition_level_id

				if optional_channel then
					RPC.rpc_register_expedition_level(optional_channel, expedition_level_id, level_id or wanted_level_id)
				else
					game_session_manager:send_rpc_clients("rpc_register_expedition_level", expedition_level_id, level_id or wanted_level_id)
				end
			end
		end
	end
end

ExpeditionGenerationHandler.rpc_server_expedition_levels_despawned_by_player = function (self, channel_id)
	if self._server_level_state == SERVER_LEVEL_STATES.wait_on_clients_level_despawn then
		local player = Managers.player:player_from_channel_id(channel_id)
		local unique_id = player:unique_id()

		self._players_started_despawning[unique_id] = true
	else
		Log.exception("ExceptionLogicServer", "rpc_server_expedition_levels_despawned_by_player received at the wrong state!")
	end
end

ExpeditionGenerationHandler.rpc_server_location_loaded_and_spawned_by_player = function (self, channel_id, current_location_index)
	if self._server_level_state == SERVER_LEVEL_STATES.wait_on_clients_level_loading_and_spawn then
		self:_server_mark_player_spawned_next_location(channel_id)
	end
end

ExpeditionGenerationHandler._server_mark_player_spawned_next_location = function (self, channel_id)
	local player = Managers.player:player_from_channel_id(channel_id)
	local players_spawned_next_location = self._players_spawned_next_location
	local unique_id = player:unique_id()

	players_spawned_next_location[unique_id] = true
end

ExpeditionGenerationHandler._is_awaited_client = function (self, player)
	if not player:is_human_controlled() then
		return false
	end

	return true
end

ExpeditionGenerationHandler._server_request_clients_load_and_spawn_location = function (self)
	local players_spawned_next_location = self._players_spawned_next_location
	local current_section_index = self._current_section_index
	local game_session_manager = Managers.state.game_session

	for _, player in pairs(Managers.player:players()) do
		if self:_is_awaited_client(player) then
			local unique_id = player:unique_id()

			if players_spawned_next_location[unique_id] == nil then
				players_spawned_next_location[unique_id] = false

				local peer_id = player:peer_id()

				game_session_manager:send_rpc_client("rpc_load_and_spawn_location", peer_id, current_section_index)
			end
		end
	end
end

ExpeditionGenerationHandler._server_all_clients_spawned_next_location = function (self)
	local players_spawned_next_location = self._players_spawned_next_location

	for _, player in pairs(Managers.player:players()) do
		if self:_is_awaited_client(player) and players_spawned_next_location[player:unique_id()] == false then
			return false
		end
	end

	return true
end

ExpeditionGenerationHandler._server_start_level_registration = function (self)
	local levels_spawner = self._levels_spawner
	local current_level_id = Managers.state.unit_spawner:current_level_id()

	levels_spawner:server_assign_register_spawned_levels(current_level_id)
	self:_server_sync_registered_levels_with_clients()
end

ExpeditionGenerationHandler._server_enter_level_registration = function (self)
	self:_server_start_level_registration()
	self:_set_server_level_state(SERVER_LEVEL_STATES.registering_levels)
end

ExpeditionGenerationHandler.mission_cleanup = function (self)
	local levels_spawner = self._levels_spawner

	if levels_spawner then
		levels_spawner:release_world()
	end
end

ExpeditionGenerationHandler.destroy = function (self)
	local rpcs = self._is_server and ExpeditionGenerationSettings.server_rpcs or ExpeditionGenerationSettings.client_rpcs

	self._network_event_delegate:unregister_events(unpack(rpcs))

	if self._levels_spawner then
		self._levels_spawner:release()

		self._levels_spawner = nil
	end

	self._current_section_index = nil

	local event_manager = Managers.event

	event_manager:unregister(self, "event_on_hud_created")
end

ExpeditionGenerationHandler.get_expedition = function (self)
	return self._expedition
end

ExpeditionGenerationHandler.get_expedition_template = function (self)
	return self._expedition_template
end

ExpeditionGenerationHandler.get_current_section_index = function (self)
	return self._current_section_index
end

ExpeditionGenerationHandler.current_section = function (self, optional_index_modifier)
	local current_section_index = self._current_section_index
	local index = optional_index_modifier and current_section_index + optional_index_modifier or current_section_index
	local current_section = self._expedition[index]

	return current_section
end

ExpeditionGenerationHandler.current_path_type = function (self)
	local current_section = self:current_section()
	local path_type = current_section.path_type

	return path_type
end

ExpeditionGenerationHandler.location_start_area = function (self)
	local current_section = self:current_section()
	local location_start_area = current_section.arrival_unit or current_section.connector_entrance_unit

	return location_start_area
end

ExpeditionGenerationHandler.location_start_position = function (self)
	local location_start_area = self:location_start_area()

	return Unit.world_position(location_start_area, 1)
end

return ExpeditionGenerationHandler
