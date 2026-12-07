-- chunkname: @scripts/settings/character/character_settings.lua

local Childhood = require("scripts/settings/character/childhood")
local Crimes = require("scripts/settings/character/crimes")
local FormativeEvent = require("scripts/settings/character/formative_event")
local GrowingUp = require("scripts/settings/character/growing_up")
local HomePlanets = require("scripts/settings/character/home_planets")
local Personalities = require("scripts/settings/character/personalities")
local backstory_field_to_options = {
	childhood = Childhood,
	crime = Crimes,
	formative_event = FormativeEvent,
	growing_up = GrowingUp,
	personality = Personalities,
	planet = HomePlanets,
}
local character_settings = {
	backstory_field_to_options = backstory_field_to_options,
}

return settings("CharacterSettings", character_settings)
