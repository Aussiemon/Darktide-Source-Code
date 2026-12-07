-- chunkname: @scripts/settings/live_event/saints_grudge.lua

local saints_grudge = {
	condition = "loc_saints_grudge_condition",
	description = "loc_saints_grudge_description",
	event_context = "loc_saints_grudge_event_context",
	id = "saints_grudge",
	lore = "loc_saints_grudge_description_lore",
	name = "loc_saints_grudge_name",
	stat = "saints_grudge_shrine_challenges_completed",
	item_rewards = {
		"content/items/2d/portrait_frames/event_saints_grudge",
	},
	global_stats = {
		category = "lw-mb",
	},
	objective = {
		widgets = {
			{
				template = "live_event_global_reward_counter",
				context = {
					hide_when_all_claimed = true,
					mission_circumstance_family = "saints_grudge",
					stat_category = "lw-mb",
					stat_name = "live_event_saints_grudge_shrine_challenges_completed",
					title = "loc_saints_grudge_condition_community",
					track_name = "saints_grudge_global-2026",
				},
			},
		},
	},
}

return saints_grudge
