-- chunkname: @scripts/extension_systems/visual_loadout/wieldable_slot_scripts/meltagun_ammo_count_effects.lua

local Action = require("scripts/utilities/action/action")
local Ammo = require("scripts/utilities/ammo")
local WieldableSlotScriptInterface = require("scripts/extension_systems/visual_loadout/wieldable_slot_scripts/wieldable_slot_script_interface")
local MeltagunAmmoCountEffects = class("MeltagunAmmoCountEffects", "AmmoCountEffects")

MeltagunAmmoCountEffects.init = function (self, context, slot, weapon_template, fx_sources, item, unit_1p, unit_3p)
	MeltagunAmmoCountEffects.super.init(self, context, slot, weapon_template, fx_sources, item, unit_1p, unit_3p)

	self._weapon_action_component = context.unit_data_extension:read_component("weapon_action")
	self._weapon_actions = weapon_template.actions
end

MeltagunAmmoCountEffects._source_parameter_value = function (self, dt, t)
	local inventory_slot_component = self._inventory_slot_component
	local current_clip_size = Ammo.current_ammo_in_clips(inventory_slot_component)
	local weapon_action_component = self._weapon_action_component
	local action_start_time = weapon_action_component.start_t
	local action_settings = Action.current_action_settings_from_component(weapon_action_component, self._weapon_actions)
	local action_kind = action_settings and action_settings.kind
	local is_shooting = action_kind == "shoot_beam"

	if self._clip_size ~= current_clip_size or is_shooting then
		local max_clip = Ammo.max_ammo_in_clips(inventory_slot_component)

		self._clip_size = current_clip_size

		local clip_size_to_use

		if is_shooting then
			local time_in_action = (t or 0) - action_start_time
			local lerp_t = time_in_action / action_settings.total_time
			local ammo_at_start_of_shooting = inventory_slot_component.ammunition_at_action_start
			local progressed_clip_size = math.round(math.lerp(ammo_at_start_of_shooting, current_clip_size, lerp_t))

			clip_size_to_use = progressed_clip_size
		else
			clip_size_to_use = current_clip_size
		end

		local ammo_percentage = max_clip > 0 and clip_size_to_use / max_clip * 100 or 0

		return ammo_percentage
	end

	return nil
end

implements(MeltagunAmmoCountEffects, WieldableSlotScriptInterface)

return MeltagunAmmoCountEffects
