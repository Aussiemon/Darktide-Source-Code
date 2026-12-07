-- chunkname: @scripts/extension_systems/liquid_area/liquid_area_system.lua

require("scripts/extension_systems/liquid_area/liquid_area_extension")
require("scripts/extension_systems/liquid_area/husk_liquid_area_extension")

local LiquidAreaTemplates = require("scripts/settings/liquid_area/liquid_area_templates")
local LiquidAreaDrawer = require("scripts/extension_systems/liquid_area/liquid_area_drawer")
local Navigation = require("scripts/extension_systems/navigation/utilities/navigation")
local LiquidAreaSystem = class("LiquidAreaSystem", "ExtensionSystemBase")
local NAV_TAG_LAYER_COSTS = {}

LiquidAreaSystem.init = function (self, ...)
	LiquidAreaSystem.super.init(self, ...)

	self._liquid_paint_id = 0
	self._liquid_paint_id_to_unit_map = {}

	local world = self._world
	local liquid_particle_group = World.create_particle_group(world)

	self._liquid_particle_group = liquid_particle_group

	local drawers = {}

	for name, template in pairs(LiquidAreaTemplates) do
		if template.use_liquid_drawer then
			drawers[name] = LiquidAreaDrawer:new(world, template, liquid_particle_group)
		end
	end

	self._drawers = drawers
end

LiquidAreaSystem.update = function (self, context, dt, t)
	local listener_position_or_nil
	local local_player = Managers.player:local_player(1)

	if local_player then
		local viewport_name = local_player.viewport_name
		local listener_pose = Managers.state.camera:listener_pose(viewport_name)

		listener_position_or_nil = Matrix4x4.translation(listener_pose)
	end

	LiquidAreaSystem.super.update(self, context, dt, t, listener_position_or_nil)
end

LiquidAreaSystem.on_gameplay_post_init = function (self, level)
	if self._is_server then
		local traverse_logic, nav_tag_cost_table = Navigation.create_traverse_logic(self._nav_world, NAV_TAG_LAYER_COSTS, nil, false)

		self._traverse_logic, self._nav_tag_cost_table = traverse_logic, nav_tag_cost_table
		self._extension_init_context.traverse_logic = traverse_logic
	else
		local traverse_logic = Managers.state.nav_mesh:client_traverse_logic()

		self._traverse_logic = traverse_logic
		self._extension_init_context.traverse_logic = traverse_logic
	end
end

LiquidAreaSystem.on_add_extension = function (self, world, unit, extension_name, extension_init_data, ...)
	extension_init_data.liquid_particle_group = self._liquid_particle_group

	local extension = LiquidAreaSystem.super.on_add_extension(self, world, unit, extension_name, extension_init_data, ...)

	extension:set_drawer(self._drawers)

	local liquid_paint_id = extension_init_data.optional_liquid_paint_id

	if liquid_paint_id then
		if not self._liquid_paint_id_to_unit_map[liquid_paint_id] then
			self._liquid_paint_id_to_unit_map[liquid_paint_id] = {}
		end

		local unit_map = self._liquid_paint_id_to_unit_map[liquid_paint_id]

		unit_map[unit] = extension
	end

	return extension
end

LiquidAreaSystem.on_remove_extension = function (self, unit, extension_name)
	if extension_name == "LiquidAreaExtension" then
		local extension = self._unit_to_extension_map[unit]
		local liquid_paint_id = extension:liquid_paint_id()

		if liquid_paint_id then
			local unit_map = self._liquid_paint_id_to_unit_map[liquid_paint_id]

			unit_map[unit] = nil
		end
	end

	LiquidAreaSystem.super.on_remove_extension(self, unit, extension_name)
end

LiquidAreaSystem.destroy = function (self)
	for _, drawer in pairs(self._drawers) do
		drawer:delete()
	end

	if self._is_server and self._traverse_logic then
		GwNavTraverseLogic.destroy(self._traverse_logic)
		GwNavTagLayerCostTable.destroy(self._nav_tag_cost_table)
	end

	World.destroy_particle_group(self._world, self._liquid_particle_group)
	LiquidAreaSystem.super.destroy(self)
end

LiquidAreaSystem.delete_units = function (self)
	if not self._is_server then
		return
	end

	local unit_spawner_manager = Managers.state.unit_spawner

	for unit, _ in pairs(self._unit_to_extension_map) do
		unit_spawner_manager:mark_for_deletion(unit)
	end
end

LiquidAreaSystem.start_paint = function (self)
	self._liquid_paint_id = self._liquid_paint_id + 1

	return self._liquid_paint_id
end

LiquidAreaSystem.stop_paint = function (self, liquid_paint_id)
	return
end

LiquidAreaSystem.paint = function (self, liquid_paint_id, max_liquid_paint_distance, nav_mesh_position, optional_brush_size)
	local closest_liquid_unit, closest_liquid_extension
	local closest_liquid_distance_sq = math.huge
	local max_liquid_paint_distance_sq = max_liquid_paint_distance * max_liquid_paint_distance
	local Vector3_distance_squared = Vector3.distance_squared
	local existing_liquid_units = self._liquid_paint_id_to_unit_map[liquid_paint_id]

	if existing_liquid_units then
		for unit, extension in pairs(existing_liquid_units) do
			local broadphase_center = extension:broadphase_center()
			local distance_sq = Vector3_distance_squared(broadphase_center, nav_mesh_position)

			if distance_sq < closest_liquid_distance_sq and distance_sq < max_liquid_paint_distance_sq then
				closest_liquid_extension = extension
				closest_liquid_unit = unit
				closest_liquid_distance_sq = distance_sq
			end
		end
	end

	if closest_liquid_extension then
		closest_liquid_extension:paint_liquid_at(nav_mesh_position, optional_brush_size)
	end

	return closest_liquid_unit
end

LiquidAreaSystem.externally_clear_liquid = function (self, position, radius, optional_persistent_clear_time, optional_side, optional_side_relations_to_clear, optional_liquid_types, optional_out_affected_liquids)
	local Vector3_distance_squared = Vector3.distance_squared
	local num_affected = 0

	for _, extension in pairs(self._unit_to_extension_map) do
		if not optional_liquid_types or optional_liquid_types[extension:liquid_type()] then
			local broadphase_center = extension:broadphase_center()
			local clear_range = radius + extension:broadphase_radius()
			local distance_sq = Vector3_distance_squared(broadphase_center, position)

			if distance_sq < clear_range * clear_range then
				local removed_any = extension:externally_clear_liquid(position, radius, optional_persistent_clear_time, optional_side, optional_side_relations_to_clear)

				if removed_any then
					num_affected = num_affected + 1

					if optional_out_affected_liquids then
						optional_out_affected_liquids[num_affected] = extension
					end
				end
			end
		end
	end

	return num_affected
end

LiquidAreaSystem.is_bots_allowed_to_assist_at_position = function (self, position)
	for _, extension in pairs(self._unit_to_extension_map) do
		if extension.is_position_inside then
			local result = extension:is_position_inside(position)

			if result then
				local template_name = extension:area_template_name()
				local template = LiquidAreaTemplates[template_name]

				if not template.bots_allowed_to_assist_within then
					return false
				end
			end
		end
	end

	return true
end

LiquidAreaSystem.is_position_in_liquid = function (self, position, optional_liquid_types)
	local result = false

	for _, extension in pairs(self._unit_to_extension_map) do
		if extension.is_position_inside and (not optional_liquid_types or optional_liquid_types[extension:liquid_type()]) then
			result = extension:is_position_inside(position)

			if result then
				break
			end
		end
	end

	return result
end

LiquidAreaSystem.find_liquid_areas_in_position = function (self, position, results)
	for _, extension in pairs(self._unit_to_extension_map) do
		if extension.is_position_inside then
			local is_inside = extension:is_position_inside(position)

			if is_inside then
				table.insert(results, extension)
			end
		end
	end

	return results
end

LiquidAreaSystem.traverse_logic = function (self)
	return self._traverse_logic
end

LiquidAreaSystem.allow_nav_tag_layer = function (self, layer_name, layer_allowed)
	local layer_id = Managers.state.nav_mesh:nav_tag_layer_id(layer_name)
	local nav_tag_cost_table = self._nav_tag_cost_table

	if layer_allowed then
		GwNavTagLayerCostTable.allow_layer(nav_tag_cost_table, layer_id)
	else
		GwNavTagLayerCostTable.forbid_layer(nav_tag_cost_table, layer_id)
	end
end

LiquidAreaSystem.is_traverse_logic_initialized = function (self)
	return self._traverse_logic ~= nil
end

return LiquidAreaSystem
