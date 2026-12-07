-- chunkname: @scripts/ui/hud/elements/boss_health/hud_element_boss_health.lua

local Definitions = require("scripts/ui/hud/elements/boss_health/hud_element_boss_health_definitions")
local GrudgeMarksTemplates = require("scripts/settings/boss/grudge_marks/grudge_marks_templates")
local HudElementBossHealthSettings = require("scripts/ui/hud/elements/boss_health/hud_element_boss_health_settings")
local HudElementBossToughnessSettings = require("scripts/ui/hud/elements/boss_health/hud_element_boss_toughness_settings")
local HudHealthBarLogic = require("scripts/ui/hud/elements/hud_health_bar_logic")
local UIHudSettings = require("scripts/settings/ui/ui_hud_settings")
local UISettings = require("scripts/settings/ui/ui_settings")
local UIWidget = require("scripts/managers/ui/ui_widget")
local HudElementBossHealth = class("HudElementBossHealth", "HudElementBase")
local _check_havoc_monster_health, _update_grudge_marks, _apply_grudge_marks_to_widget, _sort_target_priority
local DEFAULT_ADDITIONAL_BARS_ANCHOR = "center"
local ADDITIONAL_BARS_SETTINGS = {
	center_x_offset = 170,
	default_x_offset = 0,
	x_offset_multipler = 340,
}

HudElementBossHealth.init = function (self, parent, draw_layer, start_scale)
	HudElementBossHealth.super.init(self, parent, draw_layer, start_scale, Definitions)

	self._active_targets_array = {}
	self._active_targets_by_unit = {}
	self._queued_targets = {}
	self._max_health_bars = 6
	self._encounter_id = 0
	self._additional_bars_anchor_point = DEFAULT_ADDITIONAL_BARS_ANCHOR

	self:_setup_widget_groups()

	local event_manager = Managers.event

	event_manager:register(self, "boss_encounter_start", "event_boss_encounter_start")
	event_manager:register(self, "boss_encounter_end", "event_boss_encounter_end")
	event_manager:register(self, "event_boss_hud_update_dynamic_bar_anchors", "event_boss_hud_update_dynamic_bar_anchors")
	self:_set_active(false)
end

HudElementBossHealth._setup_widget_groups = function (self)
	local name_index_preffix = 1

	local function create_widgets(widget_definitions)
		local target_widgets = {}

		for name, definition in pairs(widget_definitions) do
			target_widgets[name] = self:_create_widget(name .. "_" .. name_index_preffix, definition)
			name_index_preffix = name_index_preffix + 1
		end

		return target_widgets
	end

	local definitions = self._definitions
	local single_target_widgets = create_widgets(definitions.single_target_widget_definitions)
	local left_double_target_widgets = create_widgets(definitions.left_double_target_widget_definitions)
	local right_double_target_widgets = create_widgets(definitions.right_double_target_widget_definitions)

	self._widget_groups = {
		single_target_widgets,
		left_double_target_widgets,
		right_double_target_widgets,
	}
end

HudElementBossHealth.destroy = function (self, ui_renderer)
	HudElementBossHealth.super.destroy(self, ui_renderer)

	local event_manager = Managers.event

	event_manager:unregister(self, "boss_encounter_start")
	event_manager:unregister(self, "boss_encounter_end")
	event_manager:unregister(self, "event_boss_hud_update_dynamic_bar_anchors")
end

HudElementBossHealth.draw = function (self, dt, t, ui_renderer, render_settings, input_service)
	local is_active = self._is_active

	if not is_active then
		return
	end

	HudElementBossHealth.super.draw(self, dt, t, ui_renderer, render_settings, input_service)
end

HudElementBossHealth.event_boss_encounter_start = function (self, unit, boss_extension)
	local active_targets_by_unit = self._active_targets_by_unit
	local active_targets_array = self._active_targets_array
	local game_mode_name = Managers.state.game_mode:game_mode_name()

	if game_mode_name == "shooting_range" then
		return
	end

	if active_targets_by_unit[unit] then
		return
	end

	local breed = ScriptUnit.extension(unit, "unit_data_system"):breed()
	local new_priority = breed.boss_health_bar_priority or 0

	if #active_targets_array >= self._max_health_bars then
		local evict_idx
		local lowest_priority = new_priority

		for i, target in ipairs(active_targets_array) do
			local target_breed = target.breed
			local boss_health_bar_priority = target_breed.boss_health_bar_priority or 0
			local target_priority = boss_health_bar_priority

			if target_priority < lowest_priority then
				lowest_priority = target_priority
				evict_idx = i
			end
		end

		if evict_idx then
			local evicted_boss = active_targets_array[evict_idx]

			active_targets_by_unit[evicted_boss.unit] = nil
			self._queued_targets[#self._queued_targets + 1] = {
				unit = evicted_boss.unit,
				boss_extension = evicted_boss.boss_extension,
			}

			table.swap_delete(active_targets_array, evict_idx)
		else
			self._queued_targets[#self._queued_targets + 1] = {
				unit = unit,
				boss_extension = boss_extension,
			}

			return
		end
	end

	local display_name = boss_extension:display_name()
	local localized_display_name = display_name and Localize(display_name)
	local health_extension = ScriptUnit.extension(unit, "health_system")
	local max_health = math.floor(health_extension:max_health())
	local breed_name = breed.name

	if not breed.ignore_weakened_boss_name then
		local initial_max_health = math.floor(Managers.state.difficulty:get_minion_max_health(breed_name))

		if max_health < initial_max_health and not boss_extension:is_empowered() then
			localized_display_name = Localize("loc_weakened_monster_prefix", true, {
				breed = localized_display_name,
			})
		elseif boss_extension:is_empowered() then
			local empowered_prefix = boss_extension:is_empowered()

			localized_display_name = Localize(empowered_prefix, true, {
				breed = localized_display_name,
			})
		else
			localized_display_name = _check_havoc_monster_health(initial_max_health, max_health, breed, localized_display_name)
		end
	end

	self:_set_active(true)

	local health_bar_logic = HudHealthBarLogic:new(HudElementBossHealthSettings)
	local toughness_bar_logic = HudHealthBarLogic:new(HudElementBossToughnessSettings)

	self._encounter_id = self._encounter_id + 1

	local target = {
		num_grudge_marks = 0,
		health_extension = health_extension,
		toughness_extension = ScriptUnit.has_extension(unit, "toughness_system"),
		boss_extension = boss_extension,
		unit = unit,
		localized_display_name = " " .. localized_display_name,
		health_bar_logic = health_bar_logic,
		toughness_bar_logic = toughness_bar_logic,
		breed = breed,
		encounter_id = self._encounter_id,
		buff_extension = ScriptUnit.has_extension(unit, "buff_system"),
		grudge_mark_template_indices = {},
		grudge_mark_texts = {
			"",
			"",
			"",
		},
	}

	active_targets_by_unit[unit] = target
	active_targets_array[#active_targets_array + 1] = target

	_sort_target_priority(active_targets_array)

	self._force_update = true
end

HudElementBossHealth.event_boss_encounter_end = function (self, unit, boss_extension)
	local active_targets_array = self._active_targets_array
	local active_targets_by_unit = self._active_targets_by_unit
	local target = active_targets_by_unit[unit]

	if target then
		active_targets_by_unit[unit] = nil

		for i = 1, #active_targets_array do
			if active_targets_array[i].unit == unit then
				table.remove(active_targets_array, i)

				break
			end
		end

		if #active_targets_array == 0 then
			self:_set_active(false)
		else
			self._force_update = true
		end
	end

	if #self._queued_targets > 0 then
		local queued = table.remove(self._queued_targets, 1)

		if HEALTH_ALIVE[queued.unit] then
			self:event_boss_encounter_start(queued.unit, queued.boss_extension)
		end
	end
end

local INVULNERABLE_TOUGHNESS_COLOR = UIHudSettings.color_tint_6
local DEFAULT_TOUGHNESS_COLOR = UIHudSettings.color_tint_secondary_1
local RITUAL_DAEMONHOST_BREED_NAME = "chaos_mutator_daemonhost"
local RITUAL_BAR_COLOR_FAST = HudElementBossHealthSettings.ritual_bar_color_fast
local RITUAL_BAR_COLOR_SLOW = HudElementBossHealthSettings.ritual_bar_color_slow
local DEFAULT_BOSS_BAR_COLOR = HudElementBossHealthSettings.boss_bar_color_default

local function _health_bar_size_for_group(widget_group_index)
	if widget_group_index == 1 then
		return HudElementBossHealthSettings.size
	end

	if widget_group_index >= 4 then
		return HudElementBossHealthSettings.size_extra
	end

	return HudElementBossHealthSettings.size_small
end

local function _toughness_bar_size_for_group(widget_group_index)
	if widget_group_index == 1 then
		return HudElementBossToughnessSettings.size
	end

	if widget_group_index >= 4 then
		return HudElementBossToughnessSettings.size_extra
	end

	return HudElementBossToughnessSettings.size_small
end

HudElementBossHealth.update = function (self, dt, t, ui_renderer, render_settings, input_service)
	local is_active = self._is_active

	if not is_active then
		return
	end

	local active_targets_array = self._active_targets_array
	local num_active_targets = #active_targets_array
	local num_health_bars_to_update = math.min(num_active_targets, self._max_health_bars)

	for i = 1, num_health_bars_to_update do
		local widget_group_index = num_active_targets > 1 and i + 1 or i
		local widget_group = self:_get_or_create_widget_group(widget_group_index)
		local target = active_targets_array[i]
		local unit = target.unit
		local is_health_alive = HEALTH_ALIVE[unit]

		if is_health_alive then
			local localized_display_name = target.localized_display_name

			widget_group.health.content.text = localized_display_name

			_update_grudge_marks(target)
			_apply_grudge_marks_to_widget(widget_group.health, target, widget_group_index)
		end

		local health_extension = ALIVE[unit] and ScriptUnit.has_extension(unit, "health_system")

		if health_extension then
			local health_bar_logic = target.health_bar_logic
			local max_health_percentage = 1
			local current_health_percentage = is_health_alive and health_extension:current_health_percent() or 0

			health_bar_logic:update(dt, t, current_health_percentage, max_health_percentage)

			local health_fraction, health_ghost_fraction, health_max_fraction = health_bar_logic:animated_health_fractions()

			if self._force_update then
				health_fraction = health_fraction or current_health_percentage
				health_ghost_fraction = health_ghost_fraction or current_health_percentage
				health_max_fraction = health_max_fraction or max_health_percentage
			end

			if health_fraction and health_ghost_fraction then
				local widget = widget_group.health
				local bar_size = _health_bar_size_for_group(widget_group_index)
				local bar_width = bar_size[1]

				self:_apply_widget_bar_fractions(widget, bar_width, health_fraction, health_ghost_fraction, health_max_fraction)
			end
		end

		if is_health_alive then
			local bar_style = widget_group.health.style.bar

			if target.breed.name == RITUAL_DAEMONHOST_BREED_NAME then
				local game_session, game_object_id = Managers.state.game_session:game_session(), Managers.state.unit_spawner:game_object_id(unit)
				local is_full_speed = GameSession.game_object_field(game_session, game_object_id, "ritual_full_speed")

				bar_style.color = is_full_speed and RITUAL_BAR_COLOR_FAST or RITUAL_BAR_COLOR_SLOW
			else
				bar_style.color = DEFAULT_BOSS_BAR_COLOR
			end

			local boss_extension = target.boss_extension
			local start_depleted = boss_extension and boss_extension:boss_is_depleted_interrupter()
			local toughness_extension = ScriptUnit.has_extension(unit, "toughness_system")

			if toughness_extension and not start_depleted then
				local toughness_bar_logic = target.toughness_bar_logic
				local max_toughness_percentage = 1
				local current_toughness_percentage = toughness_extension:current_toughness_percent()

				toughness_bar_logic:update(dt, t, current_toughness_percentage, max_toughness_percentage)

				local toughness_fraction, toughness_ghost_fraction, toughness_max_fraction = toughness_bar_logic:animated_health_fractions()
				local can_have_invulnerable_toughness = target.breed.can_have_invulnerable_toughness

				if can_have_invulnerable_toughness then
					local game_session, game_object_id = Managers.state.game_session:game_session(), Managers.state.unit_spawner:game_object_id(unit)
					local is_toughness_invulnerable = GameSession.game_object_field(game_session, game_object_id, "is_toughness_invulnerable")
					local widget = widget_group.toughness
					local texture_style = widget.style.bar
					local color = is_toughness_invulnerable and INVULNERABLE_TOUGHNESS_COLOR or DEFAULT_TOUGHNESS_COLOR

					texture_style.color = color
					widget.style.max.color = color
				end

				if self._force_update then
					toughness_fraction = toughness_fraction or current_toughness_percentage
					toughness_ghost_fraction = toughness_ghost_fraction or current_toughness_percentage
					toughness_max_fraction = toughness_max_fraction or max_toughness_percentage
				end

				if toughness_fraction and toughness_ghost_fraction then
					local widget = widget_group.toughness

					if not widget.visible then
						widget.visible = true
					end

					local bar_size = _toughness_bar_size_for_group(widget_group_index)
					local bar_width = bar_size[1]

					self:_apply_widget_bar_fractions(widget, bar_width, toughness_fraction, toughness_ghost_fraction, toughness_max_fraction)
				end
			else
				local widget = widget_group.toughness

				if widget.visible then
					widget.visible = false
				end
			end
		else
			local widget = widget_group.toughness

			if widget.visible then
				widget.visible = false
			end
		end
	end

	self._force_update = nil

	HudElementBossHealth.super.update(self, dt, t, ui_renderer, render_settings, input_service)
end

HudElementBossHealth._draw_widgets = function (self, dt, t, input_service, ui_renderer, render_settings)
	HudElementBossHealth.super._draw_widgets(self, dt, t, input_service, ui_renderer, render_settings)

	local active_targets_array = self._active_targets_array
	local num_active_targets = #active_targets_array
	local num_health_bars_to_update = math.min(num_active_targets, self._max_health_bars)

	for i = 1, num_health_bars_to_update do
		local widget_group_index = num_active_targets > 1 and i + 1 or i
		local widget_group = self:_get_or_create_widget_group(widget_group_index)
		local target = active_targets_array[i]
		local unit = target.unit

		if ALIVE[unit] then
			for _, widget in pairs(widget_group) do
				UIWidget.draw(widget, ui_renderer)
			end
		end
	end
end

HudElementBossHealth._set_active = function (self, active)
	self._is_active = active
end

HudElementBossHealth._set_health_bar_alpha = function (self, alpha_fraction)
	local widgets_by_name = self._widgets_by_name

	widgets_by_name.health.alpha_multiplier = alpha_fraction
	widgets_by_name.health_ghost.alpha_multiplier = alpha_fraction
	widgets_by_name.background.alpha_multiplier = alpha_fraction
end

HudElementBossHealth._apply_widget_bar_fractions = function (self, widget, bar_width_total, bar_fraction, ghost_fraction, max_fraction)
	local bar_width = math.floor(bar_width_total * bar_fraction)

	widget.style.bar.size[1] = bar_width
	widget.style.bar.uvs[2][1] = bar_fraction

	local ghost_width = math.max(bar_width_total * ghost_fraction - bar_width, 0)

	widget.style.ghost.size[1] = bar_width + ghost_width
	widget.style.ghost.uvs[2][1] = ghost_fraction

	local max_width = bar_width_total - math.max(bar_width_total * max_fraction, 0)

	max_width = math.max(max_width, 0)
	widget.style.max.size[1] = max_width
end

HudElementBossHealth.event_boss_hud_update_dynamic_bar_anchors = function (self, value)
	if value then
		self._additional_bars_anchor_point = value
	end

	local position_setting = self._additional_bars_anchor_point
	local target_scenegraph_id = "extra_anchor_" .. position_setting
	local text_align = position_setting
	local text_offset_x = 0

	if position_setting == "center" then
		text_align = "center"
	elseif position_setting == "left" then
		text_offset_x = 10
	elseif position_setting == "right" then
		text_offset_x = -10
	end

	local widget_groups = self._widget_groups
	local left_right_index = 0

	for i = 4, #widget_groups do
		local group = widget_groups[i]
		local dynamic_index = i - 3

		group.health.scenegraph_id = target_scenegraph_id
		group.toughness.scenegraph_id = target_scenegraph_id

		local base_y = position_setting == "center" and 180 or 250
		local y_offset = position_setting == "center" and base_y or base_y + (dynamic_index - 1) * 70
		local x_offset = 0

		if position_setting == "center" then
			if i % 2 == 0 then
				left_right_index = left_right_index + 1
				x_offset = ADDITIONAL_BARS_SETTINGS.center_x_offset + ADDITIONAL_BARS_SETTINGS.x_offset_multipler * math.clamp(left_right_index - 1, 0, #widget_groups)
			else
				x_offset = -1 * ADDITIONAL_BARS_SETTINGS.center_x_offset + -1 * ADDITIONAL_BARS_SETTINGS.x_offset_multipler * math.clamp(left_right_index - 1, 0, #widget_groups)
			end
		end

		group.health.offset[2] = y_offset
		group.toughness.offset[2] = y_offset + -14
		group.health.offset[1] = x_offset
		group.toughness.offset[1] = x_offset

		local text_style = group.health.style.text

		text_style.horizontal_alignment = text_align
		text_style.text_horizontal_alignment = text_align
		text_style.offset[1] = text_offset_x
		text_style.font_size = 16
	end
end

HudElementBossHealth._get_or_create_widget_group = function (self, widget_group_index)
	local widget_groups = self._widget_groups

	if widget_groups[widget_group_index] then
		return widget_groups[widget_group_index]
	end

	local dynamic_index = widget_group_index - 3
	local definitions = self._definitions.right_side_widget_template
	local name_suffix = "_dynamic_" .. dynamic_index
	local new_group = {
		health = self:_create_widget("health" .. name_suffix, definitions.health),
		toughness = self:_create_widget("toughness" .. name_suffix, definitions.toughness),
	}

	widget_groups[widget_group_index] = new_group

	self:event_boss_hud_update_dynamic_bar_anchors()

	return new_group
end

function _check_havoc_monster_health(initial_max_health, max_health, breed, localized_display_name)
	local havoc_extension = Managers.state.game_mode:game_mode():extension("havoc")

	if not havoc_extension then
		return localized_display_name
	end

	local multiplied_max_health
	local havoc_health_override_value = havoc_extension:get_modifier_value("modify_monster_health")

	if havoc_health_override_value then
		multiplied_max_health = initial_max_health + initial_max_health * havoc_health_override_value

		if max_health < multiplied_max_health then
			localized_display_name = Localize("loc_weakened_monster_prefix", true, {
				breed = localized_display_name,
			})

			return localized_display_name
		end

		return localized_display_name
	end

	return localized_display_name
end

local MAX_GRUDGE_MARK_SLOTS = 3
local GRUDGE_MARK_SLOT_LAYOUTS = {
	Horizontal = {
		{
			0,
		},
		{
			-0.5,
			0.5,
		},
		{
			-1,
			0,
			1,
		},
	},
	Vertical = {
		{
			0.1,
		},
		{
			0.1,
			0.25,
		},
		{
			0.1,
			0.25,
			0.4,
		},
	},
}

local function _grudge_mark_display_name(template)
	local loc_string = template.loc_string

	if string.sub(loc_string, 1, 4) ~= "loc_" then
		return loc_string
	end

	return Localize(loc_string)
end

function _update_grudge_marks(target)
	local buff_extension = target.buff_extension

	if not buff_extension then
		return
	end

	local active_template_indices = target.grudge_mark_template_indices
	local num_active = 0
	local has_changed = false

	for i = 1, #GrudgeMarksTemplates do
		if buff_extension:has_buff_using_buff_template(GrudgeMarksTemplates[i].buff_name) then
			num_active = num_active + 1

			if active_template_indices[num_active] ~= i then
				active_template_indices[num_active] = i
				has_changed = true
			end
		end
	end

	for i = #active_template_indices, num_active + 1, -1 do
		active_template_indices[i] = nil
		has_changed = true
	end

	if not has_changed then
		return
	end

	local grudge_mark_texts = target.grudge_mark_texts

	for i = 1, MAX_GRUDGE_MARK_SLOTS do
		local template_index = active_template_indices[i]

		grudge_mark_texts[i] = template_index and _grudge_mark_display_name(GrudgeMarksTemplates[template_index]) or ""
	end

	target.num_grudge_marks = math.min(num_active, MAX_GRUDGE_MARK_SLOTS)
end

function _apply_grudge_marks_to_widget(widget, target, widget_group_index)
	local content = widget.content
	local style = widget.style
	local grudge_mark_texts = target.grudge_mark_texts
	local direction = widget_group_index == 1 and "Horizontal" or "Vertical"
	local layout = GRUDGE_MARK_SLOT_LAYOUTS[direction][target.num_grudge_marks]

	for i = 1, MAX_GRUDGE_MARK_SLOTS do
		local slot_id = "grudge_mark_" .. i
		local slot_style = style[slot_id]

		content[slot_id] = grudge_mark_texts[i]

		local slot_position = layout and layout[i]

		if slot_style and slot_position then
			if widget_group_index == 1 then
				slot_style.offset[1] = slot_style.grudge_mark_base_offset_x + slot_position * slot_style.grudge_mark_spacing
			else
				slot_style.offset[2] = slot_position * slot_style.grudge_mark_spacing
			end
		end
	end
end

function _sort_target_priority(active_targets_array)
	table.sort(active_targets_array, function (a, b)
		local a_prio = a.breed.boss_health_bar_priority or 0
		local b_prio = b.breed.boss_health_bar_priority or 0

		if a_prio == b_prio then
			return a.encounter_id < b.encounter_id
		end

		return b_prio < a_prio
	end)
end

return HudElementBossHealth
