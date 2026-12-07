-- chunkname: @scripts/managers/ragdoll_pinning/ragdoll_pinning_manager.lua

local Health = require("scripts/utilities/health")
local RagdollPinningManager = class("RagdollPinningManager")
local DEFAULT_JOINT_BREAK_FORCE = 100000
local DEFAULT_PIN_DIRECTION_TO_SURFACE_NORMAL_MARGIN = math.cos(math.degrees_to_radians(75))
local ACTIVE_JOINTS_FLUSH_CHECK_INTERVAL = 5
local COLLISION_LISTENER_END_TIME_CHECK_INTERVAL = 0.05
local COLLISION_LISTENER_TIME = 0.5

RagdollPinningManager.init = function (self, world, physics_world, is_server, network_event_delegate)
	self._world = world
	self._physics_world = physics_world
	self._is_server = is_server
	self._network_event_delegate = network_event_delegate
	self._active_joints_by_unit = Script.new_map(16)
	self._active_listeners_by_unit = Script.new_map(16)
	self._next_listeners_update_t = 0
	self._next_active_joints_flush_check_t = 0
	self._num_pins_created = 0
end

RagdollPinningManager.start_listening_for_pinning = function (self, unit, actor, hit_zone_name, pin_direction, pin_config, t)
	local physics_world = self._physics_world
	local active_joints_by_unit = self._active_joints_by_unit[unit]
	local active_listeners_for_unit = self._active_listeners_by_unit[unit]
	local active_joint_for_actor = active_joints_by_unit and active_joints_by_unit[actor] or nil
	local active_listener_for_actor = active_listeners_for_unit and active_listeners_for_unit[actor] or nil

	if active_joint_for_actor then
		local joint_status = PhysicsWorld.joint_status(physics_world, active_joint_for_actor)

		if joint_status == "active" then
			return
		else
			PhysicsWorld.destroy_joint(physics_world, active_joint_for_actor)

			active_joints_by_unit[actor] = nil
		end
	end

	if active_listener_for_actor then
		return
	end

	local pin_listening_time = pin_config and pin_config.pin_listening_time or COLLISION_LISTENER_TIME
	local new_listener = {
		unit = unit,
		actor_box = ActorBox(actor),
		hit_zone_name = hit_zone_name,
		pin_direction = Vector3Box(pin_direction),
		pin_config = pin_config,
		listener_end_t = t + pin_listening_time,
	}

	self:_start_listening_for_collision(unit, actor)

	if not self._active_listeners_by_unit[unit] then
		self._active_listeners_by_unit[unit] = Script.new_map(2)
	end

	self._active_listeners_by_unit[unit][actor] = new_listener
end

RagdollPinningManager._start_listening_for_collision = function (self, unit, actor)
	local physics_world = self._physics_world

	Actor.set_ccd_enabled(actor, true)
	PhysicsWorld.set_collision_callback(physics_world, actor, "start_touch", callback(self, "collision_callback"))
	PhysicsWorld.set_collision_callback(physics_world, actor, "stay_touch", callback(self, "collision_callback"))
end

RagdollPinningManager.stop_listening_for_pinning = function (self, unit, actor)
	local active_listeners_for_unit = self._active_listeners_by_unit[unit]
	local active_listener_for_actor = active_listeners_for_unit and active_listeners_for_unit[actor] or nil

	if not active_listener_for_actor then
		return
	end

	active_listeners_for_unit[actor] = nil

	if not ALIVE[unit] then
		return
	end

	local actor_still_alive = active_listener_for_actor.actor_box:unbox()

	if not actor_still_alive then
		return
	end

	self:_stop_listening_for_collision(unit, actor)
end

RagdollPinningManager._stop_listening_for_collision = function (self, unit, actor)
	local physics_world = self._physics_world

	PhysicsWorld.set_collision_callback(physics_world, actor, "start_touch", nil)
	PhysicsWorld.set_collision_callback(physics_world, actor, "stay_touch", nil)
	Actor.set_ccd_enabled(actor, nil)
end

RagdollPinningManager.collision_callback = function (self, callback_data)
	local event = callback_data.event
	local ragdoll_unit = callback_data.touched_unit
	local ragdoll_actor = callback_data.touched_actor
	local touching_unit = callback_data.touching_unit
	local touching_actor = callback_data.touching_actor
	local collision_position = callback_data.collision_position
	local collision_normal = callback_data.collision_normal
	local separation_distance = callback_data.separation_distance
	local impulse_force = callback_data.impulse_force
	local has_contact_data = callback_data.has_contact_data

	if not has_contact_data or not ragdoll_unit or not touching_actor or not ragdoll_actor or ragdoll_unit == touching_unit or not collision_position then
		return
	end

	local active_listeners_for_unit = self._active_listeners_by_unit[ragdoll_unit]
	local active_listener_for_actor = active_listeners_for_unit and active_listeners_for_unit[ragdoll_actor] or nil

	if not active_listener_for_actor then
		self:stop_listening_for_pinning(ragdoll_unit, ragdoll_actor)

		return
	end

	local hit_unit_is_damagable = Health.is_damagable(touching_unit)
	local hit_unit_is_ragdoll = Health.is_ragdolled(touching_unit)

	if hit_unit_is_damagable or hit_unit_is_ragdoll or separation_distance > 1 then
		return
	end

	local collision_normal_inverted = -collision_normal
	local pin_config = active_listener_for_actor.pin_config
	local pin_direction = active_listener_for_actor.pin_direction
	local pin_to_normal_dot = Vector3.dot(pin_direction, collision_normal_inverted)
	local pin_direction_to_surface_normal_margin = pin_config and pin_config.pin_direction_to_surface_normal_margin or DEFAULT_PIN_DIRECTION_TO_SURFACE_NORMAL_MARGIN
	local is_surface_normal_within_margin = pin_direction_to_surface_normal_margin <= pin_to_normal_dot

	if not is_surface_normal_within_margin then
		return
	end

	local pin_config = active_listener_for_actor.pin_config
	local ragdoll_actor_position = Actor.position(ragdoll_actor)
	local global_anchor_direction = Vector3.normalize(ragdoll_actor_position - collision_position)

	self:create_joint_between_actors_at_position(ragdoll_unit, ragdoll_actor, touching_unit, touching_actor, collision_position, global_anchor_direction, pin_config)
	self:stop_listening_for_pinning(ragdoll_unit, ragdoll_actor)

	self._num_pins_created = self._num_pins_created + 1
end

RagdollPinningManager.create_joint_between_actors_at_position = function (self, ragdoll_unit, ragdoll_actor, target_unit, target_actor, global_anchor_position, global_anchor_direction, pin_config)
	local active_joints_by_unit = self._active_joints_by_unit[ragdoll_unit]
	local active_joint_for_actor = active_joints_by_unit and active_joints_by_unit[ragdoll_actor] or nil

	if active_joint_for_actor then
		return
	end

	local physics_world = self._physics_world
	local break_force = pin_config and pin_config.break_force or DEFAULT_JOINT_BREAK_FORCE
	local joint_reference = PhysicsWorld.create_fixed_joint(physics_world, ragdoll_actor, target_actor, "global_anchor", global_anchor_position, "global_axis", global_anchor_direction, "max_force", break_force)

	if not self._active_joints_by_unit[ragdoll_unit] then
		self._active_joints_by_unit[ragdoll_unit] = Script.new_map(2)
	end

	self._active_joints_by_unit[ragdoll_unit][ragdoll_actor] = joint_reference
end

RagdollPinningManager.destroy_joint = function (self, ragdoll_unit, ragdoll_actor)
	local active_joints_by_unit = self._active_joints_by_unit[ragdoll_unit]
	local active_joint_for_actor = active_joints_by_unit and active_joints_by_unit[ragdoll_actor] or nil

	if not active_joint_for_actor then
		return
	end

	local physics_world = self._physics_world

	PhysicsWorld.destroy_joint(physics_world, active_joint_for_actor)

	active_joints_by_unit[ragdoll_actor] = nil
end

RagdollPinningManager.update = function (self, dt, t)
	if t >= self._next_listeners_update_t then
		self._next_listeners_update_t = t + COLLISION_LISTENER_END_TIME_CHECK_INTERVAL

		local active_listeners_by_unit = self._active_listeners_by_unit

		for unit, listening_actors in pairs(active_listeners_by_unit) do
			for actor, listener_data in pairs(listening_actors) do
				local listener_end_t = listener_data.listener_end_t

				if not ALIVE[unit] or listener_end_t <= t then
					self:stop_listening_for_pinning(unit, actor)

					listening_actors[actor] = nil
				end
			end
		end
	end

	if t >= self._next_active_joints_flush_check_t then
		self._next_active_joints_flush_check_t = t + ACTIVE_JOINTS_FLUSH_CHECK_INTERVAL

		local physics_world = self._physics_world
		local active_joints_by_unit = self._active_joints_by_unit

		for unit, active_joints in pairs(active_joints_by_unit) do
			for actor, joint_reference in pairs(active_joints) do
				local joint_status = PhysicsWorld.joint_status(physics_world, joint_reference)

				if joint_status == "broken" or joint_status == "deleted" then
					PhysicsWorld.destroy_joint(physics_world, joint_reference)

					active_joints[actor] = nil
				end
			end
		end
	end
end

RagdollPinningManager.send_telemetry_data = function (self)
	local local_player = Managers.player:local_player(1)

	if local_player then
		Managers.telemetry_events:client_mission_pinning_data(local_player, self._num_pins_created)
	end
end

RagdollPinningManager.stop_listeners_and_destroy_joint_for_actor = function (self, unit, actor)
	self:stop_listening_for_pinning(unit, actor)
	self:destroy_joint(unit, actor)
end

RagdollPinningManager.stop_listeners_and_destroy_joints_for_unit = function (self, unit)
	local physics_world = self._physics_world
	local active_listeners_for_unit = self._active_listeners_by_unit[unit]

	if active_listeners_for_unit then
		for actor, listener_data in pairs(active_listeners_for_unit) do
			self:stop_listening_for_pinning(unit, actor)
			table.clear(listener_data)
		end

		table.clear(active_listeners_for_unit)

		self._active_listeners_by_unit[unit] = nil
	end

	local active_joints_for_unit = self._active_joints_by_unit[unit]

	if active_joints_for_unit then
		for actor, joint_reference in pairs(active_joints_for_unit) do
			PhysicsWorld.destroy_joint(physics_world, joint_reference)
		end

		table.clear(active_joints_for_unit)

		self._active_joints_by_unit[unit] = nil
	end
end

RagdollPinningManager.removed_ragdoll = function (self, unit)
	self:stop_listeners_and_destroy_joints_for_unit(unit)
end

RagdollPinningManager.mission_cleanup = function (self)
	self:_cleanup()
end

RagdollPinningManager.destroy = function (self)
	self:_cleanup()
end

RagdollPinningManager._cleanup = function (self)
	local active_listeners_by_unit = self._active_listeners_by_unit

	if active_listeners_by_unit then
		for unit, listening_actors in pairs(active_listeners_by_unit) do
			for actor, listener_data in pairs(listening_actors) do
				self:stop_listening_for_pinning(unit, actor)
			end

			table.clear(listening_actors)
		end

		table.clear(active_listeners_by_unit)
	end

	local physics_world = self._physics_world
	local active_joints_by_unit = self._active_joints_by_unit

	if active_joints_by_unit then
		for unit, active_joints in pairs(active_joints_by_unit) do
			for actor, joint_reference in pairs(active_joints) do
				PhysicsWorld.destroy_joint(physics_world, joint_reference)
			end

			table.clear(active_joints)
		end

		table.clear(active_joints_by_unit)
	end
end

return RagdollPinningManager
