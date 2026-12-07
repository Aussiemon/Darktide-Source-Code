-- chunkname: @scripts/settings/dialogue/rule_overrides.lua

local RuleOverrides = {}

RuleOverrides.override_rules = {
	class_overrides = {
		cryptic = {
			{
				chance_modifier = "binharic",
				name = "binharic_long_aggressive",
				override_chance = 0.15,
				rules_to_override = {
					"com_wheel_vo_for_the_emperor",
					"cryptic_ability_01_a",
					"cryptic_ability_02_a",
					"cryptic_ability_03_a",
					"cryptic_blitz_01_a",
					"cryptic_start_revive_cryptic",
					"event_kill_target_heavy_damage_a",
					"friendly_fire_from_acryptic_to_cryptic",
					"response_for_acryptic_seen_killstreak_cryptic",
					"response_for_cryptic_seen_killstreak_cryptic",
					"response_for_heard_horde_vector",
					"response_for_info_incoming_enemies",
					"response_for_seen_netgunner_flee",
					"seen_enemy_group_assaulting",
					"surrounded_response",
				},
			},
			{
				chance_modifier = "binharic",
				name = "binharic_long_hurt",
				override_chance = 0.15,
				rules_to_override = {
					"calling_for_help",
					"combat_monster_release_a",
					"critical_health",
					"knocked_down_2",
					"knocked_down_3",
					"ledge_hanging",
					"pinned_by_enemies",
					"response_for_acryptic_start_revive_cryptic",
					"response_for_cryptic_start_revive_cryptic",
					"surrounded",
				},
			},
		},
	},
	voice_profile_overrides = {
		veteran_female_b = {
			{
				name = "found_ammo_agnostic_low_on_ammo",
				rules_to_override = {
					"found_ammo_cryptic_low_on_ammo",
					"found_ammo_dauntless_low_on_ammo",
				},
			},
			{
				name = "found_health_booster_agnostic_low_on_health",
				rules_to_override = {
					"found_health_booster_cryptic_low_on_health",
					"found_health_booster_dauntless_low_on_health",
				},
			},
			{
				name = "friendly_fire_from_agnostic_to_veteran",
				rules_to_override = {
					"friendly_fire_from_cryptic_to_acryptic",
					"friendly_fire_from_dauntless_to_disliked",
				},
			},
			{
				name = "knocked_down_multiple_times_agnostic",
				rules_to_override = {
					"knocked_down_multiple_times_cryptic",
					"knocked_down_multiple_times_dauntless",
				},
			},
			{
				name = "player_death_agnostic",
				rules_to_override = {
					"player_death_cryptic",
					"player_death_dauntless",
				},
			},
			{
				name = "response_for_agnostic_cover_me",
				rules_to_override = {
					"response_for_cryptic_cover_me",
					"response_for_dauntless_cover_me",
				},
			},
			{
				name = "response_for_agnostic_critical_health",
				rules_to_override = {
					"response_for_cryptic_critical_health",
					"response_for_dauntless_critical_health",
				},
			},
			{
				name = "response_for_agnostic_disabled_by_chaos_hound",
				rules_to_override = {
					"response_for_cryptic_disabled_by_chaos_hound",
					"response_for_dauntless_disabled_by_chaos_hound",
				},
			},
			{
				name = "response_for_agnostic_disabled_by_enemy",
				rules_to_override = {
					"response_for_cryptic_disabled_by_enemy",
					"response_for_dauntless_disabled_by_enemy",
				},
			},
			{
				name = "response_for_agnostic_enemy_kill_monster",
				rules_to_override = {
					"response_for_cryptic_enemy_kill_monster",
					"response_for_dauntless_enemy_kill_monster",
				},
			},
			{
				name = "response_for_agnostic_knocked_down_3",
				rules_to_override = {
					"response_for_cryptic_knocked_down_3",
					"response_for_dauntless_knocked_down_3",
				},
			},
			{
				name = "response_for_agnostic_seen_killstreak_veteran",
				rules_to_override = {
					"response_for_cryptic_seen_killstreak_veteran",
					"response_for_disliked_seen_killstreak_dauntless",
				},
			},
			{
				name = "response_for_agnostic_start_revive_veteran",
				rules_to_override = {
					"response_for_cryptic_start_revive_veteran",
					"response_for_dauntless_start_revive_disliked",
				},
			},
			{
				name = "response_for_friendly_fire_from_veteran_to_agnostic",
				rules_to_override = {
					"response_for_friendly_fire_from_veteran_to_cryptic",
					"response_for_friendly_fire_from_disliked_to_dauntless",
				},
			},
			{
				name = "response_for_pinned_by_enemies_agnostic",
				rules_to_override = {
					"response_for_pinned_by_enemies_cryptic",
					"response_for_pinned_by_enemies_dauntless",
				},
			},
			{
				name = "veteran_seen_killstreak_agnostic",
				rules_to_override = {
					"veteran_seen_killstreak_cryptic",
					"disliked_seen_killstreak_dauntless",
				},
			},
			{
				name = "veteran_start_revive_agnostic",
				rules_to_override = {
					"disliked_start_revive_dauntless",
					"veteran_start_revive_cryptic",
				},
			},
		},
	},
}

RuleOverrides.override_chance = function (chosen_override_rule, user_contexts)
	local chance = chosen_override_rule.override_chance

	if not chance then
		return 1
	end

	local chance_modifier = chosen_override_rule.chance_modifier

	if chance_modifier == "binharic" then
		local health = user_contexts.health
		local enemies_close = user_contexts.enemies_close
		local threat_level = user_contexts.threat_level

		if threat_level == "high" then
			chance = chance * 1.5
		end

		local enemies_close_multiplier = 0.1

		chance = math.max(chance, enemies_close * enemies_close_multiplier * chance)
		chance = math.clamp01(chance * (2 - health))
		chance = chance * 0.75
	end

	return chance
end

RuleOverrides.should_override = function (rule_name, user_contexts)
	local override_rules = RuleOverrides.override_rules
	local chosen_override_rule
	local user_class = user_contexts.class_name
	local override_class_rules = override_rules.class_overrides[user_class]

	if override_class_rules then
		for i, settings in ipairs(override_class_rules) do
			local rules_to_override = settings.rules_to_override

			for j, value in ipairs(rules_to_override) do
				if rule_name == value then
					chosen_override_rule = override_class_rules[i]

					break
				end
			end

			if chosen_override_rule then
				break
			end
		end
	end

	local user_voice = user_contexts.voice_template
	local override_voice_rules = override_rules.voice_profile_overrides[user_voice]

	if override_voice_rules then
		for i, settings in ipairs(override_voice_rules) do
			local rules_to_override = settings.rules_to_override

			for j, value in ipairs(rules_to_override) do
				if rule_name == value then
					chosen_override_rule = override_voice_rules[i]

					break
				end
			end

			if chosen_override_rule then
				break
			end
		end
	end

	if not chosen_override_rule then
		return
	end

	local chance = RuleOverrides.override_chance(chosen_override_rule, user_contexts)
	local random = math.random()

	if random <= chance then
		return chosen_override_rule.name
	end
end

return RuleOverrides
