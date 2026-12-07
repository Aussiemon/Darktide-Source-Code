-- chunkname: @scripts/settings/player_character/player_body/player_mannequin_items_new.lua

local player_mannequin_items = {
	adamant = require("scripts/settings/player_character/player_body/player_mannequin_items_human"),
	broker = require("scripts/settings/player_character/player_body/player_mannequin_items_human"),
	cryptic = require("scripts/settings/player_character/player_body/player_mannequin_items_cryptic"),
	dauntless = require("scripts/settings/player_character/player_body/player_mannequin_items_dauntless"),
	ogryn = require("scripts/settings/player_character/player_body/player_mannequin_items_ogryn"),
	psyker = require("scripts/settings/player_character/player_body/player_mannequin_items_human"),
	veteran = require("scripts/settings/player_character/player_body/player_mannequin_items_human"),
	zealot = require("scripts/settings/player_character/player_body/player_mannequin_items_human"),
}

return settings("PlayerMannequinItems", player_mannequin_items)
