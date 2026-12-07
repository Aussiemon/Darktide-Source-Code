-- chunkname: @scripts/settings/equipment/reload_templates/flamer_pistol_reload_template.lua

local reload_template = {
	name = "flamer_pistol",
	states = {
		"remove_canister",
		"replace_canister",
	},
	remove_canister = {
		anim_1p = "reload_start",
		time = 2.4,
		state_transitions = {
			remove_canister = 1.5,
			replace_canister = 0.5,
		},
		functionality = {
			refill_ammunition = 1.5,
			remove_ammunition = 0.5,
		},
	},
	replace_canister = {
		anim_1p = "reload_middle",
		time = 2,
		state_transitions = {
			remove_canister = 1.25,
		},
		functionality = {
			refill_ammunition = 1.25,
		},
	},
}

return reload_template
