-- chunkname: @scripts/managers/game_mode/game_modes/expedition/expedition_generation_settings.lua

local CLIENT_RPCS = {
	"rpc_load_and_spawn_location",
	"rpc_expedition_start_despawning_levels",
	"rpc_register_expedition_level",
	"rpc_expedition_on_location_setup",
}
local SERVER_RPCS = {
	"rpc_server_location_loaded_and_spawned_by_player",
	"rpc_server_expedition_levels_despawned_by_player",
}
local expedition_generation_settings = {
	client_rpcs = CLIENT_RPCS,
	server_rpcs = SERVER_RPCS,
}

return settings("ExpeditionGenerationSettings", expedition_generation_settings)
