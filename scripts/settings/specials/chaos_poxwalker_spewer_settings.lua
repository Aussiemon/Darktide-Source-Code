-- chunkname: @scripts/settings/specials/chaos_poxwalker_spewer_settings.lua

local STATES = table.index_lookup_table("passive", "aiming", "shooting")
local chaos_poxwalker_spewer_settings = {
	geometry_collision_filter = "filter_minion_shooting_geometry",
	sfx_tail_duration = 3,
	states = STATES,
	cone = {
		dodge_half_angle = 12,
		force_field_sample_spacing = 0.5,
		half_angle = 20,
		landing_probe_depth = 3,
		max_height_difference = 2.5,
		range = 5,
		sweep_radius = 0.4,
	},
	vfx = {
		cone_particle = "content/fx/particles/enemies/poxwalker_spewer/chaos_poxwalker_spewer_vomit",
		cone_particle_base_range = 5,
		cone_particle_height_scale = 1,
		cone_velocity_variable_name = "velocity",
		from_node = "j_jaw",
	},
	sfx = {
		aim_sfx_event = "wwise/events/minions/play_enemy_poxwalker_spewer_vce_pre_vomit",
		impact_sfx_start_event = "wwise/events/minions/play_beast_of_nurgle_vomit_ground_impact",
		looping_sfx_start_event = "wwise/events/minions/play_enemy_poxwalker_spewer_vce_vomit",
		looping_sfx_stop_event = "wwise/events/minions/stop_enemy_poxwalker_spewer_vce_vomit",
		puked_on_stinger_event = "wwise/events/minions/play_poxwalker_spewer_puke_stinger",
		spawn_stinger_event = "wwise/events/minions/play_poxwalker_spewer_spawn_stinger",
	},
	liquid = {
		area_template_name = "chaos_poxwalker_spewer_vomit",
		brush_size = 1,
		max_paint_distance = 6,
		place_timing_speed = 10,
		sample_spacing = 0.75,
		start_distance = 1,
	},
}

return settings("ChaosPoxwalkerSpewerSettings", chaos_poxwalker_spewer_settings)
