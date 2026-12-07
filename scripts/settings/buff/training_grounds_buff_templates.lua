-- chunkname: @scripts/settings/buff/training_grounds_buff_templates.lua

local BuffSettings = require("scripts/settings/buff/buff_settings")
local keywords = BuffSettings.keywords
local buff_proc_events = BuffSettings.proc_events
local stat_buffs = BuffSettings.stat_buffs
local templates = {}

table.make_unique(templates)

templates.tg_player_unperceivable = {
	class_name = "buff",
	predicted = false,
	keywords = {
		keywords.unperceivable,
	},
}
templates.tg_minion_unperceivable = {
	class_name = "buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	keywords = {
		keywords.unperceivable,
	},
}
templates.tg_no_aura_radius = {
	class_name = "buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	stat_buffs = {
		coherency_radius_multiplier = 0,
	},
}
templates.tg_health_station_scenario_corruption = {
	class_name = "buff",
	predicted = false,
}
templates.tg_player_resist_death = {
	class_name = "buff",
	predicted = false,
	keywords = {
		keywords.resist_death,
	},
}
templates.tg_player_nerfed_damage = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.damage] = -0.95,
	},
}
templates.tg_player_on_dodge_tutorial = {
	class_name = "proc_buff",
	predicted = false,
	proc_events = {
		[buff_proc_events.on_successful_dodge] = 1,
	},
	proc_func = function (params, template_data, template_context)
		Managers.event:trigger("tg_on_successful_dodge")
	end,
}
templates.tg_player_on_ranged_dodge_tutorial = {
	class_name = "proc_buff",
	predicted = false,
	proc_events = {
		[buff_proc_events.on_ranged_dodge] = 1,
	},
	proc_func = function (params, template_data, template_context)
		Managers.event:trigger("tg_on_successful_dodge")
	end,
}
templates.tg_on_combat_ability_hook = {
	class_name = "proc_buff",
	predicted = false,
	proc_events = {
		[buff_proc_events.on_combat_ability] = 1,
	},
	proc_func = function (params, template_data, template_context)
		Managers.event:trigger("tg_on_combat_ability", params)
	end,
}
templates.tg_maintain_high_ability_resource = {
	class_name = "proc_buff",
	predicted = false,
	proc_events = {
		[buff_proc_events.on_combat_ability_resource_consumed] = 1,
		[buff_proc_events.on_grenade_ability_resource_consumed] = 1,
	},
	proc_func = function (params, template_data, template_context)
		template_data.reset_abilities_in = 4
	end,
	update_func = function (template_data, template_context, dt, t)
		if template_data.reset_abilities_in then
			template_data.reset_abilities_in = template_data.reset_abilities_in - dt

			if template_data.reset_abilities_in < 0 then
				template_data.reset_abilities_in = nil

				local ability_extension = ScriptUnit.extension(template_context.unit, "ability_system")
				local ignore_stat_buffs = true
				local skip_restored_proc_event = true

				ability_extension:restore_ability_resource_percentage("combat_ability", 1, ignore_stat_buffs, skip_restored_proc_event)
			end
		end
	end,
}
templates.tg_on_ammo_consumed_hook = {
	class_name = "proc_buff",
	predicted = false,
	proc_events = {
		[buff_proc_events.on_ammo_consumed] = 1,
	},
	proc_func = function (params, template_data, template_context)
		Managers.event:trigger("tg_on_ammo_consumed", params)
	end,
}
templates.tg_player_short_ability_cooldown = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.combat_ability_resource_cost_per_use_modifier] = -0.6,
	},
}
templates.tg_player_remove_one_combat_ability_charge = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.ability_extra_charges] = -1,
	},
}
templates.tg_player_remove_two_combat_ability_charge = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.ability_extra_charges] = -2,
	},
}
templates.tg_increased_coherency_veteran = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.toughness_regen_rate_modifier] = 25,
	},
}
templates.tg_increased_coherency_ogryn = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.toughness_regen_rate_modifier] = 12,
	},
}
templates.tg_increased_coherency_zealot = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.toughness_regen_rate_modifier] = 7,
	},
}
templates.tg_increased_coherency_psyker = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.toughness_regen_rate_modifier] = 7,
	},
}
templates.tg_increased_coherency = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.toughness_regen_rate_modifier] = 10,
	},
}
templates.tg_no_coherency = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[stat_buffs.toughness_regen_rate_modifier] = 0,
	},
}
templates.tg_no_overcharge = {
	class_name = "buff",
	predicted = false,
	keywords = {
		keywords.psychic_fortress,
	},
}

return templates
