-- chunkname: @scripts/settings/cinematic_video/templates/hli_mission_board_dauntless.lua

local cinematic_video_template = {
	hli_mission_board_dauntless = {
		loop_video = false,
		music = "cinematic_pot",
		start_sound_name = "wwise/events/cinematics/play_cs_hli_mission_board_bink_dauntless_surround",
		stop_only_player_skip = true,
		stop_sound_name = "wwise/events/cinematics/stop_cs_hli_mission_board_bink_dauntless_surround",
		video_name = "content/videos/hli_mission_board",
		packages = {
			"packages/content/videos/hli_mission_board",
		},
		subtitles = {
			{
				currently_playing_subtitle = "loc_dauntless_leader_a__hub_intro_mission_terminal_a_01",
				speaker_name = "dauntless_leader_a",
				subtitle_duration = 8.2,
				subtitle_start = 3.06,
			},
			{
				currently_playing_subtitle = "loc_dauntless_leader_a__hub_intro_mission_terminal_b_01",
				speaker_name = "dauntless_leader_a",
				subtitle_duration = 2.349,
				subtitle_start = 12.67,
			},
			{
				currently_playing_subtitle = "loc_dauntless_leader_a__hub_intro_mission_terminal_c_01",
				speaker_name = "dauntless_leader_a",
				subtitle_duration = 2.5,
				subtitle_start = 15.84,
			},
			{
				currently_playing_subtitle = "loc_dauntless_leader_a__hub_intro_mission_terminal_d_01",
				speaker_name = "dauntless_leader_a",
				subtitle_duration = 2.38,
				subtitle_start = 18.81,
			},
			{
				currently_playing_subtitle = "loc_dauntless_leader_a__hub_intro_mission_terminal_e_01",
				speaker_name = "dauntless_leader_a",
				subtitle_duration = 3.12,
				subtitle_start = 22.93,
			},
			{
				currently_playing_subtitle = "loc_dauntless_leader_a__hub_intro_mission_terminal_f_01",
				speaker_name = "dauntless_leader_a",
				subtitle_duration = 3.73,
				subtitle_start = 27.96,
			},
			{
				currently_playing_subtitle = "loc_dauntless_leader_a__hub_intro_mission_terminal_g_01",
				speaker_name = "dauntless_leader_a",
				subtitle_duration = 1.51,
				subtitle_start = 31.94,
			},
			{
				currently_playing_subtitle = "loc_dauntless_leader_a__hub_intro_mission_terminal_h_01",
				speaker_name = "dauntless_leader_a",
				subtitle_duration = 5.42,
				subtitle_start = 42.1,
			},
			{
				currently_playing_subtitle = "loc_dauntless_leader_a__hub_intro_mission_terminal_i_01",
				speaker_name = "dauntless_leader_a",
				subtitle_duration = 2.049,
				subtitle_start = 47.86,
			},
		},
		post_video_action = {
			action_type = "open_hub_view",
			view_name = "mission_board_view",
		},
	},
}

return cinematic_video_template
