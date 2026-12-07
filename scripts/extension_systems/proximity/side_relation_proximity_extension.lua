-- chunkname: @scripts/extension_systems/proximity/side_relation_proximity_extension.lua

require("scripts/extension_systems/proximity/side_relation_gameplay_logic/proximity_area_buff_drone")
require("scripts/extension_systems/proximity/side_relation_gameplay_logic/proximity_broker_stimm_field")
require("scripts/extension_systems/proximity/side_relation_gameplay_logic/proximity_buff")
require("scripts/extension_systems/proximity/side_relation_gameplay_logic/proximity_dauntless_area_buff_drone")
require("scripts/extension_systems/proximity/side_relation_gameplay_logic/proximity_heal")
require("scripts/extension_systems/proximity/side_relation_gameplay_logic/proximity_shock_mine")

local JobInterface = require("scripts/managers/unit_job/job_interface")
local Proximity = require("scripts/utilities/proximity")
local Side = require("scripts/extension_systems/side/side")
local SIDE_RELATION_TYPES = Side.SIDE_RELATION_TYPES
local SideRelationProximityExtension = class("SideRelationProximityExtension")

SideRelationProximityExtension.init = function (self, extension_init_context, unit, extension_init_data, ...)
	self._unit = unit
	self._broadphase = extension_init_data.broadphase
	self._side_extension = ScriptUnit.extension(unit, "side_system")

	local side_name = self._side_extension.side:name()
	local owner_unit_or_nil = extension_init_data.owner_unit_or_nil

	self._proximity_context = {
		side_system = Managers.state.extension:system("side_system"),
		physics_world = extension_init_context.physics_world,
		owner_unit_or_nil = owner_unit_or_nil,
	}

	local relation_data = {}

	self._relation_data = relation_data
	self._logic_context = {
		unit = unit,
		side_name = side_name,
		world = extension_init_context.world,
		physics_world = extension_init_context.physics_world,
	}
	self._job_logic = nil
	self._proximity_notification_listeners = {}

	local relation_init_data = extension_init_data.relation_init_data

	for relation_name, init_data in pairs(relation_init_data) do
		local data = self:_initialize_relation(relation_name, init_data, owner_unit_or_nil)

		relation_data[relation_name] = data
	end
end

SideRelationProximityExtension.on_unit_id_resolved = function (self)
	for _, data in pairs(self._relation_data) do
		local data_logic = data.logic
		local num_logic = data.num_logic

		for ii = 1, num_logic do
			local logic = data_logic[ii]

			if logic.on_unit_id_resolved then
				logic:on_unit_id_resolved()
			end
		end
	end
end

SideRelationProximityExtension.destroy = function (self)
	for relation_name, data in pairs(self._relation_data) do
		local data_logic = data.logic
		local num_logic = data.num_logic

		for ii = 1, num_logic do
			local logic = data_logic[ii]

			if logic.destroy then
				logic:destroy()
			end
		end
	end

	local job_logic = self._job_logic

	if job_logic then
		Managers.state.unit_job:unregister_job(self._unit)
	end
end

SideRelationProximityExtension._initialize_relation = function (self, relation_name, relation_init_data, owner_unit_or_nil)
	local logic = {}
	local proximity_query_enabled = not relation_init_data.conditional_job_proximity_check_function or relation_init_data.conditional_job_proximity_check_function(owner_unit_or_nil, relation_init_data.proximity_check_params)
	local proximity_query_function_name = relation_init_data.proximity_query_function or "check_proximity_of_position"
	local proximity_query_function = Proximity[proximity_query_function_name]
	local data = {
		num_in_proximity = 0,
		num_logic = 0,
		proximity_query_enabled = proximity_query_enabled,
		proximity_query_function = proximity_query_function,
		units_in_proximity = {},
		proximity_scratchpad = {},
		temp = {},
		stickiness_table = {},
		proximity_check_params = relation_init_data.proximity_check_params,
		stickiness_limit = relation_init_data.stickiness_limit,
		stickiness_time = relation_init_data.stickiness_time,
		logic = logic,
		owner_unit_or_nil = owner_unit_or_nil,
	}
	local logic_context = self._logic_context
	local logic_configuration = relation_init_data.logic
	local num_logic = #logic_configuration

	for ii = 1, num_logic do
		local logic_config = logic_configuration[ii]
		local logic_class_name = logic_config.class_name
		local init_data = logic_config.init_data
		local class_object = CLASSES[logic_class_name]
		local class_instance = class_object:new(logic_context, init_data, owner_unit_or_nil, data)

		logic[ii] = class_instance

		if logic_config.use_as_job then
			self:_initialize_job(class_instance)
		end
	end

	data.num_logic = num_logic

	return data
end

SideRelationProximityExtension._initialize_job = function (self, logic_class)
	self._job_logic = logic_class
end

SideRelationProximityExtension.update = function (self, unit, dt, t)
	self:_update_unit_alive_check(unit, dt, t)
	self:_update_proximity(unit, dt, t)
	self:_update_logic(unit, dt, t)
end

SideRelationProximityExtension.start_job = function (self)
	for relation_name, data in pairs(self._relation_data) do
		local data_logic = data.logic
		local num_logic = data.num_logic

		for ii = 1, num_logic do
			local logic = data_logic[ii]
			local is_job = logic == self._job_logic

			if logic.start_job then
				logic:start_job(is_job)
			end
		end
	end
end

SideRelationProximityExtension.is_job_completed = function (self)
	return self._job_logic:is_job_completed()
end

SideRelationProximityExtension.cancel_job = function (self)
	return self._job_logic:cancel_job()
end

SideRelationProximityExtension.is_job_canceled = function (self)
	return self._job_logic:is_job_canceled()
end

SideRelationProximityExtension.has_job = function (self)
	local logic = self._job_logic

	return not not logic, logic
end

SideRelationProximityExtension.subscribe_proximity_notifications = function (self, unit, on_enter_callback, on_exit_callback)
	self._proximity_notification_listeners[unit] = {
		on_enter_callback = on_enter_callback,
		on_exit_callback = on_exit_callback,
	}
end

SideRelationProximityExtension.unsubscribe_proximity_notifications = function (self, unit)
	self._proximity_notification_listeners[unit] = nil
end

local dead_units = {}

SideRelationProximityExtension._update_unit_alive_check = function (self, unit, dt, t)
	local ALIVE = ALIVE
	local proximity_notification_listeners = self._proximity_notification_listeners

	for relation_name, data in pairs(self._relation_data) do
		local num_dead_units = 0
		local units_in_proximity = data.units_in_proximity
		local stickiness_table = data.stickiness_table

		for proximity_unit, _ in pairs(units_in_proximity) do
			if not ALIVE[proximity_unit] then
				num_dead_units = num_dead_units + 1
				dead_units[num_dead_units] = proximity_unit
			end
		end

		for jj = 1, num_dead_units do
			local dead_unit = dead_units[jj]

			units_in_proximity[dead_unit] = nil
			stickiness_table[dead_unit] = nil

			local data_logic = data.logic
			local num_logic = data.num_logic

			for ii = 1, num_logic do
				local logic = data_logic[ii]

				logic:unit_in_proximity_deleted(dead_unit)
			end

			for listener_unit, callbacks in pairs(proximity_notification_listeners) do
				if callbacks.on_exit_callback then
					callbacks.on_exit_callback(relation_name, t, dead_unit)
				end
			end
		end

		data.num_in_proximity = data.num_in_proximity - num_dead_units
	end
end

SideRelationProximityExtension._update_proximity = function (self, unit, dt, t)
	local broadphase = self._broadphase
	local side = self._side_extension.side
	local proximity_context = self._proximity_context
	local proximity_notification_listeners = self._proximity_notification_listeners

	for relation_name, data in pairs(self._relation_data) do
		local proximity_query_enabled = data.proximity_query_enabled

		if not proximity_query_enabled then
			-- Nothing
		else
			local proximity_query_function = data.proximity_query_function
			local relation_side_names = side:relation_side_names(relation_name)
			local proximity_check_params = data.proximity_check_params
			local stickiness_limit = data.stickiness_limit
			local stickiness_time = data.stickiness_time
			local current_in_proximity = data.temp
			local prev_in_proximity = data.units_in_proximity
			local stickiness_table = data.stickiness_table
			local proximity_scratchpad = data.proximity_scratchpad

			local function filter_function(filter_unit)
				return filter_unit ~= unit
			end

			Proximity.check_sticky_proximity(proximity_context, proximity_scratchpad, unit, relation_side_names, proximity_check_params, current_in_proximity, proximity_query_function, filter_function, broadphase, stickiness_limit, stickiness_time, stickiness_table, prev_in_proximity, dt)

			local data_logic = data.logic
			local num_logic = data.num_logic
			local num_in_proximity = data.num_in_proximity

			for exit_unit, _ in pairs(prev_in_proximity) do
				local in_proximity = current_in_proximity[exit_unit]

				if not in_proximity then
					for ii = 1, num_logic do
						local logic = data_logic[ii]

						if logic.unit_left_proximity ~= nil then
							logic:unit_left_proximity(t, exit_unit)
						end
					end

					for listener_unit, callbacks in pairs(proximity_notification_listeners) do
						if callbacks.on_exit_callback then
							callbacks.on_exit_callback(relation_name, t, exit_unit)
						end
					end

					num_in_proximity = num_in_proximity - 1
				end
			end

			for enter_unit, context in pairs(current_in_proximity) do
				local was_in_proximity = prev_in_proximity[enter_unit]

				if not was_in_proximity then
					for ii = 1, num_logic do
						local logic = data_logic[ii]

						if logic.unit_entered_proximity ~= nil then
							logic:unit_entered_proximity(t, enter_unit, context)
						end
					end

					for listener_unit, callbacks in pairs(proximity_notification_listeners) do
						if callbacks.on_enter_callback then
							callbacks.on_enter_callback(relation_name, t, enter_unit)
						end
					end

					num_in_proximity = num_in_proximity + 1
				elseif was_in_proximity ~= context then
					for ii = 1, num_logic do
						local logic = data_logic[ii]

						if logic.unit_proximity_context_changed ~= nil then
							logic:unit_proximity_context_changed(t, enter_unit, context)
						end
					end
				end
			end

			data.units_in_proximity = current_in_proximity

			table.clear(prev_in_proximity)

			data.temp = prev_in_proximity
			data.num_in_proximity = num_in_proximity
		end
	end
end

SideRelationProximityExtension._update_logic = function (self, unit, dt, t)
	for relation_name, data in pairs(self._relation_data) do
		local data_logic = data.logic
		local num_logic = data.num_logic

		for ii = 1, num_logic do
			local logic = data_logic[ii]
			local job_logic = logic == self._job_logic

			if logic.update then
				logic:update(dt, t, job_logic)
			end
		end
	end
end

implements(SideRelationProximityExtension, JobInterface)

return SideRelationProximityExtension
