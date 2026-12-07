-- chunkname: @scripts/ui/hud/elements/player_ability/hud_element_player_ability_resource_crosshair_bar_definitions.lua

local Colors = require("scripts/utilities/ui/colors")
local AbilityResourceBarStateHandler = require("scripts/ui/hud/elements/player_ability/hud_ability_resource_bar_state_handler")
local UIFontSettings = require("scripts/managers/ui/ui_font_settings")
local UIHudSettings = require("scripts/settings/ui/ui_hud_settings")
local UIWidget = require("scripts/managers/ui/ui_widget")
local UIWorkspaceSettings = require("scripts/settings/ui/ui_workspace_settings")
local BAR_MATERIAL = "content/ui/materials/effects/forcesword_bar"
local FILL_TEXTURE = "content/ui/textures/masks/square"
local BAR_SIZE = {
	400,
	400,
}
local BAR_POSITION_OFFSET = {
	-30,
	0,
}
local BAR_ARC_SIZE = 0.25
local BAR_ARC_HALF_SIZE = BAR_ARC_SIZE * 0.5
local BAR_ARC_CENTER = 0.5
local BAR_ARC_TOP = BAR_ARC_CENTER + BAR_ARC_HALF_SIZE
local BAR_ARC_BOTTOM = BAR_ARC_CENTER - BAR_ARC_HALF_SIZE
local BAR_RADIUS = 0.6
local BAR_END_PADDING = 3 / (math.pi * BAR_SIZE[1] * BAR_RADIUS)
local BAR_FILL_ARC_TOP = BAR_ARC_TOP - BAR_END_PADDING
local BAR_FILL_ARC_BOTTOM = BAR_ARC_BOTTOM + BAR_END_PADDING
local BAR_THICKNESS = 0.012
local BAR_FILL_THICKNESS = 0.01
local BAR_OUTLINE_THICKNESS = 0.012
local BAR_ARC_OUTLINE = 0.0027
local FILL_COLOR = UIHudSettings.color_tint_main_1
local FILL_OPACITY = 0.6
local SPENT_OPACITY = 0.6
local OUTLINE_COLOR = UIHudSettings.color_tint_main_1
local OUTLINE_OPACITY = 0.8
local UNAVAILABLE_FILL_OPACITY = 0.5
local UNAVAILABLE_OUTLINE_OPACITY = 0.6
local NOTCH_WIDTH = 3
local TEXT_OPACITY = 0.6
local UNAVAILABLE_TEXT_OPACITY = 0.3
local NOTCH_HALF_ARC_SIZE = NOTCH_WIDTH / (2 * math.pi * BAR_SIZE[1] * BAR_RADIUS)
local scenegraph_definition = {
	screen = UIWorkspaceSettings.screen,
	ability_resource_bar = {
		horizontal_alignment = "center",
		parent = "screen",
		vertical_alignment = "center",
		size = {
			0,
			0,
		},
		position = {
			0,
			0,
			0,
		},
	},
}
local resource_value_text_style = table.clone(UIFontSettings.hud_body)

resource_value_text_style.offset = {
	-175,
	0,
	5,
}
resource_value_text_style.size = {
	100,
	60,
}
resource_value_text_style.vertical_alignment = "center"
resource_value_text_style.horizontal_alignment = "center"
resource_value_text_style.text_horizontal_alignment = "right"
resource_value_text_style.text_vertical_alignment = "center"
resource_value_text_style.text_color = table.clone(UIHudSettings.color_tint_main_1)
resource_value_text_style.text_color[1] = 255 * TEXT_OPACITY
resource_value_text_style.font_type = "machine_medium"
resource_value_text_style.font_size = 22
resource_value_text_style.drop_shadow = false

local function _ability_resource_notch_pass(style_id)
	return {
		pass_type = "texture_uv",
		value = BAR_MATERIAL,
		style_id = style_id,
		style = {
			horizontal_alignment = "center",
			vertical_alignment = "center",
			offset = {
				0,
				0,
				3,
			},
			size = BAR_SIZE,
			uvs = {
				{
					1,
					0,
				},
				{
					0,
					1,
				},
			},
			color = OUTLINE_COLOR,
			material_values = {
				amount = 1,
				glow_on_off = 0,
				lightning_opacity = 0,
				arc_top_bottom = {
					0,
					0,
				},
				arcOutline = BAR_ARC_OUTLINE,
				fill_outline_opacity = {
					OUTLINE_OPACITY,
					0,
				},
				outline_color = Colors.format_color_to_material(OUTLINE_COLOR),
				fillcolor = Colors.format_color_to_material(OUTLINE_COLOR),
				SizeThicknessOutline = {
					BAR_RADIUS,
					BAR_FILL_THICKNESS,
					0,
				},
				fillTex = FILL_TEXTURE,
			},
		},
	}
end

local ability_resource_notch_style_ids = {}

for i = 1, AbilityResourceBarStateHandler.MAX_NOTCHES do
	ability_resource_notch_style_ids[i] = "charge_bar_notch_" .. i
end

local ability_resource_bar_passes = {
	{
		pass_type = "texture_uv",
		style_id = "charge_bar_outline",
		value = BAR_MATERIAL,
		style = {
			horizontal_alignment = "center",
			vertical_alignment = "center",
			offset = {
				0,
				0,
				4,
			},
			size = BAR_SIZE,
			uvs = {
				{
					1,
					0,
				},
				{
					0,
					1,
				},
			},
			color = OUTLINE_COLOR,
			material_values = {
				amount = 0,
				glow_on_off = 0,
				lightning_opacity = 0,
				arc_top_bottom = {
					BAR_ARC_TOP,
					BAR_ARC_BOTTOM,
				},
				arcOutline = BAR_ARC_OUTLINE,
				fill_outline_opacity = {
					0,
					OUTLINE_OPACITY,
				},
				outline_color = Colors.format_color_to_material(OUTLINE_COLOR),
				fillcolor = UIHudSettings.color_tint_main_2,
				SizeThicknessOutline = {
					BAR_RADIUS,
					BAR_THICKNESS,
					BAR_OUTLINE_THICKNESS,
				},
				fillTex = FILL_TEXTURE,
			},
		},
	},
	{
		pass_type = "texture_uv",
		style_id = "charge_bar_spent",
		value = BAR_MATERIAL,
		style = {
			horizontal_alignment = "center",
			vertical_alignment = "center",
			offset = {
				0,
				0,
				1,
			},
			size = BAR_SIZE,
			uvs = {
				{
					1,
					0,
				},
				{
					0,
					1,
				},
			},
			color = FILL_COLOR,
			material_values = {
				amount = 0,
				glow_on_off = 0,
				lightning_opacity = 0,
				arc_top_bottom = {
					BAR_FILL_ARC_TOP,
					BAR_FILL_ARC_BOTTOM,
				},
				arcOutline = BAR_ARC_OUTLINE,
				fill_outline_opacity = {
					SPENT_OPACITY,
					0,
				},
				outline_color = Colors.format_color_to_material(FILL_COLOR),
				fillcolor = Colors.format_color_to_material(FILL_COLOR),
				SizeThicknessOutline = {
					BAR_RADIUS,
					BAR_FILL_THICKNESS,
					0,
				},
				fillTex = FILL_TEXTURE,
			},
		},
	},
	{
		pass_type = "texture_uv",
		style_id = "charge_bar_fill",
		value = BAR_MATERIAL,
		style = {
			horizontal_alignment = "center",
			vertical_alignment = "center",
			offset = {
				0,
				0,
				2,
			},
			size = BAR_SIZE,
			uvs = {
				{
					1,
					0,
				},
				{
					0,
					1,
				},
			},
			color = FILL_COLOR,
			material_values = {
				amount = 0,
				glow_on_off = 0,
				lightning_opacity = 0,
				arc_top_bottom = {
					BAR_FILL_ARC_TOP,
					BAR_FILL_ARC_BOTTOM,
				},
				arcOutline = BAR_ARC_OUTLINE,
				fill_outline_opacity = {
					FILL_OPACITY,
					0,
				},
				outline_color = Colors.format_color_to_material(UIHudSettings.color_tint_main_2),
				fillcolor = Colors.format_color_to_material(FILL_COLOR),
				SizeThicknessOutline = {
					BAR_RADIUS,
					BAR_FILL_THICKNESS,
					0,
				},
				fillTex = FILL_TEXTURE,
			},
		},
	},
}

for i = 1, #ability_resource_notch_style_ids do
	ability_resource_bar_passes[#ability_resource_bar_passes + 1] = _ability_resource_notch_pass(ability_resource_notch_style_ids[i])
end

ability_resource_bar_passes[#ability_resource_bar_passes + 1] = {
	pass_type = "text",
	style_id = "value_text",
	value = "50",
	value_id = "value_text",
	style = resource_value_text_style,
}

local widget_definitions = {
	ability_resource_bar = UIWidget.create_definition(ability_resource_bar_passes, "ability_resource_bar"),
}

return {
	ability_resource_bar_position_offset = BAR_POSITION_OFFSET,
	ability_resource_bar_fill_arc = {
		top = BAR_FILL_ARC_TOP,
		bottom = BAR_FILL_ARC_BOTTOM,
		notch_half_size = NOTCH_HALF_ARC_SIZE,
	},
	ability_resource_bar_opacity = {
		fill = FILL_OPACITY,
		outline = OUTLINE_OPACITY,
		unavailable_fill = UNAVAILABLE_FILL_OPACITY,
		unavailable_outline = UNAVAILABLE_OUTLINE_OPACITY,
		text = TEXT_OPACITY,
		unavailable_text = UNAVAILABLE_TEXT_OPACITY,
	},
	ability_resource_notch_style_ids = ability_resource_notch_style_ids,
	widget_definitions = widget_definitions,
	scenegraph_definition = scenegraph_definition,
}
