-- chunkname: @scripts/ui/hud/elements/player_ability/hud_ability_resource_bar_state_handler.lua

local PlayerCharacterConstants = require("scripts/settings/player_character/player_character_constants")
local PlayerUnitVisualLoadout = require("scripts/extension_systems/visual_loadout/utilities/player_unit_visual_loadout")
local WeaponTemplate = require("scripts/utilities/weapon/weapon_template")
local AbilityResourceBarStateHandler = class("AbilityResourceBarStateHandler")

AbilityResourceBarStateHandler.MAX_NOTCHES = 11

local EPSILON = 0.00392156862745098
local ABILITY_TYPE_BY_SLOT = PlayerCharacterConstants.ability_slot_configuration
local FIXED_RESOURCE_NOTCH_INTERVAL = 25
local TARGET_ABILITY_TYPES = {
	"combat_ability",
	"grenade_ability",
}
local IS_VALID_ABILITY_TYPE = table.set(TARGET_ABILITY_TYPES)

local function _fixed_notches_enabled()
	local save_manager = Managers.save
	local account_data = save_manager and save_manager:account_data()
	local interface_settings = account_data and account_data.interface_settings
	local threshold_notches_enabled = interface_settings and interface_settings.dauntless_ability_resource_threshold_notches_enabled

	return not threshold_notches_enabled
end

local function _append_unique_notch(notch_percentages, cost_percentage)
	if not cost_percentage or cost_percentage >= 1 - EPSILON then
		return
	end

	for i = 1, #notch_percentages do
		if math.abs(notch_percentages[i] - cost_percentage) <= EPSILON then
			return
		end
	end

	notch_percentages[#notch_percentages + 1] = cost_percentage
end

local function _chain_action_consumes_ability_resource(actions, chain_action)
	local chain_action_settings = actions[chain_action.action_name]

	return chain_action_settings and chain_action_settings.consume_ability_usage_cost or false
end

local function _current_action_can_chain_into_resource_costing_action(weapon_action_component)
	local weapon_template = WeaponTemplate.current_weapon_template(weapon_action_component)
	local actions = weapon_template and weapon_template.actions
	local action_settings = actions and actions[weapon_action_component.current_action_name]
	local allowed_chain_actions = action_settings and action_settings.allowed_chain_actions

	if not allowed_chain_actions then
		return false
	end

	for _, chain_action in pairs(allowed_chain_actions) do
		if chain_action.action_name then
			if _chain_action_consumes_ability_resource(actions, chain_action) then
				return true
			end
		else
			for i = 1, #chain_action do
				if _chain_action_consumes_ability_resource(actions, chain_action[i]) then
					return true
				end
			end
		end
	end

	return false
end

AbilityResourceBarStateHandler.init = function (self, target_ability_resource_pool, max_notches, fill_lerp_speed, spent_drain_speed)
	self._target_ability_resource_pool = target_ability_resource_pool
	self._max_notches = max_notches
	self._fill_lerp_speed = fill_lerp_speed
	self._spent_drain_speed = spent_drain_speed
	self._displayed_ability_resource_percentage = 0
	self._target_displayed_ability_resource_percentage = 0
	self._displayed_spent_ability_resource_percentage = 0
	self._resource_spent_this_frame = false
	self._remaining_ability_resource = 0
	self._current_ability_resource_percentage = 0
	self._spent_ability_resource_percentage = 0
	self._ability_resource_depleted = false
	self._can_use_cheapest_ability = false
	self._active_resource_cost_preview_ability_type = nil
	self._resource_cost_preview_action_start_t = 0
	self._was_previewing_ability_cost = false
	self._restoring_previewed_ability_cost = false
	self._resource_cost_percentage_by_ability_type = {}
	self._cheapest_resource_cost_percentage = 1
	self._notch_percentages = {}
	self._notch_source_values = {}
	self._notches_changed = false

	local save_manager = Managers.save

	if save_manager then
		local save_data = save_manager:account_data()
		local interface_settings = save_data.interface_settings

		self._should_dim_bar_while_unusable = interface_settings.dauntless_ability_resource_insufficient_dimming_enabled or true
	end

	Managers.event:register(self, "event_dauntless_ability_resource_insufficient_dimming_changed", "_cb_event_dauntless_ability_resource_insufficient_dimming_changed")
end

AbilityResourceBarStateHandler.destroy = function (self, ui_renderer)
	Managers.event:unregister(self, "event_dauntless_ability_resource_insufficient_dimming_changed")
end

AbilityResourceBarStateHandler._cb_event_dauntless_ability_resource_insufficient_dimming_changed = function (self, value)
	self._should_dim_bar_while_unusable = value
end

AbilityResourceBarStateHandler.ability_resource_percentage_to_display = function (self)
	return self._displayed_ability_resource_percentage
end

AbilityResourceBarStateHandler.target_displayed_ability_resource_percentage = function (self)
	return self._target_displayed_ability_resource_percentage
end

AbilityResourceBarStateHandler.spent_ability_resource_percentage_to_display = function (self)
	return self._displayed_spent_ability_resource_percentage
end

AbilityResourceBarStateHandler.remaining_ability_resource = function (self)
	return self._remaining_ability_resource
end

AbilityResourceBarStateHandler.ability_resource_depleted = function (self)
	return self._ability_resource_depleted
end

AbilityResourceBarStateHandler.is_previewing_weapon_special_cost = function (self)
	return self._is_previewing_weapon_special_cost
end

AbilityResourceBarStateHandler.can_use_cheapest_ability = function (self)
	return self._can_use_cheapest_ability
end

AbilityResourceBarStateHandler.should_dim_bar_while_unusable = function (self)
	return self._should_dim_bar_while_unusable
end

AbilityResourceBarStateHandler.resource_spent_this_frame = function (self)
	return self._resource_spent_this_frame
end

AbilityResourceBarStateHandler.notch_percentages = function (self)
	return self._notch_percentages
end

AbilityResourceBarStateHandler.notches_changed = function (self)
	return self._notches_changed
end

AbilityResourceBarStateHandler.update = function (self, dt, player_extensions)
	local ability_extension = player_extensions and player_extensions.ability

	if not ability_extension then
		return false
	end

	local target_ability_resource_pool = self._target_ability_resource_pool
	local max_resource = ability_extension:max_ability_resource(target_ability_resource_pool)

	self:_update_cost_percentages(ability_extension, max_resource)

	local current_ability_resource_percentage = math.clamp01(ability_extension:remaining_ability_resource_percentage(target_ability_resource_pool))
	local previous_ability_resource_percentage = self._current_ability_resource_percentage
	local resource_was_spent = previous_ability_resource_percentage - current_ability_resource_percentage > EPSILON

	self._remaining_ability_resource = ability_extension:remaining_ability_resource(target_ability_resource_pool)
	self._ability_resource_depleted = current_ability_resource_percentage <= EPSILON and previous_ability_resource_percentage > EPSILON

	local bar_ability_resource_percentage, target_ability_resource_percentage, is_previewing_ability_cost = self:_update_current_ability_resource_percentage(dt, player_extensions, ability_extension, max_resource, current_ability_resource_percentage, resource_was_spent)

	self:_update_spent_resource(dt, previous_ability_resource_percentage, current_ability_resource_percentage, bar_ability_resource_percentage, is_previewing_ability_cost)

	self._current_ability_resource_percentage = current_ability_resource_percentage
	self._displayed_ability_resource_percentage = bar_ability_resource_percentage
	self._target_displayed_ability_resource_percentage = target_ability_resource_percentage
	self._resource_spent_this_frame = resource_was_spent

	local cheapest_cost_percentage = self._cheapest_resource_cost_percentage

	self._can_use_cheapest_ability = cheapest_cost_percentage and cheapest_cost_percentage <= current_ability_resource_percentage + EPSILON or false

	self:_update_notches(max_resource)

	return true
end

AbilityResourceBarStateHandler._ability_resource_cost_percentage = function (self, ability_extension, ability_type, max_resource)
	local ability = ability_extension:ability_is_equipped(ability_type)

	if not ability then
		return nil
	end

	local target_resource_pool = ability_extension:get_target_ability_resource_pool(ability_type)
	local uses_ability_resource = target_resource_pool == self._target_ability_resource_pool and ability.usage_cost_type == "resource"

	if not uses_ability_resource or max_resource <= 0 then
		return nil
	end

	local resource_cost = ability_extension:get_ability_resource_cost_per_use(ability_type)

	if resource_cost <= 0 then
		return nil
	end

	return math.clamp01(resource_cost / max_resource)
end

AbilityResourceBarStateHandler._update_cost_percentages = function (self, ability_extension, max_resource)
	local cost_percentage_by_ability_type = self._resource_cost_percentage_by_ability_type
	local cheapest_cost_percentage

	for i = 1, #TARGET_ABILITY_TYPES do
		local ability_type = TARGET_ABILITY_TYPES[i]
		local cost_percentage_or_nil = self:_ability_resource_cost_percentage(ability_extension, ability_type, max_resource)

		cost_percentage_by_ability_type[ability_type] = cost_percentage_or_nil

		if cost_percentage_or_nil and (not cheapest_cost_percentage or cost_percentage_or_nil < cheapest_cost_percentage) then
			cheapest_cost_percentage = cost_percentage_or_nil
		end
	end

	self._cheapest_resource_cost_percentage = cheapest_cost_percentage
end

AbilityResourceBarStateHandler._wielded_weapon_slot_resource_cost_percentage = function (self, player_extensions, ability_extension, max_resource)
	local unit_data_extension = player_extensions.unit_data
	local visual_loadout_extension = player_extensions.visual_loadout

	if not unit_data_extension or not visual_loadout_extension then
		return 0, nil
	end

	local inventory_component = unit_data_extension:read_component("inventory")
	local wielded_weapon_template = PlayerUnitVisualLoadout.wielded_weapon_template(visual_loadout_extension, inventory_component)
	local weapon_special_tweak_data = wielded_weapon_template and wielded_weapon_template.weapon_special_tweak_data or nil

	if not weapon_special_tweak_data then
		return 0, nil
	end

	local special_ability_resource_cost = weapon_special_tweak_data.special_ability_resource_cost

	if special_ability_resource_cost then
		local target_ability_type = "combat_ability"
		local max_ability_resource = ability_extension:max_ability_resource(target_ability_type)
		local has_enough_ability_resource, target_resource_consumption = ability_extension:has_enough_ability_resource("combat_ability", special_ability_resource_cost)

		if max_ability_resource > 0 and has_enough_ability_resource then
			return math.clamp01(target_resource_consumption / max_ability_resource), target_ability_type
		end
	end

	return 0, nil
end

AbilityResourceBarStateHandler._wielded_ability_slot_resource_cost_percentage = function (self, player_extensions, ability_extension, max_resource)
	local unit_data_extension = player_extensions.unit_data

	if not unit_data_extension then
		return nil, nil
	end

	local inventory_component = unit_data_extension:read_component("inventory")
	local ability_type = ABILITY_TYPE_BY_SLOT[inventory_component.wielded_slot]

	if not ability_type then
		return nil, nil
	end

	local cost_percentage

	if IS_VALID_ABILITY_TYPE[ability_type] then
		cost_percentage = self._resource_cost_percentage_by_ability_type[ability_type]
	end

	return cost_percentage, cost_percentage and ability_type
end

AbilityResourceBarStateHandler._should_lift_resource_cost_preview_block = function (self, wielded_slot_ability_type, weapon_action_component, current_action_start_t)
	local active_cost_preview_ability_type = self._active_resource_cost_preview_ability_type

	if active_cost_preview_ability_type ~= wielded_slot_ability_type then
		return true
	end

	if weapon_action_component and current_action_start_t ~= self._resource_cost_preview_action_start_t then
		return _current_action_can_chain_into_resource_costing_action(weapon_action_component)
	end

	return false
end

AbilityResourceBarStateHandler._update_ability_cost_preview_target = function (self, player_extensions, wielded_slot_ability_type, resource_was_spent)
	local unit_data_extension = player_extensions.unit_data
	local weapon_action_component = unit_data_extension and unit_data_extension:read_component("weapon_action")
	local current_action_start_t = weapon_action_component and weapon_action_component.start_t
	local active_cost_preview_ability_type = self._active_resource_cost_preview_ability_type

	if active_cost_preview_ability_type then
		local should_lift_preview_block = self:_should_lift_resource_cost_preview_block(wielded_slot_ability_type, weapon_action_component, current_action_start_t)

		if should_lift_preview_block then
			active_cost_preview_ability_type = nil
		end
	end

	if resource_was_spent and wielded_slot_ability_type then
		active_cost_preview_ability_type = wielded_slot_ability_type
		self._resource_cost_preview_action_start_t = current_action_start_t
	end

	self._active_resource_cost_preview_ability_type = active_cost_preview_ability_type

	return active_cost_preview_ability_type
end

AbilityResourceBarStateHandler._update_current_ability_resource_percentage = function (self, dt, player_extensions, ability_extension, max_resource, current_ability_resource_percentage, resource_was_spent)
	local target_ability_resource_cost_percentage, wielded_slot_ability_type = self:_wielded_ability_slot_resource_cost_percentage(player_extensions, ability_extension, max_resource)
	local active_cost_preview_ability_type = self:_update_ability_cost_preview_target(player_extensions, wielded_slot_ability_type, resource_was_spent)
	local is_previewing_ability_cost = wielded_slot_ability_type and wielded_slot_ability_type ~= active_cost_preview_ability_type and target_ability_resource_cost_percentage or false

	self._is_previewing_weapon_special_cost = false

	local target_ability_resource_percentage = current_ability_resource_percentage

	if is_previewing_ability_cost then
		target_ability_resource_percentage = math.max(current_ability_resource_percentage - target_ability_resource_cost_percentage, 0)
	end

	local restoring_previewed_ability_cost = self._restoring_previewed_ability_cost

	if is_previewing_ability_cost then
		restoring_previewed_ability_cost = false
	elseif self._was_previewing_ability_cost then
		restoring_previewed_ability_cost = true
	end

	local bar_ability_resource_percentage = target_ability_resource_percentage
	local should_lerp_resource = is_previewing_ability_cost or restoring_previewed_ability_cost or target_ability_resource_percentage < self._displayed_ability_resource_percentage - EPSILON

	if should_lerp_resource then
		bar_ability_resource_percentage = math.lerp(self._displayed_ability_resource_percentage, target_ability_resource_percentage, math.min(dt * self._fill_lerp_speed, 1))
	end

	bar_ability_resource_percentage = math.clamp01(bar_ability_resource_percentage)

	local restore_finished = restoring_previewed_ability_cost and math.abs(target_ability_resource_percentage - bar_ability_resource_percentage) <= EPSILON

	if restore_finished then
		bar_ability_resource_percentage = target_ability_resource_percentage
		restoring_previewed_ability_cost = false
	end

	self._restoring_previewed_ability_cost = restoring_previewed_ability_cost
	self._was_previewing_ability_cost = is_previewing_ability_cost

	return bar_ability_resource_percentage, target_ability_resource_percentage, is_previewing_ability_cost
end

AbilityResourceBarStateHandler._update_spent_resource = function (self, dt, previous_ability_resource_percentage, current_ability_resource_percentage, bar_ability_resource_percentage, is_previewing_ability_cost)
	local spent_ability_resource_percentage = self._spent_ability_resource_percentage
	local resource_spent = previous_ability_resource_percentage - current_ability_resource_percentage

	if resource_spent > EPSILON then
		spent_ability_resource_percentage = math.max(spent_ability_resource_percentage, self._displayed_ability_resource_percentage, previous_ability_resource_percentage)
	end

	spent_ability_resource_percentage = math.max(spent_ability_resource_percentage - dt * self._spent_drain_speed, bar_ability_resource_percentage)
	self._spent_ability_resource_percentage = spent_ability_resource_percentage
	self._displayed_spent_ability_resource_percentage = is_previewing_ability_cost and math.max(spent_ability_resource_percentage, current_ability_resource_percentage) or spent_ability_resource_percentage
end

AbilityResourceBarStateHandler._update_notches = function (self, max_resource)
	local fixed_notches_enabled = _fixed_notches_enabled()
	local cost_percentage_by_ability_type = self._resource_cost_percentage_by_ability_type
	local source_values = self._notch_source_values
	local sources_changed = source_values.max_resource ~= max_resource or source_values.fixed_notches_enabled ~= fixed_notches_enabled

	for i = 1, #TARGET_ABILITY_TYPES do
		local ability_type = TARGET_ABILITY_TYPES[i]
		local cost_percentage = cost_percentage_by_ability_type[ability_type]

		if source_values[ability_type] ~= cost_percentage then
			sources_changed = true
			source_values[ability_type] = cost_percentage
		end
	end

	self._notches_changed = sources_changed

	if not sources_changed then
		return
	end

	source_values.max_resource = max_resource
	source_values.fixed_notches_enabled = fixed_notches_enabled

	local max_notches = self._max_notches
	local notch_percentages = self._notch_percentages

	for i = 1, max_notches do
		notch_percentages[i] = nil
	end

	if fixed_notches_enabled then
		local resource_threshold = FIXED_RESOURCE_NOTCH_INTERVAL

		while resource_threshold < max_resource - EPSILON and max_notches > #notch_percentages do
			_append_unique_notch(notch_percentages, resource_threshold / max_resource)

			resource_threshold = resource_threshold + FIXED_RESOURCE_NOTCH_INTERVAL
		end
	else
		for i = 1, #TARGET_ABILITY_TYPES do
			_append_unique_notch(notch_percentages, cost_percentage_by_ability_type[TARGET_ABILITY_TYPES[i]])
		end
	end

	table.sort(notch_percentages)
end

return AbilityResourceBarStateHandler
