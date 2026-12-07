-- chunkname: @scripts/utilities/ui/grudge_marks_card.lua

local DefaultPassValues = require("scripts/ui/default_pass_values")
local GrudgeMarksCard = {}
local HEIGHT = 28
local ICON_WIDTH = 28
local ICON_GLYPH = 22
local LABEL_WIDTH = 168
local COUNT_WIDTH = 46
local LINE = 2
local WIDTH = ICON_WIDTH + LABEL_WIDTH + COUNT_WIDTH

local function _visible(content)
	local text = content.grudge_marks_text

	return text and text ~= DefaultPassValues.text
end

local function _red()
	return Color.ui_interaction_critical(255, true)
end

local function _line_style(size, offset)
	return {
		horizontal_alignment = "left",
		vertical_alignment = "bottom",
		size = size,
		offset = offset,
		color = _red(),
	}
end

GrudgeMarksCard.passes = function (z, scenegraph_id)
	local border_z = z + 1
	local content_z = z + 2
	local passes = {
		{
			pass_type = "rect",
			style_id = "grudge_marks_background",
			style = {
				horizontal_alignment = "left",
				vertical_alignment = "bottom",
				size = {
					WIDTH,
					HEIGHT,
				},
				offset = {
					0,
					0,
					z,
				},
				color = {
					180,
					0,
					0,
					0,
				},
			},
		},
		{
			pass_type = "rect",
			style_id = "grudge_marks_border_top",
			style = _line_style({
				WIDTH,
				LINE,
			}, {
				0,
				-(HEIGHT - LINE),
				border_z,
			}),
		},
		{
			pass_type = "rect",
			style_id = "grudge_marks_border_bottom",
			style = _line_style({
				WIDTH,
				LINE,
			}, {
				0,
				0,
				border_z,
			}),
		},
		{
			pass_type = "rect",
			style_id = "grudge_marks_border_left",
			style = _line_style({
				LINE,
				HEIGHT,
			}, {
				0,
				0,
				border_z,
			}),
		},
		{
			pass_type = "rect",
			style_id = "grudge_marks_border_right",
			style = _line_style({
				LINE,
				HEIGHT,
			}, {
				WIDTH - LINE,
				0,
				border_z,
			}),
		},
		{
			pass_type = "rect",
			style_id = "grudge_marks_icon_divider",
			style = _line_style({
				LINE,
				HEIGHT,
			}, {
				ICON_WIDTH - LINE / 2,
				0,
				border_z,
			}),
		},
		{
			pass_type = "rect",
			style_id = "grudge_marks_count_divider",
			style = _line_style({
				LINE,
				HEIGHT,
			}, {
				ICON_WIDTH + LABEL_WIDTH - LINE / 2,
				0,
				border_z,
			}),
		},
		{
			pass_type = "texture",
			style_id = "grudge_marks_icon",
			value = "content/ui/materials/icons/circumstances/nurgle_manifestation_01",
			style = {
				horizontal_alignment = "left",
				vertical_alignment = "bottom",
				size = {
					ICON_GLYPH,
					ICON_GLYPH,
				},
				color = _red(),
				offset = {
					(ICON_WIDTH - ICON_GLYPH) * 0.5,
					-(HEIGHT - ICON_GLYPH) * 0.5,
					content_z,
				},
			},
		},
		{
			pass_type = "text",
			style_id = "grudge_marks_text",
			value_id = "grudge_marks_text",
			style = {
				drop_shadow = false,
				font_size = 20,
				font_type = "mono_tide_bold",
				horizontal_alignment = "left",
				text_horizontal_alignment = "left",
				text_vertical_alignment = "center",
				vertical_alignment = "bottom",
				size = {
					LABEL_WIDTH - 16,
					HEIGHT,
				},
				text_color = _red(),
				offset = {
					ICON_WIDTH + 10,
					0,
					content_z,
				},
			},
		},
		{
			pass_type = "text",
			style_id = "grudge_marks_count",
			value_id = "grudge_marks_count",
			style = {
				drop_shadow = false,
				font_size = 20,
				font_type = "mono_tide_bold",
				horizontal_alignment = "left",
				text_horizontal_alignment = "center",
				text_vertical_alignment = "center",
				vertical_alignment = "bottom",
				size = {
					COUNT_WIDTH,
					HEIGHT,
				},
				text_color = _red(),
				offset = {
					ICON_WIDTH + LABEL_WIDTH,
					0,
					content_z,
				},
			},
		},
	}

	for i = 1, #passes do
		local pass = passes[i]

		pass.visibility_function = _visible
		pass.scenegraph_id = scenegraph_id
	end

	return passes
end

return GrudgeMarksCard
