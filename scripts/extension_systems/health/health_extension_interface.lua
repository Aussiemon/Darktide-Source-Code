-- chunkname: @scripts/extension_systems/health/health_extension_interface.lua

local HealthExtensionInterface = {
	"pre_update",
	"add_damage",
	"add_heal",
	"current_health",
	"current_health_percent",
	"max_health",
	"damage_taken",
	"total_damage_taken",
	"permanent_damage_taken_percent",
	"permanent_damage_taken",
	"add_golden_health",
	"remove_golden_health",
	"max_golden_health",
	"golden_health",
	"health_depleted",
	"is_alive",
	"is_invulnerable",
	"is_unkillable",
	"max_wounds",
	"num_wounds",
	"set_invulnerable",
	"set_unkillable",
	"set_last_damaging_unit",
	"last_damaging_unit",
	"last_hit_zone_name",
	"last_hit_was_critical",
	"was_hit_by_critical_hit_this_render_frame",
}

return HealthExtensionInterface
