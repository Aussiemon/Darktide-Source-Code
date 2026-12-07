-- chunkname: @scripts/extension_systems/unit_templates/dauntless_buff_drone_unit_template.lua

local DamageProfileTemplates = require("scripts/settings/damage/damage_profile_templates")
local ProjectileLocomotionSettings = require("scripts/settings/projectile_locomotion/projectile_locomotion_settings")
local SpecialRulesSettings = require("scripts/settings/ability/special_rules_settings")
local TalentSettings = require("scripts/settings/talent/talent_settings")
local predicted_unit_unit_template = table.clone(require("scripts/extension_systems/unit_templates/predicted_unit_unit_template"))
local dauntless_buff_drone_unit_template = table.clone(predicted_unit_unit_template)
local locomotion_states = ProjectileLocomotionSettings.states
local special_rules = SpecialRulesSettings.special_rules
local talent_settings = TalentSettings.dauntless

dauntless_buff_drone_unit_template.local_init = function (unit, config, template_context, game_object_data, game_object_type, unit_name, peer_id, local_player_id, action_component_name, action_component_context_id)
	predicted_unit_unit_template.local_init(unit, config, template_context, game_object_data, game_object_type, unit_name, peer_id, local_player_id, action_component_name, action_component_context_id)
	config:append("PredictedUnitExtension", {
		start_job_on_resolve = true,
		vfx = {
			on_resolve_vfx = {
				node_name = "speaker",
				particle_name = "content/fx/particles/abilities/dauntless/dauntless_auto_broadcaster_burst_spawn",
			},
			on_destroy_vfx = {
				node_name = "speaker",
				particle_name = "content/fx/particles/abilities/dauntless/banner_self_destruct",
			},
		},
		sfx = {
			on_destroy = "wwise/events/player/stop_dauntless_ability_auto_broadcaster",
			on_resolve = "wwise/events/player/play_dauntless_ability_auto_broadcaster",
		},
	})

	local player = Managers.player:player(peer_id, local_player_id)
	local side_system = Managers.state.extension:system("side_system")
	local side = side_system.side_by_unit[player.player_unit]

	config:add("SideExtension", {
		side_id = side.side_id,
	})

	local broadphase_system = Managers.state.extension:system("broadphase_system")
	local broadphase = broadphase_system.broadphase
	local relation_init_data = {
		enemy = {
			proximity_query_function = "check_proximity_of_dauntless_buff_drone",
			stickiness_limit = 5,
			stickiness_time = 1,
			proximity_check_params = talent_settings.abilities.buff_drone.proximity_check_params,
			logic = {
				{
					class_name = "ProximityDauntlessAreaBuffDrone",
					use_as_job = true,
					init_data = {
						buff_to_add_special_rule = nil,
						improved_buff_to_add = nil,
						improved_special_rule = nil,
						special_rule = nil,
						life_time = talent_settings.abilities.buff_drone.duration,
						improved_life_time = talent_settings.abilities.buff_drone.drone_improved_life_time.improved_duration,
						buff_to_add = {
							buff = "holy",
							stacks = talent_settings.abilities.buff_drone.num_holy_stacks,
						},
						brittleness_buff_to_add = {
							buff = "rending_debuff",
							stacks = talent_settings.abilities.buff_drone.num_rending_stacks,
						},
						suppression_settings = talent_settings.abilities.buff_drone.suppression_settings,
						damage_profile = DamageProfileTemplates.dauntless_buff_drone,
						holy_debuff_special_rule = special_rules.dauntless_buff_drone_holy,
						brittleness_special_rule = special_rules.dauntless_buff_drone_brittleness,
						suppression_special_rule = special_rules.dauntless_buff_drone_suppression,
						improved_life_time_special_rule = special_rules.dauntless_buff_drone_improved_life_time,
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
	config:add("ProjectileUnitLocomotionExtension", {
		handle_oob_despawning = true,
		projectile_template_name = "dauntless_area_buff_drone",
		speed = 0,
		starting_state = locomotion_states.sleep,
		direction = Vector3.forward(),
		momentum_or_angular_velocity = Vector3.zero(),
		owner_unit = player.player_unit,
	})
	Managers.state.player_unit_spawn:assign_unit_ownership(unit, player, false)
end

dauntless_buff_drone_unit_template.husk_init = function (unit, config, template_context, game_session, game_object_id, owner_id)
	predicted_unit_unit_template.husk_init(unit, config, template_context, game_session, game_object_id, owner_id)

	local owner_peer_id = GameSession.game_object_field(game_session, game_object_id, "owner_peer_id")
	local owner_local_player_id = GameSession.game_object_field(game_session, game_object_id, "owner_local_player_id")
	local owner_player = Managers.player:player(owner_peer_id, owner_local_player_id)

	if owner_player then
		Managers.state.player_unit_spawn:assign_unit_ownership(unit, owner_player, false)
	end

	config:append("PredictedUnitExtension", {
		locomotion_owns_transform = true,
		start_job_on_resolve = false,
		vfx = {
			on_resolve_vfx = {
				node_name = "speaker",
				particle_name = "content/fx/particles/abilities/dauntless/dauntless_auto_broadcaster_burst_spawn",
			},
			on_destroy_vfx = {
				node_name = "speaker",
				particle_name = "content/fx/particles/abilities/dauntless/banner_self_destruct",
			},
		},
	})
	config:add("ProjectileHuskLocomotionExtension", {
		predicted_unit = true,
		projectile_template_name = "dauntless_area_buff_drone",
	})
end

dauntless_buff_drone_unit_template.local_unit_spawned = function (unit, template_context, game_object_data, game_object_type, unit_name, peer_id, local_player_id, action_component_name, action_component_context_id)
	local job_class = ScriptUnit.extension(unit, "proximity_system")

	Managers.state.unit_job:register_job(unit, job_class, false)
end

dauntless_buff_drone_unit_template.pre_unit_destroyed = function (unit, template_context, game_object_data)
	local player_unit_spawn_manager = Managers.state.player_unit_spawn
	local has_owner = player_unit_spawn_manager:owner(unit) ~= nil

	if has_owner then
		player_unit_spawn_manager:relinquish_unit_ownership(unit)
	end
end

return dauntless_buff_drone_unit_template
