-- chunkname: @scripts/settings/dlc/archetypes/dauntless_deluxe_dlc_settings.lua

local STEAM_APP_ID = 5026150
local XBOX_APP_ID = "9P3D1QSPJKHR"
local PSN_APP_ID = "0971843150374773"
local DLCSettings = {
	dlc_id = "dauntless_deluxe",
	image = "content/ui/textures/dlc/dauntless/dt_dauntless_deluxe_store_large",
	loc_name = "loc_dlc_dauntless_name_deluxe",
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
	includes = {
		"dauntless",
		"dauntless_cosmetic",
	},
}

return DLCSettings
