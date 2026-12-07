-- chunkname: @scripts/settings/character/growing_up.lua

local GROWING_UP_CRYPTIC = require("scripts/settings/character/growing_up_cryptic")
local GROWING_UP_DAUNTLESS = require("scripts/settings/character/growing_up_dauntless")
local growing_up_options = {
	{
		description = "loc_character_growing_up_01_description",
		display_name = "loc_character_growing_up_01_name",
		name = "Isolated",
		story_snippet = "loc_character_growing_up_01_description_snippet",
		visibility = {
			archetypes = {
				"psyker",
				"zealot",
			},
		},
	},
	{
		description = "loc_character_growing_up_02_description",
		display_name = "loc_character_growing_up_02_name",
		name = "Felt calling",
		story_snippet = "loc_character_growing_up_02_description_snippet",
		visibility = {
			archetypes = {
				"zealot",
			},
		},
	},
	{
		description = "loc_character_growing_up_03_description",
		display_name = "loc_character_growing_up_03_name",
		name = "Injured",
		story_snippet = "loc_character_growing_up_03_description_snippet",
		visibility = {
			archetypes = {
				"zealot",
			},
		},
	},
	{
		description = "loc_character_growing_up_04_description",
		display_name = "loc_character_growing_up_04_name",
		name = "Enlisted",
		story_snippet = "loc_character_growing_up_04_description_snippet",
		visibility = {
			archetypes = {
				"ogryn",
				"veteran",
			},
		},
	},
	{
		description = "loc_character_growing_up_05_description",
		display_name = "loc_character_growing_up_05_name",
		name = "Local Fighter",
		story_snippet = "loc_character_growing_up_05_description_snippet",
		visibility = {
			archetypes = {
				"ogryn",
			},
		},
	},
	{
		description = "loc_character_growing_up_06_description",
		display_name = "loc_character_growing_up_06_name",
		name = "Grew from toil",
		story_snippet = "loc_character_growing_up_06_description_snippet",
		visibility = {
			archetypes = {
				"ogryn",
				"psyker",
			},
		},
	},
	{
		description = "loc_character_growing_up_07_description",
		display_name = "loc_character_growing_up_07_name",
		name = "Unpaid debt",
		story_snippet = "loc_character_growing_up_07_description_snippet",
		visibility = {
			archetypes = {
				"veteran",
			},
		},
	},
	{
		description = "loc_character_growing_up_08_description",
		display_name = "loc_character_growing_up_08_name",
		name = "Crime Witness",
		story_snippet = "loc_character_growing_up_08_description_snippet",
		visibility = {
			archetypes = {
				"veteran",
			},
		},
	},
	{
		description = "loc_character_growing_up_09_description",
		display_name = "loc_character_growing_up_09_name",
		name = "Escaped to the wastes",
		story_snippet = "loc_character_growing_up_09_description_snippet",
		visibility = {
			archetypes = {
				"psyker",
			},
		},
	},
	{
		description = "loc_character_growing_up_10_description",
		display_name = "loc_character_growing_up_10_name",
		name = "Joined Mining Guild",
		story_snippet = "loc_character_growing_up_10_description_snippet",
		visibility = {
			archetypes = {
				"ogryn",
			},
		},
	},
	{
		description = "loc_character_growing_up_11_description",
		display_name = "loc_character_growing_up_11_name",
		name = "Hive ganger",
		story_snippet = "loc_character_growing_up_11_description_snippet",
		visibility = {
			archetypes = {
				"veteran",
			},
		},
	},
	{
		description = "loc_character_growing_up_12_description",
		display_name = "loc_character_growing_up_12_name",
		name = "Pilgrimage",
		story_snippet = "loc_character_growing_up_12_description_snippet",
		visibility = {
			archetypes = {
				"zealot",
			},
		},
	},
	{
		description = "loc_character_growing_up_13_description",
		display_name = "loc_character_growing_up_13_name",
		name = "Hive Guide",
		story_snippet = "loc_character_growing_up_13_description_snippet",
		visibility = {
			archetypes = {
				"veteran",
			},
		},
	},
	{
		description = "loc_character_growing_up_14_description",
		display_name = "loc_character_growing_up_14_name",
		name = "Found Discipline",
		story_snippet = "loc_character_growing_up_14_description_snippet",
		visibility = {
			archetypes = {
				"veteran",
			},
		},
	},
	{
		description = "loc_character_growing_up_15_description",
		display_name = "loc_character_growing_up_15_name",
		name = "Salvation",
		story_snippet = "loc_character_growing_up_15_description_snippet",
		visibility = {
			archetypes = {
				"zealot",
			},
		},
	},
	{
		description = "loc_character_growing_up_16_description",
		display_name = "loc_character_growing_up_16_name",
		name = "Grinding Toil",
		story_snippet = "loc_character_growing_up_16_description_snippet",
		visibility = {
			archetypes = {
				"ogryn",
				"psyker",
			},
		},
	},
	{
		description = "loc_character_growing_up_17_description",
		display_name = "loc_character_growing_up_17_name",
		name = "Strong arm",
		story_snippet = "loc_character_growing_up_17_description_snippet",
		visibility = {
			archetypes = {
				"ogryn",
			},
		},
	},
	{
		description = "loc_character_growing_up_18_description",
		display_name = "loc_character_growing_up_18_name",
		name = "Visions",
		story_snippet = "loc_character_growing_up_18_description_snippet",
		visibility = {
			archetypes = {
				"psyker",
			},
		},
	},
	{
		description = "loc_character_growing_up_19_description",
		display_name = "loc_character_growing_up_19_name",
		name = "Lesser Scribe",
		story_snippet = "loc_character_growing_up_19_description_snippet",
		visibility = {
			archetypes = {
				"zealot",
			},
		},
	},
	{
		description = "loc_character_growing_up_20_description",
		display_name = "loc_character_growing_up_20_name",
		name = "Conscripted",
		story_snippet = "loc_character_growing_up_20_description_snippet",
		visibility = {
			archetypes = {
				"veteran",
			},
		},
	},
	{
		description = "loc_character_growing_up_21_description",
		display_name = "loc_character_growing_up_21_name",
		name = "Outcast",
		story_snippet = "loc_character_growing_up_21_description_snippet",
		visibility = {
			archetypes = {
				"ogryn",
				"psyker",
			},
		},
	},
	{
		description = "loc_character_growing_up_22_description",
		display_name = "loc_character_growing_up_22_name",
		name = "Became self-reliant",
		story_snippet = "loc_character_growing_up_22_description_snippet",
		visibility = {
			archetypes = {
				"psyker",
				"zealot",
			},
		},
	},
	{
		description = "loc_character_key_event_01_description",
		display_name = "loc_character_key_event_01_name",
		name = "Adamant 1",
		story_snippet = "loc_character_key_event_01_description_snippet",
		visibility = {
			archetypes = {
				"adamant",
			},
		},
	},
	{
		description = "loc_character_key_event_02_description",
		display_name = "loc_character_key_event_02_name",
		name = "Adamant 2",
		story_snippet = "loc_character_key_event_02_description_snippet",
		visibility = {
			archetypes = {
				"adamant",
			},
		},
	},
	{
		description = "loc_character_key_event_03_description",
		display_name = "loc_character_key_event_03_name",
		name = "Adamant 3",
		story_snippet = "loc_character_key_event_03_description_snippet",
		visibility = {
			archetypes = {
				"adamant",
			},
		},
	},
	{
		description = "loc_character_key_event_04_description",
		display_name = "loc_character_key_event_04_name",
		name = "Adamant 4",
		story_snippet = "loc_character_key_event_04_description_snippet",
		visibility = {
			archetypes = {
				"adamant",
			},
		},
	},
	{
		description = "loc_character_key_event_05_description",
		display_name = "loc_character_key_event_05_name",
		name = "Adamant 5",
		story_snippet = "loc_character_key_event_05_description_snippet",
		visibility = {
			archetypes = {
				"adamant",
			},
		},
	},
	{
		description = "loc_character_key_event_06_description",
		display_name = "loc_character_key_event_06_name",
		name = "Adamant 6",
		story_snippet = "loc_character_key_event_06_description_snippet",
		visibility = {
			archetypes = {
				"adamant",
			},
		},
	},
	{
		description = "loc_character_key_event_07_description",
		display_name = "loc_character_key_event_07_name",
		name = "Adamant 7",
		story_snippet = "loc_character_key_event_07_description_snippet",
		visibility = {
			archetypes = {
				"adamant",
			},
		},
	},
	{
		description = "loc_character_growing_up_23_description",
		display_name = "loc_character_growing_up_23_name",
		name = "Broker 1",
		story_snippet = "loc_character_growing_up_23_description_snippet",
		visibility = {
			archetypes = {
				"broker",
			},
		},
	},
	{
		description = "loc_character_growing_up_24_description",
		display_name = "loc_character_growing_up_24_name",
		name = "Broker 2",
		story_snippet = "loc_character_growing_up_24_description_snippet",
		visibility = {
			archetypes = {
				"broker",
			},
		},
	},
	{
		description = "loc_character_growing_up_25_description",
		display_name = "loc_character_growing_up_25_name",
		name = "Broker 3",
		story_snippet = "loc_character_growing_up_25_description_snippet",
		visibility = {
			archetypes = {
				"broker",
			},
		},
	},
	{
		description = "loc_character_growing_up_26_description",
		display_name = "loc_character_growing_up_26_name",
		name = "Broker 4",
		story_snippet = "loc_character_growing_up_26_description_snippet",
		visibility = {
			archetypes = {
				"broker",
			},
		},
	},
	{
		description = "loc_character_growing_up_27_description",
		display_name = "loc_character_growing_up_27_name",
		name = "Broker 5",
		story_snippet = "loc_character_growing_up_27_description_snippet",
		visibility = {
			archetypes = {
				"broker",
			},
		},
	},
	{
		description = "loc_character_growing_up_28_description",
		display_name = "loc_character_growing_up_28_name",
		name = "Broker 6",
		story_snippet = "loc_character_growing_up_28_description_snippet",
		visibility = {
			archetypes = {
				"broker",
			},
		},
	},
	{
		description = "loc_character_growing_up_29_description",
		display_name = "loc_character_growing_up_29_name",
		name = "Broker 7",
		story_snippet = "loc_character_growing_up_29_description_snippet",
		visibility = {
			archetypes = {
				"broker",
			},
		},
	},
}

table.append(growing_up_options, GROWING_UP_CRYPTIC)
table.append(growing_up_options, GROWING_UP_DAUNTLESS)

local growing_up = {}

for ii = 1, #growing_up_options do
	local growing_up_option = growing_up_options[ii]
	local id = string.format("option_%d", ii)

	growing_up_option.id = id
	growing_up[id] = growing_up_option
end

return settings("GrowingUp", growing_up)
