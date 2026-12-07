-- chunkname: @scripts/settings/smart_tag/smart_tag_settings.lua

local DoubleTagTemplates = require("scripts/settings/smart_tag/double_tag_templates")
local MinionPerception = require("scripts/utilities/minion_perception")
local UiSoundEvents = require("scripts/settings/ui/ui_sound_events")
local VoQueryConstants = require("scripts/settings/dialogue/vo_query_constants")
local vo_concepts = VoQueryConstants.concepts
local vo_trigger_ids = VoQueryConstants.trigger_ids
local groups = {
	enemy = {
		limit = 1,
	},
	double_tag = {
		limit = 1,
	},
	object = {
		limit = 4,
	},
	health_station = {
		limit = 1,
	},
	hacking = {
		limit = 1,
	},
	location_ping = {
		limit = 1,
	},
	location_threat = {
		limit = 1,
	},
	location_attention = {
		limit = 1,
	},
}
local max_number_of_tags = {
	breed = 4,
	default = 1,
}
local tag_cluster_layout = {
	layout_by_count = {
		{
			marker_size_multiplier = 1,
			marker_offsets = {
				{
					0,
					0,
					0,
				},
			},
			arrow_offsets = {
				right = {
					0,
					0,
					0,
				},
				left = {
					0,
					0,
					0,
				},
				up = {
					0,
					0,
					0,
				},
				down = {
					0,
					0,
					0,
				},
			},
		},
		{
			marker_size_multiplier = 0.5,
			marker_offsets = {
				{
					-15,
					-7.5,
					0,
				},
				{
					15,
					-7.5,
					0,
				},
			},
			arrow_offsets = {
				right = {
					0,
					-15,
					0,
				},
				left = {
					0,
					-15,
					0,
				},
				up = {
					0,
					0,
					0,
				},
				down = {
					0,
					-15,
					0,
				},
			},
		},
		{
			marker_size_multiplier = 0.3333333333333333,
			marker_offsets = {
				{
					-15,
					-22.5,
					0,
				},
				{
					15,
					-22.5,
					0,
				},
				{
					0,
					-45,
					0,
				},
			},
			arrow_offsets = {
				right = {
					0,
					-45,
					0,
				},
				left = {
					0,
					-45,
					0,
				},
				up = {
					0,
					-45,
					0,
				},
				down = {
					0,
					-15,
					0,
				},
			},
		},
		{
			marker_size_multiplier = 0.25,
			marker_offsets = {
				{
					-15,
					-26.25,
					0,
				},
				{
					15,
					-26.25,
					0,
				},
				{
					0,
					-45,
					0,
				},
				{
					0,
					-7.5,
					0,
				},
			},
			arrow_offsets = {
				right = {
					0,
					-35,
					0,
				},
				left = {
					0,
					-35,
					0,
				},
				up = {
					0,
					-45,
					0,
				},
				down = {
					0,
					-15,
					0,
				},
			},
		},
	},
}
local replies = {
	ok = {
		description = "loc_reply_smart_tag_ok",
		voice_tag_concept = vo_concepts.on_demand_com_wheel,
		voice_tag_id = vo_trigger_ids.com_wheel_vo_yes,
	},
	dibs = {
		description = "loc_reply_smart_tag_dibs",
		voice_tag_concept = vo_concepts.on_demand_com_wheel,
		voice_tag_id = vo_trigger_ids.com_wheel_vo_need_that,
	},
	follow_you = {
		description = "loc_reply_smart_tag_follow",
		voice_tag_concept = vo_concepts.on_demand_com_wheel,
		voice_tag_id = vo_trigger_ids.com_wheel_vo_follow_you,
	},
}
local templates = {
	location_ping = {
		display_name = "loc_smart_tag_type_location",
		group = "location_ping",
		is_cancelable = true,
		lifetime = 60,
		marker_type = "location_ping",
		sound_enter_tagger = UiSoundEvents.smart_tag_location_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_location_default_enter_others,
		sound_exit_tagger = UiSoundEvents.smart_tag_location_default_exit,
		sound_exit_others = UiSoundEvents.smart_tag_location_default_exit,
		voice_tag_concept = vo_concepts.on_demand_com_wheel,
		voice_tag_id = vo_trigger_ids.com_wheel_vo_lets_go_this_way,
		replies = {
			replies.follow_you,
		},
	},
	location_threat = {
		display_name = "loc_smart_tag_type_threat",
		group = "location_threat",
		is_cancelable = true,
		lifetime = 30,
		marker_type = "location_threat",
		sound_enter_tagger = UiSoundEvents.smart_tag_location_threat_enter,
		sound_enter_others = UiSoundEvents.smart_tag_location_threat_enter_others,
		voice_tag_concept = vo_concepts.on_demand_com_wheel,
		voice_tag_id = vo_trigger_ids.com_wheel_vo_enemy_over_here,
		replies = {
			replies.ok,
		},
	},
	location_attention = {
		display_name = "loc_smart_tag_type_attention",
		group = "location_attention",
		is_cancelable = true,
		lifetime = 30,
		marker_type = "location_attention",
		sound_enter_tagger = UiSoundEvents.smart_tag_location_attention_enter,
		sound_enter_others = UiSoundEvents.smart_tag_location_attention_enter_others,
		voice_tag_concept = vo_concepts.on_demand_com_wheel,
		voice_tag_id = vo_trigger_ids.com_wheel_vo_over_here,
		replies = {
			replies.ok,
		},
	},
	small_clip_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.dibs,
		},
		voice_tag_concept = vo_concepts.on_demand_vo_tag_item,
		voice_tag_id = vo_trigger_ids.smart_tag_vo_pickup_ammo,
	},
	large_clip_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.dibs,
		},
		voice_tag_concept = vo_concepts.on_demand_vo_tag_item,
		voice_tag_id = vo_trigger_ids.smart_tag_vo_pickup_ammo,
	},
	syringe_corruption_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.dibs,
		},
		voice_tag_concept = vo_concepts.on_demand_vo_tag_item,
		voice_tag_id = vo_trigger_ids.smart_tag_vo_pickup_stimm_health,
	},
	syringe_ability_boost_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.dibs,
		},
		voice_tag_concept = vo_concepts.on_demand_vo_tag_item,
		voice_tag_id = vo_trigger_ids.smart_tag_vo_pickup_stimm_concentration,
	},
	syringe_power_boost_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.dibs,
		},
		voice_tag_concept = vo_concepts.on_demand_vo_tag_item,
		voice_tag_id = vo_trigger_ids.smart_tag_vo_pickup_stimm_power,
	},
	syringe_speed_boost_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.dibs,
		},
		voice_tag_concept = vo_concepts.on_demand_vo_tag_item,
		voice_tag_id = vo_trigger_ids.smart_tag_vo_pickup_stimm_speed,
	},
	small_grenade_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.dibs,
		},
		voice_tag_concept = vo_concepts.on_demand_vo_tag_item,
		voice_tag_id = vo_trigger_ids.smart_tag_vo_small_grenade,
	},
	side_mission_consumable_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.dibs,
		},
		voice_tag_concept = vo_concepts.on_demand_vo_tag_item,
		voice_tag_id = vo_trigger_ids.smart_tag_vo_pickup_side_mission_consumable,
	},
	side_mission_grimoire_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.dibs,
		},
		voice_tag_concept = vo_concepts.on_demand_vo_tag_item,
		voice_tag_id = vo_trigger_ids.smart_tag_vo_pickup_side_mission_grimoire,
	},
	side_mission_tome_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.dibs,
		},
		voice_tag_concept = vo_concepts.on_demand_vo_tag_item,
		voice_tag_id = vo_trigger_ids.smart_tag_vo_pickup_side_mission_tome,
	},
	side_mission_communication_device_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.dibs,
		},
		voice_tag_concept = vo_concepts.on_demand_vo_tag_item,
		voice_tag_id = vo_trigger_ids.smart_tag_vo_pickup_side_mission_communication_device,
	},
	luggable_battery_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.ok,
		},
		voice_tag_concept = vo_concepts.on_demand_vo_tag_item,
		voice_tag_id = vo_trigger_ids.smart_tag_vo_pickup_battery,
	},
	luggable_container_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.ok,
		},
		voice_tag_concept = vo_concepts.on_demand_vo_tag_item,
		voice_tag_id = vo_trigger_ids.smart_tag_vo_pickup_container,
	},
	luggable_control_rod_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.ok,
		},
		voice_tag_concept = vo_concepts.on_demand_vo_tag_item,
		voice_tag_id = vo_trigger_ids.smart_tag_vo_pickup_control_rod,
	},
	pocketable_medical_crate_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.dibs,
		},
		voice_tag_concept = vo_concepts.on_demand_vo_tag_item,
		voice_tag_id = vo_trigger_ids.smart_tag_vo_pickup_medical_crate,
	},
	pocketable_ammo_cache_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.dibs,
		},
		voice_tag_concept = vo_concepts.on_demand_vo_tag_item,
		voice_tag_id = vo_trigger_ids.smart_tag_vo_pickup_deployed_ammo_crate,
	},
	deployed_medical_crate_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		voice_tag_concept = vo_concepts.generic_mission_vo,
		voice_tag_id = vo_trigger_ids.smart_tag_vo_pickup_deployed_medical_crate,
	},
	deployed_ammo_cache_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		voice_tag_concept = vo_concepts.on_demand_vo_tag_item,
		voice_tag_id = vo_trigger_ids.smart_tag_vo_pickup_deployed_ammo_crate,
	},
	expeditions_loot_pickup_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
	},
	expeditions_salvage_pickup_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
	},
	expedition_expedition_grenade_airstrike_pocketable_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.dibs,
		},
	},
	expedition_expedition_grenade_artillery_strike_pocketable_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.dibs,
		},
	},
	expedition_expedition_grenade_big_pocketable_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.dibs,
		},
	},
	expedition_expedition_grenade_valkyrie_hover_pocketable_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.dibs,
		},
	},
	expedition_motion_detection_mine_fire_pocketable_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.dibs,
		},
	},
	expedition_motion_detection_mine_explosive_pocketable_pickup_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.dibs,
		},
	},
	expedition_motion_detection_mine_shock_pocketable_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.dibs,
		},
	},
	expedition_expedition_deployable_force_field_pocketable_pickup_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.dibs,
		},
	},
	expedition_expedition_time_syringe_timed_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.dibs,
		},
	},
	expedition_expedition_explosive_luggable_01_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.dibs,
		},
	},
	expedition_large_ammunition_crate_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.dibs,
		},
		voice_tag_concept = vo_concepts.on_demand_vo_tag_item,
		voice_tag_id = vo_trigger_ids.smart_tag_vo_pickup_ammo,
	},
	small_metal_pickup_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.ok,
		},
		voice_tag_concept = vo_concepts.on_demand_vo_tag_item,
		voice_tag_id = vo_trigger_ids.smart_tag_vo_pickup_forge_metal,
	},
	large_metal_pickup_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.ok,
		},
		voice_tag_concept = vo_concepts.on_demand_vo_tag_item,
		voice_tag_id = vo_trigger_ids.smart_tag_vo_pickup_forge_metal,
	},
	small_platinum_pickup_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.ok,
		},
		voice_tag_concept = vo_concepts.on_demand_vo_tag_item,
		voice_tag_id = vo_trigger_ids.smart_tag_vo_pickup_platinum,
	},
	large_platinum_pickup_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.ok,
		},
		voice_tag_concept = vo_concepts.on_demand_vo_tag_item,
		voice_tag_id = vo_trigger_ids.smart_tag_vo_pickup_platinum,
	},
	hacking_over_here = {
		group = "hacking",
		is_cancelable = true,
		lifetime = 10,
		replies = {
			replies.ok,
		},
		voice_tag_concept = vo_concepts.on_demand_com_wheel,
		voice_tag_id = vo_trigger_ids.com_wheel_vo_over_here,
	},
	health_station_without_battery_over_here = {
		group = "health_station",
		is_cancelable = true,
		lifetime = 10,
		replies = {
			replies.ok,
		},
		voice_tag_concept = vo_concepts.on_demand_vo_tag_item,
		voice_tag_id = vo_trigger_ids.smart_tag_vo_station_health_without_battery,
	},
	health_station_over_here = {
		group = "health_station",
		is_cancelable = true,
		lifetime = 10,
		replies = {
			replies.dibs,
		},
		voice_tag_concept = vo_concepts.on_demand_vo_tag_item,
		voice_tag_id = vo_trigger_ids.smart_tag_vo_station_health,
	},
	event_pickup_over_here = {
		group = "object",
		is_cancelable = true,
		lifetime = 10,
		sound_enter_tagger = UiSoundEvents.smart_tag_pickup_default_enter,
		sound_enter_others = UiSoundEvents.smart_tag_pickup_default_enter_others,
		replies = {
			replies.ok,
		},
	},
	live_event_objective_over_here = {
		display_name = "loc_smart_tag_type_attention",
		group = "location_attention",
		is_cancelable = true,
		lifetime = 30,
		marker_type = "location_attention",
		sound_enter_tagger = UiSoundEvents.smart_tag_location_attention_enter,
		sound_enter_others = UiSoundEvents.smart_tag_location_attention_enter_others,
		replies = {
			replies.ok,
		},
		voice_tag_concept = vo_concepts.on_demand_com_wheel,
		voice_tag_id = vo_trigger_ids.com_wheel_vo_over_here,
	},
	enemy_over_here = {
		display_name = "loc_smart_tag_type_threat",
		group = "enemy",
		lifetime = 10,
		marker_type = "unit_threat",
		target_unit_outline = "smart_tagged_enemy",
		voice_tag_concept = vo_concepts.on_demand_vo_tag_enemy,
		sound_enter_tagger = UiSoundEvents.smart_tag_location_threat_enter,
		sound_enter_others = UiSoundEvents.smart_tag_location_threat_enter_others,
		replies = {
			replies.ok,
		},
		disallowed_by_own_tags = {
			dauntless_enemy_companion_target = true,
			enemy_companion_target = true,
			enemy_over_here_veteran = true,
			servo_skull_enemy_companion_target = true,
		},
		start = function (tag, tagger_unit)
			local breed = tag:breed()

			if breed.smart_tag_breed_aggroed_context then
				local tag_unit = tag:target_unit()
				local game_session = Managers.state.game_session:game_session()
				local game_object_id = Managers.state.unit_spawner:game_object_id(tag_unit)
				local target_unit = MinionPerception.target_unit(game_session, game_object_id)
				local wanted_target_unit_outline = tag:target_unit_outline()
				local current_target_unit_outline = wanted_target_unit_outline

				if not target_unit then
					wanted_target_unit_outline = "smart_tagged_enemy_passive"
				end

				if wanted_target_unit_outline ~= current_target_unit_outline then
					tag:set_target_unit_outline(wanted_target_unit_outline)
				end
			end
		end,
		update = function (tag)
			local breed = tag:breed()

			if breed.smart_tag_breed_aggroed_context then
				local tag_unit = tag:target_unit()
				local game_session = Managers.state.game_session:game_session()
				local game_object_id = Managers.state.unit_spawner:game_object_id(tag_unit)
				local target_unit = MinionPerception.target_unit(game_session, game_object_id)
				local wanted_target_unit_outline = tag:target_unit_outline()
				local current_target_unit_outline = wanted_target_unit_outline

				if target_unit then
					wanted_target_unit_outline = "smart_tagged_enemy"
				end

				if wanted_target_unit_outline ~= current_target_unit_outline then
					Managers.event:trigger("event_smart_tag_removed", tag)
					tag:set_target_unit_outline(wanted_target_unit_outline)
					Managers.event:trigger("event_smart_tag_created", tag)
				end
			end
		end,
	},
	enemy_over_here_veteran = {
		display_name = "loc_smart_tag_type_threat",
		group = "enemy",
		lifetime = 25,
		marker_type = "unit_threat_veteran",
		target_unit_outline = "veteran_smart_tag",
		voice_tag_concept = vo_concepts.on_demand_vo_tag_enemy,
		sound_enter_tagger = UiSoundEvents.smart_tag_location_threat_enter,
		sound_enter_others = UiSoundEvents.smart_tag_location_threat_enter_others,
		start = function (tag, tagger_unit)
			local breed = tag:breed()

			if breed.smart_tag_breed_aggroed_context then
				local tag_unit = tag:target_unit()
				local game_session = Managers.state.game_session:game_session()
				local game_object_id = Managers.state.unit_spawner:game_object_id(tag_unit)
				local target_unit = MinionPerception.target_unit(game_session, game_object_id)
				local wanted_target_unit_outline = tag:target_unit_outline()
				local current_target_unit_outline = wanted_target_unit_outline

				if not target_unit then
					wanted_target_unit_outline = "smart_tagged_enemy_passive"
				end

				if wanted_target_unit_outline ~= current_target_unit_outline then
					tag:set_target_unit_outline(wanted_target_unit_outline)
				end
			end
		end,
		update = function (tag)
			local breed = tag:breed()

			if breed.smart_tag_breed_aggroed_context then
				local tag_unit = tag:target_unit()
				local game_session = Managers.state.game_session:game_session()
				local game_object_id = Managers.state.unit_spawner:game_object_id(tag_unit)
				local target_unit = MinionPerception.target_unit(game_session, game_object_id)
				local wanted_target_unit_outline = tag:target_unit_outline()
				local current_target_unit_outline = wanted_target_unit_outline

				if target_unit then
					wanted_target_unit_outline = "veteran_smart_tag"
				end

				if wanted_target_unit_outline ~= current_target_unit_outline then
					Managers.event:trigger("event_smart_tag_removed", tag)
					tag:set_target_unit_outline(wanted_target_unit_outline)
					Managers.event:trigger("event_smart_tag_created", tag)
				end
			end
		end,
	},
}

table.merge(templates, DoubleTagTemplates)

for name, template in pairs(templates) do
	template.name = name
end

for name, reply in pairs(replies) do
	reply.name = name
end

local smart_tag_settings = {
	groups = groups,
	max_number_of_tags = max_number_of_tags,
	cluster_layout = tag_cluster_layout,
	replies = replies,
	templates = templates,
}

return settings("SmartTagSettings", smart_tag_settings)
