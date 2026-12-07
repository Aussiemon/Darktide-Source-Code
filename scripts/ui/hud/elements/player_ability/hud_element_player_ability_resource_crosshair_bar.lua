-- chunkname: @scripts/ui/hud/elements/player_ability/hud_element_player_ability_resource_crosshair_bar.lua

local AbilityResourceBarStateHandler = require("scripts/ui/hud/elements/player_ability/hud_ability_resource_bar_state_handler")
local Auspex = require("scripts/utilities/weapon/auspex")
local Crosshair = require("scripts/ui/utilities/crosshair")
local Definitions = require("scripts/ui/hud/elements/player_ability/hud_element_player_ability_resource_crosshair_bar_definitions")
local UIWidget = require("scripts/managers/ui/ui_widget")
local HudElementPlayerAbilityResourceCrosshairBar = class("HudElementPlayerAbilityResourceCrosshairBar", "HudElementBase")
local EPSILON = 0.00392156862745098
local ABILITY_RESOURCE_FILL_DECREASE_LERP_SPEED = 8
local SPENT_ABILITY_RESOURCE_DRAIN_SPEED = 1
local ABILITY_RESOURCE_NOTCH_STYLE_IDS = Definitions.ability_resource_notch_style_ids

local function _set_material_amount(widget, style_id, amount)
	local material_values = widget.style[style_id].material_values

	if math.abs(material_values.amount - amount) > EPSILON then
		material_values.amount = amount
		widget.dirty = true
	end
end

local function _set_opacity(widget, opacity_values, index, opacity)
	if math.abs(opacity_values[index] - opacity) > EPSILON then
		opacity_values[index] = opacity
		widget.dirty = true
	end
end

HudElementPlayerAbilityResourceCrosshairBar.init = function (self, parent, draw_layer, start_scale, data)
	HudElementPlayerAbilityResourceCrosshairBar.super.init(self, parent, draw_layer, start_scale, Definitions)

	self._ability_resource_bar_state = AbilityResourceBarStateHandler:new(data.ability_type or "combat_ability", #ABILITY_RESOURCE_NOTCH_STYLE_IDS, ABILITY_RESOURCE_FILL_DECREASE_LERP_SPEED, SPENT_ABILITY_RESOURCE_DRAIN_SPEED)
	self._crosshair_position_x = 0
	self._crosshair_position_y = 0
end

HudElementPlayerAbilityResourceCrosshairBar.update = function (self, dt, t, ui_renderer, render_settings, input_service)
	HudElementPlayerAbilityResourceCrosshairBar.super.update(self, dt, t, ui_renderer, render_settings, input_service)
	self:_update_ability_resource(dt)
end

HudElementPlayerAbilityResourceCrosshairBar.destroy = function (self, ui_renderer)
	HudElementPlayerAbilityResourceCrosshairBar.super.destroy(self, ui_renderer)
	self._ability_resource_bar_state:destroy(ui_renderer)
end

HudElementPlayerAbilityResourceCrosshairBar._destroy_widgets = function (self, ui_renderer)
	local widgets = self._widgets
	local num_widgets = #widgets

	for i = 1, num_widgets do
		local widget = widgets[i]

		UIWidget.destroy(ui_renderer, widget)
	end
end

HudElementPlayerAbilityResourceCrosshairBar.set_visible = function (self, visible, ui_renderer, use_retained_mode)
	if use_retained_mode then
		if visible then
			self:set_dirty()
		else
			self:_destroy_widgets(ui_renderer)
		end
	end
end

HudElementPlayerAbilityResourceCrosshairBar._draw_widgets = function (self, dt, t, input_service, ui_renderer, render_settings)
	local snap_pixel_positions = render_settings.snap_pixel_positions

	render_settings.snap_pixel_positions = true

	local pivot_position = self:scenegraph_world_position("ability_resource_bar", ui_renderer.scale)
	local x, y = Crosshair.position(dt, t, self._parent, ui_renderer, self._crosshair_position_x, self._crosshair_position_y, pivot_position)

	self._crosshair_position_x = x
	self._crosshair_position_y = y

	local position_offset = Definitions.ability_resource_bar_position_offset

	x = x + position_offset[1]
	y = y + position_offset[2]

	local widget = self._widgets_by_name.ability_resource_bar
	local widget_offset = widget.offset

	if widget_offset[1] ~= x or widget_offset[2] ~= y then
		widget_offset[1] = x
		widget_offset[2] = y
		widget.dirty = true
	end

	HudElementPlayerAbilityResourceCrosshairBar.super._draw_widgets(self, dt, t, input_service, ui_renderer, render_settings)

	render_settings.snap_pixel_positions = snap_pixel_positions
end

HudElementPlayerAbilityResourceCrosshairBar._update_ability_resource_notches = function (self, widget, notch_percentages)
	local fill_arc = Definitions.ability_resource_bar_fill_arc
	local arc_range = fill_arc.top - fill_arc.bottom
	local notch_half_size = fill_arc.notch_half_size

	for i = 1, #ABILITY_RESOURCE_NOTCH_STYLE_IDS do
		local notch_arc = widget.style[ABILITY_RESOURCE_NOTCH_STYLE_IDS[i]].material_values.arc_top_bottom
		local cost_percentage = notch_percentages[i]
		local notch_top = 0
		local notch_bottom = 0

		if cost_percentage then
			local notch_center = math.clamp(fill_arc.bottom + arc_range * cost_percentage, fill_arc.bottom + notch_half_size, fill_arc.top - notch_half_size)

			notch_top = notch_center + notch_half_size
			notch_bottom = notch_center - notch_half_size
		end

		local notch_changed = math.abs(notch_arc[1] - notch_top) > EPSILON or math.abs(notch_arc[2] - notch_bottom) > EPSILON

		if notch_changed then
			notch_arc[1] = notch_top
			notch_arc[2] = notch_bottom
			widget.dirty = true
		end
	end
end

HudElementPlayerAbilityResourceCrosshairBar._update_ability_resource_availability = function (self, widget, can_use_cheapest_ability)
	local opacity = Definitions.ability_resource_bar_opacity
	local outline_opacity = can_use_cheapest_ability and opacity.outline or opacity.unavailable_outline
	local fill_opacity = can_use_cheapest_ability and opacity.fill or opacity.unavailable_fill
	local style = widget.style

	_set_opacity(widget, style.charge_bar_outline.material_values.fill_outline_opacity, 2, outline_opacity)
	_set_opacity(widget, style.charge_bar_fill.material_values.fill_outline_opacity, 1, fill_opacity)

	for i = 1, #ABILITY_RESOURCE_NOTCH_STYLE_IDS do
		local notch_opacity = style[ABILITY_RESOURCE_NOTCH_STYLE_IDS[i]].material_values.fill_outline_opacity

		_set_opacity(widget, notch_opacity, 1, outline_opacity)
	end

	local text_opacity = can_use_cheapest_ability and opacity.text or opacity.unavailable_text
	local text_color = style.value_text.text_color
	local text_alpha = 255 * text_opacity

	if text_color[1] ~= text_alpha then
		text_color[1] = text_alpha
		widget.dirty = true
	end
end

HudElementPlayerAbilityResourceCrosshairBar._update_ability_resource = function (self, dt)
	local parent = self._parent
	local player_extensions = parent:player_extensions()
	local widget = self._widgets_by_name.ability_resource_bar
	local ability_resource_bar_state = self._ability_resource_bar_state

	if not ability_resource_bar_state:update(dt, player_extensions) then
		widget.visible = false

		return
	end

	if Auspex.in_focus(parent:player_unit()) then
		widget.visible = false

		return
	end

	_set_material_amount(widget, "charge_bar_spent", ability_resource_bar_state:spent_ability_resource_percentage_to_display())
	_set_material_amount(widget, "charge_bar_fill", ability_resource_bar_state:ability_resource_percentage_to_display())

	if ability_resource_bar_state:notches_changed() then
		self:_update_ability_resource_notches(widget, ability_resource_bar_state:notch_percentages())
	end

	local should_be_active = not ability_resource_bar_state:should_dim_bar_while_unusable() or ability_resource_bar_state:can_use_cheapest_ability() or ability_resource_bar_state:is_previewing_weapon_special_cost()

	self:_update_ability_resource_availability(widget, should_be_active)

	local value_text = string.format("%i", math.floor(ability_resource_bar_state:remaining_ability_resource()))

	if widget.content.value_text ~= value_text then
		widget.content.value_text = value_text
		widget.dirty = true
	end

	if not widget.visible then
		widget.visible = true
		widget.dirty = true
	end
end

return HudElementPlayerAbilityResourceCrosshairBar
