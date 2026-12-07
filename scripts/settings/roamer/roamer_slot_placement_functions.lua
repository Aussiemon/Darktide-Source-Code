-- chunkname: @scripts/settings/roamer/roamer_slot_placement_functions.lua

local NavQueries = require("scripts/utilities/nav_queries")
local roamer_slot_placement_functions = {}
local ABOVE, BELOW = 2, 3
local TWO_PI = math.two_pi

local function _circle_placement_base(position_nav_query_func)
	return function (nav_world, spawn_position_boxed, roamer_placement_settings, traverse_logic, roamer_pacing)
		local roamer_slots = {}
		local num_slots = roamer_placement_settings.num_slots
		local radians_per_roamer_slot = TWO_PI / num_slots
		local current_radians = -(radians_per_roamer_slot / 2)
		local position_offset = roamer_placement_settings.position_offset
		local spawn_position = spawn_position_boxed:unbox()

		if num_slots == 1 then
			local random_radians = roamer_pacing and roamer_pacing:_random(0, TWO_PI) or 0
			local random_direction = Vector3(math.sin(random_radians), math.cos(random_radians), 0)
			local position_on_navmesh = position_nav_query_func(nav_world, spawn_position + random_direction * position_offset, ABOVE, BELOW, traverse_logic)

			if position_on_navmesh then
				local roamer_slot = {
					position = Vector3Box(position_on_navmesh),
					rotation = QuaternionBox(Quaternion.look(-random_direction)),
				}

				roamer_slots[#roamer_slots + 1] = roamer_slot
			end

			return roamer_slots
		end

		for i = 1, num_slots do
			current_radians = current_radians + radians_per_roamer_slot

			local direction = Vector3(math.sin(current_radians), math.cos(current_radians), 0)
			local position = spawn_position + direction * position_offset
			local position_on_navmesh = position_nav_query_func(nav_world, position, ABOVE, BELOW, traverse_logic)

			if position_on_navmesh then
				local roamer_slot = {
					position = Vector3Box(position_on_navmesh),
					rotation = QuaternionBox(Quaternion.look(-direction)),
				}

				roamer_slots[#roamer_slots + 1] = roamer_slot
			end
		end

		return roamer_slots
	end
end

roamer_slot_placement_functions.circle_placement = _circle_placement_base(NavQueries.position_on_mesh)
roamer_slot_placement_functions.circle_placement_guaranteed = _circle_placement_base(NavQueries.position_on_mesh_guaranteed)

roamer_slot_placement_functions.circle_placement_doughnut = function (nav_world, spawn_position_boxed, roamer_placement_settings, traverse_logic, roamer_pacing)
	local roamer_slots = {}
	local num_slots = roamer_placement_settings.num_slots
	local min_radius = roamer_placement_settings.min_radius or 0
	local max_radius = roamer_placement_settings.max_radius or min_radius
	local radius_per_band = (max_radius - min_radius) / num_slots
	local random_func = roamer_pacing and function ()
		return roamer_pacing:_random()
	end or math.random
	local angle_scatter = roamer_placement_settings.angle_scatter or 1
	local radians_per_roamer_slot = TWO_PI / num_slots
	local current_radians = random_func() * TWO_PI
	local spawn_position = spawn_position_boxed:unbox()
	local radius_bands = {}

	for i = 1, num_slots do
		radius_bands[i] = i - 1
	end

	for i = num_slots, 2, -1 do
		local j = math.floor(random_func() * i) + 1

		radius_bands[i], radius_bands[j] = radius_bands[j], radius_bands[i]
	end

	for i = 1, num_slots do
		current_radians = current_radians + radians_per_roamer_slot

		local slot_radians = current_radians + (random_func() - 0.5) * radians_per_roamer_slot * angle_scatter
		local direction = Vector3(math.sin(slot_radians), math.cos(slot_radians), 0)
		local radius = min_radius + (radius_bands[i] + random_func()) * radius_per_band
		local position = spawn_position + direction * radius
		local position_on_navmesh = NavQueries.position_on_mesh_guaranteed(nav_world, position, ABOVE, BELOW, traverse_logic)

		if position_on_navmesh then
			local roamer_slot = {
				position = Vector3Box(position_on_navmesh),
				rotation = QuaternionBox(Quaternion.look(-direction)),
			}

			roamer_slots[#roamer_slots + 1] = roamer_slot
		end
	end

	return roamer_slots
end

roamer_slot_placement_functions.random_circle_placement = function (nav_world, spawn_position_boxed, roamer_placement_settings, traverse_logic, roamer_pacing)
	local roamer_slots = {}
	local num_slots = roamer_placement_settings.num_slots
	local radians_per_roamer_slot = TWO_PI / num_slots
	local current_radians = -(radians_per_roamer_slot / 2)
	local position_offset_range = roamer_placement_settings.position_offset_range
	local circle_radius = roamer_placement_settings.circle_radius
	local half_circle_radius = circle_radius * 0.5
	local spawn_position = spawn_position_boxed:unbox()
	local max_tries = 10

	for i = 1, num_slots do
		current_radians = current_radians + radians_per_roamer_slot

		local dir = Vector3(math.sin(current_radians), math.cos(current_radians), 0)
		local min_range, max_range = position_offset_range[1], position_offset_range[2]

		for j = 1, max_tries do
			local position_offset = roamer_pacing and roamer_pacing:_random(min_range, max_range) or 0
			local distance = math.min(position_offset + i % 2 * position_offset + roamer_pacing:_random(0, position_offset), half_circle_radius)
			local pos = spawn_position + dir * distance
			local position_on_navmesh = NavQueries.position_on_mesh(nav_world, pos, ABOVE, BELOW, traverse_logic)

			if position_on_navmesh then
				local random_radians = roamer_pacing and roamer_pacing:_random(0, TWO_PI) or 0
				local random_direction = Vector3(math.sin(random_radians), math.cos(random_radians), 0)
				local roamer_slot = {
					position = Vector3Box(position_on_navmesh),
					rotation = QuaternionBox(Quaternion.look(random_direction)),
				}

				roamer_slots[#roamer_slots + 1] = roamer_slot

				break
			end
		end
	end

	return roamer_slots
end

roamer_slot_placement_functions.flood_fill = function (nav_world, spawn_position_boxed, roamer_placement_settings, traverse_logic, roamer_pacing)
	local roamer_slots = {}
	local flood_fill_positions = {}
	local num_slots = roamer_placement_settings.num_slots
	local below, above = 2, 2
	local num_positions = GwNavQueries.flood_fill_from_position(nav_world, spawn_position_boxed:unbox(), above, below, num_slots, flood_fill_positions, traverse_logic)

	for i = 1, num_positions do
		local position = flood_fill_positions[i]
		local random_radians = roamer_pacing and roamer_pacing:_random(0, TWO_PI) or 0
		local random_direction = Vector3(math.sin(random_radians), math.cos(random_radians), 0)
		local roamer_slot = {
			position = Vector3Box(position),
			rotation = QuaternionBox(Quaternion.look(random_direction)),
		}

		roamer_slots[#roamer_slots + 1] = roamer_slot
	end

	return roamer_slots
end

return settings("RoamerSlotPlacementFunctions", roamer_slot_placement_functions)
