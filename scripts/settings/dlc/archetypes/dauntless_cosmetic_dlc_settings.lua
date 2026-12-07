-- chunkname: @scripts/settings/dlc/archetypes/dauntless_cosmetic_dlc_settings.lua

local STEAM_APP_ID = 5026160
local XBOX_APP_ID = "9P5J2GC807F9"
local PSN_APP_ID = "0676651011092368"
local DLCSettings = {
	dlc_id = "dauntless_cosmetic",
	image = "content/ui/textures/dlc/dauntless/dt_dauntless_deluxe_store_large",
	includes = nil,
	loc_name = "loc_dlc_dauntless_name_cosmetic_upgrade",
	texture_package = "packages/ui/dlc/dauntless",
	steam_dlc_target = STEAM_APP_ID,
	ids = {
		[Backend.AUTH_METHOD_NONE] = {
			id = STEAM_APP_ID,
		},
		[Backend.AUTH_METHOD_STEAM] = {
			id = STEAM_APP_ID,
		},
		[Backend.AUTH_METHOD_XBOXLIVE] = {
			id = XBOX_APP_ID,
		},
		[Backend.AUTH_METHOD_PSN] = {
			id = PSN_APP_ID,
		},
		[Backend.AUTH_METHOD_DEV_USER] = {
			id = STEAM_APP_ID,
		},
		[Backend.AUTH_METHOD_AWS] = {
			id = STEAM_APP_ID,
		},
	},
}

return DLCSettings
