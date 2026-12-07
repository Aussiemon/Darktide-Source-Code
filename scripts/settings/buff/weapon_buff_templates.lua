-- chunkname: @scripts/settings/buff/weapon_buff_templates.lua

local AilmentSettings = require("scripts/settings/ailments/ailment_settings")
local Attack = require("scripts/utilities/attack/attack")
local AttackSettings = require("scripts/settings/damage/attack_settings")
local Blackboard = require("scripts/extension_systems/blackboard/utilities/blackboard")
local Breed = require("scripts/utilities/breed")
local Breeds = require("scripts/settings/breed/breeds")
local BuffSettings = require("scripts/settings/buff/buff_settings")
local BuffUtils = require("scripts/settings/buff/buff_utils")
local BurningSettings = require("scripts/settings/burning/burning_settings")
local ChainLightning = require("scripts/utilities/action/chain_lightning")
local CheckProcFunctions = require("scripts/settings/buff/helper_functions/check_proc_functions")
local ConditionalFunctions = require("scripts/settings/buff/helper_functions/conditional_functions")
local DamageProfileTemplates = require("scripts/settings/damage/damage_profile_templates")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local FixedFrame = require("scripts/utilities/fixed_frame")
local HitMass = require("scripts/utilities/attack/hit_mass")
local MinionState = require("scripts/utilities/minion_state")
local PlayerUnitStatus = require("scripts/utilities/attack/player_unit_status")
local PowerLevelSettings = require("scripts/settings/damage/power_level_settings")
local SpecialRulesSettings = require("scripts/settings/ability/special_rules_settings")
local TalentSettings = require("scripts/settings/talent/talent_settings")
local Explosion = require("scripts/utilities/attack/explosion")
local ExplosionTemplates = require("scripts/settings/damage/explosion_templates")
local WeaponTemplates = require("scripts/settings/equipment/weapon_templates/weapon_templates")
local ailment_effects = AilmentSettings.effects
local buff_keywords = BuffSettings.keywords
local buff_proc_events = BuffSettings.proc_events
local buff_stat_buffs = BuffSettings.stat_buffs
local buff_targets = BuffSettings.targets
local group_keywords = BuffSettings.group_keywords
local minion_effects_priorities = BuffSettings.minion_effects_priorities
local damage_efficiencies = AttackSettings.damage_efficiencies
local damage_types = DamageSettings.damage_types
local heal_types = DamageSettings.heal_types
local minion_burning_buff_effects = BurningSettings.buff_effects.minions
local special_rules = SpecialRulesSettings.special_rules
local stagger_results = AttackSettings.stagger_results
local attack_types = AttackSettings.attack_types
local CHAIN_LIGHTNING_POWER_LEVEL = 500
local DEFAULT_POWER_LEVEL = PowerLevelSettings.default_power_level
local PI = math.pi
local PI_2 = PI * 2
local psyker_talent_settings = TalentSettings.psyker_2
local cryptic_talent_settings = TalentSettings.cryptic
local dauntless_talent_settings = TalentSettings.dauntless
local templates = {}

table.make_unique(templates)

templates.melting = {
	buff_id = "melting",
	class_name = "buff",
	duration = 2,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = false,
	keep_on_death = function (template, template_data, template_context, t, dt)
		return true
	end,
	minion_effects = minion_burning_buff_effects.melting,
}
templates.flamer_assault = {
	buff_id = "flamer_assault",
	class_name = "interval_buff",
	duration = 4,
	interval = 0.5,
	interval_stack_removal = true,
	max_stacks = 31,
	max_stacks_cap = 31,
	predicted = false,
	refresh_duration_on_stack = true,
	keywords = {
		buff_keywords.burning,
	},
	conditional_infinite_duration_func = function (template, template_data, template_context, t, dt)
		return template_context.buff_extension and template_context.buff_extension:has_keyword(buff_keywords.infinite_flamer_assault_debuff) or false
	end,
	interval_func = function (template_data, template_context, template)
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local damage_template = DamageProfileTemplates.burning
			local stack_multiplier = template_context.stack_count / template.max_stacks
			local smoothstep_multiplier = stack_multiplier * stack_multiplier * (3 - 2 * stack_multiplier)
			local power_level = smoothstep_multiplier * 500
			local owner_unit = template_context.is_server and template_context.owner_unit
			local source_item = template_context.is_server and template_context.source_item

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.burning, "attacking_unit", owner_unit, "item", source_item, "attack_type", attack_types.buff)
		end
	end,
	minion_effects = minion_burning_buff_effects.fire,
}

local function warpfire_added_proc_func(template_data, template_context)
	local owner_unit = template_context.owner_unit

	if owner_unit then
		local buff_extension = ScriptUnit.has_extension(owner_unit, "buff_system")

		if buff_extension then
			local param_table = buff_extension:request_proc_event_param_table()

			if param_table then
				param_table.buffed_unit = template_context.unit
				param_table.buffer_unit = owner_unit

				buff_extension:add_proc_event(buff_proc_events.on_warp_fire_applied, param_table)
			end
		end
	end
end

local _warpfire_broadphase_results = {}

templates.warp_fire = {
	buff_id = "warp_fire",
	class_name = "interval_buff",
	duration = 8,
	interval = 0.75,
	interval_stack_removal = true,
	max_stacks = 31,
	max_stacks_cap = 31,
	predicted = false,
	refresh_duration_on_stack = true,
	keywords = {
		buff_keywords.burning,
		buff_keywords.warpfire_burning,
	},
	interval_func = function (template_data, template_context, template)
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local damage_template = DamageProfileTemplates.warpfire
			local stack_multiplier = template_context.stack_count / template.max_stacks
			local smoothstep_multiplier = stack_multiplier * stack_multiplier * (3 - 2 * stack_multiplier)
			local power_level = smoothstep_multiplier * 500
			local owner_unit = template_context.is_server and template_context.owner_unit
			local source_item = template_context.is_server and template_context.source_item

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.warpfire, "attack_type", attack_types.buff, "attacking_unit", owner_unit, "item", source_item)
		end
	end,
	on_remove_stack_func = function (template_data, template_context, change, new_stack_count)
		local unit = template_context.unit

		if not HEALTH_ALIVE[unit] and not template_data.stacks_on_death then
			template_data.stacks_on_death = math.min(new_stack_count + change, psyker_talent_settings.offensive_2_2.stacks_to_share)
		end
	end,
	start_func = function (template_data, template_context)
		template_data.previous_stacks = 0
	end,
	update_func = function (template_data, template_context)
		if template_data.previous_stacks < template_context.stack_count then
			template_data.should_proc = true
			template_data.previous_stacks = template_context.stack_count
		end

		if template_data.should_proc then
			warpfire_added_proc_func(template_data, template_context)

			template_data.should_proc = false
		end
	end,
	stop_func = function (template_data, template_context)
		local stacks_to_share = template_data.stacks_on_death

		if stacks_to_share then
			local owner_unit = template_context.owner_unit
			local talent_extension = ScriptUnit.has_extension(owner_unit, "talent_system")

			if talent_extension then
				local spread_warpfire_on_kill = special_rules.psyker_spread_warpfire_on_kill
				local has_special_rule = talent_extension:has_special_rule(spread_warpfire_on_kill)

				if has_special_rule then
					local broadphase_system = Managers.state.extension:system("broadphase_system")
					local broadphase = broadphase_system.broadphase
					local side_system = Managers.state.extension:system("side_system")
					local side = side_system.side_by_unit[owner_unit]
					local enemy_side_names = side:relation_side_names("enemy")
					local victim_unit = template_context.unit
					local position = Unit.world_position(victim_unit, 1)
					local distance = 5
					local num_results = broadphase.query(broadphase, position, distance, _warpfire_broadphase_results, enemy_side_names)

					if num_results > 0 then
						local i = 1
						local num_invalid_targets = 0

						while stacks_to_share > 0 do
							local target_unit = _warpfire_broadphase_results[i]
							local valid_target = false

							if HEALTH_ALIVE[target_unit] then
								local enemy_unit_data_extension = ScriptUnit.has_extension(target_unit, "unit_data_system")
								local enemy_breed = enemy_unit_data_extension and enemy_unit_data_extension:breed()
								local is_witch = enemy_breed and enemy_breed.tags.witch
								local is_untargetable = enemy_breed and enemy_breed.is_untargetable

								if not is_witch and not is_untargetable then
									valid_target = true
								elseif not is_untargetable then
									local blackboard = BLACKBOARDS[target_unit]

									if blackboard then
										local perception_component = blackboard.perception

										if perception_component.aggro_state == "aggroed" then
											valid_target = true
										end
									end
								end

								if valid_target then
									local buff_extension = ScriptUnit.has_extension(target_unit, "buff_system")

									if buff_extension then
										if buff_extension:current_stacks("warp_fire") < template_data.stacks_on_death then
											local t = FixedFrame.get_latest_fixed_time()

											buff_extension:add_internally_controlled_buff("warp_fire", t, "owner_unit", owner_unit)

											stacks_to_share = stacks_to_share - 1
										else
											valid_target = false
										end
									end
								end
							end

							if not valid_target then
								num_invalid_targets = num_invalid_targets + 1

								if num_results <= num_invalid_targets then
									break
								end
							end

							i = i == num_results and 1 or i + 1
						end
					end
				end
			end
		end
	end,
	minion_effects = minion_burning_buff_effects.warpfire,
}
templates.bleed = {
	class_name = "interval_buff",
	duration = 1.5,
	interval = 0.5,
	interval_stack_removal = true,
	max_stacks = 16,
	max_stacks_cap = 16,
	predicted = false,
	refresh_duration_on_stack = true,
	keywords = {
		buff_keywords.bleeding,
	},
	interval_func = function (template_data, template_context, template)
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local damage_template = DamageProfileTemplates.bleeding
			local stack_multiplier = template_context.stack_count / template.max_stacks
			local smoothstep_multiplier = stack_multiplier * stack_multiplier * (3 - 2 * stack_multiplier)
			local power_level = smoothstep_multiplier * 500
			local source_item = template_context.is_server and template_context.source_item
			local owner_unit = template_context.is_server and template_context.owner_unit or template_context.unit

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.bleeding, "attack_type", attack_types.buff, "attacking_unit", owner_unit, "item", source_item)
		end
	end,
	minion_effects = {
		node_effects = {
			{
				node_name = "j_spine",
				vfx = {
					material_emission = true,
					orphaned_policy = "destroy",
					particle_effect = "content/fx/particles/enemies/buff_bleeding",
					stop_type = "stop",
				},
			},
		},
	},
}
templates.bleed_long = {
	class_name = "interval_buff",
	duration = 9.5,
	interval = 0.375,
	interval_stack_removal = true,
	max_stacks = 18,
	max_stacks_cap = 18,
	predicted = false,
	refresh_duration_on_stack = true,
	keywords = {
		buff_keywords.bleeding,
	},
	interval_func = function (template_data, template_context, template)
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local damage_template = DamageProfileTemplates.bleeding
			local stack_multiplier = template_context.stack_count / template.max_stacks
			local smoothstep_multiplier = stack_multiplier * stack_multiplier * (3 - 2 * stack_multiplier)
			local power_level = smoothstep_multiplier * 500
			local source_item = template_context.is_server and template_context.source_item
			local owner_unit = template_context.is_server and template_context.owner_unit or template_context.unit

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.bleeding, "attack_type", attack_types.buff, "attacking_unit", owner_unit, "item", source_item)
		end
	end,
	minion_effects = {
		node_effects = {
			{
				node_name = "j_spine",
				vfx = {
					material_emission = true,
					orphaned_policy = "destroy",
					particle_effect = "content/fx/particles/enemies/buff_bleeding",
					stop_type = "stop",
				},
			},
		},
	},
}
templates.increase_damage_taken = {
	class_name = "buff",
	duration = 5,
	max_stacks = 8,
	predicted = false,
	refresh_duration_on_stack = true,
	stat_buffs = {
		[buff_stat_buffs.damage_taken_modifier] = 0.1,
	},
}
templates.increase_impact_received_while_staggered = {
	class_name = "buff",
	duration = 5,
	max_stacks = 8,
	predicted = false,
	refresh_duration_on_stack = true,
	stat_buffs = {
		[buff_stat_buffs.impact_modifier] = 0.1,
	},
}
templates.increase_damage_received_while_staggered = {
	class_name = "buff",
	duration = 5,
	max_stacks = 8,
	predicted = false,
	refresh_duration_on_stack = true,
	conditional_stat_buffs = {
		[buff_stat_buffs.damage_vs_staggered] = 0.1,
	},
	conditional_stat_buffs_func = function (template_data, template_context)
		local unit = template_context.unit

		return MinionState.is_staggered(unit)
	end,
}
templates.increase_damage_received_while_electrocuted = {
	class_name = "buff",
	duration = 5,
	max_stacks = 8,
	predicted = false,
	refresh_duration_on_stack = true,
	conditional_stat_buffs = {
		[buff_stat_buffs.damage_vs_electrocuted] = 0.05,
	},
	conditional_stat_buffs_func = function (template_data, template_context)
		local unit = template_context.unit
		local buff_extension = ScriptUnit.has_extension(unit, "buff_system")

		return MinionState.is_electrocuted(buff_extension)
	end,
}
templates.rending_debuff = {
	class_name = "buff",
	duration = 5,
	max_stacks = 16,
	max_stacks_cap = 16,
	predicted = false,
	refresh_duration_on_stack = true,
	stat_buffs = {
		[buff_stat_buffs.rending_multiplier] = 0.025,
	},
}
templates.rending_debuff_medium = {
	class_name = "buff",
	duration = 5,
	max_stacks = 2,
	max_stacks_cap = 2,
	predicted = false,
	refresh_duration_on_stack = true,
	stat_buffs = {
		[buff_stat_buffs.rending_multiplier] = 0.1,
	},
}
templates.rending_burn_debuff = {
	class_name = "buff",
	duration = 5,
	max_stacks = 20,
	predicted = false,
	refresh_duration_on_stack = true,
	stat_buffs = {
		[buff_stat_buffs.rending_multiplier] = 0.01,
	},
}
templates.saw_rending_debuff = {
	class_name = "buff",
	duration = 5,
	max_stacks = 15,
	max_stacks_cap = 15,
	predicted = false,
	refresh_duration_on_stack = true,
	keywords = {
		buff_keywords.toxin,
	},
	stat_buffs = {
		[buff_stat_buffs.rending_multiplier] = 0.025,
	},
	minion_effects = minion_burning_buff_effects.broker_brittleness,
}
templates.shock_grenade_interval = {
	buff_id = "shock_grenade_shock",
	class_name = "interval_buff",
	duration = 8,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	start_interval_on_apply = true,
	start_with_frame_offset = true,
	keywords = {
		buff_keywords.electrocuted,
		buff_keywords.shock_grenade_shock,
	},
	interval = {
		0.3,
		0.8,
	},
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local unit_data = ScriptUnit.has_extension(unit, "unit_data_system")
		local breed = unit_data and unit_data:breed()
		local is_poxwalker_bomber = breed and breed.tags and breed.name == "chaos_poxwalker_bomber"

		template_data.is_poxwalker_bomber = is_poxwalker_bomber
	end,
	interval_func = function (template_data, template_context, template, dt, t)
		local is_server = template_context.is_server

		if not is_server then
			return
		end

		local unit = template_context.unit
		local is_staggered_poxwalker_bomber = template_data.is_poxwalker_bomber and MinionState.is_staggered(unit)

		if HEALTH_ALIVE[unit] and not is_staggered_poxwalker_bomber then
			local damage_template = DamageProfileTemplates.shock_grenade_stun_interval
			local owner_unit = template_context.owner_unit
			local power_level = DEFAULT_POWER_LEVEL
			local random_radians = math.random_range(0, PI_2)
			local attack_direction = Vector3(math.sin(random_radians), math.cos(random_radians), 0)

			attack_direction = Vector3.normalize(attack_direction)

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.electrocution, "attack_type", attack_types.buff, "attacking_unit", HEALTH_ALIVE[owner_unit] and owner_unit, "attack_direction", attack_direction)
		end
	end,
	minion_effects = {
		node_effects = {
			{
				node_name = "j_spine",
				vfx = {
					material_emission = false,
					orphaned_policy = "destroy",
					particle_effect = "content/fx/particles/enemies/buff_stummed",
					stop_type = "stop",
				},
			},
		},
	},
}
templates.shock_mine_interval = {
	class_name = "interval_buff",
	duration = 3,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	start_interval_on_apply = true,
	start_with_frame_offset = true,
	keywords = {
		buff_keywords.electrocuted_shock_mine,
	},
	interval = {
		0.3,
		0.8,
	},
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local unit_data = ScriptUnit.has_extension(unit, "unit_data_system")
		local breed = unit_data and unit_data:breed()
		local is_poxwalker_bomber = breed and breed.tags and breed.name == "chaos_poxwalker_bomber"

		template_data.is_poxwalker_bomber = is_poxwalker_bomber
		template_data.start_time = FixedFrame.get_latest_fixed_time()

		local owner_unit = template_context.owner_unit
		local owner_player = owner_unit and Managers.state.player_unit_spawn:owner(owner_unit)

		if owner_player and template_context.is_server then
			template_data.can_track_stat = true
			template_data.player_peer_id = owner_player:peer_id()
			template_data.player_local_id = owner_player:local_player_id()
		end
	end,
	interval_func = function (template_data, template_context, template, dt, t)
		local is_server = template_context.is_server

		if not is_server then
			return
		end

		local unit = template_context.unit
		local is_staggered_poxwalker_bomber = template_data.is_poxwalker_bomber and MinionState.is_staggered(unit)

		if HEALTH_ALIVE[unit] and not is_staggered_poxwalker_bomber then
			local damage_template = DamageProfileTemplates.shock_grenade_stun_interval
			local owner_unit = template_context.owner_unit
			local power_level = DEFAULT_POWER_LEVEL
			local random_radians = math.random_range(0, PI_2)
			local attack_direction = Vector3(math.sin(random_radians), math.cos(random_radians), 0)

			attack_direction = Vector3.normalize(attack_direction)

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.electrocution, "attack_type", attack_types.buff, "attacking_unit", HEALTH_ALIVE[owner_unit] and owner_unit, "attack_direction", attack_direction)
		end
	end,
	stop_func = function (template_data, template_context)
		if not template_context.is_server or not template_data.can_track_stat then
			return
		end

		local player_peer_id = template_data.player_peer_id
		local player_local_id = template_data.player_local_id
		local owner_player = Managers.player:player(player_peer_id, player_local_id)

		if not owner_player then
			return
		end

		local stop_time = FixedFrame.get_latest_fixed_time()
		local rounded_time_shocked = math.round(stop_time - template_data.start_time)

		Managers.stats:record_private("hook_adamant_time_enemy_electrocuted_by_shockmine", owner_player, rounded_time_shocked)
	end,
	minion_effects = {
		node_effects = {
			{
				node_name = "j_spine",
				vfx = {
					material_emission = false,
					orphaned_policy = "destroy",
					particle_effect = "content/fx/particles/enemies/buff_stummed",
					stop_type = "stop",
				},
			},
		},
	},
}
templates.ogryn_slabshield_shield_plant = {
	class_name = "buff",
	max_stacks = 1,
	predicted = false,
	conditional_stat_buffs = {
		[buff_stat_buffs.block_cost_multiplier] = 0.15,
	},
	start_func = function (template_data, template_context)
		local player_unit = template_context.unit
		local slot_name = template_context.item_slot_name
		local unit_data_extension = ScriptUnit.extension(player_unit, "unit_data_system")

		template_data.inventory_slot_component = unit_data_extension:read_component(slot_name)
	end,
	conditional_stat_buffs_func = function (template_data, template_context)
		return ConditionalFunctions.is_item_slot_wielded(template_data, template_context) and template_data.inventory_slot_component.special_active
	end,
}
templates.shockmaul_stun_interval = {
	class_name = "interval_buff",
	duration = 8,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	start_interval_on_apply = true,
	start_with_frame_offset = true,
	keywords = {
		buff_keywords.electrocuted,
	},
	interval = {
		0.3,
		0.8,
	},
	interval_func = function (template_data, template_context, template, dt, t)
		local is_server = template_context.is_server

		if not is_server then
			return
		end

		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local damage_template = DamageProfileTemplates.shockmaul_stun_interval_damage
			local owner_unit = template_context.owner_unit
			local power_level = DEFAULT_POWER_LEVEL
			local random_radians = math.random_range(0, PI_2)
			local attack_direction = Vector3(math.sin(random_radians), math.cos(random_radians), 0)

			attack_direction = Vector3.normalize(attack_direction)

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.electrocution, "attack_type", attack_types.buff, "attacking_unit", HEALTH_ALIVE[owner_unit] and owner_unit, "attack_direction", attack_direction)
		end
	end,
	minion_effects = {
		node_effects = {
			{
				node_name = "j_spine",
				vfx = {
					material_emission = false,
					orphaned_policy = "destroy",
					particle_effect = "content/fx/particles/enemies/buff_stummed",
					stop_type = "stop",
				},
			},
		},
	},
}
templates.power_maul_shock_hit = {
	class_name = "proc_buff",
	predicted = false,
	proc_events = {
		[buff_proc_events.on_hit] = 1,
	},
	conditional_proc_func = ConditionalFunctions.is_item_slot_wielded,
	check_proc_func = function (params, template_data, template_context)
		if not CheckProcFunctions.on_item_match(params, template_data, template_context) then
			return false
		end

		local damage_efficiency = params.damage_efficiency
		local stagger_result = params.stagger_result

		return stagger_result == stagger_results.stagger and damage_efficiency == damage_efficiencies.full
	end,
	proc_func = function (params, template_data, template_context, t)
		if template_context.is_server then
			local attacked_unit = params.attacked_unit
			local stick_to_buff_extension = ScriptUnit.has_extension(attacked_unit, "buff_system")

			if stick_to_buff_extension then
				stick_to_buff_extension:add_internally_controlled_buff("shock_effect", t, "owner_unit", template_context.owner_unit)
			end
		end
	end,
}
templates.power_maul_p2_special_hit_primer = {
	class_name = "proc_buff",
	predicted = false,
	proc_events = {
		[buff_proc_events.on_hit] = 1,
	},
	conditional_proc_func = ConditionalFunctions.is_item_slot_wielded,
	specific_check_proc_funcs = {
		[buff_proc_events.on_hit] = CheckProcFunctions.on_melee_hit,
	},
	start_func = function (template_data, template_context)
		local player_unit = template_context.unit
		local slot_name = template_context.item_slot_name
		local unit_data_extension = ScriptUnit.extension(player_unit, "unit_data_system")

		template_data.inventory_slot_component = unit_data_extension:read_component(slot_name)
	end,
	specific_proc_func = {
		[buff_proc_events.on_hit] = function (params, template_data, template_context)
			local inventory_slot_component = template_data and template_data.inventory_slot_component

			if not inventory_slot_component.special_active then
				return
			end

			if not template_context.is_server then
				return
			end

			local target_unit = params.attacked_unit

			if HEALTH_ALIVE[target_unit] then
				local buff_extension = ScriptUnit.has_extension(target_unit, "buff_system")

				if buff_extension then
					local target_is_electrocuted = MinionState.is_electrocuted(buff_extension, group_keywords.electrocuted)

					if target_is_electrocuted then
						local t = FixedFrame.get_latest_fixed_time()

						buff_extension:add_internally_controlled_buff("power_maul_p2_activated_stun_extra", t, "owner_unit", template_context.owner_unit)
					else
						local t = FixedFrame.get_latest_fixed_time()

						buff_extension:add_internally_controlled_buff("power_maul_p2_activated_stun_basic", t, "owner_unit", template_context.owner_unit)
					end
				end
			end
		end,
	},
}
templates.power_maul_p2_activated_stun_extra = {
	buff_id = "power_maul_p2_activated_stun_extra",
	class_name = "interval_buff",
	duration = 3.5,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	start_interval_on_apply = true,
	start_with_frame_offset = true,
	keywords = {
		buff_keywords.electrocuted,
	},
	interval = {
		0.3,
		0.8,
	},
	interval_func = function (template_data, template_context, template, dt, t)
		local is_server = template_context.is_server

		if not is_server then
			return
		end

		local unit = template_context.unit

		if ALIVE[unit] and HEALTH_ALIVE[unit] then
			local damage_template = DamageProfileTemplates.powermaul_p2_stun_interval
			local owner_unit = template_context.owner_unit
			local power_level = DEFAULT_POWER_LEVEL
			local random_radians = math.random_range(0, PI_2)
			local attack_direction = Vector3(math.sin(random_radians), math.cos(random_radians), 0)

			attack_direction = Vector3.normalize(attack_direction)

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.electrocution, "attack_type", attack_types.buff, "attacking_unit", HEALTH_ALIVE[owner_unit] and owner_unit, "attack_direction", attack_direction)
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
					looping_wwise_start_event = "wwise/events/weapon/play_psyker_chain_lightning_hit",
					looping_wwise_stop_event = "wwise/events/weapon/stop_psyker_chain_lightning_hit",
				},
			},
		},
	},
}
templates.power_maul_p2_activated_stun_basic = {
	buff_id = "power_maul_p2_activated_stun_basic",
	class_name = "interval_buff",
	duration = 0.1,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	start_interval_on_apply = true,
	start_with_frame_offset = true,
	interval = {
		0.3,
		0.8,
	},
	interval_func = function (template_data, template_context, template, dt, t)
		local is_server = template_context.is_server

		if not is_server then
			return
		end

		local unit = template_context.unit

		if ALIVE[unit] and HEALTH_ALIVE[unit] then
			local damage_template = DamageProfileTemplates.powermaul_p2_stun_interval_basic
			local owner_unit = template_context.owner_unit
			local power_level = DEFAULT_POWER_LEVEL
			local random_radians = math.random_range(0, PI_2)
			local attack_direction = Vector3(math.sin(random_radians), math.cos(random_radians), 0)

			attack_direction = Vector3.normalize(attack_direction)

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.electrocution, "attack_type", attack_types.buff, "attacking_unit", HEALTH_ALIVE[owner_unit] and owner_unit, "attack_direction", attack_direction)
		end
	end,
}
templates.power_maul_sticky_tick = table.clone(templates.shockmaul_stun_interval)
templates.power_maul_sticky_tick.duration = 0.7
templates.power_maul_sticky_tick.max_stacks = 5
templates.power_maul_sticky_tick.max_stacks_cap = 5
templates.power_maul_sticky_tick.duration_per_stack = true
templates.power_maul_sticky_tick.minion_effects = {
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
				looping_wwise_start_event = "wwise/events/weapon/play_psyker_chain_lightning_hit",
				looping_wwise_stop_event = "wwise/events/weapon/stop_psyker_chain_lightning_hit",
			},
		},
	},
}
templates.ogryn_pick_axe_weapon_special_debuff = {
	class_name = "proc_buff",
	predicted = false,
	proc_events = {
		[buff_proc_events.on_hit] = 1,
	},
	target_buff_data = {
		internal_buff_name = "increase_damage_taken",
		max_stacks = 1,
		num_stacks_on_proc = 1,
	},
	conditional_proc_func = ConditionalFunctions.is_item_slot_wielded,
	check_proc_func = CheckProcFunctions.all(CheckProcFunctions.on_item_match, CheckProcFunctions.on_melee_weapon_special_hit),
	start_func = BuffUtils.add_debuff_on_hit_start,
	proc_func = BuffUtils.add_debuff_on_hit_proc,
}
templates.combatsword_p2_weapon_special_debuff = {
	class_name = "proc_buff",
	predicted = false,
	proc_events = {
		[buff_proc_events.on_hit] = 1,
	},
	target_buff_data = {
		internal_buff_name = "rending_debuff_medium",
		max_stacks = 1,
		num_stacks_on_proc = 1,
	},
	conditional_proc_func = ConditionalFunctions.is_item_slot_wielded,
	check_proc_func = CheckProcFunctions.all(CheckProcFunctions.on_item_match, CheckProcFunctions.on_melee_weapon_special_hit),
	start_func = BuffUtils.add_debuff_on_hit_start,
	proc_func = BuffUtils.add_debuff_on_hit_proc,
}
templates.power_maul_stun = {
	buff_id = "power_maul_stun",
	class_name = "interval_buff",
	duration = 3,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	start_interval_on_apply = true,
	start_with_frame_offset = true,
	keywords = {
		buff_keywords.electrocuted,
	},
	interval = {
		0.3,
		0.8,
	},
	interval_func = function (template_data, template_context, template, dt, t)
		local is_server = template_context.is_server

		if not is_server then
			return
		end

		local unit = template_context.unit

		if ALIVE[unit] and HEALTH_ALIVE[unit] then
			local damage_template = DamageProfileTemplates.shock_grenade_stun_interval
			local owner_unit = template_context.owner_unit
			local power_level = DEFAULT_POWER_LEVEL
			local random_radians = math.random_range(0, PI_2)
			local attack_direction = Vector3(math.sin(random_radians), math.cos(random_radians), 0)

			attack_direction = Vector3.normalize(attack_direction)

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.electrocution, "attack_type", attack_types.buff, "attacking_unit", HEALTH_ALIVE[owner_unit] and owner_unit, "attack_direction", attack_direction)

			local buff_extension = template_context.buff_extension

			if buff_extension then
				buff_extension:add_internally_controlled_buff("shock_effect", t, "owner_unit", template_context.owner_unit)
			end
		end
	end,
}
templates.shotgun_special_stun = {
	class_name = "interval_buff",
	duration = 3,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	start_interval_on_apply = true,
	start_with_frame_offset = true,
	keywords = {
		buff_keywords.electrocuted,
	},
	interval = {
		0.3,
		0.8,
	},
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local unit_data = ScriptUnit.has_extension(unit, "unit_data_system")
		local breed = unit_data and unit_data:breed()
		local is_poxwalker_bomber = breed and breed.tags and breed.name == "chaos_poxwalker_bomber"

		template_data.is_poxwalker_bomber = is_poxwalker_bomber
	end,
	interval_func = function (template_data, template_context, template, dt, t)
		local is_server = template_context.is_server

		if not is_server then
			return
		end

		local unit = template_context.unit
		local is_staggered_poxwalker_bomber = template_data.is_poxwalker_bomber and MinionState.is_staggered(unit)

		if ALIVE[unit] and HEALTH_ALIVE[unit] and not is_staggered_poxwalker_bomber then
			local damage_template = DamageProfileTemplates.shock_grenade_stun_interval
			local owner_unit = template_context.owner_unit
			local stack_multiplier = template_context.stack_count / template.max_stacks
			local smoothstep_multiplier = stack_multiplier * stack_multiplier * (3 - 2 * stack_multiplier)
			local power_level = smoothstep_multiplier * 500
			local random_radians = math.random_range(0, PI_2)
			local attack_direction = Vector3(math.sin(random_radians), math.cos(random_radians), 0)

			attack_direction = Vector3.normalize(attack_direction)

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.electrocution, "attack_type", attack_types.buff, "attacking_unit", HEALTH_ALIVE[owner_unit] and owner_unit, "attack_direction", attack_direction)

			local buff_extension = template_context.buff_extension

			if buff_extension then
				buff_extension:add_internally_controlled_buff("shock_effect", t)
			end
		end
	end,
}
templates.shotgun_special_rending_debuff = {
	class_name = "buff",
	duration = 8,
	max_stacks = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	stat_buffs = {
		[buff_stat_buffs.rending_multiplier] = 0.25,
	},
}
templates.powermaul_always_shock_hit = {
	class_name = "proc_buff",
	predicted = false,
	proc_events = {
		[buff_proc_events.on_hit] = 1,
	},
	target_buff_data = {
		internal_buff_name = "powermaul_p3_shock_effect_long",
		max_stacks = 1,
		num_stacks_on_proc = 1,
	},
	conditional_proc_func = ConditionalFunctions.is_item_slot_wielded,
	check_proc_func = function (params, template_data, template_context)
		if not CheckProcFunctions.on_item_match(params, template_data, template_context) then
			return false
		end

		local is_melee_hit = CheckProcFunctions.on_melee_hit(params, template_data, template_context)
		local is_shout_hit = CheckProcFunctions.on_shout_hit(params, template_data, template_context)

		return is_melee_hit or is_shout_hit
	end,
	start_func = BuffUtils.add_debuff_on_hit_start,
	proc_func = BuffUtils.add_debuff_on_hit_proc,
}

local function _chain_lightning_start_func(template_data, template_context)
	local is_server = template_context.is_server

	if not is_server then
		return
	end

	local unit = template_context.unit
	local buff_extension = ScriptUnit.has_extension(unit, "buff_system")

	template_data.buff_extension = buff_extension

	if template_context.template.use_hit_mass_based_timing then
		local owner_unit = template_context.owner_unit
		local target_hit_mass = HitMass.target_hit_mass(owner_unit, unit, false, false)
		local template = template_context.template
		local hit_mass_cost = template.hit_mass_cost or 0.2
		local attack_start_time = math.clamp((target_hit_mass - 1) * hit_mass_cost, 0, 2)

		template_data.attack_start_time = attack_start_time
	end

	local unit_data = ScriptUnit.has_extension(unit, "unit_data_system")
	local breed = unit_data and unit_data:breed()
	local is_poxwalker_bomber = breed and breed.tags and breed.name == "chaos_poxwalker_bomber"

	template_data.is_poxwalker_bomber = is_poxwalker_bomber
end

local function _chain_lightning_interval_func(template_data, template_context, template, time_since_start, t, dt)
	local is_server = template_context.is_server

	if not is_server then
		return
	end

	local unit = template_context.unit
	local attack_start_time = template_data.attack_start_time or 0
	local time_since_start_attack = time_since_start - attack_start_time
	local is_attack_time = time_since_start_attack >= 0
	local is_stagered = MinionState.is_staggered(unit)
	local is_staggered_poxwalker_bomber = is_stagered and template_data.is_poxwalker_bomber
	local can_attack = is_attack_time and not is_staggered_poxwalker_bomber

	if HEALTH_ALIVE[unit] and can_attack then
		local damage_template = template.interval_attack_damage_profile
		local owner_unit = template_context.owner_unit
		local attack_direction
		local target_position = POSITION_LOOKUP[unit]
		local owner_position = owner_unit and POSITION_LOOKUP[owner_unit]

		if owner_position and target_position then
			attack_direction = Vector3.normalize(target_position - owner_position)
		end

		local charge_level
		local max_charge_at_time = template.max_charge_at_time

		if max_charge_at_time then
			charge_level = math.clamp01(time_since_start_attack / max_charge_at_time)
		end

		local damage_dealt, attack_result, damage_efficiency, stagger_result, hit_weakspot = ChainLightning.execute_attack(unit, owner_unit, CHAIN_LIGHTNING_POWER_LEVEL, charge_level, 1, 1, attack_direction, damage_template, damage_types.electrocution, false, template_context.source_item, template.attack_type)

		if template_data.is_poxwalker_bomber and template.trigger_poxwalker_bomber and stagger_result == "stagger" then
			local target_blackboard = BLACKBOARDS[unit]
			local death_component = target_blackboard and Blackboard.write_component(target_blackboard, "death")

			if target_blackboard and death_component.fuse_timer == 0 then
				death_component.fuse_timer = t + 1
			end
		end
	end

	local buff_extension = template_data.buff_extension

	if buff_extension then
		local t = FixedFrame.get_latest_fixed_time()

		buff_extension:add_internally_controlled_buff(template.shock_effect_buff_template, t)
	end
end

templates.chain_lightning_interval = {
	class_name = "interval_buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	shock_effect_buff_template = "shock_effect",
	start_interval_on_apply = true,
	start_with_frame_offset = true,
	keywords = {
		buff_keywords.electrocuted_chain_lightning,
	},
	interval = {
		0.1,
		0.3,
	},
	interval_attack_damage_profile = DamageProfileTemplates.default_chain_lighting_interval,
	start_func = _chain_lightning_start_func,
	interval_func = _chain_lightning_interval_func,
	minion_effects = {
		ailment_effect = ailment_effects.electrocution,
	},
}
templates.psyker_protectorate_spread_chain_lightning_interval = {
	class_name = "interval_buff",
	hit_mass_cost = 0.1,
	max_charge_at_time = 5,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	shock_effect_buff_template = "shock_effect",
	start_interval_on_apply = true,
	start_with_frame_offset = true,
	trigger_poxwalker_bomber = true,
	use_hit_mass_based_timing = true,
	keywords = {
		buff_keywords.electrocuted_chain_lightning,
	},
	interval = {
		0.1,
		0.3,
	},
	interval_attack_damage_profile = DamageProfileTemplates.psyker_protectorate_spread_chain_lightning_interval,
	start_func = _chain_lightning_start_func,
	interval_func = _chain_lightning_interval_func,
	minion_effects = {
		ailment_effect = ailment_effects.electrocution,
	},
}
templates.psyker_protectorate_spread_chain_lightning_interval_improved = table.clone(templates.psyker_protectorate_spread_chain_lightning_interval)
templates.psyker_protectorate_spread_chain_lightning_interval_improved.stat_buffs = {
	[buff_stat_buffs.damage_taken_multiplier] = 1.1,
}
templates.psyker_protectorate_spread_charged_chain_lightning_interval = table.clone(templates.psyker_protectorate_spread_chain_lightning_interval)
templates.psyker_protectorate_spread_charged_chain_lightning_interval.hit_mass_cost = 0.05
templates.psyker_protectorate_spread_charged_chain_lightning_interval.max_charge_at_time = 2
templates.psyker_protectorate_spread_charged_chain_lightning_interval_improved = table.clone(templates.psyker_protectorate_spread_charged_chain_lightning_interval)
templates.psyker_protectorate_spread_charged_chain_lightning_interval_improved.stat_buffs = {
	[buff_stat_buffs.damage_taken_multiplier] = 1.1,
}
templates.psyker_protectorate_spread_chain_lightning_interval_temporary = table.clone(templates.psyker_protectorate_spread_chain_lightning_interval)
templates.psyker_protectorate_spread_chain_lightning_interval_temporary.duration = 2
templates.psyker_protectorate_spread_chain_lightning_interval_temporary_improved = table.clone(templates.psyker_protectorate_spread_charged_chain_lightning_interval_improved)
templates.psyker_protectorate_spread_chain_lightning_interval_temporary_improved.duration = 2
templates.psyker_heavy_swings_shock = table.clone(templates.psyker_protectorate_spread_chain_lightning_interval_temporary)
templates.psyker_heavy_swings_shock.interval_attack_damage_profile = DamageProfileTemplates.psyker_heavy_swings_shock
templates.psyker_heavy_swings_shock_improved = table.clone(templates.psyker_protectorate_spread_chain_lightning_interval_temporary_improved)
templates.psyker_heavy_swings_shock_improved.interval_attack_damage_profile = DamageProfileTemplates.psyker_heavy_swings_shock
templates.adamant_whistle_electrocution = table.clone(templates.psyker_protectorate_spread_chain_lightning_interval_temporary_improved)
templates.adamant_whistle_electrocution.interval_attack_damage_profile = DamageProfileTemplates.psyker_heavy_swings_shock
templates.adamant_whistle_electrocution.attack_type = attack_types.buff

local function _shock_effect_buff_generator(duration, optional_particle_effect_name, optional_looping_wwise_event_start, optional_looping_wwise_event_stop)
	local particle_effect_name = optional_particle_effect_name or "content/fx/particles/enemies/buff_chainlightning"
	local looping_wwise_event_start = optional_looping_wwise_event_start or "wwise/events/weapon/play_psyker_chain_lightning_hit"
	local looping_wwise_event_stop = optional_looping_wwise_event_stop or "wwise/events/weapon/stop_psyker_chain_lightning_hit"

	return {
		class_name = "buff",
		max_stacks = 1,
		max_stacks_cap = 1,
		predicted = false,
		refresh_duration_on_stack = true,
		keywords = {
			buff_keywords.electrocuted,
		},
		duration = duration,
		minion_effects = {
			node_effects = {
				{
					node_name = "j_spine",
					vfx = {
						material_emission = true,
						orphaned_policy = "destroy",
						stop_type = "stop",
						particle_effect = particle_effect_name,
					},
					sfx = {
						looping_wwise_start_event = looping_wwise_event_start,
						looping_wwise_stop_event = looping_wwise_event_stop,
					},
				},
			},
		},
	}
end

templates.shock_effect = _shock_effect_buff_generator(2)
templates.powermaul_p3_shock_effect_long = _shock_effect_buff_generator(5, "content/fx/particles/enemies/buff_arclightning")
templates.taunted = {
	buff_id = "taunted",
	class_name = "buff",
	duration = 15,
	predicted = false,
	unique_buff_id = "taunted",
	keywords = {
		buff_keywords.taunted,
	},
	minion_effects = {
		node_effects = {
			{
				node_name = "j_head",
				vfx = {
					orphaned_policy = "stop",
					particle_effect = "content/fx/particles/enemies/buff_taunted_1p",
					stop_type = "destroy",
				},
			},
		},
		material_vector = {
			name = "stimmed_color",
			value = {
				0.075,
				0.005,
				0,
			},
			priority = minion_effects_priorities.player_effects,
		},
	},
	start_func = function (template_data, template_context)
		local is_server = template_context.is_server

		if not is_server then
			return
		end

		local taunter_unit = template_context.owner_unit
		local taunter_buff_extension = ScriptUnit.extension(taunter_unit, "buff_system")

		template_data.taunter_buff_extension = taunter_buff_extension

		local taunter_unit_data_extension = ScriptUnit.extension(taunter_unit, "unit_data_system")
		local taunter_breed = taunter_unit_data_extension:breed()

		if Breed.is_player(taunter_breed) then
			local taunter_character_state_component = taunter_unit_data_extension:read_component("character_state")

			template_data.taunter_character_state_component = taunter_character_state_component
		end

		local breed = template_context.breed
		local is_disabler = breed.tags.disabler

		template_data.is_disabler = is_disabler

		local unit = template_context.unit
		local blackboard = BLACKBOARDS[unit]
		local perception_component = blackboard.perception

		if perception_component.target_unit ~= taunter_unit then
			Managers.state.extension:system("perception_system"):register_prioritized_unit_update(unit)
		end
	end,
	conditional_stack_exit_func = function (template_data, template_context)
		local is_server = template_context.is_server

		if not is_server then
			return false
		end

		local taunter_unit = template_context.owner_unit

		if not HEALTH_ALIVE[taunter_unit] then
			return true
		end

		local taunter_buff_extension = template_data.taunter_buff_extension
		local is_invisible = taunter_buff_extension:has_keyword(buff_keywords.invisible)
		local is_unperceivable = taunter_buff_extension:has_keyword(buff_keywords.unperceivable)

		if is_invisible or is_unperceivable then
			return true
		end

		local is_disabler = template_data.is_disabler
		local taunter_character_state_component = template_data.taunter_character_state_component

		if is_disabler and taunter_character_state_component and PlayerUnitStatus.is_disabled(taunter_character_state_component) then
			return true
		end

		return false
	end,
}
templates.taunted_short = table.clone(templates.taunted)
templates.taunted_short.duration = 8
templates.dauntless_taunted = table.clone(templates.taunted)
templates.dauntless_taunted.duration = dauntless_talent_settings.dauntless_passive_double_tag_taunt.taunt_duration
templates.in_smoke_fog = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/states_dodge_buff_hud",
	hud_priority = 1,
	is_negative = false,
	max_stacks = 1,
	predicted = false,
	skip_tactical_overlay = true,
	keywords = {
		buff_keywords.concealed,
		buff_keywords.hud_nameplates_disabled,
	},
}
templates.left_smoke_fog = {
	class_name = "buff",
	duration = 0.5,
	hud_icon = "content/ui/textures/icons/buffs/hud/states_dodge_buff_hud",
	hud_priority = 1,
	is_negative = false,
	max_stacks = 1,
	predicted = false,
	skip_tactical_overlay = true,
	target = buff_targets.player_only,
	keywords = {
		buff_keywords.concealed,
		buff_keywords.hud_nameplates_disabled,
	},
}
templates.shotgun_p1_m2_special_shell_reduced_spread = {
	class_name = "buff",
	max_stacks = 1,
	predicted = false,
	conditional_stat_buffs = {
		[buff_stat_buffs.spread_modifier] = -0.75,
	},
	start_func = function (template_data, template_context)
		local player_unit = template_context.unit
		local slot_name = template_context.item_slot_name
		local unit_data_extension = ScriptUnit.extension(player_unit, "unit_data_system")

		template_data.inventory_slot_component = unit_data_extension:read_component(slot_name)
	end,
	conditional_stat_buffs_func = function (template_data, template_context)
		return ConditionalFunctions.is_item_slot_wielded(template_data, template_context) and template_data.inventory_slot_component.special_active
	end,
}
templates.suppression_immune_while_wielded = {
	class_name = "buff",
	predicted = false,
	conditional_keywords = {
		buff_keywords.suppression_immune,
	},
	conditional_keywords_func = ConditionalFunctions.is_item_slot_wielded,
}
templates.suppression_immune_while_blocking = {
	class_name = "buff",
	predicted = false,
	conditional_keywords = {
		buff_keywords.suppression_immune,
	},
	conditional_keywords_func = ConditionalFunctions.all(ConditionalFunctions.is_item_slot_wielded, ConditionalFunctions.is_blocking),
}
templates.needlepistol_p1_toxins = {
	class_name = "proc_buff",
	extra_dots_crit = 2,
	extra_dots_weakspots = 2,
	number_of_dots = 6,
	number_of_dots_special = 2,
	predicted = false,
	proc_events = {
		[buff_proc_events.on_hit] = 1,
	},
	special_disabled_hit_debuffs = {
		"neurotoxin_interval_buff3",
	},
	special_enabled_hit_debuffs = {
		"neurotoxin_interval_buff3",
		"toxin_death_explosion",
	},
	start_func = function (template_data, template_context)
		local slot = template_context.item_slot_name
		local unit_data_extension = ScriptUnit.extension(template_context.unit, "unit_data_system")

		template_data.inventory_slot_component = unit_data_extension:read_component(slot)
		template_data.special_disabled_hit_debuffs = template_context.template.special_disabled_hit_debuffs
		template_data.special_enabled_hit_debuffs = template_context.template.special_enabled_hit_debuffs
	end,
	conditional_proc_func = ConditionalFunctions.is_item_slot_wielded,
	specific_check_proc_funcs = {
		[buff_proc_events.on_hit] = function (params, template_data, template_context)
			if not CheckProcFunctions.on_ranged_hit(params, template_data, template_context) then
				return false
			end

			if params.hit_zone_name == "shield" then
				return false
			end

			local attacking_item = params.attacking_item

			if not attacking_item or attacking_item.name ~= template_context.source_item.name then
				return
			end

			return true
		end,
	},
	proc_func = function (params, template_data, template_context)
		if not template_context.is_server then
			return
		end

		local special_active = template_data.inventory_slot_component.special_active
		local target_unit = params.attacked_unit

		if HEALTH_ALIVE[target_unit] then
			local buff_extension = ScriptUnit.has_extension(target_unit, "buff_system")

			if buff_extension then
				local t = FixedFrame.get_latest_fixed_time()
				local template = template_context.template
				local num_dots_to_add = special_active and template.number_of_dots_special or template.number_of_dots

				if params.is_critical_strike then
					num_dots_to_add = num_dots_to_add + template.extra_dots_crit
				end

				if params.hit_weakspot then
					num_dots_to_add = num_dots_to_add + template.extra_dots_weakspots
				end

				local buffs_to_add = special_active and template_data.special_enabled_hit_debuffs or template_data.special_disabled_hit_debuffs

				for i = 1, num_dots_to_add do
					for j = 1, #buffs_to_add do
						buff_extension:add_internally_controlled_buff(buffs_to_add[j], t, "owner_unit", template_context.owner_unit)
					end
				end
			end
		end
	end,
}
templates.m2_toxins = table.clone(templates.needlepistol_p1_toxins)
templates.m2_toxins.special_disabled_hit_debuffs = {
	"neurotoxin_interval_buff3",
}
templates.m2_toxins.special_enabled_hit_debuffs = {
	"neurotoxin_interval_buff3",
	"toxin_death_explosion_gas",
}
templates.m2_toxins.number_of_dots = 6
templates.m2_toxins.number_of_dots_special = 2
templates.m2_toxins.extra_dots_weakspots = 1
templates.m2_toxins.extra_dots_crit = 1
templates.m3_toxins = table.clone(templates.needlepistol_p1_toxins)
templates.m3_toxins.special_disabled_hit_debuffs = {
	"neurotoxin_interval_buff2",
}
templates.m3_toxins.special_enabled_hit_debuffs = {
	"neurotoxin_interval_buff2",
}
templates.m3_toxins.number_of_dots = 6
templates.m3_toxins.number_of_dots_special = 3
templates.m3_toxins.extra_dots_weakspots = 3
templates.m3_toxins.extra_dots_crit = 3
templates.neurotoxin_interval_buff = {
	class_name = "interval_buff",
	duration = 4,
	interval = 0.5,
	interval_stack_removal = true,
	max_stacks = 30,
	max_stacks_cap = 30,
	predicted = false,
	refresh_duration_on_stack = true,
	keywords = {
		buff_keywords.toxin,
	},
	interval_func = function (template_data, template_context, template)
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local damage_template = DamageProfileTemplates.toxin_variant_1
			local stack_multiplier = template_context.stack_count / template.max_stacks
			local power_level = stack_multiplier * 500
			local owner_unit = template_context.is_server and template_context.owner_unit
			local source_item = template_context.is_server and template_context.source_item

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.toxin, "attacking_unit", owner_unit, "item", source_item, "attack_type", attack_types.buff)
		end
	end,
}
templates.neurotoxin_interval_buff2 = {
	class_name = "interval_buff",
	duration = 0.35,
	interval = 0.35,
	interval_stack_removal = true,
	max_stacks = 30,
	max_stacks_cap = 30,
	predicted = false,
	refresh_duration_on_stack = true,
	keywords = {
		buff_keywords.toxin,
	},
	ragdoll_push_force = {
		1,
		2,
	},
	interval_func = function (template_data, template_context, template)
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local damage_template = DamageProfileTemplates.toxin_variant_2
			local stack_multiplier = template_context.stack_count / template.max_stacks
			local power_level = stack_multiplier * 500
			local owner_unit = template_context.is_server and template_context.owner_unit
			local source_item = template_context.is_server and template_context.source_item

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.toxin, "attacking_unit", owner_unit, "item", source_item, "attack_type", attack_types.buff)
		end
	end,
	minion_effects = minion_burning_buff_effects.broker_toxin_gas,
}
templates.neurotoxin_interval_buff3 = {
	class_name = "interval_buff",
	duration = 2.6,
	interval = 0.35,
	interval_stack_removal = true,
	max_stacks = 30,
	max_stacks_cap = 30,
	predicted = false,
	refresh_duration_on_stack = true,
	keywords = {
		buff_keywords.toxin,
	},
	ragdoll_push_force = {
		50,
		150,
	},
	interval_func = function (template_data, template_context, template)
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local damage_template = DamageProfileTemplates.toxin_variant_3
			local stack_multiplier = template_context.stack_count / template.max_stacks
			local power_level = stack_multiplier * 500
			local owner_unit = template_context.is_server and template_context.owner_unit
			local source_item = template_context.is_server and template_context.source_item

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.toxin, "attacking_unit", owner_unit, "item", source_item, "attack_type", attack_types.buff)
		end
	end,
	minion_effects = minion_burning_buff_effects.broker_toxin_gas,
}
templates.broker_tox_grenade_in_liquid_buff = {
	class_name = "interval_buff",
	duration = nil,
	interval_stack_removal = true,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = false,
	toxin_max_stacks = 6,
	interval = templates.neurotoxin_interval_buff3.interval,
	toxins = {
		"neurotoxin_interval_buff3",
		"toxin_death_explosion",
		"hit_mass_reduction_debuff",
	},
	interval_func = function (template_data, template_context, template)
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local t = FixedFrame.get_latest_fixed_time()
			local buff_extension = template_context.buff_extension
			local toxins = template_context.template.toxins

			if buff_extension then
				for i = 1, #toxins do
					local toxin_max_stacks = template_context.template.toxin_max_stacks
					local current_stacks = template_context.buff_extension:current_stacks(toxins[i])

					if current_stacks < toxin_max_stacks then
						buff_extension:add_internally_controlled_buff(toxins[i], t, "owner_unit", template_context.owner_unit)
					elseif current_stacks == toxin_max_stacks then
						buff_extension:refresh_duration_of_stacking_buff(toxins[i], t)
					end
				end
			end
		end
	end,
}
templates.hit_mass_reduction_debuff = {
	class_name = "buff",
	duration = 1,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	stat_buffs = {
		[buff_stat_buffs.hit_mass_multiplier_vs_melee] = 0.5,
	},
}
templates.stackable_hit_mass_reduction_debuff = {
	class_name = "buff",
	duration = 10,
	max_stacks = 4,
	max_stacks_cap = 4,
	predicted = false,
	refresh_duration_on_stack = true,
	stat_buffs = {
		[buff_stat_buffs.hit_mass_multiplier] = 0.9,
	},
}
templates.exploding_toxin_interval_buff = {
	buff_id = "exploding_toxin_interval_buff",
	class_name = "interval_buff",
	duration = 4,
	interval = 0.5,
	interval_stack_removal = true,
	max_stacks = 31,
	max_stacks_cap = 31,
	predicted = false,
	refresh_duration_on_stack = true,
	interval_func = function (template_data, template_context, template)
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local damage_template = DamageProfileTemplates.toxin_variant_3
			local stack_multiplier = template_context.stack_count / template.max_stacks
			local smoothstep_multiplier = stack_multiplier * stack_multiplier * (3 - 2 * stack_multiplier)
			local power_level = smoothstep_multiplier * 500
			local owner_unit = template_context.is_server and template_context.owner_unit
			local source_item = template_context.is_server and template_context.source_item

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.toxin, "attacking_unit", owner_unit, "item", source_item, "attack_type", attack_types.buff)
		end
	end,
}
templates.toxin_death_explosion = {
	buff_id = "toxin_death_explosion",
	class_name = "proc_buff",
	duration = 12,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	proc_events = {
		[buff_proc_events.on_minion_damage_taken] = 1,
	},
	check_proc_func = function (params, template_data, template_context, t)
		if not template_context.is_server then
			return false
		elseif template_context.unit ~= params.attacked_unit then
			return false
		elseif params.attack_results ~= "died" then
			return false
		elseif template_data.done then
			return false
		end

		return true
	end,
	explosion_template = ExplosionTemplates.primer_explosion,
	start_func = function (template_data, template_context)
		template_data.explosion_template = template_context.template.explosion_template
	end,
	proc_func = function (params, template_data, template_context)
		local dying_unit_position = Unit.world_position(template_context.unit, 1)
		local explosion_position = dying_unit_position + Vector3.up() * 0.75
		local explosion_template = template_data.explosion_template

		Explosion.create_explosion(template_context.world, template_context.physics_world, explosion_position, Quaternion.identity(), template_context.owner_unit, explosion_template, DEFAULT_POWER_LEVEL, 1, attack_types.explosion)

		template_data.done = true
	end,
}
templates.toxin_death_explosion_gas = table.clone(templates.toxin_death_explosion)
templates.toxin_death_explosion_gas.explosion_template = ExplosionTemplates.primer_gas
templates.toxin_death_explosion_stun = table.clone(templates.toxin_death_explosion)
templates.toxin_death_explosion_stun.explosion_template = ExplosionTemplates.primer_stun
templates.toxin_special_stun = {
	class_name = "interval_buff",
	duration = 0.6,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	start_interval_on_apply = true,
	start_with_frame_offset = true,
	keywords = {
		buff_keywords.electrocuted,
	},
	interval = {
		0.8,
		3.7,
	},
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local unit_data = ScriptUnit.has_extension(unit, "unit_data_system")
		local breed = unit_data and unit_data:breed()
		local is_poxwalker_bomber = breed and breed.tags and breed.name == "chaos_poxwalker_bomber"

		template_data.is_poxwalker_bomber = is_poxwalker_bomber
	end,
	interval_func = function (template_data, template_context, template, dt, t)
		local is_server = template_context.is_server

		if not is_server then
			return
		end

		local unit = template_context.unit
		local is_staggered_poxwalker_bomber = template_data.is_poxwalker_bomber and MinionState.is_staggered(unit)

		if ALIVE[unit] and HEALTH_ALIVE[unit] and not is_staggered_poxwalker_bomber then
			local damage_template = DamageProfileTemplates.primer_stun
			local owner_unit = template_context.owner_unit
			local stack_multiplier = template_context.stack_count / template.max_stacks
			local smoothstep_multiplier = stack_multiplier * stack_multiplier * (3 - 2 * stack_multiplier)
			local power_level = smoothstep_multiplier * 500
			local random_radians = math.random_range(0, PI_2)
			local attack_direction = Vector3(math.sin(random_radians), math.cos(random_radians), 0)

			attack_direction = Vector3.normalize(attack_direction)

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.electrocution, "attack_type", attack_types.buff, "attacking_unit", HEALTH_ALIVE[owner_unit] and owner_unit, "attack_direction", attack_direction)

			local buff_extension = template_context.buff_extension

			if buff_extension then
				buff_extension:add_internally_controlled_buff("shock_effect", t)
			end
		end
	end,
}
templates.saw_p1_coating_poison_burn_plus_brittleness = {
	class_name = "proc_buff",
	extra_dots_crit = 1,
	extra_dots_weakspots = 0,
	number_of_dots = 1,
	number_of_dots_special = 3,
	predicted = false,
	proc_events = {
		[buff_proc_events.on_hit] = 1,
		[buff_proc_events.on_damage_dealt] = 1,
	},
	special_enabled_hit_debuffs = {
		"flamer_assault",
		"rending_debuff",
	},
	special_disabled_hit_debuffs = {
		"neurotoxin_interval_buff3",
	},
	start_func = function (template_data, template_context)
		local slot = template_context.item_slot_name
		local unit_data_extension = ScriptUnit.extension(template_context.unit, "unit_data_system")

		template_data.inventory_slot_component = unit_data_extension:read_component(slot)
		template_data.apply_debuffs_func = template_context.template.apply_debuffs
		template_data.special_disabled_hit_debuffs = template_context.template.special_disabled_hit_debuffs
		template_data.special_enabled_hit_debuffs = template_context.template.special_enabled_hit_debuffs
	end,
	conditional_proc_func = ConditionalFunctions.is_item_slot_wielded,
	specific_check_proc_funcs = {
		[buff_proc_events.on_hit] = function (params, template_data, template_context)
			if not CheckProcFunctions.on_melee_hit(params, template_data, template_context) then
				return false
			end

			if params.hit_zone_name == "shield" then
				return false
			end

			return true
		end,
	},
	specific_proc_func = {
		[buff_proc_events.on_hit] = function (params, template_data, template_context)
			template_data.apply_debuffs_func(params, template_data, template_context)
		end,
		[buff_proc_events.on_damage_dealt] = function (params, template_data, template_context)
			if params.sticky_attack then
				template_data.apply_debuffs_func(params, template_data, template_context)
			end
		end,
	},
	apply_debuffs = function (params, template_data, template_context)
		if not template_context.is_server then
			return
		end

		local special_active = template_data.inventory_slot_component.special_active
		local target_unit = params.attacked_unit

		if HEALTH_ALIVE[target_unit] then
			local buff_extension = ScriptUnit.has_extension(target_unit, "buff_system")

			if buff_extension then
				local t = FixedFrame.get_latest_fixed_time()
				local template = template_context.template
				local num_dots_to_add = special_active and template.number_of_dots_special or template.number_of_dots

				if params.is_critical_strike then
					num_dots_to_add = num_dots_to_add + template.extra_dots_crit
				end

				if params.hit_weakspot then
					num_dots_to_add = num_dots_to_add + template.extra_dots_weakspots
				end

				local buffs_to_add = special_active and template_data.special_enabled_hit_debuffs or template_data.special_disabled_hit_debuffs

				for i = 1, num_dots_to_add do
					for j = 1, #buffs_to_add do
						buff_extension:add_internally_controlled_buff(buffs_to_add[j], t, "owner_unit", template_context.owner_unit)
					end
				end
			end
		end
	end,
}
templates.saw_p1_coating_poison_bleed_plus_brittleness = {
	class_name = "proc_buff",
	extra_dots_crit = 1,
	extra_dots_weakspots = 0,
	number_of_dots = 1,
	number_of_dots_special = 3,
	predicted = false,
	proc_events = {
		[buff_proc_events.on_hit] = 1,
		[buff_proc_events.on_damage_dealt] = 1,
	},
	special_enabled_hit_debuffs = {
		"bleed",
		"rending_debuff",
	},
	special_disabled_hit_debuffs = {
		"neurotoxin_interval_buff3",
	},
	start_func = function (template_data, template_context)
		local slot = template_context.item_slot_name
		local unit_data_extension = ScriptUnit.extension(template_context.unit, "unit_data_system")

		template_data.inventory_slot_component = unit_data_extension:read_component(slot)
		template_data.apply_debuffs_func = template_context.template.apply_debuffs
		template_data.special_disabled_hit_debuffs = template_context.template.special_disabled_hit_debuffs
		template_data.special_enabled_hit_debuffs = template_context.template.special_enabled_hit_debuffs
	end,
	conditional_proc_func = ConditionalFunctions.is_item_slot_wielded,
	specific_check_proc_funcs = {
		[buff_proc_events.on_hit] = function (params, template_data, template_context)
			if not CheckProcFunctions.on_melee_hit(params, template_data, template_context) then
				return false
			end

			if params.hit_zone_name == "shield" then
				return false
			end

			return true
		end,
	},
	specific_proc_func = {
		[buff_proc_events.on_hit] = function (params, template_data, template_context)
			template_data.apply_debuffs_func(params, template_data, template_context)
		end,
		[buff_proc_events.on_damage_dealt] = function (params, template_data, template_context)
			if params.sticky_attack then
				template_data.apply_debuffs_func(params, template_data, template_context)
			end
		end,
	},
	apply_debuffs = function (params, template_data, template_context)
		if not template_context.is_server then
			return
		end

		local special_active = template_data.inventory_slot_component.special_active
		local target_unit = params.attacked_unit

		if HEALTH_ALIVE[target_unit] then
			local buff_extension = ScriptUnit.has_extension(target_unit, "buff_system")

			if buff_extension then
				local t = FixedFrame.get_latest_fixed_time()
				local template = template_context.template
				local num_dots_to_add = special_active and template.number_of_dots_special or template.number_of_dots

				if params.is_critical_strike then
					num_dots_to_add = num_dots_to_add + template.extra_dots_crit
				end

				if params.hit_weakspot then
					num_dots_to_add = num_dots_to_add + template.extra_dots_weakspots
				end

				local buffs_to_add = special_active and template_data.special_enabled_hit_debuffs or template_data.special_disabled_hit_debuffs

				for i = 1, num_dots_to_add do
					for j = 1, #buffs_to_add do
						buff_extension:add_internally_controlled_buff(buffs_to_add[j], t, "owner_unit", template_context.owner_unit)
					end
				end
			end
		end
	end,
}
templates.saw_p1_coating_poison_brittleness = {
	class_name = "proc_buff",
	extra_dots_crit = 1,
	extra_dots_weakspots = 0,
	number_of_dots = 1,
	number_of_dots_special = 3,
	predicted = false,
	proc_events = {
		[buff_proc_events.on_hit] = 1,
		[buff_proc_events.on_damage_dealt] = 1,
	},
	special_enabled_hit_debuffs = {
		"saw_rending_debuff",
	},
	special_disabled_hit_debuffs = {
		"neurotoxin_interval_buff3",
	},
	start_func = function (template_data, template_context)
		local slot = template_context.item_slot_name
		local unit_data_extension = ScriptUnit.extension(template_context.unit, "unit_data_system")

		template_data.inventory_slot_component = unit_data_extension:read_component(slot)
		template_data.apply_debuffs_func = template_context.template.apply_debuffs
		template_data.special_disabled_hit_debuffs = template_context.template.special_disabled_hit_debuffs
		template_data.special_enabled_hit_debuffs = template_context.template.special_enabled_hit_debuffs
	end,
	conditional_proc_func = ConditionalFunctions.is_item_slot_wielded,
	specific_check_proc_funcs = {
		[buff_proc_events.on_hit] = function (params, template_data, template_context)
			if not CheckProcFunctions.on_melee_hit(params, template_data, template_context) then
				return false
			end

			if params.hit_zone_name == "shield" then
				return false
			end

			return true
		end,
	},
	specific_proc_func = {
		[buff_proc_events.on_hit] = function (params, template_data, template_context)
			template_data.apply_debuffs_func(params, template_data, template_context)
		end,
		[buff_proc_events.on_damage_dealt] = function (params, template_data, template_context)
			if params.sticky_attack then
				template_data.apply_debuffs_func(params, template_data, template_context)
			end
		end,
	},
	apply_debuffs = function (params, template_data, template_context)
		if not template_context.is_server then
			return
		end

		local special_active = template_data.inventory_slot_component.special_active
		local target_unit = params.attacked_unit

		if HEALTH_ALIVE[target_unit] then
			local buff_extension = ScriptUnit.has_extension(target_unit, "buff_system")

			if buff_extension then
				local t = FixedFrame.get_latest_fixed_time()
				local template = template_context.template
				local num_dots_to_add = special_active and template.number_of_dots_special or template.number_of_dots

				if params.is_critical_strike then
					num_dots_to_add = num_dots_to_add + template.extra_dots_crit
				end

				if params.hit_weakspot then
					num_dots_to_add = num_dots_to_add + template.extra_dots_weakspots
				end

				local buffs_to_add = special_active and template_data.special_enabled_hit_debuffs or template_data.special_disabled_hit_debuffs

				for i = 1, num_dots_to_add do
					for j = 1, #buffs_to_add do
						buff_extension:add_internally_controlled_buff(buffs_to_add[j], t, "owner_unit", template_context.owner_unit)
					end
				end
			end
		end
	end,
}
templates.dual_shivs_p1_throwing_knives_poison = {
	class_name = "proc_buff",
	extra_dots_crit = 2,
	extra_dots_weakspots = 2,
	number_of_dots = 4,
	predicted = false,
	proc_events = {
		[buff_proc_events.on_hit] = 1,
		[buff_proc_events.on_damage_dealt] = 1,
	},
	debuffs_to_add = {
		"neurotoxin_interval_buff3",
	},
	start_func = function (template_data, template_context)
		local slot = template_context.item_slot_name
		local unit_data_extension = ScriptUnit.extension(template_context.unit, "unit_data_system")
		local template = template_context.template

		template_data.inventory_slot_component = unit_data_extension:read_component(slot)
		template_data.apply_debuffs_func = template.apply_debuffs
		template_data.debuffs_to_add = template.debuffs_to_add
		template_data.number_of_dots = template.number_of_dots
	end,
	check_proc_func = function (params, template_data, template_context)
		local projectile_name = params.damage_profile and params.damage_profile.name

		if projectile_name ~= "dual_shivs_throwing_knives" then
			return false
		end

		if params.hit_zone_name == "shield" then
			return false
		end

		return true
	end,
	proc_func = function (params, template_data, template_context, t)
		template_data.apply_debuffs_func(params, template_data, template_context)
	end,
	apply_debuffs = function (params, template_data, template_context)
		if not template_context.is_server then
			return
		end

		local target_unit = params.attacked_unit

		if HEALTH_ALIVE[target_unit] then
			local buff_extension = ScriptUnit.has_extension(target_unit, "buff_system")

			if buff_extension then
				local t = FixedFrame.get_latest_fixed_time()
				local buffs_to_add = template_data.debuffs_to_add
				local template = template_context.template
				local num_dots = template_data.number_of_dots

				num_dots = num_dots + (params.is_critical_strike and template.extra_dots_crit or 0)
				num_dots = num_dots + (params.hit_weakspot and template.extra_dots_weakspots or 0)

				for i = 1, num_dots do
					for j = 1, #buffs_to_add do
						buff_extension:add_internally_controlled_buff(buffs_to_add[j], t, "owner_unit", template_context.owner_unit)
					end
				end
			end
		end
	end,
}
templates.dual_shivs_regain_weapon_special_charges_on_backstab_kill = {
	class_name = "proc_buff",
	predicted = false,
	proc_events = {
		[buff_proc_events.on_hit] = 1,
	},
	check_proc_func = CheckProcFunctions.on_melee_backstab_kill,
	start_func = function (template_data, template_context)
		local player_unit = template_context.unit
		local slot_name = template_context.item_slot_name
		local unit_data_extension = ScriptUnit.extension(player_unit, "unit_data_system")

		template_data.inventory_slot_component = unit_data_extension:write_component(slot_name)

		local weapon_template = WeaponTemplates.dual_shivs_p1_m1

		template_data.breed_tags = weapon_template.weapon_special_tweak_data.breed_tag_charges
		template_data.max_charges = weapon_template.weapon_special_tweak_data.max_charges
	end,
	proc_func = function (params, template_data, template_context, t)
		local breed = Breeds[params.breed_name]

		if breed and breed.tags then
			for k, _ in pairs(breed.tags) do
				if template_data.breed_tags[k] then
					return
				end
			end
		end

		local num_charges = template_data.inventory_slot_component.num_special_charges

		if num_charges and num_charges < template_data.max_charges then
			template_data.inventory_slot_component.num_special_charges = num_charges + 1
		end
	end,
}

local windup_increases_power_valid_actions = {
	character_state_change = true,
	sweep = true,
	targeted_dash_aim = true,
}

templates.windup_increases_power_default_parent = {
	allow_proc_while_active = true,
	child_buff_template = "windup_increases_power_default_child",
	class_name = "weapon_trait_parent_proc_buff",
	description = "Windup Desc",
	display_description = "loc_weapon_keyword_heavy_windup_mouseover",
	display_title = "loc_weapon_keyword_heavy_windup",
	hud_icon = "content/ui/textures/icons/buffs/hud/weapons/weapon_wind_up_power_hud",
	max_stacks = 3,
	predicted = false,
	show_in_hud_if_slot_is_wielded = true,
	stack_offset = -1,
	stacks_to_remove = 3,
	title = "Windup",
	proc_events = {
		[buff_proc_events.on_windup_trigger] = 1,
		[buff_proc_events.on_sweep_finish] = 1,
		[buff_proc_events.on_action_start] = 1,
		[buff_proc_events.on_wield] = 1,
	},
	specific_check_proc_funcs = {
		[buff_proc_events.on_windup_trigger] = function (params, template_data, template_context)
			return ConditionalFunctions.is_item_slot_wielded(template_data, template_context)
		end,
		[buff_proc_events.on_action_start] = function (params, template_data, template_context)
			local action_settings = params.action_settings
			local kind = action_settings.kind

			return not windup_increases_power_valid_actions[kind]
		end,
	},
	add_child_proc_events = {
		[buff_proc_events.on_windup_trigger] = 1,
	},
	clear_child_stacks_proc_events = {
		[buff_proc_events.on_sweep_finish] = true,
		[buff_proc_events.on_action_start] = true,
		[buff_proc_events.on_wield] = true,
	},
	conditional_stat_buffs_func = ConditionalFunctions.is_item_slot_wielded,
}
templates.windup_increases_power_default_child = {
	class_name = "buff",
	hide_icon_in_hud = true,
	max_stacks = 3,
	predicted = false,
	stack_offset = -1,
	conditional_stat_buffs = {
		[buff_stat_buffs.melee_power_level_modifier] = 0.075,
	},
	conditional_stat_buffs_func = ConditionalFunctions.is_item_slot_wielded,
}
templates.windup_increases_power_default_four_steps_parent = {
	allow_proc_while_active = true,
	child_buff_template = "windup_increases_power_default_four_steps_child",
	class_name = "weapon_trait_parent_proc_buff",
	description = "Windup Desc",
	display_description = "loc_weapon_keyword_heavy_windup_mouseover",
	display_title = "loc_weapon_keyword_heavy_windup",
	hud_icon = "content/ui/textures/icons/buffs/hud/weapons/weapon_wind_up_power_hud",
	max_stacks = 4,
	predicted = false,
	show_in_hud_if_slot_is_wielded = true,
	stack_offset = -1,
	stacks_to_remove = 4,
	title = "Windup",
	proc_events = {
		[buff_proc_events.on_windup_trigger] = 1,
		[buff_proc_events.on_sweep_finish] = 1,
		[buff_proc_events.on_action_start] = 1,
		[buff_proc_events.on_wield] = 1,
	},
	specific_check_proc_funcs = {
		[buff_proc_events.on_windup_trigger] = function (params, template_data, template_context)
			return ConditionalFunctions.is_item_slot_wielded(template_data, template_context)
		end,
		[buff_proc_events.on_action_start] = function (params, template_data, template_context)
			local action_settings = params.action_settings
			local kind = action_settings.kind

			return not windup_increases_power_valid_actions[kind]
		end,
	},
	add_child_proc_events = {
		[buff_proc_events.on_windup_trigger] = 1,
	},
	clear_child_stacks_proc_events = {
		[buff_proc_events.on_sweep_finish] = true,
		[buff_proc_events.on_action_start] = true,
		[buff_proc_events.on_wield] = true,
	},
	conditional_stat_buffs_func = ConditionalFunctions.is_item_slot_wielded,
}
templates.windup_increases_power_default_four_steps_child = {
	class_name = "buff",
	hide_icon_in_hud = true,
	max_stacks = 4,
	predicted = false,
	stack_offset = -1,
	conditional_stat_buffs = {
		[buff_stat_buffs.melee_power_level_modifier] = 0.1,
	},
	conditional_stat_buffs_func = ConditionalFunctions.is_item_slot_wielded,
}
templates.windup_increases_damage_on_sprint_parent = {
	allow_proc_while_active = true,
	child_buff_template = "windup_increases_damage_on_sprint_child",
	class_name = "weapon_trait_parent_proc_buff",
	max_stacks = 3,
	predicted = false,
	show_in_hud_if_slot_is_wielded = false,
	stack_offset = -1,
	stacks_to_remove = 3,
	proc_events = {
		[buff_proc_events.on_windup_trigger] = 1,
		[buff_proc_events.on_sweep_finish] = 1,
		[buff_proc_events.on_action_start] = 1,
		[buff_proc_events.on_wield] = 1,
	},
	specific_check_proc_funcs = {
		[buff_proc_events.on_windup_trigger] = function (params, template_data, template_context)
			local action_settings = params.action_settings
			local is_sprint_windup = action_settings.is_sprint_windup

			return is_sprint_windup and ConditionalFunctions.is_item_slot_wielded(template_data, template_context) and (ConditionalFunctions.is_sprinting(template_data, template_context) or ConditionalFunctions.is_lunging(template_data, template_context))
		end,
		[buff_proc_events.on_action_start] = function (params, template_data, template_context)
			local action_settings = params.action_settings
			local kind = action_settings.kind

			return not windup_increases_power_valid_actions[kind]
		end,
	},
	add_child_proc_events = {
		[buff_proc_events.on_windup_trigger] = 1,
	},
	clear_child_stacks_proc_events = {
		[buff_proc_events.on_sweep_finish] = true,
		[buff_proc_events.on_action_start] = true,
		[buff_proc_events.on_wield] = true,
	},
	conditional_stat_buffs_func = ConditionalFunctions.is_item_slot_wielded,
}
templates.windup_increases_damage_on_sprint_child = {
	class_name = "buff",
	hide_icon_in_hud = true,
	max_stacks = 3,
	predicted = false,
	stack_offset = -1,
	conditional_stat_buffs = {
		[buff_stat_buffs.melee_heavy_damage] = 0.08,
	},
	conditional_stat_buffs_func = ConditionalFunctions.is_item_slot_wielded,
}
templates.windup_increases_power_default_three_steps_parent = {
	allow_proc_while_active = true,
	child_buff_template = "windup_increases_power_default_three_steps_child",
	class_name = "weapon_trait_parent_proc_buff",
	description = "Windup Desc",
	display_description = "loc_weapon_keyword_heavy_windup_mouseover",
	display_title = "loc_weapon_keyword_heavy_windup",
	hud_icon = "content/ui/textures/icons/buffs/hud/weapons/weapon_wind_up_power_hud",
	max_stacks = 3,
	predicted = false,
	show_in_hud_if_slot_is_wielded = true,
	stack_offset = -1,
	stacks_to_remove = 3,
	title = "Windup",
	proc_events = {
		[buff_proc_events.on_windup_trigger] = 1,
		[buff_proc_events.on_sweep_finish] = 1,
		[buff_proc_events.on_action_start] = 1,
		[buff_proc_events.on_wield] = 1,
	},
	specific_check_proc_funcs = {
		[buff_proc_events.on_windup_trigger] = function (params, template_data, template_context)
			return ConditionalFunctions.is_item_slot_wielded(template_data, template_context)
		end,
		[buff_proc_events.on_action_start] = function (params, template_data, template_context)
			local action_settings = params.action_settings
			local kind = action_settings.kind

			return not windup_increases_power_valid_actions[kind]
		end,
	},
	add_child_proc_events = {
		[buff_proc_events.on_windup_trigger] = 1,
	},
	clear_child_stacks_proc_events = {
		[buff_proc_events.on_sweep_finish] = true,
		[buff_proc_events.on_action_start] = true,
		[buff_proc_events.on_wield] = true,
	},
	conditional_stat_buffs_func = ConditionalFunctions.is_item_slot_wielded,
}
templates.windup_increases_power_default_three_steps_child = {
	class_name = "buff",
	hide_icon_in_hud = true,
	max_stacks = 3,
	predicted = false,
	stack_offset = -1,
	conditional_stat_buffs = {
		[buff_stat_buffs.melee_power_level_modifier] = 0.125,
	},
	conditional_stat_buffs_func = ConditionalFunctions.is_item_slot_wielded,
}
templates.windup_increases_special_power_default_parent = {
	allow_proc_while_active = true,
	child_buff_template = "windup_increases_special_power_default_child",
	class_name = "weapon_trait_parent_proc_buff",
	description = "Windup Desc",
	display_description = "loc_weapon_keyword_heavy_special_windup_mouseover",
	display_title = "loc_weapon_keyword_heavy_special_windup",
	hud_icon = "content/ui/textures/icons/buffs/hud/weapons/weapon_wind_up_power_hud",
	max_stacks = 4,
	predicted = false,
	show_in_hud_if_slot_is_wielded = true,
	stack_offset = -1,
	stacks_to_remove = 4,
	title = "Windup",
	proc_events = {
		[buff_proc_events.on_windup_trigger] = 1,
		[buff_proc_events.on_sweep_finish] = 1,
		[buff_proc_events.on_action_start] = 1,
		[buff_proc_events.on_wield] = 1,
	},
	specific_check_proc_funcs = {
		[buff_proc_events.on_windup_trigger] = function (params, template_data, template_context)
			return ConditionalFunctions.is_item_slot_wielded(template_data, template_context) and ConditionalFunctions.melee_weapon_special_active(template_data, template_context)
		end,
		[buff_proc_events.on_action_start] = function (params, template_data, template_context)
			local action_settings = params.action_settings
			local kind = action_settings.kind

			return not windup_increases_power_valid_actions[kind]
		end,
	},
	add_child_proc_events = {
		[buff_proc_events.on_windup_trigger] = 1,
	},
	clear_child_stacks_proc_events = {
		[buff_proc_events.on_sweep_finish] = true,
		[buff_proc_events.on_action_start] = true,
		[buff_proc_events.on_wield] = true,
	},
	conditional_stat_buffs_func = ConditionalFunctions.is_item_slot_wielded and ConditionalFunctions.melee_weapon_special_active,
}
templates.windup_increases_special_power_default_child = {
	class_name = "buff",
	hide_icon_in_hud = true,
	max_stacks = 4,
	predicted = false,
	stack_offset = -1,
	conditional_stat_buffs = {
		[buff_stat_buffs.melee_power_level_modifier] = 0.125,
	},
	conditional_stat_buffs_func = ConditionalFunctions.is_item_slot_wielded and ConditionalFunctions.melee_weapon_special_active,
}
templates.melee_power_bonus_scaled_on_special_charges = {
	class_name = "buff",
	description = "Gain Melee Power Bonus, scaling on available Special charges.",
	display_description = "loc_weapon_keyword_melee_power_bonus_scaled_on_special_charges_mouseover",
	display_title = "loc_weapon_keyword_melee_power_bonus_scaled_on_special_charges",
	hud_icon = "content/ui/textures/icons/buffs/hud/weapons/weapon_melee_power_bonus_scaled_on_special_charge_hud",
	melee_power_level_modifier_per_charge = 0.05,
	predicted = false,
	show_in_hud_if_slot_is_wielded = true,
	title = "Power Overwhelming",
	stat_buffs = {
		[buff_stat_buffs.melee_power_level_modifier] = 1,
	},
	stat_buff_multipliers = {
		[buff_stat_buffs.melee_power_level_modifier] = function (template_data, template_context)
			local inventory_component = template_data.inventory_component
			local wielded_slot = inventory_component.wielded_slot

			if wielded_slot == "none" or not ConditionalFunctions.is_item_slot_wielded(template_data, template_context) then
				return 0
			end

			local slot_inventory_component = template_data.slot_inventory_component
			local num_special_charges = slot_inventory_component.num_special_charges

			return num_special_charges * template_context.template.melee_power_level_modifier_per_charge
		end,
	},
	check_active_func = function (template_data, template_context)
		local slot_inventory_component = template_data.slot_inventory_component
		local num_special_charges = slot_inventory_component.num_special_charges

		return num_special_charges > 0
	end,
	visual_stack_count = function (template_data, template_context)
		local slot_inventory_component = template_data.slot_inventory_component
		local num_special_charges = slot_inventory_component.num_special_charges

		return num_special_charges
	end,
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local item_slot_name = template_context.item_slot_name
		local unit_data_extension = ScriptUnit.extension(unit, "unit_data_system")

		template_data.inventory_component = unit_data_extension:read_component("inventory")
		template_data.slot_inventory_component = unit_data_extension:read_component(item_slot_name)
	end,
}
templates.powermaul_inherent_damage_bonus_vs_electrocuted = {
	class_name = "proc_buff",
	force_predicted_proc = true,
	hide_icon_in_hud = true,
	predicted = false,
	proc_events = {
		[buff_proc_events.on_sweep_start] = 1,
		[buff_proc_events.on_sweep_finish] = 1,
		[buff_proc_events.on_action_finish] = 1,
	},
	specific_proc_func = {
		on_sweep_start = function (params, template_data, template_context)
			template_data.active = true
		end,
		on_sweep_finish = function (params, template_data, template_context)
			template_data.active = false
		end,
		on_action_finish = function (params, template_data, template_context)
			template_data.active = false
		end,
	},
	conditional_stat_buffs = {
		[buff_stat_buffs.damage_vs_electrocuted] = 0.1,
	},
	conditional_stat_buffs_func = ConditionalFunctions.all(ConditionalFunctions.is_item_slot_wielded, function (template_data, template_context)
		return template_data.active
	end),
}
templates.phosphor_burn_on_ranged = {
	class_name = "proc_buff",
	predicted = false,
	proc_events = {
		[buff_proc_events.on_hit] = 1,
	},
	target_buff_data = {
		internal_buff_name = "phosphor_burn",
		max_stacks = 1,
		num_stacks_on_proc = 1,
	},
	conditional_proc_func = ConditionalFunctions.is_item_slot_wielded,
	check_proc_func = CheckProcFunctions.all(CheckProcFunctions.on_item_match, CheckProcFunctions.on_ranged_hit, CheckProcFunctions.on_damaging_attack_result),
	start_func = BuffUtils.add_debuff_on_hit_start,
	proc_func = BuffUtils.add_debuff_on_hit_proc,
}
templates.phosphor_rending_on_ranged = {
	class_name = "proc_buff",
	predicted = false,
	proc_events = {
		[buff_proc_events.on_hit] = 1,
	},
	target_buff_data = {
		internal_buff_name = "phosphor_rending_debuff",
		max_stacks = 1,
		num_stacks_on_proc = 1,
	},
	conditional_proc_func = ConditionalFunctions.is_item_slot_wielded,
	check_proc_func = CheckProcFunctions.all(CheckProcFunctions.on_item_match, CheckProcFunctions.on_ranged_hit, CheckProcFunctions.on_damaging_attack_result),
	start_func = BuffUtils.add_debuff_on_hit_start,
	proc_func = BuffUtils.add_debuff_on_hit_proc,
}
templates.phosphor_rending_debuff = {
	class_name = "buff",
	duration = 20,
	max_stacks = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	stat_buffs = {
		[buff_stat_buffs.rending_multiplier] = 0.15,
	},
}
templates.phosphor_burn = {
	buff_id = "phosphor_burn",
	class_name = "interval_buff",
	duration = 20,
	interval = 0.55,
	interval_stack_removal = true,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	keywords = {
		buff_keywords.burning,
	},
	stat_buffs = {
		[buff_stat_buffs.hit_mass_multiplier_vs_melee] = 0.55,
		[buff_stat_buffs.hit_mass_multiplier_vs_ranged] = 0.55,
	},
	interval_func = function (template_data, template_context, template)
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local damage_template = DamageProfileTemplates.phosphor_burning
			local stack_multiplier = template_context.stack_count / template.max_stacks
			local smoothstep_multiplier = stack_multiplier * stack_multiplier * (3 - 2 * stack_multiplier)
			local power_level = smoothstep_multiplier * 500
			local owner_unit = template_context.is_server and template_context.owner_unit
			local source_item = template_context.is_server and template_context.source_item

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.burning, "attacking_unit", owner_unit, "item", source_item, "attack_type", attack_types.buff)
		end
	end,
	minion_effects = minion_burning_buff_effects.phosphor,
}

local BREEDS_TO_RESTRICT_RANGED_COMBAT_RANGE = {
	cultist_assault = true,
	renegade_assault = true,
	renegade_plasma_gunner = true,
	renegade_shocktrooper = true,
}

templates.minion_weapon_malfunction = {
	class_name = "buff",
	predicted = false,
	minion_effects = {
		node_effects = {
			{
				node_name = "j_head",
				vfx = {
					orphaned_policy = "stop",
					particle_effect = "content/fx/particles/enemies/buff_taunted_malfunction",
					stop_type = "destroy",
				},
				sfx = {
					looping_wwise_start_event = "wwise/events/player/play_player_ability_weapon_malfunction",
					looping_wwise_stop_event = "wwise/events/player/stop_player_ability_weapon_malfunction",
				},
			},
			{
				node_name = "j_righthand",
				vfx = {
					orphaned_policy = "stop",
					particle_effect = "content/fx/particles/enemies/buff_weapon_malfunction_humanoid",
					stop_type = "destroy",
				},
			},
		},
		material_vector = {
			name = "stimmed_color",
			value = {
				0.075,
				0.005,
				0,
			},
			priority = minion_effects_priorities.player_effects,
		},
	},
	keywords = {
		buff_keywords.weapon_malfunction,
	},
}
templates.minion_weapon_malfunction_ogryn = table.clone(templates.minion_weapon_malfunction)
templates.minion_weapon_malfunction_ogryn.minion_effects = {
	node_effects = {
		{
			node_name = "j_head",
			vfx = {
				orphaned_policy = "stop",
				particle_effect = "content/fx/particles/enemies/buff_taunted_malfunction",
				stop_type = "destroy",
			},
			sfx = {
				looping_wwise_start_event = "wwise/events/player/play_player_ability_weapon_malfunction",
				looping_wwise_stop_event = "wwise/events/player/stop_player_ability_weapon_malfunction",
			},
		},
		{
			node_name = "j_righthand",
			vfx = {
				orphaned_policy = "stop",
				particle_effect = "content/fx/particles/enemies/buff_weapon_malfunction_ogryn",
				stop_type = "destroy",
			},
		},
	},
	material_vector = {
		name = "stimmed_color",
		value = {
			0.075,
			0.005,
			0,
		},
		priority = minion_effects_priorities.player_effects,
	},
}
templates.minion_weapon_malfunction_restricted_ranged_combat = table.clone(templates.minion_weapon_malfunction)
templates.minion_weapon_malfunction_restricted_ranged_combat.buff_id = nil
templates.minion_weapon_malfunction_restricted_ranged_combat.unique_buff_id = nil
templates.minion_weapon_malfunction_restricted_ranged_combat.max_stacks = 1
templates.minion_weapon_malfunction_restricted_ranged_combat.max_stacks_cap = 1
templates.minion_weapon_malfunction_restricted_ranged_combat.duration = 12
templates.minion_weapon_malfunction_restricted_ranged_combat.refresh_duration_on_stack = true
templates.minion_weapon_malfunction_restricted_ranged_combat.minion_effects = {
	node_effects = {
		{
			node_name = "j_head",
			vfx = {
				orphaned_policy = "stop",
				particle_effect = "content/fx/particles/enemies/buff_taunted_malfunction",
				stop_type = "destroy",
			},
			sfx = {
				looping_wwise_start_event = "wwise/events/player/play_player_ability_weapon_malfunction",
				looping_wwise_stop_event = "wwise/events/player/stop_player_ability_weapon_malfunction",
			},
		},
	},
	material_vector = {
		name = "stimmed_color",
		value = {
			0.075,
			0.005,
			0,
		},
		priority = minion_effects_priorities.player_effects,
	},
}

templates.minion_weapon_malfunction_restricted_ranged_combat.start_func = function (template_data, template_context)
	if not template_context.is_server then
		return
	end

	local unit = template_context.unit
	local blackboard = BLACKBOARDS[unit]
	local has_behavior_component = Blackboard.has_component(blackboard, "behavior")

	if has_behavior_component then
		local behavior_component = Blackboard.write_component(blackboard, "behavior")

		behavior_component.restricted_combat_range = "range"
		template_data.behavior_component = behavior_component
	end
end

templates.minion_weapon_malfunction_restricted_ranged_combat.stop_func = function (template_data, template_context)
	if not template_context.is_server then
		return
	end

	local unit = template_context.unit

	if template_data.behavior_component and HEALTH_ALIVE[unit] then
		template_data.behavior_component.restricted_combat_range = ""
	end

	template_data.behavior_component = nil
end

templates.cryptic_electrocution_default = {
	buff_id = "shock_grenade_shock",
	class_name = "interval_buff",
	duration = 3,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	start_interval_on_apply = true,
	start_with_frame_offset = true,
	keywords = {
		buff_keywords.electrocuted,
		buff_keywords.shock_grenade_shock,
	},
	interval = {
		0.3,
		0.8,
	},
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local unit_data = ScriptUnit.has_extension(unit, "unit_data_system")
		local breed = unit_data and unit_data:breed()
		local is_poxwalker_bomber = breed and breed.tags and breed.name == "chaos_poxwalker_bomber"

		template_data.is_poxwalker_bomber = is_poxwalker_bomber
	end,
	interval_func = function (template_data, template_context, template, dt, t)
		local is_server = template_context.is_server

		if not is_server then
			return
		end

		local unit = template_context.unit
		local is_staggered_poxwalker_bomber = template_data.is_poxwalker_bomber and MinionState.is_staggered(unit)

		if HEALTH_ALIVE[unit] and not is_staggered_poxwalker_bomber then
			local damage_template = DamageProfileTemplates.shock_grenade_stun_interval
			local owner_unit = template_context.owner_unit
			local power_level = DEFAULT_POWER_LEVEL
			local random_radians = math.random_range(0, PI_2)
			local attack_direction = Vector3(math.sin(random_radians), math.cos(random_radians), 0)

			attack_direction = Vector3.normalize(attack_direction)

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.electrocution, "attack_type", attack_types.buff, "attacking_unit", HEALTH_ALIVE[owner_unit] and owner_unit, "attack_direction", attack_direction)
		end
	end,
	minion_effects = {
		node_effects = {
			{
				node_name = "j_spine",
				vfx = {
					material_emission = false,
					orphaned_policy = "destroy",
					particle_effect = "content/fx/particles/enemies/buff_stummed",
					stop_type = "stop",
				},
			},
		},
	},
}
templates.arc_spread_target = _shock_effect_buff_generator(5, "content/fx/particles/enemies/buff_arclightning")
templates.arc_spread_target.keywords = {
	buff_keywords.electrocuted_arc,
}
templates.arc_grenade_spread_target = _shock_effect_buff_generator(10, "content/fx/particles/enemies/buff_arclightning")
templates.arc_grenade_spread_target.keywords = {
	buff_keywords.electrocuted_arc_grenade,
}
templates.arc_grenade_electrocution = {
	buff_id = "shock_grenade_shock",
	class_name = "interval_buff",
	duration = 1.1,
	interval = 0.2,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = false,
	start_interval_on_apply = true,
	start_with_frame_offset = true,
	keywords = {
		buff_keywords.electrocuted,
		buff_keywords.shock_grenade_shock,
	},
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local unit_data = ScriptUnit.has_extension(unit, "unit_data_system")
		local breed = unit_data and unit_data:breed()
		local is_poxwalker_bomber = breed and breed.tags and breed.name == "chaos_poxwalker_bomber"

		template_data.is_poxwalker_bomber = is_poxwalker_bomber
	end,
	interval_func = function (template_data, template_context, template, dt, t)
		local is_server = template_context.is_server

		if not is_server then
			return
		end

		local unit = template_context.unit
		local is_staggered_poxwalker_bomber = template_data.is_poxwalker_bomber and MinionState.is_staggered(unit)

		if HEALTH_ALIVE[unit] and not is_staggered_poxwalker_bomber then
			local damage_template = DamageProfileTemplates.cryptic_arc_grenade_shock_damage
			local owner_unit = template_context.owner_unit
			local power_level = DEFAULT_POWER_LEVEL
			local random_radians = math.random_range(0, PI_2)
			local attack_direction = Vector3(math.sin(random_radians), math.cos(random_radians), 0)

			attack_direction = Vector3.normalize(attack_direction)

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.electrocution, "attack_type", attack_types.buff, "attacking_unit", HEALTH_ALIVE[owner_unit] and owner_unit, "attack_direction", attack_direction)
		end
	end,
	minion_effects = {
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
					looping_wwise_start_event = "wwise/events/weapon/play_psyker_chain_lightning_hit",
					looping_wwise_stop_event = "wwise/events/weapon/stop_psyker_chain_lightning_hit",
				},
			},
		},
	},
}
templates.discharge_arc_electrocution = {
	buff_id = "shock_grenade_shock",
	class_name = "interval_buff",
	duration = 0.5,
	interval = 0.2,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = false,
	start_interval_on_apply = true,
	start_with_frame_offset = true,
	keywords = {
		buff_keywords.electrocuted,
		buff_keywords.shock_grenade_shock,
	},
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local unit_data = ScriptUnit.has_extension(unit, "unit_data_system")
		local breed = unit_data and unit_data:breed()
		local is_poxwalker_bomber = breed and breed.tags and breed.name == "chaos_poxwalker_bomber"

		template_data.is_poxwalker_bomber = is_poxwalker_bomber
	end,
	interval_func = function (template_data, template_context, template, dt, t)
		local is_server = template_context.is_server

		if not is_server then
			return
		end

		local unit = template_context.unit
		local is_staggered_poxwalker_bomber = template_data.is_poxwalker_bomber and MinionState.is_staggered(unit)

		if HEALTH_ALIVE[unit] and not is_staggered_poxwalker_bomber then
			local damage_template = DamageProfileTemplates.cryptic_arc_shock_damage
			local owner_unit = template_context.owner_unit
			local power_level = 125
			local random_radians = math.random_range(0, PI_2)
			local attack_direction = Vector3(math.sin(random_radians), math.cos(random_radians), 0)

			attack_direction = Vector3.normalize(attack_direction)

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.electrocution, "attack_type", attack_types.buff, "attacking_unit", HEALTH_ALIVE[owner_unit] and owner_unit, "attack_direction", attack_direction)
		end
	end,
	minion_effects = {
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
					looping_wwise_start_event = "wwise/events/weapon/play_psyker_chain_lightning_hit",
					looping_wwise_stop_event = "wwise/events/weapon/stop_psyker_chain_lightning_hit",
				},
			},
		},
	},
}
templates.force_field_arc_electrocution = {
	buff_id = "shock_grenade_shock",
	class_name = "interval_buff",
	duration = 0.5,
	interval = 0.2,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = false,
	start_interval_on_apply = true,
	start_with_frame_offset = true,
	keywords = {
		buff_keywords.electrocuted,
		buff_keywords.shock_grenade_shock,
	},
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local unit_data = ScriptUnit.has_extension(unit, "unit_data_system")
		local breed = unit_data and unit_data:breed()
		local is_poxwalker_bomber = breed and breed.tags and breed.name == "chaos_poxwalker_bomber"

		template_data.is_poxwalker_bomber = is_poxwalker_bomber
	end,
	interval_func = function (template_data, template_context, template, dt, t)
		local is_server = template_context.is_server

		if not is_server then
			return
		end

		local unit = template_context.unit
		local is_staggered_poxwalker_bomber = template_data.is_poxwalker_bomber and MinionState.is_staggered(unit)

		if HEALTH_ALIVE[unit] and not is_staggered_poxwalker_bomber then
			local damage_template = DamageProfileTemplates.cryptic_arc_shock_damage
			local owner_unit = template_context.owner_unit
			local power_level = 125
			local random_radians = math.random_range(0, PI_2)
			local attack_direction = Vector3(math.sin(random_radians), math.cos(random_radians), 0)

			attack_direction = Vector3.normalize(attack_direction)

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.electrocution, "attack_type", attack_types.buff, "attacking_unit", HEALTH_ALIVE[owner_unit] and owner_unit, "attack_direction", attack_direction)
		end
	end,
	minion_effects = {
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
					looping_wwise_start_event = "wwise/events/weapon/play_psyker_chain_lightning_hit",
					looping_wwise_stop_event = "wwise/events/weapon/stop_psyker_chain_lightning_hit",
				},
			},
		},
	},
}
templates.arc_ability_spread_target = _shock_effect_buff_generator(5, "content/fx/particles/enemies/buff_arclightning")
templates.arc_ability_spread_target.keywords = {
	buff_keywords.electrocuted_arc_ability,
}
templates.cryptic_discharge_shock = {
	buff_id = "shock_grenade_shock",
	class_name = "interval_buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	start_interval_on_apply = true,
	start_with_frame_offset = true,
	keywords = {
		buff_keywords.electrocuted,
		buff_keywords.shock_grenade_shock,
	},
	interval = {
		0.3,
		0.8,
	},
	duration = cryptic_talent_settings.discharge_ability.stun_duration_base,
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local unit_data = ScriptUnit.has_extension(unit, "unit_data_system")
		local breed = unit_data and unit_data:breed()
		local is_poxwalker_bomber = breed and breed.tags and breed.name == "chaos_poxwalker_bomber"

		template_data.is_poxwalker_bomber = is_poxwalker_bomber
	end,
	interval_func = function (template_data, template_context, template, dt, t)
		local is_server = template_context.is_server

		if not is_server then
			return
		end

		local unit = template_context.unit
		local is_staggered_poxwalker_bomber = template_data.is_poxwalker_bomber and MinionState.is_staggered(unit)

		if HEALTH_ALIVE[unit] and not is_staggered_poxwalker_bomber then
			local damage_template = DamageProfileTemplates.cryptic_discharge_shock_damage
			local owner_unit = template_context.owner_unit
			local power_level = DEFAULT_POWER_LEVEL
			local random_radians = math.random_range(0, PI_2)
			local attack_direction = Vector3(math.sin(random_radians), math.cos(random_radians), 0)

			attack_direction = Vector3.normalize(attack_direction)

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.electrocution, "attack_type", attack_types.buff, "attacking_unit", HEALTH_ALIVE[owner_unit] and owner_unit, "attack_direction", attack_direction)
		end
	end,
	minion_effects = {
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
					looping_wwise_start_event = "wwise/events/weapon/play_psyker_chain_lightning_hit",
					looping_wwise_stop_event = "wwise/events/weapon/stop_psyker_chain_lightning_hit",
				},
			},
		},
	},
}
templates.cryptic_discharge_weapon_shock = {
	buff_id = "shock_grenade_shock",
	class_name = "interval_buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	start_interval_on_apply = true,
	start_with_frame_offset = true,
	keywords = {
		buff_keywords.electrocuted,
	},
	interval = {
		0.3,
		0.8,
	},
	duration = cryptic_talent_settings.discharge_ability.stun_duration_weapon,
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local unit_data = ScriptUnit.has_extension(unit, "unit_data_system")
		local breed = unit_data and unit_data:breed()
		local is_poxwalker_bomber = breed and breed.tags and breed.name == "chaos_poxwalker_bomber"

		template_data.is_poxwalker_bomber = is_poxwalker_bomber
	end,
	interval_func = function (template_data, template_context, template, dt, t)
		local is_server = template_context.is_server

		if not is_server then
			return
		end

		local unit = template_context.unit
		local is_staggered_poxwalker_bomber = template_data.is_poxwalker_bomber and MinionState.is_staggered(unit)

		if HEALTH_ALIVE[unit] and not is_staggered_poxwalker_bomber then
			local damage_template = DamageProfileTemplates.cryptic_discharge_weapon_shock
			local owner_unit = template_context.owner_unit
			local power_level = DEFAULT_POWER_LEVEL
			local random_radians = math.random_range(0, PI_2)
			local attack_direction = Vector3(math.sin(random_radians), math.cos(random_radians), 0)

			attack_direction = Vector3.normalize(attack_direction)

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.electrocution, "attack_type", attack_types.buff, "attacking_unit", HEALTH_ALIVE[owner_unit] and owner_unit, "attack_direction", attack_direction)
		end
	end,
	minion_effects = {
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
					looping_wwise_start_event = "wwise/events/weapon/play_psyker_chain_lightning_hit",
					looping_wwise_stop_event = "wwise/events/weapon/stop_psyker_chain_lightning_hit",
				},
			},
		},
	},
}
templates.dauntless_whip_electrocution = {
	class_name = "interval_buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = false,
	start_interval_on_apply = true,
	start_with_frame_offset = true,
	keywords = {
		buff_keywords.electrocuted,
	},
	interval = dauntless_talent_settings.abilities.whip.shocking.interval,
	duration = dauntless_talent_settings.abilities.whip.shocking.duration,
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local unit_data = ScriptUnit.has_extension(unit, "unit_data_system")
		local breed = unit_data and unit_data:breed()
		local is_poxwalker_bomber = breed and breed.tags and breed.name == "chaos_poxwalker_bomber"

		template_data.is_poxwalker_bomber = is_poxwalker_bomber
	end,
	interval_func = function (template_data, template_context, template, dt, t)
		local is_server = template_context.is_server

		if not is_server then
			return
		end

		local unit = template_context.unit
		local is_staggered_poxwalker_bomber = template_data.is_poxwalker_bomber and MinionState.is_staggered(unit)

		if HEALTH_ALIVE[unit] and not is_staggered_poxwalker_bomber then
			local damage_template = DamageProfileTemplates.dauntless_whip_electrocution
			local owner_unit = template_context.owner_unit
			local power_level = DEFAULT_POWER_LEVEL
			local random_radians = math.random_range(0, PI_2)
			local attack_direction = Vector3(math.sin(random_radians), math.cos(random_radians), 0)

			attack_direction = Vector3.normalize(attack_direction)

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.electrocution, "attack_type", attack_types.buff, "attacking_unit", HEALTH_ALIVE[owner_unit] and owner_unit, "attack_direction", attack_direction)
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
					looping_wwise_start_event = "wwise/events/weapon/play_psyker_chain_lightning_hit",
					looping_wwise_stop_event = "wwise/events/weapon/stop_psyker_chain_lightning_hit",
				},
			},
		},
	},
}
templates.dauntless_whip_electrocution_upgraded = table.clone(templates.dauntless_whip_electrocution)
templates.dauntless_whip_electrocution_upgraded.duration = dauntless_talent_settings.abilities.whip_shock_upgrade.duration

local HOLY_MAX_DURATION = 20
local HOLY_MAX_STACKS = 20
local HOLY_INTERVAL = 0.4
local HOLY_STACK_ADDED_SFX = "wwise/events/weapon/play_enemy_holy_damage"

templates.holy = {
	buff_id = nil,
	class_name = "interval_buff",
	damage_percentage = 0.025,
	interval_stack_removal = true,
	max_power_level = 200,
	predicted = false,
	refresh_duration_on_stack = true,
	target = buff_targets.minion_only,
	keywords = {
		buff_keywords.burning,
	},
	conditional_infinite_duration_func = function (template, template_data, template_context, t, dt)
		return template_context.buff_extension and template_context.buff_extension:has_keyword(buff_keywords.infinite_holy_debuff) or false
	end,
	duration = HOLY_MAX_DURATION / HOLY_MAX_STACKS,
	interval = HOLY_MAX_DURATION / HOLY_MAX_STACKS,
	attack_interval = HOLY_INTERVAL,
	max_stacks = HOLY_MAX_STACKS,
	max_stacks_cap = HOLY_MAX_STACKS,
	start_func = function (template_data, template_context)
		template_data.start_time = FixedFrame.get_latest_fixed_time()
		template_data.attack_interval = template_context.template.attack_interval
		template_data.damage_percentage = template_context.template.damage_percentage
		template_data.max_power_level = template_context.template.max_power_level
		template_data.last_played_stack_added_sound_t = 0

		if not DEDICATED_SERVER then
			local wwise_world = template_context.wwise_world
			local node_index = Unit.node(template_context.unit, "j_spine")
			local node_position = Unit.world_position(template_context.unit, node_index)
			local wwise_source_id = WwiseWorld.make_manual_source(wwise_world, node_position, Quaternion.identity())

			WwiseWorld.trigger_resource_event(wwise_world, HOLY_STACK_ADDED_SFX, wwise_source_id)

			template_data.wwise_source_id = wwise_source_id
		end
	end,
	stop_func = function (template_data, template_context)
		if not DEDICATED_SERVER then
			local wwise_world = template_context.wwise_world

			WwiseWorld.destroy_manual_source(wwise_world, template_data.wwise_source_id)
		end
	end,
	refresh_func = function (template_data, template_context, t, previous_stack_count)
		if t <= template_data.last_played_stack_added_sound_t or DEDICATED_SERVER then
			return
		end

		local wwise_world = template_context.wwise_world
		local node_index = Unit.node(template_context.unit, "j_spine")
		local node_position = Unit.world_position(template_context.unit, node_index)

		WwiseWorld.set_source_position(wwise_world, template_data.wwise_source_id, node_position)
		WwiseWorld.trigger_resource_event(wwise_world, HOLY_STACK_ADDED_SFX, template_data.wwise_source_id)

		template_data.last_played_stack_added_sound_t = t
	end,
	interval_func = function (template_data, template_context, template)
		if not template_context.is_server then
			return
		end

		local unit = template_context.unit
		local health_extension = ScriptUnit.has_extension(unit, "health_system")

		if HEALTH_ALIVE[unit] and health_extension then
			local damage_template = DamageProfileTemplates.dauntless_holy_damage
			local damage_type = damage_types.holy
			local owner_unit = template_context.is_server and template_context.owner_unit
			local source_item = template_context.is_server and template_context.source_item
			local unit_current_health = health_extension:current_health()
			local scaling_power_level = unit_current_health * template_data.damage_percentage
			local power_level = math.clamp(scaling_power_level, 0, template_data.max_power_level)

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_type, "attacking_unit", owner_unit, "item", source_item, "attack_type", attack_types.buff)
		end
	end,
	minion_effects = minion_burning_buff_effects.holy,
}
templates.dauntless_in_holy_vapor = {
	class_name = "interval_buff",
	duration = nil,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	skip_tactical_overlay = true,
	interval = TalentSettings.dauntless.abilities.holy_grenade.interval,
	holy_max_stacks = TalentSettings.dauntless.abilities.holy_grenade.max_stacks,
	holy_stacks_to_add = TalentSettings.dauntless.abilities.holy_grenade.stacks_to_add,
	conditional_keywords = {
		buff_keywords.concealed,
		buff_keywords.hud_nameplates_disabled,
	},
	start_func = function (template_data, template_context)
		local owner_player = template_context.owner_player
		local player_unit = owner_player and owner_player.player_unit
		local talent_extension = ScriptUnit.has_extension(player_unit, "talent_system")

		template_data.dauntless_holy_grenade_smoke = talent_extension and talent_extension:has_special_rule(special_rules.dauntless_holy_grenade_smoke)
	end,
	conditional_keywords_func = function (template_data, template_context)
		return template_data.dauntless_holy_grenade_smoke
	end,
	interval_func = function (template_data, template_context, template)
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local t = FixedFrame.get_latest_fixed_time()
			local buff_extension = template_context.buff_extension
			local buff_to_add = "holy"

			if buff_extension then
				local holy_max_stacks = template_context.template.holy_max_stacks
				local holy_stacks_to_add = template_context.template.holy_stacks_to_add
				local current_stacks = template_context.buff_extension:current_stacks(buff_to_add)

				if current_stacks < holy_max_stacks then
					buff_extension:add_internally_controlled_buff_with_stacks(buff_to_add, holy_stacks_to_add, t, "owner_unit", template_context.owner_unit)
				elseif current_stacks == holy_max_stacks then
					buff_extension:refresh_duration_of_stacking_buff(buff_to_add, t)
				end
			end
		end
	end,
}
templates.dauntless_left_holy_vapor = {
	class_name = "buff",
	duration = 0.5,
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_ability_holy_grenade_smoke",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_ability",
	hud_priority = 1,
	is_negative = false,
	max_stacks = 1,
	predicted = false,
	skip_tactical_overlay = true,
	target = buff_targets.player_only,
	conditional_keywords = {
		buff_keywords.concealed,
		buff_keywords.hud_nameplates_disabled,
	},
	start_func = function (template_data, template_context)
		local owner_player = template_context.owner_player
		local player_unit = owner_player and owner_player.player_unit
		local talent_extension = ScriptUnit.has_extension(player_unit, "talent_system")

		template_data.dauntless_holy_grenade_smoke = talent_extension and talent_extension:has_special_rule(special_rules.dauntless_holy_grenade_smoke)
	end,
	conditional_keywords_func = function (template_data, template_context)
		return template_data.dauntless_holy_grenade_smoke
	end,
}
templates.burn_scaled_on_special_charges = {
	class_name = "proc_buff",
	description = "Melee hits inflict Burn, scaling with Special charges.",
	force_predicted_proc = true,
	hud_icon = "content/ui/textures/icons/traits/weapon_trait_230",
	modifier_per_charge = 0.025,
	predicted = false,
	show_in_hud_if_slot_is_wielded = true,
	title = "Stoke the Flames",
	proc_events = {
		[buff_proc_events.on_hit] = 1,
	},
	target_buff_data = {
		internal_buff_name = "flamer_assault",
		max_stacks = 12,
		num_stacks_on_proc = 1,
	},
	conditional_proc_func = ConditionalFunctions.is_item_slot_wielded,
	check_proc_func = CheckProcFunctions.all(CheckProcFunctions.on_item_match, CheckProcFunctions.on_melee_hit, CheckProcFunctions.on_damaging_attack_result),
	start_func = BuffUtils.add_debuff_on_hit_start,
	proc_func = BuffUtils.add_debuff_on_hit_proc,
	num_stacks_on_proc_func = function (t, params, template_data, template_context)
		local inventory_component = template_data.inventory_component
		local wielded_slot = inventory_component.wielded_slot

		if wielded_slot == "none" or not ConditionalFunctions.is_item_slot_wielded(template_data, template_context) then
			return 0
		end

		local unit = template_context.unit
		local item_slot_name = template_context.item_slot_name
		local unit_data_extension = ScriptUnit.extension(unit, "unit_data_system")
		local slot_inventory_component = unit_data_extension:read_component(item_slot_name)
		local num_special_charges = slot_inventory_component.num_special_charges

		return math.floor(num_special_charges * template_context.template.modifier_per_charge)
	end,
}
templates.burn_on_special_hit = {
	class_name = "proc_buff",
	force_predicted_proc = true,
	hide_icon_in_hud = true,
	predicted = false,
	proc_events = {
		[buff_proc_events.on_hit] = 1,
	},
	target_buff_data = {
		internal_buff_name = "flamer_assault",
		max_stacks = 12,
		num_stacks_on_proc = 1,
	},
	conditional_proc_func = ConditionalFunctions.is_item_slot_wielded,
	check_proc_func = function (params, template_data, template_context, t)
		local damage_profile = params.damage_profile
		local is_special = damage_profile and damage_profile.weapon_special

		return is_special
	end,
	start_func = BuffUtils.add_debuff_on_hit_start,
	proc_func = BuffUtils.add_debuff_on_hit_proc,
}
templates.melee_power_bonus_on_block = {
	active_duration = 0.65,
	class_name = "proc_buff",
	description = "Gain Melee Strength bonus after Block for a short period of time.",
	display_description = "loc_weapon_keyword_melee_power_bonus_on_block_mouseover",
	display_title = "loc_weapon_keyword_melee_power_bonus_on_block",
	force_predicted_proc = true,
	hud_icon = "content/ui/textures/icons/buffs/hud/weapons/weapon_melee_power_bonus_on_block_hud",
	predicted = false,
	show_in_hud_if_slot_is_wielded = true,
	title = "Riposte",
	proc_events = {
		[buff_proc_events.on_block] = 1,
	},
	proc_stat_buffs = {
		[buff_stat_buffs.melee_power_level_modifier] = 0.25,
	},
	conditional_proc_func = ConditionalFunctions.is_item_slot_wielded,
}
templates.melee_power_bonus_on_bless = {
	class_name = "buff",
	description = "Gain Melee Strength, Block Cost Reduction, Damage against Infested and Damage against Unyielding for a duration on Special action.",
	display_description = "loc_weapon_keyword_melee_power_bonus_on_bless_mouseover",
	display_title = "loc_weapon_keyword_melee_power_bonus_on_bless",
	duration = 40,
	hud_icon = "content/ui/textures/icons/buffs/hud/weapons/weapon_melee_power_bonus_on_bless_hud",
	max_stacks = 1,
	max_stacks_cap = 1,
	refresh_duration_on_stack = true,
	show_in_hud_if_slot_is_wielded = true,
	title = "Blessed Blade",
	conditional_stat_buffs = {
		[buff_stat_buffs.melee_power_level_modifier] = 0.1,
		[buff_stat_buffs.block_cost_multiplier] = 0.9,
		[buff_stat_buffs.disgustingly_resilient_damage] = 0.1,
		[buff_stat_buffs.resistant_damage] = 0.1,
	},
	conditional_stat_buffs_func = ConditionalFunctions.is_item_slot_wielded,
}
templates.block_cost_reduction_on_bless = {
	class_name = "buff",
	description = "Gain Block Cost Reduction and Block Unblockable for a duration on Special action.",
	display_description = "loc_weapon_keyword_block_cost_reduction_on_bless_mouseover",
	display_title = "loc_weapon_keyword_block_cost_reduction_on_bless",
	duration = 40,
	hud_icon = "content/ui/textures/icons/buffs/hud/weapons/weapon_block_cost_reduction_bonus_on_bless_hud",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	show_in_hud_if_slot_is_wielded = true,
	title = "Blessed Shield",
	conditional_stat_buffs = {
		[buff_stat_buffs.block_cost_multiplier] = 0.5,
		[buff_stat_buffs.push_cost_multiplier] = 0.75,
		[buff_stat_buffs.push_radius_multiplier] = 1.25,
		[buff_stat_buffs.push_impact_modifier] = 0.25,
	},
	conditional_stat_buffs_func = ConditionalFunctions.is_item_slot_wielded,
}

local function _holy_stun_effect_buff_generator(duration, optional_particle_effect_name, optional_looping_wwise_event_start, optional_looping_wwise_event_stop)
	local particle_effect_name = optional_particle_effect_name or "content/fx/particles/enemies/buff_burning"
	local looping_wwise_event_start = optional_looping_wwise_event_start or "wwise/events/weapon/play_enemy_on_fire"
	local looping_wwise_event_stop = optional_looping_wwise_event_stop or "wwise/events/weapon/stop_enemy_on_fire"

	return {
		class_name = "buff",
		max_stacks = 1,
		max_stacks_cap = 1,
		predicted = false,
		refresh_duration_on_stack = true,
		keywords = {
			buff_keywords.burning,
		},
		duration = duration,
		minion_effects = {
			node_effects = {
				{
					node_name = "j_spine",
					vfx = {
						material_emission = true,
						orphaned_policy = "destroy",
						stop_type = "stop",
						particle_effect = particle_effect_name,
					},
					sfx = {
						looping_wwise_start_event = looping_wwise_event_start,
						looping_wwise_stop_event = looping_wwise_event_stop,
					},
				},
			},
		},
	}
end

templates.holy_stun_effect = _holy_stun_effect_buff_generator(2)
templates.combatsword_shield_p1_melee_attack_speed_debuff = {
	class_name = "buff",
	duration = 6,
	max_stacks = 5,
	max_stacks_cap = 5,
	predicted = false,
	refresh_duration_on_stack = true,
	stat_buffs = {
		[buff_stat_buffs.melee_attack_speed] = -0.05,
	},
}
templates.combatsword_shield_p1_melee_attack_speed_and_damage_debuff = {
	class_name = "buff",
	duration = 6,
	max_stacks = 5,
	max_stacks_cap = 5,
	predicted = false,
	refresh_duration_on_stack = true,
	stat_buffs = {
		[buff_stat_buffs.melee_attack_speed] = -0.05,
		[buff_stat_buffs.melee_damage] = -0.04,
	},
}
templates.dauntless_holy_grenade_dot = {
	class_name = "interval_buff",
	duration = 9.5,
	interval = 0.375,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	keywords = {
		buff_keywords.bleeding,
	},
	interval_func = function (template_data, template_context, template)
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local damage_template = DamageProfileTemplates.bleeding
			local power_level = 500
			local source_item = template_context.is_server and template_context.source_item
			local owner_unit = template_context.is_server and template_context.owner_unit or template_context.unit

			Attack.execute(unit, damage_template, "power_level", power_level, "damage_type", damage_types.bleeding, "attack_type", attack_types.buff, "attacking_unit", owner_unit, "item", source_item)
		end
	end,
	minion_effects = {
		node_effects = {
			{
				node_name = "j_spine",
				vfx = {
					material_emission = true,
					orphaned_policy = "destroy",
					particle_effect = "content/fx/particles/enemies/buff_bleeding",
					stop_type = "stop",
				},
			},
		},
	},
}
templates.chainsword_2h_p2_windup_increases_special_power_default_parent = {
	allow_proc_while_active = true,
	child_buff_template = "chainsword_2h_p2_windup_increases_special_power_default_child",
	class_name = "weapon_trait_parent_proc_buff",
	description = "Windup Desc",
	display_description = "loc_weapon_keyword_heavy_special_windup_mouseover",
	display_title = "loc_weapon_keyword_heavy_special_windup",
	hud_icon = "content/ui/textures/icons/buffs/hud/weapons/weapon_wind_up_power_hud",
	max_stacks = 4,
	predicted = false,
	show_in_hud_if_slot_is_wielded = true,
	stack_offset = -1,
	stacks_to_remove = 4,
	title = "Windup",
	proc_events = {
		[buff_proc_events.on_windup_trigger] = 1,
		[buff_proc_events.on_sweep_finish] = 1,
		[buff_proc_events.on_action_start] = 1,
		[buff_proc_events.on_wield] = 1,
	},
	specific_check_proc_funcs = {
		[buff_proc_events.on_windup_trigger] = function (params, template_data, template_context)
			return ConditionalFunctions.is_item_slot_wielded(template_data, template_context) and ConditionalFunctions.melee_weapon_special_active(template_data, template_context)
		end,
		[buff_proc_events.on_action_start] = function (params, template_data, template_context)
			local action_settings = params.action_settings
			local kind = action_settings.kind

			return not windup_increases_power_valid_actions[kind]
		end,
	},
	add_child_proc_events = {
		[buff_proc_events.on_windup_trigger] = 1,
	},
	clear_child_stacks_proc_events = {
		[buff_proc_events.on_sweep_finish] = true,
		[buff_proc_events.on_action_start] = true,
		[buff_proc_events.on_wield] = true,
	},
	conditional_stat_buffs_func = ConditionalFunctions.is_item_slot_wielded and ConditionalFunctions.melee_weapon_special_active,
}
templates.chainsword_2h_p2_windup_increases_special_power_default_child = {
	class_name = "buff",
	hide_icon_in_hud = true,
	max_stacks = 4,
	predicted = false,
	stack_offset = -1,
	conditional_stat_buffs = {
		[buff_stat_buffs.melee_power_level_modifier] = 0.125,
	},
	conditional_stat_buffs_func = ConditionalFunctions.is_item_slot_wielded and ConditionalFunctions.melee_weapon_special_active,
}

return templates
