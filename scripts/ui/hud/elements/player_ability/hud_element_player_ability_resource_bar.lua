-- chunkname: @scripts/ui/hud/elements/player_ability/hud_element_player_ability_resource_bar.lua

local AbilityResourceBarStateHandler = require("scripts/ui/hud/elements/player_ability/hud_ability_resource_bar_state_handler")
local Definitions = require("scripts/ui/hud/elements/player_ability/hud_element_player_ability_resource_bar_definitions")
local Settings = require("scripts/ui/hud/elements/player_ability/hud_element_player_ability_resource_bar_settings")
local UIWidget = require("scripts/managers/ui/ui_widget")
local HudElementPlayerAbilityResourceBar = class("HudElementPlayerAbilityResourceBar", "HudElementBase")
local EPSILON = 0.00392156862745098
local NUM_NOTCHES = AbilityResourceBarStateHandler.MAX_NOTCHES
local OUTLINE_STYLE_IDS = {
	"bar_outline_top",
	"bar_outline_bottom",
	"bar_outline_left",
	"bar_outline_right",
}

local function _set_bar_percentage(widget, style_id, percentage)
	local size_addition = widget.style[style_id].size_addition
	local target_width = -Settings.inner_bar_size[1] * (1 - percentage)

	if math.abs(size_addition[1] - target_width) > EPSILON then
		size_addition[1] = target_width
		widget.dirty = true
	end
end

local _ease_in_time = 0.15
local _ease_out_time = 1.1
local _time_at_peak = 0.35
local _glow_ease_func = math.sin
local _glow_ease_func_inv = math.asin

local function _set_spent_bar_percentage(widget, resource_spent_this_frame, fill_percentage, spent_percentage, dt, t)
	local spent_style = widget.style.bar_spent
	local glow_style = widget.style.bar_spent_glow
	local content = widget.content

	if resource_spent_this_frame then
		local glow_progress = 0

		if glow_style.material_values.color[4] > 0 then
			glow_progress = _glow_ease_func_inv(glow_style.material_values.color[4]) / math.pi
		end

		content.animate_glow_t = t - glow_progress * _ease_in_time
	end

	local animate_glow_t = content.animate_glow_t

	if animate_glow_t then
		local progress

		if t <= animate_glow_t + _ease_in_time + _time_at_peak then
			progress = math.clamp01((t - animate_glow_t) / _ease_in_time) * 0.5
		else
			progress = 0.5 + math.clamp01((t - animate_glow_t - _ease_in_time - _time_at_peak) / _ease_out_time) * 0.5

			if progress >= 1 then
				content.animate_glow_t = nil
			end
		end

		local glow_progress = math.clamp01(_glow_ease_func(progress * math.pi))

		glow_style.material_values.color[4] = glow_progress
		spent_style.material_values.glow = glow_progress

		local glow_frame_opacity = 255 * glow_progress
		local frame_color = widget.style.bar_spent_glow_frame.color

		if frame_color[1] ~= glow_frame_opacity then
			frame_color[1] = glow_frame_opacity
			widget.dirty = true
		end
	end

	local bar_width = Settings.inner_bar_size[1]
	local glow_offset = bar_width * spent_percentage

	if not math.approximately_equal(spent_style.material_values.clip_left, fill_percentage) or not math.approximately_equal(spent_style.material_values.clip_right, spent_percentage) or not math.approximately_equal(fill_percentage - spent_percentage, 0) then
		spent_style.material_values.clip_left = fill_percentage
		spent_style.material_values.clip_right = spent_percentage
		glow_style.offset[1] = glow_offset
		widget.dirty = true
	end
end

local function _set_alpha(widget, color, alpha)
	if color[1] ~= alpha then
		color[1] = alpha
		widget.dirty = true
	end
end

HudElementPlayerAbilityResourceBar.init = function (self, parent, draw_layer, start_scale, data)
	HudElementPlayerAbilityResourceBar.super.init(self, parent, draw_layer, start_scale, Definitions)

	self._data = data
	self._ability_resource_bar_state = AbilityResourceBarStateHandler:new(data.ability_type or data.ability_id or "combat_ability", NUM_NOTCHES, Settings.fill_decrease_lerp_speed, Settings.resource_spent_drain_speed)
	self._is_active = true
	self._alpha_multiplier = 1

	local notch_widgets = Script.new_array(NUM_NOTCHES)

	for i = 1, NUM_NOTCHES do
		notch_widgets[#notch_widgets + 1] = self:_create_widget("resource_nodge_" .. i, Definitions.resource_nodges_definition)
	end

	self._resource_nodge_widgets = notch_widgets
end

HudElementPlayerAbilityResourceBar.destroy = function (self, ui_renderer)
	HudElementPlayerAbilityResourceBar.super.destroy(self, ui_renderer)

	local notch_widgets = self._resource_nodge_widgets

	for i = 1, #notch_widgets do
		UIWidget.destroy(ui_renderer, notch_widgets[i])
	end

	self._resource_nodge_widgets = nil

	self._ability_resource_bar_state:destroy(ui_renderer)
end

HudElementPlayerAbilityResourceBar._destroy_widgets = function (self, ui_renderer)
	local widgets = self._widgets
	local num_widgets = #widgets

	for i = 1, num_widgets do
		local widget = widgets[i]

		UIWidget.destroy(ui_renderer, widget)
	end

	local notch_widgets = self._resource_nodge_widgets

	for i = 1, #notch_widgets do
		UIWidget.destroy(ui_renderer, notch_widgets[i])
	end
end

HudElementPlayerAbilityResourceBar.set_visible = function (self, visible, ui_renderer, use_retained_mode)
	if use_retained_mode then
		if visible then
			self:set_dirty()
		else
			self:_destroy_widgets(ui_renderer)
		end
	end
end

HudElementPlayerAbilityResourceBar.set_dirty = function (self)
	HudElementPlayerAbilityResourceBar.super.set_dirty(self)

	local notch_widgets = self._resource_nodge_widgets

	if not notch_widgets then
		return
	end

	for i = 1, #notch_widgets do
		notch_widgets[i].dirty = true
	end
end

HudElementPlayerAbilityResourceBar.is_active = function (self)
	return self._is_active
end

HudElementPlayerAbilityResourceBar.update = function (self, dt, t, ui_renderer, render_settings, input_service)
	HudElementPlayerAbilityResourceBar.super.update(self, dt, t, ui_renderer, render_settings, input_service)
	self:_update_ability_resource(dt, t)
end

HudElementPlayerAbilityResourceBar._draw_widgets = function (self, dt, t, input_service, ui_renderer, render_settings)
	if self._alpha_multiplier == 0 then
		return
	end

	local previous_alpha_multiplier = render_settings.alpha_multiplier

	render_settings.alpha_multiplier = self._alpha_multiplier

	HudElementPlayerAbilityResourceBar.super._draw_widgets(self, dt, t, input_service, ui_renderer, render_settings)

	local notch_widgets = self._resource_nodge_widgets

	for i = 1, #notch_widgets do
		UIWidget.draw(notch_widgets[i], ui_renderer)
	end

	render_settings.alpha_multiplier = previous_alpha_multiplier
end

HudElementPlayerAbilityResourceBar._update_ability_resource_availability = function (self, widget, can_use_cheapest_ability)
	local available_color = Settings.RESOURCE_BAR_COLOR
	local unavailable_opacity = Settings.RESOURCE_BAR_UNAVAILABLE_OPACITY
	local outline_opacity = can_use_cheapest_ability and available_color.outline[1] or unavailable_opacity.outline
	local spent_opacity = can_use_cheapest_ability and available_color.spent[1] or unavailable_opacity.spent
	local fill_opacity = can_use_cheapest_ability and available_color.fill[1] or unavailable_opacity.fill
	local style = widget.style

	for i = 1, #OUTLINE_STYLE_IDS do
		_set_alpha(widget, style[OUTLINE_STYLE_IDS[i]].color, outline_opacity)
	end

	_set_alpha(widget, style.bar_spent.color, spent_opacity)
	_set_alpha(widget, style.bar_fill.color, fill_opacity)

	return outline_opacity
end

HudElementPlayerAbilityResourceBar._update_ability_resource_notches = function (self, notch_percentages, notch_opacity, notches_changed)
	local bar_width = Settings.inner_bar_size[1]
	local bar_inset = Settings.bar_inset
	local notch_width = Settings.notch_width
	local notch_widgets = self._resource_nodge_widgets

	for i = 1, #notch_widgets do
		local notch_widget = notch_widgets[i]
		local cost_percentage = notch_percentages[i]

		if notches_changed and cost_percentage then
			local offset_x = math.clamp(bar_width * cost_percentage - notch_width * 0.5, 0, bar_width - notch_width) + bar_inset

			if notch_widget.offset[1] ~= offset_x then
				notch_widget.offset[1] = offset_x
				notch_widget.dirty = true
			end
		end

		_set_alpha(notch_widget, notch_widget.style.nodges.color, cost_percentage and notch_opacity or 0)
	end
end

HudElementPlayerAbilityResourceBar._update_ability_resource = function (self, dt, t)
	local parent = self._parent
	local player_extensions = parent:player_extensions()
	local ability_resource_bar_state = self._ability_resource_bar_state

	if not ability_resource_bar_state:update(dt, player_extensions) and not self._has_cached_state then
		return
	end

	self._has_cached_state = true

	if ability_resource_bar_state:ability_resource_depleted() then
		self:_start_animation("on_resource_depleted", self._widgets_by_name, 1)
	end

	local resource_bar_widget = self._widgets_by_name.resource_bar
	local ability_resource_percentage = ability_resource_bar_state:ability_resource_percentage_to_display()
	local resource_spent_this_frame = ability_resource_bar_state:resource_spent_this_frame()

	_set_spent_bar_percentage(resource_bar_widget, resource_spent_this_frame, ability_resource_percentage, ability_resource_bar_state:spent_ability_resource_percentage_to_display(), dt, t)
	_set_bar_percentage(resource_bar_widget, "bar_fill", ability_resource_percentage)

	local should_be_active = not ability_resource_bar_state:should_dim_bar_while_unusable() or ability_resource_bar_state:can_use_cheapest_ability() or ability_resource_bar_state:is_previewing_weapon_special_cost()
	local notch_opacity = self:_update_ability_resource_availability(resource_bar_widget, should_be_active)

	self:_update_ability_resource_notches(ability_resource_bar_state:notch_percentages(), notch_opacity, ability_resource_bar_state:notches_changed())

	local gauge_widget = self._widgets_by_name.gauge
	local value_text = string.format("%i", math.floor(ability_resource_bar_state:remaining_ability_resource()))

	if gauge_widget.content.value_text ~= value_text then
		gauge_widget.content.value_text = value_text
		gauge_widget.dirty = true
	end

	_set_alpha(gauge_widget, gauge_widget.style.value_text.text_color, notch_opacity)
end

return HudElementPlayerAbilityResourceBar
