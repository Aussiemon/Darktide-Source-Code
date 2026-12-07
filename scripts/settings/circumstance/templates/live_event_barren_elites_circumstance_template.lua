-- chunkname: @scripts/settings/circumstance/templates/live_event_barren_elites_circumstance_template.lua

local BaseLiveEventTemplate = require("scripts/settings/circumstance/templates/base_live_event_template")
local CircumstanceUtils = require("scripts/settings/circumstance/utilities/circumstance_utils")
local core_mutators = {
	"mutator_live_event_barren_gameplay_lua",
	"mutator_live_event_barren_elites_melee_elite_drops",
	"mutator_live_event_barren_elites_monstrosity_drops",
	"mutator_live_event_barren_elites_grenadier_drops",
	"mutator_live_event_barren_elites_ranged_elite_drops",
	"mutator_live_event_barren_elites_drop_small_metal_on_death",
	"mutator_live_event_barren_elites_drop_small_platinum_on_death",
	"mutator_no_hordes",
	"mutator_reduced_ramp_duration_low",
	"mutator_specials_required_challenge_rating",
	"mutator_travel_distance_spawning_specials",
	"mutator_move_specials_timer_when_monster_active",
	"mutator_live_elite_army_less_roamers",
	"mutator_live_event_increase_terror_event_points",
	"mutator_live_elite_army_override_roamer_pack",
	"mutator_only_elite_terror_events",
	"mutator_ignore_roamer_limits",
	"mutator_no_encampments",
}
local templates = table.clone(BaseLiveEventTemplate)

templates["<ID>_gas"] = nil

local base_templates = CircumstanceUtils.inherit(templates, core_mutators, {
	"stats_live_event_barren_elites",
	"no_resource_pickups",
	"health_disable_all_stations",
}, "barren_elites")
local circumstance_templates = table.reduce({
	base_templates,
}, table.merge, {})

circumstance_templates.barren_elites.ui.display_name = "loc_circumstance_barren_elites_default_title"
circumstance_templates.barren_elites.ui.description = "loc_circumstance_barren_elites_default_description"
circumstance_templates.barren_elites_more_res.ui.display_name = "loc_circumstance_barren_elites_increased_resistance_title"
circumstance_templates.barren_elites_more_res.ui.description = "loc_circumstance_barren_elites_increased_resistance_description"
circumstance_templates.barren_elites_waves_spec.ui.display_name = "loc_circumstance_barren_elites_waves_of_specials_title"
circumstance_templates.barren_elites_waves_spec.ui.description = "loc_circumstance_barren_elites_waves_of_specials_description"

table.clear(circumstance_templates.barren_elites_waves_spec.mutators)
table.append(circumstance_templates.barren_elites_waves_spec.mutators, core_mutators)
table.append(circumstance_templates.barren_elites_waves_spec.mutators, {
	"mutator_waves_of_specials",
	"mutator_increase_terror_event_points",
	"mutator_auric_tension_modifier",
})

circumstance_templates.barren_elites_hunt_grou.ui.display_name = "loc_circumstance_barren_elites_hunting_grounds_title"
circumstance_templates.barren_elites_hunt_grou.ui.description = "loc_circumstance_barren_elites_hunting_grounds_description"
circumstance_templates.barren_elites_darkness.ui.display_name = "loc_circumstance_barren_elites_darkness_title"
circumstance_templates.barren_elites_darkness.ui.description = "loc_circumstance_barren_elites_darkness_description"
circumstance_templates.barren_elites_ventilation.ui.display_name = "loc_circumstance_barren_elites_ventilation_title"
circumstance_templates.barren_elites_ventilation.ui.description = "loc_circumstance_barren_elites_ventilation_description"

return circumstance_templates
