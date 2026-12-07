-- chunkname: @scripts/extension_systems/smart_tag/smart_tag_system.lua

require("scripts/extension_systems/smart_tag/smart_tag_extension")

local BuffSettings = require("scripts/settings/buff/buff_settings")
local LagCompensation = require("scripts/utilities/lag_compensation")
local NetworkLookup = require("scripts/network_lookup/network_lookup")
local SmartTag = require("scripts/extension_systems/smart_tag/smart_tag")
local SmartTagSettings = require("scripts/settings/smart_tag/smart_tag_settings")
local buff_proc_events = BuffSettings.proc_events
local SmartTagSystem = class("SmartTagSystem", "ExtensionSystemBase")
local REMOVE_TAG_REASONS = SmartTag.REMOVE_TAG_REASONS
local REMOVE_TAG_REASONS_LOOKUP = table.mirror_array_inplace(table.keys(REMOVE_TAG_REASONS))
local SERVER_RPCS = {
	"rpc_request_set_smart_tag",
	"rpc_request_cancel_smart_tag",
	"rpc_request_replace_smart_tag",
	"rpc_request_smart_tag_reply",
}
local CLIENT_RPCS = {
	"rpc_set_smart_tag",
	"rpc_set_smart_tag_hot_join",
	"rpc_remove_smart_tag",
	"rpc_smart_tag_reply",
}

local function _warning(...)
	Log.warning("SmartTagSystem", ...)
end

local VIEW_CHECK_MIN_DISTANCE = 3
local VIEW_CHECK_MIN_DOT = 0.75
local AIM_CHECK_FILTER = "filter_player_ping_target_validation"
local AIM_CHECK_MAX_HITS = 128
local AIM_CHECK_MIN_RADIUS = 1
local AIM_CHECK_RADIUS_PER_METER = 0.052

local function _tag_target_valid_check(physics_world, tagger_unit, target_unit, look_rotation, tagger_player)
	local first_person_extension = ScriptUnit.has_extension(tagger_unit, "first_person_system")
	local first_person_unit = first_person_extension and first_person_extension:first_person_unit()

	if not physics_world or not first_person_unit then
		return true
	end

	local eye_position = Unit.world_position(first_person_unit, 1)
	local distance = Vector3.distance(eye_position, Unit.world_position(target_unit, 1))
	local radius = math.max(AIM_CHECK_MIN_RADIUS, distance * AIM_CHECK_RADIUS_PER_METER)
	local forward = Quaternion.forward(look_rotation)
	local to = eye_position + forward * (distance + radius)
	local rewind_ms = LagCompensation.rewind_miliseconds(true, not tagger_player.remote, tagger_player)
	local hits = PhysicsWorld.linear_sphere_sweep(physics_world, eye_position, to, radius, AIM_CHECK_MAX_HITS, "types", "both", "collision_filter", AIM_CHECK_FILTER, "rewind_ms", rewind_ms, "report_initial_overlap")

	for i = 1, hits and #hits or 0 do
		if Actor.unit(hits[i].actor) == target_unit then
			return true
		end
	end

	return false
end

local function _tagger_is_looking_at_target(tagger_unit, target_unit, physics_world)
	if GameParameters.testify then
		return true
	end

	if Unit.get_data(target_unit, "smart_tag_target_type") ~= "breed" then
		return true
	end

	local tagger_player = tagger_unit and Managers.state.player_unit_spawn:owner(tagger_unit)

	if not tagger_player then
		return true
	end

	local unit_data_extension = ScriptUnit.has_extension(tagger_unit, "unit_data_system")
	local first_person_component = unit_data_extension and unit_data_extension:read_component("first_person")

	if not first_person_component then
		return true
	end

	local to_target = Vector3.flat(Unit.world_position(target_unit, 1) - Unit.world_position(tagger_unit, 1))
	local distance = Vector3.length(to_target)

	if distance < VIEW_CHECK_MIN_DISTANCE then
		return true
	end

	local forward = Vector3.flat(Quaternion.forward(first_person_component.rotation))

	if Vector3.length(forward) < 0.001 then
		return true
	end

	local dot = Vector3.dot(Vector3.normalize(forward), Vector3.normalize(to_target))

	if dot < VIEW_CHECK_MIN_DOT then
		return false
	end

	return _tag_target_valid_check(physics_world, tagger_unit, target_unit, first_person_component.rotation, tagger_player)
end

SmartTagSystem.init = function (self, extension_system_creation_context, ...)
	SmartTagSystem.super.init(self, extension_system_creation_context, ...)

	local network_event_delegate = extension_system_creation_context.network_event_delegate

	self._network_event_delegate = network_event_delegate

	if self._is_server then
		self._tag_id = 0

		network_event_delegate:register_session_events(self, unpack(SERVER_RPCS))
	else
		network_event_delegate:register_session_events(self, unpack(CLIENT_RPCS))
	end

	self._all_tags = {}
	self._unit_extension_data = {}
end

SmartTagSystem.destroy = function (self)
	if self._is_server then
		self._network_event_delegate:unregister_events(unpack(SERVER_RPCS))
	else
		self._network_event_delegate:unregister_events(unpack(CLIENT_RPCS))
	end

	self._network_event_delegate = nil

	local tag_ids = table.keys(self._all_tags)

	for i = 1, #tag_ids do
		local tag_id = tag_ids[i]

		self:_remove_tag_locally(tag_id, REMOVE_TAG_REASONS.smart_tag_system_destroyed)
	end

	self._all_tags = nil
	self._unit_extension_data = nil
end

local temp_remove_tag_ids = {}
local temp_remove_tag_reason = {}

SmartTagSystem.update = function (self, context, dt, t, ...)
	if self._is_server then
		table.clear(temp_remove_tag_ids)
		table.clear(temp_remove_tag_reason)

		for tag_id, tag in pairs(self._all_tags) do
			local is_valid, remove_reason = tag:is_valid(t)

			if not is_valid then
				temp_remove_tag_ids[#temp_remove_tag_ids + 1] = tag_id
				temp_remove_tag_reason[#temp_remove_tag_reason + 1] = remove_reason
			else
				local template = tag:template()

				if template.update then
					template.update(tag)
				end
			end
		end

		for i = 1, #temp_remove_tag_ids do
			local tag_id = temp_remove_tag_ids[i]
			local reason = temp_remove_tag_reason[i]

			self:_remove_tag_locally(tag_id, reason)

			local reason_id = REMOVE_TAG_REASONS_LOOKUP[reason]

			Managers.state.game_session:send_rpc_clients("rpc_remove_smart_tag", tag_id, reason_id)
		end
	else
		for tag_id, tag in pairs(self._all_tags) do
			local template = tag:template()

			if template.update then
				template.update(tag)
			end
		end
	end
end

SmartTagSystem.on_add_extension = function (self, world, unit, extension_name, extension_init_data, ...)
	local extension = SmartTagSystem.super.on_add_extension(self, world, unit, extension_name, extension_init_data, ...)

	self._unit_extension_data[unit] = extension

	return extension
end

SmartTagSystem.on_remove_extension = function (self, unit, extension_name)
	local all_tags = self._all_tags
	local extension = self._unit_extension_data[unit]
	local owned_tag_ids = extension:owned_tag_ids()

	for i = 1, #owned_tag_ids do
		local tag_id = owned_tag_ids[i]

		all_tags[tag_id]:clear_tagger()
	end

	local replied_tag_ids = extension:replied_tag_ids()

	for tag_id, _ in pairs(replied_tag_ids) do
		all_tags[tag_id]:remove_reply(unit)
	end

	local tag_ids = extension:tag_ids()

	for i = 1, #tag_ids do
		local tag_id = tag_ids[i]

		self:_remove_tag_locally(tag_id, REMOVE_TAG_REASONS.tagged_unit_removed)
	end

	self._unit_extension_data[unit] = nil

	SmartTagSystem.super.on_remove_extension(self, unit, extension_name)
end

local tg_on_tag_event_data = {}
local TRAINING_GROUNDS_GAME_MODE_NAME = "training_grounds"

SmartTagSystem.set_tag = function (self, template_name, tagger_unit, target_unit, target_location)
	local template = SmartTagSettings.templates[template_name]
	local tagger_game_object_id

	if tagger_unit then
		local tagger_extension = self._unit_extension_data[tagger_unit]

		tagger_game_object_id = Managers.state.unit_spawner:game_object_id(tagger_unit)
	end

	local target_game_object_id, target_level_index

	if target_unit then
		local target_extension = self._unit_extension_data[target_unit]

		if not target_extension or not target_extension:can_add_tag() then
			return
		end

		local is_level_unit, target_unit_id = Managers.state.unit_spawner:game_object_id_or_level_index(target_unit)

		if is_level_unit then
			target_level_index = target_unit_id
		else
			target_game_object_id = target_unit_id
		end
	end

	local template_name_id = NetworkLookup.smart_tag_templates[template_name]
	local game_mode_name = Managers.state.game_mode:game_mode_name()

	if game_mode_name == TRAINING_GROUNDS_GAME_MODE_NAME then
		table.clear(tg_on_tag_event_data)

		tg_on_tag_event_data.target_unit = target_unit
		tg_on_tag_event_data.target_location = target_location
		tg_on_tag_event_data.template_name = template_name

		Managers.event:trigger("tg_on_tag", tg_on_tag_event_data)
	end

	if self._is_server then
		if target_unit and not _tagger_is_looking_at_target(tagger_unit, target_unit, self._physics_world) then
			return _warning("Rejected tag %q, tagger is not looking at the target", template_name)
		end

		local tag_id = self:_generate_tag_id()
		local tag = self:_create_tag_locally(tag_id, template_name, tagger_unit, target_unit, target_location)

		if tagger_unit then
			self:_server_check_tag_group_limit(tagger_unit, tag:group())
		end

		Managers.state.game_session:send_rpc_clients("rpc_set_smart_tag", tag_id, template_name_id, tagger_game_object_id, target_game_object_id, target_level_index, target_location)
	else
		Managers.state.game_session:send_rpc_server("rpc_request_set_smart_tag", template_name_id, tagger_game_object_id, target_game_object_id, target_level_index, target_location)
	end
end

SmartTagSystem.replace_tag = function (self, tag_id, current_tag_unit, target_unit, interactor_unit, template_name)
	if self._is_server then
		self:cancel_tag(tag_id, current_tag_unit, true)
		self:set_tag(template_name, interactor_unit, target_unit, nil)
	else
		local template_name_id = NetworkLookup.smart_tag_templates[template_name]
		local interactor_game_object_id = Managers.state.unit_spawner:game_object_id(interactor_unit)
		local is_level_unit, target_unit_id = Managers.state.unit_spawner:game_object_id_or_level_index(target_unit)
		local target_game_object_id, target_level_index

		if is_level_unit then
			target_level_index = target_unit_id
		else
			target_game_object_id = target_unit_id
		end

		Managers.state.game_session:send_rpc_server("rpc_request_replace_smart_tag", tag_id, template_name_id, interactor_game_object_id, target_game_object_id, target_level_index)
	end
end

SmartTagSystem._can_replace_existing_tag = function (self, tag, interactor_unit, new_template)
	local can_override = new_template and new_template.can_override

	if not can_override then
		return false
	end

	local tagger_unit = tag:tagger_unit()
	local existing_template = tag:template()
	local existing_template_name = existing_template and existing_template.name

	if not existing_template_name then
		return false
	end

	local allowed_own_tags = can_override.allowed_own_tags
	local allowed_other_tags = can_override.allowed_other_tags

	if tagger_unit == interactor_unit then
		return allowed_own_tags and allowed_own_tags[existing_template_name]
	end

	return allowed_other_tags and allowed_other_tags[existing_template_name]
end

SmartTagSystem.set_contextual_unit_tag = function (self, tagger_unit, target_unit, is_double_tag)
	local target_extension = self._unit_extension_data[target_unit]
	local template = target_extension and target_extension:contextual_tag_template(tagger_unit, is_double_tag)

	if template then
		self:set_tag(template.name, tagger_unit, target_unit, nil)
	end
end

SmartTagSystem.cancel_tag = function (self, tag_id, remover_unit, exernal_removal)
	local tag = self._all_tags[tag_id]

	if self._is_server then
		local reason = exernal_removal and REMOVE_TAG_REASONS.external_removal or REMOVE_TAG_REASONS.canceled_by_owner

		self:_remove_tag_locally(tag_id, reason)

		local reason_id = REMOVE_TAG_REASONS_LOOKUP[reason]

		Managers.state.game_session:send_rpc_clients("rpc_remove_smart_tag", tag_id, reason_id)
	else
		local remover_game_object_id = Managers.state.unit_spawner:game_object_id(remover_unit)

		Managers.state.game_session:send_rpc_server("rpc_request_cancel_smart_tag", tag_id, remover_game_object_id)
	end
end

SmartTagSystem.trigger_tag_interaction = function (self, tag_id, interactor_unit, target_unit, is_double_tag)
	local all_tags = self._all_tags
	local tag = all_tags[tag_id]

	if not tag then
		return
	end

	local target_extension = self._unit_extension_data[target_unit]
	local template = target_extension and target_extension:contextual_tag_template(interactor_unit, is_double_tag)
	local template_name = template and template.name

	if self:_can_replace_existing_tag(tag, interactor_unit, template) then
		local current_tag_unit = tag:tagger_unit()

		if current_tag_unit then
			self:replace_tag(tag_id, current_tag_unit, target_unit, interactor_unit, template_name)

			return true
		end
	end

	local new_template = target_extension and target_extension:contextual_tag_template(interactor_unit, is_double_tag)
	local existing_template = tag:template()

	if tag:tagger_unit() == interactor_unit then
		if tag:is_cancelable() and (not new_template or new_template.name == existing_template.name) then
			self:cancel_tag(tag_id, interactor_unit)

			return true
		end

		local disallowed_by_own_tags = new_template and new_template.disallowed_by_own_tags
		local existing_template_name = existing_template and existing_template.name

		if disallowed_by_own_tags and existing_template_name and disallowed_by_own_tags[existing_template_name] then
			return true
		end
	elseif not target_unit or new_template and new_template.name == existing_template.name then
		local reply = tag:default_reply()

		if reply then
			self:reply_tag(tag_id, interactor_unit, reply.name)

			return true
		end
	end
end

SmartTagSystem.reply_tag = function (self, tag_id, replier_unit, reply_name)
	local tag = self._all_tags[tag_id]
	local replier_extension = self._unit_extension_data[replier_unit]
	local replier_game_object_id = Managers.state.unit_spawner:game_object_id(replier_unit)
	local reply_name_id = NetworkLookup.smart_tag_replies[reply_name]

	if self._is_server then
		local reply = SmartTagSettings.replies[reply_name]

		self:_add_reply_locally(tag_id, replier_unit, reply)
		Managers.state.game_session:send_rpc_clients("rpc_smart_tag_reply", tag_id, replier_game_object_id, reply_name_id)
	else
		Managers.state.game_session:send_rpc_server("rpc_request_smart_tag_reply", tag_id, replier_game_object_id, reply_name_id)
	end
end

SmartTagSystem.unit_tagged_by_player_unit = function (self, player_unit, optional_tag_marker_type, optional_name, out_table)
	local found_optional_tag_marker_type = not optional_tag_marker_type or false
	local found_optional_name = not optional_name or false

	for _, tag in pairs(self._all_tags) do
		local template = tag and tag:template()
		local marker_type = template.marker_type

		if not optional_tag_marker_type or marker_type == optional_tag_marker_type then
			local tagger_unit = tag:tagger_unit()
			local target_unit = tag:target_unit()

			if tagger_unit == player_unit and target_unit then
				local unit_data = ScriptUnit.has_extension(target_unit, "unit_data_system")
				local buff_extension = ScriptUnit.has_extension(target_unit, "buff_system")
				local target_breed = unit_data and unit_data:breed()

				if target_breed and target_breed.tags.minion and buff_extension and not buff_extension:has_keyword("unperceivable") then
					local optional_tag_marker_type_table = out_table[optional_tag_marker_type]

					optional_tag_marker_type_table.target_unit = target_unit
					optional_tag_marker_type_table.tag = tag

					if found_optional_name then
						return
					end

					found_optional_tag_marker_type = true
				end
			end
		end

		local tag_name = template.name

		if tag_name == optional_name then
			local tagger_unit = tag:tagger_unit()
			local target_unit = tag:target_unit()

			if tagger_unit == player_unit and target_unit then
				local optional_name_table = out_table[optional_name]

				optional_name_table.target_unit = target_unit
				optional_name_table.tag = tag

				if found_optional_tag_marker_type then
					return
				end

				found_optional_name = true
			end
		end
	end
end

SmartTagSystem.unit_tag_ids = function (self, unit)
	local extension = self._unit_extension_data[unit]
	local tag_ids = extension and extension:tag_ids()

	return tag_ids
end

SmartTagSystem.marker_tag = function (self, marker)
	local unit = marker and marker.unit

	if not unit then
		return nil
	end

	local tag_ids = self:unit_tag_ids(unit)

	if not tag_ids or #tag_ids < 1 then
		return nil
	end

	local tag_id = tag_ids[1]
	local tag = self._all_tags[tag_id]

	return tag
end

SmartTagSystem.tag_by_id = function (self, tag_id)
	if not tag_id then
		return nil
	end

	local tag = self._all_tags[tag_id]

	return tag
end

SmartTagSystem.location_tag_at_position = function (self, position, max_distance)
	local max_distance_sq = max_distance * max_distance
	local best_tag
	local best_tag_distance_sq = math.huge
	local Vector3_distance_squared = Vector3.distance_squared

	for _, tag in pairs(self._all_tags) do
		local tag_location = tag:target_location()

		if tag_location then
			local distance_sq = Vector3_distance_squared(tag_location, position)

			if distance_sq < max_distance_sq and distance_sq < best_tag_distance_sq then
				best_tag = tag
				best_tag_distance_sq = math.huge
			end
		end
	end

	return best_tag
end

SmartTagSystem.tagger_player_by_tag_id = function (self, tag_id)
	local tag = self._all_tags[tag_id]

	if not tag then
		return
	end

	local tagger_player = tag:tagger_player()

	return tagger_player
end

SmartTagSystem._generate_tag_id = function (self)
	local id = self._tag_id + 1

	self._tag_id = id

	return id
end

SmartTagSystem._create_tag_locally = function (self, tag_id, template_name, tagger_unit, target_unit, target_location, replies, is_hotjoin_synced)
	local template = SmartTagSettings.templates[template_name]
	local tag = SmartTag:new(tag_id, template, tagger_unit, target_unit, target_location, replies, self._is_server)

	self._all_tags[tag_id] = tag

	if self._is_server then
		local t = Managers.time:time("gameplay")
		local expire_time = t + template.lifetime

		tag:set_expire_time(expire_time)
	end

	if tagger_unit then
		local tagger_extension = self._unit_extension_data[tagger_unit]

		tagger_extension:register_owned_tag(tag_id)
	end

	if target_unit then
		local target_extension = self._unit_extension_data[target_unit]

		target_extension:register_tag(tag_id)
		self:_calculate_tag_ids_offsets(target_extension)

		if self._is_server and tagger_unit then
			local side_system = Managers.state.extension:system("side_system")
			local side = side_system.side_by_unit[tagger_unit]
			local player_units = side.valid_player_units

			for i = 1, #player_units do
				local player_unit = player_units[i]
				local buff_extension = ScriptUnit.has_extension(player_unit, "buff_system")

				if buff_extension then
					local param_table = buff_extension:request_proc_event_param_table()

					if param_table then
						param_table.unit = target_unit
						param_table.tagger_unit = tagger_unit
						param_table.tag_name = template_name

						buff_extension:add_proc_event(buff_proc_events.on_tag_unit, param_table)
					end
				end
			end
		end
	end

	if replies then
		for replier_unit, _ in pairs(replies) do
			local replier_extension = self._unit_extension_data[replier_unit]

			replier_extension:register_reply(tag_id)
		end
	end

	if template.start then
		template.start(tag, tagger_unit)
	end

	Managers.event:trigger("event_smart_tag_created", tag, is_hotjoin_synced)

	local tagger_player = Managers.state.player_unit_spawn:owner(tagger_unit)

	if tagger_player then
		Managers.stats:record_private("hook_on_tag", tagger_player, tag)
	end

	return tag
end

SmartTagSystem._remove_tag_locally = function (self, tag_id, reason)
	local tag = self._all_tags[tag_id]

	if not tag then
		return
	end

	local tagger_unit = tag:tagger_unit()

	if tagger_unit then
		local tagger_extension = self._unit_extension_data[tagger_unit]

		tagger_extension:unregister_owned_tag(tag_id)
	end

	local replies = tag:replies()

	for replier_unit, _ in pairs(replies) do
		local replier_extension = self._unit_extension_data[replier_unit]

		replier_extension:unregister_reply(tag_id)
	end

	local target_unit = tag:target_unit()

	if target_unit and ALIVE[target_unit] then
		local target_extension = self._unit_extension_data[target_unit]

		target_extension:unregister_tag(tag_id)
		self:_calculate_tag_ids_offsets(target_extension)

		if self._is_server and tagger_unit then
			local side_system = Managers.state.extension:system("side_system")
			local side = side_system.side_by_unit[tagger_unit]
			local player_units = side.valid_player_units

			for i = 1, #player_units do
				local player_unit = player_units[i]
				local buff_extension = ScriptUnit.has_extension(player_unit, "buff_system")

				if buff_extension then
					local param_table = buff_extension:request_proc_event_param_table()

					if param_table then
						param_table.unit = target_unit
						param_table.tagger_unit = tagger_unit

						buff_extension:add_proc_event(buff_proc_events.on_untag_unit, param_table)
					end
				end
			end
		end
	end

	local template = tag:template()

	if template.stop then
		template.stop(tag)
	end

	Managers.event:trigger("event_smart_tag_removed", tag, reason)
	tag:delete()

	self._all_tags[tag_id] = nil
end

SmartTagSystem._add_reply_locally = function (self, tag_id, replier_unit, reply)
	local tag = self._all_tags[tag_id]

	if not tag then
		return
	end

	tag:add_reply(replier_unit, reply)

	local replier_extension = self._unit_extension_data[replier_unit]

	replier_extension:register_reply(tag_id)

	local replier_player = Managers.state.player_unit_spawn:owner(replier_unit)

	Managers.event:trigger("event_smart_tag_reply_added", tag, reply, replier_player)
end

SmartTagSystem._server_check_tag_group_limit = function (self, tagger_unit, group)
	local all_tags = self._all_tags
	local group_limit = SmartTagSettings.groups[group].limit
	local tagger_extension = self._unit_extension_data[tagger_unit]
	local owned_tag_ids = tagger_extension:owned_tag_ids()
	local num_tags_in_group = 0

	for i = #owned_tag_ids, 1, -1 do
		local tag_id = owned_tag_ids[i]
		local tag = all_tags[tag_id]

		if tag:group() == group then
			num_tags_in_group = num_tags_in_group + 1

			if group_limit < num_tags_in_group then
				local reason = REMOVE_TAG_REASONS.group_limit_exceeded

				self:_remove_tag_locally(tag_id, reason)

				local reason_id = REMOVE_TAG_REASONS_LOOKUP[reason]

				Managers.state.game_session:send_rpc_clients("rpc_remove_smart_tag", tag_id, reason_id)

				break
			end
		end
	end
end

SmartTagSystem.hot_join_sync = function (self, sender, channel)
	local unit_spawner_manager = Managers.state.unit_spawner

	for tag_id, tag in pairs(self._all_tags) do
		local template = tag:template()
		local template_name_id = NetworkLookup.smart_tag_templates[template.name]
		local tagger_unit = tag:tagger_unit()
		local tagger_game_object_id = tagger_unit and unit_spawner_manager:game_object_id(tagger_unit)
		local target_unit = tag:target_unit()
		local target_game_object_id, target_level_index, target_location

		if target_unit then
			local is_level_unit, target_unit_id = unit_spawner_manager:game_object_id_or_level_index(target_unit)

			if is_level_unit then
				target_level_index = target_unit_id
			else
				target_game_object_id = target_unit_id
			end
		else
			target_location = tag:target_location()
		end

		local replies = tag:replies()
		local replier_array = {}
		local reply_name_id_array = {}

		for replier_unit, reply in pairs(replies) do
			replier_array[#replier_array + 1] = unit_spawner_manager:game_object_id(replier_unit)
			reply_name_id_array[#reply_name_id_array + 1] = NetworkLookup.smart_tag_replies[reply.name]
		end

		RPC.rpc_set_smart_tag_hot_join(channel, tag_id, template_name_id, tagger_game_object_id, target_game_object_id, target_level_index, target_location, replier_array, reply_name_id_array)
	end
end

SmartTagSystem.rpc_request_set_smart_tag = function (self, channel_id, template_name_id, tagger_game_object_id, target_game_object_id, target_level_index, target_location)
	local template_name = NetworkLookup.smart_tag_templates[template_name_id]
	local template = SmartTagSettings.templates[template_name]

	if not template then
		return _warning("Rejected tag request from %s, tag template %q does not exist", Network.peer_id(channel_id), template_name)
	end

	if not target_game_object_id and not target_level_index and not target_location then
		return _warning("Rejected tag request from %s, must supply either target_unit or target_location", Network.peer_id(channel_id))
	end

	local tagger_unit = Managers.state.unit_spawner:unit(tagger_game_object_id)

	if not tagger_unit or not self._unit_extension_data[tagger_unit] then
		return
	end

	local target_unit

	if target_game_object_id then
		target_unit = Managers.state.unit_spawner:unit(target_game_object_id, false)

		if not target_unit then
			return
		end
	elseif target_level_index then
		target_unit = Managers.state.unit_spawner:unit(target_level_index, true)

		if not target_unit then
			return
		end
	end

	if target_unit then
		local target_extension = self._unit_extension_data[target_unit]
		local can_tag = not target_extension

		if can_tag then
			return
		end

		if not target_extension:can_add_tag() then
			return
		end
	end

	if target_unit and not _tagger_is_looking_at_target(tagger_unit, target_unit, self._physics_world) then
		return _warning("Rejected tag request from %s, tagger is not looking at the target", Network.peer_id(channel_id))
	end

	local tag_id = self:_generate_tag_id()
	local tag = self:_create_tag_locally(tag_id, template_name, tagger_unit, target_unit, target_location)

	self:_server_check_tag_group_limit(tagger_unit, tag:group())

	local player = Managers.state.player_unit_spawn:owner(tagger_unit)

	Managers.telemetry_reporters:reporter("smart_tag"):register_event(player, template_name)
	Managers.state.game_session:send_rpc_clients("rpc_set_smart_tag", tag_id, template_name_id, tagger_game_object_id, target_game_object_id, target_level_index, target_location)
end

SmartTagSystem.rpc_set_smart_tag = function (self, channel_id, tag_id, template_name_id, tagger_game_object_id, target_game_object_id, target_level_index, target_location)
	local template_name = NetworkLookup.smart_tag_templates[template_name_id]
	local unit_spawner_manager = Managers.state.unit_spawner
	local tagger_unit = tagger_game_object_id and unit_spawner_manager:unit(tagger_game_object_id)
	local target_unit

	if target_game_object_id then
		target_unit = unit_spawner_manager:unit(target_game_object_id, false)
	elseif target_level_index then
		target_unit = unit_spawner_manager:unit(target_level_index, true)
	end

	self:_create_tag_locally(tag_id, template_name, tagger_unit, target_unit, target_location)
end

SmartTagSystem.rpc_set_smart_tag_hot_join = function (self, channel_id, tag_id, template_name_id, tagger_game_object_id, target_game_object_id, target_level_index, target_location, replier_array, reply_name_id_array)
	local template_name = NetworkLookup.smart_tag_templates[template_name_id]
	local unit_spawner_manager = Managers.state.unit_spawner
	local tagger_unit = tagger_game_object_id and unit_spawner_manager:unit(tagger_game_object_id)
	local target_unit

	if target_game_object_id then
		target_unit = unit_spawner_manager:unit(target_game_object_id, false)
	elseif target_level_index then
		target_unit = unit_spawner_manager:unit(target_level_index, true)
	end

	local replies = {}

	for i = 1, #replier_array do
		local replier_game_object_id = replier_array[i]
		local replier_unit = unit_spawner_manager:unit(replier_game_object_id)
		local reply_name_id = reply_name_id_array[i]
		local reply_name = NetworkLookup.smart_tag_replies[reply_name_id]
		local reply = SmartTagSettings.replies[reply_name]

		replies[replier_unit] = reply
	end

	local is_hotjoin_synced = true

	self:_create_tag_locally(tag_id, template_name, tagger_unit, target_unit, target_location, replies, is_hotjoin_synced)
end

SmartTagSystem.rpc_remove_smart_tag = function (self, channel_id, tag_id, reason_id)
	local reason = REMOVE_TAG_REASONS_LOOKUP[reason_id]

	self:_remove_tag_locally(tag_id, reason)
end

SmartTagSystem.rpc_request_replace_smart_tag = function (self, channel_id, tag_id, template_name_id, interactor_game_object_id, target_game_object_id, target_level_index)
	local tag = self._all_tags[tag_id]

	if not tag then
		return
	end

	local template_name = NetworkLookup.smart_tag_templates[template_name_id]
	local template = SmartTagSettings.templates[template_name]

	if not template then
		return _warning("Rejected replace tag request from %s, tag template %q does not exist", Network.peer_id(channel_id), template_name)
	end

	local interactor_unit = Managers.state.unit_spawner:unit(interactor_game_object_id)

	if not interactor_unit or not self._unit_extension_data[interactor_unit] then
		return
	end

	local target_unit

	if target_game_object_id then
		target_unit = Managers.state.unit_spawner:unit(target_game_object_id, false)
	elseif target_level_index then
		target_unit = Managers.state.unit_spawner:unit(target_level_index, true)
	end

	if not target_unit or not self._unit_extension_data[target_unit] then
		return
	end

	if tag:target_unit() ~= target_unit then
		return _warning("Rejected replace tag request from %s, target unit does not match existing tag", Network.peer_id(channel_id))
	end

	if not self:_can_replace_existing_tag(tag, interactor_unit, template) then
		return _warning("Rejected replace tag request from %s, template %q cannot override existing tag", Network.peer_id(channel_id), template_name)
	end

	local current_tag_unit = tag:tagger_unit()

	if not current_tag_unit then
		return
	end

	self:replace_tag(tag_id, current_tag_unit, target_unit, interactor_unit, template_name)
end

SmartTagSystem.rpc_request_cancel_smart_tag = function (self, channel_id, tag_id, remover_game_object_id)
	local tag = self._all_tags[tag_id]

	if not tag then
		return
	end

	local remover_unit = Managers.state.unit_spawner:unit(remover_game_object_id)

	if tag:tagger_unit() ~= remover_unit then
		_warning("Rejected request from %s to cancel tag, tag is owned by someone else", Network.peer_id(channel_id))

		return
	end

	local reason = REMOVE_TAG_REASONS.canceled_by_owner

	self:_remove_tag_locally(tag_id, reason)

	local reason_id = REMOVE_TAG_REASONS_LOOKUP[reason]

	Managers.state.game_session:send_rpc_clients("rpc_remove_smart_tag", tag_id, reason_id)
end

SmartTagSystem.rpc_request_smart_tag_reply = function (self, channel_id, tag_id, replier_game_object_id, reply_name_id)
	local tag = self._all_tags[tag_id]

	if not tag then
		return
	end

	local replier_unit = Managers.state.unit_spawner:unit(replier_game_object_id)

	if replier_unit == nil then
		return
	end

	if tag:tagger_unit() == replier_unit then
		_warning("Rejected request from %s to reply to tag, tag is owned by replier", Network.peer_id(channel_id))

		return
	end

	local reply_name = NetworkLookup.smart_tag_replies[reply_name_id]
	local reply = SmartTagSettings.replies[reply_name]

	self:_add_reply_locally(tag_id, replier_unit, reply)
	Managers.state.game_session:send_rpc_clients("rpc_smart_tag_reply", tag_id, replier_game_object_id, reply_name_id)
end

SmartTagSystem.rpc_smart_tag_reply = function (self, channel_id, tag_id, replier_game_object_id, reply_name_id)
	local replier_unit = Managers.state.unit_spawner:unit(replier_game_object_id)
	local reply_name = NetworkLookup.smart_tag_replies[reply_name_id]
	local reply = SmartTagSettings.replies[reply_name]

	self:_add_reply_locally(tag_id, replier_unit, reply)
end

SmartTagSystem._calculate_tag_ids_offsets = function (self, target_extension)
	if not target_extension then
		return
	end

	local tag_ids = target_extension:tag_ids()
	local size = #tag_ids
	local cluster_layout = SmartTagSettings.cluster_layout
	local layout_by_count = cluster_layout and cluster_layout.layout_by_count
	local layout = layout_by_count and layout_by_count[size]

	if not layout then
		return
	end

	local marker_size_multiplier = layout.marker_size_multiplier
	local marker_offsets = layout.marker_offsets

	for i = 1, size do
		local tag_id = tag_ids[i]
		local tag = self._all_tags[tag_id]

		if tag then
			tag:set_is_cluster_primary(i == 1)
			tag:set_marker_size_multiplier(marker_size_multiplier)

			local offset_tuple = marker_offsets and marker_offsets[i]

			offset_tuple = offset_tuple or marker_offsets and marker_offsets[1]

			local x = offset_tuple and offset_tuple[1] or 0
			local y = offset_tuple and offset_tuple[2] or 0
			local z = offset_tuple and offset_tuple[3] or 0

			tag:set_marker_offset(Vector3(x, y, z))

			local arrow_offsets = layout.arrow_offsets

			tag:set_marker_arrow_offsets(arrow_offsets)
		end
	end
end

return SmartTagSystem
