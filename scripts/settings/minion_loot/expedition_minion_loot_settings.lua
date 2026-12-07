-- chunkname: @scripts/settings/minion_loot/expedition_minion_loot_settings.lua

ExpeditionMinionLootSettings = {}
ExpeditionMinionLootSettings.renegade_netgunner = {
	frame = "content/ui/materials/icons/portraits/minion_portraits/scab_trapper_portrait",
	max_per_opportunity = 0,
	max_stolen = 0,
	method = "drop_on_death",
}
ExpeditionMinionLootSettings.cultist_mutant = {
	frame = "content/ui/materials/icons/portraits/minion_portraits/mutant_portrait",
	max_per_opportunity = 0,
	max_stolen = 0,
	method = "drop_on_death",
}
ExpeditionMinionLootSettings.chaos_spawn = {
	frame = "content/ui/materials/icons/portraits/minion_portraits/chaos_spawn_portrait",
	max_per_opportunity = 0,
	max_stolen = 0,
	method = "drop_on_death",
}
ExpeditionMinionLootSettings.chaos_beast_of_nurgle = {
	frame = "content/ui/materials/icons/portraits/minion_portraits/beast_of_nurgle_portrait",
	max_per_opportunity = 0,
	max_stolen = 0,
	method = "drop_on_death",
}
ExpeditionMinionLootSettings.chaos_hound = {
	frame = "content/ui/materials/icons/portraits/minion_portraits/chaos_hound_portrait",
	max_per_opportunity = 0,
	method = "direct_drop",
}
ExpeditionMinionLootSettings.chaos_poxwalker_bomber = {
	frame = "content/ui/materials/icons/portraits/minion_portraits/bomber_portrait",
	max_per_opportunity = 0,
	method = "direct_drop",
}
ExpeditionMinionLootSettings.chaos_ogryn_houndmaster = {
	frame = "content/ui/materials/icons/portraits/minion_portraits/chaos_ogryn_houndmaster_portrait",
	max_per_opportunity = 0,
	max_stolen = 0,
	method = "drop_on_death",
}
ExpeditionMinionLootSettings.cultist_captain = {
	frame = "",
	max_per_opportunity = 0,
	max_stolen = 0,
	method = "drop_on_death",
}
ExpeditionMinionLootSettings.renegade_captain = table.clone(ExpeditionMinionLootSettings.cultist_captain)
ExpeditionMinionLootSettings.chaos_armored_hound = table.clone(ExpeditionMinionLootSettings.chaos_hound)
ExpeditionMinionLootSettings.chaos_hound_mutator = table.clone(ExpeditionMinionLootSettings.chaos_hound)

return ExpeditionMinionLootSettings
