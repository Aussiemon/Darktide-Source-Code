-- chunkname: @scripts/ui/views/talent_builder_view/talent_builder_view_choice_blueprints.lua

local ButtonPassTemplates = require("scripts/ui/pass_templates/button_pass_templates")
local ColorUtilities = require("scripts/utilities/ui/colors")
local DefaultIngameInputSettings = require("scripts/settings/input/default_ingame_input_settings")
local InputUtils = require("scripts/managers/input/input_utils")
local PlayerCharacterConstants = require("scripts/settings/player_character/player_character_constants")
local TalentBuilderViewSettings = require("scripts/ui/views/talent_builder_view/talent_builder_view_settings")
local UISoundEvents = require("scripts/settings/ui/ui_sound_events")
local choice_slot_size = TalentBuilderViewSettings.choice_slot_size
local slot_configuration = PlayerCharacterConstants.slot_configuration
local ARROW_AREA_HEIGHT = 30
local ICON_SIZE = 110
local box_size = {
	choice_slot_size[1],
	choice_slot_size[2] - ARROW_AREA_HEIGHT,
}
local grid_blueprints = {
	choice_slot = {
		size = choice_slot_size,
		pass_template = {
			{
				content_id = "hotspot",
				pass_type = "hotspot",
				content = {
					on_hover_sound = UISoundEvents.default_mouse_hover,
				},
				style = {
					horizontal_alignment = "center",
					vertical_alignment = "bottom",
					size = box_size,
					offset = {
						0,
						0,
						7,
					},
				},
			},
			{
				pass_type = "rotated_texture",
				style_id = "arrow",
				value = "content/ui/materials/icons/generic/light_arrow",
				style = {
					horizontal_alignment = "center",
					vertical_alignment = "top",
					angle = -math.pi * 0.5,
					size = {
						16,
						26,
					},
					offset = {
						0,
						0,
						3,
					},
					color = Color.terminal_text_header(255, true),
				},
				change_function = function (content, style)
					local hotspot = content.hotspot
					local progress = math.max(hotspot.anim_hover_progress or 0, hotspot.anim_select_progress or 0)

					style.color[1] = 150 + 105 * progress
				end,
			},
			{
				pass_type = "texture",
				style_id = "frame",
				value = "content/ui/materials/frames/frame_tile_2px",
				style = {
					horizontal_alignment = "center",
					scale_to_material = true,
					vertical_alignment = "bottom",
					size = box_size,
					color = Color.terminal_frame(nil, true),
					default_color = Color.terminal_frame(nil, true),
					hover_color = Color.terminal_frame_hover(nil, true),
					disabled_color = Color.ui_grey_medium(255, true),
					offset = {
						0,
						0,
						3,
					},
				},
				change_function = ButtonPassTemplates.default_button_hover_change_function,
			},
			{
				pass_type = "texture",
				style_id = "corner",
				value = "content/ui/materials/frames/frame_corner_2px",
				style = {
					horizontal_alignment = "center",
					scale_to_material = true,
					vertical_alignment = "bottom",
					size = box_size,
					color = Color.terminal_corner(nil, true),
					default_color = Color.terminal_corner(nil, true),
					hover_color = Color.terminal_corner_hover(nil, true),
					disabled_color = Color.ui_grey_medium(255, true),
					offset = {
						0,
						0,
						4,
					},
				},
				change_function = ButtonPassTemplates.default_button_hover_change_function,
			},
			{
				pass_type = "texture",
				style_id = "background_gradient",
				value = "content/ui/materials/gradients/gradient_vertical",
				style = {
					horizontal_alignment = "center",
					scale_to_material = true,
					vertical_alignment = "bottom",
					size = box_size,
					color = Color.terminal_background_gradient(nil, true),
					default_color = Color.terminal_background_gradient(nil, true),
					selected_color = Color.terminal_frame_selected(nil, true),
					disabled_color = Color.ui_grey_medium(255, true),
					offset = {
						0,
						0,
						2,
					},
				},
				change_function = function (content, style)
					ButtonPassTemplates.terminal_button_change_function(content, style)
					ButtonPassTemplates.terminal_button_hover_change_function(content, style)
				end,
			},
			{
				pass_type = "texture",
				style_id = "icon",
				value = "content/ui/materials/frames/talents/talent_icon_container",
				style = {
					horizontal_alignment = "center",
					vertical_alignment = "top",
					size = {
						ICON_SIZE,
						ICON_SIZE,
					},
					offset = {
						0,
						ARROW_AREA_HEIGHT + 20,
						5,
					},
					material_values = {
						intensity = 0,
						saturation = 1,
					},
				},
				visibility_function = function (content)
					return content.has_icon
				end,
			},
			{
				pass_type = "texture",
				style_id = "icon_glow",
				value = "content/ui/materials/frames/talents/nodes/quatrefoil_filled",
				style = {
					horizontal_alignment = "center",
					vertical_alignment = "top",
					size = {
						ICON_SIZE,
						ICON_SIZE,
					},
					offset = {
						0,
						ARROW_AREA_HEIGHT + 20,
						6,
					},
					color = Color.white(0, true),
					material_values = {
						fill_color = ColorUtilities.format_color_to_material({
							255,
							234,
							255,
							255,
						}),
						blur_color = ColorUtilities.format_color_to_material({
							255,
							73,
							161,
							242,
						}),
					},
				},
				change_function = function (content, style)
					local hotspot = content.hotspot
					local progress = math.max(hotspot.anim_hover_progress or 0, hotspot.anim_select_progress or 0)

					style.color[1] = 255 * progress
				end,
				visibility_function = function (content)
					return content.has_icon
				end,
			},
			{
				pass_type = "text",
				style_id = "input_text",
				value = "",
				value_id = "input_text",
				style = {
					font_size = 24,
					font_type = "proxima_nova_bold",
					horizontal_alignment = "center",
					text_horizontal_alignment = "center",
					text_vertical_alignment = "center",
					vertical_alignment = "bottom",
					text_color = Color.terminal_text_header(255, true),
					size = {
						nil,
						30,
					},
					offset = {
						0,
						-16,
						6,
					},
				},
			},
		},
		init = function (parent, widget, element, callback_name)
			local content = widget.content
			local style = widget.style

			content.element = element

			local disabled = element.disabled

			content.hotspot.disabled = disabled

			if disabled then
				widget.alpha_multiplier = 0.4
				style.icon.material_values.saturation = 0
				style.icon.material_values.intensity = -0.65
				style.input_text.text_color = Color.ui_grey_medium(255, true)
			end

			local icon = element.icon

			content.has_icon = icon ~= nil

			if icon then
				local material_values = style.icon.material_values

				material_values.icon = icon
				material_values.frame = element.frame
				material_values.icon_mask = element.icon_mask
				material_values.gradient_map = element.gradient_map
			end

			local input_text = tostring(element.choice_index)
			local target_slot = element.choice.target_slot

			if target_slot then
				local slot_config = slot_configuration[target_slot]
				local wield_input = slot_config.wield_inputs.pressed[1]

				content.wield_input = wield_input

				local alias_key = DefaultIngameInputSettings.settings[wield_input].key_alias
				local color_tint_text = true

				input_text = InputUtils.input_text_for_current_input_device("Ingame", alias_key, color_tint_text)
			end

			content.input_text = input_text

			local confirm_callback = callback_name and callback(parent, callback_name, widget, element)

			content.confirm_callback = confirm_callback
			content.hotspot.released_callback = confirm_callback and function ()
				if parent._using_cursor_navigation then
					confirm_callback()
				end
			end
		end,
		update = function (parent, widget, input_service, dt, t, ui_renderer)
			local content = widget.content
			local wield_input = content.wield_input
			local ingame_input_service = Managers.input:get_input_service("Ingame")

			if wield_input and ingame_input_service:get(wield_input) then
				local confirm_callback = content.confirm_callback

				if confirm_callback then
					confirm_callback()
				end
			end
		end,
	},
	dynamic_spacing = {
		size = {
			1,
			1,
		},
		size_function = function (parent, element, ui_renderer)
			return element.size
		end,
		init = function (parent, widget, element, callback_name)
			return
		end,
	},
}

return grid_blueprints
