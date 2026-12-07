-- chunkname: @scripts/settings/talent/talent_settings_dauntless.lua

local DamageSettings = require("scripts/settings/damage/damage_settings")
local PowerLevelSettings = require("scripts/settings/damage/power_level_settings")
local RANGE = {
	CORRIDOR = 10,
	PLAZA = 30,
	STREET = 18,
	CLOSE = DamageSettings.ranged_close,
	FAR = DamageSettings.ranged_far,
}
local talent_settings = {
	dauntless = {
		ability_resource_defaults = {
			base_max_resource = 100,
			base_resource_regen_per_second = 1,
		},
		aura = {
			heal_amount = 1,
			heal_percentage = 0.5,
			interval = 3,
			wounds_added = 1,
		},
		aura_heal_recent_damage = {
			duration = 16,
			heal_percentage = 0.2,
		},
		aura_corruption_benefits = {
			damage_taken_multiplier = 0.7,
		},
		abilities = {
			prayer = {
				damage_taken_multiplier = 0.25,
				dot = -0.1,
				duration = 5,
				faith_cost = 65,
				radius = RANGE.CLOSE,
				vfx = {
					"content/fx/particles/abilities/dauntless/dauntless_prayer_ability",
				},
			},
			prayer_automatic = {
				max_uses = 3,
			},
			prayer_bubble = {
				max_restore_ability_resource_percentage_per_prayer = 0.3,
				restore_ability_resource_percentage = 0.01,
			},
			prayer_holy = {
				extra_duration = 5,
				stacks = 2,
			},
			prayer_healing = {
				damage_percentage = 1,
				damage_window = 2,
				revive_window = 2,
			},
			empowering_prayer = {
				duration = 5,
				movement_speed = 0.2,
			},
			buff_drone = {
				charges = 8,
				duration = 10,
				faith_cost = 50,
				first_pulse_delay = 0,
				num_holy_stacks = 2,
				num_rending_stacks = 4,
				pulse_interval_t = 2,
				pulse_travel_t = 0.75,
				trigger_pulse_at_end_of_duration = true,
				proximity_check_params = {
					max_sideways_distance = 3,
					proximity_radius = RANGE.CLOSE / 2,
					broadphase_origin_forward_offset = RANGE.CLOSE / 2,
				},
				drone_improved_life_time = {
					improved_duration = 25,
				},
				dot_buff = {
					duration = 5,
					interval = 0.5,
					max_stacks = 31,
					max_stacks_cap = 31,
				},
				suppression_settings = {
					instant_aggro = true,
					suppression_falloff = true,
					suppression_value = 15,
					distance = RANGE.CLOSE,
				},
			},
			holy_grenade = {
				condemning_damage_increase = 1,
				condemning_stagger_increase = 0.75,
				corruption_heal_duration = 20,
				duration = 15,
				faith_cost = 35,
				interval = 0.5,
				max_stacks = 10,
				radius = 6,
				stacks_to_add = 1,
				total_corruption_healed = 25,
			},
			whip = {
				dot = 0.55,
				faith_cost = 20,
				narrow_dot = 0.95,
				total_distance = RANGE.CLOSE / 2,
				power_level = PowerLevelSettings.default_power_level,
				shocking = {
					distance = 10,
					duration = 2,
					stacks = 1,
					interval = {
						0.3,
						0.8,
					},
				},
				stagger = {
					duration = 1,
					immune_time = 1,
					length_scale = 1,
				},
			},
			whip_into_frenzy = {
				attack_speed = 0.05,
				duration = 10,
				max_stacks = 3,
				stamina_regeneration_modifier = 0.1,
			},
			whip_climbing_return = {
				duration = 8,
				max_stacks = 3,
				power_level_modifier = 0.05,
			},
			whip_rending = {
				stacks = 8,
			},
			whip_holy = {
				stacks = 8,
			},
			whip_shock_upgrade = {
				duration = 4,
				stacks = 1,
			},
			whip_focused_attacks = {
				stacks = 6,
			},
			whip_replenish_toughness = {
				max_toughness_percent = 0.25,
				toughness_percent_per_hit = 0.05,
			},
			syringe = {
				faith_cost = 75,
				golden_health_amount = 100,
				max_lunge_distance = 21,
				min_lunge_distance = 3,
				percent_of_health_to_add_for_assisted_ally = 0.5,
				self_heal_multiplier = 0.25,
			},
			syringe_group_heal = {
				group_heal_multiplier = 0.25,
				radius = 5,
			},
			syringe_cleanse = {
				corruption_heal_amount = 40,
				duration = 8,
			},
			banner = {
				faith_cost = 100,
				network_life_time_restored = 20,
				unit_settings = {
					banner_buff = "dauntless_banner_buff",
					life_time = 30,
					proximity_check_params = {
						from_node = "p_banner",
						raycast_filter = "filter_simple_geometry",
						to_nodes = {
							"j_spine",
							"j_head",
						},
						valid_breed_types = {
							player = true,
						},
					},
				},
				buff_settings = {
					interval = 1.2,
					max_stacks = 10,
					max_toughness = 100,
					recover_toughness_effect = "content/fx/particles/abilities/dauntless/screenspace_dauntless_banner_holy_light",
					total_duration = 12,
					toughness_bonus_buff_template_name = "dauntless_banner_toughness_bonus",
				},
				shout = {
					radius = 5,
					shout_target_template = "dauntless_banner_shout",
					buff_settings = {
						stacks_to_add = 5,
					},
				},
				vs_monsters = {
					damage_taken = 1.15,
					extra_damage_taken = 1.3,
					range = 10,
				},
				faith_return = {
					combat_ability_resource_regen_modifier = 0.5,
					duration = 12,
				},
			},
		},
		keystones = {
			spell_slinger = {
				empowered_time = 10,
				lingering_time = 10,
				shout_cooldown = 5,
				shout_radius = 5,
				attack_mode = {
					power_level_modifier = 0.1,
				},
				defense_mode = {
					stamina_regeneration_modifier = 0.2,
					toughness_damage_taken_multiplier = 0.85,
					toughness_replenish_modifier = 0.1,
				},
				tranquility_mode = {
					combat_ability_resource_regen_modifier = 0.15,
				},
				extra_ability_resource = {
					combat_ability_max_resource = 50,
				},
				attack_mode_increase = {
					damage_vs_captains = 0.15,
					damage_vs_monsters = 0.15,
				},
				defense_mode_increase = {
					captain_damage_taken_multiplier = 0.67,
					monster_damage_taken_multiplier = 0.67,
				},
			},
			radiance = {
				boost_on_proc_duration = 8,
				combat_ability_resource_regen_modifier_per_stack = 0.015,
				damage_taken_multiplier_per_stack = 0.01,
				explosion_range = 8,
				impact_modifier = 0.5,
				max_melee_hit_mass_attack_modifier = 0.5,
				max_stacks = 25,
				resource_consumed_to_proc = 15,
				resource_needed_per_stack = 10,
				stacks_consumed_on_proc = 25,
				stacks_duration = 8,
				radiance_linger = {
					linger_duration = 8,
				},
				radiance_impact_cleave = {
					impact_modifier_per_stack = 0.01,
					max_melee_hit_mass_attack_modifier_per_stack = 0.01,
				},
				melee_buff = {
					attack_speed = 0.01,
					burning_enemies_damage_dealt_reduction = -0.1,
					close_range_damage_modifier = 0.01,
					max_stacks = 10,
					range = RANGE.CLOSE,
				},
				damage_vs_burn_holy = {
					damage_vs_burning_base = 0.1,
					damage_vs_burning_per_stack = 0.005,
				},
				attack_speed_on_proc = {
					attack_speed = 0.1,
					duration = 8,
				},
				stamina_toughness_on_kill = {
					stamina_regen_allies = 0.05,
					stamina_regen_owner = 0.1,
					toughness_regen_allies = 0.025,
					toughness_regen_owner = 0.05,
				},
				aoe_dot_updragdes_range = RANGE.CLOSE,
				radiance_holy = {
					extra_num_stacks_per_faith = 1,
					num_stacks = 1,
				},
				radiance_burn = {
					explosion_impact_increase = 1,
					num_stacks = 2,
				},
				radiance_toughness_stamina = {
					stamina_regen_per_stack = 0.1,
					toughness_regen_per_stack = 0.1,
				},
			},
			inferno = {
				damage_taken_multiplier_per_stack = 0.01,
				max_stacks = 25,
				melee_impact_modifier_per_stack = 0.05,
				range = 15,
				stack_loss_interval = 1,
				damage_against_burning_enemies = {
					damage_vs_burning = 0.15,
				},
				aoe_burn_on_marked_kills = {
					explosion_range = 4,
					interval = 5,
					marking_range = 40,
					stacks = 2,
				},
				aoe_burn_on_toughness_broken = {
					explosion_range = 4,
					stacks = 2,
				},
			},
			magic_shield = {
				damage_taken_to_ability_resource_percent = 0.25,
				max_stacks = 3,
				movement_speed_per_stack = 0.025,
				power_level_modifier_per_stack = 0.1,
				stack_decrease_interval = 1,
				stack_increase_interval = 10,
				gives_rending_per_stack = {
					rending_multiplier_per_stack = 0.05,
				},
				ability_regen_speed_after_no_ability_usage = {
					combat_ability_resource_regen_modifier = 0.25,
					no_ability_usage_time = 30,
				},
				increased_damage_absorbtion = {
					extra_damage_taken_to_ability_resource_percent = 0.25,
				},
				always_at_minimum_stacks = {
					min_stacks = 1,
				},
			},
			increased_ability_resource = {
				combat_ability_max_resource = 50,
			},
			increased_passive_ability_resource_regen = {
				combat_ability_resource_regen_modifier = 0.5,
			},
			ability_resource_replenish_on_kill = {
				amount = 1,
				modifier = -0.9,
			},
			increased_passive_ability_resource_regen_on_kill = {
				duration = 0.5,
				resource_regen_modifier_active = 0.5,
				resource_regen_modifier_inactive = -1,
			},
			increased_ability_resource_regen_health_scaling = {
				increased_resource_regen_modifier = 0.75,
				resource_regen_modifier_base = 0.25,
			},
			auto_chastise = {
				damage_absorbtion_percent = 0.25,
				duration = 5,
				max_stacks = 12,
				movement_speed_per_stack = 0.005,
				power_level_modifier_per_stack = 0.01,
				screenspace_stack_count = 15,
				abilities = {
					resource_cost_reduction = 0.01,
				},
				rending = {
					rending_multiplier = 0.1,
					target_stack_count = 8,
				},
				damage_taken_faith = {
					damage_absorbtion_percent_per_stack = 0.01,
				},
				faith_gen = {
					resource_regen_per_stack = 0.015,
				},
				toughness = {
					target_stack_count = 8,
					toughness_percent_per_kill = 0.05,
				},
				no_abilities = {
					increased_max_stacks = 20,
				},
			},
		},
		dauntless_passive_increased_clip_size = {
			clip_size_modifier = 0.15,
		},
		dauntless_passive_damage_and_restore_ammo_on_ability_use = {
			ammo_replenish_percent = 1,
			damage = 0.15,
			duration = 10,
		},
		dauntless_passive_block_unblockables_with_ability_resource = {
			ability_resource_cost = 10,
			block_unblockable_cost_multiplier = 0.5,
			max_health_damage_taken_per_hit = 75,
		},
		dauntless_passive_power_level_and_damage_reduction_on_corruption_heal = {
			damage_taken_multiplier = 0.9,
			duration_corruption_effect = 10,
			duration_heal_effect = 10,
			power_level_modifier = 0.1,
		},
		dauntless_passive_power_level_and_tdr_on_movement_speed = {
			depletion_speed = 0.5,
			max_stacks = 5,
			melee_power_level_modifier_per_stack = 0.05,
			regen_speed = 1,
			toughness_damage_taken_multiplier_per_stack = 0.03,
		},
		dauntless_passive_corruption_heal_on_interval = {
			ability_resource_cost_per_heal = 5,
			corruption_heal_per_wound = 1,
			interval = 10,
		},
		dauntless_passive_aoe_push_and_attack_speed_on_resource_consumption = {
			attack_speed = 0.1,
			duration = 6,
			movement_speed = 0.05,
			target_resource_consumption = 10,
		},
		dauntless_passive_reduced_damage_taken_based_on_current_ability_resource = {
			ability_resource_needed_per_stack = 10,
			damage_taken_multiplier_per_stack = 0.02,
			max_stacks = 10,
		},
		dauntless_passive_increased_reload_speed = {
			reload_speed = 0.15,
		},
		dauntless_passive_increased_melee_damage_on_first_target = {
			first_target_heavy_melee_damage_modifier = 0.1,
			first_target_melee_damage_modifier = 0.1,
		},
		dauntless_passive_successful_dodge_restores_stamina = {
			stamina_replenished_percent = 0.1,
		},
		dauntless_passive_windup_is_uninterruptible = {
			windup_action_movespeed_reduction_multiplier = 0,
		},
		dauntless_passive_damage_vs_close_targets = {
			close_range_melee_damage_modifier = 0.1,
			close_range_ranged_damage_modifier = 0.15,
		},
		dauntless_passive_ranged_kills_restore_toughness_over_time = {
			active_duration = 3,
			percent_toughness_regen_over_time = 0.15,
		},
		dauntless_passive_toughness_on_hit = {
			toughness_percent_lost_per_extra_target = 0.01,
			toughness_percent_to_restore = 0.04,
		},
		dauntless_passive_melee_hits_give_impact = {
			cleave_modifier = 0.1,
			duration = 5,
			impact_modifier = 0.05,
			max_stacks = 5,
		},
		dauntless_passive_melee_damage_on_block = {
			block_cost_multiplier = 0.5,
			duration = 4,
			max_stacks = 2,
			melee_damage = 0.075,
		},
		dauntless_passive_damage_on_melee_multi_hit = {
			damage = 0.15,
			duration = 4,
			max_stacks = 1,
			required_num_hits = 3,
		},
		dauntless_passive_increased_ammo_reserve = {
			ammo_reserve_capacity = 0.25,
		},
		dauntless_passive_burn_on_melee_hit = {
			burn_chance = 1,
			burn_stacks = 1,
			max_stacks = 12,
		},
		dauntless_passive_increased_weakspot_damage = {
			weakspot_damage = 0.25,
		},
		dauntless_passive_toughness_replenished_while_no_damage_taken = {
			interval_per_stack = 2,
			max_stacks = 3,
			toughness_replenish_modifier_per_stack = 0.1,
		},
		dauntless_passive_increased_max_toughness = {
			toughness = 25,
		},
		dauntless_passive_increase_push_impact_on_follow_up_push = {
			duration = 2,
			extra_push_impact_modifier = 0.25,
			max_stacks = 1,
			push_impact_modifier = 0.25,
		},
		dauntless_passive_increased_melee_cleave = {
			max_melee_hit_mass_attack_modifier = 0.4,
		},
		dauntless_passive_increased_max_health = {
			max_health = 50,
		},
		dauntless_passive_assist_nearby_players_on_assist_player = {
			range = 10,
		},
		dauntless_passive_increased_melee_attack_speed = {
			melee_attack_speed = 0.1,
		},
		dauntless_passive_ranged_damage_on_elites_monsters_captains = {
			ranged_damage = 0.2,
		},
		dauntless_passive_ranged_damage_for_current_health = {
			max_stacks = 10,
			ranged_damage_per_stack = 0.02,
			stack_health_threshold = 10,
		},
		dauntless_passive_strength_on_ability_used = {
			duration = 10,
			power_level_modifier = 0.1,
		},
		dauntless_passive_rending_on_weakspot_hit = {
			duration = 4,
			max_stacks = 3,
			rending_multiplier = 0.04,
		},
		dauntless_passive_first_target_hit_gets_burn = {
			burn_chance = 1,
			burn_stacks = 4,
			max_stacks = 12,
		},
		dauntless_passive_kills_increase_finesse_damage_until_empty_mag = {
			finesse_modifier_bonus = 0.075,
			max_stacks = 5,
		},
		dauntless_passive_melee_hits_increase_attack_speed_and_power = {
			attack_speed = 0.02,
			duration = 5,
			max_stacks = 5,
			power_level_modifier = 0.1,
		},
		dauntless_passive_melee_hits_increase_damage_based_on_clip = {
			damage_per_stack = 0.03,
			duration = 8,
			max_stacks = 5,
		},
		dauntless_passive_melee_kills_increase_ability_resource_restored = {
			combat_ability_resource_restored_modifier_per_stack = 0.15,
			duration = 5,
			max_stacks = 3,
		},
		dauntless_passive_ranged_specials_and_elite_kills_give_tdr = {
			max_stacks = 20,
			toughness_damage_taken_multiplier_per_stack = 0.01,
		},
		dauntless_passive_aoe_suppression_on_ability_usage = {
			suppression = {
				distance = 15,
				suppression_falloff = true,
				suppression_value = 200000,
			},
		},
		dauntless_passive_toughness_on_block_while_low_toughness = {
			toughness_percent = 0.05,
			toughness_percent_required = 0.5,
		},
		dauntless_passive_increased_ranged_crit_chance = {
			ranged_critical_strike_chance = 0.1,
		},
		dauntless_passive_aoe_suppression_on_ability_resource_consumption = {
			target_resource_consumption = 10,
			suppression = {
				distance = 15,
				suppression_falloff = true,
				suppression_value = 200000,
			},
		},
		dauntless_passive_melee_kills_reload_ammo = {
			ammo_replenish_percent = 0.1,
		},
		dauntless_passive_allies_get_toughness_replenishment_and_corruption_resistance = {
			corruption_taken_multiplier = 0.2,
			toughness_replenish_modifier = 0.2,
		},
		dauntless_passive_strength_on_critical_hit = {
			duration = 10,
			max_stacks = 2,
			power_level_modifier = 0.1,
		},
		dauntless_passive_ammo_gives_ranged_damage = {
			ammo_per_stack = 2,
			max_stacks = 15,
			ranged_damage_per_stack = 0.01,
		},
		dauntless_passive_elite_and_special_ranged_kills_increase_ability_resource_restored = {
			combat_ability_resource_restored_modifier = 0.5,
			duration = 5,
			max_stacks = 1,
		},
		dauntless_passive_heavy_attacks_increases_heavy_attacks_damage = {
			duration = 5,
			max_stacks = 4,
			melee_heavy_damage = 0.03,
		},
		dauntless_passive_damage_reduction_on_hit = {
			damage_taken_multiplier = 0.03,
			duration = 4,
			max_stacks = 5,
			max_stacks_critical_strike_chance = 0.1,
		},
		dauntless_passive_double_tag_co_strikes = {
			ability_resource_cost = 30,
			buff_to_give_to_tagged_minion = "dauntless_passive_double_tag_co_strikes_minion_tag",
			damage_per_stack = 0.02,
			duration = 3,
			max_stacks = 15,
		},
		dauntless_passive_double_tag_oath = {
			ability_resource_cost = 25,
			buff_to_give_to_tagged_minion = "dauntless_passive_double_tag_oath_minion_tag",
			combat_ability_resource_regen_modifier = 0.75,
			oath_duration = 8,
		},
		dauntless_passive_double_tag_taunt = {
			ability_resource_cost = 25,
			buff_to_give_to_player = "dauntless_passive_double_tag_taunt_stack",
			buff_to_give_to_tagged_minion = "dauntless_taunted",
			damage_taken_vs_taunted = -0.25,
			taunt_duration = 15,
		},
		dauntless_passive_double_tag_stun = {
			ability_resource_cost = 25,
			duration = 10,
			interval = 0.8,
		},
		dauntless_passive_increased_move_speed_while_reloading = {
			movement_speed = 0.1,
		},
		dauntless_passive_spent_stamina_replenish_toughness = {
			duration = 3,
			stamina = 1,
			toughness = 0.1,
		},
		dauntless_passive_toughness_share = {
			ally_share = 0.5,
			interval = 1,
			toughness = 0.01,
		},
		dauntless_passive_cleave_ranged_reload = {
			max_stacks = 5,
			ranged_max_hit_mass_attack_modifier = 0.25,
			reload_speed_per_stack = 0.05,
			required_num_hits = 2,
		},
		dauntless_passive_stamina_on_melee_kill = {
			stamina_replenished_percent = 0.075,
		},
		dauntless_passive_dr_on_elite_specialist_kill = {
			damage_taken_multiplier = 0.9,
			duration = 5,
		},
		dauntless_passive_weapon_handling_improvements = {
			movement_speed_penalty_reduction = 0.5,
			recoil_reduction = 0.15,
			sway_reduction = 0.5,
		},
		dauntless_passive_ranged_dmg_on_elite_kill = {
			duration = 6,
			ranged_damage = 0.15,
		},
		dauntless_passive_suppression_immune = {
			duration = 8,
			toughness_damage_taken_multiplier = 0.85,
		},
		dauntless_passive_melee_hits_dmg = {
			duration = 8,
			max_stacks = 5,
			melee_damage_per_stack = 0.03,
		},
		dauntless_passive_ranged_faith_scaling = {
			max_ranged_damage = 0.15,
			max_toughness_damage_taken_multiplier = 0.15,
		},
		dauntless_passive_melee_faith_scaling = {
			damage = 0.15,
			max_damage_taken_multiplier = 0.15,
		},
		dauntless_passive_ally_ranged_on_ability = {
			damage = 0.15,
			duration = 10,
			movement_speed = 0.05,
			reload_speed = 0.15,
		},
		dauntless_passive_coherency_radius_increase = {
			coherency_radius_modifier = 0.5,
			revive_speed_modifier = 0.2,
		},
		dauntless_passive_stacking_block_cost_reduction = {
			block_cost_multiplier = 0.9,
			max_stacks = 5,
			refresh_time = 5,
			toughness_replenish_percent_on_block = 0.05,
		},
		dauntless_passive_improved_revives = {
			golden_health_amount = 25,
			range = 12,
			revive_speed_modifier = 0.25,
			unkillable_duration = 6,
		},
		dauntless_passive_burn_on_push = {
			burning_max_stacks = 12,
			burning_stacks_on_push = 4,
			cooldown_duration = 12,
		},
		dauntless_passive_weakspot_toughness = {
			active_duration = 8,
			toughness_damage_taken_multiplier = 0.85,
			toughness_replenish_percent = 0.05,
		},
		dauntless_passive_toughness_boost = {
			toughness = 25,
		},
		dauntless_passive_unkillable = {
			ally_duration = 5,
			self_duration = 5,
		},
		dauntless_passive_toughness_on_block = {
			percent_toughness_regen_over_time = 0.15,
			regen_duration = 5,
			toughness_percent_replenish_instant = 0.05,
			toughness_percent_required_for_instant = 0.2,
		},
		dauntless_passive_more_push_after_block = {
			extra_push_impact_modifier = 0.5,
			push_impact_modifier = 0.5,
		},
		dauntless_passive_stun_immunity = {
			toughness_damage_taken_multiplier = 0.9,
		},
		dauntless_passive_sanctification_defense = {
			max_toughness_damage_reduction = 0.15,
			range = 12.5,
			toughness_damage_reduction_per_enemy = 0.03,
		},
		dauntless_passive_sanctification_rending = {
			rending_multiplier = 0.15,
		},
		dauntless_passive_sanctification_toughness = {
			max_toughness = 0.075,
			range = 12.5,
			toughness_per_enemy = 0.015,
		},
		dauntless_passive_sanctification_toughness_damage_taken = {
			duration = 5,
			percent_toughness_regen_over_time = 0.15,
			stacks = 3,
		},
		dauntless_passive_sanctification_melee_hits = {
			increased_stacks = 2,
			stacks = 1,
		},
		dauntless_passive_resist_death = {
			combat_ability_resource_consumed_multiplier = 0.85,
			combat_ability_resource_flat_cost_per_second = 10,
		},
		dauntless_passive_wound_bonus = {
			damage_resistance_per_max_wound = 0.025,
			extra_max_amount_of_wounds = 1,
		},
		dauntless_passive_monster_faith = {
			combat_ability_resource_regen_modifier = 0.35,
			duration = 8,
		},
		dauntless_passive_alternative_damage_boost = {
			ranged_damage = 0.15,
		},
		dauntless_passive_ranged_impact = {
			ranged_impact_modifier = 0.5,
			suppression_dealt = 0.25,
		},
		dauntless_passive_dodge_attack_speed = {
			attack_speed = 0.075,
			extra_consecutive_dodges = 1,
		},
		dauntless_passive_hybrid_damage = {
			melee_damage = 0.12,
			melee_duration = 10,
			ranged_damage = 0.12,
			ranged_duration = 10,
		},
		dauntless_passive_ranged_defense_while_sprinting = {
			ranged_damage_taken_multiplier = 0.8,
			sprint_speed = 0.05,
		},
		dauntless_passive_ranged_holy_debuff = {
			ammo_percent_for_max_stacks = 0.25,
			duration = 8,
			max_stacks = 12,
			min_stacks = 1,
			stacks = 4,
			target_resource_consumption = 10,
		},
		dauntless_passive_dodge_toughness = {
			active_duration = 3,
			extra_consecutive_dodges = 1,
			percent_toughness_regen_over_time = 0.1,
		},
		dauntless_passive_ranged_defense = {
			damage_taken_multiplier = 0.75,
		},
		dauntless_passive_attack_speed_based_on_faith = {
			ability_resource_per_stack = 10,
			attack_speed_per_stack = 0.025,
			max_attack_speed = 0.125,
		},
		dauntless_passive_toughness_sharing = {
			shared_percent = 0.25,
			toughness_boost = 0.15,
		},
		dauntless_passive_unkillable_revive = {
			ability_resource_restored = 25,
			unkillable_duration = 6,
		},
		dauntless_passive_toughness_and_tdr = {
			max_toughness_damage_taken_multiplier = 0.85,
			min_toughness_damage_taken_multiplier = 0.925,
			target_resource_consumption = 10,
			toughness_regen_duration = 5,
			toughness_regen_on_proc = 0.15,
		},
	},
}

return talent_settings
