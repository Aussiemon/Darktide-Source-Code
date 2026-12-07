-- chunkname: @scripts/utilities/spewer_vomit_cone.lua

local ChaosPoxwalkerSpewerSettings = require("scripts/settings/specials/chaos_poxwalker_spewer_settings")
local MaterialQuery = require("scripts/utilities/material_query")
local cone = ChaosPoxwalkerSpewerSettings.cone
local GEOMETRY_COLLISION_FILTER = ChaosPoxwalkerSpewerSettings.geometry_collision_filter
local FORCE_FIELD_SAMPLE_SPACING = cone.force_field_sample_spacing
local FORCE_FIELD_SAMPLE_RADIUS = FORCE_FIELD_SAMPLE_SPACING * 0.5
local LANDING_PROBE_DEPTH = cone.landing_probe_depth
local LANDING_WALL_PULLBACK = 0.1
local SpewerVomitCone = {}

SpewerVomitCone.force_field_distance = function (force_field_system, from, direction, max_distance)
	local was_inside = force_field_system:is_object_inside_force_field(from, FORCE_FIELD_SAMPLE_RADIUS, true)
	local num_samples = math.ceil(max_distance / FORCE_FIELD_SAMPLE_SPACING)

	for i = 1, num_samples do
		local distance = math.min(i * FORCE_FIELD_SAMPLE_SPACING, max_distance)
		local is_inside = force_field_system:is_object_inside_force_field(from + direction * distance, FORCE_FIELD_SAMPLE_RADIUS, true)

		if is_inside and not was_inside then
			return distance
		end

		was_inside = is_inside
	end

	return nil
end

SpewerVomitCone.reach = function (physics_world, force_field_system, from, direction, max_distance)
	local hit, _, distance = PhysicsWorld.raycast(physics_world, from, direction, max_distance, "closest", "collision_filter", GEOMETRY_COLLISION_FILTER)
	local reach = hit and distance or max_distance
	local force_field_distance = SpewerVomitCone.force_field_distance(force_field_system, from, direction, reach)

	return force_field_distance or reach
end

SpewerVomitCone.ground_below = function (position)
	local probe_to = position - Vector3.up() * LANDING_PROBE_DEPTH
	local hit, _, ground_position, normal = MaterialQuery.query_material(position, probe_to, "flamer")

	if hit then
		return ground_position, normal
	end

	return nil, nil
end

SpewerVomitCone.landing_position = function (from, direction, reach)
	local probe_from = from + direction * math.max(reach - LANDING_WALL_PULLBACK, 0)

	return SpewerVomitCone.ground_below(probe_from)
end

return SpewerVomitCone
