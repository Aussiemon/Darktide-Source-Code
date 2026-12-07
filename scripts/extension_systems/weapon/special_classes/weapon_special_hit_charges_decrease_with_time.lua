-- chunkname: @scripts/extension_systems/weapon/special_classes/weapon_special_hit_charges_decrease_with_time.lua

local AttackSettings = require("scripts/settings/damage/attack_settings")
local WeaponSpecial = require("scripts/utilities/weapon_special")
local WeaponSpecialInterface = require("scripts/extension_systems/weapon/special_classes/weapon_special_interface")
local WeaponSpecialHitChargesDecreaseWithTime = class("WeaponSpecialHitChargesDecreaseWithTime")

WeaponSpecialHitChargesDecreaseWithTime.UPDATE_WHEN_UNWIELDED = true

local default_num_charges_to_add = 1
local melee_attack_strengths = AttackSettings.melee_attack_strength

WeaponSpecialHitChargesDecreaseWithTime.init = function (self, context, init_data)
	self._input_extension = context.input_extension
	self._weapon_extension = context.weapon_extension
	self._animation_extension = context.animation_extension
	self._inventory_slot_component = init_data.inventory_slot_component
	self._player_unit = context.player_unit
	self._buff_extension = ScriptUnit.extension(self._player_unit, "buff_system")
	self.weapon = init_data.weapon
	self._weapon_template = init_data.weapon_template

	local tweak_data = init_data.tweak_data

	self._tweak_data = tweak_data

	local burninating_template_name = self._weapon_template.burninating_template

	self._burninating_template = burninating_template_name and self.weapon.weapon_tweak_templates.burninating[burninating_template_name]

	local unit_data_extension = ScriptUnit.extension(self._player_unit, "unit_data_system")

	self._inventory_component = unit_data_extension:read_component("inventory")
	self._default_num_charges_to_add = tweak_data.default_num_charges_to_add or default_num_charges_to_add
	self._last_hits = {}
end

WeaponSpecialHitChargesDecreaseWithTime.on_wieldable_slot_equipped = function (self)
	self._inventory_slot_component.max_num_special_charges = self._tweak_data.max_charges or 0

	if not self._initial_wield and self._tweak_data.initial_charges then
		self._inventory_slot_component.num_special_charges = self._tweak_data.initial_charges or 0
		self._initial_wield = true
	end
end

WeaponSpecialHitChargesDecreaseWithTime.fixed_update = function (self, dt, t)
	local inventory_slot_component = self._inventory_slot_component
	local tweak_data = self._tweak_data
	local num_special_charges = inventory_slot_component.num_special_charges
	local special_charge_remove_at_t = inventory_slot_component.special_charge_remove_at_t
	local burninating_template = self._burninating_template
	local charge_remove_time = tweak_data.charge_remove_time
	local charge_remove_time_multiplier = burninating_template.charge_remove_time_multiplier or 1
	local charge_remove_time_effective = charge_remove_time * charge_remove_time_multiplier

	if charge_remove_time_effective and special_charge_remove_at_t <= t and num_special_charges > 0 then
		local num_charges_to_remove = tweak_data.num_charges_to_remove

		inventory_slot_component.num_special_charges = math.max(inventory_slot_component.num_special_charges - num_charges_to_remove, 0)
		inventory_slot_component.special_charge_remove_at_t = t + charge_remove_time_effective
	end

	WeaponSpecial.update_active(t, self._tweak_data, inventory_slot_component, self._buff_extension, self._input_extension, self._weapon_extension, self._burninating_template)
end

WeaponSpecialHitChargesDecreaseWithTime.on_special_activation = function (self, t)
	local tweak_data = self._tweak_data
	local num_charges_to_consume_on_activation = tweak_data and tweak_data.num_charges_to_consume_on_activation or 0
	local inventory_slot_component = self._inventory_slot_component

	if num_charges_to_consume_on_activation > 0 then
		local num_special_charges = inventory_slot_component.num_special_charges

		inventory_slot_component.num_special_charges = math.max(num_special_charges - num_charges_to_consume_on_activation, 0)
	end
end

WeaponSpecialHitChargesDecreaseWithTime.on_special_deactivation = function (self, t)
	return
end

WeaponSpecialHitChargesDecreaseWithTime.on_sweep_action_start = function (self, t)
	return
end

WeaponSpecialHitChargesDecreaseWithTime.on_sweep_action_finish = function (self, t, aborted)
	return
end

WeaponSpecialHitChargesDecreaseWithTime.process_hit = function (self, t, weapon, action_settings, num_hit_enemies, target_is_alive, target_unit, damage, result, damage_efficiency, stagger_result, hit_position, attack_direction, abort_attack, optional_origin_slot, damage_profile, target_index)
	local wielded_slot = self._inventory_component.wielded_slot
	local is_wielded = wielded_slot == "slot_primary"

	if not is_wielded then
		return
	end

	if target_index > 1 then
		return
	end

	local tweak_data = self._tweak_data
	local inventory_slot_component = self._inventory_slot_component
	local burninating_template = self._burninating_template
	local max_charges = tweak_data.max_charges
	local hit_num_charges_to_add = tweak_data.hit_num_charges_to_add
	local hit_num_charges_to_add_multiplier = burninating_template.hit_num_charges_to_add_multiplier or 1
	local num_charges_to_add = math.max(1, math.floor(hit_num_charges_to_add * hit_num_charges_to_add_multiplier))
	local is_heavy = damage_profile.melee_attack_strength == melee_attack_strengths.heavy

	if is_heavy then
		num_charges_to_add = num_charges_to_add * 2
	end

	local is_weapon_special_active = inventory_slot_component.special_active
	local charge_remove_time = tweak_data.charge_remove_time
	local charge_remove_time_multiplier = burninating_template.charge_remove_time_multiplier or 1
	local charge_remove_time_effective = charge_remove_time * charge_remove_time_multiplier

	if target_is_alive and charge_remove_time_effective and not is_weapon_special_active then
		local new_charges = math.min(inventory_slot_component.num_special_charges + num_charges_to_add, max_charges)

		inventory_slot_component.num_special_charges = new_charges
		inventory_slot_component.special_charge_remove_at_t = t + charge_remove_time_effective
	end
end

WeaponSpecialHitChargesDecreaseWithTime.blocked_attack = function (self, attacking_unit, block_cost, block_broken, is_perfect_block)
	return
end

WeaponSpecialHitChargesDecreaseWithTime.on_exit_damage_window = function (self, t, num_hit_enemies, aborted)
	local tweak_data = self._tweak_data
	local num_charges_to_consume_on_sweep = tweak_data and tweak_data.num_charges_to_consume_on_sweep or 0
	local inventory_slot_component = self._inventory_slot_component
	local is_weapon_special_active = inventory_slot_component.special_active

	if num_charges_to_consume_on_sweep > 0 and is_weapon_special_active then
		local num_special_charges = inventory_slot_component.num_special_charges

		inventory_slot_component.num_special_charges = math.max(num_special_charges - num_charges_to_consume_on_sweep, 0)
	end
end

WeaponSpecialHitChargesDecreaseWithTime.on_weapon_shout_action_finish = function (self, t, aborted)
	return
end

implements(WeaponSpecialHitChargesDecreaseWithTime, WeaponSpecialInterface)

return WeaponSpecialHitChargesDecreaseWithTime
