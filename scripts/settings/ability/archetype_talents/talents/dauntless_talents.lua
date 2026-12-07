-- chunkname: @scripts/settings/ability/archetype_talents/talents/dauntless_talents.lua

local BuffSettings = require("scripts/settings/buff/buff_settings")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local HealthSettings = require("scripts/settings/health/health_settings")
local PlayerAbilities = require("scripts/settings/ability/player_abilities/player_abilities")
local SpecialRulesSettings = require("scripts/settings/ability/special_rules_settings")
local TalentSettings = require("scripts/settings/talent/talent_settings")
local proc_events = BuffSettings.proc_events
local special_rules = SpecialRulesSettings.special_rules
local stat_buffs = BuffSettings.stat_buffs
local talent_settings = TalentSettings.dauntless
local keystone_talent_settings = talent_settings.keystones
local archetype_talents = {
	archetype = "dauntless",
	talents = {},
}
local math_round = math.round

math_round = math_round or function (value)
	if value >= 0 then
		return math.floor(value + 0.5)
	else
		return math.ceil(value - 0.5)
	end
end
archetype_talents.talents = {
	dauntless_dummy_combat_ability_pool = {
		description = "loc_dauntless_ability_prayer_desc",
		display_name = "loc_dauntless_ability_prayer_name",
		is_dummy_ability = true,
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_ability_dummy",
		name = "dauntless_dummy_combat_ability_pool",
		player_ability = {
			ability = PlayerAbilities.dauntless_dummy_ability_resource_pool,
		},
		format_values = {},
	},
	dauntless_dummy_grenade_ability_pool = {
		description = "loc_dauntless_ability_prayer_desc",
		display_name = "loc_dauntless_ability_prayer_name",
		is_dummy_ability = true,
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_ability_dummy",
		name = "dauntless_dummy_combat_ability_pool",
		player_ability = {
			ability = PlayerAbilities.dauntless_dummy_ability_resource_pool,
		},
		format_values = {},
	},
	dauntless_ability_prayer = {
		description = "loc_dauntless_ability_prayer_desc_02",
		display_name = "loc_dauntless_ability_prayer_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_prayer",
		name = "dauntless_ability_prayer",
		player_ability = {
			ability = PlayerAbilities.dauntless_prayer,
		},
		format_values = {
			radius = {
				format_type = "number",
				value = talent_settings.abilities.prayer.radius,
			},
			damage_reduction = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_prayer",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.damage_taken_multiplier,
					},
				},
				value_manipulation = function (value)
					return math_round((1 - value) * 100)
				end,
			},
			duration = {
				format_type = "number",
				value = talent_settings.abilities.prayer.duration,
			},
			faith_cost = {
				format_type = "number",
				value = talent_settings.abilities.prayer.faith_cost,
			},
		},
	},
	dauntless_ability_empowering_prayer = {
		description = "loc_dauntless_ability_empowering_prayer_desc_02",
		display_name = "loc_dauntless_ability_empowering_prayer_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_ability_prayer_empowering_prayer",
		name = "dauntless_ability_empowering_prayer",
		format_values = {
			ability = {
				format_type = "loc_string",
				value = "loc_dauntless_ability_prayer_name",
			},
			movement_speed = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.abilities.empowering_prayer.movement_speed,
				find_value = {
					buff_template_name = "dauntless_empowering_prayer",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.movement_speed,
					},
				},
			},
			duration = {
				format_type = "number",
				value = talent_settings.abilities.empowering_prayer.duration,
			},
		},
		special_rule = {
			identifier = {
				"dauntless_empowering_prayer",
			},
			special_rule_name = {
				special_rules.dauntless_empowering_prayer,
			},
		},
	},
	dauntless_ability_prayer_automatic = {
		description = "loc_dauntless_ability_prayer_automatic_desc",
		display_name = "loc_dauntless_ability_prayer_automatic_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_prayer",
		name = "dauntless_ability_prayer_automatic",
		format_values = {
			ability = {
				format_type = "loc_string",
				value = "loc_dauntless_ability_prayer_name",
			},
			max_uses = {
				format_type = "number",
				value = talent_settings.abilities.prayer_automatic.max_uses,
			},
		},
		passive = {
			buff_template_name = "dauntless_ability_prayer_automatic",
			identifier = "dauntless_ability_prayer_automatic",
		},
	},
	dauntless_ability_prayer_bubble = {
		description = "loc_dauntless_ability_prayer_bubble_desc",
		display_name = "loc_dauntless_ability_prayer_bubble_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_ability_prayer_bubble",
		name = "dauntless_ability_prayer_bubble",
		format_values = {
			ability = {
				format_type = "loc_string",
				value = "loc_dauntless_ability_prayer_name",
			},
			faith = {
				format_type = "percentage",
				value = talent_settings.abilities.prayer_bubble.restore_ability_resource_percentage,
			},
			max_faith = {
				format_type = "percentage",
				value = talent_settings.abilities.prayer_bubble.max_restore_ability_resource_percentage_per_prayer,
			},
		},
		passive = {
			buff_template_name = "dauntless_ability_prayer_bubble",
			identifier = "dauntless_ability_prayer_bubble",
		},
	},
	dauntless_ability_prayer_holy = {
		description = "loc_dauntless_ability_prayer_holy_desc",
		display_name = "loc_dauntless_ability_prayer_holy_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_ability_prayer_holy",
		name = "dauntless_ability_prayer_holy",
		special_rule = {
			identifier = {
				"dauntless_prayer_holy",
			},
			special_rule_name = {
				special_rules.dauntless_prayer_holy,
			},
		},
		format_values = {
			ability = {
				format_type = "loc_string",
				value = "loc_dauntless_ability_prayer_name",
			},
			holy = {
				format_type = "loc_string",
				value = "loc_term_glossary_dauntless_holy_debuff",
			},
			stacks = {
				format_type = "number",
				value = talent_settings.abilities.prayer_holy.stacks,
			},
			duration = {
				format_type = "number",
				value = talent_settings.abilities.prayer.duration + talent_settings.abilities.prayer_holy.extra_duration,
			},
			extra_duration = {
				format_type = "number",
				value = talent_settings.abilities.prayer_holy.extra_duration,
			},
		},
	},
	dauntless_ability_prayer_healing = {
		description = "loc_dauntless_ability_prayer_healing_desc",
		display_name = "loc_dauntless_ability_prayer_healing_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_ability_prayer_healing",
		name = "dauntless_ability_prayer_healing",
		special_rule = {
			identifier = {
				"dauntless_prayer_healing",
			},
			special_rule_name = {
				special_rules.dauntless_prayer_healing,
			},
		},
		passive = {
			buff_template_name = "dauntless_ability_prayer_healing_tracker",
			identifier = "dauntless_ability_prayer_healing_tracker",
		},
		format_values = {
			ability = {
				format_type = "loc_string",
				value = "loc_dauntless_ability_prayer_name",
			},
			revive_window = {
				format_type = "number",
				value = talent_settings.abilities.prayer_healing.revive_window,
			},
			damage_percentage = {
				format_type = "percentage",
				value = talent_settings.abilities.prayer_healing.damage_percentage,
			},
			damage_window = {
				format_type = "number",
				value = talent_settings.abilities.prayer_healing.damage_window,
			},
		},
	},
	dauntless_ability_buff_drone = {
		description = "loc_dauntless_ability_buff_drone_desc_02",
		display_name = "loc_dauntless_ability_buff_drone_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_buff_drone",
		name = "dauntless_ability_buff_drone",
		player_ability = {
			ability = PlayerAbilities.dauntless_buff_drone,
		},
		format_values = {
			range = {
				format_type = "number",
				value = talent_settings.abilities.buff_drone.proximity_check_params.proximity_radius * 2,
			},
			interval = {
				format_type = "number",
				value = talent_settings.abilities.buff_drone.pulse_interval_t,
				value_manipulation = function (value)
					return math.mround(value, 0.1)
				end,
			},
			charges = {
				format_type = "number",
				value = talent_settings.abilities.buff_drone.charges,
			},
			duration = {
				format_type = "number",
				value = talent_settings.abilities.buff_drone.duration,
			},
			faith_cost = {
				format_type = "number",
				value = talent_settings.abilities.buff_drone.faith_cost,
			},
		},
	},
	dauntless_ability_buff_drone_improved_life_time = {
		description = "loc_dauntless_ability_buff_drone_improved_life_time_desc",
		display_name = "loc_dauntless_ability_buff_drone_improved_life_time_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_buff_drone",
		name = "dauntless_ability_buff_drone_improved_life_time",
		format_values = {
			ability = {
				format_type = "loc_string",
				value = "loc_dauntless_ability_buff_drone_name",
			},
			duration = {
				format_type = "number",
				value = talent_settings.abilities.buff_drone.drone_improved_life_time.improved_duration,
			},
		},
		special_rule = {
			identifier = {
				"dauntless_buff_drone_improved_life_time",
			},
			special_rule_name = {
				special_rules.dauntless_buff_drone_improved_life_time,
			},
		},
	},
	dauntless_ability_buff_drone_holy = {
		description = "loc_dauntless_ability_buff_drone_holy_desc",
		display_name = "loc_dauntless_ability_buff_drone_holy_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_ability_buff_drone_holy",
		name = "dauntless_ability_buff_drone_holy",
		format_values = {
			ability = {
				format_type = "loc_string",
				value = "loc_dauntless_ability_buff_drone_name",
			},
			stacks = {
				format_type = "number",
				value = talent_settings.abilities.buff_drone.num_holy_stacks,
			},
			holy_debuff = {
				format_type = "loc_string",
				value = "loc_term_glossary_dauntless_holy_debuff",
			},
		},
		special_rule = {
			identifier = {
				"dauntless_ability_buff_drone_holy",
			},
			special_rule_name = {
				special_rules.dauntless_buff_drone_holy,
			},
		},
	},
	dauntless_ability_buff_drone_brittleness = {
		description = "loc_dauntless_ability_buff_drone_brittleness_desc",
		display_name = "loc_dauntless_ability_buff_drone_brittleness_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_ability_buff_drone_brittleness",
		name = "dauntless_ability_buff_drone_brittleness",
		format_values = {
			ability = {
				format_type = "loc_string",
				value = "loc_dauntless_ability_buff_drone_name",
			},
			stacks = {
				format_type = "number",
				value = talent_settings.abilities.buff_drone.num_rending_stacks,
			},
		},
		special_rule = {
			identifier = {
				"dauntless_ability_buff_drone_brittleness",
			},
			special_rule_name = {
				special_rules.dauntless_buff_drone_brittleness,
			},
		},
	},
	dauntless_ability_buff_drone_suppression = {
		description = "loc_dauntless_ability_buff_drone_suppression_desc",
		display_name = "loc_dauntless_ability_buff_drone_suppression_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_ability_buff_drone_suppression",
		name = "dauntless_ability_buff_drone_suppression",
		format_values = {
			ability = {
				format_type = "loc_string",
				value = "loc_dauntless_ability_buff_drone_name",
			},
			range = {
				format_type = "number",
				value = talent_settings.abilities.buff_drone.suppression_settings.distance,
			},
		},
		special_rule = {
			identifier = {
				"dauntless_ability_buff_drone_suppression",
			},
			special_rule_name = {
				special_rules.dauntless_buff_drone_suppression,
			},
		},
	},
	dauntless_ability_banner = {
		description = "loc_dauntless_ability_banner_desc",
		display_name = "loc_dauntless_ability_banner_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_banner",
		name = "dauntless_ability_banner",
		player_ability = {
			ability = PlayerAbilities.dauntless_banner,
		},
		format_values = {
			toughness = {
				format_type = "number",
				value = talent_settings.abilities.banner.buff_settings.max_toughness / talent_settings.abilities.banner.buff_settings.max_stacks,
			},
			interval = {
				format_type = "number",
				value = talent_settings.abilities.banner.buff_settings.interval,
				value_manipulation = function (value)
					return math.mround(value, 0.1)
				end,
			},
			max_toughness = {
				format_type = "number",
				prefix = "+",
				value = talent_settings.abilities.banner.buff_settings.max_toughness,
			},
			duration = {
				format_type = "number",
				value = talent_settings.abilities.banner.unit_settings.life_time,
			},
			faith_cost = {
				format_type = "number",
				value = talent_settings.abilities.banner.faith_cost,
			},
		},
	},
	dauntless_ability_banner_network = {
		description = "loc_dauntless_ability_banner_network_desc",
		display_name = "loc_dauntless_ability_banner_network_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_banner",
		name = "dauntless_ability_banner_network",
		special_rule = {
			identifier = {
				"dauntless_banner_network",
			},
			special_rule_name = {
				special_rules.dauntless_banner_network,
			},
		},
		format_values = {
			duration = {
				format_type = "number",
				value = talent_settings.abilities.banner.network_life_time_restored,
			},
		},
	},
	dauntless_ability_banner_shout = {
		description = "loc_dauntless_ability_banner_shout_desc",
		display_name = "loc_dauntless_ability_banner_shout_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_ability_banner_shout",
		name = "dauntless_ability_banner_shout",
		special_rule = {
			identifier = {
				"dauntless_banner_shout",
			},
			special_rule_name = {
				special_rules.dauntless_banner_shout,
			},
		},
		format_values = {
			holy = {
				format_type = "loc_string",
				value = "loc_term_glossary_dauntless_holy_debuff",
			},
			stacks = {
				format_type = "number",
				value = talent_settings.abilities.banner.shout.buff_settings.stacks_to_add,
			},
		},
	},
	dauntless_ability_banner_vs_monsters = {
		description = "loc_dauntless_ability_banner_vs_monsters_desc",
		display_name = "loc_dauntless_ability_banner_vs_monsters_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_banner",
		name = "dauntless_ability_banner_vs_monsters",
		passive = {
			buff_template_name = "dauntless_ability_banner_vs_monsters",
			identifier = "dauntless_ability_banner_vs_monsters",
		},
		format_values = {
			ability = {
				format_type = "loc_string",
				value = "loc_dauntless_ability_banner_name",
			},
			damage_taken = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.abilities.banner.vs_monsters.damage_taken,
				value_manipulation = function (value)
					return math_round((value - 1) * 100)
				end,
			},
			extra_damage_taken = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.abilities.banner.vs_monsters.extra_damage_taken,
				value_manipulation = function (value)
					return math_round((value - 1) * 100)
				end,
			},
			range = {
				format_type = "number",
				value = talent_settings.abilities.banner.vs_monsters.range,
			},
		},
	},
	dauntless_ability_banner_faith_return = {
		description = "loc_dauntless_ability_banner_faith_return_desc",
		display_name = "loc_dauntless_ability_banner_faith_return_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_banner",
		name = "dauntless_ability_banner_faith_return",
		special_rule = {
			identifier = "dauntless_banner_returns_faith_on_damage_taken",
			special_rule_name = special_rules.dauntless_banner_returns_faith_on_damage_taken,
		},
		format_values = {
			ability = {
				format_type = "loc_string",
				value = "loc_dauntless_ability_banner_name",
			},
			faith_regen = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_ability_banner_faith_return_effect",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.combat_ability_resource_regen_modifier,
					},
				},
			},
			duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_ability_banner_faith_return_effect",
					find_value_type = "buff_template",
					path = {
						"duration",
					},
				},
			},
		},
	},
	dauntless_ability_holy_grenade = {
		description = "loc_dauntless_ability_holy_grenade_desc_02",
		display_name = "loc_dauntless_ability_holy_grenade_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_holy_grenade",
		name = "dauntless_ability_holy_grenade",
		player_ability = {
			ability = PlayerAbilities.dauntless_holy_grenade,
		},
		format_values = {
			duration = {
				format_type = "number",
				value = talent_settings.abilities.holy_grenade.duration,
			},
			holy_debuff = {
				format_type = "loc_string",
				value = "loc_term_glossary_dauntless_holy_debuff",
			},
			max_stacks = {
				format_type = "number",
				value = talent_settings.abilities.holy_grenade.max_stacks,
			},
			stacks = {
				format_type = "number",
				value = talent_settings.abilities.holy_grenade.stacks_to_add,
			},
			interval = {
				format_type = "number",
				value = talent_settings.abilities.holy_grenade.interval,
			},
			faith_cost = {
				format_type = "number",
				value = talent_settings.abilities.holy_grenade.faith_cost,
			},
		},
	},
	dauntless_ability_holy_grenade_cleanse = {
		description = "loc_dauntless_ability_holy_grenade_cleanse_desc",
		display_name = "loc_dauntless_ability_holy_grenade_cleanse_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_ability_holy_grenade_cleanse",
		name = "dauntless_ability_holy_grenade_cleanse",
		format_values = {
			corruption = {
				format_type = "number",
				value = talent_settings.abilities.holy_grenade.total_corruption_healed,
			},
			duration = {
				format_type = "number",
				value = talent_settings.abilities.holy_grenade.corruption_heal_duration,
			},
		},
		special_rule = {
			identifier = {
				"dauntless_holy_grenade_cleanse",
			},
			special_rule_name = {
				special_rules.dauntless_holy_grenade_cleanse,
			},
		},
	},
	dauntless_ability_holy_grenade_smoke = {
		description = "loc_dauntless_ability_holy_grenade_smoke_desc",
		display_name = "loc_dauntless_ability_holy_grenade_smoke_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_ability_holy_grenade_smoke",
		name = "dauntless_ability_holy_grenade_smoke",
		special_rule = {
			identifier = {
				"dauntless_holy_grenade_smoke",
			},
			special_rule_name = {
				special_rules.dauntless_holy_grenade_smoke,
			},
		},
	},
	dauntless_ability_holy_grenade_condemning = {
		description = "loc_dauntless_ability_holy_grenade_condemning_desc",
		display_name = "loc_dauntless_ability_holy_grenade_condemning_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_ability_holy_grenade_condemning",
		name = "dauntless_ability_holy_grenade_condemning",
		format_values = {
			ability = {
				format_type = "loc_string",
				value = "loc_dauntless_ability_holy_grenade_name",
			},
			damage_increase = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.abilities.holy_grenade.condemning_damage_increase,
			},
			stagger_increase = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.abilities.holy_grenade.condemning_stagger_increase,
			},
		},
		passive = {
			buff_template_name = "dauntless_ability_holy_grenade_condemning",
			identifier = "dauntless_ability_holy_grenade_condemning",
		},
	},
	dauntless_ability_syringe = {
		description = "loc_dauntless_ability_syringe_desc",
		display_name = "loc_dauntless_ability_syringe_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_syringe",
		name = "dauntless_ability_syringe",
		player_ability = {
			ability = PlayerAbilities.dauntless_syringe,
		},
		format_values = {
			health_restored = {
				format_type = "number",
				value = talent_settings.abilities.syringe.golden_health_amount,
			},
			self_health_restored = {
				format_type = "number",
				value = talent_settings.abilities.syringe.golden_health_amount * talent_settings.abilities.syringe.self_heal_multiplier,
			},
			grace_time = {
				format_type = "number",
				value = HealthSettings.golden_health.decay_grace_time,
			},
			decay_amount = {
				format_type = "number",
				value = HealthSettings.golden_health.decay_amount,
			},
			decay_rate = {
				format_type = "number",
				value = HealthSettings.golden_health.decay_interval,
			},
			faith_cost = {
				format_type = "number",
				value = talent_settings.abilities.syringe.faith_cost,
			},
		},
	},
	dauntless_ability_syringe_dash = {
		description = "loc_dauntless_ability_syringe_dash_desc",
		display_name = "loc_dauntless_ability_syringe_dash_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_ability_syringe_dash",
		name = "dauntless_ability_syringe_dash",
		format_values = {
			ability = {
				format_type = "loc_string",
				value = "loc_dauntless_ability_syringe_name",
			},
		},
		special_rule = {
			identifier = {
				"allow_dash",
			},
			special_rule_name = {
				special_rules.allow_dash,
			},
		},
	},
	dauntless_ability_syringe_group_heal = {
		description = "loc_dauntless_ability_syringe_group_heal_desc",
		display_name = "loc_dauntless_ability_syringe_group_heal_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_ability_syringe_group_heal",
		name = "dauntless_ability_syringe_group_heal",
		format_values = {
			ability = {
				format_type = "loc_string",
				value = "loc_dauntless_ability_syringe_name",
			},
			range = {
				format_type = "number",
				value = talent_settings.abilities.syringe_group_heal.radius,
			},
			golden_health = {
				format_type = "number",
				value = talent_settings.abilities.syringe.golden_health_amount * talent_settings.abilities.syringe_group_heal.group_heal_multiplier,
			},
		},
		special_rule = {
			identifier = {
				"dauntless_syringe_group_heal",
			},
			special_rule_name = {
				special_rules.dauntless_syringe_group_heal,
			},
		},
	},
	dauntless_ability_syringe_cleanse = {
		description = "loc_dauntless_ability_syringe_cleanse_desc",
		display_name = "loc_dauntless_ability_syringe_cleanse_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_ability_syringe_cleanse",
		name = "dauntless_ability_syringe_cleanse",
		format_values = {
			ability = {
				format_type = "loc_string",
				value = "loc_dauntless_ability_syringe_name",
			},
			corruption = {
				format_type = "number",
				value = talent_settings.abilities.syringe_cleanse.corruption_heal_amount,
			},
			duration = {
				format_type = "number",
				value = talent_settings.abilities.syringe_cleanse.duration,
			},
		},
		special_rule = {
			identifier = {
				"dauntless_syringe_cleanse",
			},
			special_rule_name = {
				special_rules.dauntless_syringe_cleanse,
			},
		},
	},
	dauntless_ability_whip = {
		description = "loc_dauntless_ability_whip_desc",
		display_name = "loc_dauntless_ability_whip_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_whip",
		name = "dauntless_ability_whip",
		player_ability = {
			ability = PlayerAbilities.dauntless_whip,
		},
		format_values = {
			shock_duration = {
				format_type = "number",
				value = talent_settings.abilities.whip.shocking.duration,
			},
			faith_cost = {
				format_type = "number",
				value = talent_settings.abilities.whip.faith_cost,
			},
		},
	},
	dauntless_ability_whip_upgraded = {
		description = "loc_dauntless_ability_whip_upgraded_desc",
		display_name = "loc_dauntless_ability_whip_upgraded_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_whip",
		name = "dauntless_ability_whip_upgraded",
		player_ability = {
			ability = PlayerAbilities.dauntless_whip,
		},
		format_values = {
			ability = {
				format_type = "loc_string",
				value = "loc_dauntless_ability_whip_name",
			},
			increased_shock_duration = {
				format_type = "number",
				value = 999,
			},
		},
		special_rule = {
			identifier = {
				"dauntless_ability_whip_shocked_upgrade",
			},
			special_rule_name = {
				special_rules.dauntless_ability_whip_shocked_upgrade,
			},
		},
	},
	dauntless_ability_whip_allies = {
		description = "loc_dauntless_ability_whip_allies_desc",
		display_name = "loc_dauntless_ability_whip_allies_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_ability_whip_allies",
		name = "dauntless_ability_whip_allies",
		format_values = {
			ability = {
				format_type = "loc_string",
				value = "loc_dauntless_ability_whip_name",
			},
			attack_speed = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_ally_hit_by_whip",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.attack_speed,
					},
				},
			},
			stamina_regeneration_modifier = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_ally_hit_by_whip",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.stamina_regeneration_modifier,
					},
				},
			},
			max_stacks = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_ally_hit_by_whip",
					find_value_type = "buff_template",
					path = {
						"max_stacks",
					},
				},
			},
			duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_ally_hit_by_whip",
					find_value_type = "buff_template",
					path = {
						"duration",
					},
				},
			},
		},
		special_rule = {
			identifier = {
				"dauntless_ally_hit_by_whip",
			},
			special_rule_name = {
				special_rules.dauntless_ally_hit_by_whip,
			},
		},
	},
	dauntless_ability_whip_brittleness = {
		description = "loc_dauntless_ability_whip_brittleness_desc",
		display_name = "loc_dauntless_ability_whip_brittleness_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_whip",
		name = "dauntless_ability_whip_brittleness",
		format_values = {
			stacks = {
				format_type = "number",
				value = talent_settings.abilities.whip_rending.stacks,
			},
		},
		special_rule = {
			identifier = {
				"dauntless_ability_whip_brittleness",
			},
			special_rule_name = {
				special_rules.dauntless_ability_whip_brittleness,
			},
		},
	},
	dauntless_ability_whip_holy_debuff = {
		description = "loc_dauntless_ability_whip_holy_debuff_desc",
		display_name = "loc_dauntless_ability_whip_holy_debuff_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_ability_whip_holy_debuff",
		name = "dauntless_ability_whip_holy_debuff",
		format_values = {
			holy = {
				format_type = "loc_string",
				value = "loc_term_glossary_dauntless_holy_debuff",
			},
			stacks = {
				format_type = "number",
				value = talent_settings.abilities.whip_holy.stacks,
			},
		},
		special_rule = {
			identifier = {
				"dauntless_ability_whip_holy_debuff",
			},
			special_rule_name = {
				special_rules.dauntless_ability_whip_holy_debuff,
			},
		},
	},
	dauntless_ability_whip_climbing_return = {
		description = "loc_dauntless_ability_whip_climbing_return_desc",
		display_name = "loc_dauntless_ability_whip_climbing_return_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_whip",
		name = "dauntless_ability_whip_climbing_return",
		passive = {
			buff_template_name = "dauntless_ability_whip_climbing_return",
			identifier = "dauntless_ability_whip_climbing_return",
		},
		format_values = {
			duration = {
				format_type = "number",
				value = talent_settings.abilities.whip_climbing_return.duration,
			},
			max_stacks = {
				format_type = "number",
				value = talent_settings.abilities.whip_climbing_return.max_stacks,
			},
			strength = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.abilities.whip_climbing_return.power_level_modifier,
			},
		},
	},
	dauntless_ability_whip_focused_attacks = {
		description = "loc_dauntless_ability_whip_focused_attacks_desc",
		display_name = "loc_dauntless_ability_whip_focused_attacks_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_ability_whip_focused_attacks",
		name = "dauntless_ability_whip_focused_attacks",
		format_values = {
			ability = {
				format_type = "loc_string",
				value = "loc_dauntless_ability_whip_name",
			},
			bleed_stacks = {
				format_type = "number",
				value = talent_settings.abilities.whip_focused_attacks.stacks,
			},
		},
		special_rule = {
			identifier = {
				"dauntless_ability_whip_focused_attacks",
			},
			special_rule_name = {
				special_rules.dauntless_ability_whip_focused_attacks,
			},
		},
	},
	dauntless_ability_whip_replenish_toughness = {
		description = "loc_dauntless_ability_whip_replenish_toughness_desc",
		display_name = "loc_dauntless_ability_whip_replenish_toughness_name",
		large_icon = "content/ui/textures/icons/talents/dauntless/dauntless_ability_whip_replenish_toughness",
		name = "dauntless_ability_whip_replenish_toughness",
		format_values = {
			ability = {
				format_type = "loc_string",
				value = "loc_dauntless_ability_whip_name",
			},
			toughness = {
				format_type = "percentage",
				value = talent_settings.abilities.whip_replenish_toughness.toughness_percent_per_hit,
			},
			max_toughness = {
				format_type = "percentage",
				value = talent_settings.abilities.whip_replenish_toughness.max_toughness_percent,
			},
		},
		special_rule = {
			identifier = {
				"dauntless_ability_whip_replenish_toughness",
			},
			special_rule_name = {
				special_rules.dauntless_ability_whip_replenish_toughness,
			},
		},
	},
	dauntless_aura_base = {
		description = "loc_dauntless_aura_base_desc",
		display_name = "loc_dauntless_aura_base_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_aura_base",
		name = "dauntless_aura_base",
		passive = {
			buff_template_name = "dauntless_aura_global_handler",
			identifier = "dauntless_aura_global_handler",
		},
		coherency = {
			buff_template_name = "dauntless_aura",
			identifier = "dauntless_aura",
			is_aura = true,
			priority = 1,
		},
		format_values = {
			wound = {
				format_type = "number",
				prefix = "+",
				value = talent_settings.aura.wounds_added,
			},
			health = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_aura",
					find_value_type = "buff_template",
					path = {
						"heal_amount",
					},
				},
			},
			heal_percentage = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_aura",
					find_value_type = "buff_template",
					path = {
						"heal_percentage",
					},
				},
			},
			interval = {
				format_type = "number",
				num_decimals = 1,
				find_value = {
					buff_template_name = "dauntless_aura",
					find_value_type = "buff_template",
					path = {
						"interval",
					},
				},
			},
			martyrdom = {
				format_type = "loc_string",
				value = "loc_talent_zealot_martyrdom",
			},
		},
	},
	dauntless_aura_base_02 = {
		description = "loc_dauntless_aura_heal_recent_damage_desc",
		display_name = "loc_dauntless_aura_base_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_aura_base",
		name = "dauntless_aura_base_02",
		passive = {
			buff_template_name = "dauntless_aura_global_handler",
			identifier = "dauntless_aura_global_handler",
		},
		coherency = {
			buff_template_name = "dauntless_aura_heal_recent_damage",
			identifier = "dauntless_aura_heal_recent_damage",
			is_aura = true,
			priority = 1,
		},
		format_values = {
			wound = {
				format_type = "number",
				prefix = "+",
				value = talent_settings.aura.wounds_added,
			},
			heal_percentage = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_aura_heal_recent_damage",
					find_value_type = "buff_template",
					path = {
						"heal_percentage",
					},
				},
			},
			duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_aura_heal_recent_damage",
					find_value_type = "buff_template",
					path = {
						"heal_duration",
					},
				},
			},
		},
	},
	dauntless_aura_base_03 = {
		description = "loc_dauntless_aura_corruption_benefits_desc",
		display_name = "loc_dauntless_aura_base_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_aura_base",
		name = "dauntless_aura_base_03",
		passive = {
			buff_template_name = "dauntless_aura_global_handler",
			identifier = "dauntless_aura_global_handler",
		},
		coherency = {
			buff_template_name = "dauntless_aura_corruption_benefits",
			identifier = "dauntless_aura_corruption_benefits",
			is_aura = true,
			priority = 1,
		},
		format_values = {
			wound = {
				format_type = "number",
				prefix = "+",
				value = talent_settings.aura.wounds_added,
			},
			damage_resistance = {
				format_type = "percentage",
				value = talent_settings.aura_corruption_benefits.damage_taken_multiplier,
				value_manipulation = function (value)
					return math_round((1 - value) * 100)
				end,
			},
		},
	},
	dauntless_keystone_spell_slinger = {
		description = "loc_dauntless_keystone_spell_slinger_desc_03",
		display_name = "loc_dauntless_keystone_spell_slinger_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_keystone_spell_slinger",
		name = "dauntless_keystone_spell_slinger",
		passive = {
			buff_template_name = "dauntless_keystone_spell_slinger",
			identifier = "dauntless_keystone_spell_slinger",
		},
		format_values = {
			power_level_modifier = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_keystone_spell_slinger_attack_mode",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.power_level_modifier,
					},
				},
			},
			stamina_regeneration_modifier = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_keystone_spell_slinger_defense_mode",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.stamina_regeneration_modifier,
					},
				},
			},
			tdr = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_keystone_spell_slinger_defense_mode",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.toughness_damage_taken_multiplier,
					},
				},
				value_manipulation = function (value)
					return math_round((1 - value) * 100)
				end,
			},
			input_key_primary = {
				format_type = "input",
				input_action = "combat_ability_pressed",
			},
			input_key_secondary = {
				format_type = "input",
				input_action = "grenade_ability_pressed",
			},
		},
	},
	dauntless_keystone_spell_slinger_improved_attack_mode = {
		description = "loc_dauntless_keystone_spell_slinger_improved_attack_defence_modes_desc",
		display_name = "loc_dauntless_keystone_spell_slinger_improved_attack_mode_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_keystone_spell_slinger_improved_attack_mode",
		name = "dauntless_keystone_spell_slinger_improved_attack_mode",
		special_rule = {
			identifier = "dauntless_keystone_spell_slinger_improved_attack_mode",
			special_rule_name = special_rules.dauntless_keystone_spell_slinger_improved_attack_mode,
		},
		format_values = {
			damage = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_keystone_spell_slinger_attack_mode_gives_damage_against_monsters",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.damage_vs_monsters,
					},
				},
			},
			dr = {
				format_type = "percentage",
				prefix = "-",
				find_value = {
					buff_template_name = "dauntless_keystone_spell_slinger_defense_mode_gives_monster_damage_reduction",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.captain_damage_taken_multiplier,
					},
				},
				value_manipulation = function (value)
					return math_round((1 - value) * 100)
				end,
			},
		},
	},
	dauntless_keystone_spell_slinger_lingering_modes = {
		description = "loc_dauntless_keystone_spell_slinger_lingering_modes_desc",
		display_name = "loc_dauntless_keystone_spell_slinger_lingering_modes_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_keystone_spell_slinger_lingering_modes",
		name = "dauntless_keystone_spell_slinger_lingering_modes",
		special_rule = {
			identifier = "dauntless_keystone_spell_slinger_modes_lingering_on_exit",
			special_rule_name = special_rules.dauntless_keystone_spell_slinger_modes_lingering_on_exit,
		},
		format_values = {
			linger_time = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_keystone_spell_slinger",
					find_value_type = "buff_template",
					path = {
						"lingering_time",
					},
				},
			},
		},
	},
	dauntless_keystone_spell_slinger_shout_on_trigger = {
		description = "loc_dauntless_keystone_spell_slinger_shout_on_trigger_desc",
		display_name = "loc_dauntless_keystone_spell_slinger_shout_on_trigger_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_keystone_spell_slinger_shout_on_trigger",
		name = "dauntless_keystone_spell_slinger_shout_on_trigger",
		special_rule = {
			identifier = "dauntless_keystone_spell_slinger_shout_on_trigger",
			special_rule_name = special_rules.dauntless_keystone_spell_slinger_shout_on_trigger,
		},
		format_values = {},
	},
	dauntless_keystone_spell_slinger_tranquility_mode = {
		description = "loc_dauntless_keystone_spell_slinger_tranquility_mode_desc",
		display_name = "loc_dauntless_keystone_spell_slinger_tranquility_mode_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_keystone_spell_slinger_tranquility_mode",
		name = "dauntless_keystone_spell_slinger_tranquility_mode",
		special_rule = {
			identifier = "dauntless_keystone_spell_slinger_can_enter_tranquility_mode",
			special_rule_name = special_rules.dauntless_keystone_spell_slinger_can_enter_tranquility_mode,
		},
		format_values = {
			cooldown_reduction = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_keystone_spell_slinger_tranquility_mode",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.combat_ability_resource_regen_modifier,
					},
				},
			},
		},
	},
	dauntless_keystone_spell_slinger_empowered_modes = {
		description = "loc_dauntless_keystone_spell_slinger_empowered_modes_desc",
		display_name = "loc_dauntless_keystone_spell_slinger_empowered_modes_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_keystone_spell_slinger_empowered_modes",
		name = "dauntless_keystone_spell_slinger_empowered_modes",
		special_rule = {
			identifier = "dauntless_keystone_spell_slinger_empowered_modes_on_consecutive_use",
			special_rule_name = special_rules.dauntless_keystone_spell_slinger_empowered_modes_on_consecutive_use,
		},
		format_values = {
			duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_keystone_spell_slinger",
					find_value_type = "buff_template",
					path = {
						"empowered_time",
					},
				},
			},
		},
	},
	dauntless_keystone_spell_slinger_extra_ability_resource = {
		description = "loc_dauntless_keystone_spell_slinger_extra_ability_resource_desc",
		display_name = "loc_dauntless_keystone_spell_slinger_extra_ability_resource_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_keystone_spell_slinger_extra_ability_resource",
		name = "dauntless_keystone_spell_slinger_extra_ability_resource",
		passive = {
			buff_template_name = "dauntless_keystone_spell_slinger_extra_ability_resource",
			identifier = "dauntless_keystone_spell_slinger_extra_ability_resource",
		},
		format_values = {
			max_resource = {
				format_type = "number",
				prefix = "+",
				value = keystone_talent_settings.spell_slinger.extra_ability_resource.combat_ability_max_resource,
			},
		},
	},
	dauntless_keystone_radiance = {
		description = "loc_dauntless_keystone_radiance_alt_desc_02",
		display_name = "loc_dauntless_keystone_radiance_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_keystone_radiance_base",
		name = "dauntless_keystone_radiance",
		passive = {
			buff_template_name = "dauntless_keystone_radiance",
			identifier = "dauntless_keystone_radiance",
		},
		format_values = {
			damage_resistance = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_keystone_radiance_stack",
					find_value_type = "buff_template",
					path = {
						"damage_taken_multiplier_per_stack",
					},
				},
			},
			stacks = {
				format_type = "number",
				value = 1,
			},
			resource_regen = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_keystone_radiance_stack",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						"combat_ability_resource_regen_modifier",
					},
				},
			},
			duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_keystone_radiance",
					find_value_type = "buff_template",
					path = {
						"active_duration",
					},
				},
			},
			max_stacks = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_keystone_radiance",
					find_value_type = "buff_template",
					path = {
						"radiance_max_stacks",
					},
				},
			},
			resource_threshold = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_keystone_radiance",
					find_value_type = "buff_template",
					path = {
						"resource_consumed_to_proc",
					},
				},
			},
			stacks_consumed = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_keystone_radiance",
					find_value_type = "buff_template",
					path = {
						"stacks_consumed_on_trigger",
					},
				},
			},
			impact = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_keystone_radiance_boost_on_proc",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.impact_modifier,
					},
				},
			},
			cleave = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_keystone_radiance_boost_on_proc",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.max_melee_hit_mass_attack_modifier,
					},
				},
			},
			impact_duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_keystone_radiance_boost_on_proc",
					find_value_type = "buff_template",
					path = {
						"duration",
					},
				},
			},
		},
	},
	dauntless_keystone_radiance_holy = {
		description = "loc_dauntless_keystone_radiance_holy_stacking_desc",
		display_name = "loc_dauntless_keystone_radiance_holy_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_keystone_radiance_holy",
		name = "dauntless_keystone_radiance_holy",
		special_rule = {
			identifier = "dauntless_keystone_radiance_triggers_aoe_holy",
			special_rule_name = special_rules.dauntless_keystone_radiance_triggers_aoe_holy,
		},
		format_values = {
			faith_cost = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_keystone_radiance",
					find_value_type = "buff_template",
					path = {
						"resource_needed_per_stack",
					},
				},
			},
			stacks = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_keystone_radiance",
					find_value_type = "buff_template",
					path = {
						"num_holy_stacks",
					},
				},
			},
			extra_stacks = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_keystone_radiance",
					find_value_type = "buff_template",
					path = {
						"extra_num_holy_stacks_per_faith",
					},
				},
			},
			holy_debuff = {
				format_type = "loc_string",
				value = "loc_term_glossary_dauntless_holy_debuff",
			},
		},
	},
	dauntless_keystone_radiance_burn = {
		description = "loc_dauntless_keystone_radiance_burning_desc",
		display_name = "loc_dauntless_keystone_radiance_burn_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_keystone_radiance_burn",
		name = "dauntless_keystone_radiance_burn",
		special_rule = {
			identifier = "dauntless_keystone_radiance_triggers_aoe_burn",
			special_rule_name = special_rules.dauntless_keystone_radiance_triggers_aoe_burn,
		},
		format_values = {
			stacks = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_keystone_radiance",
					find_value_type = "buff_template",
					path = {
						"num_burn_stacks",
					},
				},
			},
			impact = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_keystone_radiance",
					find_value_type = "buff_template",
					path = {
						"explosion_impact_increase",
					},
				},
			},
			talent_name = {
				format_type = "loc_string",
				value = "loc_dauntless_keystone_radiance_name",
			},
		},
	},
	dauntless_keystone_radiance_linger = {
		description = "loc_dauntless_keystone_radiance_linger_dr_faith_desc",
		display_name = "loc_dauntless_keystone_radiance_linger_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_keystone_radiance_linger",
		name = "dauntless_keystone_radiance_linger",
		special_rule = {
			identifier = "dauntless_keystone_radiance_bonuses_linger_on_activation",
			special_rule_name = special_rules.dauntless_keystone_radiance_bonuses_linger_on_activation,
		},
		format_values = {
			duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_keystone_radiance_stacks_linger",
					find_value_type = "buff_template",
					path = {
						"duration",
					},
				},
			},
			talent_name = {
				format_type = "loc_string",
				value = "loc_dauntless_keystone_radiance_name",
			},
		},
	},
	dauntless_keystone_radiance_damage_vs_burn_holy = {
		description = "loc_dauntless_keystone_radiance_damage_vs_burning_holy_desc",
		display_name = "loc_dauntless_keystone_radiance_melee_buff_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_keystone_radiance_melee_buff",
		name = "dauntless_keystone_radiance_damage_vs_burn_holy",
		passive = {
			buff_template_name = "dauntless_keystone_radiance_damage_vs_burn_holy",
			identifier = "dauntless_keystone_radiance_damage_vs_burn_holy",
		},
		special_rule = {
			identifier = "dauntless_keystone_radiance_gives_damage_vs_burning",
			special_rule_name = special_rules.dauntless_keystone_radiance_gives_damage_vs_burning,
		},
		format_values = {
			damage = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_keystone_radiance_damage_vs_burn_holy",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.damage_vs_burning,
					},
				},
			},
			damage_increase = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_keystone_radiance_stack",
					find_value_type = "buff_template",
					path = {
						"conditional_stat_buffs",
						stat_buffs.damage_vs_burning,
					},
				},
			},
			holy_debuff = {
				format_type = "loc_string",
				value = "loc_term_glossary_dauntless_holy_debuff",
			},
			burn = {
				format_type = "loc_string",
				value = "loc_glossary_term_burning",
			},
		},
	},
	dauntless_keystone_radiance_attack_speed = {
		description = "loc_dauntless_keystone_radiance_attack_speed_desc",
		display_name = "loc_dauntless_keystone_radiance_impact_cleave_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_keystone_radiance_impact_cleave",
		name = "dauntless_keystone_radiance_attack_speed",
		special_rule = {
			identifier = "dauntless_keystone_radiance_gives_attack_speed_on_proc",
			special_rule_name = special_rules.dauntless_keystone_radiance_gives_attack_speed_on_proc,
		},
		format_values = {
			attack_speed = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_keystone_radiance_attack_speed_on_proc_effect",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.attack_speed,
					},
				},
			},
			duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_keystone_radiance_attack_speed_on_proc_effect",
					find_value_type = "buff_template",
					path = {
						"duration",
					},
				},
			},
		},
	},
	dauntless_keystone_radiance_stamina_toughness_on_kill = {
		description = "loc_dauntless_keystone_radiance_toughness_stamina_on_kill_desc",
		display_name = "loc_dauntless_keystone_radiance_toughness_stamina_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_keystone_radiance_toughness_stamina",
		name = "dauntless_keystone_radiance_stamina_toughness_on_kill",
		passive = {
			buff_template_name = "dauntless_keystone_radiance_stamina_toughness_on_kill",
			identifier = "dauntless_keystone_radiance_stamina_toughness_on_kill",
		},
		format_values = {
			holy_debuff = {
				format_type = "loc_string",
				value = "loc_term_glossary_dauntless_holy_debuff",
			},
			burn = {
				format_type = "loc_string",
				value = "loc_glossary_term_burning",
			},
			toughness = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_keystone_radiance_stamina_toughness_on_kill",
					find_value_type = "buff_template",
					path = {
						"toughness_regen_owner",
					},
				},
			},
			stamina = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_keystone_radiance_stamina_toughness_on_kill",
					find_value_type = "buff_template",
					path = {
						"stamina_regen_owner",
					},
				},
			},
			toughness_allies = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_keystone_radiance_stamina_toughness_on_kill",
					find_value_type = "buff_template",
					path = {
						"toughness_regen_allies",
					},
				},
			},
			stamina_allies = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_keystone_radiance_stamina_toughness_on_kill",
					find_value_type = "buff_template",
					path = {
						"stamina_regen_allies",
					},
				},
			},
		},
	},
	dauntless_keystone_inferno = {
		description = "loc_dauntless_keystone_inferno_desc",
		display_name = "loc_dauntless_keystone_inferno_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_keystone_inferno",
		passive = {
			buff_template_name = "dauntless_keystone_inferno",
			identifier = "dauntless_keystone_inferno",
		},
		format_values = {
			range = {
				format_type = "number",
				value = keystone_talent_settings.inferno.range,
			},
			max_stacks = {
				format_type = "number",
				value = keystone_talent_settings.inferno.max_stacks,
			},
			duration = {
				format_type = "number",
				value = keystone_talent_settings.inferno.stack_loss_interval,
			},
			damage_taken = {
				format_type = "percentage",
				prefix = "+",
				value = keystone_talent_settings.inferno.damage_taken_multiplier_per_stack,
			},
			impact = {
				format_type = "percentage",
				prefix = "+",
				value = keystone_talent_settings.inferno.melee_impact_modifier_per_stack,
			},
		},
	},
	dauntless_keystone_inferno_immortal_flame = {
		description = "loc_dauntless_keystone_inferno_immortal_flame_desc",
		display_name = "loc_dauntless_keystone_inferno_immortal_flame_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_keystone_inferno_immortal_flame",
		format_values = {
			stacks = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_immortal_flame",
					find_value_type = "buff_template",
					path = {
						"buffs_to_add_max_stacks",
					},
				},
			},
		},
		passive = {
			buff_template_name = "dauntless_keystone_inferno_immortal_flame",
			identifier = "dauntless_keystone_inferno_immortal_flame",
		},
	},
	dauntless_keystone_inferno_damage_against_burning_enemies = {
		description = "loc_dauntless_keystone_inferno_damage_against_burning_enemies_desc",
		display_name = "loc_dauntless_keystone_inferno_damage_against_burning_enemies_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_keystone_inferno_damage_against_burning_enemies",
		passive = {
			buff_template_name = "dauntless_keystone_inferno_damage_against_burning_enemies",
			identifier = "dauntless_keystone_inferno_damage_against_burning_enemies",
		},
		format_values = {
			damage = {
				format_type = "percentage",
				prefix = "+",
				value = keystone_talent_settings.inferno.damage_against_burning_enemies.damage_vs_burning,
			},
		},
	},
	dauntless_keystone_magic_shield = {
		description = "loc_dauntless_keystone_magic_shield_desc",
		display_name = "loc_dauntless_keystone_magic_shield_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_keystone_magic_shield",
		passive = {
			buff_template_name = "dauntless_keystone_magic_shield",
			identifier = "dauntless_keystone_magic_shield",
		},
		format_values = {
			damage_taken_percent = {
				format_type = "percentage",
				value = keystone_talent_settings.magic_shield.damage_taken_to_ability_resource_percent,
			},
			max_stacks = {
				format_type = "number",
				value = keystone_talent_settings.magic_shield.max_stacks,
			},
			stack_increase_interval = {
				format_type = "number",
				value = keystone_talent_settings.magic_shield.stack_increase_interval,
			},
			stack_decrease_interval = {
				format_type = "number",
				value = keystone_talent_settings.magic_shield.stack_decrease_interval,
			},
			power_level = {
				format_type = "percentage",
				prefix = "+",
				value = keystone_talent_settings.magic_shield.power_level_modifier_per_stack,
			},
			movement_speed = {
				format_type = "percentage",
				prefix = "+",
				value = keystone_talent_settings.magic_shield.movement_speed_per_stack,
			},
		},
	},
	dauntless_keystone_magic_shield_gives_rending_per_stack = {
		description = "loc_dauntless_keystone_magic_shield_gives_rending_per_stack_desc",
		display_name = "loc_dauntless_keystone_magic_shield_gives_rending_per_stack_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_keystone_magic_shield_gives_rending_per_stack",
		special_rule = {
			identifier = "dauntless_keystone_magic_shield_gives_rending_per_stack",
			special_rule_name = special_rules.dauntless_keystone_magic_shield_gives_rending_per_stack,
		},
		format_values = {
			rending = {
				format_type = "percentage",
				prefix = "+",
				value = keystone_talent_settings.magic_shield.gives_rending_per_stack.rending_multiplier_per_stack,
			},
		},
	},
	dauntless_keystone_magic_shield_ability_regen_speed_after_no_ability_usage = {
		description = "loc_dauntless_keystone_magic_shield_ability_regen_speed_after_no_ability_usage_desc",
		display_name = "loc_dauntless_keystone_magic_shield_ability_regen_speed_after_no_ability_usage_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_keystone_magic_shield_ability_regen_speed_after_no_ability_usage",
		passive = {
			buff_template_name = "dauntless_keystone_magic_shield_ability_regen_speed_after_no_ability_usage",
			identifier = "dauntless_keystone_magic_shield_ability_regen_speed_after_no_ability_usage",
		},
		format_values = {
			time = {
				format_type = "number",
				value = keystone_talent_settings.magic_shield.ability_regen_speed_after_no_ability_usage.no_ability_usage_time,
			},
			resource_regen = {
				format_type = "percentage",
				prefix = "+",
				value = keystone_talent_settings.magic_shield.ability_regen_speed_after_no_ability_usage.combat_ability_resource_regen_modifier,
			},
		},
	},
	dauntless_keystone_magic_shield_increased_damage_absorbtion = {
		description = "loc_dauntless_keystone_magic_shield_increased_damage_absorbtion_desc",
		display_name = "loc_dauntless_keystone_magic_shield_increased_damage_absorbtion_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_keystone_magic_shield_increased_damage_absorbtion",
		passive = {
			buff_template_name = "dauntless_keystone_magic_shield_increased_damage_absorbtion",
			identifier = "dauntless_keystone_magic_shield_increased_damage_absorbtion",
		},
		format_values = {
			damage_taken_percent = {
				format_type = "percentage",
				value = keystone_talent_settings.magic_shield.damage_taken_to_ability_resource_percent + keystone_talent_settings.magic_shield.increased_damage_absorbtion.extra_damage_taken_to_ability_resource_percent,
			},
		},
	},
	dauntless_keystone_magic_shield_always_at_minimum_stacks = {
		description = "loc_dauntless_keystone_magic_shield_always_at_minimum_stacks_desc",
		display_name = "loc_dauntless_keystone_magic_shield_always_at_minimum_stacks_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_keystone_magic_shield_always_at_minimum_stacks",
		special_rule = {
			identifier = "dauntless_keystone_magic_shield_always_at_minimum_stacks",
			special_rule_name = special_rules.dauntless_keystone_magic_shield_always_at_minimum_stacks,
		},
		format_values = {
			min_stacks = {
				format_type = "number",
				value = keystone_talent_settings.magic_shield.always_at_minimum_stacks.min_stacks,
			},
		},
	},
	dauntless_keystone_magic_shield_stun_immunity = {
		description = "*While Chastity is at max stacks, gain Stun and Slowdown Immunity.",
		display_name = "*Magic Shield Slow and Stun Immune",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_keystone_magic_shield_stun_immunity",
		special_rule = {
			identifier = "dauntless_keystone_magic_shield_stun_and_slow_immunity_at_max_stacks",
			special_rule_name = special_rules.dauntless_keystone_magic_shield_stun_and_slow_immunity_at_max_stacks,
		},
	},
	dauntless_keystone_increased_ability_resource = {
		description = "loc_dauntless_keystone_increased_ability_resource_desc",
		display_name = "loc_dauntless_keystone_increased_ability_resource_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_keystone_increased_ability_resource",
		name = "dauntless_keystone_increased_ability_resource",
		passive = {
			buff_template_name = "dauntless_keystone_increased_ability_resource",
			identifier = "dauntless_keystone_increased_ability_resource",
		},
		format_values = {
			max_resource = {
				format_type = "number",
				prefix = "+",
				value = keystone_talent_settings.increased_ability_resource.combat_ability_max_resource,
			},
		},
	},
	dauntless_keystone_increased_ability_resource_regen = {
		description = "loc_dauntless_keystone_increased_ability_resource_regen_health_desc",
		display_name = "loc_dauntless_keystone_increased_ability_resource_regen_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_keystone_increased_ability_resource_regen",
		passive = {
			buff_template_name = "dauntless_keystone_increased_ability_resource_regen",
			identifier = "dauntless_keystone_increased_ability_resource_regen",
		},
		format_values = {
			resource_regen = {
				format_type = "percentage",
				prefix = "+",
				value = keystone_talent_settings.increased_passive_ability_resource_regen.combat_ability_resource_regen_modifier,
			},
		},
	},
	dauntless_keystone_kills_restore_ability_resource = {
		description = "loc_dauntless_keystone_kills_restore_ability_resource_desc",
		display_name = "loc_dauntless_keystone_kills_restore_ability_resource_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_keystone_kills_restore_ability_resource",
		passive = {
			buff_template_name = "dauntless_keystone_kills_restore_ability_resource",
			identifier = "dauntless_keystone_kills_restore_ability_resource",
		},
		format_values = {
			resource_restored = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_keystone_kills_restore_ability_resource",
					find_value_type = "buff_template",
					path = {
						"amount_ability_resource_restored_from_kill",
					},
				},
			},
			resource_regen = {
				format_type = "percentage",
				prefix = "-",
				find_value = {
					buff_template_name = "dauntless_keystone_kills_restore_ability_resource",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.combat_ability_resource_regen_modifier,
					},
				},
				value_manipulation = function (value)
					return math.abs(value) * 100
				end,
			},
		},
	},
	dauntless_keystone_increased_ability_resource_regen_health_scaling = {
		description = "loc_dauntless_keystone_increased_ability_resource_regen_health_desc",
		display_name = "loc_dauntless_keystone_increased_ability_resource_regen_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_keystone_increased_ability_resource_regen",
		name = "dauntless_keystone_increased_ability_resource_regen_health_scaling",
		passive = {
			buff_template_name = "dauntless_keystone_increased_ability_resource_regen_health_scaling",
			identifier = "dauntless_keystone_increased_ability_resource_regen_health_scaling",
		},
		format_values = {
			faith_regen = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_keystone_increased_ability_resource_regen_health_scaling",
					find_value_type = "buff_template",
					path = {
						"resource_regen_modifier_base",
					},
				},
			},
			faith_regen_max = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_keystone_increased_ability_resource_regen_health_scaling",
					find_value_type = "buff_template",
					path = {
						"increased_resource_regen_modifier",
					},
				},
			},
		},
	},
	dauntless_keystone_auto_chastise = {
		description = "loc_dauntless_keystone_auto_chastise_desc_02",
		display_name = "loc_dauntless_keystone_auto_chastise_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_keystone_auto_chastise",
		name = "dauntless_keystone_auto_chastise",
		passive = {
			buff_template_name = "dauntless_keystone_auto_chastise",
			identifier = "dauntless_keystone_auto_chastise",
		},
		format_values = {
			damage_taken = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_keystone_auto_chastise",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.damage_taken_percentage_absorbed_by_combat_ability_resource,
					},
				},
			},
			strength = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_keystone_auto_chastise_stack",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.melee_power_level_modifier,
					},
				},
			},
			movement_speed = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_keystone_auto_chastise_stack",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.movement_speed,
					},
				},
			},
			max_stacks = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_keystone_auto_chastise_stack",
					find_value_type = "buff_template",
					path = {
						"max_stacks",
					},
				},
			},
			duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_keystone_auto_chastise_stack",
					find_value_type = "buff_template",
					path = {
						"duration",
					},
				},
			},
		},
	},
	dauntless_keystone_auto_chastise_abilities = {
		description = "loc_dauntless_keystone_auto_chastise_abilities_desc",
		display_name = "loc_dauntless_keystone_auto_chastise_abilities_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_keystone_auto_chastise_abilities",
		name = "dauntless_keystone_auto_chastise_abilities",
		special_rule = {
			identifier = "dauntless_keystone_auto_chastise_reduces_resource_cost",
			special_rule_name = special_rules.dauntless_keystone_auto_chastise_reduces_resource_cost,
		},
		format_values = {
			cost = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_keystone_auto_chastise_stack",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.combat_ability_resource_cost_per_use_modifier,
					},
					value_manipulation = function (value)
						return math_round(math.abs(value) * 100)
					end,
				},
			},
		},
	},
	dauntless_keystone_auto_chastise_rending = {
		description = "loc_dauntless_keystone_auto_chastise_rending_desc_02",
		display_name = "loc_dauntless_keystone_auto_chastise_rending_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_keystone_auto_chastise_rending",
		name = "dauntless_keystone_auto_chastise_rending",
		special_rule = {
			identifier = "dauntless_keystone_auto_chastise_gives_rending_at_stacks",
			special_rule_name = special_rules.dauntless_keystone_auto_chastise_gives_rending_at_stacks,
		},
		format_values = {
			rending = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_keystone_auto_chastise_rending_bonus",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.melee_rending_multiplier,
					},
				},
			},
			stacks = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_keystone_auto_chastise",
					find_value_type = "buff_template",
					path = {
						"rending_bonus_needed_stacks",
					},
				},
			},
		},
	},
	dauntless_keystone_auto_chastise_damage_taken_faith = {
		description = "loc_dauntless_keystone_auto_chastise_damage_taken_faith_desc",
		display_name = "loc_dauntless_keystone_auto_chastise_damage_taken_faith_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_keystone_auto_chastise_damage_taken_faith",
		name = "dauntless_keystone_auto_chastise_damage_taken_faith",
		special_rule = {
			identifier = "dauntless_keystone_auto_chastise_increase_damage_absorbtion",
			special_rule_name = special_rules.dauntless_keystone_auto_chastise_increase_damage_absorbtion,
		},
		format_values = {
			damage_taken = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_keystone_auto_chastise_stack",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.damage_taken_percentage_absorbed_by_combat_ability_resource,
					},
				},
			},
		},
	},
	dauntless_keystone_auto_chastise_faith_gen = {
		description = "loc_dauntless_keystone_auto_chastise_faith_gen_desc",
		display_name = "loc_dauntless_keystone_auto_chastise_faith_gen_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_keystone_auto_chastise_faith_gen",
		name = "dauntless_keystone_auto_chastise_faith_gen",
		special_rule = {
			identifier = "dauntless_keystone_auto_chastise_gives_resource_regen",
			special_rule_name = special_rules.dauntless_keystone_auto_chastise_gives_resource_regen,
		},
		format_values = {
			faith_gen = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_keystone_auto_chastise_stack",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.combat_ability_resource_regen_modifier,
					},
				},
			},
		},
	},
	dauntless_keystone_auto_chastise_toughness = {
		description = "loc_dauntless_keystone_auto_chastise_toughness_desc",
		display_name = "loc_dauntless_keystone_auto_chastise_toughness_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_keystone_auto_chastise_toughness",
		name = "dauntless_keystone_auto_chastise_toughness",
		special_rule = {
			identifier = "dauntless_keystone_auto_chastise_restores_toughness_on_kill",
			special_rule_name = special_rules.dauntless_keystone_auto_chastise_restores_toughness_on_kill,
		},
		format_values = {
			toughness = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_keystone_auto_chastise",
					find_value_type = "buff_template",
					path = {
						"toughness_replenish_percent_per_kill",
					},
				},
			},
			stacks = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_keystone_auto_chastise",
					find_value_type = "buff_template",
					path = {
						"toughness_replenish_needed_stacks",
					},
				},
			},
		},
	},
	dauntless_keystone_auto_chastise_no_abilities = {
		description = "loc_dauntless_keystone_auto_chastise_no_abilities_desc",
		display_name = "loc_dauntless_keystone_auto_chastise_no_abilities_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_keystone_auto_chastise_no_abilities",
		name = "dauntless_keystone_auto_chastise_no_abilities",
		special_rule = {
			identifier = "dauntless_keystone_auto_chastise_increased_max_stacks_with_no_abilities",
			special_rule_name = special_rules.dauntless_keystone_auto_chastise_increased_max_stacks_with_no_abilities,
		},
		format_values = {
			max_stacks = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_keystone_auto_chastise_stack",
					find_value_type = "buff_template",
					path = {
						"increased_max_stacks",
					},
				},
			},
		},
	},
	dauntless_passive_increased_clip_size = {
		description = "loc_dauntless_passive_increased_clip_size_desc",
		display_name = "loc_dauntless_passive_increased_clip_size_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_increased_clip_size",
		passive = {
			buff_template_name = "dauntless_passive_increased_clip_size",
			identifier = "dauntless_passive_increased_clip_size",
		},
		format_values = {
			clip_size = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_increased_clip_size.clip_size_modifier,
			},
		},
	},
	dauntless_passive_damage_and_restore_ammo_on_ability_use = {
		description = "loc_dauntless_passive_damage_and_restore_ammo_on_ability_use_desc",
		display_name = "loc_dauntless_passive_damage_and_restore_ammo_on_ability_use_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_damage_and_restore_ammo_on_ability_use",
		passive = {
			buff_template_name = "dauntless_passive_damage_and_restore_ammo_on_ability_use",
			identifier = "dauntless_passive_damage_and_restore_ammo_on_ability_use",
		},
		format_values = {
			damage = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_damage_and_restore_ammo_on_ability_use.damage,
			},
			duration = {
				format_type = "number",
				value = talent_settings.dauntless_passive_damage_and_restore_ammo_on_ability_use.duration,
			},
		},
	},
	dauntless_passive_shooting_burning_enemy_gives_burn = {
		description = "loc_dauntless_passive_shooting_burning_enemy_gives_burn_desc",
		display_name = "loc_dauntless_passive_shooting_burning_enemy_gives_burn_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_shooting_burning_enemy_gives_burn",
		passive = {
			buff_template_name = "dauntless_passive_shooting_burning_enemy_gives_burn",
			identifier = "dauntless_passive_shooting_burning_enemy_gives_burn",
		},
		format_values = {
			stacks = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_shooting_burning_enemy_gives_burn",
					find_value_type = "buff_template",
					path = {
						"stacks_to_add",
					},
				},
			},
		},
	},
	dauntless_passive_block_unblockables_with_ability_resource = {
		description = "loc_dauntless_passive_block_unblockables_with_faith_health_limit_desc",
		display_name = "loc_dauntless_passive_block_unblockables_with_ability_resource_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_block_unblockables_with_ability_resource",
		name = "dauntless_passive_block_unblockables_with_ability_resource",
		passive = {
			buff_template_name = "dauntless_passive_block_unblockables_with_ability_resource",
			identifier = "dauntless_passive_block_unblockables_with_ability_resource",
		},
		format_values = {
			cost = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_block_unblockables_with_ability_resource",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.block_melee_unblockable_combat_ability_resource_cost,
					},
				},
			},
			limit = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_block_unblockables_with_ability_resource",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.max_health_damage_taken_per_hit,
					},
				},
			},
			block_cost = {
				format_type = "percentage",
				prefix = "-",
				find_value = {
					buff_template_name = "dauntless_passive_block_unblockables_with_ability_resource",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.block_unblockable_cost_multiplier,
					},
				},
				value_manipulation = function (value)
					return math_round((1 - value) * 100)
				end,
			},
		},
	},
	dauntless_passive_power_level_and_damage_reduction_on_corruption_heal = {
		description = "loc_dauntless_passive_power_level_and_damage_reduction_corruption_desc",
		display_name = "loc_dauntless_passive_power_level_and_damage_reduction_on_corruption_heal_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_toughness_on_block",
		name = "dauntless_passive_power_level_and_damage_reduction_on_corruption_heal",
		passive = {
			buff_template_name = "dauntless_passive_power_level_and_damage_reduction_on_corruption_heal",
			identifier = "dauntless_passive_power_level_and_damage_reduction_on_corruption_heal",
		},
		format_values = {
			duration = {
				format_type = "number",
				value = talent_settings.dauntless_passive_power_level_and_damage_reduction_on_corruption_heal.duration_corruption_effect,
			},
			dr = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_power_level_and_damage_reduction_on_corruption_heal.damage_taken_multiplier,
				value_manipulation = function (value)
					return math_round((1 - value) * 100)
				end,
			},
			duration_two = {
				format_type = "number",
				value = talent_settings.dauntless_passive_power_level_and_damage_reduction_on_corruption_heal.duration_heal_effect,
			},
			strength = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_power_level_and_damage_reduction_on_corruption_heal.power_level_modifier,
			},
		},
	},
	dauntless_passive_power_level_and_tdr_on_movement_speed = {
		description = "loc_dauntless_passive_power_level_and_tdr_on_movement_speed_desc",
		display_name = "loc_dauntless_passive_power_level_and_tdr_on_movement_speed_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_power_level_and_tdr_on_movement_speed",
		passive = {
			buff_template_name = "dauntless_passive_power_level_and_tdr_on_movement_speed",
			identifier = "dauntless_passive_power_level_and_tdr_on_movement_speed",
		},
		format_values = {
			max_stacks = {
				format_type = "number",
				value = talent_settings.dauntless_passive_power_level_and_tdr_on_movement_speed.max_stacks,
			},
			melee_power_level = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_power_level_and_tdr_on_movement_speed.melee_power_level_modifier_per_stack,
			},
			toughness_damage_taken = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_power_level_and_tdr_on_movement_speed.toughness_damage_taken_multiplier_per_stack,
			},
		},
	},
	dauntless_passive_corruption_heal_on_interval = {
		description = "loc_dauntless_passive_corruption_heal_on_interval_desc",
		display_name = "loc_dauntless_passive_corruption_heal_on_interval_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_corruption_heal_on_interval",
		name = "dauntless_passive_corruption_heal_on_interval",
		passive = {
			buff_template_name = "dauntless_passive_corruption_heal_on_interval",
			identifier = "dauntless_passive_corruption_heal_on_interval",
		},
		format_values = {
			interval = {
				format_type = "number",
				value = talent_settings.dauntless_passive_corruption_heal_on_interval.interval,
			},
			resource_cost = {
				format_type = "number",
				value = talent_settings.dauntless_passive_corruption_heal_on_interval.ability_resource_cost_per_heal,
			},
		},
	},
	dauntless_passive_aoe_push_and_attack_speed_on_resource_consumption = {
		description = "loc_dauntless_passive_aoe_push_and_attack_move_speed_on_resource_consumption_desc",
		display_name = "loc_dauntless_passive_aoe_push_and_attack_speed_on_resource_consumption_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_aoe_push_and_attack_speed_on_resource_consumption",
		name = "dauntless_passive_aoe_push_and_attack_speed_on_resource_consumption",
		passive = {
			buff_template_name = "dauntless_passive_aoe_push_and_attack_speed_on_resource_consumption",
			identifier = "dauntless_passive_aoe_push_and_attack_speed_on_resource_consumption",
		},
		format_values = {
			target_resource_consumption = {
				format_type = "number",
				value = talent_settings.dauntless_passive_aoe_push_and_attack_speed_on_resource_consumption.target_resource_consumption,
			},
			duration = {
				format_type = "number",
				value = talent_settings.dauntless_passive_aoe_push_and_attack_speed_on_resource_consumption.duration,
			},
			attack_speed = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_aoe_push_and_attack_speed_on_resource_consumption.attack_speed,
			},
			movement_speed = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_aoe_push_and_attack_speed_on_resource_consumption.movement_speed,
			},
		},
	},
	dauntless_passive_reduced_damage_taken_based_on_current_ability_resource = {
		description = "loc_dauntless_passive_reduced_damage_taken_based_on_current_ability_resource_desc",
		display_name = "loc_dauntless_passive_reduced_damage_taken_based_on_current_ability_resource_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_reduced_damage_taken_based_on_current_ability_resource",
		name = "dauntless_passive_reduced_damage_taken_based_on_current_ability_resource",
		passive = {
			buff_template_name = "dauntless_passive_reduced_damage_taken_based_on_current_ability_resource",
			identifier = "dauntless_passive_reduced_damage_taken_based_on_current_ability_resource",
		},
		format_values = {
			maximum_damage_taken_multiplier = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_reduced_damage_taken_based_on_current_ability_resource.max_stacks * talent_settings.dauntless_passive_reduced_damage_taken_based_on_current_ability_resource.damage_taken_multiplier_per_stack,
			},
			ability_resource_needed = {
				format_type = "number",
				value = talent_settings.dauntless_passive_reduced_damage_taken_based_on_current_ability_resource.ability_resource_needed_per_stack,
			},
			damage_taken_multiplier = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_reduced_damage_taken_based_on_current_ability_resource.damage_taken_multiplier_per_stack,
			},
		},
	},
	dauntless_passive_increased_reload_speed = {
		description = "loc_dauntless_passive_increased_reload_speed_desc",
		display_name = "loc_dauntless_passive_increased_reload_speed_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_increased_reload_speed",
		passive = {
			buff_template_name = "dauntless_passive_increased_reload_speed",
			identifier = "dauntless_passive_increased_reload_speed",
		},
		format_values = {
			reload_speed = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_increased_reload_speed.reload_speed,
			},
		},
	},
	dauntless_passive_increased_melee_damage_on_first_target = {
		description = "loc_dauntless_passive_increased_melee_damage_on_first_target_desc",
		display_name = "loc_dauntless_passive_increased_melee_damage_on_first_target_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_increased_melee_damage_on_first_target",
		name = "dauntless_passive_increased_melee_damage_on_first_target",
		passive = {
			buff_template_name = "dauntless_passive_increased_melee_damage_on_first_target",
			identifier = "dauntless_passive_increased_melee_damage_on_first_target",
		},
		format_values = {
			melee_damage = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_increased_melee_damage_on_first_target.first_target_melee_damage_modifier,
			},
			heavy_melee_damage = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_increased_melee_damage_on_first_target.first_target_melee_damage_modifier + talent_settings.dauntless_passive_increased_melee_damage_on_first_target.first_target_heavy_melee_damage_modifier,
			},
		},
	},
	dauntless_passive_successful_dodge_restores_stamina = {
		description = "loc_dauntless_passive_successful_dodge_restores_stamina_desc",
		display_name = "loc_dauntless_passive_successful_dodge_restores_stamina_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_successful_dodge_restores_stamina",
		passive = {
			buff_template_name = "dauntless_passive_successful_dodge_restores_stamina",
			identifier = "dauntless_passive_successful_dodge_restores_stamina",
		},
		format_values = {
			stamina = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_successful_dodge_restores_stamina.stamina_replenished_percent,
			},
		},
	},
	dauntless_passive_damage_vs_close_targets = {
		description = "loc_dauntless_passive_damage_vs_close_targets_desc",
		display_name = "loc_dauntless_passive_damage_vs_close_targets_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_damage_vs_close_targets",
		name = "dauntless_passive_damage_vs_close_targets",
		passive = {
			buff_template_name = "dauntless_passive_damage_vs_close_targets",
			identifier = "dauntless_passive_damage_vs_close_targets",
		},
		format_values = {
			melee_damage = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_damage_vs_close_targets.close_range_melee_damage_modifier,
			},
			ranged_damage = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_damage_vs_close_targets.close_range_ranged_damage_modifier,
			},
			close_range = {
				format_type = "number",
				value = DamageSettings.ranged_close,
			},
		},
	},
	dauntless_passive_ranged_kills_restore_toughness_over_time = {
		description = "loc_dauntless_passive_ranged_kills_restore_toughness_over_time_desc",
		display_name = "loc_dauntless_passive_ranged_kills_restore_toughness_over_time_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_ranged_kills_restore_toughness_over_time",
		name = "dauntless_passive_ranged_kills_restore_toughness_over_time",
		passive = {
			buff_template_name = "dauntless_passive_ranged_kills_restore_toughness_over_time",
			identifier = "dauntless_passive_ranged_kills_restore_toughness_over_time",
		},
		format_values = {
			duration = {
				format_type = "number",
				value = talent_settings.dauntless_passive_ranged_kills_restore_toughness_over_time.active_duration,
			},
			toughness = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_ranged_kills_restore_toughness_over_time.percent_toughness_regen_over_time,
			},
		},
	},
	dauntless_passive_toughness_on_hit = {
		description = "loc_dauntless_passive_toughness_on_hit_desc",
		display_name = "loc_dauntless_passive_toughness_on_hit_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_toughness_on_hit",
		name = "dauntless_passive_toughness_on_hit",
		passive = {
			buff_template_name = "dauntless_passive_toughness_on_hit",
			identifier = "dauntless_passive_toughness_on_hit",
		},
		format_values = {
			toughness_percent = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_toughness_on_hit.toughness_percent_to_restore,
			},
			toughness_percent_lost = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_toughness_on_hit.toughness_percent_lost_per_extra_target,
			},
		},
	},
	dauntless_passive_melee_hits_give_impact = {
		description = "loc_dauntless_passive_melee_hits_give_impact_cleave_desc",
		display_name = "loc_dauntless_passive_melee_hits_give_impact_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_melee_hits_give_impact",
		name = "dauntless_passive_melee_hits_give_impact",
		passive = {
			buff_template_name = "dauntless_passive_melee_hits_give_impact",
			identifier = "dauntless_passive_melee_hits_give_impact",
		},
		format_values = {
			max_stacks = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_melee_hits_give_impact_stack",
					find_value_type = "buff_template",
					path = {
						"max_stacks",
					},
				},
			},
			duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_melee_hits_give_impact_stack",
					find_value_type = "buff_template",
					path = {
						"duration",
					},
				},
			},
			impact = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_melee_hits_give_impact_stack",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.melee_impact_modifier,
					},
				},
			},
			cleave = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_melee_hits_give_impact_stack",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.max_melee_hit_mass_attack_modifier,
					},
				},
			},
		},
	},
	dauntless_passive_melee_damage_on_block = {
		description = "loc_dauntless_passive_melee_damage_on_block_desc",
		display_name = "loc_dauntless_passive_melee_damage_on_block_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_melee_damage_on_block",
		passive = {
			buff_template_name = "dauntless_passive_melee_damage_on_block",
			identifier = "dauntless_passive_melee_damage_on_block",
		},
		format_values = {
			block_cost = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_passive_melee_damage_on_block",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.block_cost_multiplier,
					},
				},
			},
			max_stacks = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_melee_damage_on_block_stack",
					find_value_type = "buff_template",
					path = {
						"max_stacks",
					},
				},
			},
			duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_melee_damage_on_block_stack",
					find_value_type = "buff_template",
					path = {
						"duration",
					},
				},
			},
			melee_damage = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_melee_damage_on_block_stack",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.melee_damage,
					},
				},
			},
		},
	},
	dauntless_passive_damage_on_melee_multi_hit = {
		description = "loc_dauntless_passive_damage_on_melee_multi_hit_desc",
		display_name = "loc_dauntless_passive_damage_on_melee_multi_hit_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_damage_on_melee_multi_hit",
		name = "dauntless_passive_damage_on_melee_multi_hit",
		passive = {
			buff_template_name = "dauntless_passive_damage_on_melee_multi_hit",
			identifier = "dauntless_passive_damage_on_melee_multi_hit",
		},
		format_values = {
			num_hits = {
				format_type = "number",
				value = talent_settings.dauntless_passive_damage_on_melee_multi_hit.required_num_hits,
			},
			max_stacks = {
				format_type = "number",
				value = talent_settings.dauntless_passive_damage_on_melee_multi_hit.max_stacks,
			},
			duration = {
				format_type = "number",
				value = talent_settings.dauntless_passive_damage_on_melee_multi_hit.duration,
			},
			damage = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_damage_on_melee_multi_hit.damage,
			},
		},
	},
	dauntless_passive_increased_ammo_reserve = {
		description = "loc_dauntless_passive_increased_ammo_reserve_desc",
		display_name = "loc_dauntless_passive_increased_ammo_reserve_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_increased_ammo_reserve",
		name = "dauntless_passive_increased_ammo_reserve",
		passive = {
			buff_template_name = "dauntless_passive_increased_ammo_reserve",
			identifier = "dauntless_passive_increased_ammo_reserve",
		},
		format_values = {
			ammo_reserve = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_increased_ammo_reserve",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.ammo_reserve_capacity,
					},
				},
			},
		},
	},
	dauntless_passive_burn_on_melee_hit = {
		description = "loc_dauntless_passive_burn_on_melee_hit_desc",
		display_name = "loc_dauntless_passive_burn_on_melee_hit_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_burn_on_melee_hit",
		name = "dauntless_passive_burn_on_melee_hit",
		passive = {
			buff_template_name = "dauntless_passive_burn_on_melee_hit",
			identifier = "dauntless_passive_burn_on_melee_hit",
		},
		format_values = {
			burn_chance = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_burn_on_melee_hit.burn_chance,
			},
			burn_stacks = {
				format_type = "number",
				value = talent_settings.dauntless_passive_burn_on_melee_hit.burn_stacks,
			},
			max_burn_stacks = {
				format_type = "number",
				value = talent_settings.dauntless_passive_burn_on_melee_hit.max_stacks,
			},
		},
	},
	dauntless_passive_windup_is_uninterruptible = {
		description = "loc_dauntless_passive_windup_is_uninterruptible_desc",
		display_name = "loc_dauntless_passive_windup_is_uninterruptible_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_windup_is_uninterruptible",
		name = "dauntless_passive_windup_is_uninterruptible",
		passive = {
			buff_template_name = "dauntless_passive_windup_is_uninterruptible",
			identifier = "dauntless_passive_windup_is_uninterruptible",
		},
		format_values = {
			movement_penalty = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_windup_is_uninterruptible.windup_action_movespeed_reduction_multiplier,
				value_manipulation = function (value)
					return math_round((value - 1) * 100)
				end,
			},
		},
	},
	dauntless_passive_increased_weakspot_damage = {
		description = "loc_dauntless_passive_increased_weakspot_damage_desc",
		display_name = "loc_dauntless_passive_increased_weakspot_damage_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_increased_weakspot_damage",
		name = "dauntless_passive_increased_weakspot_damage",
		passive = {
			buff_template_name = "dauntless_passive_increased_weakspot_damage",
			identifier = "dauntless_passive_increased_weakspot_damage",
		},
		format_values = {
			weakspot_damage = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_increased_weakspot_damage.weakspot_damage,
			},
		},
	},
	dauntless_passive_toughness_replenished_while_no_damage_taken = {
		description = "loc_dauntless_passive_toughness_replenished_while_no_damage_taken_desc",
		display_name = "loc_dauntless_passive_toughness_replenished_while_no_damage_taken_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_toughness_replenished_while_no_damage_taken",
		passive = {
			buff_template_name = "dauntless_passive_toughness_replenished_while_no_damage_taken",
			identifier = "dauntless_passive_toughness_replenished_while_no_damage_taken",
		},
		format_values = {
			toughness = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_toughness_replenished_while_no_damage_taken.toughness_replenish_modifier_per_stack,
			},
			interval = {
				format_type = "number",
				value = talent_settings.dauntless_passive_toughness_replenished_while_no_damage_taken.interval_per_stack,
			},
			max_stacks = {
				format_type = "number",
				value = talent_settings.dauntless_passive_toughness_replenished_while_no_damage_taken.max_stacks,
			},
		},
	},
	dauntless_passive_increased_max_toughness = {
		description = "loc_dauntless_passive_increased_max_toughness_desc",
		display_name = "loc_dauntless_passive_increased_max_toughness_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_increased_max_toughness",
		passive = {
			buff_template_name = "dauntless_passive_increased_max_toughness",
			identifier = "dauntless_passive_increased_max_toughness",
		},
		format_values = {
			toughness = {
				format_type = "number",
				prefix = "+",
				value = talent_settings.dauntless_passive_increased_max_toughness.toughness,
			},
		},
	},
	dauntless_passive_increase_push_impact_on_follow_up_push = {
		description = "loc_dauntless_passive_increase_push_impact_on_follow_up_push_desc",
		display_name = "loc_dauntless_passive_increase_push_impact_on_follow_up_push_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_increase_push_impact_on_follow_up_push",
		passive = {
			buff_template_name = "dauntless_passive_increase_push_impact_on_follow_up_push",
			identifier = "dauntless_passive_increase_push_impact_on_follow_up_push",
		},
		format_values = {
			duration = {
				format_type = "number",
				value = talent_settings.dauntless_passive_increase_push_impact_on_follow_up_push.duration,
			},
			push_impact = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_increase_push_impact_on_follow_up_push.push_impact_modifier,
			},
			extra_push_impact = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_increase_push_impact_on_follow_up_push.extra_push_impact_modifier,
			},
		},
	},
	dauntless_passive_increased_melee_cleave = {
		description = "loc_dauntless_passive_increased_melee_cleave_desc",
		display_name = "loc_dauntless_passive_increased_melee_cleave_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_increased_melee_cleave",
		passive = {
			buff_template_name = "dauntless_passive_increased_melee_cleave",
			identifier = "dauntless_passive_increased_melee_cleave",
		},
		format_values = {
			cleave = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_increased_melee_cleave.max_melee_hit_mass_attack_modifier,
			},
		},
	},
	dauntless_passive_increased_max_health = {
		description = "loc_dauntless_passive_increased_max_health_desc",
		display_name = "loc_dauntless_passive_increased_max_health_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_increased_max_health",
		passive = {
			buff_template_name = "dauntless_passive_increased_max_health",
			identifier = "dauntless_passive_increased_max_health",
		},
		format_values = {
			max_health = {
				format_type = "number",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_increased_max_health",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.max_health,
					},
				},
			},
		},
	},
	dauntless_passive_assist_nearby_players_on_assist_player = {
		description = "loc_dauntless_passive_assist_nearby_players_on_assist_player_desc",
		display_name = "loc_dauntless_passive_assist_nearby_players_on_assist_player_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_assist_nearby_players_on_assist_player",
		passive = {
			buff_template_name = "dauntless_passive_assist_nearby_players_on_assist_player",
			identifier = "dauntless_passive_assist_nearby_players_on_assist_player",
		},
		format_values = {
			range = {
				format_type = "number",
				value = talent_settings.dauntless_passive_assist_nearby_players_on_assist_player.range,
			},
		},
	},
	dauntless_passive_increased_melee_attack_speed = {
		description = "loc_dauntless_passive_increased_melee_attack_speed_desc",
		display_name = "loc_dauntless_passive_increased_melee_attack_speed_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_increased_melee_attack_speed",
		passive = {
			buff_template_name = "dauntless_passive_increased_melee_attack_speed",
			identifier = "dauntless_passive_increased_melee_attack_speed",
		},
		format_values = {
			melee_attack_speed = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_increased_melee_attack_speed.melee_attack_speed,
			},
		},
	},
	dauntless_passive_ranged_damage_on_elites_monsters_captains = {
		description = "loc_dauntless_passive_ranged_damage_on_elites_monsters_captains_desc",
		display_name = "loc_dauntless_passive_ranged_damage_on_elites_monsters_captains_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_ranged_damage_on_elites_monsters_captains",
		name = "dauntless_passive_ranged_damage_on_elites_monsters_captains",
		passive = {
			buff_template_name = "dauntless_passive_ranged_damage_on_elites_monsters_captains",
			identifier = "dauntless_passive_ranged_damage_on_elites_monsters_captains",
		},
		format_values = {
			ranged_damage = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_ranged_damage_on_elites_monsters_captains.ranged_damage,
			},
		},
	},
	dauntless_passive_ranged_damage_for_current_health = {
		description = "loc_dauntless_passive_ranged_damage_for_current_health_capped_desc",
		display_name = "loc_dauntless_passive_ranged_damage_for_current_health_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_alternative_damage_boost",
		name = "dauntless_passive_ranged_damage_for_current_health",
		passive = {
			buff_template_name = "dauntless_passive_ranged_damage_for_current_health",
			identifier = "dauntless_passive_ranged_damage_for_current_health",
		},
		format_values = {
			ranged_damage = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_ranged_damage_for_current_health.ranged_damage_per_stack,
			},
			max_ranged_damage = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_ranged_damage_for_current_health.ranged_damage_per_stack * talent_settings.dauntless_passive_ranged_damage_for_current_health.max_stacks,
			},
			max_stacks = {
				format_type = "number",
				value = talent_settings.dauntless_passive_ranged_damage_for_current_health.max_stacks,
			},
			stack_health_threshold = {
				format_type = "number",
				value = talent_settings.dauntless_passive_ranged_damage_for_current_health.stack_health_threshold,
			},
		},
	},
	dauntless_passive_strength_on_ability_used = {
		description = "loc_dauntless_passive_strength_on_ability_used_desc",
		display_name = "loc_dauntless_passive_strength_on_ability_used_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_strength_on_ability_used",
		name = "dauntless_passive_strength_on_ability_used",
		passive = {
			buff_template_name = "dauntless_passive_strength_on_ability_used",
			identifier = "dauntless_passive_strength_on_ability_used",
		},
		format_values = {
			duration = {
				format_type = "number",
				value = talent_settings.dauntless_passive_strength_on_ability_used.duration,
			},
			power_level_modifier = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_strength_on_ability_used.power_level_modifier,
			},
		},
	},
	dauntless_passive_rending_on_weakspot_hit = {
		description = "loc_dauntless_passive_melee_rending_on_weakspot_hit_desc",
		display_name = "loc_dauntless_passive_rending_on_weakspot_hit_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_rending_on_weakspot_hit",
		name = "dauntless_passive_rending_on_weakspot_hit",
		passive = {
			buff_template_name = "dauntless_passive_rending_on_weakspot_hit",
			identifier = "dauntless_passive_rending_on_weakspot_hit",
		},
		format_values = {
			duration = {
				format_type = "number",
				value = talent_settings.dauntless_passive_rending_on_weakspot_hit.duration,
			},
			rending_multiplier = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_rending_on_weakspot_hit.rending_multiplier,
			},
			max_stacks = {
				format_type = "number",
				value = talent_settings.dauntless_passive_rending_on_weakspot_hit.max_stacks,
			},
		},
	},
	dauntless_passive_first_target_hit_gets_burn = {
		description = "loc_dauntless_passive_first_target_hit_gets_burn_desc",
		display_name = "loc_dauntless_passive_first_target_hit_gets_burn_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_first_target_hit_gets_burn",
		passive = {
			buff_template_name = "dauntless_passive_first_target_hit_gets_burn",
			identifier = "dauntless_passive_first_target_hit_gets_burn",
		},
		format_values = {
			burn_chance = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_first_target_hit_gets_burn.burn_chance,
			},
			burn_stacks = {
				format_type = "number",
				value = talent_settings.dauntless_passive_first_target_hit_gets_burn.burn_stacks,
			},
			max_stacks = {
				format_type = "number",
				value = talent_settings.dauntless_passive_first_target_hit_gets_burn.max_stacks,
			},
		},
	},
	dauntless_passive_kills_increase_finesse_damage_until_empty_mag = {
		description = "loc_dauntless_passive_kills_increase_finesse_damage_until_empty_mag_desc",
		display_name = "loc_dauntless_passive_kills_increase_finesse_damage_until_empty_mag_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_kills_increase_finesse_damage_until_empty_mag",
		passive = {
			buff_template_name = "dauntless_passive_kills_increase_finesse_damage_until_empty_mag",
			identifier = "dauntless_passive_kills_increase_finesse_damage_until_empty_mag",
		},
		format_values = {
			max_stacks = {
				format_type = "number",
				value = talent_settings.dauntless_passive_kills_increase_finesse_damage_until_empty_mag.max_stacks,
			},
			finesse_modifier_bonus = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_kills_increase_finesse_damage_until_empty_mag.finesse_modifier_bonus,
			},
		},
	},
	dauntless_passive_melee_hits_increase_attack_speed_and_power = {
		description = "loc_dauntless_passive_melee_hits_increase_attack_speed_and_power_desc",
		display_name = "loc_dauntless_passive_melee_hits_increase_attack_speed_and_power_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_melee_hits_increase_attack_speed_and_power",
		passive = {
			buff_template_name = "dauntless_passive_melee_hits_increase_attack_speed_and_power",
			identifier = "dauntless_passive_melee_hits_increase_attack_speed_and_power",
		},
		format_values = {
			max_stacks = {
				format_type = "number",
				value = talent_settings.dauntless_passive_melee_hits_increase_attack_speed_and_power.max_stacks,
			},
			duration = {
				format_type = "number",
				value = talent_settings.dauntless_passive_melee_hits_increase_attack_speed_and_power.duration,
			},
			attack_speed = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_melee_hits_increase_attack_speed_and_power.attack_speed,
			},
			power_level_modifier = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_melee_hits_increase_attack_speed_and_power.power_level_modifier,
			},
		},
	},
	dauntless_passive_melee_hits_increase_damage_based_on_clip = {
		description = "loc_dauntless_passive_melee_hits_increase_damage_based_on_clip_desc",
		display_name = "loc_dauntless_passive_melee_hits_increase_damage_based_on_clip_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_melee_hits_increase_damage_based_on_clip",
		passive = {
			buff_template_name = "dauntless_passive_melee_hits_increase_damage_based_on_clip",
			identifier = "dauntless_passive_melee_hits_increase_damage_based_on_clip",
		},
		format_values = {
			max_stacks = {
				format_type = "number",
				value = talent_settings.dauntless_passive_melee_hits_increase_damage_based_on_clip.max_stacks,
			},
			duration = {
				format_type = "number",
				value = talent_settings.dauntless_passive_melee_hits_increase_damage_based_on_clip.duration,
			},
			damage_per_stack = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_melee_hits_increase_damage_based_on_clip.damage_per_stack,
			},
		},
	},
	dauntless_passive_melee_kills_increase_ability_resource_restored = {
		description = "loc_dauntless_passive_melee_kills_increase_ability_resource_restored_desc",
		display_name = "loc_dauntless_passive_melee_kills_increase_ability_resource_restored_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_melee_kills_increase_ability_resource_restored",
		name = "dauntless_passive_melee_kills_increase_ability_resource_restored",
		passive = {
			buff_template_name = "dauntless_passive_melee_kills_increase_ability_resource_restored",
			identifier = "dauntless_passive_melee_kills_increase_ability_resource_restored",
		},
		format_values = {
			max_stacks = {
				format_type = "number",
				value = talent_settings.dauntless_passive_melee_kills_increase_ability_resource_restored.max_stacks,
			},
			duration = {
				format_type = "number",
				value = talent_settings.dauntless_passive_melee_kills_increase_ability_resource_restored.duration,
			},
			combat_ability_resource_restored_modifier_per_stack = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_melee_kills_increase_ability_resource_restored.combat_ability_resource_restored_modifier_per_stack,
			},
		},
	},
	dauntless_passive_ranged_specials_and_elite_kills_give_tdr = {
		description = "loc_dauntless_passive_ranged_specials_and_elite_kills_give_tdr_desc",
		display_name = "loc_dauntless_passive_ranged_specials_and_elite_kills_give_tdr_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_ranged_specials_and_elite_kills_give_tdr",
		name = "dauntless_passive_ranged_specials_and_elite_kills_give_tdr",
		passive = {
			buff_template_name = "dauntless_passive_ranged_specials_and_elite_kills_give_tdr",
			identifier = "dauntless_passive_ranged_specials_and_elite_kills_give_tdr",
		},
		format_values = {
			max_stacks = {
				format_type = "number",
				value = talent_settings.dauntless_passive_ranged_specials_and_elite_kills_give_tdr.max_stacks,
			},
			toughness_damage_taken_multiplier_per_stack = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_ranged_specials_and_elite_kills_give_tdr.toughness_damage_taken_multiplier_per_stack,
			},
		},
	},
	dauntless_passive_spread_decrease = {
		description = "loc_dauntless_passive_spread_decrease_desc",
		display_name = "loc_dauntless_passive_spread_decrease_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_spread_decrease",
		passive = {
			buff_template_name = "dauntless_passive_spread_decrease",
			identifier = "dauntless_passive_spread_decrease",
		},
		format_values = {
			spread_modifier = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_passive_spread_decrease",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.spread_modifier,
					},
				},
			},
		},
	},
	dauntless_passive_aoe_suppression_on_ability_usage = {
		description = "loc_dauntless_passive_aoe_suppression_on_ability_usage_desc",
		display_name = "loc_dauntless_passive_aoe_suppression_on_ability_usage_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_aoe_suppression_on_ability_usage",
		passive = {
			buff_template_name = "dauntless_passive_aoe_suppression_on_ability_usage",
			identifier = "dauntless_passive_aoe_suppression_on_ability_usage",
		},
		format_values = {
			range = {
				format_type = "number",
				value = talent_settings.dauntless_passive_aoe_suppression_on_ability_usage.suppression.distance,
			},
		},
	},
	dauntless_passive_toughness_on_block_while_low_toughness = {
		description = "loc_dauntless_passive_toughness_on_block_while_low_toughness_desc",
		display_name = "loc_dauntless_passive_toughness_on_block_while_low_toughness_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_toughness_on_block_while_low_toughness",
		passive = {
			buff_template_name = "dauntless_passive_toughness_on_block_while_low_toughness",
			identifier = "dauntless_passive_toughness_on_block_while_low_toughness",
		},
		format_values = {
			toughness_percent_required = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_toughness_on_block_while_low_toughness.toughness_percent_required,
			},
			toughness_percent = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_toughness_on_block_while_low_toughness.toughness_percent,
			},
		},
	},
	dauntless_passive_increased_ranged_crit_chance = {
		description = "loc_dauntless_passive_increased_ranged_crit_chance_desc",
		display_name = "loc_dauntless_passive_increased_ranged_crit_chance_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_increased_ranged_crit_chance",
		passive = {
			buff_template_name = "dauntless_passive_increased_ranged_crit_chance",
			identifier = "dauntless_passive_increased_ranged_crit_chance",
		},
		format_values = {
			ranged_critical_strike_chance = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_increased_ranged_crit_chance.ranged_critical_strike_chance,
			},
		},
	},
	dauntless_passive_aoe_suppression_on_ability_resource_consumption = {
		description = "loc_dauntless_passive_aoe_suppression_on_ability_resource_consumption_desc",
		display_name = "loc_dauntless_passive_aoe_suppression_on_ability_resource_consumption_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_aoe_suppression_on_ability_resource_consumption",
		passive = {
			buff_template_name = "dauntless_passive_aoe_suppression_on_ability_resource_consumption",
			identifier = "dauntless_passive_aoe_suppression_on_ability_resource_consumption",
		},
		format_values = {
			target_resource_consumption = {
				format_type = "number",
				value = talent_settings.dauntless_passive_aoe_suppression_on_ability_resource_consumption.target_resource_consumption,
			},
			range = {
				format_type = "number",
				value = talent_settings.dauntless_passive_aoe_suppression_on_ability_resource_consumption.suppression.distance,
			},
		},
	},
	dauntless_passive_melee_kills_reload_ammo = {
		description = "loc_dauntless_passive_melee_kills_reload_ammo_desc",
		display_name = "loc_dauntless_passive_melee_kills_reload_ammo_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_melee_kills_reload_ammo",
		name = "dauntless_passive_melee_kills_reload_ammo",
		passive = {
			buff_template_name = "dauntless_passive_melee_kills_reload_ammo",
			identifier = "dauntless_passive_melee_kills_reload_ammo",
		},
		format_values = {
			ammo_replenish_percent = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_melee_kills_reload_ammo.ammo_replenish_percent,
			},
		},
	},
	dauntless_passive_allies_get_toughness_replenishment_and_corruption_resistance = {
		description = "loc_dauntless_passive_you_allies_get_toughness_replenishment_and_corruption_resistance_desc",
		display_name = "loc_dauntless_passive_allies_get_toughness_replenishment_and_corruption_resistance_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_allies_get_toughness_replenishment_and_corruption_resistance",
		name = "dauntless_passive_allies_get_toughness_replenishment_and_corruption_resistance",
		coherency = {
			buff_template_name = "dauntless_passive_allies_get_toughness_replenishment_and_corruption_resistance_coherency",
			identifier = "dauntless_allies_toughness_corruption_boost",
			priority = 4,
		},
		format_values = {
			toughness_replenish_modifier = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_allies_get_toughness_replenishment_and_corruption_resistance.toughness_replenish_modifier,
			},
			corruption_taken_multiplier = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_allies_get_toughness_replenishment_and_corruption_resistance.corruption_taken_multiplier,
			},
		},
	},
	dauntless_passive_strength_on_critical_hit = {
		description = "loc_dauntless_passive_strength_on_critical_hit_desc",
		display_name = "loc_dauntless_passive_strength_on_critical_hit_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_strength_on_critical_hit",
		passive = {
			buff_template_name = "dauntless_passive_strength_on_critical_hit",
			identifier = "dauntless_passive_strength_on_critical_hit",
		},
		format_values = {
			max_stacks = {
				format_type = "number",
				value = talent_settings.dauntless_passive_strength_on_critical_hit.max_stacks,
			},
			duration = {
				format_type = "number",
				value = talent_settings.dauntless_passive_strength_on_critical_hit.duration,
			},
			power_level_modifier = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_strength_on_critical_hit.power_level_modifier,
			},
		},
	},
	dauntless_passive_ammo_gives_ranged_damage = {
		description = "loc_dauntless_passive_ammo_gives_ranged_damage_desc",
		display_name = "loc_dauntless_passive_ammo_gives_ranged_damage_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_ammo_gives_ranged_damage",
		passive = {
			buff_template_name = "dauntless_passive_ammo_gives_ranged_damage",
			identifier = "dauntless_passive_ammo_gives_ranged_damage",
		},
		format_values = {
			max_stacks = {
				format_type = "number",
				value = talent_settings.dauntless_passive_ammo_gives_ranged_damage.max_stacks,
			},
			ammo_per_stack = {
				format_type = "number",
				value = talent_settings.dauntless_passive_ammo_gives_ranged_damage.ammo_per_stack,
			},
			ranged_damage_per_stack = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_ammo_gives_ranged_damage.ranged_damage_per_stack,
			},
			max_ranged_damage = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_ammo_gives_ranged_damage.ranged_damage_per_stack * talent_settings.dauntless_passive_ammo_gives_ranged_damage.max_stacks,
			},
		},
	},
	dauntless_passive_elite_and_special_ranged_kills_increase_ability_resource_restored = {
		description = "loc_dauntless_passive_elite_and_special_ranged_kills_increase_ability_resource_restored_desc",
		display_name = "loc_dauntless_passive_elite_and_special_ranged_kills_increase_ability_resource_restored_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_elite_and_special_ranged_kills_increase_ability_resource_restored",
		name = "dauntless_passive_elite_and_special_ranged_kills_increase_ability_resource_restored",
		passive = {
			buff_template_name = "dauntless_passive_elite_and_special_ranged_kills_increase_ability_resource_restored",
			identifier = "dauntless_passive_elite_and_special_ranged_kills_increase_ability_resource_restored",
		},
		format_values = {
			max_stacks = {
				format_type = "number",
				value = talent_settings.dauntless_passive_elite_and_special_ranged_kills_increase_ability_resource_restored.max_stacks,
			},
			duration = {
				format_type = "number",
				value = talent_settings.dauntless_passive_elite_and_special_ranged_kills_increase_ability_resource_restored.duration,
			},
			combat_ability_resource_restored_modifier = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_elite_and_special_ranged_kills_increase_ability_resource_restored.combat_ability_resource_restored_modifier,
			},
		},
	},
	dauntless_passive_heavy_attacks_increases_heavy_attacks_damage = {
		description = "loc_dauntless_passive_heavy_attacks_increases_heavy_attacks_damage_desc",
		display_name = "loc_dauntless_passive_heavy_attacks_increases_heavy_attacks_damage_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_heavy_attacks_increases_heavy_attacks_damage",
		name = "dauntless_passive_heavy_attacks_increases_heavy_attacks_damage",
		passive = {
			buff_template_name = "dauntless_passive_heavy_attacks_increases_heavy_attacks_damage",
			identifier = "dauntless_passive_heavy_attacks_increases_heavy_attacks_damage",
		},
		format_values = {
			max_stacks = {
				format_type = "number",
				value = talent_settings.dauntless_passive_heavy_attacks_increases_heavy_attacks_damage.max_stacks,
			},
			duration = {
				format_type = "number",
				value = talent_settings.dauntless_passive_heavy_attacks_increases_heavy_attacks_damage.duration,
			},
			melee_heavy_damage = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_heavy_attacks_increases_heavy_attacks_damage.melee_heavy_damage,
			},
		},
	},
	dauntless_passive_damage_reduction_on_hit = {
		description = "loc_dauntless_passive_damage_reduction_on_hit_desc",
		display_name = "loc_dauntless_passive_damage_reduction_on_hit_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_damage_reduction_on_hit",
		passive = {
			buff_template_name = "dauntless_passive_damage_reduction_on_hit",
			identifier = "dauntless_passive_damage_reduction_on_hit",
		},
		format_values = {
			max_stacks = {
				format_type = "number",
				value = talent_settings.dauntless_passive_damage_reduction_on_hit.max_stacks,
			},
			duration = {
				format_type = "number",
				value = talent_settings.dauntless_passive_damage_reduction_on_hit.duration,
			},
			damage_taken_multiplier = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_damage_reduction_on_hit.damage_taken_multiplier,
			},
			critical_strike_chance = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_damage_reduction_on_hit.max_stacks_critical_strike_chance,
			},
		},
	},
	dauntless_passive_double_tag_co_strikes = {
		description = "loc_dauntless_passive_double_tag_co_strikes_desc",
		display_name = "loc_dauntless_passive_double_tag_co_strikes_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_double_tag_co_strikes",
		special_rule = {
			identifier = "dauntless_passive_double_tag_co_strikes",
			special_rule_name = special_rules.dauntless_passive_double_tag_co_strikes,
		},
		format_values = {
			damage = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_passive_double_tag_co_strikes_stack",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.damage,
					},
				},
			},
			duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_double_tag_co_strikes_stack",
					find_value_type = "buff_template",
					path = {
						"duration",
					},
				},
			},
			max_stacks = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_double_tag_co_strikes_stack",
					find_value_type = "buff_template",
					path = {
						"max_stacks",
					},
				},
			},
			ability_resource_cost = {
				format_type = "number",
				value = talent_settings.dauntless_passive_double_tag_co_strikes.ability_resource_cost,
			},
		},
	},
	dauntless_passive_double_tag_stun = {
		description = "loc_dauntless_passive_double_tag_stun_desc",
		display_name = "loc_dauntless_passive_double_tag_stun_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_double_tag_stun",
		special_rule = {
			identifier = "dauntless_passive_double_tag_stun",
			special_rule_name = special_rules.dauntless_passive_double_tag_stun,
		},
		format_values = {
			duration = {
				format_type = "number",
				value = talent_settings.dauntless_passive_double_tag_stun.duration,
			},
			interval = {
				format_type = "number",
				value = talent_settings.dauntless_passive_double_tag_stun.interval,
			},
			ability_resource_cost = {
				format_type = "number",
				value = talent_settings.dauntless_passive_double_tag_stun.ability_resource_cost,
			},
		},
	},
	dauntless_passive_spent_stamina_replenish_toughness = {
		description = "loc_dauntless_passive_spent_stamina_replenish_toughness_desc",
		display_name = "loc_dauntless_passive_spent_stamina_replenish_toughness_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_spent_stamina_replenish_toughness",
		name = "dauntless_passive_spent_stamina_replenish_toughness",
		passive = {
			buff_template_name = "dauntless_passive_spent_stamina_replenish_toughness",
			identifier = "dauntless_passive_spent_stamina_replenish_toughness",
		},
		format_values = {
			stamina = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_spent_stamina_replenish_toughness",
					find_value_type = "buff_template",
					path = {
						"stamina_to_spend",
					},
				},
			},
			toughness = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_passive_spent_stamina_replenish_toughness_buff",
					find_value_type = "buff_template",
					path = {
						"toughness",
					},
				},
			},
			duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_spent_stamina_replenish_toughness_buff",
					find_value_type = "buff_template",
					path = {
						"duration",
					},
				},
			},
		},
	},
	dauntless_passive_toughness_share = {
		description = "loc_dauntless_passive_toughness_share_desc",
		display_name = "loc_dauntless_passive_toughness_share_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_toughness_share",
		name = "dauntless_passive_toughness_share",
		passive = {
			buff_template_name = "dauntless_passive_toughness_share",
			identifier = "dauntless_passive_toughness_share",
		},
		format_values = {
			interval = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_toughness_share",
					find_value_type = "buff_template",
					path = {
						"interval",
					},
				},
			},
			toughness = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_passive_toughness_share",
					find_value_type = "buff_template",
					path = {
						"toughness",
					},
				},
			},
			ally_share = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_passive_toughness_share",
					find_value_type = "buff_template",
					path = {
						"ally_share",
					},
				},
			},
		},
	},
	dauntless_passive_double_tag_oath = {
		description = "loc_dauntless_passive_double_tag_oath_desc",
		display_name = "loc_dauntless_passive_double_tag_oath_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_double_tag_oath",
		special_rule = {
			identifier = "dauntless_passive_double_tag_oath",
			special_rule_name = special_rules.dauntless_passive_double_tag_oath,
		},
		format_values = {
			tag_duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_double_tag_oath_minion_tag",
					find_value_type = "buff_template",
					path = {
						"duration",
					},
				},
			},
			ability_resource = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_double_tag_oath_stack",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.combat_ability_resource_regen_modifier,
					},
				},
			},
			player_buff_duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_double_tag_oath_stack",
					find_value_type = "buff_template",
					path = {
						"duration",
					},
				},
			},
			ability_resource_cost = {
				format_type = "number",
				value = talent_settings.dauntless_passive_double_tag_oath.ability_resource_cost,
			},
		},
	},
	dauntless_passive_double_tag_taunt = {
		description = "loc_dauntless_passive_double_tag_taunt_desc",
		display_name = "loc_dauntless_passive_double_tag_taunt_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_dr_on_elite_specialist_kill",
		name = "dauntless_passive_double_tag_taunt",
		special_rule = {
			identifier = "dauntless_passive_double_tag_taunt",
			special_rule_name = special_rules.dauntless_passive_double_tag_taunt,
		},
		format_values = {
			tag_duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_taunted",
					find_value_type = "buff_template",
					path = {
						"duration",
					},
				},
			},
			damage_taken = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_passive_double_tag_taunt_stack",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.damage_taken_vs_taunted,
					},
				},
				value_manipulation = function (value)
					return math.abs(value) * 100
				end,
			},
			player_buff_duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_taunted",
					find_value_type = "buff_template",
					path = {
						"duration",
					},
				},
			},
			ability_resource_cost = {
				format_type = "number",
				value = talent_settings.dauntless_passive_double_tag_taunt.ability_resource_cost,
			},
		},
	},
	dauntless_passive_increased_move_speed_while_reloading = {
		description = "*+10% Movement Speed while reloading.",
		display_name = "*Reload Move Speed",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_increased_move_speed_while_reloading",
		passive = {
			buff_template_name = "dauntless_passive_increased_move_speed_while_reloading",
			identifier = "dauntless_passive_increased_move_speed_while_reloading",
		},
		format_values = {
			move_speed = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_increased_move_speed_while_reloading",
					find_value_type = "buff_template",
					path = {
						"conditional_stat_buffs",
						stat_buffs.movement_speed,
					},
				},
			},
		},
	},
	dauntless_passive_cleave_ranged_reload = {
		description = "loc_dauntless_passive_cleave_ranged_reload_desc",
		display_name = "loc_dauntless_passive_cleave_ranged_reload_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_cleave_ranged_reload",
		name = "dauntless_passive_cleave_ranged_reload",
		passive = {
			buff_template_name = "dauntless_passive_cleave_ranged_reload",
			identifier = "dauntless_passive_cleave_ranged_reload",
		},
		format_values = {
			ranged_cleave = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_cleave_ranged_reload.ranged_max_hit_mass_attack_modifier,
			},
			num_hits = {
				format_type = "number",
				value = talent_settings.dauntless_passive_cleave_ranged_reload.required_num_hits,
			},
			reload_speed = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_cleave_ranged_reload.reload_speed_per_stack,
			},
			max_stacks = {
				format_type = "number",
				value = talent_settings.dauntless_passive_cleave_ranged_reload.max_stacks,
			},
		},
	},
	dauntless_passive_stamina_on_melee_kill = {
		description = "loc_dauntless_passive_stamina_on_melee_kill_desc",
		display_name = "loc_dauntless_passive_stamina_on_melee_kill_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_stamina_on_melee_kill",
		name = "dauntless_passive_stamina_on_melee_kill",
		passive = {
			buff_template_name = "dauntless_passive_stamina_on_melee_kill",
			identifier = "dauntless_passive_stamina_on_melee_kill",
		},
		format_values = {
			stamina = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_stamina_on_melee_kill.stamina_replenished_percent,
			},
		},
	},
	dauntless_passive_dr_on_elite_specialist_kill = {
		description = "loc_dauntless_passive_dr_on_elite_specialist_kill_desc",
		display_name = "loc_dauntless_passive_dr_on_elite_specialist_kill_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_dr_on_elite_specialist_kill",
		passive = {
			buff_template_name = "dauntless_passive_dr_on_elite_specialist_kill",
			identifier = "dauntless_passive_dr_on_elite_specialist_kill",
		},
		format_values = {
			damage_resistance = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_dr_on_elite_specialist_kill.damage_taken_multiplier,
				value_manipulation = function (value)
					return math_round((1 - value) * 100)
				end,
			},
			duration = {
				format_type = "number",
				value = talent_settings.dauntless_passive_dr_on_elite_specialist_kill.duration,
			},
		},
	},
	dauntless_passive_weapon_handling_improvements = {
		description = "loc_dauntless_passive_weapon_handling_improvements_desc",
		display_name = "loc_dauntless_passive_weapon_handling_improvements_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_weapon_handling_improvements",
		passive = {
			identifier = {
				"dauntless_passive_weapon_handling_improvements",
				"dauntless_passive_weapon_handling_improvements_braced",
			},
			buff_template_name = {
				"dauntless_passive_weapon_handling_improvements",
				"dauntless_passive_weapon_handling_improvements_braced",
			},
		},
		format_values = {
			movement = {
				format_type = "percentage",
				prefix = "-",
				value = talent_settings.dauntless_passive_weapon_handling_improvements.movement_speed_penalty_reduction,
			},
			recoil = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_weapon_handling_improvements.recoil_reduction,
			},
			sway = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_weapon_handling_improvements.sway_reduction,
				value_manipulation = function (value)
					return math_round((1 - value) * 100)
				end,
			},
		},
	},
	dauntless_passive_ranged_dmg_on_elite_kill = {
		description = "loc_dauntless_passive_ranged_dmg_on_elite_kill_desc",
		display_name = "loc_dauntless_passive_ranged_dmg_on_elite_kill_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_ranged_dmg_on_elite_kill",
		name = "dauntless_passive_ranged_dmg_on_elite_kill",
		passive = {
			buff_template_name = "dauntless_passive_ranged_dmg_on_elite_kill",
			identifier = "dauntless_passive_ranged_dmg_on_elite_kill",
		},
		format_values = {
			damage = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_ranged_dmg_on_elite_kill.ranged_damage,
			},
			duration = {
				format_type = "number",
				value = talent_settings.dauntless_passive_ranged_dmg_on_elite_kill.duration,
			},
		},
	},
	dauntless_passive_suppression_immune = {
		description = "loc_dauntless_passive_suppression_immune_desc",
		display_name = "loc_dauntless_passive_suppression_immune_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_suppression_immune",
		name = "dauntless_passive_suppression_immune",
		passive = {
			buff_template_name = "dauntless_passive_suppression_immune",
			identifier = "dauntless_passive_suppression_immune",
		},
		format_values = {
			tdr = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_suppression_immune.toughness_damage_taken_multiplier,
				value_manipulation = function (value)
					return math_round((1 - value) * 100)
				end,
			},
			duration = {
				format_type = "number",
				value = talent_settings.dauntless_passive_suppression_immune.duration,
			},
		},
	},
	dauntless_passive_melee_hits_dmg = {
		description = "loc_dauntless_passive_melee_hits_dmg_desc",
		display_name = "loc_dauntless_passive_melee_hits_dmg_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_melee_hits_dmg",
		name = "dauntless_passive_melee_hits_dmg",
		passive = {
			buff_template_name = "dauntless_passive_melee_hits_dmg",
			identifier = "dauntless_passive_melee_hits_dmg",
		},
		format_values = {
			damage = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_melee_hits_dmg.melee_damage_per_stack,
			},
			duration = {
				format_type = "number",
				value = talent_settings.dauntless_passive_melee_hits_dmg.duration,
			},
			stacks = {
				format_type = "number",
				value = talent_settings.dauntless_passive_melee_hits_dmg.max_stacks,
			},
		},
	},
	dauntless_passive_ranged_faith_scaling = {
		description = "loc_dauntless_passive_ranged_faith_scaling_desc",
		display_name = "loc_dauntless_passive_ranged_faith_scaling_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_ranged_faith_scaling",
		passive = {
			buff_template_name = "dauntless_passive_ranged_faith_scaling",
			identifier = "dauntless_passive_ranged_faith_scaling",
		},
		format_values = {
			damage = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_ranged_faith_scaling.max_ranged_damage,
			},
			tdr = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_ranged_faith_scaling.max_toughness_damage_taken_multiplier,
			},
		},
	},
	dauntless_passive_melee_faith_scaling = {
		description = "loc_dauntless_passive_damage_faith_scaling_desc",
		display_name = "loc_dauntless_passive_melee_faith_scaling_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_melee_faith_scaling",
		name = "dauntless_passive_melee_faith_scaling",
		passive = {
			buff_template_name = "dauntless_passive_melee_faith_scaling",
			identifier = "dauntless_passive_melee_faith_scaling",
		},
		format_values = {
			damage = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_melee_faith_scaling.damage,
			},
			dr = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_melee_faith_scaling.max_damage_taken_multiplier,
			},
		},
	},
	dauntless_passive_ally_ranged_on_ability = {
		description = "loc_dauntless_passive_ally_buffs_on_ability_desc",
		display_name = "loc_dauntless_passive_ally_ranged_on_ability_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_ally_ranged_on_ability",
		name = "dauntless_passive_ally_ranged_on_ability",
		passive = {
			buff_template_name = "dauntless_passive_ally_ranged_on_ability",
			identifier = "dauntless_passive_ally_ranged_on_ability",
		},
		format_values = {
			reload_speed = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_ally_ranged_on_ability.reload_speed,
			},
			movement_speed = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_ally_ranged_on_ability.movement_speed,
			},
			damage = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_ally_ranged_on_ability.damage,
			},
			duration = {
				format_type = "number",
				value = talent_settings.dauntless_passive_ally_ranged_on_ability.duration,
			},
		},
	},
	dauntless_passive_coherency_radius_increase = {
		description = "loc_dauntless_passive_coherency_radius_increase_desc",
		display_name = "loc_dauntless_passive_coherency_radius_increase_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_coherency_radius_increase",
		name = "dauntless_passive_coherency_radius_increase",
		passive = {
			buff_template_name = "dauntless_passive_coherency_radius_increase",
			identifier = "dauntless_passive_coherency_radius_increase",
		},
		format_values = {
			revive_speed = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_coherency_radius_increase.revive_speed_modifier,
			},
			radius = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_coherency_radius_increase.coherency_radius_modifier,
			},
		},
	},
	dauntless_passive_stacking_block_cost_reduction = {
		description = "loc_talent_dauntless_passive_stacking_block_cost_reduction_desc",
		display_name = "loc_talent_dauntless_passive_stacking_block_cost_reduction",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_stacking_block_cost_reduction",
		name = "dauntless_passive_stacking_block_cost_reduction",
		passive = {
			buff_template_name = "dauntless_passive_stacking_block_cost_reduction",
			identifier = "dauntless_passive_stacking_block_cost_reduction",
		},
		format_values = {
			block_cost = {
				format_type = "percentage",
				prefix = "-",
				find_value = {
					buff_template_name = "dauntless_passive_stacking_block_cost_reduction_effect",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.block_cost_multiplier,
					},
				},
				value_manipulation = function (value)
					return math_round((1 - value) * 100)
				end,
			},
			toughness = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_passive_stacking_block_cost_reduction",
					find_value_type = "buff_template",
					path = {
						"toughness_replenish_percent_on_block",
					},
				},
			},
			stacks = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_stacking_block_cost_reduction_effect",
					find_value_type = "buff_template",
					path = {
						"max_stacks",
					},
				},
				value_manipulation = function (value)
					return value - 1
				end,
			},
			cooldown = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_stacking_block_cost_reduction",
					find_value_type = "buff_template",
					path = {
						"cooldown_duration",
					},
				},
			},
		},
	},
	dauntless_passive_improved_revives = {
		description = "loc_talent_dauntless_passive_improved_revives_desc",
		display_name = "loc_dauntless_passive_assist_nearby_players_on_assist_player_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_improved_revives",
		passive = {
			buff_template_name = "dauntless_passive_improved_revives",
			identifier = "dauntless_passive_improved_revives",
		},
		format_values = {
			revive_speed = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_improved_revives",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.revive_speed_modifier,
					},
				},
			},
			range = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_improved_revives",
					find_value_type = "buff_template",
					path = {
						"range",
					},
				},
			},
			golden_health = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_improved_revives",
					find_value_type = "buff_template",
					path = {
						"golden_health_amount",
					},
				},
			},
			duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_improved_revives_effect",
					find_value_type = "buff_template",
					path = {
						"duration",
					},
				},
			},
		},
	},
	dauntless_passive_burn_on_push = {
		description = "loc_talent_dauntless_passive_burn_on_push_desc",
		display_name = "loc_talent_dauntless_passive_burn_on_push",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_burn_on_push",
		passive = {
			buff_template_name = "dauntless_passive_burn_on_push",
			identifier = "dauntless_passive_burn_on_push",
		},
		format_values = {
			stacks = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_burn_on_push",
					find_value_type = "buff_template",
					path = {
						"target_buff_data",
						"num_stacks_on_proc",
					},
				},
			},
			max_stacks = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_burn_on_push",
					find_value_type = "buff_template",
					path = {
						"target_buff_data",
						"max_stacks",
					},
				},
			},
			cooldown = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_burn_on_push",
					find_value_type = "buff_template",
					path = {
						"cooldown_duration",
					},
				},
			},
		},
	},
	dauntless_passive_unkillable = {
		description = "loc_talent_dauntless_passive_unkillable_desc",
		display_name = "loc_talent_dauntless_passive_unkillable",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_unkillable",
		name = "dauntless_passive_unkillable",
		passive = {
			buff_template_name = "dauntless_passive_unkillable",
			identifier = "dauntless_passive_unkillable",
		},
		format_values = {
			self_duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_unkillable_owner_effect",
					find_value_type = "buff_template",
					path = {
						"duration",
					},
				},
			},
			ally_duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_unkillable_ally_effect",
					find_value_type = "buff_template",
					path = {
						"duration",
					},
				},
			},
		},
	},
	dauntless_passive_weakspot_toughness = {
		description = "loc_talent_dauntless_passive_weakspot_toughness_desc",
		display_name = "loc_talent_dauntless_passive_weakspot_toughness",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_weakspot_toughness",
		name = "dauntless_passive_weakspot_toughness",
		passive = {
			buff_template_name = "dauntless_passive_weakspot_toughness",
			identifier = "dauntless_passive_weakspot_toughness",
		},
		format_values = {
			toughness = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_passive_weakspot_toughness",
					find_value_type = "buff_template",
					path = {
						"toughness_replenish_percent",
					},
				},
			},
			tdr = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_passive_weakspot_toughness",
					find_value_type = "buff_template",
					path = {
						"proc_stat_buffs",
						stat_buffs.toughness_damage_taken_multiplier,
					},
				},
				value_manipulation = function (value)
					return math_round((1 - value) * 100)
				end,
			},
			duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_weakspot_toughness",
					find_value_type = "buff_template",
					path = {
						"active_duration",
					},
				},
			},
		},
	},
	dauntless_passive_toughness_boost = {
		description = "loc_dauntless_passive_toughness_and_tdr_desc",
		display_name = "loc_talent_dauntless_passive_toughness_boost",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_toughness_boost",
		name = "dauntless_passive_toughness_boost",
		passive = {
			buff_template_name = "dauntless_passive_toughness_and_tdr",
			identifier = "dauntless_passive_toughness_and_tdr",
		},
		format_values = {
			tdr_min = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_toughness_and_tdr",
					find_value_type = "buff_template",
					path = {
						"lerped_stat_buffs",
						stat_buffs.toughness_damage_taken_multiplier,
						"min",
					},
				},
				value_manipulation = function (value)
					return math.round_with_precision((1 - value) * 100, 2)
				end,
			},
			tdr_max = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_toughness_and_tdr",
					find_value_type = "buff_template",
					path = {
						"lerped_stat_buffs",
						stat_buffs.toughness_damage_taken_multiplier,
						"max",
					},
				},
				value_manipulation = function (value)
					return math.round_with_precision((1 - value) * 100, 2)
				end,
			},
			faith_cost = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_toughness_and_tdr",
					find_value_type = "buff_template",
					path = {
						"target_resource_consumption",
					},
				},
			},
			toughness = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_passive_toughness_and_tdr",
					find_value_type = "buff_template",
					path = {
						"toughness_regen_on_proc",
					},
				},
			},
			duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_toughness_and_tdr",
					find_value_type = "buff_template",
					path = {
						"active_duration",
					},
				},
			},
		},
	},
	dauntless_passive_toughness_on_block = {
		description = "loc_talent_dauntless_passive_toughness_on_block_desc",
		display_name = "loc_talent_dauntless_passive_toughness_on_block",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_toughness_on_block",
		passive = {
			buff_template_name = "dauntless_passive_toughness_on_block",
			identifier = "dauntless_passive_toughness_on_block",
		},
		format_values = {
			toughness = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_passive_toughness_on_block",
					find_value_type = "buff_template",
					path = {
						"toughness_restored_on_proc",
					},
				},
			},
			toughness_instant = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_passive_toughness_on_block",
					find_value_type = "buff_template",
					path = {
						"toughness_percent_replenish_instant",
					},
				},
			},
			toughness_threshold = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_passive_toughness_on_block",
					find_value_type = "buff_template",
					path = {
						"toughness_percent_required_for_instant",
					},
				},
			},
			duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_toughness_on_block",
					find_value_type = "buff_template",
					path = {
						"active_duration",
					},
				},
			},
		},
	},
	dauntless_passive_more_push_after_block = {
		description = "loc_talent_dauntless_passive_more_push_after_block_desc",
		display_name = "loc_talent_dauntless_passive_more_push_after_block",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_more_push_after_block",
		passive = {
			buff_template_name = "dauntless_passive_more_push_after_block",
			identifier = "dauntless_passive_more_push_after_block",
		},
		format_values = {
			impact = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_more_push_after_block",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.push_impact_modifier,
					},
				},
			},
			impact_block = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_more_push_after_block_effect",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.push_impact_modifier,
					},
				},
			},
		},
	},
	dauntless_passive_stun_immunity = {
		description = "loc_talent_dauntless_passive_stun_immunity_improved_desc",
		display_name = "loc_talent_dauntless_passive_stun_immunity",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_stun_immunity",
		name = "dauntless_passive_stun_immunity",
		passive = {
			buff_template_name = "dauntless_passive_stun_immunity",
			identifier = "dauntless_passive_stun_immunity",
		},
		format_values = {
			tdr = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_stun_immunity.toughness_damage_taken_multiplier,
				value_manipulation = function (value)
					if value == nil then
						return 0
					end

					return math_round((1 - value) * 100)
				end,
			},
		},
	},
	dauntless_passive_resist_death = {
		description = "loc_dauntless_passive_resist_death_faith_desc",
		display_name = "loc_dauntless_passive_resist_death_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_resist_death",
		name = "dauntless_passive_resist_death",
		passive = {
			buff_template_name = "dauntless_passive_resist_death",
			identifier = "dauntless_passive_resist_death",
		},
		format_values = {
			full_percentage = {
				format_type = "percentage",
				value = 1,
			},
			faith_cost = {
				format_type = "percentage",
				prefix = "-",
				find_value = {
					buff_template_name = "dauntless_passive_resist_death",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.combat_ability_resource_consumed_multiplier,
					},
				},
				value_manipulation = function (value)
					return math_round((1 - value) * 100)
				end,
			},
			faith_drain_percent = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_resist_death_effect",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.combat_ability_resource_flat_cost_per_second,
					},
				},
			},
			zero_faith_percent = {
				format_type = "percentage",
				value = 0,
			},
		},
	},
	dauntless_passive_wound_bonus = {
		description = "loc_dauntless_passive_wound_bonus_desc",
		display_name = "loc_dauntless_passive_wound_bonus_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_wound_bonus",
		name = "dauntless_passive_wound_bonus",
		passive = {
			buff_template_name = "dauntless_passive_wound_bonus",
			identifier = "dauntless_passive_wound_bonus",
		},
		format_values = {
			wound = {
				format_type = "number",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_wound_bonus",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.extra_max_amount_of_wounds,
					},
				},
			},
			dr = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_passive_wound_bonus",
					find_value_type = "buff_template",
					path = {
						"damage_resistance_per_max_wound",
					},
				},
			},
		},
	},
	dauntless_passive_monster_faith = {
		description = "loc_dauntless_passive_elite_monster_faith_desc",
		display_name = "loc_dauntless_passive_monster_faith_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_monster_faith",
		name = "dauntless_passive_monster_faith",
		passive = {
			buff_template_name = "dauntless_passive_monster_faith",
			identifier = "dauntless_passive_monster_faith",
		},
		format_values = {
			faith_increase = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_monster_faith",
					find_value_type = "buff_template",
					path = {
						"proc_stat_buffs",
						stat_buffs.combat_ability_resource_regen_modifier,
					},
				},
			},
			duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_monster_faith",
					find_value_type = "buff_template",
					path = {
						"active_duration",
					},
				},
			},
		},
	},
	dauntless_passive_alternative_damage_boost = {
		description = "loc_dauntless_passive_alternative_damage_boost_desc",
		display_name = "loc_dauntless_passive_alternative_damage_boost_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_alternative_damage_boost",
		passive = {
			buff_template_name = "dauntless_passive_alternative_damage_boost",
			identifier = "dauntless_passive_alternative_damage_boost",
		},
		format_values = {
			damage = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_alternative_damage_boost",
					find_value_type = "buff_template",
					path = {
						"conditional_stat_buffs",
						stat_buffs.ranged_damage,
					},
				},
			},
		},
	},
	dauntless_passive_ranged_impact = {
		description = "loc_dauntless_passive_ranged_impact_desc",
		display_name = "loc_dauntless_passive_ranged_impact_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_ranged_impact",
		passive = {
			buff_template_name = "dauntless_passive_ranged_impact",
			identifier = "dauntless_passive_ranged_impact",
		},
		format_values = {
			impact = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_ranged_impact",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.ranged_impact_modifier,
					},
				},
			},
			suppression = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_ranged_impact",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.suppression_dealt,
					},
				},
			},
		},
	},
	dauntless_passive_dodge_attack_speed = {
		description = "loc_dauntless_passive_dodge_attack_speed_desc",
		display_name = "loc_dauntless_passive_dodge_attack_speed_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_dodge_attack_speed",
		passive = {
			buff_template_name = "dauntless_passive_dodge_attack_speed",
			identifier = "dauntless_passive_dodge_attack_speed",
		},
		format_values = {
			dodge_count = {
				format_type = "number",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_dodge_attack_speed",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.extra_consecutive_dodges,
					},
				},
			},
			attack_speed = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_dodge_attack_speed",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.attack_speed,
					},
				},
			},
		},
	},
	dauntless_passive_hybrid_damage = {
		description = "loc_dauntless_passive_hybrid_damage_desc",
		display_name = "loc_dauntless_passive_hybrid_damage_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_hybrid_damage",
		passive = {
			buff_template_name = "dauntless_passive_hybrid_damage",
			identifier = "dauntless_passive_hybrid_damage",
		},
		format_values = {
			melee_damage = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_hybrid_damage_melee",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.melee_damage,
					},
				},
			},
			melee_duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_hybrid_damage_melee",
					find_value_type = "buff_template",
					path = {
						"duration",
					},
				},
			},
			ranged_damage = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_hybrid_damage_ranged",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.ranged_damage,
					},
				},
			},
			ranged_duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_hybrid_damage_ranged",
					find_value_type = "buff_template",
					path = {
						"duration",
					},
				},
			},
		},
	},
	dauntless_passive_ranged_defense_while_sprinting = {
		description = "loc_dauntless_passive_sprint_speed_ranged_defense_while_sprinting_desc",
		display_name = "loc_dauntless_passive_ranged_defense_while_sprinting_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_ranged_defense",
		name = "dauntless_passive_ranged_defense_while_sprinting",
		passive = {
			buff_template_name = "dauntless_passive_ranged_defense_while_sprinting",
			identifier = "dauntless_passive_ranged_defense_while_sprinting",
		},
		format_values = {
			damage_reduction = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_ranged_defense_while_sprinting",
					find_value_type = "buff_template",
					path = {
						"conditional_stat_buffs",
						stat_buffs.ranged_damage_taken_multiplier,
					},
				},
				value_manipulation = function (value)
					return math_round((1 - value) * 100)
				end,
			},
			sprint_speed = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_ranged_defense_while_sprinting",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.sprint_movement_speed,
					},
				},
			},
		},
	},
	dauntless_passive_ranged_holy_debuff = {
		description = "loc_dauntless_passive_ranged_holy_debuff_temp_desc",
		display_name = "loc_dauntless_passive_ranged_holy_debuff_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_ranged_holy_debuff",
		name = "dauntless_passive_ranged_holy_debuff",
		passive = {
			buff_template_name = "dauntless_passive_ranged_holy_debuff",
			identifier = "dauntless_passive_ranged_holy_debuff",
		},
		format_values = {
			duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_ranged_holy_debuff_effect",
					find_value_type = "buff_template",
					path = {
						"duration",
					},
				},
			},
			faith_cost = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_ranged_holy_debuff",
					find_value_type = "buff_template",
					path = {
						"target_resource_consumption",
					},
				},
			},
			min_stacks = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_ranged_holy_debuff_effect",
					find_value_type = "buff_template",
					path = {
						"effect_min_stacks",
					},
				},
			},
			stacks = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_ranged_holy_debuff_effect",
					find_value_type = "buff_template",
					path = {
						"effect_max_stacks_per_hit",
					},
				},
			},
			max_stacks = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_ranged_holy_debuff_effect",
					find_value_type = "buff_template",
					path = {
						"effect_max_stacks",
					},
				},
			},
			ammo_percent = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_passive_ranged_holy_debuff_effect",
					find_value_type = "buff_template",
					path = {
						"ammo_percent_for_max_stacks",
					},
				},
			},
			holy_debuff_name = {
				format_type = "loc_string",
				value = "loc_term_glossary_dauntless_holy_debuff",
			},
			close_range = {
				format_type = "number",
				value = DamageSettings.ranged_close,
			},
		},
	},
	dauntless_passive_dodge_toughness = {
		description = "loc_dauntless_passive_dodge_improvements_toughness_desc",
		display_name = "loc_dauntless_passive_dodge_toughness_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_dodge_toughness",
		name = "dauntless_passive_dodge_toughness",
		passive = {
			buff_template_name = "dauntless_passive_dodge_toughness",
			identifier = "dauntless_passive_dodge_toughness",
		},
		format_values = {
			duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_dodge_toughness",
					find_value_type = "buff_template",
					path = {
						"active_duration",
					},
				},
			},
			toughness = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_passive_dodge_toughness",
					find_value_type = "buff_template",
					path = {
						"toughness_restored_on_proc",
					},
				},
			},
			dodge_count = {
				format_type = "number",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_dodge_toughness",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.extra_consecutive_dodges,
					},
				},
			},
		},
	},
	dauntless_passive_ranged_defense = {
		description = "*Gain 25% Toughness Damage Reduction and Golden Health Damage Reduction vs Ranged Attacks",
		display_name = "*Ranged Defense",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_ranged_defense",
		passive = {
			buff_template_name = "dauntless_passive_ranged_defense",
			identifier = "dauntless_passive_ranged_defense",
		},
		format_values = {
			damage_reduction = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_ranged_defense",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.ranged_toughness_damage_taken_multiplier,
					},
				},
				value_manipulation = function (value)
					return math_round((1 - value) * 100)
				end,
			},
		},
	},
	dauntless_passive_sanctification_defense = {
		description = "loc_dauntless_passive_sanctification_defense_desc",
		display_name = "loc_dauntless_passive_sanctification_defense_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_keystone_kills_increase_ability_resource_regeneration",
		name = "dauntless_passive_sanctification_defense",
		passive = {
			buff_template_name = "dauntless_passive_sanctification_defense",
			identifier = "dauntless_passive_sanctification_defense",
		},
		format_values = {
			holy_debuff = {
				format_type = "loc_string",
				value = "loc_term_glossary_dauntless_holy_debuff",
			},
			burn = {
				format_type = "loc_string",
				value = "loc_glossary_term_burning",
			},
			range = {
				format_type = "number",
				value = talent_settings.dauntless_passive_sanctification_defense.range,
			},
			tdr = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_sanctification_defense.toughness_damage_reduction_per_enemy,
			},
			max_tdr = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_sanctification_defense.max_toughness_damage_reduction,
			},
		},
	},
	dauntless_passive_sanctification_rending = {
		description = "loc_dauntless_passive_sanctification_rending_desc",
		display_name = "loc_dauntless_passive_sanctification_rending_name",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_sanctification_rending",
		passive = {
			buff_template_name = "dauntless_passive_sanctification_rending",
			identifier = "dauntless_passive_sanctification_rending",
		},
		format_values = {
			rending = {
				format_type = "percentage",
				prefix = "+",
				value = talent_settings.dauntless_passive_sanctification_rending.rending_multiplier,
			},
			holy_debuff = {
				format_type = "loc_string",
				value = "loc_term_glossary_dauntless_holy_debuff",
			},
			burn = {
				format_type = "loc_string",
				value = "loc_glossary_term_burning",
			},
		},
	},
	dauntless_passive_sanctification_toughness = {
		description = "loc_dauntless_passive_sanctification_toughness_desc",
		display_name = "loc_dauntless_passive_sanctification_toughness_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_first_target_hit_gets_burn",
		name = "dauntless_passive_sanctification_toughness",
		passive = {
			buff_template_name = "dauntless_passive_sanctification_toughness",
			identifier = "dauntless_passive_sanctification_toughness",
		},
		format_values = {
			toughness = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_sanctification_toughness.toughness_per_enemy,
			},
			holy_debuff = {
				format_type = "loc_string",
				value = "loc_term_glossary_dauntless_holy_debuff",
			},
			max_toughness = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_sanctification_toughness.max_toughness,
			},
			burn = {
				format_type = "loc_string",
				value = "loc_glossary_term_burning",
			},
		},
	},
	dauntless_passive_sanctification_toughness_damage_taken = {
		description = "loc_dauntless_passive_sanctification_toughness_damage_taken_desc",
		display_name = "loc_dauntless_passive_sanctification_toughness_damage_taken_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_burn_on_push",
		name = "dauntless_passive_sanctification_toughness_damage_taken",
		passive = {
			buff_template_name = "dauntless_passive_sanctification_toughness_damage_taken",
			identifier = "dauntless_passive_sanctification_toughness_damage_taken",
		},
		format_values = {
			toughness = {
				format_type = "percentage",
				value = talent_settings.dauntless_passive_sanctification_toughness_damage_taken.percent_toughness_regen_over_time,
			},
			duration = {
				format_type = "number",
				value = talent_settings.dauntless_passive_sanctification_toughness_damage_taken.duration,
			},
			stacks = {
				format_type = "number",
				value = talent_settings.dauntless_passive_sanctification_toughness_damage_taken.stacks,
			},
			holy_debuff = {
				format_type = "loc_string",
				value = "loc_term_glossary_dauntless_holy_debuff",
			},
		},
	},
	dauntless_passive_sanctification_melee_hits = {
		description = "loc_dauntless_passive_sanctification_melee_hits_desc",
		display_name = "loc_dauntless_passive_sanctification_melee_hits_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_dodge_attack_speed",
		name = "dauntless_passive_sanctification_melee_hits",
		passive = {
			buff_template_name = "dauntless_passive_sanctification_melee_hits",
			identifier = "dauntless_passive_sanctification_melee_hits",
		},
		format_values = {
			stacks = {
				format_type = "number",
				value = talent_settings.dauntless_passive_sanctification_melee_hits.stacks,
				value_manipulation = function (value)
					return value or 0
				end,
			},
			increased_stacks = {
				format_type = "number",
				value = talent_settings.dauntless_passive_sanctification_melee_hits.increased_stacks,
				value_manipulation = function (value)
					return value or 0
				end,
			},
			holy_debuff = {
				format_type = "loc_string",
				value = "loc_term_glossary_dauntless_holy_debuff",
			},
		},
	},
	dauntless_passive_attack_speed_based_on_faith = {
		description = "loc_dauntless_passive_attack_speed_based_on_faith_desc",
		display_name = "loc_dauntless_passive_increased_melee_attack_speed_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_increased_melee_attack_speed",
		name = "dauntless_passive_attack_speed_based_on_faith",
		passive = {
			buff_template_name = "dauntless_passive_attack_speed_based_on_faith",
			identifier = "dauntless_passive_attack_speed_based_on_faith",
		},
		format_values = {
			attack_speed = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_attack_speed_based_on_faith",
					find_value_type = "buff_template",
					path = {
						"stat_buffs",
						stat_buffs.attack_speed,
					},
				},
			},
			max_attack_speed = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_attack_speed_based_on_faith",
					find_value_type = "buff_template",
					path = {
						"max_attack_speed",
					},
				},
			},
			faith = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_attack_speed_based_on_faith",
					find_value_type = "buff_template",
					path = {
						"ability_resource_per_stack",
					},
				},
			},
		},
	},
	dauntless_passive_toughness_sharing = {
		description = "loc_dauntless_passive_toughness_sharing_desc",
		display_name = "loc_dauntless_passive_toughness_sharing_name",
		icon = "content/ui/textures/icons/talents/dauntless/dauntless_passive_toughness_replenished_while_no_damage_taken",
		name = "dauntless_passive_toughness_sharing",
		passive = {
			buff_template_name = "dauntless_passive_toughness_sharing",
			identifier = "dauntless_passive_toughness_sharing",
		},
		format_values = {
			toughness = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "dauntless_passive_toughness_sharing",
					find_value_type = "buff_template",
					path = {
						"toughness_shared_percentage",
					},
				},
			},
			toughness_replenishment = {
				format_type = "percentage",
				prefix = "+",
				find_value = {
					buff_template_name = "dauntless_passive_toughness_sharing",
					find_value_type = "buff_template",
					path = {
						"toughness_boost",
					},
				},
			},
		},
	},
	dauntless_passive_unkillable_revive = {
		description = "loc_talent_dauntless_passive_unkillable_faith_desc",
		display_name = "loc_talent_dauntless_passive_unkillable",
		icon = "content/ui/textures/icons/talents/placeholder/placeholder_talent_icon",
		name = "dauntless_passive_unkillable_revive",
		passive = {
			buff_template_name = "dauntless_passive_unkillable_revive",
			identifier = "dauntless_passive_unkillable_revive",
		},
		format_values = {
			faith_flat = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_unkillable_revive",
					find_value_type = "buff_template",
					path = {
						"ability_resource_restored",
					},
				},
			},
			duration = {
				format_type = "number",
				find_value = {
					buff_template_name = "dauntless_passive_unkillable_revive_effect",
					find_value_type = "buff_template",
					path = {
						"duration",
					},
				},
			},
		},
	},
	dauntless_iconic_faith = {
		description = "loc_term_glossary_dauntless_act_of_faith_desc",
		display_name = "loc_term_glossary_dauntless_act_of_faith_plural",
		icon = nil,
		name = "dauntless_iconic_holy_debuff",
		format_values = {
			acts_of_faith = {
				format_type = "loc_string",
				value = "loc_term_glossary_dauntless_act_of_faith_plural",
			},
			faith = {
				format_type = "loc_string",
				value = "loc_term_glossary_dauntless_faith",
			},
			faith_amount = {
				format_type = "number",
				value = talent_settings.ability_resource_defaults.base_resource_regen_per_second,
			},
			faith_interval = {},
			max_faith = {
				format_type = "number",
				value = talent_settings.ability_resource_defaults.base_max_resource,
			},
		},
	},
	dauntless_iconic_holy_debuff = {
		description = "loc_term_glossary_dauntless_holy_debuff_desc",
		display_name = "loc_term_glossary_dauntless_holy_debuff",
		icon = nil,
		name = "dauntless_iconic_holy_debuff",
		format_values = {
			holy = {
				format_type = "loc_string",
				value = "loc_term_glossary_dauntless_holy_debuff",
			},
			damage_percentage = {
				format_type = "percentage",
				find_value = {
					buff_template_name = "holy",
					find_value_type = "buff_template",
					path = {
						"damage_percentage",
					},
				},
			},
			interval = {
				format_type = "number",
				find_value = {
					buff_template_name = "holy",
					find_value_type = "buff_template",
					path = {
						"interval",
					},
				},
			},
			max_damage = {
				format_type = "number",
				find_value = {
					buff_template_name = "holy",
					find_value_type = "buff_template",
					path = {
						"max_power_level",
					},
				},
			},
			max_stacks = {
				format_type = "number",
				find_value = {
					buff_template_name = "holy",
					find_value_type = "buff_template",
					path = {
						"max_stacks",
					},
				},
			},
		},
	},
}

return archetype_talents
