-- chunkname: @scripts/settings/dialogue/rule_loading_conditions.lua

local DialogueSettings = require("scripts/settings/dialogue/dialogue_settings")
local RuleLoadingConditions = {}

local function _player_voices()
	local player_voices = {}
	local players = Managers.player:players()

	for _, player in pairs(players) do
		local profile = player:profile()
		local selected_voice = profile.selected_voice

		player_voices[#player_voices + 1] = selected_voice
	end

	return player_voices
end

local function _players_with_voice_profile(voice_profile)
	local voice_players = {}
	local players = Managers.player:players()

	for _, player in pairs(players) do
		local profile = player:profile()
		local selected_voice = profile.selected_voice

		if selected_voice == voice_profile then
			voice_players[#voice_players + 1] = player
		end
	end

	return voice_players
end

local function _player_voices_present(needed_player_voices)
	local existing_player_voices = _player_voices()

	for _, needed_voice in ipairs(needed_player_voices) do
		local voice_exists = false

		for _, existing_voice in ipairs(existing_player_voices) do
			if needed_voice == existing_voice then
				voice_exists = true

				break
			end
		end

		if not voice_exists then
			return false
		end
	end

	return true
end

local function _has_talent(talent, optional_voice_profile)
	local voice_players = optional_voice_profile and _players_with_voice_profile(optional_voice_profile) or Managers.player:players()

	for _, player in pairs(voice_players) do
		local profile = player:profile()
		local talents = profile.talents

		if talents[talent] then
			return true
		end
	end

	return false
end

local function _all_completed_journey_step(journey_step)
	local human_players = Managers.player:human_players()

	for _, player in pairs(human_players) do
		local profile = player:profile()
		local step_completed = profile.narrative and profile.narrative.campaigns and profile.narrative.campaigns[journey_step]

		if not step_completed then
			return false
		end
	end

	return true
end

local function _all_players_at_least_level(level_requirement)
	local human_players = Managers.player:human_players()

	for _, player in pairs(human_players) do
		local profile = player:profile()
		local player_level = profile.current_level

		if player_level < level_requirement then
			return false
		end
	end

	return true
end

local function _zone_is(zone_id)
	local mission = Managers.state.mission:mission()
	local current_zone_id = mission.zone_id

	return zone_id == current_zone_id
end

local function _archetype_present(archetype)
	local human_players = Managers.player:human_players()

	for _, player in pairs(human_players) do
		local player_archetype_name = player:archetype_name()

		if player_archetype_name == archetype then
			return true
		end
	end

	return false
end

local function _any_archetypes_present(archetypes)
	for _, archetype in ipairs(archetypes) do
		local present = _archetype_present(archetype)

		if present then
			return true
		end
	end

	return false
end

local function multiple_archetypes_present()
	local players = Managers.player:players()
	local same_archetype

	for _, player in pairs(players) do
		local player_archetype_name = player:archetype_name()

		if player_archetype_name ~= same_archetype then
			if same_archetype then
				return true
			else
				same_archetype = player_archetype_name
			end
		end
	end

	return false
end

local function _game_mode_is(game_mode_requirement)
	local game_mode_manager = Managers.state.game_mode
	local game_mode_name = game_mode_manager:game_mode_name()

	return game_mode_requirement == game_mode_name
end

local function _circumstance_is(circumstance_name_requirement)
	local circumstance_name = Managers.state.circumstance and Managers.state.circumstance:circumstance_name()

	return circumstance_name == circumstance_name_requirement
end

RuleLoadingConditions.conversations_core = {
	exclude_conditions = {
		all_max_level = function ()
			return _all_players_at_least_level(30)
		end,
		broker_present = function ()
			return _archetype_present("broker")
		end,
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	all_max_level = {
		"lore",
		"conversation_explicator",
		"conversation_pilot",
		"conversation_sergeant",
		"conversation_tech_priest",
		"conversation_zealot",
	},
	broker_present = {
		"lore_hive_cities_one",
	},
	expeditions = {
		"conversation_atoma_lore_rookie_one",
		"conversation_40k_lore_one",
		"conversation_atoma_lore_veteran_one",
		"lore_astra_militarum_four",
		"lore_hadron_three",
		"lore_daemons_three",
		"lore_hive_cities",
	},
}
RuleLoadingConditions.enemy_vo = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"captain_taunt",
	},
}
RuleLoadingConditions.adamant = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"found_health_station",
		"found_ammo",
	},
}
RuleLoadingConditions.broker = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"found_health_station",
		"found_ammo",
	},
}
RuleLoadingConditions.cryptic = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"found_health_station",
		"found_ammo",
	},
}
RuleLoadingConditions.dauntless = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"found_health_station",
		"found_ammo",
	},
}
RuleLoadingConditions.gameplay_vo = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"away_from_squad",
		"come_back_to_squad",
		"combat_pause_quirk_health_hog",
		"combat_pause_quirk_ammo_hog",
		"found_health_station",
		"look_at_healthstation",
		"found_ammo",
		"look_at_ammo",
		"look_at_grenade",
	},
}
RuleLoadingConditions.adamant_b = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"combat_pause_quirk_adamant_b_trait_09",
	},
}
RuleLoadingConditions.adamant_female_a = {
	exclude_conditions = {
		all_adamant_not_has_dog = function ()
			return _has_talent("adamant_disable_companion")
		end,
		not_has_dog = function ()
			return _has_talent("adamant_disable_companion", "adamant_female_a")
		end,
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	all_adamant_not_has_dog = {
		"adamant_to_adamant_bonding_conversation_13",
		"adamant_to_adamant_bonding_conversation_19",
		"adamant_to_adamant_bonding_conversation_39",
	},
	not_has_dog = {
		"adamant_female_a_ogryn_bonding_conversation_13",
		"adamant_female_a_psyker_bonding_conversation_32",
		"adamant_female_a_veteran_bonding_conversation_24",
		"adamant_female_a_zealot_bonding_conversation_06",
		"adamant_female_a_zealot_bonding_conversation_13",
		"adamant_female_a_zealot_bonding_conversation_28",
		"adamant_female_a_zealot_bonding_conversation_36",
		"adamant_female_a_zealot_bonding_conversation_48",
		"adamant_female_a_zealot_bonding_conversation_57",
		"broker_male_b_adamant_bonding_conversation_09",
	},
	expeditions = {
		"adamant_female_a_ogryn_bonding_conversation_28",
		"adamant_female_a_ogryn_bonding_conversation_29",
		"adamant_female_a_veteran_bonding_conversation_40",
		"adamant_female_a_zealot_bonding_conversation_10",
		"adamant_female_a_zealot_bonding_conversation_22",
		"adamant_female_a_zealot_bonding_conversation_26",
		"adamant_female_a_zealot_bonding_conversation_43",
		"adamant_female_a_zealot_bonding_conversation_58",
	},
	pre_habs = {
		"adamant_female_a_ogryn_bonding_conversation_04",
	},
}
RuleLoadingConditions.adamant_female_b = {
	exclude_conditions = {
		not_has_dog = function ()
			return _has_talent("adamant_disable_companion", "adamant_female_b")
		end,
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	not_has_dog = {
		"adamant_female_b_ogryn_bonding_conversation_10",
		"adamant_female_b_psyker_bonding_conversation_09",
		"adamant_female_b_psyker_bonding_conversation_19",
		"adamant_female_b_psyker_bonding_conversation_20",
		"adamant_female_b_psyker_bonding_conversation_30",
		"adamant_female_b_psyker_bonding_conversation_39",
		"adamant_female_b_psyker_bonding_conversation_57",
		"adamant_female_b_veteran_bonding_conversation_34",
		"adamant_female_b_zealot_bonding_conversation_30",
		"broker_female_a_adamant_bonding_conversation_20",
	},
	expeditions = {
		"adamant_to_adamant_bonding_conversation_53",
		"adamant_to_adamant_bonding_conversation_77",
		"adamant_female_b_ogryn_bonding_conversation_24",
		"adamant_female_b_psyker_bonding_conversation_23",
		"adamant_female_b_psyker_bonding_conversation_25",
		"adamant_female_b_psyker_bonding_conversation_37",
		"adamant_female_b_psyker_bonding_conversation_60",
		"adamant_female_b_veteran_bonding_conversation_58",
		"adamant_female_b_zealot_bonding_conversation_16",
		"adamant_female_b_zealot_bonding_conversation_47",
	},
}
RuleLoadingConditions.adamant_female_c = {
	exclude_conditions = {
		all_adamant_not_has_dog = function ()
			return _has_talent("adamant_disable_companion")
		end,
		not_has_dog = function ()
			return _has_talent("adamant_disable_companion", "adamant_female_c")
		end,
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	all_adamant_not_has_dog = {
		"adamant_to_adamant_bonding_conversation_114",
	},
	not_has_dog = {
		"adamant_female_c_ogryn_bonding_conversation_05",
		"adamant_female_c_psyker_bonding_conversation_25",
		"adamant_female_c_zealot_bonding_conversation_19",
		"adamant_female_c_zealot_bonding_conversation_38",
		"adamant_female_c_zealot_bonding_conversation_42",
		"adamant_female_c_zealot_bonding_conversation_45",
		"adamant_female_c_zealot_bonding_conversation_48",
		"adamant_female_c_zealot_bonding_conversation_55",
	},
	expeditions = {
		"adamant_to_adamant_bonding_conversation_102",
		"adamant_to_adamant_bonding_conversation_103",
		"adamant_to_adamant_bonding_conversation_115",
		"adamant_to_adamant_bonding_conversation_118",
		"adamant_female_c_ogryn_bonding_conversation_24",
		"adamant_female_c_psyker_bonding_conversation_22",
		"adamant_female_c_psyker_bonding_conversation_29",
		"adamant_female_c_psyker_bonding_conversation_52",
		"adamant_female_c_psyker_bonding_conversation_58",
		"adamant_female_c_veteran_bonding_conversation_30",
		"adamant_female_c_veteran_bonding_conversation_45",
		"adamant_female_c_veteran_bonding_conversation_53",
		"adamant_female_c_zealot_bonding_conversation_05",
		"adamant_female_c_zealot_bonding_conversation_25",
	},
}
RuleLoadingConditions.adamant_male_a = {
	exclude_conditions = {
		all_adamant_not_has_dog = function ()
			return _has_talent("adamant_disable_companion")
		end,
		not_has_dog = function ()
			return _has_talent("adamant_disable_companion", "adamant_male_a")
		end,
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	all_adamant_not_has_dog = {
		"adamant_to_adamant_bonding_conversation_02",
		"adamant_to_adamant_bonding_conversation_06",
		"adamant_to_adamant_bonding_conversation_08",
		"adamant_to_adamant_bonding_conversation_25",
		"adamant_to_adamant_bonding_conversation_33",
	},
	not_has_dog = {
		"adamant_male_a_ogryn_bonding_conversation_05",
		"adamant_male_a_ogryn_bonding_conversation_07",
		"adamant_male_a_ogryn_bonding_conversation_11",
		"adamant_male_a_ogryn_bonding_conversation_18",
		"adamant_male_a_ogryn_bonding_conversation_20",
		"adamant_male_a_ogryn_bonding_conversation_32",
		"adamant_male_a_psyker_bonding_conversation_01",
		"adamant_male_a_psyker_bonding_conversation_18",
		"adamant_male_a_psyker_bonding_conversation_24",
		"adamant_male_a_psyker_bonding_conversation_39",
		"adamant_male_a_psyker_bonding_conversation_40",
		"adamant_male_a_psyker_bonding_conversation_43",
		"adamant_male_a_psyker_bonding_conversation_57",
		"adamant_male_a_zealot_bonding_conversation_53",
	},
	expeditions = {
		"adamant_to_adamant_bonding_conversation_31",
		"adamant_male_a_psyker_bonding_conversation_23",
		"adamant_male_a_zealot_bonding_conversation_50",
	},
}
RuleLoadingConditions.adamant_male_b = {
	exclude_conditions = {
		not_has_dog = function ()
			return _has_talent("adamant_disable_companion", "adamant_male_b")
		end,
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	not_has_dog = {
		"adamant_male_b_ogryn_bonding_conversation_29",
		"adamant_male_b_psyker_bonding_conversation_27",
		"adamant_male_b_psyker_bonding_conversation_36",
		"adamant_male_b_psyker_bonding_conversation_58",
		"adamant_male_b_zealot_bonding_conversation_14",
		"adamant_male_b_zealot_bonding_conversation_40",
		"adamant_male_b_zealot_bonding_conversation_47",
		"broker_female_b_adamant_bonding_conversation_15",
	},
	expeditions = {
		"adamant_male_b_psyker_bonding_conversation_19",
		"adamant_male_b_veteran_bonding_conversation_09",
		"adamant_male_b_zealot_bonding_conversation_06",
		"adamant_male_b_zealot_bonding_conversation_07",
		"adamant_male_b_zealot_bonding_conversation_37",
		"adamant_male_b_zealot_bonding_conversation_38",
		"adamant_male_b_zealot_bonding_conversation_46",
	},
}
RuleLoadingConditions.adamant_male_c = {
	exclude_conditions = {
		not_has_dog = function ()
			return _has_talent("adamant_disable_companion", "adamant_male_c")
		end,
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	not_has_dog = {
		"adamant_male_c_psyker_bonding_conversation_13",
		"adamant_male_c_psyker_bonding_conversation_60",
		"adamant_male_c_veteran_bonding_conversation_15",
		"adamant_male_c_zealot_bonding_conversation_01",
		"adamant_male_c_zealot_bonding_conversation_22",
		"adamant_male_c_zealot_bonding_conversation_33",
		"adamant_male_c_zealot_bonding_conversation_58",
		"broker_male_b_adamant_bonding_conversation_29",
	},
	expeditions = {
		"adamant_to_adamant_bonding_conversation_107",
		"adamant_male_c_ogryn_bonding_conversation_13",
		"adamant_male_c_veteran_bonding_conversation_38",
	},
}
RuleLoadingConditions.broker_a = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"combat_pause_limited_broker_a_03",
		"combat_pause_quirk_broker_a_trait_07",
	},
}
RuleLoadingConditions.broker_b = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"combat_pause_limited_broker_b_01",
		"combat_pause_limited_broker_b_08",
		"combat_pause_quirk_broker_b_trait_10",
	},
}
RuleLoadingConditions.broker_c = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"combat_pause_quirk_broker_c_trait_05",
	},
}
RuleLoadingConditions.broker_female_a = {
	exclude_conditions = {
		throneside = function ()
			return _zone_is("throneside")
		end,
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	throneside = {
		"broker_female_a_psyker_bonding_conversation_32",
		"broker_bonding_conversation_29",
	},
	expeditions = {
		"broker_female_a_adamant_bonding_conversation_16",
		"broker_female_a_psyker_bonding_conversation_21",
		"broker_female_a_psyker_bonding_conversation_23",
		"broker_female_a_psyker_bonding_conversation_32",
		"broker_female_a_psyker_bonding_conversation_34",
		"broker_female_a_psyker_bonding_conversation_36",
		"broker_female_a_veteran_bonding_conversation_22",
		"broker_female_a_veteran_bonding_conversation_33",
		"broker_female_a_zealot_bonding_conversation_04",
		"broker_female_a_zealot_bonding_conversation_23",
		"broker_female_a_zealot_bonding_conversation_35",
	},
}
RuleLoadingConditions.broker_female_b = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"broker_female_b_adamant_bonding_conversation_02",
		"broker_female_b_adamant_bonding_conversation_06",
		"broker_female_b_adamant_bonding_conversation_17",
		"broker_female_b_psyker_bonding_conversation_23",
		"broker_female_b_psyker_bonding_conversation_28",
		"broker_female_b_psyker_bonding_conversation_30",
		"broker_female_b_psyker_bonding_conversation_35",
		"broker_female_b_veteran_bonding_conversation_34",
		"broker_female_b_zealot_bonding_conversation_25",
		"broker_female_b_zealot_bonding_conversation_33",
		"broker_female_b_zealot_bonding_conversation_34",
	},
}
RuleLoadingConditions.broker_female_c = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"broker_female_c_adamant_bonding_conversation_12",
		"broker_female_c_adamant_bonding_conversation_24",
		"broker_female_c_psyker_bonding_conversation_12",
		"broker_female_c_veteran_bonding_conversation_03",
		"broker_female_c_zealot_bonding_conversation_26",
	},
}
RuleLoadingConditions.broker_male_a = {
	exclude_conditions = {
		throneside = function ()
			return _zone_is("throneside")
		end,
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	throneside = {
		"broker_male_a_zealot_bonding_conversation_09",
		"broker_male_a_zealot_bonding_conversation_15",
	},
	expeditions = {
		"broker_male_a_adamant_bonding_conversation_14",
		"broker_male_a_adamant_bonding_conversation_34",
		"broker_male_a_psyker_bonding_conversation_22",
		"broker_male_a_psyker_bonding_conversation_24",
		"broker_male_a_psyker_bonding_conversation_35",
		"broker_male_a_psyker_bonding_conversation_36",
		"broker_male_a_veteran_bonding_conversation_17",
		"broker_male_a_veteran_bonding_conversation_31",
		"broker_male_a_veteran_bonding_conversation_35",
		"broker_male_a_zealot_bonding_conversation_05",
		"broker_male_a_zealot_bonding_conversation_16",
	},
}
RuleLoadingConditions.broker_male_b = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"broker_male_b_psyker_bonding_conversation_04",
		"broker_male_b_psyker_bonding_conversation_06",
		"broker_male_b_psyker_bonding_conversation_12",
		"broker_male_b_psyker_bonding_conversation_36",
		"broker_male_b_veteran_bonding_conversation_15",
		"broker_male_b_veteran_bonding_conversation_23",
		"broker_male_b_zealot_bonding_conversation_26",
	},
}
RuleLoadingConditions.broker_male_c = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"broker_bonding_conversation_39",
		"broker_male_c_adamant_bonding_conversation_23",
		"broker_male_c_adamant_bonding_conversation_35",
		"broker_male_c_psyker_bonding_conversation_12",
		"broker_male_c_veteran_bonding_conversation_06",
		"broker_male_c_veteran_bonding_conversation_13",
		"broker_male_c_veteran_bonding_conversation_22",
		"broker_male_c_zealot_bonding_conversation_21",
		"broker_male_c_zealot_bonding_conversation_30",
	},
}
RuleLoadingConditions.cryptic_a = {
	exclude_conditions = {
		not_has_dog = function ()
			return _has_talent("adamant_disable_companion", "adamant_male_a")
		end,
	},
	not_has_dog = {
		"cryptic_a_adamant_bonding_conversation_02",
	},
}
RuleLoadingConditions.cryptic_b = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
		not_has_dog = function ()
			return _has_talent("adamant_disable_companion", "adamant_male_b")
		end,
	},
	expeditions = {
		"broker_bonding_conversation_39",
		"cryptic_b_adamant_bonding_conversation_20",
		"cryptic_b_adamant_bonding_conversation_24",
		"cryptic_b_ogryn_bonding_conversation_21",
		"cryptic_b_broker_bonding_conversation_01",
		"cryptic_b_broker_bonding_conversation_23",
		"cryptic_b_broker_bonding_conversation_33",
		"cryptic_b_adamant_bonding_conversation_16",
	},
	not_has_dog = {
		"cryptic_b_adamant_bonding_conversation_17",
	},
}

local needed_bonus_voices = {
	"ogryn_b",
	"psyker_male_a",
}

RuleLoadingConditions.cryptic_d = {
	exclude_conditions = {
		bonus = function ()
			return not _player_voices_present(needed_bonus_voices)
		end,
	},
	bonus = {
		"cryptic_bonding_conversation_bonus",
	},
}
RuleLoadingConditions.dauntless_a = {
	exclude_conditions = {
		different_archetypes = function ()
			return multiple_archetypes_present()
		end,
		not_has_dog = function ()
			return _has_talent("adamant_disable_companion", "adamant_female_a")
		end,
	},
	different_archetypes = {
		"dauntless_bonding_conversation_27",
	},
	not_has_dog = {
		"dauntless_a_adamant_bonding_conversation_11",
	},
}

local original_classes = {
	"ogryn",
	"psyker",
	"veteran",
	"zealot",
}

RuleLoadingConditions.dauntless_b = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
		no_rejects = function ()
			return not _any_archetypes_present(original_classes)
		end,
	},
	expeditions = {
		"dauntless_b_psyker_bonding_conversation_17",
		"dauntless_b_broker_bonding_conversation_30",
	},
	no_rejects = {
		"dauntless_bonding_conversation_21",
	},
}
RuleLoadingConditions.dauntless_c = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"dauntless_c_broker_bonding_conversation_08",
		"dauntless_c_broker_bonding_conversation_30",
		"dauntless_bonding_conversation_33",
	},
}
RuleLoadingConditions.ogryn_a = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"combat_pause_limited_bolt_on_a_ogryn_a_01",
		"combat_pause_limited_ogryn_a_17",
		"combat_pause_quirk_tank",
		"bonding_conversation_metropolitan_noise",
		"oval_bonding_conversation_unenlightened",
		"bonding_conversation_round_three_tree",
	},
}
RuleLoadingConditions.ogryn_b = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"combat_pause_quirk_homesick",
	},
}
RuleLoadingConditions.ogryn_c = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	pre_heresy = {
		"pimlico_bonding_conversation_penances",
	},
	expeditions = {
		"bonding_conversation_metropolitan_fix",
	},
}
RuleLoadingConditions.ogryn_d = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	pre_twins = {
		"bonding_conversation_hammersmith_even_more_wolfer",
	},
	pre_heresy = {
		"bonding_conversation_hammersmith_more_wolfer",
	},
	expeditions = {
		"bonding_conversation_needed_ammo",
	},
}
RuleLoadingConditions.psyker_a = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"combat_pause_quirk_cold",
	},
}
RuleLoadingConditions.psyker_b = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"combat_pause_quirk_heights",
	},
}
RuleLoadingConditions.psyker_c = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"combat_pause_limited_psyker_c_06",
		"combat_pause_limited_psyker_c_11",
		"combat_pause_quirk_tertium_splendour",
	},
}
RuleLoadingConditions.psyker_male_a = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {},
}
RuleLoadingConditions.psyker_female_a = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	pre_core_research = {
		"pimlico_bonding_conversation_daviot_clandestium_02",
	},
	pre_twins = {
		"bonding_conversation_hammersmith_even_more_zola",
	},
	expeditions = {
		"pimlico_bonding_conversation_angel",
	},
}
RuleLoadingConditions.psyker_female_b = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	pre_resurgence = {
		"pimlico_bonding_conversation_conversation",
	},
	pre_heresy = {
		"pimlico_bonding_conversation_road",
	},
	pre_twins = {
		"bonding_conversation_hammersmith_zola_steam",
	},
	expeditions = {
		"bonding_conversation_hammersmith_spreading_war",
		"bonding_conversation_metropolitan_head",
		"bonding_conversation_metropolitan_weep",
	},
}
RuleLoadingConditions.psyker_female_c = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	pre_heresy = {
		"pimlico_bonding_conversation_enemy",
		"pimlico_bonding_conversation_forever",
	},
	pre_twins = {
		"bonding_conversation_hammersmith_more_zola",
		"bonding_conversation_hammersmith_zola",
	},
	expeditions = {
		"bonding_conversation_metropolitan_art",
		"bonding_conversation_metropolitan_dedication",
		"pimlico_bonding_conversation_forever",
	},
}
RuleLoadingConditions.psyker_male_a = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"bonding_conversation_hammersmith_cult",
	},
}
RuleLoadingConditions.psyker_male_c = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	pre_resurgence = {
		"pimlico_bonding_conversation_elvanfoot_hestia_01",
	},
	expeditions = {
		"bonding_conversation_hammersmith_dawn",
		"bonding_conversation_hammersmith_pride",
		"bonding_conversation_hammersmith_solace",
		"bonding_conversation_metropolitan_vision_ruins",
	},
}
RuleLoadingConditions.veteran_a = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"combat_pause_quirk_nostalgia",
		"combat_pause_limited_veteran_a_09",
		"combat_pause_quirk_discipline",
		"combat_pause_quirk_emperor",
	},
}
RuleLoadingConditions.veteran_b = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"combat_pause_quirk_trinket",
	},
}
RuleLoadingConditions.veteran_female_a = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"oval_bonding_conversation_fond",
	},
}
RuleLoadingConditions.veteran_female_b = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	pre_resurgence = {
		"pimlico_bonding_conversation_cumbernauld_01",
	},
	expeditions = {
		"bonding_conversation_metropolitan_come_play",
		"bonding_conversation_metropolitan_soothing_blood",
		"bonding_conversation_metropolitan_wax",
	},
}
RuleLoadingConditions.veteran_male_a = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"bonding_conversation_metropolitan_bombs",
	},
}
RuleLoadingConditions.veteran_male_b = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"bonding_conversation_metropolitan_cheer",
	},
}
RuleLoadingConditions.veteran_male_c = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	pre_core_research = {
		"pimlico_bonding_conversation_daviot_moebian_steel_02",
	},
	pre_twins = {
		"bonding_conversation_hammersmith_even_more_zola_two",
	},
	expeditions = {
		"bonding_conversation_metropolitan_dark_alley",
	},
}
RuleLoadingConditions.zealot_a = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"combat_pause_limited_zealot_a_13",
	},
}
RuleLoadingConditions.zealot_b = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"combat_pause_quirk_ammo",
	},
}
RuleLoadingConditions.zealot_c = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"combat_pause_limited_zealot_c_14",
	},
}
RuleLoadingConditions.zealot_female_a = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"bonding_conversation_metropolitan_leave",
		"oval_bonding_conversation_spite",
	},
}
RuleLoadingConditions.zealot_female_b = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"pimlico_bonding_conversation_dedicated",
	},
}
RuleLoadingConditions.zealot_female_c = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	pre_heresy = {
		"pimlico_bonding_conversation_gareloch_01",
	},
	expeditions = {
		"bonding_conversations_victoria_light",
	},
}
RuleLoadingConditions.zealot_male_b = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	expeditions = {
		"bonding_conversation_metropolitan_hasty",
	},
}
RuleLoadingConditions.zealot_male_c = {
	exclude_conditions = {
		expeditions = function ()
			return _game_mode_is("expedition")
		end,
	},
	pre_heresy = {
		"pimlico_bonding_conversation_charge",
		"adamant_female_b_zealot_bonding_conversation_29",
	},
	expeditions = {
		"pimlico_bonding_conversation_bright",
		"pimlico_bonding_conversation_burn",
	},
}

local all_char_conditions = {
	exclude_non_loaded_voices = function ()
		return _player_voices()
	end,
	exclude_conditions = {
		first_mission = function ()
			return _circumstance_is("player_journey_01")
		end,
		different_archetypes = function ()
			return multiple_archetypes_present()
		end,
		pre_twins = function ()
			return not _all_completed_journey_step("journey_km_enforcer_twins")
		end,
		pre_nobles = function ()
			return not _all_completed_journey_step("journey_cm_habs")
		end,
		pre_resurgence = function ()
			return not _all_completed_journey_step("journey_fm_resurgence")
		end,
		pre_archives = function ()
			return not _all_completed_journey_step("journey_cm_archives")
		end,
		pre_core_research = function ()
			return not _all_completed_journey_step("journey_core_research")
		end,
		pre_heresy = function ()
			return not _all_completed_journey_step("journey_km_heresy")
		end,
	},
	first_mission = {
		"bonding",
	},
	different_archetypes = {
		"gang",
	},
	pre_twins = {
		"bonding_conversation_waterloo_twins",
	},
	pre_habs = {
		"oval_world_conversation_balta_nobles",
		"pimlico_bonding_conversation_balta_nobles",
	},
	pre_archives = {
		"pimlico_bonding_conversation_krak",
	},
	pre_resurgence = {
		"bonding_conversation_waterloo_brahms",
		"oval_world_conversation_cumbernauld_brahms",
		"oval_world_conversation_elvanfoot_hestia",
		"oval_world_conversation_universal_hestia",
	},
	pre_core_research = {
		"oval_world_conversation_daviot_steel",
		"oval_world_conversation_fingal_swagger",
		"pimlico_bonding_conversation_fingal_swagger",
	},
	pre_heresy = {
		"bonding_conversation_waterloo_wolfer",
		"oval_world_conversation_gareloch",
	},
}

for voice, rule_groups in pairs(DialogueSettings.player_load_files) do
	for i = 1, #rule_groups do
		local rule_group = rule_groups[i]

		RuleLoadingConditions[rule_group] = RuleLoadingConditions[rule_group] or {}

		table.merge_recursive(RuleLoadingConditions[rule_group], all_char_conditions)
	end
end

return RuleLoadingConditions
