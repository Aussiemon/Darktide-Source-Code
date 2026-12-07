-- chunkname: @scripts/utilities/expeditions/expedition_environmental_modifiers_handler.lua

local ExpeditionEnvironmentalModifierTemplates = require("scripts/utilities/expeditions/expedition_environmental_modifier_templates")
local CLIENT_RPCS = {
	"rpc_expedition_start_environmental_modifier",
	"rpc_expedition_stop_environmental_modifier",
	"rpc_expedition_start_location_environmental_modifiers",
	"rpc_expedition_stop_all_environmental_modifiers",
}
local SERVER_RPCS = {}
local ExpeditionEnvironmentalModifiersHandler = class("ExpeditionEnvironmentalModifiersHandler")

ExpeditionEnvironmentalModifiersHandler.init = function (self, is_server, network_event_delegate, game_mode)
	self._is_server = is_server
	self._network_event_delegate = network_event_delegate
	self._game_mode = game_mode
	self._active_environmental_modifiers = {}
	self._environmental_modifier_counter_id = 0

	if is_server then
		network_event_delegate:register_session_events(self, unpack(SERVER_RPCS))
	else
		network_event_delegate:register_session_events(self, unpack(CLIENT_RPCS))
	end

	Managers.event:register(self, "event_expedition_start_environmental_modifier", "start_environmental_modifier")
end

ExpeditionEnvironmentalModifiersHandler.update = function (self, dt, t)
	local active_environmental_modifiers = self._active_environmental_modifiers

	for i = #active_environmental_modifiers, 1, -1 do
		local entry = active_environmental_modifiers[i]
		local data = entry.data
		local template = entry.template
		local context = entry.context

		template.update(data, template, context, dt, t)

		if template.done(data, template, context, dt, t) then
			template.destroy(data, template, context)
			table.remove(active_environmental_modifiers, i)
		end
	end
end

ExpeditionEnvironmentalModifiersHandler.hot_join_sync = function (self, channel)
	if not self._is_server then
		return
	end

	local peer_id = Network.peer_id(channel)
	local game_time = Managers.time:time("gameplay")
	local active_environmental_modifiers = self._active_environmental_modifiers

	for i = #active_environmental_modifiers, 1, -1 do
		local entry = active_environmental_modifiers[i]
		local environmental_modifier_template = entry.template

		if not environmental_modifier_template.server_only then
			local time_into_environmental_modifier = game_time - entry.start_time
			local environmental_modifier_name = entry.environmental_modifier_name
			local environmental_modifier_seed = entry.data.seed

			Managers.state.game_session:send_rpc_client("rpc_expedition_start_environmental_modifier", peer_id, environmental_modifier_name, environmental_modifier_seed, time_into_environmental_modifier)
		end
	end
end

ExpeditionEnvironmentalModifiersHandler.start_environmental_modifier = function (self, environmental_modifier_name, environmental_modifier_seed, time_into_environmental_modifier, optional_server_context)
	local environmental_modifier_template = ExpeditionEnvironmentalModifierTemplates[environmental_modifier_name]

	if self._is_server then
		environmental_modifier_seed = environmental_modifier_seed or math.random_seed()
	end

	if self._is_server then
		time_into_environmental_modifier = time_into_environmental_modifier or 0

		Managers.state.game_session:send_rpc_clients("rpc_expedition_start_environmental_modifier", environmental_modifier_name, environmental_modifier_seed, time_into_environmental_modifier)
	end

	if environmental_modifier_template.server_only and not self._is_server then
		return
	end

	local world, nav_world = self._game_mode:game_world()

	self._environmental_modifier_counter_id = self._environmental_modifier_counter_id + 1

	local id = self._environmental_modifier_counter_id
	local game_time = Managers.time:time("gameplay")
	local entry = {
		id = id,
		environmental_modifier_name = environmental_modifier_name,
		start_time = game_time,
		data = {
			seed = environmental_modifier_seed,
		},
		template = table.clone_instance(environmental_modifier_template),
		context = {
			world = world,
			is_server = self._is_server,
			physics_world = World.physics_world(world),
			wwise_world = Managers.world:wwise_world(world),
			nav_world = nav_world,
		},
	}

	if optional_server_context and self._is_server then
		table.merge_recursive(entry.context, optional_server_context)
	end

	local active_environmental_modifiers = self._active_environmental_modifiers

	active_environmental_modifiers[#active_environmental_modifiers + 1] = entry

	environmental_modifier_template.init(entry.data, entry.template, entry.context, time_into_environmental_modifier)

	return id, environmental_modifier_seed
end

ExpeditionEnvironmentalModifiersHandler.stop_environmental_modifier = function (self, environmental_modifier_id)
	if self._is_server then
		Managers.state.game_session:send_rpc_clients("rpc_expedition_stop_environmental_modifier", environmental_modifier_id)
	end

	local active_environmental_modifiers = self._active_environmental_modifiers

	for i = #active_environmental_modifiers, 1, -1 do
		local entry = active_environmental_modifiers[i]

		if entry.id == environmental_modifier_id then
			entry.template.destroy(entry.data, entry.template, entry.context)
			table.remove(active_environmental_modifiers, i)

			break
		end
	end
end

ExpeditionEnvironmentalModifiersHandler.start_location_environmental_modifiers = function (self)
	if self._is_server then
		Managers.state.game_session:send_rpc_clients("rpc_expedition_start_location_environmental_modifiers")
	end

	local current_section = self._game_mode:current_section()
	local environmental_modifiers = current_section.environmental_modifiers

	for i = 1, #environmental_modifiers do
		self:start_environmental_modifier(environmental_modifiers[i])
	end
end

ExpeditionEnvironmentalModifiersHandler.stop_all_environmental_modifiers = function (self)
	if self._is_server then
		Managers.state.game_session:send_rpc_clients("rpc_expedition_stop_all_environmental_modifiers")
	end

	self:_destroy_all_environmental_modifiers()
end

ExpeditionEnvironmentalModifiersHandler.rpc_expedition_start_environmental_modifier = function (self, channel, environmental_modifier_name, environmental_modifier_seed, time_into_environmental_modifier)
	self:start_environmental_modifier(environmental_modifier_name, environmental_modifier_seed, time_into_environmental_modifier)
end

ExpeditionEnvironmentalModifiersHandler.rpc_expedition_stop_environmental_modifier = function (self, channel, environmental_modifier_id)
	self:stop_environmental_modifier(environmental_modifier_id)
end

ExpeditionEnvironmentalModifiersHandler.rpc_expedition_start_location_environmental_modifiers = function (self, channel)
	self:start_location_environmental_modifiers()
end

ExpeditionEnvironmentalModifiersHandler.rpc_expedition_stop_all_environmental_modifiers = function (self, channel)
	self:stop_all_environmental_modifiers()
end

ExpeditionEnvironmentalModifiersHandler._destroy_all_environmental_modifiers = function (self)
	local active_environmental_modifiers = self._active_environmental_modifiers

	for i = #active_environmental_modifiers, 1, -1 do
		local entry = active_environmental_modifiers[i]

		entry.template.destroy(entry.data, entry.template, entry.context)
		table.remove(active_environmental_modifiers, i)
	end
end

ExpeditionEnvironmentalModifiersHandler.destroy = function (self)
	self:_destroy_all_environmental_modifiers()

	if self._is_server then
		self._network_event_delegate:unregister_events(unpack(SERVER_RPCS))
	else
		self._network_event_delegate:unregister_events(unpack(CLIENT_RPCS))
	end

	Managers.event:unregister(self, "event_expedition_start_environmental_modifier")

	self._game_mode = nil
end

return ExpeditionEnvironmentalModifiersHandler
