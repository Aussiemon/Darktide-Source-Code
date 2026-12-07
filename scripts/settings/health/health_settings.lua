-- chunkname: @scripts/settings/health/health_settings.lua

local health_settings = {}

health_settings.golden_health = {
	decay_amount = 1,
	decay_grace_time = 10,
	decay_interval = 0.5,
}

return settings("HealthSettings", health_settings)
