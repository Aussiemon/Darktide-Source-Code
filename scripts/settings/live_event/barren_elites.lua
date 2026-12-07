-- chunkname: @scripts/settings/live_event/barren_elites.lua

local settings = {
	description = "loc_live_event_barren_elites_description",
	event_context = "loc_live_event_barren_elites_event_context",
	id = "barren_elites",
	lore = "loc_live_event_barren_elites_description_lore",
	name = "loc_live_event_barren_elites_name",
	objectives = {
		{
			condition = "loc_live_event_barren_elites_objective",
			stat = "live_event_barren_elites_mission_won",
		},
	},
	item_rewards = {
		"content/items/2d/insignias/insignia_event_barren_elites",
	},
}

return settings
