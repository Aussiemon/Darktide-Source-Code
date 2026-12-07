-- chunkname: @scripts/utilities/expeditions/expedition_airstrike_handler.lua

local ExpeditionAirstrikes = require("scripts/settings/expeditions/expedition_airstrikes")
local MasterItems = require("scripts/backend/master_items")
local ProjectileLocomotionSettings = require("scripts/settings/projectile_locomotion/projectile_locomotion_settings")
local ProjectileTemplates = require("scripts/settings/projectile/projectile_templates")
local Vo = require("scripts/utilities/vo")
local locomotion_states = ProjectileLocomotionSettings.states
local COLLISION_FILTER = "filter_player_mover"
local CLIENT_RPCS = {
	"rpc_spawn_expedition_airstrike",
}
local SERVER_RPCS = {}

local function _log(...)
	Log.info("ExpeditionAirstrikeHandler", ...)
end

local ExpeditionAirstrikeHandler = class("ExpeditionAirstrikeHandler")

ExpeditionAirstrikeHandler.init = function (self, is_server, network_event_delegate, game_mode)
	self._is_server = is_server
	self._network_event_delegate = network_event_delegate
	self._game_mode = game_mode
	self._airstrike_levels = {}
	self._airstrike_levels_to_despawn = {}

	local event_manager = Managers.event

	event_manager:register(self, "event_airstrike_done", "event_airstrike_done")

	local rpcs = CLIENT_RPCS

	if is_server then
		self._airstrike_bomb_spawning = {}
		self._airstrike_supply_spawning = {}
		self._dynamic_unit_spawning = {}

		event_manager:register(self, "event_airstrike_drop_bomb", "event_airstrike_drop_bomb")
		event_manager:register(self, "event_airstrike_drop_supply", "event_airstrike_drop_supply")
		event_manager:register(self, "event_test_sky_mutator", "event_test_sky_mutator")
		event_manager:register(self, "event_expedition_smoke_grenade_airstrike_call_in", "event_expedition_smoke_grenade_airstrike_call_in")
		event_manager:register(self, "event_airstrike_started", "event_airstrike_started")
		event_manager:register(self, "event_airstrike_finished", "event_airstrike_finished")

		rpcs = SERVER_RPCS
	end

	if #rpcs > 0 then
		network_event_delegate:register_session_events(self, unpack(rpcs))
	end
end

ExpeditionAirstrikeHandler.update = function (self, dt, t)
	if self._is_server then
		local airstrike_bomb_spawning = self._airstrike_bomb_spawning

		if #airstrike_bomb_spawning > 0 then
			local next_bomb_to_spawn = table.remove(airstrike_bomb_spawning)

			self:_on_airstrike_drop_bomb(next_bomb_to_spawn)
		end

		local airstrike_supply_spawning = self._airstrike_supply_spawning

		if #airstrike_supply_spawning > 0 then
			local next_supply_to_spawn = table.remove(airstrike_supply_spawning)

			self:_on_airstrike_drop_supply(next_supply_to_spawn)
		end

		local dynamic_unit_spawning = self._dynamic_unit_spawning

		if #dynamic_unit_spawning > 0 then
			for i = #dynamic_unit_spawning, 1, -1 do
				local dynamic_unit_data = dynamic_unit_spawning[i]
				local delayed_spawn_time = dynamic_unit_data.delayed_spawn_time

				if delayed_spawn_time <= 0 then
					local next_supply_to_spawn = table.remove(dynamic_unit_spawning, i)

					self:_on_airstrike_drop_bomb(next_supply_to_spawn)
				else
					dynamic_unit_data.delayed_spawn_time = delayed_spawn_time - dt

					local position = dynamic_unit_data.boxed_position:unbox()
					local hit_position = dynamic_unit_data.hit_position:unbox()
				end
			end
		end
	end

	local airstrike_levels_to_despawn = self._airstrike_levels_to_despawn

	for level, _ in pairs(airstrike_levels_to_despawn) do
		self:_despawn_airstrike_level(level)
	end
end

ExpeditionAirstrikeHandler.destroy = function (self)
	local airstrike_levels = self._airstrike_levels

	for _, level in pairs(airstrike_levels) do
		self:_despawn_airstrike_level(level)
	end

	local event_manager = Managers.event

	event_manager:unregister(self, "event_airstrike_done")

	local rpcs = CLIENT_RPCS

	if self._is_server then
		event_manager:unregister(self, "event_airstrike_drop_bomb")
		event_manager:unregister(self, "event_airstrike_drop_supply")
		event_manager:unregister(self, "event_test_sky_mutator")
		event_manager:unregister(self, "event_expedition_smoke_grenade_airstrike_call_in")
		event_manager:unregister(self, "event_airstrike_started")
		event_manager:unregister(self, "event_airstrike_finished")

		rpcs = SERVER_RPCS
	end

	if #rpcs > 0 then
		self._network_event_delegate:unregister_events(unpack(rpcs))
	end

	self._game_mode = nil
end

ExpeditionAirstrikeHandler.rpc_spawn_expedition_airstrike = function (self, channel, airstrikes_lookup_id, position, direction)
	local world = self._game_mode:game_world()
	local airstrike_type = NetworkLookup.expedition_airstrikes[airstrikes_lookup_id]
	local airstrike_settings = ExpeditionAirstrikes[airstrike_type]
	local level_path = airstrike_settings.level_path
	local scale = 1

	position = position or Vector3(0, 0, 0)

	local rotation = Quaternion.identity()

	if direction then
		rotation = Quaternion.look(direction, Vector3.up())
	end

	local level = World.spawn_level(world, level_path, position, rotation, scale)

	Level.set_data(level, "runtime_loaded_level", true)

	local level_units = Level.units(level, true)

	Level.trigger_unit_spawned(level)

	local category_name
	local extension_manager = Managers.state.extension

	extension_manager:add_and_register_units(world, level_units, nil, category_name)
	Level.trigger_event(level, "expedition_play_airstrike")

	local uuid = math.uuid()

	Level.set_data(level, "uuid", uuid)

	self._airstrike_levels[uuid] = level
end

ExpeditionAirstrikeHandler.event_airstrike_done = function (self, level)
	self._airstrike_levels_to_despawn[level] = true
end

ExpeditionAirstrikeHandler._despawn_airstrike_level = function (self, level)
	local level_uuid = Level.get_data(level, "uuid")
	local airstrike_levels = self._airstrike_levels

	airstrike_levels[level_uuid] = nil
	self._airstrike_levels_to_despawn[level] = nil

	Level.trigger_level_shutdown(level)

	local level_units = Level.units(level, true)
	local extension_manager = Managers.state.extension

	if extension_manager then
		extension_manager:unregister_units(level_units, #level_units)
	end

	local networked_flow_state_manager = Managers.state.networked_flow_state

	if networked_flow_state_manager then
		networked_flow_state_manager:unregister_level(level)
	end

	local network_story_manager = Managers.state.network_story

	if network_story_manager then
		network_story_manager:unregister_level(level)
	end

	local world = self._game_mode:game_world()
	local level_name = Level.name(level)

	level_name = level_name:match("(.+)%..+$")

	World.destroy_level(world, level)
end

ExpeditionAirstrikeHandler.event_airstrike_drop_supply = function (self, origin_unit)
	local origin_position = Unit.world_position(origin_unit, 1)
	local origin_rotation = Unit.world_rotation(origin_unit, 1)

	self._airstrike_supply_spawning[#self._airstrike_supply_spawning + 1] = {
		boxed_position = Vector3Box(origin_position),
		boxed_rotation = QuaternionBox(origin_rotation),
	}
end

ExpeditionAirstrikeHandler.event_airstrike_drop_bomb = function (self, origin_unit)
	local origin_position = Unit.world_position(origin_unit, 1)
	local origin_rotation = Unit.world_rotation(origin_unit, 1)

	self._airstrike_bomb_spawning[#self._airstrike_bomb_spawning + 1] = {
		boxed_position = Vector3Box(origin_position),
		boxed_rotation = QuaternionBox(origin_rotation),
	}
end

ExpeditionAirstrikeHandler.event_airstrike_started = function (self, unit, position)
	return
end

ExpeditionAirstrikeHandler.event_airstrike_finished = function (self, unit)
	local game_mode = Managers.state.game_mode:game_mode()

	game_mode:event_unregister_danger_zone(unit)
end

ExpeditionAirstrikeHandler.event_expedition_smoke_grenade_airstrike_call_in = function (self, unit, position, direction)
	local airstrike_type = "bomb"

	self:_trigger_airstrike_spawn(airstrike_type, unit, position, direction)
end

ExpeditionAirstrikeHandler._trigger_airstrike_spawn = function (self, airstrike_type, unit, position, direction)
	local flat_dir = Vector3(direction.x, direction.y, 0)

	flat_dir = Vector3.normalize(flat_dir) * -1

	local game_session_manager = Managers.state.game_session
	local airstrikes_lookup_id = NetworkLookup.expedition_airstrikes[airstrike_type]

	game_session_manager:send_rpc_clients("rpc_spawn_expedition_airstrike", airstrikes_lookup_id, position, flat_dir)
	self:rpc_spawn_expedition_airstrike(nil, airstrikes_lookup_id, position, flat_dir)
	Vo.mission_giver_mission_info_vo("selected_voice", "pilot_a", "expeditions_valkyrie_support_a")
end

ExpeditionAirstrikeHandler._on_airstrike_drop_bomb = function (self, spawn_data)
	local forward_rotation = Quaternion.flat_no_roll(spawn_data.boxed_rotation:unbox())
	local fwd = Quaternion.forward(forward_rotation)
	local right = Quaternion.right(forward_rotation)
	local up = Quaternion.up(forward_rotation)
	local offset = fwd * 2.75 + right * 0 + up * -0.15
	local position = spawn_data.boxed_position:unbox() + offset
	local direction = Vector3.down()
	local check_vector = Vector3.dot(direction, Vector3.right()) < 1 and Vector3.right() or Vector3.forward()
	local start_axis = Vector3.cross(direction, check_vector)
	local angle_distrbution = math.pi
	local random_start_rotation = math.pi * 2 * math.random()
	local projectile_template = ProjectileTemplates.expedition_airstrike_nuke
	local material
	local item_name = "content/items/weapons/player/ranged/bullets/attack_valkyrie_bomb"
	local item_definitions = MasterItems.get_cached()
	local item = item_definitions[item_name]
	local starting_state = locomotion_states.manual_physics
	local max = math.pi / 10
	local angular_velocity = Vector3(math.random() * max, math.random() * max, math.random() * max)

	for i = 1, 1 do
		local random_position = position + Quaternion.right(forward_rotation) * math.random_range(2, -2)
		local angle = angle_distrbution * i + random_start_rotation

		angle = angle + math.lerp(-angle_distrbution * 0.5, angle_distrbution * 0.5, math.random())

		local random_rotation = Quaternion.axis_angle(direction, angle)
		local flat_direction = Quaternion.rotate(random_rotation, start_axis)
		local random_alpha = math.random_range(0.9, 0.975)
		local random_direction = Vector3.lerp(flat_direction, direction, random_alpha) or Vector3.down()
		local speed = math.random_range(50, 60)
		local unit_template_name = projectile_template.unit_template_name or "item_projectile"

		Managers.state.unit_spawner:spawn_network_unit(nil, unit_template_name, random_position, random_rotation, material, item, projectile_template, starting_state, random_direction, speed, angular_velocity)
	end
end

ExpeditionAirstrikeHandler._on_airstrike_drop_supply = function (self, spawn_data)
	local position = spawn_data.boxed_position:unbox() + Vector3(0, 0, -5)
	local rotation = Quaternion.axis_angle(Vector3.forward(), 1)
	local projectile_unit_name = "content/environment/artsets/imperial/expeditions/airstrike/supply_drop/stock_pallet_crates_supply_drop_01"
	local random_x = math.random() * 2 - 1
	local random_y = math.random() * 2 - 1
	local random_z = math.random() * 2 - 1
	local random_direction = Vector3(random_x, random_y, random_z)
	local force_direction_boxed = Vector3Box(Vector3.normalize(random_direction))
	local unit_template_name = "expedition_airstrike_supply"

	Managers.state.unit_spawner:spawn_network_unit(projectile_unit_name, unit_template_name, position, rotation, nil, force_direction_boxed)
end

ExpeditionAirstrikeHandler._ray_cast = function (self, from, to)
	local world = self._game_mode:game_world()
	local physics_world = World.physics_world(world)
	local to_target = to - from
	local direction, distance = Vector3.normalize(to_target), Vector3.length(to_target)
	local result, hit_position, hit_distance, normal, _ = PhysicsWorld.raycast(physics_world, from, direction, distance, "closest", "collision_filter", COLLISION_FILTER)

	return result, hit_position, hit_distance, normal
end

ExpeditionAirstrikeHandler.event_test_sky_mutator = function (self, spawn_data)
	local location_width = 256
	local start_delay = 5
	local impact_radius = 5
	local world = self._game_mode:game_world()

	for i = 1, 40 do
		local position = Vector3(-location_width * 0.5 + math.random(0, location_width), -location_width * 0.5 + math.random(0, location_width), 50)
		local _, hit_position, _, normal = self:_ray_cast(position, position + Vector3(0, 0, -100))

		if hit_position then
			local random_rotation = Quaternion.axis_angle(Vector3.forward(), math.random() * (math.pi * 2))

			self._dynamic_unit_spawning[#self._dynamic_unit_spawning + 1] = {
				boxed_position = Vector3Box(position),
				boxed_rotation = QuaternionBox(random_rotation),
				delayed_spawn_time = start_delay + i * 0.25,
				hit_position = Vector3Box(hit_position),
			}

			local diameter = impact_radius * 2
			local decal_unit_name = "content/levels/training_grounds/fx/decal_aoe_indicator"
			local decal_unit = World.spawn_unit_ex(world, decal_unit_name, nil, hit_position + Vector3(0, 0, 0.1))

			Unit.set_local_scale(decal_unit, 1, Vector3(diameter, diameter, 1))

			local decal_extents = Vector3(0.35, 0.35, 4)
			local game_time = Managers.time:time("gameplay")

			Managers.state.decal:add_projection_decal(decal_unit_name, position, Quaternion.identity(), normal, decal_extents, nil, nil, game_time)
		end
	end
end

return ExpeditionAirstrikeHandler
