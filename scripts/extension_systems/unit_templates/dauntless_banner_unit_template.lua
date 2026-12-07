-- chunkname: @scripts/extension_systems/unit_templates/dauntless_banner_unit_template.lua

local BuffSettings = require("scripts/settings/buff/buff_settings")
local predicted_unit_unit_template = table.clone(require("scripts/extension_systems/unit_templates/predicted_unit_unit_template"))
local dauntless_banner_unit_template = table.clone(predicted_unit_unit_template)
local SpecialRulesSettings = require("scripts/settings/ability/special_rules_settings")
local TalentSettings = require("scripts/settings/talent/talent_settings")
local special_rules = SpecialRulesSettings.special_rules
local talent_settings = TalentSettings.dauntless
local buff_keywords = BuffSettings.keywords

dauntless_banner_unit_template.local_init = function (unit, config, template_context, game_object_data, game_object_type, unit_name, peer_id, local_player_id, action_component_name, action_component_context_id)
	predicted_unit_unit_template.local_init(unit, config, template_context, game_object_data, game_object_type, unit_name, peer_id, local_player_id, action_component_name, action_component_context_id)
	config:append("PredictedUnitExtension", {
		start_job_on_resolve = true,
		effect_template = {
			name = "dauntless_banner_loop",
			source_name = "fx_floor",
		},
		vfx = {
			looping = {
				{
					node_name = "fx_floor",
					vfx_name = "content/fx/particles/abilities/dauntless/dauntless_banner_floor_area_pulse",
				},
				{
					link_to_unit = true,
					node_name = "fx_head",
					vfx_name = "content/fx/particles/abilities/dauntless/dauntless_banner_light_distortion_pulse",
				},
			},
			on_destroy_vfx = {
				node_name = "fx_floor",
				particle_name = "content/fx/particles/abilities/dauntless/banner_self_destruct_02",
			},
		},
	})

	local player = Managers.player:player(peer_id, local_player_id)
	local side_system = Managers.state.extension:system("side_system")
	local side = side_system.side_by_unit[player.player_unit]

	config:add("SideExtension", {
		side_id = side.side_id,
	})

	local life_time = talent_settings.abilities.banner.unit_settings.life_time
	local buff_to_add = talent_settings.abilities.banner.unit_settings.banner_buff
	local enemy_breed_tag_buff_keywords = {
		ogryn = buff_keywords.dauntless_banner_kills_ogryns_after_time,
		captain = buff_keywords.dauntless_ability_banner_vs_monsters,
		cultist_captain = buff_keywords.dauntless_ability_banner_vs_monsters,
		monster = buff_keywords.dauntless_ability_banner_vs_monsters,
	}

	local function buff_to_add_func(target_breed_tags, owner_keywords)
		if not target_breed_tags or not owner_keywords then
			return nil
		end

		if target_breed_tags.captain or target_breed_tags.cultist_captain or target_breed_tags.monster and owner_keywords[buff_keywords.dauntless_ability_banner_vs_monsters] then
			return "dauntless_ability_banner_vs_monsters_damage_taken_multiplier"
		end

		if target_breed_tags.ogryn and owner_keywords[buff_keywords.dauntless_banner_kills_ogryns_after_time] then
			return "hordes_buff_dauntless_banner_ogryn_time_bomb"
		end
	end

	local hordes_proximity_check_params = {
		from_node = "p_banner",
		raycast_filter = "filter_simple_geometry",
		to_nodes = {
			"j_spine",
			"j_head",
		},
		valid_breed_tags = {
			captain = true,
			cultist_captain = true,
			monster = true,
			ogryn = true,
		},
		breed_tag_buff_keywords = enemy_breed_tag_buff_keywords,
	}
	local broadphase_system = Managers.state.extension:system("broadphase_system")
	local broadphase = broadphase_system.broadphase
	local relation_init_data = {
		enemy = {
			proximity_query_function = "check_proximity_line_of_sight",
			stickiness_limit = nil,
			stickiness_time = 0.5,
			conditional_job_proximity_check_function = function (owner_unit_or_nil, proximity_check_params)
				local owner_unit_buff_extension = owner_unit_or_nil and ScriptUnit.has_extension(owner_unit_or_nil, "buff_system")
				local kills_ogryns = owner_unit_buff_extension and owner_unit_buff_extension:has_keyword(buff_keywords.dauntless_banner_kills_ogryns_after_time)
				local affects_monsters = owner_unit_buff_extension and owner_unit_buff_extension:has_keyword(buff_keywords.dauntless_ability_banner_vs_monsters)

				return kills_ogryns or affects_monsters or false
			end,
			proximity_check_params = hordes_proximity_check_params,
			logic = {
				{
					class_name = "ProximityBuff",
					use_as_job = false,
					init_data = {
						effect_template = "dauntless_banner_connection",
						buff_to_add_func = buff_to_add_func,
						life_time = life_time,
						effect_template_context = {
							is_player_effect_template = true,
							from_node = hordes_proximity_check_params.from_node,
						},
					},
				},
			},
		},
		allied = {
			proximity_query_function = "check_proximity_line_of_sight",
			stickiness_limit = nil,
			stickiness_time = 0.5,
			proximity_check_params = talent_settings.abilities.banner.unit_settings.proximity_check_params,
			logic = {
				{
					class_name = "ProximityBuff",
					use_as_job = true,
					init_data = {
						effect_template = "dauntless_banner_connection",
						buff_to_add = buff_to_add,
						life_time = life_time,
						effect_template_context = {
							is_player_effect_template = true,
							from_node = talent_settings.abilities.banner.unit_settings.proximity_check_params.from_node,
						},
					},
				},
			},
		},
	}

	config:add("SideRelationProximityExtension", {
		owner_unit_or_nil = player.player_unit,
		broadphase = broadphase,
		relation_init_data = relation_init_data,
	})
	config:add("DauntlessBannerExtension", {
		owner_player = player,
		owner_unit = player.player_unit,
	})
	config:add("FadeExtension", {
		fade_settings = {
			max_distance = 0.6,
			max_height_difference = 2,
			min_distance = 0.3,
			node_name = "p_fade",
		},
	})
	Managers.state.player_unit_spawn:assign_unit_ownership(unit, player, false)
	Unit.set_data(unit, "is_dauntless_banner", true)
end

dauntless_banner_unit_template.husk_init = function (unit, config, template_context, game_session, game_object_id, owner_id)
	predicted_unit_unit_template.husk_init(unit, config, template_context, game_session, game_object_id, owner_id)

	local owner_peer_id = GameSession.game_object_field(game_session, game_object_id, "owner_peer_id")
	local owner_local_player_id = GameSession.game_object_field(game_session, game_object_id, "owner_local_player_id")
	local owner_player = Managers.player:player(owner_peer_id, owner_local_player_id)

	if owner_player then
		Managers.state.player_unit_spawn:assign_unit_ownership(unit, owner_player, false)
		Unit.set_data(unit, "is_dauntless_banner", false)
	end

	config:append("PredictedUnitExtension", {
		start_job_on_resolve = false,
		vfx = {
			looping = {
				{
					node_name = "fx_floor",
					vfx_name = "content/fx/particles/abilities/dauntless/dauntless_banner_floor_area_pulse",
				},
				{
					link_to_unit = true,
					node_name = "fx_head",
					vfx_name = "content/fx/particles/abilities/dauntless/dauntless_banner_light_distortion_pulse",
				},
			},
			on_destroy_vfx = {
				node_name = "fx_floor",
				particle_name = "content/fx/particles/abilities/dauntless/banner_self_destruct_02",
			},
		},
	})
	config:add("FadeExtension", {
		fade_settings = {
			max_distance = 0.6,
			max_height_difference = 2,
			min_distance = 0.3,
			node_name = "p_fade",
		},
	})
end

dauntless_banner_unit_template.local_unit_spawned = function (unit, template_context, game_object_data, game_object_type, unit_name, peer_id, local_player_id, action_component_name, action_component_context_id)
	local job_class = ScriptUnit.extension(unit, "proximity_system")

	Managers.state.unit_job:register_job(unit, job_class, false)
end

dauntless_banner_unit_template.pre_unit_destroyed = function (unit, template_context, game_object_data)
	local player_unit_spawn_manager = Managers.state.player_unit_spawn
	local has_owner = player_unit_spawn_manager:owner(unit) ~= nil

	if has_owner then
		player_unit_spawn_manager:relinquish_unit_ownership(unit)
	end
end

return dauntless_banner_unit_template
