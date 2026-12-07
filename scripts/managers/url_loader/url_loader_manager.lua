-- chunkname: @scripts/managers/url_loader/url_loader_manager.lua

local Promise = require("scripts/foundation/utilities/promise")

UrlTextureBindingTracker = UrlTextureBindingTracker or {
	by_material = {},
	by_resource = {},
	materials_by_gui = {},
	gui_by_material = {},
	unloaded = setmetatable({}, {
		__mode = "k",
	}),
}

local function _remove_holder(resource, material, slot)
	local holders = UrlTextureBindingTracker.by_resource[resource]

	if not holders then
		return
	end

	for i = #holders, 1, -1 do
		local holder = holders[i]

		if holder.material == material and holder.slot == slot then
			table.remove(holders, i)
		end
	end

	if #holders == 0 then
		UrlTextureBindingTracker.by_resource[resource] = nil
	end
end

local function _unbind_slot(material, slot)
	local slots = UrlTextureBindingTracker.by_material[material]
	local resource = slots and slots[slot]

	if not resource then
		return
	end

	slots[slot] = nil

	if not next(slots) then
		UrlTextureBindingTracker.by_material[material] = nil
	end

	_remove_holder(resource, material, slot)
end

local function _bind_slot(material, slot, resource)
	_unbind_slot(material, slot)

	local slots = UrlTextureBindingTracker.by_material[material]

	if not slots then
		slots = {}
		UrlTextureBindingTracker.by_material[material] = slots
	end

	slots[slot] = resource

	local holders = UrlTextureBindingTracker.by_resource[resource]

	if not holders then
		holders = {}
		UrlTextureBindingTracker.by_resource[resource] = holders
	end

	holders[#holders + 1] = {
		material = material,
		slot = slot,
	}
end

local function _drop_material_bindings(material)
	local slots = UrlTextureBindingTracker.by_material[material]

	if slots then
		UrlTextureBindingTracker.by_material[material] = nil

		for slot, resource in pairs(slots) do
			_remove_holder(resource, material, slot)
		end
	end

	local gui = UrlTextureBindingTracker.gui_by_material[material]

	if gui then
		local materials = UrlTextureBindingTracker.materials_by_gui[gui]

		if materials then
			materials[material] = nil
		end

		UrlTextureBindingTracker.gui_by_material[material] = nil
	end
end

local function _release_texture_holds(texture)
	local holders = UrlTextureBindingTracker.by_resource[texture]

	UrlTextureBindingTracker.by_resource[texture] = nil
	UrlTextureBindingTracker.unloaded[texture] = true

	if not holders then
		return
	end

	local set_resource = UrlTextureBindingTracker.set_resource

	for i = 1, #holders do
		local holder = holders[i]
		local material = holder.material
		local slot = holder.slot
		local slots = UrlTextureBindingTracker.by_material[material]

		if slots then
			slots[slot] = nil

			if not next(slots) then
				UrlTextureBindingTracker.by_material[material] = nil
			end
		end

		set_resource(material, slot, nil)
	end
end

local function _install_texture_binding_hooks()
	if UrlTextureBindingTracker.hooked then
		return
	end

	if not Material or not Gui or not World then
		return
	end

	UrlTextureBindingTracker.set_resource = Material.set_resource
	UrlTextureBindingTracker.create_material = Gui.create_material
	UrlTextureBindingTracker.destroy_material = Gui.destroy_material
	UrlTextureBindingTracker.destroy_gui = World.destroy_gui
	UrlTextureBindingTracker.hooked = true

	Material.set_resource = function (material, slot, resource)
		if resource and UrlTextureBindingTracker.unloaded[resource] then
			_unbind_slot(material, slot)

			return UrlTextureBindingTracker.set_resource(material, slot, nil)
		end

		local slots = UrlTextureBindingTracker.by_material[material]

		if resource and slots and slots[slot] == resource then
			return UrlTextureBindingTracker.set_resource(material, slot, resource)
		end

		if resource then
			_bind_slot(material, slot, resource)
		else
			_unbind_slot(material, slot)
		end

		return UrlTextureBindingTracker.set_resource(material, slot, resource)
	end

	Gui.create_material = function (gui, ...)
		local material = UrlTextureBindingTracker.create_material(gui, ...)
		local materials = UrlTextureBindingTracker.materials_by_gui[gui]

		if not materials then
			materials = {}
			UrlTextureBindingTracker.materials_by_gui[gui] = materials
		end

		materials[material] = true
		UrlTextureBindingTracker.gui_by_material[material] = gui

		return material
	end

	Gui.destroy_material = function (gui, material)
		_drop_material_bindings(material)

		return UrlTextureBindingTracker.destroy_material(gui, material)
	end

	World.destroy_gui = function (world, gui)
		local materials = UrlTextureBindingTracker.materials_by_gui[gui]

		if materials then
			for material in pairs(materials) do
				local slots = UrlTextureBindingTracker.by_material[material]

				if slots then
					UrlTextureBindingTracker.by_material[material] = nil

					for slot, resource in pairs(slots) do
						_remove_holder(resource, material, slot)
					end
				end

				UrlTextureBindingTracker.gui_by_material[material] = nil
			end

			UrlTextureBindingTracker.materials_by_gui[gui] = nil
		end

		return UrlTextureBindingTracker.destroy_gui(world, gui)
	end
end

local UrlLoaderManager = class("UrlLoaderManager")

UrlLoaderManager.init = function (self)
	self._cached_textures = {}
	self._cached_promises = {}
	self._reference_count = {}
	self._url_to_context = {}

	_install_texture_binding_hooks()
end

UrlLoaderManager._on_load_texture_ok = function (self, url, backend_data)
	local texture_data = {
		is_ok = true,
		url = url,
		texture = backend_data.texture,
		width = backend_data.texture_width,
		height = backend_data.texture_height,
	}

	self._cached_promises[url] = nil
	self._url_to_context[url] = nil
	self._cached_textures[url] = texture_data

	return texture_data
end

UrlLoaderManager._on_load_texture_error = function (self, url, backend_error)
	local error_string = type(backend_error) == "table" and table.tostring(backend_error, 3) or backend_error

	Log.warning("UrlLoaderManager", "Failed to load texture data for url '%s' with error: %s", url, error_string)

	local context = self._url_to_context[url]

	if context then
		context.time = Managers.time:time("main") - context.time

		Managers.telemetry_events:image_request_failed(url, context)
	end

	local texture_data = {
		is_ok = false,
		url = url,
	}

	self._cached_promises[url] = nil
	self._url_to_context[url] = nil
	self._cached_textures[url] = texture_data

	return Promise.rejected(texture_data)
end

UrlLoaderManager.load_texture = function (self, url, require_auth, optional_reason)
	self._reference_count[url] = (self._reference_count[url] or 0) + 1

	local cached_promise = self._cached_promises[url]

	if cached_promise then
		return cached_promise
	end

	local texture_data = self._cached_textures[url]

	if texture_data then
		local create_promise = texture_data.is_ok and Promise.resolved or Promise.rejected

		return create_promise(texture_data)
	end

	self._url_to_context[url] = {
		reason = optional_reason or "unknown",
		time = Managers.time:time("main"),
	}

	local promise = Managers.backend:url_request(url, {
		require_auth = require_auth ~= false,
	}):next(callback(self, "_on_load_texture_ok", url), callback(self, "_on_load_texture_error", url))

	self._cached_promises[url] = promise

	return promise
end

UrlLoaderManager._destroy_texture_data = function (self, url)
	local texture_data = self._cached_textures[url]

	self._cached_textures[url] = nil
	self._reference_count[url] = nil

	local texture = texture_data.texture

	if texture then
		_release_texture_holds(texture)
		Backend.unload_texture(texture)
	end
end

UrlLoaderManager.unload_texture = function (self, url)
	local count = self._reference_count[url]

	count = count - 1
	self._reference_count[url] = count

	local should_destroy = count == 0
	local has_data = self._cached_textures[url] ~= nil

	if should_destroy and has_data then
		self:_destroy_texture_data(url)
	end
end

UrlLoaderManager.update = function (self, dt, t)
	local reference_count = self._reference_count

	for url, count in pairs(reference_count) do
		local has_promise = self._cached_promises[url] ~= nil

		if count == 0 and not has_promise then
			self:_destroy_texture_data(url)
		end
	end
end

UrlLoaderManager.destroy = function (self)
	for _, promise in pairs(self._cached_promises) do
		promise:cancel()
	end
end

return UrlLoaderManager
