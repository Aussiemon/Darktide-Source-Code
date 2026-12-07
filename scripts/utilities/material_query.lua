-- chunkname: @scripts/utilities/material_query.lua

local MaterialQuerySettings = require("scripts/settings/material_query_settings")
local surface_materials_lookup = MaterialQuerySettings.surface_materials_lookup
local MaterialQuery = {}
local QUERY_DISTANCE = 0.6
local HALF_QUERY_DISTANCE = QUERY_DISTANCE * 0.5
local QUERY_MATERIAL_CONTEXTS = {
	"surface_material",
}

MaterialQuery.query_material = function (from, to, debug_name, optional_cb)
	local material_system = Managers.state.extension and Managers.state.extension:system("material_system")

	if material_system then
		if optional_cb then
			material_system:cast_material(from, to, callback(MaterialQuery._material_query_result, Vector3Box(from), Vector3Box(to), debug_name, optional_cb))
		else
			return MaterialQuery._material_query_result(Vector3Box(from), Vector3Box(to), debug_name, nil, material_system:cast_material(from, to))
		end
	end
end

MaterialQuery._material_query_result = function (from, to, debug_name, optional_cb, hit, position, _, normal, hit_actor)
	from = from:unbox()
	to = to:unbox()

	local result, material, hit_unit

	hit_unit = hit and Actor.unit(hit_actor) or nil

	if hit_unit then
		local material_id

		material, material_id = MaterialQuery.query_unit_material(hit_unit, position, -normal)
		result = true
	else
		result, material, position, normal, hit_actor = false
	end

	if optional_cb then
		optional_cb(result, material, position, normal, hit_unit, hit_actor)
	end

	return result, material, position, normal, hit_unit, hit_actor
end

local _query_material_buffer = {}

MaterialQuery.query_unit_material = function (hit_unit, query_position, query_direction)
	local query_offset = query_direction * HALF_QUERY_DISTANCE
	local query_start = query_position - query_offset
	local query_end = query_position + query_offset
	local material_ids = Unit.query_material(hit_unit, query_start, query_end, QUERY_MATERIAL_CONTEXTS, _query_material_buffer)
	local material_id = material_ids[1]

	if material_id then
		local material = surface_materials_lookup[material_id]

		return material, material_id
	end

	return nil, nil
end

return MaterialQuery
