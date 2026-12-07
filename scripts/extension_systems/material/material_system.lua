-- chunkname: @scripts/extension_systems/material/material_system.lua

local MaterialSystem = class("MaterialSystem", "ExtensionSystemBase")

MaterialSystem.init = function (self, ...)
	MaterialSystem.super.init(self, ...)

	local query_by_id = {}

	self._query_by_id = query_by_id

	local async_state = {
		alive = true,
	}

	self._async_state = async_state

	local function cb(id, ...)
		if not async_state.alive then
			return
		end

		query_by_id[id](...)

		query_by_id[id] = nil
	end

	self._deferred_raycast = PhysicsWorld.make_raycast(self._physics_world, cb, "closest", "types", "both", "collision_filter", "filter_ground_material_check")
	self._instant_raycast = PhysicsWorld.make_raycast(self._physics_world, "closest", "types", "both", "collision_filter", "filter_ground_material_check")
end

MaterialSystem.cast_material = function (self, from, to, optional_cb)
	local direction, range = Vector3.direction_length(to - from)

	if range < math.small then
		return
	end

	if optional_cb then
		local id = self._deferred_raycast:cast(from, direction, range)

		self._query_by_id[id] = optional_cb
	else
		return self._instant_raycast:cast(from, direction, range)
	end
end

MaterialSystem.destroy = function (self)
	self._async_state.alive = false
end

return MaterialSystem
