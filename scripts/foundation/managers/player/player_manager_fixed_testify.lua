-- chunkname: @scripts/foundation/managers/player/player_manager_fixed_testify.lua

local Ammo = require("scripts/utilities/ammo")
local WeaponTemplate = require("scripts/utilities/weapon/weapon_template")
local RESET_WEAPON_MODIFIERS = {
	traits = {},
}
local NO_WEAPON_MODIFIERS = {}

local function _weapon_modifier_from_template(weapon_modifiers_or_nil, value)
	local weapon_modifiers = weapon_modifiers_or_nil or NO_WEAPON_MODIFIERS
	local new_list = {}

	for modifier_name, _ in pairs(weapon_modifiers) do
		local new_entry = {
			name = modifier_name,
		}

		if value then
			new_entry.value = value
		end

		table.insert(new_list, new_entry)
	end

	return new_list
end

local function _weapon_trait_from_template(weapon_modifiers_or_nil, value)
	local weapon_modifiers = weapon_modifiers_or_nil or NO_WEAPON_MODIFIERS
	local new_list = {}

	for _, modifier_name in pairs(weapon_modifiers) do
		local new_entry = {
			rarity = 1,
			name = modifier_name,
		}

		table.insert(new_list, new_entry)
	end

	return new_list
end

local function _apply_all_weapon_modifiers(local_player, weapon_template)
	local new_modifiers = {}

	new_modifiers.base_stats = _weapon_modifier_from_template(weapon_template.base_stats, 0.5)
	new_modifiers.perks = _weapon_modifier_from_template(weapon_template.perks)
	new_modifiers.traits = _weapon_trait_from_template(weapon_template.traits)
	new_modifiers.overclocks = _weapon_modifier_from_template(weapon_template.overclocks)

	local weapon_system = Managers.state.extension:system("weapon_system")

	weapon_system:debug_set_weapon_overrides(local_player, new_modifiers)
end

local wait_for_action_completed_last_stuck
local PlayerManagerFixedTestify = {
	apply_weapon_progression_to_current_weapon_template = function (_, _, data)
		local player = data.player
		local player_unit = player.player_unit
		local unit_data_extension = ScriptUnit.extension(player_unit, "unit_data_system")
		local weapon_action_component = unit_data_extension:read_component("weapon_action")
		local weapon_template = WeaponTemplate.current_weapon_template(weapon_action_component)

		_apply_all_weapon_modifiers(player, weapon_template)
	end,
	remove_weapon_progression_from_current_weapon_template = function (_, _, data)
		local player = data.player
		local weapon_system = Managers.state.extension:system("weapon_system")

		weapon_system:debug_set_weapon_overrides(player, RESET_WEAPON_MODIFIERS)
	end,
	reset_grenade_charges = function (_, _, data)
		local player = data.player
		local player_unit = player.player_unit
		local unit_data_extension = ScriptUnit.extension(player_unit, "unit_data_system")
		local components = unit_data_extension._components
		local grenade_ability = components.grenade_ability

		for i = 1, #grenade_ability do
			grenade_ability[i].num_charges = 2
		end
	end,
	reset_magazine_ammo = function (_, _, data)
		local player = data.player
		local player_unit = player.player_unit
		local unit_data_extension = ScriptUnit.extension(player_unit, "unit_data_system")
		local components = unit_data_extension._components
		local slot_secondary = components.slot_secondary

		for i = 1, #slot_secondary do
			local max_ammo_clip = Ammo.max_ammo_in_clips(slot_secondary[i])

			if max_ammo_clip > 1 then
				Ammo.set_current_ammo_in_clips(slot_secondary[i], max_ammo_clip - 1)
			end
		end
	end,
	trigger_animation_event = function (_, _, player_unit, animation_event)
		local animation_extension = ScriptUnit.extension(player_unit, "animation_system")

		animation_extension:anim_event(animation_event)
	end,
	wait_for_action_completed = function (_, t, data, start_time, timeout)
		local player = data.player
		local player_unit = player.player_unit
		local unit_data_extension = ScriptUnit.extension(player_unit, "unit_data_system")
		local weapon_action_component = unit_data_extension:read_component("weapon_action")
		local queue = weapon_action_component.__data
		local stuck_actions = {}

		for i = 1, #queue do
			local action_name = queue[i].current_action_name

			if action_name ~= "none" then
				stuck_actions[#stuck_actions + 1] = action_name
			end
		end

		if #stuck_actions > 0 then
			local stuck_key = table.concat(stuck_actions, ",")

			if start_time and timeout and timeout < Application.time_since_launch() - start_time then
				wait_for_action_completed_last_stuck = nil

				return stuck_key
			end

			if stuck_key ~= wait_for_action_completed_last_stuck then
				wait_for_action_completed_last_stuck = stuck_key

				Log.info("Testify", "wait_for_action_completed waiting on: %s", stuck_key)
			end

			return Testify.RETRY
		end

		wait_for_action_completed_last_stuck = nil
	end,
	wield_slot = function (_, t, data)
		local player_unit = data.player.player_unit
		local slot = data.slot
		local inventory_component = ScriptUnit.extension(player_unit, "unit_data_system"):read_component("inventory")
		local wielded_slot = inventory_component.wielded_slot

		if wielded_slot ~= slot then
			local PlayerUnitVisualLoadout = require("scripts/extension_systems/visual_loadout/utilities/player_unit_visual_loadout")

			PlayerUnitVisualLoadout.wield_slot(slot, player_unit, t)
		end
	end,
}

return PlayerManagerFixedTestify
