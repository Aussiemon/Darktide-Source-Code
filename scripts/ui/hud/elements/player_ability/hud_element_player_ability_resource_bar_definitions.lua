-- chunkname: @scripts/ui/hud/elements/player_ability/hud_element_player_ability_resource_bar_definitions.lua

local HudElementAbilityResourceBarSettings = require("scripts/ui/hud/elements/player_ability/hud_element_player_ability_resource_bar_settings")
local UIWorkspaceSettings = require("scripts/settings/ui/ui_workspace_settings")
local UIWidget = require("scripts/managers/ui/ui_widget")
local UIHudSettings = require("scripts/settings/ui/ui_hud_settings")
local UIFontSettings = require("scripts/managers/ui/ui_font_settings")
local bar_size = HudElementAbilityResourceBarSettings.bar_size
local bar_inset = HudElementAbilityResourceBarSettings.bar_inset
local inner_bar_size = HudElementAbilityResourceBarSettings.inner_bar_size
local outline_bar_size = HudElementAbilityResourceBarSettings.outline_bar_size
local outline_thickness = HudElementAbilityResourceBarSettings.outline_thickness
local notch_width = HudElementAbilityResourceBarSettings.notch_width
local area_size = HudElementAbilityResourceBarSettings.area_size
local position_offset = HudElementAbilityResourceBarSettings.position_offset
local scenegraph_definition = {
	screen = UIWorkspaceSettings.screen,
	area = {
		horizontal_alignment = "right",
		parent = "screen",
		vertical_alignment = "bottom",
		size = area_size,
		position = {
			position_offset[1],
			position_offset[2],
			0,
		},
	},
	gauge = {
		horizontal_alignment = "center",
		parent = "area",
		vertical_alignment = "top",
		size = {
			bar_size[1],
			10,
		},
		position = {
			0,
			6,
			1,
		},
	},
	resource_bar = {
		horizontal_alignment = "center",
		parent = "area",
		vertical_alignment = "top",
		size = bar_size,
		position = {
			0,
			1,
			1,
		},
	},
}
local RESOURCE_BAR_BACKGROUND_COLOR = HudElementAbilityResourceBarSettings.RESOURCE_BAR_BACKGROUND_COLOR
local RESOURCE_NODGES_COLOR = HudElementAbilityResourceBarSettings.RESOURCE_NODGES_COLOR
local RESOURCE_BAR_COLOR = HudElementAbilityResourceBarSettings.RESOURCE_BAR_COLOR
local value_text_style = table.clone(UIFontSettings.body)

value_text_style.offset = {
	-54,
	-12,
	3,
}
value_text_style.size = {
	50,
	30,
}
value_text_style.vertical_alignment = "top"
value_text_style.horizontal_alignment = "left"
value_text_style.text_horizontal_alignment = "right"
value_text_style.text_vertical_alignment = "top"
value_text_style.text_color = table.clone(UIHudSettings.color_tint_main_1)
value_text_style.text_color[1] = 255 * HudElementAbilityResourceBarSettings.text_opacity

local function _outline_pass(style_id, size, offset)
	return {
		pass_type = "rect",
		style_id = style_id,
		style = {
			horizontal_alignment = "center",
			vertical_alignment = "center",
			offset = offset,
			size = size,
			color = RESOURCE_BAR_COLOR.outline,
		},
	}
end

local outline_horizontal_offset = (outline_bar_size[1] - outline_thickness) * 0.5
local outline_vertical_offset = (outline_bar_size[2] - outline_thickness) * 0.5
local glow_frame_scale = 0.5
local widget_definitions = {
	gauge = UIWidget.create_definition({
		{
			pass_type = "text",
			style_id = "value_text",
			value = "0",
			value_id = "value_text",
			style = value_text_style,
		},
	}, "gauge"),
	resource_bar = UIWidget.create_definition({
		_outline_pass("bar_outline_top", {
			outline_bar_size[1],
			outline_thickness,
		}, {
			0,
			outline_vertical_offset,
			4,
		}),
		_outline_pass("bar_outline_bottom", {
			outline_bar_size[1],
			outline_thickness,
		}, {
			0,
			-outline_vertical_offset,
			4,
		}),
		_outline_pass("bar_outline_left", {
			outline_thickness,
			outline_bar_size[2] - outline_thickness * 2,
		}, {
			-outline_horizontal_offset,
			0,
			4,
		}),
		_outline_pass("bar_outline_right", {
			outline_thickness,
			outline_bar_size[2] - outline_thickness * 2,
		}, {
			outline_horizontal_offset,
			0,
			4,
		}),
		{
			pass_type = "texture",
			style_id = "bar_spent_glow_frame",
			value = "content/ui/materials/frames/frame_glow_01",
			style = {
				horizontal_alignment = "center",
				scale_to_material = true,
				vertical_alignment = "center",
				offset = {
					0,
					0,
					8,
				},
				size = {
					outline_bar_size[1] + 24 * glow_frame_scale,
					outline_bar_size[2] + 24 * glow_frame_scale,
				},
				color = {
					0,
					255,
					255,
					255,
				},
				material_values = {
					frame_size = {
						32 * glow_frame_scale,
						32 * glow_frame_scale,
					},
					corner_size = {
						16 * glow_frame_scale,
						16 * glow_frame_scale,
					},
				},
			},
		},
		{
			pass_type = "texture",
			style_id = "bar_spent",
			value = "content/ui/materials/effects/hud/resource_bar/ghost_bar",
			style = {
				horizontal_alignment = "left",
				vertical_alignment = "center",
				offset = {
					bar_inset,
					0,
					6,
				},
				size = inner_bar_size,
				size_addition = {
					0,
					0,
				},
				material_values = {
					clip_left = 0,
					clip_right = 1,
					size = inner_bar_size,
				},
			},
		},
		{
			pass_type = "texture",
			style_id = "bar_spent_glow",
			value = "content/ui/materials/effects/hud/resource_bar/glow",
			style = {
				horizontal_alignment = "left",
				vertical_alignment = "center",
				offset = {
					0,
					0,
					6,
				},
				pivot_scale = {
					-0.5,
				},
				size = {
					bar_size[2],
					bar_size[2] * 2,
				},
				material_values = {
					color = {
						1,
						1,
						1,
						0,
					},
				},
			},
		},
		{
			pass_type = "rect",
			style_id = "bar_fill",
			style = {
				horizontal_alignment = "left",
				vertical_alignment = "center",
				offset = {
					bar_inset,
					0,
					7,
				},
				size = inner_bar_size,
				size_addition = {
					0,
					0,
				},
				color = RESOURCE_BAR_COLOR.fill,
			},
		},
	}, "resource_bar"),
	resource_depleted_bar = UIWidget.create_definition({
		{
			pass_type = "rect",
			style_id = "bar_overlap",
			style = {
				horizontal_alignment = "left",
				vertical_alignment = "center",
				offset = {
					bar_inset,
					0,
					9,
				},
				size = inner_bar_size,
				size_addition = {
					0,
					0,
				},
				color = RESOURCE_BAR_BACKGROUND_COLOR,
			},
		},
	}, "resource_bar"),
}
local resource_nodges = UIWidget.create_definition({
	{
		pass_type = "rect",
		style_id = "nodges",
		value = "content/ui/materials/hud/stamina_full",
		style = {
			horizontal_alignment = "left",
			vertical_alignment = "center",
			size = {
				notch_width,
				inner_bar_size[2],
			},
			offset = {
				0,
				0,
				8,
			},
			size_addition = {
				0,
				0,
			},
			color = RESOURCE_NODGES_COLOR.filled,
		},
	},
}, "resource_bar")
local animations = {
	on_resource_depleted = {
		{
			end_time = 0.3,
			name = "bar_overlap_flash",
			start_time = 0,
			update = function (parent, ui_scenegraph, scenegraph_definition, widgets, progress, params)
				local resource_depleted_bar_widget = widgets.resource_depleted_bar
				local widget_style = resource_depleted_bar_widget.style
				local anim_progress = math.easeOutCubic(progress)
				local bar_size_addition = widget_style.bar_overlap.size_addition

				bar_size_addition[2] = anim_progress * 15

				local color_anim_progress = math.easeOutCubic(progress)
				local fill_widget_color = widget_style.bar_overlap.color

				fill_widget_color[1] = 255 * (1 - color_anim_progress)
			end,
		},
	},
}

return {
	animations = animations,
	resource_nodges_definition = resource_nodges,
	widget_definitions = widget_definitions,
	scenegraph_definition = scenegraph_definition,
}
