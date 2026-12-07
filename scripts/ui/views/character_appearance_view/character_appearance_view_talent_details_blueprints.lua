-- chunkname: @scripts/ui/views/character_appearance_view/character_appearance_view_talent_details_blueprints.lua

local CharacterAppearanceViewSettings = require("scripts/ui/views/character_appearance_view/character_appearance_view_settings")
local Text = require("scripts/utilities/ui/text")
local UIFontSettings = require("scripts/managers/ui/ui_font_settings")
local UIRenderer = require("scripts/managers/ui/ui_renderer")
local PANEL_WIDTH = CharacterAppearanceViewSettings.talent_details_size[1]
local MARGIN = CharacterAppearanceViewSettings.talent_details_margin
local MAX_WIDTH = PANEL_WIDTH - MARGIN * 2
local VIDEO_SIZE = {
	PANEL_WIDTH,
	math.floor(PANEL_WIDTH * 9 / 16),
}
local LARGE_ICON_SIZE = 90
local LARGE_ICON_SPACING = 70
local SMALL_ICON_SIZE = 56
local SMALL_ICON_TEXT_SPACING = 14
local TALENT_TEXT_X = SMALL_ICON_SIZE + SMALL_ICON_TEXT_SPACING
local TALENT_TEXT_WIDTH = MAX_WIDTH - TALENT_TEXT_X
local TALENT_ICON_MATERIAL = "content/ui/materials/frames/talents/talent_icon_container"
local header_title_style = table.clone(UIFontSettings.header_3)

header_title_style.font_size = 24
header_title_style.text_horizontal_alignment = "center"
header_title_style.text_vertical_alignment = "top"
header_title_style.offset = {
	0,
	0,
	3,
}
header_title_style.size = {
	MAX_WIDTH,
	0,
}

local header_subtitle_style = table.clone(UIFontSettings.body_small)

header_subtitle_style.font_size = 14
header_subtitle_style.text_horizontal_alignment = "center"
header_subtitle_style.text_vertical_alignment = "top"
header_subtitle_style.text_color = Color.terminal_text_body_sub_header(255, true)
header_subtitle_style.offset = {
	0,
	0,
	3,
}
header_subtitle_style.size = {
	MAX_WIDTH,
	0,
}

local section_header_style = table.clone(UIFontSettings.body)

section_header_style.font_size = 20
section_header_style.text_horizontal_alignment = "left"
section_header_style.text_vertical_alignment = "top"
section_header_style.text_color = Color.terminal_text_body_sub_header(255, true)
section_header_style.offset = {
	0,
	0,
	3,
}

local talent_title_style = table.clone(UIFontSettings.header_3)

talent_title_style.font_size = 18
talent_title_style.text_horizontal_alignment = "left"
talent_title_style.text_vertical_alignment = "top"
talent_title_style.offset = {
	TALENT_TEXT_X,
	0,
	3,
}
talent_title_style.size = {
	TALENT_TEXT_WIDTH,
	24,
}

local talent_description_style = table.clone(UIFontSettings.body)

talent_description_style.font_size = 18
talent_description_style.text_horizontal_alignment = "left"
talent_description_style.text_vertical_alignment = "top"
talent_description_style.text_color = Color.terminal_text_body(255, true)
talent_description_style.offset = {
	TALENT_TEXT_X,
	24,
	3,
}
talent_description_style.size = {
	TALENT_TEXT_WIDTH,
	0,
}

local function _text_height(ui_renderer, text, style, width, use_max_extents)
	return Text.text_height(ui_renderer, text, style, {
		width,
		0,
	}, use_max_extents)
end

local function _icon_material_values(talent)
	return {
		intensity = 0,
		saturation = 1,
		icon = talent.icon,
		frame = talent.frame,
		icon_mask = talent.icon_mask,
		gradient_map = talent.gradient_map,
	}
end

local blueprints = {
	dynamic_spacing = {
		size_function = function (parent, element, ui_renderer)
			local size = element.size

			return {
				size[1],
				size[2],
			}
		end,
	},
	video = {
		size = VIDEO_SIZE,
		pass_template = {
			{
				pass_type = "video",
				value = "content/videos/class_selection/talent_details",
				value_id = "video",
				style = {
					size = VIDEO_SIZE,
					offset = {
						-MARGIN,
						0,
						1,
					},
				},
			},
		},
		init = function (parent, widget, element, _, _, ui_renderer)
			widget.content.element = element

			local video_player_reference = "character_appearance_talent_video_" .. math.uuid()

			UIRenderer.create_video_player(ui_renderer, video_player_reference, nil, element.video_path, true)

			widget.content.video_player_reference = video_player_reference
		end,
		destroy = function (parent, widget, element, ui_renderer)
			local video_player_reference = widget.content.video_player_reference

			if video_player_reference then
				UIRenderer.destroy_video_player(ui_renderer, video_player_reference)

				widget.content.video_player_reference = nil
			end
		end,
	},
	header = {
		size_function = function (parent, element, ui_renderer)
			local title_height = _text_height(ui_renderer, Utf8.upper(element.title), header_title_style, MAX_WIDTH, true)
			local subtitle_height = element.subtitle and _text_height(ui_renderer, element.subtitle, header_subtitle_style, MAX_WIDTH, true) or 0

			return {
				MAX_WIDTH,
				title_height + subtitle_height,
			}
		end,
		pass_template = {
			{
				pass_type = "text",
				style_id = "title",
				value = "",
				value_id = "title",
				style = header_title_style,
			},
			{
				pass_type = "text",
				style_id = "subtitle",
				value = "",
				value_id = "subtitle",
				style = header_subtitle_style,
			},
		},
		init = function (parent, widget, element, _, _, ui_renderer)
			local content = widget.content
			local style = widget.style

			content.element = element
			content.title = Utf8.upper(element.title)
			content.subtitle = element.subtitle or ""

			local title_height = _text_height(ui_renderer, content.title, style.title, MAX_WIDTH, true)

			style.title.size[2] = title_height
			style.subtitle.offset[2] = title_height
			style.subtitle.size[2] = _text_height(ui_renderer, content.subtitle, style.subtitle, MAX_WIDTH, true)
		end,
	},
	talent_icons = {
		size = {
			MAX_WIDTH,
			LARGE_ICON_SIZE,
		},
		pass_template_function = function (parent, element, ui_renderer)
			local talents = element.talents
			local num_talents = #talents
			local total_width = num_talents * LARGE_ICON_SIZE + math.max(num_talents - 1, 0) * LARGE_ICON_SPACING
			local start_x = (MAX_WIDTH - total_width) * 0.5
			local divider_height = LARGE_ICON_SIZE * 0.6
			local passes = {}

			for ii = 1, num_talents do
				local x = start_x + (ii - 1) * (LARGE_ICON_SIZE + LARGE_ICON_SPACING)

				passes[#passes + 1] = {
					pass_type = "texture",
					value = TALENT_ICON_MATERIAL,
					style = {
						size = {
							LARGE_ICON_SIZE,
							LARGE_ICON_SIZE,
						},
						offset = {
							x,
							0,
							3,
						},
						material_values = _icon_material_values(talents[ii]),
					},
				}

				if ii < num_talents then
					passes[#passes + 1] = {
						pass_type = "texture",
						value = "content/ui/materials/dividers/faded_line_01_vertical",
						style = {
							size = {
								2,
								divider_height,
							},
							offset = {
								x + LARGE_ICON_SIZE + (LARGE_ICON_SPACING - 2) * 0.5,
								(LARGE_ICON_SIZE - divider_height) * 0.5,
								2,
							},
							color = Color.terminal_frame(255, true),
						},
					}
				end
			end

			return passes
		end,
		init = function (parent, widget, element)
			widget.content.element = element
		end,
	},
	section_header = {
		size = {
			MAX_WIDTH,
			24,
		},
		pass_template = {
			{
				pass_type = "text",
				style_id = "text",
				value = "",
				value_id = "text",
				style = section_header_style,
			},
		},
		init = function (parent, widget, element)
			widget.content.element = element
			widget.content.text = element.text
		end,
	},
	talent_info = {
		size_function = function (parent, element, ui_renderer)
			local description_height = _text_height(ui_renderer, element.description, talent_description_style, TALENT_TEXT_WIDTH)

			return {
				MAX_WIDTH,
				math.max(SMALL_ICON_SIZE, talent_description_style.offset[2] + description_height),
			}
		end,
		pass_template_function = function (parent, element, ui_renderer)
			return {
				{
					pass_type = "text",
					style_id = "display_name",
					value = "",
					value_id = "display_name",
					style = talent_title_style,
				},
				{
					pass_type = "text",
					style_id = "description",
					value = "",
					value_id = "description",
					style = talent_description_style,
				},
				{
					pass_type = "texture",
					style_id = "icon",
					value = TALENT_ICON_MATERIAL,
					style = {
						size = {
							SMALL_ICON_SIZE,
							SMALL_ICON_SIZE,
						},
						offset = {
							0,
							0,
							3,
						},
						material_values = _icon_material_values(element),
					},
				},
			}
		end,
		init = function (parent, widget, element, _, _, ui_renderer)
			local content = widget.content
			local style = widget.style

			content.element = element
			content.display_name = element.display_name
			content.description = element.description
			style.description.size[2] = _text_height(ui_renderer, element.description, style.description, TALENT_TEXT_WIDTH)
		end,
	},
}

return blueprints
