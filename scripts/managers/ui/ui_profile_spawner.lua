-- chunkname: @scripts/managers/ui/ui_profile_spawner.lua

local Breeds = require("scripts/settings/breed/breeds")
local EquipmentComponent = require("scripts/extension_systems/visual_loadout/equipment_component")
local ItemSlotSettings = require("scripts/settings/item/item_slot_settings")
local ItemSlotUtils = require("scripts/utilities/item_slot_utils")
local MasterItems = require("scripts/backend/master_items")
local PlayerCharacterBody = require("scripts/utilities/player_character_body")
local PlayerCharacterConstants = require("scripts/settings/player_character/player_character_constants")
local ProfileUtils = require("scripts/utilities/profile_utils")
local Promise = require("scripts/foundation/utilities/promise")
local UiCharacterProfilePackageLoader = require("scripts/managers/ui/ui_character_profile_package_loader")
local VisualLoadoutCustomization = require("scripts/extension_systems/visual_loadout/utilities/visual_loadout_customization")
local UIProfileSpawner = class("UIProfileSpawner")
local NilCursor = {
	0,
	0,
	0,
}
local PI = math.pi
local PI_2 = PI * 2
local SLOT_CONFIGURATION = PlayerCharacterConstants.slot_configuration
local FORCE_STREAM_TIMEOUT = GameParameters.force_stream_mesh_timeout
local COMPANION_COSMETIC_SLOTS = {
	"slot_companion_gear_full",
}
local COMPANION_SLOT_DEPENDENCIES = {}

for ii = 1, #COMPANION_COSMETIC_SLOTS do
	local slot_name = COMPANION_COSMETIC_SLOTS[ii]
	local slot_dependencies = SLOT_CONFIGURATION[slot_name].slot_dependencies

	COMPANION_SLOT_DEPENDENCIES[slot_name] = true

	if slot_dependencies then
		for jj = 1, #slot_dependencies do
			local slot_dependency = slot_dependencies[jj]

			COMPANION_SLOT_DEPENDENCIES[slot_dependency] = true
		end
	end
end

local function _local_rotation_matching_world(unit, node, world_rotation)
	local parent_node = Unit.scene_graph_parent(unit, node)

	if not parent_node then
		return world_rotation
	end

	return Quaternion.multiply(world_rotation, Quaternion.inverse(Unit.world_rotation(unit, parent_node)))
end

local function _set_preview_item_facing(item_unit, item, world_rotation)
	local node_name = item.rotation_node_on_preview
	local node = node_name and Unit.has_node(item_unit, node_name) and Unit.node(item_unit, node_name) or 1

	Unit.set_local_rotation(item_unit, node, _local_rotation_matching_world(item_unit, node, world_rotation))
end

local function _companion_attach_node(unit_3p)
	local companion_attach_node = unit_3p and Unit.has_node(unit_3p, "ap_companion") and Unit.node(unit_3p, "ap_companion")

	return companion_attach_node
end

UIProfileSpawner.init = function (self, reference_name, world, camera, unit_spawner, force_highest_lod_step, optional_mission_template)
	self._reference_name = reference_name
	self._world = world
	self._camera = camera
	self._unit_spawner = unit_spawner
	self._item_definitions = MasterItems.get_cached()
	self._mission_template = optional_mission_template
	self._visible = true

	if force_highest_lod_step == nil then
		self._force_highest_lod_step = true
	else
		self._force_highest_lod_step = force_highest_lod_step
	end

	self._stream_promises = {}

	self:reset()
end

UIProfileSpawner.reset = function (self)
	if self._single_item_profile_loader then
		self._single_item_profile_loader:destroy()
	end

	self:_despawn_current_character_profile()

	if self._loading_profile_data then
		self._loading_profile_data.profile_loader:destroy()

		self._loading_profile_data = nil
	end

	local single_item_loader_reference_name = self._reference_name .. "_single_item"

	self._single_item_profile_loader = UiCharacterProfilePackageLoader:new(single_item_loader_reference_name, self._item_definitions, self._mission_template)
	self._ignored_slots = {}
	self._default_rotation_angle = 0
	self._rotation_angle = self._default_rotation_angle
	self._previous_rotation_angle = self._rotation_angle
end

UIProfileSpawner.node_world_position = function (self, node_name)
	local character_spawn_data = self._character_spawn_data

	if character_spawn_data then
		local node = self:_node(node_name) or 1
		local unit_3p = character_spawn_data.unit_3p
		local position = Unit.world_position(unit_3p, node)

		return position
	end
end

UIProfileSpawner._node = function (self, node_name)
	local character_spawn_data = self._character_spawn_data

	if character_spawn_data then
		local unit_3p = character_spawn_data.unit_3p
		local node = node_name and Unit.has_node(unit_3p, node_name) and Unit.node(unit_3p, node_name)

		return node
	end
end

UIProfileSpawner.toggle_companion = function (self, visible)
	self._companion_toggle_state = visible

	local loading_profile_data = self._loading_profile_data
	local character_spawn_data = self._character_spawn_data
	local data = loading_profile_data or character_spawn_data

	if data then
		local profile = data.profile
		local loadout = profile.loadout

		for slot_id, _ in pairs(loadout) do
			if COMPANION_SLOT_DEPENDENCIES[slot_id] then
				local ignored = not visible

				self._ignored_slots[slot_id] = ignored
			end
		end
	end
end

UIProfileSpawner.is_companion_showing = function (self)
	return self._companion_toggle_state
end

UIProfileSpawner.toggle_character = function (self, visible)
	self._character_toggle_state = visible

	local loading_profile_data = self._loading_profile_data
	local character_spawn_data = self._character_spawn_data
	local data = loading_profile_data or character_spawn_data

	if data then
		local profile = data.profile
		local loadout = profile.loadout

		for slot_id, _ in pairs(loadout) do
			if not COMPANION_SLOT_DEPENDENCIES[slot_id] then
				local ignored = not visible

				self._ignored_slots[slot_id] = ignored
			end
		end
	end
end

UIProfileSpawner.is_character_showing = function (self)
	return self._character_toggle_state
end

UIProfileSpawner.spawn_profile = function (self, profile, position, rotation, scale_or_nil, state_machine_or_nil, animation_event_or_nil, face_state_machine_key_or_nil, face_animation_event_or_nil, force_highest_mip_or_nil, disable_hair_state_machine_or_nil, optional_unit_3p, optional_ignore_state_machine, companion_data_or_nil)
	if self._loading_profile_data then
		self._loading_profile_data.profile_loader:destroy()

		self._loading_profile_data = nil
	end

	self._profile_loader_index = (self._profile_loader_index or 0) + 1

	local reference_name = self._reference_name .. "_profile_loader_" .. tostring(self._profile_loader_index)
	local character_profile_package_loader = UiCharacterProfilePackageLoader:new(reference_name, self._item_definitions, self._mission_template)
	local loading_items = character_profile_package_loader:load_profile(profile)
	local state_machine = state_machine_or_nil

	if not state_machine then
		local archetype = profile.archetype
		local breed_name = archetype.breed

		state_machine = archetype.portrait_state_machine
	end

	local companion_data = type(companion_data_or_nil) == "table" and companion_data_or_nil or {}

	if not companion_data.position then
		companion_data.position = position and Vector3Box(position)
	else
		companion_data.position = Vector3Box(companion_data.position)
	end

	if not companion_data.rotation then
		companion_data.rotation = rotation and QuaternionBox(rotation)
	else
		companion_data.rotation = QuaternionBox(companion_data.rotation)
	end

	companion_data.original_position = Vector3Box(companion_data.position:unbox())
	companion_data.original_rotation = companion_data.rotation
	self._loading_profile_data = {
		profile = profile,
		profile_loader = character_profile_package_loader,
		reference_name = reference_name,
		position = position and Vector3Box(position),
		rotation = rotation and QuaternionBox(rotation),
		scale = scale_or_nil and Vector3Box(scale_or_nil),
		loading_items = loading_items,
		state_machine = state_machine,
		animation_event = animation_event_or_nil,
		face_state_machine_key = face_state_machine_key_or_nil,
		face_animation_event = face_animation_event_or_nil,
		force_highest_mip = force_highest_mip_or_nil,
		disable_hair_state_machine = not not disable_hair_state_machine_or_nil,
		optional_unit_3p = optional_unit_3p,
		optional_ignore_state_machine = optional_ignore_state_machine,
		companion_data = companion_data,
	}
end

UIProfileSpawner._apply_pending_animation_data = function (self)
	if self._pending_state_machine then
		local state_machine = self._pending_state_machine

		self:assign_state_machine(state_machine)
	end

	if self._pending_animation_event then
		local animation_event = self._pending_animation_event

		self:assign_animation_event(animation_event)
	end

	if self._pending_face_state_machine_key then
		local face_state_machine_key = self._pending_face_state_machine_key

		self:assign_face_state_machine(face_state_machine_key)
	end

	if self._pending_face_animation_event then
		local face_animation_event = self._pending_face_animation_event

		self:assign_face_animation_event(face_animation_event)
	end

	if self._pending_animation_variable_data then
		local index = self._pending_animation_variable_data.index
		local value = self._pending_animation_variable_data.value

		self:assign_animation_variable(index, value)
	end

	if self._pending_companion_state_machine then
		local state_machine = self._pending_companion_state_machine

		self:assign_companion_state_machine(state_machine)
	end

	if self._pending_companion_animation_event then
		local animation_event = self._pending_companion_animation_event

		self:assign_companion_animation_event(animation_event)
	end

	if self._pending_companion_animation_variable_data then
		local index = self._pending_companion_animation_variable_data.index
		local value = self._pending_companion_animation_variable_data.value

		self:assign_companion_animation_variable(index, value)
	end
end

UIProfileSpawner.assign_animation_variable = function (self, index, value)
	local character_spawn_data = self._character_spawn_data

	if character_spawn_data then
		local unit_3p = character_spawn_data.unit_3p
		local variable_id = Unit.animation_find_variable(unit_3p, index)

		if variable_id then
			Unit.animation_set_variable(unit_3p, variable_id, value)
		end

		self._pending_animation_variable_data = nil
	else
		self._pending_animation_variable_data = {
			index = index,
			value = value,
		}
	end
end

UIProfileSpawner.assign_animation_event = function (self, animation_event)
	local character_spawn_data = self._character_spawn_data

	if character_spawn_data and character_spawn_data.streaming_complete then
		if animation_event then
			local unit_3p = character_spawn_data.unit_3p

			if Unit.has_animation_event(unit_3p, animation_event) then
				Unit.animation_event(unit_3p, animation_event)
			end

			self._pending_animation_event = nil
		end
	else
		self._pending_animation_event = animation_event
	end

	if self._loading_profile_data then
		self._loading_profile_data.animation_event = animation_event
	end
end

UIProfileSpawner.assign_face_animation_event = function (self, face_animation_event)
	local character_spawn_data = self._character_spawn_data

	if character_spawn_data and character_spawn_data.streaming_complete then
		if face_animation_event then
			local slots = self._character_spawn_data.slots
			local face_unit = slots.slot_body_face.unit_3p

			if Unit.has_animation_state_machine(face_unit) then
				if Unit.has_animation_event(face_unit, "no_anim") then
					Unit.animation_event(face_unit, "no_anim")
				end

				if Unit.has_animation_event(face_unit, face_animation_event) then
					Unit.animation_event(face_unit, face_animation_event)
				end
			end

			self._pending_face_animation_event = nil
		end
	else
		self._pending_face_animation_event = face_animation_event
	end

	if self._loading_profile_data then
		self._loading_profile_data.face_animation_event = face_animation_event
	end
end

UIProfileSpawner.assign_state_machine = function (self, state_machine, optional_animation_event, optional_face_animation_event)
	local character_spawn_data = self._character_spawn_data

	if character_spawn_data and character_spawn_data.streaming_complete then
		if state_machine then
			local unit_3p = character_spawn_data.unit_3p

			Unit.set_animation_state_machine(unit_3p, state_machine)

			self._pending_state_machine = nil
		end
	else
		self._pending_state_machine = state_machine
	end

	if self._loading_profile_data then
		self._loading_profile_data.state_machine = state_machine
	end

	if optional_animation_event then
		self:assign_animation_event(optional_animation_event)
	end

	if optional_face_animation_event then
		self:assign_face_animation_event(optional_face_animation_event)
	end
end

UIProfileSpawner.assign_companion_animation_variable = function (self, index, value)
	local character_spawn_data = self._character_spawn_data

	if character_spawn_data and character_spawn_data.streaming_complete then
		local companion_unit_3p = character_spawn_data.companion_unit_3p
		local variable_id = Unit.animation_find_variable(companion_unit_3p, index)

		if variable_id then
			Unit.animation_set_variable(companion_unit_3p, variable_id, value)
		end

		self._pending_companion_animation_variable_data = nil
	else
		self._pending_companion_animation_variable_data = {
			index = index,
			value = value,
		}
	end
end

UIProfileSpawner.assign_companion_state_machine = function (self, state_machine, optional_animation_event)
	local character_spawn_data = self._character_spawn_data

	if character_spawn_data and character_spawn_data.streaming_complete then
		if state_machine then
			local companion_unit_3p = character_spawn_data.companion_unit_3p

			if companion_unit_3p then
				Unit.set_animation_state_machine(companion_unit_3p, state_machine)
			end

			self._pending_companion_state_machine = nil
		end
	else
		self._pending_companion_state_machine = state_machine
	end

	if self._loading_profile_data and self._loading_profile_data.companion_data then
		self._loading_profile_data.companion_data.state_machine = state_machine
	end

	if optional_animation_event then
		self:assign_companion_animation_event(optional_animation_event)
	end
end

UIProfileSpawner.assign_companion_animation_event = function (self, animation_event)
	local character_spawn_data = self._character_spawn_data

	if character_spawn_data and character_spawn_data.streaming_complete then
		if animation_event then
			local unit_3p = character_spawn_data.companion_unit_3p

			if unit_3p and Unit.has_animation_event(unit_3p, animation_event) then
				Unit.animation_event(unit_3p, animation_event)
			end

			self._pending_companion_animation_event = nil
		end
	else
		self._pending_companion_animation_event = animation_event
	end

	if self._loading_profile_data and self._loading_profile_data.companion_data then
		self._loading_profile_data.companion_data.animation_event = animation_event
	end
end

UIProfileSpawner.assign_face_state_machine = function (self, face_state_machine_key)
	local character_spawn_data = self._character_spawn_data

	if character_spawn_data and character_spawn_data.streaming_complete then
		local profile = character_spawn_data.profile
		local loadout = profile.loadout
		local slots = character_spawn_data.slots
		local head_item_data = loadout.slot_body_face
		local state_machine_name = head_item_data[face_state_machine_key]
		local face_unit = slots.slot_body_face.unit_3p

		if head_item_data and face_unit and state_machine_name and state_machine_name ~= "" then
			Unit.set_animation_state_machine(face_unit, state_machine_name)
		end

		self._pending_face_state_machine_key = nil
	else
		self._pending_face_state_machine_key = face_state_machine_key
	end

	if self._loading_profile_data then
		self._loading_profile_data.face_state_machine_key = face_state_machine_key
	end
end

local function _check_dirty_children_recursive(changed_items, slot_id, slot_item_or_attachment, visual_slot_ids, depth)
	depth = depth or 0

	local child_dirty = false

	if slot_item_or_attachment.attachments then
		for attachment_slot_id, attachment_data in pairs(slot_item_or_attachment.attachments) do
			child_dirty = _check_dirty_children_recursive(changed_items, attachment_slot_id, attachment_data, visual_slot_ids, depth + 1) or child_dirty
		end
	end

	if slot_item_or_attachment.children then
		for child_slot_id, child_item in pairs(slot_item_or_attachment.children) do
			child_dirty = _check_dirty_children_recursive(changed_items, child_slot_id, child_item, visual_slot_ids, depth + 1) or child_dirty
		end
	end

	if depth == 0 and (child_dirty or changed_items[slot_id]) then
		visual_slot_ids[slot_id] = true

		return true
	end

	return false
end

local function _mark_parent_dirty_recursive(visual_loadout, changed_items, loadout, equipped_items_or_nil, equipped_slot_id, visual_slot_ids)
	local item = changed_items[equipped_slot_id] or equipped_items_or_nil and equipped_items_or_nil[equipped_slot_id] or loadout[equipped_slot_id]

	if not item then
		return
	end

	local parent_slot_names = item.parent_slot_names

	if parent_slot_names then
		for i = 1, #parent_slot_names do
			_mark_parent_dirty_recursive(visual_loadout, changed_items, loadout, equipped_items_or_nil, parent_slot_names[i], visual_slot_ids)
		end
	end

	if visual_loadout[equipped_slot_id] then
		visual_slot_ids[equipped_slot_id] = true
	end
end

local updated_slots_scratch = {}

UIProfileSpawner._change_slot_items = function (self, changed_items, loadout, visual_loadout, equipped_items_or_nil)
	local character_spawn_data = self._character_spawn_data
	local loading_profile_data = self._loading_profile_data
	local use_loader_version = loading_profile_data ~= nil
	local updated_slots = {}
	local visual_slot_ids = {}
	local loading_items = use_loader_version and loading_profile_data.loading_items or character_spawn_data.loading_items

	for slot_id, item in pairs(changed_items) do
		loading_items[slot_id] = item and item.name or nil
		visual_slot_ids[slot_id] = true
		updated_slots[slot_id] = {
			item = item or nil,
			visual_item = visual_loadout[slot_id],
		}
	end

	local profile_loader = use_loader_version and loading_profile_data.profile_loader or self._single_item_profile_loader

	for visual_loadout_slot_id, visual_loadout_item in pairs(visual_loadout) do
		_check_dirty_children_recursive(changed_items, visual_loadout_slot_id, visual_loadout_item, visual_slot_ids)
	end

	for changed_slot_id in pairs(changed_items) do
		_mark_parent_dirty_recursive(visual_loadout, changed_items, loadout, equipped_items_or_nil, changed_slot_id, visual_slot_ids)
	end

	for visual_slot_id, _ in pairs(visual_slot_ids) do
		if not updated_slots[visual_slot_id] then
			updated_slots[visual_slot_id] = {
				item = loadout[visual_slot_id] or nil,
				visual_item = visual_loadout[visual_slot_id],
			}
		end
	end

	local visual_items, non_visual_items = table.partition_map(updated_slots, 2, function (value, visual_items, non_visual_items)
		return value.visual_item and visual_items or non_visual_items
	end)
	local updated_non_visual_slot_ids = ItemSlotUtils.slot_keys_by_priority(non_visual_items, updated_slots_scratch)

	for i = 1, #updated_non_visual_slot_ids do
		local updated_slot_id = updated_non_visual_slot_ids[i]
		local updated_items = updated_slots[updated_slot_id]

		self:cb_on_single_slot_item_loaded(updated_slot_id, updated_items.item)
	end

	local updated_visual_slot_ids = ItemSlotUtils.slot_keys_by_priority(visual_items, updated_slots_scratch)

	for i = 1, #updated_visual_slot_ids do
		local updated_slot_id = updated_visual_slot_ids[i]
		local updated_items = updated_slots[updated_slot_id]
		local updated_visual_item = updated_items.visual_item
		local on_complete_callback = callback(self, "cb_on_single_slot_item_loaded", updated_slot_id, updated_items.item, updated_visual_item)

		profile_loader:load_slot_item(updated_slot_id, updated_visual_item, on_complete_callback)
	end
end

UIProfileSpawner.cb_on_single_slot_item_loaded = function (self, slot_id, item, visual_item)
	local character_spawn_data = self._character_spawn_data
	local loading_profile_data = self._loading_profile_data
	local use_loader_version = loading_profile_data ~= nil
	local profile_loader = use_loader_version and loading_profile_data.profile_loader or character_spawn_data.profile_loader
	local profile = use_loader_version and loading_profile_data.profile or character_spawn_data.profile
	local loadout = profile.loadout
	local current_item = loadout[slot_id]
	local current_item_name = current_item and current_item.name
	local item_name = item and item.name

	if current_item_name ~= item_name then
		return
	end

	loadout[slot_id] = item

	if not use_loader_version then
		self:_equip_item_for_spawned_character(slot_id, item, visual_item)
	end

	local display_item = visual_item

	if display_item then
		profile_loader:load_slot_item(slot_id, display_item)
	end

	if not use_loader_version and self._visible then
		self:_update_items_visibility()
	end
end

UIProfileSpawner.destroy = function (self)
	if self._single_item_profile_loader then
		self._single_item_profile_loader:destroy()

		self._single_item_profile_loader = nil
	end

	self:_despawn_current_character_profile()

	if self._loading_profile_data then
		self._loading_profile_data.profile_loader:destroy()

		self._loading_profile_data = nil
	end

	self:_update_and_remove_stream_promises(nil, true)
end

UIProfileSpawner._sync_profile_changes = function (self)
	local loading_profile_data = self._loading_profile_data
	local character_spawn_data = self._character_spawn_data
	local data = loading_profile_data or character_spawn_data
	local use_loader_version = loading_profile_data ~= nil

	if data then
		local profile = data.profile
		local loadout = profile.loadout
		local loading_items = data.loading_items
		local ignored_slots = self._ignored_slots
		local changed_slots = {}

		for slot_id, config in pairs(ItemSlotSettings) do
			if not ignored_slots[slot_id] and not config.ignore_character_spawning then
				local item = loadout[slot_id]
				local loaded_item_name = loading_items[slot_id]
				local item_name = item and item.name or nil

				if use_loader_version then
					if item_name ~= loaded_item_name then
						if not item then
							changed_slots[slot_id] = false
						else
							changed_slots[slot_id] = item
						end
					end
				else
					local equipped_items = data.equipped_items
					local equipped_item = equipped_items[slot_id]

					if item ~= equipped_item and (item_name ~= loaded_item_name or not item) then
						if not item then
							changed_slots[slot_id] = false
						else
							changed_slots[slot_id] = item
						end
					elseif item == equipped_item and loaded_item_name and loaded_item_name ~= item_name then
						self._single_item_profile_loader:unload_slot(slot_id)

						loading_items[slot_id] = nil
					end
				end
			end
		end

		if not table.is_empty(changed_slots) then
			local modified_loadout = table.clone_instance(profile.loadout)
			local equipped_items = not use_loader_version and data.equipped_items

			for slot_id, item in pairs(changed_slots) do
				if item then
					modified_loadout[slot_id] = item
				end

				if equipped_items then
					local equipped_item = equipped_items[slot_id]

					if equipped_item and equipped_item.hide_slots then
						for i = 1, #equipped_item.hide_slots do
							local hidden_slot = equipped_item.hide_slots[i]

							changed_slots[hidden_slot] = modified_loadout[hidden_slot]
						end
					end
				end
			end

			local visual_loadout = ProfileUtils.generate_visual_loadout(modified_loadout)

			self:_change_slot_items(changed_slots, loadout, visual_loadout, equipped_items or nil)
		end
	end
end

UIProfileSpawner.update = function (self, dt, t, input_service)
	self:_sync_profile_changes()

	if self._character_spawn_data and self._character_spawn_data.streaming_complete then
		if input_service then
			self:_handle_input(input_service, dt)
			self:_update_input_rotation(dt)
			self:_update_auto_rotation(dt, t)
		end

		if not self._character_spawn_data.is_ready then
			self._character_spawn_data.is_ready = true

			if self._visible then
				self:_update_items_visibility()
			end
		end
	end

	local loading_profile_data = self._loading_profile_data

	if loading_profile_data then
		local profile_loader = loading_profile_data.profile_loader

		if profile_loader:is_all_loaded() then
			if self._character_spawn_data then
				self:_despawn_current_character_profile()
			end

			local position = loading_profile_data.position and loading_profile_data.position:unbox()
			local rotation = loading_profile_data.rotation and QuaternionBox.unbox(loading_profile_data.rotation)
			local scale = loading_profile_data.scale and loading_profile_data.scale:unbox()
			local state_machine = loading_profile_data.state_machine
			local animation_event = loading_profile_data.animation_event
			local face_state_machine_key = loading_profile_data.face_state_machine_key
			local face_animation_event = loading_profile_data.face_animation_event
			local force_highest_mip = loading_profile_data.force_highest_mip
			local disable_hair_state_machine = loading_profile_data.disable_hair_state_machine
			local optional_unit_3p = loading_profile_data.optional_unit_3p
			local profile = loading_profile_data.profile
			local optional_ignore_state_machine = loading_profile_data.optional_ignore_state_machine
			local companion_data = loading_profile_data.companion_data

			companion_data.position = companion_data.position:unbox()

			self:_spawn_character_profile(profile, profile_loader, position, rotation, scale, state_machine, animation_event, face_state_machine_key, face_animation_event, force_highest_mip, disable_hair_state_machine, optional_unit_3p, optional_ignore_state_machine, companion_data)

			self._loading_profile_data = nil
		end
	end

	if not self._loading_profile_data then
		local only_companion = self._companion_toggle_state and not self._character_toggle_state

		if only_companion ~= self._only_companion then
			self._only_companion = only_companion

			local position_offset

			if loading_profile_data then
				local position = only_companion and loading_profile_data.position or loading_profile_data.companion_position

				position_offset = position and position:unbox()
			else
				local unit_3p = self._character_spawn_data.unit_3p

				position_offset = only_companion and Unit.local_position(unit_3p, 1) or self._character_spawn_data.companion_position:unbox()
			end

			if position_offset then
				self:_set_companion_position_offset(position_offset)
			end
		end
	end

	self:_update_and_remove_stream_promises(dt)
end

UIProfileSpawner._update_and_remove_stream_promises = function (self, dt, force_remove_all)
	if self._stream_promises then
		local limit = FORCE_STREAM_TIMEOUT + 1

		for stream_promise, stream_data in pairs(self._stream_promises) do
			local time = stream_promise.time or 0
			local added_time = dt or 0
			local on_complete_callback = stream_data.on_complete_callback

			stream_data.time = time + added_time

			if limit <= stream_data.time or force_remove_all then
				if not stream_promise:is_fulfilled() and not stream_promise:is_canceled() then
					stream_promise:cancel()

					if on_complete_callback then
						on_complete_callback()
					end
				end

				self._stream_promises[stream_promise] = nil
			end
		end
	end
end

UIProfileSpawner.spawned = function (self, bypass_check_streaming)
	local character_spawn_data = self._character_spawn_data

	if character_spawn_data then
		return bypass_check_streaming or character_spawn_data.is_ready
	end

	return false
end

UIProfileSpawner.loading = function (self)
	return self._loading_profile_data ~= nil
end

UIProfileSpawner.spawned_character_unit = function (self)
	local character_spawn_data = self._character_spawn_data

	if character_spawn_data then
		local unit_3p = character_spawn_data.unit_3p

		return unit_3p
	end
end

UIProfileSpawner.set_character_position = function (self, position)
	local character_spawn_data = self._character_spawn_data

	if character_spawn_data then
		local unit_3p = character_spawn_data.unit_3p

		Unit.set_local_position(unit_3p, 1, position)
	else
		local loading_profile_data = self._loading_profile_data

		if loading_profile_data then
			loading_profile_data.position = Vector3Box(position)
		end
	end
end

UIProfileSpawner._set_companion_position_offset = function (self, companion_position_offset)
	local character_spawn_data = self._character_spawn_data

	if character_spawn_data then
		local attach_to_character = character_spawn_data.companion_attach_to_character

		if attach_to_character then
			local unit_3p = character_spawn_data.unit_3p
			local companion_attach_node = _companion_attach_node(unit_3p)

			if companion_attach_node then
				local companion_local_position = Unit.local_position(unit_3p, 1) - companion_position_offset

				Unit.set_local_position(unit_3p, companion_attach_node, companion_local_position)
			end
		else
			local companion_unit_3p = character_spawn_data.companion_unit_3p

			Unit.set_local_position(companion_unit_3p, 1, companion_position_offset)
		end

		if not self._only_companion then
			character_spawn_data.companion_position:store(companion_position_offset)
		end
	else
		local loading_profile_data = self._loading_profile_data

		if loading_profile_data then
			loading_profile_data.companion_position = Vector3Box(companion_position_offset)
		end
	end
end

UIProfileSpawner._handle_input = function (self, input_service, dt)
	if not self._rotation_input_disabled then
		local handled = not self._is_controller_rotating and self:_mouse_rotation_input(input_service, dt)

		if not handled then
			self:_controller_rotation_input(input_service, dt)
		end
	end
end

UIProfileSpawner._despawn_current_character_profile = function (self)
	local character_spawn_data = self._character_spawn_data

	if character_spawn_data then
		local profile_loader = character_spawn_data.profile_loader

		self:_despawn_players_gear()
		self._unit_spawner:remove_pending_units()
		self:_despawn_players_characters()
		profile_loader:destroy()

		self._character_spawn_data = nil
	end
end

UIProfileSpawner._despawn_players_characters = function (self)
	local world = self._world
	local character_spawn_data = self._character_spawn_data

	if character_spawn_data and not character_spawn_data.has_external_companion_unit_3p and character_spawn_data.companion_unit_3p then
		local companion_unit_3p = character_spawn_data.companion_unit_3p

		World.destroy_unit(world, companion_unit_3p)

		character_spawn_data.companion_unit_3p = nil
	end

	if character_spawn_data and not character_spawn_data.has_external_unit_3p then
		local unit_3p = character_spawn_data.unit_3p

		World.destroy_unit(world, unit_3p)
	end
end

UIProfileSpawner._despawn_players_gear = function (self)
	local character_spawn_data = self._character_spawn_data

	if character_spawn_data then
		local equipment_component = character_spawn_data.equipment_component
		local equipped_items = character_spawn_data.equipped_items
		local slots = character_spawn_data.slots
		local slot_equip_order = PlayerCharacterConstants.slot_equip_order

		for i = #slot_equip_order, 1, -1 do
			local slot_id = slot_equip_order[i]
			local slot = slots[slot_id]

			if slot and slot.equipped then
				equipment_component:unequip_item(slot)
			end

			equipped_items[slot_id] = nil
		end
	end
end

UIProfileSpawner._spawn_companion = function (self, unit_3p, breed_name, position, rotation, attach_to_character)
	local companion_base_unit = Breeds[breed_name].base_unit
	local companion_unit_3p = World.spawn_unit_ex(self._world, companion_base_unit)

	if attach_to_character then
		local companion_attach_node = _companion_attach_node(unit_3p)

		World.link_unit(self._world, companion_unit_3p, 1, unit_3p, companion_attach_node)
	end

	if self._companion_toggle_state == nil then
		self._companion_toggle_state = true
	end

	self:toggle_companion(self._companion_toggle_state)

	return companion_unit_3p
end

UIProfileSpawner._equip_item_for_spawned_character = function (self, slot_id, item, visual_item)
	local character_spawn_data = self._character_spawn_data
	local unit_3p = character_spawn_data.unit_3p
	local companion_unit_3p = character_spawn_data.companion_unit_3p
	local equipment_component = character_spawn_data.equipment_component
	local equipped_items = character_spawn_data.equipped_items
	local loading_items = character_spawn_data.loading_items
	local breed_name = character_spawn_data.breed_name
	local profile = character_spawn_data.profile
	local force_highest_mip = character_spawn_data.force_highest_mip
	local slots = character_spawn_data.slots
	local slot = slots[slot_id]
	local slot_config = PlayerCharacterConstants.slot_configuration[slot_id]
	local slot_equip_order = PlayerCharacterConstants.slot_equip_order
	local slot_dependency_items

	if slot and slot.equipped then
		slot_dependency_items = equipment_component:unequip_slot_dependencies(slot_config, slots, slot_equip_order)

		equipment_component:unequip_item(slot)
	end

	local unit_spawner = self._unit_spawner

	if unit_spawner then
		unit_spawner:remove_pending_units()
	end

	equipped_items[slot_id] = item
	loading_items[slot_id] = nil

	local parent_item_unit
	local display_item = visual_item

	if slot and display_item then
		local spawn_companion = COMPANION_SLOT_DEPENDENCIES[slot.name] and not companion_unit_3p

		if spawn_companion then
			local position = Unit.world_position(unit_3p, 1)
			local rotation = Unit.local_rotation(unit_3p, 1)
			local archetype = character_spawn_data.archetype
			local companion_breed_name = archetype.companion_breed
			local attach_to_character = character_spawn_data.attach_companion_to_character

			companion_unit_3p = self:_spawn_companion(unit_3p, companion_breed_name, position, rotation, attach_to_character)

			local companion_global_position = self._only_companion and Unit.local_position(unit_3p, 1) or self._character_spawn_data.companion_position:unbox()

			if attach_to_character then
				local companion_attach_node = _companion_attach_node(unit_3p)

				if companion_attach_node then
					local companion_local_position = Unit.local_position(unit_3p, 1) - companion_global_position

					Unit.set_local_position(unit_3p, companion_attach_node, companion_local_position)
				end
			else
				Unit.set_local_position(companion_unit_3p, 1, companion_global_position)
			end
		end

		local deform_override_items = {}
		local profile_wrap_deform_override_item_name = PlayerCharacterBody.body_wrap_deform_item_name(profile)

		if profile_wrap_deform_override_item_name then
			deform_override_items[#deform_override_items + 1] = profile_wrap_deform_override_item_name
		end

		local parent_unit_3p = unit_3p
		local parent_slot_names = ItemSlotSettings[slot_id].forced_parent_slot_names or display_item.parent_slot_names or {}

		for _, parent_slot_name in pairs(parent_slot_names) do
			local parent_slot_unit_3p = slots[parent_slot_name].unit_3p
			local parent_item = slots[parent_slot_name].item
			local profile_face_wrap_deform_override_item_names = PlayerCharacterBody.face_wrap_deform_item_names(item, profile)

			if profile_face_wrap_deform_override_item_names then
				for jj = 1, #profile_face_wrap_deform_override_item_names do
					deform_override_items[#deform_override_items + 1] = profile_face_wrap_deform_override_item_names[jj]
				end
			end

			if parent_slot_unit_3p then
				parent_unit_3p = parent_slot_unit_3p
				parent_item_unit = parent_unit_3p

				local apply_to_parent = display_item.material_override_apply_to_parent

				if apply_to_parent then
					local material_override_items = display_item.material_override_items

					for _, material_override_item in ipairs(material_override_items) do
						VisualLoadoutCustomization.apply_material_override_item(parent_unit_3p, nil, false, material_override_item, false, self._item_definitions)
					end
				end
			else
				Log.warning("UIProfileSpawner", "Item %s cannot attach to unit in slot %s as it is spawned in the wrong order. Fix the slot priority configuration", item.name, parent_slot_name)
			end
		end

		local profile_face_wrap_deform_override_item_names = PlayerCharacterBody.face_wrap_deform_item_names(item, profile)

		if profile_face_wrap_deform_override_item_names then
			for ii = 1, #profile_face_wrap_deform_override_item_names do
				deform_override_items[#deform_override_items + 1] = profile_face_wrap_deform_override_item_names[ii]
			end
		end

		equipment_component:equip_item(parent_unit_3p, nil, slot, display_item, nil, deform_override_items, breed_name, nil, nil, companion_unit_3p)

		local is_cinematic_view = character_spawn_data.is_cinematic_view
		local optional_unlink_item_on_inventory_preview = display_item.optional_unlink_item_on_inventory_preview

		if not is_cinematic_view and optional_unlink_item_on_inventory_preview then
			World.unlink_unit(self._world, slot.unit_3p, true)
			Unit.disable_animation_state_machine(slot.unit_3p)

			local player_position = Unit.world_position(unit_3p, 1)

			Unit.set_local_position(slot.unit_3p, 1, player_position)
		end

		if display_item.rotate_with_player_on_preview then
			_set_preview_item_facing(slot.unit_3p, item, Unit.world_rotation(unit_3p, 1))
		end

		if slot_dependency_items then
			equipment_component:equip_slot_dependencies(profile, slots, slot_equip_order, slot_dependency_items, deform_override_items, unit_3p, nil, companion_unit_3p)
		end

		if parent_item_unit then
			Unit.set_unit_visibility(parent_item_unit, false, true)
		end

		local on_complete_callback = callback(self, "cb_on_unit_3p_streaming_complete_equip_item", parent_item_unit)

		if force_highest_mip then
			self:_force_stream(unit_3p, on_complete_callback)
		else
			on_complete_callback()
		end
	end
end

UIProfileSpawner.ignore_slot = function (self, slot_id)
	self._ignored_slots[slot_id] = true
end

UIProfileSpawner._spawn_character_profile = function (self, profile, profile_loader, position, rotation, scale, state_machine, animation_event, face_state_machine_key, face_animation_event, force_highest_mip, disable_hair_state_machine, optional_unit_3p, optional_ignore_state_machine, companion_data)
	local loadout = profile.loadout
	local visual_loadout = ProfileUtils.generate_visual_loadout(loadout)
	local archetype = profile.archetype
	local archetype_name = archetype.name
	local breed_name = archetype.breed
	local breed_settings = Breeds[breed_name]
	local base_unit = breed_settings.base_unit
	local companion_unit_3p, companion_position, companion_ignore, companion_state_machine, companion_animation_event, companion_optional_ignore_state_machine, companion_optional_unit_3p
	local companion_attach_to_character = true

	if companion_data then
		companion_optional_unit_3p = companion_data.optional_unit_3p
		companion_unit_3p = companion_data.optional_unit_3p
		companion_position = companion_data.position
		companion_state_machine = companion_data.state_machine
		companion_animation_event = companion_data.animation_event
		companion_optional_ignore_state_machine = companion_data.ignore_state_machine
		companion_ignore = companion_data.ignore

		if companion_data.attach_to_character ~= nil then
			companion_attach_to_character = companion_data.attach_to_character
		end
	end

	position = position or Vector3.zero()
	rotation = rotation or Quaternion.identity()

	local spawn_rotation = rotation

	if self._rotation_angle and self._rotation_angle ~= 0 then
		local character_rotation_angle = Quaternion.axis_angle(Vector3(0, 0, 1), -self._rotation_angle)

		spawn_rotation = Quaternion.multiply(character_rotation_angle, spawn_rotation)
	end

	local unit_3p = optional_unit_3p

	if not unit_3p then
		if scale then
			local pose = Matrix4x4.from_quaternion_position(rotation, position)

			Matrix4x4.set_scale(pose, scale)

			unit_3p = World.spawn_unit_ex(self._world, base_unit, nil, pose)
		else
			unit_3p = World.spawn_unit_ex(self._world, base_unit, nil, position, spawn_rotation)
		end

		if self._character_toggle_state == nil then
			self._character_toggle_state = true
		end
	end

	local gear_slots = {}
	local ignored_slots = self._ignored_slots

	for slot_id, config in pairs(SLOT_CONFIGURATION) do
		local settings = ItemSlotSettings[slot_id]

		if not ignored_slots[slot_id] and not settings.ignore_character_spawning then
			gear_slots[slot_id] = config
		end
	end

	local slot_options = {
		slot_primary = {
			skip_link_children = false,
		},
		slot_secondary = {
			skip_link_children = true,
		},
	}
	local equipment_component = EquipmentComponent:new(self._world, self._item_definitions, self._unit_spawner, unit_3p, nil, nil, self._force_highest_lod_step, true)
	local slots = equipment_component.initialize_equipment(gear_slots, breed_settings, slot_options)
	local slot_equip_order = PlayerCharacterConstants.slot_equip_order
	local reference_name = self._reference_name
	local is_cinematic_view = string.find(reference_name, "MissionIntroView", 1, true) or string.find(reference_name, "EndView", 1, true) or string.find(reference_name, "CutsceneCharacterExtension", 1, true) or string.find(reference_name, "LobbyView", 1, true)
	local equipped_items = {}

	for ii = 1, #slot_equip_order do
		local skip_slot
		local slot_id = slot_equip_order[ii]
		local slot = slots[slot_id]
		local item = loadout[slot_id]
		local visual_item = visual_loadout[slot_id]

		if item then
			equipped_items[slot_id] = item
		end

		local display_item = visual_item

		if slot and display_item then
			if COMPANION_SLOT_DEPENDENCIES[slot.name] then
				if companion_ignore then
					skip_slot = true
				elseif not companion_unit_3p then
					companion_position = companion_position or position

					local companion_breed_name = archetype.companion_breed

					companion_unit_3p = self:_spawn_companion(unit_3p, companion_breed_name, companion_position, spawn_rotation, companion_attach_to_character)

					local companion_global_position = self._only_companion and Unit.local_position(unit_3p, 1) or companion_position

					if companion_attach_to_character then
						local companion_attach_node = _companion_attach_node(unit_3p)

						if companion_attach_node then
							local only_companion_global_position = self._only_companion and Unit.local_position(unit_3p, 1) or companion_position
							local companion_local_position = Unit.local_position(unit_3p, 1) - only_companion_global_position

							Unit.set_local_position(unit_3p, companion_attach_node, companion_local_position)
						end
					else
						Unit.set_local_position(companion_unit_3p, 1, companion_global_position)
					end
				end
			end

			if not skip_slot then
				local deform_override_items = {}
				local profile_wrap_deform_override_item_name = PlayerCharacterBody.body_wrap_deform_item_name(profile)

				if profile_wrap_deform_override_item_name then
					deform_override_items[#deform_override_items + 1] = profile_wrap_deform_override_item_name
				end

				local parent_unit_3p = unit_3p
				local parent_slot_names = ItemSlotSettings[slot_id].forced_parent_slot_names or display_item.parent_slot_names or {}

				for _, parent_slot_name in pairs(parent_slot_names) do
					local parent_slot = slots[parent_slot_name]
					local parent_slot_unit_3p = parent_slot and parent_slot.unit_3p
					local parent_item = parent_slot and parent_slot.item
					local profile_face_wrap_deform_override_item_names = PlayerCharacterBody.face_wrap_deform_item_names(item, profile)

					if profile_face_wrap_deform_override_item_names then
						for jj = 1, #profile_face_wrap_deform_override_item_names do
							deform_override_items[#deform_override_items + 1] = profile_face_wrap_deform_override_item_names[jj]
						end
					end

					if parent_slot_unit_3p then
						parent_unit_3p = parent_slot_unit_3p

						local apply_to_parent = item.material_override_apply_to_parent

						if apply_to_parent then
							local material_override_items = display_item.material_override_items

							for _, material_override_item in ipairs(material_override_items) do
								VisualLoadoutCustomization.apply_material_override_item(parent_unit_3p, nil, false, material_override_item, false, self._item_definitions)
							end
						end
					else
						Log.warning("UIProfileSpawner", "Item %s cannot attach to unit in slot %s as it is spawned in the wrong order. Fix the slot priority configuration", item.name, parent_slot_name)
					end
				end

				local profile_face_wrap_deform_override_item_names = PlayerCharacterBody.face_wrap_deform_item_names(item, profile)

				if profile_face_wrap_deform_override_item_names then
					for jj = 1, #profile_face_wrap_deform_override_item_names do
						deform_override_items[#deform_override_items + 1] = profile_face_wrap_deform_override_item_names[jj]
					end
				end

				equipment_component:equip_item(parent_unit_3p, nil, slot, display_item, nil, deform_override_items, breed_name, nil, nil, companion_unit_3p)

				local optional_unlink_item_on_inventory_preview = display_item.optional_unlink_item_on_inventory_preview

				if not is_cinematic_view and optional_unlink_item_on_inventory_preview then
					World.unlink_unit(self._world, slot.unit_3p, true)
					Unit.disable_animation_state_machine(slot.unit_3p)

					local player_position = Unit.world_position(unit_3p, 1)

					Unit.set_local_position(slot.unit_3p, 1, player_position)
				end

				if display_item.rotate_with_player_on_preview then
					_set_preview_item_facing(slot.unit_3p, item, Unit.world_rotation(unit_3p, 1))
				end
			end
		end

		if unit_3p and not self._visible then
			Unit.set_unit_visibility(unit_3p, false, true)
		end
	end

	if state_machine and not optional_ignore_state_machine then
		self:assign_state_machine(state_machine)
	end

	if animation_event then
		self:assign_animation_event(animation_event)
	end

	if face_state_machine_key then
		self:assign_face_state_machine(face_state_machine_key)
	end

	if face_animation_event then
		self:assign_face_animation_event(face_animation_event)
	end

	if companion_unit_3p then
		if companion_state_machine and not companion_optional_ignore_state_machine then
			self:assign_companion_state_machine(companion_state_machine)
		end

		if companion_animation_event then
			self:assign_companion_animation_event(companion_animation_event)
		end
	end

	local character_spawn_data = {
		is_ready = false,
		streaming_complete = false,
		slots = slots,
		archetype = archetype,
		archetype_name = archetype_name,
		breed_name = breed_name,
		equipment_component = equipment_component,
		equipped_items = equipped_items,
		profile_loader = profile_loader,
		rotation = rotation and QuaternionBox(rotation),
		loading_items = {},
		profile = profile,
		unit_3p = unit_3p,
		disable_hair_state_machine = disable_hair_state_machine,
		has_external_unit_3p = optional_unit_3p ~= nil,
		force_highest_mip = force_highest_mip,
		companion_unit_3p = companion_unit_3p,
		has_external_companion_unit_3p = companion_optional_unit_3p ~= nil,
		companion_position = Vector3Box(self._loading_profile_data.companion_data.original_position:unbox()),
		companion_rotation = self._loading_profile_data.companion_data.original_rotation,
		companion_ignore = companion_ignore,
		companion_attach_to_character = companion_attach_to_character,
		is_cinematic_view = is_cinematic_view,
	}

	self._character_spawn_data = character_spawn_data

	local wield_slot_id = self._request_wield_slot_id

	if not wield_slot_id or self._ignored_slots[wield_slot_id] then
		wield_slot_id = "slot_unarmed"
	end

	self:wield_slot(wield_slot_id)

	local on_complete_callback = callback(self, "cb_on_unit_3p_streaming_complete", unit_3p)

	if force_highest_mip then
		self:_force_stream(unit_3p, on_complete_callback)
	else
		on_complete_callback()
	end
end

UIProfileSpawner._force_stream = function (self, unit_3p, on_complete_callback)
	local mesh_complete_promise = Promise.new()
	local texture_complete_promise = Promise.new()

	Unit.force_stream_meshes(unit_3p, function (timeout)
		return mesh_complete_promise:resolve(timeout)
	end, true, FORCE_STREAM_TIMEOUT)
	Unit.force_stream_textures(unit_3p, function (timeout)
		return texture_complete_promise:resolve(timeout)
	end, true, FORCE_STREAM_TIMEOUT)

	local stream_promise = Promise.all(mesh_complete_promise, texture_complete_promise)

	stream_promise:next(function (timeouts)
		local timeout_mesh, timeout_texture = unpack(timeouts)
		local timeout = timeout_mesh or timeout_texture

		self._stream_promises[stream_promise] = nil

		return on_complete_callback(timeout)
	end)

	self._stream_promises[stream_promise] = {
		on_complete_callback = on_complete_callback,
	}
end

UIProfileSpawner.cb_on_unit_3p_streaming_complete_equip_item = function (self, unit_3p, timeout)
	if timeout then
		Log.info("UIProfileSpawner", "[cb_on_unit_3p_streaming_complete_equip_item] unit: %s", tostring(unit_3p))
	end

	local character_spawn_data = self._character_spawn_data

	if character_spawn_data and character_spawn_data.streaming_complete and self._visible then
		self:_update_items_visibility()
	end
end

UIProfileSpawner.cb_on_unit_3p_streaming_complete = function (self, unit_3p, timeout)
	if timeout then
		Log.info("UIProfileSpawner", "[cb_on_unit_3p_streaming_complete] unit: %s", tostring(unit_3p))
	end

	local character_spawn_data = self._character_spawn_data

	if character_spawn_data and character_spawn_data.unit_3p == unit_3p then
		character_spawn_data.streaming_complete = true

		self:_apply_pending_animation_data()

		local disable_hair_state_machine = character_spawn_data.disable_hair_state_machine

		if disable_hair_state_machine then
			local slots = character_spawn_data.slots
			local hair_unit = slots.slot_body_hair.unit_3p

			if hair_unit then
				Unit.disable_animation_state_machine(hair_unit)
			end
		end

		if self._visible then
			self:_update_items_visibility()
		end
	end
end

UIProfileSpawner.wield_slot = function (self, slot_id)
	local character_spawn_data = self._character_spawn_data

	if not character_spawn_data then
		self._request_wield_slot_id = slot_id

		return
	end

	self._request_wield_slot_id = nil

	local equipment_component = character_spawn_data.equipment_component
	local first_person_mode = character_spawn_data.first_person_mode
	local slots = character_spawn_data.slots
	local wield_slot = slots[slot_id]

	equipment_component.wield_slot(wield_slot, first_person_mode)

	character_spawn_data.wielded_slot = wield_slot

	if self._visible then
		self:_update_items_visibility()
	end
end

UIProfileSpawner.set_visibility = function (self, visible)
	local update = visible ~= self._visible

	self._visible = visible

	if update then
		self:_update_items_visibility()
	end
end

UIProfileSpawner._update_items_visibility = function (self)
	local character_spawn_data = self._character_spawn_data

	if not character_spawn_data then
		return
	end

	local spawn_data = self._character_spawn_data
	local equipment_component = spawn_data.equipment_component
	local slots = spawn_data.slots
	local wielded_slot = spawn_data.wielded_slot
	local wielded_slot_name = wielded_slot and wielded_slot.name or nil
	local unit_3p = spawn_data.unit_3p
	local companion_unit_3p = spawn_data.companion_unit_3p
	local unit_1p = spawn_data.unit_1p
	local first_person_mode = spawn_data.first_person_mode

	if self._visible then
		equipment_component.update_item_visibility(slots, wielded_slot_name, unit_3p, unit_1p, first_person_mode, self._item_definitions)

		if companion_unit_3p then
			Unit.set_unit_visibility(companion_unit_3p, true, true)
		end
	else
		Unit.set_unit_visibility(unit_3p, false, true)

		if companion_unit_3p then
			Unit.set_unit_visibility(companion_unit_3p, false, true)
		end
	end
end

UIProfileSpawner._update_input_rotation = function (self, dt)
	local character_spawn_data = self._character_spawn_data

	if not character_spawn_data then
		return
	end

	if self._auto_rotation_return then
		return
	end

	local unit_3p = character_spawn_data.unit_3p
	local rotation_angle

	if self._rotate_instantly then
		rotation_angle = self._rotation_angle
	else
		rotation_angle = math.lerp(self._previous_rotation_angle, self._rotation_angle, 0.2)
	end

	self._previous_rotation_angle = rotation_angle

	local character_rotation = Quaternion.axis_angle(Vector3(0, 0, 1), -rotation_angle)
	local boxed_start_rotation = character_spawn_data.rotation

	if boxed_start_rotation then
		local start_rotation = QuaternionBox.unbox(boxed_start_rotation)

		character_rotation = Quaternion.multiply(start_rotation, character_rotation)
	end

	Unit.set_local_rotation(unit_3p, 1, character_rotation)

	local slots = character_spawn_data.slots
	local is_cinematic_view = character_spawn_data.is_cinematic_view

	if not is_cinematic_view then
		for _, slot in pairs(slots) do
			local item_unit = slot.unit_3p
			local item = slot.item

			if item_unit and item and item.rotate_with_player_on_preview then
				_set_preview_item_facing(item_unit, item, Unit.world_rotation(unit_3p, 1))
			end
		end
	end
end

UIProfileSpawner._update_auto_rotation = function (self, dt, t)
	local character_spawn_data = self._character_spawn_data

	if not character_spawn_data then
		return
	end

	if not self._auto_rotation_return then
		return
	end

	if self._rotation_angle ~= self._default_rotation_angle then
		local lerp_t = math.clamp01(self._auto_rotation_lerp_t + dt * math.lerp(0.1, 1, math.abs(math.sin(t))) * math.lerp(self._auto_rotation_speed_modifier_start, self._auto_rotation_speed_modifier_end, math.ease_in_out_sine(self._auto_rotation_lerp_t + dt)))

		self._auto_rotation_lerp_t = lerp_t

		local new_rotation_angle = math.lerp(self._auto_rotation_start_angle, self._default_rotation_angle, math.ease_out_back(math.ease_out_bounce(lerp_t)))
		local unit_3p = character_spawn_data.unit_3p
		local character_rotation = Quaternion.axis_angle(Vector3(0, 0, 1), -new_rotation_angle)
		local boxed_start_rotation = character_spawn_data.rotation

		if boxed_start_rotation then
			local start_rotation = QuaternionBox.unbox(boxed_start_rotation)

			character_rotation = Quaternion.multiply(start_rotation, character_rotation)
		end

		Unit.set_local_rotation(unit_3p, 1, character_rotation)

		self._rotation_angle = new_rotation_angle
		self._previous_rotation_angle = new_rotation_angle
	end
end

UIProfileSpawner._set_character_rotation = function (self, angle, instant)
	self._rotation_angle = angle
	self._rotate_instantly = instant
end

UIProfileSpawner.set_auto_rotation_return = function (self, enabled)
	local auto_rotation_start_angle = self._rotation_angle % PI_2

	if auto_rotation_start_angle > PI then
		auto_rotation_start_angle = -(PI_2 - auto_rotation_start_angle)
	end

	self._auto_rotation_start_angle = auto_rotation_start_angle
	self._auto_rotation_speed_modifier_start = math.lerp(0.15, 0.25, 1 - math.abs(auto_rotation_start_angle / PI))
	self._auto_rotation_speed_modifier_end = math.lerp(0.05, 0.1, 1 - math.abs(auto_rotation_start_angle / PI))
	self._auto_rotation_return = enabled
	self._auto_rotation_lerp_t = 0

	if not enabled then
		self:_set_character_rotation(auto_rotation_start_angle, true)
	end
end

UIProfileSpawner.disable_rotation_input = function (self, disabled)
	self._rotation_input_disabled = disabled
end

local MOUSE_ROTATION_SCALE = 0.3333333333333333
local _mouse_pos_temp = {}

UIProfileSpawner._mouse_rotation_input = function (self, input_service, dt)
	local mouse = input_service and input_service:get("cursor")

	if not mouse then
		return
	end

	local can_rotate = self._is_rotating or self:_is_character_pressed(input_service)
	local handled = false

	if can_rotate then
		if input_service:get("left_pressed") then
			self._is_rotating = true
			self._last_mouse_position = nil
			handled = true
		end

		if input_service:get("right_pressed") then
			self._previous_rotation_angle = self._previous_rotation_angle % PI_2

			if self._previous_rotation_angle > PI then
				self._previous_rotation_angle = -(PI_2 - self._previous_rotation_angle)
			end

			self:_set_character_rotation(self._default_rotation_angle)

			handled = true
		end
	end

	local is_moving_camera = self._is_rotating
	local mouse_hold = input_service:get("left_hold")

	if is_moving_camera and mouse_hold then
		if self._last_mouse_position then
			local angle = self._rotation_angle - (mouse.x - self._last_mouse_position[1]) * dt * MOUSE_ROTATION_SCALE

			self:_set_character_rotation(angle)
		end

		_mouse_pos_temp[1] = mouse.x
		_mouse_pos_temp[2] = mouse.y
		self._last_mouse_position = _mouse_pos_temp
		handled = true
	elseif is_moving_camera then
		self._is_rotating = false
		handled = true
	end

	return handled
end

local GAMEPAD_ROTATION_EPSILON_SQUARED = 0.010000000000000002
local GAMEPAD_ROTATION_SCALE = 5

UIProfileSpawner._controller_rotation_input = function (self, input_service, dt)
	local camera_move = input_service and input_service:get("navigate_controller_right")

	if not camera_move then
		return
	end

	if camera_move and Vector3.length_squared(camera_move) > GAMEPAD_ROTATION_EPSILON_SQUARED then
		local angle = self._rotation_angle + -camera_move.x * dt * GAMEPAD_ROTATION_SCALE

		self:_set_character_rotation(angle)

		self._is_rotating = true
		self._is_controller_rotating = true
	elseif self._is_rotating then
		self._is_rotating = false
		self._is_controller_rotating = false
	end
end

UIProfileSpawner._is_character_pressed = function (self, input_service)
	local input_pressed = input_service:get("left_pressed") or input_service:get("right_pressed")

	if input_pressed then
		local physics_world = World.physics_world(self._world)

		if not physics_world then
			return
		end

		local camera = self._camera

		if physics_world and camera then
			local cursor_name = "cursor"
			local cursor = input_service:get(cursor_name) or NilCursor
			local screen_height = RESOLUTION_LOOKUP.height

			cursor[2] = screen_height - cursor[2]

			local from = Camera.screen_to_world(camera, Vector3(cursor[1], cursor[2], 0), 0)
			local direction = Camera.screen_to_world(camera, cursor, 1) - from
			local to = Vector3.normalize(direction)

			if self._companion_toggle_state then
				local hit_unit, _ = self:_get_raycast_hit(from, to, physics_world, "type_minion_detection")

				if hit_unit then
					return true
				end
			end

			if self._character_toggle_state then
				local hit_unit, _ = self:_get_raycast_hit(from, to, physics_world, "filter_player_detection")

				if hit_unit then
					return true
				end
			end
		end
	end
end

local INDEX_DISTANCE = 2
local INDEX_ACTOR = 4

UIProfileSpawner._get_raycast_hit = function (self, from, to, physics_world, collision_filter)
	local results = PhysicsWorld.raycast(physics_world, from, to, 10, "all", "collision_filter", collision_filter)

	if not results then
		return nil, nil
	end

	local closest_distance = math.huge
	local closest_hit
	local num_hits = #results

	for ii = 1, num_hits do
		local hit = results[ii]
		local hit_distance = hit[INDEX_DISTANCE]

		if hit_distance < closest_distance then
			closest_distance = hit_distance
			closest_hit = hit
		end
	end

	if closest_hit then
		local hit_actor = closest_hit[INDEX_ACTOR]
		local hit_unit = Actor.unit(hit_actor)

		return hit_unit, hit_actor
	end
end

UIProfileSpawner.character_scale = function (self)
	local character_spawn_data = self._character_spawn_data

	if character_spawn_data then
		local unit = character_spawn_data.unit_3p

		return Unit.local_scale(unit, 1)
	end

	return nil
end

UIProfileSpawner.rotation_angle = function (self)
	return self._rotation_angle
end

UIProfileSpawner.set_character_scale = function (self, scale_value)
	local character_spawn_data = self._character_spawn_data

	if character_spawn_data then
		local unit = character_spawn_data.unit_3p
		local scale = Vector3(scale_value, scale_value, scale_value)

		Unit.set_local_scale(unit, 1, scale)
	end
end

UIProfileSpawner.set_character_rotation = function (self, angle, instant)
	self:_set_character_rotation(angle, instant)
end

UIProfileSpawner.set_character_default_rotation = function (self, angle, ignore_direct_application)
	self._default_rotation_angle = angle

	if not ignore_direct_application then
		self:_set_character_rotation(angle - 0.001)
	end
end

UIProfileSpawner.unit_3p_from_slot = function (self, slot_id)
	local character_spawn_data = self._character_spawn_data

	if character_spawn_data then
		local slot = character_spawn_data.slots[slot_id]

		if slot then
			local unit = slot.unit_3p

			return unit
		end
	end

	return nil
end

return UIProfileSpawner
