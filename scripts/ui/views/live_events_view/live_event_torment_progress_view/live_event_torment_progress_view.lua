-- chunkname: @scripts/ui/views/live_events_view/live_event_torment_progress_view/live_event_torment_progress_view.lua

require("scripts/ui/views/live_events_view/live_event_track_progress_view/live_event_track_progress_view")

local LiveEventTormentProgressView = class("LiveEventTormentProgressView", "LiveEventTrackProgressView")

LiveEventTormentProgressView.open = function (context)
	Managers.ui:open_view("live_event_torment_progress_view", nil, false, nil, nil, context, nil)
end

LiveEventTormentProgressView.init = function (self, settings, context)
	local config = {
		event_name = "torment_global-2026",
		global_stat = "live_event_torment_witch_damage_dealt",
		global_stat_category = "lw-mb",
		global_track = "torment_global-2026",
		instruction_loc_key = "loc_live_event_torment_progress_view_instruction_text",
		locked_entry_loc_key = "loc_skulls_guns_progress_view_entry_locked",
		mail_category = "track_reward",
		max_interpolation_time = 67,
		show_entry_subtitle = true,
		show_item_rewards = true,
		title_loc_key = "loc_torment_name",
		instruction_text = {
			font_size = 22,
			size = {
				800,
				50,
			},
		},
		grid = {
			column_count = 4,
			row_count = 2,
		},
		materials = {
			button_thumbnail_flipbook = "content/ui/materials/live_events/torment/live_event_torment_button_thumbnail_flipbook",
			left_column_background = "content/ui/materials/live_events/torment/live_event_torment_left_column_background",
			missing_data = "content/ui/materials/live_events/torment/torment_ui_missing_data_distorted",
			progress_bar_fill = "content/ui/materials/live_events/torment/live_event_torment_progress_bar_fill",
		},
		textures = {
			button_frame_glow = "content/ui/textures/live_events/torment/live_event_torment_button_frame_glow",
			metal_frame = "content/ui/textures/live_events/torment/live_event_torment_metal_frame",
			metal_frame_locked = "content/ui/textures/live_events/torment/live_event_torment_metal_frame_locked",
		},
	}

	LiveEventTormentProgressView.super.init(self, config, settings, context)
end

return LiveEventTormentProgressView
