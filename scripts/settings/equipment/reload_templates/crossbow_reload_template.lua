-- chunkname: @scripts/settings/equipment/reload_templates/crossbow_reload_template.lua

local reload_template = {
	name = "crossbow",
	states = {
		"eject_mag",
		"fit_new_mag",
		"cock_weapon",
	},
	eject_mag = {
		show_magazine_ammo_time = 0.93,
		time = 3.3,
		anim_1p = function (condition_func_params)
			local Ammo = require("scripts/utilities/ammo")
			local inventory_slot_component = condition_func_params.inventory_slot_component

			if Ammo.current_ammo_in_clips(inventory_slot_component) > 0 then
				return "reload_partial"
			else
				return "reload_start"
			end
		end,
		state_transitions = {
			cock_weapon = 2,
			eject_mag = 2.8,
			fit_new_mag = 0.46,
		},
		functionality = {
			refill_ammunition = 2.8,
			remove_ammunition = 0.46,
		},
	},
	fit_new_mag = {
		show_magazine_ammo_time = 0.23,
		time = 2.5,
		anim_1p = function (condition_func_params)
			local inventory_slot_component = condition_func_params.inventory_slot_component

			if inventory_slot_component.ammunition_at_reload_start > 0 then
				return "reload_middle"
			else
				return "reload_middle"
			end
		end,
		state_transitions = {
			cock_weapon = 1.2,
			eject_mag = 2,
		},
		functionality = {
			refill_ammunition = 2,
		},
	},
	cock_weapon = {
		show_magazine_ammo_time = 0,
		time = 1.3,
		anim_1p = function (condition_func_params)
			local inventory_slot_component = condition_func_params.inventory_slot_component

			if inventory_slot_component.ammunition_at_reload_start > 0 then
				return "reload_end_long"
			else
				return "reload_end_long"
			end
		end,
		state_transitions = {
			eject_mag = 0.6,
		},
		functionality = {
			refill_ammunition = 0.6,
		},
	},
}

return reload_template
