-- chunkname: @scripts/settings/burning/burning_settings.lua

local AilmentSettings = require("scripts/settings/ailments/ailment_settings")
local BuffSettings = require("scripts/settings/buff/buff_settings")
local ailment_effects = AilmentSettings.effects
local minion_effects_priorities = BuffSettings.minion_effects_priorities
local burning_settings = {}

burning_settings.buff_effects = {
	minions = {
		fire = {
			ailment_effect = ailment_effects.burning,
			node_effects_priority = minion_effects_priorities.ailment_effects,
			node_effects = {
				{
					node_name = "j_spine",
					vfx = {
						material_emission = true,
						orphaned_policy = "destroy",
						particle_effect = "content/fx/particles/enemies/buff_burning",
						stop_type = "destroy",
					},
					sfx = {
						looping_wwise_start_event = "wwise/events/weapon/play_enemy_on_fire",
						looping_wwise_stop_event = "wwise/events/weapon/stop_enemy_on_fire",
					},
				},
			},
			stack_node_effects = {
				[6] = {
					{
						node_name = "j_spine",
						vfx = {
							orphaned_policy = "destroy",
							particle_effect = "content/fx/particles/enemies/buff_burning_stack_lvl02",
							stop_type = "stop",
						},
					},
				},
				[12] = {
					{
						node_name = "j_spine",
						vfx = {
							orphaned_policy = "destroy",
							particle_effect = "content/fx/particles/enemies/buff_burning_stack_lvl03",
							stop_type = "stop",
						},
					},
				},
				[18] = {
					{
						node_name = "j_spine",
						vfx = {
							material_emission = true,
							orphaned_policy = "destroy",
							particle_effect = "content/fx/particles/enemies/buff_burning_stack_lvl04",
							stop_type = "stop",
						},
					},
				},
			},
		},
		chemfire = {
			ailment_effect = ailment_effects.chem_burning,
			node_effects = {
				{
					node_name = "j_spine",
					vfx = {
						material_emission = true,
						orphaned_policy = "destroy",
						particle_effect = "content/fx/particles/enemies/buff_burning_green",
						stop_type = "stop",
					},
					sfx = {
						looping_wwise_start_event = "wwise/events/weapon/play_enemy_on_fire",
						looping_wwise_stop_event = "wwise/events/weapon/stop_enemy_on_fire",
					},
				},
			},
		},
		broker_toxin_gas = {
			ailment_effect = ailment_effects.toxin_gas,
			node_effects = {
				{
					node_name = "j_spine",
					vfx = {
						material_emission = true,
						orphaned_policy = "destroy",
						particle_effect = "content/fx/particles/enemies/buff_toxin_broker",
						stop_type = "stop",
					},
					sfx = {
						looping_wwise_start_event = "wwise/events/weapon/play_enemy_on_fire",
						looping_wwise_stop_event = "wwise/events/weapon/stop_enemy_on_fire",
					},
				},
			},
		},
		broker_brittleness = {
			ailment_effect = ailment_effects.broker_brittleness,
			node_effects = {
				{
					node_name = "j_spine",
					vfx = {
						material_emission = true,
						orphaned_policy = "destroy",
						particle_effect = "content/fx/particles/enemies/buff_toxin_brittle_broker",
						stop_type = "stop",
					},
					sfx = {
						looping_wwise_start_event = "wwise/events/weapon/play_enemy_on_fire",
						looping_wwise_stop_event = "wwise/events/weapon/stop_enemy_on_fire",
					},
				},
			},
		},
		warpfire = {
			ailment_effect = ailment_effects.warpfire,
			node_effects = {
				{
					node_name = "j_spine",
					vfx = {
						material_emission = true,
						orphaned_policy = "destroy",
						particle_effect = "content/fx/particles/enemies/buff_warpfire",
						stop_type = "stop",
					},
					sfx = {
						looping_wwise_start_event = "wwise/events/weapon/play_enemy_on_fire",
						looping_wwise_stop_event = "wwise/events/weapon/stop_enemy_on_fire",
					},
				},
			},
		},
		bleedfire = {
			node_effects_priority = minion_effects_priorities.ailment_effects + 1,
			ailment_effect = ailment_effects.bleedfire,
			node_effects = {
				{
					node_name = "j_spine",
					vfx = {
						material_emission = true,
						orphaned_policy = "destroy",
						particle_effect = "content/fx/particles/enemies/buff_bleeding_fire_01",
						stop_type = "stop",
					},
					sfx = {
						looping_wwise_start_event = "wwise/events/weapon/play_enemy_on_fire",
						looping_wwise_stop_event = "wwise/events/weapon/stop_enemy_on_fire",
					},
				},
			},
		},
		melting = {
			node_effects_priotity = minion_effects_priorities.ailment_effects + 1,
			ailment_effect = ailment_effects.melting,
			node_effects = {
				{
					node_name = "j_spine",
					vfx = {
						material_emission = true,
						orphaned_policy = "destroy",
						particle_effect = "content/fx/particles/enemies/buff_melting",
						stop_type = "destroy",
					},
					sfx = {
						looping_wwise_start_event = "wwise/events/weapon/play_enemy_on_fire",
						looping_wwise_stop_event = "wwise/events/weapon/stop_enemy_on_fire",
					},
				},
			},
		},
		phosphor = {
			ailment_effect = ailment_effects.phosphor,
		},
		holy = {
			ailment_effect = ailment_effects.holy,
			node_effects_priority = minion_effects_priorities.ailment_effects,
			node_effects = {
				{
					node_name = "j_hips",
					vfx = {
						material_emission = true,
						orphaned_policy = "destroy",
						particle_effect = "content/fx/particles/abilities/dauntless/dauntless_sanctification_material_emission",
						stop_type = "destroy",
					},
				},
				{
					node_name = "j_spine",
					vfx = {
						orphaned_policy = "destroy",
						particle_effect = "content/fx/particles/abilities/dauntless/dauntless_sanctification",
						stop_type = "stop",
					},
				},
			},
		},
	},
}

return settings("BurningSettings", burning_settings)
