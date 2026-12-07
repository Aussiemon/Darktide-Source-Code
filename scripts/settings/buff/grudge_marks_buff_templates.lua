-- chunkname: @scripts/settings/buff/grudge_marks_buff_templates.lua

local Attack = require("scripts/utilities/attack/attack")
local AttackSettings = require("scripts/settings/damage/attack_settings")
local ArmorSettings = require("scripts/settings/damage/armor_settings")
local Blackboard = require("scripts/extension_systems/blackboard/utilities/blackboard")
local Breed = require("scripts/utilities/breed")
local BuffSettings = require("scripts/settings/buff/buff_settings")
local Catapulted = require("scripts/extension_systems/character_state_machine/character_states/utilities/catapulted")
local BurningSettings = require("scripts/settings/burning/burning_settings")
local DamageProfileTemplates = require("scripts/settings/damage/damage_profile_templates")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local EffectTemplates = require("scripts/settings/fx/effect_templates")
local FixedFrame = require("scripts/utilities/fixed_frame")
local GrudgeMarksSettings = require("scripts/settings/boss/grudge_marks/grudge_marks_settings")
local GrudgeMarksUtils = require("scripts/settings/boss/grudge_marks/grudge_marks_utils")
local Health = require("scripts/utilities/health")
local LiquidArea = require("scripts/extension_systems/liquid_area/utilities/liquid_area")
local LiquidAreaTemplates = require("scripts/settings/liquid_area/liquid_area_templates")
local MinionDeath = require("scripts/utilities/minion_death")
local MinionDifficultySettings = require("scripts/settings/difficulty/minion_difficulty_settings")
local MinionDissolveUtility = require("scripts/extension_systems/scripted_scenario/minion_dissolve_utility")
local PerceptionSettings = require("scripts/settings/perception/perception_settings")
local PlayerUnitStatus = require("scripts/utilities/attack/player_unit_status")
local Stagger = require("scripts/utilities/attack/stagger")
local StaggerSettings = require("scripts/settings/damage/stagger_settings")
local WarpCharge = require("scripts/utilities/warp_charge")
local attack_results = AttackSettings.attack_results
local attack_types = AttackSettings.attack_types
local damage_types = DamageSettings.damage_types
local keywords = BuffSettings.keywords
local minion_effects_priorities = BuffSettings.minion_effects_priorities
local proc_events = BuffSettings.proc_events
local stat_buffs = BuffSettings.stat_buffs
local aggro_states = PerceptionSettings.aggro_states
local stagger_types = StaggerSettings.stagger_types

local function _buff_settings(buff_name)
	return GrudgeMarksSettings.buffs[buff_name]
end

local _WARP_ATTACK_PROFILES = {
	daemonhost_torment_nova = true,
	daemonhost_warp_sweep = true,
}

local function _is_upfront_damage(params)
	local attack_type = params.attack_type
	local is_valid = attack_type == attack_types.melee or attack_type == attack_types.ranged or attack_type == attack_types.explosion or _WARP_ATTACK_PROFILES[params.damage_profile_name]

	return is_valid
end

local _LANDED_ATTACK_RESULTS = {
	[attack_results.damaged] = true,
	[attack_results.died] = true,
	[attack_results.knock_down] = true,
	[attack_results.toughness_absorbed] = true,
	[attack_results.toughness_absorbed_melee] = true,
	[attack_results.toughness_broken] = true,
	[attack_results.golden_health_damaged] = true,
	[attack_results.golden_health_broken] = true,
}

local function _can_proc_grudge_mark_damage(params, template_context)
	if not template_context.is_server then
		return false
	end

	local unit = template_context.unit

	if not HEALTH_ALIVE[unit] then
		return false
	end

	local damage_dealt = params.damage or 0

	if damage_dealt <= 0 then
		return false
	end

	return true
end

local _with_ground_aura = GrudgeMarksUtils.with_ground_aura

local function _avoided_damage(params, damage_taken_multiplier)
	local damage_taken = params.damage_amount or 0

	if damage_taken <= 0 or damage_taken_multiplier <= 0 then
		return 0
	end

	return damage_taken * (1 / damage_taken_multiplier - 1)
end

local _DOT_KNOCKED_DOWN_POWER_MULTIPLIER = 0.25
local _DOT_BOT_POWER_MULTIPLIER = 0.25

local function _player_scaled_dot_interval(template_data, template_context, template)
	local unit = template_context.unit

	if not HEALTH_ALIVE[unit] then
		return
	end

	local breed = template_context.breed
	local breed_type = breed and breed.breed_type
	local power_level_by_breed_type = template.power_level
	local power_level_by_challenge = breed_type and power_level_by_breed_type[breed_type] or power_level_by_breed_type.default
	local power_level = Managers.state.difficulty:get_table_entry_by_challenge(power_level_by_challenge)

	if template_context.is_player then
		local unit_data_extension = ScriptUnit.extension(unit, "unit_data_system")
		local character_state_component = unit_data_extension:read_component("character_state")

		if PlayerUnitStatus.is_knocked_down(character_state_component) then
			power_level = power_level * _DOT_KNOCKED_DOWN_POWER_MULTIPLIER
		end

		local player = Managers.state.player_unit_spawn:owner(unit)
		local is_bot = player and not player:is_human_controlled()

		if is_bot then
			power_level = power_level * _DOT_BOT_POWER_MULTIPLIER
		end
	end

	local optional_owner_unit = template_context.is_server and template_context.owner_unit or nil

	Attack.execute(unit, template.damage_template, "power_level", power_level, "damage_type", template.damage_type, "attacking_unit", optional_owner_unit)
end

local templates = {}

table.make_unique(templates)

local marked_visual_settings = _buff_settings("grudge_marked_visual")

templates.grudge_marked_visual = {
	class_name = "buff",
	max_stacks = 1,
	predicted = false,
	start_func = function (template_data, template_context)
		local world = template_context.world
		local breed = template_context.breed
		local breed_name = breed and breed.name

		template_data.attached_units = GrudgeMarksUtils.attach_units(world, template_context.unit, marked_visual_settings, breed_name)
	end,
	stop_func = function (template_data, template_context)
		GrudgeMarksUtils.destroy_attached_units(template_context.world, template_data.attached_units)

		template_data.attached_units = nil
	end,
}

local life_steal_buff_settings = _buff_settings("grudge_mark_life_steal")

templates.grudge_mark_life_steal = {
	class_name = "proc_buff",
	max_stacks = 1,
	predicted = false,
	proc_events = {
		[proc_events.on_damage_dealt] = 1,
	},
	check_proc_func = function (params)
		return _is_upfront_damage(params)
	end,
	start_func = function (template_data, template_context)
		template_data.next_beam_t_by_unit = {}
		template_data.lifesteal_multiplier = Managers.state.difficulty:get_table_entry_by_challenge(life_steal_buff_settings.lifesteal_multiplier_by_challenge)
	end,
	proc_func = function (params, template_data, template_context, t)
		if not _can_proc_grudge_mark_damage(params, template_context) then
			return
		end

		local unit = template_context.unit

		Health.add(unit, params.damage * template_data.lifesteal_multiplier, DamageSettings.heal_types.leech)

		local attacked_unit = params.attacked_unit
		local next_beam_t_by_unit = template_data.next_beam_t_by_unit
		local can_spawn_beam = ALIVE[attacked_unit] and t >= (next_beam_t_by_unit[attacked_unit] or 0)

		if not can_spawn_beam then
			return
		end

		next_beam_t_by_unit[attacked_unit] = t + life_steal_buff_settings.beam_interval

		local fx_system = Managers.state.extension:system("fx_system")
		local global_effect_id = fx_system:start_template_effect(EffectTemplates.grudge_mark_life_steal_beam, unit, nil, nil, attacked_unit)

		fx_system:release_template_effect_ownership(global_effect_id)
	end,
}
templates.grudge_mark_ranged_damage_immunity = {
	class_name = "buff",
	max_stacks = 1,
	predicted = false,
	stat_buffs = {
		[stat_buffs.ranged_damage_taken_multiplier] = _buff_settings("grudge_mark_ranged_damage_immunity").ranged_damage_taken_multiplier,
	},
}
templates.grudge_mark_stagger_immunity = {
	class_name = "buff",
	max_stacks = 1,
	predicted = false,
	keywords = {
		keywords.no_stagger,
	},
}

local regeneration_settings = _buff_settings("grudge_mark_health_regeneration")
local REGENERATION_VISUAL_SMALL = "grudge_mark_health_regeneration_visual_small"
local REGENERATION_VISUAL_LARGE = "grudge_mark_health_regeneration_visual_large"

local function _regeneration_visual_template(particle_effect)
	return {
		class_name = "buff",
		max_stacks = 1,
		predicted = false,
		minion_effects = {
			node_effects = {
				{
					node_name = "j_spine",
					vfx = {
						orphaned_policy = "destroy",
						stop_type = "stop",
						particle_effect = particle_effect,
					},
				},
			},
		},
	}
end

templates[REGENERATION_VISUAL_SMALL] = _regeneration_visual_template(regeneration_settings.vfx_small)
templates[REGENERATION_VISUAL_LARGE] = _regeneration_visual_template(regeneration_settings.vfx_large)

local function _set_regeneration_visual(template_data, template_context, show, t)
	if show == template_data.is_visual_shown then
		return
	end

	if show then
		template_data.buff_extension:add_externally_controlled_buff(template_data.visual_buff_name, t)
	else
		GrudgeMarksUtils.finish_buff(template_context.unit, template_data.visual_buff_name)
	end

	template_data.is_visual_shown = show
end

templates.grudge_mark_health_regeneration = {
	allow_proc_while_active = true,
	class_name = "proc_buff",
	predicted = false,
	proc_while_active_refresh = true,
	proc_events = {
		[proc_events.on_minion_damage_taken] = 1,
	},
	active_duration = regeneration_settings.time_until_regen,
	start_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		local breed = template_context.breed
		local is_large = breed and regeneration_settings.large_vfx_breeds[breed.name]

		template_data.visual_buff_name = is_large and REGENERATION_VISUAL_LARGE or REGENERATION_VISUAL_SMALL
		template_data.buff_extension = ScriptUnit.extension(template_context.unit, "buff_system")
		template_data.is_regenerating = false
		template_data.is_visual_shown = false
	end,
	proc_func = function (params, template_data, template_context)
		if not template_context.is_server then
			return
		end

		template_data.is_regenerating = false

		_set_regeneration_visual(template_data, template_context, false)
	end,
	proc_end_func = function (template_data, template_context)
		if not template_context.is_server or not HEALTH_ALIVE[template_context.unit] then
			return
		end

		template_data.is_regenerating = true
		template_data.next_tick_t = 0
	end,
	update_func = function (template_data, template_context, dt, t)
		if not template_context.is_server or not template_data.is_regenerating then
			return
		end

		local unit = template_context.unit

		if not HEALTH_ALIVE[unit] or t < template_data.next_tick_t then
			return
		end

		template_data.next_tick_t = t + regeneration_settings.interval

		local health_percent = Health.current_health_percent(unit) or 1

		if health_percent >= 1 then
			template_data.is_regenerating = false

			_set_regeneration_visual(template_data, template_context, false)

			return
		end

		local max_health = Health.max_health(unit) or 0

		Health.add(unit, max_health * regeneration_settings.regeneration_multiplier, DamageSettings.heal_types.heal_over_time_tick)
		_set_regeneration_visual(template_data, template_context, true, t)
	end,
	stop_func = function (template_data, template_context)
		if not template_context.is_server or not HEALTH_ALIVE[template_context.unit] then
			return
		end

		_set_regeneration_visual(template_data, template_context, false)
	end,
}

local sacrificial_link_settings = _buff_settings("grudge_mark_sacrificial_link")
local sacrificial_link_pulse_settings = _buff_settings("grudge_mark_sacrificial_link_pulse")

local function _find_sacrificial_link_target(unit)
	if not HEALTH_ALIVE[unit] then
		return nil
	end

	return GrudgeMarksUtils.closest_allied_minion_in_radius(unit, sacrificial_link_settings.radius, sacrificial_link_settings.max_height_difference)
end

local function _update_pulse_beam(template_data, world, unit, linked_unit)
	local settings = sacrificial_link_pulse_settings
	local node_name, fallback_height = settings.beam_node_name, settings.beam_fallback_height
	local from_position = GrudgeMarksUtils.beam_anchor_position(unit, node_name, fallback_height)
	local to_position = GrudgeMarksUtils.beam_anchor_position(linked_unit, node_name, fallback_height)
	local beam_effect_id = template_data.beam_effect_id

	beam_effect_id = GrudgeMarksUtils.update_beam(world, beam_effect_id, settings.beam_particle_name, from_position, to_position)
	template_data.beam_effect_id = beam_effect_id
end

templates.grudge_mark_sacrificial_link = {
	class_name = "proc_buff",
	max_stacks = 1,
	predicted = false,
	proc_events = {
		[proc_events.on_minion_damage_taken] = 1,
	},
	conditional_stat_buffs = {
		[stat_buffs.damage_taken_multiplier] = sacrificial_link_settings.damage_taken_multiplier,
	},
	conditional_stat_buffs_func = function (template_data, template_context)
		return template_data.has_link
	end,
	start_func = function (template_data, template_context)
		template_data.has_link = false
		template_data.link_cache = GrudgeMarksUtils.new_target_cache()
		template_data.next_pulse_t = 0
	end,
	update_func = function (template_data, template_context, dt, t)
		if not template_context.is_server then
			return
		end

		local linked_unit = GrudgeMarksUtils.update_target_cache(template_data.link_cache, t, sacrificial_link_settings.link_check_interval, _find_sacrificial_link_target, template_context.unit)

		template_data.has_link = linked_unit ~= nil
	end,
	proc_func = function (params, template_data, template_context, t)
		if not template_context.is_server or not template_data.has_link then
			return
		end

		local linked_unit = template_data.link_cache.unit

		if not HEALTH_ALIVE[linked_unit] then
			return
		end

		local redirected_damage = _avoided_damage(params, sacrificial_link_settings.damage_taken_multiplier)

		if redirected_damage <= 0 then
			return
		end

		local linked_health_extension = ScriptUnit.extension(linked_unit, "health_system")

		if redirected_damage >= linked_health_extension:current_health() then
			local linked_buff_extension = ScriptUnit.extension(linked_unit, "buff_system")

			linked_buff_extension:add_internally_controlled_buff(sacrificial_link_settings.gib_buff_name, t)
		end

		GrudgeMarksUtils.deal_direct_minion_damage(linked_unit, redirected_damage, template_context.unit)

		if t >= template_data.next_pulse_t and HEALTH_ALIVE[template_context.unit] then
			template_data.next_pulse_t = t + sacrificial_link_settings.pulse_interval

			local buff_extension = ScriptUnit.extension(template_context.unit, "buff_system")

			buff_extension:add_internally_controlled_buff(sacrificial_link_settings.pulse_buff_name, t, "owner_unit", linked_unit)
		end
	end,
}
templates.grudge_mark_sacrificial_link_pulse = {
	class_name = "buff",
	predicted = false,
	duration = sacrificial_link_pulse_settings.duration,
	start_func = function (template_data, template_context)
		local linked_unit = template_context.owner_unit

		template_data.linked_unit = linked_unit

		if not DEDICATED_SERVER and ALIVE[linked_unit] then
			_update_pulse_beam(template_data, template_context.world, template_context.unit, linked_unit)
		end
	end,
	update_func = function (template_data, template_context, dt, t)
		local unit, linked_unit = template_context.unit, template_data.linked_unit

		if template_data.beam_effect_id and ALIVE[unit] and ALIVE[linked_unit] then
			_update_pulse_beam(template_data, template_context.world, unit, linked_unit)
		end
	end,
}
templates.grudge_mark_sacrificial_link_gib = {
	class_name = "buff",
	max_stacks = 1,
	predicted = false,
	duration = _buff_settings("grudge_mark_sacrificial_link_gib").duration,
	start_func = function (template_data, template_context)
		local blackboard = BLACKBOARDS[template_context.unit]

		if not template_context.is_server or not Blackboard.has_component(blackboard, "gib_override") then
			return
		end

		local gib_override = Blackboard.write_component(blackboard, "gib_override")

		template_data.previous_should_override = gib_override.should_override
		template_data.previous_target_template = gib_override.target_template
		template_data.previous_hit_zone_name = gib_override.override_hit_zone_name
		gib_override.should_override = true
		gib_override.target_template = "havoc_self_gib"
		gib_override.override_hit_zone_name = "center_mass"
	end,
	stop_func = function (template_data, template_context)
		local unit = template_context.unit

		if template_data.previous_should_override == nil or not HEALTH_ALIVE[unit] then
			return
		end

		local gib_override = Blackboard.write_component(BLACKBOARDS[unit], "gib_override")

		gib_override.should_override = template_data.previous_should_override
		gib_override.target_template = template_data.previous_target_template
		gib_override.override_hit_zone_name = template_data.previous_hit_zone_name
	end,
}

local crippling_settings = _buff_settings("grudge_mark_crippling")

templates.grudge_mark_crippling = {
	class_name = "proc_buff",
	max_stacks = 1,
	predicted = false,
	proc_events = {
		[proc_events.on_damage_dealt] = 1,
	},
	check_proc_func = function (params)
		return _is_upfront_damage(params)
	end,
	proc_func = function (params, template_data, template_context)
		if not _can_proc_grudge_mark_damage(params, template_context) then
			return
		end

		GrudgeMarksUtils.add_buff_to_player(params.attacked_unit, crippling_settings.debuff_name)
	end,
}
templates.grudge_mark_crippling_debuff = {
	class_name = "buff",
	is_negative = true,
	max_stacks = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	duration = crippling_settings.duration,
	stat_buffs = {
		[stat_buffs.movement_speed] = crippling_settings.movement_speed_multiplier - 1,
		[stat_buffs.jump_height_multiplier] = crippling_settings.jump_height_multiplier,
		[stat_buffs.dodge_distance_modifier] = crippling_settings.dodge_distance_multiplier - 1,
	},
}

local hex_of_weakness_settings = _buff_settings("grudge_mark_hex_of_weakness")
local hex_of_weakness_debuff_settings = _buff_settings("grudge_mark_hex_of_weakness_debuff")

templates.grudge_mark_hex_of_weakness = {
	class_name = "proc_buff",
	max_stacks = 1,
	predicted = false,
	keywords = {
		keywords.grudge_hex_source,
	},
	proc_events = {
		[proc_events.on_hit] = 1,
	},
	check_proc_func = function (params)
		return _is_upfront_damage(params) and _LANDED_ATTACK_RESULTS[params.attack_result] or false
	end,
	proc_func = function (params, template_data, template_context)
		if not template_context.is_server or not HEALTH_ALIVE[template_context.unit] then
			return
		end

		GrudgeMarksUtils.add_buff_to_player(params.attacked_unit, hex_of_weakness_settings.debuff_name)
	end,
}
templates.grudge_mark_hex_of_weakness_debuff = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/states_electric_buff_hud",
	is_negative = true,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	duration = hex_of_weakness_debuff_settings.duration,
	stat_buffs = {
		[stat_buffs.damage_vs_grudge_hex_source_multiplier] = hex_of_weakness_debuff_settings.damage_vs_hex_source_multiplier,
		[stat_buffs.attack_speed] = hex_of_weakness_debuff_settings.attack_speed,
	},
	start_func = function (template_data, template_context)
		local world = template_context.world
		local player_unit = template_context.unit
		local player = template_context.player
		local is_local_unit = template_context.is_local_unit
		local eye_color = hex_of_weakness_debuff_settings.eye_color

		template_data.eye_particle_ids = GrudgeMarksUtils.spawn_player_glowing_eyes(world, player_unit, player, is_local_unit, eye_color)
	end,
	stop_func = function (template_data, template_context)
		GrudgeMarksUtils.destroy_player_glowing_eyes(template_context.world, template_data.eye_particle_ids)

		template_data.eye_particle_ids = nil
	end,
}

local frenzy_settings = _buff_settings("grudge_mark_frenzy")
local frenzy_debuff_settings = _buff_settings("grudge_mark_frenzy_debuff")

templates.grudge_mark_frenzy = {
	class_name = "proc_buff",
	max_stacks = 1,
	predicted = false,
	proc_events = {
		[proc_events.on_minion_damage_taken] = 1,
	},
	check_proc_func = function (params)
		return params.attack_type == attack_types.melee
	end,
	start_func = function (template_data, template_context)
		template_data.hit_chains = {}
	end,
	minion_effects = {
		node_effects_priority = minion_effects_priorities.mutators + 1,
		node_effects = GrudgeMarksUtils.glowing_eye_node_effects(frenzy_settings.eye_color),
	},
	proc_func = function (params, template_data, template_context)
		if not template_context.is_server or not HEALTH_ALIVE[template_context.unit] then
			return
		end

		local player_unit = params.attacking_unit_owner_unit or params.attacking_unit
		local unit_data_extension = player_unit and ScriptUnit.has_extension(player_unit, "unit_data_system")

		if not unit_data_extension or not Breed.is_player(unit_data_extension:breed()) then
			return
		end

		local t = FixedFrame.get_latest_fixed_time()
		local hit_chains = template_data.hit_chains
		local chain = hit_chains[player_unit]

		if not chain then
			chain = {}
			hit_chains[player_unit] = chain
		end

		local is_chain_broken = not chain.last_hit_t or t - chain.last_hit_t > frenzy_settings.max_hit_gap

		chain.num_hits = is_chain_broken and 1 or chain.num_hits + 1
		chain.last_hit_t = t

		if chain.num_hits < frenzy_settings.hits_required then
			return
		end

		chain.num_hits = 0

		local player_buff_extension = ScriptUnit.has_extension(player_unit, "buff_system")

		if player_buff_extension then
			player_buff_extension:add_internally_controlled_buff(frenzy_settings.frenzy_buff_name, t)
		end
	end,
}
templates.grudge_mark_frenzy_debuff = {
	class_name = "proc_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/states_fire_buff_hud",
	is_negative = true,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	duration = frenzy_debuff_settings.duration,
	start_func = function (template_data, template_context)
		local world = template_context.world
		local player_unit = template_context.unit
		local player = template_context.player
		local is_local_unit = template_context.is_local_unit
		local eye_color = frenzy_debuff_settings.eye_color

		template_data.eye_particle_ids = GrudgeMarksUtils.spawn_player_glowing_eyes(world, player_unit, player, is_local_unit, eye_color)
	end,
	stop_func = function (template_data, template_context)
		GrudgeMarksUtils.destroy_player_glowing_eyes(template_context.template_data.eye_particle_ids)

		template_data.eye_particle_ids = nil
	end,
	stat_buffs = {
		[stat_buffs.melee_attack_speed] = frenzy_debuff_settings.melee_attack_speed,
		[stat_buffs.movement_speed] = frenzy_debuff_settings.movement_speed,
		[stat_buffs.melee_power_level_modifier] = frenzy_debuff_settings.melee_power_level_modifier,
	},
	proc_events = {
		[proc_events.on_hit] = 1,
	},
	check_proc_func = function (params)
		return params.attack_type == attack_types.melee and params.attacked_unit ~= params.attacking_unit
	end,
	proc_func = function (params, template_data, template_context)
		if not template_context.is_server then
			return
		end

		local player_unit = template_context.unit

		if not HEALTH_ALIVE[player_unit] then
			return
		end

		local t = FixedFrame.get_latest_fixed_time()

		template_context.buff_extension:add_internally_controlled_buff(template_context.template.name, t)
		GrudgeMarksUtils.deal_non_lethal_health_damage(player_unit, frenzy_debuff_settings.self_damage_per_hit)
	end,
}

local dread_settings = _buff_settings("grudge_mark_dread")

local function _dread_player_tick(player_unit, template_context, t)
	GrudgeMarksUtils.add_buff(player_unit, dread_settings.debuff_name, t)

	local suppression_extension = ScriptUnit.has_extension(player_unit, "suppression_system")

	if suppression_extension then
		suppression_extension:add_suppression(dread_settings.suppression_per_tick, POSITION_LOOKUP[template_context.unit])
	end

	local toughness_extension = ScriptUnit.has_extension(player_unit, "toughness_system")

	if toughness_extension then
		toughness_extension:add_damage(dread_settings.toughness_damage_per_tick, nil, nil, nil, attack_types.melee)
	end
end

templates.grudge_mark_dread = _with_ground_aura({
	class_name = "buff",
	max_stacks = 1,
	predicted = false,
}, dread_settings, {
	on_player_tick = _dread_player_tick,
})
templates.grudge_mark_dread_debuff = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/states_toxic_cloud_buff_hud",
	is_negative = true,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	duration = _buff_settings("grudge_mark_dread_debuff").duration,
}

local cursed_aura_settings = _buff_settings("grudge_mark_cursed_aura")
local cursed_aura_curse_settings = _buff_settings("grudge_mark_cursed_aura_curse")

templates.grudge_mark_cursed_aura = _with_ground_aura({
	class_name = "buff",
	max_stacks = 1,
	predicted = false,
}, cursed_aura_settings, {
	on_player_tick = function (player_unit, template_context, t)
		GrudgeMarksUtils.add_buff(player_unit, cursed_aura_settings.curse_buff_name, t)
	end,
})
templates.grudge_mark_cursed_aura_curse = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/states_cursed_aura_buff_hud",
	is_negative = true,
	predicted = false,
	refresh_duration_on_stack = true,
	max_stacks = cursed_aura_curse_settings.max_stacks,
	max_stacks_cap = cursed_aura_curse_settings.max_stacks,
	duration = cursed_aura_curse_settings.duration,
	stat_buffs = {
		[stat_buffs.temporary_max_health_modifier] = cursed_aura_curse_settings.max_health_modifier_per_stack,
	},
}

local rotflies_aura_settings = _buff_settings("grudge_mark_rotflies_aura")
local rotflies_debuff_settings = _buff_settings("grudge_mark_rotflies_aura_debuff")

local function _rotflies_dot_interval(template_data, template_context, template)
	local unit = template_context.unit

	if not template_context.is_server or not HEALTH_ALIVE[unit] then
		return
	end

	local toughness_extension = ScriptUnit.has_extension(unit, "toughness_system")
	local health_extension = ScriptUnit.has_extension(unit, "health_system")

	if not health_extension or not toughness_extension then
		return
	end

	local has_toughness = toughness_extension:current_toughness_percent() > 0
	local current_health = health_extension:current_health()
	local has_remaining_health = current_health > 1

	if not has_toughness and not has_remaining_health then
		return
	end

	local near_death = current_health <= rotflies_debuff_settings.dot_damage_clearance

	if near_death then
		GrudgeMarksUtils.add_buff(unit, "cheat_death_once", FixedFrame.get_latest_fixed_time())
	end

	_player_scaled_dot_interval(template_data, template_context, template)

	if near_death then
		GrudgeMarksUtils.finish_buff(unit, "cheat_death_once")
	end
end

templates.grudge_mark_rotflies_aura = _with_ground_aura({
	class_name = "proc_buff",
	max_stacks = 1,
	predicted = false,
	proc_events = {
		[proc_events.on_death] = 1,
	},
	proc_func = function (params, template_data, template_context)
		if not template_context.is_server then
			return
		end

		if rotflies_aura_settings.skip_death_explosion_breeds[template_context.breed.name] then
			return
		end

		local position = params.position:unbox() + Vector3.up() * rotflies_aura_settings.death_explosion_height
		local template_name, power_level = rotflies_aura_settings.death_explosion_template_name, rotflies_aura_settings.death_explosion_power_level
		local world, physics_world, unit = template_context.world, template_context.physics_world, template_context.unit

		GrudgeMarksUtils.create_explosion(world, physics_world, unit, position, template_name, power_level)
	end,
}, rotflies_aura_settings, {
	on_player_tick = function (player_unit, template_context, t)
		GrudgeMarksUtils.add_buff(player_unit, rotflies_aura_settings.debuff_name, t)
	end,
})
templates.grudge_mark_rotflies_aura_debuff = {
	class_name = "interval_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/states_rotflies_buff_hud",
	hud_priority = 1,
	is_negative = true,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	duration = rotflies_debuff_settings.duration,
	interval = rotflies_debuff_settings.dot_interval,
	stat_buffs = {
		[stat_buffs.ranged_damage] = rotflies_debuff_settings.ranged_damage,
		[stat_buffs.movement_speed] = rotflies_debuff_settings.movement_speed,
	},
	power_level = {
		default = rotflies_debuff_settings.dot_power_level,
	},
	damage_template = DamageProfileTemplates.rotflies,
	damage_type = damage_types.corruption,
	interval_func = _rotflies_dot_interval,
	player_effects = {
		stop_type = "stop",
		on_screen_effect = rotflies_debuff_settings.on_screen_effect,
	},
	start_func = function (template_data, template_context)
		local world = template_context.world
		local particle_name = rotflies_debuff_settings.flies_particle_name
		local node_name = rotflies_debuff_settings.flies_node_name
		local fallback_height = rotflies_debuff_settings.flies_fallback_height
		local unit, player, is_local_unit = template_context.unit, template_context.player, template_context.is_local_unit

		template_data.flies_particle_id = GrudgeMarksUtils.spawn_player_attached_particle(world, unit, player, is_local_unit, particle_name, node_name, fallback_height)
	end,
	stop_func = function (template_data, template_context)
		GrudgeMarksUtils.stop_player_attached_particle(template_context.world, template_data.flies_particle_id)

		template_data.flies_particle_id = nil
	end,
}
templates.cheat_death_once = {
	class_name = "buff",
	max_stacks = 1,
	prediccted = false,
	keywords = {
		keywords.resist_death,
	},
	forbidden_keywords = {
		keywords.resist_death,
	},
}

local repulsive_buff_settings = _buff_settings("grudge_mark_repulsive")

local function _repulsive_catapult_unit(target_unit, velocity, attacker_unit)
	if not HEALTH_ALIVE[target_unit] then
		return false
	end

	local unit_data_extension = ScriptUnit.has_extension(target_unit, "unit_data_system")
	local breed = unit_data_extension and unit_data_extension:breed()

	if not breed or breed.is_boss then
		return false
	end

	if Breed.is_player(breed) then
		local catapulted_state_input = unit_data_extension:write_component("catapulted_state_input")

		Catapulted.apply(catapulted_state_input, velocity)
	else
		Stagger.force_stagger(target_unit, stagger_types.heavy, velocity, repulsive_buff_settings.stagger_duration, repulsive_buff_settings.stagger_length, repulsive_buff_settings.stagger_immune_t, attacker_unit)
	end

	return true
end

templates.grudge_mark_repulsive = {
	class_name = "proc_buff",
	max_stacks = 1,
	predicted = false,
	proc_events = {
		[proc_events.on_hit] = 1,
	},
	start_func = function (template_data, template_context)
		template_data.broadphase_results = {}
	end,
	proc_func = function (params, template_data, template_context)
		if not template_context.is_server or params.attack_type ~= attack_types.melee then
			return
		end

		local unit = template_context.unit

		if not HEALTH_ALIVE[unit] then
			return
		end

		local attacked_unit, direction = params.attacked_unit, params.attack_direction:unbox()
		local push_template = params.damage_profile and params.damage_profile.push_template
		local push_bonus = push_template and push_template.speed and push_template.speed * repulsive_buff_settings.push_force_multiplier or 0
		local force = repulsive_buff_settings.catapult_force + push_bonus
		local flat_velocity = direction * force
		local velocity = flat_velocity + Vector3.up() * repulsive_buff_settings.catapult_z_multiplier
		local num_catapulted = 0

		if attacked_unit ~= unit and _repulsive_catapult_unit(attacked_unit, velocity, unit) then
			num_catapulted = 1
		end

		local broadphase = Managers.state.extension:system("broadphase_system").broadphase
		local results = template_data.broadphase_results
		local position = Unit.world_position(unit, 1)
		local angle, height, categories = repulsive_buff_settings.angle, repulsive_buff_settings.height, repulsive_buff_settings.broadphase_categories
		local num_results = broadphase:query_cone(position, direction, angle, height, results, categories) or #results
		local max_targets = repulsive_buff_settings.max_targets

		for i = 1, num_results do
			if max_targets <= num_catapulted then
				break
			end

			local target_unit = results[i]

			if target_unit and target_unit ~= unit and target_unit ~= attacked_unit and _repulsive_catapult_unit(target_unit, velocity, unit) then
				num_catapulted = num_catapulted + 1
			end
		end

		table.clear(results)
	end,
}

local stimmed_settings = _buff_settings("grudge_mark_captain_stimmed")

templates.grudge_mark_captain_stimmed = {
	class_name = "proc_buff",
	max_stacks = 1,
	predicted = false,
	proc_events = {
		[proc_events.on_minion_damage_taken] = 1,
	},
	proc_func = function (params, template_data, template_context)
		if not template_context.is_server or template_data.triggered then
			return
		end

		local unit = template_context.unit

		if not HEALTH_ALIVE[unit] then
			return
		end

		local health_extension = ScriptUnit.extension(unit, "health_system")

		if health_extension:current_health_percent() > stimmed_settings.health_percent_threshold then
			return
		end

		local blackboard = BLACKBOARDS[unit]

		if not blackboard or not blackboard.stim then
			return
		end

		template_data.triggered = true

		local stim_component = Blackboard.write_component(blackboard, "stim")

		stim_component.can_use_stim = true
		stim_component.t_til_use = Managers.time:time("gameplay") + stimmed_settings.use_delay
	end,
}

local tactical_settings = _buff_settings("grudge_mark_captain_tactical")

templates.grudge_mark_minion_dissolve_in = {
	class_name = "buff",
	max_stacks = 1,
	predicted = false,
	duration = tactical_settings.dissolve_in,
	start_func = function (template_data, template_context)
		local unit = template_context.unit

		if not ScriptUnit.has_extension(unit, "wounds_system") then
			return
		end

		local t = Managers.time:time("gameplay")
		local reverted = true

		template_data.dissolve_data = MinionDissolveUtility.start_dissolve(unit, t, reverted)
	end,
	update_func = function (template_data, template_context, dt, t)
		local dissolve_data = template_data.dissolve_data

		if not dissolve_data or template_data.is_done then
			return
		end

		template_data.is_done = MinionDissolveUtility.update_dissolve(template_context.unit, dissolve_data, t)
	end,
	stop_func = function (template_data, template_context)
		local dissolve_data = template_data.dissolve_data

		if not dissolve_data or template_data.is_done then
			return
		end

		local unit = template_context.unit

		if template_context.is_server and not HEALTH_ALIVE[unit] then
			return
		end

		MinionDissolveUtility.restore_solid(unit, dissolve_data)
	end,
}

local function _drop_tactical_flare(template_data, template_context, settings)
	local unit = template_context.unit
	local world = template_context.world
	local wwise_world = template_context.wwise_world
	local flare_position = POSITION_LOOKUP[unit] + Vector3.up() * settings.flare_height
	local orientation = Quaternion.look(Vector3.down())
	local flare_unit = World.spawn_unit_ex(world, settings.flare_unit, nil, flare_position, orientation)

	template_data.flare_unit = flare_unit

	local effect_id = World.create_particles(world, settings.flare_vfx, flare_position, orientation)

	World.link_particles(world, effect_id, flare_unit, 1, Matrix4x4.identity(), "stop")

	local source_id = WwiseWorld.make_auto_source(wwise_world, flare_position)

	WwiseWorld.trigger_resource_event(wwise_world, settings.flare_sfx, source_id)
end

templates.grudge_mark_tactical_flare_drop = {
	class_name = "buff",
	max_stacks = 1,
	predicted = false,
	duration = tactical_settings.flare_duration,
	post_update_func = function (template_data, template_context, dt, t)
		if template_data.done then
			return
		end

		template_data.done = true

		_drop_tactical_flare(template_data, template_context, tactical_settings)

		if not template_context.is_server then
			return
		end

		local num_snipers = Managers.state.difficulty:get_table_entry_by_challenge(tactical_settings.num_snipers)
		local spawned_snipers = GrudgeMarksUtils.spawn_minions_around_players(template_context.unit, tactical_settings.breed_name, num_snipers, tactical_settings.min_spawn_distance, tactical_settings.max_spawn_distance, tactical_settings.spawn_tries, tactical_settings.occluded_group_range, "grudge_mark_captain_tactical")

		if spawned_snipers then
			local fx_system = Managers.state.extension:system("fx_system")

			fx_system:trigger_wwise_event(tactical_settings.spawn_sfx, nil, template_context.unit)

			for i = 1, #spawned_snipers do
				GrudgeMarksUtils.add_buff(spawned_snipers[i], "grudge_mark_minion_dissolve_in", t)
			end
		end
	end,
	stop_func = function (template_data, template_context)
		if template_data.flare_unit then
			World.destroy_unit(template_context.world, template_data.flare_unit)

			template_data.flare_unit = nil
		end
	end,
}
templates.grudge_mark_captain_tactical = {
	class_name = "buff",
	max_stacks = 1,
	predicted = false,
	start_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		local toughness_extension = ScriptUnit.has_extension(template_context.unit, "toughness_system")
		local shield_up = false

		if toughness_extension then
			shield_up = toughness_extension:current_toughness_percent() > 0
		end

		template_data.shield_was_up = shield_up
	end,
	update_func = function (template_data, template_context, dt, t)
		if not template_context.is_server or template_data.triggered then
			return
		end

		local unit = template_context.unit

		if not HEALTH_ALIVE[unit] then
			return
		end

		local toughness_extension = ScriptUnit.has_extension(unit, "toughness_system")

		if not toughness_extension then
			return
		end

		local shield_up = toughness_extension:current_toughness_percent() > 0
		local shield_just_broke = template_data.shield_was_up and not shield_up

		template_data.shield_was_up = shield_up

		if not shield_just_broke then
			return
		end

		template_data.triggered = true

		GrudgeMarksUtils.add_buff(unit, "grudge_mark_tactical_flare_drop", t)
	end,
}

local protector_aura_settings = _buff_settings("grudge_mark_protector_aura")
local minion_protected = _buff_settings("minion_protected")

local function _get_armor_type(unit)
	local unit_data_ext = ScriptUnit.has_extension(unit, "unit_data_system")

	if not unit_data_ext then
		return nil
	end

	local breed = unit_data_ext:breed()

	return breed.armor_type
end

local minion_armor_types = ArmorSettings.minion_armor_types

local function _is_unarmored(template_data, template_context)
	local is_unarmored = template_data.is_unarmored

	if is_unarmored == nil then
		is_unarmored = _get_armor_type(template_context.unit) == minion_armor_types.unarmored
		template_data.is_unarmored = is_unarmored
	end

	return is_unarmored
end

templates.grudge_mark_protector_aura = {
	class_name = "interval_buff",
	predicted = false,
	interval = protector_aura_settings.interval,
	start_func = function (template_data, template_context)
		local world = template_context.world
		local particle_name = protector_aura_settings.decal_particle_name
		local radius = protector_aura_settings.radius

		template_data.effect_id = GrudgeMarksUtils.spawn_ground_decal(world, template_context.unit, particle_name, radius)
		template_data.pending_minions = {}
		template_data.next_pending_index = 1
	end,
	interval_func = function (template_data, template_context)
		local unit = template_context.unit
		local pending_minions = template_data.pending_minions
		local is_processing = template_data.next_pending_index <= #pending_minions

		if not template_context.is_server or is_processing or not HEALTH_ALIVE[unit] then
			return
		end

		table.clear(pending_minions)

		template_data.next_pending_index = 1

		local radius = protector_aura_settings.radius
		local max_height_difference = protector_aura_settings.max_height_difference

		GrudgeMarksUtils.allied_minions_in_radius(unit, radius, max_height_difference, pending_minions)
	end,
	update_func = function (template_data, template_context, dt, t)
		local unit = template_context.unit

		GrudgeMarksUtils.update_ground_decal(template_context.world, template_data.effect_id, unit)

		local pending_minions = template_data.pending_minions

		if not template_context.is_server or not HEALTH_ALIVE[unit] or table.is_empty(pending_minions) then
			return
		end

		local minion_buff_name = protector_aura_settings.minion_buff_name
		local processing_limit = protector_aura_settings.processing_limit
		local start_index = template_data.next_pending_index

		template_data.next_pending_index = GrudgeMarksUtils.add_buff_to_units(pending_minions, start_index, processing_limit, minion_buff_name, t)
	end,
	stop_func = function (template_data, template_context)
		GrudgeMarksUtils.stop_ground_decal(template_context.world, template_data.effect_id)

		template_data.effect_id = nil
	end,
}
templates.grudge_mark_minion_protected = {
	class_name = "buff",
	max_stacks = 1,
	predicted = false,
	refresh_start_time_on_stack = true,
	duration = minion_protected.duration,
	conditional_keywords_func = function (template_data, template_context)
		return _is_unarmored(template_data, template_context)
	end,
	conditional_keywords = {
		keywords.armored_armor_increase,
	},
	start_func = function (template_data, template_context)
		if _is_unarmored(template_data, template_context) then
			local color = Vector3(unpack(minion_protected.stimm_color))

			Unit.set_vector3_for_materials(template_context.unit, "stimmed_color", color, true)
		end
	end,
	stop_func = function (template_data, template_context)
		if template_data.is_unarmored then
			Unit.set_vector3_for_materials(template_context.unit, "stimmed_color", Vector3(0, 0, 0), true)
		end
	end,
}

local function _update_link_beam(template_data, template_context, settings, unit, linked_unit)
	local world = template_context.world

	if not linked_unit or not ALIVE[unit] then
		if template_data.beam_effect_id then
			local from_pos = template_data.from_position:unbox()
			local to_pos = template_data.to_position:unbox()
			local center_position = (to_pos - from_pos) * 0.5 + from_pos
			local wwise_world = Wwise.wwise_world(world)
			local sfx = settings.beam_break_sfx

			WwiseWorld.trigger_resource_event(wwise_world, sfx, WwiseWorld.make_auto_source(wwise_world, from_pos))
			WwiseWorld.trigger_resource_event(wwise_world, sfx, WwiseWorld.make_auto_source(wwise_world, to_pos))
			WwiseWorld.trigger_resource_event(wwise_world, sfx, WwiseWorld.make_auto_source(wwise_world, center_position))

			local vfx_side = settings.beam_break_vfx_side
			local vfx_center = settings.beam_break_vfx_center
			local particle_group = template_context.particle_group

			World.create_particles(world, vfx_side, from_pos, Quaternion.look(to_pos - from_pos), nil, particle_group)
			World.create_particles(world, vfx_side, to_pos, Quaternion.look(from_pos - to_pos), nil, particle_group)
			World.create_particles(world, vfx_center, center_position, nil, nil, particle_group)
		end

		GrudgeMarksUtils.destroy_beam(world, template_data.beam_effect_id)
		GrudgeMarksUtils.destroy_beam(world, template_data.return_beam_effect_id)

		template_data.beam_effect_id = nil
		template_data.return_beam_effect_id = nil

		return
	end

	local from_position = GrudgeMarksUtils.beam_anchor_position(unit, settings.beam_node_name, settings.beam_fallback_height)
	local to_position = GrudgeMarksUtils.beam_anchor_position(linked_unit, settings.beam_node_name, settings.beam_fallback_height)
	local beam_effect_id = template_data.beam_effect_id

	beam_effect_id = GrudgeMarksUtils.update_beam(world, beam_effect_id, settings.beam_particle_name, from_position, to_position)
	template_data.beam_effect_id = beam_effect_id

	if template_data.from_position then
		template_data.from_position:store(from_position)
		template_data.to_position:store(to_position)
	else
		template_data.from_position = Vector3Box(from_position)
		template_data.to_position = Vector3Box(to_position)
	end

	local return_particle_name = settings.beam_return_particle_name

	if return_particle_name then
		local return_effect_id = template_data.return_beam_effect_id

		return_effect_id = GrudgeMarksUtils.update_beam(world, return_effect_id, return_particle_name, to_position, from_position)
		template_data.return_beam_effect_id = return_effect_id
	end
end

local function _find_living_twin_partner(unit)
	return HEALTH_ALIVE[unit] and GrudgeMarksUtils.paired_partner_unit(unit) or nil
end

local function _is_twin_disappearing(unit)
	local blackboard = BLACKBOARDS[unit]
	local behavior_component = blackboard and blackboard.behavior

	if not behavior_component then
		return false
	end

	local is_disappearing = behavior_component.should_disappear or behavior_component.should_disappear_instant or behavior_component.disappear_idle

	return is_disappearing
end

local shared_flesh_settings = _buff_settings("grudge_mark_shared_flesh")

templates.grudge_mark_shared_flesh = {
	class_name = "proc_buff",
	max_stacks = 1,
	predicted = false,
	proc_events = {
		[proc_events.on_minion_damage_taken] = 1,
	},
	conditional_stat_buffs = {
		[stat_buffs.damage_taken_multiplier] = shared_flesh_settings.damage_taken_multiplier,
		[stat_buffs.damage] = shared_flesh_settings.damage,
	},
	conditional_stat_buffs_func = function (template_data, template_context)
		return template_data.has_partner
	end,
	start_func = function (template_data, template_context)
		template_data.partner_cache = GrudgeMarksUtils.new_target_cache()
		template_data.has_partner = false
	end,
	update_func = function (template_data, template_context, dt, t)
		local unit = template_context.unit
		local partner_unit, refreshed = GrudgeMarksUtils.update_target_cache(template_data.partner_cache, t, shared_flesh_settings.partner_check_interval, _find_living_twin_partner, unit)

		if refreshed then
			template_data.has_partner = partner_unit ~= nil and GrudgeMarksUtils.units_have_line_of_sight(template_context.physics_world, unit, partner_unit, shared_flesh_settings.los_node_name, shared_flesh_settings.beam_fallback_height)
		end

		local draws_beam = template_context.breed.name == shared_flesh_settings.beam_owner_breed_name
		local beam_target = draws_beam and template_data.has_partner and partner_unit or nil

		_update_link_beam(template_data, template_context, shared_flesh_settings, unit, beam_target)
	end,
	proc_func = function (params, template_data, template_context)
		if not template_context.is_server or not template_data.has_partner then
			return
		end

		local partner_unit = template_data.partner_cache.unit

		if not HEALTH_ALIVE[partner_unit] or params.attacking_unit == partner_unit then
			return
		end

		local redirected_damage = _avoided_damage(params, shared_flesh_settings.damage_taken_multiplier)

		if redirected_damage <= 0 then
			return
		end

		local owner_unit = params.attacking_unit_owner_unit or params.attacking_unit

		GrudgeMarksUtils.deal_direct_minion_damage(partner_unit, redirected_damage, template_context.unit, owner_unit)
	end,
	stop_func = function (template_data, template_context)
		_update_link_beam(template_data, template_context, shared_flesh_settings, template_context.unit, nil)
	end,
}

local mirror_step_settings = _buff_settings("grudge_mark_mirror_step")

local function _can_mirror_step(unit)
	return HEALTH_ALIVE[unit] and not _is_twin_disappearing(unit) and GrudgeMarksUtils.can_teleport_minion(unit)
end

templates.grudge_mark_mirror_step = {
	class_name = "buff",
	max_stacks = 1,
	predicted = false,
	start_func = function (template_data, template_context)
		local is_driver = template_context.is_server and template_context.breed.name == mirror_step_settings.driver_breed_name

		template_data.is_driver = is_driver
		template_data.partner_cache = is_driver and GrudgeMarksUtils.new_target_cache() or nil
		template_data.next_swap_t = nil
	end,
	update_func = function (template_data, template_context, dt, t)
		if not template_data.is_driver then
			return
		end

		local unit = template_context.unit
		local partner_unit = HEALTH_ALIVE[unit] and GrudgeMarksUtils.update_target_cache(template_data.partner_cache, t, mirror_step_settings.partner_check_interval, GrudgeMarksUtils.paired_partner_unit, unit)

		if not partner_unit then
			template_data.next_swap_t = nil

			return
		end

		local next_swap_t = template_data.next_swap_t

		if not next_swap_t then
			template_data.next_swap_t = t + mirror_step_settings.swap_interval

			return
		end

		if t < next_swap_t then
			return
		end

		if not _can_mirror_step(unit) or not _can_mirror_step(partner_unit) then
			template_data.next_swap_t = t + mirror_step_settings.blocked_retry_interval

			return
		end

		template_data.next_swap_t = t + mirror_step_settings.swap_interval

		local position = Unit.world_position(unit, 1)
		local rotation = Unit.world_rotation(unit, 1)
		local partner_position = Unit.world_position(partner_unit, 1)
		local partner_rotation = Unit.world_rotation(partner_unit, 1)
		local world, physics_world = template_context.world, template_context.physics_world
		local explosion_template_name = mirror_step_settings.flash_explosion_template_name
		local power_level = mirror_step_settings.flash_power_level
		local node_name, fallback_height = mirror_step_settings.flash_node_name, mirror_step_settings.flash_fallback_height
		local flash_position = GrudgeMarksUtils.beam_anchor_position(unit, node_name, fallback_height)
		local partner_flash_position = GrudgeMarksUtils.beam_anchor_position(partner_unit, node_name, fallback_height)

		GrudgeMarksUtils.create_explosion(world, physics_world, unit, flash_position, explosion_template_name, power_level)
		GrudgeMarksUtils.create_explosion(world, physics_world, partner_unit, partner_flash_position, explosion_template_name, power_level)
		GrudgeMarksUtils.teleport_minion(unit, partner_position, partner_rotation)
		GrudgeMarksUtils.teleport_minion(partner_unit, position, rotation)
	end,
}

local sibling_rivalry_settings = _buff_settings("grudge_mark_sibling_rivalry")
local sibling_rivalry_jealous_buff_name = sibling_rivalry_settings.jealous_buff_name
local _sibling_rivalry_scores = {}

templates.grudge_mark_sibling_rivalry = {
	class_name = "proc_buff",
	max_stacks = 1,
	predicted = false,
	proc_events = {
		[proc_events.on_hit] = 1,
	},
	lerped_stat_buffs = {
		[stat_buffs.damage] = {
			min = 0,
			max = sibling_rivalry_settings.max_damage_bonus,
		},
	},
	lerp_t_func = function (t, start_time, duration, template_data, template_context)
		return template_data.lerp_t or 0
	end,
	start_func = function (template_data, template_context)
		template_data.lerp_t = 0
		template_data.is_jealous = false

		if template_context.is_server then
			template_data.partner_cache = GrudgeMarksUtils.new_target_cache()
			_sibling_rivalry_scores[template_context.unit] = 0
		end
	end,
	check_proc_func = function (params, template_data, template_context)
		if not template_context.is_server then
			return false
		end

		local attacked_unit = params.attacked_unit
		local unit_data_extension = attacked_unit and ScriptUnit.has_extension(attacked_unit, "unit_data_system")

		return unit_data_extension and Breed.is_player(unit_data_extension:breed()) or false
	end,
	proc_func = function (params, template_data, template_context)
		local unit = template_context.unit

		_sibling_rivalry_scores[unit] = (_sibling_rivalry_scores[unit] or 0) + (params.damage or 0)
	end,
	update_func = function (template_data, template_context, dt, t)
		if not template_context.is_server then
			return
		end

		local unit = template_context.unit
		local score = (_sibling_rivalry_scores[unit] or 0) * 0.5^(dt / sibling_rivalry_settings.score_half_life)

		_sibling_rivalry_scores[unit] = score

		local partner_unit = HEALTH_ALIVE[unit] and GrudgeMarksUtils.update_target_cache(template_data.partner_cache, t, sibling_rivalry_settings.partner_check_interval, GrudgeMarksUtils.paired_partner_unit, unit)
		local partner_score = partner_unit and _sibling_rivalry_scores[partner_unit]
		local lerp_t = 0

		if partner_score then
			lerp_t = math.clamp((partner_score - score) / sibling_rivalry_settings.deficit_for_max_bonus, 0, 1)
		end

		template_data.lerp_t = lerp_t

		local is_jealous = template_data.is_jealous

		if is_jealous then
			is_jealous = lerp_t >= sibling_rivalry_settings.jealous_stop_fraction
		else
			is_jealous = lerp_t >= sibling_rivalry_settings.jealous_start_fraction
		end

		if is_jealous ~= template_data.is_jealous then
			template_data.is_jealous = is_jealous

			GrudgeMarksUtils.set_server_buff(unit, sibling_rivalry_jealous_buff_name, is_jealous, t)
		end
	end,
	stop_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		local unit = template_context.unit

		_sibling_rivalry_scores[unit] = nil

		if ALIVE[unit] then
			GrudgeMarksUtils.finish_buff(unit, sibling_rivalry_jealous_buff_name)
		end
	end,
}

local sibling_rivalry_jealous_settings = _buff_settings("grudge_mark_sibling_rivalry_jealous")

templates.grudge_mark_sibling_rivalry_jealous = {
	class_name = "buff",
	max_stacks = 1,
	predicted = false,
	conditional_exit_func = function (template_data, template_context)
		return not HEALTH_ALIVE[template_context.unit]
	end,
	minion_effects = {
		node_effects_priority = minion_effects_priorities.mutators + 1,
		node_effects = GrudgeMarksUtils.glowing_eye_node_effects(sibling_rivalry_jealous_settings.eye_color),
	},
}

local separation_anxiety_settings = _buff_settings("grudge_mark_separation_anxiety")

local function _is_tether_holding(template_context, unit, partner_unit, was_tethered)
	local max_distance = was_tethered and separation_anxiety_settings.break_distance or separation_anxiety_settings.reunite_distance

	if max_distance < Vector3.distance(POSITION_LOOKUP[unit], POSITION_LOOKUP[partner_unit]) then
		return false
	end

	return GrudgeMarksUtils.units_have_line_of_sight(template_context.physics_world, unit, partner_unit, separation_anxiety_settings.los_node_name, separation_anxiety_settings.beam_fallback_height)
end

local function _find_present_twin_partner(unit)
	local partner_unit = _find_living_twin_partner(unit)

	if not partner_unit or _is_twin_disappearing(unit) or _is_twin_disappearing(partner_unit) then
		return nil
	end

	return partner_unit
end

templates.grudge_mark_separation_anxiety = {
	class_name = "buff",
	max_stacks = 1,
	predicted = false,
	start_func = function (template_data, template_context)
		template_data.partner_cache = GrudgeMarksUtils.new_target_cache()
		template_data.is_tethered = true
		template_data.separated_t = nil
		template_data.is_enraged = false
	end,
	update_func = function (template_data, template_context, dt, t)
		local unit = template_context.unit
		local partner_unit, refreshed = GrudgeMarksUtils.update_target_cache(template_data.partner_cache, t, separation_anxiety_settings.partner_check_interval, _find_present_twin_partner, unit)

		if refreshed then
			if partner_unit then
				template_data.is_tethered = _is_tether_holding(template_context, unit, partner_unit, template_data.is_tethered)
			else
				template_data.is_tethered = true
			end

			if template_data.is_tethered then
				template_data.separated_t = nil
			else
				template_data.separated_t = template_data.separated_t or t
			end
		end

		local draws_beam = template_context.breed.name == separation_anxiety_settings.beam_owner_breed_name
		local beam_target = draws_beam and template_data.is_tethered and partner_unit or nil

		_update_link_beam(template_data, template_context, separation_anxiety_settings, unit, beam_target)

		if not template_context.is_server then
			return
		end

		local separated_t = template_data.separated_t
		local should_enrage = separated_t ~= nil and t - separated_t >= separation_anxiety_settings.enrage_delay

		if should_enrage ~= template_data.is_enraged then
			template_data.is_enraged = should_enrage

			GrudgeMarksUtils.set_server_buff(unit, separation_anxiety_settings.enraged_buff_name, should_enrage, t)
		end
	end,
	stop_func = function (template_data, template_context)
		local unit = template_context.unit

		_update_link_beam(template_data, template_context, separation_anxiety_settings, unit, nil)

		if template_context.is_server and ALIVE[unit] then
			GrudgeMarksUtils.finish_buff(unit, separation_anxiety_settings.enraged_buff_name)
		end
	end,
}

local separation_anxiety_enraged_settings = _buff_settings("grudge_mark_separation_anxiety_enraged")
local separation_anxiety_enraged_node_effects = GrudgeMarksUtils.glowing_eye_node_effects(separation_anxiety_enraged_settings.eye_color)

table.insert(separation_anxiety_enraged_node_effects, 1, {
	node_name = "j_head",
	vfx = {
		orphaned_policy = "destroy",
		particle_effect = "content/fx/particles/enemies/enraged_elites_rage",
		stop_type = "stop",
	},
})

templates.grudge_mark_separation_anxiety_enraged = {
	class_name = "buff",
	max_stacks = 1,
	predicted = false,
	stat_buffs = {
		[stat_buffs.damage] = separation_anxiety_enraged_settings.damage,
	},
	conditional_exit_func = function (template_data, template_context)
		return not HEALTH_ALIVE[template_context.unit]
	end,
	minion_effects = {
		node_effects_priority = minion_effects_priorities.mutators + 1,
		node_effects = separation_anxiety_enraged_node_effects,
	},
}

local pack_alpha_settings = _buff_settings("grudge_mark_houndmaster_pack_alpha")

templates.grudge_mark_houndmaster_pack_alpha = {
	class_name = "proc_buff",
	max_stacks = 1,
	predicted = false,
	proc_events = {
		[proc_events.on_death] = 1,
	},
	lerped_stat_buffs = {
		[stat_buffs.damage_taken_multiplier] = {
			min = 1,
			max = 1 - pack_alpha_settings.damage_reduction_per_hound * pack_alpha_settings.max_hounds_counted,
		},
	},
	lerp_t_func = function (t, start_time, duration, template_data, template_context)
		return template_data.lerp_t or 0
	end,
	start_func = function (template_data, template_context)
		template_data.pack = {}
		template_data.lerp_t = 0
	end,
	update_func = function (template_data, template_context, dt, t)
		if not template_context.is_server then
			return
		end

		local unit = template_context.unit

		if not HEALTH_ALIVE[unit] then
			return
		end

		local summoned_minions_extension = ScriptUnit.has_extension(unit, "summon_minions_system")

		if not summoned_minions_extension then
			return
		end

		local pack = template_data.pack

		table.clear(pack)

		local summoned_minions = summoned_minions_extension:summoned_minions()

		for i = 1, #summoned_minions do
			local hound = summoned_minions[i]

			if HEALTH_ALIVE[hound] then
				pack[#pack + 1] = hound
			end
		end

		local max_hounds_counted = pack_alpha_settings.max_hounds_counted

		template_data.lerp_t = math.min(#pack, max_hounds_counted) / max_hounds_counted
	end,
	proc_func = function (params, template_data, template_context)
		if not template_context.is_server then
			return
		end

		template_data.lerp_t = 0

		local t = FixedFrame.get_latest_fixed_time()
		local enrage_buff_name = pack_alpha_settings.enrage_buff_name
		local pack = template_data.pack

		for i = 1, #pack do
			local hound = pack[i]
			local hound_buff_extension = HEALTH_ALIVE[hound] and ScriptUnit.has_extension(hound, "buff_system")

			if hound_buff_extension then
				hound_buff_extension:add_internally_controlled_buff(enrage_buff_name, t)
			end
		end

		table.clear(pack)
	end,
}

local pack_alpha_enraged_settings = _buff_settings("grudge_mark_houndmaster_pack_alpha_enraged")
local pack_alpha_enraged_node_effects = GrudgeMarksUtils.glowing_eye_node_effects(pack_alpha_enraged_settings.eye_color)

table.insert(pack_alpha_enraged_node_effects, 1, {
	node_name = "j_head",
	vfx = {
		orphaned_policy = "destroy",
		particle_effect = "content/fx/particles/enemies/enraged_elites_rage",
		stop_type = "stop",
	},
})

templates.grudge_mark_houndmaster_pack_alpha_enraged = {
	class_name = "buff",
	max_stacks = 1,
	predicted = false,
	stat_buffs = {
		[stat_buffs.damage] = pack_alpha_enraged_settings.damage,
	},
	start_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		local attack_intensity_extension = ScriptUnit.has_extension(template_context.unit, "attack_intensity_system")

		if attack_intensity_extension then
			attack_intensity_extension:set_allow_all_attacks_duration(pack_alpha_enraged_settings.allow_all_attacks_duration)
		end
	end,
	conditional_exit_func = function (template_data, template_context)
		return not HEALTH_ALIVE[template_context.unit]
	end,
	minion_effects = {
		node_effects_priority = minion_effects_priorities.mutators + 1,
		node_effects = pack_alpha_enraged_node_effects,
	},
}

local short_leash_settings = _buff_settings("grudge_mark_houndmaster_short_leash")

templates.grudge_mark_houndmaster_short_leash = {
	class_name = "buff",
	max_stacks = 1,
	predicted = false,
	start_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		local summoned_minions_extension = ScriptUnit.has_extension(template_context.unit, "summon_minions_system")

		if not summoned_minions_extension then
			return
		end

		summoned_minions_extension:set_interval_multiplier(short_leash_settings.interval_multiplier)
		summoned_minions_extension:set_amount_multiplier(short_leash_settings.amount_multiplier)
	end,
}

local upset_stomach_buff_settings = _buff_settings("grudge_mark_upset_stomach")

local function _roll_stomach_contents(buff_settings)
	local breed_weights = buff_settings.breed_weights
	local breed_names = table.keys(breed_weights)

	table.sort(breed_names)

	local total_weight = 0

	for i = 1, #breed_names do
		total_weight = total_weight + breed_weights[breed_names[i]]
	end

	local min_num_minions = Managers.state.difficulty:get_table_entry_by_challenge(buff_settings.min_num_minions_by_challenge)
	local max_num_minions = Managers.state.difficulty:get_table_entry_by_challenge(buff_settings.max_num_minions_by_challenge)
	local num_minions = math.random(min_num_minions, max_num_minions)
	local stomach_contents = {}

	for i = 1, num_minions do
		stomach_contents[i] = GrudgeMarksUtils.roll_weighted_breed(breed_names, breed_weights, total_weight)
	end

	return stomach_contents
end

local function _set_beep_filter(wwise_world, source_id, obstruction, occlusion)
	if not wwise_world or not source_id then
		return
	end

	WwiseWorld.set_obstruction_and_occlusion(wwise_world, 0, source_id, obstruction, occlusion)
end

local function _stop_beep(template_data)
	local source_id = template_data.source_id

	if not source_id then
		return
	end

	local wwise_world = template_data.wwise_world

	template_data.source_id = nil

	if not wwise_world then
		return
	end

	WwiseWorld.trigger_resource_event(wwise_world, upset_stomach_buff_settings.beep_stop_event, source_id)
	WwiseWorld.destroy_manual_source(wwise_world, source_id)
end

local function _next_stomach_breed(stomach_contents)
	return stomach_contents and stomach_contents[#stomach_contents]
end

local function _sync_stomach_beep(template_data, template_context)
	if not template_context.is_server then
		return
	end

	local unit = template_context.unit
	local next_is_bomber = _next_stomach_breed(template_data.stomach_contents) == upset_stomach_buff_settings.poxwalker_bomber_breed_name

	if not next_is_bomber then
		GrudgeMarksUtils.finish_buff(unit, upset_stomach_buff_settings.beep_buff_name)

		return
	end

	local buff_extension = template_context.buff_extension

	if buff_extension:has_buff_using_buff_template(upset_stomach_buff_settings.beep_buff_name) then
		return
	end

	local t = FixedFrame.get_latest_fixed_time()

	buff_extension:add_internally_controlled_buff(upset_stomach_buff_settings.beep_buff_name, t)
end

local function _queue_stomach_minion(beast_unit, breed_name, spawn_position, spawn_rotation, target_unit, on_spawned)
	local side_id = ScriptUnit.extension(beast_unit, "side_system").side_id
	local minion_spawn_manager = Managers.state.minion_spawn
	local queue_entry = minion_spawn_manager:queue_minion_to_spawn(breed_name, spawn_position, spawn_rotation, side_id)

	queue_entry.optional_aggro_state = aggro_states.aggroed
	queue_entry.optional_target_unit = target_unit and HEALTH_ALIVE[target_unit] and target_unit or nil

	queue_entry.optional_on_spawned = function (spawned_unit)
		local t = FixedFrame.get_latest_fixed_time()
		local buff_extension = ScriptUnit.extension(spawned_unit, "buff_system")

		buff_extension:add_internally_controlled_buff(upset_stomach_buff_settings.minion_buff_name, t)

		if on_spawned then
			on_spawned(spawned_unit)
		end
	end
end

local function _explosion_stagger_minion(unit, attack_direction, attacker_unit)
	local breed = ScriptUnit.extension(unit, "unit_data_system"):breed()
	local stagger_type = stagger_types.explosion
	local duration = breed.stagger_durations[stagger_type]
	local immune_time = breed.stagger_immune_times[stagger_type] or 0

	Stagger.force_stagger(unit, stagger_type, attack_direction, duration, 1, immune_time, attacker_unit)
end

local function _vomit_stomach_content(params, template_data, template_context)
	local stomach_contents = template_data.stomach_contents

	if not stomach_contents or #stomach_contents == 0 then
		return
	end

	local unit = template_context.unit
	local node_index = GrudgeMarksUtils.get_node_index_safe(unit, upset_stomach_buff_settings.from_node)
	local flat_forward = GrudgeMarksUtils.flat_forward(unit, node_index, true)
	local origin = Unit.world_position(unit, node_index)
	local forward_offset = flat_forward * upset_stomach_buff_settings.spawn_forward_offset
	local vertical_offset = Vector3.up() * upset_stomach_buff_settings.spawn_vertical_offset
	local spawn_position = origin + forward_offset + vertical_offset
	local rotation_offset = Quaternion.from_euler_angles_xyz(unpack(upset_stomach_buff_settings.spawn_rotation_offset))
	local adjusted_forward = Quaternion.rotate(rotation_offset, flat_forward)
	local forward_rotation = Quaternion.look(adjusted_forward, Vector3.up())
	local breed_name = table.remove(stomach_contents)
	local direction_box = Vector3Box(adjusted_forward)
	local duration, length_scale, immune_time = upset_stomach_buff_settings.duration, upset_stomach_buff_settings.length_scale, upset_stomach_buff_settings.immune_time

	_queue_stomach_minion(unit, breed_name, spawn_position, forward_rotation, params.target_unit, function (spawned_unit)
		local attacker_unit = ALIVE[unit] and unit or nil
		local direction = direction_box:unbox()

		Stagger.force_stagger(spawned_unit, stagger_types.heavy, direction, duration, length_scale, immune_time, attacker_unit)
	end)
	_sync_stomach_beep(template_data, template_context)
end

local function _spawn_remaining_stomach_contents(params, template_data, template_context)
	local stomach_contents = template_data.stomach_contents

	if not stomach_contents or #stomach_contents == 0 then
		return
	end

	local unit = template_context.unit
	local explosion_position = params.position:unbox()
	local flat_forward = GrudgeMarksUtils.flat_forward(unit, 1, true)
	local blackboard = BLACKBOARDS[unit]
	local perception_component = blackboard and blackboard.perception
	local target_unit = perception_component and perception_component.target_unit
	local num_contents = #stomach_contents
	local angle_step = math.pi * 2 / num_contents
	local spawn_radius = upset_stomach_buff_settings.death_spawn_radius

	for i = 1, num_contents do
		local angle = angle_step * (i - 1)
		local direction = Quaternion.rotate(Quaternion.axis_angle(Vector3.up(), angle), flat_forward)
		local spawn_position = explosion_position + direction * spawn_radius
		local spawn_rotation = Quaternion.look(direction)
		local direction_box = Vector3Box(direction)

		_queue_stomach_minion(unit, stomach_contents[i], spawn_position, spawn_rotation, target_unit, function (spawned_unit)
			local attacker_unit = ALIVE[unit] and unit or nil

			_explosion_stagger_minion(spawned_unit, direction_box:unbox(), attacker_unit)
		end)
	end

	template_data.stomach_contents = nil

	_sync_stomach_beep(template_data, template_context)
end

templates.grudge_mark_upset_stomach = {
	class_name = "proc_buff",
	max_stacks = 1,
	predicted = false,
	start_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		template_data.stomach_contents = _roll_stomach_contents(upset_stomach_buff_settings)

		_sync_stomach_beep(template_data, template_context)
	end,
	proc_events = {
		[proc_events.on_beast_of_nurgle_vomit] = 1,
		[proc_events.on_beast_of_nurgle_death_explosion] = 1,
	},
	specific_proc_func = {
		[proc_events.on_beast_of_nurgle_vomit] = _vomit_stomach_content,
		[proc_events.on_beast_of_nurgle_death_explosion] = _spawn_remaining_stomach_contents,
	},
}
templates.grudge_mark_upset_stomach_beep = {
	class_name = "buff",
	max_stacks = 1,
	predicted = false,
	start_func = function (template_data, template_context)
		local wwise_world = template_context.wwise_world

		if not wwise_world then
			return
		end

		local unit = template_context.unit
		local node_index = GrudgeMarksUtils.get_node_index_safe(unit, upset_stomach_buff_settings.beep_node)
		local node_position = Unit.world_position(unit, node_index)
		local source_id = WwiseWorld.make_manual_source(wwise_world, node_position, Quaternion.identity())

		WwiseWorld.trigger_resource_event(wwise_world, upset_stomach_buff_settings.beep_start_event, source_id)

		local obstruction = upset_stomach_buff_settings.beep_obstruction or 0
		local occlusion = upset_stomach_buff_settings.beep_occlusion or 0

		_set_beep_filter(wwise_world, source_id, obstruction, occlusion)

		template_data.wwise_world = wwise_world
		template_data.source_id = source_id
		template_data.node_index = node_index
		template_data.obstruction = obstruction
		template_data.occlusion = occlusion
	end,
	update_func = function (template_data, template_context, dt, t)
		local source_id = template_data.source_id

		if not source_id then
			return
		end

		local unit = template_context.unit

		if not ALIVE[unit] then
			return
		end

		local node_position = Unit.world_position(unit, template_data.node_index)

		WwiseWorld.set_source_position(template_data.wwise_world, source_id, node_position)
		_set_beep_filter(template_data.wwise_world, source_id, template_data.obstruction or 0, template_data.occlusion or 0)
	end,
	stop_func = function (template_data, template_context)
		_stop_beep(template_data)
	end,
}

local STOMACH_ACID_COLOR = {
	1,
	0.47058823529411764,
	0,
}

templates.grudge_mark_upset_stomach_acid = {
	class_name = "buff",
	max_stacks = 1,
	predicted = false,
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local color = Vector3(STOMACH_ACID_COLOR[1], STOMACH_ACID_COLOR[2], STOMACH_ACID_COLOR[3])

		Unit.set_vector3_for_materials(unit, "stimmed_color", color, true)
	end,
	stop_func = function (template_data, template_context)
		local unit = template_context.unit

		Unit.set_vector3_for_materials(unit, "stimmed_color", Vector3(0, 0, 0), true)
	end,
	minion_effects = {
		node_effects_priority = minion_effects_priorities.mutators,
		node_effects = {
			{
				node_name = "j_spine",
				vfx = {
					material_emission = true,
					orphaned_policy = "destroy",
					particle_effect = "content/fx/particles/enemies/buff_pus_slime_orange",
					stop_type = "stop",
				},
			},
			{
				node_name = "j_spine",
				vfx = {
					orphaned_policy = "destroy",
					particle_effect = "content/fx/particles/enemies/buff_pus_slow_orange",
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

local function _spawn_plague_ogryn_chimney_smoke(template_data, template_context)
	local buff_settings = _buff_settings(template_context.template.name)
	local unit = template_context.unit
	local node_name = buff_settings.chimney_node

	if not Unit.has_node(unit, node_name) then
		return
	end

	local world = template_context.world
	local node_index = Unit.node(unit, node_name)
	local position = Unit.world_position(unit, node_index)
	local particle_name = buff_settings.chimney_smoke_vfx
	local effect_id = World.create_particles(world, particle_name, position, nil, nil, template_context.particle_group)

	World.link_particles(world, effect_id, unit, node_index, Matrix4x4.identity(), "stop")

	template_data.chimney_smoke_id = effect_id
end

local function _stop_plague_ogryn_chimney_smoke(template_data, world)
	local effect_id = template_data.chimney_smoke_id

	if not effect_id or not world then
		return
	end

	World.stop_spawning_particles(world, effect_id)

	template_data.chimney_smoke_id = nil
end

local _STOP_PLAGUE_OGRYN_FX_SLOTS = {
	"slot_body",
	"slot_vent",
}

local function _stop_plague_ogryn_fx(_, template_context)
	local unit = template_context.unit
	local visual_loadout_extension = ScriptUnit.has_extension(unit, "visual_loadout_system")

	if visual_loadout_extension then
		local slots = visual_loadout_extension:slot_items()

		for i = 1, #_STOP_PLAGUE_OGRYN_FX_SLOTS do
			local slot_data = slots[_STOP_PLAGUE_OGRYN_FX_SLOTS[i]]
			local item_unit = slot_data and slot_data.unit

			if item_unit then
				Unit.flow_event(item_unit, "on_death")
			end
		end
	end

	Unit.flow_event(unit, "stop_ambient_fx")
end

local fuming_settings = _buff_settings("grudge_mark_fuming")

templates.grudge_mark_fuming = {
	class_name = "buff",
	predicted = false,
	start_func = function (template_data, template_context)
		_stop_plague_ogryn_fx(template_data, template_context)
		_spawn_plague_ogryn_chimney_smoke(template_data, template_context)

		if not template_context.is_server then
			return
		end

		template_data.liquid_paint_id = LiquidArea.start_paint()
		template_data.nav_world = Managers.state.nav_mesh:nav_world()
		template_data.next_paint_t = 0

		local unit = template_context.unit
		local side = Managers.state.extension:system("side_system").side_by_unit[unit]

		template_data.source_side = side and side:name()
	end,
	pre_update_func = function (template_data, template_context, dt, t)
		if not template_context.is_server then
			return
		end

		local liquid_paint_id = template_data.liquid_paint_id

		if not liquid_paint_id or t < template_data.next_paint_t then
			return
		end

		template_data.next_paint_t = t + fuming_settings.fuming_paint_interval

		local unit = template_context.unit
		local node_index = GrudgeMarksUtils.get_node_index_safe(unit, fuming_settings.chimney_node)
		local offset = GrudgeMarksUtils.flat_forward(unit, node_index, true) * fuming_settings.offset_multiplier
		local position = Unit.world_position(unit, 1) + offset
		local not_on_other_liquids = false

		LiquidArea.paint(liquid_paint_id, fuming_settings.paint_distance, position, template_data.nav_world, fuming_settings.fuming_liquid_template, true, fuming_settings.brush_size, not_on_other_liquids, unit, nil, template_data.source_side)
	end,
	stop_func = function (template_data, template_context)
		_stop_plague_ogryn_fx(template_data, template_context)
		_stop_plague_ogryn_chimney_smoke(template_data, template_context.world)

		local liquid_paint_id = template_data.liquid_paint_id

		if not liquid_paint_id then
			return
		end

		LiquidArea.stop_paint(template_data.liquid_paint_id)

		template_data.liquid_paint_id = nil
	end,
}

local combustion_settings = _buff_settings("grudge_mark_combustion")
local combustion_body_fire = BurningSettings.buff_effects.minions.fire
local combustion_liquid_template = LiquidAreaTemplates[combustion_settings.liquid_area_template_name]

local function _combustion_eye_effect(node_name)
	local color = combustion_settings.eye_color

	return {
		node_name = node_name,
		vfx = {
			orphaned_policy = "stop",
			stop_type = "destroy",
			particle_effect = combustion_settings.eye_vfx,
			material_variables = {
				{
					material_name = "eye_flash_init",
					variable_name = "material_variable_21872256",
					value = color,
				},
				{
					material_name = "eye_glow",
					variable_name = "trail_color",
					value = color,
				},
				{
					material_name = "eye_socket",
					variable_name = "material_variable_21872256",
					value = color,
				},
			},
		},
	}
end

local function _spawn_combustion_aura(template_data, template_context)
	local world = template_context.world
	local unit = template_context.unit
	local particle_name = combustion_settings.aura_vfx
	local radius = combustion_settings.aura_radius
	local num_flames = combustion_settings.num_aura_flames
	local position = Unit.world_position(unit, 1)
	local particle_group = template_context.particle_group
	local effect_ids = {}

	for i = 1, num_flames do
		local angle = (i - 1) / num_flames * math.pi * 2
		local offset = Vector3(math.cos(angle) * radius, math.sin(angle) * radius, 0)
		local effect_id = World.create_particles(world, particle_name, position, nil, nil, particle_group)

		World.link_particles(world, effect_id, unit, 1, Matrix4x4.from_translation(offset), "stop")

		effect_ids[i] = effect_id
	end

	template_data.aura_effect_ids = effect_ids
end

local function _spawn_combustion_chimney_embers(template_data, template_context)
	local unit = template_context.unit
	local node_name = combustion_settings.chimney_node

	if not Unit.has_node(unit, node_name) then
		return
	end

	local world = template_context.world
	local node_index = Unit.node(unit, node_name)
	local position = Unit.world_position(unit, node_index)
	local particle_name = combustion_settings.ember_vfx
	local effect_id = World.create_particles(world, particle_name, position, nil, nil, template_context.particle_group)
	local offset = combustion_settings.ember_local_offset
	local pose = Matrix4x4.from_translation(Vector3(offset[1], offset[2], offset[3]))

	World.link_particles(world, effect_id, unit, node_index, pose, "stop")

	template_data.chimney_ember_id = effect_id
end

local function _stop_combustion_chimney_embers(template_data, world)
	local effect_id = template_data.chimney_ember_id

	if not effect_id or not world then
		return
	end

	World.destroy_particles(world, effect_id)

	template_data.chimney_ember_id = nil
end

local function _stop_combustion_aura(template_data, world)
	local effect_ids = template_data.aura_effect_ids

	if not effect_ids or not world then
		return
	end

	for i = 1, #effect_ids do
		World.destroy_particles(world, effect_ids[i])
	end

	template_data.aura_effect_ids = nil
end

local function _start_combustion(template_data, template_context)
	_stop_plague_ogryn_fx(template_data, template_context)
	_spawn_plague_ogryn_chimney_smoke(template_data, template_context)
	_spawn_combustion_chimney_embers(template_data, template_context)
	_spawn_combustion_aura(template_data, template_context)

	if not template_context.is_server then
		return
	end

	template_data.next_self_damage_t = FixedFrame.get_latest_fixed_time() + combustion_settings.self_damage_interval

	local unit = template_context.unit
	local navigation_extension = ScriptUnit.has_extension(unit, "navigation_system")

	if not navigation_extension then
		return
	end

	template_data.nav_world = navigation_extension:nav_world()
	template_data.liquid_paint_id = LiquidArea.start_paint()
	template_data.next_paint_t = 0

	local side = Managers.state.extension:system("side_system").side_by_unit[unit]

	template_data.source_side = side and side:name()
end

local function _update_combustion_self_damage(template_data, template_context, dt, t)
	if template_data.extinguished or not template_context.is_server then
		return
	end

	local unit = template_context.unit

	if not HEALTH_ALIVE[unit] then
		return
	end

	local fixed_t = FixedFrame.get_latest_fixed_time()

	if fixed_t < template_data.next_self_damage_t then
		return
	end

	local health_extension = ScriptUnit.has_extension(unit, "health_system")

	if not health_extension then
		return
	end

	template_data.next_self_damage_t = fixed_t + combustion_settings.self_damage_interval

	local damage = health_extension:max_health() * combustion_settings.self_damage_max_health_percent

	if damage <= 0 then
		return
	end

	health_extension:add_damage(damage, 0)

	if not health_extension:health_depleted() then
		return
	end

	MinionDeath.die(unit, nil, Vector3.up(), nil, "center_mass", DamageProfileTemplates.default, attack_types.buff, nil, false, damage_types.burning)
end

local function _update_combustion_trail(template_data, template_context, dt, t)
	if template_data.extinguished then
		return
	end

	local liquid_paint_id = template_data.liquid_paint_id

	if not liquid_paint_id or t < template_data.next_paint_t then
		return
	end

	local unit = template_context.unit

	if not HEALTH_ALIVE[unit] then
		return
	end

	template_data.next_paint_t = t + combustion_settings.paint_interval

	local flat_forward = GrudgeMarksUtils.flat_forward(unit)
	local back_offset = Vector3.zero()

	if Vector3.length_squared(flat_forward) > 0.001 then
		back_offset = Vector3.normalize(flat_forward) * combustion_settings.trail_back_offset
	end

	local liquid_position = POSITION_LOOKUP[unit] - back_offset + Vector3.up() * combustion_settings.liquid_height_offset
	local not_on_other_liquids = false

	LiquidArea.paint(liquid_paint_id, combustion_settings.max_liquid_paint_distance, liquid_position, template_data.nav_world, combustion_liquid_template, true, combustion_settings.liquid_paint_brush_size, not_on_other_liquids, unit, nil, template_data.source_side)
end

local function _stop_combustion_trail(template_data, template_context)
	local world = template_context.world

	_stop_plague_ogryn_chimney_smoke(template_data, world)
	_stop_combustion_chimney_embers(template_data, world)
	_stop_combustion_aura(template_data, world)

	local liquid_paint_id = template_data.liquid_paint_id

	if not liquid_paint_id then
		return
	end

	LiquidArea.stop_paint(liquid_paint_id)

	template_data.liquid_paint_id = nil
end

local _HOLY_GRENADE_EXPLOSION_PROFILES = {
	holy_grenade_explosion = true,
	holy_grenade_explosion_close = true,
}

local function _extinguish_combustion(template_data, template_context)
	template_data.extinguished = true

	_stop_combustion_trail(template_data, template_context)
	template_context.buff:force_finish()

	local t = FixedFrame.get_latest_fixed_time()

	template_context.buff_extension:add_internally_controlled_buff(combustion_settings.extinguished_buff_name, t)
end

local combustion_node_effects = {
	{
		node_name = "j_spine",
		vfx = {
			material_emission = true,
			orphaned_policy = "destroy",
			particle_effect = "content/fx/particles/enemies/buff_burning_stack_lvl04",
			stop_type = "stop",
			surface_effect_priority = true,
		},
		sfx = combustion_body_fire.node_effects[1].sfx,
	},
	_combustion_eye_effect("j_lefteye"),
	_combustion_eye_effect("j_righteye"),
}

local function _apply_combustion_burn(attacked_unit, owner_unit)
	if not attacked_unit or attacked_unit == owner_unit or not HEALTH_ALIVE[attacked_unit] then
		return
	end

	local buff_extension = ScriptUnit.has_extension(attacked_unit, "buff_system")

	if not buff_extension then
		return
	end

	local t = FixedFrame.get_latest_fixed_time()

	buff_extension:add_internally_controlled_buff(combustion_settings.burn_buff_name, t, "owner_unit", owner_unit)
end

templates.grudge_mark_combustion = {
	class_name = "proc_buff",
	max_stacks = 1,
	predicted = false,
	keywords = {
		keywords.damage_volume_burning,
		keywords.renegade_flamer_liquid_immunity,
		keywords.cultist_flamer_liquid_immunity,
		keywords.renegade_grenadier_liquid_immunity,
	},
	start_func = _start_combustion,
	update_func = _update_combustion_self_damage,
	pre_update_func = _update_combustion_trail,
	stop_func = _stop_combustion_trail,
	proc_events = {
		[proc_events.on_hit] = 1,
		[proc_events.on_minion_damage_taken] = 1,
	},
	check_proc_func = function (params)
		if _HOLY_GRENADE_EXPLOSION_PROFILES[params.damage_profile_name] then
			return true
		end

		return params.attack_type == attack_types.melee and _LANDED_ATTACK_RESULTS[params.attack_result] or false
	end,
	proc_func = function (params, template_data, template_context)
		if template_data.extinguished or not template_context.is_server then
			return
		end

		if _HOLY_GRENADE_EXPLOSION_PROFILES[params.damage_profile_name] then
			_extinguish_combustion(template_data, template_context)

			return
		end

		if not HEALTH_ALIVE[template_context.unit] then
			return
		end

		_apply_combustion_burn(params.attacked_unit, template_context.unit)
	end,
	minion_effects = {
		ailment_effect = combustion_body_fire.ailment_effect,
		node_effects_priority = minion_effects_priorities.mutators,
		material_vector = {
			name = "stimmed_color",
			value = combustion_settings.body_color,
			priority = minion_effects_priorities.mutators,
		},
		node_effects = combustion_node_effects,
	},
}
templates.grudge_mark_combustion_extinguished = {
	class_name = "buff",
	max_stacks = 1,
	predicted = false,
	start_func = function (template_data, template_context)
		local world = template_context.world
		local unit = template_context.unit
		local node_index = GrudgeMarksUtils.get_node_index_safe(unit, combustion_settings.extinguished_vapor_node)
		local position = Unit.world_position(unit, node_index)
		local particle_name = combustion_settings.extinguished_vapor_vfx
		local effect_id = World.create_particles(world, particle_name, position, nil, nil, template_context.particle_group)

		World.link_particles(world, effect_id, unit, node_index, Matrix4x4.identity(), "stop")
		World.set_particles_surface_effect(world, effect_id, unit, nil, nil, true)

		template_data.vapor_id = effect_id
	end,
	stop_func = function (template_data, template_context)
		local effect_id = template_data.vapor_id
		local world = template_context.world

		if not effect_id or not world then
			return
		end

		World.stop_spawning_particles(world, effect_id)

		template_data.vapor_id = nil
	end,
}
templates.grudge_mark_combustion_burn = {
	class_name = "interval_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/states_fire_buff_hud",
	hud_priority = 1,
	is_negative = true,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	duration = combustion_settings.burn_duration,
	interval = combustion_settings.burn_interval,
	keywords = {
		keywords.burning,
		keywords.prevent_toughness_replenish_except_abilities,
	},
	stat_buffs = {
		[stat_buffs.toughness_regen_rate_multiplier] = 0,
	},
	power_level = {
		default = {
			400,
			400,
			400,
			400,
			400,
		},
		player = MinionDifficultySettings.power_level.renegade_flamer_fire,
	},
	damage_template = DamageProfileTemplates.renegade_flamer_liquid_fire_burning,
	damage_type = damage_types.burning,
	interval_func = _player_scaled_dot_interval,
	minion_effects = combustion_body_fire,
}

local malign_influence_settings = _buff_settings("grudge_mark_malign_influence")

local function _add_malign_influence_peril(player_unit, charge_template, t)
	local unit_data_extension = ScriptUnit.has_extension(player_unit, "unit_data_system")

	if not unit_data_extension or not Breed.is_player(unit_data_extension:breed()) then
		return
	end

	local character_state_component = unit_data_extension:read_component("character_state")
	local is_knocked_down = PlayerUnitStatus.is_knocked_down(character_state_component)
	local is_hogtied = PlayerUnitStatus.is_hogtied(character_state_component)

	if is_knocked_down or is_hogtied then
		return
	end

	local warp_charge_component = unit_data_extension:write_component("warp_charge")

	WarpCharge.increase_immediate(t, nil, warp_charge_component, charge_template, player_unit)
	GrudgeMarksUtils.add_buff(player_unit, "malign_influence_player_debuff", t)
end

templates.malign_influence_player_debuff = {
	class_name = "buff",
	max_stacks = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	duration = malign_influence_settings.audio_queue_interval,
	start_func = function (template_data, template_context)
		if template_context.is_server then
			local fx_system = Managers.state.extension:system("fx_system")

			fx_system:trigger_wwise_event(malign_influence_settings.proc_sfx, nil, template_context.unit)
		end
	end,
}
templates.grudge_mark_malign_influence = _with_ground_aura({
	class_name = "proc_buff",
	max_stacks = 1,
	predicted = false,
	proc_events = {
		[proc_events.on_hit] = 1,
	},
	check_proc_func = function (params)
		return _is_upfront_damage(params) and _LANDED_ATTACK_RESULTS[params.attack_result] or false
	end,
	proc_func = function (params, template_data, template_context)
		if not template_context.is_server or not HEALTH_ALIVE[template_context.unit] then
			return
		end

		local attacked_unit = params.attacked_unit

		if not attacked_unit or not HEALTH_ALIVE[attacked_unit] then
			return
		end

		_add_malign_influence_peril(attacked_unit, malign_influence_settings.hit_charge_template, FixedFrame.get_latest_fixed_time())
	end,
	minion_effects = {
		node_effects_priority = minion_effects_priorities.mutators,
		material_vector = {
			name = "stimmed_color",
			value = malign_influence_settings.body_color,
			priority = minion_effects_priorities.mutators,
		},
		node_effects = {
			{
				node_name = "j_spine",
				vfx = {
					material_emission = true,
					orphaned_policy = "stop",
					stop_type = "stop",
					particle_effect = malign_influence_settings.lightning_particle_effect,
				},
			},
		},
	},
}, malign_influence_settings, {
	on_start = function (template_data, template_context)
		local unit = template_context.unit

		Unit.flow_event(unit, "stop_ambient_fx")
		Unit.flow_event(unit, "start_malign_influence_fx")
	end,
	on_stop = function (template_data, template_context)
		local unit = template_context.unit

		if ALIVE[unit] then
			Unit.flow_event(unit, "stop_malign_influence_fx")
		end
	end,
	on_player_tick = function (player_unit, template_context, t)
		_add_malign_influence_peril(player_unit, malign_influence_settings.tick_charge_template, t)
	end,
})

return templates
