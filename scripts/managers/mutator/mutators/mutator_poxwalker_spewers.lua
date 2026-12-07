-- chunkname: @scripts/managers/mutator/mutators/mutator_poxwalker_spewers.lua

require("scripts/managers/mutator/mutators/mutator_base")

local Breed = require("scripts/utilities/breed")
local ChaosPoxwalkerSpewerSettings = require("scripts/settings/specials/chaos_poxwalker_spewer_settings")
local SpewerHordeSpawner = require("scripts/utilities/spewer_horde_spawner")
local MutatorPoxwalkerSpewers = class("MutatorPoxwalkerSpewers", "MutatorBase")
local SPAWN_STINGER_SFX = ChaosPoxwalkerSpewerSettings.sfx.spawn_stinger_event
local DEFAULTS = {
	batch_window = 0.4,
	event_mob_size = 16,
	fallback_max_distance = 15,
	fallback_min_distance = 8,
	global_add_cap = 20,
	horde_ahead_max_distance = 45,
	horde_ahead_min_distance = 10,
	horde_ahead_offset = 20,
	hunt_buff = "poxwalker_spewer_hunted",
	initial_spawn_delay = 15,
	max_active_spewers = 3,
	max_nearby_hunt = 30,
	max_redirect = 15,
	nearby_hunt_radius = 15,
	occluded_max_distance = 15,
	occluded_min_distance = 1,
	occluded_offset_range = 3,
	redirect_at_cap = true,
	safe_zone_exit_spawn_delay = 15,
	spawns_per_frame = 4,
	spewer_breed_name = "chaos_poxwalker_spewer",
	spewer_cap_cooldown = 30,
	spewer_spawn_interval = 8,
	spewer_spawn_main_path_offset = 12,
	spewer_spawn_min_distance = 5,
	spewer_spawn_pause_after_puke = 30,
	spewer_spawn_retry_interval = 3,
	victim_wave_cooldown = 10,
	breed_name = {
		"chaos_mutated_poxwalker",
		"chaos_lesser_mutated_poxwalker",
		"chaos_poxwalker",
	},
}

MutatorPoxwalkerSpewers.init = function (self, is_server, network_event_delegate, mutator_template, nav_world, world, level_seed)
	MutatorPoxwalkerSpewers.super.init(self, is_server, network_event_delegate, mutator_template, nav_world, world, level_seed)

	self._is_active = true

	local config = {}
	local template_config = mutator_template.spewer_config or {}

	for key, default_value in pairs(DEFAULTS) do
		local override = template_config[key]

		config[key] = override == nil and default_value or override
	end

	self._config = config

	local hunt_breed_lookup = {}

	for i = 1, #config.breed_name do
		hunt_breed_lookup[config.breed_name[i]] = true
	end

	self._hunt_breed_lookup = hunt_breed_lookup
	self._nav_world = nav_world

	local level_world = Managers.world:world("level_world")

	self._world = level_world
	self._physics_world = World.physics_world(level_world)
	self._puke_batches = {}
	self._victim_cooldowns = {}
	self._active_adds = {}
	self._active_add_count = 0
	self._spawn_queue = {}
	self._active_spewers = {}
	self._active_spewer_count = 0
	self._next_spewer_spawn_t = nil
	self._spewer_cap_reached = false
	self._spewer_spawn_paused_until = 0
end

MutatorPoxwalkerSpewers.report_puke = function (self, pukee_unit, spewer_unit, t)
	if not self._is_server or not self._is_active then
		return
	end

	if not ALIVE[pukee_unit] then
		return
	end

	self._spewer_spawn_paused_until = t + self._config.spewer_spawn_pause_after_puke

	local cooldown_expiry = self._victim_cooldowns[pukee_unit]

	if cooldown_expiry and t < cooldown_expiry then
		return
	end

	local batch_key = ALIVE[spewer_unit] and spewer_unit or pukee_unit
	local batch = self._puke_batches[batch_key]

	if not batch then
		local spewer_position = ALIVE[spewer_unit] and POSITION_LOOKUP[spewer_unit]

		batch = {
			victims = {},
			flush_t = t + self._config.batch_window,
			spewer_position = spewer_position and Vector3Box(spewer_position),
		}
		self._puke_batches[batch_key] = batch
	end

	batch.victims[pukee_unit] = true
end

MutatorPoxwalkerSpewers.update = function (self, dt, t)
	if not self._is_server then
		return
	end

	self:_prune_active_adds()
	self:_prune_active_spewers()
	self:_update_spewer_spawning(t)

	for batch_key, batch in pairs(self._puke_batches) do
		if t >= batch.flush_t then
			self:_flush_batch(batch, t)

			self._puke_batches[batch_key] = nil
		end
	end

	self:_drain_spawn_queue(t)
end

MutatorPoxwalkerSpewers._on_minion_unit_spawned = function (self, unit)
	MutatorPoxwalkerSpewers.super._on_minion_unit_spawned(self, unit)

	if not self._is_server then
		return
	end

	local breed = Breed.unit_breed_or_nil(unit)

	if breed and breed.name == self._config.spewer_breed_name and not self._active_spewers[unit] then
		self._active_spewers[unit] = true
		self._active_spewer_count = self._active_spewer_count + 1
	end
end

local function _prune_dead_units(units)
	local count = 0

	for unit, _ in pairs(units) do
		if HEALTH_ALIVE[unit] then
			count = count + 1
		else
			units[unit] = nil
		end
	end

	return count
end

local function _players_in_safe_zone()
	local pacing_manager = Managers.state.pacing

	return pacing_manager and pacing_manager:get_in_safe_zone()
end

MutatorPoxwalkerSpewers._prune_active_spewers = function (self)
	self._active_spewer_count = _prune_dead_units(self._active_spewers)
end

MutatorPoxwalkerSpewers._update_spewer_spawning = function (self, t)
	local config = self._config

	if not self._next_spewer_spawn_t then
		self._next_spewer_spawn_t = t + config.initial_spawn_delay

		return
	end

	local is_capped = self._active_spewer_count >= config.max_active_spewers

	if is_capped then
		self._spewer_cap_reached = true

		return
	elseif self._spewer_cap_reached then
		self._spewer_cap_reached = false
		self._next_spewer_spawn_t = math.max(self._next_spewer_spawn_t, t + config.spewer_cap_cooldown)
	end

	if _players_in_safe_zone() then
		self._next_spewer_spawn_t = math.max(self._next_spewer_spawn_t, t + config.safe_zone_exit_spawn_delay)

		return
	end

	if t < self._spewer_spawn_paused_until or t < self._next_spewer_spawn_t then
		return
	end

	local spawned = self:_try_spawn_spewer(t)

	self._next_spewer_spawn_t = t + (spawned and config.spewer_spawn_interval or config.spewer_spawn_retry_interval)
end

MutatorPoxwalkerSpewers._try_spawn_spewer = function (self, t)
	local main_path_manager = Managers.state.main_path

	if not main_path_manager then
		return false
	end

	local config = self._config
	local nav_world = self._nav_world
	local side_system = Managers.state.extension:system("side_system")
	local minion_side = side_system:get_side_from_name("villains")
	local heroes_side = side_system:get_side_from_name("heroes")
	local nav_spawn_points = main_path_manager:nav_spawn_points()
	local spawn_position, target_unit = SpewerHordeSpawner.find_main_path_ahead_position(nav_world, nav_spawn_points, minion_side, heroes_side, config.spewer_spawn_main_path_offset, config.spewer_spawn_min_distance)

	if not spawn_position then
		return false
	end

	local unit = SpewerHordeSpawner.spawn_hunting_minion(config.spewer_breed_name, spawn_position, target_unit, nil, t)

	if not unit then
		return false
	end

	local fx_system = Managers.state.extension:system("fx_system")

	fx_system:trigger_wwise_event(SPAWN_STINGER_SFX, spawn_position)

	return true
end

MutatorPoxwalkerSpewers._prune_active_adds = function (self)
	self._active_add_count = _prune_dead_units(self._active_adds)
end

local TEMP_NEARBY_MINIONS = {}
local TEMP_HUNT_VICTIM_BY_UNIT = {}
local TEMP_HUNT_DISTANCE_SQ_BY_UNIT = {}
local TEMP_HUNT_ORDER = {}

local function _sort_by_hunt_distance(unit_a, unit_b)
	return TEMP_HUNT_DISTANCE_SQ_BY_UNIT[unit_a] < TEMP_HUNT_DISTANCE_SQ_BY_UNIT[unit_b]
end

MutatorPoxwalkerSpewers._hunt_nearby = function (self, victims, num_victims, minion_side, hunted_units, t)
	local config = self._config
	local radius = config.nearby_hunt_radius
	local hunt_breed_lookup = self._hunt_breed_lookup
	local victim_by_unit, distance_sq_by_unit = TEMP_HUNT_VICTIM_BY_UNIT, TEMP_HUNT_DISTANCE_SQ_BY_UNIT

	for i = 1, num_victims do
		local victim_unit = victims[i]
		local victim_position = POSITION_LOOKUP[victim_unit]
		local num_nearby = SpewerHordeSpawner.find_nearby_minions(minion_side, victim_position, radius, hunt_breed_lookup, TEMP_NEARBY_MINIONS)

		for j = 1, num_nearby do
			local minion_unit = TEMP_NEARBY_MINIONS[j]
			local distance_sq = Vector3.distance_squared(POSITION_LOOKUP[minion_unit], victim_position)
			local closest_distance_sq = distance_sq_by_unit[minion_unit]

			if not closest_distance_sq or distance_sq < closest_distance_sq then
				victim_by_unit[minion_unit] = victim_unit
				distance_sq_by_unit[minion_unit] = distance_sq
			end
		end

		table.clear(TEMP_NEARBY_MINIONS)
	end

	local order = TEMP_HUNT_ORDER
	local num_candidates = 0

	for minion_unit, _ in pairs(victim_by_unit) do
		num_candidates = num_candidates + 1
		order[num_candidates] = minion_unit
	end

	table.sort(order, _sort_by_hunt_distance)

	local hunt_buff = config.hunt_buff
	local num_to_hunt = math.min(num_candidates, config.max_nearby_hunt)

	for i = 1, num_to_hunt do
		local minion_unit = order[i]

		if SpewerHordeSpawner.redirect_minion(minion_unit, victim_by_unit[minion_unit], hunt_buff, t) then
			hunted_units[minion_unit] = true
		end
	end

	table.clear(order)
	table.clear(victim_by_unit)
	table.clear(distance_sq_by_unit)
end

local TEMP_VICTIMS = {}
local TEMP_HUNTED_UNITS = {}
local TEMP_AHEAD_POSITIONS_BY_VICTIM = {}

MutatorPoxwalkerSpewers._flush_batch = function (self, batch, t)
	local config = self._config
	local victims = TEMP_VICTIMS

	table.clear(victims)

	local num_victims = 0

	for player_unit, _ in pairs(batch.victims) do
		if ALIVE[player_unit] then
			num_victims = num_victims + 1
			victims[num_victims] = player_unit
			self._victim_cooldowns[player_unit] = t + config.victim_wave_cooldown
		end
	end

	if num_victims == 0 then
		return
	end

	local side_system = Managers.state.extension:system("side_system")
	local minion_side = side_system:get_side_from_name("villains")
	local in_safe_zone = _players_in_safe_zone()
	local hunted_units = TEMP_HUNTED_UNITS

	self:_hunt_nearby(victims, num_victims, minion_side, hunted_units, t)

	if in_safe_zone then
		table.clear(hunted_units)
		table.clear(victims)

		return
	end

	local reserved = self._active_add_count + #self._spawn_queue
	local budget = config.global_add_cap - reserved

	if budget <= 0 then
		if config.redirect_at_cap then
			self:_redirect_existing(victims, num_victims, hunted_units, t)
		end

		table.clear(hunted_units)
		table.clear(victims)

		return
	end

	table.clear(hunted_units)

	local to_spawn = math.min(budget, config.event_mob_size)
	local main_path_manager = Managers.state.main_path
	local nav_spawn_points = main_path_manager and main_path_manager:nav_spawn_points()
	local spewer_position = batch.spewer_position and batch.spewer_position:unbox()
	local ahead_positions_by_victim = TEMP_AHEAD_POSITIONS_BY_VICTIM

	for i = 1, to_spawn do
		local target_unit = victims[(i - 1) % num_victims + 1]
		local focus_position = POSITION_LOOKUP[target_unit]

		if focus_position then
			local spawn_position, spawn_type = self:_find_horde_spawn_position(target_unit, focus_position, spewer_position, nav_spawn_points, minion_side, ahead_positions_by_victim)

			if spawn_position then
				self._spawn_queue[#self._spawn_queue + 1] = {
					position = Vector3Box(spawn_position),
					target_unit = target_unit,
				}
			end
		end
	end

	table.clear(ahead_positions_by_victim)
	table.clear(victims)
end

MutatorPoxwalkerSpewers._find_horde_spawn_position = function (self, target_unit, focus_position, spewer_position, nav_spawn_points, minion_side, ahead_positions_by_victim)
	local config = self._config
	local nav_world = self._nav_world

	if nav_spawn_points then
		local ahead_positions = ahead_positions_by_victim[target_unit]

		if ahead_positions == nil then
			ahead_positions = SpewerHordeSpawner.find_main_path_ahead_positions(nav_world, nav_spawn_points, minion_side, focus_position, config.horde_ahead_offset, config.horde_ahead_min_distance, config.horde_ahead_max_distance) or false
			ahead_positions_by_victim[target_unit] = ahead_positions
		end

		local ahead_position = ahead_positions and SpewerHordeSpawner.snap_to_nav_mesh(nav_world, ahead_positions[math.random(1, #ahead_positions)])

		if ahead_position then
			return ahead_position, "ahead"
		end

		local occluded_position = SpewerHordeSpawner.find_occluded_position(nav_world, nav_spawn_points, minion_side, focus_position, config.occluded_offset_range, config.occluded_min_distance, config.occluded_max_distance)

		if occluded_position then
			return occluded_position, "occluded"
		end
	end

	local fallback_position = SpewerHordeSpawner.find_fallback_position(nav_world, focus_position, spewer_position, config.fallback_min_distance, config.fallback_max_distance)

	return fallback_position, "fallback"
end

MutatorPoxwalkerSpewers._redirect_existing = function (self, victims, num_victims, hunted_units, t)
	local config = self._config
	local hunt_buff = config.hunt_buff
	local redirected = 0
	local victim_index = 0

	for unit, _ in pairs(self._active_adds) do
		if redirected >= config.max_redirect then
			break
		end

		if not hunted_units[unit] then
			victim_index = victim_index % num_victims + 1

			local target_unit = victims[victim_index]

			if SpewerHordeSpawner.redirect_minion(unit, target_unit, hunt_buff, t) then
				redirected = redirected + 1
			end
		end
	end
end

MutatorPoxwalkerSpewers._drain_spawn_queue = function (self, t)
	local spawn_queue = self._spawn_queue
	local config = self._config
	local index = math.random(1, #config.breed_name)
	local breed_name = config.breed_name[index]
	local hunt_buff = config.hunt_buff
	local spawns_this_frame = 0

	while #spawn_queue > 0 and spawns_this_frame < config.spawns_per_frame do
		if self._active_add_count >= config.global_add_cap then
			break
		end

		local entry = table.remove(spawn_queue, 1)

		spawns_this_frame = spawns_this_frame + 1

		local target_unit = entry.target_unit
		local position = entry.position:unbox()
		local unit = SpewerHordeSpawner.spawn_hunting_minion(breed_name, position, target_unit, hunt_buff, t)

		if unit and not self._active_adds[unit] then
			self._active_adds[unit] = true
			self._active_add_count = self._active_add_count + 1
		end
	end
end

MutatorPoxwalkerSpewers._on_player_unit_despawned = function (self, player)
	local player_unit = player.player_unit

	if not player_unit then
		return
	end

	self._victim_cooldowns[player_unit] = nil

	for _, batch in pairs(self._puke_batches) do
		batch.victims[player_unit] = nil
	end
end

MutatorPoxwalkerSpewers.destroy = function (self)
	table.clear(self._puke_batches)
	table.clear(self._victim_cooldowns)
	table.clear(self._active_adds)
	table.clear(self._spawn_queue)
	table.clear(self._active_spewers)

	self._active_add_count = 0
	self._active_spewer_count = 0

	MutatorPoxwalkerSpewers.super.destroy(self)
end

return MutatorPoxwalkerSpewers
