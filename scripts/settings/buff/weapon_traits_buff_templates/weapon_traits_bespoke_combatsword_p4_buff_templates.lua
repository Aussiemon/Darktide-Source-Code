-- chunkname: @scripts/settings/buff/weapon_traits_buff_templates/weapon_traits_bespoke_combatsword_p4_buff_templates.lua

local BaseWeaponTraitBuffTemplates = require("scripts/settings/buff/weapon_traits_buff_templates/base_weapon_trait_buff_templates")
local BuffSettings = require("scripts/settings/buff/buff_settings")
local CheckProcFunctions = require("scripts/settings/buff/helper_functions/check_proc_functions")
local ConditionalFunctions = require("scripts/settings/buff/helper_functions/conditional_functions")
local DamageProfileTemplates = require("scripts/settings/damage/damage_profile_templates")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local PowerLevelSettings = require("scripts/settings/damage/power_level_settings")
local PushAttack = require("scripts/utilities/attack/push_attack")
local DEFAULT_POWER_LEVEL = PowerLevelSettings.default_power_level
local damage_types = DamageSettings.damage_types
local stat_buffs = BuffSettings.stat_buffs
local proc_events = BuffSettings.proc_events
local templates = {}

table.make_unique(templates)

templates.weapon_trait_bespoke_combatsword_p4_rending_on_multiple_hits_parent = table.clone(BaseWeaponTraitBuffTemplates.rending_on_multiple_hits_parent)
templates.weapon_trait_bespoke_combatsword_p4_rending_on_multiple_hits_parent.child_buff_template = "weapon_trait_bespoke_combatsword_p4_rending_on_multiple_hits_child"
templates.weapon_trait_bespoke_combatsword_p4_rending_on_multiple_hits_child = table.clone(BaseWeaponTraitBuffTemplates.rending_on_multiple_hits_child)
templates.weapon_trait_bespoke_combatsword_p4_chained_hits_increases_melee_cleave_parent = table.clone(BaseWeaponTraitBuffTemplates.chained_hits_increases_melee_cleave_parent)
templates.weapon_trait_bespoke_combatsword_p4_chained_hits_increases_melee_cleave_parent.child_buff_template = "weapon_trait_bespoke_combatsword_p4_chained_hits_increases_melee_cleave_child"
templates.weapon_trait_bespoke_combatsword_p4_chained_hits_increases_melee_cleave_child = table.clone(BaseWeaponTraitBuffTemplates.chained_hits_increases_melee_cleave_child)
templates.weapon_trait_bespoke_combatsword_p4_stacking_finesse_on_one_hit_kill_parent = {
	child_buff_template = "weapon_trait_bespoke_combatsword_p4_stacking_finesse_on_one_hit_kill_child",
	child_duration = 6,
	class_name = "weapon_trait_parent_proc_buff",
	predicted = false,
	stacks_to_remove = 1,
	proc_events = {
		[proc_events.on_kill] = 1,
	},
	add_child_proc_events = {
		[proc_events.on_kill] = 1,
	},
	conditional_proc_func = ConditionalFunctions.is_item_slot_wielded,
	check_proc_func = CheckProcFunctions.all(CheckProcFunctions.on_item_match, CheckProcFunctions.on_one_hit_kill),
}
templates.weapon_trait_bespoke_combatsword_p4_stacking_finesse_on_one_hit_kill_child = {
	class_name = "buff",
	hide_icon_in_hud = true,
	max_stacks = 5,
	predicted = false,
	stack_offset = -1,
	conditional_stat_buffs = {
		[stat_buffs.melee_finesse_modifier_bonus] = 0.1,
	},
	conditional_stat_buffs_func = ConditionalFunctions.is_item_slot_wielded,
}
templates.weapon_trait_bespoke_combatsword_p4_dodge_grants_finesse_bonus = table.clone(BaseWeaponTraitBuffTemplates.dodge_grants_finesse_bonus)

local _push_settings = {
	inner_push_rad = math.pi * 0.55,
	outer_push_rad = math.pi * 1,
	inner_damage_profile = DamageProfileTemplates.ogryn_shield_push,
	inner_damage_type = damage_types.physical,
	outer_damage_profile = DamageProfileTemplates.default_shield_push,
	outer_damage_type = damage_types.physical,
}

templates.weapon_trait_bespoke_combatsword_p4_block_break_pushes = {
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
templates.weapon_trait_bespoke_combatsword_p4_attack_speed_on_perfect_block = {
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
templates.weapon_trait_bespoke_combatsword_p4_elite_kills_grants_stackable_melee_power_parent = {
	allow_proc_while_active = true,
	child_buff_template = "weapon_trait_bespoke_combatsword_p4_elite_kills_grants_stackable_melee_power_child",
	child_duration = 5,
	class_name = "weapon_trait_parent_proc_buff",
	predicted = false,
	stacks_to_remove = 1,
	proc_events = {
		[proc_events.on_kill] = 1,
	},
	add_child_proc_events = {
		[proc_events.on_kill] = 1,
	},
	conditional_proc_func = ConditionalFunctions.is_item_slot_wielded,
	conditional_stat_buffs_func = ConditionalFunctions.is_item_slot_wielded,
	specific_check_proc_funcs = {
		[proc_events.on_kill] = CheckProcFunctions.on_elite_or_special_kill,
	},
}
templates.weapon_trait_bespoke_combatsword_p4_elite_kills_grants_stackable_melee_power_child = {
	class_name = "buff",
	hide_icon_in_hud = true,
	max_stacks = 3,
	predicted = false,
	stack_offset = -1,
	conditional_stat_buffs = {
		[stat_buffs.melee_power_level_modifier] = 0.125,
	},
	conditional_stat_buffs_func = ConditionalFunctions.is_item_slot_wielded,
}
templates.weapon_trait_bespoke_combatsword_p4_increased_crit_chance_on_weakspot_kill = {
	active_duration = 3,
	allow_proc_while_active = true,
	class_name = "proc_buff",
	predicted = false,
	proc_events = {
		[proc_events.on_kill] = 1,
	},
	proc_stat_buffs = {
		[stat_buffs.melee_critical_strike_chance] = 0.1,
	},
	conditional_proc_func = ConditionalFunctions.is_item_slot_wielded,
	check_proc_func = CheckProcFunctions.all(CheckProcFunctions.on_item_match, CheckProcFunctions.on_weakspot_kill),
}
templates.weapon_trait_bespoke_combatsword_p4_targets_receive_holy_dot_and_rending_debuff_on_weakspot_hit = {
	class_name = "proc_buff",
	predicted = false,
	proc_events = {
		[proc_events.on_hit] = 1,
	},
	target_buff_data = {
		required_buff = "melee_power_bonus_on_bless",
		internal_buff_name = {
			"holy",
			"rending_debuff",
		},
		num_stacks_on_proc = {
			1,
			1,
		},
		max_stacks = {
			31,
			31,
		},
	},
	conditional_proc_func = ConditionalFunctions.is_item_slot_wielded,
	check_proc_func = function (params, template_data, template_context, t)
		local attacked_unit = params.attacked_unit

		if not HEALTH_ALIVE[attacked_unit] then
			return false
		end

		local item_match = CheckProcFunctions.on_item_match(params, template_data, template_context, t)
		local is_minion = CheckProcFunctions.attacked_unit_is_minion(params, template_data, template_context, t)
		local weakspot_hit = CheckProcFunctions.on_weakspot_hit_melee(params, template_data, template_context, t)

		if not item_match or not is_minion or not weakspot_hit then
			return false
		end

		local is_buff_active = template_context.buff_extension:has_buff_using_buff_template(template_data.required_buff)

		return is_buff_active
	end,
	start_func = function (template_data, template_context)
		local template = template_context.template
		local target_buff_data = template.target_buff_data

		template_data.required_buff = target_buff_data.required_buff

		local template_override_data = template_context.template_override_data
		local override_target_buff_data = template_override_data.target_buff_data
		local override_target_internal_buff_name = override_target_buff_data and override_target_buff_data.internal_buff_name
		local override_target_num_stacks_on_proc = override_target_buff_data and override_target_buff_data.num_stacks_on_proc
		local override_target_max_stacks = override_target_buff_data and override_target_buff_data.max_stacks
		local num_buffs = #target_buff_data.internal_buff_name

		template_data.internal_buff_name = Script.new_array(num_buffs)
		template_data.num_stacks_on_proc = Script.new_array(num_buffs)
		template_data.max_stacks = Script.new_array(num_buffs)

		for i = 1, num_buffs do
			table.insert(template_data.internal_buff_name, override_target_internal_buff_name and override_target_internal_buff_name[i] or target_buff_data.internal_buff_name[i])
			table.insert(template_data.num_stacks_on_proc, override_target_num_stacks_on_proc and override_target_num_stacks_on_proc[i] or target_buff_data.num_stacks_on_proc[i])
			table.insert(template_data.max_stacks, override_target_max_stacks and override_target_max_stacks[i] or target_buff_data.max_stacks[i])
		end
	end,
	proc_func = function (params, template_data, template_context, t)
		local attacked_unit = params.attacked_unit
		local attacked_unit_buff_extension = ScriptUnit.has_extension(attacked_unit, "buff_system")

		if attacked_unit_buff_extension then
			local num_buffs = #template_data.internal_buff_name

			for i = 1, num_buffs do
				local internal_buff_name = template_data.internal_buff_name[i]
				local num_stacks_on_proc = template_data.num_stacks_on_proc[i]

				if num_stacks_on_proc > 0 then
					local max_stacks = template_data.max_stacks[i]
					local current_stacks = attacked_unit_buff_extension:current_stacks(internal_buff_name)
					local stacks_to_add = math.min(num_stacks_on_proc, math.max(max_stacks - current_stacks, 0))

					if stacks_to_add == 0 and current_stacks <= max_stacks then
						attacked_unit_buff_extension:refresh_duration_of_stacking_buff(internal_buff_name, t)
					else
						local owner_unit = template_context.owner_unit
						local source_item = template_context.source_item

						attacked_unit_buff_extension:add_internally_controlled_buff_with_stacks(internal_buff_name, stacks_to_add, t, "owner_unit", owner_unit, "source_item", source_item)
					end
				end
			end
		end
	end,
}

return templates
