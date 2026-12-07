-- chunkname: @scripts/settings/buff/live_event_buff_templates/live_event_saints_grudge_buff_templates.lua

local AttackSettings = require("scripts/settings/damage/attack_settings")
local Breed = require("scripts/utilities/breed")
local BuffSettings = require("scripts/settings/buff/buff_settings")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local EffectTemplates = require("scripts/settings/fx/effect_templates")
local FixedFrame = require("scripts/utilities/fixed_frame")
local GrudgeMarksSettings = require("scripts/settings/boss/grudge_marks/grudge_marks_settings")
local GrudgeMarksUtils = require("scripts/settings/boss/grudge_marks/grudge_marks_utils")
local Health = require("scripts/utilities/health")
local attack_results = AttackSettings.attack_results
local attack_types = AttackSettings.attack_types
local buff_categories = BuffSettings.buff_categories
local keywords = BuffSettings.keywords
local proc_events = BuffSettings.proc_events
local stat_buffs = BuffSettings.stat_buffs
local SHRINE_BUFF_ATTACK_SPEED = 0.06
local SHRINE_BUFF_MOVEMENT_SPEED = 0.06
local SHRINE_BUFF_STAMINA_REGEN = 0.06
local IN_AREA_BUFF_MELEE_DAMAGE = 1
local IN_AREA_BUFF_RANGED_DAMAGE = 1
local IN_AREA_BUFF_TOUGHNESS_BONUS = 0.15
local IN_AREA_BUFF_RELOAD_SPEED = 0.15
local IN_AREA_BUFF_DODGE_SPEED_MULTIPLIER = 1.1
local IN_AREA_BUFF_DODGE_DISTANCE_MODIFIER = 0.2
local IN_AREA_BUFF_STAMINA_MODIFIER = 1
local _with_ground_aura = GrudgeMarksUtils.with_ground_aura

local function _buff_settings(buff_name)
	return GrudgeMarksSettings.buffs[buff_name]
end

local function _add_buff_tick(buff_name)
	return function (unit, template_context, t)
		GrudgeMarksUtils.add_buff(unit, buff_name, t)
	end
end

local AFFECTED_MINION_EFFECTS = {
	outline = "grudge_mark_affected",
}
local templates = {}

table.make_unique(templates)

templates.live_event_saints_grudge_shrine_buff = {
	always_show_in_hud = true,
	class_name = "buff",
	description = "The mere sight of the shrine fills you with awe, ",
	display_description = "loc_live_event_saints_grudge_shrine_buff_description",
	display_title = "loc_live_event_saints_grudge_shrine_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/live_event_buffs/live_event_saints_grudge_player_buff_icon",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_ability",
	max_stacks = 3,
	max_stacks_cap = 3,
	predicted = false,
	title = "Awe of the Saints",
	buff_category = buff_categories.live_event,
	stat_buffs = {
		[stat_buffs.attack_speed] = SHRINE_BUFF_ATTACK_SPEED,
		[stat_buffs.movement_speed] = SHRINE_BUFF_MOVEMENT_SPEED,
		[stat_buffs.stamina_regeneration_modifier] = SHRINE_BUFF_STAMINA_REGEN,
	},
	start_func = function (template_data, template_context)
		local buff_extension = ScriptUnit.extension(template_context.unit, "buff_system")

		template_data.buff_extension = buff_extension
	end,
}

local reckless_settings = _buff_settings("live_event_grudge_mark_reckless_buff")

templates.live_event_reckless_minion_buff = {
	always_show_in_hud = false,
	class_name = "buff",
	description = "A nearby Grudge Mark makes you reckless, dealing and taking increased damage.",
	display_title = "loc_live_event_reckless_minion_buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	title = "Reckless Minion",
	buff_category = buff_categories.live_event,
	duration = reckless_settings.tick_interval,
	stat_buffs = {
		[stat_buffs.damage] = reckless_settings.damage,
		[stat_buffs.damage_taken_multiplier] = reckless_settings.damage_taken_multiplier,
	},
	minion_effects = AFFECTED_MINION_EFFECTS,
}
templates.live_event_grudge_mark_reckless_buff = _with_ground_aura({
	always_show_in_hud = false,
	class_name = "buff",
	description = "The Grudge Mark has been applied to you, making you and nearby minions deal and take increased damage.",
	display_title = "loc_live_event_grudge_mark_reckless_buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	title = "Grudge Mark: Reckless",
	buff_category = buff_categories.live_event,
	stat_buffs = {
		[stat_buffs.damage] = reckless_settings.damage,
		[stat_buffs.damage_taken_multiplier] = reckless_settings.damage_taken_multiplier,
	},
}, reckless_settings, {
	on_minion_tick = _add_buff_tick(reckless_settings.minion_buff_name),
})

local deflective_settings = _buff_settings("live_event_grudge_mark_deflective_buff")

templates.live_event_deflective_minion_buff = {
	always_show_in_hud = false,
	class_name = "buff",
	description = "A nearby Grudge Mark grants you a chance to negate ranged and explosive damage.",
	display_title = "loc_live_event_deflective_minion_buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	title = "Deflective Minion",
	buff_category = buff_categories.live_event,
	duration = deflective_settings.tick_interval,
	keywords = {
		keywords.random_ranged_explosion_damage_immune,
	},
	stat_buffs = {
		[stat_buffs.random_damage_immunity_chance] = deflective_settings.random_damage_immunity_chance,
	},
	minion_effects = AFFECTED_MINION_EFFECTS,
}
templates.live_event_grudge_mark_deflective_buff = _with_ground_aura({
	always_show_in_hud = false,
	class_name = "buff",
	description = "The Grudge Mark has been applied to you, granting you and nearby minions a chance to negate ranged and explosive damage.",
	display_title = "loc_live_event_grudge_mark_deflective_buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	title = "Grudge Mark: Deflective",
	buff_category = buff_categories.live_event,
	keywords = {
		keywords.random_ranged_explosion_damage_immune,
	},
	stat_buffs = {
		[stat_buffs.random_damage_immunity_chance] = deflective_settings.random_damage_immunity_chance,
	},
}, deflective_settings, {
	on_minion_tick = _add_buff_tick(deflective_settings.minion_buff_name),
})

local jinxed_settings = _buff_settings("live_event_grudge_mark_jinxed_buff")

templates.live_event_jinxed_minion_buff = {
	always_show_in_hud = false,
	class_name = "buff",
	description = "A nearby Grudge Mark makes you immune to critical strikes.",
	display_title = "loc_live_event_jinxed_minion_buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	title = "Jinxed Minion",
	buff_category = buff_categories.live_event,
	duration = jinxed_settings.tick_interval,
	keywords = {
		keywords.critical_strike_immune,
	},
	minion_effects = AFFECTED_MINION_EFFECTS,
}
templates.live_event_grudge_mark_jinxed_buff = _with_ground_aura({
	always_show_in_hud = false,
	class_name = "buff",
	description = "The Grudge Mark has been applied to you, making you and nearby minions immune to critical strikes.",
	display_title = "loc_live_event_grudge_mark_jinxed_buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	title = "Grudge Mark: Jinxed",
	buff_category = buff_categories.live_event,
	keywords = {
		keywords.critical_strike_immune,
	},
}, jinxed_settings, {
	on_minion_tick = _add_buff_tick(jinxed_settings.minion_buff_name),
})

local resistant_settings = _buff_settings("live_event_grudge_mark_resistant_buff")

templates.live_event_resistant_buff = {
	always_show_in_hud = false,
	class_name = "buff",
	description = "A nearby Grudge Mark makes you take reduced damage.",
	display_title = "loc_live_event_resistant_buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	title = "Resistant",
	buff_category = buff_categories.live_event,
	duration = resistant_settings.tick_interval,
	stat_buffs = {
		[stat_buffs.damage_taken_multiplier] = resistant_settings.damage_taken_multiplier,
	},
	minion_effects = AFFECTED_MINION_EFFECTS,
}

local _add_resistant_buff_tick = _add_buff_tick(resistant_settings.minion_buff_name)

templates.live_event_grudge_mark_resistant_buff = _with_ground_aura({
	always_show_in_hud = false,
	class_name = "buff",
	description = "The Grudge Mark has been applied to you, making you, nearby minions and nearby players take reduced damage.",
	display_title = "loc_live_event_grudge_mark_resistant_buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	title = "Grudge Mark: Resistant",
	buff_category = buff_categories.live_event,
	stat_buffs = {
		[stat_buffs.damage_taken_multiplier] = resistant_settings.damage_taken_multiplier,
	},
}, resistant_settings, {
	on_minion_tick = _add_resistant_buff_tick,
	on_player_tick = _add_resistant_buff_tick,
})

local quickened_settings = _buff_settings("live_event_grudge_mark_quickened_buff")

templates.live_event_grudge_mark_quickened_buff = {
	always_show_in_hud = false,
	class_name = "buff",
	description = "A Grudge Mark grants you increased attack and movement speed.",
	display_title = "loc_live_event_quickened_buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	title = "Quickened",
	buff_category = buff_categories.live_event,
	stat_buffs = {
		[stat_buffs.attack_speed] = quickened_settings.attack_speed,
		[stat_buffs.movement_speed] = quickened_settings.movement_speed,
	},
}
templates.live_event_saints_grudge_boss_damage_brackets = {
	always_show_in_hud = false,
	class_name = "buff",
	description = "Large hits are progressively reduced: the bigger the hit, the larger the share that gets mitigated.",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	title = "Saints Grudge Boss Damage Brackets",
	buff_category = buff_categories.live_event,
	keywords = {
		keywords.saints_grudge_boss_damage_brackets,
	},
}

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

local function _is_player_unit(unit)
	local unit_data_extension = unit and ScriptUnit.has_extension(unit, "unit_data_system")
	local breed = unit_data_extension and unit_data_extension:breed()

	return Breed.is_player(breed)
end

local lifesteal_settings = _buff_settings("live_event_grudge_mark_lifesteal_buff")

templates.live_event_grudge_mark_lifesteal_buff = {
	always_show_in_hud = false,
	class_name = "proc_buff",
	description = "Regains health based on damage dealt to players.",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	title = "Grudge Mark: Lifesteal",
	buff_category = buff_categories.live_event,
	proc_events = {
		[proc_events.on_hit] = 1,
	},
	check_proc_func = function (params)
		return _LANDED_ATTACK_RESULTS[params.attack_result] and _is_player_unit(params.attacked_unit) or false
	end,
	start_func = function (template_data, template_context)
		template_data.next_beam_t_by_unit = {}
		template_data.pending_damage = 0
		template_data.next_heal_t = 0
	end,
	proc_func = function (params, template_data, template_context, t)
		local unit = template_context.unit

		if not template_context.is_server or not HEALTH_ALIVE[unit] then
			return
		end

		template_data.pending_damage = template_data.pending_damage + (params.damage or 0)

		local attacked_unit = params.attacked_unit
		local next_beam_t_by_unit = template_data.next_beam_t_by_unit
		local can_spawn_beam = ALIVE[attacked_unit] and t >= (next_beam_t_by_unit[attacked_unit] or 0)

		if not can_spawn_beam then
			return
		end

		next_beam_t_by_unit[attacked_unit] = t + lifesteal_settings.beam_interval

		local fx_system = Managers.state.extension:system("fx_system")
		local global_effect_id = fx_system:start_template_effect(EffectTemplates.grudge_mark_life_steal_beam, unit, nil, nil, attacked_unit)

		fx_system:release_template_effect_ownership(global_effect_id)
	end,
	update_func = function (template_data, template_context, dt, t)
		local unit = template_context.unit

		if not template_context.is_server or not HEALTH_ALIVE[unit] then
			return
		end

		if t < template_data.next_heal_t then
			return
		end

		template_data.next_heal_t = t + lifesteal_settings.heal_interval

		local pending_damage = template_data.pending_damage

		if pending_damage <= 0 then
			return
		end

		template_data.pending_damage = 0

		local max_health = Health.max_health(unit) or 0
		local heal_amount = math.min(pending_damage * lifesteal_settings.damage_to_heal_ratio, max_health * lifesteal_settings.max_health_percent_per_interval)

		Health.add(unit, heal_amount, DamageSettings.heal_types.leech)
	end,
}

local regenerative_settings = _buff_settings("live_event_grudge_mark_regenerative_buff")

templates.live_event_grudge_mark_regenerative_buff = {
	allow_proc_while_active = true,
	always_show_in_hud = false,
	class_name = "proc_buff",
	description = "Regenerates health after a few seconds without taking damage.",
	predicted = false,
	proc_while_active_refresh = true,
	title = "Grudge Mark: Regenerative",
	buff_category = buff_categories.live_event,
	proc_events = {
		[proc_events.on_minion_damage_taken] = 1,
	},
	active_duration = regenerative_settings.time_until_regen,
	proc_func = function (params, template_data, template_context)
		template_data.regenerating = false
	end,
	proc_end_func = function (template_data, template_context)
		template_data.regenerating = true
		template_data.next_regen_t = FixedFrame.get_latest_fixed_time()
	end,
	update_func = function (template_data, template_context, dt, t)
		local unit = template_context.unit

		if not template_context.is_server or not HEALTH_ALIVE[unit] then
			return
		end

		if not template_data.regenerating or t < template_data.next_regen_t then
			return
		end

		template_data.next_regen_t = t + regenerative_settings.interval

		local health_percent = Health.current_health_percent(unit) or 0

		if health_percent >= 1 or health_percent <= 0 then
			return
		end

		local max_health = Health.max_health(unit) or 0

		Health.add(unit, max_health * regenerative_settings.regeneration_multiplier, DamageSettings.heal_types.heal_over_time_tick)
	end,
}

local slowing_settings = _buff_settings("live_event_grudge_mark_slowing_buff")

templates.live_event_grudge_mark_slowing_buff = {
	always_show_in_hud = false,
	class_name = "proc_buff",
	description = "Melee hits slow the player that was hit.",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	title = "Grudge Mark: Slowing",
	buff_category = buff_categories.live_event,
	proc_events = {
		[proc_events.on_hit] = 1,
	},
	check_proc_func = function (params)
		return params.attack_type == attack_types.melee and _LANDED_ATTACK_RESULTS[params.attack_result] or false
	end,
	proc_func = function (params, template_data, template_context)
		if not template_context.is_server or not HEALTH_ALIVE[template_context.unit] then
			return
		end

		GrudgeMarksUtils.add_buff_to_player(params.attacked_unit, slowing_settings.debuff_name)
	end,
}

local slowing_debuff_settings = _buff_settings("live_event_slowing_debuff")

templates.live_event_slowing_debuff = {
	always_show_in_hud = false,
	class_name = "buff",
	description = "A Grudge Mark has reduced your movement speed.",
	is_negative = true,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	title = "Slowed",
	buff_category = buff_categories.live_event,
	duration = slowing_debuff_settings.duration,
	stat_buffs = {
		[stat_buffs.movement_speed] = slowing_debuff_settings.movement_speed,
	},
}

local vengeful_settings = _buff_settings("live_event_grudge_mark_vengeful_buff")
local _vengeful_focus_unit_by_unit = {}

local function _top_damage_dealer(damage_by_unit)
	local best_unit, best_damage = nil, 0

	for unit, damage in pairs(damage_by_unit) do
		if HEALTH_ALIVE[unit] and best_damage < damage then
			best_unit, best_damage = unit, damage
		end
	end

	return best_unit
end

templates.live_event_grudge_mark_vengeful_buff = {
	always_show_in_hud = false,
	class_name = "proc_buff",
	description = "Focuses on the player that has dealt the most damage to it.",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	title = "Grudge Mark: Vengeful",
	buff_category = buff_categories.live_event,
	proc_events = {
		[proc_events.on_minion_damage_taken] = 1,
	},
	start_func = function (template_data, template_context)
		template_data.damage_by_unit = {}
		template_data.next_update_t = 0
	end,
	proc_func = function (params, template_data, template_context)
		if not template_context.is_server then
			return
		end

		local attacker_unit = params.attacking_unit_owner_unit or params.attacking_unit
		local damage = params.damage_amount or 0

		if damage <= 0 or not _is_player_unit(attacker_unit) then
			return
		end

		local damage_by_unit = template_data.damage_by_unit

		damage_by_unit[attacker_unit] = (damage_by_unit[attacker_unit] or 0) + damage
	end,
	update_func = function (template_data, template_context, dt, t)
		local unit = template_context.unit

		if not template_context.is_server or not HEALTH_ALIVE[unit] or t < template_data.next_update_t then
			return
		end

		template_data.next_update_t = t + vengeful_settings.update_interval

		local buff_extension = template_context.buff_extension
		local is_taunted = buff_extension:has_keyword(keywords.taunted)
		local focus_unit = not is_taunted and _top_damage_dealer(template_data.damage_by_unit) or nil
		local focus_buff_name = vengeful_settings.focus_buff_name
		local has_focus_buff = not focus_unit or buff_extension:has_buff_using_buff_template_with_owner(focus_buff_name, focus_unit)

		if focus_unit == _vengeful_focus_unit_by_unit[unit] and has_focus_buff then
			return
		end

		_vengeful_focus_unit_by_unit[unit] = focus_unit

		if focus_unit then
			buff_extension:add_internally_controlled_buff(focus_buff_name, t, "owner_unit", focus_unit)
			Managers.state.extension:system("perception_system"):register_prioritized_unit_update(unit)
		end
	end,
	stop_func = function (template_data, template_context)
		_vengeful_focus_unit_by_unit[template_context.unit] = nil
	end,
}
templates.live_event_vengeful_focus = {
	always_show_in_hud = false,
	buff_id = "taunted",
	class_name = "buff",
	description = "Focused on the player that has dealt the most damage.",
	predicted = false,
	title = "Vengeful Focus",
	buff_category = buff_categories.live_event,
	conditional_exit_func = function (template_data, template_context)
		if not template_context.is_server then
			return false
		end

		return _vengeful_focus_unit_by_unit[template_context.unit] ~= template_context.owner_unit
	end,
}

local steadfast_settings = _buff_settings("live_event_grudge_mark_steadfast_buff")

templates.live_event_grudge_mark_steadfast_buff = {
	always_show_in_hud = false,
	class_name = "buff",
	description = "Hits that would stagger have a chance not to.",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	title = "Grudge Mark: Steadfast",
	buff_category = buff_categories.live_event,
	stat_buffs = {
		[stat_buffs.random_stagger_immunity_chance] = steadfast_settings.random_stagger_immunity_chance,
	},
}
templates.live_event_saints_grudge_in_area_buff = {
	always_show_in_hud = false,
	class_name = "buff",
	description = "Saints Grudge Shrine Buff Description",
	display_description = "loc_live_event_saints_grudge_in_area_buff_description",
	display_title = "loc_live_event_saints_grudge_in_area_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/zealot/zealot_ability_bolstering_prayer",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_ability",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	title = "Saints Grudge Shrine Buff",
	buff_category = buff_categories.live_event,
	stat_buffs = {
		[stat_buffs.attack_speed] = SHRINE_BUFF_ATTACK_SPEED,
		[stat_buffs.movement_speed] = SHRINE_BUFF_MOVEMENT_SPEED,
		[stat_buffs.stamina_regeneration_modifier] = SHRINE_BUFF_STAMINA_REGEN,
		[stat_buffs.melee_damage] = IN_AREA_BUFF_MELEE_DAMAGE,
		[stat_buffs.ranged_damage] = IN_AREA_BUFF_RANGED_DAMAGE,
		[stat_buffs.toughness_bonus] = IN_AREA_BUFF_TOUGHNESS_BONUS,
		[stat_buffs.reload_speed] = IN_AREA_BUFF_RELOAD_SPEED,
		[stat_buffs.dodge_speed_multiplier] = IN_AREA_BUFF_DODGE_SPEED_MULTIPLIER,
		[stat_buffs.dodge_distance_modifier] = IN_AREA_BUFF_DODGE_DISTANCE_MODIFIER,
		[stat_buffs.stamina_modifier] = IN_AREA_BUFF_STAMINA_MODIFIER,
	},
}

return templates
