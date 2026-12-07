-- chunkname: @scripts/managers/game_mode/game_modes/game_mode_expedition.lua

local Ammo = require("scripts/utilities/ammo")
local Blackboard = require("scripts/extension_systems/blackboard/utilities/blackboard")
local BotSpawning = require("scripts/managers/bot/bot_spawning")
local CinematicSceneSettings = require("scripts/settings/cinematic_scene/cinematic_scene_settings")
local GameModeBase = require("scripts/managers/game_mode/game_modes/game_mode_base")
local PlayerDeath = require("scripts/utilities/player_death")
local PlayerManager = require("scripts/foundation/managers/player/player_manager")
local PlayerMovement = require("scripts/utilities/player_movement")
local PlayerUnitStatus = require("scripts/utilities/attack/player_unit_status")
local Pickups = require("scripts/settings/pickup/pickups")
local ExpeditionAirstrikeHandler = require("scripts/utilities/expeditions/expedition_airstrike_handler")
local ExpeditionCollectiblesHandler = require("scripts/utilities/expeditions/expedition_collectibles_handler")
local ExpeditionCurrencyHandler = require("scripts/utilities/expeditions/expedition_currency_handler")
local ExpeditionEnvironmentalModifiersHandler = require("scripts/utilities/expeditions/expedition_environmental_modifiers_handler")
local ExpeditionGenerationHandler = require("scripts/utilities/expeditions/expedition_generation_handler")
local ExpeditionLootHandler = require("scripts/utilities/expeditions/expedition_loot_handler")
local ExpeditionNavigationHandler = require("scripts/utilities/expeditions/expedition_navigation_handler")
local ExpeditionMinionLootHandler = require("scripts/utilities/expeditions/expedition_minion_loot_handler")
local ExpeditionObjectivesHandler = require("scripts/utilities/expeditions/expedition_objectives_handler")
local ExpeditionPickupDistribution = require("scripts/utilities/expeditions/expedition_pickup_distribution")
local ExpeditionStoreHandler = require("scripts/utilities/expeditions/expedition_store_handler")
local ExpeditionTags = require("scripts/utilities/expedition_tags")
local ExpeditionTelemetryHandler = require("scripts/utilities/expeditions/expedition_telemetry_handler")
local ExpeditionTimerHandler = require("scripts/utilities/expeditions/expedition_timer_handler")
local NavQueries = require("scripts/utilities/nav_queries")
local Vo = require("scripts/utilities/vo")
local CINEMATIC_NAMES = CinematicSceneSettings.CINEMATIC_NAMES
local DEFAULT_RESPAWN_TIME = 30
local EMPTY_TAGS = {}
local EXPEDITION_CLIENT_RPCS = {
	"rpc_can_proceed_to_safe_zone_exit",
	"rpc_expedition_on_gameplay_pause",
	"rpc_expedition_clear_location_systems",
	"rpc_expedition_on_gameplay_resume",
}
local CLIENT_RPCS = {
	"rpc_set_player_respawn_time",
	"rpc_fetch_session_report",
	"rpc_register_expedition_danger_zone",
	"rpc_unregister_expedition_danger_zone",
}

for _, rpc in ipairs(EXPEDITION_CLIENT_RPCS) do
	CLIENT_RPCS[#CLIENT_RPCS + 1] = rpc
end

local SERVER_RPCS = {}

local function _log(...)
	Log.info("GameModeExpedition", ...)
end

local GameModeExpedition = class("GameModeExpedition", "GameModeBase")

GameModeExpedition.init = function (self, game_mode_context, game_mode_name, network_event_delegate)
	GameModeExpedition.super.init(self, game_mode_context, game_mode_name, network_event_delegate)

	self._network_event_delegate = network_event_delegate
	self._can_start_players_check = false
	self._players_respawn_time = {}
	self._end_t = nil

	local is_server = self._is_server

	self._pacing_enabled = nil
	self._level_hazards = nil
	self._translated_ragdolls = {}
	self._setup_player_teleport = false
	self._first_location_pacing_started = false
	self._transition_activator_units = {}
	self._minion_despawn_queue = {}
	self._unit_untargetable_id = Script.new_map(4)
	self._teleporter_unit = nil
	self._exit_safe_zone_location_unit = nil
	self._hostile_area_unit = nil
	self._active_defence_auto_event_id = nil

	local generation_handler = ExpeditionGenerationHandler:new(is_server, network_event_delegate)

	self._generation_handler = generation_handler

	local expedition_template = generation_handler:get_expedition_template()

	self._expedition_template = expedition_template

	local expedition = generation_handler:get_expedition()

	self._pacing_start_time = nil

	local pacing_settings = expedition_template.pacing_settings

	self._pacing_rates = {
		base_rate = pacing_settings.progress_base_rate,
		per_second = pacing_settings.progress_rate_per_second,
		per_location = pacing_settings.progress_rate_per_location,
	}
	self._danger_zones = {}
	self._currency_handler = ExpeditionCurrencyHandler:new(expedition_template, is_server, network_event_delegate)
	self._store_handler = ExpeditionStoreHandler:new(expedition, is_server, network_event_delegate, self._currency_handler, self)
	self._loot_handler = ExpeditionLootHandler:new(expedition_template, is_server, network_event_delegate)
	self._minion_loot_handler = ExpeditionMinionLootHandler:new(expedition_template, is_server, network_event_delegate, self._loot_handler)
	self._objectives_handler = ExpeditionObjectivesHandler:new(expedition_template, is_server, network_event_delegate, expedition)
	self._collectibles_handler = ExpeditionCollectiblesHandler:new(expedition_template, is_server, network_event_delegate)
	self._timer_handler = ExpeditionTimerHandler:new(expedition_template, is_server, network_event_delegate)
	self._navigation_handler = ExpeditionNavigationHandler:new(expedition_template, is_server, network_event_delegate, generation_handler:game_world())
	self._environmental_modifiers_handler = ExpeditionEnvironmentalModifiersHandler:new(is_server, network_event_delegate, self)
	self._airstrike_handler = ExpeditionAirstrikeHandler:new(is_server, network_event_delegate, self)
	self._telemetry_handler = ExpeditionTelemetryHandler:new(expedition, self._loot_handler, self._currency_handler, self._timer_handler, self._objectives_handler)

	local event_manager = Managers.event

	if is_server then
		network_event_delegate:register_session_events(self, unpack(SERVER_RPCS))
		event_manager:register(self, "in_safe_volume", "in_safe_volume")
		event_manager:register(self, "event_register_danger_zone", "event_register_danger_zone")
		event_manager:register(self, "event_unregister_danger_zone", "event_unregister_danger_zone")
		event_manager:register(self, "event_players_left_arrival_level", "event_players_left_arrival_level")
		event_manager:register(self, "event_start_location_safe_zone_door_defence_sequence", "event_start_location_safe_zone_door_defence_sequence")
		event_manager:register(self, "event_end_location_safe_zone_door_defence_sequence", "event_end_location_safe_zone_door_defence_sequence")
		event_manager:register(self, "expedition_enable_active_transition_activators", "expedition_enable_active_transition_activators")
		event_manager:register(self, "expedition_disable_transition_activators", "expedition_disable_transition_activators")
		event_manager:register(self, "expedition_register_transition_activator", "expedition_register_transition_activator")
		event_manager:register(self, "expedition_unregister_transition_activator", "expedition_unregister_transition_activator")
		event_manager:register(self, "expedition_transition_activator_started", "expedition_transition_activator_started")
		event_manager:register(self, "event_expedition_grant_buff", "event_expedition_grant_buff")
		event_manager:register(self, "expedition_enable_exit_and_extraction", "expedition_enable_active_transition_activators")
		event_manager:register(self, "expedition_block_player_respawn", "expedition_block_player_respawn")

		self._persistent_data_humans = {}
		self._persistent_data_bots = {}
	else
		network_event_delegate:register_session_events(self, unpack(CLIENT_RPCS))
	end

	event_manager:register(self, "event_expedition_started", "event_expedition_started")
	event_manager:register(self, "event_expedition_validate_game_mode_completion", "event_expedition_validate_game_mode_completion")
	event_manager:register(self, "event_expedition_airlock_sealed", "event_expedition_airlock_sealed")
	event_manager:register(self, "event_expedition_airlock_closed", "event_expedition_airlock_closed")
	event_manager:register(self, "event_expedition_resumed", "event_expedition_resumed")
	event_manager:register(self, "event_expedition_teleport_players_to_store", "event_expedition_teleport_players_to_store")
	event_manager:register(self, "event_expedition_teleport_players_from_store", "event_expedition_teleport_players_from_store")
	event_manager:register(self, "event_level_start_extraction", "event_level_start_extraction")
end

GameModeExpedition.in_safe_volume = function (self, volume_unit)
	_log("[in_safe_volume] %s", volume_unit and "Entered safe volume" or "Exited safe volume")

	if volume_unit then
		self:_restrict_spawning(true)
	else
		self:_restrict_spawning(false)
	end
end

GameModeExpedition._restrict_spawning = function (self, enabled)
	Managers.state.pacing:pause_spawn_type("specials", enabled, "safe_zone")
	Managers.state.pacing:pause_spawn_type("hordes", enabled, "safe_zone")
	Managers.state.pacing:pause_spawn_type("trickle_hordes", enabled, "safe_zone")
	Managers.state.pacing:set_in_safe_zone(enabled)
end

GameModeExpedition.on_gameplay_init = function (self)
	GameModeExpedition.super.on_gameplay_init(self)
	self._generation_handler:on_gameplay_init()
end

GameModeExpedition.on_gameplay_post_init = function (self)
	GameModeExpedition.super.on_gameplay_post_init(self)
	self._timer_handler:on_gameplay_init()
	self._generation_handler:on_gameplay_post_init()
	self:_on_gameplay_post_init_expedition()
	self._loot_handler:on_gameplay_init()
	self._currency_handler:on_gameplay_init()
	self._collectibles_handler:on_gameplay_init()
	self._objectives_handler:on_gameplay_init()

	if self._is_server then
		self._environmental_modifiers_handler:start_location_environmental_modifiers()
	end
end

GameModeExpedition.can_player_enter_game = function (self)
	return self._generation_handler:can_player_enter_game()
end

GameModeExpedition.hot_join_sync = function (self, sender, channel)
	GameModeExpedition.super.hot_join_sync(self, sender, channel)
	self._generation_handler:hot_join_sync(sender, channel)
	self:_server_hot_join_sync_active_safe_zone(channel)
	self._collectibles_handler:hot_join_sync(channel)
	self._objectives_handler:hot_join_sync(channel)
	self._navigation_handler:hot_join_sync(channel)
	self._environmental_modifiers_handler:hot_join_sync(channel)
	self._loot_handler:hot_join_sync(channel)
	self._currency_handler:hot_join_sync(channel)
	self._timer_handler:hot_join_sync(channel)
	self._store_handler:hot_join_sync(channel)

	local danger_zones = self._danger_zones

	for i = 1, #danger_zones do
		local danger_zone = danger_zones[i]
		local unit = danger_zone.unit

		if Unit.alive(unit) then
			local is_level_unit, unit_id = Managers.state.unit_spawner:game_object_id_or_level_index(unit)

			RPC.rpc_register_expedition_danger_zone(channel, unit_id, is_level_unit, danger_zone.position:unbox(), danger_zone.proximity_distance)
		end
	end
end

GameModeExpedition.get_current_level_name = function (self)
	local mission_name = self._generation_handler:get_mission_level_name()

	return mission_name
end

GameModeExpedition.get_expedition_template = function (self)
	return self._expedition_template
end

GameModeExpedition.is_auspex_enabled = function (self)
	local template = self._expedition_template

	return template.auspex_map == nil or template.auspex_map
end

GameModeExpedition.get_level_data = function (self, level)
	return self._generation_handler:get_level_data(level)
end

GameModeExpedition.get_all_levels_of_specified_tag = function (self, index, valid_types)
	return self._generation_handler:get_all_levels_of_specified_tag(index, valid_types)
end

GameModeExpedition.minion_steal = function (self, player_unit, unit)
	self._minion_loot_handler:event_minion_loot(player_unit, unit)
end

GameModeExpedition.check_minion_loot = function (self, unit)
	return self._minion_loot_handler:check_minion_loot(unit)
end

GameModeExpedition.remove_minion_loot = function (self, unit)
	return self._minion_loot_handler:remove_minion_loot(unit)
end

GameModeExpedition.current_location_index = function (self)
	return self._generation_handler:current_location_index()
end

GameModeExpedition.in_safe_zone = function (self)
	return self._generation_handler:in_safe_zone()
end

GameModeExpedition.get_additional_nav_group_points = function (self)
	return self._generation_handler:get_additional_nav_group_points()
end

GameModeExpedition.expedition_currency = function (self, optional_peer_id)
	local currency_handler = self._currency_handler
	local peer_id = optional_peer_id or Network.peer_id()
	local collected_player_currency = currency_handler:collected_player_currency(peer_id)

	return collected_player_currency
end

GameModeExpedition.is_store_product = function (self, unit)
	return self._store_handler:is_store_product(unit)
end

GameModeExpedition.can_purchase_product = function (self, interactee_unit, interactor_unit)
	return self._store_handler:can_purchase_product(interactee_unit, interactor_unit)
end

GameModeExpedition.get_unit_store_product_price = function (self, unit)
	return self._store_handler:get_unit_store_product_price(unit)
end

GameModeExpedition.server_perform_purchase = function (self, purchase_unit, player)
	return self._store_handler:server_perform_purchase(purchase_unit, player)
end

GameModeExpedition.next_spawn_point_identifier = function (self)
	if self._generation_handler:in_safe_zone() then
		return "expedition_store"
	else
		return nil
	end
end

GameModeExpedition.map_minigame = function (self)
	return self._navigation_handler:minigame()
end

GameModeExpedition.mission_cleanup = function (self)
	GameModeExpedition.super.mission_cleanup(self)
	self._generation_handler:mission_cleanup()
	self._environmental_modifiers_handler:stop_all_environmental_modifiers()
end

GameModeExpedition.pre_populate_pickups_setup = function (self, pickup_spawners)
	if self._is_server then
		local generation_handler = self._generation_handler
		local current_location_data = generation_handler:current_section()

		return ExpeditionPickupDistribution.pre_populate_pickups_setup(self._expedition_template, current_location_data, pickup_spawners)
	end
end

GameModeExpedition.get_additional_pickups = function (self)
	local generation_handler = self._generation_handler

	return ExpeditionPickupDistribution.get_additional_pickups(self._expedition_template, generation_handler:current_location_index())
end

GameModeExpedition.get_navigation_handler = function (self)
	return self._navigation_handler
end

GameModeExpedition.get_objectives_handler = function (self)
	return self._objectives_handler
end

GameModeExpedition.get_collectibles_handler = function (self)
	return self._collectibles_handler
end

GameModeExpedition.get_timer_handler = function (self)
	return self._timer_handler
end

GameModeExpedition.get_loot_handler = function (self)
	return self._loot_handler
end

GameModeExpedition.get_environmental_modifiers_handler = function (self)
	return self._environmental_modifiers_handler
end

GameModeExpedition.get_telemetry_handler = function (self)
	return self._telemetry_handler
end

GameModeExpedition.register_level_hazard = function (self, params)
	if not self._level_hazards then
		self._level_hazards = {}
	end

	self._level_hazards[params.flow_level] = params.hazard_type
end

GameModeExpedition.unregister_level_hazard = function (self, params)
	if not self._level_hazards then
		return
	end

	if self._level_hazards[params.flow_level] then
		self._level_hazards[params.flow_level] = nil
	end
end

GameModeExpedition.get_active_level_hazards = function (self)
	return self._level_hazards
end

GameModeExpedition.clean_up_current_level_hazards = function (self)
	self._level_hazards = nil
end

GameModeExpedition.level_hazard_objective_lookup = function (self)
	local level_hazard_objective_lookup = {
		extraction = {
			activated_event = "aa_turrent_shoot",
			objective = "objective_expedition_extract_aa_turrent",
		},
		safe_zone_traversal = {
			activated_event = "activate_distruption",
			objective = "objective_expedition_safe_zone_traversal_power_off",
		},
	}

	return level_hazard_objective_lookup
end

GameModeExpedition.zone_override_times = function (self)
	local template = self._expedition_template
	local override_times = {}
	local exit_settings = template.exit_event_settings

	override_times.objective_expedition_clear_exit = exit_settings and exit_settings.duration

	local extraction_settings = template.exit_event_settings

	override_times.objective_expedition_clear_extraction = extraction_settings and extraction_settings.duration

	return override_times
end

GameModeExpedition.current_path_type = function (self)
	return self._generation_handler:current_path_type()
end

GameModeExpedition.location_start_area = function (self)
	return self._generation_handler:location_start_area()
end

GameModeExpedition.rpc_register_expedition_danger_zone = function (self, channel, unit_id, is_level_unit, position, proximity_distance)
	local unit = Managers.state.unit_spawner:unit(unit_id, is_level_unit)

	self._danger_zones[#self._danger_zones + 1] = {
		unit = unit,
		position = Vector3Box(position),
		proximity_distance = proximity_distance,
	}
end

GameModeExpedition.rpc_unregister_expedition_danger_zone = function (self, channel, unit_id, is_level_unit)
	local unit = Managers.state.unit_spawner:unit(unit_id, is_level_unit)
	local danger_zones = self._danger_zones

	for i = 1, #danger_zones do
		local danger_zone = danger_zones[i]

		if unit == danger_zone.unit then
			table.remove(self._danger_zones, i)

			break
		end
	end
end

GameModeExpedition.is_player_in_danger_zone = function (self, player)
	local player_unit = player.player_unit
	local in_proximity = false
	local proximity_unit

	if not player_unit then
		return in_proximity, proximity_unit
	end

	local player_position = Unit.local_position(player_unit, 1)
	local danger_zones = self._danger_zones

	for i = 1, #danger_zones do
		local danger_zone = danger_zones[i]
		local unit = danger_zone.unit
		local proximity_distance = danger_zone.proximity_distance

		if Unit.alive(unit) then
			local position = danger_zone.position:unbox()

			if proximity_distance > Vector3.distance(position, player_position) then
				in_proximity = true
				proximity_unit = unit

				break
			end
		end
	end

	return in_proximity, proximity_unit
end

GameModeExpedition.server_update = function (self, dt, t)
	GameModeExpedition.super.server_update(self, dt, t)
	self._generation_handler:update(dt, t)
	self:_server_update_expedition(dt, t)
	self:_update(dt, t)
end

GameModeExpedition._server_update_expedition = function (self, dt, t)
	local minion_despawn_queue = self._minion_despawn_queue

	if #minion_despawn_queue > 0 then
		local minion_unit = minion_despawn_queue[1]

		if ALIVE[minion_unit] then
			Managers.state.minion_spawn:despawn_minion(minion_unit)
		end

		table.remove(minion_despawn_queue, 1)
	end

	local generation_handler = self._generation_handler

	if not generation_handler:can_transition() then
		return
	end

	local current_location_index = generation_handler:current_location_index()

	if not self._first_location_pacing_started and current_location_index == 1 and Managers.state.main_path:is_main_path_ready() then
		self._first_location_pacing_started = true

		self:_set_pacing(true)
		self:_set_pacing(true)

		if Managers.state.pacing:heat_active() then
			-- Nothing
		end
	end

	if self._teleporter_unit then
		self:_server_teleport_players_to_safe_zone()
	elseif self._exit_safe_zone_location_unit then
		self:_server_teleport_players_from_safe_zone()
	end
end

GameModeExpedition.client_update = function (self, dt, t)
	GameModeExpedition.super.client_update(self, dt, t)
	self._generation_handler:update(dt, t)
	self:_update(dt, t)
	self:_client_update_teleport()
end

GameModeExpedition._update = function (self, dt, t)
	self._timer_handler:update(dt, t)
	self._store_handler:update(dt, t)
	self._loot_handler:update(dt, t)
	self._minion_loot_handler:update(dt, t)
	self._currency_handler:update(dt, t)
	self._collectibles_handler:update(dt, t)
	self._navigation_handler:update(dt, t)
	self._objectives_handler:update(dt, t)
	self._environmental_modifiers_handler:update(dt, t)
	self._airstrike_handler:update(dt, t)
end

GameModeExpedition.destroy = function (self)
	self._timer_handler:destroy()

	self._timer_handler = nil

	self._store_handler:destroy()

	self._store_handler = nil

	self._loot_handler:destroy()

	self._loot_handler = nil

	self._minion_loot_handler:destroy()

	self._minion_loot_handler = nil

	self._currency_handler:destroy()

	self._currency_handler = nil

	self._collectibles_handler:destroy()

	self._collectibles_handler = nil

	self._objectives_handler:destroy()

	self._objectives_handler = nil

	self._navigation_handler:destroy()

	self._navigation_handler = nil

	self._airstrike_handler:destroy()

	self._airstrike_handler = nil

	self._environmental_modifiers_handler:destroy()

	self._environmental_modifiers_handler = nil

	self._telemetry_handler:destroy()

	self._telemetry_handler = nil

	self._generation_handler:destroy()

	self._generation_handler = nil

	local event_manager = Managers.event

	if self._is_server then
		event_manager:unregister(self, "event_register_danger_zone")
		event_manager:unregister(self, "event_unregister_danger_zone")
		event_manager:unregister(self, "in_safe_volume")
		event_manager:unregister(self, "expedition_block_player_respawn")
		event_manager:unregister(self, "expedition_enable_active_transition_activators")
		event_manager:unregister(self, "expedition_disable_transition_activators")
		event_manager:unregister(self, "expedition_register_transition_activator")
		event_manager:unregister(self, "expedition_unregister_transition_activator")
		event_manager:unregister(self, "expedition_transition_activator_started")
		event_manager:unregister(self, "event_players_left_arrival_level")
		event_manager:unregister(self, "event_start_location_safe_zone_door_defence_sequence")
		event_manager:unregister(self, "event_end_location_safe_zone_door_defence_sequence")
		event_manager:unregister(self, "event_expedition_grant_buff")
		event_manager:unregister(self, "expedition_enable_exit_and_extraction")
		self._network_event_delegate:unregister_events(unpack(SERVER_RPCS))
	else
		self._network_event_delegate:unregister_events(unpack(CLIENT_RPCS))
	end

	event_manager:unregister(self, "event_expedition_started")
	event_manager:unregister(self, "event_expedition_validate_game_mode_completion")
	event_manager:unregister(self, "event_expedition_airlock_sealed")
	event_manager:unregister(self, "event_expedition_airlock_closed")
	event_manager:unregister(self, "event_expedition_resumed")
	event_manager:unregister(self, "event_expedition_teleport_players_to_store")
	event_manager:unregister(self, "event_expedition_teleport_players_from_store")
	event_manager:unregister(self, "event_level_start_extraction")
	GameModeExpedition.super.destroy(self)
end

GameModeExpedition._game_mode_state_changed = function (self, new_state, old_state)
	if not self._is_server and self:_cinematic_active() then
		_log("[_game_mode_state_changed] Force stop cinematics")
		Managers.state.cinematic:stop_all_stories()
	end
end

GameModeExpedition.evaluate_end_conditions = function (self)
	local settings = self._settings
	local current_state = self._state
	local completion_conditions_met = self._completed
	local failure_conditions_met, all_players_disabled, all_players_dead = self:_failure_conditions_met()
	local t = Managers.time:time("gameplay")
	local cinematic_scene_system = Managers.state.extension:system("cinematic_scene_system")

	if current_state == "running" then
		if completion_conditions_met then
			if failure_conditions_met and self._end_reason == "extracted" then
				self:_print_disable_player_states()
				Log.exception("ExpeditionLogicServer", "Players considered disabled on extraction")
			end

			self:_gamemode_complete("won", self._end_reason)
			self:_change_state("outro_cinematic")
			Managers.state.minion_spawn:despawn_all_minions()
			cinematic_scene_system:play_cutscene(CINEMATIC_NAMES.outro_win)
			_log("[evaluate_end_conditions] Triggering cutscene %q", CINEMATIC_NAMES.outro_win)
		elseif failure_conditions_met then
			local disabled_grace_time = settings.mission_end_grace_time_disabled
			local dead_grace_time = settings.mission_end_grace_time_dead
			local grace_time = all_players_disabled and disabled_grace_time or all_players_dead and dead_grace_time or 0
			local next_state = all_players_disabled and "about_to_fail_disabled" or "about_to_fail_dead"

			self._end_t = t + grace_time

			self:_change_state(next_state)
			_log("[evaluate_end_conditions] Failure conditions changed (dead: %s | disabled: %s), game mode will end in %.2f seconds", all_players_dead and "Y" or "N", all_players_disabled and "Y" or "N", grace_time)
		end
	elseif current_state == "about_to_fail_disabled" or current_state == "about_to_fail_dead" then
		local dead_grace_time = settings.mission_end_grace_time_dead

		if current_state == "about_to_fail_disabled" and failure_conditions_met and all_players_dead and dead_grace_time then
			self._end_t = t + dead_grace_time

			self:_change_state("about_to_fail_dead")
			_log("[evaluate_end_conditions] Failure conditions changed (dead: %s | disabled: %s), game mode will end in %.2f seconds", all_players_dead and "Y" or "N", all_players_disabled and "Y" or "N", dead_grace_time)
		elseif not failure_conditions_met then
			_log("[evaluate_end_conditions] Failure conditions interrupted")

			self._end_t = nil

			self:_change_state("running")
		end

		if failure_conditions_met and t > self._end_t then
			self._failed = true

			self:_gamemode_complete("lost", self._end_reason)
			self:_change_state("outro_cinematic")
			Managers.state.minion_spawn:despawn_all_minions()
			cinematic_scene_system:play_cutscene(CINEMATIC_NAMES.outro_fail)
			_log("[evaluate_end_conditions] Grace timer reached end")
			_log("[evaluate_end_conditions] Triggering cutscene %q", CINEMATIC_NAMES.outro_fail)
		end
	elseif current_state == "outro_cinematic" then
		if not self:_cinematic_active() then
			self:_change_state("done")
			_log("[evaluate_end_conditions] Cutscene finished. Switch to done")
		end
	elseif current_state == "done" then
		_log("[evaluate_end_conditions] Completing game mode with result %q", failure_conditions_met and "lost" or completion_conditions_met and "won")

		return true, failure_conditions_met and "lost" or completion_conditions_met and "won"
	end

	return false
end

GameModeExpedition._gamemode_complete = function (self, result, reason)
	_log("gamemode_complete, result: %s, reason: %s", result, reason)

	if not DEDICATED_SERVER and Managers.state.ragdoll_pinning then
		Managers.state.ragdoll_pinning:send_telemetry_data()
	end

	local current_section_index = self._generation_handler:get_current_section_index()

	self._telemetry_handler:send_gamemode_finished(result, reason, current_section_index)
	self:_fetch_session_report()
	Managers.state.game_session:send_rpc_clients("rpc_fetch_session_report")

	if Managers.mission_server then
		local mechanism_manager = Managers.mechanism
		local mechanism = mechanism_manager:current_mechanism()
		local mechanism_data = mechanism:mechanism_data()
		local loot_handler = self._loot_handler
		local highest_loot_held = loot_handler and loot_handler:highest_loot_held_this_run() or 0

		if result == "won" then
			local total_unstashed_loot = loot_handler and loot_handler:collected_team_loot_by_stash_method(false) or 0

			highest_loot_held = highest_loot_held + total_unstashed_loot
		end

		Managers.mission_server:on_gamemode_completed(result, reason, {
			settings_version = mechanism_data.settings_version,
			expedition_template = mechanism_data.expedition_template_name,
			highest_loot_held = highest_loot_held,
		})
	end
end

GameModeExpedition.rpc_fetch_session_report = function (self)
	if not DEDICATED_SERVER and Managers.state.ragdoll_pinning then
		Managers.state.ragdoll_pinning:send_telemetry_data()
	end

	self:_fetch_session_report()
end

GameModeExpedition._fetch_session_report = function (self)
	local session_id = Managers.connection:session_id()

	if DEDICATED_SERVER then
		Managers.progression:fetch_session_report_server(session_id)
	else
		Managers.progression:fetch_session_report(session_id)
	end

	_log("fetch_session_report, session_id: %s", session_id)
end

GameModeExpedition._all_players_disabled = function (self, num_alive_players, alive_players, include_bots)
	for i = 1, num_alive_players do
		local player = alive_players[i]
		local player_unit = player.player_unit
		local unit_data_extension = ScriptUnit.has_extension(player_unit, "unit_data_system")

		if unit_data_extension then
			local is_human = player:is_human_controlled()
			local count_player = is_human or include_bots and not is_human
			local character_state_component = unit_data_extension:read_component("character_state")
			local is_disabled = HEALTH_ALIVE[player_unit] and PlayerUnitStatus.is_disabled_for_mission_failure(character_state_component)

			if count_player and not is_disabled and HEALTH_ALIVE[player_unit] then
				return false
			end
		end
	end

	return true
end

GameModeExpedition._all_players_dead = function (self, num_alive_players, alive_players, include_bots)
	for i = 1, num_alive_players do
		local player = alive_players[i]
		local player_unit = player.player_unit
		local unit_data_extension = ScriptUnit.has_extension(player_unit, "unit_data_system")

		if unit_data_extension then
			local is_human = player:is_human_controlled()
			local count_player = is_human or include_bots and not is_human
			local character_state_component = unit_data_extension:read_component("character_state")
			local is_dead = not HEALTH_ALIVE[player_unit] or PlayerUnitStatus.is_dead_for_mission_failure(character_state_component)

			if count_player and not is_dead then
				return false
			end
		end
	end

	return true
end

GameModeExpedition._print_disable_player_states = function (self)
	local player_unit_spawn_manager = Managers.state.player_unit_spawn
	local alive_players = player_unit_spawn_manager:alive_players()
	local num_alive_players = #alive_players

	_log("[_print_disable_player_states] players alive: %s", num_alive_players)

	for i = 1, num_alive_players do
		local player = alive_players[i]
		local player_unit = player.player_unit
		local unit_data_extension = ScriptUnit.has_extension(player_unit, "unit_data_system")

		if unit_data_extension then
			local character_state_component = unit_data_extension:read_component("character_state")

			_log("[_print_disable_player_states] players %s, HEALTH_ALIVE: %s, state: %s", i, HEALTH_ALIVE[player_unit] and "Y" or "N", character_state_component.state_name)
		else
			_log("[_print_disable_player_states] players %s does not have data system", i)
		end
	end
end

GameModeExpedition._failure_conditions_met = function (self)
	local player_unit_spawn_manager = Managers.state.player_unit_spawn
	local alive_players = player_unit_spawn_manager:alive_players()
	local num_alive_players = #alive_players

	if self._can_start_players_check then
		local all_players_disabled = self:_all_players_disabled(num_alive_players, alive_players, true)
		local all_players_dead = self:_all_players_dead(num_alive_players, alive_players, false)
		local has_failed = not not self._failed

		return all_players_disabled or all_players_dead or has_failed, all_players_disabled, all_players_dead
	else
		for i = 1, num_alive_players do
			local player = alive_players[i]

			if player:is_human_controlled() then
				self._can_start_players_check = true

				break
			end
		end
	end

	return not not self._failed, false, false
end

GameModeExpedition.event_expedition_started = function (self)
	if not self._is_server then
		return
	end

	self._timer_handler:set_active(true)
	self._navigation_handler:set_active(true)
	self:set_pacing_time()
	Vo.mission_giver_mission_info_vo("selected_voice", "pilot_a", "expeditions_mission_start_a")

	if not self._navigation_handler:is_active() then
		Vo.set_npc_faction_memory("expeditions_mission_start_b", 1)
	end
end

GameModeExpedition.event_expedition_validate_game_mode_completion = function (self, volume_unit)
	if not self._is_server then
		return
	end

	local any_player_in_extraction_zone, extracted_players = self:_players_in_extraction_zone(volume_unit)

	if any_player_in_extraction_zone then
		local loot_handler = self._loot_handler
		local player_extracted_count = 0

		for player, _ in pairs(extracted_players) do
			local peer_id = player:peer_id()

			if loot_handler:collected_player_loot_by_type_telemetry_only(peer_id, "heavy") > 0 then
				Managers.stats:record_team("hook_loot_team_luggable_delivered")
				Managers.achievements:unlock_achievement(player, "expeditions_extract_with_luggable_loot")
			end

			player_extracted_count = player_extracted_count + 1
		end

		local round_to_multiple_of = 5
		local loot_bonus_multiplier = self:player_extraction_loot_bonus_multiplier(player_extracted_count)

		loot_bonus_multiplier = loot_bonus_multiplier or 1

		local collected_team_loot = loot_handler:collected_team_loot()
		local team_loot_amount = collected_team_loot * loot_bonus_multiplier
		local team_loot_rounded = math.round_to_closest_multiple_toward_zero(team_loot_amount, round_to_multiple_of)
		local loot_in_extraction_zone = self:_loot_in_extraction_zone(volume_unit)
		local extraction_zone_loot_amount = loot_in_extraction_zone * loot_bonus_multiplier
		local extraction_zone_loot_rounded = math.round_to_closest_multiple_toward_zero(extraction_zone_loot_amount, round_to_multiple_of)
		local total_extracted_loot = math.round_down_with_precision(team_loot_rounded + extraction_zone_loot_rounded)
		local telemetry_handler = self._telemetry_handler

		telemetry_handler:set_end_game_result(extracted_players, total_extracted_loot, 0)
		Managers.stats:record_team("hook_expedition_loot_collected_by_team", total_extracted_loot)

		local generation_handler = self._generation_handler
		local current_section_index = generation_handler:get_current_section_index()
		local expedition = generation_handler:get_expedition()

		if current_section_index == #expedition then
			Managers.stats:record_team("hook_expedition_extract_at_last_location")

			if player_extracted_count >= GameParameters.max_players then
				Managers.stats:record_team("hook_expedition_extract_at_last_location_full_team")
			end
		end

		Managers.state.game_mode:complete_game_mode("extracted")
	else
		Managers.state.game_mode:fail_game_mode("extraction_timeout")
	end
end

GameModeExpedition.game_world = function (self)
	return self._generation_handler:game_world()
end

GameModeExpedition.current_section = function (self, optional_index_modifier)
	return self._generation_handler:current_section(optional_index_modifier)
end

GameModeExpedition.get_active_safe_zone_section = function (self)
	return self._generation_handler:get_active_safe_zone_section()
end

GameModeExpedition._on_gameplay_post_init_expedition = function (self)
	if self._is_server then
		local generation_handler = self._generation_handler

		self:_setup_roamer_groups()

		local mission_objective_system = Managers.state.extension:system("mission_objective_system")
		local increment = generation_handler:get_current_section_index()
		local max_incremented = #generation_handler:get_expedition()

		mission_objective_system:start_mission_objective("expedition_location", nil, nil, nil, increment, max_incremented)
		self:_server_update_location_objective()
	end

	self:_set_pacing(false)
end

GameModeExpedition._set_pacing = function (self, enabled)
	self._pacing_enabled = enabled

	if self._is_server then
		Managers.state.pacing:set_enabled(enabled)
	end
end

GameModeExpedition.pacing_enabled = function (self)
	return self._pacing_enabled
end

GameModeExpedition.server_on_location_levels_spawned = function (self)
	self:_setup_roamer_groups()
end

GameModeExpedition._setup_roamer_groups = function (self)
	local pacing_settings = self._expedition_template.pacing_settings
	local current_heat_stage_name = Managers.state.pacing:current_stage_name() or "none"
	local main_path_manager = Managers.state.main_path
	local physical_roamer_group_count = #main_path_manager:group_locations()
	local stage_multiplier = 1

	stage_multiplier = pacing_settings.roamer_multiplier_per_heat_stage and pacing_settings.roamer_multiplier_per_heat_stage[current_heat_stage_name] or stage_multiplier

	local amount_indexed_by_resistance = pacing_settings.minimum_roamer_groups and Managers.state.difficulty:get_table_entry_by_resistance(pacing_settings.minimum_roamer_groups) or 0
	local wanted_roamer_group_count = math.round(amount_indexed_by_resistance * stage_multiplier)
	local roamer_groups_to_generate = math.max(wanted_roamer_group_count - physical_roamer_group_count, 0)

	_log("Roamer %s groups added (%s wanted), %s generated & %s from location", roamer_groups_to_generate + physical_roamer_group_count, wanted_roamer_group_count, roamer_groups_to_generate, physical_roamer_group_count)

	local nav_world = Managers.state.nav_mesh:nav_world()
	local seed = Managers.state.pacing:level_seed()

	for i = 1, roamer_groups_to_generate do
		local x, y

		seed, x = math.next_random(seed, -92, 92)
		seed, y = math.next_random(seed, -92, 92)

		local random_level_position = Vector3(x, y, 0)
		local nav_position = NavQueries.position_on_mesh_guaranteed(nav_world, random_level_position, 40, 40, nil, 20)

		if nav_position then
			random_level_position = nav_position
		end

		main_path_manager:add_group_location(random_level_position)
	end
end

GameModeExpedition.server_on_location_ready = function (self)
	local safe_zone_section = self._generation_handler:get_active_safe_zone_section()

	if safe_zone_section then
		Managers.state.game_session:send_rpc_clients("rpc_can_proceed_to_safe_zone_exit", safe_zone_section.index)
		self:rpc_can_proceed_to_safe_zone_exit(nil, safe_zone_section.index)
	end
end

GameModeExpedition.rpc_expedition_on_gameplay_pause = function (self, channel, safe_zone_section_index, is_hotjoin)
	self._generation_handler:set_current_safe_zone_section_index(safe_zone_section_index)
	self:_on_gameplay_paused(is_hotjoin)
end

GameModeExpedition.rpc_expedition_on_gameplay_resume = function (self)
	self:_on_gameplay_resume()
end

GameModeExpedition.rpc_expedition_clear_location_systems = function (self)
	self:_clear_location_systems()
end

GameModeExpedition.rpc_can_proceed_to_safe_zone_exit = function (self, channel_id, section_index)
	local expedition = self._generation_handler:get_expedition()
	local section = expedition[section_index]
	local levels_data = section.levels_data

	for _, level_data in ipairs(levels_data) do
		local level = level_data.level

		if level_data.level and level_data.spawned then
			Level.trigger_event(level, "event_allow_players_leave_safe_zone")
		end
	end
end

GameModeExpedition._on_gameplay_paused = function (self, is_hotjoin)
	self._generation_handler:on_gameplay_paused(is_hotjoin)

	if self._is_server then
		Managers.event:trigger("in_safe_volume", true)
		self._environmental_modifiers_handler:stop_all_environmental_modifiers()
		Vo.set_story_ticker(false)
	end
end

GameModeExpedition._on_gameplay_resume = function (self)
	self._generation_handler:on_gameplay_resumed()

	if self._is_server then
		Managers.event:trigger("in_safe_volume", false)
		self._environmental_modifiers_handler:start_location_environmental_modifiers()
		Vo.set_story_ticker(true)
		Vo.set_npc_faction_memory("expeditions_opportunity_start_first_a", 1)
	end
end

GameModeExpedition._clear_location_systems = function (self)
	if self._is_server then
		Managers.state.game_session:send_rpc_clients("rpc_expedition_clear_location_systems")

		local minion_despawn_queue = self._minion_despawn_queue

		if not table.is_empty(minion_despawn_queue) then
			Log.warning("GameModeExpedition", "%s minions were still in the despawn que on location clear", #minion_despawn_queue)
			table.clear(minion_despawn_queue)
		end

		Managers.state.minion_spawn:despawn_all_minions()
		Managers.state.minion_death:delete_units()
		Managers.state.pacing:reset()
	else
		Managers.state.minion_death:delete_units_except(self._translated_ragdolls)
		table.clear(self._translated_ragdolls)
	end

	local extension_manager = Managers.state.extension

	extension_manager:system("interactor_system"):reset()
	extension_manager:system("mission_objective_system"):evaluate_location_objectives()
	self._navigation_handler:reset()
	Managers.state.blood:delete_units()
end

GameModeExpedition._server_inform_all_players_on_gameplay_resume = function (self)
	Managers.state.game_session:send_rpc_clients("rpc_expedition_on_gameplay_resume")
	self:_on_gameplay_resume()
end

GameModeExpedition._server_inform_all_players_on_gameplay_pause = function (self, section_index)
	Managers.state.game_session:send_rpc_clients("rpc_expedition_on_gameplay_pause", section_index, false)
	self:_on_gameplay_paused()
end

GameModeExpedition._server_hot_join_sync_active_safe_zone = function (self, channel_id)
	if not self._is_server then
		return
	end

	local generation_handler = self._generation_handler
	local safe_zone_section = generation_handler:get_active_safe_zone_section()

	if not safe_zone_section then
		return
	end

	local safe_zone_section_index = safe_zone_section.index

	if generation_handler:in_safe_zone() then
		RPC.rpc_expedition_on_gameplay_pause(channel_id, safe_zone_section_index, true)

		if generation_handler:is_idle() then
			RPC.rpc_can_proceed_to_safe_zone_exit(channel_id, safe_zone_section_index)
		end
	end
end

GameModeExpedition._server_assign_teleporter_unit = function (self, teleporter_unit)
	if not self._teleporter_unit then
		self._teleporter_unit = teleporter_unit
	end
end

GameModeExpedition._server_teleport_players_to_safe_zone = function (self)
	local generation_handler = self._generation_handler
	local current_section_index = generation_handler:get_current_section_index()
	local current_section = generation_handler:current_section()

	if self._teleporter_unit then
		self._teleporter_unit = nil
	end

	local safe_zone_level = current_section.safe_zone_level

	if safe_zone_level then
		generation_handler:set_current_safe_zone_section_index(current_section_index)

		local connector_exit_unit = current_section.connector_exit_unit
		local safe_zone_entrance_slot_unit = current_section.safe_zone_entrance_slot_unit
		local transition_level = current_section.connector_exit_level
		local volume_name = Level.has_volume(transition_level, "transition_area") and "transition_area" or nil

		self:_retain_last_environment(connector_exit_unit)
		self:set_use_safe_zone_respawn_beacons(true)
		self:_server_teleport_players_and_objects_to_target(safe_zone_entrance_slot_unit, connector_exit_unit, transition_level, volume_name)
		Level.trigger_event(safe_zone_level, "event_players_arrived_to_safe_zone")
	end

	self:_set_pacing(false)
	self._timer_handler:set_active(false)
	self._navigation_handler:set_active(false)
	self:_clear_location_systems()
	self:_spawn_dead_players()
	self._loot_handler:server_update_dropped_loot_pickups()
	generation_handler:server_start_despawning_levels()
	self:_server_inform_all_players_on_gameplay_pause(current_section_index)
end

GameModeExpedition._server_teleport_players_from_safe_zone = function (self)
	local generation_handler = self._generation_handler
	local current_section = generation_handler:current_section()
	local last_section = generation_handler:current_section(-1)
	local connector_entrance_unit = current_section.connector_entrance_unit
	local exit_safe_zone_location_unit = self._exit_safe_zone_location_unit
	local transition_level = last_section.safe_zone_connector_exit_level
	local volume_name = Level.has_volume(transition_level, "transition_area") and "transition_area" or nil

	self:set_use_safe_zone_respawn_beacons(false)
	self:_server_teleport_players_and_objects_to_target(connector_entrance_unit, exit_safe_zone_location_unit, transition_level, volume_name)
	self:set_pacing_time()

	if exit_safe_zone_location_unit then
		self._exit_safe_zone_location_unit = nil
	end

	self:_server_inform_all_players_on_gameplay_resume()
	self:_server_update_location_objective()
	generation_handler:on_location_resumed()
end

GameModeExpedition._server_update_location_objective = function (self)
	local mission_objective_system = Managers.state.extension:system("mission_objective_system")
	local location_objective = mission_objective_system:active_objective("expedition_location")

	if location_objective then
		location_objective:set_increment(0)
		mission_objective_system:external_update_mission_objective("expedition_location", nil, 0, self._generation_handler:get_current_section_index())
	end
end

GameModeExpedition._spawn_dead_players = function (self)
	local player_unit_spawn_manager = Managers.state.player_unit_spawn
	local players_to_spawn = player_unit_spawn_manager:players_to_spawn()
	local force_spawn = true
	local is_respawn = false
	local current_section = self._generation_handler:current_section()
	local safe_zone_entrance_slot_unit = current_section.safe_zone_entrance_slot_unit
	local position, rotation, parent, side_name = Unit.world_position(safe_zone_entrance_slot_unit, 1), Unit.local_rotation(safe_zone_entrance_slot_unit, 1), nil, "heroes"

	for i = 1, #players_to_spawn do
		local player = players_to_spawn[i]

		player_unit_spawn_manager:spawn_player(player, position, rotation, parent, force_spawn, side_name, nil, "walking", is_respawn)
	end
end

GameModeExpedition.event_expedition_teleport_players_to_store = function (self, level, teleporter_unit)
	local generation_handler = self._generation_handler

	if self._is_server then
		self:_server_assign_teleporter_unit(teleporter_unit)
		self._telemetry_handler:send_exited_location(generation_handler:get_current_section_index())

		return
	end

	local current_section = generation_handler:current_section()
	local connector_exit_unit = current_section.connector_exit_unit
	local safe_zone_entrance_slot_unit = current_section.safe_zone_entrance_slot_unit

	self._setup_player_teleport = true
	self._teleport_origin_yaw = Quaternion.yaw(Unit.world_rotation(connector_exit_unit, 1))
	self._teleport_target_yaw = Quaternion.yaw(Unit.world_rotation(safe_zone_entrance_slot_unit, 1))

	local transition_level = current_section.connector_exit_level
	local volume_name = Level.has_volume(transition_level, "transition_area") and "transition_area" or nil

	self:_teleport_ragdolls_to_target(safe_zone_entrance_slot_unit, connector_exit_unit, transition_level, volume_name)
end

GameModeExpedition.event_expedition_teleport_players_from_store = function (self, level, exit_safe_zone_location_unit)
	local generation_handler = self._generation_handler

	if self._is_server then
		self._exit_safe_zone_location_unit = exit_safe_zone_location_unit

		local location_index = generation_handler:get_current_section_index()

		Managers.event:trigger("event_expedition_reached_location", location_index)
		self._telemetry_handler:send_reached_location(location_index)
		self:_set_pacing(true)

		if Managers.state.pacing:heat_active() then
			Managers.state.pacing:set_new_heat_stage(location_index)
		end

		self:_make_players_untargetable()

		return
	end

	local current_section = generation_handler:current_section()
	local connector_entrance_unit = current_section.connector_entrance_unit
	local previous_section = generation_handler:current_section(-1)
	local safe_zone_connector_exit_unit = previous_section.safe_zone_connector_exit_unit

	self._setup_player_teleport = true
	self._teleport_target_yaw = Quaternion.yaw(Unit.world_rotation(connector_entrance_unit, 1))
	self._teleport_origin_yaw = Quaternion.yaw(Unit.world_rotation(safe_zone_connector_exit_unit, 1))

	local transition_level = previous_section.safe_zone_connector_exit_level
	local volume_name = Level.has_volume(transition_level, "transition_area") and "transition_area" or nil

	self:_teleport_ragdolls_to_target(connector_entrance_unit, safe_zone_connector_exit_unit, transition_level, volume_name)
end

GameModeExpedition._client_update_teleport = function (self)
	if not self._setup_player_teleport then
		return
	end

	local player_manager = Managers.player
	local local_players = player_manager:players_at_peer(Network.peer_id())

	if local_players then
		for _, player in pairs(local_players) do
			if player:is_human_controlled() then
				local old_orintation = player:get_orientation()
				local new_yaw = old_orintation.yaw + (self._teleport_target_yaw - self._teleport_origin_yaw)

				player:set_orientation(new_yaw, old_orintation.pitch, old_orintation.roll)
			end
		end

		self._setup_player_teleport = false
	end
end

GameModeExpedition._teleport_ragdolls_to_target = function (self, target_unit, relative_unit, transition_level, volume_name)
	local function _new_rotation_and_position(previous_rotation, previous_position)
		local relative_rotation, relative_position = PlayerMovement.calculate_relative_rotation_position(relative_unit, previous_rotation, previous_position)

		return PlayerMovement.calculate_absolute_rotation_position(target_unit, relative_rotation, relative_position)
	end

	table.clear(self._translated_ragdolls)

	local minion_death_manager = Managers.state.minion_death
	local minion_ragdoll = minion_death_manager:minion_ragdoll()
	local ragdolls = minion_ragdoll:get_ragdolls()

	for _, unit in pairs(ragdolls) do
		local ragdoll_position = Unit.world_position(unit, 1)

		if ragdoll_position and Level.is_point_inside_volume(transition_level, volume_name, ragdoll_position) then
			self._translated_ragdolls[unit] = true

			local ragdoll_rotation = Unit.world_rotation(unit, 1)
			local absolute_rotation, absolute_position = _new_rotation_and_position(ragdoll_rotation, ragdoll_position)

			Unit.set_local_position(unit, 1, absolute_position)
			Unit.set_local_rotation(unit, 1, absolute_rotation)

			local num_actors = Unit.num_actors(unit)

			for i = 1, num_actors do
				local actor = Unit.actor(unit, i)

				if actor then
					local actor_position = Actor.position(actor)
					local actor_rotation = Actor.rotation(actor)
					local absolute_actor_rotation, absolute_actor_position = _new_rotation_and_position(actor_rotation, actor_position)

					Actor.teleport_position(actor, absolute_actor_position)
					Actor.teleport_rotation(actor, absolute_actor_rotation)
				end
			end
		end
	end
end

GameModeExpedition._retain_last_environment = function (self, connector_exit_unit)
	local target_level
	local expedition = self._generation_handler:get_expedition()

	for _, section in ipairs(expedition) do
		local levels_data = section.levels_data

		for _, level_data in ipairs(levels_data) do
			if level_data.is_safe_zone_connector_entrance_level and level_data.level then
				target_level = level_data.level
			end
		end
	end

	local world = self:game_world()
	local current_level = Unit.level(connector_exit_unit)
	local current_position = Unit.world_position(connector_exit_unit, 1) + Vector3(0, 0, 1)
	local target_volume_unit
	local data = {
		blend_layer = nil,
		blend_mask = nil,
		fade_in_distance = nil,
		shading_environment_resource_name = nil,
	}
	local environment_volumes = World.units_by_resource(world, "content/gizmos/volume_units/shading_environment/shading_environment_volume")

	for i = 1, #environment_volumes do
		local volume_unit = environment_volumes[i]
		local volume_level = Unit.level(volume_unit)

		if volume_level == current_level then
			local inside = Unit.is_point_inside_volume(volume_unit, "env_volume", current_position)

			if inside then
				local environment_extension = ScriptUnit.fetch_component_extension(volume_unit, "shading_environment_system")

				if environment_extension then
					local shading_environment_resource_name = environment_extension._shading_environment_resource_name
					local layer = environment_extension._layer

					if shading_environment_resource_name ~= nil and shading_environment_resource_name ~= "" and layer == 1 then
						data.fade_in_distance = environment_extension._fade_in_distance
						data.blend_layer = layer
						data.blend_mask = environment_extension._blend_mask == 0 and "ALL" or "OVERRIDES"
						data.shading_environment_resource_name = environment_extension._shading_environment_resource_name
					end
				end
			end
		elseif volume_level == target_level then
			local environment_extension = ScriptUnit.fetch_component_extension(volume_unit, "shading_environment_system")

			if environment_extension and environment_extension._shading_environment_resource_name == nil then
				target_volume_unit = volume_unit
			end
		end
	end

	if target_volume_unit and data.shading_environment_resource_name then
		local environment_extension = ScriptUnit.fetch_component_extension(target_volume_unit, "shading_environment_system")

		environment_extension:setup_from_component(data.fade_in_distance, data.blend_layer, data.blend_mask, data.shading_environment_resource_name, -1, true)
	end
end

GameModeExpedition._server_teleport_players_and_objects_to_target = function (self, target_unit, relative_unit, transition_level, volume_name)
	local function _new_rotation_and_position(previous_rotation, previous_position)
		local relative_rotation, relative_position = PlayerMovement.calculate_relative_rotation_position(relative_unit, previous_rotation, previous_position)

		return PlayerMovement.calculate_absolute_rotation_position(target_unit, relative_rotation, relative_position)
	end

	local function _teleport_player_companion(player)
		local player_unit = player.player_unit
		local companion_spawner_extension = ScriptUnit.extension(player_unit, "companion_spawner_system")
		local companion_units = companion_spawner_extension and companion_spawner_extension:companion_units()

		if companion_units then
			for i = 1, #companion_units do
				local companion_unit = companion_units[i]

				if companion_unit and ALIVE[companion_unit] then
					local companion_blackboard = BLACKBOARDS[companion_unit]
					local has_teleport_component = companion_blackboard and Blackboard.has_component(companion_blackboard, "teleport")

					if has_teleport_component then
						local destination_position
						local companion_position = Unit.world_position(companion_unit, 1)
						local companion_rotation = Unit.world_rotation(companion_unit, 1)

						if Level.is_point_inside_volume(transition_level, volume_name, companion_position) then
							local _, absolute_position = _new_rotation_and_position(companion_rotation, companion_position)

							destination_position = absolute_position
						else
							destination_position = POSITION_LOOKUP[target_unit] or Unit.world_position(target_unit, 1)
						end

						local teleport_component = Blackboard.write_component(companion_blackboard, "teleport")

						teleport_component.teleport_position:store(destination_position)

						teleport_component.has_teleport_position = true
					end
				end
			end
		end
	end

	local player_manager = Managers.player
	local players = player_manager:players()

	for _, player in pairs(players) do
		local player_unit = player.player_unit

		if player_unit then
			local player_position = Unit.world_position(player_unit, 1)
			local player_rotation = Unit.world_rotation(player_unit, 1)
			local camera_manager = Managers.state.camera

			if camera_manager and player then
				local viewport_name = player.viewport_name
				local camera = camera_manager:has_camera(viewport_name)

				if camera then
					player_rotation = camera_manager:camera_rotation(viewport_name)
				end
			end

			local absolute_rotation, absolute_position = _new_rotation_and_position(player_rotation, player_position)
			local unit_data_extension = ScriptUnit.extension(player_unit, "unit_data_system")
			local character_state_component = unit_data_extension:read_component("character_state")

			if not PlayerUnitStatus.is_hogtied(character_state_component) then
				local teleport_companions = true
				local is_human_controlled = player:is_human_controlled()
				local is_dead = PlayerUnitStatus.is_dead(character_state_component)
				local keep_velocity = true

				if player_position and Level.is_point_inside_volume(transition_level, volume_name, player_position) then
					PlayerMovement.teleport(player, absolute_position, absolute_rotation, keep_velocity)
				elseif not is_human_controlled or is_dead then
					local position = POSITION_LOOKUP[target_unit] or Unit.world_position(target_unit, 1)

					PlayerMovement.teleport(player, position, player_rotation, keep_velocity)
				else
					teleport_companions = false

					local optional_despawn_time = 0
					local optional_attacking_unit
					local death_reason = "outside_of_airlock"

					PlayerDeath.die(player_unit, optional_despawn_time, optional_attacking_unit, death_reason)
				end

				if teleport_companions then
					_teleport_player_companion(player)
				end
			end
		end
	end

	local transition_units = {}

	local function register_transition_unit(unit, reference_type, source_context, optional_transition_tags, optional_cleanup_func, ...)
		local existing_data = transition_units[unit]

		if existing_data and reference_type == "soft" then
			return
		end

		transition_units[unit] = {
			reference_type = reference_type,
			source_context = source_context,
			transition_tags = optional_transition_tags or EMPTY_TAGS,
			optional_cleanup_func = optional_cleanup_func,
			cleanup_params = optional_cleanup_func and {
				...,
			},
		}
	end

	local pickup_system = Managers.state.extension:system("pickup_system")

	pickup_system:get_pickups_for_location_transition(register_transition_unit)

	local locomotion_system = Managers.state.extension:system("locomotion_system")

	locomotion_system:get_deployables_for_location_transition(register_transition_unit)

	for unit, transition_data in pairs(transition_units) do
		if ALIVE[unit] then
			if volume_name and Level.is_point_inside_volume(transition_level, volume_name, POSITION_LOOKUP[unit]) then
				local pickup_position = Unit.world_position(unit, 1)
				local pickup_rotation = Unit.world_rotation(unit, 1)
				local absolute_rotation, absolute_position = _new_rotation_and_position(pickup_rotation, pickup_position)
				local locomotion_extension = ScriptUnit.has_extension(unit, "locomotion_system")

				if locomotion_extension and locomotion_extension.external_move then
					locomotion_extension:external_move(absolute_position, absolute_rotation)
				end

				if transition_data.transition_tags.pickup then
					pickup_system:move_pickup(unit, absolute_position, absolute_rotation)
				end
			elseif transition_data.optional_cleanup_func then
				transition_data.optional_cleanup_func(unpack(transition_data.cleanup_params))
			else
				Managers.state.unit_spawner:mark_for_deletion(unit)
			end
		end
	end
end

GameModeExpedition.event_expedition_airlock_sealed = function (self, hostile_area_unit)
	local world = self:game_world()
	local wwise_world = Wwise.wwise_world(world)
	local stop_event = "wwise/events/minions/stop_all_enemy_sfx"

	WwiseWorld.trigger_resource_event(wwise_world, stop_event)

	if not self._is_server then
		return
	end

	local generation_handler = self._generation_handler
	local current_section = generation_handler:current_section()
	local current_section_index = generation_handler:get_current_section_index()
	local transition_level = current_section.connector_exit_level

	if transition_level then
		local level_index = Managers.state.unit_spawner:index_by_level(transition_level)

		if level_index then
			self._navigation_handler:exit_level_removed(level_index)
		end
	end

	if not self:_is_any_human_controlled_player_in_exit_airlock() then
		if not current_section.extraction_level then
			Managers.state.game_mode:fail_game_mode("exit_door_closed")
		else
			for unit, _ in pairs(self._transition_activator_units) do
				Unit.flow_event(unit, "lua_reactivate_extract_event")
			end
		end

		return
	end

	local timer_handler = self._timer_handler

	timer_handler:location_finished(current_section_index)
	timer_handler:set_active(false)
	self._navigation_handler:set_active(false)
	self:clean_up_current_level_hazards()
	self:_set_pacing(false)

	if not hostile_area_unit then
		return
	end

	self._hostile_area_unit = hostile_area_unit

	self:_disable_enemies_outside(hostile_area_unit)

	if not transition_level then
		return
	end

	local volume_name = "transition_area"

	if not Level.has_volume(transition_level, volume_name) then
		return
	end

	local optional_despawn_time = 0
	local optional_attacking_unit
	local death_reason = "outside_of_airlock"
	local player_manager = Managers.player
	local players = player_manager:players()

	for _, player in pairs(players) do
		local player_unit = player.player_unit

		if player_unit and player:is_human_controlled() then
			local player_position = Unit.world_position(player_unit, 1)
			local unit_data_extension = ScriptUnit.extension(player_unit, "unit_data_system")
			local character_state_component = unit_data_extension:read_component("character_state")

			if not PlayerUnitStatus.is_hogtied(character_state_component) and (not player_position or not Level.is_point_inside_volume(transition_level, volume_name, player_position)) then
				PlayerDeath.die(player_unit, optional_despawn_time, optional_attacking_unit, death_reason)
			end
		end
	end
end

GameModeExpedition.event_expedition_airlock_closed = function (self)
	local hostile_area_unit = self._hostile_area_unit

	if not hostile_area_unit then
		return
	end

	Unit.flow_event(hostile_area_unit, "enable")

	self._hostile_area_unit = nil
end

GameModeExpedition.event_expedition_resumed = function (self)
	if not self._is_server then
		return
	end

	self:_make_players_targetable()

	local mutator_manager = Managers.state.mutator
	local currently_active_mutators = mutator_manager:all_activated_mutators()

	for key, data in pairs(currently_active_mutators) do
		if data:reset() then
			data:reset()
		end
	end

	self._timer_handler:set_active(true)
	self._navigation_handler:set_active(true)
end

GameModeExpedition._is_any_human_controlled_player_in_exit_airlock = function (self)
	local current_section = self._generation_handler:current_section()
	local transition_level = current_section.connector_exit_level

	if not Level.has_volume(transition_level, "transition_area") then
		return false
	end

	local player_manager = Managers.player
	local players = player_manager:players()

	for _, player in pairs(players) do
		local player_unit = player.player_unit

		if player_unit and player:is_human_controlled() then
			local player_position = Unit.world_position(player_unit, 1)

			if Level.is_point_inside_volume(transition_level, "transition_area", player_position) then
				return true
			end
		end
	end
end

GameModeExpedition.event_level_start_extraction = function (self)
	local section = self._generation_handler:current_section()
	local extraction_level = section.extraction_level

	Level.trigger_event(extraction_level, "event_level_start_extraction")
end

GameModeExpedition._disable_enemies_outside = function (self, unit)
	local perception_system = Managers.state.extension:system("perception_system")
	local navigation_system = Managers.state.extension:system("navigation_system")
	local behavior_system = Managers.state.extension:system("behavior_system")
	local side_system = Managers.state.extension:system("side_system")
	local side_name = side_system:get_default_player_side_name()
	local side = side_system:get_side_from_name(side_name)
	local enemy_minions = side:alive_units_by_tag("enemy", "minion")
	local num_enemy_minions = enemy_minions.size
	local unit_to_navigation_extension_map = navigation_system:unit_to_extension_map()
	local unit_to_behavior_extension_map = behavior_system:unit_to_extension_map()
	local minions_to_despawn = self._minion_despawn_queue

	for i = 1, num_enemy_minions do
		local minion_unit = enemy_minions[i]

		if ALIVE[minion_unit] then
			local enemy_position = Unit.world_position(minion_unit, 1)

			if not Unit.is_point_inside_volume(unit, "c_volume", enemy_position) then
				local navigation_extension = unit_to_navigation_extension_map[minion_unit]

				unit_to_behavior_extension_map[minion_unit]:set_brain_enabled(false)
				perception_system:disable_update_function(minion_unit, "update")
				navigation_extension:stop()
				navigation_extension:set_enabled(false)

				minions_to_despawn[#minions_to_despawn + 1] = minion_unit
			end
		end
	end
end

GameModeExpedition._make_players_untargetable = function (self)
	local unit_untargetable_id = self._unit_untargetable_id
	local perception_system = Managers.state.extension:system("perception_system")
	local side_system = Managers.state.extension:system("side_system")
	local side_name = side_system:get_default_player_side_name()
	local side = side_system:get_side_from_name(side_name)
	local valid_player_units = side.valid_player_units

	for i = 1, #valid_player_units do
		local player_unit = valid_player_units[i]

		unit_untargetable_id[player_unit] = perception_system:set_untargetable(self, player_unit)
	end

	Managers.event:register(self, "player_unit_spawned", "_on_player_unit_spawned")
end

GameModeExpedition._make_players_targetable = function (self)
	local perception_system = Managers.state.extension:system("perception_system")
	local unit_untargetable_id = self._unit_untargetable_id

	for unit, id in pairs(unit_untargetable_id) do
		if ALIVE[unit] then
			perception_system:set_targetable(unit, id)
		end

		unit_untargetable_id[unit] = nil
	end

	Managers.event:unregister(self, "player_unit_spawned")
end

GameModeExpedition._on_player_unit_spawned = function (self, player)
	local player_unit = player.player_unit

	self._unit_untargetable_id[player_unit] = Managers.state.extension:system("perception_system"):set_untargetable(self, player_unit)
end

GameModeExpedition.expedition_block_player_respawn = function (self)
	local respawn_beacon_system = Managers.state.extension:system("respawn_beacon_system")
	local section = self._generation_handler:current_section()
	local safe_zone_respawn_beacons = section.safe_zone_respawn_beacons

	if not safe_zone_respawn_beacons then
		return
	end

	respawn_beacon_system:set_block_spawning(true)
end

GameModeExpedition.set_use_safe_zone_respawn_beacons = function (self, active)
	local respawn_beacon_system = Managers.state.extension:system("respawn_beacon_system")
	local beacon_unit

	if active then
		local section = self._generation_handler:current_section()
		local safe_zone_respawn_beacons = section.safe_zone_respawn_beacons

		if not safe_zone_respawn_beacons then
			return
		end

		for unit, extension in pairs(safe_zone_respawn_beacons) do
			beacon_unit = unit
		end

		self._loot_handler:server_clear_rescue()
	end

	respawn_beacon_system:set_block_spawning(false)
	respawn_beacon_system:set_use_safe_zone(active, beacon_unit)
end

GameModeExpedition.event_start_location_safe_zone_door_defence_sequence = function (self, level, location_unit)
	local generation_handler = self._generation_handler
	local position = location_unit and Unit.world_position(location_unit, 1) or Vector3(0, 0, 0)
	local auto_event_context = {
		intial_cooldown_multiplier_value = "safe_room",
		worldposition = position,
		node_id = math.uuid(),
	}
	local auto_event_id = Managers.state.pacing:request_auto_event(auto_event_context)

	Managers.state.pacing:add_heat_from_event("escape_event", nil, "safe_room_event")

	self._active_defence_auto_event_id = auto_event_id

	Vo.set_story_ticker(false)
	Vo.set_npc_faction_memory("expeditions_opportunity_start_first_a", 0)

	if generation_handler:get_current_section_index() == #generation_handler:get_expedition() - 1 then
		Managers.event:trigger("event_disable_backfill")
	end

	self:expedition_block_player_respawn()
end

GameModeExpedition.event_end_location_safe_zone_door_defence_sequence = function (self)
	local auto_event_id = self._active_defence_auto_event_id

	if auto_event_id then
		Managers.state.pacing:request_auto_event_end(auto_event_id)
	end

	local section = self._generation_handler:current_section()

	if section.connector_exit_level then
		Level.trigger_event(section.connector_exit_level, "event_allow_players_leave_location")
		Unit.flow_event(section.connector_exit_unit, "lua_players_can_enter_airlock")
	end
end

GameModeExpedition.event_players_left_arrival_level = function (self)
	local expedition = self._generation_handler:get_expedition()

	for _, section in ipairs(expedition) do
		local levels_data = section.levels_data

		for _, level_data in ipairs(levels_data) do
			local level = level_data.level

			if level then
				Level.trigger_event(level, "event_trigger_arrival_leave")
			end
		end
	end

	Managers.event:unregister(self, "event_players_left_arrival_level")
end

GameModeExpedition.expedition_transition_activator_started = function (self, started_unit)
	for unit, _ in pairs(self._transition_activator_units) do
		if unit ~= started_unit then
			Unit.flow_event(unit, "lua_disable_transition_activator")
		end
	end
end

GameModeExpedition.expedition_disable_transition_activators = function (self)
	for unit, _ in pairs(self._transition_activator_units) do
		Unit.flow_event(unit, "lua_disable_transition_activator")
	end
end

GameModeExpedition.expedition_enable_active_transition_activators = function (self)
	for unit, _ in pairs(self._transition_activator_units) do
		Unit.flow_event(unit, "expedition_enable_active_transition_activators")
	end
end

GameModeExpedition.expedition_register_transition_activator = function (self, unit)
	self._transition_activator_units[unit] = true
end

GameModeExpedition.expedition_unregister_transition_activator = function (self, unit)
	self._transition_activator_units[unit] = nil
end

GameModeExpedition._loot_in_extraction_zone = function (self, volume_unit)
	local current_section = self._generation_handler:current_section()
	local extraction_level = current_section.extraction_level
	local level_volume_name = "extraction_zone"

	if not Level.has_volume(extraction_level, level_volume_name) then
		level_volume_name = nil
	end

	local extension_manager = Managers.state.extension
	local pickup_system = extension_manager:system("pickup_system")
	local dropped_pickups = pickup_system:dropped_pickups()
	local loot_handler = self._loot_handler
	local total_dropped_loot = 0

	for unit, _ in pairs(dropped_pickups) do
		if Unit.alive(unit) then
			local unit_position = Unit.world_position(unit, 1)
			local in_zone = Unit.is_point_inside_volume(volume_unit, "c_extraction_zone", unit_position)
			local in_level_zone

			if level_volume_name then
				in_level_zone = Level.is_point_inside_volume(extraction_level, level_volume_name, unit_position)
			end

			if in_zone or in_level_zone then
				local pickup_name = Unit.get_data(unit, "pickup_type")
				local pickup_settings = Pickups.by_name[pickup_name]
				local loot_data = pickup_settings and pickup_settings.loot_data

				if loot_data then
					local is_expedition_loot = loot_data.is_expedition_loot

					if is_expedition_loot then
						local loot_type = loot_data.type
						local loot_tier = loot_data.tier
						local type_settings = loot_handler:loot_type_settings(loot_type)
						local amount = type_settings.values_per_tier[loot_tier]

						total_dropped_loot = total_dropped_loot + amount

						if loot_type == "heavy" then
							Managers.stats:record_team("hook_loot_team_luggable_delivered")
						end
					end
				end
			end
		end
	end

	return total_dropped_loot
end

GameModeExpedition._players_in_extraction_zone = function (self, volume_unit)
	local current_section = self._generation_handler:current_section()
	local extraction_level = current_section.extraction_level
	local level_volume_name = "extraction_zone"

	if not Level.has_volume(extraction_level, level_volume_name) then
		level_volume_name = nil
	end

	local valkyrie_position = Unit.world_position(volume_unit, 1)
	local players_in_zone = 0
	local players_in_extraction_zone = {}
	local missing_player_units = 0
	local players_outside_extraction_zone = {}
	local player_manager = Managers.player
	local players = player_manager:players()

	for _, player in pairs(players) do
		if player:is_human_controlled() then
			local player_unit = player.player_unit

			if player_unit and Unit.alive(player_unit) then
				local player_position = Unit.world_position(player_unit, 1)
				local in_zone = Unit.is_point_inside_volume(volume_unit, "c_extraction_zone", player_position)
				local in_level_zone

				if level_volume_name then
					in_level_zone = Level.is_point_inside_volume(extraction_level, level_volume_name, player_position)
				end

				local close_to_valk = math.abs(player_position.x - valkyrie_position.x) < 2 and math.abs(player_position.y - valkyrie_position.y) < 2

				if in_zone or in_level_zone or close_to_valk then
					if not in_zone then
						local exception_message = string.format("[GameModeExpedition] Player in the extraction Valkyrie without being in the zone. Within position: %s, In level zone: %s, player pos: %s, valkyrie pos: %s, level: %s", close_to_valk, in_level_zone, Vector3.compact_string(player_position), Vector3.compact_string(valkyrie_position), Level.name(extraction_level))

						Log.exception("GameModeExpedition", exception_message)
					end

					players_in_zone = players_in_zone + 1
					players_in_extraction_zone[player] = true
				else
					players_outside_extraction_zone[player] = true
				end
			else
				missing_player_units = missing_player_units + 1
			end
		end
	end

	local any_player_in_extraction_zone = players_in_zone > 0

	if not any_player_in_extraction_zone then
		local has_volume = Unit.has_volume(volume_unit, "c_extraction_zone")

		Log.info("GameModeExpedition", "No players in extraction zone, valkyrie position: %s, has volume: %s, %s players without unit", valkyrie_position, has_volume, missing_player_units)

		for player, _ in pairs(players_outside_extraction_zone) do
			local player_position = Unit.world_position(player.player_unit, 1)
			local distance_to_volume = Unit.distance_to_volume(volume_unit, "c_extraction_zone", player_position, true)

			Log.info("GameModeExpedition", "Player position: %s, distance to volume: %s", player_position, distance_to_volume)
		end
	end

	return any_player_in_extraction_zone, players_in_extraction_zone
end

GameModeExpedition.player_extraction_loot_bonus_multiplier = function (self, num_players)
	local player_extraction_bonus_multiplier = self._expedition_template.player_extraction_bonus_multiplier

	num_players = math.clamp(num_players, 1, #player_extraction_bonus_multiplier)

	return player_extraction_bonus_multiplier[num_players]
end

GameModeExpedition.event_expedition_grant_buff = function (self, identifier, interactor_unit)
	return
end

GameModeExpedition.set_pacing_time = function (self)
	self._pacing_start_time = Managers.time:time("gameplay")
end

GameModeExpedition.pacing_update = function (self, dt, t)
	if not self._is_server or not self._pacing_start_time then
		return 0
	end

	local rates = self._pacing_rates
	local progress = self:_calculate_passive_progress(rates)

	return dt * progress
end

GameModeExpedition._calculate_passive_progress = function (self, rates)
	local time_elapsed = Managers.time:time("gameplay") - self._pacing_start_time
	local current_section_index = self._generation_handler:get_current_section_index()
	local location_progress = (current_section_index - 1) * rates.per_location
	local time_progress = time_elapsed * rates.per_second

	return (1 + location_progress + time_progress) * rates.base_rate
end

GameModeExpedition.complete = function (self, reason)
	_log("[complete] completed, reason: %s", reason or "none")

	self._completed = true
	self._end_reason = reason
end

GameModeExpedition.fail = function (self, reason)
	_log("[fail] failed, reason: %s", reason or "none")

	self._failed = true
	self._end_reason = reason
end

GameModeExpedition.on_player_unit_spawn = function (self, player, unit, is_respawn)
	GameModeExpedition.super.on_player_unit_spawn(self, player)

	if self._is_server then
		Managers.event:trigger("mission_buffs_event_player_spawned", player, is_respawn, unit)
		self:_set_ready_time_to_spawn(player, nil)

		if is_respawn then
			self:_apply_respawn_penalties(player)
		elseif self._settings.persistent_player_data_settings then
			self:_apply_persistent_player_data(player)
		end

		if not is_respawn then
			local buff_extension = ScriptUnit.has_extension(player.player_unit, "buff_system")

			if buff_extension then
				local t = Managers.time:time("gameplay")

				buff_extension:add_internally_controlled_buff("player_spawn_grace", t)
			end
		end

		if not player:is_human_controlled() then
			local bot_config_identifier = BotSpawning.get_bot_config_identifier()

			if bot_config_identifier == "medium" or bot_config_identifier == "high" then
				local t = Managers.time:time("gameplay")
				local buff_extension = ScriptUnit.extension(player.player_unit, "buff_system")

				buff_extension:add_internally_controlled_buff("bot_" .. bot_config_identifier .. "_buff", t)
			end
		end

		local mission_objective_system = Managers.state.extension:system("mission_objective_system")

		if mission_objective_system then
			mission_objective_system:on_player_unit_spawn(player, unit, is_respawn)
		end
	end
end

GameModeExpedition.on_player_unit_despawn = function (self, player)
	local respawn_settings = self._settings.respawn
	local has_timer = Managers.time:has_timer("gameplay")

	if self._is_server and respawn_settings and has_timer then
		local time = respawn_settings.respawn_time or DEFAULT_RESPAWN_TIME
		local current_time = Managers.time:time("gameplay")
		local time_until_respawn = current_time + time

		self:_set_ready_time_to_spawn(player, time_until_respawn)
	end

	if self._is_server and self._settings.persistent_player_data_settings then
		self:_store_persistent_player_data(player)
	end
end

local function _player_account_id(player)
	local account_id = player:account_id()

	if account_id and account_id ~= PlayerManager.NO_ACCOUNT_ID then
		return account_id
	end
end

GameModeExpedition._store_persistent_player_data = function (self, player)
	if not player:unit_is_alive() then
		return
	end

	local unit = player.player_unit
	local health_extension = ScriptUnit.extension(unit, "health_system")
	local damage_percent, permanent_damage_percent = health_extension:persistent_data()
	local unit_data_extension = ScriptUnit.extension(unit, "unit_data_system")
	local character_state_component = unit_data_extension:read_component("character_state")
	local character_state_name = character_state_component.state_name
	local visual_loadout_extension = ScriptUnit.extension(unit, "visual_loadout_system")
	local weapon_slot_configuration = visual_loadout_extension:slot_configuration_by_type("weapon")
	local weapon_slot_data = {}

	for slot_name, config in pairs(weapon_slot_configuration) do
		local inventory_slot_component = unit_data_extension:read_component(slot_name)
		local max_ammo_reserve = inventory_slot_component.max_ammunition_reserve
		local max_ammo_clip = Ammo.max_ammo_in_clips(inventory_slot_component)
		local data = {}

		if max_ammo_reserve > 0 then
			data.ammo_reserve_percent = inventory_slot_component.current_ammunition_reserve / max_ammo_reserve
		end

		if max_ammo_clip > 0 then
			data.ammo_clip_percent = Ammo.current_ammo_in_clips(inventory_slot_component) / max_ammo_clip
		end

		weapon_slot_data[slot_name] = data
	end

	local ability_extension = ScriptUnit.extension(unit, "ability_system")
	local equipped_abilities = ability_extension:equipped_abilities()
	local grenade_ability = equipped_abilities.grenade_ability
	local uses_ability_charges = ability_extension:uses_ability_charges("grenade_ability")
	local grenades_percent = 1

	if grenade_ability and not grenade_ability.exclude_from_persistant_player_data and uses_ability_charges then
		local num_grenades = ability_extension:remaining_ability_charges("grenade_ability")
		local max_grenades = ability_extension:max_ability_charges("grenade_ability")

		if max_grenades > 0 then
			grenades_percent = num_grenades / max_grenades
		else
			grenades_percent = 1
		end
	end

	local data = {
		damage_percent = damage_percent,
		permanent_damage_percent = permanent_damage_percent,
		character_state_name = character_state_name,
		weapon_slot_data = weapon_slot_data,
		grenades_percent = grenades_percent,
	}

	if player:is_human_controlled() then
		local account_id = _player_account_id(player)

		if account_id then
			self._persistent_data_humans[account_id] = data
		end
	else
		self._persistent_data_bots[#self._persistent_data_bots + 1] = data
	end
end

GameModeExpedition._apply_persistent_player_data = function (self, player)
	if not player:unit_is_alive() or not player:is_human_controlled() then
		return
	end

	local account_id = _player_account_id(player)

	if account_id then
		local human_data = self._persistent_data_humans
		local bot_data = self._persistent_data_bots
		local selected_data = human_data[account_id]

		if selected_data then
			human_data[account_id] = nil

			local settings = self._settings.persistent_player_data_settings

			selected_data.damage_percent = math.min(selected_data.damage_percent, settings.max_damage_percent_from_self)
			selected_data.permanent_damage_percent = math.min(selected_data.permanent_damage_percent, settings.max_permanent_damage_percent_from_self)

			Log.info("GameModeExpedition", "Player %s inherited persistent data from previous self: %s", account_id, table.tostring(selected_data, 3))
		elseif #bot_data > 0 then
			selected_data = table.remove(bot_data, #bot_data)

			local settings = self._settings.persistent_player_data_settings

			selected_data.damage_percent = math.min(selected_data.damage_percent, settings.max_damage_percent_from_bot)
			selected_data.permanent_damage_percent = math.min(selected_data.permanent_damage_percent, settings.max_permanent_damage_percent_from_bot)

			Log.info("GameModeExpedition", "Player %s inherited persistent data from previous bot: %s", account_id, table.tostring(selected_data, 3))
		end

		local player_unit = player.player_unit

		if selected_data then
			local health_extension = ScriptUnit.extension(player_unit, "health_system")

			health_extension:apply_persistent_data(selected_data.damage_percent, selected_data.permanent_damage_percent)

			local unit_data_extension = ScriptUnit.extension(player_unit, "unit_data_system")

			for slot_name, data in pairs(selected_data.weapon_slot_data) do
				local inventory_slot_component = unit_data_extension:write_component(slot_name)
				local max_ammo_reserve = inventory_slot_component.max_ammunition_reserve
				local max_ammo_clip = Ammo.max_ammo_in_clips(inventory_slot_component)

				if max_ammo_reserve > 0 and data.ammo_reserve_percent then
					inventory_slot_component.current_ammunition_reserve = math.round(max_ammo_reserve * data.ammo_reserve_percent)
				end

				if max_ammo_clip > 0 and data.ammo_clip_percent then
					Ammo.set_current_ammo_in_clips(inventory_slot_component, math.round(max_ammo_clip * data.ammo_clip_percent))
				end
			end

			if selected_data.grenades_percent then
				local ability_extension = ScriptUnit.extension(player_unit, "ability_system")
				local equipped_abilities = ability_extension:equipped_abilities()
				local grenade_ability = equipped_abilities.grenade_ability
				local uses_ability_charges = ability_extension:uses_ability_charges("grenade_ability")

				if grenade_ability and not grenade_ability.exclude_from_persistant_player_data and uses_ability_charges then
					local max_grenades = ability_extension:max_ability_charges("grenade_ability")
					local num_grenades = math.round(selected_data.grenades_percent * max_grenades)

					ability_extension:set_ability_charges("grenade_ability", num_grenades)
				end
			end
		else
			local settings = self._settings.spawn
			local ammo_percentage = settings.ammo_percentage or 1
			local health_percentage = settings.health_percentage or 0
			local grenade_percentage = settings.grenade_percentage or 1
			local weapon_extension = ScriptUnit.has_extension(player_unit, "weapon_system")
			local health_extension = ScriptUnit.has_extension(player_unit, "health_system")
			local ability_extension = ScriptUnit.has_extension(player_unit, "ability_system")

			if weapon_extension then
				weapon_extension:on_player_unit_spawn(ammo_percentage)
			end

			if health_extension then
				health_extension:on_player_unit_spawn(health_percentage)
			end

			if ability_extension then
				ability_extension:on_player_unit_spawn(grenade_percentage)
			end
		end
	end
end

GameModeExpedition.should_spawn_dead = function (self, player)
	if player:is_human_controlled() then
		local account_id = _player_account_id(player)
		local my_data = account_id and self._persistent_data_humans[account_id]

		if my_data then
			local state_name = my_data.character_state_name
			local respawn_dead_states = self._settings.persistent_player_data_settings.respawn_dead_from_character_states

			return table.contains(respawn_dead_states, state_name)
		end
	end

	return false
end

GameModeExpedition.player_time_until_spawn = function (self, player)
	local unique_id = player:unique_id()

	return self._players_respawn_time[unique_id]
end

GameModeExpedition._apply_respawn_penalties = function (self, player)
	local respawn_settings = self._settings.respawn
	local player_unit = player.player_unit

	if respawn_settings and player_unit then
		local ammo_percentage = respawn_settings.ammo_percentage
		local health_percentage = respawn_settings.health_percentage
		local grenade_percentage = respawn_settings.grenade_percentage
		local weapon_extension = ScriptUnit.extension(player_unit, "weapon_system")
		local health_extension = ScriptUnit.extension(player_unit, "health_system")
		local ability_extension = ScriptUnit.extension(player_unit, "ability_system")

		weapon_extension:on_player_unit_respawn(ammo_percentage)
		health_extension:on_player_unit_respawn(health_percentage)
		ability_extension:on_player_unit_respawn(grenade_percentage)
	end
end

GameModeExpedition.can_spawn_player = function (self, player)
	local is_dead = not player:unit_is_alive()
	local time_ready = self:player_time_until_spawn(player) or 0
	local current_time = Managers.time:time("gameplay")
	local can_spawn = is_dead and time_ready < current_time

	return can_spawn
end

GameModeExpedition._set_ready_time_to_spawn = function (self, player, time)
	local unique_id = player:unique_id()

	self._players_respawn_time[unique_id] = time

	if self._is_server then
		local peer_id = player:peer_id()
		local local_player_id = player:local_player_id()

		time = time or 0

		Managers.state.game_session:send_rpc_clients("rpc_set_player_respawn_time", peer_id, local_player_id, time)
	end
end

GameModeExpedition.event_register_danger_zone = function (self, unit, position, proximity_distance)
	local game_session_manager = Managers.state.game_session
	local is_level_unit, unit_id = Managers.state.unit_spawner:game_object_id_or_level_index(unit)

	game_session_manager:send_rpc_clients("rpc_register_expedition_danger_zone", unit_id, is_level_unit, position, proximity_distance)
	self:rpc_register_expedition_danger_zone(nil, unit_id, is_level_unit, position, proximity_distance)
end

GameModeExpedition.event_unregister_danger_zone = function (self, unit)
	local game_session_manager = Managers.state.game_session
	local is_level_unit, unit_id = Managers.state.unit_spawner:game_object_id_or_level_index(unit)

	game_session_manager:send_rpc_clients("rpc_unregister_expedition_danger_zone", unit_id, is_level_unit)
	self:rpc_unregister_expedition_danger_zone(nil, unit_id, is_level_unit)
end

GameModeExpedition.rpc_set_player_respawn_time = function (self, channel_id, peer_id, local_player_id, time)
	local player_manager = Managers.player
	local player = player_manager:player(peer_id, local_player_id)

	if player then
		if time == 0 then
			self:_set_ready_time_to_spawn(player, nil)
		else
			self:_set_ready_time_to_spawn(player, time)
		end
	end
end

GameModeExpedition.get_real_current_level_name = function (self)
	return self._real_current_level_name
end

implements(GameModeExpedition, GameModeBase.INTERFACE)

return GameModeExpedition
