-- chunkname: @scripts/extension_systems/fx/utilities/effect_templates_handler.lua

local EffectTemplatesHandler = class("EffectTemplatesHandler")

EffectTemplatesHandler.init = function (self, effect_template_handler_type, max_num_template_effects, allow_template_effects_life_time)
	self._effect_template_handler_id = effect_template_handler_type
	self._max_num_template_effects = max_num_template_effects
	self._allow_template_effects_life_time = allow_template_effects_life_time

	local template_effects = Script.new_array(max_num_template_effects)

	for i = 1, max_num_template_effects do
		template_effects[i] = {
			global_effect_id = nil,
			is_running = false,
			optional_node = nil,
			optional_player_owner_unit = nil,
			optional_unit = nil,
			template = nil,
			buffer_index = i,
			template_data = {},
			optional_position = Vector3Box(Vector3.invalid_vector()),
		}
	end

	self._template_effects = template_effects
	self._running_template_effects = Script.new_array(max_num_template_effects)
	self._next_global_effect_id = 0
	self._num_running_template_effects_by_template_name = Script.new_map(8)
	self._shared_running_template_effect_data_by_template_name = Script.new_map(8)
end

EffectTemplatesHandler.has_running_effect_with_global_id = function (self, global_effect_id)
	local template_effects = self._template_effects
	local buffer_index = global_effect_id % self._max_num_template_effects + 1
	local template_effect = template_effects[buffer_index]

	return template_effect.template ~= nil
end

EffectTemplatesHandler.has_running_template_of_name = function (self, unit, template_name, optional_player_owner_unit)
	local running_template_effects = self._running_template_effects

	for i = 1, #running_template_effects do
		local template_effect = running_template_effects[i]
		local template = template_effect.template

		if template_effect.optional_unit == unit and template.name == template_name and (not optional_player_owner_unit or optional_player_owner_unit == template_effect.optional_player_owner_unit) then
			return true
		end
	end

	return false
end

EffectTemplatesHandler.add_template_effect = function (self, unit_to_particle_group_lookup, template_context, template, optional_unit, optional_node_idx, optional_position, optional_player_owner_unit, optional_target_unit, optional_target_node_idx)
	local template_name = template.name
	local buffer_index, template_effect
	local max_num_template_effects = self._max_num_template_effects
	local global_effect_id, template_effects = self._next_global_effect_id, self._template_effects

	for i = 1, max_num_template_effects do
		buffer_index = global_effect_id % max_num_template_effects + 1
		template_effect = template_effects[buffer_index]

		if not template_effect.is_running then
			break
		elseif i < max_num_template_effects then
			global_effect_id = global_effect_id + 1
		end
	end

	if template_effect.is_running then
		local global_effect_id_to_stop = template_effect.global_effect_id

		self:remove_template_effect(template_context, global_effect_id_to_stop)
	end

	self:_start_template_effect(global_effect_id, unit_to_particle_group_lookup, template_context, template_effect, template, optional_unit, optional_node_idx, optional_position, optional_player_owner_unit, optional_target_unit, optional_target_node_idx)

	self._next_global_effect_id = global_effect_id + 1

	local template_id = NetworkLookup.effect_templates[template_name]
	local optional_unit_id = Managers.state.unit_spawner:game_object_id(optional_unit)
	local optional_player_owner_unit_id = Managers.state.unit_spawner:game_object_id(optional_player_owner_unit)
	local optional_target_unit_id = Managers.state.unit_spawner:game_object_id(optional_target_unit)
	local effect_template_handler_lookup_id = NetworkLookup.effect_template_handler[self._effect_template_handler_id]

	Managers.state.game_session:send_rpc_clients("rpc_start_template_effect", effect_template_handler_lookup_id, buffer_index, template_id, optional_unit_id, optional_node_idx, optional_position, optional_player_owner_unit_id, optional_target_unit_id, optional_target_node_idx)

	return global_effect_id
end

EffectTemplatesHandler.start_template_effect_from_rpc = function (self, unit_to_particle_group_lookup, template_context, buffer_index, template, optional_unit, optional_node_idx, optional_position, optional_player_owner_unit, optional_target_unit, optional_target_node_idx)
	local template_effects = self._template_effects
	local template_effect = template_effects[buffer_index]

	self:_start_template_effect(nil, unit_to_particle_group_lookup, template_context, template_effect, template, optional_unit, optional_node_idx, optional_position, optional_player_owner_unit, optional_target_unit, optional_target_node_idx)
end

EffectTemplatesHandler._start_template_effect = function (self, global_effect_id, unit_to_particle_group_lookup, template_context, template_effect, template, optional_unit, optional_node_idx, optional_position, optional_player_owner_unit, optional_target_unit, optional_target_node_idx)
	local template_data = template_effect.template_data

	template_data.unit, template_data.node, template_data.position, template_data.player_owner_unit, template_data.target_unit, template_data.target_node = optional_unit, optional_node_idx, optional_position, optional_player_owner_unit, optional_target_unit, optional_target_node_idx

	if GameParameters.destroy_unmanaged_particles and optional_unit then
		local particle_group_id_or_nil = unit_to_particle_group_lookup[optional_unit]

		template_data.particle_group = particle_group_id_or_nil
	end

	local template_effect_name = template.name
	local shared_running_template_effect_data_by_template_name = self._shared_running_template_effect_data_by_template_name
	local num_running_template_effects = self._num_running_template_effects_by_template_name[template_effect_name] or 0

	if num_running_template_effects == 0 then
		if not shared_running_template_effect_data_by_template_name[template_effect_name] then
			shared_running_template_effect_data_by_template_name[template_effect_name] = {}
		end

		if template.on_first_instance_start then
			template.on_first_instance_start(shared_running_template_effect_data_by_template_name[template_effect_name], template_context)
		end
	end

	self._num_running_template_effects_by_template_name[template_effect_name] = num_running_template_effects + 1

	local owner_unit_or_nil = optional_unit

	template.start(template_data, template_context, owner_unit_or_nil, shared_running_template_effect_data_by_template_name[template_effect_name])

	if optional_position then
		template_effect.optional_position:store(optional_position)
	end

	template_effect.template = template
	template_effect.optional_unit = optional_unit
	template_effect.optional_node_idx = optional_node_idx
	template_effect.optional_player_owner_unit = optional_player_owner_unit
	template_effect.optional_target_unit = optional_target_unit
	template_effect.optional_target_node_idx = optional_target_node_idx
	template_effect.global_effect_id = global_effect_id

	if optional_unit then
		template_effect.destroy_listener = Managers.state.unit_spawner:add_destroy_listener(optional_unit, function ()
			if template_context.is_server then
				self:remove_template_effect(template_context, global_effect_id)
			else
				self:stop_template_effect(template_context, template_effect, template)
			end
		end)
	end

	template_effect.is_running, template_effect.template = true, template

	local running_template_effects = self._running_template_effects

	running_template_effects[#running_template_effects + 1] = template_effect
end

EffectTemplatesHandler.remove_template_effect = function (self, template_context, global_effect_id)
	local template_effects = self._template_effects
	local buffer_index = global_effect_id % self._max_num_template_effects + 1
	local template_effect = template_effects[buffer_index]

	if template_effect.global_effect_id ~= global_effect_id then
		return
	end

	local template = template_effect.template
	local player_owner_unit = template_effect.optional_player_owner_unit

	self:stop_template_effect(template_context, template_effect, template)

	local effect_template_handler_lookup_id = NetworkLookup.effect_template_handler[self._effect_template_handler_id]

	Managers.state.game_session:send_rpc_clients("rpc_stop_template_effect", effect_template_handler_lookup_id, buffer_index)
end

EffectTemplatesHandler.stop_template_effect_from_rpc = function (self, template_context, buffer_index)
	local template_effects = self._template_effects
	local template_effect = template_effects[buffer_index]

	if template_effect.is_running then
		local template = template_effect.template

		self:stop_template_effect(template_context, template_effect, template)
	end
end

EffectTemplatesHandler.stop_template_effect = function (self, template_context, template_effect, template)
	local template_effect_name = template.name
	local template_data = template_effect.template_data
	local shared_template_data = self._shared_running_template_effect_data_by_template_name[template_effect_name]

	template.stop(template_data, template_context, shared_template_data)

	local num_running_template_effects = self._num_running_template_effects_by_template_name[template_effect_name]

	if num_running_template_effects == 1 then
		if template.on_last_instance_stop then
			template.on_last_instance_stop(shared_template_data, template_context)
		end

		table.clear(shared_template_data)
	end

	self._num_running_template_effects_by_template_name[template_effect_name] = num_running_template_effects - 1

	if template_effect.destroy_listener then
		Managers.state.unit_spawner:remove_destroy_listener(template_effect.optional_unit, template_effect.destroy_listener)

		template_effect.destroy_listener = nil
	end

	template_effect.optional_position:store(Vector3.invalid_vector())

	template_effect.optional_unit = nil
	template_effect.optional_node_idx = nil
	template_effect.optional_player_owner_unit = nil
	template_effect.optional_target_unit = nil
	template_effect.optional_target_node_idx = nil
	template_effect.global_effect_id = nil

	table.clear(template_data)

	template_effect.is_running, template_effect.template = false

	local running_template_effects = self._running_template_effects
	local index_to_remove = table.index_of(running_template_effects, template_effect)

	table.swap_delete(running_template_effects, index_to_remove)
end

EffectTemplatesHandler.release_ownership = function (self, template_context, global_effect_id)
	local template_effects = self._template_effects
	local buffer_index = global_effect_id % self._max_num_template_effects + 1
	local template_effect = template_effects[buffer_index]

	if template_effect.global_effect_id ~= global_effect_id then
		return
	end

	local template = template_effect.template
	local effect_template_handler_lookup_id = NetworkLookup.effect_template_handler[self._effect_template_handler_id]

	if template.exiting then
		template_effect.template_data.is_exiting = true

		Managers.state.game_session:send_rpc_clients("rpc_release_template_effect_ownership", effect_template_handler_lookup_id, buffer_index)
	else
		self:stop_template_effect(template_context, template_effect, template)
		Managers.state.game_session:send_rpc_clients("rpc_stop_template_effect", effect_template_handler_lookup_id, buffer_index)
	end
end

EffectTemplatesHandler.release_ownership_from_rpc = function (self, template_context, buffer_index)
	local template_effects = self._template_effects
	local template_effect = template_effects[buffer_index]
	local template = template_effect.template

	if not template then
		return
	end

	if template.exiting then
		template_effect.template_data.is_exiting = true
	else
		self:stop_template_effect(template_context, template_effect, template)
	end
end

local _effects_to_stop = {}
local _unique_effects_updated = {}

EffectTemplatesHandler.update = function (self, template_context, dt, t)
	local allow_template_effects_life_time = self._allow_template_effects_life_time
	local running_template_effects = self._running_template_effects

	table.clear(_effects_to_stop)
	table.clear(_unique_effects_updated)

	for i = 1, #running_template_effects do
		local template_effect = running_template_effects[i]
		local template = template_effect.template
		local template_data = template_effect.template_data
		local template_name = template.name
		local shared_templates_data = self._shared_running_template_effect_data_by_template_name[template_name]

		if not _unique_effects_updated[template_name] and shared_templates_data then
			if template.unique_update then
				template.unique_update(shared_templates_data, template_context, dt, t)
			end

			_unique_effects_updated[template_name] = true
		end

		local is_exiting = template_data.is_exiting
		local stop_effect

		if is_exiting then
			stop_effect = template.exiting(template_data, template_context, dt, t, shared_templates_data)
		else
			stop_effect = template.update(template_data, template_context, dt, t, shared_templates_data)
		end

		local should_stop = stop_effect and (allow_template_effects_life_time or is_exiting)

		if template_context.is_server and should_stop then
			table.insert(_effects_to_stop, template_effect.global_effect_id)
		end
	end

	if template_context.is_server then
		for _, effect_id_to_stop in ipairs(_effects_to_stop) do
			self:remove_template_effect(template_context, effect_id_to_stop)
		end
	end
end

EffectTemplatesHandler.hot_join_sync = function (self, sender, channel)
	local running_template_effects = self._running_template_effects

	for i = 1, #running_template_effects do
		local template_effect = running_template_effects[i]
		local buffer_index, template = template_effect.buffer_index, template_effect.template
		local template_name = template.name
		local template_id = NetworkLookup.effect_templates[template_name]
		local optional_unit = template_effect.optional_unit
		local optional_unit_id = Managers.state.unit_spawner:game_object_id(optional_unit)
		local optional_player_owner_unit = template_effect.optional_player_owner_unit
		local optional_player_owner_unit_id = Managers.state.unit_spawner:game_object_id(optional_player_owner_unit)
		local optional_node_idx = template_effect.optional_node_idx
		local optional_target_unit = template_effect.optional_target_unit
		local optional_target_unit_id = Managers.state.unit_spawner:game_object_id(optional_target_unit)
		local optional_target_node_idx = template_effect.optional_target_node_idx
		local position = template_effect.optional_position:unbox()
		local optional_position = Vector3.is_valid(position) and position or nil
		local effect_template_handler_lookup_id = NetworkLookup.effect_template_handler[self._effect_template_handler_id]

		RPC.rpc_start_template_effect(channel, effect_template_handler_lookup_id, buffer_index, template_id, optional_unit_id, optional_node_idx, optional_position, optional_player_owner_unit_id, optional_target_unit_id, optional_target_node_idx)

		if template_effect.template_data.is_exiting then
			RPC.rpc_release_template_effect_ownership(channel, effect_template_handler_lookup_id, buffer_index)
		end
	end
end

EffectTemplatesHandler.remove_effects_on_unit = function (self, template_context, unit)
	local running_template_effects = self._running_template_effects

	for i = #running_template_effects, 1, -1 do
		local template_effect = running_template_effects[i]

		if template_effect.optional_unit == unit then
			local template = template_effect.template

			self:stop_template_effect(template_context, template_effect, template)
		end
	end
end

EffectTemplatesHandler.clear = function (self, template_context)
	local running_template_effects = self._running_template_effects

	for i = #running_template_effects, 1, -1 do
		local template_effect = running_template_effects[i]
		local template = template_effect.template

		self:stop_template_effect(template_context, template_effect, template)
	end
end

return EffectTemplatesHandler
