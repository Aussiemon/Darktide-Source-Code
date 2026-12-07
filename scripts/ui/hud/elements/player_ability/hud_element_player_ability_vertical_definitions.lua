-- chunkname: @scripts/ui/hud/elements/player_ability/hud_element_player_ability_vertical_definitions.lua

local HudElementPlayerAbilityHandlerSettings = require("scripts/ui/hud/elements/player_ability_handler/hud_element_player_ability_handler_settings")
local UIHudSettings = require("scripts/settings/ui/ui_hud_settings")
local UIWorkspaceSettings = require("scripts/settings/ui/ui_workspace_settings")
local UIFontSettings = require("scripts/managers/ui/ui_font_settings")
local UIWidget = require("scripts/managers/ui/ui_widget")
local ability_size = HudElementPlayerAbilityHandlerSettings.ability_size
local scenegraph_definition = {
	screen = UIWorkspaceSettings.screen,
	slot = {
		horizontal_alignment = "left",
		parent = "screen",
		vertical_alignment = "top",
		size = ability_size,
		position = {
			0,
			0,
			0,
		},
	},
}
local counter_text_style = table.clone(UIFontSettings.hud_body)

counter_text_style.horizontal_alignment = "center"
counter_text_style.vertical_alignment = "center"
counter_text_style.text_horizontal_alignment = "center"
counter_text_style.text_vertical_alignment = "center"
counter_text_style.size = {
	50,
	50,
}
counter_text_style.font_size = 24
counter_text_style.offset = {
	0,
	-(ability_size[1] * 0.5 + 15),
	2,
}
counter_text_style.drop_shadow = false

local input_text_style = table.clone(UIFontSettings.hud_body)

input_text_style.horizontal_alignment = "center"
input_text_style.vertical_alignment = "top"
input_text_style.text_horizontal_alignment = "center"
input_text_style.text_vertical_alignment = "top"
input_text_style.size = {
	60,
	50,
}
input_text_style.font_size = 20
input_text_style.offset = {
	0,
	ability_size[1] - 5,
	2,
}
input_text_style.drop_shadow = false
input_text_style.text_color = {
	255,
	100,
	100,
	100,
}

local cost_text_style = table.clone(UIFontSettings.hud_body)

cost_text_style.horizontal_alignment = "center"
cost_text_style.vertical_alignment = "bottom"
cost_text_style.text_horizontal_alignment = "center"
cost_text_style.text_vertical_alignment = "bottom"
cost_text_style.size = {
	40,
	26,
}
cost_text_style.font_size = 18
cost_text_style.font_type = "machine_medium"
cost_text_style.offset = {
	0,
	-4,
	5,
}
cost_text_style.drop_shadow = true
cost_text_style.text_color = UIHudSettings.color_tint_main_1

local EMPTY_BACKGROUND_COLOR = {
	160,
	0,
	0,
	0,
}

local function _is_filled(content)
	return not content.is_empty
end

local widget_definitions = {
	ability = UIWidget.create_definition({
		{
			pass_type = "text",
			style_id = "text",
			value = "",
			value_id = "text",
			style = counter_text_style,
			visibility_function = function (content, style)
				local text = content.text

				return text ~= nil and _is_filled(content)
			end,
		},
		{
			pass_type = "text",
			style_id = "input_text",
			value = "<n/a>",
			value_id = "input_text",
			style = input_text_style,
			visibility_function = function (content, style)
				local input_text = content.input_text

				return input_text ~= nil and _is_filled(content)
			end,
		},
		{
			pass_type = "text",
			style_id = "cost_text",
			value = "",
			value_id = "cost_text",
			style = cost_text_style,
			visibility_function = function (content, style)
				return content.cost_text ~= nil
			end,
		},
		{
			pass_type = "texture",
			style_id = "empty_background",
			value = "content/ui/materials/base/ui_default_base",
			style = {
				material_values = {
					texture_map = nil,
				},
				offset = {
					0,
					0,
					1,
				},
				color = EMPTY_BACKGROUND_COLOR,
			},
			visibility_function = function (content, style)
				return content.is_empty
			end,
		},
		{
			pass_type = "texture",
			style_id = "icon",
			value = "content/ui/materials/icons/talents/hud/combat_container",
			style = {
				material_values = {
					mask = nil,
					progress = 0,
					ramp = nil,
					talent_icon = nil,
				},
				offset = {
					0,
					0,
					0,
				},
				color = {
					255,
					255,
					255,
					255,
				},
			},
			change_function = function (content, style)
				local duration_progress = content.duration_progress

				style.material_values.progress = duration_progress
			end,
			visibility_function = _is_filled,
		},
		{
			pass_type = "texture",
			style_id = "frame",
			value = "content/ui/materials/icons/talents/hud/combat_frame_inner",
			style = {
				horizontal_alignment = "center",
				vertical_alignment = "center",
				material_values = {
					texture_map = nil,
				},
				offset = {
					0,
					0,
					3,
				},
				color = {
					255,
					255,
					255,
					255,
				},
				size = {
					128,
					128,
				},
			},
		},
		{
			pass_type = "texture",
			style_id = "frame_glow",
			value = "content/ui/materials/effects/hud/combat_talent_glow",
			style = {
				horizontal_alignment = "center",
				vertical_alignment = "center",
				material_values = {
					glow_shape = nil,
					glow_spin = nil,
				},
				offset = {
					0,
					0,
					4,
				},
				color = {
					255,
					255,
					255,
					255,
				},
				size = {
					128,
					128,
				},
			},
			visibility_function = _is_filled,
		},
	}, "slot"),
}

return {
	widget_definitions = widget_definitions,
	scenegraph_definition = scenegraph_definition,
}
