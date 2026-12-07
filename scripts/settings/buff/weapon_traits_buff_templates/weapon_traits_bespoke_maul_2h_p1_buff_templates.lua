-- chunkname: @scripts/settings/buff/weapon_traits_buff_templates/weapon_traits_bespoke_maul_2h_p1_buff_templates.lua

local BaseWeaponTraitBuffTemplates = require("scripts/settings/buff/weapon_traits_buff_templates/base_weapon_trait_buff_templates")
local BuffSettings = require("scripts/settings/buff/buff_settings")
local BuffUtils = require("scripts/settings/buff/buff_utils")
local CheckProcFunctions = require("scripts/settings/buff/helper_functions/check_proc_functions")
local ConditionalFunctions = require("scripts/settings/buff/helper_functions/conditional_functions")
local SharedBuffFunctions = require("scripts/settings/buff/helper_functions/shared_buff_functions")
local keywords = BuffSettings.keywords
local proc_events = BuffSettings.proc_events
local stat_buffs = BuffSettings.stat_buffs
local templates = {}

table.make_unique(templates)

templates.weapon_trait_bespoke_maul_2h_p1_stacking_increase_impact_on_hit_parent = table.clone(BaseWeaponTraitBuffTemplates.stacking_increase_impact_on_hit_parent)
templates.weapon_trait_bespoke_maul_2h_p1_stacking_increase_impact_on_hit_child = table.clone(BaseWeaponTraitBuffTemplates.stacking_increase_impact_on_hit_child)
templates.weapon_trait_bespoke_maul_2h_p1_stacking_increase_impact_on_hit_parent.child_buff_template = "weapon_trait_bespoke_maul_2h_p1_stacking_increase_impact_on_hit_child"
templates.weapon_trait_bespoke_maul_2h_p1_negate_stagger_reduction_on_burning = {
	class_name = "buff",
	hide_icon_in_hud = true,
	predicted = false,
	conditional_stat_buffs = {
		[stat_buffs.melee_stagger_burning_reduction_modifier] = 0.5,
	},
	conditional_stat_buffs_func = ConditionalFunctions.is_item_slot_wielded,
}
templates.weapon_trait_bespoke_maul_2h_p1_power_bonus_scaled_on_stamina = table.clone(BaseWeaponTraitBuffTemplates.power_bonus_scaled_on_stamina)

templates.weapon_trait_bespoke_maul_2h_p1_power_bonus_scaled_on_stamina.bonus_step_func = function (template_data, template_context)
	local current_stamina_fraction = template_data.stamina_read_component.current_fraction
	local steps = math.floor((1 - current_stamina_fraction) / 0.125)

	return steps
end

templates.weapon_trait_bespoke_maul_2h_p1_stagger_bonus_damage = table.clone(BaseWeaponTraitBuffTemplates.stagger_bonus_damage)
templates.weapon_trait_bespoke_maul_2h_p1_burned_melee_targets_receive_rending_debuff = {
	class_name = "proc_buff",
	predicted = false,
	proc_events = {
		[proc_events.on_hit] = 1,
	},
	target_buff_data = {
		internal_buff_name = "rending_burn_debuff",
		max_stacks = 20,
		num_stacks_on_proc = 1,
	},
	conditional_proc_func = ConditionalFunctions.is_item_slot_wielded,
	check_proc_func = CheckProcFunctions.all(CheckProcFunctions.on_item_match, CheckProcFunctions.attacked_unit_is_burning_minion, CheckProcFunctions.on_melee_hit),
	start_func = BuffUtils.add_debuff_on_hit_start,
	proc_func = BuffUtils.add_debuff_on_hit_proc,
}
templates.weapon_trait_bespoke_maul_2h_p1_toughness_on_hit_based_on_charge_time = {
	allow_proc_while_active = true,
	child_buff_template = "weapon_trait_bespoke_maul_2h_p1_toughness_on_hit_based_on_charge_time_visual_stack_count",
	class_name = "weapon_trait_parent_proc_buff",
	predicted = false,
	show_in_hud_if_slot_is_wielded = true,
	toughness_fixed_percentage = 0.05,
	proc_events = {
		[proc_events.on_windup_trigger] = 1,
		[proc_events.on_hit] = 1,
		[proc_events.on_action_start] = 1,
		[proc_events.on_sweep_finish] = 1,
		[proc_events.on_wield] = 1,
	},
	check_proc_func = ConditionalFunctions.is_item_slot_wielded,
	specific_check_proc_funcs = {
		[proc_events.on_hit] = function (params, template_data, template_context)
			return CheckProcFunctions.on_item_match(params, template_data, template_context) and CheckProcFunctions.on_melee_hit(params, template_data, template_context) and template_data.num_windup_procs > 0
		end,
	},
	specific_proc_func = {
		on_windup_trigger = function (params, template_data, template_context)
			template_data.num_windup_procs = (template_data.num_windup_procs or 0) + 1
		end,
		on_hit = function (params, template_data, template_context)
			local num_windup_procs = template_data.num_windup_procs or 0

			template_data.toughness_regain_multiplier = math.min(num_windup_procs, 3)

			SharedBuffFunctions.regain_toughness_proc_func(params, template_data, template_context)

			template_data.num_windup_procs = 0
		end,
		on_sweep_finish = function (params, template_data, template_context)
			template_data.num_windup_procs = 0
		end,
		on_wield = function (params, template_data, template_context)
			template_data.num_windup_procs = 0
		end,
	},
	add_child_proc_events = {
		[proc_events.on_windup_trigger] = 1,
	},
	clear_child_stacks_proc_events = {
		[proc_events.on_hit] = true,
		[proc_events.on_sweep_finish] = true,
		[proc_events.on_wield] = true,
	},
	conditional_stat_buffs_func = ConditionalFunctions.is_item_slot_wielded,
}
templates.weapon_trait_bespoke_maul_2h_p1_toughness_on_hit_based_on_charge_time_visual_stack_count = {
	class_name = "buff",
	hide_icon_in_hud = true,
	max_stacks = 3,
	predicted = false,
	stack_offset = -1,
	conditional_stat_buffs_func = ConditionalFunctions.is_item_slot_wielded,
}
templates.weapon_trait_bespoke_maul_2h_p1_toughness_recovery_on_multiple_hits = table.clone(BaseWeaponTraitBuffTemplates.toughness_recovery_on_multiple_hits)
templates.weapon_trait_bespoke_maul_2h_p1_pass_past_armor_on_heavy_attack = {
	class_name = "proc_buff",
	force_predicted_proc = true,
	predicted = false,
	keywords = {
		keywords.fully_charged_attacks_infinite_cleave,
	},
	stat_buffs = {
		[stat_buffs.melee_fully_charged_damage] = 0.025,
	},
	proc_events = {
		[proc_events.on_sweep_start] = 1,
		[proc_events.on_sweep_finish] = 1,
	},
	conditional_keywords = {
		keywords.ignore_armor_aborts_attack,
	},
	conditional_stat_buffs_func = function (template_data, template_context)
		return template_data.active and ConditionalFunctions.is_item_slot_wielded(template_data, template_context)
	end,
	conditional_proc_func = ConditionalFunctions.is_item_slot_wielded,
	specific_proc_func = {
		[proc_events.on_sweep_start] = function (params, template_data, template_context)
			if params.is_heavy and ConditionalFunctions.is_item_slot_wielded(template_data, template_context) then
				template_data.active = true
			end
		end,
		[proc_events.on_sweep_finish] = function (params, template_data, template_context)
			template_data.active = false
		end,
	},
	check_active_func = function (template_data, template_context)
		return ConditionalFunctions.is_item_slot_wielded(template_data, template_context) and template_data.active
	end,
}
templates.weapon_trait_bespoke_maul_2h_p1_hit_mass_reduction_in_special_smoke = {
	class_name = "proc_buff",
	max_stacks = 4,
	max_stacks_cap = 4,
	predicted = false,
	proc_events = {
		[proc_events.on_unit_enter_fog] = 1,
	},
	target_buff_data = {
		internal_buff_name = "stackable_hit_mass_reduction_debuff",
		max_stacks = 4,
		num_stacks_on_proc = 1,
	},
	start_func = function (template_data, template_context)
		local broadphase_system = Managers.state.extension:system("broadphase_system")
		local broadphase = broadphase_system.broadphase

		template_data.broadphase = broadphase

		local unit = template_context.unit
		local side_system = Managers.state.extension:system("side_system")
		local side = side_system.side_by_unit[unit]

		template_data.side_system = side_system
		template_data.player_side = side

		local template = template_context.template
		local target_buff_data = template.target_buff_data
		local template_override_data = template_context.template_override_data
		local override_target_buff_data = template_override_data.target_buff_data

		template_data.internal_buff_name = override_target_buff_data and override_target_buff_data.internal_buff_name or target_buff_data.internal_buff_name
		template_data.num_stacks_on_proc = override_target_buff_data and override_target_buff_data.num_stacks_on_proc or target_buff_data.num_stacks_on_proc
	end,
	proc_func = function (params, template_data, template_context, t)
		if not template_context.is_server then
			return
		end

		local player_unit = template_context.unit
		local entering_unit = params.target_unit
		local side_system = template_data.side_system
		local player_side = template_data.player_side or player_unit and side_system.side_by_unit[player_unit]
		local target_unit_side = side_system.side_by_unit[entering_unit]
		local is_unit_enemy = side_system:is_enemy_by_side(player_side, target_unit_side)
		local buff_extension = ScriptUnit.has_extension(entering_unit, "buff_system")
		local internal_buff_name = template_data.internal_buff_name
		local num_stacks_on_proc = template_data.num_stacks_on_proc

		if is_unit_enemy and HEALTH_ALIVE[entering_unit] and buff_extension then
			buff_extension:add_internally_controlled_buff_with_stacks(internal_buff_name, num_stacks_on_proc, t, "owner_unit", player_unit)
		end

		template_data.player_side = player_side
	end,
}

return templates
