-- chunkname: @scripts/settings/onboarding_settings.lua

local onboarding_settings = {
	onboarding_hub_destinations = table.enum_from_array({
		"default",
		"adventure",
		"mission_board",
		"expeditions",
	}),
}

return settings("OnboardingSettings", onboarding_settings)
