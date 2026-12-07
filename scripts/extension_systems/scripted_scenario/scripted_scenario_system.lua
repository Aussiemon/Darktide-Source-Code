-- chunkname: @scripts/extension_systems/scripted_scenario/scripted_scenario_system.lua

require("scripts/extension_systems/scripted_scenario/scriptable_scenario_directional_unit_extension")

local TrainingGroundsServitorHandler = require("scripts/extension_systems/training_grounds/training_grounds_servitor_handler")
local Attack = require("scripts/utilities/attack/attack")
local BotSpawning = require("scripts/managers/bot/bot_spawning")
local Breeds = require("scripts/settings/breed/breeds")
local DamageProfileTemplates = require("scripts/settings/damage/damage_profile_templates")
local MinionDissolveUtility = require("scripts/extension_systems/scripted_scenario/minion_dissolve_utility")
local ScriptedScenarios = require("scripts/extension_systems/scripted_scenario/scripted_scenarios")
local TrainingGroundsSoundEvents = require("scripts/settings/training_grounds/training_grounds_sound_events")
local ScriptedScenarioSystem = class("ScriptedScenarioSystem", "ExtensionSystemBase")
local RAMPING_VFX = "content/fx/particles/weapons/force_staff/force_staff_channel_charge"
local SPAWN_EXPLOSION_VFX = "content/fx/particles/weapons/force_staff/force_staff_explosion"

ScriptedScenarioSystem.init = function (self, extension_system_creation_context, ...)
	ScriptedScenarioSystem.super.init(self, extension_system_creation_context, ...)

	self._world = extension_system_creation_context.world
	self._nav_world = extension_system_creation_context.nav_world
	self._wwise_world = extension_system_creation_context.wwise_world
	self._enabled = false
	self._directional_unit_extensions = {}
	self._spawn_groups = {}
	self._scenario_bots = {}
	self._queued_bot_removals = {}
	self._minions_being_dissolved = {}
	self._spawning_minions = {}
	self._spawning_units = {}
	self._current_scenario_name = "none"
	self._current_step_name = "none"
	self._current_alias = "none"
	self._queued_scenarios = {}
	self._current_scenario = nil
	self._parallel_scenarios = {}
	self._tracked_events = {}
	self._time_scale_data = nil

	local nav_tag_cost_table = GwNavTagLayerCostTable.create()
	local traverse_logic = GwNavTraverseLogic.create(self._nav_world)

	GwNavTraverseLogic.set_navtag_layer_cost_table(traverse_logic, nav_tag_cost_table)

	self._traverse_logic = traverse_logic
	self._nav_tag_cost_table = nav_tag_cost_table
	self._servitor_handler = TrainingGroundsServitorHandler:new(self, extension_system_creation_context.world)

	local scenario_system = self

	self._objective_marker_data = {
		current_unit = nil,
		marker_id = nil,
		units = {},
		datas = {},
		remove_when_dead = {},
		cb_set_objective_marker_id = function (marker_id)
			scenario_system._objective_marker_data.marker_id = marker_id
		end,
	}
end

ScriptedScenarioSystem.destroy = function (self)
	local scenario = self._current_scenario

	if scenario then
		local events = scenario.current_step_template.events

		if events then
			self:_unregister_events(scenario, events)
		end
	end

	local parallel_scenarios = self._parallel_scenarios

	for alias, scenarios in pairs(parallel_scenarios) do
		for name, parallel_scenario in pairs(scenarios) do
			local events = parallel_scenario.current_step_template.events

			if events then
				self:_unregister_events(parallel_scenario, events)
			end
		end
	end

	GwNavTraverseLogic.destroy(self._traverse_logic)

	self._traverse_logic = nil

	GwNavTagLayerCostTable.destroy(self._nav_tag_cost_table)

	self._nav_tag_cost_table = nil

	if self._scenario_handler then
		self._scenario_handler:destroy()
	end

	ScriptedScenarioSystem.super.destroy(self)
end

ScriptedScenarioSystem.on_add_extension = function (self, world, unit, ...)
	local extension = ScriptedScenarioSystem.super.on_add_extension(self, world, unit, ...)

	self:_add_directional_unit(unit, extension)

	return extension
end

ScriptedScenarioSystem.on_remove_extension = function (self, unit, extension_name)
	ScriptedScenarioSystem.super.on_remove_extension(self, unit, extension_name)
	self:_remove_directional_unit(unit)
end

ScriptedScenarioSystem.update = function (self, context, dt, t)
	ScriptedScenarioSystem.super.update(self, context, dt, t)

	if not self._enabled then
		return
	end

	self._servitor_handler:update(dt, t)
	self:_update_objective_marker()
	self:_handle_minion_dissolves(t)
	self:_update_time_scale()
	self:_check_should_disable()
end

ScriptedScenarioSystem._check_should_disable = function (self)
	if self._current_scenario ~= nil then
		return
	end

	if not table.is_empty(self._queued_scenarios) then
		return
	end

	local parallel_scenarios = self._parallel_scenarios

	for alias, scenarios in pairs(parallel_scenarios) do
		if not table.is_empty(scenarios) then
			return
		end
	end

	self:set_enabled(false)
end

ScriptedScenarioSystem.fixed_update = function (self, context, dt, t, frame)
	ScriptedScenarioSystem.super.fixed_update(self, context, dt, t, frame)

	if not self._enabled then
		return
	end

	if not ALIVE[self._player.player_unit] then
		return
	end

	self:_handle_bot_despawns()
	self:_handle_spawning_minions(t)
	self:_handle_spawning_units(t)

	if self._stop_scenario_t and t > self._stop_scenario_t then
		self._stop_scenario_t = nil

		self:stop_scenario(t)
	elseif self._current_scenario then
		local should_stop = self:_handle_scenario(self._current_scenario, t)

		if should_stop then
			self:stop_scenario(t)
		end
	elseif not table.is_empty(self._queued_scenarios) then
		local scenario_data = table.remove(self._queued_scenarios, 1)
		local alias = scenario_data.alias
		local name = scenario_data.name

		self:start_scenario(alias, name, t)
	end

	self:_handle_parallel_scenarios(t)
end

ScriptedScenarioSystem._handle_bot_despawns = function (self)
	local bot_removals = self._queued_bot_removals
	local scenario_bots = self._scenario_bots

	for bot_local_id, marked_for_deletion in pairs(bot_removals) do
		local peer_id = Network.peer_id()
		local bot_player = Managers.player:player(peer_id, bot_local_id)
		local no_player_object = not bot_player
		local unit_is_valid = bot_player and bot_player.player_unit and not marked_for_deletion
		local unit_deleted = bot_player and not bot_player.player_unit

		if no_player_object then
			bot_removals[bot_local_id] = nil
			scenario_bots[bot_local_id] = nil
		elseif unit_is_valid then
			local unit_spawner = Managers.state.unit_spawner

			unit_spawner:mark_for_deletion(bot_player.player_unit)

			local is_marked_for_deletion = true

			bot_removals[bot_local_id] = is_marked_for_deletion
		elseif unit_deleted then
			BotSpawning.despawn_bot_character(bot_local_id)

			bot_removals[bot_local_id] = nil
			scenario_bots[bot_local_id] = nil
		end
	end
end

ScriptedScenarioSystem._handle_minion_dissolves = function (self, t)
	for unit, dissolve_data in pairs(self._minions_being_dissolved) do
		repeat
			if not ALIVE[unit] then
				self._minions_being_dissolved[unit] = nil

				break
			end

			local is_done = MinionDissolveUtility.update_dissolve(unit, dissolve_data, t)

			if is_done then
				local health_extension = ScriptUnit.has_extension(unit, "health_system")

				if HEALTH_ALIVE[unit] then
					Managers.ui:play_2d_sound(TrainingGroundsSoundEvents.tg_minion_execute)

					do
						local damage_profile = DamageProfileTemplates.default

						health_extension:set_unkillable(false)
						health_extension:set_invulnerable(false)
						Attack.execute(unit, damage_profile, "instakill", true)
					end

					break
				end

				if not health_extension then
					self._minions_being_dissolved[unit] = nil

					local minion_death_manager = Managers.state.minion_death
					local minion_ragdoll = minion_death_manager:minion_ragdoll()

					minion_ragdoll:remove_ragdoll_safe(unit)
				end
			end
		until true
	end
end

ScriptedScenarioSystem._handle_spawning_minions = function (self, t)
	for unit, spawn_data in pairs(self._spawning_minions) do
		repeat
			local exists = ALIVE[unit]
			local is_dissolving = self._minions_being_dissolved[unit]

			if not exists or is_dissolving then
				self._spawning_minions[unit] = nil

				if not spawn_data.vfx_destroyed then
					spawn_data.vfx_destroyed = true

					local world = self._world

					World.destroy_particles(world, spawn_data.vfx_id)
				end

				break
			end

			local is_done = false

			if not spawn_data.skip_dissolve then
				is_done = MinionDissolveUtility.update_dissolve(unit, spawn_data, t)
			else
				is_done = true
			end

			if not spawn_data.vfx_destroyed and (is_done or t > spawn_data.destroy_vfx_t) then
				spawn_data.vfx_destroyed = true

				local world = self._world

				World.destroy_particles(world, spawn_data.vfx_id)
			end

			if is_done then
				self._spawning_minions[unit] = nil
			end
		until true
	end
end

ScriptedScenarioSystem._handle_spawning_units = function (self, t)
	local spawning_units = self._spawning_units
	local unit_spawner = Managers.state.unit_spawner

	for ramping_spawn_data, _ in pairs(spawning_units) do
		if t > ramping_spawn_data.done_t then
			ramping_spawn_data.done = true

			local unit_name = ramping_spawn_data.unit_name
			local template_name = ramping_spawn_data.template_name
			local position = ramping_spawn_data.position:unbox()
			local rotation = ramping_spawn_data.rotation:unbox()

			if unit_name and template_name then
				ramping_spawn_data.unit = unit_spawner:spawn_network_unit(unit_name, template_name, position, rotation)
			end

			local world = self._world

			World.destroy_particles(world, ramping_spawn_data.ramping_vfx_id)

			ramping_spawn_data.explosion_vfx_id = World.create_particles(world, SPAWN_EXPLOSION_VFX, position, rotation)
			spawning_units[ramping_spawn_data] = nil
		end
	end
end

ScriptedScenarioSystem.set_enabled = function (self, enable)
	self._player = Managers.player:local_player(1)
	self._enabled = enable
end

ScriptedScenarioSystem.enabled = function (self)
	return self._enabled
end

ScriptedScenarioSystem.on_level_enter = function (self)
	WwiseWorld.trigger_resource_event(self._wwise_world, TrainingGroundsSoundEvents.tg_level_enter)
end

ScriptedScenarioSystem.on_level_exit = function (self)
	self._disable_spawned_minions_perception()
	WwiseWorld.trigger_resource_event(self._wwise_world, TrainingGroundsSoundEvents.tg_level_exit)
end

ScriptedScenarioSystem._handle_scenario = function (self, scenario, t)
	local player = self._player
	local scenario_data = scenario.scenario_data
	local step_data = scenario_data.step_data
	local success = true
	local step_template = scenario.current_step_template

	if step_template.condition_func then
		success = step_template.condition_func(self, player, scenario_data, step_data, t)
	end

	local should_stop = false

	if success then
		self:_stop_step(scenario, step_template, player, scenario_data, step_data, t)

		scenario.step_index = scenario.step_index + 1

		local next_step_template = scenario.template.steps[scenario.step_index]

		scenario.current_step_template = next_step_template

		if next_step_template then
			should_stop = self:_start_step(scenario, next_step_template, player, scenario_data, step_data, t)
		else
			should_stop = true
		end
	end

	return should_stop
end

ScriptedScenarioSystem._handle_condition_step = function (self, scenario, conditional_step_template, player, scenario_data, step_data, t)
	local current_step_template = conditional_step_template
	local step_index = scenario.step_index
	local condition_type = current_step_template.condition_type

	if condition_type ~= "if" then
		while condition_type ~= "end" do
			step_index = step_index + 1
			current_step_template = scenario.template.steps[step_index]
			condition_type = current_step_template.condition_type
		end
	end

	repeat
		if condition_type == "end" then
			break
		end

		local condition_success = current_step_template.condition_func(self, player, scenario_data, step_data, t)

		if not condition_success then
			local depth = 0

			repeat
				step_index = step_index + 1
				current_step_template = scenario.template.steps[step_index]
				condition_type = current_step_template.condition_type

				if condition_type == "if" then
					depth = depth + 1
				elseif condition_type == "end" or condition_type and depth == 0 then
					depth = depth - 1
				end
			until current_step_template.is_condition and depth < 0
		end
	until condition_success

	step_index = step_index + 1
	scenario.step_index = step_index
	scenario.current_step_template = scenario.template.steps[step_index]

	return scenario.current_step_template
end

ScriptedScenarioSystem.start_scenario = function (self, alias, name, t)
	if not self._enabled then
		self:set_enabled(true)
	end

	self:stop_scenario(t)

	self._current_scenario_name = name
	self._current_scenario = self:_create_scenario(alias, name)

	local should_stop = self:_start_scenario(self._current_scenario, t)

	if should_stop then
		self:stop_scenario(t)
	end
end

ScriptedScenarioSystem._create_scenario = function (self, alias, name)
	Log.info("TrainingGrounds", "Scenario started (%s.%s)", alias, name)

	local templates = ScriptedScenarios[alias]
	local scenario_template = templates[name]
	local first_step_template = scenario_template.steps[1]
	local scenario = {
		step_index = 1,
		alias = alias,
		template = scenario_template,
		current_step_template = first_step_template,
		scenario_data = {
			step_data = {},
		},
		unique_buffs = {},
	}

	return scenario
end

ScriptedScenarioSystem._start_scenario = function (self, scenario, t)
	if scenario.alias == "training_grounds" then
		local scenario_name = scenario.template.name
		local reporter = Managers.telemetry_reporters:reporter("training_grounds")

		if reporter then
			reporter:register_new_scenario_started(scenario_name)
		end
	end

	local first_step_template = scenario.template.steps[1]
	local player = self._player
	local scenario_data = scenario.scenario_data
	local step_data = scenario_data.step_data
	local should_stop = self:_start_step(scenario, first_step_template, player, scenario_data, step_data, t)

	return should_stop
end

ScriptedScenarioSystem.stop_scenario = function (self, t, delay, clear_queued_scenarios, ignore_cleanup_steps)
	if delay then
		self._stop_scenario_t = t + delay

		return
	end

	local current_scenario = self._current_scenario

	self._current_scenario = nil

	if current_scenario then
		Managers.ui:play_2d_sound(TrainingGroundsSoundEvents.tg_scenario_complete)
		self:_stop_scenario(current_scenario, ignore_cleanup_steps, t)
	end

	self._current_scenario_name = "none"
	self._current_alias = "none"

	if clear_queued_scenarios then
		table.clear(self._queued_scenarios)
	end
end

ScriptedScenarioSystem._stop_scenario = function (self, scenario, ignore_cleanup_steps, t)
	Log.info("TrainingGrounds", "Scenario stopped (%s.%s)", scenario.alias, scenario.template.name)

	local player = self._player
	local scenario_data = scenario.scenario_data
	local step_data = scenario_data.step_data
	local current_step_template = scenario.current_step_template

	if current_step_template then
		self:_stop_step(scenario, current_step_template, player, scenario_data, step_data, t)
	end

	if not ignore_cleanup_steps then
		local cleanup_steps = scenario.template.cleanup

		scenario_data.cleaning_up = true

		for i = 1, #cleanup_steps do
			local cleanup_step_template = cleanup_steps[i]

			self:_start_step(scenario, cleanup_step_template, player, scenario_data, step_data, t)
		end

		local scenario_buffs = scenario.unique_buffs

		for unit, buffs in pairs(scenario_buffs) do
			local buff_extension = ScriptUnit.has_extension(unit, "buff_system")

			if buff_extension then
				for _, buff_ids in pairs(buffs) do
					buff_extension:remove_externally_controlled_buff(buff_ids.local_id, buff_ids.component_index)
				end
			end
		end

		table.clear(scenario_buffs)
	end
end

ScriptedScenarioSystem._disable_spawned_minions_perception = function (self)
	local minion_spawn_manager = Managers.state.minion_spawn

	if not minion_spawn_manager then
		return
	end

	local spawned_minions = minion_spawn_manager:spawned_minions()

	for ii = 1, #spawned_minions do
		local minion_unit = spawned_minions[ii]
		local minion_perception_extension = HEALTH_ALIVE[minion_unit] and ScriptUnit.has_extension(minion_unit, "perception_system")

		if minion_perception_extension then
			minion_perception_extension:set_perception_disabled(true)
		end
	end
end

ScriptedScenarioSystem._on_event = function (self, event_name, ...)
	Log.info("TrainingGrounds", "Event triggered (%s)", event_name)

	local player = self._player
	local tracked_events = self._tracked_events[event_name]

	for scenario, _ in pairs(tracked_events) do
		local scenario_data = scenario.scenario_data
		local step_data = scenario_data.step_data
		local step_template = scenario.current_step_template

		step_template.on_event(self, player, scenario_data, step_data, event_name, ...)
	end
end

ScriptedScenarioSystem._start_step = function (self, scenario, step_template, player, scenario_data, step_data, t)
	Log.info("TrainingGrounds", "Step started (%s)", step_template.name)

	self._current_step_name = step_template.name

	while step_template.is_condition do
		step_template = self:_handle_condition_step(scenario, step_template, player, scenario_data, step_data, t)
		self._current_step_name = step_template and step_template.name

		if not step_template then
			return true
		end

		Log.info("TrainingGrounds", "Step started (%s)", step_template.name)
	end

	table.clear(scenario_data.step_data)

	local events = step_template.events

	if events then
		self:_register_events(scenario, events)
	end

	if step_template.start_func then
		step_template.start_func(self, player, scenario_data, step_data, t)
	end

	return false
end

ScriptedScenarioSystem._stop_step = function (self, scenario, step_template, player, scenario_data, step_data, t)
	Log.info("TrainingGrounds", "Step stopped (%s)", step_template.name)

	if step_template.stop_func then
		step_template.stop_func(self, player, scenario_data, step_data, t)
	end

	local events = step_template.events

	if events then
		self:_unregister_events(scenario, events)
	end
end

ScriptedScenarioSystem._register_events = function (self, scenario, events)
	local tracked_events = self._tracked_events

	for i = 1, #events do
		local event_name = events[i]

		if not tracked_events[event_name] then
			tracked_events[event_name] = {}

			Managers.event:register_with_parameters(self, event_name, "_on_event", event_name)
		end

		Log.info("TrainingGrounds", "Event registered (%s)", event_name)

		tracked_events[event_name][scenario] = true
	end
end

ScriptedScenarioSystem._unregister_events = function (self, scenario, events)
	local tracked_events = self._tracked_events

	for i = 1, #events do
		local event_name = events[i]

		tracked_events[event_name][scenario] = nil

		Log.info("TrainingGrounds", "Event unregistered (%s)", event_name)

		if table.is_empty(tracked_events[event_name]) then
			tracked_events[event_name] = nil

			Managers.event:unregister(self, event_name)
		end
	end
end

ScriptedScenarioSystem.queue_bot_removal = function (self, bot_local_id)
	local is_marked_for_deletion = false

	self._queued_bot_removals[bot_local_id] = is_marked_for_deletion
end

ScriptedScenarioSystem.queue_bot_addition = function (self)
	local profile_name = "bot_training_grounds"
	local bot_local_id = BotSpawning.spawn_bot_character(profile_name)

	self._scenario_bots[bot_local_id] = true

	return bot_local_id
end

ScriptedScenarioSystem.dissolve_unit = function (self, unit, t)
	if self._minions_being_dissolved[unit] then
		return self._minions_being_dissolved[unit].done_t
	end

	if ALIVE[unit] then
		local spawn_data = self._spawning_minions[unit]

		if ScriptUnit.has_extension(unit, "wounds_system") then
			local dissolve_data = MinionDissolveUtility.start_dissolve(unit, t, false)

			Managers.ui:play_3d_sound(TrainingGroundsSoundEvents.tg_enemy_dissolve_start, Unit.local_position(unit, 1))

			if spawn_data then
				MinionDissolveUtility.inherit_progress(spawn_data, dissolve_data, t)
			end

			self._minions_being_dissolved[unit] = dissolve_data

			return dissolve_data.done_t
		else
			local minion_death_manager = Managers.state.minion_death
			local minion_ragdoll = minion_death_manager:minion_ragdoll()

			minion_ragdoll:remove_ragdoll_safe(unit)

			if not Managers.state.unit_spawner:is_marked_for_deletion(unit) then
				Managers.state.minion_spawn:despawn_minion(unit)
			end
		end
	end

	return t
end

ScriptedScenarioSystem.spawn_breed_ramping = function (self, breed_name, position, rotation, t, duration, side_id, optional_delay, optional_spawn_aggro_state)
	local minion_spawn_manager = Managers.state.minion_spawn
	local param_table = minion_spawn_manager:request_param_table()

	param_table.optional_aggro_state = optional_spawn_aggro_state

	local unit = minion_spawn_manager:spawn_minion(breed_name, position, rotation, side_id, param_table)
	local delay = optional_delay or 0
	local breed = Breeds[breed_name]
	local world = self._world
	local dissolve = breed and breed.use_wounds

	if dissolve then
		local spawn_data = MinionDissolveUtility.start_dissolve(unit, t, true)
		local vfx_id = World.create_particles(world, RAMPING_VFX, position, rotation)

		spawn_data.start_t = spawn_data.start_t + delay
		spawn_data.destroy_vfx_t = t + math.min(1.2, spawn_data.duration) + delay
		spawn_data.vfx_id = vfx_id
		spawn_data.position = Vector3Box(position)
		spawn_data.rotation = QuaternionBox(rotation)

		Managers.ui:play_3d_sound(TrainingGroundsSoundEvents.tg_enemy_dissolve_start, position)

		self._spawning_minions[unit] = spawn_data
	else
		local spawn_data = {}
		local vfx_id = World.create_particles(world, RAMPING_VFX, position, rotation)

		spawn_data.start_t = t + delay
		spawn_data.destroy_vfx_t = t + 2 + delay
		spawn_data.vfx_id = vfx_id
		spawn_data.position = Vector3Box(position)
		spawn_data.rotation = QuaternionBox(rotation)
		spawn_data.skip_dissolve = true

		Managers.ui:play_3d_sound(TrainingGroundsSoundEvents.tg_enemy_dissolve_start, position)

		self._spawning_minions[unit] = spawn_data
	end

	return unit
end

ScriptedScenarioSystem.nav_world = function (self)
	return self._nav_world
end

ScriptedScenarioSystem.traverse_logic = function (self)
	return self._traverse_logic
end

ScriptedScenarioSystem.queue_scenario = function (self, alias, name)
	if not self._enabled then
		self:set_enabled(true)
	end

	local queued_scenarios = self._queued_scenarios

	queued_scenarios[#queued_scenarios + 1] = {
		alias = alias,
		name = name,
	}
end

ScriptedScenarioSystem.reset_scenario = function (self, t, delay)
	local current_scenario = self._current_scenario

	if current_scenario then
		local name = current_scenario.template.name
		local alias = current_scenario.alias

		table.insert(self._queued_scenarios, 1, {
			name = name,
			alias = alias,
		})
		self:stop_scenario(t, delay or 0)
	end
end

ScriptedScenarioSystem._add_directional_unit = function (self, unit, extension)
	local identifier = Unit.get_data(unit, "directional_unit_identifier")

	if identifier ~= "default" then
		local id_string = Unit.level_id_string(unit)

		self._directional_unit_extensions[identifier] = extension
	end

	local spawn_group = Unit.get_data(unit, "attached_unit_settings", "spawn_group") or ""

	if spawn_group ~= "" then
		self._spawn_groups[spawn_group] = self._spawn_groups[spawn_group] or {}
		self._spawn_groups[spawn_group][unit] = extension
	end
end

ScriptedScenarioSystem._remove_directional_unit = function (self, unit)
	local identifier = Unit.get_data(unit, "directional_unit_identifier")

	self._directional_unit_extensions[identifier] = nil

	local spawn_group = Unit.get_data(unit, "attached_unit_settings", "spawn_group")

	if spawn_group and spawn_group ~= "" then
		self._spawn_groups[spawn_group][unit] = nil
	end
end

ScriptedScenarioSystem.get_directional_unit = function (self, identifier)
	local extension = self._directional_unit_extensions[identifier]

	return extension:unit()
end

ScriptedScenarioSystem.get_directional_unit_extension = function (self, identifier)
	return self._directional_unit_extensions[identifier]
end

ScriptedScenarioSystem.get_spawn_group = function (self, spawn_group_name)
	return self._spawn_groups[spawn_group_name]
end

ScriptedScenarioSystem.spawn_attached_units_in_spawn_group = function (self, spawn_group_name)
	local spawn_group = self:get_spawn_group(spawn_group_name)

	for _, extension in pairs(spawn_group) do
		extension:spawn_attached_unit()
	end
end

ScriptedScenarioSystem.unspawn_attached_units_in_spawn_group = function (self, spawn_group_name)
	local spawn_group = self:get_spawn_group(spawn_group_name)

	for _, extension in pairs(spawn_group) do
		extension:unspawn_attached_unit()
	end
end

ScriptedScenarioSystem.world = function (self)
	return self._world
end

ScriptedScenarioSystem.spawn_unit_ramping = function (self, ramping_spawn_data, t, spawn_duration)
	local world = self._world
	local position = ramping_spawn_data.position:unbox()
	local rotation = ramping_spawn_data.rotation:unbox()
	local vfx_id = World.create_particles(world, RAMPING_VFX, position, rotation)

	Managers.ui:play_3d_sound(TrainingGroundsSoundEvents.tg_enemy_dissolve_start, position)

	ramping_spawn_data.done_t = t + spawn_duration
	ramping_spawn_data.ramping_vfx_id = vfx_id
	self._spawning_units[ramping_spawn_data] = true
end

ScriptedScenarioSystem.servitor_handler = function (self)
	return self._servitor_handler
end

ScriptedScenarioSystem.get_current_scenario_name = function (self)
	return self._current_scenario_name
end

ScriptedScenarioSystem.has_queued_scenario = function (self)
	return not table.is_empty(self._queued_scenarios)
end

ScriptedScenarioSystem.add_unit_marker = function (self, unit, marker_type, remove_when_dead, optional_data)
	self._objective_marker_data.units[unit] = marker_type
	self._objective_marker_data.datas[unit] = optional_data
	self._objective_marker_data.remove_when_dead[unit] = remove_when_dead

	self:_update_objective_marker()
end

ScriptedScenarioSystem._update_objective_marker = function (self)
	local marker_data = self._objective_marker_data

	if not ALIVE[self._player.player_unit] then
		return
	end

	local best_unit
	local best_distance_sq = math.huge
	local units = marker_data.units

	for unit, marker_type in pairs(units) do
		if not ALIVE[unit] or marker_data.remove_when_dead[unit] and not HEALTH_ALIVE[unit] then
			units[unit] = nil
		else
			local unit_position = POSITION_LOOKUP[unit]
			local player_position = POSITION_LOOKUP[self._player.player_unit]
			local dist_sq = Vector3.distance_squared(unit_position, player_position)

			if dist_sq < best_distance_sq then
				best_distance_sq = dist_sq
				best_unit = unit
			end
		end
	end

	local current_unit = marker_data.current_unit

	if current_unit ~= best_unit then
		marker_data.current_unit = best_unit

		if marker_data.marker_id then
			Managers.event:trigger("remove_world_marker", marker_data.marker_id)

			marker_data.marker_id = nil
		end

		if best_unit then
			local marker_type = units[best_unit]
			local data = marker_data.datas[best_unit] or {}

			Managers.event:trigger("add_world_marker_unit", marker_type, best_unit, marker_data.cb_set_objective_marker_id, data)
		end
	end
end

ScriptedScenarioSystem.current_scenario = function (self)
	return self._current_scenario
end

ScriptedScenarioSystem.start_time_scale = function (self, from_scale, to_scale, transition_time, optional_revert_scale_condition_func)
	local data = {}
	local time_manager = Managers.time
	local current_scale = time_manager:local_scale("gameplay")
	local current_lerp_t = math.ilerp(from_scale, to_scale, current_scale)

	data.raw_t = time_manager:time("main")
	data.lerp_t = current_lerp_t
	data.from_scale = from_scale
	data.to_scale = to_scale
	data.transition_time = transition_time
	data.revert_scale_condition_func = optional_revert_scale_condition_func
	self._time_scale_data = data
end

ScriptedScenarioSystem._update_time_scale = function (self)
	local data = self._time_scale_data

	if not data then
		return
	end

	local time_manager = Managers.time

	if data.revert_scale_condition_func then
		local should_revert, duration = data.revert_scale_condition_func()

		if should_revert then
			self:start_time_scale(data.to_scale, data.from_scale, duration)

			return
		end
	end

	if data.done then
		return
	end

	local raw_t = time_manager:time("main")
	local dt = raw_t - data.raw_t

	data.lerp_t = data.lerp_t + dt / data.transition_time

	local smooth_lerp_t = math.smoothstep(data.lerp_t, 0, 1)
	local new_scale = math.lerp(data.from_scale, data.to_scale, smooth_lerp_t)

	new_scale = math.min(new_scale, math.max(data.to_scale, data.from_scale))
	new_scale = math.max(new_scale, math.min(data.to_scale, data.from_scale))
	data.raw_t = raw_t

	if math.abs(new_scale - data.to_scale) < 0.01 then
		time_manager:set_local_scale("gameplay", data.to_scale)

		data.done = true

		if not data.revert_scale_condition_func then
			self._time_scale_data = nil
		end
	else
		time_manager:set_local_scale("gameplay", new_scale)
	end
end

ScriptedScenarioSystem.reset_time_scale = function (self)
	Managers.time:set_local_scale("gameplay", 1)

	self._time_scale_data = nil
end

ScriptedScenarioSystem._handle_parallel_scenarios = function (self, t)
	for alias, scenario_names in pairs(self._parallel_scenarios) do
		for name, scenario in pairs(scenario_names) do
			local should_stop = self:_handle_scenario(scenario, t)

			if should_stop then
				self:stop_parallel_scenario(scenario.alias, scenario.template.name, t, false)
			end
		end
	end
end

ScriptedScenarioSystem.start_parallel_scenario = function (self, alias, name, t)
	local parallel_scenarios = self._parallel_scenarios

	parallel_scenarios[alias] = parallel_scenarios[alias] or {}

	local scenario = self:_create_scenario(alias, name)

	parallel_scenarios[alias][name] = scenario

	local should_stop = self:_start_scenario(scenario, t)

	if should_stop then
		self:stop_parallel_scenario(alias, name, t)
	end
end

ScriptedScenarioSystem.stop_parallel_scenario = function (self, alias, name, t, ignore_cleanup_steps)
	local parallel_scenarios = self._parallel_scenarios
	local scenario = parallel_scenarios[alias][name]

	parallel_scenarios[alias][name] = nil

	self:_stop_scenario(scenario, ignore_cleanup_steps, t)
end

ScriptedScenarioSystem.add_scenario_buff = function (self, unit, buff_name, t)
	local all_buffs = self._current_scenario.unique_buffs
	local unit_buffs = all_buffs[unit]

	if not unit_buffs then
		unit_buffs = {}
		all_buffs[unit] = unit_buffs
	end

	local buff_extension = ScriptUnit.extension(unit, "buff_system")
	local _, local_id, component_index = buff_extension:add_externally_controlled_buff(buff_name, t)

	unit_buffs[buff_name] = {
		local_id = local_id,
		component_index = component_index,
	}
end

ScriptedScenarioSystem.remove_scenario_buff = function (self, unit, buff_name)
	local all_buffs = self._current_scenario.unique_buffs
	local unit_buffs = all_buffs[unit]

	if not unit_buffs then
		return
	end

	local buff_extension = ScriptUnit.has_extension(unit, "buff_system")

	if not buff_extension then
		all_buffs[unit] = nil

		return
	end

	local buff_data = unit_buffs[buff_name]

	if buff_data then
		buff_extension:remove_externally_controlled_buff(buff_data.local_id, buff_data.component_index)

		unit_buffs[buff_name] = nil
	end
end

ScriptedScenarioSystem.has_scenario_buff = function (self, unit, buff_name)
	local all_buffs = self._current_scenario.unique_buffs
	local unit_buffs = all_buffs[unit]

	if not unit_buffs then
		return false
	end

	local buff_extension = ScriptUnit.has_extension(unit, "buff_system")

	if not buff_extension then
		return false
	end

	local buff_data = unit_buffs[buff_name]

	if buff_data then
		return unit_buffs[buff_name]
	end

	return false
end

return ScriptedScenarioSystem
