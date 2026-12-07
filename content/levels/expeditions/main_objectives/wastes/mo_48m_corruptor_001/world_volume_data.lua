-- chunkname: @content/levels/expeditions/main_objectives/wastes/mo_48m_corruptor_001/world_volume_data.lua

local volume_data = {
	{
		height = 5.5,
		name = "volume",
		type = "content/volume_types/nav_tag_volumes/no_spawn",
		alt_max_vector = {
			0,
			-0.5,
			8.5,
		},
		alt_min_vector = {
			0,
			-0.5,
			3,
		},
		bottom_points = {
			{
				-4,
				3.5,
				3,
			},
			{
				-4,
				-4.5,
				3,
			},
			{
				4,
				-4.5,
				3,
			},
			{
				4,
				3.5,
				3,
			},
		},
		color = {
			255,
			120,
			120,
			255,
		},
		up_vector = {
			0,
			0,
			1,
		},
	},
}

return {
	volume_data = volume_data,
}
