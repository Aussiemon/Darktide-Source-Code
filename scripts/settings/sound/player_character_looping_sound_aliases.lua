-- chunkname: @scripts/settings/sound/player_character_looping_sound_aliases.lua

local PlayerCharacterLoopingSoundAliases = {
	ability_no_target_activating = {
		start = {
			event_alias = "play_ability_no_target_activating",
		},
		stop = {
			event_alias = "stop_ability_no_target_activating",
		},
	},
	ability_target_activating = {
		start = {
			event_alias = "play_ability_target_activating",
		},
		stop = {
			event_alias = "stop_ability_target_activating",
		},
	},
	ability_aiming = {
		is_2d = true,
		is_exclusive = true,
		start = {
			event_alias = "play_ability_aiming",
		},
		stop = {
			event_alias = "stop_ability_aiming",
		},
	},
	cryptic_force_shield_active = {
		has_husk_events = true,
		start = {
			event_alias = "play_cryptic_force_shield_active",
		},
		stop = {
			event_alias = "stop_cryptic_force_shield_active",
		},
	},
	catapulted = {
		start = {
			event_alias = "play_catapulted",
		},
		stop = {
			event_alias = "stop_catapulted",
		},
	},
	knocked_down = {
		start = {
			event_alias = "play_knocked_down",
		},
		stop = {
			event_alias = "stop_knocked_down",
		},
	},
	netted = {
		start = {
			event_alias = "play_netted",
		},
		stop = {
			event_alias = "stop_netted",
		},
	},
	melee_charging = {
		is_2d = true,
		is_exclusive = true,
		start = {
			event_alias = "play_melee_charging",
		},
		stop = {
			event_alias = "stop_melee_charging",
		},
	},
	ranged_charging_loop = {
		has_husk_events = true,
		start = {
			event_alias = "play_ranged_charging_loop",
		},
		stop = {
			event_alias = "stop_ranged_charging_loop",
		},
	},
	ranged_fast_charging_loop = {
		has_husk_events = true,
		start = {
			event_alias = "play_ranged_fast_charging_loop",
		},
		stop = {
			event_alias = "stop_ranged_fast_charging_loop",
		},
	},
	weapon_temperature = {
		exclude_from_unit_data_components = true,
		has_husk_events = false,
		start = {
			event_alias = "play_weapon_temperature",
		},
		stop = {
			event_alias = "stop_weapon_temperature",
		},
	},
	ranged_shooting = {
		has_husk_events = true,
		start = {
			event_alias = "play_ranged_shooting",
		},
		stop = {
			event_alias = "stop_ranged_shooting",
		},
	},
	ranged_braced_shooting = {
		has_husk_events = true,
		start = {
			event_alias = "play_ranged_braced_shooting",
		},
		stop = {
			event_alias = "stop_ranged_braced_shooting",
		},
	},
	beam_impact_surface = {
		exclude_from_unit_data_components = true,
		has_husk_events = true,
		start = {
			event_alias = "play_beam_impact_surface",
		},
		stop = {
			event_alias = "stop_beam_impact_surface",
		},
	},
	beam_impact_minion = {
		exclude_from_unit_data_components = true,
		has_husk_events = true,
		start = {
			event_alias = "play_beam_impact_minion",
		},
		stop = {
			event_alias = "stop_beam_impact_minion",
		},
	},
	beam_proximity = {
		exclude_from_unit_data_components = true,
		has_husk_events = true,
		start = {
			event_alias = "play_beam_proximity",
		},
		stop = {
			event_alias = "stop_beam_proximity",
		},
	},
	toughness_loop = {
		start = {
			event_alias = "play_toughness_loop",
		},
		stop = {
			event_alias = "stop_toughness_loop",
		},
	},
	melee_sticky_loop = {
		exclude_from_unit_data_components = true,
		has_husk_events = true,
		start = {
			event_alias = "play_melee_sticky_loop",
		},
		stop = {
			event_alias = "stop_melee_sticky_loop",
		},
	},
	ranged_plasma_venting = {
		has_husk_events = true,
		start = {
			event_alias = "play_ranged_plasma_venting",
		},
		stop = {
			event_alias = "stop_ranged_plasma_venting",
		},
	},
	player_slide_loop = {
		has_husk_events = true,
		start = {
			event_alias = "play_player_slide_loop",
		},
		stop = {
			event_alias = "stop_player_slide_loop",
		},
	},
	psyker_smite_charge = {
		has_husk_events = true,
		start = {
			event_alias = "play_psyker_smite_charge",
		},
		stop = {
			event_alias = "stop_psyker_smite_charge",
		},
	},
	power_weapon_charges_loop = {
		exclude_from_unit_data_components = true,
		has_husk_events = true,
		start = {
			event_alias = "play_power_weapon_charges_loop",
		},
		stop = {
			event_alias = "stop_power_weapon_charges_loop",
		},
	},
	weapon_special_loop = {
		exclude_from_unit_data_components = true,
		has_husk_events = true,
		start = {
			event_alias = "play_weapon_special_loop",
		},
		stop = {
			event_alias = "stop_weapon_special_loop",
		},
	},
	weapon_overload_loop = {
		exclude_from_unit_data_components = true,
		has_husk_events = true,
		start = {
			event_alias = "play_weapon_overload_loop",
		},
		stop = {
			event_alias = "stop_weapon_overload_loop",
		},
	},
	weapon_overload_lockout_loop = {
		exclude_from_unit_data_components = true,
		has_husk_events = false,
		start = {
			event_alias = "play_weapon_overload_lockout_loop",
		},
		stop = {
			event_alias = "stop_weapon_overload_lockout_loop",
		},
	},
	force_weapon_block_loop = {
		exclude_from_unit_data_components = true,
		has_husk_events = true,
		start = {
			event_alias = "play_force_weapon_block_loop",
		},
		stop = {
			event_alias = "stop_force_weapon_block_loop",
		},
	},
	weapon_special_stage_loop = {
		exclude_from_unit_data_components = true,
		has_husk_events = true,
		start = {
			event_alias = "play_weapon_special_stage_loop",
		},
		stop = {
			event_alias = "stop_weapon_special_stage_loop",
		},
	},
	interact_loop = {
		is_2d = true,
		is_exclusive = true,
		start = {
			event_alias = "play_interact_loop",
		},
		stop = {
			event_alias = "stop_interact_loop",
		},
	},
	equipped_item_passive_loop = {
		exclude_from_unit_data_components = true,
		has_husk_events = true,
		start = {
			event_alias = "play_equipped_item_passive",
		},
		stop = {
			event_alias = "stop_equipped_item_passive",
		},
	},
	conditional_equipped_item_passive_loop = {
		exclude_from_unit_data_components = true,
		has_husk_events = true,
		start = {
			event_alias = "play_conditional_equipped_item_passive",
		},
		stop = {
			event_alias = "stop_conditional_equipped_item_passive",
		},
	},
	sfx_minigame_loop = {
		start = {
			event_alias = "play_sfx_minigame_loop",
		},
		stop = {
			event_alias = "stop_sfx_minigame_loop",
		},
	},
	sfx_minigame_sinus_loop = {
		start = {
			event_alias = "play_sfx_minigame_sinus_loop",
		},
		stop = {
			event_alias = "stop_sfx_minigame_loop",
		},
	},
	sfx_minigame_sinus_loop_a = {
		start = {
			event_alias = "play_sfx_minigame_sinus_loop_a",
		},
		stop = {
			event_alias = "stop_sfx_minigame_loop",
		},
	},
	sfx_minigame_sinus_loop_b = {
		start = {
			event_alias = "play_sfx_minigame_sinus_loop_b",
		},
		stop = {
			event_alias = "stop_sfx_minigame_loop",
		},
	},
	companion_attack_loop = {
		exclude_from_unit_data_components = true,
		has_husk_events = true,
		start = {
			event_alias = "play_companion_attack_loop",
		},
		stop = {
			event_alias = "stop_companion_attack_loop",
		},
	},
	companion_breath_loop = {
		exclude_from_unit_data_components = true,
		has_husk_events = true,
		start = {
			event_alias = "play_companion_breath_loop",
		},
		stop = {
			event_alias = "stop_companion_breath_loop",
		},
	},
	companion_servo_skull_flame_loop = {
		exclude_from_unit_data_components = true,
		has_husk_events = true,
		start = {
			event_alias = "play_companion_servo_skull_flame_loop",
		},
		stop = {
			event_alias = "stop_companion_servo_skull_flame_loop",
		},
	},
	companion_servo_skull_hack_loop = {
		exclude_from_unit_data_components = true,
		has_husk_events = true,
		start = {
			event_alias = "play_companion_servo_skull_hack_loop",
		},
		stop = {
			event_alias = "stop_companion_servo_skull_hack_loop",
		},
	},
	companion_servo_skull_heal_loop = {
		exclude_from_unit_data_components = true,
		has_husk_events = true,
		start = {
			event_alias = "play_companion_servo_skull_heal_loop",
		},
		stop = {
			event_alias = "stop_companion_servo_skull_heal_loop",
		},
	},
	companion_servoskull_empowered_loop = {
		exclude_from_unit_data_components = true,
		has_husk_events = true,
		start = {
			event_alias = "play_companion_servoskull_empowered_loop",
		},
		stop = {
			event_alias = "stop_companion_servoskull_empowered_loop",
		},
	},
}

return PlayerCharacterLoopingSoundAliases
