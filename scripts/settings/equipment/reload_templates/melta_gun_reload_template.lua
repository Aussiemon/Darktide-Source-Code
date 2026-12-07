-- chunkname: @scripts/settings/equipment/reload_templates/melta_gun_reload_template.lua

local reload_template = {
	name = "melta_gun",
	states = {
		"remove_canister",
		"replace_canister",
	},
	remove_canister = {
		anim_1p = "reload_start",
		time = 6.75,
		state_transitions = {
			remove_canister = 4.75,
			replace_canister = 1.7,
		},
		functionality = {
			refill_ammunition = 4.75,
			remove_ammunition = 1.7,
		},
	},
	replace_canister = {
		anim_1p = "reload_middle",
		time = 4.2,
		state_transitions = {
			remove_canister = 2.2,
		},
		functionality = {
			refill_ammunition = 2.2,
		},
	},
}

return reload_template
