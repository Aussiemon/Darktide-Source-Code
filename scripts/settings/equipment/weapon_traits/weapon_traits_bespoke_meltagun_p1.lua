-- chunkname: @scripts/settings/equipment/weapon_traits/weapon_traits_bespoke_meltagun_p1.lua

local BuffSettings = require("scripts/settings/buff/buff_settings")
local templates = {}

table.make_unique(templates)

local stat_buffs = BuffSettings.stat_buffs
local proc_events = BuffSettings.proc_events

templates.weapon_trait_bespoke_meltagun_p1_faster_reload_on_empty_clip = {
	format_values = {
		reload_speed = {
			format_type = "percentage",
			prefix = "+",
			find_value = {
				buff_template_name = "weapon_trait_bespoke_meltagun_p1_faster_reload_on_empty_clip",
				find_value_type = "trait_override",
				path = {
					"stat_buffs",
					stat_buffs.reload_speed,
				},
			},
		},
	},
	buffs = {
		weapon_trait_bespoke_meltagun_p1_faster_reload_on_empty_clip = {
			{
				stat_buffs = {
					[stat_buffs.reload_speed] = 0.15,
				},
			},
			{
				stat_buffs = {
					[stat_buffs.reload_speed] = 0.2,
				},
			},
			{
				stat_buffs = {
					[stat_buffs.reload_speed] = 0.25,
				},
			},
			{
				stat_buffs = {
					[stat_buffs.reload_speed] = 0.3,
				},
			},
		},
	},
}
templates.weapon_trait_bespoke_meltagun_p1_chance_to_explode_elites_on_kill = {
	format_values = {
		proc_chance = {
			format_type = "percentage",
			find_value = {
				buff_template_name = "weapon_trait_bespoke_meltagun_p1_chance_to_explode_elites_on_kill",
				find_value_type = "trait_override",
				path = {
					"proc_events",
					proc_events.on_kill,
				},
			},
		},
	},
	buffs = {
		weapon_trait_bespoke_meltagun_p1_chance_to_explode_elites_on_kill = {
			{
				proc_events = {
					[proc_events.on_kill] = 0.14,
				},
			},
			{
				proc_events = {
					[proc_events.on_kill] = 0.16,
				},
			},
			{
				proc_events = {
					[proc_events.on_kill] = 0.18,
				},
			},
			{
				proc_events = {
					[proc_events.on_kill] = 0.2,
				},
			},
		},
	},
}
templates.weapon_trait_bespoke_meltagun_p1_increased_sprint_speed = {
	format_values = {
		stamina = {
			format_type = "percentage",
			find_value = {
				buff_template_name = "weapon_trait_bespoke_meltagun_p1_increased_sprint_speed",
				find_value_type = "trait_override",
				path = {
					"conditional_threshold",
				},
			},
		},
	},
	buffs = {
		weapon_trait_bespoke_meltagun_p1_increased_sprint_speed = {
			{
				conditional_threshold = 0.7,
			},
			{
				conditional_threshold = 0.6,
			},
			{
				conditional_threshold = 0.5,
			},
			{
				conditional_threshold = 0.45,
			},
		},
	},
}
templates.weapon_trait_bespoke_meltagun_p1_toughness_on_close_range_kills = {
	format_values = {
		toughness = {
			format_type = "percentage",
			prefix = "+",
			find_value = {
				buff_template_name = "weapon_trait_bespoke_meltagun_p1_toughness_on_close_range_kills",
				find_value_type = "trait_override",
				path = {
					"toughness_fixed_percentage",
				},
			},
		},
	},
	buffs = {
		weapon_trait_bespoke_meltagun_p1_toughness_on_close_range_kills = {
			{
				toughness_fixed_percentage = 0.045,
			},
			{
				toughness_fixed_percentage = 0.05,
			},
			{
				toughness_fixed_percentage = 0.055,
			},
			{
				toughness_fixed_percentage = 0.06,
			},
		},
	},
}
templates.weapon_trait_bespoke_meltagun_p1_toughness_on_elite_kills = {
	format_values = {
		toughness = {
			format_type = "percentage",
			prefix = "+",
			find_value = {
				buff_template_name = "weapon_trait_bespoke_meltagun_p1_toughness_on_elite_kills",
				find_value_type = "trait_override",
				path = {
					"toughness_fixed_percentage",
				},
			},
		},
	},
	buffs = {
		weapon_trait_bespoke_meltagun_p1_toughness_on_elite_kills = {
			{
				toughness_fixed_percentage = 0.1,
			},
			{
				toughness_fixed_percentage = 0.12,
			},
			{
				toughness_fixed_percentage = 0.14,
			},
			{
				toughness_fixed_percentage = 0.16,
			},
		},
	},
}
templates.weapon_trait_bespoke_meltagun_p1_consecutive_hits_increases_ranged_power = {
	format_values = {
		power = {
			format_type = "percentage",
			prefix = "+",
			find_value = {
				buff_template_name = "weapon_trait_bespoke_meltagun_p1_consecutive_hits_increases_ranged_power_parent",
				find_value_type = "trait_override",
				path = {
					"stat_buffs",
					stat_buffs.ranged_power_level_modifier,
				},
			},
		},
		hit = {
			format_type = "number",
			find_value = {
				buff_template_name = "weapon_trait_bespoke_meltagun_p1_consecutive_hits_increases_ranged_power_parent",
				find_value_type = "trait_override",
				path = {
					"number_of_hits_per_stack",
				},
			},
		},
		time = {
			format_type = "number",
			find_value = {
				buff_template_name = "weapon_trait_bespoke_meltagun_p1_consecutive_hits_increases_ranged_power_parent",
				find_value_type = "trait_override",
				path = {
					"child_duration",
				},
			},
		},
		stacks = {
			format_type = "number",
			find_value = {
				buff_template_name = "weapon_trait_bespoke_meltagun_p1_consecutive_hits_increases_ranged_power_parent",
				find_value_type = "trait_override",
				path = {
					"child_max_stacks",
				},
			},
		},
	},
	buffs = {
		weapon_trait_bespoke_meltagun_p1_consecutive_hits_increases_ranged_power_parent = {
			{
				child_duration = 2,
				child_max_stacks = 5,
				number_of_hits_per_stack = 25,
				stat_buffs = {
					[stat_buffs.ranged_power_level_modifier] = 0.015,
				},
			},
			{
				child_duration = 2,
				child_max_stacks = 5,
				number_of_hits_per_stack = 25,
				stat_buffs = {
					[stat_buffs.ranged_power_level_modifier] = 0.025,
				},
			},
			{
				child_duration = 2,
				child_max_stacks = 5,
				number_of_hits_per_stack = 25,
				stat_buffs = {
					[stat_buffs.ranged_power_level_modifier] = 0.03,
				},
			},
			{
				child_duration = 2,
				child_max_stacks = 5,
				number_of_hits_per_stack = 25,
				stat_buffs = {
					[stat_buffs.ranged_power_level_modifier] = 0.04,
				},
			},
		},
	},
}
templates.weapon_trait_bespoke_meltagun_p1_reload_speed_on_slide = {
	format_values = {
		reload_speed = {
			format_type = "percentage",
			prefix = "+",
			find_value = {
				buff_template_name = "weapon_trait_bespoke_meltagun_p1_reload_speed_on_slide_parent",
				find_value_type = "trait_override",
				path = {
					"stat_buffs",
					stat_buffs.reload_speed,
				},
			},
		},
		time = {
			format_type = "number",
			find_value = {
				buff_template_name = "weapon_trait_bespoke_meltagun_p1_reload_speed_on_slide_parent",
				find_value_type = "trait_override",
				path = {
					"child_duration",
				},
			},
		},
		stacks = {
			format_type = "number",
			find_value = {
				buff_template_name = "weapon_trait_bespoke_meltagun_p1_reload_speed_on_slide_child",
				find_value_type = "buff_template",
				path = {
					"max_stacks",
				},
			},
		},
	},
	buffs = {
		weapon_trait_bespoke_meltagun_p1_reload_speed_on_slide_parent = {
			{
				child_duration = 4,
				stat_buffs = {
					[stat_buffs.reload_speed] = 0.07,
				},
			},
			{
				child_duration = 4,
				stat_buffs = {
					[stat_buffs.reload_speed] = 0.08,
				},
			},
			{
				child_duration = 4,
				stat_buffs = {
					[stat_buffs.reload_speed] = 0.09,
				},
			},
			{
				child_duration = 4,
				stat_buffs = {
					[stat_buffs.reload_speed] = 0.1,
				},
			},
		},
	},
}
templates.weapon_trait_bespoke_meltagun_p1_count_as_dodge_vs_ranged_on_weakspot = {
	format_values = {
		time = {
			format_type = "number",
			find_value = {
				buff_template_name = "weapon_trait_bespoke_meltagun_p1_count_as_dodge_vs_ranged_on_weakspot",
				find_value_type = "trait_override",
				path = {
					"active_duration",
				},
			},
		},
	},
	buffs = {
		weapon_trait_bespoke_meltagun_p1_count_as_dodge_vs_ranged_on_weakspot = {
			{
				active_duration = 0.7,
			},
			{
				active_duration = 0.9,
			},
			{
				active_duration = 1.2,
			},
			{
				active_duration = 1.5,
			},
		},
	},
}

return templates
