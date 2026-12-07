-- chunkname: @scripts/managers/pacing/auto_event/templates/live_event_endless_hordes_grudge_auto_event_template.lua

local auto_events = {
	live_event_endless_hordes_grudge_auto_event_template = {
		minimum_amount_of_enemies_required = 40,
		minimum_time_before_forced_spawn = 3,
		name = "live_event_endless_hordes_grudge_auto_event_template",
		spawn_on_terror_events = true,
		should_update_event_position = {
			should_be_offset_from_main_path = 25,
			wanted_direction = "fwd",
		},
		inital_cooldown_types = {
			default = 1,
		},
		num_waves_by_resistance = {
			1,
			1,
			1,
			2,
			2,
		},
		cooldown = {
			{
				2,
				4,
			},
			{
				2,
				4,
			},
			{
				2,
				4,
			},
			{
				2,
				4,
			},
			{
				2,
				4,
			},
		},
		waves_cooldown = {
			{
				3,
				5,
			},
			{
				3,
				5,
			},
			{
				3,
				5,
			},
			{
				3,
				5,
			},
			{
				3,
				5,
			},
		},
		resistance_multiplier = {
			1,
			1,
			1,
			1,
			1,
		},
		points_base = {
			40,
			50,
			60,
			70,
			80,
		},
		size_multipliers = {
			default = 1,
		},
		composition = {
			default = {
				breeds = {
					{
						points = 0,
						breed_tags = {
							{
								"horde",
							},
						},
						weights = {
							{
								1,
								1,
								1,
								1,
								1,
							},
							{
								1,
								1,
								1,
								1,
								1,
							},
							{
								1,
								1,
								1,
								1,
								1,
							},
							{
								1,
								1,
								1,
								1,
								1,
							},
							{
								1,
								1,
								1,
								1,
								1,
							},
						},
					},
				},
			},
		},
		conditional_function = function (t)
			local path_completed = Managers.state.main_path:furthest_travel_percentage(1)
			local max_threat = 5
			local normalized_threat_progression = 1 / max_threat
			local current_threat_by_path_completion = math.clamp(math.floor(path_completed / normalized_threat_progression) + 1, 1, max_threat)

			return t[current_threat_by_path_completion]
		end,
	},
}

return auto_events
