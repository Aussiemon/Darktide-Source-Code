-- chunkname: @scripts/ui/constant_elements/elements/mission_lobby_status/constant_element_mission_lobby_status_settings.lua

local ready_slot_margin = 5
local constant_element_mission_lobby_status_settings = {
	ready_slot_size = {
		22 + ready_slot_margin,
		55,
	},
	menu_position = {
		2,
		0,
	},
	hide_in_view = {
		inventory_background_view = true,
	},
}

return settings("ConstantMissionLobbyStatusSettings", constant_element_mission_lobby_status_settings)
