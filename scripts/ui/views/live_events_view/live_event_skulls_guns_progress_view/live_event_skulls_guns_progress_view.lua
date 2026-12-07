-- chunkname: @scripts/ui/views/live_events_view/live_event_skulls_guns_progress_view/live_event_skulls_guns_progress_view.lua

require("scripts/ui/views/live_events_view/live_event_track_progress_view/live_event_track_progress_view")

local LiveEventSkullsGunsProgressView = class("LiveEventSkullsGunsProgressView", "LiveEventTrackProgressView")

LiveEventSkullsGunsProgressView.open = function (context)
	Managers.ui:open_view("live_event_skulls_guns_progress_view", nil, false, nil, nil, context, nil)
end

LiveEventSkullsGunsProgressView.init = function (self, settings, context)
	local config = {
		event_name = "skulls_guns_global-2026",
		global_stat = "live_event_skulls_guns_recovered",
		global_stat_category = "lw-mb",
		global_track = "skulls_guns_global-2026",
		instruction_loc_key = "loc_skulls_guns_progress_view_instruction_text",
		locked_entry_loc_key = "loc_skulls_guns_progress_view_entry_locked",
		mail_category = "track_reward",
		max_interpolation_time = 67,
		show_entry_subtitle = false,
		show_item_rewards = false,
		title_loc_key = "loc_skulls_guns_01_name",
		instruction_text = {
			font_size = 24,
		},
		grid = {
			column_count = 4,
			row_count = 2,
		},
		materials = {
			button_thumbnail_flipbook = "content/ui/materials/live_events/skulls_guns/live_event_skulls_guns_button_thumbnail_flipbook",
			left_column_background = "content/ui/materials/live_events/skulls_guns/live_event_skulls_left_column_background",
			missing_data = "content/ui/materials/live_events/skulls_guns/ui_missing_data_distorted",
			progress_bar_fill = "content/ui/materials/live_events/skulls_guns/live_event_skulls_guns_progress_bar_fill",
		},
		textures = {
			button_frame_glow = "content/ui/textures/live_events/skulls_guns/live_event_skulls_guns_button_frame_glow",
			metal_frame = "content/ui/textures/live_events/skulls_guns/live_event_skulls_guns_metal_frame",
			metal_frame_locked = "content/ui/textures/live_events/skulls_guns/live_event_skulls_guns_metal_frame_locked",
		},
	}

	LiveEventSkullsGunsProgressView.super.init(self, config, settings, context)
end

return LiveEventSkullsGunsProgressView
