-- chunkname: @scripts/settings/buff/minion_buff_templates.lua

local Attack = require("scripts/utilities/attack/attack")
local AttackSettings = require("scripts/settings/damage/attack_settings")
local AilmentSettings = require("scripts/settings/ailments/ailment_settings")
local BreedSettings = require("scripts/settings/breed/breed_settings")
local BuffSettings = require("scripts/settings/buff/buff_settings")
local BurningSettings = require("scripts/settings/burning/burning_settings")
local ChaosPoxwalkerSpewerSettings = require("scripts/settings/specials/chaos_poxwalker_spewer_settings")
local Blackboard = require("scripts/extension_systems/blackboard/utilities/blackboard")
local DamageProfileTemplates = require("scripts/settings/damage/damage_profile_templates")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local FixedFrame = require("scripts/utilities/fixed_frame")
local MinionDifficultySettings = require("scripts/settings/difficulty/minion_difficulty_settings")
local MinionState = require("scripts/utilities/minion_state")
local PlayerUnitStatus = require("scripts/utilities/attack/player_unit_status")
local ailment_effects = AilmentSettings.effects
local buff_keywords = BuffSettings.keywords
local buff_stat_buffs = BuffSettings.stat_buffs
local attack_types = AttackSettings.attack_types
local damage_types = DamageSettings.damage_types
local minion_burning_buff_effects = BurningSettings.buff_effects.minions
local PLAYER_BREED_TYPE = BreedSettings.types.player
local proc_events = BuffSettings.proc_events
local minion_effects_priorities = BuffSettings.minion_effects_priorities
local templates = {}

table.make_unique(templates)

local function _multiplier_step(value)
	local difficulty_manager = Managers.state and Managers.state.difficulty

	if not difficulty_manager then
		return value
	end

	local multiplier_step = {
		value * 1.75,
		value * 1.5,
		value * 1.35,
		value * 1.2,
		value * 1,
	}
	local scaled_multiplier_step = difficulty_manager:get_table_entry_by_challenge(multiplier_step)

	return scaled_multiplier_step
end

templates.in_tether = {
	class_name = "buff",
	predicted = false,
	keywords = {
		buff_keywords.in_tether,
	},
}
templates.minion_in_tether = {
	class_name = "buff",
	duration = 1,
	max_stacks = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	keywords = {
		buff_keywords.in_tether,
	},
}
templates.cultist_flamer_hit_by_flame = {
	class_name = "interval_buff",
	duration = 1,
	interval = 0.5,
	max_stacks = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	keywords = {
		buff_keywords.burning,
	},
	interval_func = function (template_data, template_context)
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local damage_template = DamageProfileTemplates.grenadier_liquid_fire_burning
			local power_level_table = MinionDifficultySettings.power_level.cultist_flamer_on_hit_fire
			local power_level = Managers.state.difficulty:get_table_entry_by_challenge(power_level_table)
			local optional_owner_unit = template_context.is_server and template_context.owner_unit or nil

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", "burning", "attacking_unit", optional_owner_unit)
		end
	end,
	minion_effects = minion_burning_buff_effects.chemfire,
}
templates.damage_volume_burning = {
	class_name = "interval_buff",
	duration = 1,
	interval = 0.5,
	max_stacks = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	keywords = {
		buff_keywords.damage_volume_burning,
	},
	interval_func = function (template_data, template_context)
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local damage_template = DamageProfileTemplates.horde_flame_impact
			local power_level_table = MinionDifficultySettings.power_level.chaos_engulfed_enemy_fire_attack
			local power_level = Managers.state.difficulty:get_table_entry_by_challenge(power_level_table)
			local optional_owner_unit = template_context.is_server and template_context.owner_unit or nil

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", "burning", "attacking_unit", optional_owner_unit)
		end
	end,
	minion_effects = minion_burning_buff_effects.chemfire,
}
templates.damage_volume_instakill = {
	class_name = "interval_buff",
	duration = 5,
	interval = 0.5,
	max_stacks = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	keywords = {
		buff_keywords.damage_volume_instakill,
	},
	interval_func = function (template_data, template_context)
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local damage_profile = DamageProfileTemplates.default

			Attack.execute(unit, damage_profile, "instakill", true)
		end
	end,
	minion_effects = minion_burning_buff_effects.chemfire,
}
templates.damage_volume_electrical = {
	class_name = "interval_buff",
	duration = 0.5,
	hud_icon = "content/ui/textures/icons/buffs/hud/states_electric_buff_hud",
	hud_priority = 1,
	interval = 0.5,
	interval_stack_removal = true,
	is_negative = true,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	start_interval_on_apply = true,
	stat_buffs = {
		[buff_stat_buffs.movement_speed] = -0.15000000000000002,
		[buff_stat_buffs.dodge_speed_multiplier] = 0.9,
	},
	power_level = {
		default = {
			2500,
			3000,
			3750,
			4250,
			5000,
		},
		player = {
			1500,
			1800,
			2250,
			2550,
			3000,
		},
	},
	keywords = {
		buff_keywords.electrocuted_shock_mine,
		buff_keywords.damage_volume_electrical,
	},
	start_func = function (template_data, template_context)
		local is_server = template_context.is_server

		if not is_server then
			return
		end

		local unit = template_context.unit
		local unit_data = ScriptUnit.has_extension(unit, "unit_data_system")
		local breed = unit_data and unit_data:breed()
		local is_poxwalker_bomber = breed and breed.tags and breed.name == "chaos_poxwalker_bomber"

		template_data.is_poxwalker_bomber = is_poxwalker_bomber
		template_data.interval_index = 0
		template_data.damage_refresh = true
	end,
	refresh_func = function (template_data, template_context, t)
		template_data.damage_refresh = true
	end,
	interval_func = function (template_data, template_context, template)
		local is_server = template_context.is_server

		if not is_server or not template_data.damage_refresh then
			return
		end

		template_data.damage_refresh = false

		local interval_index = template_data.interval_index + 1

		template_data.interval_index = interval_index

		local unit = template_context.unit
		local is_staggered_poxwalker_bomber = template_data.is_poxwalker_bomber and MinionState.is_staggered(unit)

		if HEALTH_ALIVE[unit] and not is_staggered_poxwalker_bomber then
			local damage_template = DamageProfileTemplates.shock_grenade_stun_interval
			local breed = template_context.breed
			local breed_type = breed.breed_type
			local power_level_by_breed_type = template.power_level
			local power_level_by_challenge = power_level_by_breed_type[breed_type] or power_level_by_breed_type.default
			local power_level = Managers.state.difficulty:get_table_entry_by_challenge(power_level_by_challenge)
			local random_radians = math.random_range(0, math.pi * 2)
			local attack_direction = Vector3(math.sin(random_radians), math.cos(random_radians), 0)

			attack_direction = Vector3.normalize(attack_direction)

			if breed_type == PLAYER_BREED_TYPE or interval_index % 4 == 1 then
				Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.electrocution, "attack_direction", attack_direction)
			end
		end
	end,
	minion_effects = {
		ailment_effect = ailment_effects.electrocution,
		node_effects = {
			{
				node_name = "j_spine",
				vfx = {
					material_emission = true,
					orphaned_policy = "destroy",
					particle_effect = "content/fx/particles/enemies/buff_chainlightning",
					stop_type = "stop",
				},
				sfx = {
					looping_wwise_start_event = "wwise/events/weapon/play_minion_electricity_hit",
					looping_wwise_stop_event = "wwise/events/weapon/stop_psyker_chain_lightning_hit",
				},
			},
		},
	},
}
templates.hit_by_common_enemy_flame = {
	class_name = "interval_buff",
	duration = 1,
	interval = 0.5,
	max_stacks = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	keywords = {
		buff_keywords.burning,
	},
	interval_func = function (template_data, template_context)
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local damage_template = DamageProfileTemplates.horde_flame_impact
			local power_level_table = MinionDifficultySettings.power_level.chaos_engulfed_enemy_fire_attack
			local power_level = Managers.state.difficulty:get_table_entry_by_challenge(power_level_table)
			local optional_owner_unit = template_context.is_server and template_context.owner_unit or nil

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", "burning", "attacking_unit", optional_owner_unit)
		end
	end,
	minion_effects = minion_burning_buff_effects.chemfire,
}
templates.hit_by_common_enemy_flame_no_duration = {
	class_name = "interval_buff",
	interval = 0.1,
	predicted = false,
	keywords = {
		buff_keywords.burning,
	},
	interval_func = function (template_data, template_context)
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local damage_template = DamageProfileTemplates.horde_flame_impact
			local power_level_table = MinionDifficultySettings.power_level.chaos_engulfed_enemy_fire_attack
			local power_level = Managers.state.difficulty:get_table_entry_by_challenge(power_level_table)
			local optional_owner_unit = template_context.is_server and template_context.owner_unit or nil

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", "burning", "attacking_unit", optional_owner_unit)
		end
	end,
	minion_effects = minion_burning_buff_effects.chemfire,
}
templates.houndmaster_electrocution = {
	class_name = "buff",
	duration = 10,
	hud_icon = "content/ui/textures/icons/buffs/hud/states_plasma_reduced_toughness",
	is_negative = true,
	max_stacks = 2,
	predicted = false,
	refresh_duration_on_stack = true,
	stat_buffs = {
		[buff_stat_buffs.sprint_movement_speed] = -0.05,
		[buff_stat_buffs.stamina_cost_multiplier] = 2,
		[buff_stat_buffs.stamina_regeneration_multiplier] = 0.25,
		[buff_stat_buffs.dodge_cooldown_reset_modifier] = 1.5,
	},
	keywords = {
		buff_keywords.electrocuted,
	},
	player_effects = {
		on_screen_effect = "content/fx/particles/screenspace/screen_player_electrified",
		stop_type = "destroy",
		wwise_state = {
			group = "swamped",
			off_state = "none",
			on_state = "on",
		},
	},
}

local TOUGHNED_SKIN_COLOR = {
	0.8274509803921568,
	0.9882352941176471,
	0.011764705882352941,
}

templates.spillway_psyker_armor = {
	class_name = "buff",
	max_stacks = 1,
	predicted = false,
	stat_buffs = {
		[buff_stat_buffs.toughness_regen_rate_multiplier] = 0.3,
		[buff_stat_buffs.toughness_replenish_multiplier] = 0.3,
	},
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local color = Vector3(TOUGHNED_SKIN_COLOR[1], TOUGHNED_SKIN_COLOR[2], TOUGHNED_SKIN_COLOR[3])

		Unit.set_vector3_for_materials(unit, "stimmed_color", color, true)

		if not template_context.is_server then
			return
		end
	end,
	stop_func = function (template_data, template_context)
		local unit = template_context.unit

		Unit.set_vector3_for_materials(unit, "stimmed_color", Vector3(0, 0, 0), true)

		if not template_context.is_server then
			return
		end
	end,
	minion_effects = {
		node_effects_priority = minion_effects_priorities.mutators,
		node_effects = {
			{
				node_name = "j_spine",
				vfx = {
					material_emission = true,
					orphaned_policy = "destroy",
					particle_effect = "content/fx/particles/enemies/buff_pus_slime",
					stop_type = "stop",
				},
			},
			{
				node_name = "j_spine",
				vfx = {
					orphaned_policy = "destroy",
					particle_effect = "content/fx/particles/enemies/buff_pus_slow",
					stop_type = "stop",
				},
			},
			{
				node_name = "j_spine1",
				vfx = {
					orphaned_policy = "destroy",
					particle_effect = "content/fx/particles/enemies/flies_1m",
					stop_type = "stop",
				},
			},
		},
	},
}

local TOUGHNESS_REDUCTION_BUFF = "spillway_wizard_toughness_reduction_stacking"
local TOUGHNESS_REDUCTION_MAX_STACKS = 3

templates.spillway_wizard_toughness_reduction_stacking = {
	class_name = "buff",
	duration = 10,
	hud_icon = "content/ui/textures/icons/buffs/hud/states_plasma_reduced_toughness",
	hud_priority = 1,
	is_negative = true,
	predicted = false,
	refresh_duration_on_remove_stack = true,
	refresh_duration_on_stack = true,
	max_stacks = TOUGHNESS_REDUCTION_MAX_STACKS,
	stat_buffs = {
		[buff_stat_buffs.toughness_regen_rate_multiplier] = 0.9,
		[buff_stat_buffs.toughness_replenish_multiplier] = 0.9,
	},
	update_func = function (template_data, template_context, dt, t)
		local buff_name = template_context.template.name
		local unit = template_context.unit
		local buff_extension = ScriptUnit.extension(unit, "buff_system")
		local current_stacks = buff_extension:current_stacks(buff_name)
		local is_at_max_stacks = current_stacks >= template_context.template.max_stacks

		if is_at_max_stacks and not template_data.added_full_stop then
			buff_extension:add_externally_controlled_buff("spillway_wizard_toughness_reduction_full_stop", t)

			template_data.added_full_stop = true
		elseif not is_at_max_stacks then
			template_data.added_full_stop = false
		end
	end,
}
templates.spillway_wizard_toughness_reduction_full_stop = {
	class_name = "buff",
	is_negative = true,
	predicted = false,
	keywords = {
		buff_keywords.prevent_toughness_replenish,
	},
	conditional_exit_func = function (template_data, template_context)
		local buff_extension = template_context.buff_extension
		local num_stacks = buff_extension:current_stacks(TOUGHNESS_REDUCTION_BUFF)

		return num_stacks < TOUGHNESS_REDUCTION_MAX_STACKS
	end,
}
templates.renegade_plasma_gunner_toughness_reduction = {
	class_name = "buff",
	duration = 5,
	hud_icon = "content/ui/textures/icons/buffs/hud/states_plasma_reduced_toughness",
	is_negative = true,
	max_stacks = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	stat_buffs = {
		[buff_stat_buffs.toughness_regen_rate_multiplier] = _multiplier_step(0.5),
		[buff_stat_buffs.toughness_replenish_multiplier] = _multiplier_step(0.5),
	},
}
templates.cultist_flamer_liquid_immunity = {
	class_name = "buff",
	predicted = false,
	unique_buff_id = "cultist_flamer_liquid_immunity",
	unique_buff_priority = 1,
	keywords = {
		buff_keywords.cultist_flamer_liquid_immunity,
	},
}
templates.renegade_flamer_hit_by_flame = {
	class_name = "interval_buff",
	duration = 1,
	interval = 0.5,
	max_stacks = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	keywords = {
		buff_keywords.burning,
	},
	interval_func = function (template_data, template_context)
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local damage_template = DamageProfileTemplates.grenadier_liquid_fire_burning
			local power_level_table = MinionDifficultySettings.power_level.renegade_flamer_on_hit_fire
			local power_level = Managers.state.difficulty:get_table_entry_by_challenge(power_level_table)
			local optional_owner_unit = template_context.is_server and template_context.owner_unit or nil

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", "burning", "attacking_unit", optional_owner_unit)
		end
	end,
	minion_effects = minion_burning_buff_effects.fire,
}
templates.renegade_flamer_liquid_immunity = {
	class_name = "buff",
	predicted = false,
	unique_buff_id = "renegade_flamer_liquid_immunity",
	unique_buff_priority = 1,
	keywords = {
		buff_keywords.renegade_flamer_liquid_immunity,
	},
}
templates.renegade_grenadier_liquid_immunity = {
	class_name = "buff",
	predicted = false,
	unique_buff_id = "renegade_grenadier_liquid_immunity",
	unique_buff_priority = 1,
	keywords = {
		buff_keywords.renegade_grenadier_liquid_immunity,
	},
}
templates.beast_of_nurgle_liquid_immunity = {
	class_name = "buff",
	predicted = false,
	unique_buff_id = "beast_of_nurgle_liquid_immunity",
	unique_buff_priority = 1,
	keywords = {
		buff_keywords.beast_of_nurgle_liquid_immunity,
	},
}

local RELATION = "enemy"
local DAEMONHOST_CORRUPTION_AURA_RESULTS = {}
local CORRUPTION_AURA_DAMAGE_TYPE = "corruption"
local CORRUPTION_AURA_RADIUS = 7
local CORRUPTION_AURA_PERMANENT_PERCENT = {
	0.2,
	0.25,
	0.45,
	0.45,
	0.45,
}

templates.daemonhost_corruption_aura = {
	class_name = "interval_buff",
	interval = 1,
	max_stacks = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	duration = math.huge,
	interval_func = function (template_data, template_context)
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local side_system = Managers.state.extension:system("side_system")
			local side = side_system.side_by_unit[unit]
			local target_side_names = side:relation_side_names(RELATION)

			table.clear(DAEMONHOST_CORRUPTION_AURA_RESULTS)

			local broadphase_system = Managers.state.extension:system("broadphase_system")
			local broadphase = broadphase_system.broadphase
			local position = POSITION_LOOKUP[unit]
			local num_results = broadphase.query(broadphase, position, CORRUPTION_AURA_RADIUS, DAEMONHOST_CORRUPTION_AURA_RESULTS, target_side_names, PLAYER_BREED_TYPE)
			local damage_profile = DamageProfileTemplates.daemonhost_corruption_aura
			local power_level_table = MinionDifficultySettings.power_level.daemonhost_corruption_aura
			local power_level = Managers.state.difficulty:get_table_entry_by_challenge(power_level_table)

			for i = 1, num_results do
				local nearby_enemy = DAEMONHOST_CORRUPTION_AURA_RESULTS[i]

				if HEALTH_ALIVE[nearby_enemy] then
					local hit_unit_data_extension = ScriptUnit.extension(nearby_enemy, "unit_data_system")
					local disabled_character_state_component = hit_unit_data_extension:read_component("disabled_character_state")
					local is_warp_grabbed = PlayerUnitStatus.is_warp_grabbed(disabled_character_state_component)

					if not is_warp_grabbed then
						local health_extension = ScriptUnit.extension(nearby_enemy, "health_system")
						local permanent_damage_taken_percent = health_extension:permanent_damage_taken_percent()
						local allowed_permanent_percent = Managers.state.difficulty:get_table_entry_by_challenge(CORRUPTION_AURA_PERMANENT_PERCENT)

						if permanent_damage_taken_percent < allowed_permanent_percent then
							local attack_direction = Vector3.normalize(POSITION_LOOKUP[nearby_enemy] - position)

							Attack.execute(nearby_enemy, damage_profile, "power_level", power_level, "attacking_unit", unit, "attack_direction", attack_direction, "hit_zone_name", "torso", "damage_type", CORRUPTION_AURA_DAMAGE_TYPE)
						end
					end
				end
			end
		end
	end,
}
templates.chaos_beast_of_nurgle_hit_by_vomit = {
	class_name = "buff",
	duration = 10,
	hud_icon = "content/ui/textures/icons/buffs/hud/states_nurgle_vomit_buff_hud",
	hud_priority = 1,
	is_negative = true,
	max_stacks = 3,
	predicted = false,
	refresh_duration_on_stack = true,
	keywords = {
		buff_keywords.beast_of_nurgle_vomit,
	},
	forbidden_keywords = {
		buff_keywords.beast_of_nurgle_liquid_immunity,
	},
	stat_buffs = {
		[buff_stat_buffs.movement_speed] = -0.15000000000000002,
		[buff_stat_buffs.dodge_speed_multiplier] = 0.9,
	},
	player_effects = {
		looping_wwise_start_event = "wwise/events/player/play_player_vomit_enter",
		looping_wwise_stop_event = "wwise/events/player/play_player_vomit_exit",
		on_screen_effect = "content/fx/particles/screenspace/screen_bon_vomit_loop",
		stop_type = "stop",
		wwise_state = {
			group = "swamped",
			off_state = "none",
			on_state = "on",
		},
	},
}
templates.poxwalker_spewer_puked_on = {
	class_name = "buff",
	duration = 10,
	hud_icon = "content/ui/textures/icons/buffs/hud/states_nurgle_vomit_buff_hud",
	hud_priority = 1,
	is_negative = true,
	max_stacks = 3,
	predicted = false,
	refresh_duration_on_stack = true,
	keywords = {
		buff_keywords.puked_on,
	},
	stat_buffs = {
		[buff_stat_buffs.movement_speed] = -0.15000000000000002,
		[buff_stat_buffs.dodge_speed_multiplier] = 0.9,
	},
	start_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		local pukee_unit = template_context.unit

		if not ALIVE[pukee_unit] then
			return
		end

		local mutator_manager = Managers.state.mutator
		local spewer_mutator = mutator_manager and mutator_manager:mutator("mutator_havoc_poxwalker_spewer")

		if spewer_mutator and spewer_mutator.report_puke then
			local spewer_unit = template_context.owner_unit
			local t = FixedFrame.get_latest_fixed_time()

			spewer_mutator:report_puke(pukee_unit, spewer_unit, t)
		end

		local world = template_context.world
		local vfx_name = "content/fx/particles/enemies/poxwalker_spewer/chaos_poxwalker_spewer_vomit_debuff_smoke"
		local effect_id = World.create_particles(world, vfx_name, POSITION_LOOKUP[pukee_unit], nil, nil, template_context.particle_group)

		template_data.vfx_id = effect_id

		local node_name = "j_spine"
		local from_node = Unit.has_node(pukee_unit, node_name) and Unit.node(pukee_unit, node_name) or 1

		World.link_particles(world, effect_id, pukee_unit, from_node, Matrix4x4.identity(), "stop")
	end,
	stop_func = function (template_data, template_context)
		local vfx_id = template_data.vfx_id

		if vfx_id then
			World.stop_spawning_particles(template_context.world, vfx_id)

			vfx_id = nil
		end
	end,
	player_effects = {
		looping_wwise_start_event = "wwise/events/player/play_player_vomit_enter",
		looping_wwise_stop_event = "wwise/events/player/play_player_vomit_exit",
		on_screen_effect = "content/fx/particles/screenspace/screen_bon_vomit_loop",
		stop_type = "stop",
		on_add_wwise_event = ChaosPoxwalkerSpewerSettings.sfx.puked_on_stinger_event,
		wwise_state = {
			group = "swamped",
			off_state = "none",
			on_state = "on",
		},
	},
}
templates.poxwalker_spewer_hunted = {
	buff_id = "poxwalker_spewer_hunted",
	class_name = "buff",
	duration = 15,
	predicted = false,
	unique_buff_id = "poxwalker_spewer_hunted",
	start_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		local hunted_unit = template_context.owner_unit

		template_data.hunted_buff_extension = ScriptUnit.has_extension(hunted_unit, "buff_system")

		local unit = template_context.unit
		local blackboard = BLACKBOARDS[unit]

		if blackboard and blackboard.perception.target_unit ~= hunted_unit then
			Managers.state.extension:system("perception_system"):register_prioritized_unit_update(unit)
		end
	end,
	conditional_stack_exit_func = function (template_data, template_context)
		if not template_context.is_server then
			return false
		end

		if not HEALTH_ALIVE[template_context.owner_unit] then
			return true
		end

		local hunted_buff_extension = template_data.hunted_buff_extension

		if not hunted_buff_extension then
			return false
		end

		return hunted_buff_extension:has_keyword(buff_keywords.invisible) or hunted_buff_extension:has_keyword(buff_keywords.unperceivable)
	end,
}
templates.chaos_beast_of_nurgle_being_eaten = {
	class_name = "interval_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/states_nurgle_eaten_buff_hud",
	hud_priority = 1,
	interval = 1,
	is_negative = true,
	max_stacks = 1,
	predicted = false,
	keywords = {
		buff_keywords.beast_of_nurgle_vomit,
		buff_keywords.beast_of_nurgle_liquid_immunity,
	},
	damage_template = DamageProfileTemplates.beast_of_nurgle_slime_liquid,
	damage_type = damage_types.minion_vomit,
	start_func = function (template_data, template_context)
		local t = Managers.time:time("gameplay")

		template_data.start_t = t
	end,
	interval_func = function (template_data, template_context)
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local t = Managers.time:time("gameplay")
			local scale_duration = 30
			local duration_scale = math.abs(template_data.start_t - t) / scale_duration
			local max_scale = 2
			local scale_amount = math.min(duration_scale * max_scale, max_scale)
			local health_extension = ScriptUnit.extension(unit, "health_system")
			local max_health = health_extension:max_health()
			local optional_owner_unit = template_context.is_server and template_context.owner_unit or nil
			local damage_template = DamageProfileTemplates.beast_of_nurgle_slime_liquid
			local power_level_table = MinionDifficultySettings.power_level.chaos_beast_of_nurgle_being_eaten
			local power_level = Managers.state.difficulty:get_table_entry_by_challenge(power_level_table) * max_health * (1 + scale_amount)

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", "burning", "attacking_unit", optional_owner_unit)
		end
	end,
	player_effects = {
		looping_wwise_start_event = "wwise/events/minions/play_beast_of_nurgle_stomach_loop",
		looping_wwise_stop_event = "wwise/events/minions/stop_beast_of_nurgle_stomach_loop",
		on_screen_effect = "content/fx/particles/screenspace/screen_bon_vomit_hit",
	},
}

local RENEAGDE_FLAMER_VFX_STAGES = {
	first_stage = {
		{
			node_name = "ap_5h",
			vfx = {
				orphaned_policy = "destroy",
				particle_effect = "content/fx/particles/enemies/renegade_flamer/renegade_flamer_fuse_loop",
				stop_type = "stop",
			},
		},
	},
	second_stage = {
		{
			node_name = "ap_4h",
			vfx = {
				orphaned_policy = "destroy",
				particle_effect = "content/fx/particles/enemies/renegade_flamer/renegade_flamer_fuse_loop",
				stop_type = "stop",
			},
		},
	},
	third_stage = {
		{
			node_name = "ap_5h",
			vfx = {
				orphaned_policy = "destroy",
				particle_effect = "content/fx/particles/enemies/renegade_flamer/renegade_flamer_backpack_ignited",
				stop_type = "stop",
			},
		},
		{
			node_name = "ap_5h",
			sfx = {
				looping_wwise_start_event = "wwise/events/weapon/play_flamer_explosion_fuse_flame",
				looping_wwise_stop_event = "wwise/events/weapon/stop_flamer_explosion_fuse_flame",
			},
		},
	},
}
local CULTIST_FLAMER_VFX_STAGES = {
	first_stage = {
		{
			node_name = "ap_5h",
			vfx = {
				orphaned_policy = "destroy",
				particle_effect = "content/fx/particles/enemies/cultist_flamer/cultist_flamer_fuse_loop",
				stop_type = "stop",
			},
		},
	},
	second_stage = {
		{
			node_name = "ap_4h",
			vfx = {
				orphaned_policy = "destroy",
				particle_effect = "content/fx/particles/enemies/cultist_flamer/cultist_flamer_fuse_loop",
				stop_type = "stop",
			},
		},
	},
	third_stage = {
		{
			node_name = "ap_5h",
			vfx = {
				orphaned_policy = "destroy",
				particle_effect = "content/fx/particles/enemies/cultist_flamer/cultist_flamer_backpack_ignited",
				stop_type = "stop",
			},
		},
		{
			node_name = "ap_5h",
			sfx = {
				looping_wwise_start_event = "wwise/events/weapon/play_flamer_explosion_fuse_flame",
				looping_wwise_stop_event = "wwise/events/weapon/stop_flamer_explosion_fuse_flame",
			},
		},
	},
}
local FLINCH_ANIMS = {
	{
		duration = 0.8,
		name = "suppressed_loop_01",
	},
	{
		duration = 0.8,
		name = "suppressed_loop_02",
	},
	{
		duration = 0.8,
		name = "suppressed_loop_03",
	},
}
local HEALTH_STEPS = {
	{
		health_step = 1,
		health_threshold = 0.95,
	},
	{
		health_step = 2,
		health_threshold = 0.9,
	},
	{
		health_step = 3,
		health_threshold = 0.75,
	},
	{
		health_step = 4,
		health_threshold = 0.5,
	},
}

local function _flamer_explode(unit, template_context)
	local damage_template = DamageProfileTemplates.flamer_implosion
	local optional_owner_unit = template_context.is_server and template_context.owner_unit or nil

	Attack.execute(unit, damage_template, "power_level", 400, "damage_type", "burning", "attacking_unit", optional_owner_unit)
end

local function _play_flinch_anim(data, context)
	local unit = context.unit
	local flinch_anim
	local random_anim_event = math.random(1, #FLINCH_ANIMS)

	flinch_anim = FLINCH_ANIMS[random_anim_event].name

	if Unit.has_animation_event(unit, flinch_anim) then
		local animation_extension = ScriptUnit.extension(unit, "animation_system")

		animation_extension:anim_event(flinch_anim)
	end

	return FLINCH_ANIMS[random_anim_event].duration
end

templates.flamer_backpack_counter = {
	class_name = "proc_buff",
	predicted = false,
	proc_events = {
		[proc_events.on_minion_damage_taken] = 1,
	},
	start_func = function (template_data, template_context)
		template_data.blackboard = BLACKBOARDS[template_context.unit]
		template_data.current_step = 1

		local breed_name = template_context.breed.name

		template_data.buff_name = breed_name .. "_backpack_damaged"
	end,
	proc_func = function (params, template_data, template_context)
		if not template_context.is_server then
			return
		end

		local unit = template_context.unit

		if not HEALTH_ALIVE[unit] then
			return
		end

		if params.hit_zone_name_or_nil == "backpack" and params.attack_type ~= "melee" then
			local t = FixedFrame.get_latest_fixed_time()
			local buff_extension = ScriptUnit.extension(unit, "buff_system")
			local health_extension = ScriptUnit.extension(template_context.unit, "health_system")
			local buff_name = template_data.buff_name
			local current_health_percent = health_extension:current_health_percent()
			local health_step_value = 0

			for i = 1, #HEALTH_STEPS do
				local health_step_data = HEALTH_STEPS[i]

				if current_health_percent <= health_step_data.health_threshold then
					health_step_value = health_step_data.health_step
				else
					break
				end
			end

			local current_stacks_or_nil = buff_extension:current_stacks(buff_name)
			local times_to_apply_stack = health_step_value - current_stacks_or_nil

			for i = 1, times_to_apply_stack do
				local statistics_component = Blackboard.write_component(template_data.blackboard, "statistics")

				statistics_component.flamer_backpack_impacts = statistics_component.flamer_backpack_impacts + 1

				buff_extension:add_internally_controlled_buff(buff_name, t)
				buff_extension:_update_stat_buffs_and_keywords(t)
			end
		end
	end,
}
templates.renegade_flamer_backpack_damaged = {
	class_name = "buff",
	max_stacks = 4,
	predicted = false,
	conditional_exit_func = function (template_data, template_context)
		return not HEALTH_ALIVE[template_context.unit]
	end,
	start_func = function (template_data, template_context)
		template_data.is_triggered = false
		template_data.fuse_timer = nil
		template_data.duration = 1
		template_data.blackboard = BLACKBOARDS[template_context.unit]
	end,
	update_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		local unit = template_context.unit

		if not HEALTH_ALIVE[unit] then
			return
		end

		local t = FixedFrame.get_latest_fixed_time()
		local buff_extension = ScriptUnit.extension(unit, "buff_system")
		local buff_name = template_context.template.name
		local current_stacks = buff_extension:current_stacks(buff_name)

		if current_stacks >= 4 then
			if not template_data.is_triggered then
				template_data.fuse_timer = t + 5
				template_data.is_triggered = true
			end

			if t >= template_data.fuse_timer and HEALTH_ALIVE[unit] then
				_flamer_explode(unit, template_context)
			end

			local blackboard = template_data.blackboard
			local disable_component = blackboard and blackboard.disable

			if disable_component and disable_component.is_disabled then
				return
			end

			if t >= template_data.duration then
				template_data.duration = _play_flinch_anim(template_data, template_context)
				template_data.duration = template_data.duration + t
			end
		end
	end,
	minion_effects = {
		stack_node_effects = {
			[2] = RENEAGDE_FLAMER_VFX_STAGES.first_stage,
			[3] = RENEAGDE_FLAMER_VFX_STAGES.second_stage,
			[4] = RENEAGDE_FLAMER_VFX_STAGES.third_stage,
		},
		node_effects = {
			{
				node_name = "ap_3h",
				sfx = {
					looping_wwise_start_event = "wwise/events/weapon/play_flamer_explosion_fuse",
					looping_wwise_stop_event = "wwise/events/weapon/stop_flamer_explosion_fuse",
				},
			},
			{
				node_name = "ap_3h",
				vfx = {
					orphaned_policy = "destroy",
					particle_effect = "content/fx/particles/enemies/renegade_flamer/renegade_flamer_fuse_loop",
					stop_type = "stop",
				},
			},
		},
	},
}
templates.hit_by_sand_vortex = {
	class_name = "interval_buff",
	duration = 1,
	interval = 2,
	max_stacks = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	keywords = {
		buff_keywords.burning,
	},
	interval_func = function (template_data, template_context)
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local damage_template = DamageProfileTemplates.horde_flame_impact
			local power_level_table = MinionDifficultySettings.power_level.chaos_engulfed_enemy_fire_attack
			local power_level = Managers.state.difficulty:get_table_entry_by_challenge(power_level_table)
			local optional_owner_unit = template_context.is_server and template_context.owner_unit or nil

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", "burning", "attacking_unit", optional_owner_unit)
		end
	end,
	minion_effects = minion_burning_buff_effects.chemfire,
}

local FLIES_BASE_DURATION = 5
local FLIES_SFX = "wwise/events/player/play_player_get_hit_warp"
local FLIES_SFX_NODE = "j_head"

templates.spillway_wizard_warp_lightning = {
	class_name = "buff",
	duration = 5,
	hud_icon = "content/ui/textures/icons/buffs/hud/states_grace_time_hud",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = true,
	refresh_duration_on_stack = true,
	stat_buffs = {
		[buff_stat_buffs.movement_speed] = -0.25,
	},
	keywords = {
		buff_keywords.nurgle_flies,
	},
	player_effects = {
		on_screen_effect = "content/fx/particles/screenspace/screen_player_electrified",
		stop_type = "destroy",
		wwise_state = {
			group = "swamped",
			off_state = "none",
			on_state = "on",
		},
	},
	start_func = function (template_data, template_context)
		local unit = template_context.unit

		if template_context.is_server then
			local buff_ext = ScriptUnit.has_extension(unit, "buff_system")
			local t = FixedFrame.get_latest_fixed_time()

			buff_ext:add_internally_controlled_buff("spillway_wizard_toughness_reduction_stacking", t)

			local _, buff_index = buff_ext:add_externally_controlled_buff("spillway_wizard_warp_lightning_dot", t)

			template_data.start_t = t
			template_data.duration = FLIES_BASE_DURATION
			template_data.buff_index = buff_index
			template_data.buff_ext = buff_ext
		end

		if not DEDICATED_SERVER then
			local wwise_world = template_context.wwise_world
			local node = Unit.node(unit, FLIES_SFX_NODE)
			local source_id = WwiseWorld.make_auto_source(wwise_world, unit, node)

			template_data.wwise_source_id = source_id

			WwiseWorld.trigger_resource_event(wwise_world, FLIES_SFX, source_id)
		end
	end,
	conditional_exit_func = function (template_data, template_context)
		local t = FixedFrame.get_latest_fixed_time()

		if template_context.is_server and t > template_data.start_t + template_data.duration then
			return true
		end

		return false
	end,
	stop_func = function (template_data, template_context, extension_destroyed)
		if template_data.buff_ext and template_context.is_server then
			template_data.buff_ext:mark_buff_finished(template_data.buff_index)
		end
	end,
}
templates.spillway_wizard_warp_lightning_dot = {
	class_name = "interval_buff",
	interval = 0.35,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	ragdoll_push_force = {
		50,
		150,
	},
	start_func = function (template_data, template_context)
		local t = FixedFrame.get_latest_fixed_time()

		template_data.start_t = t
		template_data.duration = FLIES_BASE_DURATION
	end,
	interval_func = function (template_data, template_context, template)
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local damage_template = DamageProfileTemplates.toxin_variant_3
			local power_level = 10
			local owner_unit = template_context.is_server and template_context.owner_unit

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.toxin, "attacking_unit", owner_unit, "attack_type", attack_types.buff)
		end
	end,
}
templates.cultist_flamer_backpack_damaged = table.clone(templates.renegade_flamer_backpack_damaged)
templates.cultist_flamer_backpack_damaged.minion_effects.stack_node_effects = {
	[2] = CULTIST_FLAMER_VFX_STAGES.first_stage,
	[3] = CULTIST_FLAMER_VFX_STAGES.second_stage,
	[4] = CULTIST_FLAMER_VFX_STAGES.third_stage,
}
templates.cultist_flamer_backpack_damaged.minion_effects.node_effects[2].vfx.particle_effect = "content/fx/particles/enemies/cultist_flamer/cultist_flamer_fuse_loop"

return templates
