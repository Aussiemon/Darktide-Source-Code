-- chunkname: @scripts/settings/mutator/templates/live_event_mutator_templates/mutator_live_event_saints_grudge_templates.lua

local UISoundEvents = require("scripts/settings/ui/ui_sound_events")
local MutatorSpawnerNode = require("scripts/managers/mutator/mutators/mutator_spawner/mutator_spawner_node")
local MutatorSpawnerLocationSources = require("scripts/managers/mutator/mutators/mutator_spawner/mutator_spawner_location_sources")
local shrine_spawn_enemy_composition = {
	{
		{
			breeds = {
				{
					name = "cultist_berzerker",
					amount = {
						2,
						2,
					},
				},
				{
					name = "cultist_shocktrooper",
					amount = {
						2,
						2,
					},
				},
			},
		},
		{
			breeds = {
				{
					name = "cultist_berzerker",
					amount = {
						2,
						2,
					},
				},
				{
					name = "cultist_shocktrooper",
					amount = {
						2,
						3,
					},
				},
				{
					name = "cultist_gunner",
					amount = {
						1,
						2,
					},
				},
			},
		},
		{
			breeds = {
				{
					name = "cultist_berzerker",
					amount = {
						2,
						2,
					},
				},
				{
					name = "cultist_shocktrooper",
					amount = {
						2,
						3,
					},
				},
				{
					name = "cultist_gunner",
					amount = {
						2,
						3,
					},
				},
			},
		},
		{
			breeds = {
				{
					name = "cultist_berzerker",
					amount = {
						2,
						3,
					},
				},
				{
					name = "cultist_shocktrooper",
					amount = {
						2,
						3,
					},
				},
				{
					name = "cultist_gunner",
					amount = {
						2,
						3,
					},
				},
				{
					name = "renegade_executor",
					amount = {
						1,
						1,
					},
				},
			},
		},
		{
			breeds = {
				{
					name = "cultist_berzerker",
					amount = {
						2,
						4,
					},
				},
				{
					name = "cultist_shocktrooper",
					amount = {
						2,
						4,
					},
				},
				{
					name = "cultist_gunner",
					amount = {
						2,
						3,
					},
				},
				{
					name = "renegade_executor",
					amount = {
						1,
						2,
					},
				},
			},
		},
		{
			breeds = {
				{
					name = "cultist_berzerker",
					amount = {
						2,
						4,
					},
				},
				{
					name = "cultist_shocktrooper",
					amount = {
						3,
						4,
					},
				},
				{
					name = "cultist_gunner",
					amount = {
						2,
						4,
					},
				},
				{
					name = "renegade_executor",
					amount = {
						1,
						2,
					},
				},
				{
					name = "chaos_ogryn_gunner",
					amount = {
						0,
						1,
					},
				},
				{
					name = "chaos_ogryn_executor",
					amount = {
						0,
						1,
					},
				},
			},
		},
	},
}
local mutator_templates = {
	mutator_live_event_saints_grudge_shrine_spawns = {
		class = "scripts/managers/mutator/mutators/mutator_spawner",
		max_spawned_per_section = 1,
		num_to_spawn = 3,
		trigger_distance = 50,
		spawn_locations = MutatorSpawnerLocationSources.mission_provided_gizmo(),
		spawners = {
			{
				class = "scripts/managers/mutator/mutators/mutator_spawner/mutator_spawner_node_level_instance",
				template = {
					asset_package = "packages/content/live_events/saints_grudge/live_event_saints_grudge_assets",
					use_raycast = false,
					levels = {
						level_size_4 = {
							"content/levels/live_events/saints_grudge/live_event_saints_grudge_shrine_01",
						},
					},
					placement_method = MutatorSpawnerNode.SINGLE_PLACEMENT,
					size_lookup = {
						"level_size_4",
					},
					spawn_settings = {
						randomize_rotation = true,
					},
				},
			},
			{
				class = "scripts/managers/mutator/mutators/mutator_spawner/mutator_spawner_node_enemy_template",
				template = {
					placement_method = MutatorSpawnerNode.SINGLE_PLACEMENT,
					composition = {
						renegade = shrine_spawn_enemy_composition,
						cultist = shrine_spawn_enemy_composition,
					},
					placement_settings = {
						max_radius = 6,
						min_radius = 2,
					},
					enemy_placement_method = MutatorSpawnerNode.CIRCLE_PLACEMENT_DOUGHNUT,
				},
			},
		},
	},
	mutator_live_event_saints_grudge_auto_events = {
		class = "scripts/managers/mutator/mutators/mutator_modify_pacing",
		modify_pacing = {
			auto_event_template = "live_event_saints_grudge_auto_event_template",
		},
	},
	mutator_live_event_saints_grudge_shrine_gameplay = {
		activate_on_load = true,
		asset_package = "packages/content/live_events/saints_grudge/live_event_saints_grudge_ui_assets",
		class = "scripts/managers/mutator/mutators/mutator_gameplay",
		gameplay_template = {
			path = "scripts/managers/mutator/mutators/mutator_gameplay/mutator_gameplay_live_event_saints_grudge",
			settings = {
				shrine_points = 100,
				notifications = {
					shrine_event_start_notification = {
						style = "alert",
						subtitle = "loc_saints_grudge_event_objective_notification_title",
						title = "loc_saints_grudge_event_objective_notification_subtitle",
						sound_event = UISoundEvents.notification_warning,
					},
				},
			},
		},
	},
	mutator_live_event_saints_grudge_shrine_buffs = {
		activate_on_load = true,
		class = "scripts/managers/mutator/mutators/mutator_gameplay",
		gameplay_template = {
			path = "scripts/managers/mutator/mutators/mutator_gameplay/mutator_gameplay_live_event_saints_grudge_shrine_buffs",
			start_module_on_activate = true,
			settings = {},
		},
	},
	mutator_saints_grudge_nurgle_hordes = {
		class = "scripts/managers/mutator/mutators/mutator_replace_breed",
		init_replacement_breed = {
			breed_replacement = {
				chaos_newly_infected = "chaos_lesser_mutated_poxwalker",
				chaos_poxwalker = "chaos_mutated_poxwalker",
			},
		},
	},
	mutator_saints_grudge_horde_pacing = {
		class = "scripts/managers/mutator/mutators/mutator_modify_pacing",
		modify_pacing = {
			required_horde_travel_distance = 25,
		},
	},
}

return mutator_templates
