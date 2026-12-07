-- chunkname: @scripts/ui/hud/elements/mission_objective_feed/hud_element_mission_objective_feed_definitions.lua

local Date = require("scripts/foundation/utilities/date")
local ColorUtilities = require("scripts/utilities/ui/colors")
local HudElementMissionObjectiveFeedSettings = require("scripts/ui/hud/elements/mission_objective_feed/hud_element_mission_objective_feed_settings")
local MasterItems = require("scripts/backend/master_items")
local Promise = require("scripts/foundation/utilities/promise")
local Text = require("scripts/utilities/ui/text")
local UIFontSettings = require("scripts/managers/ui/ui_font_settings")
local UIHudSettings = require("scripts/settings/ui/ui_hud_settings")
local UISettings = require("scripts/settings/ui/ui_settings")
local UIWidget = require("scripts/managers/ui/ui_widget")
local UIWorkspaceSettings = require("scripts/settings/ui/ui_workspace_settings")
local WalletSettings = require("scripts/settings/wallet_settings")
local header_size = HudElementMissionObjectiveFeedSettings.header_size
local icon_size = {
	32,
	32,
}
local live_event_text_width = header_size[1] - icon_size[1] - 20 - 18
local scenegraph_definition = {
	screen = UIWorkspaceSettings.screen,
	area = {
		horizontal_alignment = "right",
		parent = "screen",
		vertical_alignment = "top",
		size = {
			header_size[1],
			200,
		},
		position = {
			-50,
			50,
			1,
		},
	},
	background = {
		horizontal_alignment = "right",
		parent = "area",
		vertical_alignment = "top",
		size = {
			header_size[1],
			50,
		},
		position = {
			0,
			0,
			1,
		},
	},
	pivot = {
		horizontal_alignment = "right",
		parent = "background",
		vertical_alignment = "top",
		size = {
			header_size[1],
			50,
		},
		position = {
			10,
			0,
			1,
		},
	},
	live_event_background = {
		horizontal_alignment = "center",
		parent = "background",
		vertical_alignment = "top",
		size = {
			header_size[1],
			200,
		},
		position = {
			0,
			0,
			1,
		},
	},
	live_event_text_area = {
		horizontal_alignment = "right",
		parent = "live_event_background",
		vertical_alignment = "top",
		size = {
			live_event_text_width,
			200,
		},
		position = {
			-8,
			4,
			1,
		},
	},
}
local alert_size = {
	header_size[1] - 10,
	30,
}
local alert_text_style = table.clone(UIFontSettings.hud_body)

alert_text_style.horizontal_alignment = "left"
alert_text_style.vertical_alignment = "bottom"
alert_text_style.text_horizontal_alignment = "center"
alert_text_style.text_vertical_alignment = "center"
alert_text_style.font_size = 20
alert_text_style.offset = {
	0,
	-1,
	7,
}
alert_text_style.size = alert_size
alert_text_style.text_color = {
	255,
	70,
	38,
	0,
}
alert_text_style.drop_shadow = true

local function create_mission_objective(scenegraph_id)
	local header_font_settings = UIFontSettings.hud_body
	local drop_shadow = true
	local header_font_color = HudElementMissionObjectiveFeedSettings.base_color
	local bar_icon_size = {
		24,
		24,
	}
	local icon_offset = 10
	local side_offset = 10
	local bar_offset = {
		icon_size[1] + side_offset + icon_offset,
		1,
		0,
	}
	local bar_size = {
		header_size[1] - (bar_offset[1] + icon_offset + side_offset * 2),
		10,
	}
	local pass_definitions = {
		{
			pass_type = "texture",
			style_id = "icon",
			value = "content/ui/materials/icons/objectives/bonus",
			value_id = "icon",
			style = {
				horizontal_alignment = "left",
				vertical_alignment = "center",
				size = icon_size,
				offset = {
					icon_offset,
					0,
					6,
				},
				color = UIHudSettings.color_tint_main_1,
				default_color = UIHudSettings.color_tint_main_1,
				alert_color = HudElementMissionObjectiveFeedSettings.alert_color,
			},
		},
		{
			pass_type = "text",
			style_id = "header_text",
			value = "<header_text>",
			value_id = "header_text",
			style = {
				text_horizontal_alignment = "left",
				text_vertical_alignment = "center",
				vertical_alignment = "top",
				offset = {
					bar_offset[1],
					0,
					6,
				},
				default_offset = {
					bar_offset[1],
					0,
					6,
				},
				font_type = header_font_settings.font_type,
				font_size = header_font_settings.font_size,
				text_color = header_font_color,
				default_text_color = header_font_color,
				alert_text_color = HudElementMissionObjectiveFeedSettings.alert_color,
				drop_shadow = drop_shadow,
				size = {
					header_size[1] - (side_offset * 2 + icon_size[2] * 2),
				},
			},
		},
		{
			pass_type = "texture",
			style_id = "bar_background",
			value = "content/ui/materials/backgrounds/default_square",
			style = {
				vertical_alignment = "center",
				offset = {
					bar_offset[1],
					bar_offset[2],
					6,
				},
				default_offset = {
					bar_offset[1],
					bar_offset[2],
					6,
				},
				size = bar_size,
				color = {
					150,
					0,
					0,
					0,
				},
			},
			visibility_function = function (content)
				return content.show_bar
			end,
		},
		{
			pass_type = "texture",
			style_id = "bar",
			value = "content/ui/materials/backgrounds/default_square",
			style = {
				vertical_alignment = "center",
				offset = {
					bar_offset[1],
					bar_offset[2],
					7,
				},
				default_offset = {
					bar_offset[1],
					bar_offset[2],
					7,
				},
				size = bar_size,
				default_length = bar_size[1],
			},
			visibility_function = function (content)
				return content.show_bar
			end,
		},
		{
			pass_type = "texture",
			style_id = "bar_icon",
			value = "content/ui/materials/icons/objectives/bonus",
			value_id = "bar_icon",
			style = {
				horizontal_alignment = "left",
				vertical_alignment = "center",
				offset = {
					bar_offset[1],
					bar_offset[2],
					8,
				},
				default_offset = {
					bar_offset[1],
					bar_offset[2],
					8,
				},
				size = bar_icon_size,
				color = UIHudSettings.color_tint_main_1,
				default_color = UIHudSettings.color_tint_main_1,
				alert_color = HudElementMissionObjectiveFeedSettings.alert_color,
			},
			visibility_function = function (content)
				return content.bar_icon and content.show_bar
			end,
		},
		{
			pass_type = "text",
			style_id = "counter_text",
			value = "",
			value_id = "counter_text",
			style = {
				horizontal_alignment = "right",
				text_horizontal_alignment = "right",
				text_vertical_alignment = "center",
				vertical_alignment = "top",
				offset = {
					-(side_offset * 2),
					0,
					6,
				},
				font_type = header_font_settings.font_type,
				font_size = header_font_settings.font_size,
				text_color = header_font_color,
				default_text_color = header_font_color,
				alert_text_color = HudElementMissionObjectiveFeedSettings.alert_color,
				drop_shadow = drop_shadow,
				size = {
					bar_size[1],
				},
			},
		},
		{
			pass_type = "text",
			style_id = "timer_text",
			value = "",
			value_id = "timer_text",
			style = {
				font_size = 26,
				text_horizontal_alignment = "left",
				text_vertical_alignment = "center",
				vertical_alignment = "top",
				offset = {
					0,
					0,
					6,
				},
				default_offset = {
					header_size[1] - side_offset * 2,
					0,
					6,
				},
				font_type = header_font_settings.font_type,
				text_color = header_font_color,
				default_text_color = header_font_color,
				alert_text_color = HudElementMissionObjectiveFeedSettings.alert_color,
				drop_shadow = drop_shadow,
				size = {
					header_size[1],
				},
			},
		},
		{
			pass_type = "multi_texture",
			style_id = "player_icons_background",
			value = "content/ui/materials/icons/system/escape/social",
			value_id = "player_icons_background",
			style = {
				amount = 4,
				horizontal_alignment = "right",
				spacing = -8,
				vertical_alignment = "top",
				offset = {
					-(icon_size[1] * 4 + -32),
					0,
					7,
				},
				size = {
					icon_size[1],
					icon_size[2],
				},
				color = {
					165,
					0,
					0,
					0,
				},
				default_color = ColorUtilities.clone(UIHudSettings.color_tint_main_1),
				alert_color = HudElementMissionObjectiveFeedSettings.alert_color,
			},
			visibility_function = function (content)
				return content.objective_require_players
			end,
		},
		{
			pass_type = "multi_texture",
			style_id = "player_icons_required",
			value = "content/ui/materials/icons/system/escape/social_empty",
			value_id = "player_icons_required",
			style = {
				amount = 4,
				horizontal_alignment = "right",
				spacing = -8,
				vertical_alignment = "top",
				offset = {
					-(icon_size[1] * 4 + -32),
					0,
					8,
				},
				size = {
					icon_size[1],
					icon_size[2],
				},
				color = Color.terminal_text_header(185, true),
				default_color = ColorUtilities.clone(UIHudSettings.color_tint_main_1),
				alert_color = HudElementMissionObjectiveFeedSettings.alert_color,
			},
			change_function = function (content, style, _, dt)
				style.amount = content.required_players or 0
			end,
			visibility_function = function (content)
				return content.objective_require_players
			end,
		},
		{
			pass_type = "multi_texture",
			style_id = "player_icons",
			value = "content/ui/materials/icons/system/escape/social",
			value_id = "player_icons",
			style = {
				amount = 4,
				horizontal_alignment = "right",
				spacing = -8,
				vertical_alignment = "top",
				offset = {
					-(icon_size[1] * 4 + -32),
					0,
					9,
				},
				size = {
					icon_size[1],
					icon_size[2],
				},
				color = Color.terminal_text_header(255, true),
				default_color = ColorUtilities.clone(UIHudSettings.color_tint_main_1),
				alert_color = HudElementMissionObjectiveFeedSettings.alert_color,
			},
			visibility_function = function (content)
				return content.objective_require_players
			end,
			change_function = function (content, style, _, dt)
				style.amount = content.available_players or 0

				local state = content.ui_state
				local color = state == "alert" and style.alert_color or style.default_color

				style.color = ColorUtilities.color_copy(color, style.color, true)
			end,
		},
		{
			pass_type = "multi_texture",
			style_id = "objective_progress_indicators_background",
			value = "content/ui/materials/buttons/triangle",
			value_id = "objective_progress_indicators_background",
			style = {
				amount = 4,
				horizontal_alignment = "left",
				spacing = 0,
				vertical_alignment = "center",
				offset = {
					bar_offset[1],
					0,
					7,
				},
				size = {
					10,
					10,
				},
				color = {
					165,
					0,
					0,
					0,
				},
				default_color = ColorUtilities.clone(UIHudSettings.color_tint_main_1),
				alert_color = HudElementMissionObjectiveFeedSettings.alert_color,
			},
			visibility_function = function (content)
				return content.ui_state ~= "alert" and content.objective_require_players and content.show_bar
			end,
		},
		{
			pass_type = "multi_texture",
			style_id = "objective_progress_indicators",
			value = "content/ui/materials/buttons/triangle",
			value_id = "objective_progress_indicators",
			style = {
				amount = 4,
				horizontal_alignment = "left",
				spacing = 0,
				vertical_alignment = "center",
				offset = {
					bar_offset[1],
					0,
					8,
				},
				size = {
					10,
					10,
				},
				color = Color.terminal_text_header(255, true),
				default_color = ColorUtilities.clone(UIHudSettings.color_tint_main_1),
				alert_color = HudElementMissionObjectiveFeedSettings.alert_color,
			},
			visibility_function = function (content)
				return content.ui_state ~= "alert" and content.objective_require_players and content.show_bar
			end,
			change_function = function (content, style, _, dt)
				style.amount = content.available_players or 0

				local state = content.ui_state
				local color = state == "alert" and style.alert_color or style.default_color

				style.color = {
					255,
					color[2],
					color[3],
					color[4],
				}
			end,
		},
		{
			pass_type = "text",
			style_id = "alert_text",
			value = "",
			value_id = "alert_text",
			style = {
				text_horizontal_alignment = "left",
				text_vertical_alignment = "bottom",
				vertical_alignment = "top",
				offset = {
					bar_offset[1],
					-2,
					6,
				},
				default_offset = {
					bar_offset[1],
					-2,
					6,
				},
				font_type = header_font_settings.font_type,
				font_size = header_font_settings.font_size - 2,
				text_color = HudElementMissionObjectiveFeedSettings.alert_color,
				default_text_color = HudElementMissionObjectiveFeedSettings.alert_color,
				alert_text_color = HudElementMissionObjectiveFeedSettings.alert_color,
				drop_shadow = drop_shadow,
				size = {
					header_size[1] - (side_offset * 2 + icon_size[2] * 2),
				},
			},
			visibility_function = function (content, style)
				return content.ui_state == "alert" and content.alert_text and content.alert_text ~= ""
			end,
		},
	}

	return UIWidget.create_definition(pass_definitions, scenegraph_id, nil, header_size)
end

local function create_mission_objective_overarching(scenegraph_id)
	local header_font_settings = UIFontSettings.hud_body
	local drop_shadow = false
	local header_font_color = HudElementMissionObjectiveFeedSettings.base_color
	local bar_icon_size = {
		24,
		24,
	}
	local icon_offset = 10
	local side_offset = 10
	local bar_offset = {
		icon_size[1] + side_offset + icon_offset,
		1,
		0,
	}
	local bar_size = {
		header_size[1] - (bar_offset[1] + icon_offset + side_offset * 2),
		10,
	}
	local pass_definitions = {
		{
			pass_type = "texture",
			style_id = "icon",
			value = "content/ui/materials/icons/objectives/bonus",
			value_id = "icon",
			style = {
				horizontal_alignment = "left",
				vertical_alignment = "center",
				size = icon_size,
				offset = {
					icon_offset,
					0,
					6,
				},
				default_offset = {
					icon_offset,
					0,
					6,
				},
				color = UIHudSettings.color_tint_main_1,
				default_color = UIHudSettings.color_tint_main_1,
				alert_color = HudElementMissionObjectiveFeedSettings.alert_color,
			},
		},
		{
			pass_type = "text",
			style_id = "header_text",
			value = "<header_text>",
			value_id = "header_text",
			style = {
				text_horizontal_alignment = "left",
				text_vertical_alignment = "center",
				vertical_alignment = "top",
				offset = {
					bar_offset[1],
					0,
					6,
				},
				default_offset = {
					bar_offset[1],
					0,
					6,
				},
				font_type = header_font_settings.font_type,
				font_size = header_font_settings.font_size,
				text_color = header_font_color,
				default_text_color = header_font_color,
				alert_text_color = HudElementMissionObjectiveFeedSettings.alert_color,
				drop_shadow = drop_shadow,
				size = {
					header_size[1] - (side_offset * 2 + icon_size[2] * 2),
				},
			},
		},
		{
			pass_type = "texture",
			style_id = "bar_background",
			value = "content/ui/materials/backgrounds/default_square",
			style = {
				vertical_alignment = "center",
				offset = {
					bar_offset[1],
					bar_offset[2],
					6,
				},
				default_offset = {
					bar_offset[1],
					bar_offset[2],
					6,
				},
				size = bar_size,
				color = {
					150,
					0,
					0,
					0,
				},
			},
			visibility_function = function (content)
				return content.show_bar
			end,
		},
		{
			pass_type = "texture",
			style_id = "bar",
			value = "content/ui/materials/backgrounds/default_square",
			style = {
				vertical_alignment = "center",
				offset = {
					bar_offset[1],
					bar_offset[2],
					7,
				},
				default_offset = {
					bar_offset[1],
					bar_offset[2],
					7,
				},
				size = bar_size,
				default_length = bar_size[1],
			},
			visibility_function = function (content)
				return content.show_bar
			end,
		},
		{
			pass_type = "texture",
			style_id = "bar_icon",
			value = "content/ui/materials/icons/objectives/bonus",
			value_id = "bar_icon",
			style = {
				horizontal_alignment = "left",
				vertical_alignment = "center",
				offset = {
					bar_offset[1],
					bar_offset[2],
					8,
				},
				default_offset = {
					bar_offset[1],
					bar_offset[2],
					8,
				},
				size = bar_icon_size,
				color = UIHudSettings.color_tint_main_1,
				default_color = UIHudSettings.color_tint_main_1,
				alert_color = HudElementMissionObjectiveFeedSettings.alert_color,
			},
			visibility_function = function (content)
				return content.bar_icon and content.show_bar
			end,
		},
		{
			pass_type = "text",
			style_id = "counter_text",
			value = "",
			value_id = "counter_text",
			style = {
				text_horizontal_alignment = "right",
				text_vertical_alignment = "center",
				vertical_alignment = "top",
				offset = {
					bar_offset[1],
					0,
					6,
				},
				font_type = header_font_settings.font_type,
				font_size = header_font_settings.font_size,
				text_color = header_font_color,
				default_text_color = header_font_color,
				alert_text_color = HudElementMissionObjectiveFeedSettings.alert_color,
				drop_shadow = drop_shadow,
				size = {
					bar_size[1],
				},
			},
		},
		{
			pass_type = "text",
			style_id = "timer_text",
			value = "",
			value_id = "timer_text",
			style = {
				font_size = 26,
				text_horizontal_alignment = "left",
				text_vertical_alignment = "center",
				vertical_alignment = "top",
				offset = {
					0,
					0,
					6,
				},
				default_offset = {
					header_size[1] - side_offset * 2,
					0,
					6,
				},
				font_type = header_font_settings.font_type,
				text_color = header_font_color,
				alert_text_color = HudElementMissionObjectiveFeedSettings.alert_color,
				default_text_color = header_font_color,
				drop_shadow = drop_shadow,
				size = {
					bar_size[1],
				},
			},
		},
	}

	return UIWidget.create_definition(pass_definitions, scenegraph_id, nil, header_size)
end

local function create_mission_objective_warning(scenegraph_id)
	local pass_definitions = {
		{
			pass_type = "texture",
			style_id = "hazard_above",
			value = "content/ui/materials/patterns/diagonal_lines_pattern_01",
			style = {
				offset = {
					0,
					0,
					1,
				},
				size = {
					alert_size[1],
				},
				alert_color = HudElementMissionObjectiveFeedSettings.alert_color,
				material_values = {
					speed = 0,
				},
			},
		},
	}

	return UIWidget.create_definition(pass_definitions, scenegraph_id, nil, {
		header_size[1],
		15,
	})
end

local function create_mission_objective_alert_info(scenegraph_id)
	local pass_definitions = {
		{
			pass_type = "text",
			style_id = "warning_text",
			value_id = "warning_text",
			value = Utf8.upper(Localize("loc_objective_op_train_alert_header")),
			style = alert_text_style,
		},
		{
			pass_type = "rect",
			style_id = "warning_background",
			style = {
				horizontal_alignment = "left",
				vertical_alignment = "bottom",
				offset = {
					0,
					0,
					1,
				},
				size = alert_size,
				color = {
					230,
					255,
					151,
					29,
				},
			},
		},
	}

	return UIWidget.create_definition(pass_definitions, scenegraph_id, nil, alert_size)
end

local live_event_sub_header = UIWidget.create_definition({
	{
		pass_type = "text",
		style_id = "text",
		value = "",
		value_id = "text",
		style = {
			drop_shadow = true,
			font_size = 14,
			text_horizontal_alignment = "center",
			text_vertical_alignment = "top",
			offset = {
				0,
				0,
				6,
			},
			font_type = UIFontSettings.hud_body.font_type,
			text_color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.bar,
			alert_text_color = HudElementMissionObjectiveFeedSettings.alert_color,
		},
	},
}, "live_event_text_area", nil, {
	live_event_text_width,
	18,
}, nil, {
	init = function (self, context, ui_renderer)
		self.content.text = Localize(context.text)
		self.content.size[2] = 4 + Text.text_height(ui_renderer, self.content.text, self.style.text, {
			live_event_text_width,
		})
	end,
	destroy = function (self)
		return
	end,
})
local live_event_title = UIWidget.create_definition({
	{
		pass_type = "text",
		style_id = "text",
		value = "",
		value_id = "text",
		style = {
			drop_shadow = true,
			font_size = 20,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "top",
			offset = {
				0,
				0,
				6,
			},
			font_type = UIFontSettings.hud_body.font_type,
			text_color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.header_text,
			alert_text_color = HudElementMissionObjectiveFeedSettings.alert_color,
		},
	},
	{
		pass_type = "text",
		style_id = "timer",
		value = "",
		value_id = "timer",
		style = {
			drop_shadow = true,
			font_size = 20,
			text_horizontal_alignment = "right",
			text_vertical_alignment = "top",
			offset = {
				0,
				0,
				6,
			},
			font_type = UIFontSettings.hud_body.font_type,
			text_color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.header_text,
			alert_text_color = HudElementMissionObjectiveFeedSettings.alert_color,
		},
	},
}, "live_event_text_area", nil, {
	live_event_text_width,
	32,
}, nil, {
	init = function (self, context, ui_renderer)
		self.content.text = Localize(context.text)
		self.content.size[2] = 8 + Text.text_height(ui_renderer, self.content.text, self.style.text, {
			live_event_text_width,
		})
		self._resets_at = context.resets_at or {}

		self:_update_timer()
	end,
	_update_timer = function (self)
		local epoch_time = Managers.backend:get_server_time() / 1000
		local min_seconds_until_reset

		for _, time in ipairs(self._resets_at) do
			local seconds_until_reset = Date.seconds_until_time(epoch_time, time)

			if seconds_until_reset and (not min_seconds_until_reset or seconds_until_reset < min_seconds_until_reset) then
				min_seconds_until_reset = seconds_until_reset
			end
		end

		self.content.timer = min_seconds_until_reset and Text.format_time_span_localized(min_seconds_until_reset, true) or ""
		self._hearthbeat = Promise.delay(1)

		self._hearthbeat:next(callback(self, "_update_timer"))
	end,
	destroy = function (self)
		if self._hearthbeat then
			self._hearthbeat:cancel()
		end
	end,
})
local live_event_dynamic_description = UIWidget.create_definition({
	{
		pass_type = "text",
		style_id = "text",
		value = "",
		value_id = "text",
		style = {
			drop_shadow = false,
			font_size = 20,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "top",
			offset = {
				0,
				0,
				6,
			},
			font_type = UIFontSettings.hud_body.font_type,
			text_color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.bar,
			alert_text_color = HudElementMissionObjectiveFeedSettings.alert_color,
		},
	},
}, "live_event_text_area", nil, {
	live_event_text_width,
	32,
}, nil, {
	init = function (self, context, ui_renderer)
		local context_count = #context

		self._ui_renderer = ui_renderer
		self.content.context = context
		self.content.stats = {}

		for i = 1, context_count do
			local condition = context[i].condition

			if condition and not self.content.stats[condition[1]] and type(condition[1]) == "string" then
				self.content.stats[condition[1]] = Managers.data_service.global_stats:subscribe(self, "cb_on_stat_update", "lw-mb", condition[1])
			end

			if condition and not self.content.stats[condition[3]] and type(condition[3]) == "string" then
				self.content.stats[condition[3]] = Managers.data_service.global_stats:subscribe(self, "cb_on_stat_update", "lw-mb", condition[3])
			end
		end

		self:_update_description()
	end,
	destroy = function (self)
		self._ui_renderer = nil

		for stat_name, _ in pairs(self.content.stats) do
			Managers.data_service.global_stats:unsubscribe(self, "lw-mb", stat_name)
		end
	end,
	cb_on_stat_update = function (self, stat_name, new_value)
		self.content.stats[stat_name] = new_value

		self:_update_description()
	end,
	_evaluate = function (self, condition)
		local left = self.content.stats[condition[1]] or tonumber(condition[1])
		local right = self.content.stats[condition[3]] or tonumber(condition[3])
		local operator = condition[2]

		if operator == ">" then
			return right < left
		elseif operator == "<" then
			return left < right
		elseif operator == "==" then
			return left == right
		end

		return false
	end,
	_update_description = function (self)
		local context = self.content.context

		for _, entry in ipairs(context) do
			local condition = entry.condition

			if not condition or self:_evaluate(condition) then
				self.content.text = Localize(entry.text)
				self.content.size[2] = Text.text_height(self._ui_renderer, self.content.text, self.style.text, {
					live_event_text_width,
				})

				return
			end
		end
	end,
})
local live_event_counter = UIWidget.create_definition({
	{
		pass_type = "texture",
		style_id = "bar_background",
		value = "content/ui/materials/backgrounds/default_square",
		style = {
			vertical_alignment = "bottom",
			offset = {
				0,
				0,
				6,
			},
			default_offset = {
				0,
				0,
				6,
			},
			size = {
				nil,
				10,
			},
			color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.bar_background,
		},
	},
	{
		pass_type = "texture",
		style_id = "bar",
		value = "content/ui/materials/backgrounds/default_square",
		style = {
			vertical_alignment = "bottom",
			offset = {
				0,
				0,
				7,
			},
			default_offset = {
				0,
				0,
				7,
			},
			size = {
				nil,
				10,
			},
			color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.bar,
		},
	},
	{
		pass_type = "text",
		style_id = "title",
		value = "",
		value_id = "title",
		style = {
			drop_shadow = false,
			font_size = 20,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "top",
			offset = {
				0,
				0,
				6,
			},
			font_type = UIFontSettings.hud_body.font_type,
			text_color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.header_text,
			alert_text_color = HudElementMissionObjectiveFeedSettings.alert_color,
		},
	},
	{
		pass_type = "text",
		style_id = "counter",
		value = "",
		value_id = "counter",
		style = {
			drop_shadow = false,
			font_size = 20,
			text_horizontal_alignment = "right",
			text_vertical_alignment = "top",
			offset = {
				0,
				0,
				6,
			},
			font_type = UIFontSettings.hud_body.font_type,
			text_color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.bar,
			alert_text_color = HudElementMissionObjectiveFeedSettings.alert_color,
		},
	},
}, "live_event_text_area", nil, {
	nil,
	34,
}, nil, {
	init = function (self, context)
		self.content.stat_name = context.stat_name
		self.content.stat_names = context.stat_names
		self.content.stat_values = {}
		self.content.title = Localize(context.team_name)

		for _, stat_name in ipairs(self.content.stat_names) do
			self.content.stat_values[stat_name] = Managers.data_service.global_stats:subscribe(self, "cb_on_stat_update", "lw-mb", stat_name)
		end

		self:_update_progress()
	end,
	destroy = function (self)
		for _, stat_name in ipairs(self.content.stat_names) do
			Managers.data_service.global_stats:unsubscribe(self, "lw-mb", stat_name)
		end
	end,
	cb_on_stat_update = function (self, stat_name, new_value)
		self.content.stat_values[stat_name] = new_value

		self:_update_progress()
	end,
	_update_progress = function (self)
		local sum, largest, second_largest = 1, 0, 0

		for _, stat_value in pairs(self.content.stat_values) do
			sum = sum + stat_value

			if largest < stat_value then
				second_largest = largest
				largest = stat_value
			elseif second_largest < stat_value then
				second_largest = stat_value
			end
		end

		local my_value = self.content.stat_values[self.content.stat_name]
		local percentage = my_value / sum

		self.style.bar.scale = {
			percentage,
			1,
		}
		self.content.counter = ""

		if my_value == largest then
			self.content.counter = string.format("(+%d)", largest - second_largest)
		end
	end,
})
local _global_reward_counter_currency_text_width = 140
local _global_reward_counter_default_height = 50
local _global_reward_counter_max_interpolation_time = 67
local _global_reward_counter_item_icon_size = 20
local _global_reward_counter_item_icon_spacing = 4
local live_event_global_reward_counter = UIWidget.create_definition({
	{
		pass_type = "text",
		style_id = "title",
		value = "",
		value_id = "title",
		style = {
			drop_shadow = true,
			font_size = 20,
			horizontal_alignment = "left",
			text_horizontal_alignment = "left",
			text_vertical_alignment = "top",
			vertical_alignment = "top",
			offset = {
				0,
				0,
				6,
			},
			size = {
				live_event_text_width - (_global_reward_counter_currency_text_width + 8),
				20,
			},
			font_type = UIFontSettings.hud_body.font_type,
			text_color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.header_text,
			alert_text_color = HudElementMissionObjectiveFeedSettings.alert_color,
		},
	},
	{
		pass_type = "text",
		style_id = "currency_reward",
		value = "",
		value_id = "currency_reward",
		style = {
			drop_shadow = true,
			font_size = 16,
			horizontal_alignment = "right",
			text_horizontal_alignment = "right",
			text_vertical_alignment = "center",
			vertical_alignment = "top",
			offset = {
				0,
				0,
				6,
			},
			size = {
				_global_reward_counter_currency_text_width,
				20,
			},
			font_type = UIFontSettings.hud_body.font_type,
			text_color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.header_text,
			alert_text_color = HudElementMissionObjectiveFeedSettings.alert_color,
		},
		visibility_function = function (content)
			return content.has_currency_reward
		end,
	},
	{
		pass_type = "texture",
		style_id = "item_reward_icon",
		value = "content/ui/materials/backgrounds/default_square",
		value_id = "item_reward_icon",
		style = {
			horizontal_alignment = "right",
			vertical_alignment = "top",
			offset = {
				0,
				0,
				6,
			},
			size = {
				_global_reward_counter_item_icon_size,
				_global_reward_counter_item_icon_size,
			},
			color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.header_text,
		},
		visibility_function = function (content)
			return content.has_item_reward
		end,
	},
	{
		pass_type = "texture",
		style_id = "bar_background",
		value = "content/ui/materials/backgrounds/default_square",
		style = {
			horizontal_alignment = "left",
			vertical_alignment = "top",
			offset = {
				0,
				24,
				6,
			},
			default_offset = {
				0,
				24,
				6,
			},
			size = {
				nil,
				10,
			},
			color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.bar_background,
		},
		visibility_function = function (content)
			return not content.all_claimed and not content.show_claim_prompt
		end,
	},
	{
		pass_type = "texture",
		style_id = "bar",
		value = "content/ui/materials/backgrounds/default_square",
		style = {
			horizontal_alignment = "left",
			vertical_alignment = "top",
			offset = {
				0,
				24,
				7,
			},
			default_offset = {
				0,
				24,
				7,
			},
			size = {
				nil,
				10,
			},
			color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.bar,
			scale = {
				0,
				1,
			},
		},
		visibility_function = function (content)
			return not content.all_claimed and not content.show_claim_prompt
		end,
	},
	{
		pass_type = "text",
		style_id = "progress_text",
		value = "",
		value_id = "progress_text",
		style = {
			drop_shadow = true,
			font_size = 14,
			horizontal_alignment = "left",
			text_horizontal_alignment = "center",
			text_vertical_alignment = "center",
			vertical_alignment = "top",
			offset = {
				0,
				36,
				6,
			},
			size = {
				live_event_text_width,
				14,
			},
			font_type = UIFontSettings.hud_body.font_type,
			text_color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.header_text,
			alert_text_color = HudElementMissionObjectiveFeedSettings.alert_color,
		},
		visibility_function = function (content)
			return not content.show_claim_prompt
		end,
		change_function = function (content, style, _, dt)
			local widget = content._widget

			if not widget then
				return
			end

			local t = Managers.time:time("main")
			local interpolated = widget:_get_interpolated_stat(t)

			if interpolated ~= content.current then
				content.current = interpolated

				widget:_update_display()
			end
		end,
	},
}, "live_event_text_area", nil, {
	live_event_text_width,
	_global_reward_counter_default_height,
}, nil, {
	init = function (self, context, ui_renderer)
		self._hide_when_all_claimed = context.hide_when_all_claimed == true
		self._track_name = context.track_name
		self._stat_name = context.stat_name
		self._stat_category = context.stat_category
		self._title = Localize(context.title)
		self._claim_title = Localize("loc_objective_hub_contracts")
		self._completed_text = Localize("loc_wintracks_tab_completed")
		self.content.title = self._title

		local title_style = self.style.title
		local title_bounds = {
			title_style.size[1],
		}
		local default_title_height = Text.text_height(ui_renderer, self._title, title_style, title_bounds)
		local claim_title_height = Text.text_height(ui_renderer, self._claim_title, title_style, title_bounds)
		local title_height = math.max(default_title_height, claim_title_height)
		local extra_height = math.max(0, title_height - title_style.size[2])

		title_style.size[2] = title_style.size[2] + extra_height

		for _, style_id in ipairs({
			"bar_background",
			"bar",
			"progress_text",
		}) do
			local style = self.style[style_id]

			style.offset[2] = style.offset[2] + extra_height + 8

			if style.default_offset then
				style.default_offset[2] = style.default_offset[2] + extra_height + 8
			end
		end

		self.content.size[2] = _global_reward_counter_default_height + extra_height + HudElementMissionObjectiveFeedSettings.live_event_height_buffer
		self.content.progress_text = ""
		self.content.has_currency_reward = false
		self.content.currency_reward = ""
		self.content.has_item_reward = false
		self.content.show_claim_prompt = false
		self.content.all_claimed = false
		self._next_tier_stat_required = 0
		self._all_claimed = false
		self._destroyed = false
		self._backend_track = nil
		self._track_state = nil
		self.content.current = Managers.data_service.global_stats:subscribe(self, "cb_on_stat_update", context.stat_category, context.stat_name, 0)
		self.content._widget = self
		self._await_initial_stat = self.content.current == 0
		self._target_stat_value = self.content.current
		self._previous_stat_value = self.content.current
		self._interpolation_start_time = Managers.time:time("main")

		self:_fetch_track()
		self:_update_display()
		Managers.event:register(self, "event_live_event_track_tier_claimed", "_cb_on_track_tier_claimed")
	end,
	destroy = function (self)
		self._destroyed = true

		Managers.event:unregister(self, "event_live_event_track_tier_claimed")
		Managers.data_service.global_stats:unsubscribe(self, self._stat_category, self._stat_name)

		if self._track_state_promise and self._track_state_promise.cancel then
			self._track_state_promise:cancel()

			self._track_state_promise = nil
		end

		self.content._widget = nil
	end,
	cb_on_stat_update = function (self, stat_name, new_value)
		new_value = new_value or 0

		if self._await_initial_stat then
			self._await_initial_stat = false
			self.content.current = new_value
			self._previous_stat_value = new_value
			self._target_stat_value = new_value
		else
			self._previous_stat_value = self.content.current or 0
			self._target_stat_value = new_value
		end

		self._interpolation_start_time = Managers.time:time("main")

		if self._backend_track and self._next_tier_stat_required > 0 and new_value >= self._next_tier_stat_required then
			self:_recompute_next_tier()
		end

		self:_update_display()
	end,
	_fetch_track = function (self)
		local backend_events = Managers.live_event and Managers.live_event:get_raw_backend_events() or {}

		for i = 1, #backend_events do
			local event = backend_events[i]

			if event.name == self._track_name then
				self._backend_track = event

				break
			end
		end

		if not self._backend_track then
			self._track_state = {}

			self:_recompute_next_tier()

			return
		end

		self:_refresh_track_state()
	end,
	_refresh_track_state = function (self)
		if not self._backend_track then
			return
		end

		if self._track_state_promise and self._track_state_promise.cancel then
			self._track_state_promise:cancel()
		end

		local promise = Managers.backend.interfaces.tracks:get_track_state(self._backend_track.id)

		self._track_state_promise = promise

		promise:next(function (track_state)
			if self._destroyed then
				return
			end

			self._track_state_promise = nil
			self._track_state = track_state or {}

			self:_recompute_next_tier()

			self._previous_stat_value = self._target_stat_value
			self.content.current = self._target_stat_value
			self._interpolation_start_time = Managers.time:time("main")

			self:_update_display()
		end, function (error)
			if self._destroyed then
				return
			end

			self._track_state_promise = nil

			Log.error("HudElementMissionObjectiveFeed", "live_event_global_reward_counter: get_track_state failed: %s", tostring(error))

			self._track_state = {}

			self:_recompute_next_tier()
			self:_update_display()
		end)
	end,
	_cb_on_track_tier_claimed = function (self, track_id, tier_idx)
		if self._destroyed then
			return
		end

		if not self._backend_track or self._backend_track.id ~= track_id then
			return
		end

		self:_refresh_track_state()
	end,
	_recompute_next_tier = function (self)
		self._next_tier_stat_required = 0
		self._all_claimed = false
		self.content.has_currency_reward = false
		self.content.currency_reward = ""
		self.content.has_item_reward = false
		self.style.currency_reward.offset[1] = 0

		local backend_track = self._backend_track
		local tiers = backend_track and backend_track.tiers

		if not tiers or #tiers == 0 then
			self._all_claimed = true

			return
		end

		local rewarded_idx = self._track_state and self._track_state.state and self._track_state.state.rewarded or -1
		local next_tier

		for i = 1, #tiers do
			local is_claimed = rewarded_idx >= i - 1

			if not is_claimed then
				next_tier = tiers[i]

				break
			end
		end

		if not next_tier then
			self._all_claimed = true

			return
		end

		local guards_global = next_tier.guards and next_tier.guards.global

		if guards_global then
			for i = 1, #guards_global do
				local guard = guards_global[i]

				if guard.type == "stat" and guard.category == self._stat_category and guard.name == self._stat_name then
					self._next_tier_stat_required = guard.limit or 0

					break
				end
			end
		end

		local rewards = next_tier.rewards

		if rewards then
			local found_currency = false
			local found_item = false

			for _, reward in pairs(rewards) do
				if not found_currency and reward.type == "currency" then
					found_currency = true

					local currency_settings = WalletSettings[reward.currency]

					if currency_settings and currency_settings.string_symbol then
						self.content.currency_reward = string.format("%s %s", Text.format_currency(reward.amount or 0), currency_settings.string_symbol)
						self.content.has_currency_reward = true
					end
				elseif not found_item and reward.type == "item" and reward.id and MasterItems.item_exists(reward.id) then
					local master_item = MasterItems.get_item(reward.id)
					local icon = master_item and UISettings.item_type_material_lookup[master_item.item_type]

					if icon then
						found_item = true
						self.content.item_reward_icon = icon
						self.content.has_item_reward = true
					end
				end

				if found_currency and found_item then
					break
				end
			end
		end

		if self.content.has_item_reward then
			self.style.currency_reward.offset[1] = -(_global_reward_counter_item_icon_size + _global_reward_counter_item_icon_spacing)
		end
	end,
	_get_interpolated_stat = function (self, t)
		local prev = self._previous_stat_value or 0
		local target = self._target_stat_value or 0

		if prev == target then
			return target
		end

		local interpolation_time = t - (self._interpolation_start_time or t)
		local max_interpolation_time = _global_reward_counter_max_interpolation_time
		local p = math.clamp01(interpolation_time / max_interpolation_time)

		return math.ceil(math.lerp(prev, target, p))
	end,
	_update_display = function (self)
		local style = self.style
		local content = self.content

		if self._all_claimed then
			content.visible = not self._hide_when_all_claimed
			content.all_claimed = true
			content.has_currency_reward = false
			content.has_item_reward = false
			self._can_claim = false
			content.show_claim_prompt = false
			content.title = self._title
			content.progress_text = self._completed_text
			style.progress_text.text_horizontal_alignment = "left"

			return
		end

		local track_state_loaded = self._track_state ~= nil

		content.visible = track_state_loaded or not self._hide_when_all_claimed
		content.all_claimed = false
		style.progress_text.text_horizontal_alignment = "center"

		if self._next_tier_stat_required > 0 then
			local current = content.current or 0
			local required = self._next_tier_stat_required
			local percent = math.clamp01(current / required)

			style.bar.scale = {
				percent,
				1,
			}
			content.progress_text = string.format("%s / %s", Text.format_currency(current), Text.format_currency(required))
			self._can_claim = required <= current
		else
			style.bar.scale = {
				0,
				1,
			}
			content.progress_text = ""
			self._can_claim = false
		end

		content.show_claim_prompt = self._can_claim
		content.title = self._can_claim and self._claim_title or self._title
	end,
})
local tug_o_war = UIWidget.create_definition({
	{
		pass_type = "texture",
		style_id = "bar_background",
		value = "content/ui/materials/backgrounds/default_square",
		style = {
			vertical_alignment = "bottom",
			offset = {
				0,
				-24,
				6,
			},
			default_offset = {
				0,
				0,
				6,
			},
			size = {
				nil,
				10,
			},
			color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.bar_background,
		},
	},
	{
		pass_type = "texture",
		style_id = "bar",
		value = "content/ui/materials/backgrounds/default_square",
		style = {
			vertical_alignment = "bottom",
			offset = {
				0,
				-24,
				7,
			},
			default_offset = {
				0,
				0,
				7,
			},
			size = {
				nil,
				10,
			},
			color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.bar,
		},
	},
	{
		pass_type = "texture",
		style_id = "bar_divider",
		value = "content/ui/materials/backgrounds/default_square",
		style = {
			horizontal_alignment = "center",
			vertical_alignment = "bottom",
			offset = {
				-1,
				-21,
				8,
			},
			size = {
				2,
				16,
			},
			color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.header_text,
		},
	},
	{
		pass_type = "texture",
		style_id = "bar_cap",
		value = "content/ui/materials/backgrounds/default_square",
		style = {
			horizontal_alignment = "left",
			vertical_alignment = "bottom",
			offset = {
				0,
				-23,
				8,
			},
			size = {
				4,
				12,
			},
			color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.header_text,
		},
	},
	{
		pass_type = "text",
		style_id = "left_team",
		value = "",
		value_id = "left_team",
		style = {
			drop_shadow = false,
			font_size = 20,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "top",
			offset = {
				0,
				0,
				6,
			},
			font_type = UIFontSettings.hud_body.font_type,
			text_color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.header_text,
		},
	},
	{
		pass_type = "text",
		style_id = "right_team",
		value = "",
		value_id = "right_team",
		style = {
			drop_shadow = false,
			font_size = 20,
			text_horizontal_alignment = "right",
			text_vertical_alignment = "top",
			offset = {
				0,
				0,
				6,
			},
			font_type = UIFontSettings.hud_body.font_type,
			text_color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.header_text,
		},
	},
	{
		pass_type = "text",
		style_id = "left_number",
		value = "",
		value_id = "left_number",
		style = {
			drop_shadow = false,
			font_size = 20,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "bottom",
			offset = {
				0,
				0,
				6,
			},
			font_type = UIFontSettings.hud_body.font_type,
			text_color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.header_text,
		},
	},
	{
		pass_type = "text",
		style_id = "right_number",
		value = "",
		value_id = "right_number",
		style = {
			drop_shadow = false,
			font_size = 20,
			text_horizontal_alignment = "right",
			text_vertical_alignment = "bottom",
			offset = {
				0,
				0,
				6,
			},
			font_type = UIFontSettings.hud_body.font_type,
			text_color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.header_text,
		},
	},
}, "live_event_text_area", nil, {
	nil,
	58,
}, nil, {
	init = function (self, context, ui_renderer)
		local _MAX_TEAM_LABEL_CHARS = 18

		local function _fit_team_label(text)
			if #text > _MAX_TEAM_LABEL_CHARS then
				text = string.sub(text, 1, _MAX_TEAM_LABEL_CHARS - 2) .. "..."
			end

			return text
		end

		self.content.left_team = _fit_team_label(Localize(context.left_name))
		self.content.right_team = _fit_team_label(Localize(context.right_name))
		self.content.left_stat = context.left_stat
		self.content.right_stat = context.right_stat
		self.content.left_value = Managers.data_service.global_stats:subscribe(self, "cb_on_stat_update", "lw-mb", context.left_stat)
		self.content.right_value = Managers.data_service.global_stats:subscribe(self, "cb_on_stat_update", "lw-mb", context.right_stat)

		self:_update_progress()
	end,
	destroy = function (self)
		Managers.data_service.global_stats:unsubscribe(self, "lw-mb", self.content.left_stat)
		Managers.data_service.global_stats:unsubscribe(self, "lw-mb", self.content.right_stat)
	end,
	cb_on_stat_update = function (self, stat_name, new_value)
		if stat_name == self.content.left_stat then
			self.content.left_value = new_value
		elseif stat_name == self.content.right_stat then
			self.content.right_value = new_value
		end

		self:_update_progress()
	end,
	_update_progress = function (self)
		local content, style = self.content, self.style

		content.left_number = Text.format_large_number(content.left_value, 4)
		content.right_number = Text.format_large_number(content.right_value, 4)

		local left_value = content.left_value
		local right_value = content.right_value

		if left_value + right_value == 0 then
			left_value, right_value = 1, 1
		end

		local percent = math.clamp(left_value / (left_value + right_value), 0, 1)

		style.bar.scale = {
			percent,
			1,
		}

		local cap_width = style.bar_cap.size[1]

		style.bar_cap.offset[1] = percent * (live_event_text_width - cap_width)
		style.left_team.text_color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.bar
		style.right_team.text_color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.bar
		style.left_number.text_color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.bar
		style.right_number.text_color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.bar
		style.bar.color = HudElementMissionObjectiveFeedSettings.darkened_color
		style.bar_background.color = HudElementMissionObjectiveFeedSettings.darkened_color

		if percent > 0.5 then
			style.left_team.text_color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.header_text
			style.left_number.text_color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.header_text
			style.bar.color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.bar
		elseif percent < 0.5 then
			style.right_team.text_color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.header_text
			style.right_number.text_color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.header_text
			style.bar_background.color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.bar
		end
	end,
})
local widget_definitions = {
	background = UIWidget.create_definition({
		{
			pass_type = "texture",
			style_id = "background",
			value = "content/ui/materials/hud/backgrounds/terminal_background_weapon",
			style = {
				vertical_alignment = "top",
				color = Color.terminal_background_gradient(255, true),
				default_color = Color.terminal_background_gradient(255, true),
				alert_color = HudElementMissionObjectiveFeedSettings.alert_color,
			},
		},
		{
			pass_type = "texture",
			style_id = "ground_emitter",
			value = "content/ui/materials/backgrounds/default_square",
			style = {
				horizontal_alignment = "right",
				vertical_alignment = "top",
				size = {
					4,
				},
				offset = {
					0,
					0,
					5,
				},
				color = Color.terminal_corner_hover(nil, true),
				default_color = Color.terminal_corner_hover(nil, true),
				alert_color = HudElementMissionObjectiveFeedSettings.alert_color,
			},
		},
	}, "background"),
	live_event_background = UIWidget.create_definition({
		{
			pass_type = "texture",
			style_id = "background",
			value = "content/ui/materials/hud/backgrounds/terminal_background_weapon",
			style = {
				vertical_alignment = "top",
				color = Color.terminal_background_gradient(255, true),
			},
		},
		{
			pass_type = "texture",
			style_id = "ground_emitter",
			value = "content/ui/materials/backgrounds/default_square",
			style = {
				horizontal_alignment = "right",
				vertical_alignment = "top",
				size = {
					4,
				},
				offset = {
					0,
					0,
					5,
				},
				color = Color.terminal_corner_hover(nil, true),
			},
		},
	}, "live_event_background"),
	live_event_icon = UIWidget.create_definition({
		{
			pass_type = "texture",
			value = "content/ui/materials/icons/circumstances/live_event_01",
			style = {
				horizontal_alignment = "left",
				vertical_alignment = "center",
				size = {
					32,
					32,
				},
				offset = {
					20,
					0,
					6,
				},
				color = HudElementMissionObjectiveFeedSettings.colors_by_category.overarching.header_text,
			},
		},
	}, "live_event_background"),
}
local animations = {}
local objective_definition_default = create_mission_objective("pivot")
local objective_definition_overarching = create_mission_objective_overarching("pivot")
local objective_definition_warning = create_mission_objective_warning("pivot")
local objective_definition_alert_info = create_mission_objective_alert_info("pivot")

return {
	animations = animations,
	objective_definitions = {
		default = objective_definition_default,
		side_mission = objective_definition_default,
		overarching = objective_definition_overarching,
		warning = objective_definition_warning,
		alert_info = objective_definition_alert_info,
	},
	live_event_definition = {
		counter = live_event_counter,
		dynamic_description = live_event_dynamic_description,
		live_event_global_reward_counter = live_event_global_reward_counter,
		sub_header = live_event_sub_header,
		title = live_event_title,
		tug_o_war = tug_o_war,
	},
	widget_definitions = widget_definitions,
	scenegraph_definition = scenegraph_definition,
}
