-- chunkname: @scripts/extension_systems/liquid_area/liquid_area_drawer.lua

local HexGrid = require("scripts/foundation/utilities/hex_grid")
local LiquidAreaDrawer = class("LiquidAreaDrawer")

LiquidAreaDrawer.init = function (self, world, liquid_template, liquid_particle_group)
	self._name = liquid_template.name
	self._template = liquid_template
	self._world = world
	self._vfx_name_rim = liquid_template.vfx_name_rim
	self._vfx_name_filled = liquid_template.vfx_name_filled

	local center = Vector3(0, 0, 0)
	local x_cell_size = liquid_template.cell_size
	local z_cell_size = liquid_template.z_cell_size or 1
	local xy_extents = 1000 / x_cell_size
	local z_extents = 1000 / z_cell_size

	self._hex_grid = HexGrid:new(center, xy_extents, z_extents, x_cell_size, z_cell_size)
	self._particles = {}
	self._particle_count = {}
	self._sudden_removal_effect = liquid_template.sudden_removal_effect

	if GameParameters.destroy_unmanaged_particles then
		self._liquid_particle_group = liquid_particle_group
	end
end

LiquidAreaDrawer.add_cell = function (self, position, rotation)
	local liquid_particle_group_or_nil = self._liquid_particle_group
	local index = self._hex_grid:real_index_from_position(position)

	if self._particles[index] then
		self._particle_count[index] = self._particle_count[index] + 1

		local particle_id = self._particles[index]

		World.destroy_particles(self._world, particle_id)

		particle_id = World.create_particles(self._world, self._vfx_name_filled, position, rotation, nil, liquid_particle_group_or_nil)
		self._particles[index] = particle_id
	else
		self._particle_count[index] = 1

		local particle_id = World.create_particles(self._world, self._vfx_name_filled, position, rotation, nil, liquid_particle_group_or_nil)

		self._particles[index] = particle_id
	end

	return index
end

LiquidAreaDrawer.remove_cell = function (self, index, on_destroy)
	if self._particles[index] then
		local new_count = self._particle_count[index] - 1

		if new_count == 0 then
			local particle_id = self._particles[index]

			if not on_destroy then
				World.destroy_particles(self._world, particle_id)

				if self._sudden_removal_effect then
					World.create_particles(self._world, self._sudden_removal_effect, self._particle_positions[index]:unbox(), Quaternion.identity(), nil, self._liquid_particle_group)
				end
			else
				World.stop_spawning_particles(self._world, particle_id)
			end

			self._particles[index] = nil
			self._particle_count[index] = nil
		else
			self._particle_count[index] = new_count
		end
	end
end

LiquidAreaDrawer.destroy = function (self)
	for _, particle_id in pairs(self._particles) do
		World.stop_spawning_particles(self._world, particle_id)
	end
end

return LiquidAreaDrawer
