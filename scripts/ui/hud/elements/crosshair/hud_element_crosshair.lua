-- chunkname: @scripts/ui/hud/elements/crosshair/hud_element_crosshair.lua

local definition_path = "scripts/ui/hud/elements/crosshair/hud_element_crosshair_definitions"
local Action = require("scripts/utilities/action/action")
local AttackSettings = require("scripts/settings/damage/attack_settings")
local Crosshair = require("scripts/ui/utilities/crosshair")
local Fov = require("scripts/utilities/camera/fov")
local HudElementCrosshairSettings = require("scripts/ui/hud/elements/crosshair/hud_element_crosshair_settings")
local PlayerCharacterConstants = require("scripts/settings/player_character/player_character_constants")
local Recoil = require("scripts/utilities/recoil")
local Suppression = require("scripts/utilities/attack/suppression")
local UIWidget = require("scripts/managers/ui/ui_widget")
local WeaponTemplate = require("scripts/utilities/weapon/weapon_template")
local attack_results = AttackSettings.attack_results
local damage_efficiencies = AttackSettings.damage_efficiencies
local slot_configuration = PlayerCharacterConstants.slot_configuration
local HudElementCrosshair = class("HudElementCrosshair", "HudElementBase")
local ATTACK_RESULT_PRIORITY = {
	is_critical_strike = 3,
	weakspot = 2,
	[attack_results.died] = 1,
	[attack_results.damaged] = 4,
	[attack_results.blocked] = 5,
	[attack_results.shield_blocked] = 6,
	[attack_results.dodged] = 7,
	[attack_results.toughness_absorbed] = 7,
	[attack_results.toughness_absorbed_melee] = 7,
	[attack_results.toughness_broken] = 7,
	[attack_results.knock_down] = 7,
	[attack_results.friendly_fire] = 7,
}
local OVERRIDABLE_CROSSHAIRS = {
	assault = true,
	bfg = true,
	cross = true,
	flamer = true,
	projectile_drop = true,
	shotgun = true,
	spray_n_pray = true,
}

HudElementCrosshair.init = function (self, parent, draw_layer, start_scale, definitions)
	local definitions = require(definition_path)

	HudElementCrosshair.super.init(self, parent, draw_layer, start_scale, definitions)

	local scenegraph_id = "pivot"

	self._crosshair_templates = {}
	self._crosshair_widget_definitions = {}

	local crosshair_templates = HudElementCrosshairSettings.templates

	for i = 1, #crosshair_templates do
		local template_path = crosshair_templates[i]
		local template = require(template_path)
		local name = template.name

		self._crosshair_templates[name] = template
		self._crosshair_widget_definitions[name] = template.create_widget_defintion(template, scenegraph_id)
	end

	self._crosshair_position_x = 0
	self._crosshair_position_y = 0
	self._hit_report_array = {}

	local event_manager = Managers.event

	event_manager:register(self, "event_crosshair_hit_report", "event_crosshair_hit_report")
	event_manager:register(self, "event_update_forced_dot_crosshair", "event_update_forced_dot_crosshair")
	event_manager:register(self, "event_update_crosshair_type_override", "event_update_crosshair_type_override")
	event_manager:register(self, "event_update_crosshair_enabled", "event_update_crosshair_enabled")
	event_manager:register(self, "event_update_hit_indicator_enabled", "event_update_hit_indicator_enabled")
	event_manager:register(self, "event_update_hit_indicator_duration", "event_update_hit_indicator_duration")
	event_manager:register(self, "event_update_dot_special_crosshair_enabled", "event_update_dot_special_crosshair_enabled")

	local save_manager = Managers.save

	if save_manager then
		local account_data = save_manager:account_data()

		self._forced_dot_crosshair = account_data.interface_settings.forced_dot_crosshair_enabled
		self._crosshair_type_override = account_data.interface_settings.crosshair_type_override
		self._crosshair_enabled = account_data.interface_settings.crosshair_enabled
		self._hit_indicator_enabled = account_data.interface_settings.hit_indicator_enabled
		self._hit_indicator_duration = account_data.interface_settings.hit_indicator_duration
		self._dot_special_crosshair_enabled = account_data.interface_settings.dot_special_crosshair_enabled
	end
end

HudElementCrosshair.destroy = function (self, ui_renderer)
	local event_manager = Managers.event

	event_manager:unregister(self, "event_crosshair_hit_report")
	event_manager:unregister(self, "event_update_forced_dot_crosshair")
	event_manager:unregister(self, "event_update_crosshair_type_override")
	event_manager:unregister(self, "event_update_crosshair_enabled")
	event_manager:unregister(self, "event_update_hit_indicator_enabled")
	event_manager:unregister(self, "event_update_hit_indicator_duration")
	event_manager:unregister(self, "event_update_dot_special_crosshair_enabled")
	HudElementCrosshair.super.destroy(self, ui_renderer)
end

HudElementCrosshair.event_crosshair_hit_report = function (self, hit_weakspot, attack_result, did_damage, hit_world_position, damage_efficiency, is_critical_strike)
	did_damage = did_damage or damage_efficiency == "push"

	local hit_report_array = self._hit_report_array
	local new_result = attack_result == attack_results.damaged and hit_weakspot and "weakspot" or attack_result == attack_results.damaged and is_critical_strike and "is_critical_strike" or attack_result
	local new_prio = ATTACK_RESULT_PRIORITY[new_result] or math.huge
	local last_prio = hit_report_array[8]
	local last_did_damage = hit_report_array[4]

	if last_prio and (last_prio < new_prio or last_prio == new_prio and last_did_damage and not did_damage) then
		return
	end

	table.clear(hit_report_array)

	hit_report_array[1] = self._hit_indicator_duration or HudElementCrosshairSettings.hit_duration
	hit_report_array[2] = hit_weakspot
	hit_report_array[3] = attack_result
	hit_report_array[4] = did_damage
	hit_report_array[5] = damage_efficiency
	hit_report_array[6] = hit_world_position
	hit_report_array[7] = is_critical_strike
	hit_report_array[8] = new_prio
end

HudElementCrosshair.event_update_forced_dot_crosshair = function (self, value)
	self._forced_dot_crosshair = value

	local crosshair_settings = self:_crosshair_settings()

	self:_sync_active_crosshair(crosshair_settings)
end

HudElementCrosshair.event_update_crosshair_type_override = function (self, value)
	self._crosshair_type_override = value

	local crosshair_settings = self:_crosshair_settings()

	self:_sync_active_crosshair(crosshair_settings)
end

HudElementCrosshair.event_update_crosshair_enabled = function (self, value)
	self._crosshair_enabled = value

	local crosshair_settings = self:_crosshair_settings()

	self:_sync_active_crosshair(crosshair_settings)
end

HudElementCrosshair.event_update_dot_special_crosshair_enabled = function (self, value)
	self._dot_special_crosshair_enabled = value

	local crosshair_settings = self:_crosshair_settings()

	self:_sync_active_crosshair(crosshair_settings)
end

HudElementCrosshair.event_update_hit_indicator_enabled = function (self, value)
	self._hit_indicator_enabled = value
end

HudElementCrosshair.event_update_hit_indicator_duration = function (self, value)
	self._hit_indicator_duration = value
end

local hit_indicator_colors = HudElementCrosshairSettings.hit_indicator_colors

HudElementCrosshair.hit_indicator = function (self)
	local hit_report_array = self._hit_report_array
	local duration = hit_report_array[1]

	if duration then
		local progress = math.clamp(duration / HudElementCrosshairSettings.hit_duration, 0, 1)
		local hit_weakspot = hit_report_array[2]
		local attack_result = hit_report_array[3]
		local did_damage = hit_report_array[4]
		local damage_efficiency = hit_report_array[5]
		local is_critical_strike = hit_report_array[7]
		local color

		if attack_result == attack_results.blocked or attack_result == attack_results.shield_blocked or not did_damage or damage_efficiency == damage_efficiencies.negated then
			color = hit_indicator_colors.blocked
		elseif attack_result == attack_results.damaged then
			if is_critical_strike then
				color = hit_indicator_colors.damage_crit
			elseif damage_efficiency == damage_efficiencies.reduced then
				color = hit_indicator_colors.damage_reduced
			else
				color = hit_indicator_colors.damage_normal
			end
		elseif attack_result == attack_results.died then
			color = hit_indicator_colors.death
		else
			progress = 0
		end

		local anim_progress = math.easeOutCubic(progress)

		return anim_progress, color, hit_weakspot
	end

	return nil, nil, nil
end

HudElementCrosshair.hit_report_array = function (self)
	return self._hit_report_array
end

HudElementCrosshair._spread_yaw_pitch = function (self)
	local parent = self._parent
	local player_extensions = parent:player_extensions()

	if player_extensions then
		local unit_data_extension = player_extensions.unit_data
		local buff_extension = player_extensions.buff
		local yaw, pitch

		if unit_data_extension then
			local spread_component = unit_data_extension:read_component("spread")
			local suppression_component = unit_data_extension:read_component("suppression")

			yaw = spread_component.yaw
			pitch = spread_component.pitch

			if buff_extension then
				local stat_buffs = buff_extension:stat_buffs()
				local modifier = stat_buffs.spread_modifier or 1

				yaw = yaw * modifier
				pitch = pitch * modifier
			end

			pitch, yaw = Suppression.apply_suppression_offsets_to_spread(suppression_component, pitch, yaw)
			pitch, yaw = Fov.apply_fov_to_crosshair(pitch, yaw)
		end

		return yaw, pitch
	end
end

HudElementCrosshair._recoil_yaw_pitch = function (self, player_extensions)
	local yaw, pitch = 0, 0

	if player_extensions then
		local unit_data_extension = player_extensions.unit_data

		if unit_data_extension then
			local weapon_extension = player_extensions.weapon
			local recoil_template = weapon_extension:recoil_template()
			local recoil_component = unit_data_extension:read_component("recoil")
			local movement_state_component = unit_data_extension:read_component("movement_state")
			local locomotion_component = unit_data_extension:read_component("locomotion")
			local inair_state_component = unit_data_extension:read_component("inair_state")

			yaw, pitch = Recoil.weapon_offset(recoil_template, recoil_component, movement_state_component, locomotion_component, inair_state_component)
		end
	end

	return yaw, pitch
end

HudElementCrosshair.update = function (self, dt, t, ui_renderer, render_settings, input_service)
	HudElementCrosshair.super.update(self, dt, t, ui_renderer, render_settings, input_service)

	local hit_report_array = self._hit_report_array
	local hit_report_duration = hit_report_array[1]

	if hit_report_duration then
		if hit_report_duration > 0 then
			hit_report_duration = hit_report_duration - dt
			hit_report_array[1] = hit_report_duration
		else
			table.clear(hit_report_array)
		end
	end

	local crosshair_settings = self:_crosshair_settings()

	self:_sync_active_crosshair(crosshair_settings)

	local crosshair_type = self._crosshair_type

	if crosshair_type then
		local template = self._crosshair_templates[crosshair_type]
		local update_function = template and template.update_function

		if update_function then
			local draw_hit_indicator = self._hit_indicator_enabled
			local show_dot_special_crosshair = false
			local player_extensions = self._parent:player_extensions()

			if player_extensions then
				local unit_data_extension = player_extensions.unit_data
				local inventory_read_component = unit_data_extension:read_component("inventory")
				local wielded_slot = inventory_read_component.wielded_slot
				local slot_type = slot_configuration[wielded_slot].slot_type

				if slot_type == "weapon" then
					local weapon_extension = player_extensions.weapon
					local condition_func_params = weapon_extension:condition_func_params(wielded_slot)

					show_dot_special_crosshair = self._dot_special_crosshair_enabled and condition_func_params.inventory_slot_component.special_active
					show_dot_special_crosshair = show_dot_special_crosshair and not crosshair_settings.suppress_weapon_special_indicator
				end
			end

			update_function(self, ui_renderer, self._widget, template, crosshair_settings, dt, t, draw_hit_indicator, show_dot_special_crosshair)
		end
	end
end

HudElementCrosshair._crosshair_settings = function (self)
	local parent = self._parent
	local player_extensions = parent:player_extensions()

	if player_extensions then
		local unit_data_extension = player_extensions.unit_data
		local weapon_action_component = unit_data_extension and unit_data_extension:read_component("weapon_action")

		if weapon_action_component then
			local weapon_template = WeaponTemplate.current_weapon_template(weapon_action_component)

			if weapon_template then
				local _, action_settings = Action.current_action(weapon_action_component, weapon_template)
				local crosshair_settings

				if action_settings then
					crosshair_settings = action_settings.crosshair
				end

				if not crosshair_settings then
					local alternate_fire_component = unit_data_extension:read_component("alternate_fire")
					local alternate_fire_settings = weapon_template.alternate_fire_settings

					if alternate_fire_component.is_active and alternate_fire_settings then
						crosshair_settings = alternate_fire_settings.crosshair
					end
				end

				return crosshair_settings or weapon_template.crosshair
			end
		end
	end
end

HudElementCrosshair._get_current_crosshair_type = function (self, crosshair_settings)
	local crosshair_type
	local can_override = false

	if crosshair_settings then
		local parent = self._parent
		local player_extensions = parent:player_extensions()

		if player_extensions then
			local unit_data_extension = player_extensions.unit_data
			local inventory_read_component = unit_data_extension:read_component("inventory")
			local wielded_slot = inventory_read_component.wielded_slot
			local slot_type = slot_configuration[wielded_slot].slot_type
			local crosshair_type_func = crosshair_settings.crosshair_type_func

			if crosshair_type_func and slot_type == "weapon" then
				local weapon_extension = player_extensions.weapon
				local condition_func_params = weapon_extension:condition_func_params(wielded_slot)

				crosshair_type = crosshair_type_func(condition_func_params)
			end

			crosshair_type = crosshair_type or crosshair_settings.crosshair_type or "dot"
			can_override = OVERRIDABLE_CROSSHAIRS[crosshair_type]
		end
	end

	local crosshair_enabled = self._crosshair_enabled
	local crosshair_type_override = self._crosshair_type_override

	if not crosshair_enabled then
		crosshair_type = "ironsight"
	elseif can_override and crosshair_type_override ~= "weapon" and crosshair_type ~= "ironsight" then
		crosshair_type = crosshair_type_override
	end

	if self._forced_dot_crosshair and (not crosshair_type or crosshair_type == "none") then
		crosshair_type = "dot"
	end

	return crosshair_type or "none"
end

HudElementCrosshair._get_current_charge_level = function (self)
	local parent = self._parent
	local player_extensions = parent:player_extensions()

	if player_extensions then
		local unit_data_extension = player_extensions.unit_data
		local action_module_charge_component = unit_data_extension:read_component("action_module_charge")
		local charge_level = action_module_charge_component.charge_level

		return charge_level
	end
end

HudElementCrosshair._sync_active_crosshair = function (self, crosshair_settings)
	local crosshair_type = self:_get_current_crosshair_type(crosshair_settings)

	if crosshair_type ~= self._crosshair_type then
		if self._widget and self._crosshair_type then
			self:_unregister_widget_name(self._crosshair_type)

			self._widget = nil
		end

		local widget_definition = self._crosshair_widget_definitions[crosshair_type]

		if widget_definition then
			self._widget = self:_create_widget(crosshair_type, widget_definition)

			local template = self._crosshair_templates[crosshair_type]
			local on_enter = template.on_enter

			if on_enter then
				on_enter(self._widget, template)
			end
		end

		self._crosshair_type = crosshair_type
	end
end

HudElementCrosshair._draw_widgets = function (self, dt, t, input_service, ui_renderer, render_settings)
	local pivot_position = self:scenegraph_world_position("pivot", ui_renderer.scale)
	local x, y = Crosshair.position(dt, t, self._parent, ui_renderer, self._crosshair_position_x, self._crosshair_position_y, pivot_position)

	self._crosshair_position_x = x
	self._crosshair_position_y = y

	HudElementCrosshair.super._draw_widgets(self, dt, t, input_service, ui_renderer, render_settings)

	local widget = self._widget

	if widget then
		local widget_offset = widget.offset

		widget_offset[1] = x
		widget_offset[2] = y

		UIWidget.draw(widget, ui_renderer)
	end
end

return HudElementCrosshair
