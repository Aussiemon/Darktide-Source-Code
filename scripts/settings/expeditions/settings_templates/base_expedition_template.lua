-- chunkname: @scripts/settings/expeditions/settings_templates/base_expedition_template.lua

local expedition_settings = {
	default_session_location_amount = 3,
	pacing_settings = {
		progress_base_rate = 0.5555555555555556,
		progress_rate_per_location = 0,
		progress_rate_per_second = 0,
		minimum_roamer_groups = {
			14,
			17,
			20,
			22,
			25,
		},
		roamer_multiplier_per_heat_stage = {
			alert = 1.5,
			detected = 1.25,
			max = 1,
			none = 1,
			undetected = 1.25,
		},
	},
	timer_settings = {
		bonus_from_safe_zone = 300,
		corruption_base_damage = 20,
		corruption_tick_time = 0.5,
		corruption_time_powe = 1.02,
		max_time = 900,
		total_time = 900,
	},
	exit_event_settings = {
		duration = 30,
	},
	extraction_event_settings = {
		duration = 30,
	},
	ignored_level_slot_tags = {
		"spawn_mode_1",
		"spawn_mode_2",
		"none",
		"01",
		"02",
		"03",
	},
	special_level_slot_tags = {
		"rot_mode_random",
		"rot_mode_slot",
	},
	level_tags_by_type = {
		size = {
			"level_size_16",
			"level_size_32",
			"level_size_48",
			"level_size_64",
		},
		type = {
			"type_opportunity",
			"type_traversal",
			"type_extraction",
			"type_arrival",
			"type_transition",
			"type_main_objective",
			"transition_fake",
		},
		biome = {
			"biome_wastes",
			"biome_oil",
			"biome_quarry",
			"biome_generic",
		},
	},
	slot_distribution_by_level_tag = {},
	level_slot_distributions = {
		{
			only_first_section = true,
			complete_conditions = {
				max = 1,
				min = 1,
			},
			phases = {
				{
					{
						max = 1,
						min = 1,
						order_score = 1,
						tags = {
							"type_arrival",
						},
					},
				},
			},
		},
		{
			complete_conditions = {
				max = 1,
				min = 1,
			},
			phases = {
				{
					{
						max = 1,
						min = 1,
						order_score = 1,
						tags = {
							"type_extraction",
						},
					},
				},
			},
		},
		{
			complete_conditions = {
				max = 4,
				min = 4,
			},
			phases = {
				{
					{
						consume_level_on_spawn_per_expedition = true,
						consume_level_on_spawn_per_location = true,
						max = 3,
						min = 2,
						order_score = 1,
						tags = {
							"level_size_32",
							"type_opportunity",
						},
					},
				},
				{
					{
						consume_level_on_spawn_per_expedition = true,
						consume_level_on_spawn_per_location = true,
						max = 2,
						min = 1,
						order_score = 1,
						tags = {
							"level_size_48",
							"type_opportunity",
						},
					},
					{
						consume_level_on_spawn_per_expedition = true,
						consume_level_on_spawn_per_location = true,
						max = 1,
						min = 1,
						order_score = 1,
						tags = {
							"level_size_64",
							"type_opportunity",
						},
					},
				},
			},
		},
		{
			complete_conditions = {
				max = 100,
				min = 50,
			},
			phases = {
				{
					{
						consume_level_on_spawn_per_expedition = false,
						consume_level_on_spawn_per_location = false,
						max = 2,
						min = 1,
						order_score = 1,
						tags = {
							"level_size_16",
							"type_traversal",
						},
					},
					{
						consume_level_on_spawn_per_expedition = false,
						consume_level_on_spawn_per_location = false,
						max = 2,
						min = 1,
						order_score = 1,
						tags = {
							"level_size_32",
							"type_traversal",
						},
					},
					{
						consume_level_on_spawn_per_expedition = false,
						consume_level_on_spawn_per_location = false,
						max = 2,
						min = 1,
						order_score = 1,
						tags = {
							"level_size_48",
							"type_traversal",
						},
					},
					{
						consume_level_on_spawn_per_expedition = false,
						consume_level_on_spawn_per_location = false,
						max = 2,
						min = 1,
						order_score = 1,
						tags = {
							"level_size_64",
							"type_traversal",
						},
					},
				},
			},
		},
		{
			complete_conditions = {
				max = 100,
				min = 50,
			},
			phases = {
				{
					{
						max = 2,
						min = 1,
						order_score = 1,
						tags = {
							"interactable",
						},
						optional_resource_tags = {
							"default_pickup",
						},
					},
				},
			},
		},
	},
	environmental_modifiers = {},
	theme_tags = {
		"default",
	},
	loot_deduction_settings = {
		player_death_penalty_drop_amount_multiplier = 0,
		player_death_penalty_multiplier = 0,
		player_hogtied_safe_zone_relocation_penalty_multiplier = 0,
		player_penalty_increment = 0,
		team_loot_player_death_penalty_threshold = 100000,
	},
	pickup_settings = {
		{
			primary = {
				forge_material = {
					small_metal = {
						0,
						3,
						4,
						5,
						3,
					},
					large_metal = {
						0,
						1,
						0,
						4,
						7,
					},
					small_platinum = {
						0,
						1,
						1,
						2,
						2,
					},
					large_platinum = {
						0,
						0,
						0,
						0,
						1,
					},
				},
			},
			secondary = {
				forge_material = {
					small_metal = {
						0,
						4,
						6,
						4,
						4,
					},
					large_metal = {
						0,
						0,
						1,
						5,
						8,
					},
					small_platinum = {
						0,
						1,
						1,
						4,
						4,
					},
					large_platinum = {
						0,
						0,
						0,
						0,
						0,
					},
				},
			},
		},
		{
			primary = {
				forge_material = {
					small_metal = {
						0,
						3,
						4,
						6,
						5,
					},
					large_metal = {
						0,
						1,
						4,
						5,
						7,
					},
					small_platinum = {
						0,
						2,
						2,
						2,
						2,
					},
					large_platinum = {
						0,
						0,
						0,
						1,
						1,
					},
				},
			},
			secondary = {
				forge_material = {
					small_metal = {
						0,
						5,
						6,
						5,
						4,
					},
					large_metal = {
						0,
						0,
						2,
						6,
						10,
					},
					small_platinum = {
						0,
						2,
						2,
						5,
						5,
					},
					large_platinum = {
						0,
						0,
						0,
						0,
						0,
					},
				},
			},
		},
		{
			primary = {
				forge_material = {
					small_metal = {
						0,
						5,
						6,
						7,
						1,
					},
					large_metal = {
						0,
						2,
						6,
						7,
						14,
					},
					small_platinum = {
						0,
						3,
						4,
						3,
						4,
					},
					large_platinum = {
						0,
						0,
						0,
						3,
						5,
					},
				},
			},
			secondary = {
				forge_material = {
					small_metal = {
						0,
						5,
						5,
						7,
						1,
					},
					large_metal = {
						0,
						2,
						5,
						7,
						14,
					},
					small_platinum = {
						0,
						2,
						5,
						3,
						7,
					},
					large_platinum = {
						0,
						0,
						0,
						2,
						2,
					},
				},
			},
		},
	},
	loot_settings = {
		pickup_name_format = "expedition_loot_%s_tier_%d",
		reward_base_budget = 100,
		monster_initial_loot_amount_indexed_by_heat = {
			0,
			100,
			150,
			200,
			250,
		},
		types = {
			"small",
			"crate",
			"heavy",
		},
		settings_by_type = {
			small = {
				automatically_stashed = true,
				values_per_tier = {
					10,
					25,
					50,
				},
			},
			crate = {
				automatically_stashed = false,
				values_per_tier = {
					50,
					60,
					70,
				},
				limit_per_location = {
					max = 0,
					min = 0,
				},
			},
			heavy = {
				automatically_stashed = false,
				values_per_tier = {
					100,
					150,
					200,
				},
				limit_per_location = {
					max = 0,
					min = 0,
				},
			},
		},
		ambient_budgets_per_difficulty = {
			0,
			0,
			200,
			300,
			400,
			500,
		},
		ambient_location_multipliers = {
			{
				max = 1,
				min = 1,
			},
			{
				max = 1.25,
				min = 1.25,
			},
			{
				max = 1.5,
				min = 1.5,
			},
			{
				max = 1.75,
				min = 1.75,
			},
			{
				max = 2,
				min = 2,
			},
		},
		ambient_distribution_weights = {
			by_tier = {
				{
					max = 0,
					min = 0,
				},
				{
					max = 1,
					min = 1,
				},
				{
					max = 1,
					min = 1,
				},
			},
			by_source = {
				primary = {
					max = 1,
					min = 1,
				},
				secondary = {
					max = 3,
					min = 3,
				},
			},
		},
		reward_location_multipliers = {
			0,
			0.25,
			0.5,
			0.75,
			1,
		},
		reward_difficulty_multipliers = {
			1,
			1,
			1,
			1.5,
			2,
			2.5,
		},
		reward_tag_budget_modifiers = {
			level_size_32 = 0,
			level_size_48 = 0.25,
			level_size_64 = 0.5,
			type_traversal = -0.5,
		},
	},
	scrap_settings = {
		pickup_name_format = "expedition_currency_%s_tier_%d",
		types = {
			"small",
		},
		settings_by_type = {
			small = {
				values_per_tier = {
					5,
					10,
				},
			},
		},
		ambient_budgets_per_difficulty = {
			0,
			0,
			400,
			400,
			400,
			400,
		},
		ambient_location_multipliers = {
			{
				max = 1,
				min = 1,
			},
			{
				max = 1,
				min = 1,
			},
			{
				max = 0,
				min = 0,
			},
		},
		ambient_distribution_weights = {
			by_tier = {
				{
					max = 1,
					min = 1,
				},
				{
					max = 1,
					min = 1,
				},
			},
			by_source = {
				primary = {
					max = 1,
					min = 1,
				},
				secondary = {
					max = 3,
					min = 3,
				},
			},
		},
	},
	extra_reward_spawn_per_location = {
		["expedition_loot_heavy_tier_%d"] = {
			distribution_type = "bonus_reward",
			max = 2,
			min = 1,
			tiers = 3,
		},
	},
	store_info = {
		pickups = {
			health_station = {
				player_purchase_limit_per_store = 1,
				price = 25,
			},
			large_ammunition_crate = {
				price = 10,
			},
			small_grenade = {
				price = 50,
			},
			expedition_explosive_luggable_01 = {
				charges = 1,
				price = 50,
				random_spawn = true,
			},
			syringe_corruption_pocketable = {
				charges = 1,
				price = 75,
				random_spawn = true,
			},
			motion_detection_mine_fire_pocketable = {
				charges = 1,
				price = 75,
				random_spawn = true,
			},
			motion_detection_mine_shock_pocketable = {
				charges = 1,
				price = 75,
				random_spawn = true,
			},
			motion_detection_mine_explosive_pocketable = {
				charges = 1,
				price = 75,
				random_spawn = true,
			},
			expedition_grenade_big_pocketable = {
				charges = 1,
				price = 75,
				random_spawn = true,
			},
			expedition_grenade_artillery_strike_pocketable = {
				charges = 1,
				price = 100,
				random_spawn = true,
			},
			expedition_deployable_force_field_pocketable = {
				charges = 1,
				price = 100,
				random_spawn = true,
			},
			expedition_grenade_airstrike_pocketable = {
				charges = 1,
				price = 100,
				random_spawn = true,
			},
			expedition_grenade_valkyrie_hover_pocketable = {
				charges = 1,
				player_purchase_limit_per_store = 1,
				price = 150,
				random_spawn = true,
			},
		},
	},
	player_extraction_bonus_multiplier = {
		1,
		1.1,
		1.15,
		1.2,
	},
}

return expedition_settings
