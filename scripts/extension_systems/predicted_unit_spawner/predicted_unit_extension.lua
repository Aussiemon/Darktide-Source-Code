-- chunkname: @scripts/extension_systems/predicted_unit_spawner/predicted_unit_extension.lua

local EffectTemplates = require("scripts/settings/fx/effect_templates")
local PredictedUnitExtension = class("PredictedUnitExtension")

PredictedUnitExtension.init = function (self, extension_init_context, unit, extension_init_data)
	local world = extension_init_context.world

	self._world = world
	self._unit = unit
	self._owner_system = extension_init_context.owner_system
	self._owner_peer_id = extension_init_data.owner_peer_id
	self._owner_local_player_id = extension_init_data.owner_local_player_id
	self._action_component_name = extension_init_data.action_component_name
	self._action_component_context_id = extension_init_data.action_component_context_id
	self._resolve_position = nil
	self._resolve_rotation = nil
	self._consumed = false
	self._start_job_on_resolve = extension_init_data.start_job_on_resolve
	self._locomotion_owns_transform = extension_init_data.locomotion_owns_transform
	self._is_server = extension_init_context.is_server
	self._unit_tbl = {
		unit,
	}
	self._sfx_played = false
	self._sfx = extension_init_data.sfx or {}
	self._vfx = extension_init_data.vfx or {}
	self._effect_template_name = extension_init_data.effect_template and extension_init_data.effect_template.name or nil
	self._effect_template_source_name = extension_init_data.effect_template and extension_init_data.effect_template.source_name or nil
	self._looping_vfx_ids = {}
	self._fx_system = Managers.state.extension:system("fx_system")

	if not DEDICATED_SERVER then
		Unit.take_visibility_snapshot(self._unit_tbl)
		Unit.set_unit_visibility(unit, false, true)
	end
end

PredictedUnitExtension.extensions_ready = function (self)
	self:_set_updates_enabled(false)
	self._owner_system:disable_update_function(self._unit, "update", "PredictedUnitExtension_disabled")

	if self._locomotion_owns_transform then
		self._locomotion_extension = ScriptUnit.extension(self._unit, "locomotion_system")
	end
end

PredictedUnitExtension.owner_peer_id = function (self)
	return self._owner_peer_id
end

PredictedUnitExtension.owner_local_player_id = function (self)
	return self._owner_local_player_id
end

PredictedUnitExtension.action_component_name = function (self)
	return self._action_component_name
end

PredictedUnitExtension.action_component_context_id = function (self)
	return self._action_component_context_id
end

PredictedUnitExtension.server_consumed = function (self, position, rotation)
	self._resolve_position = Vector3Box(position)
	self._resolve_rotation = QuaternionBox(rotation)

	Unit.set_local_position(self._unit, 1, position)
	Unit.set_local_rotation(self._unit, 1, rotation)

	if not DEDICATED_SERVER then
		Unit.restore_visibility_snapshot(self._unit_tbl)
	end

	self._consumed = true

	self:_set_updates_enabled(true)

	if self._sfx.on_resolve then
		self._fx_system:trigger_wwise_event(self._sfx.on_resolve, nil, self._unit)
	end

	local effect_template_name = self._effect_template_name

	if effect_template_name then
		local effect_template = EffectTemplates[effect_template_name]
		local fx_system = self._fx_system
		local node = Unit.has_node(self._unit, self._effect_template_source_name) and Unit.node(self._unit, self._effect_template_source_name) or 1
		local node_position = Unit.world_position(self._unit, node)

		self._effect_id = fx_system:start_template_effect(effect_template, self._unit, nil, node_position)
	end

	if not DEDICATED_SERVER then
		local vfx = self._vfx
		local on_resolve_vfx = vfx.on_resolve_vfx

		if on_resolve_vfx then
			self:_start_vfx(position, rotation, on_resolve_vfx.particle_name, on_resolve_vfx.node_name)
		end

		self:_start_looping_vfx(position, rotation)
	end

	if self._start_job_on_resolve then
		Managers.state.unit_job:start_registered_job(self._unit)
	end
end

PredictedUnitExtension.client_consumed = function (self, position, rotation)
	Unit.set_local_position(self._unit, 1, position)
	Unit.set_local_rotation(self._unit, 1, rotation)
	Unit.restore_visibility_snapshot(self._unit_tbl)

	self._consumed = true

	self:_try_start_update()

	local locomotion_extension = self._locomotion_extension

	if locomotion_extension then
		locomotion_extension:set_pre_launch_transform(position, rotation)
	end

	if not DEDICATED_SERVER then
		local vfx = self._vfx
		local on_resolve_vfx = vfx.on_resolve_vfx

		if on_resolve_vfx then
			self:_start_vfx(position, rotation, on_resolve_vfx.particle_name, on_resolve_vfx.node_name)
		end

		self:_start_looping_vfx(position, rotation)
	end
end

PredictedUnitExtension.consumed = function (self)
	return self._consumed
end

PredictedUnitExtension.client_unconsume = function (self)
	if self._consumed then
		self._consumed = false

		self:_try_stop_update()
		Unit.take_visibility_snapshot(self._unit_tbl)
		Unit.set_unit_visibility(self._unit, false, true)
		self:_stop_looping_vfx()
	end
end

PredictedUnitExtension.resolve_transform = function (self, wanted_position, wanted_rotation)
	self._resolve_position = Vector3Box(wanted_position)
	self._resolve_rotation = QuaternionBox(wanted_rotation)

	Unit.restore_visibility_snapshot(self._unit_tbl)
	self:_try_start_update()

	local locomotion_extension = self._locomotion_extension

	if locomotion_extension then
		locomotion_extension:set_pre_launch_transform(wanted_position, wanted_rotation)
	end

	if self._start_job_on_resolve then
		Managers.state.unit_job:start_registered_job(self._unit)
	end
end

PredictedUnitExtension.resolved_transform = function (self)
	return self._resolve_position, self._resolve_rotation
end

PredictedUnitExtension.update = function (self, unit, dt, t)
	local wanted_position = self._resolve_position:unbox()
	local wanted_rotation = self._resolve_rotation:unbox()
	local SPEED = 0.2
	local ANGULAR_SPEED = 0.2
	local diff = wanted_position - Unit.local_position(self._unit, 1)
	local distance = Vector3.length(diff)
	local angle = Quaternion.angle(Unit.local_rotation(self._unit, 1), wanted_rotation)
	local movement_this_frame = SPEED * dt
	local rotation_this_frame = ANGULAR_SPEED * dt

	if distance <= movement_this_frame and angle <= rotation_this_frame then
		Unit.set_local_position(self._unit, 1, wanted_position)
		Unit.set_local_rotation(self._unit, 1, wanted_rotation)
		self._owner_system:disable_update_function(self._unit, "update", "PredictedUnitExtension_disabled")

		return
	end

	Unit.set_local_position(self._unit, 1, Unit.local_position(self._unit, 1) + Vector3.normalize(wanted_position - Unit.local_position(self._unit, 1)) * movement_this_frame)

	if angle > math.kinda_small then
		Unit.set_local_rotation(self._unit, 1, Quaternion.lerp(Unit.local_rotation(self._unit, 1), wanted_rotation, rotation_this_frame / angle))
	end
end

PredictedUnitExtension._try_start_update = function (self)
	if self._consumed then
		self:_set_updates_enabled(true)

		if self._resolve_position and not self._locomotion_owns_transform then
			self._owner_system:enable_update_function(self._unit, "update", "PredictedUnitExtension_disabled")
		end
	end
end

PredictedUnitExtension._try_stop_update = function (self)
	if not self._consumed then
		self:_set_updates_enabled(false)
		self._owner_system:disable_update_function(self._unit, "update", "PredictedUnitExtension_disabled")
	elseif not self._resolve_position then
		self._owner_system:disable_update_function(self._unit, "update", "PredictedUnitExtension_disabled")
	end
end

PredictedUnitExtension._set_updates_enabled = function (self, enabled)
	local extension_manager = Managers.state.extension
	local extensions = ScriptUnit.extensions(self._unit)

	for system_name, extension in pairs(extensions) do
		if extension.__class_name then
			local system = extension_manager:system(system_name)

			if enabled then
				system:enable_update_functions(self._unit, "PredictedUnitExtension_pre_resolve")
			else
				system:disable_update_functions(self._unit, "PredictedUnitExtension_pre_resolve")
			end
		end
	end
end

PredictedUnitExtension._start_vfx = function (self, position, rotation, particles_name, node_name)
	local unit = self._unit
	local world = self._world

	if not particles_name then
		return
	end

	local spawn_position = position
	local target_node_index = node_name and Unit.node(unit, node_name) or 1

	if node_name then
		local target_node_local_position = Unit.local_position(unit, target_node_index)

		spawn_position = position + Quaternion.rotate(rotation, target_node_local_position)
	end

	local burst_vfx_effect_id = World.create_particles(world, particles_name, spawn_position, Quaternion.identity())

	self._burst_vfx_effect_id = burst_vfx_effect_id
end

PredictedUnitExtension._start_looping_vfx = function (self, position, rotation)
	local unit = self._unit
	local world = self._world
	local looping_vfx = self._vfx.looping

	if not looping_vfx then
		return
	end

	for _, vfx_data in ipairs(looping_vfx) do
		local vfx_name = vfx_data.vfx_name
		local node_name = vfx_data.node_name
		local link_to_unit = vfx_data.link_to_unit
		local spawn_position = position
		local target_node_index = node_name and Unit.node(unit, node_name) or 1

		if node_name then
			local target_node_local_position = Unit.local_position(unit, target_node_index)

			spawn_position = position + Quaternion.rotate(rotation, target_node_local_position)
		end

		local active_status_effect_id = World.create_particles(world, vfx_name, spawn_position, Quaternion.identity())

		if link_to_unit then
			local orphaned_policy = vfx_data.orphaned_policy or "destroy"

			World.link_particles(self._world, active_status_effect_id, unit, target_node_index, Matrix4x4.identity(), orphaned_policy)
		end

		table.insert(self._looping_vfx_ids, active_status_effect_id)
	end
end

PredictedUnitExtension._stop_looping_vfx = function (self)
	local world = self._world
	local active_looping_vfx_ids = self._looping_vfx_ids

	for _, vfx_id in ipairs(active_looping_vfx_ids) do
		World.destroy_particles(world, vfx_id)
	end

	table.clear(active_looping_vfx_ids)
end

PredictedUnitExtension.destroy = function (self)
	if self._sfx.on_destroy then
		self._fx_system:trigger_wwise_event(self._sfx.on_destroy, nil, self._unit)
	end

	if not DEDICATED_SERVER then
		self:_stop_looping_vfx()

		local vfx = self._vfx
		local on_destroy_vfx = vfx.on_destroy_vfx

		if on_destroy_vfx then
			local unit = self._unit

			if ALIVE[unit] then
				local position = Unit.world_position(unit, 1)
				local rotation = Unit.world_rotation(unit, 1)

				self:_start_vfx(position, rotation, on_destroy_vfx.particle_name, on_destroy_vfx.node_name)
			end
		end
	end

	if self._effect_id then
		local fx_system = self._fx_system

		fx_system:stop_template_effect(self._effect_id)
	end
end

return PredictedUnitExtension
