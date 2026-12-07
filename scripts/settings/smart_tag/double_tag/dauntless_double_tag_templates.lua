-- chunkname: @scripts/settings/smart_tag/double_tag/dauntless_double_tag_templates.lua

local DauntlessDoubleTagSettings = require("scripts/settings/smart_tag/double_tag/dauntless_double_tag_settings")
local FixedFrame = require("scripts/utilities/fixed_frame")
local Stagger = require("scripts/utilities/attack/stagger")
local StaggerSettings = require("scripts/settings/damage/stagger_settings")
local UISoundEvents = require("scripts/settings/ui/ui_sound_events")
local SpecialRulesSettings = require("scripts/settings/ability/special_rules_settings")
local TalentSettings = require("scripts/settings/talent/talent_settings")
local Vo = require("scripts/utilities/vo")
local VoQueryConstants = require("scripts/settings/dialogue/vo_query_constants")
local dauntless_talent_settings = TalentSettings.dauntless
local special_rules = SpecialRulesSettings.special_rules
local stagger_types = StaggerSettings.stagger_types
local vo_concepts = VoQueryConstants.concepts
local FORCE_STAGGER_DURATION = 1

local function _attack_direction(tagger_unit, target_unit)
	local tagger_position = Unit.world_position(tagger_unit, 1)
	local target_position = Unit.world_position(target_unit, 1)
	local flat_to_target = Vector3.flat(target_position - tagger_position)

	if Vector3.length_squared(flat_to_target) == 0 then
		return Quaternion.forward(Unit.world_rotation(tagger_unit, 1))
	end

	return Vector3.normalize(flat_to_target)
end

local function _force_sticky_stagger(target_unit, tagger_unit)
	local unit_data_extension = ScriptUnit.has_extension(target_unit, "unit_data_system")
	local breed = unit_data_extension and unit_data_extension:breed()
	local stagger_durations = breed and breed.stagger_durations
	local duration = stagger_durations and stagger_durations[stagger_types.sticky]

	if not duration or not HEALTH_ALIVE[target_unit] or not HEALTH_ALIVE[tagger_unit] then
		return
	end

	local immune_times = breed.stagger_immune_times
	local immune_time = immune_times and immune_times[stagger_types.sticky] or 0
	local attack_direction = _attack_direction(tagger_unit, target_unit)

	Stagger.force_stagger(target_unit, stagger_types.sticky, attack_direction, duration, 1, immune_time, tagger_unit)
end

local templates = {
	dauntless_enemy_companion_target = {
		display_name = "loc_smart_tag_type_threat",
		group = "double_tag",
		marker_type = "unit_threat_veteran",
		target_unit_outline = "veteran_smart_tag",
		lifetime = dauntless_talent_settings.dauntless_passive_double_tag_taunt.taunt_duration,
		voice_tag_concept = vo_concepts.on_demand_vo_tag_enemy,
		sound_enter_tagger = UISoundEvents.smart_tag_location_threat_enter,
		sound_enter_others = UISoundEvents.smart_tag_location_threat_enter_others,
		can_override = {
			allowed_own_tags = {
				enemy_over_here = true,
			},
		},
		start = function (tag, tagger_unit)
			if not tag._is_server then
				return
			end

			local t = FixedFrame.get_latest_fixed_time()

			tag.start_time = t

			local vo_tag = "ability_targeting_a"
			local currently_playing = Vo.is_currently_playing_dialogue(tagger_unit)

			if currently_playing then
				Vo.set_unit_vo_memory(tagger_unit, "user_memory", "command_triggered", "timeset")
			else
				Vo.play_combat_ability_event(tagger_unit, vo_tag)
			end

			local target_unit = tag:target_unit()
			local buff_extension = HEALTH_ALIVE[target_unit] and ScriptUnit.has_extension(target_unit, "buff_system")

			if not buff_extension then
				return
			end

			local talent_extension = ScriptUnit.has_extension(tagger_unit, "talent_system")

			if talent_extension and talent_extension:has_special_rule(special_rules.dauntless_passive_double_tag_co_strikes) then
				local buff_to_give_to_tagged_minion = dauntless_talent_settings.dauntless_passive_double_tag_co_strikes.buff_to_give_to_tagged_minion
				local _, buff_id = buff_extension:add_externally_controlled_buff(buff_to_give_to_tagged_minion, t, "owner_unit", tagger_unit)

				tag.co_strikes_buff_id = buff_id
			end

			if talent_extension and talent_extension:has_special_rule(special_rules.dauntless_passive_double_tag_oath) then
				local buff_to_give_to_tagged_minion = dauntless_talent_settings.dauntless_passive_double_tag_oath.buff_to_give_to_tagged_minion
				local _, buff_id = buff_extension:add_externally_controlled_buff(buff_to_give_to_tagged_minion, t, "owner_unit", tagger_unit)

				tag.oath_buff_id = buff_id
			end

			if talent_extension and talent_extension:has_special_rule(special_rules.dauntless_passive_double_tag_taunt) then
				local already_has_dauntless_taunt = buff_extension:has_buff_using_buff_template_with_owner("dauntless_taunted", tagger_unit)

				if buff_extension:has_unique_buff_id("taunted") and not already_has_dauntless_taunt then
					buff_extension:remove_buff_with_id("taunted")
				end

				if not already_has_dauntless_taunt then
					local attack_direction = _attack_direction(tagger_unit, target_unit)

					Stagger.force_stagger(target_unit, stagger_types.light, attack_direction, FORCE_STAGGER_DURATION, 1, FORCE_STAGGER_DURATION, tagger_unit)
				end

				local buff_to_give_to_tagged_minion = dauntless_talent_settings.dauntless_passive_double_tag_taunt.buff_to_give_to_tagged_minion
				local _, buff_id = buff_extension:add_externally_controlled_buff(buff_to_give_to_tagged_minion, t, "owner_unit", tagger_unit)

				tag.taunt_buff_id = buff_id

				local buff_to_give_to_player = dauntless_talent_settings.dauntless_passive_double_tag_taunt.buff_to_give_to_player
				local player_buff_extension = HEALTH_ALIVE[tagger_unit] and ScriptUnit.has_extension(tagger_unit, "buff_system")

				if player_buff_extension then
					_, buff_id = player_buff_extension:add_externally_controlled_buff(buff_to_give_to_player, t, "owner_unit", tagger_unit)
					tag.taunt_player_buff_id = buff_id
				end
			end

			if talent_extension and talent_extension:has_special_rule(special_rules.dauntless_passive_double_tag_stun) then
				local stun_settings = dauntless_talent_settings.dauntless_passive_double_tag_stun

				tag.sticky_stagger_end_time = t + stun_settings.duration
				tag.sticky_stagger_next_time = t + stun_settings.interval

				_force_sticky_stagger(target_unit, tagger_unit)
			end

			local ability_extension = ScriptUnit.has_extension(tagger_unit, "ability_system")

			if ability_extension then
				local total_ability_resource_cost = DauntlessDoubleTagSettings.ability_resource_cost(talent_extension)

				ability_extension:consume_ability_resource("combat_ability", total_ability_resource_cost)
			end
		end,
		update = function (tag)
			if not tag._is_server then
				return
			end

			local end_time = tag.sticky_stagger_end_time

			if not end_time then
				return
			end

			local t = FixedFrame.get_latest_fixed_time()

			if end_time <= t then
				tag.sticky_stagger_end_time = nil

				return
			end

			if t < tag.sticky_stagger_next_time then
				return
			end

			local target_unit = tag:target_unit()
			local tagger_unit = tag:tagger_unit()

			if not HEALTH_ALIVE[target_unit] or not ALIVE[tagger_unit] then
				tag.sticky_stagger_end_time = nil

				return
			end

			_force_sticky_stagger(target_unit, tagger_unit)

			local interval = dauntless_talent_settings.dauntless_passive_double_tag_stun.interval

			tag.sticky_stagger_next_time = t + interval
		end,
		stop = function (tag)
			if not tag._is_server then
				return
			end

			local target_unit = tag:target_unit()
			local buff_extension = ALIVE[target_unit] and ScriptUnit.has_extension(target_unit, "buff_system")
			local co_strikes_buff_id = tag.co_strikes_buff_id

			if buff_extension and co_strikes_buff_id and buff_extension:has_running_buff_with_index(co_strikes_buff_id) then
				buff_extension:remove_externally_controlled_buff(co_strikes_buff_id)
			end

			local oath_buff_id = tag.oath_buff_id

			if buff_extension and oath_buff_id and buff_extension:has_running_buff_with_index(oath_buff_id) then
				buff_extension:remove_externally_controlled_buff(oath_buff_id)
			end

			local taunt_buff_id = tag.taunt_buff_id

			if buff_extension and taunt_buff_id and buff_extension:has_running_buff_with_index(taunt_buff_id) then
				buff_extension:remove_externally_controlled_buff(taunt_buff_id)
			end

			local taunt_player_buff_id = tag.taunt_player_buff_id
			local tagger_unit = tag:tagger_unit()
			local player_buff_extension = HEALTH_ALIVE[tagger_unit] and ScriptUnit.has_extension(tagger_unit, "buff_system")

			if player_buff_extension and taunt_player_buff_id and player_buff_extension:has_running_buff_with_index(taunt_player_buff_id) then
				player_buff_extension:remove_externally_controlled_buff(taunt_player_buff_id)
			end
		end,
	},
}

return templates
