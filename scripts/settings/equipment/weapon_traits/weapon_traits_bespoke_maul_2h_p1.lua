-- chunkname: @scripts/settings/equipment/weapon_traits/weapon_traits_bespoke_maul_2h_p1.lua

local BuffSettings = require("scripts/settings/buff/buff_settings")
local templates = {}

table.make_unique(templates)

local stat_buffs = BuffSettings.stat_buffs

templates.weapon_trait_bespoke_maul_2h_p1_stacking_increase_impact_on_hit = {
	format_values = {
		impact = {
			format_type = "percentage",
			prefix = "+",
			find_value = {
				buff_template_name = "weapon_trait_bespoke_maul_2h_p1_stacking_increase_impact_on_hit_parent",
				find_value_type = "trait_override",
				path = {
					"stat_buffs",
					stat_buffs.melee_impact_modifier,
				},
			},
		},
		time = {
			format_type = "number",
			find_value = {
				buff_template_name = "weapon_trait_bespoke_maul_2h_p1_stacking_increase_impact_on_hit_parent",
				find_value_type = "trait_override",
				path = {
					"child_duration",
				},
			},
		},
		stacks = {
			format_type = "number",
			find_value = {
				buff_template_name = "weapon_trait_bespoke_maul_2h_p1_stacking_increase_impact_on_hit_child",
				find_value_type = "buff_template",
				path = {
					"max_stacks",
				},
			},
		},
	},
	buffs = {
		weapon_trait_bespoke_maul_2h_p1_stacking_increase_impact_on_hit_parent = {
			{
				child_duration = 3.5,
				stat_buffs = {
					[stat_buffs.melee_impact_modifier] = 0.19,
				},
			},
			{
				child_duration = 3.5,
				stat_buffs = {
					[stat_buffs.melee_impact_modifier] = 0.21,
				},
			},
			{
				child_duration = 3.5,
				stat_buffs = {
					[stat_buffs.melee_impact_modifier] = 0.23,
				},
			},
			{
				child_duration = 3.5,
				stat_buffs = {
					[stat_buffs.melee_impact_modifier] = 0.25,
				},
			},
		},
	},
}
templates.weapon_trait_bespoke_maul_2h_p1_negate_stagger_reduction_on_burning = {
	format_values = {
		stagger_reduction = {
			format_type = "percentage",
			find_value = {
				buff_template_name = "weapon_trait_bespoke_maul_2h_p1_negate_stagger_reduction_on_burning",
				find_value_type = "trait_override",
				path = {
					"conditional_stat_buffs",
					stat_buffs.melee_stagger_burning_reduction_modifier,
				},
			},
			value_manipulation = function (value)
				return 100 * (1 - value)
			end,
		},
	},
	buffs = {
		weapon_trait_bespoke_maul_2h_p1_negate_stagger_reduction_on_burning = {
			{
				conditional_stat_buffs = {
					[stat_buffs.melee_stagger_burning_reduction_modifier] = 0.65,
				},
			},
			{
				conditional_stat_buffs = {
					[stat_buffs.melee_stagger_burning_reduction_modifier] = 0.6,
				},
			},
			{
				conditional_stat_buffs = {
					[stat_buffs.melee_stagger_burning_reduction_modifier] = 0.55,
				},
			},
			{
				conditional_stat_buffs = {
					[stat_buffs.melee_stagger_burning_reduction_modifier] = 0.5,
				},
			},
		},
	},
}
templates.weapon_trait_bespoke_maul_2h_p1_power_bonus_scaled_on_stamina = {
	format_values = {
		power_level = {
			format_type = "percentage",
			prefix = "+",
			find_value = {
				buff_template_name = "weapon_trait_bespoke_maul_2h_p1_power_bonus_scaled_on_stamina",
				find_value_type = "trait_override",
				path = {
					"conditional_stat_buffs",
					stat_buffs.melee_power_level_modifier,
				},
			},
			value_manipulation = function (value)
				return value * 5 * 100
			end,
		},
	},
	buffs = {
		weapon_trait_bespoke_maul_2h_p1_power_bonus_scaled_on_stamina = {
			{
				conditional_stat_buffs = {
					[stat_buffs.melee_power_level_modifier] = 0.03,
				},
			},
			{
				conditional_stat_buffs = {
					[stat_buffs.melee_power_level_modifier] = 0.04,
				},
			},
			{
				conditional_stat_buffs = {
					[stat_buffs.melee_power_level_modifier] = 0.05,
				},
			},
			{
				conditional_stat_buffs = {
					[stat_buffs.melee_power_level_modifier] = 0.06,
				},
			},
		},
	},
}
templates.weapon_trait_bespoke_maul_2h_p1_stagger_bonus_damage = {
	format_values = {
		vs_stagger = {
			format_type = "percentage",
			prefix = "+",
			find_value = {
				buff_template_name = "weapon_trait_bespoke_maul_2h_p1_stagger_bonus_damage",
				find_value_type = "trait_override",
				path = {
					"stat_buffs",
					stat_buffs.damage_vs_staggered,
				},
			},
		},
	},
	buffs = {
		weapon_trait_bespoke_maul_2h_p1_stagger_bonus_damage = {
			{
				stat_buffs = {
					[stat_buffs.damage_vs_staggered] = 0.05,
				},
			},
			{
				stat_buffs = {
					[stat_buffs.damage_vs_staggered] = 0.1,
				},
			},
			{
				stat_buffs = {
					[stat_buffs.damage_vs_staggered] = 0.15,
				},
			},
			{
				stat_buffs = {
					[stat_buffs.damage_vs_staggered] = 0.2,
				},
			},
		},
	},
}
templates.weapon_trait_bespoke_maul_2h_p1_burned_melee_targets_receive_rending_debuff = {
	format_values = {
		num_stacks = {
			format_type = "number",
			find_value = {
				buff_template_name = "weapon_trait_bespoke_maul_2h_p1_burned_melee_targets_receive_rending_debuff",
				find_value_type = "trait_override",
				path = {
					"target_buff_data",
					"num_stacks_on_proc",
				},
			},
		},
		rending_percentage = {
			format_type = "percentage",
			find_value = {
				buff_template_name = "rending_burn_debuff",
				find_value_type = "buff_template",
				path = {
					"stat_buffs",
					stat_buffs.rending_multiplier,
				},
			},
		},
		duration = {
			format_type = "number",
			find_value = {
				buff_template_name = "rending_burn_debuff",
				find_value_type = "buff_template",
				path = {
					"duration",
				},
			},
		},
		max_stacks = {
			format_type = "number",
			find_value = {
				buff_template_name = "rending_burn_debuff",
				find_value_type = "buff_template",
				path = {
					"max_stacks",
				},
			},
		},
	},
	buffs = {
		weapon_trait_bespoke_maul_2h_p1_burned_melee_targets_receive_rending_debuff = {
			{
				target_buff_data = {
					num_stacks_on_proc = 2,
				},
			},
			{
				target_buff_data = {
					num_stacks_on_proc = 3,
				},
			},
			{
				target_buff_data = {
					num_stacks_on_proc = 4,
				},
			},
			{
				target_buff_data = {
					num_stacks_on_proc = 5,
				},
			},
		},
	},
}
templates.weapon_trait_bespoke_maul_2h_p1_toughness_on_hit_based_on_charge_time = {
	format_values = {
		toughness = {
			format_type = "percentage",
			prefix = "+",
			find_value = {
				buff_template_name = "weapon_trait_bespoke_maul_2h_p1_toughness_on_hit_based_on_charge_time",
				find_value_type = "trait_override",
				path = {
					"toughness_fixed_percentage",
				},
			},
		},
	},
	buffs = {
		weapon_trait_bespoke_maul_2h_p1_toughness_on_hit_based_on_charge_time = {
			{
				toughness_fixed_percentage = 0.05,
			},
			{
				toughness_fixed_percentage = 0.06,
			},
			{
				toughness_fixed_percentage = 0.07,
			},
			{
				toughness_fixed_percentage = 0.08,
			},
		},
	},
}
templates.weapon_trait_bespoke_maul_2h_p1_toughness_recovery_on_multiple_hits = {
	format_values = {
		toughness = {
			format_type = "percentage",
			prefix = "+",
			find_value = {
				buff_template_name = "weapon_trait_bespoke_maul_2h_p1_toughness_recovery_on_multiple_hits",
				find_value_type = "trait_override",
				path = {
					"buff_data",
					"replenish_percentage",
				},
			},
		},
		multiple_hit = {
			format_type = "number",
			find_value = {
				buff_template_name = "weapon_trait_bespoke_maul_2h_p1_toughness_recovery_on_multiple_hits",
				find_value_type = "trait_override",
				path = {
					"buff_data",
					"required_num_hits",
				},
			},
		},
	},
	buffs = {
		weapon_trait_bespoke_maul_2h_p1_toughness_recovery_on_multiple_hits = {
			{
				buff_data = {
					replenish_percentage = 0.12,
					required_num_hits = 3,
				},
			},
			{
				buff_data = {
					replenish_percentage = 0.13,
					required_num_hits = 3,
				},
			},
			{
				buff_data = {
					replenish_percentage = 0.14,
					required_num_hits = 3,
				},
			},
			{
				buff_data = {
					replenish_percentage = 0.15,
					required_num_hits = 3,
				},
			},
		},
	},
}
templates.weapon_trait_bespoke_maul_2h_p1_pass_past_armor_on_heavy_attack = {
	format_values = {
		damage = {
			format_type = "percentage",
			prefix = "+",
			find_value = {
				buff_template_name = "weapon_trait_bespoke_maul_2h_p1_pass_past_armor_on_heavy_attack",
				find_value_type = "trait_override",
				path = {
					"stat_buffs",
					stat_buffs.melee_fully_charged_damage,
				},
			},
		},
	},
	buffs = {
		weapon_trait_bespoke_maul_2h_p1_pass_past_armor_on_heavy_attack = {
			{
				stat_buffs = {
					[stat_buffs.melee_fully_charged_damage] = 0.025,
				},
			},
			{
				stat_buffs = {
					[stat_buffs.melee_fully_charged_damage] = 0.05,
				},
			},
			{
				stat_buffs = {
					[stat_buffs.melee_fully_charged_damage] = 0.075,
				},
			},
			{
				stat_buffs = {
					[stat_buffs.melee_fully_charged_damage] = 0.1,
				},
			},
		},
	},
}
templates.weapon_trait_bespoke_maul_2h_p1_hit_mass_reduction_in_special_smoke = {
	format_values = {
		num_stacks = {
			format_type = "number",
			find_value = {
				buff_template_name = "weapon_trait_bespoke_maul_2h_p1_hit_mass_reduction_in_special_smoke",
				find_value_type = "trait_override",
				path = {
					"target_buff_data",
					"num_stacks_on_proc",
				},
			},
		},
		hit_mass_reduction = {
			format_type = "percentage",
			find_value = {
				buff_template_name = "stackable_hit_mass_reduction_debuff",
				find_value_type = "buff_template",
				path = {
					"stat_buffs",
					stat_buffs.hit_mass_multiplier,
				},
			},
			value_manipulation = function (value)
				return math.round((1 - value) * 100)
			end,
		},
		duration = {
			format_type = "number",
			find_value = {
				buff_template_name = "stackable_hit_mass_reduction_debuff",
				find_value_type = "buff_template",
				path = {
					"duration",
				},
			},
		},
		max_stacks = {
			format_type = "number",
			find_value = {
				buff_template_name = "stackable_hit_mass_reduction_debuff",
				find_value_type = "buff_template",
				path = {
					"max_stacks",
				},
			},
		},
	},
	buffs = {
		weapon_trait_bespoke_maul_2h_p1_hit_mass_reduction_in_special_smoke = {
			{
				target_buff_data = {
					num_stacks_on_proc = 1,
				},
			},
			{
				target_buff_data = {
					num_stacks_on_proc = 2,
				},
			},
			{
				target_buff_data = {
					num_stacks_on_proc = 3,
				},
			},
			{
				target_buff_data = {
					num_stacks_on_proc = 4,
				},
			},
		},
	},
}

return templates
