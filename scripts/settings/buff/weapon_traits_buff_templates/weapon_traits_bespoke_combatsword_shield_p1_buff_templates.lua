-- chunkname: @scripts/settings/buff/weapon_traits_buff_templates/weapon_traits_bespoke_combatsword_shield_p1_buff_templates.lua

local Attack = require("scripts/utilities/attack/attack")
local AttackSettings = require("scripts/settings/damage/attack_settings")
local BaseWeaponTraitBuffTemplates = require("scripts/settings/buff/weapon_traits_buff_templates/base_weapon_trait_buff_templates")
local BuffSettings = require("scripts/settings/buff/buff_settings")
local BuffUtils = require("scripts/settings/buff/buff_utils")
local CheckProcFunctions = require("scripts/settings/buff/helper_functions/check_proc_functions")
local ConditionalFunctions = require("scripts/settings/buff/helper_functions/conditional_functions")
local DamageProfileTemplates = require("scripts/settings/damage/damage_profile_templates")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local FixedFrame = require("scripts/utilities/fixed_frame")
local PowerLevelSettings = require("scripts/settings/damage/power_level_settings")
local PushAttack = require("scripts/utilities/attack/push_attack")
local DEFAULT_POWER_LEVEL = PowerLevelSettings.default_power_level
local attack_types = AttackSettings.attack_types
local damage_types = DamageSettings.damage_types
local stat_buffs = BuffSettings.stat_buffs
local proc_events = BuffSettings.proc_events
local templates = {}

table.make_unique(templates)

templates.weapon_trait_bespoke_combatsword_shield_p1_stacking_increase_impact_on_hit_parent = table.clone(BaseWeaponTraitBuffTemplates.stacking_increase_impact_on_hit_parent)
templates.weapon_trait_bespoke_combatsword_shield_p1_stacking_increase_impact_on_hit_child = table.clone(BaseWeaponTraitBuffTemplates.stacking_increase_impact_on_hit_child)
templates.weapon_trait_bespoke_combatsword_shield_p1_stacking_increase_impact_on_hit_parent.child_buff_template = "weapon_trait_bespoke_combatsword_shield_p1_stacking_increase_impact_on_hit_child"
templates.weapon_trait_bespoke_combatsword_shield_p1_stagger_bonus_damage = table.clone(BaseWeaponTraitBuffTemplates.stagger_bonus_damage)

local _push_settings = {
	inner_push_rad = math.pi * 0.55,
	outer_push_rad = math.pi * 1,
	inner_damage_profile = DamageProfileTemplates.ogryn_shield_push,
	inner_damage_type = damage_types.physical,
	outer_damage_profile = DamageProfileTemplates.default_shield_push,
	outer_damage_type = damage_types.physical,
}

templates.weapon_trait_bespoke_combatsword_shield_p1_block_break_pushes = {
	class_name = "proc_buff",
	cooldown_duration = 18,
	predicted = false,
	stat_buffs = {
		[stat_buffs.block_cost_multiplier] = 0.85,
	},
	proc_events = {
		[proc_events.on_block] = 1,
	},
	push_settings = {
		push_radius = 5,
		power_level = DEFAULT_POWER_LEVEL * 2,
	},
	start_func = function (template_data, template_context)
		local player_unit = template_context.unit
		local unit_data_extension = ScriptUnit.extension(player_unit, "unit_data_system")

		template_data.first_person_component = unit_data_extension:read_component("first_person")
		template_data.locomotion_component = unit_data_extension:read_component("locomotion")
		template_data.animation_extension = ScriptUnit.extension(player_unit, "animation_system")
	end,
	conditional_proc_func = ConditionalFunctions.is_item_slot_wielded,
	check_proc_func = function (params, template_data, template_context)
		return params.block_broken
	end,
	proc_func = function (params, template_data, template_context)
		template_data.perform_push = true
	end,
	update_func = function (template_data, template_context)
		if not template_data.perform_push then
			return
		end

		template_data.perform_push = nil

		local player_unit = template_context.unit
		local first_person_component = template_data.first_person_component
		local locomotion_component = template_data.locomotion_component
		local fp_rotation = first_person_component.rotation
		local right = Quaternion.right(fp_rotation)
		local player_direction = Vector3.cross(right, Vector3.down())
		local player_position = locomotion_component.position
		local rewind_ms = 0
		local is_predicted = false
		local weapon_item = template_context.source_item
		local weak_push = false
		local push_settings = _push_settings
		local template = template_context.template
		local template_override_data = template_context.template_override_data
		local template_push_settings = template_override_data.push_settings or template.push_settings
		local power_level = template_push_settings.power_level
		local push_radius = template_push_settings.push_radius

		push_settings.push_radius = push_radius

		local number_of_units_hit = PushAttack.push(template_context.physics_world, player_position, player_direction, rewind_ms, power_level, push_settings, player_unit, is_predicted, weapon_item, weak_push)
		local fx_extension = ScriptUnit.extension(player_unit, "fx_system")
		local fx_rotation = Quaternion.identity()
		local effect_name = "content/fx/particles/abilities/ogryn_aoe_push"
		local scale = Vector3.one()

		fx_extension:spawn_particles(effect_name, player_position, fx_rotation, scale, nil, nil)
	end,
}
templates.weapon_trait_bespoke_combatsword_shield_p1_block_grants_power_bonus_parent = {
	allow_proc_while_active = true,
	child_buff_template = "weapon_trait_bespoke_combatsword_shield_p1_block_grants_power_bonus_child",
	child_duration = 3.5,
	class_name = "weapon_trait_target_number_parent_proc_buff",
	predicted = false,
	stacks_to_remove = 0,
	proc_events = {
		[proc_events.on_block] = 1,
		[proc_events.on_sweep_finish] = 1,
	},
	conditional_proc_func = ConditionalFunctions.is_item_slot_wielded,
	start_func = function (template_data, template_context)
		template_data.total_stamina_blocked = 0
		template_data.target_number_of_stacks = 0
	end,
	specific_proc_func = {
		on_block = function (params, template_data, template_context)
			local t = FixedFrame.approximate_latest_fixed_time()
			local last_hit_time = template_data.last_hit_time or 0
			local time_since_last_hit = t - last_hit_time
			local total_stamina_blocked = (template_data.total_stamina_blocked or 0) + params.block_cost

			if time_since_last_hit > template_context.template.child_duration then
				total_stamina_blocked = params.block_cost
			end

			template_data.total_stamina_blocked = total_stamina_blocked
			template_data.target_number_of_stacks = math.clamp(math.floor(total_stamina_blocked) + (total_stamina_blocked > 0 and 1 or 0), 0, 5)
			template_data.last_hit_time = t
		end,
		on_sweep_finish = function (params, template_data, template_context)
			template_data.total_stamina_blocked = math.max(template_data.total_stamina_blocked - 1, 0)
			template_data.target_number_of_stacks = math.max(template_data.target_number_of_stacks - 1, 0)

			local t = FixedFrame.approximate_latest_fixed_time()

			template_data.last_hit_time = t
		end,
	},
}
templates.weapon_trait_bespoke_combatsword_shield_p1_block_grants_power_bonus_child = {
	class_name = "buff",
	hide_icon_in_hud = true,
	max_stacks = 5,
	predicted = false,
	stack_offset = -1,
	conditional_stat_buffs = {
		[stat_buffs.melee_power_level_modifier] = 0.1,
	},
	conditional_stat_buffs_func = ConditionalFunctions.is_item_slot_wielded,
}
templates.weapon_trait_bespoke_combatsword_shield_p1_block_has_chance_to_stun = {
	allow_proc_while_active = false,
	child_buff_template = "block_has_chance_to_stun_child",
	child_duration = 3,
	class_name = "weapon_trait_parent_proc_buff",
	holy_dot_stacks_on_perfect_block = 2,
	predicted = false,
	proc_events = {
		[proc_events.on_perfect_block] = 1,
		[proc_events.on_block] = 1,
	},
	add_child_proc_events = {
		[proc_events.on_block] = 1,
	},
	conditional_proc_func = function (template_data, template_context, t)
		local stacks = template_context.buff_extension:current_stacks("block_has_chance_to_stun_child")

		if stacks > 1 then
			return false
		end

		return ConditionalFunctions.is_item_slot_wielded(template_data, template_context, t)
	end,
	conditional_stat_buffs_func = ConditionalFunctions.is_item_slot_wielded,
	check_proc_func = function (params, template_data, template_context)
		return params.attack_type == "melee"
	end,
	specific_proc_func = {
		on_perfect_block = function (params, template_data, template_context, t)
			local is_server = template_context.is_server

			if not is_server then
				return
			end

			local attacking_unit = params.attacking_unit
			local block_direction = params.block_direction
			local attacking_unit_buff_extension = ScriptUnit.has_extension(attacking_unit, "buff_system")
			local owner_unit = template_context.owner_unit

			if ALIVE[attacking_unit] and HEALTH_ALIVE[attacking_unit] and HEALTH_ALIVE[owner_unit] and attacking_unit_buff_extension then
				local damage_template = DamageProfileTemplates.dauntless_holy_stun
				local power_level = DEFAULT_POWER_LEVEL

				Attack.execute(attacking_unit, damage_template, "power_level", power_level, "damage_type", damage_types.burning, "attack_type", attack_types.buff, "attacking_unit", owner_unit, "attack_direction", block_direction:unbox())
				attacking_unit_buff_extension:add_internally_controlled_buff_with_stacks("holy", template_context.template.holy_dot_stacks_on_perfect_block, t, "owner_unit", owner_unit)
			end
		end,
	},
}
templates.weapon_trait_bespoke_combatsword_shield_p1_attack_speed_on_perfect_block = {
	active_duration = 3,
	allow_proc_while_active = true,
	class_name = "proc_buff",
	cooldown_duration = 5,
	predicted = false,
	proc_events = {
		[proc_events.on_block] = 1,
	},
	proc_stat_buffs = {
		[stat_buffs.melee_attack_speed] = 1.5,
	},
	conditional_proc_func = ConditionalFunctions.is_item_slot_wielded,
}
templates.weapon_trait_bespoke_combatsword_shield_p1_toughness_recovery_on_chained_attacks = table.clone(BaseWeaponTraitBuffTemplates.toughness_recovery_on_chained_attacks)
templates.weapon_trait_bespoke_combatsword_shield_p1_enemy_melee_attack_speed_debuff_on_block = {
	class_name = "server_only_proc_buff",
	predicted = false,
	target_buff_data = {
		internal_buff_name = "combatsword_shield_p1_melee_attack_speed_and_damage_debuff",
		max_stacks = 5,
		num_stacks_on_proc = 1,
	},
	proc_events = {
		[proc_events.on_block] = 1,
	},
	conditional_proc_func = ConditionalFunctions.is_item_slot_wielded,
	check_proc_func = CheckProcFunctions.on_melee_hit,
	start_func = BuffUtils.add_debuff_on_hit_start,
	proc_func = BuffUtils.add_proc_debuff_on_attacking_unit,
}
templates.weapon_trait_bespoke_combatsword_shield_p1_melee_power_bonus_on_shield_attack = {
	class_name = "server_only_proc_buff",
	predicted = false,
	special_melee_attack_power_multiplier = 1,
	proc_events = {
		[proc_events.on_sweep_start] = 1,
		[proc_events.on_sweep_finish] = 1,
	},
	conditional_stat_buffs = {
		[stat_buffs.melee_power_level_modifier] = 0.5,
	},
	stat_buff_multipliers = {
		[stat_buffs.melee_power_level_modifier] = function (template_data, template_context)
			local special_melee_attack_power = template_context.template.special_melee_attack_power_multiplier or 1
			local is_weapon_special_buff_active = template_context.buff_extension:has_buff_using_buff_template("block_cost_reduction_on_bless")

			return is_weapon_special_buff_active and 1 + special_melee_attack_power or 1
		end,
	},
	start_func = function (template_data, template_context)
		template_data.is_active = false
	end,
	specific_check_proc_funcs = {
		[proc_events.on_sweep_start] = function (params, template_data, template_context)
			local is_item_slot_wielded = ConditionalFunctions.is_item_slot_wielded(template_data, template_context)
			local action_settings = params.action_settings
			local is_shield_attack = action_settings and action_settings.damage_type == "blunt"

			return is_item_slot_wielded and is_shield_attack
		end,
	},
	specific_proc_func = {
		[proc_events.on_sweep_start] = function (params, template_data, template_context)
			template_data.is_active = true
		end,
		[proc_events.on_sweep_finish] = function (params, template_data, template_context)
			template_data.is_active = false
		end,
	},
	conditional_stat_buffs_func = function (template_data, template_context)
		return template_data.is_active
	end,
}

return templates
