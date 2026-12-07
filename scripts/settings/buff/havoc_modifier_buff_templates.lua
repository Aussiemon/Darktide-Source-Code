-- chunkname: @scripts/settings/buff/havoc_modifier_buff_templates.lua

local BuffSettings = require("scripts/settings/buff/buff_settings")
local buff_stat_buffs = BuffSettings.stat_buffs
local templates = {}

table.make_unique(templates)

local DEFAULT_TIERED_BASE_TEMPLATE = {
	class_name = "buff",
	predicted = false,
}

local function _add_tiered_stat_buff_templates(name_format, values_by_stat, optional_base_template)
	local num_tiers

	for stat_name, values in pairs(values_by_stat) do
		num_tiers = num_tiers or #values
	end

	for tier = 1, num_tiers do
		local stat_buffs = {}

		for stat_name, values in pairs(values_by_stat) do
			stat_buffs[buff_stat_buffs[stat_name]] = values[tier]
		end

		local template = table.clone(optional_base_template or DEFAULT_TIERED_BASE_TEMPLATE)

		template.stat_buffs = stat_buffs
		templates[string.format(name_format, tier)] = template
	end
end

_add_tiered_stat_buff_templates("havoc_rotten_armor_dr_%02d", {
	ranged_damage_taken_multiplier = {
		0.25,
		0.5,
		0.75,
		1,
		1.25,
	},
	melee_damage_taken_multiplier = {
		0.25,
		0.5,
		0.75,
		1,
		1.25,
	},
})
_add_tiered_stat_buff_templates("havoc_melee_attack_speed_%02d", {
	melee_attack_speed = {
		0.2,
		0.35,
		0.5,
		0.75,
		1,
	},
})
_add_tiered_stat_buff_templates("havoc_ranged_attack_speed_%02d", {
	ranged_attack_speed = {
		0.1,
		0.15,
		0.2,
		0.25,
		0.3,
	},
	minion_num_shots_modifier = {
		1.25,
		1.5,
		1.75,
		2,
		2.25,
	},
})
_add_tiered_stat_buff_templates("havoc_melee_permanent_damage_%02d", {
	permanent_damage_ratio = {
		0.1,
		0.15,
		0.2,
		0.25,
		0.3,
	},
})
_add_tiered_stat_buff_templates("havoc_toughness_modifier_%d", {
	toughness = {
		-10,
		-15,
		-30,
		-40,
		-45,
	},
})
_add_tiered_stat_buff_templates("havoc_toughness_regen_modifier_%d", {
	toughness_regen_rate_modifier = {
		-0.15,
		-0.2,
		-0.3,
		-0.4,
		-0.5,
	},
})
_add_tiered_stat_buff_templates("havoc_health_modifier_%d", {
	max_health_modifier = {
		-0.15,
		-0.2,
		-0.25,
		-0.3,
		-0.35,
	},
})
_add_tiered_stat_buff_templates("havoc_knocked_down_health_modifier_%d", {
	knocked_down_health_modifier = {
		0.2,
		0.4,
		0.6,
		0.8,
		1,
	},
})
_add_tiered_stat_buff_templates("havoc_vent_speed_reduction_%d", {
	vent_warp_charge_speed = {
		1.15,
		1.35,
		1.5,
		1.75,
		1.85,
	},
})

templates.havoc_increased_cd_1 = {
	class_name = "buff",
	predicted = false,
	stat_buffs = {
		[buff_stat_buffs.combat_ability_resource_cost_per_use_modifier] = 0.05,
	},
}

local POSITIVE_GRENADE_BUFF_BASE_TEMPLATE = {
	class_name = "buff",
	predicted = false,
}

_add_tiered_stat_buff_templates("havoc_positive_grenade_buff_%d", {
	extra_max_amount_of_grenades = {
		1,
		1,
		2,
		2,
		3,
	},
	warp_charge_amount_smite = {
		0.2,
		0.3,
		0.4,
		0.5,
		0.6,
	},
}, POSITIVE_GRENADE_BUFF_BASE_TEMPLATE)
_add_tiered_stat_buff_templates("havoc_positive_weakspot_%02d", {
	weakspot_damage = {
		0.1,
		0.2,
		0.3,
		0.4,
		0.5,
	},
})
_add_tiered_stat_buff_templates("havoc_positive_stamina_%02d", {
	stamina_modifier = {
		1,
		2,
		3,
		4,
		5,
	},
})
_add_tiered_stat_buff_templates("havoc_positive_reload_speed_%d", {
	reload_speed = {
		0.05,
		0.1,
		0.15,
		0.2,
		0.25,
	},
})
_add_tiered_stat_buff_templates("havoc_positive_critical_chance_%d", {
	critical_strike_chance = {
		0.04,
		0.08,
		0.12,
		0.16,
		0.2,
	},
})
_add_tiered_stat_buff_templates("havoc_positive_movement_speed_%d", {
	movement_speed = {
		0.03,
		0.06,
		0.09,
		0.12,
		0.15,
	},
})
_add_tiered_stat_buff_templates("havoc_positive_attack_speed_%d", {
	melee_attack_speed = {
		0.03,
		0.06,
		0.09,
		0.12,
		0.15,
	},
	ranged_attack_speed = {
		0.03,
		0.06,
		0.09,
		0.12,
		0.15,
	},
})

return templates
