-- chunkname: @scripts/settings/game_mode/game_mode_settings_training_grounds.lua

local settings = {
	bot_backfilling_allowed = false,
	cache_local_player_profile = true,
	class_file_name = "scripts/managers/game_mode/game_modes/game_mode_training_grounds",
	default_player_side_name = "heroes",
	disable_hologram = true,
	force_base_talents = true,
	host_singleplay = true,
	name = "training_grounds",
	use_side_color = false,
	vaulting_allowed = true,
	states = {
		"loading",
		"in_game",
		"leaving_game",
		"training_complete",
	},
	side_compositions = {
		{
			color_name = "blue",
			name = "heroes",
			relations = {
				enemy = {
					"villains",
				},
			},
		},
		{
			color_name = "red",
			name = "villains",
			relations = {
				enemy = {
					"heroes",
				},
			},
		},
	},
	side_sub_faction_types = {
		villains = {
			"chaos",
			"cultist",
			"renegade",
		},
	},
	hud_settings = {
		player_composition = "party_and_game_session_players",
	},
	hotkeys = {
		hotkey_system = "system_view",
	},
	hotkeys_disabled_on_gamepad = {
		hotkey_inventory = true,
	},
	default_init_scripted_scenario = {
		alias = "training_grounds",
		name = "default",
	},
	flying_navigation = {
		enable = false,
	},
}

return settings
