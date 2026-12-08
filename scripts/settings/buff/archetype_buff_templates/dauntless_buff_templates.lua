-- chunkname: @scripts/settings/buff/archetype_buff_templates/dauntless_buff_templates.lua

local Action = require("scripts/utilities/action/action")
local Ammo = require("scripts/utilities/ammo")
local Attack = require("scripts/utilities/attack/attack")
local AttackIntensity = require("scripts/utilities/attack_intensity")
local AttackSettings = require("scripts/settings/damage/attack_settings")
local Breed = require("scripts/utilities/breed")
local Breeds = require("scripts/settings/breed/breeds")
local BuffSettings = require("scripts/settings/buff/buff_settings")
local BuffUtils = require("scripts/settings/buff/buff_utils")
local CheckProcFunctions = require("scripts/settings/buff/helper_functions/check_proc_functions")
local ConditionalFunctions = require("scripts/settings/buff/helper_functions/conditional_functions")
local CriticalStrike = require("scripts/utilities/attack/critical_strike")
local DamageProfileTemplates = require("scripts/settings/damage/damage_profile_templates")
local DamageProfileSettings = require("scripts/settings/damage/damage_profile_settings")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local EffectTemplates = require("scripts/settings/fx/effect_templates")
local Explosion = require("scripts/utilities/attack/explosion")
local ExplosionTemplates = require("scripts/settings/damage/explosion_templates")
local FixedFrame = require("scripts/utilities/fixed_frame")
local HitZone = require("scripts/utilities/attack/hit_zone")
local Health = require("scripts/utilities/health")
local PlayerAssistNotifications = require("scripts/utilities/player_assist_notifications")
local PlayerCharacterConstants = require("scripts/settings/player_character/player_character_constants")
local PlayerDeath = require("scripts/utilities/player_death")
local PlayerUnitStatus = require("scripts/utilities/attack/player_unit_status")
local PowerLevelSettings = require("scripts/settings/damage/power_level_settings")
local ReloadStates = require("scripts/extension_systems/weapon/utilities/reload_states")
local ShoutAbility = require("scripts/extension_systems/ability/utilities/shout_ability")
local SpecialRulesSettings = require("scripts/settings/ability/special_rules_settings")
local Stamina = require("scripts/utilities/attack/stamina")
local Suppression = require("scripts/utilities/attack/suppression")
local TalentSettings = require("scripts/settings/talent/talent_settings")
local Toughness = require("scripts/utilities/toughness/toughness")
local Stagger = require("scripts/utilities/attack/stagger")
local WeaponTemplate = require("scripts/utilities/weapon/weapon_template")
local attack_types = AttackSettings.attack_types
local attack_results = AttackSettings.attack_results
local buff_keywords = BuffSettings.keywords
local damage_types = DamageSettings.damage_types
local buff_categories = BuffSettings.buff_categories
local damage_efficiencies = AttackSettings.damage_efficiencies
local heal_types = DamageSettings.heal_types
local keywords = BuffSettings.keywords
local minion_effects_priorities = BuffSettings.minion_effects_priorities
local permanent_heal_types = DamageSettings.permanent_heal_types
local proc_events = BuffSettings.proc_events
local slot_configuration = PlayerCharacterConstants.slot_configuration
local special_rules = SpecialRulesSettings.special_rules
local stagger_results = AttackSettings.stagger_results
local stat_buffs = BuffSettings.stat_buffs
local buff_proc_events = BuffSettings.proc_events
local talent_settings = TalentSettings.dauntless
local keystone_spell_slinger_talent_settings = talent_settings.keystones.spell_slinger
local keystone_radiance_talent_settings = talent_settings.keystones.radiance
local keystone_inferno_talent_settings = talent_settings.keystones.inferno
local keystone_magic_shield_talent_settings = talent_settings.keystones.magic_shield
local keystone_auto_chastise_talent_settings = talent_settings.keystones.auto_chastise
local BROADPHASE_RESULTS = {}
local DEFAULT_POWER_LEVEL = PowerLevelSettings.default_power_level
local MAX_STACK_COUNT = BuffSettings.max_stack_count
local EPSILON = 0.0001
local EPSILON_INVERSE = 1 / (EPSILON * 100)
local TOUGHNESS_SHARING_REASON = "shared"
local GENERIC_EXPLOSION = ExplosionTemplates.dauntless_generic_explosion
local templates = {}

table.make_unique(templates)

local function _penance_start_func(buff_name)
	return function (template_data, template_context)
		local unit = template_context.unit
		local t = FixedFrame.get_latest_fixed_time()
		local buff_extension = ScriptUnit.extension(unit, "buff_system")

		buff_extension:add_internally_controlled_buff(buff_name, t)
	end
end

local function _dauntless_template_data(buff_extension, buff_name)
	local buffs = buff_extension:buffs()

	for i = 1, #buffs do
		local buff = buffs[i]

		if buff:template_name() == buff_name then
			return buff:template_data()
		end
	end

	return nil
end

local HUD_PRIORITIES = {
	ability = 1,
	aura = 5,
	keystone = 2,
	talent = 3,
}
local COMBAT_ABILITY_TYPE = "combat_ability"
local GRENADE_ABILITY_TYPE = "grenade_ability"

local function _toughness_regen_over_time_on_proc_generator(on_proc_func)
	return {
		active_duration = 5,
		allow_proc_while_active = true,
		class_name = "proc_buff",
		hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_defensive_talent",
		hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
		predicted = false,
		toughness_regen_on_proc = 0.25,
		toughness_regen_per_second = 0.05,
		hud_priority = HUD_PRIORITIES.talents,
		proc_events = {
			[proc_events.on_kill] = 1,
		},
		check_proc_func = CheckProcFunctions.on_melee_kill,
		proc_func = function (params, template_data, template_context, t)
			if on_proc_func then
				on_proc_func(params, template_data, template_context, t)
			end

			template_data.toughness_left_to_restore = template_context.template.toughness_regen_on_proc
		end,
		update_func = function (template_data, template_context, dt, t)
			local is_proc_active = template_context.buff:is_proc_active(t)
			local toughness_left_to_restore = template_data.toughness_left_to_restore or 0

			if template_context.is_server and is_proc_active and toughness_left_to_restore > 0 then
				local toughness_to_regen = template_context.template.toughness_regen_per_second * dt

				template_data.toughness_left_to_restore = template_data.toughness_left_to_restore - toughness_to_regen

				Toughness.replenish_percentage(template_context.unit, toughness_to_regen, false, "dauntless_talent")
			end
		end,
	}
end

templates.dauntless_banner_buff = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_ability_banner",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_ability",
	hud_never_show_stacks = true,
	max_stacks = 4,
	max_stacks_cap = 4,
	predicted = false,
	skip_tactical_overlay = true,
	hud_priority = HUD_PRIORITIES.abilities,
	keywords = {
		keywords.dauntless_banner,
	},
	player_effects = {
		effect_template = EffectTemplates.dauntless_banner_blessed,
	},
}
templates.dauntless_banner_toughness_bonus = {
	class_name = "buff",
	predicted = false,
	refresh_duration_on_remove_stack = true,
	refresh_duration_on_stack = true,
	max_stacks = talent_settings.abilities.banner.buff_settings.max_stacks,
	max_stacks_cap = talent_settings.abilities.banner.buff_settings.max_stacks,
	duration = talent_settings.abilities.banner.buff_settings.interval + 0.2,
	stat_buffs = {
		[stat_buffs.toughness_bonus_flat] = talent_settings.abilities.banner.buff_settings.max_toughness / talent_settings.abilities.banner.buff_settings.max_stacks,
	},
}
templates.dauntless_ability_banner_faith_return = {
	class_name = "server_only_proc_buff",
	predicted = false,
	start_func = function (template_data, template_context)
		local owner_unit = template_context.owner_unit

		template_data.owner_unit_ability_extension = HEALTH_ALIVE[owner_unit] and ScriptUnit.has_extension(owner_unit, "buff_system")
	end,
	proc_events = {
		[proc_events.on_damage_taken] = 1,
	},
	check_proc_func = function (params, template_data, template_context, t)
		local damage_amount = params.damage_amount
		local owner_unit = template_context.owner_unit
		local owner_unit_ability_extension = template_data.owner_unit_ability_extension

		return damage_amount > 0 and HEALTH_ALIVE[owner_unit] and owner_unit_ability_extension
	end,
	proc_func = function (params, template_data, template_context, t)
		local owner_unit_ability_extension = template_data.owner_unit_ability_extension

		owner_unit_ability_extension:add_internally_controlled_buff("dauntless_ability_banner_faith_return_effect", t)
	end,
}
templates.dauntless_ability_banner_faith_return_effect = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_ability_banner_faith_return",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_ability",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	duration = talent_settings.abilities.banner.faith_return.duration,
	hud_priority = HUD_PRIORITIES.abilities,
	stat_buffs = {
		[stat_buffs.combat_ability_resource_regen_modifier] = talent_settings.abilities.banner.faith_return.combat_ability_resource_regen_modifier,
	},
	related_talents = {
		"dauntless_ability_banner_faith_return",
	},
}
templates.dauntless_ability_banner_vs_monsters = {
	class_name = "buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	keywords = {
		buff_keywords.dauntless_ability_banner_vs_monsters,
	},
	related_talents = {
		"dauntless_ability_banner_vs_monsters",
	},
}
templates.dauntless_ability_banner_vs_monsters_damage_taken_multiplier = {
	class_name = "conditional_switch_stat_buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	start_func = function (template_data, template_context)
		template_data.range_squared = talent_settings.abilities.banner.vs_monsters.range^2
	end,
	conditional_switch_stat_buffs = {
		{
			[stat_buffs.damage_taken_multiplier] = talent_settings.abilities.banner.vs_monsters.damage_taken,
		},
		{
			[stat_buffs.damage_taken_multiplier] = talent_settings.abilities.banner.vs_monsters.extra_damage_taken,
		},
	},
	conditional_switch_stat_buffs_func = function (template_data, template_context)
		local banner_unit = template_context.source_unit
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] and ALIVE[banner_unit] then
			local banner_position = Unit.world_position(banner_unit, 1)
			local unit_position = Unit.world_position(unit, 1)
			local distance_squared = Vector3.length_squared(banner_position - unit_position)

			if distance_squared <= template_data.range_squared then
				return 2
			end
		end

		return 1
	end,
	related_talents = {
		"dauntless_ability_banner_vs_monsters",
	},
}
templates.dauntless_prayer = {
	always_show_in_hud = true,
	class_name = "server_only_proc_buff",
	duration = 5,
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_ability_prayer",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_ability",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	hud_priority = HUD_PRIORITIES.abilities,
	keywords = {
		keywords.unkillable,
		keywords.undisableable,
	},
	stat_buffs = {
		[stat_buffs.damage_taken_multiplier] = talent_settings.abilities.prayer.damage_taken_multiplier,
	},
	proc_events = {
		[proc_events.on_player_hit_received] = 1,
	},
	start_func = function (template_data, template_context)
		template_data.remaining_bubble_restore_percentage = talent_settings.abilities.prayer_bubble.max_restore_ability_resource_percentage_per_prayer

		if template_context.is_server then
			local vfx = talent_settings.abilities.prayer.vfx
			local player_fx_extension = ScriptUnit.has_extension(template_context.unit, "fx_system")
			local vfx_position = POSITION_LOOKUP[template_context.unit]

			for i = 1, #vfx do
				player_fx_extension:spawn_particles(vfx[i], vfx_position)
			end
		end
	end,
	refresh_func = function (template_data, template_context, t)
		template_data.remaining_bubble_restore_percentage = talent_settings.abilities.prayer_bubble.max_restore_ability_resource_percentage_per_prayer

		if template_context.is_server then
			local vfx = talent_settings.abilities.prayer.vfx
			local player_fx_extension = ScriptUnit.has_extension(template_context.unit, "fx_system")
			local vfx_position = POSITION_LOOKUP[template_context.unit]

			for i = 1, #vfx do
				player_fx_extension:spawn_particles(vfx[i], vfx_position)
			end
		end
	end,
	proc_func = function (params, template_data, template_context, t)
		if template_context.is_server and template_context.owner_player and template_context.player ~= template_context.owner_player then
			Managers.stats:record_private("hook_dauntless_prayer_protect_allies", template_context.owner_player)
		end
	end,
	stop_func = function (template_data, template_context, extension_destroyed)
		local player_unit = template_context.unit

		if not template_context.is_server or not HEALTH_ALIVE[player_unit] or extension_destroyed then
			return
		end

		local has_explosion_on_expire_keyword = template_context.buff_extension:has_keyword(keywords.dauntless_prayer_explodes_on_expire)

		if has_explosion_on_expire_keyword then
			local player_position = POSITION_LOOKUP[player_unit]
			local target_explosion_template = ExplosionTemplates.hordes_buff_dauntless_prayer_explodes_on_expire

			Explosion.create_explosion(template_context.world, template_context.physics_world, player_position, Quaternion.identity(), player_unit, target_explosion_template, DEFAULT_POWER_LEVEL, 1, attack_types.explosion)
		end
	end,
	player_effects = {
		looping_wwise_start_event = "wwise/events/player/play_dauntless_ability_pray_buff_loop",
		looping_wwise_stop_event = "wwise/events/player/stop_dauntless_ability_pray_buff_loop",
		on_screen_effect = "content/fx/particles/screenspace/screen_dauntless_prayer_ability",
		wwise_state = {
			group = "player_ability",
			off_state = "none",
			on_state = "dauntless_ability_pray_buff_loop",
		},
	},
	related_talents = {
		"dauntless_ability_prayer",
	},
}

local function _generic_explosion_func(template_data, template_context)
	if not template_context.is_server then
		return
	end

	local player_unit = template_context.unit
	local player_position = POSITION_LOOKUP[player_unit]
	local explosion_position = player_position + Vector3(0, 0, 0.65)
	local explosion_template = GENERIC_EXPLOSION

	Explosion.create_explosion(template_context.world, template_context.physics_world, explosion_position, Quaternion.identity(), player_unit, explosion_template, DEFAULT_POWER_LEVEL, 1, attack_types.explosion)
end

templates.dauntless_empowering_prayer = {
	always_show_in_hud = true,
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_ability_prayer_empowering_prayer",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_ability",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	duration = talent_settings.abilities.prayer.duration + talent_settings.abilities.empowering_prayer.duration,
	hud_priority = HUD_PRIORITIES.abilities,
	stat_buffs = {
		[stat_buffs.movement_speed] = talent_settings.abilities.empowering_prayer.movement_speed,
	},
	keywords = {
		buff_keywords.stun_immune,
		buff_keywords.suppression_immune,
	},
	start_func = _generic_explosion_func,
	refresh_func = _generic_explosion_func,
	related_talents = {
		"dauntless_ability_empowering_prayer",
	},
}
templates.dauntless_prayer_holy = {
	always_show_in_hud = true,
	class_name = "server_only_proc_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_ability_prayer_holy",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_ability",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	duration = talent_settings.abilities.prayer.duration + talent_settings.abilities.prayer_holy.extra_duration,
	hud_priority = HUD_PRIORITIES.abilities,
	proc_events = {
		[proc_events.on_hit] = 1,
	},
	check_proc_func = CheckProcFunctions.all(CheckProcFunctions.any(CheckProcFunctions.on_melee_hit, CheckProcFunctions.on_ranged_hit), CheckProcFunctions.on_non_kill),
	proc_func = function (params, template_data, template_context, t)
		local hit_unit = params.attacked_unit
		local hit_unit_buff_extension = hit_unit and ScriptUnit.has_extension(hit_unit, "buff_system")

		if not HEALTH_ALIVE[hit_unit] or not hit_unit_buff_extension then
			return
		end

		local dot_buff_name = "holy"
		local stacks_to_add = talent_settings.abilities.prayer_holy.stacks

		hit_unit_buff_extension:add_internally_controlled_buff_with_stacks(dot_buff_name, stacks_to_add, t, "owner_unit", template_context.unit)
	end,
	related_talents = {
		"dauntless_ability_prayer_holy",
	},
}

local PRAYER_HEALING_MAX_DAMAGE_EVENTS = 128

local function _dauntless_prayer_healing_get_or_create_unit_damage_buffer(template_data, unit)
	local buffers_by_unit = template_data.damage_buffers_by_unit
	local buffer = buffers_by_unit[unit]

	if buffer then
		return buffer
	end

	buffer = {
		head = 1,
		size = 0,
		total = 0,
		times = Script.new_array(PRAYER_HEALING_MAX_DAMAGE_EVENTS),
		amounts = Script.new_array(PRAYER_HEALING_MAX_DAMAGE_EVENTS),
	}
	buffers_by_unit[unit] = buffer

	return buffer
end

local function _dauntless_prayer_healing_reset_damage_buffer(buffer)
	buffer.head = 1
	buffer.size = 0
	buffer.total = 0
end

local function _dauntless_prayer_healing_prune_unit_damage_buffer(buffer, t, window)
	local size = buffer.size

	if size <= 0 then
		return
	end

	local times = buffer.times
	local amounts = buffer.amounts
	local capacity = PRAYER_HEALING_MAX_DAMAGE_EVENTS
	local cutoff = t - window
	local head = buffer.head
	local total = buffer.total
	local oldest_index = head - size

	if oldest_index < 1 then
		oldest_index = oldest_index + capacity
	end

	while size > 0 and cutoff > times[oldest_index] do
		total = total - amounts[oldest_index]
		size = size - 1
		oldest_index = oldest_index + 1

		if capacity < oldest_index then
			oldest_index = 1
		end
	end

	buffer.size = size
	buffer.total = math.max(total, 0)
end

local function _dauntless_prayer_healing_record_damage(template_data, attacked_unit, damage_amount, t)
	if damage_amount <= 0 or not attacked_unit then
		return
	end

	local buffer = _dauntless_prayer_healing_get_or_create_unit_damage_buffer(template_data, attacked_unit)
	local window = template_data.damage_window

	_dauntless_prayer_healing_prune_unit_damage_buffer(buffer, t, window)

	local capacity = PRAYER_HEALING_MAX_DAMAGE_EVENTS

	if capacity <= buffer.size then
		local oldest_index = buffer.head - buffer.size

		if oldest_index < 1 then
			oldest_index = oldest_index + capacity
		end

		buffer.total = math.max(buffer.total - buffer.amounts[oldest_index], 0)
		buffer.size = buffer.size - 1
	end

	local head = buffer.head

	buffer.times[head] = t
	buffer.amounts[head] = damage_amount
	buffer.total = buffer.total + damage_amount
	buffer.size = buffer.size + 1
	buffer.head = head % capacity + 1
end

local function _dauntless_prayer_healing_consume_damage_in_window(template_data, unit, t, window)
	local buffer = template_data.damage_buffers_by_unit[unit]

	if not buffer or buffer.size <= 0 then
		return 0
	end

	_dauntless_prayer_healing_prune_unit_damage_buffer(buffer, t, window)

	local total = buffer.total

	_dauntless_prayer_healing_reset_damage_buffer(buffer)

	return total
end

local function _dauntless_prayer_healing_prune_damage_events(template_data, t, window)
	local buffers_by_unit = template_data.damage_buffers_by_unit

	for unit, buffer in pairs(buffers_by_unit) do
		if not ALIVE[unit] then
			buffers_by_unit[unit] = nil
		else
			_dauntless_prayer_healing_prune_unit_damage_buffer(buffer, t, window)
		end
	end
end

templates.dauntless_ability_prayer_healing_tracker = {
	class_name = "server_only_proc_buff",
	predicted = false,
	proc_events = {
		[proc_events.on_damage_taken] = 1,
	},
	check_proc_func = function (params, template_data, template_context, t)
		return params.damage_amount > 0 and params.attacked_unit ~= nil
	end,
	start_func = function (template_data, template_context)
		template_data.damage_buffers_by_unit = {}
		template_data.damage_window = talent_settings.abilities.prayer_healing.damage_window
	end,
	proc_func = function (params, template_data, template_context, t)
		_dauntless_prayer_healing_record_damage(template_data, params.attacked_unit, params.damage_amount, t)
	end,
	update_func = function (template_data, template_context, dt, t)
		_dauntless_prayer_healing_prune_damage_events(template_data, t, template_data.damage_window)
	end,
	related_talents = {
		"dauntless_ability_prayer_healing",
	},
}

local function _dauntless_prayer_healing_try_revive(template_data, template_context)
	if not template_context.is_server then
		return
	end

	local unit = template_context.unit
	local unit_data_extension = ScriptUnit.has_extension(unit, "unit_data_system")
	local character_state_component = unit_data_extension and unit_data_extension:read_component("character_state")

	if not character_state_component or not PlayerUnitStatus.is_knocked_down(character_state_component) then
		return
	end

	local t = FixedFrame.get_latest_fixed_time()
	local revive_window = talent_settings.abilities.prayer_healing.revive_window

	if revive_window < t - character_state_component.entered_t then
		return
	end

	local owner_unit = template_context.owner_unit
	local revived_player_fx_extension = ScriptUnit.has_extension(unit, "fx_system")
	local player_fx_extension = ScriptUnit.has_extension(owner_unit, "fx_system")

	if not revived_player_fx_extension or not player_fx_extension then
		return
	end

	local assisted_state_input_component = unit_data_extension:write_component("assisted_state_input")

	assisted_state_input_component.force_assist = true

	if ALIVE[unit] and owner_unit then
		PlayerAssistNotifications.show_notification(unit, owner_unit, "saved")
		revived_player_fx_extension:trigger_exclusive_wwise_event("wwise/events/player/play_dauntless_ability_pray_revive")
		player_fx_extension:trigger_wwise_events_local_only("wwise/events/player/play_dauntless_ability_pray_revive_husk", false, unit)
	end
end

local function _dauntless_prayer_healing_try_heal(template_data, template_context)
	if not template_context.is_server then
		return
	end

	local unit = template_context.unit
	local unit_data_extension = ScriptUnit.has_extension(unit, "unit_data_system")
	local character_state_component = unit_data_extension and unit_data_extension:read_component("character_state")

	if character_state_component and PlayerUnitStatus.is_knocked_down(character_state_component) then
		return
	end

	local owner_unit = template_context.owner_unit or unit
	local owner_buff_extension = ScriptUnit.has_extension(owner_unit, "buff_system")

	if not owner_buff_extension then
		return
	end

	local tracker_data = _dauntless_template_data(owner_buff_extension, "dauntless_ability_prayer_healing_tracker")

	if not tracker_data then
		return
	end

	local t = FixedFrame.get_latest_fixed_time()
	local damage_percentage = math.clamp01(talent_settings.abilities.prayer_healing.damage_percentage)
	local damage_window = talent_settings.abilities.prayer_healing.damage_window
	local heal_amount = _dauntless_prayer_healing_consume_damage_in_window(tracker_data, unit, t, damage_window) * damage_percentage

	if heal_amount <= 0 then
		return
	end

	local health_extension = ScriptUnit.has_extension(unit, "health_system")

	if health_extension then
		health_extension:add_heal(heal_amount, heal_types.buff)
	end
end

local function _dauntless_prayer_healing_on_apply(template_data, template_context)
	_dauntless_prayer_healing_try_revive(template_data, template_context)
	_dauntless_prayer_healing_try_heal(template_data, template_context)
end

templates.dauntless_ability_prayer_healing = {
	class_name = "buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	duration = talent_settings.abilities.prayer.duration,
	start_func = _dauntless_prayer_healing_on_apply,
	refresh_func = _dauntless_prayer_healing_on_apply,
	related_talents = {
		"dauntless_ability_prayer_healing",
	},
}
templates.dauntless_ability_prayer_automatic = {
	class_name = "proc_buff",
	predicted = false,
	conditional_keywords = {
		keywords.resist_death,
	},
	conditional_keywords_func = function (template_data, template_context)
		local unit = template_context.unit

		if not HEALTH_ALIVE[unit] then
			return
		end

		local has_uses

		if template_data.uses_state then
			has_uses = template_data.uses_state.remaining_uses > 0
		else
			has_uses = template_context.buff_extension:current_stacks("dauntless_ability_prayer_automatic_charges") > 0
		end

		if not has_uses then
			return false
		end

		local unkillable = template_context.buff_extension:has_keyword(keywords.unkillable)

		return not unkillable
	end,
	proc_events = {
		[proc_events.on_damage_taken] = 1,
	},
	start_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		local unit = template_context.unit

		if not HEALTH_ALIVE[unit] then
			return
		end

		local player = template_context.player
		local max_uses = talent_settings.abilities.prayer_automatic.max_uses
		local account_id = player:account_id()
		local storage_key = account_id and account_id ~= "no_account_id" and account_id or player:unique_id()
		local game_mode = Managers.state.game_mode:game_mode()
		local uses_by_player = game_mode.dauntless_prayer_automatic_uses

		if not uses_by_player then
			uses_by_player = {}
			game_mode.dauntless_prayer_automatic_uses = uses_by_player
		end

		local uses_state = uses_by_player[storage_key]

		if not uses_state then
			uses_state = {
				remaining_uses = max_uses,
			}
			uses_by_player[storage_key] = uses_state
		end

		template_data.uses_state = uses_state
		template_data.needs_charges_sync = true
	end,
	update_func = function (template_data, template_context, dt, t)
		if not template_data.needs_charges_sync then
			return
		end

		local unit = template_context.unit

		if not HEALTH_ALIVE[unit] then
			return
		end

		local buff_extension = template_context.buff_extension
		local charges_buff_name = "dauntless_ability_prayer_automatic_charges"
		local remaining_uses = template_data.uses_state.remaining_uses
		local current_stacks = buff_extension:current_stacks(charges_buff_name)

		if remaining_uses == current_stacks then
			template_data.needs_charges_sync = false

			return
		end

		if current_stacks < remaining_uses then
			buff_extension:add_internally_controlled_buff_with_stacks(charges_buff_name, remaining_uses - current_stacks, t)

			template_data.needs_charges_sync = false
		else
			local charges_buff
			local buffs = buff_extension:buffs()

			for i = 1, #buffs do
				local buff = buffs[i]

				if buff:template_name() == charges_buff_name then
					charges_buff = buff

					break
				end
			end

			if charges_buff then
				charges_buff:request_remove_stack()
			else
				template_data.needs_charges_sync = false
			end
		end
	end,
	check_proc_func = function (params, template_data, template_context)
		if not template_context.is_server then
			return false
		end

		local unit = template_context.unit

		if not HEALTH_ALIVE[unit] then
			return
		end

		if template_data.uses_state.remaining_uses <= 0 then
			return false
		end

		local unkillable = template_context.buff_extension:has_keyword(keywords.unkillable)

		if unkillable then
			return false
		end

		local would_die = CheckProcFunctions.would_die(params, template_data, template_context)

		return would_die
	end,
	proc_func = function (params, template_data, template_context, t)
		if not template_context.is_server then
			return
		end

		local unit = template_context.unit

		if not HEALTH_ALIVE[unit] then
			return
		end

		template_data.uses_state.remaining_uses = math.max(template_data.uses_state.remaining_uses - 1, 0)
		template_data.needs_charges_sync = true

		template_context.buff_extension:add_internally_controlled_buff("dauntless_prayer", t)

		local talent_extension = ScriptUnit.has_extension(unit, "talent_system")
		local has_prayer_holy = talent_extension and talent_extension:has_special_rule(special_rules.dauntless_prayer_holy)

		if has_prayer_holy then
			template_context.buff_extension:add_internally_controlled_buff("dauntless_prayer_holy", t, "owner_unit", unit)
		end
	end,
	stop_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		local unit = template_context.unit

		if not HEALTH_ALIVE[unit] then
			return
		end

		local buff_extension = template_context.buff_extension

		if not buff_extension then
			return
		end

		local charges_buff_name = "dauntless_ability_prayer_automatic_charges"
		local buffs = buff_extension:buffs()

		for i = 1, #buffs do
			local buff = buffs[i]

			if buff:template_name() == charges_buff_name then
				buff:force_finish()

				break
			end
		end
	end,
	related_talents = {
		"dauntless_ability_prayer_automatic",
	},
}
templates.dauntless_ability_prayer_automatic_charges = {
	always_show_in_hud = true,
	class_name = "buff",
	hud_always_show_stacks = true,
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_ability_prayer",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_ability",
	predicted = false,
	show_at_zero_stacks = false,
	max_stacks = talent_settings.abilities.prayer_automatic.max_uses,
	max_stacks_cap = talent_settings.abilities.prayer_automatic.max_uses,
	hud_priority = HUD_PRIORITIES.abilities,
	related_talents = {
		"dauntless_ability_prayer_automatic",
	},
}
templates.dauntless_ability_prayer_bubble = {
	class_name = "proc_buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = true,
	proc_events = {
		[proc_events.on_player_hit_received] = 1,
	},
	start_func = function (template_data, template_context)
		local unit = template_context.unit

		template_data.ability_extension = ScriptUnit.has_extension(unit, "ability_system")
		template_data.buff_extension = ScriptUnit.has_extension(unit, "buff_system")
	end,
	proc_func = function (params, template_data, template_context, t)
		local ability_extension = template_data.ability_extension
		local buff_extension = template_data.buff_extension

		if not ability_extension or not buff_extension then
			return
		end

		local prayer_data = _dauntless_template_data(buff_extension, "dauntless_prayer")

		if not prayer_data then
			return
		end

		local remaining_restore_percentage = prayer_data.remaining_bubble_restore_percentage or 0
		local per_hit_percentage = talent_settings.abilities.prayer_bubble.restore_ability_resource_percentage
		local amount_to_restore = math.min(per_hit_percentage, remaining_restore_percentage)

		if amount_to_restore <= 0 then
			return
		end

		ability_extension:restore_ability_resource_percentage(COMBAT_ABILITY_TYPE, amount_to_restore)

		prayer_data.remaining_bubble_restore_percentage = remaining_restore_percentage - amount_to_restore
	end,
	related_talents = {
		"dauntless_ability_prayer_bubble",
	},
}
templates.dauntless_buff_drone_player_buff = {
	always_show_in_hud = true,
	class_name = "buff",
	duration = 5,
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_defensive_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_ability",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	hud_priority = HUD_PRIORITIES.abilities,
	keywords = {
		keywords.invulnerable,
	},
	related_talents = {
		"dauntless_ability_buff_drone",
	},
}
templates.dauntless_ability_syringe_cleanse = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_ability_syringe_cleanse",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_ability",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	hud_priority = HUD_PRIORITIES.abilities,
	duration = talent_settings.abilities.syringe_cleanse.duration,
	total_corruption_healed = talent_settings.abilities.syringe_cleanse.corruption_heal_amount,
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local is_player = template_context.is_player

		if is_player then
			template_data.health_extension = ScriptUnit.has_extension(unit, "health_system")
		end

		template_data.total_corruption_healed = template_context.template.total_corruption_healed
	end,
	update_func = function (template_data, template_context, dt, t)
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local unit_health_extension = template_data.health_extension

			if unit_health_extension and template_context.is_server then
				local corruption_heal_per_second = template_data.total_corruption_healed / template_context.template.duration

				unit_health_extension:reduce_permanent_damage(corruption_heal_per_second * dt)
			end
		end
	end,
	related_talents = {
		"dauntless_ability_syringe_cleanse",
	},
}
templates.dauntless_ally_hit_by_whip = {
	buff_category = "talents",
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_ability_whip_allies",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_ability",
	hud_priority = 1,
	predicted = false,
	refresh_duration_on_remove_stack = true,
	refresh_duration_on_stack = false,
	max_stacks = talent_settings.abilities.whip_into_frenzy.max_stacks,
	max_stacks_cap = talent_settings.abilities.whip_into_frenzy.max_stacks,
	duration = talent_settings.abilities.whip_into_frenzy.duration,
	keywords = {
		buff_keywords.stun_immune,
		buff_keywords.suppression_immune,
	},
	stat_buffs = {
		[stat_buffs.attack_speed] = talent_settings.abilities.whip_into_frenzy.attack_speed,
		[stat_buffs.stamina_regeneration_modifier] = talent_settings.abilities.whip_into_frenzy.stamina_regeneration_modifier,
	},
	player_effects = {
		looping_wwise_start_event = "wwise/events/player/play_dauntless_ability_whip_ally_buff_loop",
		looping_wwise_stop_event = "wwise/events/player/stop_dauntless_ability_whip_ally_buff_loop",
		on_screen_effect = "content/fx/particles/screenspace/screen_dauntless_whip_allies",
	},
	related_talents = {
		"dauntless_ability_whip_allies",
	},
}
templates.dauntless_ability_whip_climbing_return = {
	class_name = "proc_buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	proc_events = {
		[proc_events.on_ability_used] = 1,
	},
	start_func = function (template_data, template_context)
		local player_unit = template_context.unit
		local unit_data_extension = ScriptUnit.extension(player_unit, "unit_data_system")

		template_data.weapon_action_component = unit_data_extension:read_component("weapon_action")
	end,
	check_proc_func = function (params, template_data, template_context, t)
		local combo_count = template_data.weapon_action_component and template_data.weapon_action_component.combo_count or 0

		return combo_count > 1
	end,
	proc_func = function (params, template_data, template_context, t)
		local unit = template_context.unit

		if not HEALTH_ALIVE[unit] then
			return
		end

		if not template_context.is_server then
			return
		end

		template_context.buff_extension:add_internally_controlled_buff("dauntless_ability_whip_climbing_return_effect", t)
	end,
}
templates.dauntless_ability_whip_climbing_return_effect = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_offensive_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_ability",
	predicted = false,
	refresh_duration_on_stack = true,
	max_stacks = talent_settings.abilities.whip_climbing_return.max_stacks,
	duration = talent_settings.abilities.whip_climbing_return.duration,
	hud_priority = HUD_PRIORITIES.abilities,
	stat_buffs = {
		[stat_buffs.power_level_modifier] = talent_settings.abilities.whip_climbing_return.power_level_modifier,
	},
	related_talents = {
		"dauntless_ability_whip_climbing_return",
	},
}
templates.dauntless_ability_holy_grenade_condemning = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.holy_grenade_condemning_impact] = talent_settings.abilities.holy_grenade.condemning_stagger_increase,
		[stat_buffs.holy_grenade_condemning_damage] = talent_settings.abilities.holy_grenade.condemning_damage_increase,
	},
}
templates.dauntless_holy_grenade_corruption_cleanse = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_ability_holy_grenade_cleanse",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_ability",
	is_negative = false,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	hud_priority = HUD_PRIORITIES.abilities,
	duration = TalentSettings.dauntless.abilities.holy_grenade.corruption_heal_duration,
	total_corruption_healed = TalentSettings.dauntless.abilities.holy_grenade.total_corruption_healed,
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local owner_player = template_context.owner_player
		local player_unit = owner_player and owner_player.player_unit
		local talent_extension = ScriptUnit.has_extension(player_unit, "talent_system")

		template_data.talent_extension = talent_extension

		local is_player = template_context.is_player

		if is_player then
			template_data.health_extension = ScriptUnit.has_extension(unit, "health_system")
		end

		template_data.total_corruption_healed = template_context.template.total_corruption_healed
	end,
	update_func = function (template_data, template_context, dt, t)
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local unit_health_extension = template_data.health_extension

			if unit_health_extension and template_context.is_server then
				local corruption_heal_per_second = template_data.total_corruption_healed / template_context.template.duration

				unit_health_extension:reduce_permanent_damage(corruption_heal_per_second * dt)
			end
		end
	end,
	related_talents = {
		"dauntless_ability_holy_grenade_cleanse",
	},
}
templates.dauntless_aura = {
	always_show_in_hud = true,
	class_name = "interval_buff",
	coherency_id = "dauntless_coherency_aura",
	coherency_priority = 1,
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_aura_base",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_aura",
	max_stacks = 1,
	predicted = false,
	hud_priority = HUD_PRIORITIES.aura,
	interval = talent_settings.aura.interval,
	heal_amount = talent_settings.aura.heal_amount,
	heal_percentage = talent_settings.aura.heal_percentage,
	buff_category = buff_categories.aura,
	start_func = function (template_data, template_context)
		local unit = template_context.unit

		template_data.health_extension = ScriptUnit.extension(unit, "health_system")
		template_data.heal_amount = template_context.template.heal_amount
		template_data.heal_percentage = template_context.template.heal_percentage
		template_data.coherency_extension = ScriptUnit.extension(unit, "coherency_system")
	end,
	interval_func = function (template_data, template_context, template)
		if not template_context.is_server then
			return
		end

		local unit = template_context.unit
		local current_health = template_data.health_extension:current_health()
		local side_system = Managers.state.extension:system("side_system")
		local side_name = side_system:get_default_player_side_name()
		local side = side_system:get_side_from_name(side_name)
		local players = side:added_player_units()
		local num_players = #players
		local party_health = {}

		for i = 1, num_players do
			local context_unit = players[i]
			local player = Managers.player:player_by_unit(context_unit)
			local profile = player:profile()
			local archetype = profile.archetype and profile.archetype.name
			local health_extension = ScriptUnit.extension(context_unit, "health_system")
			local context_current_health = health_extension:current_health()

			party_health[i] = context_current_health

			if archetype ~= "dauntless" then
				party_health[i] = nil
			end
		end

		local highest_health = party_health[table.max(party_health)] * template_data.heal_percentage
		local health_diff = highest_health - current_health
		local talent_extension = ScriptUnit.extension(unit, "talent_system")
		local has_martyrdom = talent_extension:has_special_rule(special_rules.zealot_martyrdom)

		if has_martyrdom then
			local max_health = template_data.health_extension:wound_max_health()
			local max_wounds = template_data.health_extension:max_wounds()
			local wound_size = max_wounds > 0 and max_health / max_wounds or 0
			local wound_diff = wound_size - (max_health - template_data.health_extension:damage_taken())

			template_data.amount_to_heal = math.min(template_data.heal_amount, health_diff, wound_diff)
		else
			template_data.amount_to_heal = math.min(template_data.heal_amount, health_diff)
		end

		if template_data.amount_to_heal > 0 then
			template_data.health_extension:add_heal(template_data.amount_to_heal)

			local hook_name = "hook_dauntless_aura_restored_team_health"
			local parent_buff_name = "dauntless_aura_base"

			template_data.last_num_in_coherency = template_data.coherency_extension:evaluate_and_send_achievement_data(parent_buff_name, hook_name, template_data.amount_to_heal)
		end
	end,
	related_talents = {
		"dauntless_aura_base",
	},
}

local num_slices = 10

templates.dauntless_aura_heal_recent_damage = {
	allow_proc_while_active = true,
	always_show_in_hud = true,
	class_name = "proc_buff",
	coherency_id = "dauntless_coherency_aura",
	coherency_priority = 1,
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_aura_base",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_aura",
	predicted = false,
	hud_priority = HUD_PRIORITIES.aura,
	buff_category = buff_categories.aura,
	heal_percentage = talent_settings.aura_heal_recent_damage.heal_percentage,
	heal_duration = talent_settings.aura_heal_recent_damage.duration,
	proc_events = {
		[proc_events.on_damage_taken] = 1,
	},
	check_proc_func = function (params, template_data, template_context)
		local victim_unit = params.attacked_unit
		local health_damage_amount = params.damage_amount

		return victim_unit == template_context.unit and health_damage_amount > 0
	end,
	start_func = function (template_data, template_context)
		template_data.heal_percentage = template_context.template.heal_percentage
		template_data.heal_duration = template_context.template.heal_duration
		template_data.coherency_extension = ScriptUnit.extension(template_context.unit, "coherency_system")
		template_data.update_frequency = 0.041666
		template_data.ticks = math.floor(template_data.heal_duration / template_data.update_frequency + 0.5)
		template_data.last_update_t = 0
		template_data.damage_pool = {}

		for i = 1, num_slices do
			local damage_pool_slice = {
				current_damage = 0,
				ticks = 0,
			}

			template_data.damage_pool[i] = damage_pool_slice
		end

		template_data.health_restored_stat_tracking = 0
	end,
	proc_func = function (params, template_data, template_context)
		local damage_amount = params.damage_amount
		local found_empty = false
		local damage_pool = template_data.damage_pool
		local recuperate_percentage = template_data.heal_percentage

		damage_amount = damage_amount * recuperate_percentage

		for i = 1, num_slices do
			local slice = damage_pool[i]

			if slice.ticks == 0 then
				slice.ticks = template_data.ticks
				slice.current_damage = damage_amount
				template_data.last_slice = i
				found_empty = true

				break
			end
		end

		if not found_empty then
			local last_slice = template_data.last_slice

			damage_pool[last_slice].current_damage = damage_pool[last_slice].current_damage + damage_amount
		end

		template_data.active = true
	end,
	update_func = function (template_data, template_context, dt, t, template)
		if not template_data.active then
			return
		end

		if not template_context.is_server then
			return
		end

		local last_update_t = template_data.last_update_t
		local update_frequency = template_data.update_frequency

		if t > last_update_t + update_frequency then
			local damage_pool = template_data.damage_pool
			local unit = template_context.unit
			local active = false
			local total_heal = 0

			for i = 1, num_slices do
				local slice = damage_pool[i]
				local ticks = slice.ticks

				if ticks > 0 then
					local heal = slice.current_damage / ticks

					total_heal = total_heal + heal
					slice.current_damage = slice.current_damage - heal
					ticks = ticks - 1
					slice.ticks = ticks

					if ticks ~= 0 then
						active = true
					end
				end
			end

			local health_added = Health.add(unit, total_heal, DamageSettings.heal_types.heal_over_time_tick)

			if health_added > 0 then
				template_data.health_restored_stat_tracking = template_data.health_restored_stat_tracking + health_added

				local health_added_rounded = math.round(template_data.health_restored_stat_tracking)

				if health_added_rounded > 0 then
					local hook_name = "hook_dauntless_aura_restored_team_health"
					local buff_id = "dauntless_aura_base_02"

					template_data.health_restored_stat_tracking = template_data.health_restored_stat_tracking - health_added_rounded
					template_data.last_num_in_coherency = template_data.coherency_extension:evaluate_and_send_achievement_data(buff_id, hook_name, health_added_rounded)
				end
			end

			template_data.active = active
			template_data.last_update_t = t
		end
	end,
	related_talents = {
		"dauntless_aura_base",
	},
}
templates.dauntless_aura_corruption_benefits = {
	always_show_in_hud = true,
	class_name = "buff",
	coherency_id = "dauntless_coherency_aura",
	coherency_priority = 1,
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_aura_base",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_aura",
	predicted = false,
	hud_priority = HUD_PRIORITIES.aura,
	buff_category = buff_categories.aura,
	lerped_stat_buffs = {
		[stat_buffs.damage_taken_multiplier] = {
			min = 1,
			max = talent_settings.aura_corruption_benefits.damage_taken_multiplier,
		},
	},
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local health_extension = ScriptUnit.has_extension(unit, "health_system")

		template_data.health_extension = health_extension

		local unit_data_extension = ScriptUnit.has_extension(unit, "unit_data_system")

		template_data.character_state_component = unit_data_extension and unit_data_extension:read_component("character_state")
		template_data.permanent_damage_taken_percent = 0
	end,
	update_func = function (template_data, template_context, dt, t)
		local health_extension = template_data.health_extension

		if not health_extension then
			return
		end

		local permanent_damage_taken_percent = health_extension:permanent_damage_taken_percent()

		template_data.permanent_damage_taken_percent = math.mround(math.clamp(permanent_damage_taken_percent, 0, 1), 0.05)
	end,
	lerp_t_func = function (t, start_time, duration, template_data, template_context)
		return template_data.permanent_damage_taken_percent
	end,
	related_talents = {
		"dauntless_aura_base",
	},
}
templates.dauntless_aura_global_handler = {
	class_name = "buff",
	predicted = false,
	start_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		local fixed_t = FixedFrame.get_latest_fixed_time()
		local human_players = Managers.player:human_players()

		for _, player in pairs(human_players) do
			local player_unit = player.player_unit

			if player_unit and HEALTH_ALIVE[player_unit] then
				local player_buff_extension = ScriptUnit.has_extension(player_unit, "buff_system")

				if player_buff_extension then
					player_buff_extension:add_internally_controlled_buff("dauntless_aura_global_effect", fixed_t)
				end
			end
		end

		template_context.buff.player_spawned_func = function (buff, player, is_respawn)
			local t = FixedFrame.get_latest_fixed_time()
			local is_human_player = player and player:is_human_controlled()

			if is_human_player and buff:template_context().player ~= player then
				local player_unit = player.player_unit

				if player_unit and HEALTH_ALIVE[player_unit] then
					local player_buff_extension = ScriptUnit.has_extension(player_unit, "buff_system")

					if player_buff_extension then
						player_buff_extension:add_internally_controlled_buff("dauntless_aura_global_effect", t)
					end
				end
			end
		end

		Managers.event:register(template_context.buff, "mission_buffs_event_player_spawned", "player_spawned_func")
	end,
	stop_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		Managers.event:unregister(template_context.buff, "mission_buffs_event_player_spawned")
	end,
}
templates.dauntless_aura_global_effect = {
	class_name = "buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	stat_buffs = {
		[stat_buffs.extra_max_amount_of_wounds] = talent_settings.aura.wounds_added,
	},
}

local SPELL_SLINGER_MODES = table.index_lookup_table("attack_mode", "defense_mode", "tranquility_mode")
local NUM_SPELL_SLINGER_MODES = #SPELL_SLINGER_MODES
local _spell_slinger_hud_icons_by_mode = {
	[SPELL_SLINGER_MODES.attack_mode] = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_offensive_talent",
	[SPELL_SLINGER_MODES.defense_mode] = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_defensive_talent",
	[SPELL_SLINGER_MODES.tranquility_mode] = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_keystone_spell_slinger_tranquility_mode",
}
local _spell_slinger_coherency_buffs_by_mode = {
	[SPELL_SLINGER_MODES.attack_mode] = "dauntless_keystone_spell_slinger_attack_mode",
	[SPELL_SLINGER_MODES.defense_mode] = "dauntless_keystone_spell_slinger_defense_mode",
	[SPELL_SLINGER_MODES.tranquility_mode] = "dauntless_keystone_spell_slinger_tranquility_mode",
}
local _spell_slinger_conditional_coherency_buffs_by_mode = {
	[SPELL_SLINGER_MODES.attack_mode] = {
		{
			buff_name = "dauntless_keystone_spell_slinger_attack_mode_gives_damage_against_monsters",
			condition_func = function (template_data, template_context)
				return template_data.has_attack_mode_bonus
			end,
		},
	},
	[SPELL_SLINGER_MODES.defense_mode] = {
		{
			buff_name = "dauntless_keystone_spell_slinger_defense_mode_gives_monster_damage_reduction",
			condition_func = function (template_data, template_context)
				return template_data.has_attack_mode_bonus
			end,
		},
	},
	[SPELL_SLINGER_MODES.tranquility_mode] = {},
}
local _spell_slinger_lingering_buffs_by_mode = {
	[SPELL_SLINGER_MODES.attack_mode] = "dauntless_keystone_spell_slinger_attack_mode_lingering_display_dummy",
	[SPELL_SLINGER_MODES.defense_mode] = "dauntless_keystone_spell_slinger_defense_mode_lingering_display_dummy",
	[SPELL_SLINGER_MODES.tranquility_mode] = "dauntless_keystone_spell_slinger_tranquility_mode_lingering_display_dummy",
}
local _dauntless_keystone_spell_slinger_lingering_time = keystone_spell_slinger_talent_settings.lingering_time
local _dauntless_keystone_spell_slinger_empowered_time = keystone_spell_slinger_talent_settings.empowered_time

templates.dauntless_keystone_spell_slinger = {
	always_show_in_hud = true,
	class_name = "server_only_proc_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_keystone_spell_slinger",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_keystone",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	shout_radius = keystone_spell_slinger_talent_settings.shout_radius,
	lingering_time = _dauntless_keystone_spell_slinger_lingering_time,
	empowered_time = _dauntless_keystone_spell_slinger_empowered_time,
	shout_on_mode_switch_cooldown_time = keystone_spell_slinger_talent_settings.shout_cooldown,
	hud_icon_func = function (template_data, template_context)
		if template_data.current_mode then
			return _spell_slinger_hud_icons_by_mode[template_data.current_mode]
		end

		return template_context.template.hud_icon
	end,
	hud_priority = HUD_PRIORITIES.keystones,
	check_active_func = function (template_data, template_context)
		return not not template_data.current_mode
	end,
	proc_events = {
		[proc_events.on_ability_used] = 1,
	},
	start_func = function (template_data, template_context)
		template_data.current_mode = nil

		if not template_context.is_server then
			template_context.buff.client_spell_slinger_mode_changed = function (buff, new_mode)
				local buff_template_data = buff:template_data()

				buff_template_data.current_mode = new_mode
			end

			Managers.event:register(template_context.buff, "client_spell_slinger_mode_changed", "client_spell_slinger_mode_changed")

			return
		end

		template_data.coherency_system = Managers.state.extension:system("coherency_system")
		template_data.mode_icon_tracking_buff_indexes_by_mode = Script.new_array(NUM_SPELL_SLINGER_MODES)
		template_data.coherency_buff_indexes_by_mode = Script.new_array(NUM_SPELL_SLINGER_MODES)

		for i = 1, NUM_SPELL_SLINGER_MODES do
			template_data.coherency_buff_indexes_by_mode[i] = Script.new_array(3)
		end

		template_data.lingering_buff_index_by_mode = Script.new_array(NUM_SPELL_SLINGER_MODES)
		template_data.lingering_remove_t_by_mode = Script.new_array(NUM_SPELL_SLINGER_MODES)
		template_data.empowered_mode_buff_index_by_mode = Script.new_array(NUM_SPELL_SLINGER_MODES)
		template_data.empowered_mode_remove_t_by_mode = Script.new_array(NUM_SPELL_SLINGER_MODES)

		local talent_extension = ScriptUnit.extension(template_context.unit, "talent_system")

		template_data.has_attack_mode_bonus = talent_extension:has_special_rule(special_rules.dauntless_keystone_spell_slinger_improved_attack_mode)
		template_data.has_lingering_mode_effect_talent = talent_extension:has_special_rule(special_rules.dauntless_keystone_spell_slinger_modes_lingering_on_exit)
		template_data.has_shout_on_trigger = talent_extension:has_special_rule(special_rules.dauntless_keystone_spell_slinger_shout_on_trigger)
		template_data.next_shout_t = 0
		template_data.can_enter_tranquility_mode = talent_extension:has_special_rule(special_rules.dauntless_keystone_spell_slinger_can_enter_tranquility_mode)
		template_data.has_empowered_mode_on_consecutive_use = talent_extension:has_special_rule(special_rules.dauntless_keystone_spell_slinger_empowered_modes_on_consecutive_use)

		if template_data.can_enter_tranquility_mode and template_data.has_empowered_mode_on_consecutive_use then
			template_data.can_enter_tranquility_mode = false
		end

		local player_unit = template_context.unit
		local player_unit_data_extension = ScriptUnit.extension(player_unit, "unit_data_system")

		template_data.first_person_component = player_unit_data_extension:read_component("first_person")
		template_data.locomotion_component = player_unit_data_extension:read_component("locomotion")
	end,
	proc_func = function (params, template_data, template_context, t)
		if not template_context.is_server then
			return
		end

		local player_unit = template_context.unit
		local coherency_system = template_data.coherency_system
		local current_mode = template_data.current_mode
		local new_mode
		local can_enter_tranquility_mode = template_data.can_enter_tranquility_mode
		local ability_type_used = params.ability_type

		if ability_type_used == COMBAT_ABILITY_TYPE then
			if current_mode ~= SPELL_SLINGER_MODES.attack_mode then
				new_mode = SPELL_SLINGER_MODES.attack_mode
			elseif current_mode == SPELL_SLINGER_MODES.attack_mode and can_enter_tranquility_mode then
				new_mode = SPELL_SLINGER_MODES.tranquility_mode
			end
		elseif ability_type_used == GRENADE_ABILITY_TYPE then
			if current_mode ~= SPELL_SLINGER_MODES.defense_mode then
				new_mode = SPELL_SLINGER_MODES.defense_mode
			elseif current_mode == SPELL_SLINGER_MODES.defense_mode and can_enter_tranquility_mode then
				new_mode = SPELL_SLINGER_MODES.tranquility_mode
			end
		end

		if new_mode and template_data.has_shout_on_trigger and t >= template_data.next_shout_t then
			local rotation = template_data.first_person_component.rotation
			local forward = Vector3.normalize(Vector3.flat(Quaternion.forward(rotation)))
			local power_modifier

			ShoutAbility.execute(template_context.template.shout_radius, "dauntless_spell_slinger_shout", player_unit, t, template_data.locomotion_component, forward, nil, nil, power_modifier)
			template_context.buff_extension:add_internally_controlled_buff("dauntless_keystone_spell_slinger_shout_delay_display", t)

			template_data.next_shout_t = t + template_context.template.shout_on_mode_switch_cooldown_time
		end

		if not new_mode then
			if template_data.has_empowered_mode_on_consecutive_use then
				local empowered_mode_buff_index_by_mode = template_data.empowered_mode_buff_index_by_mode
				local empowered_mode_remove_t_by_mode = template_data.empowered_mode_remove_t_by_mode

				empowered_mode_remove_t_by_mode[current_mode] = t + template_context.template.empowered_time

				if not empowered_mode_buff_index_by_mode[current_mode] then
					local empowered_coherency_buff_name = _spell_slinger_coherency_buffs_by_mode[current_mode] .. "_empower_increase"
					local empowered_coherency_buff_index = coherency_system:add_external_buff(player_unit, empowered_coherency_buff_name, true)

					empowered_mode_buff_index_by_mode[current_mode] = empowered_coherency_buff_index
				end
			end

			return
		end

		local coherency_buff_indexes_by_mode = template_data.coherency_buff_indexes_by_mode
		local mode_icon_tracking_buff_indexes_by_mode = template_data.mode_icon_tracking_buff_indexes_by_mode
		local lingering_buff_index_by_mode = template_data.lingering_buff_index_by_mode
		local lingering_remove_t_by_mode = template_data.lingering_remove_t_by_mode
		local has_active_mode = current_mode and #coherency_buff_indexes_by_mode[current_mode] or false

		if has_active_mode then
			local has_lingering_mode_effect_talent = template_data.has_lingering_mode_effect_talent

			if has_lingering_mode_effect_talent then
				local _, buff_index, _ = template_context.buff_extension:add_externally_controlled_buff(_spell_slinger_lingering_buffs_by_mode[current_mode], t)

				lingering_buff_index_by_mode[current_mode] = buff_index
				lingering_remove_t_by_mode[current_mode] = t + template_context.template.lingering_time
			else
				for _, coherency_buff_index in ipairs(coherency_buff_indexes_by_mode[current_mode]) do
					coherency_system:remove_external_buff(player_unit, coherency_buff_index, true)
				end

				table.clear(coherency_buff_indexes_by_mode[current_mode])

				local empowered_mode_buff_index_by_mode = template_data.empowered_mode_buff_index_by_mode
				local empowered_mode_remove_t_by_mode = template_data.empowered_mode_remove_t_by_mode

				if empowered_mode_buff_index_by_mode[current_mode] then
					coherency_system:remove_external_buff(player_unit, empowered_mode_buff_index_by_mode[current_mode], true)

					empowered_mode_buff_index_by_mode[current_mode] = nil
					empowered_mode_remove_t_by_mode[current_mode] = nil
				end
			end

			if mode_icon_tracking_buff_indexes_by_mode[current_mode] then
				template_context.buff_extension:mark_buff_finished(mode_icon_tracking_buff_indexes_by_mode[current_mode])

				mode_icon_tracking_buff_indexes_by_mode[current_mode] = nil
			end
		end

		local new_mode_coherency_buff_name = _spell_slinger_coherency_buffs_by_mode[new_mode]

		if lingering_buff_index_by_mode[new_mode] then
			template_context.buff_extension:mark_buff_finished(lingering_buff_index_by_mode[new_mode])

			lingering_remove_t_by_mode[new_mode] = nil
			lingering_buff_index_by_mode[new_mode] = nil
		else
			local coherency_buff_index = coherency_system:add_external_buff(player_unit, new_mode_coherency_buff_name, true)

			table.insert(coherency_buff_indexes_by_mode[new_mode], coherency_buff_index)

			local conditional_buffs = _spell_slinger_conditional_coherency_buffs_by_mode[new_mode]

			for _, conditional_buff in ipairs(conditional_buffs) do
				if conditional_buff.condition_func(template_data, template_context) then
					local conditional_coherency_buff_index = coherency_system:add_external_buff(player_unit, conditional_buff.buff_name, true)

					table.insert(coherency_buff_indexes_by_mode[new_mode], conditional_coherency_buff_index)
				end
			end
		end

		local new_mode_icon_tracking_buff_name = new_mode_coherency_buff_name .. "_icon_dummy"
		local _, icon_tracking_buff_index, _ = template_context.buff_extension:add_externally_controlled_buff(new_mode_icon_tracking_buff_name, t)

		mode_icon_tracking_buff_indexes_by_mode[new_mode] = icon_tracking_buff_index
		template_data.current_mode = new_mode
	end,
	update_func = function (template_data, template_context, dt, t)
		if not template_context.is_server then
			return
		end

		local player_unit = template_context.unit
		local coherency_system = template_data.coherency_system
		local lingering_buff_index_by_mode = template_data.lingering_buff_index_by_mode
		local lingering_remove_t_by_mode = template_data.lingering_remove_t_by_mode
		local empowered_mode_buff_index_by_mode = template_data.empowered_mode_buff_index_by_mode
		local empowered_mode_remove_t_by_mode = template_data.empowered_mode_remove_t_by_mode
		local coherency_buff_indexes_by_mode = template_data.coherency_buff_indexes_by_mode

		for i = 1, NUM_SPELL_SLINGER_MODES do
			local lingering_buff_index = lingering_buff_index_by_mode[i]
			local lingering_buff_index_remove_t = lingering_remove_t_by_mode[i]

			if lingering_buff_index and lingering_buff_index_remove_t <= t then
				template_context.buff_extension:mark_buff_finished(lingering_buff_index)

				lingering_remove_t_by_mode[i] = nil
				lingering_buff_index_by_mode[i] = nil

				for _, coherency_buff_index in ipairs(coherency_buff_indexes_by_mode[i]) do
					coherency_system:remove_external_buff(player_unit, coherency_buff_index, true)
				end

				table.clear(coherency_buff_indexes_by_mode[i])

				if empowered_mode_buff_index_by_mode[i] then
					coherency_system:remove_external_buff(player_unit, empowered_mode_buff_index_by_mode[i], true)

					empowered_mode_buff_index_by_mode[i] = nil
					empowered_mode_remove_t_by_mode[i] = nil
				end
			end

			if empowered_mode_buff_index_by_mode[i] and t >= empowered_mode_remove_t_by_mode[i] then
				coherency_system:remove_external_buff(player_unit, empowered_mode_buff_index_by_mode[i], true)

				empowered_mode_buff_index_by_mode[i] = nil
				empowered_mode_remove_t_by_mode[i] = nil
			end
		end
	end,
	stop_func = function (template_data, template_context, extension_destroyed)
		if not template_context.is_server then
			Managers.event:unregister(template_context.buff, "client_spell_slinger_mode_changed")

			return
		end

		if extension_destroyed then
			return
		end

		local player_unit = template_context.unit
		local coherency_system = template_data.coherency_system
		local lingering_buff_index_by_mode = template_data.lingering_buff_index_by_mode
		local lingering_remove_t_by_mode = template_data.lingering_remove_t_by_mode
		local empowered_mode_buff_index_by_mode = template_data.empowered_mode_buff_index_by_mode
		local empowered_mode_remove_t_by_mode = template_data.empowered_mode_remove_t_by_mode
		local coherency_buff_indexes_by_mode = template_data.coherency_buff_indexes_by_mode
		local mode_icon_tracking_buff_indexes_by_mode = template_data.mode_icon_tracking_buff_indexes_by_mode

		for i = 1, NUM_SPELL_SLINGER_MODES do
			for _, coherency_buff_index in ipairs(coherency_buff_indexes_by_mode[i]) do
				coherency_system:remove_external_buff(player_unit, coherency_buff_index, true)
			end

			table.clear(coherency_buff_indexes_by_mode[i])

			local lingering_buff_index = lingering_buff_index_by_mode[i]

			if lingering_buff_index then
				template_context.buff_extension:mark_buff_finished(lingering_buff_index)

				lingering_remove_t_by_mode[i] = nil
				lingering_buff_index_by_mode[i] = nil
			end

			if empowered_mode_buff_index_by_mode[i] then
				coherency_system:remove_external_buff(player_unit, empowered_mode_buff_index_by_mode[i], true)

				empowered_mode_buff_index_by_mode[i] = nil
				empowered_mode_remove_t_by_mode[i] = nil
			end

			if mode_icon_tracking_buff_indexes_by_mode[i] then
				template_context.buff_extension:mark_buff_finished(mode_icon_tracking_buff_indexes_by_mode[i])

				mode_icon_tracking_buff_indexes_by_mode[i] = nil
			end
		end
	end,
}

local function _dauntless_keystone_spell_slinger_mode_buffs(target_mode_index, target_stat_buffs, hud_icon)
	local target_mode_name = SPELL_SLINGER_MODES[target_mode_index]
	local coherency_buff = {
		class_name = "buff",
		coherency_priority = 4,
		max_stacks = 1,
		max_stacks_cap = 8,
		predicted = false,
		coherency_id = "dauntless_keystone_spell_slinger_" .. target_mode_name,
		stat_buffs = target_stat_buffs,
	}
	local coherency_buff_empower_increase = table.clone(coherency_buff)

	coherency_buff_empower_increase.coherency_id = "dauntless_keystone_spell_slinger_" .. target_mode_name .. "_empower"

	local lingering_display_dummy = {
		class_name = "buff",
		hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_keystone",
		max_stacks = 1,
		max_stacks_cap = 1,
		predicted = false,
		skip_tactical_overlay = true,
		hud_icon = hud_icon,
		hud_priority = HUD_PRIORITIES.keystones,
		duration_func = function (template_data, template_context)
			local start_time = template_context.buff:start_time()
			local fixed_t = FixedFrame.get_latest_fixed_time()
			local time_since_start = math.max(fixed_t - start_time, 0)
			local duration_progress = math.clamp01(time_since_start / _dauntless_keystone_spell_slinger_lingering_time)

			return 1 - math.clamp01(duration_progress)
		end,
	}
	local icon_dummy_buff = {
		class_name = "buff",
		max_stacks = 1,
		max_stacks_cap = 1,
		predicted = false,
		target_mode = target_mode_index,
		start_func = function (template_data, template_context)
			if not template_context.is_server then
				Managers.event:trigger("client_spell_slinger_mode_changed", template_context.template.target_mode)
			end
		end,
	}

	return coherency_buff, coherency_buff_empower_increase, lingering_display_dummy, icon_dummy_buff
end

templates.dauntless_keystone_spell_slinger_attack_mode, templates.dauntless_keystone_spell_slinger_attack_mode_empower_increase, templates.dauntless_keystone_spell_slinger_attack_mode_lingering_display_dummy, templates.dauntless_keystone_spell_slinger_attack_mode_icon_dummy = _dauntless_keystone_spell_slinger_mode_buffs(SPELL_SLINGER_MODES.attack_mode, {
	[stat_buffs.power_level_modifier] = keystone_spell_slinger_talent_settings.attack_mode.power_level_modifier,
}, _spell_slinger_hud_icons_by_mode[SPELL_SLINGER_MODES.attack_mode])
templates.dauntless_keystone_spell_slinger_defense_mode, templates.dauntless_keystone_spell_slinger_defense_mode_empower_increase, templates.dauntless_keystone_spell_slinger_defense_mode_lingering_display_dummy, templates.dauntless_keystone_spell_slinger_defense_mode_icon_dummy = _dauntless_keystone_spell_slinger_mode_buffs(SPELL_SLINGER_MODES.defense_mode, {
	[stat_buffs.toughness_damage_taken_multiplier] = keystone_spell_slinger_talent_settings.defense_mode.toughness_damage_taken_multiplier,
	[stat_buffs.stamina_regeneration_modifier] = keystone_spell_slinger_talent_settings.defense_mode.stamina_regeneration_modifier,
}, _spell_slinger_hud_icons_by_mode[SPELL_SLINGER_MODES.defense_mode])
templates.dauntless_keystone_spell_slinger_tranquility_mode, templates.dauntless_keystone_spell_slinger_tranquility_mode_empower_increase, templates.dauntless_keystone_spell_slinger_tranquility_mode_lingering_display_dummy, templates.dauntless_keystone_spell_slinger_tranquility_mode_icon_dummy = _dauntless_keystone_spell_slinger_mode_buffs(SPELL_SLINGER_MODES.tranquility_mode, {
	[stat_buffs.combat_ability_resource_regen_modifier] = keystone_spell_slinger_talent_settings.tranquility_mode.combat_ability_resource_regen_modifier,
}, _spell_slinger_hud_icons_by_mode[SPELL_SLINGER_MODES.tranquility_mode])
templates.dauntless_keystone_spell_slinger_shout_delay_display = {
	always_show_in_hud = true,
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_keystone_spell_slinger_shout_on_trigger",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_keystone",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	duration = keystone_spell_slinger_talent_settings.shout_cooldown,
	hud_priority = HUD_PRIORITIES.keystones,
	related_talents = {
		"dauntless_keystone_spell_slinger_shout_on_trigger",
	},
}
templates.dauntless_keystone_spell_slinger_attack_mode_gives_damage_against_monsters = {
	class_name = "buff",
	coherency_id = "dauntless_keystone_spell_slinger_attack_mode_gives_damage_against_monsters",
	coherency_priority = 4,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	stat_buffs = {
		[stat_buffs.damage_vs_captains] = keystone_spell_slinger_talent_settings.attack_mode_increase.damage_vs_captains,
		[stat_buffs.damage_vs_monsters] = keystone_spell_slinger_talent_settings.attack_mode_increase.damage_vs_monsters,
	},
}
templates.dauntless_keystone_spell_slinger_defense_mode_gives_monster_damage_reduction = {
	class_name = "buff",
	coherency_id = "dauntless_keystone_spell_slinger_defense_mode_gives_monster_damage_reduction",
	coherency_priority = 4,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	stat_buffs = {
		[stat_buffs.captain_damage_taken_multiplier] = keystone_spell_slinger_talent_settings.defense_mode_increase.captain_damage_taken_multiplier,
		[stat_buffs.monster_damage_taken_multiplier] = keystone_spell_slinger_talent_settings.defense_mode_increase.monster_damage_taken_multiplier,
	},
}
templates.dauntless_keystone_spell_slinger_extra_ability_resource = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.combat_ability_max_resource] = keystone_spell_slinger_talent_settings.extra_ability_resource.combat_ability_max_resource,
	},
}

local dauntless_keystone_radiance_max_stacks = keystone_radiance_talent_settings.max_stacks
local dauntless_keystone_radiance_stacks_consumed_on_trigger = keystone_radiance_talent_settings.stacks_consumed_on_proc
local dauntless_keystone_radiance_ability_resource_consumed_to_trigger = keystone_radiance_talent_settings.resource_consumed_to_proc
local dauntless_keystone_radiance_stack_buff_name = "dauntless_keystone_radiance_stack"
local dauntless_keystone_radiance_max_stacks_screenspace = "content/fx/particles/screenspace/screen_dauntless_radiance_max_stacks"

local function _dauntless_keystone_radiance_add_stack(params, template_data, template_context, t)
	local radiance_stacks_buff_indexes = template_data.radiance_stacks_buff_indexes
	local current_stack_count = #radiance_stacks_buff_indexes

	if current_stack_count >= dauntless_keystone_radiance_max_stacks then
		return
	end

	local _, buff_index, _ = template_context.buff_extension:add_externally_controlled_buff(dauntless_keystone_radiance_stack_buff_name, t)

	radiance_stacks_buff_indexes[#radiance_stacks_buff_indexes + 1] = buff_index

	if current_stack_count + 1 < dauntless_keystone_radiance_max_stacks then
		return
	end

	local fx_extension = ScriptUnit.extension(template_context.unit, "fx_system")

	fx_extension:spawn_exclusive_particle(dauntless_keystone_radiance_max_stacks_screenspace, Vector3(0, 0, 1))
end

templates.dauntless_keystone_radiance = {
	allow_proc_while_active = true,
	always_show_in_hud = true,
	class_name = "proc_buff",
	hud_always_show_stacks = true,
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_keystone_radiance_base",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_keystone",
	predicted = false,
	show_at_zero_stacks = true,
	active_duration = keystone_radiance_talent_settings.stacks_duration,
	radiance_max_stacks = dauntless_keystone_radiance_max_stacks,
	stacks_consumed_on_trigger = dauntless_keystone_radiance_stacks_consumed_on_trigger,
	resource_consumed_to_proc = dauntless_keystone_radiance_ability_resource_consumed_to_trigger,
	resource_needed_per_stack = keystone_radiance_talent_settings.resource_needed_per_stack,
	num_holy_stacks = keystone_radiance_talent_settings.radiance_holy.num_stacks,
	extra_num_holy_stacks_per_faith = keystone_radiance_talent_settings.radiance_holy.extra_num_stacks_per_faith,
	num_burn_stacks = keystone_radiance_talent_settings.radiance_burn.num_stacks,
	explosion_impact_increase = keystone_radiance_talent_settings.radiance_burn.explosion_impact_increase,
	dot_aoe_range = keystone_radiance_talent_settings.aoe_dot_updragdes_range,
	toughness_regen_per_stack = keystone_radiance_talent_settings.radiance_toughness_stamina.toughness_regen_per_stack,
	stamina_regen_per_stack = keystone_radiance_talent_settings.radiance_toughness_stamina.stamina_regen_per_stack,
	hud_priority = HUD_PRIORITIES.keystone,
	check_active_func = function (template_data, template_context)
		return template_data.current_stacks >= dauntless_keystone_radiance_stacks_consumed_on_trigger
	end,
	visual_stack_count = function (template_data, template_context)
		return template_data.current_stacks
	end,
	start_func = function (template_data, template_context)
		local player_unit = template_context.unit
		local fixed_t = FixedFrame.get_latest_fixed_time()

		template_data.current_stacks = 0

		if not template_context.is_server then
			return
		end

		template_data.coherency_extension = ScriptUnit.extension(player_unit, "coherency_system")

		local _, base_buff_index, base_buff_component_index = template_context.buff_extension:add_externally_controlled_buff(dauntless_keystone_radiance_stack_buff_name, fixed_t)

		template_data.radiance_stacks_base_buff = {
			buff_index = base_buff_index,
			component_index = base_buff_component_index,
		}
		template_data.radiance_stacks_buff_indexes = Script.new_array(dauntless_keystone_radiance_max_stacks)

		local talent_extension = ScriptUnit.extension(player_unit, "talent_system")

		template_data.has_burn_dot_aoe_talent = talent_extension:has_special_rule(special_rules.dauntless_keystone_radiance_triggers_aoe_burn)
		template_data.has_holy_dot_aoe_talent = talent_extension:has_special_rule(special_rules.dauntless_keystone_radiance_triggers_aoe_holy)
		template_data.has_linger_effect_talent = talent_extension:has_special_rule(special_rules.dauntless_keystone_radiance_bonuses_linger_on_activation)
		template_data.has_attack_speed_on_proc_talent = talent_extension:has_special_rule(special_rules.dauntless_keystone_radiance_gives_attack_speed_on_proc)

		if template_data.has_burn_dot_aoe_talent or template_data.has_holy_dot_aoe_talent then
			local broadphase_system = Managers.state.extension:system("broadphase_system")
			local side_system = Managers.state.extension:system("side_system")
			local broadphase = broadphase_system.broadphase
			local side = side_system.side_by_unit[player_unit]
			local enemy_side_names = side:relation_side_names("enemy")

			template_data.broadphase = broadphase
			template_data.enemy_side_names = enemy_side_names
		end
	end,
	update_func = function (template_data, template_context, dt, t)
		if not template_context.is_server then
			template_data.current_stacks = template_context.buff_extension:current_stacks("dauntless_keystone_radiance_stack") - 1

			return
		end

		local current_radiance_stacks_indexes = template_data.radiance_stacks_buff_indexes

		if #current_radiance_stacks_indexes > 0 then
			local active_start_time = template_context.buff:active_start_time()
			local active_duration = template_context.template.active_duration
			local time_left = active_start_time + active_duration - t

			if time_left <= 0 then
				template_context.buff_extension:remove_externally_controlled_buff_stacks(current_radiance_stacks_indexes, template_data.radiance_stacks_base_buff.component_index)
				table.clear(current_radiance_stacks_indexes)
			end
		end

		template_data.current_stacks = #template_data.radiance_stacks_buff_indexes
	end,
	proc_events = {
		[proc_events.on_hit] = 1,
		[proc_events.on_block] = 1,
		[proc_events.on_combat_ability_resource_consumed] = 1,
	},
	specific_check_proc_funcs = {
		[proc_events.on_hit] = function (params, template_data, template_context, t)
			local on_staggering_hit = CheckProcFunctions.on_staggering_hit(params, template_data, template_context, t)
			local on_melee_hit = CheckProcFunctions.on_melee_hit(params, template_data, template_context, t)
			local on_ranged_hit = CheckProcFunctions.on_ranged_hit(params, template_data, template_context, t)
			local on_push_hit = CheckProcFunctions.on_push_hit(params, template_data, template_context, t)

			return on_staggering_hit and (on_melee_hit or on_ranged_hit or on_push_hit)
		end,
		[proc_events.on_combat_ability_resource_consumed] = function (params, template_data, template_context, t)
			local current_stack_count = #template_data.radiance_stacks_buff_indexes

			return current_stack_count >= dauntless_keystone_radiance_stacks_consumed_on_trigger and params.actual_resource_consumed >= dauntless_keystone_radiance_ability_resource_consumed_to_trigger
		end,
	},
	specific_proc_func = {
		[proc_events.on_hit] = _dauntless_keystone_radiance_add_stack,
		[proc_events.on_block] = _dauntless_keystone_radiance_add_stack,
		[proc_events.on_combat_ability_resource_consumed] = function (params, template_data, template_context, t)
			local player_unit = template_context.unit
			local player_position = POSITION_LOOKUP[player_unit]
			local buff_template = template_context.template
			local current_radiance_stacks_indexes = template_data.radiance_stacks_buff_indexes

			for i = 1, dauntless_keystone_radiance_stacks_consumed_on_trigger do
				local target_index = #current_radiance_stacks_indexes
				local buff_index_to_remove = current_radiance_stacks_indexes[target_index]

				template_context.buff_extension:remove_externally_controlled_buff(buff_index_to_remove, template_data.radiance_stacks_base_buff.component_index)

				current_radiance_stacks_indexes[target_index] = nil
			end

			local target_explosion_template = ExplosionTemplates.dauntless_keystone_radiance_aoe_push_explosion
			local target_power_level = DEFAULT_POWER_LEVEL

			if template_data.has_burn_dot_aoe_talent then
				target_power_level = target_power_level * (1 + buff_template.explosion_impact_increase)
			end

			Explosion.create_explosion(template_context.world, template_context.physics_world, player_position + Vector3(0, 0, 1), Quaternion.identity(), player_unit, target_explosion_template, target_power_level, 1, attack_types.explosion)

			local player_fx_extension = ScriptUnit.extension(player_unit, "fx_system")
			local variable_name = "size"
			local variable_value = Vector3(8, 8, 8)

			player_fx_extension:spawn_particles("content/fx/particles/abilities/dauntless_radiance_holy", player_position, nil, nil, variable_name, variable_value, true)
			template_context.buff_extension:add_internally_controlled_buff("dauntless_keystone_radiance_boost_on_proc", t)

			if template_data.has_attack_speed_on_proc_talent then
				template_context.buff_extension:add_internally_controlled_buff("dauntless_keystone_radiance_attack_speed_on_proc_effect", t)
			end

			if template_data.has_linger_effect_talent then
				template_context.buff_extension:add_internally_controlled_buff("dauntless_keystone_radiance_stacks_linger", t)
			end

			local resource_amount_consumed = params.actual_resource_consumed
			local resource_needed_per_stack = buff_template.resource_needed_per_stack
			local num_stacks_from_resource_consumed = math.clamp(math.floor(resource_amount_consumed / resource_needed_per_stack + EPSILON), 0, MAX_STACK_COUNT)

			if template_data.has_burn_dot_aoe_talent or template_data.has_holy_dot_aoe_talent then
				local num_burn_stacks = buff_template.num_burn_stacks
				local num_holy_stacks = buff_template.num_holy_stacks + buff_template.extra_num_holy_stacks_per_faith * num_stacks_from_resource_consumed
				local broadphase = template_data.broadphase
				local enemy_side_names = template_data.enemy_side_names
				local num_hits = broadphase.query(broadphase, player_position, buff_template.dot_aoe_range, BROADPHASE_RESULTS, enemy_side_names)

				for i = 1, num_hits do
					local enemy_unit = BROADPHASE_RESULTS[i]
					local buff_extension = ScriptUnit.has_extension(enemy_unit, "buff_system")

					if buff_extension then
						if template_data.has_burn_dot_aoe_talent then
							buff_extension:add_internally_controlled_buff_with_stacks("flamer_assault", num_burn_stacks, t, "owner_unit", template_context.unit)
						end

						if template_data.has_holy_dot_aoe_talent then
							buff_extension:add_internally_controlled_buff_with_stacks("holy", num_holy_stacks, t, "owner_unit", template_context.unit)
						end
					end
				end
			end
		end,
	},
	stop_func = function (template_data, template_context, extension_destroyed)
		if extension_destroyed or not template_context.is_server then
			return
		end

		local current_radiance_stacks_indexes = template_data.radiance_stacks_buff_indexes

		if #current_radiance_stacks_indexes > 0 then
			template_context.buff_extension:remove_externally_controlled_buff_stacks(current_radiance_stacks_indexes, template_data.radiance_stacks_base_buff.component_index)
			table.clear(current_radiance_stacks_indexes)
		end

		if template_context.buff_extension:has_running_buff_with_index(template_data.radiance_stacks_base_buff.buff_index, template_data.radiance_stacks_base_buff.component_index) then
			template_context.buff_extension:remove_externally_controlled_buff(template_data.radiance_stacks_base_buff.buff_index, template_data.radiance_stacks_base_buff.component_index)
		end
	end,
}
templates.dauntless_keystone_radiance_stack = {
	class_name = "stepped_stat_buff",
	predicted = true,
	stack_offset = -1,
	max_stacks = dauntless_keystone_radiance_max_stacks + 1,
	max_stacks_cap = dauntless_keystone_radiance_max_stacks + 1,
	damage_taken_multiplier_per_stack = keystone_radiance_talent_settings.damage_taken_multiplier_per_stack,
	start_func = function (template_data, template_context)
		local talent_extension = ScriptUnit.extension(template_context.unit, "talent_system")

		template_data.has_damage_vs_burning_talent = talent_extension:has_special_rule(special_rules.dauntless_keystone_radiance_gives_damage_vs_burning)
	end,
	stat_buffs = {
		[stat_buffs.combat_ability_resource_regen_modifier] = keystone_radiance_talent_settings.combat_ability_resource_regen_modifier_per_stack,
	},
	stepped_stat_buffs = {},
	conditional_stat_buffs = {
		[stat_buffs.damage_vs_burning] = keystone_radiance_talent_settings.damage_vs_burn_holy.damage_vs_burning_per_stack,
	},
	conditional_stat_buffs_func = function (template_data, template_context)
		return template_data.has_damage_vs_burning_talent
	end,
}

for i = 1, dauntless_keystone_radiance_max_stacks + 1 do
	table.insert(templates.dauntless_keystone_radiance_stack.stepped_stat_buffs, {
		[stat_buffs.damage_taken_multiplier] = 1 - keystone_radiance_talent_settings.damage_taken_multiplier_per_stack * i,
	})
end

templates.dauntless_keystone_radiance_boost_on_proc = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_keystone_radiance_base",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_keystone",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = true,
	refresh_duration_on_stack = true,
	skip_tactical_overlay = true,
	duration = keystone_radiance_talent_settings.boost_on_proc_duration,
	hud_priority = HUD_PRIORITIES.keystone,
	stat_buffs = {
		[stat_buffs.impact_modifier] = keystone_radiance_talent_settings.impact_modifier,
		[stat_buffs.max_melee_hit_mass_attack_modifier] = keystone_radiance_talent_settings.max_melee_hit_mass_attack_modifier,
		[stat_buffs.ranged_max_hit_mass_attack_modifier] = keystone_radiance_talent_settings.max_melee_hit_mass_attack_modifier,
	},
}
templates.dauntless_keystone_radiance_attack_speed_on_proc_effect = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_keystone_radiance_impact_cleave",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_keystone",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = true,
	refresh_duration_on_stack = true,
	skip_tactical_overlay = true,
	duration = keystone_radiance_talent_settings.attack_speed_on_proc.duration,
	hud_priority = HUD_PRIORITIES.keystone,
	stat_buffs = {
		[stat_buffs.attack_speed] = keystone_radiance_talent_settings.attack_speed_on_proc.attack_speed,
	},
	related_talents = {
		"dauntless_keystone_radiance_attack_speed",
	},
}
templates.dauntless_keystone_radiance_stacks_linger = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_keystone_radiance_linger",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_keystone",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = true,
	refresh_duration_on_stack = true,
	duration = keystone_radiance_talent_settings.radiance_linger.linger_duration,
	hud_priority = HUD_PRIORITIES.keystone,
	stat_buffs = {
		[stat_buffs.damage_taken_multiplier] = 1 - keystone_radiance_talent_settings.damage_taken_multiplier_per_stack * dauntless_keystone_radiance_stacks_consumed_on_trigger,
		[stat_buffs.combat_ability_resource_regen_modifier] = keystone_radiance_talent_settings.combat_ability_resource_regen_modifier_per_stack * dauntless_keystone_radiance_stacks_consumed_on_trigger,
	},
	related_talents = {
		"dauntless_keystone_radiance_linger",
	},
}
templates.dauntless_keystone_radiance_damage_vs_burn_holy = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.damage_vs_burning] = keystone_radiance_talent_settings.damage_vs_burn_holy.damage_vs_burning_base,
	},
}
templates.dauntless_keystone_radiance_stamina_toughness_on_kill = {
	class_name = "server_only_proc_buff",
	predicted = false,
	toughness_regen_owner = keystone_radiance_talent_settings.stamina_toughness_on_kill.toughness_regen_owner,
	stamina_regen_owner = keystone_radiance_talent_settings.stamina_toughness_on_kill.stamina_regen_owner,
	toughness_regen_allies = keystone_radiance_talent_settings.stamina_toughness_on_kill.toughness_regen_allies,
	stamina_regen_allies = keystone_radiance_talent_settings.stamina_toughness_on_kill.stamina_regen_allies,
	start_func = function (template_data, template_context)
		local player_unit = template_context.unit

		template_data.coherency_extension = ScriptUnit.extension(player_unit, "coherency_system")
		template_data.toughness_regen_owner = template_context.template.toughness_regen_owner
		template_data.stamina_regen_owner = template_context.template.stamina_regen_owner
		template_data.toughness_regen_allies = template_context.template.toughness_regen_allies
		template_data.stamina_regen_allies = template_context.template.stamina_regen_allies
	end,
	proc_events = {
		[proc_events.on_kill] = 1,
	},
	check_proc_func = function (params, template_data, template_context, t)
		local killed_unit = params.attacked_unit
		local enemy_buff_extension = ScriptUnit.has_extension(killed_unit, "buff_system")
		local has_holy = enemy_buff_extension and enemy_buff_extension:current_stacks("holy") > 0
		local has_burning = enemy_buff_extension and enemy_buff_extension:current_stacks("flamer_assault") > 0

		return has_holy or has_burning
	end,
	proc_func = function (params, template_data, template_context, t)
		local player_unit = template_context.unit
		local units_in_coherency = template_data.coherency_extension:in_coherence_units()

		for coherency_unit in pairs(units_in_coherency) do
			local unit_data_extension = ScriptUnit.has_extension(coherency_unit, "unit_data_system")
			local is_companion_unit = unit_data_extension and unit_data_extension:is_companion()

			if HEALTH_ALIVE[coherency_unit] and not is_companion_unit then
				local is_owner_player = coherency_unit == player_unit
				local toughness_percent_regen = is_owner_player and template_data.toughness_regen_owner or template_data.toughness_regen_allies
				local stamina_percent_regen = is_owner_player and template_data.stamina_regen_owner or template_data.stamina_regen_allies

				Toughness.replenish_percentage(coherency_unit, math.clamp01(toughness_percent_regen), false, "dauntless_talent")
				Stamina.add_stamina_percent(coherency_unit, math.clamp01(stamina_percent_regen))
			end
		end
	end,
}

local dauntless_keystone_auto_chastise_max_stacks = keystone_auto_chastise_talent_settings.max_stacks
local dauntless_keystone_auto_chastise_increased_max_stacks = keystone_auto_chastise_talent_settings.no_abilities.increased_max_stacks
local dauntless_keystone_auto_chastise_extra_max_stacks = dauntless_keystone_auto_chastise_increased_max_stacks - dauntless_keystone_auto_chastise_max_stacks
local auto_chastise_screenspace_stacks = keystone_auto_chastise_talent_settings.screenspace_stack_count
local auto_chastise_screenspace_buff = "dauntless_keystone_auto_chastise_screenspace"

templates.dauntless_keystone_auto_chastise = {
	class_name = "server_only_proc_buff",
	force_predicted_proc = true,
	predicted = false,
	rending_bonus_needed_stacks = keystone_auto_chastise_talent_settings.rending.target_stack_count,
	toughness_replenish_needed_stacks = keystone_auto_chastise_talent_settings.toughness.target_stack_count,
	toughness_replenish_percent_per_kill = keystone_auto_chastise_talent_settings.toughness.toughness_percent_per_kill,
	stat_buffs = {
		[stat_buffs.damage_taken_percentage_absorbed_by_combat_ability_resource] = keystone_auto_chastise_talent_settings.damage_absorbtion_percent,
	},
	conditional_stat_buffs = {
		[stat_buffs.combat_ability_resource_regen_multiplier] = 0,
	},
	stat_buff_multipliers = {
		[stat_buffs.damage_taken_percentage_absorbed_by_combat_ability_resource] = function (template_data, template_context)
			local character_state_component = template_data.character_state_component
			local is_knocked_down = PlayerUnitStatus.is_knocked_down(character_state_component)

			return is_knocked_down and 0 or 1
		end,
	},
	conditional_stat_buffs_func = function (template_data, template_context)
		local wielded_slot = template_data.inventory_component.wielded_slot

		return wielded_slot == "slot_secondary"
	end,
	start_func = function (template_data, template_context)
		local player_unit = template_context.unit
		local unit_data_extension = ScriptUnit.extension(player_unit, "unit_data_system")

		template_data.ability_extension = ScriptUnit.extension(player_unit, "ability_system")
		template_data.inventory_component = unit_data_extension:read_component("inventory")
		template_data.character_state_component = unit_data_extension and unit_data_extension:read_component("character_state")

		local talent_extension = ScriptUnit.extension(player_unit, "talent_system")

		template_data.has_toughness_on_kill_talent = talent_extension:has_special_rule(special_rules.dauntless_keystone_auto_chastise_restores_toughness_on_kill)
		template_data.has_rending_at_stacks_talent = talent_extension:has_special_rule(special_rules.dauntless_keystone_auto_chastise_gives_rending_at_stacks)
		template_data.rending_buff_id = nil
		template_data.time_at_max_stacks = 0
	end,
	proc_events = {
		[proc_events.on_kill] = 1,
	},
	check_proc_func = CheckProcFunctions.any(CheckProcFunctions.on_melee_kill, CheckProcFunctions.on_ranged_kill),
	proc_func = function (params, template_data, template_context, t)
		if CheckProcFunctions.on_melee_kill(params, template_data, template_context, t) then
			template_context.buff_extension:add_internally_controlled_buff("dauntless_keystone_auto_chastise_stack", t)
		end

		local buff_extension = template_context.buff_extension
		local current_stack_count = buff_extension:current_stacks("dauntless_keystone_auto_chastise_stack")

		if template_data.has_toughness_on_kill_talent and current_stack_count >= template_context.template.toughness_replenish_needed_stacks then
			Toughness.replenish_percentage(template_context.unit, template_context.template.toughness_replenish_percent_per_kill, false, "dauntless_talent")
		end

		local has_screenspace_buff = buff_extension:has_buff_using_buff_template(auto_chastise_screenspace_buff)

		if current_stack_count >= auto_chastise_screenspace_stacks and not has_screenspace_buff then
			buff_extension:add_internally_controlled_buff(auto_chastise_screenspace_buff, t)
		end

		if template_context.is_server and template_data.has_rending_at_stacks_talent and current_stack_count >= template_context.template.rending_bonus_needed_stacks and not template_data.rending_buff_id then
			local _, buff_id, _ = buff_extension:add_externally_controlled_buff("dauntless_keystone_auto_chastise_rending_bonus", t)

			template_data.rending_buff_id = buff_id
		end
	end,
	update_func = function (template_data, template_context, dt, t)
		if template_context.is_server then
			local current_stack_count = template_context.buff_extension:current_stacks("dauntless_keystone_auto_chastise_stack")

			if current_stack_count >= dauntless_keystone_auto_chastise_max_stacks then
				template_data.time_at_max_stacks = template_data.time_at_max_stacks + dt

				local flush_rate = 5

				if template_context.player and flush_rate < template_data.time_at_max_stacks then
					local rounded = math.floor(template_data.time_at_max_stacks)

					template_data.time_at_max_stacks = template_data.time_at_max_stacks - rounded

					Managers.stats:record_private("hook_auto_chastise_exited_time_spent", template_context.player, rounded)
				end
			end

			if template_data.rending_buff_id and current_stack_count < template_context.template.rending_bonus_needed_stacks then
				template_context.buff_extension:mark_buff_finished(template_data.rending_buff_id)

				template_data.rending_buff_id = nil
			end
		end
	end,
	stop_func = function (template_data, template_context, extension_destroyed)
		if template_context.is_server then
			if not extension_destroyed and template_data.rending_buff_id and template_context.buff_extension:has_running_buff_with_index(template_data.rending_buff_id) then
				template_context.buff_extension:mark_buff_finished(template_data.rending_buff_id)
			end

			local rounded = math.floor(template_data.time_at_max_stacks)

			template_data.time_at_max_stacks = template_data.time_at_max_stacks - rounded

			Managers.stats:record_private("hook_auto_chastise_exited_time_spent", template_context.player, rounded)
		end
	end,
}
templates.dauntless_keystone_auto_chastise_stack = {
	always_active = true,
	class_name = "stepped_stat_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_keystone_auto_chastise",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_keystone",
	predicted = true,
	refresh_duration_on_remove_stack = true,
	refresh_duration_on_stack = true,
	max_stacks = dauntless_keystone_auto_chastise_max_stacks,
	max_stacks_cap = dauntless_keystone_auto_chastise_max_stacks,
	duration = keystone_auto_chastise_talent_settings.duration,
	increased_max_stacks = dauntless_keystone_auto_chastise_increased_max_stacks,
	hud_priority = HUD_PRIORITIES.keystone,
	stat_buffs = {
		[stat_buffs.melee_power_level_modifier] = keystone_auto_chastise_talent_settings.power_level_modifier_per_stack,
		[stat_buffs.movement_speed] = keystone_auto_chastise_talent_settings.movement_speed_per_stack,
		[stat_buffs.combat_ability_resource_cost_per_use_modifier] = -keystone_auto_chastise_talent_settings.abilities.resource_cost_reduction,
		[stat_buffs.grenade_ability_resource_cost_per_use_modifier] = -keystone_auto_chastise_talent_settings.abilities.resource_cost_reduction,
		[stat_buffs.combat_ability_resource_regen_modifier] = keystone_auto_chastise_talent_settings.faith_gen.resource_regen_per_stack,
		[stat_buffs.damage_taken_percentage_absorbed_by_combat_ability_resource] = 0.01,
	},
	stat_buff_multipliers = {
		[stat_buffs.combat_ability_resource_cost_per_use_modifier] = function (template_data, template_context)
			return template_data.reduced_resource_cost_multiplier
		end,
		[stat_buffs.grenade_ability_resource_cost_per_use_modifier] = function (template_data, template_context)
			return template_data.reduced_resource_cost_multiplier
		end,
		[stat_buffs.combat_ability_resource_regen_modifier] = function (template_data, template_context)
			return template_data.increase_resource_regen_multiplier
		end,
		[stat_buffs.damage_taken_percentage_absorbed_by_combat_ability_resource] = function (template_data, template_context)
			return template_data.extra_damage_absorbtion_multiplier
		end,
	},
	stepped_stat_buffs = {},
	conditional_stepped_stat_buffs_func = function (template_data, template_context)
		return template_data.has_reduced_resource_cost_talent
	end,
	start_func = function (template_data, template_context)
		local player_unit = template_context.unit
		local unit_data_extension = ScriptUnit.extension(player_unit, "unit_data_system")

		template_data.inventory_component = unit_data_extension:read_component("inventory")

		local talent_extension = ScriptUnit.extension(template_context.unit, "talent_system")

		template_data.has_rending_at_stacks_talent = talent_extension:has_special_rule(special_rules.dauntless_keystone_auto_chastise_gives_rending_at_stacks)

		local has_reduced_resource_cost_talent = talent_extension:has_special_rule(special_rules.dauntless_keystone_auto_chastise_reduces_resource_cost)
		local has_increase_resource_regen_talent = talent_extension:has_special_rule(special_rules.dauntless_keystone_auto_chastise_gives_resource_regen)
		local has_extra_damage_absorbtion_talent = talent_extension:has_special_rule(special_rules.dauntless_keystone_auto_chastise_increase_damage_absorbtion)

		template_data.has_reduced_resource_cost_talent = has_reduced_resource_cost_talent
		template_data.reduced_resource_cost_multiplier = has_reduced_resource_cost_talent and 1 or 0
		template_data.increase_resource_regen_multiplier = has_increase_resource_regen_talent and 1 or 0
		template_data.extra_damage_absorbtion_multiplier = has_extra_damage_absorbtion_talent and 1 or 0

		if talent_extension:has_special_rule(special_rules.dauntless_keystone_auto_chastise_increased_max_stacks_with_no_abilities) then
			local ability_extension = ScriptUnit.extension(player_unit, "ability_system")
			local has_combat_ability_equipped = ability_extension:ability_is_equipped(COMBAT_ABILITY_TYPE) and ability_extension:equipped_ability_name(COMBAT_ABILITY_TYPE) ~= "dauntless_dummy_ability_resource_pool" or false
			local has_grenade_ability_equipped = ability_extension:ability_is_equipped(GRENADE_ABILITY_TYPE) and ability_extension:equipped_ability_name(GRENADE_ABILITY_TYPE) ~= "dauntless_dummy_ability_resource_pool" or false
			local has_extra_max_stacks = not has_combat_ability_equipped or not has_grenade_ability_equipped

			template_data.extra_max_stacks = has_extra_max_stacks and dauntless_keystone_auto_chastise_extra_max_stacks or nil
			template_data.extra_max_stacks_cap = has_extra_max_stacks and dauntless_keystone_auto_chastise_extra_max_stacks or nil
		end
	end,
	related_talents = {
		"dauntless_keystone_auto_chastise",
	},
}

for i = 1, dauntless_keystone_auto_chastise_increased_max_stacks do
	table.insert(templates.dauntless_keystone_auto_chastise_stack.stepped_stat_buffs, {
		[stat_buffs.combat_ability_resource_consumed_multiplier] = 1 - keystone_auto_chastise_talent_settings.abilities.resource_cost_reduction * i,
	})
end

templates.dauntless_keystone_auto_chastise_screenspace = {
	class_name = "buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	player_effects = {
		on_screen_effect = "content/fx/particles/screenspace/screen_dauntless_auto_chastise",
	},
	conditional_exit_func = function (template_data, template_context)
		local stack_count = template_context.buff_extension:current_stacks("dauntless_keystone_auto_chastise_stack")

		return stack_count < auto_chastise_screenspace_stacks
	end,
}
templates.dauntless_keystone_auto_chastise_rending_bonus = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_keystone_auto_chastise_rending",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_keystone",
	predicted = false,
	hud_priority = HUD_PRIORITIES.keystone,
	stat_buffs = {
		[stat_buffs.melee_rending_multiplier] = keystone_auto_chastise_talent_settings.rending.rending_multiplier,
	},
	related_talents = {
		"dauntless_keystone_auto_chastise_rending",
	},
}

local dauntless_keystone_inferno_max_stacks = keystone_inferno_talent_settings.max_stacks

templates.dauntless_keystone_inferno = {
	class_name = "stepped_stat_buff",
	hud_always_show_stacks = true,
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_defensive_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_keystone",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	skip_tactical_overlay = true,
	stack_offset = -1,
	hud_priority = HUD_PRIORITIES.keystone,
	stepped_stat_buffs = {},
	min_max_step_func = function (template_data, template_context)
		local max_steps = dauntless_keystone_inferno_max_stacks

		return 0, max_steps
	end,
	bonus_step_func = function (template_data, template_context)
		return math.clamp(template_data.num_stacks, 0, dauntless_keystone_inferno_max_stacks)
	end,
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local broadphase_system = Managers.state.extension:system("broadphase_system")
		local side_system = Managers.state.extension:system("side_system")
		local broadphase = broadphase_system.broadphase
		local side = side_system.side_by_unit[unit]
		local enemy_side_names = side:relation_side_names("enemy")

		template_data.broadphase = broadphase
		template_data.enemy_side_names = enemy_side_names

		local t = FixedFrame.get_latest_fixed_time()

		template_data.next_check_t = t + 0.25
		template_data.num_stacks = 0
		template_data.next_stack_loss_t = t
	end,
	update_func = function (template_data, template_context, dt, t)
		local stack_loss_interval = keystone_inferno_talent_settings.stack_loss_interval
		local next_check_t = template_data.next_check_t

		if next_check_t < t then
			local player_unit = template_context.unit
			local player_position = POSITION_LOOKUP[player_unit]
			local broadphase = template_data.broadphase
			local enemy_side_names = template_data.enemy_side_names
			local num_stacks = 0
			local num_hits = broadphase.query(broadphase, player_position, keystone_inferno_talent_settings.range, BROADPHASE_RESULTS, enemy_side_names)

			for i = 1, num_hits do
				local enemy_unit = BROADPHASE_RESULTS[i]
				local buff_extension = ScriptUnit.has_extension(enemy_unit, "buff_system")

				if buff_extension then
					local target_is_burning = buff_extension:has_keyword(keywords.burning)

					if target_is_burning then
						num_stacks = num_stacks + 1

						if num_stacks >= dauntless_keystone_inferno_max_stacks then
							break
						end
					end
				end
			end

			if num_stacks >= template_data.num_stacks then
				template_data.next_stack_loss_t = t + stack_loss_interval
				template_data.num_stacks = math.clamp(num_stacks, 0, dauntless_keystone_inferno_max_stacks)
			end

			template_data.next_check_t = t + 0.25
		end

		if t >= template_data.next_stack_loss_t and template_data.num_stacks > 0 then
			template_data.next_stack_loss_t = t + stack_loss_interval
			template_data.num_stacks = template_data.num_stacks - 1
		end
	end,
	check_active_func = function (template_data, template_context)
		return template_data.num_stacks > 0
	end,
	visual_stack_count = function (template_data, template_context)
		return math.clamp(template_data.num_stacks, 0, dauntless_keystone_inferno_max_stacks)
	end,
}

for i = 1, dauntless_keystone_inferno_max_stacks do
	table.insert(templates.dauntless_keystone_inferno.stepped_stat_buffs, {
		[stat_buffs.damage_taken_multiplier] = 1 - math.min(keystone_inferno_talent_settings.damage_taken_multiplier_per_stack * i, 1),
		[stat_buffs.melee_impact_modifier] = keystone_inferno_talent_settings.melee_impact_modifier_per_stack * i,
	})
end

templates.dauntless_keystone_inferno_immortal_flame = {
	buff_to_add = "dauntless_immortal_flame",
	class_name = "proc_buff",
	max_stacks = 1,
	predicted = false,
	proc_events = {
		[proc_events.on_buff_added] = 1,
		[proc_events.on_buff_stack_added] = 1,
	},
	start_func = function (template_data, template_context)
		template_data.side_system = Managers.state.extension:system("side_system")
		template_data.buff_to_add = template_context.template.buff_to_add
		template_data.relevant_keywords = table.set({
			keywords.burning,
		})
		template_data.buff_templates = require("scripts/settings/buff/buff_templates")
	end,
	proc_func = function (params, template_data, template_context, t)
		local is_enemy = template_data.side_system:is_enemy(params.unit, template_context.unit)

		if not is_enemy then
			return
		end

		local buff_template = template_data.buff_templates[params.template_name]
		local valid = false
		local relevant_keywords = template_data.relevant_keywords

		for i = 1, #buff_keywords do
			if relevant_keywords[buff_keywords[i]] then
				valid = true

				break
			end
		end

		if not valid then
			return
		end

		local enemy_unit_buff_extension = ScriptUnit.has_extension(params.unit, "buff_system")

		if enemy_unit_buff_extension then
			enemy_unit_buff_extension:add_internally_controlled_buff(template_data.buff_to_add, t)
		end
	end,
}
templates.dauntless_immortal_flame = {
	buffs_to_add_max_stacks = 2,
	class_name = "buff",
	duration = nil,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	buffs_to_add = {
		"flamer_assault",
	},
	start_func = function (template_data, template_context)
		return
	end,
	update_func = function (template_data, template_context)
		local unit = template_context.unit

		if HEALTH_ALIVE[unit] then
			local t = FixedFrame.get_latest_fixed_time()
			local buff_extension = template_context.buff_extension
			local buffs_to_add = template_context.template.buffs_to_add

			if buff_extension then
				for i = 1, #buffs_to_add do
					local max_stacks = template_context.template.buffs_to_add_max_stacks
					local current_stacks = template_context.buff_extension:current_stacks(buffs_to_add[i])

					if current_stacks < max_stacks then
						buff_extension:add_internally_controlled_buff(buffs_to_add[i], t, "owner_unit", template_context.owner_unit)
					elseif current_stacks == max_stacks then
						buff_extension:refresh_duration_of_stacking_buff(buffs_to_add[i], t)
					end
				end
			end
		end
	end,
}
templates.dauntless_keystone_inferno_damage_against_burning_enemies = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.damage_vs_burning] = keystone_inferno_talent_settings.damage_against_burning_enemies.damage_vs_burning,
	},
}

local dauntless_keystone_magic_shield_max_stacks = keystone_magic_shield_talent_settings.max_stacks
local dauntless_keystone_magic_shield_min_stacks = keystone_magic_shield_talent_settings.always_at_minimum_stacks.min_stacks

templates.dauntless_keystone_magic_shield = {
	always_show_in_hud = true,
	class_name = "buff",
	hud_always_show_stacks = true,
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_utility_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_keystone",
	predicted = false,
	show_at_zero_stacks = true,
	hud_priority = HUD_PRIORITIES.keystone,
	stack_increase_interval = keystone_magic_shield_talent_settings.stack_increase_interval,
	stack_decrease_interval = keystone_magic_shield_talent_settings.stack_decrease_interval,
	magic_shield_max_stacks = dauntless_keystone_magic_shield_max_stacks,
	magic_shield_min_stacks = dauntless_keystone_magic_shield_min_stacks,
	stat_buffs = {
		[stat_buffs.damage_taken_percentage_absorbed_by_combat_ability_resource] = keystone_magic_shield_talent_settings.damage_taken_to_ability_resource_percent,
	},
	start_func = function (template_data, template_context)
		local unit_data_extension = ScriptUnit.extension(template_context.unit, "unit_data_system")

		template_data.inventory_component = unit_data_extension:read_component("inventory")
		template_data.inventory_secondary_slot_component = unit_data_extension:read_component("slot_secondary")

		local talent_extension = ScriptUnit.extension(template_context.unit, "talent_system")

		template_data.has_rending_per_stack_talent = talent_extension:has_special_rule(special_rules.dauntless_keystone_magic_shield_gives_rending_per_stack)
		template_data.has_minimum_stack_talent = talent_extension:has_special_rule(special_rules.dauntless_keystone_magic_shield_always_at_minimum_stacks)
		template_data.has_stun_and_slow_immunity_at_max_stacks_talent = talent_extension:has_special_rule(special_rules.dauntless_keystone_magic_shield_stun_and_slow_immunity_at_max_stacks)
		template_data.num_min_stacks = template_data.has_minimum_stack_talent and template_context.template.magic_shield_min_stacks or 0

		if template_context.is_server then
			local fixed_t = FixedFrame.get_latest_fixed_time()

			template_data.next_stack_modification_t = fixed_t
			template_data.wielded_slot = template_data.inventory_component.wielded_slot
			template_data.buff_indexes = Script.new_array(dauntless_keystone_magic_shield_max_stacks)

			if template_data.has_minimum_stack_talent then
				local _, buff_index, _ = template_context.buff_extension:add_externally_controlled_buff("dauntless_keystone_magic_shield_stack", fixed_t)

				table.insert(template_data.buff_indexes, buff_index)
			end
		end

		template_data.num_stacks = template_data.num_min_stacks
	end,
	stop_func = function (template_data, template_context, extension_destroyed)
		if not template_context.is_server or extension_destroyed then
			return
		end

		for _, buff_index in ipairs(template_data.buff_indexes) do
			if template_context.buff_extension:has_running_buff_with_index(buff_index) then
				template_context.buff_extension:remove_externally_controlled_buff(buff_index)
			end
		end

		table.clear(template_data.buff_indexes)
	end,
	update_func = function (template_data, template_context, dt, t)
		if not template_context.is_server then
			template_data.num_stacks = template_context.buff_extension:current_stacks("dauntless_keystone_magic_shield_stack")

			return
		end

		local wielded_slot = template_data.inventory_component.wielded_slot
		local previous_wielded_slot = template_data.wielded_slot

		if previous_wielded_slot ~= wielded_slot then
			if previous_wielded_slot == "slot_secondary" or wielded_slot == "slot_secondary" then
				local stack_modification_interval = wielded_slot == "slot_secondary" and template_context.template.stack_decrease_interval or template_context.template.stack_increase_interval

				template_data.next_stack_modification_t = t + stack_modification_interval
			end

			template_data.wielded_slot = wielded_slot
		end

		if t >= template_data.next_stack_modification_t then
			local num_active_stacks = #template_data.buff_indexes

			if wielded_slot == "slot_secondary" and num_active_stacks > template_data.num_min_stacks then
				local target_buff_index = template_data.buff_indexes[num_active_stacks]

				if num_active_stacks == 1 then
					template_context.buff_extension:mark_buff_finished(target_buff_index)
				else
					template_context.buff_extension:remove_externally_controlled_buff(target_buff_index)
				end

				template_data.buff_indexes[num_active_stacks] = nil
			elseif wielded_slot ~= "slot_secondary" and num_active_stacks < dauntless_keystone_magic_shield_max_stacks then
				local _, buff_index, _ = template_context.buff_extension:add_externally_controlled_buff("dauntless_keystone_magic_shield_stack", t)

				table.insert(template_data.buff_indexes, buff_index)
			end

			local stack_modification_interval = wielded_slot == "slot_secondary" and template_context.template.stack_decrease_interval or template_context.template.stack_increase_interval

			template_data.next_stack_modification_t = t + stack_modification_interval
		end

		template_data.num_stacks = #template_data.buff_indexes
	end,
	check_active_func = function (template_data, template_context)
		return template_data.num_stacks > 0
	end,
	visual_stack_count = function (template_data, template_context)
		return template_data.num_stacks
	end,
	duration_func = function (template_data, template_context)
		local wielded_slot = template_data.inventory_component.wielded_slot

		if wielded_slot == "slot_secondary" then
			if template_data.num_stacks == template_data.num_min_stacks then
				return 0
			end

			local fixed_t = FixedFrame.get_latest_fixed_time()
			local last_wield_t = template_data.inventory_secondary_slot_component.last_wield_t
			local time_elapsed = math.max(0, fixed_t - last_wield_t)
			local time_towards_new_stack = time_elapsed % keystone_magic_shield_talent_settings.stack_decrease_interval

			return 1 - math.clamp01(time_towards_new_stack / keystone_magic_shield_talent_settings.stack_decrease_interval)
		else
			if template_data.num_stacks >= dauntless_keystone_magic_shield_max_stacks then
				return 1
			end

			local fixed_t = FixedFrame.get_latest_fixed_time()
			local last_unwield_t = template_data.inventory_secondary_slot_component.last_unwield_t
			local time_elapsed = math.max(0, fixed_t - last_unwield_t)
			local time_towards_new_stack = time_elapsed % keystone_magic_shield_talent_settings.stack_increase_interval

			return math.clamp01(time_towards_new_stack / keystone_magic_shield_talent_settings.stack_increase_interval)
		end
	end,
}
templates.dauntless_keystone_magic_shield_stack = {
	class_name = "buff",
	predicted = false,
	max_stacks = dauntless_keystone_magic_shield_max_stacks,
	max_stacks_cap = dauntless_keystone_magic_shield_max_stacks,
	stat_buffs = {
		[stat_buffs.power_level_modifier] = keystone_magic_shield_talent_settings.power_level_modifier_per_stack,
		[stat_buffs.movement_speed] = keystone_magic_shield_talent_settings.movement_speed_per_stack,
	},
	conditional_stat_buffs = {
		[stat_buffs.rending_multiplier] = keystone_magic_shield_talent_settings.gives_rending_per_stack.rending_multiplier_per_stack,
	},
	conditional_stat_buffs_func = function (template_data, template_context)
		return template_data.has_rending_per_stack_talent
	end,
	conditional_keywords = {
		keywords.stun_immune,
		keywords.slowdown_immune,
	},
	conditional_keywords_func = function (template_data, template_context)
		return template_data.has_stun_and_slow_immunity_at_max_stacks_talent
	end,
}
templates.dauntless_keystone_magic_shield_ability_regen_speed_after_no_ability_usage = {
	allow_proc_while_cooling_down = true,
	always_show_in_hud = true,
	class_name = "proc_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_utility_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_keystone",
	predicted = false,
	cooldown_duration = keystone_magic_shield_talent_settings.ability_regen_speed_after_no_ability_usage.no_ability_usage_time,
	hud_priority = HUD_PRIORITIES.keystone,
	proc_events = {
		[proc_events.on_ability_used] = 1,
	},
	proc_func = function (params, template_data, template_context, t)
		return
	end,
	off_cooldown_stat_buffs = {
		[stat_buffs.combat_ability_resource_regen_modifier] = keystone_magic_shield_talent_settings.ability_regen_speed_after_no_ability_usage.combat_ability_resource_regen_modifier,
	},
}
templates.dauntless_keystone_magic_shield_ability_regen_speed_after_no_ability_usage_effect = {
	class_name = "server_only_proc_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_utility_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_keystone",
	predicted = false,
	hud_priority = HUD_PRIORITIES.keystone,
	stat_buffs = {
		[stat_buffs.combat_ability_resource_regen_modifier] = keystone_magic_shield_talent_settings.ability_regen_speed_after_no_ability_usage.combat_ability_resource_regen_modifier,
	},
	proc_events = {
		[proc_events.on_ability_used] = 1,
	},
	proc_func = function (params, template_data, template_context, t)
		template_context.buff:force_finish()
	end,
	related_talents = {
		"dauntless_keystone_magic_shield_ability_regen_speed_after_no_ability_usage",
	},
}
templates.dauntless_keystone_magic_shield_increased_damage_absorbtion = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.damage_taken_percentage_absorbed_by_combat_ability_resource] = keystone_magic_shield_talent_settings.increased_damage_absorbtion.extra_damage_taken_to_ability_resource_percent,
	},
}
templates.dauntless_keystone_increased_ability_resource = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.combat_ability_max_resource] = talent_settings.keystones.increased_ability_resource.combat_ability_max_resource,
	},
}
templates.dauntless_keystone_increased_ability_resource_regen = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.combat_ability_resource_regen_modifier] = talent_settings.keystones.increased_passive_ability_resource_regen.combat_ability_resource_regen_modifier,
	},
}
templates.dauntless_keystone_kills_restore_ability_resource = {
	class_name = "server_only_proc_buff",
	force_predicted_proc = true,
	predicted = false,
	amount_ability_resource_restored_from_kill = talent_settings.keystones.ability_resource_replenish_on_kill.amount,
	stat_buffs = {
		[stat_buffs.combat_ability_resource_regen_modifier] = talent_settings.keystones.ability_resource_replenish_on_kill.modifier,
	},
	start_func = function (template_data, template_context)
		template_data.ability_extension = ScriptUnit.extension(template_context.unit, "ability_system")
	end,
	proc_events = {
		[proc_events.on_kill] = 1,
	},
	check_proc_func = CheckProcFunctions.any(CheckProcFunctions.on_melee_kill, CheckProcFunctions.on_ranged_kill),
	proc_func = function (params, template_data, template_context, t)
		template_data.ability_extension:restore_ability_resource(COMBAT_ABILITY_TYPE, template_context.template.amount_ability_resource_restored_from_kill)
	end,
}
templates.dauntless_keystone_kills_increase_ability_resource_regeneration = {
	allow_proc_while_active = true,
	class_name = "proc_buff",
	predicted = true,
	resource_regen_modifier_active = talent_settings.keystones.increased_passive_ability_resource_regen_on_kill.resource_regen_modifier_active,
	resource_regen_modifier_inactive = talent_settings.keystones.increased_passive_ability_resource_regen_on_kill.resource_regen_modifier_inactive,
	active_duration = talent_settings.keystones.increased_passive_ability_resource_regen_on_kill.duration,
	start_func = function (template_data, template_context)
		template_data.ability_extension = ScriptUnit.extension(template_context.unit, "ability_system")
		template_data.resource_regen_modifier_active = template_context.template.resource_regen_modifier_active
		template_data.resource_regen_modifier_inactive = template_context.template.resource_regen_modifier_inactive
	end,
	stat_buffs = {
		[stat_buffs.combat_ability_resource_regen_modifier] = 1,
	},
	stat_buff_multipliers = {
		[stat_buffs.combat_ability_resource_regen_modifier] = function (template_data, template_context)
			local multiplier = template_data.resource_regen_modifier_inactive

			if template_context.buff:is_proc_active() then
				multiplier = template_data.resource_regen_modifier_active
			end

			return multiplier
		end,
	},
	proc_events = {
		[proc_events.on_kill] = 1,
	},
	check_proc_func = CheckProcFunctions.any(CheckProcFunctions.on_melee_kill, CheckProcFunctions.on_ranged_kill),
	proc_func = function (params, template_data, template_context, t)
		return
	end,
}
templates.dauntless_keystone_increased_ability_resource_regen_health_scaling = {
	class_name = "buff",
	predicted = false,
	resource_regen_modifier_base = talent_settings.keystones.increased_ability_resource_regen_health_scaling.resource_regen_modifier_base,
	increased_resource_regen_modifier = talent_settings.keystones.increased_ability_resource_regen_health_scaling.increased_resource_regen_modifier,
	start_func = function (template_data, template_context)
		template_data.health_extension = ScriptUnit.extension(template_context.unit, "health_system")
		template_data.max_increase_regen_modifier = template_context.template.increased_resource_regen_modifier - template_context.template.resource_regen_modifier_base
	end,
	stat_buffs = {
		[stat_buffs.combat_ability_resource_regen_modifier] = 1,
	},
	stat_buff_multipliers = {
		[stat_buffs.combat_ability_resource_regen_modifier] = function (template_data, template_context)
			local base_value = template_context.template.resource_regen_modifier_base
			local increase_value_lerp_t = math.clamp01(1 - template_data.health_extension:current_health_percent())
			local increase_value = template_data.max_increase_regen_modifier * increase_value_lerp_t
			local decimal_rounded_increase_value = math.floor(increase_value * 100) / 100

			return base_value + decimal_rounded_increase_value
		end,
	},
}
templates.dauntless_passive_increased_clip_size = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.clip_size_modifier] = talent_settings.dauntless_passive_increased_clip_size.clip_size_modifier,
	},
}
templates.dauntless_passive_damage_and_restore_ammo_on_ability_use = {
	class_name = "server_only_proc_buff",
	force_predicted_proc = true,
	predicted = false,
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local unit_data_extension = ScriptUnit.extension(unit, "unit_data_system")
		local visual_loadout_extension = ScriptUnit.extension(unit, "visual_loadout_system")

		template_data.inventory_slot_secondary_component = unit_data_extension:write_component("slot_secondary")
		template_data.visual_loadout_extension = visual_loadout_extension
		template_data.coherency_extension = ScriptUnit.extension(unit, "coherency_system")
	end,
	proc_events = {
		[proc_events.on_ability_used] = 1,
	},
	proc_func = function (params, template_data, template_context, t)
		if template_context.is_server then
			local units_in_coherency = template_data.coherency_extension:in_coherence_units()

			for coherency_unit in pairs(units_in_coherency) do
				local coherency_unit_buff_extension = ScriptUnit.has_extension(coherency_unit, "buff_system")
				local unit_data_extension = ScriptUnit.has_extension(coherency_unit, "unit_data_system")
				local is_companion_unit = unit_data_extension and unit_data_extension:is_companion()

				if coherency_unit_buff_extension and not is_companion_unit then
					coherency_unit_buff_extension:add_internally_controlled_buff("dauntless_passive_damage_and_restore_ammo_on_ability_use_effect", t)
				end
			end
		end

		local ammo_replenish_percent = talent_settings.dauntless_passive_damage_and_restore_ammo_on_ability_use.ammo_replenish_percent
		local inventory_slot_secondary_component = template_data.inventory_slot_secondary_component
		local max_ammo_in_clip = Ammo.max_ammo_in_clips(inventory_slot_secondary_component)
		local missing_ammo_in_clip = Ammo.missing_ammo_in_clips(inventory_slot_secondary_component)
		local amount = math.clamp(math.floor(max_ammo_in_clip * ammo_replenish_percent), 0, missing_ammo_in_clip)

		Ammo.transfer_from_reserve_to_clip(inventory_slot_secondary_component, amount)

		local weapon_template = template_data.visual_loadout_extension:weapon_template_from_slot("slot_secondary")
		local reload_template = weapon_template.reload_template

		if reload_template then
			ReloadStates.reset(reload_template, inventory_slot_secondary_component)
		end
	end,
}
templates.dauntless_passive_damage_and_restore_ammo_on_ability_use_effect = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_offensive_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	duration = talent_settings.dauntless_passive_damage_and_restore_ammo_on_ability_use.duration,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.damage] = talent_settings.dauntless_passive_damage_and_restore_ammo_on_ability_use.damage,
	},
	related_talents = {
		"dauntless_passive_damage_and_restore_ammo_on_ability_use",
	},
}
templates.dauntless_passive_shooting_burning_enemy_gives_burn = {
	class_name = "server_only_proc_buff",
	predicted = false,
	stacks_to_add = 1,
	proc_events = {
		[proc_events.on_hit] = 1,
	},
	check_proc_func = function (params, template_data, template_context, t)
		local is_kill_hit = CheckProcFunctions.on_kill(params, template_data, template_context, t)
		local is_ranged_hit = CheckProcFunctions.on_ranged_hit(params, template_data, template_context, t)

		if is_kill_hit or not is_ranged_hit then
			return false
		end

		local hit_unit = params.attacked_unit
		local hit_unit_buff_extension = ScriptUnit.has_extension(hit_unit, "buff_system")

		return hit_unit_buff_extension and hit_unit_buff_extension:has_keyword(keywords.burning)
	end,
	proc_func = function (params, template_data, template_context, t)
		local hit_unit = params.attacked_unit
		local hit_unit_buff_extension = ScriptUnit.has_extension(hit_unit, "buff_system")

		hit_unit_buff_extension:add_internally_controlled_buff_with_stacks("flamer_assault", template_context.template.stacks_to_add, t)
	end,
}
templates.dauntless_passive_block_unblockables_with_ability_resource = {
	class_name = "buff",
	predicted = false,
	keywords = {
		buff_keywords.limit_health_damage_taken,
	},
	stat_buffs = {
		[stat_buffs.block_melee_unblockable_combat_ability_resource_cost] = talent_settings.dauntless_passive_block_unblockables_with_ability_resource.ability_resource_cost,
		[stat_buffs.block_unblockable_cost_multiplier] = talent_settings.dauntless_passive_block_unblockables_with_ability_resource.block_unblockable_cost_multiplier,
		[stat_buffs.max_health_damage_taken_per_hit] = talent_settings.dauntless_passive_block_unblockables_with_ability_resource.max_health_damage_taken_per_hit,
	},
}
templates.dauntless_passive_power_level_and_damage_reduction_on_corruption_heal = {
	class_name = "server_only_proc_buff",
	predicted = false,
	proc_events = {
		[proc_events.on_healing_taken] = 1,
		[proc_events.on_damage_taken] = 1,
	},
	specific_check_proc_funcs = {
		[proc_events.on_healing_taken] = function (params, template_data, template_context, t)
			local heal_type = params.heal_type
			local actual_heal_amount = params.actual_heal_amount
			local is_permanent_heal_type = permanent_heal_types[heal_type]

			return is_permanent_heal_type and actual_heal_amount > 0
		end,
		[proc_events.on_damage_taken] = function (params, template_data, template_context, t)
			local permanent_damage = params.permanent_damage

			return permanent_damage > 0
		end,
	},
	specific_proc_func = {
		[proc_events.on_healing_taken] = function (params, template_data, template_context, t)
			template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_power_level_and_damage_reduction_on_corruption_heal_effect", t)
		end,
		[proc_events.on_damage_taken] = function (params, template_data, template_context, t)
			template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_power_level_and_damage_reduction_on_corruption_damage_effect", t)
		end,
	},
}
templates.dauntless_passive_power_level_and_damage_reduction_on_corruption_heal_effect = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_offensive_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	duration = talent_settings.dauntless_passive_power_level_and_damage_reduction_on_corruption_heal.duration_heal_effect,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.power_level_modifier] = talent_settings.dauntless_passive_power_level_and_damage_reduction_on_corruption_heal.power_level_modifier,
	},
	related_talents = {
		"dauntless_passive_power_level_and_damage_reduction_on_corruption_heal",
	},
}
templates.dauntless_passive_power_level_and_damage_reduction_on_corruption_damage_effect = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_toughness_on_block",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	duration = talent_settings.dauntless_passive_power_level_and_damage_reduction_on_corruption_heal.duration_corruption_effect,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.damage_taken_multiplier] = talent_settings.dauntless_passive_power_level_and_damage_reduction_on_corruption_heal.damage_taken_multiplier,
	},
	related_talents = {
		"dauntless_passive_power_level_and_damage_reduction_on_corruption_heal",
	},
}

local power_level_and_tdr_on_movement_speed_max_stacks = talent_settings.dauntless_passive_power_level_and_tdr_on_movement_speed.max_stacks

templates.dauntless_passive_power_level_and_tdr_on_movement_speed = {
	always_show_in_hud = true,
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_offensive_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.melee_power_level_modifier] = 1,
		[stat_buffs.toughness_damage_taken_multiplier] = 1,
	},
	stat_buff_multipliers = {
		[stat_buffs.melee_power_level_modifier] = function (template_data, template_context)
			return template_data.num_stacks * talent_settings.dauntless_passive_power_level_and_tdr_on_movement_speed.melee_power_level_modifier_per_stack
		end,
		[stat_buffs.toughness_damage_taken_multiplier] = function (template_data, template_context)
			return 1 - template_data.num_stacks * talent_settings.dauntless_passive_power_level_and_tdr_on_movement_speed.toughness_damage_taken_multiplier_per_stack
		end,
	},
	start_func = function (template_data, template_context, dt, t)
		template_data.num_stacks = 0
		template_data.current_move_speed_multiplier = 0
		template_data.regen_speed = talent_settings.dauntless_passive_power_level_and_tdr_on_movement_speed.regen_speed
		template_data.depletion_speed = talent_settings.dauntless_passive_power_level_and_tdr_on_movement_speed.depletion_speed
		template_data.locomotion_extension = ScriptUnit.has_extension(template_context.unit, "locomotion_system")
	end,
	update_func = function (template_data, template_context, dt, t)
		local player_velocity = template_data.locomotion_extension:current_velocity()
		local player_velocity_length_squared = Vector3.length_squared(player_velocity)
		local player_velocity_length_squared_normalized = 1 - math.normalize_01(player_velocity_length_squared, 0, 25)
		local should_deplete_stacks = player_velocity_length_squared_normalized <= template_data.current_move_speed_multiplier
		local lerping_speed = should_deplete_stacks and template_data.depletion_speed or template_data.regen_speed
		local current_move_speed_multiplier = math.move_towards(template_data.current_move_speed_multiplier, player_velocity_length_squared_normalized, dt * lerping_speed)
		local num_stacks = math.round(current_move_speed_multiplier * power_level_and_tdr_on_movement_speed_max_stacks)

		template_data.num_stacks = num_stacks
		template_data.stat_multiplier = num_stacks / power_level_and_tdr_on_movement_speed_max_stacks
		template_data.current_move_speed_multiplier = current_move_speed_multiplier
	end,
	visual_stack_count = function (template_data, template_context)
		return template_data.num_stacks
	end,
}
templates.dauntless_passive_corruption_heal_on_interval = {
	class_name = "synched_interval_buff",
	predicted = false,
	interval = talent_settings.dauntless_passive_corruption_heal_on_interval.interval,
	start_func = function (template_data, template_context)
		local unit = template_context.unit

		template_data.health_extension = ScriptUnit.extension(unit, "health_system")
		template_data.ability_extension = ScriptUnit.extension(unit, "ability_system")
		template_data.ability_resource_cost_per_heal = talent_settings.dauntless_passive_corruption_heal_on_interval.ability_resource_cost_per_heal
	end,
	interval_func = function (template_data, template_context, time_since_start, t, dt)
		local has_enough_ability_resource = template_data.ability_extension:has_enough_ability_resource(COMBAT_ABILITY_TYPE, template_data.ability_resource_cost_per_heal)

		if not has_enough_ability_resource then
			return
		end

		local health_extension = template_data.health_extension
		local clamp_heal_to_current_wound = true
		local max_wounds = health_extension:max_wounds()
		local heal_amount = talent_settings.dauntless_passive_corruption_heal_on_interval.corruption_heal_per_wound * max_wounds
		local can_heal_some_amount = health_extension:can_heal_some_amount(heal_amount, heal_types.buff_corruption_healing, clamp_heal_to_current_wound)

		if not can_heal_some_amount then
			return
		end

		template_data.ability_extension:consume_ability_resource(COMBAT_ABILITY_TYPE, template_data.ability_resource_cost_per_heal)

		if template_context.is_server then
			template_data.health_extension:add_heal(heal_amount, heal_types.buff_corruption_healing, clamp_heal_to_current_wound)
		end
	end,
}
templates.dauntless_passive_aoe_push_and_attack_speed_on_resource_consumption = {
	class_name = "server_only_proc_buff",
	predicted = false,
	target_resource_consumption = talent_settings.dauntless_passive_aoe_push_and_attack_speed_on_resource_consumption.target_resource_consumption,
	proc_events = {
		[proc_events.on_combat_ability_resource_consumed] = 1,
	},
	check_proc_func = function (params, template_data, template_context, t)
		return params.actual_resource_consumed >= template_context.template.target_resource_consumption
	end,
	proc_func = function (params, template_data, template_context, t)
		template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_aoe_push_and_attack_speed_on_resource_consumption_effect", t)
	end,
}
templates.dauntless_passive_aoe_push_and_attack_speed_on_resource_consumption_effect = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_aoe_push_and_attack_speed_on_resource_consumption",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	duration = talent_settings.dauntless_passive_aoe_push_and_attack_speed_on_resource_consumption.duration,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.attack_speed] = talent_settings.dauntless_passive_aoe_push_and_attack_speed_on_resource_consumption.attack_speed,
		[stat_buffs.movement_speed] = talent_settings.dauntless_passive_aoe_push_and_attack_speed_on_resource_consumption.movement_speed,
	},
	related_talents = {
		"dauntless_passive_aoe_push_and_attack_speed_on_resource_consumption",
	},
}
templates.dauntless_passive_reduced_damage_taken_based_on_current_ability_resource = {
	always_show_in_hud = true,
	class_name = "buff",
	hud_always_show_stacks = true,
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_reduced_damage_taken_based_on_current_ability_resource",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	show_at_zero_stacks = true,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.damage_taken_multiplier] = 1,
	},
	stat_buff_multipliers = {
		[stat_buffs.damage_taken_multiplier] = function (template_data, template_context)
			return 1 - template_data.num_stacks * talent_settings.dauntless_passive_reduced_damage_taken_based_on_current_ability_resource.damage_taken_multiplier_per_stack
		end,
	},
	start_func = function (template_data, template_context, dt, t)
		template_data.num_stacks = 0
		template_data.ability_resource_needed_per_stack = talent_settings.dauntless_passive_reduced_damage_taken_based_on_current_ability_resource.ability_resource_needed_per_stack
		template_data.max_stacks = talent_settings.dauntless_passive_reduced_damage_taken_based_on_current_ability_resource.max_stacks
		template_data.ability_extension = ScriptUnit.extension(template_context.unit, "ability_system")
	end,
	update_func = function (template_data, template_context, dt, t)
		local remaining_ability_resource = template_data.ability_extension:remaining_ability_resource(COMBAT_ABILITY_TYPE)

		template_data.num_stacks = math.clamp(math.floor(remaining_ability_resource / template_data.ability_resource_needed_per_stack), 0, template_data.max_stacks)
	end,
	visual_stack_count = function (template_data, template_context)
		return template_data.num_stacks
	end,
	check_active_func = function (template_data, template_context)
		return template_data.num_stacks > 0
	end,
}
templates.dauntless_passive_increased_reload_speed = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.reload_speed] = talent_settings.dauntless_passive_increased_reload_speed.reload_speed,
	},
}
templates.dauntless_passive_increased_melee_damage_on_first_target = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.first_target_melee_damage_modifier] = talent_settings.dauntless_passive_increased_melee_damage_on_first_target.first_target_melee_damage_modifier,
		[stat_buffs.first_target_heavy_melee_damage_modifier] = talent_settings.dauntless_passive_increased_melee_damage_on_first_target.first_target_heavy_melee_damage_modifier,
	},
}
templates.dauntless_passive_successful_dodge_restores_stamina = {
	class_name = "server_only_proc_buff",
	predicted = false,
	proc_events = {
		[proc_events.on_successful_dodge] = 1,
	},
	proc_func = function (params, template_data, template_context, t)
		Stamina.add_stamina_percent(template_context.unit, talent_settings.dauntless_passive_successful_dodge_restores_stamina.stamina_replenished_percent)
	end,
}
templates.dauntless_passive_damage_vs_close_targets = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.close_range_melee_damage_modifier] = talent_settings.dauntless_passive_damage_vs_close_targets.close_range_melee_damage_modifier,
		[stat_buffs.close_range_ranged_damage_modifier] = talent_settings.dauntless_passive_damage_vs_close_targets.close_range_ranged_damage_modifier,
	},
}
templates.dauntless_passive_ranged_kills_restore_toughness_over_time = _toughness_regen_over_time_on_proc_generator()
templates.dauntless_passive_ranged_kills_restore_toughness_over_time.active_duration = talent_settings.dauntless_passive_ranged_kills_restore_toughness_over_time.active_duration
templates.dauntless_passive_ranged_kills_restore_toughness_over_time.allow_proc_while_active = true
templates.dauntless_passive_ranged_kills_restore_toughness_over_time.hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_ranged_kills_restore_toughness_over_time"
templates.dauntless_passive_ranged_kills_restore_toughness_over_time.hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default"
templates.dauntless_passive_ranged_kills_restore_toughness_over_time.hud_priority = HUD_PRIORITIES.talents
templates.dauntless_passive_ranged_kills_restore_toughness_over_time.toughness_restored_on_proc = talent_settings.dauntless_passive_ranged_kills_restore_toughness_over_time.percent_toughness_regen_over_time
templates.dauntless_passive_ranged_kills_restore_toughness_over_time.toughness_regen_per_second = talent_settings.dauntless_passive_ranged_kills_restore_toughness_over_time.percent_toughness_regen_over_time / talent_settings.dauntless_passive_ranged_kills_restore_toughness_over_time.active_duration
templates.dauntless_passive_ranged_kills_restore_toughness_over_time.check_proc_func = CheckProcFunctions.on_ranged_kill
templates.dauntless_passive_ranged_kills_restore_toughness_over_time.proc_events = {
	[proc_events.on_kill] = 1,
}
templates.dauntless_passive_toughness_on_hit = {
	class_name = "server_only_proc_buff",
	predicted = false,
	proc_events = {
		[proc_events.on_hit] = 1,
		[proc_events.on_shoot_start] = 1,
		[proc_events.on_sweep_start] = 1,
	},
	start_func = function (template_data, template_context)
		template_data.toughness_percent_to_restore = talent_settings.dauntless_passive_toughness_on_hit.toughness_percent_to_restore
		template_data.toughness_percent_lost_per_extra_target = talent_settings.dauntless_passive_toughness_on_hit.toughness_percent_lost_per_extra_target
		template_data.toughness_available_to_restore_next_proc = 0
		template_data.toughness_restore_step_count = 0
		template_data.hit_targets = Script.new_map(8)
	end,
	specific_check_proc_funcs = {
		[proc_events.on_hit] = function (params, template_data, template_context, t)
			local hit_unit = params.attacked_unit

			if not hit_unit or template_data.hit_targets[hit_unit] or template_data.toughness_available_to_restore_next_proc <= 0 then
				return false
			end

			local is_ranged_hit = CheckProcFunctions.on_ranged_hit(params, template_data, template_context, t)
			local is_melee_hit = CheckProcFunctions.on_melee_hit(params, template_data, template_context, t)

			return is_ranged_hit or is_melee_hit
		end,
	},
	specific_proc_func = {
		[proc_events.on_hit] = function (params, template_data, template_context, t)
			local target_toughness_percent_to_restore = template_data.toughness_available_to_restore_next_proc

			if target_toughness_percent_to_restore > 0 then
				Toughness.replenish_percentage(template_context.unit, target_toughness_percent_to_restore, false, "dauntless_talent")
			end

			local hit_unit = params.attacked_unit

			template_data.hit_targets[hit_unit] = true
			template_data.toughness_available_to_restore_next_proc = math.max(template_data.toughness_available_to_restore_next_proc - template_data.toughness_percent_lost_per_extra_target, 0)
		end,
		[proc_events.on_shoot_start] = function (params, template_data, template_context, t)
			template_data.toughness_available_to_restore_next_proc = template_data.toughness_percent_to_restore

			table.clear(template_data.hit_targets)
		end,
		[proc_events.on_sweep_start] = function (params, template_data, template_context, t)
			template_data.toughness_available_to_restore_next_proc = template_data.toughness_percent_to_restore

			table.clear(template_data.hit_targets)
		end,
	},
}
templates.dauntless_passive_melee_hits_give_impact = {
	class_name = "server_only_proc_buff",
	predicted = false,
	proc_events = {
		[proc_events.on_hit] = 1,
	},
	check_proc_func = CheckProcFunctions.on_melee_hit,
	proc_func = function (params, template_data, template_context, t)
		template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_melee_hits_give_impact_stack", t)
	end,
}
templates.dauntless_passive_melee_hits_give_impact_stack = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_melee_hits_give_impact",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	refresh_duration_on_stack = true,
	max_stacks = talent_settings.dauntless_passive_melee_hits_give_impact.max_stacks,
	max_stacks_cap = talent_settings.dauntless_passive_melee_hits_give_impact.max_stacks,
	duration = talent_settings.dauntless_passive_melee_hits_give_impact.duration,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.melee_impact_modifier] = talent_settings.dauntless_passive_melee_hits_give_impact.impact_modifier,
		[stat_buffs.max_melee_hit_mass_attack_modifier] = talent_settings.dauntless_passive_melee_hits_give_impact.cleave_modifier,
	},
	related_talents = {
		"dauntless_passive_melee_hits_give_impact",
	},
}
templates.dauntless_passive_melee_damage_on_block = {
	class_name = "server_only_proc_buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.block_cost_multiplier] = talent_settings.dauntless_passive_melee_damage_on_block.block_cost_multiplier,
	},
	proc_events = {
		[proc_events.on_block] = 1,
	},
	check_proc_func = CheckProcFunctions.on_melee_hit,
	proc_func = function (params, template_data, template_context, t)
		template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_melee_damage_on_block_stack", t)
	end,
}
templates.dauntless_passive_melee_damage_on_block_stack = {
	class_name = "buff",
	predicted = false,
	refresh_duration_on_stack = true,
	max_stacks = talent_settings.dauntless_passive_melee_damage_on_block.max_stacks,
	max_stacks_cap = talent_settings.dauntless_passive_melee_damage_on_block.max_stacks,
	duration = talent_settings.dauntless_passive_melee_damage_on_block.duration,
	stat_buffs = {
		[stat_buffs.melee_damage] = talent_settings.dauntless_passive_melee_damage_on_block.melee_damage,
	},
	related_talents = {
		"dauntless_passive_melee_damage_on_block",
	},
}
templates.dauntless_passive_damage_on_melee_multi_hit = {
	class_name = "server_only_proc_buff",
	predicted = false,
	buff_data = {
		required_num_hits = talent_settings.dauntless_passive_damage_on_melee_multi_hit.required_num_hits,
	},
	proc_events = {
		[proc_events.on_hit] = 1,
	},
	check_proc_func = CheckProcFunctions.on_multiple_melee_hit,
	proc_func = function (params, template_data, template_context, t)
		template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_damage_on_melee_multi_hit_stack", t)
	end,
}
templates.dauntless_passive_damage_on_melee_multi_hit_stack = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_damage_on_melee_multi_hit",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	refresh_duration_on_stack = true,
	max_stacks = talent_settings.dauntless_passive_damage_on_melee_multi_hit.max_stacks,
	max_stacks_cap = talent_settings.dauntless_passive_damage_on_melee_multi_hit.max_stacks,
	duration = talent_settings.dauntless_passive_damage_on_melee_multi_hit.duration,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.damage] = talent_settings.dauntless_passive_damage_on_melee_multi_hit.damage,
	},
	related_talents = {
		"dauntless_passive_damage_on_melee_multi_hit",
	},
}
templates.dauntless_passive_increased_ammo_reserve = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.ammo_reserve_capacity] = talent_settings.dauntless_passive_increased_ammo_reserve.ammo_reserve_capacity,
	},
}
templates.dauntless_passive_burn_on_melee_hit = {
	class_name = "server_only_proc_buff",
	predicted = false,
	proc_events = {
		[proc_events.on_hit] = talent_settings.dauntless_passive_burn_on_melee_hit.burn_chance,
	},
	check_proc_func = CheckProcFunctions.all(CheckProcFunctions.on_melee_hit, CheckProcFunctions.on_non_kill, CheckProcFunctions.on_damaging_hit),
	proc_func = function (params, template_data, template_context, t)
		local hit_unit = params.attacked_unit
		local hit_unit_buff_extension = ScriptUnit.has_extension(hit_unit, "buff_system")

		if HEALTH_ALIVE[hit_unit] and hit_unit_buff_extension then
			local dot_buff_name = "flamer_assault"
			local current_stacks = hit_unit_buff_extension:current_stacks(dot_buff_name)
			local max_stacks = talent_settings.dauntless_passive_burn_on_melee_hit.max_stacks
			local player_unit = template_context.player

			if current_stacks < max_stacks then
				local stacks_to_add = math.min(max_stacks - current_stacks, talent_settings.dauntless_passive_burn_on_melee_hit.burn_stacks)

				hit_unit_buff_extension:add_internally_controlled_buff_with_stacks(dot_buff_name, stacks_to_add, t, "owner_unit", player_unit)
			elseif current_stacks == max_stacks then
				hit_unit_buff_extension:refresh_duration_of_stacking_buff(dot_buff_name, t)
			end
		end
	end,
}
templates.dauntless_passive_windup_is_uninterruptible = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.windup_action_movespeed_reduction_multiplier] = talent_settings.dauntless_passive_windup_is_uninterruptible.windup_action_movespeed_reduction_multiplier,
	},
	conditional_keywords = {
		keywords.uninterruptible,
		keywords.stun_immune,
	},
	start_func = function (template_data, template_context)
		local player_unit = template_context.unit
		local unit_data_extension = ScriptUnit.extension(player_unit, "unit_data_system")

		template_data.weapon_action_component = unit_data_extension:read_component("weapon_action")
	end,
	conditional_stat_buffs_func = function (template_data, template_context)
		local weapon_action_component = template_data.weapon_action_component
		local weapon_template = WeaponTemplate.current_weapon_template(weapon_action_component)

		return Action.is_current_action_windup(weapon_action_component, weapon_template)
	end,
}
templates.dauntless_passive_increased_weakspot_damage = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.weakspot_damage] = talent_settings.dauntless_passive_increased_weakspot_damage.weakspot_damage,
	},
}
templates.dauntless_passive_toughness_replenished_while_no_damage_taken = {
	allow_proc_while_cooling_down = true,
	always_show_in_hud = true,
	class_name = "proc_buff",
	hud_always_show_stacks = true,
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_defensive_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	show_at_zero_stacks = true,
	hud_priority = HUD_PRIORITIES.talents,
	cooldown_duration = talent_settings.dauntless_passive_toughness_replenished_while_no_damage_taken.interval_per_stack,
	stat_buffs = {
		[stat_buffs.toughness_replenish_modifier] = 1,
	},
	stat_buff_multipliers = {
		[stat_buffs.toughness_replenish_modifier] = function (template_data, template_context)
			return template_data.num_stacks * talent_settings.dauntless_passive_toughness_replenished_while_no_damage_taken.toughness_replenish_modifier_per_stack
		end,
	},
	proc_events = {
		[proc_events.on_damage_taken] = 1,
	},
	check_proc_func = function (params, template_data, template_context, t)
		return params.damage_amount > 0 and params.attacked_unit == template_context.unit and not CheckProcFunctions.would_die(params, template_data, template_context, t)
	end,
	proc_func = function (params, template_data, template_context, t)
		return
	end,
	start_func = function (template_data, template_context, dt, t)
		template_data.num_stacks = 0
		template_data.interval_per_stack = talent_settings.dauntless_passive_toughness_replenished_while_no_damage_taken.interval_per_stack
		template_data.max_stacks = talent_settings.dauntless_passive_toughness_replenished_while_no_damage_taken.max_stacks
		template_data.time_for_max_stacks = template_data.max_stacks * template_data.interval_per_stack
		template_data.time_since_last_damage_taken = 0
		template_data.ability_extension = ScriptUnit.extension(template_context.unit, "ability_system")
	end,
	update_func = function (template_data, template_context, dt, t)
		local last_proc_time = template_context.buff:active_start_time()
		local time_since_last_damage_taken = math.clamp(t - last_proc_time, 0, template_data.time_for_max_stacks)

		template_data.time_since_last_damage_taken = time_since_last_damage_taken
		template_data.num_stacks = math.clamp(math.floor(time_since_last_damage_taken / template_data.interval_per_stack), 0, template_data.max_stacks)
	end,
	visual_stack_count = function (template_data, template_context)
		return template_data.num_stacks
	end,
	check_active_func = function (template_data, template_context)
		return template_data.num_stacks > 0
	end,
	duration_func = function (template_data, template_context)
		if template_data.num_stacks >= template_data.max_stacks then
			return 1
		end

		local time_since_last_damage_taken = template_data.time_since_last_damage_taken
		local time_towards_new_stack = time_since_last_damage_taken % template_data.interval_per_stack

		return math.clamp01(time_towards_new_stack / template_data.interval_per_stack)
	end,
}
templates.dauntless_passive_increased_max_toughness = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.toughness] = talent_settings.dauntless_passive_increased_max_toughness.toughness,
	},
}
templates.dauntless_passive_increase_push_impact_on_follow_up_push = {
	class_name = "server_only_proc_buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.push_impact_modifier] = talent_settings.dauntless_passive_increase_push_impact_on_follow_up_push.push_impact_modifier,
	},
	proc_events = {
		[proc_events.on_push_finish] = 1,
	},
	check_proc_func = function (params, template_data, template_context, t)
		return params.num_hit_units > 0
	end,
	proc_func = function (params, template_data, template_context, t)
		template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_increase_push_impact_on_follow_up_push_stack", t)
	end,
}
templates.dauntless_passive_increase_push_impact_on_follow_up_push_stack = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_utility_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	refresh_duration_on_stack = true,
	max_stacks = talent_settings.dauntless_passive_increase_push_impact_on_follow_up_push.max_stacks,
	max_stacks_cap = talent_settings.dauntless_passive_increase_push_impact_on_follow_up_push.max_stacks,
	duration = talent_settings.dauntless_passive_increase_push_impact_on_follow_up_push.duration,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.push_impact_modifier] = talent_settings.dauntless_passive_increase_push_impact_on_follow_up_push.extra_push_impact_modifier,
	},
	related_talents = {
		"dauntless_passive_damage_on_melee_multi_hit",
	},
}
templates.dauntless_passive_increased_melee_cleave = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.max_melee_hit_mass_attack_modifier] = talent_settings.dauntless_passive_increased_melee_cleave.max_melee_hit_mass_attack_modifier,
	},
}
templates.dauntless_passive_increased_max_health = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.max_health] = talent_settings.dauntless_passive_increased_max_health.max_health,
	},
}
templates.dauntless_passive_assist_nearby_players_on_assist_player = {
	class_name = "server_only_proc_buff",
	predicted = false,
	start_func = function (template_data, template_context)
		template_data.range_squared = talent_settings.dauntless_passive_assist_nearby_players_on_assist_player.range * talent_settings.dauntless_passive_assist_nearby_players_on_assist_player.range
	end,
	proc_events = {
		[proc_events.on_player_assist_done] = 1,
	},
	check_proc_func = function (params, template_data, template_context, t)
		local assist_type = params.assist_type
		local assisted_unit = params.assisted_unit
		local interactor_unit = params.interactor_unit

		return assisted_unit and interactor_unit == template_context.unit and assist_type == "saved"
	end,
	proc_func = function (params, template_data, template_context, t)
		local owner_player_unit = template_context.unit
		local owner_player_position = POSITION_LOOKUP[owner_player_unit]
		local player_unit_spawn_manager = Managers.state.player_unit_spawn
		local alive_players = player_unit_spawn_manager:alive_players()

		for i = 1, #alive_players do
			local target_player = alive_players[i]
			local target_player_unit = target_player.player_unit

			if HEALTH_ALIVE[target_player_unit] and target_player_unit ~= owner_player_unit then
				local target_player_position = POSITION_LOOKUP[target_player_unit]
				local distance_to_player_squared = Vector3.length_squared(owner_player_position - target_player_position)

				if distance_to_player_squared <= template_data.range_squared then
					local unit_data_extension = ScriptUnit.has_extension(target_player_unit, "unit_data_system")
					local character_state_component = unit_data_extension and unit_data_extension:read_component("character_state")
					local disabled_character_state_component = unit_data_extension and unit_data_extension:read_component("disabled_character_state")

					if character_state_component and disabled_character_state_component and (PlayerUnitStatus.is_knocked_down(character_state_component) or PlayerUnitStatus.is_ledge_hanging(character_state_component) or PlayerUnitStatus.is_netted(disabled_character_state_component)) then
						local assisted_state_input_component = unit_data_extension:write_component("assisted_state_input")

						assisted_state_input_component.force_assist = true

						PlayerAssistNotifications.show_notification(target_player_unit, owner_player_unit, "saved")
					end
				end
			end
		end
	end,
}
templates.dauntless_passive_increased_melee_attack_speed = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.melee_attack_speed] = talent_settings.dauntless_passive_increased_melee_attack_speed.melee_attack_speed,
	},
}
templates.dauntless_passive_ranged_damage_on_elites_monsters_captains = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.ranged_damage_vs_captains] = talent_settings.dauntless_passive_ranged_damage_on_elites_monsters_captains.ranged_damage,
		[stat_buffs.ranged_damage_vs_elites] = talent_settings.dauntless_passive_ranged_damage_on_elites_monsters_captains.ranged_damage,
		[stat_buffs.ranged_damage_vs_monsters] = talent_settings.dauntless_passive_ranged_damage_on_elites_monsters_captains.ranged_damage,
	},
}
templates.dauntless_passive_ranged_damage_for_current_health = {
	class_name = "buff",
	hud_always_show_stacks = true,
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_alternative_damage_boost",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	hud_priority = HUD_PRIORITIES.talents,
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local health_extension = ScriptUnit.has_extension(unit, "health_system")

		template_data.health_extension = health_extension

		local unit_data_extension = ScriptUnit.has_extension(unit, "unit_data_system")

		template_data.character_state_component = unit_data_extension and unit_data_extension:read_component("character_state")
		template_data.stack_health_threshold = talent_settings.dauntless_passive_ranged_damage_for_current_health.stack_health_threshold
		template_data.max_stacks = talent_settings.dauntless_passive_ranged_damage_for_current_health.max_stacks
		template_data.current_stacks = 0
	end,
	update_func = function (template_data, template_context, dt, t)
		local health_extension = template_data.health_extension
		local character_state_component = template_data.character_state_component
		local is_player_knocked_down = not character_state_component or PlayerUnitStatus.is_knocked_down(character_state_component)

		if is_player_knocked_down or not health_extension then
			template_data.current_stacks = 0

			return
		end

		local current_health = health_extension:current_health()
		local max_stacks = template_data.max_stacks
		local stack_health_threshold = template_data.stack_health_threshold
		local current_stacks = current_health / stack_health_threshold

		template_data.current_stacks = math.clamp(math.floor(current_stacks), 0, max_stacks)
	end,
	lerped_stat_buffs = {
		[stat_buffs.ranged_damage] = {
			min = 0,
			max = talent_settings.dauntless_passive_ranged_damage_for_current_health.ranged_damage_per_stack * talent_settings.dauntless_passive_ranged_damage_for_current_health.max_stacks,
		},
	},
	lerp_t_func = function (t, start_time, duration, template_data, template_context)
		local health_extension = template_data.health_extension

		if not health_extension or not template_data.character_state_component then
			return 0
		end

		local max_stacks = template_data.max_stacks
		local current_stacks = template_data.current_stacks
		local lerp_t = math.clamp01(current_stacks / max_stacks)

		return lerp_t
	end,
	visual_stack_count = function (template_data, template_context)
		return template_data.current_stacks
	end,
}
templates.dauntless_passive_strength_on_ability_used = {
	class_name = "server_only_proc_buff",
	force_predicted_proc = true,
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	proc_events = {
		[proc_events.on_ability_used] = 1,
	},
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local buff_extension = ScriptUnit.has_extension(unit, "buff_system")

		template_data.buff_extension = buff_extension
	end,
	proc_func = function (params, template_data, template_context, t)
		local buff_extension = template_data.buff_extension

		if not buff_extension then
			return
		end

		template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_strength_on_ability_used_buff", t)
	end,
}
templates.dauntless_passive_strength_on_ability_used_buff = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_strength_on_ability_used",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	duration = talent_settings.dauntless_passive_strength_on_ability_used.duration,
	hud_priority = HUD_PRIORITIES.keystones,
	stat_buffs = {
		[stat_buffs.power_level_modifier] = talent_settings.dauntless_passive_strength_on_ability_used.power_level_modifier,
	},
	related_talents = {
		"dauntless_passive_strength_on_ability_used",
	},
}
templates.dauntless_passive_rending_on_weakspot_hit = {
	class_name = "server_only_proc_buff",
	force_predicted_proc = true,
	predicted = false,
	proc_events = {
		[proc_events.on_hit] = 1,
	},
	check_proc_func = CheckProcFunctions.on_weakspot_hit_melee,
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local buff_extension = ScriptUnit.has_extension(unit, "buff_system")

		template_data.buff_extension = buff_extension
	end,
	proc_func = function (params, template_data, template_context, t)
		local buff_extension = template_data.buff_extension

		if not buff_extension then
			return
		end

		template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_rending_on_weakspot_hit_buff", t)
	end,
}
templates.dauntless_passive_rending_on_weakspot_hit_buff = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_rending_on_weakspot_hit",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	refresh_duration_on_stack = true,
	max_stacks = talent_settings.dauntless_passive_rending_on_weakspot_hit.max_stacks,
	max_stacks_cap = talent_settings.dauntless_passive_rending_on_weakspot_hit.max_stacks,
	duration = talent_settings.dauntless_passive_rending_on_weakspot_hit.duration,
	hud_priority = HUD_PRIORITIES.keystones,
	stat_buffs = {
		[stat_buffs.melee_rending_multiplier] = talent_settings.dauntless_passive_rending_on_weakspot_hit.rending_multiplier,
	},
	related_talents = {
		"dauntless_passive_rending_on_weakspot_hit",
	},
}
templates.dauntless_passive_first_target_hit_gets_burn = {
	class_name = "server_only_proc_buff",
	predicted = false,
	proc_events = {
		[proc_events.on_hit] = talent_settings.dauntless_passive_first_target_hit_gets_burn.burn_chance,
	},
	check_proc_func = function (params, template_data, template_context, t)
		local hit_unit = params.attacked_unit

		if not hit_unit or not ALIVE[hit_unit] or not HEALTH_ALIVE[hit_unit] then
			return false
		end

		local is_non_lethal_melee = CheckProcFunctions.on_non_kill(params, template_data, template_context, t) and CheckProcFunctions.on_melee_hit(params, template_data, template_context, t)
		local is_weakspot_hit = CheckProcFunctions.on_weakspot_hit(params, template_data, template_context, t)
		local is_first_target = (params.target_index or 0) == 1

		return is_non_lethal_melee and is_weakspot_hit and is_first_target
	end,
	proc_func = function (params, template_data, template_context, t)
		local hit_unit = params.attacked_unit
		local hit_unit_buff_extension = hit_unit and ScriptUnit.has_extension(hit_unit, "buff_system")

		if not hit_unit_buff_extension then
			return
		end

		local dot_buff_name = "flamer_assault"
		local current_stacks = hit_unit_buff_extension:current_stacks(dot_buff_name)
		local max_stacks = talent_settings.dauntless_passive_first_target_hit_gets_burn.max_stacks
		local player_unit = template_context.player

		if current_stacks < max_stacks then
			local stacks_to_add = math.min(max_stacks - current_stacks, talent_settings.dauntless_passive_first_target_hit_gets_burn.burn_stacks)

			hit_unit_buff_extension:add_internally_controlled_buff_with_stacks(dot_buff_name, stacks_to_add, t, "owner_unit", player_unit)
		elseif current_stacks == max_stacks then
			hit_unit_buff_extension:refresh_duration_of_stacking_buff(dot_buff_name, t)
		end
	end,
}
templates.dauntless_passive_kills_increase_finesse_damage_until_empty_mag = {
	class_name = "server_only_proc_buff",
	predicted = false,
	proc_events = {
		[proc_events.on_kill] = 1,
	},
	proc_func = function (params, template_data, template_context, t)
		template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_kills_increase_finesse_damage_until_empty_mag_stack", t)
	end,
}
templates.dauntless_passive_kills_increase_finesse_damage_until_empty_mag_stack = {
	always_show_in_hud = true,
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_offensive_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	max_stacks = talent_settings.dauntless_passive_kills_increase_finesse_damage_until_empty_mag.max_stacks,
	max_stacks_cap = talent_settings.dauntless_passive_kills_increase_finesse_damage_until_empty_mag.max_stacks,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.finesse_modifier_bonus] = talent_settings.dauntless_passive_kills_increase_finesse_damage_until_empty_mag.finesse_modifier_bonus,
	},
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local unit_data_extension = ScriptUnit.extension(unit, "unit_data_system")

		template_data.inventory_slot_secondary_component = unit_data_extension:write_component("slot_secondary")
	end,
	conditional_exit_func = function (template_data, template_context)
		local inventory_slot_secondary_component = template_data.inventory_slot_secondary_component
		local current_ammo_in_clip = Ammo.current_ammo_in_clips(inventory_slot_secondary_component)

		return current_ammo_in_clip <= 0
	end,
	related_talents = {
		"dauntless_passive_kills_increase_finesse_damage_until_empty_mag",
	},
}
templates.dauntless_passive_melee_hits_increase_attack_speed_and_power = {
	class_name = "server_only_proc_buff",
	predicted = false,
	proc_events = {
		[proc_events.on_sweep_finish] = 1,
	},
	check_proc_func = function (params, template_data, template_context, t)
		local num_hit_units = params.num_hit_units

		return num_hit_units > 0
	end,
	proc_func = function (params, template_data, template_context, t)
		template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_melee_hits_increase_attack_speed_and_power_stack", t)
	end,
}
templates.dauntless_passive_melee_hits_increase_attack_speed_and_power_stack = {
	always_active = true,
	always_show_in_hud = true,
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_offensive_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	refresh_duration_on_stack = true,
	max_stacks = talent_settings.dauntless_passive_melee_hits_increase_attack_speed_and_power.max_stacks,
	max_stacks_cap = talent_settings.dauntless_passive_melee_hits_increase_attack_speed_and_power.max_stacks,
	duration = talent_settings.dauntless_passive_melee_hits_increase_attack_speed_and_power.duration,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.attack_speed] = talent_settings.dauntless_passive_melee_hits_increase_attack_speed_and_power.attack_speed,
	},
	conditional_stat_buffs = {
		[stat_buffs.power_level_modifier] = talent_settings.dauntless_passive_melee_hits_increase_attack_speed_and_power.power_level_modifier / talent_settings.dauntless_passive_melee_hits_increase_attack_speed_and_power.max_stacks,
	},
	conditional_stat_buffs_func = function (template_data, template_context)
		local num_stacks = template_context.stack_count

		return num_stacks >= template_context.template.max_stacks
	end,
	related_talents = {
		"dauntless_passive_melee_hits_increase_attack_speed_and_power",
	},
}
templates.dauntless_passive_melee_hits_increase_damage_based_on_clip = {
	class_name = "server_only_proc_buff",
	force_predicted_proc = true,
	predicted = false,
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local unit_data_extension = ScriptUnit.extension(unit, "unit_data_system")

		template_data.inventory_slot_secondary_component = unit_data_extension:write_component("slot_secondary")
		template_data.max_stacks_at_full_clip = talent_settings.dauntless_passive_melee_hits_increase_damage_based_on_clip.max_stacks
		template_data.current_lerped_max_stacks = talent_settings.dauntless_passive_melee_hits_increase_damage_based_on_clip.max_stacks
	end,
	proc_events = {
		[proc_events.on_hit] = 1,
	},
	check_proc_func = function (params, template_data, template_context, t)
		local is_melee_hit = CheckProcFunctions.on_melee_hit(params, template_data, template_context, t)

		if is_melee_hit and template_data.current_lerped_max_stacks > 0 then
			local current_stacks = template_context.buff_extension:current_stacks("dauntless_passive_melee_hits_increase_damage_based_on_clip_stack")

			template_data.current_stacks = current_stacks

			local can_add_more_stacks_or_refresh = current_stacks <= template_data.current_lerped_max_stacks

			return can_add_more_stacks_or_refresh
		end

		return false
	end,
	proc_func = function (params, template_data, template_context, t)
		local current_stacks = template_data.current_stacks
		local is_at_max_stacks = current_stacks == template_data.current_lerped_max_stacks

		if is_at_max_stacks then
			template_context.buff_extension:refresh_duration_of_stacking_buff("dauntless_passive_melee_hits_increase_damage_based_on_clip_stack", t)
		else
			template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_melee_hits_increase_damage_based_on_clip_stack", t)
		end
	end,
	update_func = function (template_data, template_context, dt, t)
		local inventory_slot_secondary_component = template_data.inventory_slot_secondary_component
		local ammo_in_clip = Ammo.current_ammo_in_clips(inventory_slot_secondary_component)
		local max_ammo_in_clip = Ammo.max_ammo_in_clips(inventory_slot_secondary_component)
		local ammo_in_clip_percentage = math.clamp01(ammo_in_clip / max_ammo_in_clip)
		local stacks_lerped_value = math.lerp(0, template_data.max_stacks_at_full_clip, ammo_in_clip_percentage)

		template_data.current_lerped_max_stacks = math.floor(stacks_lerped_value + EPSILON)
	end,
}
templates.dauntless_passive_melee_hits_increase_damage_based_on_clip_stack = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_offensive_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	refresh_duration_on_remove_stack = true,
	refresh_duration_on_stack = true,
	max_stacks = talent_settings.dauntless_passive_melee_hits_increase_damage_based_on_clip.max_stacks,
	max_stacks_cap = talent_settings.dauntless_passive_melee_hits_increase_damage_based_on_clip.max_stacks,
	duration = talent_settings.dauntless_passive_melee_hits_increase_damage_based_on_clip.duration,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.damage] = talent_settings.dauntless_passive_melee_hits_increase_damage_based_on_clip.damage_per_stack,
	},
	related_talents = {
		"dauntless_passive_melee_hits_increase_damage_based_on_clip",
	},
}
templates.dauntless_passive_melee_kills_increase_ability_resource_restored = {
	class_name = "server_only_proc_buff",
	force_predicted_proc = true,
	predicted = false,
	proc_events = {
		[proc_events.on_kill] = 1,
	},
	check_proc_func = CheckProcFunctions.on_melee_kill,
	proc_func = function (params, template_data, template_context, t)
		template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_melee_kills_increase_ability_resource_restored_stack", t)
	end,
}
templates.dauntless_passive_melee_kills_increase_ability_resource_restored_stack = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_melee_kills_increase_ability_resource_restored",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = true,
	refresh_duration_on_stack = true,
	max_stacks = talent_settings.dauntless_passive_melee_kills_increase_ability_resource_restored.max_stacks,
	max_stacks_cap = talent_settings.dauntless_passive_melee_kills_increase_ability_resource_restored.max_stacks,
	duration = talent_settings.dauntless_passive_melee_kills_increase_ability_resource_restored.duration,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.combat_ability_resource_regen_modifier] = talent_settings.dauntless_passive_melee_kills_increase_ability_resource_restored.combat_ability_resource_restored_modifier_per_stack,
	},
	related_talents = {
		"dauntless_passive_melee_kills_increase_ability_resource_restored",
	},
}
templates.dauntless_passive_ranged_specials_and_elite_kills_give_tdr = {
	class_name = "server_only_proc_buff",
	predicted = false,
	proc_events = {
		[proc_events.on_kill] = 1,
	},
	check_proc_func = CheckProcFunctions.on_elite_or_special_ranged_kill,
	proc_func = function (params, template_data, template_context, t)
		template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_ranged_specials_and_elite_kills_give_tdr_stack", t)
	end,
}
templates.dauntless_passive_ranged_specials_and_elite_kills_give_tdr_stack = {
	class_name = "stepped_stat_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_ranged_specials_and_elite_kills_give_tdr",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	max_stacks = talent_settings.dauntless_passive_ranged_specials_and_elite_kills_give_tdr.max_stacks,
	max_stacks_cap = talent_settings.dauntless_passive_ranged_specials_and_elite_kills_give_tdr.max_stacks,
	hud_priority = HUD_PRIORITIES.talents,
	start_func = function (template_data, template_context)
		local unit_data_extension = ScriptUnit.has_extension(template_context.unit, "unit_data_system")

		template_data.character_state_component = unit_data_extension and unit_data_extension:read_component("character_state")
		template_data.disabled_character_state_component = unit_data_extension and unit_data_extension:read_component("disabled_character_state")
	end,
	stepped_stat_buffs = {},
	update_func = function (template_data, template_context, dt, t)
		local character_state_component = template_data.character_state_component
		local disabled_character_state_component = template_data.disabled_character_state_component

		if not character_state_component or not disabled_character_state_component or PlayerUnitStatus.requires_help(character_state_component) then
			template_context.buff:force_finish()
		end
	end,
	related_talents = {
		"dauntless_passive_ranged_specials_and_elite_kills_give_tdr",
	},
}

for i = 1, talent_settings.dauntless_passive_ranged_specials_and_elite_kills_give_tdr.max_stacks do
	table.insert(templates.dauntless_passive_ranged_specials_and_elite_kills_give_tdr_stack.stepped_stat_buffs, {
		[stat_buffs.toughness_damage_taken_multiplier] = 1 - math.min(talent_settings.dauntless_passive_ranged_specials_and_elite_kills_give_tdr.toughness_damage_taken_multiplier_per_stack * i, 1),
	})
end

templates.dauntless_passive_spread_decrease = {
	class_name = "buff",
	predicted = false,
	start_func = function (template_data, template_context)
		template_data.toughness_extension = ScriptUnit.extension(template_context.unit, "toughness_system")
	end,
	stat_buffs = {
		[stat_buffs.spread_modifier] = -0.2,
	},
}
templates.dauntless_passive_aoe_suppression_on_ability_usage = {
	class_name = "server_only_proc_buff",
	predicted = false,
	proc_events = {
		[proc_events.on_ability_used] = 1,
	},
	proc_func = function (params, template_data, template_context, t)
		if not template_context.is_server then
			return
		end

		local player_unit = template_context.unit
		local from_position = POSITION_LOOKUP[player_unit]
		local relation = "enemy"
		local suppression_settings = talent_settings.dauntless_passive_aoe_suppression_on_ability_usage.suppression

		Suppression.apply_area_minion_suppression(player_unit, suppression_settings, from_position, relation)
	end,
}
templates.dauntless_passive_toughness_on_block_while_low_toughness = {
	class_name = "server_only_proc_buff",
	predicted = false,
	start_func = function (template_data, template_context)
		template_data.toughness_extension = ScriptUnit.extension(template_context.unit, "toughness_system")
	end,
	proc_events = {
		[proc_events.on_block] = 1,
	},
	check_proc_func = function (params, template_data, template_context, t)
		local current_toughness_percent = template_data.toughness_extension:current_toughness_percent()

		return current_toughness_percent <= talent_settings.dauntless_passive_toughness_on_block_while_low_toughness.toughness_percent_required
	end,
	proc_func = function (params, template_data, template_context, t)
		local toughness_to_regen = talent_settings.dauntless_passive_toughness_on_block_while_low_toughness.toughness_percent

		Toughness.replenish_percentage(template_context.unit, toughness_to_regen, false, "dauntless_talent")
	end,
}
templates.dauntless_passive_increased_ranged_crit_chance = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.ranged_critical_strike_chance] = talent_settings.dauntless_passive_increased_ranged_crit_chance.ranged_critical_strike_chance,
	},
}
templates.dauntless_passive_aoe_suppression_on_ability_resource_consumption = {
	class_name = "server_only_proc_buff",
	predicted = false,
	target_resource_consumption = talent_settings.dauntless_passive_aoe_suppression_on_ability_resource_consumption.target_resource_consumption,
	proc_events = {
		[proc_events.on_combat_ability_resource_consumed] = 1,
	},
	check_proc_func = function (params, template_data, template_context, t)
		return params.actual_resource_consumed >= template_context.template.target_resource_consumption
	end,
	proc_func = function (params, template_data, template_context, t)
		if not template_context.is_server then
			return
		end

		local player_unit = template_context.unit
		local from_position = POSITION_LOOKUP[player_unit]
		local relation = "enemy"
		local suppression_settings = talent_settings.dauntless_passive_aoe_suppression_on_ability_resource_consumption.suppression

		Suppression.apply_area_minion_suppression(player_unit, suppression_settings, from_position, relation)
	end,
}
templates.dauntless_passive_melee_kills_reload_ammo = {
	class_name = "server_only_proc_buff",
	force_predicted_proc = true,
	predicted = false,
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local unit_data_extension = ScriptUnit.extension(unit, "unit_data_system")

		template_data.inventory_slot_secondary_component = unit_data_extension:write_component("slot_secondary")
		template_data.visual_loadout_extension = ScriptUnit.extension(unit, "visual_loadout_system")
	end,
	proc_events = {
		[proc_events.on_kill] = 1,
	},
	check_proc_func = CheckProcFunctions.on_melee_kill,
	proc_func = function (params, template_data, template_context, t)
		local ammo_replenish_percent = talent_settings.dauntless_passive_melee_kills_reload_ammo.ammo_replenish_percent
		local inventory_slot_secondary_component = template_data.inventory_slot_secondary_component
		local max_ammo_in_clip = Ammo.max_ammo_in_clips(inventory_slot_secondary_component)
		local missing_ammo_in_clip = Ammo.missing_ammo_in_clips(inventory_slot_secondary_component)
		local amount = math.clamp(math.ceil(max_ammo_in_clip * ammo_replenish_percent), 0, missing_ammo_in_clip)

		Ammo.transfer_from_reserve_to_clip(inventory_slot_secondary_component, amount)

		local weapon_template = template_data.visual_loadout_extension:weapon_template_from_slot("slot_secondary")
		local reload_template = weapon_template.reload_template

		if reload_template then
			ReloadStates.reset(reload_template, inventory_slot_secondary_component)
		end
	end,
}
templates.dauntless_passive_allies_get_toughness_replenishment_and_corruption_resistance_coherency = {
	class_name = "stepped_stat_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_allies_get_toughness_replenishment_and_corruption_resistance",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	max_stacks = 4,
	max_stacks_cap = 4,
	predicted = false,
	hud_priority = HUD_PRIORITIES.talents,
	stepped_stat_buffs = {},
	related_talents = {
		"dauntless_passive_allies_get_toughness_replenishment_and_corruption_resistance",
	},
}

for i = 1, templates.dauntless_passive_allies_get_toughness_replenishment_and_corruption_resistance_coherency.max_stacks do
	table.insert(templates.dauntless_passive_allies_get_toughness_replenishment_and_corruption_resistance_coherency.stepped_stat_buffs, {
		[stat_buffs.toughness_replenish_modifier] = talent_settings.dauntless_passive_allies_get_toughness_replenishment_and_corruption_resistance.toughness_replenish_modifier,
		[stat_buffs.corruption_taken_multiplier] = 1 - talent_settings.dauntless_passive_allies_get_toughness_replenishment_and_corruption_resistance.corruption_taken_multiplier * i,
	})
end

templates.dauntless_passive_strength_on_critical_hit = {
	class_name = "server_only_proc_buff",
	force_predicted_proc = true,
	predicted = false,
	proc_events = {
		[proc_events.on_hit] = 1,
	},
	check_proc_func = CheckProcFunctions.on_crit,
	proc_func = function (params, template_data, template_context, t)
		template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_strength_on_critical_hit_buff", t)
	end,
}
templates.dauntless_passive_strength_on_critical_hit_buff = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_offensive_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	refresh_duration_on_stack = true,
	max_stacks = talent_settings.dauntless_passive_strength_on_critical_hit.max_stacks,
	max_stacks_cap = talent_settings.dauntless_passive_strength_on_critical_hit.max_stacks,
	duration = talent_settings.dauntless_passive_strength_on_critical_hit.duration,
	hud_priority = HUD_PRIORITIES.keystones,
	stat_buffs = {
		[stat_buffs.power_level_modifier] = talent_settings.dauntless_passive_strength_on_critical_hit.power_level_modifier,
	},
	related_talents = {
		"dauntless_passive_strength_on_critical_hit",
	},
}
templates.dauntless_passive_ammo_gives_ranged_damage = {
	class_name = "stepped_stat_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_utility_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	stack_offset = -1,
	hud_priority = HUD_PRIORITIES.talents,
	stepped_stat_buffs = {},
	min_max_step_func = function (template_data, template_context)
		return 0, talent_settings.dauntless_passive_ammo_gives_ranged_damage.max_stacks
	end,
	bonus_step_func = function (template_data, template_context)
		return template_data.num_stacks
	end,
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local unit_data_extension = ScriptUnit.extension(unit, "unit_data_system")

		template_data.slot_component = unit_data_extension:read_component("slot_secondary")
		template_data.num_stacks = 0
	end,
	update_func = function (template_data, template_context, dt, t)
		local slot_component = template_data.slot_component
		local clip = Ammo.current_ammo_in_clips(slot_component)
		local reserve = Ammo.current_ammo_in_reserve(slot_component)
		local total = clip + reserve
		local settings = talent_settings.dauntless_passive_ammo_gives_ranged_damage

		template_data.num_stacks = math.clamp(math.floor(total / settings.ammo_per_stack), 0, settings.max_stacks)
	end,
	check_active_func = function (template_data, template_context)
		return template_data.num_stacks > 0
	end,
	visual_stack_count = function (template_data, template_context)
		return template_data.num_stacks
	end,
}

for i = 1, talent_settings.dauntless_passive_ammo_gives_ranged_damage.max_stacks do
	table.insert(templates.dauntless_passive_ammo_gives_ranged_damage.stepped_stat_buffs, {
		[stat_buffs.ranged_damage] = talent_settings.dauntless_passive_ammo_gives_ranged_damage.ranged_damage_per_stack * i,
	})
end

templates.dauntless_passive_elite_and_special_ranged_kills_increase_ability_resource_restored = {
	class_name = "server_only_proc_buff",
	force_predicted_proc = true,
	predicted = false,
	proc_events = {
		[proc_events.on_kill] = 1,
	},
	check_proc_func = CheckProcFunctions.on_elite_or_special_ranged_kill,
	proc_func = function (params, template_data, template_context, t)
		template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_elite_and_special_ranged_kills_increase_ability_resource_restored_stack", t)
	end,
}
templates.dauntless_passive_elite_and_special_ranged_kills_increase_ability_resource_restored_stack = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_elite_and_special_ranged_kills_increase_ability_resource_restored",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = true,
	refresh_duration_on_stack = true,
	max_stacks = talent_settings.dauntless_passive_elite_and_special_ranged_kills_increase_ability_resource_restored.max_stacks,
	max_stacks_cap = talent_settings.dauntless_passive_elite_and_special_ranged_kills_increase_ability_resource_restored.max_stacks,
	duration = talent_settings.dauntless_passive_elite_and_special_ranged_kills_increase_ability_resource_restored.duration,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.combat_ability_resource_regen_modifier] = talent_settings.dauntless_passive_elite_and_special_ranged_kills_increase_ability_resource_restored.combat_ability_resource_restored_modifier,
	},
	related_talents = {
		"dauntless_passive_elite_and_special_ranged_kills_increase_ability_resource_restored",
	},
}
templates.dauntless_passive_heavy_attacks_increases_heavy_attacks_damage = {
	class_name = "server_only_proc_buff",
	force_predicted_proc = true,
	predicted = false,
	proc_events = {
		[proc_events.on_hit] = 1,
	},
	check_proc_func = CheckProcFunctions.on_heavy_hit,
	proc_func = function (params, template_data, template_context, t)
		template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_heavy_attacks_increases_heavy_attacks_damage_stack", t)
	end,
}
templates.dauntless_passive_heavy_attacks_increases_heavy_attacks_damage_stack = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_heavy_attacks_increases_heavy_attacks_damage",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	refresh_duration_on_stack = true,
	max_stacks = talent_settings.dauntless_passive_heavy_attacks_increases_heavy_attacks_damage.max_stacks,
	max_stacks_cap = talent_settings.dauntless_passive_heavy_attacks_increases_heavy_attacks_damage.max_stacks,
	duration = talent_settings.dauntless_passive_heavy_attacks_increases_heavy_attacks_damage.duration,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.melee_heavy_power_level_modifier] = talent_settings.dauntless_passive_heavy_attacks_increases_heavy_attacks_damage.melee_heavy_damage,
	},
	related_talents = {
		"dauntless_passive_heavy_attacks_increases_heavy_attacks_damage",
	},
}
templates.dauntless_passive_damage_reduction_on_hit = {
	class_name = "server_only_proc_buff",
	force_predicted_proc = true,
	predicted = false,
	proc_events = {
		[proc_events.on_hit] = 1,
	},
	check_proc_func = CheckProcFunctions.any(CheckProcFunctions.on_melee_hit, CheckProcFunctions.on_ranged_hit),
	proc_func = function (params, template_data, template_context, t)
		template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_damage_reduction_on_hit_stack", t)
	end,
}
templates.dauntless_passive_damage_reduction_on_hit_stack = {
	class_name = "stepped_stat_buff",
	predicted = false,
	refresh_duration_on_stack = true,
	max_stacks = talent_settings.dauntless_passive_damage_reduction_on_hit.max_stacks,
	max_stacks_cap = talent_settings.dauntless_passive_damage_reduction_on_hit.max_stacks,
	duration = talent_settings.dauntless_passive_damage_reduction_on_hit.duration,
	stepped_stat_buffs = {},
	conditional_stat_buffs = {
		[stat_buffs.critical_strike_chance] = talent_settings.dauntless_passive_damage_reduction_on_hit.max_stacks_critical_strike_chance,
	},
	conditional_stat_buffs_func = function (template_data, template_context)
		return template_context.stack_count >= template_context.template.max_stacks
	end,
	stat_buff_multipliers = {
		[stat_buffs.critical_strike_chance] = function (template_data, template_context)
			return 1 / math.max(template_context.stack_count, 1)
		end,
	},
}

for i = 1, talent_settings.dauntless_passive_damage_reduction_on_hit.max_stacks do
	table.insert(templates.dauntless_passive_damage_reduction_on_hit_stack.stepped_stat_buffs, {
		[stat_buffs.damage_taken_multiplier] = 1 - math.min(talent_settings.dauntless_passive_damage_reduction_on_hit.damage_taken_multiplier * i, 1),
	})
end

templates.dauntless_passive_double_tag_co_strikes_minion_tag = {
	class_name = "server_only_proc_buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	proc_events = {
		[proc_events.on_minion_damage_taken] = 1,
	},
	check_proc_func = function (params, template_data, template_context, t)
		local is_melee_or_ranged_hit = CheckProcFunctions.on_melee_hit(params, template_data, template_context, t) or CheckProcFunctions.on_ranged_hit(params, template_data, template_context, t)

		if not is_melee_or_ranged_hit then
			return false
		end

		local attacking_unit = params.attacking_unit
		local attacking_unit_data_extension = ScriptUnit.has_extension(attacking_unit, "unit_data_system")
		local breed = attacking_unit_data_extension and attacking_unit_data_extension:breed()

		if not breed then
			return false
		elseif not Breed.is_player(breed) then
			return false
		elseif not HEALTH_ALIVE[attacking_unit] then
			return false
		end

		return true
	end,
	proc_func = function (params, template_data, template_context, t)
		local player_unit = params.attacking_unit
		local player_unit_buff_extension = ScriptUnit.has_extension(player_unit, "buff_system")

		if player_unit_buff_extension then
			player_unit_buff_extension:add_internally_controlled_buff("dauntless_passive_double_tag_co_strikes_stack", t)
		end
	end,
}
templates.dauntless_passive_double_tag_co_strikes_stack = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_offensive_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	refresh_duration_on_stack = true,
	max_stacks = talent_settings.dauntless_passive_double_tag_co_strikes.max_stacks,
	max_stacks_cap = talent_settings.dauntless_passive_double_tag_co_strikes.max_stacks,
	duration = talent_settings.dauntless_passive_double_tag_co_strikes.duration,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.damage] = talent_settings.dauntless_passive_double_tag_co_strikes.damage_per_stack,
	},
	related_talents = {
		"dauntless_passive_double_tag_co_strikes",
	},
}
templates.dauntless_passive_double_tag_oath_minion_tag = {
	class_name = "server_only_proc_buff",
	predicted = false,
	duration = talent_settings.dauntless_passive_double_tag_oath.oath_duration,
	proc_events = {
		[proc_events.on_death] = 1,
	},
	proc_func = function (params, template_data, template_context, t)
		local player_unit = template_context.owner_unit
		local player_unit_buff_extension = player_unit and ScriptUnit.has_extension(player_unit, "buff_system") or nil

		if player_unit_buff_extension then
			player_unit_buff_extension:add_internally_controlled_buff("dauntless_passive_double_tag_oath_stack", t)
		end
	end,
}
templates.dauntless_passive_double_tag_oath_stack = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_utility_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = true,
	refresh_duration_on_stack = true,
	duration = talent_settings.dauntless_passive_double_tag_oath.oath_duration,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.combat_ability_resource_regen_modifier] = talent_settings.dauntless_passive_double_tag_oath.combat_ability_resource_regen_modifier,
	},
	related_talents = {
		"dauntless_passive_double_tag_oath",
	},
}
templates.dauntless_passive_double_tag_taunt_stack = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_dr_on_elite_specialist_kill",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.damage_taken_vs_taunted] = talent_settings.dauntless_passive_double_tag_taunt.damage_taken_vs_taunted,
	},
	related_talents = {
		"dauntless_passive_double_tag_taunt",
	},
}
templates.dauntless_passive_increased_move_speed_while_reloading = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_utility_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	hud_priority = HUD_PRIORITIES.talents,
	conditional_stat_buffs = {
		[stat_buffs.movement_speed] = 0.1,
	},
	conditional_stat_buffs_func = ConditionalFunctions.is_reloading,
	check_active_func = ConditionalFunctions.is_reloading,
}
templates.dauntless_passive_spent_stamina_replenish_toughness = {
	class_name = "buff",
	predicted = false,
	stamina_to_spend = talent_settings.dauntless_passive_spent_stamina_replenish_toughness.stamina,
	start_func = function (template_data, template_context)
		template_data.stamina_to_spend = template_context.template.stamina_to_spend

		local unit = template_context.unit
		local unit_data_extension = ScriptUnit.extension(unit, "unit_data_system")
		local stamina_component = unit_data_extension:read_component("stamina")

		template_data.stamina_component = stamina_component

		local archetype = unit_data_extension:archetype()
		local base_stamina_template = archetype.stamina

		template_data.base_stamina_template = base_stamina_template

		local current_stamina, max_stamina = Stamina.current_and_max_value(unit, stamina_component, base_stamina_template)

		template_data.spent_stamina = 0
		template_data.last_stamina = current_stamina
		template_data.max_stamina = max_stamina
	end,
	update_func = function (template_data, template_context, dt, t)
		local unit = template_context.unit
		local current_stamina, max_stamina = Stamina.current_and_max_value(unit, template_data.stamina_component, template_data.base_stamina_template)
		local max_dif = template_data.max_stamina - max_stamina
		local dif = template_data.last_stamina - current_stamina

		if max_dif ~= 0 then
			template_data.max_stamina = max_stamina
		elseif dif > 0 then
			template_data.spent_stamina = template_data.spent_stamina + dif
		end

		if template_data.spent_stamina >= template_data.stamina_to_spend then
			template_data.spent_stamina = template_data.spent_stamina - template_data.stamina_to_spend

			template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_spent_stamina_replenish_toughness_buff", t)
		end

		template_data.last_stamina = current_stamina
	end,
}
templates.dauntless_passive_spent_stamina_replenish_toughness_buff = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_spent_stamina_replenish_toughness",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	hud_priority = HUD_PRIORITIES.talents,
	duration = talent_settings.dauntless_passive_spent_stamina_replenish_toughness.duration,
	toughness = talent_settings.dauntless_passive_spent_stamina_replenish_toughness.toughness,
	start_func = function (template_data, template_context)
		template_data.toughness = template_context.template.toughness
		template_data.duration = template_context.template.duration
	end,
	update_func = function (template_data, template_context, dt)
		local percent_toughness = template_data.toughness * dt / template_data.duration

		Toughness.replenish_percentage(template_context.unit, percent_toughness, false, "dauntless_talent")
	end,
	related_talents = {
		"dauntless_passive_spent_stamina_replenish_toughness",
	},
}
templates.dauntless_passive_toughness_share = {
	class_name = "interval_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_toughness_share",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	hud_priority = HUD_PRIORITIES.talents,
	interval = talent_settings.dauntless_passive_toughness_share.interval,
	toughness = talent_settings.dauntless_passive_toughness_share.toughness,
	ally_share = talent_settings.dauntless_passive_toughness_share.ally_share,
	start_func = function (template_data, template_context)
		template_data.units_in_coherency = {}
		template_data.num_units_in_coherency = 0
		template_data.toughness = template_context.template.toughness
		template_data.ally_share = template_context.template.ally_share

		local unit = template_context.unit

		template_data.coherency_extension = ScriptUnit.extension(unit, "coherency_system")
	end,
	update_func = function (template_data, template_context, template)
		template_data.units_in_coherency = template_data.coherency_extension:in_coherence_units()
		template_data.num_units_in_coherency = math.max(template_data.coherency_extension:num_units_in_coherency() - 1, 0)
	end,
	interval_func = function (template_data, template_context, template)
		if not template_context.is_server or template_data.num_units_in_coherency <= 0 then
			return
		end

		local player_unit = template_context.unit
		local percent_toughness = template_data.toughness * template_data.num_units_in_coherency

		Toughness.replenish_percentage(template_context.unit, percent_toughness, false, "dauntless_talent")

		local ally_percent_toughness = percent_toughness * template_data.ally_share

		for coherency_unit in pairs(template_data.units_in_coherency) do
			if HEALTH_ALIVE[coherency_unit] and coherency_unit ~= player_unit then
				local unit_data_extension = ScriptUnit.has_extension(coherency_unit, "unit_data_system")
				local is_companion_unit = unit_data_extension and unit_data_extension:is_companion()

				if not is_companion_unit then
					Toughness.replenish_percentage(coherency_unit, ally_percent_toughness, false, "dauntless_talent")
				end
			end
		end
	end,
	visual_stack_count = function (template_data, template_context)
		return template_data.num_units_in_coherency
	end,
	related_talents = {
		"dauntless_passive_toughness_share",
	},
}
templates.dauntless_passive_cleave_ranged_reload = {
	class_name = "server_only_proc_buff",
	predicted = false,
	buff_data = {
		required_num_hits = talent_settings.dauntless_passive_cleave_ranged_reload.required_num_hits,
	},
	stat_buffs = {
		[stat_buffs.ranged_max_hit_mass_attack_modifier] = talent_settings.dauntless_passive_cleave_ranged_reload.ranged_max_hit_mass_attack_modifier,
	},
	start_func = function (template_data, template_context)
		template_data.num_hits = 0
		template_data.count_active = false
	end,
	proc_events = {
		[proc_events.on_shoot_start] = 1,
		[proc_events.on_hit] = 1,
		[proc_events.on_shoot_finish] = 1,
	},
	specific_check_proc_funcs = {
		[proc_events.on_hit] = function (params, template_data, template_context)
			local is_ranged_attack = CheckProcFunctions.on_ranged_hit(params, template_data, template_context)

			return template_data.count_active and is_ranged_attack
		end,
	},
	proc_func = function (params, template_data, template_context, t)
		template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_cleave_ranged_reload_stack", t)
	end,
	specific_proc_func = {
		[buff_proc_events.on_shoot_start] = function (params, template_data, template_context)
			template_data.num_hits = 0
			template_data.count_active = true
		end,
		[buff_proc_events.on_hit] = function (params, template_data, template_context, t)
			template_data.num_hits = template_data.num_hits + 1

			if template_data.num_hits == template_context.template.buff_data.required_num_hits then
				template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_cleave_ranged_reload_stack", t)

				template_data.count_active = false
			end
		end,
		[buff_proc_events.on_shoot_finish] = function (params, template_data, template_context)
			template_data.num_hits = 0
			template_data.count_active = false
		end,
	},
}
templates.dauntless_passive_cleave_ranged_reload_stack = {
	always_show_in_hud = true,
	class_name = "server_only_proc_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_cleave_ranged_reload",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	max_stacks = talent_settings.dauntless_passive_cleave_ranged_reload.max_stacks,
	max_stacks_cap = talent_settings.dauntless_passive_cleave_ranged_reload.max_stacks,
	hud_priority = HUD_PRIORITIES.talents,
	proc_events = {
		[proc_events.on_reload] = 1,
	},
	stat_buffs = {
		[stat_buffs.reload_speed] = talent_settings.dauntless_passive_cleave_ranged_reload.reload_speed_per_stack,
	},
	start_func = function (template_data, template_context)
		local unit = template_context.unit

		template_data.visual_loadout_extension = ScriptUnit.extension(unit, "visual_loadout_system")

		local unit_data_extension = ScriptUnit.extension(template_context.unit, "unit_data_system")

		template_data.weapon_action_component = unit_data_extension:read_component("weapon_action")
		template_data.inventory_component = unit_data_extension:read_component("inventory")
	end,
	proc_func = function (params, template_data, template_context, t)
		template_data.done = true
	end,
	conditional_exit_func = function (template_data, template_context)
		local inventory_component = template_data.inventory_component
		local visual_loadout_extension = template_data.visual_loadout_extension
		local wielded_slot_id = inventory_component.wielded_slot
		local weapon_template = visual_loadout_extension:weapon_template_from_slot(wielded_slot_id)
		local _, current_action = Action.current_action(template_data.weapon_action_component, weapon_template)
		local action_kind = current_action and current_action.kind
		local is_reloading = action_kind and (action_kind == "reload_shotgun" or action_kind == "reload_state" or action_kind == "ranged_load_special")

		return template_data.done and not is_reloading
	end,
	related_talents = {
		"dauntless_passive_cleave_ranged_reload",
	},
}
templates.dauntless_passive_stamina_on_melee_kill = {
	class_name = "server_only_proc_buff",
	force_predicted_proc = true,
	predicted = false,
	start_func = function (template_data, template_context)
		template_data.triggered = true
	end,
	proc_events = {
		[proc_events.on_sweep_start] = 1,
		[proc_events.on_kill] = 1,
	},
	specific_check_proc_funcs = {
		[proc_events.on_kill] = function (params, template_data, template_context, t)
			local melee_kill = CheckProcFunctions.on_melee_kill(params, template_data, template_context, t)

			return not template_data.triggered and melee_kill
		end,
	},
	specific_proc_func = {
		[buff_proc_events.on_sweep_start] = function (params, template_data, template_context)
			template_data.triggered = false
		end,
		[buff_proc_events.on_kill] = function (params, template_data, template_context)
			template_data.triggered = true

			Stamina.add_stamina_percent(template_context.unit, talent_settings.dauntless_passive_stamina_on_melee_kill.stamina_replenished_percent)
		end,
	},
}
templates.dauntless_passive_dr_on_elite_specialist_kill = {
	class_name = "proc_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_defensive_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	active_duration = talent_settings.dauntless_passive_dr_on_elite_specialist_kill.duration,
	hud_priority = HUD_PRIORITIES.talents,
	proc_events = {
		[proc_events.on_kill] = 1,
	},
	check_proc_func = CheckProcFunctions.on_elite_or_special_kill,
	proc_stat_buffs = {
		[stat_buffs.damage_taken_multiplier] = talent_settings.dauntless_passive_dr_on_elite_specialist_kill.damage_taken_multiplier,
	},
}
templates.dauntless_passive_weapon_handling_improvements = {
	class_name = "buff",
	predicted = false,
	start_func = function (template_data, template_context)
		local player_unit = template_context.unit
		local unit_data_extension = ScriptUnit.extension(player_unit, "unit_data_system")

		template_data.inventory_component = unit_data_extension:read_component("inventory")
	end,
	conditional_stat_buffs = {
		[stat_buffs.reload_decrease_movement_reduction] = talent_settings.dauntless_passive_weapon_handling_improvements.movement_speed_penalty_reduction,
		[stat_buffs.alternate_fire_movement_speed_reduction_modifier] = talent_settings.dauntless_passive_weapon_handling_improvements.movement_speed_penalty_reduction,
		[stat_buffs.weapon_action_movespeed_reduction_multiplier] = talent_settings.dauntless_passive_weapon_handling_improvements.movement_speed_penalty_reduction,
	},
	conditional_stat_buffs_func = function (template_data, template_context)
		local wielded_slot = template_data.inventory_component.wielded_slot
		local is_wielding_secondary = wielded_slot == "slot_secondary"

		return is_wielding_secondary
	end,
}
templates.dauntless_passive_weapon_handling_improvements_braced = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_defensive_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	hud_priority = HUD_PRIORITIES.talents,
	start_func = function (template_data, template_context)
		local player_unit = template_context.unit
		local unit_data_extension = ScriptUnit.extension(player_unit, "unit_data_system")

		template_data.alternate_fire_component = unit_data_extension:read_component("alternate_fire")
		template_data.inventory_component = unit_data_extension:read_component("inventory")
	end,
	conditional_stat_buffs = {
		[stat_buffs.recoil_modifier] = -talent_settings.dauntless_passive_weapon_handling_improvements.recoil_reduction,
		[stat_buffs.sway_modifier] = talent_settings.dauntless_passive_weapon_handling_improvements.sway_reduction,
	},
	conditional_stat_buffs_func = function (template_data, template_context)
		local wielded_slot = template_data.inventory_component.wielded_slot
		local is_wielding_secondary = wielded_slot == "slot_secondary"
		local alternate_fire_component = template_data.alternate_fire_component
		local is_aiming = alternate_fire_component.is_active

		return is_wielding_secondary and is_aiming
	end,
	related_talents = {
		"dauntless_passive_weapon_handling_improvements",
	},
}
templates.dauntless_passive_ranged_dmg_on_elite_kill = {
	class_name = "proc_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_ranged_dmg_on_elite_kill",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	active_duration = talent_settings.dauntless_passive_ranged_dmg_on_elite_kill.duration,
	hud_priority = HUD_PRIORITIES.talents,
	proc_events = {
		[proc_events.on_kill] = 1,
	},
	check_proc_func = CheckProcFunctions.on_elite_or_special_ranged_kill,
	proc_stat_buffs = {
		[stat_buffs.ranged_damage] = talent_settings.dauntless_passive_ranged_dmg_on_elite_kill.ranged_damage,
	},
}
templates.dauntless_passive_suppression_immune = {
	class_name = "proc_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_suppression_immune",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	active_duration = talent_settings.dauntless_passive_suppression_immune.duration,
	hud_priority = HUD_PRIORITIES.talents,
	keywords = {
		keywords.suppression_immune,
	},
	proc_events = {
		[proc_events.on_damage_taken] = 1,
	},
	check_proc_func = function (params, template_data, template_context, t)
		local is_ranged_hit = CheckProcFunctions.on_ranged_hit(params, template_data, template_context, t)
		local is_owner_player = params.attacked_unit == template_context.unit
		local took_damage = params.damage_amount > 0 or params.toughness_damage_amount > 0

		return is_ranged_hit and is_owner_player and took_damage
	end,
	proc_stat_buffs = {
		[stat_buffs.toughness_damage_taken_multiplier] = talent_settings.dauntless_passive_suppression_immune.toughness_damage_taken_multiplier,
	},
}
templates.dauntless_passive_melee_hits_dmg = {
	class_name = "server_only_proc_buff",
	predicted = false,
	proc_events = {
		[proc_events.on_hit] = 1,
	},
	check_proc_func = CheckProcFunctions.on_melee_hit,
	proc_func = function (params, template_data, template_context, t)
		template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_melee_hits_dmg_stack", t)
	end,
}
templates.dauntless_passive_melee_hits_dmg_stack = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_melee_hits_dmg",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	refresh_duration_on_stack = true,
	max_stacks = talent_settings.dauntless_passive_melee_hits_dmg.max_stacks,
	max_stacks_cap = talent_settings.dauntless_passive_melee_hits_dmg.max_stacks,
	duration = talent_settings.dauntless_passive_melee_hits_dmg.duration,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.melee_damage] = talent_settings.dauntless_passive_melee_hits_dmg.melee_damage_per_stack,
	},
	related_talents = {
		"dauntless_passive_melee_hits_dmg",
	},
}
templates.dauntless_passive_ranged_faith_scaling = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.ranged_damage] = 1,
		[stat_buffs.toughness_damage_taken_multiplier] = 1,
	},
	stat_buff_multipliers = {
		[stat_buffs.ranged_damage] = function (template_data, template_context)
			local lerp_t = template_data.remaining_ability_resource_percentage

			return lerp_t * talent_settings.dauntless_passive_ranged_faith_scaling.max_ranged_damage
		end,
		[stat_buffs.toughness_damage_taken_multiplier] = function (template_data, template_context)
			local lerp_t = 1 - template_data.remaining_ability_resource_percentage

			return 1 - lerp_t * talent_settings.dauntless_passive_ranged_faith_scaling.max_toughness_damage_taken_multiplier
		end,
	},
	start_func = function (template_data, template_context, dt, t)
		template_data.ability_extension = ScriptUnit.extension(template_context.unit, "ability_system")
		template_data.remaining_ability_resource_percentage = 1
	end,
	update_func = function (template_data, template_context, dt, t)
		template_data.remaining_ability_resource_percentage = template_data.ability_extension:remaining_ability_resource_percentage(COMBAT_ABILITY_TYPE)
	end,
}
templates.dauntless_passive_melee_faith_scaling = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.damage] = 1,
		[stat_buffs.damage_taken_multiplier] = 1,
	},
	stat_buff_multipliers = {
		[stat_buffs.damage] = function (template_data, template_context)
			local lerp_t = template_data.remaining_ability_resource_percentage

			return lerp_t * talent_settings.dauntless_passive_melee_faith_scaling.damage
		end,
		[stat_buffs.damage_taken_multiplier] = function (template_data, template_context)
			local lerp_t = 1 - template_data.remaining_ability_resource_percentage

			return 1 - lerp_t * talent_settings.dauntless_passive_melee_faith_scaling.max_damage_taken_multiplier
		end,
	},
	start_func = function (template_data, template_context, dt, t)
		template_data.ability_extension = ScriptUnit.extension(template_context.unit, "ability_system")
		template_data.remaining_ability_resource_percentage = 1
	end,
	update_func = function (template_data, template_context, dt, t)
		template_data.remaining_ability_resource_percentage = template_data.ability_extension:remaining_ability_resource_percentage(COMBAT_ABILITY_TYPE)
	end,
}
templates.dauntless_passive_ally_ranged_on_ability = {
	class_name = "server_only_proc_buff",
	predicted = false,
	start_func = function (template_data, template_context)
		local unit = template_context.unit

		template_data.coherency_extension = ScriptUnit.extension(unit, "coherency_system")
	end,
	proc_events = {
		[proc_events.on_ability_used] = 1,
	},
	proc_func = function (params, template_data, template_context, t)
		local units_in_coherency = template_data.coherency_extension:in_coherence_units()

		for coherency_unit in pairs(units_in_coherency) do
			local coherency_unit_buff_extension = ScriptUnit.has_extension(coherency_unit, "buff_system")
			local unit_data_extension = ScriptUnit.has_extension(coherency_unit, "unit_data_system")
			local is_companion_unit = unit_data_extension and unit_data_extension:is_companion()

			if coherency_unit_buff_extension and not is_companion_unit then
				coherency_unit_buff_extension:add_internally_controlled_buff("dauntless_passive_ally_ranged_on_ability_effect", t)
			end
		end
	end,
}
templates.dauntless_passive_ally_ranged_on_ability_effect = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_ally_ranged_on_ability",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	duration = talent_settings.dauntless_passive_ally_ranged_on_ability.duration,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.movement_speed] = talent_settings.dauntless_passive_ally_ranged_on_ability.movement_speed,
		[stat_buffs.damage] = talent_settings.dauntless_passive_ally_ranged_on_ability.damage,
	},
	related_talents = {
		"dauntless_passive_ally_ranged_on_ability",
	},
}
templates.dauntless_passive_coherency_radius_increase = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.coherency_radius_modifier] = talent_settings.dauntless_passive_coherency_radius_increase.coherency_radius_modifier,
		[stat_buffs.revive_speed_modifier] = talent_settings.dauntless_passive_coherency_radius_increase.revive_speed_modifier,
	},
}
templates.dauntless_passive_stacking_block_cost_reduction = {
	allow_proc_while_cooling_down = true,
	always_show_in_hud = true,
	class_name = "proc_buff",
	hud_always_show_stacks = true,
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_stacking_block_cost_reduction",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	show_at_zero_stacks = true,
	cooldown_duration = talent_settings.dauntless_passive_stacking_block_cost_reduction.refresh_time,
	toughness_replenish_percent_on_block = talent_settings.dauntless_passive_stacking_block_cost_reduction.toughness_replenish_percent_on_block,
	effect_max_stacks = talent_settings.dauntless_passive_stacking_block_cost_reduction.max_stacks,
	hud_priority = HUD_PRIORITIES.talents,
	check_active_func = function (template_data, template_context)
		return template_data.current_stacks >= 1
	end,
	visual_stack_count = function (template_data, tempalte_context)
		return template_data.current_stacks
	end,
	proc_events = {
		[proc_events.on_block] = 1,
	},
	proc_func = function (params, template_data, template_context, t)
		if #template_data.effect_stacks_buff_index >= 1 then
			local buff_stack_index_to_remove = template_data.effect_stacks_buff_index[#template_data.effect_stacks_buff_index]

			template_context.buff_extension:remove_externally_controlled_buff(buff_stack_index_to_remove)

			template_data.effect_stacks_buff_index[#template_data.effect_stacks_buff_index] = nil
		end

		Toughness.replenish_percentage(template_context.unit, template_context.template.toughness_replenish_percent_on_block, false, "dauntless_talent")

		template_data.refresh_stacks_t = t + template_context.template.cooldown_duration
	end,
	start_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		template_data.max_effect_stacks = talent_settings.dauntless_passive_stacking_block_cost_reduction.max_stacks
		template_data.current_stacks = 0

		local fixed_t = FixedFrame.get_latest_fixed_time()
		local _, base_buff_index, _ = template_context.buff_extension:add_externally_controlled_buff("dauntless_passive_stacking_block_cost_reduction_effect", fixed_t)

		template_data.effect_stack_base_buff_index = base_buff_index
		template_data.effect_stacks_buff_index = Script.new_array(template_data.max_effect_stacks)

		for i = 1, template_data.max_effect_stacks do
			local _, stack_buff_index, _ = template_context.buff_extension:add_externally_controlled_buff("dauntless_passive_stacking_block_cost_reduction_effect", fixed_t)

			table.insert(template_data.effect_stacks_buff_index, stack_buff_index)
		end

		template_data.refresh_stacks_t = nil
	end,
	update_func = function (template_data, template_context, dt, t)
		if not template_context.is_server then
			template_data.current_stacks = template_context.buff_extension:current_stacks("dauntless_passive_stacking_block_cost_reduction_effect") - 1

			return
		end

		template_data.current_stacks = #template_data.effect_stacks_buff_index

		if template_data.refresh_stacks_t and t >= template_data.refresh_stacks_t then
			local num_missing_stacks = template_data.max_effect_stacks - template_data.current_stacks

			if num_missing_stacks > 0 then
				for i = 1, num_missing_stacks do
					local _, stack_buff_index, _ = template_context.buff_extension:add_externally_controlled_buff("dauntless_passive_stacking_block_cost_reduction_effect", t)

					table.insert(template_data.effect_stacks_buff_index, stack_buff_index)
				end
			end

			template_data.refresh_stacks_t = nil
		end
	end,
	stop_func = function (template_data, template_context, extension_destroyed)
		if not template_context.is_server or extension_destroyed then
			return
		end

		local num_stacks = #template_data.effect_stacks_buff_index

		if num_stacks > 0 then
			for i = num_stacks, -1 do
				local buff_stack_index_to_remove = template_data.effect_stacks_buff_index[i]

				if template_context.buff_extension:has_running_buff_with_index(buff_stack_index_to_remove) then
					template_context.buff_extension:remove_externally_controlled_buff(buff_stack_index_to_remove)
				end
			end
		end

		table.clear(template_data.effect_stacks_buff_index)

		if template_data.effect_buff_index and template_context.buff_extension:has_running_buff_with_index(template_data.effect_buff_index) then
			template_context.buff_extension:remove_externally_controlled_buff(template_data.effect_buff_index)

			template_data.effect_buff_index = nil
		end
	end,
}
templates.dauntless_passive_stacking_block_cost_reduction_effect = {
	class_name = "buff",
	predicted = false,
	stack_offset = -1,
	max_stacks = talent_settings.dauntless_passive_stacking_block_cost_reduction.max_stacks + 1,
	max_stacks_cap = talent_settings.dauntless_passive_stacking_block_cost_reduction.max_stacks + 1,
	stat_buffs = {
		[stat_buffs.block_cost_multiplier] = talent_settings.dauntless_passive_stacking_block_cost_reduction.block_cost_multiplier,
	},
}

local function _give_improved_revives_bonuses(target_unit, golden_health_amount, t)
	local target_health_extension = ScriptUnit.has_extension(target_unit, "health_system")

	if target_health_extension then
		target_health_extension:add_golden_health(golden_health_amount)
	end

	local target_buff_extension = ScriptUnit.has_extension(target_unit, "buff_system")

	if target_buff_extension then
		target_buff_extension:add_internally_controlled_buff("dauntless_passive_improved_revives_effect", t)
	end
end

templates.dauntless_passive_improved_revives = {
	class_name = "server_only_proc_buff",
	predicted = false,
	golden_health_amount = talent_settings.dauntless_passive_improved_revives.golden_health_amount,
	range = talent_settings.dauntless_passive_improved_revives.range,
	start_func = function (template_data, template_context)
		template_data.range_squared = talent_settings.dauntless_passive_improved_revives.range * talent_settings.dauntless_passive_improved_revives.range
	end,
	stat_buffs = {
		[stat_buffs.revive_speed_modifier] = talent_settings.dauntless_passive_improved_revives.revive_speed_modifier,
	},
	proc_events = {
		[proc_events.on_player_assist_done] = 1,
	},
	check_proc_func = function (params, template_data, template_context, t)
		local assist_type = params.assist_type
		local assisted_unit = params.assisted_unit
		local interactor_unit = params.interactor_unit

		return assisted_unit and interactor_unit == template_context.unit and assist_type == "saved"
	end,
	proc_func = function (params, template_data, template_context, t)
		local owner_player_unit = template_context.unit
		local owner_player_position = POSITION_LOOKUP[owner_player_unit]
		local golden_health_amount = template_context.template.golden_health_amount
		local assisted_unit = params.assisted_unit

		if assisted_unit then
			_give_improved_revives_bonuses(assisted_unit, golden_health_amount, t)
		end

		local player_unit_spawn_manager = Managers.state.player_unit_spawn
		local alive_players = player_unit_spawn_manager:alive_players()

		for i = 1, #alive_players do
			local target_player = alive_players[i]
			local target_player_unit = target_player.player_unit

			if HEALTH_ALIVE[target_player_unit] and target_player_unit ~= owner_player_unit then
				local target_player_position = POSITION_LOOKUP[target_player_unit]
				local distance_to_player_squared = Vector3.length_squared(owner_player_position - target_player_position)

				if distance_to_player_squared <= template_data.range_squared then
					local unit_data_extension = ScriptUnit.has_extension(target_player_unit, "unit_data_system")
					local character_state_component = unit_data_extension and unit_data_extension:read_component("character_state")
					local disabled_character_state_component = unit_data_extension and unit_data_extension:read_component("disabled_character_state")

					if character_state_component and disabled_character_state_component and (PlayerUnitStatus.is_knocked_down(character_state_component) or PlayerUnitStatus.is_ledge_hanging(character_state_component) or PlayerUnitStatus.is_netted(disabled_character_state_component)) then
						local assisted_state_input_component = unit_data_extension:write_component("assisted_state_input")

						assisted_state_input_component.force_assist = true

						PlayerAssistNotifications.show_notification(target_player_unit, owner_player_unit, "saved")
						_give_improved_revives_bonuses(target_player_unit, golden_health_amount, t)
					end
				end
			end
		end
	end,
}
templates.dauntless_passive_improved_revives_effect = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_defensive_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	duration = talent_settings.dauntless_passive_improved_revives.unkillable_duration,
	hud_priority = HUD_PRIORITIES.talents,
	keywords = {
		keywords.unkillable,
	},
	related_talents = {
		"dauntless_passive_improved_revives",
	},
}
templates.dauntless_passive_burn_on_push = {
	class_name = "proc_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_utility_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	hud_priority = HUD_PRIORITIES.talents,
	target_buff_data = {
		internal_buff_name = "flamer_assault",
		num_stacks_on_proc = talent_settings.dauntless_passive_burn_on_push.burning_stacks_on_push,
		max_stacks = talent_settings.dauntless_passive_burn_on_push.burning_max_stacks,
	},
	cooldown_duration = talent_settings.dauntless_passive_burn_on_push.cooldown_duration,
	proc_events = {
		[proc_events.on_hit] = 1,
		[proc_events.on_push_finish] = 1,
	},
	specific_check_proc_funcs = {
		[proc_events.on_hit] = function (params, template_data, template_context, t)
			local is_push = params.damage_efficiency and params.damage_efficiency == damage_efficiencies.push
			local is_staggering_hit = CheckProcFunctions.on_staggering_hit(params, template_data, template_context, t)

			if is_staggering_hit and is_push then
				BuffUtils.add_debuff_on_hit_proc(params, template_data, template_context, t)

				template_data.should_go_on_cooldown = true
			end

			return false
		end,
		[proc_events.on_push_finish] = function (params, template_data, template_context, t)
			return template_data.should_go_on_cooldown
		end,
	},
	start_func = BuffUtils.add_debuff_on_hit_start,
	proc_func = function (params, template_data, template_context, t)
		template_data.should_go_on_cooldown = false
	end,
}
templates.dauntless_passive_weakspot_toughness = {
	class_name = "proc_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_weakspot_toughness",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	active_duration = talent_settings.dauntless_passive_weakspot_toughness.active_duration,
	toughness_replenish_percent = talent_settings.dauntless_passive_weakspot_toughness.toughness_replenish_percent,
	hud_priority = HUD_PRIORITIES.talents,
	proc_stat_buffs = {
		[stat_buffs.toughness_damage_taken_multiplier] = talent_settings.dauntless_passive_weakspot_toughness.toughness_damage_taken_multiplier,
	},
	proc_events = {
		[proc_events.on_kill] = 1,
	},
	check_proc_func = CheckProcFunctions.on_weakspot_kill,
	proc_func = function (params, template_data, template_context, t)
		Toughness.replenish_percentage(template_context.unit, template_context.template.toughness_replenish_percent, false, "dauntless_talent")
	end,
}
templates.dauntless_passive_unkillable = {
	class_name = "server_only_proc_buff",
	predicted = false,
	proc_events = {
		[proc_events.on_ally_knocked_down] = 1,
	},
	start_func = function (template_data, template_context)
		local unit = template_context.unit

		template_data.coherency_extension = ScriptUnit.extension(unit, "coherency_system")
	end,
	check_proc_func = function (params, template_data, template_context, t)
		local owner_unit = template_context.unit
		local downed_unit = params.downed_unit
		local units_in_coherency = template_data.coherency_extension:in_coherence_units()
		local owner_player_got_downed = owner_unit == downed_unit
		local downed_player_is_in_coherency = not owner_player_got_downed and not not units_in_coherency[downed_unit]

		return owner_player_got_downed or downed_player_is_in_coherency
	end,
	proc_func = function (params, template_data, template_context, t)
		local owner_unit = template_context.unit
		local downed_unit = params.downed_unit

		if downed_unit ~= owner_unit then
			template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_unkillable_owner_effect", t)
		else
			local units_in_coherency = template_data.coherency_extension:in_coherence_units()

			for coherency_unit in pairs(units_in_coherency) do
				if coherency_unit ~= owner_unit then
					local coherency_unit_buff_extension = ScriptUnit.has_extension(coherency_unit, "buff_system")
					local unit_data_extension = ScriptUnit.has_extension(coherency_unit, "unit_data_system")
					local is_companion_unit = unit_data_extension and unit_data_extension:is_companion()

					if coherency_unit_buff_extension and not is_companion_unit then
						coherency_unit_buff_extension:add_internally_controlled_buff("dauntless_passive_unkillable_ally_effect", t)
					end
				end
			end
		end
	end,
}
templates.dauntless_passive_unkillable_owner_effect = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_defensive_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	duration = talent_settings.dauntless_passive_unkillable.self_duration,
	hud_priority = HUD_PRIORITIES.talents,
	keywords = {
		keywords.unkillable,
	},
	related_talents = {
		"dauntless_passive_unkillable",
	},
}
templates.dauntless_passive_unkillable_ally_effect = table.clone(templates.dauntless_passive_unkillable_owner_effect)
templates.dauntless_passive_unkillable_ally_effect.duration = talent_settings.dauntless_passive_unkillable.ally_duration
templates.dauntless_passive_unkillable_ally_effect.skip_tactical_overlay = true
templates.dauntless_passive_toughness_boost = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.toughness] = talent_settings.dauntless_passive_toughness_boost.toughness,
	},
}
templates.dauntless_passive_toughness_on_block = _toughness_regen_over_time_on_proc_generator(function (params, template_data, template_context, t)
	local player_unit = template_context.unit

	if Toughness.current_toughness_percent(player_unit) <= template_context.template.toughness_percent_required_for_instant then
		Toughness.replenish_percentage(player_unit, template_context.template.toughness_percent_replenish_instant, false, "dauntless_talent")
	end
end)
templates.dauntless_passive_toughness_on_block.toughness_percent_replenish_instant = talent_settings.dauntless_passive_toughness_on_block.toughness_percent_replenish_instant
templates.dauntless_passive_toughness_on_block.toughness_percent_required_for_instant = talent_settings.dauntless_passive_toughness_on_block.toughness_percent_required_for_instant
templates.dauntless_passive_toughness_on_block.active_duration = talent_settings.dauntless_passive_toughness_on_block.regen_duration
templates.dauntless_passive_toughness_on_block.allow_proc_while_active = true
templates.dauntless_passive_toughness_on_block.hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_defensive_talent"
templates.dauntless_passive_toughness_on_block.hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default"
templates.dauntless_passive_toughness_on_block.hud_priority = HUD_PRIORITIES.talents
templates.dauntless_passive_toughness_on_block.toughness_restored_on_proc = talent_settings.dauntless_passive_toughness_on_block.percent_toughness_regen_over_time
templates.dauntless_passive_toughness_on_block.toughness_regen_per_second = talent_settings.dauntless_passive_toughness_on_block.percent_toughness_regen_over_time / talent_settings.dauntless_passive_toughness_on_block.regen_duration
templates.dauntless_passive_toughness_on_block.check_proc_func = nil
templates.dauntless_passive_toughness_on_block.proc_events = {
	[proc_events.on_block] = 1,
}
templates.dauntless_passive_more_push_after_block = {
	class_name = "server_only_proc_buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.push_impact_modifier] = talent_settings.dauntless_passive_more_push_after_block.push_impact_modifier,
	},
	proc_events = {
		[proc_events.on_block] = 1,
	},
	proc_func = function (params, template_data, template_context, t)
		template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_more_push_after_block_effect", t)
	end,
}
templates.dauntless_passive_more_push_after_block_effect = {
	class_name = "server_only_proc_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_defensive_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	remove_on_proc = true,
	max_stacks = talent_settings.dauntless_passive_increase_push_impact_on_follow_up_push.max_stacks,
	max_stacks_cap = talent_settings.dauntless_passive_increase_push_impact_on_follow_up_push.max_stacks,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.push_impact_modifier] = talent_settings.dauntless_passive_more_push_after_block.extra_push_impact_modifier,
	},
	proc_events = {
		[proc_events.on_push_finish] = 1,
	},
	proc_func = function (params, template_data, template_context, t)
		return
	end,
	related_talents = {
		"dauntless_passive_damage_on_melee_multi_hit",
	},
}
templates.dauntless_passive_stun_immunity = {
	class_name = "buff",
	predicted = false,
	keywords = {
		keywords.stun_immune,
	},
	stat_buffs = {
		[stat_buffs.toughness_damage_taken_multiplier] = talent_settings.dauntless_passive_stun_immunity.toughness_damage_taken_multiplier,
	},
}
templates.dauntless_passive_resist_death = {
	class_name = "server_only_proc_buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.combat_ability_resource_consumed_multiplier] = talent_settings.dauntless_passive_resist_death.combat_ability_resource_consumed_multiplier,
		[stat_buffs.combat_ability_resource_cost_per_use_multiplier] = talent_settings.dauntless_passive_resist_death.combat_ability_resource_consumed_multiplier,
		[stat_buffs.grenade_ability_resource_cost_per_use_multiplier] = talent_settings.dauntless_passive_resist_death.combat_ability_resource_consumed_multiplier,
	},
	conditional_keywords = {
		keywords.resist_death,
	},
	conditional_keywords_func = function (template_data, template_context)
		local is_unkillable_active = template_data.is_unkillable_active
		local is_knocked_down = template_data.is_knocked_down

		return not is_unkillable_active and not is_knocked_down
	end,
	update_func = function (template_data, template_context, dt, t)
		template_data.is_unkillable_active = template_context.buff_extension:has_keyword(keywords.unkillable)
		template_data.is_knocked_down = PlayerUnitStatus.is_knocked_down(template_data.character_state_component)
	end,
	proc_events = {
		[proc_events.on_damage_taken] = 1,
	},
	start_func = function (template_data, template_context)
		local unit = template_context.unit

		template_data.ability_extension = ScriptUnit.has_extension(unit, "ability_system")

		local unit_data_extension = ScriptUnit.has_extension(unit, "unit_data_system")

		template_data.character_state_component = unit_data_extension:read_component("character_state")
	end,
	check_proc_func = function (params, template_data, template_context)
		local unkillable = template_context.buff_extension:has_keyword(keywords.unkillable)

		if unkillable then
			return
		end

		local would_die = CheckProcFunctions.would_die(params, template_data, template_context)
		local is_knocked_down = PlayerUnitStatus.is_knocked_down(template_data.character_state_component)

		return would_die and not is_knocked_down
	end,
	proc_func = function (params, template_data, template_context, t)
		local ignore_stat_buffs = true

		template_data.ability_extension:restore_ability_resource_percentage(COMBAT_ABILITY_TYPE, 1, ignore_stat_buffs)
		template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_resist_death_effect", t)
	end,
}
templates.dauntless_passive_resist_death_effect = {
	always_show_in_hud = true,
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_resist_death",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = true,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.combat_ability_resource_flat_cost_per_second] = talent_settings.dauntless_passive_resist_death.combat_ability_resource_flat_cost_per_second,
	},
	keywords = {
		keywords.unkillable,
	},
	check_proc_func = function (params, template_data, template_context)
		local unkillable = template_context.buff_extension:has_keyword(keywords.unkillable)

		if unkillable then
			return
		end

		local would_die = CheckProcFunctions.would_die(params, template_data, template_context)

		return would_die
	end,
	start_func = function (template_data, template_context)
		local unit = template_context.unit

		template_data.ability_extension = ScriptUnit.has_extension(unit, "ability_system")
		template_data.health_extension = ScriptUnit.has_extension(unit, "health_system")

		local unit_data_extension = ScriptUnit.has_extension(unit, "unit_data_system")

		template_data.character_state_component = unit_data_extension:read_component("character_state")
	end,
	conditional_exit_func = function (template_data, template_context, dt, t, fixed_frame)
		local remaining_ability_resource = template_data.ability_extension:remaining_ability_resource(COMBAT_ABILITY_TYPE)

		if remaining_ability_resource <= 0 then
			local character_state_component = template_data.character_state_component
			local is_knocked_down = PlayerUnitStatus.is_knocked_down(character_state_component)
			local is_dead = PlayerUnitStatus.is_dead(character_state_component)
			local can_knock_player_down = not is_knocked_down and not is_dead

			if can_knock_player_down then
				local current_wounds = template_data.health_extension:num_wounds()

				if current_wounds <= 1 then
					PlayerDeath.die(template_context.unit, nil, nil, "dauntless_resist_death")
				else
					PlayerDeath.knock_down(template_context.unit)
				end
			end
		end

		return remaining_ability_resource <= 0
	end,
	duration_func = function (template_data, template_context)
		local remaining_ability_resource_percentage = template_data.ability_extension:remaining_ability_resource_percentage(COMBAT_ABILITY_TYPE)

		return remaining_ability_resource_percentage
	end,
	player_effects = {
		looping_wwise_start_event = "wwise/events/player/play_ability_zealot_maniac_resist_death_on",
		looping_wwise_stop_event = "wwise/events/player/play_ability_zealot_maniac_resist_death_off",
		on_screen_effect = "content/fx/particles/screenspace/screen_zealot_invincibility",
		wwise_state = {
			group = "player_ability",
			off_state = "none",
			on_state = "zealot_maniac_resist_death",
		},
	},
	related_talents = {
		"dauntless_passive_resist_death",
	},
}
templates.dauntless_passive_wound_bonus = {
	class_name = "buff",
	predicted = false,
	damage_resistance_per_max_wound = talent_settings.dauntless_passive_wound_bonus.damage_resistance_per_max_wound,
	stat_buffs = {
		[stat_buffs.extra_max_amount_of_wounds] = talent_settings.dauntless_passive_wound_bonus.extra_max_amount_of_wounds,
		[stat_buffs.damage_taken_multiplier] = 1,
	},
	stat_buff_multipliers = {
		[stat_buffs.damage_taken_multiplier] = function (template_data, template_context)
			local damage_resistance = template_data.max_wounds * template_data.damage_resistance_per_max_wound

			return 1 - damage_resistance
		end,
	},
	start_func = function (template_data, template_context)
		local health_extension = ScriptUnit.extension(template_context.unit, "health_system")

		template_data.health_extension = health_extension
		template_data.max_wounds = health_extension:max_wounds() + talent_settings.dauntless_passive_wound_bonus.extra_max_amount_of_wounds
		template_data.damage_resistance_per_max_wound = template_context.template.damage_resistance_per_max_wound
	end,
	update_func = function (template_data, template_context, dt, t)
		template_data.max_wounds = template_data.health_extension:max_wounds()
	end,
}
templates.dauntless_passive_monster_faith = {
	class_name = "proc_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_monster_faith",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	active_duration = talent_settings.dauntless_passive_monster_faith.duration,
	hud_priority = HUD_PRIORITIES.talents,
	proc_events = {
		[proc_events.on_hit] = 1,
	},
	check_proc_func = CheckProcFunctions.on_elite_or_monster_or_captain_hit,
	proc_stat_buffs = {
		[stat_buffs.combat_ability_resource_regen_modifier] = talent_settings.dauntless_passive_monster_faith.combat_ability_resource_regen_modifier,
	},
}
templates.dauntless_passive_alternative_damage_boost = {
	class_name = "buff",
	predicted = false,
	conditional_stat_buffs = {
		[stat_buffs.ranged_damage] = talent_settings.dauntless_passive_alternative_damage_boost.ranged_damage,
	},
	start_func = function (template_data, template_context)
		local unit_data_extension = ScriptUnit.extension(template_context.unit, "unit_data_system")

		template_data.alternate_fire_component = unit_data_extension:read_component("alternate_fire")
	end,
	conditional_stat_buffs_func = function (template_data, template_context)
		return template_data.alternate_fire_component.is_active
	end,
}
templates.dauntless_passive_ranged_impact = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.ranged_impact_modifier] = talent_settings.dauntless_passive_ranged_impact.ranged_impact_modifier,
		[stat_buffs.suppression_dealt] = talent_settings.dauntless_passive_ranged_impact.suppression_dealt,
	},
}
templates.dauntless_passive_dodge_attack_speed = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.extra_consecutive_dodges] = talent_settings.dauntless_passive_dodge_attack_speed.extra_consecutive_dodges,
		[stat_buffs.attack_speed] = talent_settings.dauntless_passive_dodge_attack_speed.attack_speed,
	},
}
templates.dauntless_passive_hybrid_damage = {
	class_name = "server_only_proc_buff",
	predicted = false,
	proc_events = {
		[proc_events.on_kill] = 1,
	},
	check_proc_func = CheckProcFunctions.any(CheckProcFunctions.on_ranged_kill, CheckProcFunctions.on_melee_kill),
	proc_func = function (params, template_data, template_context, t)
		local buff_extension = template_context.buff_extension

		if CheckProcFunctions.on_ranged_kill(params, template_data, template_context, t) then
			buff_extension:add_internally_controlled_buff("dauntless_passive_hybrid_damage_melee", t)
		elseif CheckProcFunctions.on_melee_kill(params, template_data, template_context, t) then
			buff_extension:add_internally_controlled_buff("dauntless_passive_hybrid_damage_ranged", t)
		end
	end,
}
templates.dauntless_passive_hybrid_damage_melee = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_offensive_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	duration = talent_settings.dauntless_passive_hybrid_damage.melee_duration,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.melee_damage] = talent_settings.dauntless_passive_hybrid_damage.melee_damage,
	},
	related_talents = {
		"dauntless_passive_hybrid_damage",
	},
}
templates.dauntless_passive_hybrid_damage_ranged = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_default_offensive_talent",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	duration = talent_settings.dauntless_passive_hybrid_damage.ranged_duration,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.ranged_damage] = talent_settings.dauntless_passive_hybrid_damage.ranged_damage,
	},
	related_talents = {
		"dauntless_passive_hybrid_damage",
	},
}
templates.dauntless_passive_ranged_defense_while_sprinting = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_ranged_defense",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.sprint_movement_speed] = talent_settings.dauntless_passive_ranged_defense_while_sprinting.sprint_speed,
	},
	conditional_stat_buffs = {
		[stat_buffs.ranged_damage_taken_multiplier] = talent_settings.dauntless_passive_ranged_defense_while_sprinting.ranged_damage_taken_multiplier,
	},
	conditional_stat_buffs_func = ConditionalFunctions.is_sprinting,
	check_active_func = ConditionalFunctions.is_sprinting,
}
templates.dauntless_passive_ranged_holy_debuff = {
	class_name = "server_only_proc_buff",
	predicted = false,
	target_resource_consumption = talent_settings.dauntless_passive_ranged_holy_debuff.target_resource_consumption,
	proc_events = {
		[proc_events.on_combat_ability_resource_consumed] = 1,
	},
	check_proc_func = function (params, template_data, template_context, t)
		return params.actual_resource_consumed >= template_context.template.target_resource_consumption
	end,
	proc_func = function (params, template_data, template_context, t)
		template_context.buff_extension:add_internally_controlled_buff("dauntless_passive_ranged_holy_debuff_effect", t)
	end,
}
templates.dauntless_passive_ranged_holy_debuff_effect = {
	class_name = "server_only_proc_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_ranged_holy_debuff",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	duration = talent_settings.dauntless_passive_ranged_holy_debuff.duration,
	effect_min_stacks = talent_settings.dauntless_passive_ranged_holy_debuff.min_stacks,
	effect_max_stacks_per_hit = talent_settings.dauntless_passive_ranged_holy_debuff.stacks,
	effect_max_stacks = talent_settings.dauntless_passive_ranged_holy_debuff.max_stacks,
	ammo_percent_for_max_stacks = talent_settings.dauntless_passive_ranged_holy_debuff.ammo_percent_for_max_stacks,
	hud_priority = HUD_PRIORITIES.talents,
	proc_events = {
		[proc_events.on_ammo_consumed] = 1,
		[proc_events.on_hit] = 1,
	},
	start_func = function (template_data, template_context)
		local unit_data_extension = ScriptUnit.extension(template_context.unit, "unit_data_system")

		template_data.inventory_slot_secondary_component = unit_data_extension:read_component("slot_secondary")
		template_data.ammo_usage = 1
		template_data.hit_units = {}
		template_data.effect_min_stacks = template_context.template.effect_min_stacks
		template_data.effect_max_stacks_per_hit = template_context.template.effect_max_stacks_per_hit
		template_data.effect_max_stacks = template_context.template.effect_max_stacks
		template_data.ammo_percent_for_max_stacks = template_context.template.ammo_percent_for_max_stacks
	end,
	specific_check_proc_funcs = {
		[proc_events.on_ammo_consumed] = function (params, template_data, template_context, t)
			return true
		end,
		[proc_events.on_hit] = function (params, template_data, template_context, t)
			local hit_unit = params.attacked_unit

			if not hit_unit or template_data.hit_units[hit_unit] then
				return false
			end

			local is_ranged_hit = CheckProcFunctions.on_ranged_hit(params, template_data, template_context, t)

			if not is_ranged_hit then
				return false
			end

			local hit_world_position_box = params.hit_world_position
			local hit_world_position = hit_world_position_box and hit_world_position_box:unbox()

			if not hit_world_position then
				return false
			end

			local attacking_unit = params.attacking_unit
			local attacking_pos = POSITION_LOOKUP[attacking_unit] or Unit.world_position(attacking_unit, 1)
			local distance_squared = Vector3.distance_squared(hit_world_position, attacking_pos)

			return distance_squared <= DamageSettings.ranged_close_squared
		end,
	},
	specific_proc_func = {
		[proc_events.on_ammo_consumed] = function (params, template_data, template_context, t)
			template_data.ammo_usage = params.ammo_usage or 0

			table.clear(template_data.hit_units)
		end,
		[proc_events.on_hit] = function (params, template_data, template_context, t)
			local hit_unit = params.attacked_unit
			local hit_unit_buff_extension = hit_unit and ScriptUnit.has_extension(hit_unit, "buff_system")

			if not HEALTH_ALIVE[hit_unit] or not hit_unit_buff_extension then
				return
			end

			template_data.hit_units[hit_unit] = true

			local min_stacks = template_data.effect_min_stacks
			local max_stacks_per_hit = template_data.effect_max_stacks_per_hit
			local max_stacks = template_data.effect_max_stacks
			local ammo_percent_for_max_stacks = template_data.ammo_percent_for_max_stacks
			local max_ammo_in_clip = Ammo.max_ammo_in_clips(template_data.inventory_slot_secondary_component)
			local ammo_fraction = max_ammo_in_clip > 0 and math.clamp01(template_data.ammo_usage / (max_ammo_in_clip * ammo_percent_for_max_stacks)) or 0
			local stacks_to_add = math.clamp(math.floor(math.lerp(min_stacks, max_stacks_per_hit, ammo_fraction) + 0.5), min_stacks, max_stacks_per_hit)
			local dot_buff_name = "holy"
			local current_stacks = hit_unit_buff_extension:current_stacks(dot_buff_name)

			if current_stacks < max_stacks then
				stacks_to_add = math.min(max_stacks - current_stacks, stacks_to_add)

				hit_unit_buff_extension:add_internally_controlled_buff_with_stacks(dot_buff_name, stacks_to_add, t, "owner_unit", template_context.unit)
			elseif current_stacks == max_stacks then
				hit_unit_buff_extension:refresh_duration_of_stacking_buff(dot_buff_name, t)
			end
		end,
	},
}
templates.dauntless_iconic_damage_vs_psyker = {
	class_name = "buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	stat_buffs = {
		[stat_buffs.damage_vs_psyker] = 0.15,
	},
}
templates.dauntless_passive_dodge_toughness = _toughness_regen_over_time_on_proc_generator()
templates.dauntless_passive_dodge_toughness.active_duration = talent_settings.dauntless_passive_dodge_toughness.active_duration
templates.dauntless_passive_dodge_toughness.allow_proc_while_active = true
templates.dauntless_passive_dodge_toughness.hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_dodge_toughness"
templates.dauntless_passive_dodge_toughness.hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default"
templates.dauntless_passive_dodge_toughness.hud_priority = HUD_PRIORITIES.talents
templates.dauntless_passive_dodge_toughness.toughness_restored_on_proc = talent_settings.dauntless_passive_dodge_toughness.percent_toughness_regen_over_time
templates.dauntless_passive_dodge_toughness.toughness_regen_per_second = talent_settings.dauntless_passive_dodge_toughness.percent_toughness_regen_over_time / talent_settings.dauntless_passive_dodge_toughness.active_duration
templates.dauntless_passive_dodge_toughness.check_proc_func = nil
templates.dauntless_passive_dodge_toughness.proc_events = {
	[proc_events.on_successful_dodge] = 1,
}
templates.dauntless_passive_dodge_toughness.stat_buffs = {
	[stat_buffs.extra_consecutive_dodges] = talent_settings.dauntless_passive_dodge_toughness.extra_consecutive_dodges,
}
templates.dauntless_passive_ranged_defense = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.ranged_toughness_damage_taken_multiplier] = talent_settings.dauntless_passive_ranged_defense.damage_taken_multiplier,
		[stat_buffs.ranged_golden_health_damage_taken_multiplier] = talent_settings.dauntless_passive_ranged_defense.damage_taken_multiplier,
	},
}

local sanctification_melee_settings = talent_settings.dauntless_passive_sanctification_melee_hits

templates.dauntless_passive_sanctification_melee_hits = {
	class_name = "server_only_proc_buff",
	predicted = false,
	stacks = sanctification_melee_settings.stacks,
	increased_stacks = sanctification_melee_settings.increased_stacks,
	proc_events = {
		[proc_events.on_hit] = 1,
	},
	check_proc_func = function (params, template_data, template_context, t)
		if not CheckProcFunctions.on_melee_hit(params, template_data, template_context, t) or not CheckProcFunctions.on_damaging_hit(params, template_data, template_context, t) then
			return false
		end

		local breed = params.breed_name and Breeds[params.breed_name]

		return Breed.is_minion(breed)
	end,
	proc_func = function (params, template_data, template_context, t)
		local attacked_unit = params.attacked_unit

		if not HEALTH_ALIVE[attacked_unit] then
			return
		end

		local buff_extension = ScriptUnit.has_extension(attacked_unit, "buff_system")

		if not buff_extension then
			return
		end

		local is_first_target = params.target_number == 1
		local stacks = is_first_target and template_context.template.increased_stacks or template_context.template.stacks
		local dot_buff_name = "holy"
		local max_stacks = 30
		local current_stacks = buff_extension:current_stacks(dot_buff_name)

		if max_stacks <= current_stacks then
			buff_extension:refresh_duration_of_stacking_buff(dot_buff_name, t)

			return
		end

		local stacks_to_add = math.min(stacks, max_stacks - current_stacks)

		buff_extension:add_internally_controlled_buff_with_stacks(dot_buff_name, stacks_to_add, t, "owner_unit", template_context.unit)
	end,
	related_talents = {
		"dauntless_passive_sanctification_melee_hits",
	},
}

local sanctification_toughness_settings = talent_settings.dauntless_passive_sanctification_toughness_damage_taken
local sanctification_toughness_regen = sanctification_toughness_settings.percent_toughness_regen_over_time
local sanctification_toughness_duration = sanctification_toughness_settings.duration

templates.dauntless_passive_sanctification_toughness_damage_taken = {
	allow_proc_while_active = true,
	class_name = "proc_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_burn_on_push",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	active_duration = sanctification_toughness_duration,
	hud_priority = HUD_PRIORITIES.talents,
	toughness_regen_on_proc = sanctification_toughness_regen,
	toughness_regen_per_second = sanctification_toughness_regen / sanctification_toughness_duration,
	holy_stacks = sanctification_toughness_settings.stacks,
	proc_events = {
		[proc_events.on_damage_taken] = 1,
	},
	check_proc_func = function (params, template_data, template_context, t)
		if params.attacked_unit ~= template_context.unit then
			return false
		end

		return params.damage_amount > 0 or params.toughness_damage_amount > 0
	end,
	proc_func = function (params, template_data, template_context, t)
		template_data.toughness_left_to_restore = template_context.template.toughness_regen_on_proc

		local attacking_unit = params.attacking_unit

		if not attacking_unit or attacking_unit == template_context.unit or not HEALTH_ALIVE[attacking_unit] then
			return
		end

		local unit_data_extension = ScriptUnit.has_extension(attacking_unit, "unit_data_system")
		local breed = unit_data_extension and unit_data_extension:breed()

		if not Breed.is_minion(breed) then
			return
		end

		local buff_extension = ScriptUnit.has_extension(attacking_unit, "buff_system")

		if not buff_extension then
			return
		end

		local stacks = template_context.template.holy_stacks
		local dot_buff_name = "holy"
		local max_stacks = 30
		local current_stacks = buff_extension:current_stacks(dot_buff_name)

		if max_stacks <= current_stacks then
			buff_extension:refresh_duration_of_stacking_buff(dot_buff_name, t)

			return
		end

		local stacks_to_add = math.min(stacks, max_stacks - current_stacks)

		buff_extension:add_internally_controlled_buff_with_stacks(dot_buff_name, stacks_to_add, t, "owner_unit", template_context.owner_unit)
	end,
	update_func = function (template_data, template_context, dt, t)
		local toughness_left_to_restore = template_data.toughness_left_to_restore or 0
		local is_proc_active = template_context.buff:is_proc_active(t)

		if not template_context.is_server or not is_proc_active or toughness_left_to_restore <= 0 then
			return
		end

		local toughness_to_regen = math.min(toughness_left_to_restore, template_context.template.toughness_regen_per_second * dt)

		template_data.toughness_left_to_restore = toughness_left_to_restore - toughness_to_regen

		Toughness.replenish_percentage(template_context.unit, toughness_to_regen, false, "dauntless_talent")
	end,
	related_talents = {
		"dauntless_passive_sanctification_toughness_damage_taken",
	},
}

local sanctification_defense_settings = talent_settings.dauntless_passive_sanctification_defense

templates.dauntless_passive_sanctification_defense = {
	always_show_in_hud = true,
	check_interval = 0.25,
	class_name = "buff",
	hud_always_show_stacks = true,
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_keystone_kills_increase_ability_resource_regeneration",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	show_at_zero_stacks = true,
	range = sanctification_defense_settings.range,
	toughness_damage_reduction_per_enemy = sanctification_defense_settings.toughness_damage_reduction_per_enemy,
	max_toughness_damage_reduction = sanctification_defense_settings.max_toughness_damage_reduction,
	hud_priority = HUD_PRIORITIES.talents,
	stat_buffs = {
		[stat_buffs.toughness_damage_taken_multiplier] = 1,
	},
	stat_buff_multipliers = {
		[stat_buffs.toughness_damage_taken_multiplier] = function (template_data, template_context)
			local num_enemies = template_data.num_affected_enemies
			local toughness_damage_reduction_per_enemy = template_context.template.toughness_damage_reduction_per_enemy
			local max_toughness_damage_reduction = template_context.template.max_toughness_damage_reduction
			local toughness_damage_reduction = math.min(num_enemies * toughness_damage_reduction_per_enemy, max_toughness_damage_reduction)

			return 1 - toughness_damage_reduction
		end,
	},
	start_func = function (template_data, template_context)
		local broadphase_system = Managers.state.extension:system("broadphase_system")
		local unit = template_context.unit
		local side_system = Managers.state.extension:system("side_system")
		local side = side_system.side_by_unit[unit]

		template_data.broadphase = broadphase_system.broadphase
		template_data.enemy_side_names = side:relation_side_names("enemy")
		template_data.next_check_t = 0
		template_data.num_affected_enemies = 0

		local toughness_damage_reduction_per_enemy = template_context.template.toughness_damage_reduction_per_enemy
		local max_toughness_damage_reduction = template_context.template.max_toughness_damage_reduction

		template_data.max_num_stacks = math.ceil(max_toughness_damage_reduction / toughness_damage_reduction_per_enemy - EPSILON)
	end,
	update_func = function (template_data, template_context, dt, t)
		if t < template_data.next_check_t then
			return
		end

		template_data.next_check_t = t + template_context.template.check_interval

		local player_position = POSITION_LOOKUP[template_context.unit]

		if not player_position then
			return
		end

		local broadphase = template_data.broadphase
		local range = template_context.template.range
		local num_hits = broadphase.query(broadphase, player_position, range, BROADPHASE_RESULTS, template_data.enemy_side_names)
		local num_affected_enemies = 0

		for ii = 1, num_hits do
			local enemy_unit = BROADPHASE_RESULTS[ii]
			local enemy_buff_extension = ScriptUnit.has_extension(enemy_unit, "buff_system")
			local is_burning = enemy_buff_extension and enemy_buff_extension:has_keyword(keywords.burning)

			if HEALTH_ALIVE[enemy_unit] and is_burning then
				num_affected_enemies = num_affected_enemies + 1

				if num_affected_enemies >= template_data.max_num_stacks then
					break
				end
			end
		end

		template_data.num_affected_enemies = num_affected_enemies
	end,
	check_active_func = function (template_data, template_context)
		return template_data.num_affected_enemies > 0
	end,
	visual_stack_count = function (template_data, template_context)
		local max_stacks = template_data.max_num_stacks

		return math.min(template_data.num_affected_enemies, max_stacks)
	end,
}
templates.dauntless_passive_sanctification_rending = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.rending_vs_burning_multiplier] = talent_settings.dauntless_passive_sanctification_rending.rending_multiplier,
	},
}

local sanctification_toughness_aura_settings = talent_settings.dauntless_passive_sanctification_toughness

templates.dauntless_passive_sanctification_toughness = {
	class_name = "interval_buff",
	interval = 1,
	predicted = false,
	range = sanctification_toughness_aura_settings.range,
	toughness_per_enemy = sanctification_toughness_aura_settings.toughness_per_enemy,
	max_toughness = sanctification_toughness_aura_settings.max_toughness,
	start_func = function (template_data, template_context)
		local broadphase_system = Managers.state.extension:system("broadphase_system")
		local unit = template_context.unit
		local side_system = Managers.state.extension:system("side_system")
		local side = side_system.side_by_unit[unit]

		template_data.broadphase = broadphase_system.broadphase
		template_data.enemy_side_names = side:relation_side_names("enemy")

		local toughness_per_enemy = template_context.template.toughness_per_enemy
		local max_toughness = template_context.template.max_toughness

		template_data.max_num_enemies_needed = math.ceil(max_toughness / toughness_per_enemy - EPSILON)
	end,
	interval_func = function (template_data, template_context, template)
		if not template_context.is_server then
			return
		end

		local player_unit = template_context.unit
		local player_position = POSITION_LOOKUP[player_unit]

		if not player_position then
			return
		end

		local broadphase = template_data.broadphase
		local num_hits = broadphase.query(broadphase, player_position, template.range, BROADPHASE_RESULTS, template_data.enemy_side_names)
		local num_affected_enemies = 0

		for ii = 1, num_hits do
			local enemy_unit = BROADPHASE_RESULTS[ii]
			local enemy_buff_extension = ScriptUnit.has_extension(enemy_unit, "buff_system")
			local has_holy = enemy_buff_extension and enemy_buff_extension:current_stacks("holy") > 0
			local has_burning = enemy_buff_extension and enemy_buff_extension:current_stacks("flamer_assault") > 0

			if HEALTH_ALIVE[enemy_unit] and (has_holy or has_burning) then
				num_affected_enemies = num_affected_enemies + 1

				if num_affected_enemies >= template_data.max_num_enemies_needed then
					break
				end
			end
		end

		local toughness = math.min(num_affected_enemies * template.toughness_per_enemy, template.max_toughness)

		if toughness > 0 then
			Toughness.replenish_percentage(player_unit, toughness, false, "dauntless_talent")
		end
	end,
}
templates.dauntless_passive_attack_speed_based_on_faith = {
	always_show_in_hud = true,
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_increased_melee_attack_speed",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	hud_priority = HUD_PRIORITIES.talents,
	attack_speed_per_stack = talent_settings.dauntless_passive_attack_speed_based_on_faith.attack_speed_per_stack,
	max_attack_speed = talent_settings.dauntless_passive_attack_speed_based_on_faith.max_attack_speed,
	ability_resource_per_stack = talent_settings.dauntless_passive_attack_speed_based_on_faith.ability_resource_per_stack,
	stat_buffs = {
		[stat_buffs.attack_speed] = talent_settings.dauntless_passive_attack_speed_based_on_faith.attack_speed_per_stack,
	},
	stat_buff_multipliers = {
		[stat_buffs.attack_speed] = function (template_data, template_context)
			return template_data.num_stacks
		end,
	},
	start_func = function (template_data, template_context, dt, t)
		template_data.ability_extension = ScriptUnit.extension(template_context.unit, "ability_system")

		local attack_speed_per_stack = template_context.template.attack_speed_per_stack
		local max_attack_speed = template_context.template.max_attack_speed

		template_data.max_num_stacks = math.ceil(max_attack_speed / attack_speed_per_stack - EPSILON)
		template_data.num_stacks = template_data.max_num_stacks
	end,
	update_func = function (template_data, template_context, dt, t)
		local remaining_ability_resource = template_data.ability_extension:remaining_ability_resource(COMBAT_ABILITY_TYPE)

		template_data.num_stacks = math.min(math.floor(remaining_ability_resource / template_context.template.ability_resource_per_stack + EPSILON), template_data.max_num_stacks)
	end,
	visual_stack_count = function (template_data, template_context)
		return template_data.num_stacks
	end,
}
templates.dauntless_passive_toughness_sharing = {
	class_name = "server_only_proc_buff",
	predicted = false,
	toughness_shared_percentage = talent_settings.dauntless_passive_toughness_sharing.shared_percent,
	toughness_boost = talent_settings.dauntless_passive_toughness_sharing.toughness_boost,
	stat_buffs = {
		[stat_buffs.toughness_replenish_modifier] = talent_settings.dauntless_passive_toughness_sharing.toughness_boost,
	},
	proc_events = {
		[proc_events.on_toughness_replenished] = 1,
	},
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local coherency_extension = ScriptUnit.extension(unit, "coherency_system")

		template_data.coherency_extension = coherency_extension
	end,
	proc_func = function (params, template_data, template_context)
		local reason = params.reason

		if reason == TOUGHNESS_SHARING_REASON then
			return
		end

		local amount = params.amount
		local percent = template_context.template.toughness_shared_percentage
		local toughness_to_restore = amount * percent
		local units_in_coherency = template_data.coherency_extension:in_coherence_units()

		for unit, _ in pairs(units_in_coherency) do
			if unit ~= template_context.unit then
				Toughness.replenish_flat(unit, toughness_to_restore, false, TOUGHNESS_SHARING_REASON)
			end
		end
	end,
}
templates.dauntless_passive_unkillable_revive = {
	class_name = "server_only_proc_buff",
	predicted = false,
	ability_resource_restored = talent_settings.dauntless_passive_unkillable_revive.ability_resource_restored,
	start_func = function (template_data, template_context)
		local unit = template_context.unit

		template_data.ability_extension = ScriptUnit.has_extension(unit, "ability_system")
		template_data.coherency_extension = ScriptUnit.has_extension(unit, "coherency_system")
	end,
	proc_events = {
		[proc_events.on_ally_assist_done] = 1,
	},
	check_proc_func = function (params, template_data, template_context, t)
		local assisted_unit = params.assisted_unit
		local units_in_coherency = template_data.coherency_extension:in_coherence_units()

		return assisted_unit and units_in_coherency and not not units_in_coherency[assisted_unit] or false
	end,
	proc_func = function (params, template_data, template_context, t)
		template_data.ability_extension:restore_ability_resource(COMBAT_ABILITY_TYPE, template_context.template.ability_resource_restored)

		local assisted_unit = params.assisted_unit
		local target_buff_extension = assisted_unit and ScriptUnit.has_extension(assisted_unit, "buff_system")

		if target_buff_extension then
			target_buff_extension:add_internally_controlled_buff("dauntless_passive_unkillable_revive_effect", t)
		end
	end,
}
templates.dauntless_passive_unkillable_revive_effect = {
	class_name = "buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_unkillable",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	refresh_duration_on_stack = true,
	duration = talent_settings.dauntless_passive_unkillable_revive.unkillable_duration,
	hud_priority = HUD_PRIORITIES.talents,
	keywords = {
		keywords.unkillable,
	},
	related_talents = {
		"dauntless_passive_unkillable_revive",
	},
}
templates.dauntless_passive_toughness_and_tdr = {
	allow_proc_while_active = true,
	class_name = "proc_buff",
	hud_icon = "content/ui/textures/icons/buffs/hud/dauntless/dauntless_passive_toughness_boost",
	hud_icon_gradient_map = "content/ui/textures/color_ramps/talent_default",
	predicted = false,
	active_duration = talent_settings.dauntless_passive_toughness_and_tdr.toughness_regen_duration,
	target_resource_consumption = talent_settings.dauntless_passive_toughness_and_tdr.target_resource_consumption,
	toughness_regen_on_proc = talent_settings.dauntless_passive_toughness_and_tdr.toughness_regen_on_proc,
	toughness_regen_per_second = talent_settings.dauntless_passive_toughness_and_tdr.toughness_regen_on_proc / talent_settings.dauntless_passive_toughness_and_tdr.toughness_regen_duration,
	hud_priority = HUD_PRIORITIES.talents,
	lerped_stat_buffs = {
		[stat_buffs.toughness_damage_taken_multiplier] = {
			min = talent_settings.dauntless_passive_toughness_and_tdr.min_toughness_damage_taken_multiplier,
			max = talent_settings.dauntless_passive_toughness_and_tdr.max_toughness_damage_taken_multiplier,
		},
	},
	lerp_t_func = function (t, start_time, duration, template_data, template_context)
		return template_data.lerp_t
	end,
	start_func = function (template_data, template_context)
		local unit = template_context.unit
		local ability_extension = ScriptUnit.has_extension(unit, "ability_system")

		template_data.ability_extension = ability_extension
		template_data.lerp_t = 0
	end,
	update_func = function (template_data, template_context, dt, t)
		local is_proc_active = template_context.buff:is_proc_active(t)
		local toughness_left_to_restore = template_data.toughness_left_to_restore or 0

		if template_context.is_server and is_proc_active and toughness_left_to_restore > 0 then
			local toughness_to_regen = template_context.template.toughness_regen_per_second * dt

			template_data.toughness_left_to_restore = template_data.toughness_left_to_restore - toughness_to_regen

			Toughness.replenish_percentage(template_context.unit, toughness_to_regen, false, "dauntless_talent")
		end

		local remaining_ability_resource = template_data.ability_extension:remaining_ability_resource(COMBAT_ABILITY_TYPE)
		local max_ability_resource = template_data.ability_extension:max_ability_resource(COMBAT_ABILITY_TYPE)

		template_data.lerp_t = max_ability_resource > 0 and remaining_ability_resource / max_ability_resource or 0
	end,
	proc_events = {
		[proc_events.on_combat_ability_resource_consumed] = 1,
	},
	check_proc_func = function (params, template_data, template_context, t)
		return params.actual_resource_consumed >= template_context.template.target_resource_consumption
	end,
	proc_func = function (params, template_data, template_context, t)
		template_data.toughness_left_to_restore = template_context.template.toughness_regen_on_proc
	end,
}

return templates
