-- chunkname: @scripts/settings/boss/grudge_marks/live_event_saints_grudge_grudge_marks_settings.lua

local buffs = {
	live_event_grudge_mark_reckless_buff = {
		damage = 0.25,
		damage_taken_multiplier = 1.1,
		decal_particle_name = "content/fx/particles/enemies/grudgemarks/grudge_mark_aura_saints",
		max_height_difference = 2.5,
		minion_buff_name = "live_event_reckless_minion_buff",
		radius = 8,
		tick_interval = 4,
	},
	live_event_grudge_mark_deflective_buff = {
		decal_particle_name = "content/fx/particles/enemies/grudgemarks/grudge_mark_aura_saints",
		max_height_difference = 2.5,
		minion_buff_name = "live_event_deflective_minion_buff",
		radius = 8,
		random_damage_immunity_chance = 0.5,
		tick_interval = 4,
	},
	live_event_grudge_mark_jinxed_buff = {
		decal_particle_name = "content/fx/particles/enemies/grudgemarks/grudge_mark_aura_saints",
		max_height_difference = 2.5,
		minion_buff_name = "live_event_jinxed_minion_buff",
		radius = 8,
		tick_interval = 4,
	},
	live_event_grudge_mark_resistant_buff = {
		damage_taken_multiplier = 0.7,
		decal_particle_name = "content/fx/particles/enemies/grudgemarks/grudge_mark_aura_saints",
		max_height_difference = 2.5,
		minion_buff_name = "live_event_resistant_buff",
		radius = 8,
		tick_interval = 4,
	},
	live_event_grudge_mark_quickened_buff = {
		attack_speed = 0.15,
		decal_particle_name = "content/fx/particles/enemies/grudgemarks/grudge_mark_aura_saints",
		max_height_difference = 2.5,
		minion_buff_name = "live_event_quickened_buff",
		movement_speed = 0.2,
		radius = 8,
		tick_interval = 4,
	},
	live_event_grudge_mark_lifesteal_buff = {
		beam_interval = 2,
		damage_to_heal_ratio = 40,
		heal_interval = 1,
		max_health_percent_per_interval = 5,
	},
	live_event_grudge_mark_regenerative_buff = {
		interval = 1,
		regeneration_multiplier = 0.02,
		time_until_regen = 3,
	},
	live_event_grudge_mark_slowing_buff = {
		debuff_name = "live_event_slowing_debuff",
	},
	live_event_slowing_debuff = {
		duration = 3,
		movement_speed = -0.2,
	},
	live_event_grudge_mark_vengeful_buff = {
		focus_buff_name = "live_event_vengeful_focus",
		update_interval = 0.5,
	},
	live_event_grudge_mark_steadfast_buff = {
		random_stagger_immunity_chance = 0.5,
	},
}

return buffs
