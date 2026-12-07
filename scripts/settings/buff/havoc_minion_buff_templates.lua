-- chunkname: @scripts/settings/buff/havoc_minion_buff_templates.lua

local BuffSettings = require("scripts/settings/buff/buff_settings")
local BurningSettings = require("scripts/settings/burning/burning_settings")
local Blackboard = require("scripts/extension_systems/blackboard/utilities/blackboard")
local EffectTemplates = require("scripts/settings/fx/effect_templates")
local FixedFrame = require("scripts/utilities/fixed_frame")
local HavocMutatorLocalSettings = require("scripts/settings/havoc/havoc_mutator_local_settings")
local LiquidArea = require("scripts/extension_systems/liquid_area/utilities/liquid_area")
local LiquidAreaTemplates = require("scripts/settings/liquid_area/liquid_area_templates")
local bolstering_settings = HavocMutatorLocalSettings.bolstering_minions_01.buff_settings
local corrupted_settings = HavocMutatorLocalSettings.mutator_havoc_enemies_corrupted.buff_settings
local encroaching_garden_settings = HavocMutatorLocalSettings.mutator_encroaching_garden.buff_settings
local enraged_settings = HavocMutatorLocalSettings.mutator_havoc_enraged.buff_settings
local rotten_armor_settings = HavocMutatorLocalSettings.mutator_havoc_rotten_armor.buff_settings
local stimmed_minions_settings = HavocMutatorLocalSettings.mutator_stimmed_minions.buff_settings
local buff_keywords = BuffSettings.keywords
local buff_stat_buffs = BuffSettings.stat_buffs
local buff_targets = BuffSettings.targets
local minion_burning_buff_effects = BurningSettings.buff_effects.minions
local minion_effects_priorities = BuffSettings.minion_effects_priorities
local proc_events = BuffSettings.proc_events
local stat_buff_types = BuffSettings.stat_buff_types
local templates = {}

table.make_unique(templates)

local function _havoc_extension()
	return Managers.state.game_mode:game_mode():extension("havoc")
end

local function _current_havoc_rank()
	local havoc_extension = _havoc_extension()

	return havoc_extension and havoc_extension:get_current_rank()
end

local function _stat_buffs_from_settings(stat_buff_settings)
	local stat_buffs = {}

	for stat_name, value in pairs(stat_buff_settings) do
		stat_buffs[buff_stat_buffs[stat_name]] = value
	end

	return stat_buffs
end

local NEARBY_ALLIES_RESULTS = {}

local function _add_buff_to_nearby_allies(unit, position, radius, buff_template_name, optional_skip_keyword, optional_chance)
	local extension_manager = Managers.state.extension
	local side = extension_manager:system("side_system"):get_side_from_name("villains")
	local target_side_names = side:relation_side_names("allied")
	local broadphase = extension_manager:system("broadphase_system").broadphase

	table.clear(NEARBY_ALLIES_RESULTS)

	local num_results = broadphase.query(broadphase, position, radius, NEARBY_ALLIES_RESULTS, target_side_names)
	local t = Managers.time:time("gameplay")
	local fixed_t = FixedFrame.get_latest_fixed_time()
	local buffed_any = false

	for i = 1, num_results do
		local ally_unit = NEARBY_ALLIES_RESULTS[i]
		local passed_chance = not optional_chance or optional_chance > math.random()

		if ally_unit ~= unit and HEALTH_ALIVE[ally_unit] and passed_chance then
			local buff_extension = ScriptUnit.extension(ally_unit, "buff_system")

			if not optional_skip_keyword or not buff_extension:has_keyword(optional_skip_keyword) then
				buff_extension:add_internally_controlled_buff(buff_template_name, t)
				buff_extension:_update_stat_buffs_and_keywords(fixed_t)

				buffed_any = true
			end
		end
	end

	return buffed_any
end

local function _set_breed_hit_mass_multiplier(template_data, unit, multiplier)
	local unit_data_extension = ScriptUnit.extension(unit, "unit_data_system")
	local hit_mass = unit_data_extension:breed().hit_mass

	if type(hit_mass) == "table" then
		hit_mass = Managers.state.difficulty:get_table_entry_by_challenge(hit_mass)
	end

	template_data.breed_hit_mass = hit_mass

	local health_extension = ScriptUnit.extension(unit, "health_system")

	health_extension:set_hit_mass(hit_mass * multiplier)
end

local function _restore_breed_hit_mass(template_data, unit)
	local breed_hit_mass = template_data.breed_hit_mass

	if not breed_hit_mass or not HEALTH_ALIVE[unit] then
		return
	end

	local health_extension = ScriptUnit.extension(unit, "health_system")

	health_extension:set_hit_mass(breed_hit_mass)
end

local function _enable_self_gib_override(unit)
	local blackboard = BLACKBOARDS[unit]

	if not Blackboard.has_component(blackboard, "gib_override") then
		return
	end

	local gib_override = Blackboard.write_component(blackboard, "gib_override")

	gib_override.should_override = true
	gib_override.target_template = "havoc_self_gib"
	gib_override.override_hit_zone_name = "center_mass"
end

local function _set_anim_move_speed(unit, breed, value)
	local animation_variable_init = breed.animation_variable_init

	if not animation_variable_init or not animation_variable_init.anim_move_speed then
		return
	end

	local animation_extension = ScriptUnit.extension(unit, "animation_system")

	animation_extension:set_variable("anim_move_speed", value)
end

local GLOWING_EYES_PARTICLE_EFFECT = "content/fx/particles/enemies/red_glowing_eyes"
local EYE_NODES = {
	"j_lefteye",
	"j_righteye",
}
local EYE_AND_EYE_SOCKET_NODES = {
	"j_lefteye",
	"j_lefteyesocket",
	"j_righteye",
}

local function _stimm_eye_material_variables(color)
	return {
		{
			material_name = "eye_socket",
			variable_name = "material_variable_21872256",
			value = color,
		},
		{
			material_name = "eye_glow",
			variable_name = "trail_color",
			value = color,
		},
		{
			material_name = "eye_glow",
			variable_name = "material_variable_21872256_69bf7e2a",
			value = color,
		},
	}
end

local function _flash_eye_material_variables(color)
	return {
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
	}
end

local function _add_glowing_eye_node_effects(node_effects, node_names, material_variables_func, color)
	for i = 1, #node_names do
		node_effects[#node_effects + 1] = {
			node_name = node_names[i],
			vfx = {
				orphaned_policy = "stop",
				stop_type = "destroy",
				particle_effect = GLOWING_EYES_PARTICLE_EFFECT,
				material_variables = material_variables_func(color),
			},
		}
	end

	return node_effects
end

local function _add_stimm_eye_node_effects(node_effects, node_names, color)
	return _add_glowing_eye_node_effects(node_effects, node_names, _stimm_eye_material_variables, color)
end

local function _add_flash_eye_node_effects(node_effects, node_names, color)
	return _add_glowing_eye_node_effects(node_effects, node_names, _flash_eye_material_variables, color)
end

local function _stimmed_color_material_vector(color)
	return {
		name = "stimmed_color",
		value = color,
		priority = minion_effects_priorities.mutators,
	}
end

local function _lingering_node_vfx(node_name, particle_effect, optional_material_emission)
	return {
		node_name = node_name,
		vfx = {
			orphaned_policy = "destroy",
			stop_type = "stop",
			particle_effect = particle_effect,
			material_emission = optional_material_emission,
		},
	}
end

local BOLSTERING_COLOR = {
	0.98,
	0.27,
	0,
}
local BOLSTERING_MAX_STACKS = 5
local BOLSTERING_RADIUS = 4
local BOLSTERING_SCALE_PER_STACK = 0.02
local BOLSTERING_SHOCKWAVE_VFX = "content/fx/particles/enemies/bolstering_shockwave"
local BOLSTERING_MULTIPLIER = bolstering_settings.bolstering_multiplier
local BOLSTERING_STAT_BUFFS = bolstering_settings.bolstering_stat_buffs
local BOLSTERING_TEMPLATE_STAT_BUFFS = {}

for i = 1, #BOLSTERING_STAT_BUFFS do
	local stat_buff = BOLSTERING_STAT_BUFFS[i]

	BOLSTERING_TEMPLATE_STAT_BUFFS[buff_stat_buffs[stat_buff]] = 1
end

local function _scaled_color(color, scale)
	return {
		color[1] * scale,
		color[2] * scale,
		color[3] * scale,
	}
end

local BOLSTERING_STACK_MATERIAL_VECTORS = {
	_stimmed_color_material_vector(_scaled_color(BOLSTERING_COLOR, 0.25)),
	_stimmed_color_material_vector(_scaled_color(BOLSTERING_COLOR, 0.35)),
	_stimmed_color_material_vector(_scaled_color(BOLSTERING_COLOR, 0.65)),
	_stimmed_color_material_vector(_scaled_color(BOLSTERING_COLOR, 0.85)),
	_stimmed_color_material_vector(BOLSTERING_COLOR),
}
local BOLSTERING_MAX_STACK_NODE_EFFECTS = _add_stimm_eye_node_effects({}, EYE_NODES, BOLSTERING_COLOR)

local function _breed_bolstering_multiplier(breed)
	local tags = breed.tags

	if tags.captain or tags.cultist_captain then
		return BOLSTERING_MULTIPLIER.captain
	elseif tags.elite then
		return BOLSTERING_MULTIPLIER.elite
	elseif tags.special then
		return BOLSTERING_MULTIPLIER.special
	elseif tags.monster then
		return BOLSTERING_MULTIPLIER.monster
	end

	return BOLSTERING_MULTIPLIER.default
end

local function _set_bolstering_scale(unit, stack)
	local scale = 1 + stack * BOLSTERING_SCALE_PER_STACK

	Unit.set_local_scale(unit, 1, Vector3(scale, scale, scale))
end

local function _bolster_nearby_allies(unit)
	if not _havoc_extension() or not ALIVE[unit] then
		return
	end

	local position = POSITION_LOOKUP[unit]
	local attempted_bolster = _add_buff_to_nearby_allies(unit, position, BOLSTERING_RADIUS, "havoc_bolstering")

	if attempted_bolster then
		local fx_system = Managers.state.extension:system("fx_system")

		fx_system:trigger_vfx(BOLSTERING_SHOCKWAVE_VFX, position + Vector3(0, 0, 0.25), Unit.local_rotation(unit, 1))
	end
end

templates.havoc_bolstering = {
	class_name = "buff",
	predicted = false,
	keywords = {
		"bolstered",
	},
	max_stacks = BOLSTERING_MAX_STACKS,
	stat_buffs = BOLSTERING_TEMPLATE_STAT_BUFFS,
	stat_buff_multiplier = function (template_data, template_context)
		return template_data.multiplier or 0
	end,
	start_func = function (template_data, template_context)
		template_data.multiplier = _breed_bolstering_multiplier(template_context.breed)

		_set_bolstering_scale(template_context.unit, 1)
	end,
	on_stack_added_func = function (template_data, template_context, new_stack_count)
		_set_bolstering_scale(template_context.unit, new_stack_count)
	end,
	stop_func = function (template_data, template_context, extension_destroyed)
		if not template_context.is_server or extension_destroyed then
			return
		end

		_bolster_nearby_allies(template_context.unit)
	end,
	minion_effects = {
		node_effects_priority = minion_effects_priorities.mutators,
		material_vector = BOLSTERING_STACK_MATERIAL_VECTORS[1],
		stack_material_vectors = BOLSTERING_STACK_MATERIAL_VECTORS,
		stack_node_effects = {
			[BOLSTERING_MAX_STACKS] = BOLSTERING_MAX_STACK_NODE_EFFECTS,
		},
	},
}

local CORRUPTION_RADIUS = corrupted_settings.corruption_radius
local CORRUPTION_SPREAD_CHANCE_PER_RANK = corrupted_settings.rank_multipler
local CORRUPTION_FALLBACK_RANKS_PER_CHALLENGE = {
	5,
	10,
	15,
	20,
	25,
}

local function _burst_corruption(template_data, unit)
	if not ALIVE[unit] then
		return
	end

	local position = POSITION_LOOKUP[unit]
	local difficulty_manager = Managers.state.difficulty
	local rank = _current_havoc_rank() or difficulty_manager:get_table_entry_by_challenge(CORRUPTION_FALLBACK_RANKS_PER_CHALLENGE)
	local spread_chance = rank * CORRUPTION_SPREAD_CHANCE_PER_RANK
	local buff_template_name = corrupted_settings.buff_template_name

	_add_buff_to_nearby_allies(unit, position, CORRUPTION_RADIUS, buff_template_name, "corrupted", spread_chance)

	local fx_system = Managers.state.extension:system("fx_system")
	local vfx_position = position + Vector3(0, 0, corrupted_settings.node_offset)

	fx_system:trigger_vfx(corrupted_settings.vfx_name, vfx_position, Unit.local_rotation(unit, 1))

	local liquid_area_template = LiquidAreaTemplates[corrupted_settings.liquid_area_template_name]

	LiquidArea.try_create(position, Vector3.down(), template_data.nav_world, liquid_area_template, nil, nil, true)
end

templates.havoc_corrupted_enemies = {
	class_name = "buff",
	max_stacks = 1,
	predicted = false,
	keywords = {
		"corrupted",
	},
	start_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		local unit = template_context.unit
		local navigation_extension = ScriptUnit.extension(unit, "navigation_system")

		template_data.nav_world = navigation_extension:nav_world()

		_enable_self_gib_override(unit)
	end,
	stop_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		_burst_corruption(template_data, template_context.unit)
	end,
	minion_effects = {
		node_effects_priority = minion_effects_priorities.mutators,
		material_vector = _stimmed_color_material_vector(corrupted_settings.corruption_color),
		node_effects = {
			_lingering_node_vfx("j_spine", "content/fx/particles/enemies/buff_nurgle_blessing", true),
			_lingering_node_vfx("j_spine", "content/fx/particles/enemies/buff_nurgle_blessing_flies"),
			_lingering_node_vfx("j_spine1", "content/fx/particles/enemies/flies_1m"),
		},
	},
}

local ON_FIRE_RADIUS = 1
local ON_FIRE_RESULTS = {}

templates.common_minion_on_fire = {
	class_name = "interval_buff",
	interval = 0.5,
	max_stacks = 1,
	predicted = false,
	keywords = {
		buff_keywords.burning,
	},
	interval_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		local unit = template_context.unit
		local extension_manager = Managers.state.extension
		local side = extension_manager:system("side_system").side_by_unit[unit]
		local enemy_side_names = side:relation_side_names("enemy")
		local broadphase = extension_manager:system("broadphase_system").broadphase
		local num_results = broadphase.query(broadphase, POSITION_LOOKUP[unit], ON_FIRE_RADIUS, ON_FIRE_RESULTS, enemy_side_names)
		local t = FixedFrame.get_latest_fixed_time()

		for i = 1, num_results do
			local buff_extension = ScriptUnit.extension(ON_FIRE_RESULTS[i], "buff_system")

			if not buff_extension:has_keyword("stimmed") then
				buff_extension:add_internally_controlled_buff("hit_by_common_enemy_flame", t)
			end
		end
	end,
	minion_effects = minion_burning_buff_effects.fire,
}

local TOUGHENED_SKIN_COLOR = {
	0.8274509803921568,
	0.9882352941176471,
	0.011764705882352941,
}
local TOUGHENED_SKIN_FALLBACK_RANK = 40

templates.havoc_toughened_skin = {
	class_name = "buff",
	max_stacks = 1,
	predicted = false,
	stat_buffs = {
		[buff_stat_buffs.ranged_damage_taken_multiplier] = 1,
	},
	stat_buff_multiplier = function (template_data, template_context)
		return template_data.ranged_damage_taken_multiplier or 1
	end,
	start_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		local rank = _current_havoc_rank() or TOUGHENED_SKIN_FALLBACK_RANK

		template_data.ranged_damage_taken_multiplier = 0.1 + 0.01 * rank
	end,
	minion_effects = {
		node_effects_priority = minion_effects_priorities.mutators,
		material_vector = _stimmed_color_material_vector(TOUGHENED_SKIN_COLOR),
		node_effects = {
			_lingering_node_vfx("j_spine", "content/fx/particles/enemies/buff_pus_slime", true),
			_lingering_node_vfx("j_spine", "content/fx/particles/enemies/buff_pus_slow"),
			_lingering_node_vfx("j_spine1", "content/fx/particles/enemies/flies_1m"),
		},
	},
}

local ROTTEN_ARMOR_ANIM_MOVE_SPEED = 0.85
local ROTTEN_ARMOR_DAMAGE_THRESHOLDS = rotten_armor_settings.damage_thresholds
local ROTTEN_ARMOR_DAMAGE_REDUCTION_TEMPLATE_NAMES = rotten_armor_settings.damage_reduction_template_names

local function _on_rotten_armor_death(template_data, unit)
	if not ALIVE[unit] then
		return
	end

	local position = POSITION_LOOKUP[unit]
	local fx_system = Managers.state.extension:system("fx_system")

	fx_system:trigger_vfx(rotten_armor_settings.vfx_name, position + Vector3(0, 0, 0.25), Unit.local_rotation(unit, 1))
	fx_system:trigger_wwise_event(rotten_armor_settings.sfx_death_name, position)
	LiquidArea.try_create(position, Vector3.down(), template_data.nav_world, LiquidAreaTemplates.rotten_armor, nil, nil, true)
end

local function _update_rotten_armor_damage_reduction(unit, template_data, optional_first_start)
	local health_extension = ScriptUnit.has_extension(unit, "health_system")

	if not health_extension then
		return
	end

	local index = template_data.index
	local current_health_percent = health_extension:current_health_percent()
	local target_index = index

	for i = #ROTTEN_ARMOR_DAMAGE_THRESHOLDS, 1, -1 do
		if current_health_percent <= ROTTEN_ARMOR_DAMAGE_THRESHOLDS[i] then
			target_index = i

			break
		end
	end

	if not optional_first_start and target_index <= index then
		return
	end

	local buff_extension = ScriptUnit.has_extension(unit, "buff_system")

	if template_data.buff_index then
		buff_extension:remove_externally_controlled_buff(template_data.buff_index)

		template_data.buff_index = nil
	end

	local new_buff_template_name = ROTTEN_ARMOR_DAMAGE_REDUCTION_TEMPLATE_NAMES[target_index]

	if new_buff_template_name and not buff_extension:has_buff_using_buff_template(new_buff_template_name) then
		local t = Managers.time:time("gameplay")
		local _, buff_index = buff_extension:add_externally_controlled_buff(new_buff_template_name, t)

		template_data.buff_index = buff_index
	end

	template_data.index = target_index
end

templates.mutator_rotten_armor = {
	class_name = "proc_buff",
	predicted = false,
	proc_events = {
		[proc_events.on_minion_damage_taken] = 1,
	},
	keywords = {
		buff_keywords.rotten_armor,
	},
	start_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		local unit = template_context.unit
		local unit_data_extension = ScriptUnit.extension(unit, "unit_data_system")
		local navigation_extension = ScriptUnit.extension(unit, "navigation_system")

		template_data.nav_world = navigation_extension:nav_world()

		_set_anim_move_speed(unit, unit_data_extension:breed(), ROTTEN_ARMOR_ANIM_MOVE_SPEED)

		template_data.index = 1

		_update_rotten_armor_damage_reduction(unit, template_data, true)

		local fx_system = Managers.state.extension:system("fx_system")

		fx_system:start_template_effect(EffectTemplates.mutator_rotten_armor_stages, unit)
		_enable_self_gib_override(unit)
	end,
	proc_func = function (params, template_data, template_context)
		if not template_context.is_server then
			return
		end

		template_data.update_stat_reduction = true
	end,
	update_func = function (template_data, template_context, dt, t)
		if not template_context.is_server then
			return
		end

		local unit = template_context.unit

		if template_data.update_stat_reduction and HEALTH_ALIVE[unit] then
			_update_rotten_armor_damage_reduction(unit, template_data)

			template_data.update_stat_reduction = false
		end
	end,
	stop_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		_on_rotten_armor_death(template_data, template_context.unit)
	end,
	minion_effects = {
		node_effects = {
			{
				node_name = "j_head",
				sfx = {
					looping_wwise_start_event = "wwise/events/minions/play_fly_swarm_plague_loop_mutator",
					looping_wwise_stop_event = "wwise/events/minions/stop_fly_swarm_plague_loop_mutator",
				},
			},
		},
	},
}

local ENCROACHING_GARDEN_COLOR = encroaching_garden_settings.havoc_encroaching_garden_color
local ENCROACHING_GARDEN_RADIUS = encroaching_garden_settings.healing_radius
local ENCROACHING_GARDEN_HEALING_AMOUNT = encroaching_garden_settings.healing_amount_by_armor_type

templates.blessed_by_the_garden_immunity = {
	class_name = "buff",
	predicted = false,
	keywords = {
		buff_keywords.havoc_gardens_embrace,
	},
}
templates.havoc_encroaching_garden = {
	class_name = "interval_buff",
	predicted = false,
	keywords = {
		buff_keywords.havoc_gardens_embrace,
	},
	stat_buffs = _stat_buffs_from_settings(encroaching_garden_settings.stat_buff_settings),
	interval = encroaching_garden_settings.healing_frequency,
	interval_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		local unit = template_context.unit
		local position = POSITION_LOOKUP[unit]
		local skip_keyword = buff_keywords.havoc_gardens_embrace

		_add_buff_to_nearby_allies(unit, position, ENCROACHING_GARDEN_RADIUS, "blessed_by_the_garden", skip_keyword)
	end,
	minion_effects = {
		node_effects_priority = minion_effects_priorities.mutators + 1,
		node_effects = {
			_lingering_node_vfx("j_head", "content/fx/particles/enemies/buff_gardens_embrace_head"),
		},
	},
}
templates.blessed_by_the_garden = {
	class_name = "interval_buff",
	duration = 2,
	interval = 1,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	start_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		local unit_data_extension = ScriptUnit.extension(template_context.unit, "unit_data_system")

		template_data.breed_armor_type = unit_data_extension:breed().armor_type
	end,
	interval_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		local health_extension = ScriptUnit.extension(template_context.unit, "health_system")

		health_extension:add_heal(ENCROACHING_GARDEN_HEALING_AMOUNT[template_data.breed_armor_type])
	end,
	minion_effects = {
		node_effects_priority = minion_effects_priorities.mutators,
		node_effects = _add_flash_eye_node_effects({}, EYE_NODES, ENCROACHING_GARDEN_COLOR),
	},
	player_effects = {
		on_screen_effect = "content/fx/particles/screenspace/screen_gardens_embrace",
	},
}

local NURGLE_PARASITE_RADIUS = 5
local NURGLE_PARASITE_INTERVAL = 2
local NURGLE_PARASITE_HIT_MASS_MULTIPLIER = 1.5
local NURGLE_PARASITE_OUTLINE_COLOR = {
	0,
	10.75,
	0.005,
}
local NURGLE_MORALE_IMPROVED_COLOR = {
	0.7529411764705882,
	0.39215686274509803,
	0.5764705882352941,
}

templates.havoc_nurgle_elite_moral_improve = {
	class_name = "interval_buff",
	predicted = false,
	keywords = {
		buff_keywords.infested_head_armor_override,
		buff_keywords.has_nurgle_parasite,
	},
	interval = NURGLE_PARASITE_INTERVAL,
	interval_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		local unit = template_context.unit
		local position = POSITION_LOOKUP[unit]
		local skip_keyword = buff_keywords.has_nurgle_parasite

		_add_buff_to_nearby_allies(unit, position, NURGLE_PARASITE_RADIUS, "blessed_by_nurgle_parasite", skip_keyword)
	end,
	minion_effects = {
		node_effects = {
			{
				node_name = "j_head",
				vfx = {
					orphaned_policy = "destroy",
					particle_effect = "content/fx/particles/enemies/buff_taunted_1p",
					stop_type = "stop",
					material_variables = {
						{
							material_name = "outline",
							variable_name = "Color1",
							value = NURGLE_PARASITE_OUTLINE_COLOR,
						},
					},
				},
			},
		},
	},
}
templates.blessed_by_nurgle_parasite = {
	class_name = "buff",
	duration = 3,
	max_stacks = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	stat_buffs = {
		[buff_stat_buffs.impact_modifier] = -3,
		[buff_stat_buffs.suppressor_decay_multiplier] = -3,
	},
	start_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		_set_breed_hit_mass_multiplier(template_data, template_context.unit, NURGLE_PARASITE_HIT_MASS_MULTIPLIER)
	end,
	stop_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		_restore_breed_hit_mass(template_data, template_context.unit)
	end,
	minion_effects = {
		node_effects = _add_flash_eye_node_effects({}, EYE_AND_EYE_SOCKET_NODES, NURGLE_MORALE_IMPROVED_COLOR),
	},
}

local ENRAGED_COLOR = enraged_settings.enraged_color
local ENRAGED_HEALTH_PERCENT_THRESHOLD = enraged_settings.damage_required_to_trigger
local ENRAGED_TEMPLATE_NAME = enraged_settings.enraged_buff_template_name
local ENRAGED_IMMUNITY_DURATION = 999

templates.havoc_enraged_enemies_trigger = {
	class_name = "proc_buff",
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

		if health_extension:current_health_percent() >= ENRAGED_HEALTH_PERCENT_THRESHOLD then
			return
		end

		template_data.triggered = true

		local buff_extension = ScriptUnit.extension(unit, "buff_system")

		buff_extension:add_internally_controlled_buff(ENRAGED_TEMPLATE_NAME, Managers.time:time("gameplay"))
		buff_extension:_update_stat_buffs_and_keywords(FixedFrame.get_latest_fixed_time())
	end,
}

local ENRAGED_NODE_EFFECTS = {
	_lingering_node_vfx("j_head", "content/fx/particles/enemies/enraged_elites_rage"),
}

_add_flash_eye_node_effects(ENRAGED_NODE_EFFECTS, EYE_AND_EYE_SOCKET_NODES, ENRAGED_COLOR)

templates.havoc_enraged_enemies = {
	class_name = "buff",
	predicted = false,
	stat_buffs = _stat_buffs_from_settings(enraged_settings.stat_buff_settings),
	keywords = {
		"no_stagger",
	},
	start_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		local unit = template_context.unit
		local unit_data_extension = ScriptUnit.extension(unit, "unit_data_system")

		_set_breed_hit_mass_multiplier(template_data, unit, enraged_settings.hit_mass_multiplier)
		_set_anim_move_speed(unit, unit_data_extension:breed(), enraged_settings.move_variable_override)

		local suppression_extension = ScriptUnit.has_extension(unit, "suppression_system")

		if suppression_extension then
			local suppression_component = Blackboard.write_component(BLACKBOARDS[unit], "suppression")

			suppression_component.suppress_value = 0

			suppression_extension:add_suppression_immunity_duration(ENRAGED_IMMUNITY_DURATION)
		end

		local attack_intensity_extension = ScriptUnit.has_extension(unit, "attack_intensity_system")

		if attack_intensity_extension then
			attack_intensity_extension:set_allow_all_attacks_duration(ENRAGED_IMMUNITY_DURATION)
		end

		local fx_system = Managers.state.extension:system("fx_system")

		fx_system:trigger_wwise_event(enraged_settings.sfx_shout, POSITION_LOOKUP[unit])
	end,
	minion_effects = {
		node_effects_priority = minion_effects_priorities.mutators + 1,
		material_vector = _stimmed_color_material_vector(ENRAGED_COLOR),
		node_effects = ENRAGED_NODE_EFFECTS,
	},
}

local GREEN_STIMM_COLOR = {
	0,
	0.75,
	0.005,
}
local BLUE_STIMM_COLOR = {
	0,
	0.75,
	0.75,
}
local RED_STIMM_COLOR = {
	0.9,
	0,
	0.005,
}
local YELLOW_STIMM_COLOR = {
	0.7843137254901961,
	0.8745098039215686,
	0.0784313725490196,
}
local STIMM_NODE_EFFECTS_PRIORITY = minion_effects_priorities.mutators + 3
local RED_STIMM_ALLOW_ALL_ATTACKS_DURATION = 999
local blue_stimm_settings = stimmed_minions_settings.blue_stimm_settings
local green_stimm_settings = stimmed_minions_settings.green_stimm_settings
local red_stimm_settings = stimmed_minions_settings.red_stimm_settings
local yellow_stimm_settings = stimmed_minions_settings.yellow_stimm_settings

local function _stimm_minion_effects(spine_particle_effect, color)
	local node_effects = {
		{
			node_name = "j_spine",
			vfx = {
				orphaned_policy = "stop",
				stop_type = "destroy",
				particle_effect = spine_particle_effect,
			},
		},
	}

	_add_stimm_eye_node_effects(node_effects, EYE_NODES, color)

	return {
		node_effects_priority = STIMM_NODE_EFFECTS_PRIORITY,
		node_effects = node_effects,
	}
end

local function _ogryn_stimm_template(template, spine_particle_effect, color)
	local ogryn_template = table.clone(template)

	ogryn_template.minion_effects = _stimm_minion_effects(spine_particle_effect, color)

	return ogryn_template
end

templates.mutator_stimmed_minion_blue = {
	class_name = "buff",
	predicted = false,
	target = buff_targets.minion_only,
	keywords = {
		buff_keywords.stimmed,
		buff_keywords.super_armor_override,
	},
	stat_buffs = _stat_buffs_from_settings(blue_stimm_settings.stat_buff_settings),
	start_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		_set_breed_hit_mass_multiplier(template_data, template_context.unit, blue_stimm_settings.hit_mass_multiplier)
	end,
	stop_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		_restore_breed_hit_mass(template_data, template_context.unit)
	end,
	minion_effects = _stimm_minion_effects("content/fx/particles/enemies/buff_stimmed_speed", BLUE_STIMM_COLOR),
}
templates.mutator_stimmed_minion_green = {
	class_name = "proc_buff",
	duration = 100,
	predicted = false,
	target = buff_targets.minion_only,
	keywords = {
		buff_keywords.stimmed,
	},
	stat_buffs = _stat_buffs_from_settings(green_stimm_settings.stat_buff_settings),
	proc_events = {
		[proc_events.on_minion_damage_taken] = 1,
	},
	start_func = function (template_data, template_context)
		if not template_context.is_server or not Managers.state.difficulty then
			return
		end

		local heal_multiplier = Managers.state.difficulty:get_table_entry_by_challenge(green_stimm_settings.heal_multipliers)
		local health_extension = ScriptUnit.extension(template_context.unit, "health_system")

		template_data.health_pool = health_extension:max_health() * heal_multiplier
	end,
	proc_func = function (params, template_data, template_context)
		local unit = template_context.unit

		if not template_context.is_server or not HEALTH_ALIVE[unit] then
			return
		end

		local health_pool = template_data.health_pool

		if not health_pool or health_pool <= 0 then
			return
		end

		local heal_amount = math.min(health_pool, params.damage_amount)
		local health_extension = ScriptUnit.extension(unit, "health_system")

		health_extension:add_heal(heal_amount)

		template_data.health_pool = health_pool - heal_amount
	end,
	conditional_exit_func = function (template_data, template_context)
		return template_data.health_pool == 0
	end,
	minion_effects = _stimm_minion_effects("content/fx/particles/enemies/buff_stimmed_heal", GREEN_STIMM_COLOR),
}
templates.mutator_stimmed_minion_red = {
	class_name = "buff",
	predicted = false,
	target = buff_targets.minion_only,
	keywords = {
		buff_keywords.stimmed,
	},
	stat_buffs = _stat_buffs_from_settings(red_stimm_settings.stat_buff_settings),
	start_func = function (template_data, template_context)
		local attack_intensity_extension = ScriptUnit.has_extension(template_context.unit, "attack_intensity_system")

		if attack_intensity_extension then
			attack_intensity_extension:set_allow_all_attacks_duration(RED_STIMM_ALLOW_ALL_ATTACKS_DURATION)
		end
	end,
	conditional_exit_func = function (template_data, template_context)
		return not HEALTH_ALIVE[template_context.unit]
	end,
	minion_effects = _stimm_minion_effects("content/fx/particles/enemies/buff_stimmed_power", RED_STIMM_COLOR),
}
templates.mutator_stimmed_minion_yellow = {
	class_name = "buff",
	predicted = false,
	target = buff_targets.minion_only,
	keywords = {
		buff_keywords.stimmed,
	},
	stat_buffs = _stat_buffs_from_settings(yellow_stimm_settings.stat_buff_settings),
	start_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		_set_breed_hit_mass_multiplier(template_data, template_context.unit, yellow_stimm_settings.hit_mass_multiplier)
	end,
	stop_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		_restore_breed_hit_mass(template_data, template_context.unit)
	end,
	minion_effects = _stimm_minion_effects("content/fx/particles/enemies/buff_stimmed_ability", YELLOW_STIMM_COLOR),
}
templates.ogryn_mutator_stimmed_minion_blue = _ogryn_stimm_template(templates.mutator_stimmed_minion_blue, "content/fx/particles/enemies/buff_stimmed_ogryn_speed", BLUE_STIMM_COLOR)
templates.ogryn_mutator_stimmed_minion_green = _ogryn_stimm_template(templates.mutator_stimmed_minion_green, "content/fx/particles/enemies/buff_stimmed_ogryn_heal", GREEN_STIMM_COLOR)
templates.ogryn_mutator_stimmed_minion_red = _ogryn_stimm_template(templates.mutator_stimmed_minion_red, "content/fx/particles/enemies/buff_stimmed_ogryn_power", RED_STIMM_COLOR)
templates.ogryn_mutator_stimmed_minion_yellow = _ogryn_stimm_template(templates.mutator_stimmed_minion_yellow, "content/fx/particles/enemies/buff_stimmed_ogryn_ability", YELLOW_STIMM_COLOR)
templates.havoc_no_stagger = {
	class_name = "buff",
	predicted = false,
	keywords = {
		"no_stagger",
	},
}

return templates
