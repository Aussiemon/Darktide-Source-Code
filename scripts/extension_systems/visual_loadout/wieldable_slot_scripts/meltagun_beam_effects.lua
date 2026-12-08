-- chunkname: @scripts/extension_systems/visual_loadout/wieldable_slot_scripts/meltagun_beam_effects.lua

local Action = require("scripts/utilities/action/action")
local Armor = require("scripts/utilities/attack/armor")
local Breed = require("scripts/utilities/breed")
local HazardProp = require("scripts/utilities/level_props/hazard_prop")
local Health = require("scripts/utilities/health")
local HitScan = require("scripts/utilities/attack/hit_scan")
local HitZone = require("scripts/utilities/attack/hit_zone")
local LagCompensation = require("scripts/utilities/lag_compensation")
local MaterialQuery = require("scripts/utilities/material_query")
local WieldableSlotScriptInterface = require("scripts/extension_systems/visual_loadout/wieldable_slot_scripts/wieldable_slot_script_interface")
local MeltagunBeamEffects = class("MeltagunBeamEffects")
local FIXED_FRAME_TIME = 1 / GameParameters.tick_rate
local SPAWN_POS = Vector3Box(400, 400, 400)
local BEAM_Y_GROWTH_DURATION = 0.3
local BEAM_X_Z_GROWTH_DURATION = 0.1
local DEFAULT_LENGTH = 20
local LERP_SPEED_1P = 25
local LERP_SPEED_3P = 10
local BEAM_BILLBOARD_PARTICLE_X_1P = 0.35
local BEAM_BILLBOARD_PARTICLE_X_3P = 0.5
local BEAM_PARTICLE_Y_Z = 0.5
local BEAM_UNIT_X_Z_START = 1.5
local BEAM_UNIT_X_Z_END = 2
local BEAM_UNIT_X_Z_END_VARIATION = 0.9
local BEAM_MUZZLE_Y_Z = 0.5
local BEAM_MUZZLE_X = 0.5
local IMPACT_TYPES = table.enum("minion", "surface")
local BEAM_SPAWN_OFFSET = 0.15
local BEAM_UNIT_NAME_1P = "content/fx/meshes/weapons/meltagun_beam_core_1p"
local BEAM_UNIT_NAME_3P = "content/fx/meshes/weapons/meltagun_beam_core"
local BEAM_MUZZLE_UNIT_NAME_1P = "content/fx/meshes/weapons/meltagun_muzzle_1p"
local BEAM_MUZZLE_UNIT_NAME_3P = "content/fx/meshes/weapons/meltagun_muzzle"
local BEAM_LENGTH_MATERIAL_VARIABLE_NAME = "beam_length"
local MAX_BEAM_LENGTH_MATERIAL_VARIABLE_NAME = "max_length"
local BEAM_HIT_DISTANCE_PARTICLE_VARIABLE_NAME = "hit_distance"
local BEAM_BILLBOARD_DISTANCE_PARTICLE_VARIABLE_NAME = "billboard_distance"
local IMPACT_INTENSITY_VARIABLE_NAME = "impact_intensity"
local IMPACT_MATERIAL_VARIABLE_CLOUD_NAMES = {
	"fire_flash_local",
	"fire_flash",
	"fire_life",
	"init_flare2",
}
local IMPACT_MATERIAL_VARIABLE_NAME = "impact_intensity"
local NUM_IMPACT_MATERIAL_VARIABLE_CLOUD_NAMES = #IMPACT_MATERIAL_VARIABLE_CLOUD_NAMES
local MAX_IMPACT_INTENSITY_DISTANCE_SCALE = 0.65
local SURFACE_MATERIAL_SWITCH_GROUP = "surface_material"
local MINION_ARMOR_SWITCH_GROUP = "armor_types"
local IMPACT_LOOPING_PARTICLE_ALIAS = {
	[IMPACT_TYPES.minion] = "beam_impact_minion",
	[IMPACT_TYPES.surface] = "beam_impact_surface",
}
local IMPACT_LOOPING_SOUND_ALIAS = {
	[IMPACT_TYPES.minion] = "beam_impact_minion",
	[IMPACT_TYPES.surface] = "beam_impact_surface",
}
local BEAM_PARTICLE_ALIAS = "beam_body_main"
local BEAM_MUZZLE_PARTICLE_ALIAS = "beam_body_start"
local POST_FIRE_PARTICLE_ALIAS = "ranged_post_fire"
local PROXIMITY_LOOPING_SOUND_ALIAS = "beam_proximity"
local POST_FIRE_PARTICLE_TIMING_OFFSET = 0.1
local POST_FIRE_SCALE_TIMING_OFFSET = 0.38
local POST_FIRE_BEAM_MIN_SCALE = 0.3
local CLOSENESS_OFFSET = 1
local CLOSENESS_THRESHOLD = 0
local MUZZLE_BEAM_LENGTH = 1.5
local CLOSE_DISTANCE_DISTANCE_PARTICLE_VARIABLE_NAME = "close_distance"
local MUZZLE_CLOSENESS_SCALING_MATERIAL_VARIABLE_CLOUD_NAMES = {
	"muzzle_body_burst",
	"muzzle_body_sustain",
}
local MUZZLE_CLOSENESS_SCALING_MATERIAL_VARIABLE_NAME = "close_distance"
local NUM_MUZZLE_CLOSENESS_SCALING_MATERIAL_VARIABLE_CLOUD_NAMES = #MUZZLE_CLOSENESS_SCALING_MATERIAL_VARIABLE_CLOUD_NAMES
local BEAM_OPACITY_FADE_IN_TIME = 0.4
local BEAM_OPACITY_CLOUD_NAME = "beam_billboard"
local BEAM_OPACITY_MATERIAL_VARIABLE_NAME = "global_opacity"
local BEAM_OPACITY_MIN = 0
local BEAM_OPACITY_MAX = 1
local _external_properties = {}
local _closest_point_on_line, _do_raycast, _query_surface_material, _create_impact_vfx, _create_impact_sfx, _move_impact_vfx, _stop_impact_vfx, _stop_impact_sfx

MeltagunBeamEffects.init = function (self, context, slot, weapon_template, fx_sources, item, unit_1p, unit_3p)
	local wwise_world = context.wwise_world
	local owner_unit = context.owner_unit

	self._is_server = context.is_server
	self._world = context.world
	self._wwise_world = wwise_world
	self._physics_world = context.physics_world
	self._weapon_actions = weapon_template.actions
	self._is_husk = context.is_husk
	self._is_local_unit = context.is_local_unit
	self._owner_unit = owner_unit

	local player_unit_spawn_manager = Managers.state.player_unit_spawn

	self._player = player_unit_spawn_manager:owner(owner_unit)
	self._buff_extension = ScriptUnit.extension(owner_unit, "buff_system")
	self._fx_extension = context.fx_extension
	self._visual_loadout_extension = context.visual_loadout_extension

	local unit_data_extension = ScriptUnit.extension(owner_unit, "unit_data_system")

	self._action_module_charge_component = unit_data_extension:read_component("action_module_charge")
	self._action_module_position_finder_component = unit_data_extension:read_component("action_module_position_finder")
	self._first_person_component = unit_data_extension:read_component("first_person")
	self._action_shoot_component = unit_data_extension:read_component("action_shoot")
	self._weapon_action_component = unit_data_extension:read_component("weapon_action")

	local side_system = Managers.state.extension:system("side_system")

	self._side_system = side_system

	local muzzle_fx_source = fx_sources._muzzle

	self._muzzle_fx_source = muzzle_fx_source

	local impact_source_id = WwiseWorld.make_manual_source(wwise_world, SPAWN_POS:unbox())
	local proximity_source_id = WwiseWorld.make_manual_source(wwise_world, SPAWN_POS:unbox())

	self._effect_id = nil
	self._impact_effect_ids = {
		[IMPACT_TYPES.minion] = nil,
		[IMPACT_TYPES.surface] = nil,
	}
	self._impact_effect_variables_indices = {
		[IMPACT_TYPES.minion] = nil,
		[IMPACT_TYPES.surface] = nil,
	}
	self._impact_playing_ids = {
		[IMPACT_TYPES.minion] = nil,
		[IMPACT_TYPES.surface] = nil,
	}
	self._impact_stop_event_names = {
		[IMPACT_TYPES.minion] = nil,
		[IMPACT_TYPES.surface] = nil,
	}
	self._impact_source_id = impact_source_id
	self._proximity_source_id = proximity_source_id
	self._is_in_first_person = nil
	self._in_front_data = {}
	self._current_end_position = nil
	self._last_valid_target_position = Vector3Box(400, 40, 400)
end

MeltagunBeamEffects.fixed_update = function (self, unit, dt, t, frame)
	return
end

MeltagunBeamEffects.update_unit_position = function (self, unit, dt, t)
	local action_settings = Action.current_action_settings_from_component(self._weapon_action_component, self._weapon_actions)
	local action_kind = action_settings and action_settings.kind
	local is_shooting = action_kind == "shoot_beam"
	local is_charging = action_kind == "charge"

	if is_shooting then
		local end_t = math.max(0, (self._weapon_action_component.end_t or 0) - POST_FIRE_PARTICLE_TIMING_OFFSET)

		if end_t <= t and not self._post_fire_effect_triggered then
			local link = true
			local orphaned_policy = "destroy"

			self._fx_extension:spawn_gear_particle_effect_with_source(POST_FIRE_PARTICLE_ALIAS, nil, self._muzzle_fx_source, link, orphaned_policy)

			self._post_fire_effect_triggered = true
		end
	end

	if self._is_shooting and not is_shooting then
		self._current_end_position = nil
		self._post_fire_effect_triggered = false
	end

	local action_start_t = self._weapon_action_component.start_t or t
	local time_in_action = (is_shooting or is_charging) and t - action_start_t or 0

	self:_update_in_front_data(time_in_action, action_settings, is_shooting)
	self:_update_effects(dt, t, time_in_action, action_settings, is_shooting)

	self._is_shooting = is_shooting
end

MeltagunBeamEffects.update_first_person_mode = function (self, first_person_mode)
	self._is_in_first_person = first_person_mode
end

MeltagunBeamEffects.wield = function (self)
	local action_settings = Action.current_action_settings_from_component(self._weapon_action_component, self._weapon_actions)
	local is_shooting = false
	local time_in_action = 0

	self._current_end_position = nil

	self:_update_in_front_data(time_in_action, action_settings, is_shooting)
	self:_update_effects(FIXED_FRAME_TIME, 0, time_in_action, action_settings, is_shooting)
end

MeltagunBeamEffects.unwield = function (self)
	self._current_end_position = nil

	self:_destroy_beam_effects()
	self:_stop_impact_effects(false)
end

MeltagunBeamEffects.destroy = function (self)
	self:_destroy_beam_effects()
	self:_stop_impact_effects(true)
	WwiseWorld.destroy_manual_source(self._wwise_world, self._impact_source_id)

	self._impact_source_id = nil

	WwiseWorld.destroy_manual_source(self._wwise_world, self._proximity_source_id)

	self._proximity_source_id = nil
end

MeltagunBeamEffects._update_in_front_data = function (self, time_in_action, action_settings, is_shooting)
	if not is_shooting then
		return
	end

	local physics_world = self._physics_world
	local is_server = self._is_server
	local is_local_unit = self._is_local_unit
	local owner_unit = self._owner_unit
	local player = self._player
	local in_front_data = self._in_front_data

	table.clear(in_front_data)

	local from_unit, from_node = self._fx_extension:vfx_spawner_unit_and_node(self._muzzle_fx_source, nil)
	local spawner_position = Unit.world_position(from_unit, from_node)
	local position = self._action_shoot_component.shooting_position
	local muzzle_rotation = Unit.world_rotation(from_unit, from_node)
	local first_person_rotation = self._first_person_component.rotation
	local muzzle_direction = Quaternion.forward(muzzle_rotation)
	local first_person_direction = Quaternion.forward(first_person_rotation)
	local direction_to_use = self._is_in_first_person and muzzle_direction or first_person_direction
	local fire_config = action_settings.fire_configuration
	local beam_template = fire_config.beam_template
	local max_range = beam_template.range or DEFAULT_LENGTH
	local rewind_ms = LagCompensation.rewind_miliseconds(is_server, is_local_unit, player)
	local muzzle_hit, muzzle_hit_position, muzzle_hit_distance, muzzle_hit_normal, muzzle_hit_actor = PhysicsWorld.raycast(physics_world, spawner_position - muzzle_direction * CLOSENESS_OFFSET, muzzle_direction, max_range + CLOSENESS_OFFSET, "all", "closest", "max_hits", 64, "collision_filter", "filter_player_character_shooting_raycast_no_player_no_afro", "rewind_ms", rewind_ms or 0)
	local hits = _do_raycast(physics_world, is_server, is_local_unit, player, position, direction_to_use, max_range)
	local stop, impact_type, stop_position, stop_normal, hit_distance, hit_unit, target_breed_or_nil, hit_zone_name_or_nil

	if hits then
		local num_hit_results = #hits

		for ii = 1, num_hit_results do
			local hit = hits[ii]

			stop, impact_type, stop_position, stop_normal, hit_distance, hit_unit, target_breed_or_nil, hit_zone_name_or_nil = self:_find_hit(hit, owner_unit, self._side_system)

			if stop then
				break
			end
		end
	end

	local end_position = stop_position or position + direction_to_use * max_range

	in_front_data.source_position = position
	in_front_data.source_rotation = first_person_rotation
	in_front_data.direction = first_person_direction
	in_front_data.stop = stop
	in_front_data.impact_type = impact_type
	in_front_data.wanted_end_position = end_position
	in_front_data.wanted_stop_position = stop_position
	in_front_data.stop_normal = stop_normal
	in_front_data.hit_distance = hit_distance
	in_front_data.muzzle_rotation = muzzle_rotation
	in_front_data.muzzle_drection = muzzle_direction
	in_front_data.muzzle_hit = muzzle_hit
	in_front_data.muzzle_hit_position = muzzle_hit_position
	in_front_data.muzzle_hit_distance = muzzle_hit_distance
	in_front_data.muzzle_hit_normal = muzzle_hit_normal
	in_front_data.muzzle_hit_actor = muzzle_hit_actor

	if stop then
		self._last_valid_target_position:store(stop_position)
	end

	if not self._current_end_position then
		self._current_end_position = Vector3Box(end_position)
	end

	if impact_type == IMPACT_TYPES.minion then
		local hit_zone_armor_type = Armor.armor_type(hit_unit, target_breed_or_nil, hit_zone_name_or_nil)

		in_front_data.minion_armor = hit_zone_armor_type
	elseif impact_type == IMPACT_TYPES.surface then
		local surface_material = _query_surface_material(stop_position, direction_to_use)

		in_front_data.surface_material = surface_material
	end
end

local INDEX_POSITION = 1
local INDEX_DISTANCE = 2
local INDEX_NORMAL = 3
local INDEX_ACTOR = 4

MeltagunBeamEffects._find_hit = function (self, hit, player_unit, side_system)
	local hit_position = hit[INDEX_POSITION]
	local hit_actor = hit[INDEX_ACTOR]
	local hit_normal = hit[INDEX_NORMAL]
	local hit_distance = hit[INDEX_DISTANCE]
	local hit_unit = Actor.unit(hit_actor)
	local hit_zone_name_or_nil = HitZone.get_name(hit_unit, hit_actor)
	local hit_afro = hit_zone_name_or_nil == HitZone.hit_zone_names.afro
	local target_breed_or_nil = Breed.unit_breed_or_nil(hit_unit)

	if hit_afro then
		return false
	end

	if hit_unit == player_unit then
		return false
	end

	if side_system:is_ally(player_unit, hit_unit) then
		return false
	end

	if Health.is_ragdolled(hit_unit) then
		return false
	end

	local is_damagable = Health.is_damagable(hit_unit)

	if not is_damagable then
		return true, IMPACT_TYPES.surface, hit_position, hit_normal, hit_distance, hit_unit, target_breed_or_nil, hit_zone_name_or_nil
	end

	local target_is_hazard_prop, hazard_prop_is_active = HazardProp.status(hit_unit)
	local is_breed_with_hit_zone = target_breed_or_nil and hit_zone_name_or_nil
	local is_damagable_hazard_prop = target_is_hazard_prop and hazard_prop_is_active
	local should_deal_damage = target_is_hazard_prop and hazard_prop_is_active or not target_is_hazard_prop and is_breed_with_hit_zone or not target_breed_or_nil

	if should_deal_damage then
		local target_is_character = Breed.is_character(target_breed_or_nil)
		local impact_type = target_is_character and IMPACT_TYPES.minion or IMPACT_TYPES.surface

		return true, impact_type, hit_position, hit_normal, hit_distance, hit_unit, target_breed_or_nil, hit_zone_name_or_nil
	elseif target_is_hazard_prop then
		return true, IMPACT_TYPES.minion, hit_position, hit_normal, hit_distance, hit_unit, target_breed_or_nil, hit_zone_name_or_nil
	end

	return false
end

MeltagunBeamEffects._update_effects = function (self, dt, t, time_in_action, action_settings, is_shooting)
	local world = self._world
	local wwise_world = self._wwise_world

	if not is_shooting then
		self:_destroy_beam_effects()
		self:_stop_impact_effects(false)

		return
	end

	local meltagun_beam_fx = action_settings and action_settings.meltagun_beam_fx
	local fire_config = action_settings and action_settings.fire_configuration
	local beam_template = fire_config and fire_config.beam_template
	local max_range = fire_config and fire_config.max_range or DEFAULT_LENGTH
	local max_billboard_range = beam_template and beam_template.billboard_range or DEFAULT_LENGTH
	local beam_length = self:_update_beam_effects(dt, t, time_in_action, world, wwise_world, meltagun_beam_fx, max_range, max_billboard_range)

	self:_update_impact_effects(world, wwise_world, meltagun_beam_fx, beam_length, max_range)
	self:_update_moving_effect_positions(beam_length, max_range)
end

MeltagunBeamEffects._update_beam_effects = function (self, dt, t, time_in_action, world, wwise_world, meltagun_beam_fx, max_range, max_billboard_range)
	local spawn_pos = SPAWN_POS:unbox()
	local is_husk = self._is_husk
	local in_front_data = self._in_front_data
	local in_first_person = self._is_in_first_person
	local from_unit, from_node = self._fx_extension:vfx_spawner_unit_and_node(self._muzzle_fx_source, nil)
	local muzzle_position = Unit.world_position(from_unit, from_node)
	local muzzle_rotation = Unit.world_rotation(from_unit, from_node)
	local beam_spawner_position = muzzle_position
	local muzzle_spawner_position = muzzle_position
	local position_valid = in_front_data.stop
	local wanted_end_position = position_valid and in_front_data.wanted_stop_position or in_front_data.wanted_end_position
	local current_end_position = self._current_end_position and self._current_end_position:unbox() or wanted_end_position
	local lerp_t = in_first_person and math.ease_out_exp(dt * LERP_SPEED_1P) or math.ease_out_exp(dt * LERP_SPEED_3P)
	local new_end_position = Vector3.lerp(current_end_position, wanted_end_position, lerp_t)

	if self._current_end_position then
		self._current_end_position:store(new_end_position)
	end

	local line = new_end_position - beam_spawner_position
	local direction, length = Vector3.direction_length(line)
	local rotation = Quaternion.look(direction)
	local beam_has_space_to_show = true

	if in_front_data.muzzle_hit then
		beam_has_space_to_show = in_front_data.muzzle_hit_distance - CLOSENESS_OFFSET > CLOSENESS_THRESHOLD
	end

	local closeness_fraction = 1

	if in_front_data.muzzle_hit then
		closeness_fraction = math.clamp01((in_front_data.muzzle_hit_distance - CLOSENESS_OFFSET) / MUZZLE_BEAM_LENGTH)
	end

	local beam_unit = self._beam_unit

	if not beam_unit and beam_has_space_to_show then
		beam_unit = World.spawn_unit_ex(world, in_first_person and BEAM_UNIT_NAME_1P or BEAM_UNIT_NAME_3P, nil, spawn_pos)

		Unit.set_shader_pass_flag_for_meshes_in_unit_and_childs(beam_unit, "custom_fov", in_first_person)

		self._beam_unit = beam_unit
	elseif beam_unit and not beam_has_space_to_show then
		self:_destroy_main_beam_unit()

		beam_unit = nil
	end

	if beam_unit then
		local scale_lerp_y_t = math.clamp01(time_in_action / BEAM_Y_GROWTH_DURATION)
		local scale_y = math.lerp(0, length - BEAM_SPAWN_OFFSET, math.easeOutCubic(scale_lerp_y_t))
		local extra_x_z_scale = 1
		local end_t = self._weapon_action_component.end_t
		local start_t = math.max(0, (end_t or 0) - POST_FIRE_SCALE_TIMING_OFFSET)

		if start_t <= t then
			extra_x_z_scale = math.lerp(1, POST_FIRE_BEAM_MIN_SCALE, math.ease_in_exp(math.ilerp(start_t, end_t, t)))
		end

		local scale_x_z

		if time_in_action <= BEAM_X_Z_GROWTH_DURATION then
			local scale_lerp_x_z_t = math.clamp01(time_in_action / BEAM_X_Z_GROWTH_DURATION)

			scale_x_z = math.lerp(BEAM_UNIT_X_Z_START, BEAM_UNIT_X_Z_END, math.ease_in_out_elastic(scale_lerp_x_z_t))
		else
			local scale_lerp_x_z_t = math.abs(math.sin((time_in_action - BEAM_X_Z_GROWTH_DURATION) * 2))

			scale_x_z = math.lerp(BEAM_UNIT_X_Z_END, BEAM_UNIT_X_Z_END * BEAM_UNIT_X_Z_END_VARIATION, math.ease_in_out_cubic(scale_lerp_x_z_t))
		end

		scale_x_z = scale_x_z * extra_x_z_scale

		local rotation_to_use = Quaternion.lerp(muzzle_rotation, rotation, closeness_fraction)

		beam_spawner_position = beam_spawner_position + Quaternion.forward(rotation_to_use) * BEAM_SPAWN_OFFSET

		local pose = Matrix4x4.from_quaternion_position_scale(rotation_to_use, beam_spawner_position, Vector3(scale_x_z, scale_y, scale_x_z))

		Unit.set_local_pose(beam_unit, 1, pose)
		World.update_unit(world, beam_unit)

		if not DEDICATED_SERVER then
			Unit.set_scalar_for_materials(beam_unit, BEAM_LENGTH_MATERIAL_VARIABLE_NAME, length, true)
			Unit.set_scalar_for_materials(beam_unit, MAX_BEAM_LENGTH_MATERIAL_VARIABLE_NAME, max_range, true)
		end
	end

	_external_properties.camera_mode = self._is_in_first_person and "first_person" or "third_person"

	local beam_effect_id = self._beam_effect_id
	local beam_resolved, beam_effect_name = self._visual_loadout_extension:resolve_gear_particle(BEAM_PARTICLE_ALIAS, _external_properties)

	if not beam_effect_id and beam_has_space_to_show then
		if beam_resolved then
			beam_effect_id = World.create_particles(world, beam_effect_name, spawn_pos)

			if in_first_person then
				World.set_particles_use_custom_fov(world, beam_effect_id, true)
			end

			self._beam_effect_id = beam_effect_id
		end
	elseif beam_effect_id and not beam_has_space_to_show then
		self:_destroy_main_beam_effect()

		beam_effect_id = nil
	end

	if beam_effect_id then
		local variable_index = World.find_particles_variable(world, beam_effect_name, BEAM_HIT_DISTANCE_PARTICLE_VARIABLE_NAME)

		World.set_particles_variable(world, beam_effect_id, variable_index, Vector3(length, BEAM_PARTICLE_Y_Z, BEAM_PARTICLE_Y_Z))

		local billboard_length = math.min(length, max_billboard_range)
		local billboard_width = in_first_person and BEAM_BILLBOARD_PARTICLE_X_1P or BEAM_BILLBOARD_PARTICLE_X_3P
		local billboard_variable_index = World.find_particles_variable(world, beam_effect_name, BEAM_BILLBOARD_DISTANCE_PARTICLE_VARIABLE_NAME)

		World.set_particles_variable(world, beam_effect_id, billboard_variable_index, Vector3(billboard_width, billboard_length, 0))

		local rotation_to_use = Quaternion.lerp(muzzle_rotation, rotation, closeness_fraction)

		World.move_particles(world, beam_effect_id, muzzle_spawner_position, rotation_to_use)

		local opacity_lerp_t = math.clamp01(time_in_action / BEAM_OPACITY_FADE_IN_TIME)
		local opacity = math.lerp(BEAM_OPACITY_MIN, BEAM_OPACITY_MAX, math.ease_in_sine(opacity_lerp_t))

		World.set_particles_material_scalar(world, beam_effect_id, BEAM_OPACITY_CLOUD_NAME, BEAM_OPACITY_MATERIAL_VARIABLE_NAME, opacity)
	end

	local beam_muzzle_unit = self._beam_muzzle_unit

	if not beam_muzzle_unit and beam_has_space_to_show then
		beam_muzzle_unit = World.spawn_unit_ex(world, in_first_person and BEAM_MUZZLE_UNIT_NAME_1P or BEAM_MUZZLE_UNIT_NAME_3P, nil, spawn_pos)

		Unit.set_shader_pass_flag_for_meshes_in_unit_and_childs(beam_muzzle_unit, "custom_fov", in_first_person)

		self._beam_muzzle_unit = beam_muzzle_unit
	elseif beam_muzzle_unit and not beam_has_space_to_show then
		self:_destroy_beam_muzzle_unit()

		beam_muzzle_unit = nil
	end

	local BEAM_MUZZLE_Y_SCALE = 1.3
	local BEAM_MUZZLE_X_Z_SCALE = 1.15
	local BEAM_MUZZLE_Y_GROWTH_DURATION = 0.15
	local BEAM_MUZZLE_X_Z_GROWTH_DURATION = 0.15

	if beam_muzzle_unit then
		local scale_lerp_y_t = math.clamp01(time_in_action / BEAM_MUZZLE_Y_GROWTH_DURATION)
		local scale_lerp_x_z_t = math.clamp01(time_in_action / BEAM_MUZZLE_X_Z_GROWTH_DURATION)
		local scale_y = math.lerp(0, BEAM_MUZZLE_Y_SCALE, math.ease_out_exp(scale_lerp_y_t))
		local scale_x_z = math.lerp(0, BEAM_MUZZLE_X_Z_SCALE, math.ease_out_back(scale_lerp_x_z_t))
		local rotation_to_use = Quaternion.lerp(muzzle_rotation, rotation, closeness_fraction)
		local pose = Matrix4x4.from_quaternion_position_scale(rotation_to_use, muzzle_spawner_position, Vector3(scale_x_z, scale_y, scale_x_z))

		Unit.set_local_pose(beam_muzzle_unit, 1, pose)
		World.update_unit(world, beam_muzzle_unit)

		if not DEDICATED_SERVER and in_first_person and not is_husk then
			Unit.set_scalar_for_materials(beam_muzzle_unit, MUZZLE_CLOSENESS_SCALING_MATERIAL_VARIABLE_NAME, closeness_fraction, true)
		end
	end

	_external_properties.camera_mode = self._is_in_first_person and "first_person" or "third_person"

	local beam_muzzle_effect_id = self._beam_muzzle_effect_id
	local beam_muzzle_resolved, beam_muzzle_effect_name = self._visual_loadout_extension:resolve_gear_particle(BEAM_MUZZLE_PARTICLE_ALIAS, _external_properties)

	if not beam_muzzle_effect_id and beam_has_space_to_show then
		if beam_muzzle_resolved then
			beam_muzzle_effect_id = World.create_particles(world, beam_muzzle_effect_name, spawn_pos)

			if in_first_person then
				World.set_particles_use_custom_fov(world, beam_muzzle_effect_id, true)
			end

			self._beam_muzzle_effect_id = beam_muzzle_effect_id
		end
	elseif beam_muzzle_effect_id and not beam_has_space_to_show then
		self:_destroy_muzzle_effect()

		beam_muzzle_effect_id = nil
	end

	if beam_muzzle_effect_id then
		local variable_index = World.find_particles_variable(world, beam_muzzle_effect_name, BEAM_HIT_DISTANCE_PARTICLE_VARIABLE_NAME)

		World.set_particles_variable(world, beam_muzzle_effect_id, variable_index, Vector3(BEAM_MUZZLE_X, BEAM_MUZZLE_Y_Z, BEAM_MUZZLE_Y_Z))

		local billboard_length = math.min(length, max_billboard_range)
		local billboard_width = in_first_person and BEAM_BILLBOARD_PARTICLE_X_1P or BEAM_BILLBOARD_PARTICLE_X_3P
		local billboard_variable_index = World.find_particles_variable(world, beam_effect_name, BEAM_BILLBOARD_DISTANCE_PARTICLE_VARIABLE_NAME)

		World.set_particles_variable(world, beam_effect_id, billboard_variable_index, Vector3(billboard_width, billboard_length, 0))

		local rotation_to_use = Quaternion.lerp(muzzle_rotation, rotation, closeness_fraction)

		World.move_particles(world, beam_muzzle_effect_id, muzzle_spawner_position, rotation_to_use)

		if in_first_person and not is_husk then
			local close_distance_variable_index = World.find_particles_variable(world, beam_muzzle_effect_name, CLOSE_DISTANCE_DISTANCE_PARTICLE_VARIABLE_NAME)

			World.set_particles_variable(world, beam_muzzle_effect_id, close_distance_variable_index, Vector3(closeness_fraction, 0, 0))
		end
	end

	local old_proximity_playing_id = self._proximity_playing_id

	if not old_proximity_playing_id then
		local should_play_husk_effect = self._fx_extension:should_play_husk_effect()
		local resolved, event_name, resolved_stop, stop_event_name = self._visual_loadout_extension:resolve_looping_gear_sound(PROXIMITY_LOOPING_SOUND_ALIAS, should_play_husk_effect, _external_properties)

		if resolved then
			local playing_id = WwiseWorld.trigger_resource_event(wwise_world, event_name, self._proximity_source_id)

			self._proximity_playing_id = playing_id

			if resolved_stop then
				self._proximity_stop_event_name = stop_event_name
			end
		end
	end

	return math.clamp(length, 0, max_range)
end

function _create_impact_vfx(world, in_first_person, visual_loadout_extension, impact_effect_ids, impact_effect_variables_indices, impact_type, wanted_impact_type)
	local impact_type_matches = impact_type == wanted_impact_type
	local old_impact_effect_id = impact_effect_ids[impact_type]

	if not old_impact_effect_id and impact_type_matches then
		local resolved, effect_name = visual_loadout_extension:resolve_gear_particle(IMPACT_LOOPING_PARTICLE_ALIAS[impact_type], _external_properties)

		if resolved then
			local effect_id = World.create_particles(world, effect_name, SPAWN_POS:unbox())
			local variable_index = World.find_particles_variable(world, effect_name, IMPACT_INTENSITY_VARIABLE_NAME)

			if in_first_person then
				World.set_particles_use_custom_fov(world, effect_id, true)
			end

			impact_effect_ids[impact_type] = effect_id
			impact_effect_variables_indices[impact_type] = variable_index
		end
	elseif old_impact_effect_id and not impact_type_matches then
		_stop_impact_vfx(world, impact_effect_ids, impact_effect_variables_indices, impact_type, false)
	end
end

function _create_impact_sfx(wwise_world, fx_extension, visual_loadout_extension, impact_source_id, impact_playing_ids, impact_stop_event_names, impact_type, wanted_impact_type)
	local impact_type_matches = impact_type == wanted_impact_type
	local old_impact_playing_ids = impact_playing_ids[impact_type]

	if not old_impact_playing_ids and impact_type_matches then
		local should_play_husk_effect = fx_extension:should_play_husk_effect()
		local resolved, event_name, resolved_stop, stop_event_name = visual_loadout_extension:resolve_looping_gear_sound(IMPACT_LOOPING_SOUND_ALIAS[impact_type], should_play_husk_effect, _external_properties)

		if resolved then
			local playing_id = WwiseWorld.trigger_resource_event(wwise_world, event_name, impact_source_id)

			impact_playing_ids[impact_type] = playing_id

			if resolved_stop then
				impact_stop_event_names[impact_type] = stop_event_name
			end
		end
	elseif old_impact_playing_ids and not impact_type_matches then
		_stop_impact_sfx(wwise_world, impact_source_id, impact_playing_ids, impact_stop_event_names, impact_type, false)
	end
end

MeltagunBeamEffects._update_impact_effects = function (self, world, wwise_world, meltagun_beam_fx, beam_length, max_range)
	local in_front_data = self._in_front_data
	local position_valid = in_front_data.stop

	if not position_valid then
		self:_stop_impact_effects(false)

		return
	end

	local fx_extension = self._fx_extension
	local visual_loadout_extension = self._visual_loadout_extension
	local wanted_impact_type = in_front_data.impact_type
	local in_first_person = self._is_in_first_person
	local impact_effect_ids = self._impact_effect_ids
	local impact_effect_variables_indices = self._impact_effect_variables_indices

	_create_impact_vfx(world, in_first_person, visual_loadout_extension, impact_effect_ids, impact_effect_variables_indices, IMPACT_TYPES.minion, wanted_impact_type)
	_create_impact_vfx(world, in_first_person, visual_loadout_extension, impact_effect_ids, impact_effect_variables_indices, IMPACT_TYPES.surface, wanted_impact_type)

	local impact_source_id = self._impact_source_id
	local impact_playing_ids = self._impact_playing_ids
	local impact_stop_event_names = self._impact_stop_event_names

	_create_impact_sfx(wwise_world, fx_extension, visual_loadout_extension, impact_source_id, impact_playing_ids, impact_stop_event_names, IMPACT_TYPES.minion, wanted_impact_type)
	_create_impact_sfx(wwise_world, fx_extension, visual_loadout_extension, impact_source_id, impact_playing_ids, impact_stop_event_names, IMPACT_TYPES.surface, wanted_impact_type)
end

function _move_impact_vfx(world, impact_effect_ids, impact_effect_variables_indices, position_valid, target_position, target_normal, impact_type, beam_length, max_range)
	local impact_effect_id = impact_effect_ids[impact_type]

	if impact_effect_id then
		local adjusted_max_range = max_range * MAX_IMPACT_INTENSITY_DISTANCE_SCALE
		local lerp_t = math.ease_out_quad(math.max(0, beam_length - adjusted_max_range) / (max_range - adjusted_max_range))
		local intensity = beam_length <= adjusted_max_range and 1 or math.lerp(MAX_IMPACT_INTENSITY_DISTANCE_SCALE, 0, lerp_t)
		local variable_index = impact_effect_variables_indices[impact_type]

		if variable_index then
			World.set_particles_variable(world, impact_effect_id, variable_index, Vector3(intensity, intensity, intensity))
		end

		for ii = 1, NUM_IMPACT_MATERIAL_VARIABLE_CLOUD_NAMES do
			local cloud_name = IMPACT_MATERIAL_VARIABLE_CLOUD_NAMES[ii]

			World.set_particles_material_scalar(world, impact_effect_id, cloud_name, IMPACT_MATERIAL_VARIABLE_NAME, intensity)
		end

		if position_valid then
			World.move_particles(world, impact_effect_id, target_position, Quaternion.look(target_normal, Vector3.up()))
		else
			World.move_particles(world, impact_effect_id, SPAWN_POS:unbox())
		end
	end
end

MeltagunBeamEffects._update_moving_effect_positions = function (self, beam_length, max_range)
	local in_front_data = self._in_front_data
	local world = self._world
	local wwise_world = self._wwise_world
	local impact_effect_ids = self._impact_effect_ids
	local impact_effect_variables_indices = self._impact_effect_variables_indices
	local position_valid = in_front_data.stop
	local wanted_target_position = self._current_end_position:unbox()
	local target_normal = in_front_data.stop_normal

	_move_impact_vfx(world, impact_effect_ids, impact_effect_variables_indices, position_valid, wanted_target_position, target_normal, IMPACT_TYPES.minion, beam_length, max_range)
	_move_impact_vfx(world, impact_effect_ids, impact_effect_variables_indices, position_valid, wanted_target_position, target_normal, IMPACT_TYPES.surface, beam_length, max_range)

	local impact_source_id = self._impact_source_id

	if impact_source_id then
		local source_position = position_valid and wanted_target_position or self._last_valid_target_position:unbox()

		WwiseWorld.set_source_position(wwise_world, impact_source_id, source_position)

		local minion_armor = in_front_data.minion_armor
		local surface_material = in_front_data.surface_material

		if minion_armor then
			WwiseWorld.set_switch(wwise_world, MINION_ARMOR_SWITCH_GROUP, minion_armor, impact_source_id)
		elseif surface_material then
			WwiseWorld.set_switch(wwise_world, SURFACE_MATERIAL_SWITCH_GROUP, surface_material, impact_source_id)
		end
	end

	local from_unit, from_node = self._fx_extension:vfx_spawner_unit_and_node(self._muzzle_fx_source, nil)
	local spawner_position = Unit.world_position(from_unit, from_node)
	local end_position = position_valid and self._action_module_position_finder_component.very_low_precision_position or spawner_position + Quaternion.forward(Unit.world_rotation(from_unit, from_node)) * max_range
	local player = Managers.player:local_player(1)
	local sound_position

	if player then
		local camera_position = Managers.state.camera:camera_position(player.viewport_name)

		sound_position = _closest_point_on_line(camera_position, self._is_local_unit, spawner_position, end_position)
	else
		sound_position = SPAWN_POS:unbox()
	end

	WwiseWorld.set_source_position(self._wwise_world, self._proximity_source_id, sound_position)
end

MeltagunBeamEffects._destroy_main_beam_unit = function (self)
	if self._beam_unit then
		World.destroy_unit(self._world, self._beam_unit)

		self._beam_unit = nil
	end
end

MeltagunBeamEffects._destroy_beam_muzzle_unit = function (self)
	if self._beam_muzzle_unit then
		World.destroy_unit(self._world, self._beam_muzzle_unit)

		self._beam_muzzle_unit = nil
	end
end

MeltagunBeamEffects._destroy_main_beam_effect = function (self)
	if self._beam_effect_id then
		World.destroy_particles(self._world, self._beam_effect_id)

		self._beam_effect_id = nil
	end
end

MeltagunBeamEffects._destroy_muzzle_effect = function (self)
	if self._beam_muzzle_effect_id then
		World.destroy_particles(self._world, self._beam_muzzle_effect_id)

		self._beam_muzzle_effect_id = nil
	end
end

MeltagunBeamEffects._destroy_beam_effects = function (self)
	self:_destroy_main_beam_unit()
	self:_destroy_beam_muzzle_unit()
	self:_destroy_main_beam_effect()
	self:_destroy_muzzle_effect()

	if self._proximity_playing_id then
		local wwise_world = self._wwise_world
		local stop_event = self._proximity_stop_event_name

		if stop_event then
			WwiseWorld.trigger_resource_event(wwise_world, stop_event, self._proximity_source_id)

			self._proximity_stop_event_name = nil
		else
			WwiseWorld.stop_event(wwise_world, self._proximity_playing_id)
		end

		self._proximity_playing_id = nil
	end
end

function _stop_impact_vfx(world, impact_effect_ids, impact_effect_variables_indices, impact_type, destroy)
	local impact_effect_id = impact_effect_ids[impact_type]

	if impact_effect_id then
		if destroy then
			World.destroy_particles(world, impact_effect_id)

			impact_effect_ids[impact_type] = nil
			impact_effect_variables_indices[impact_type] = nil
		else
			World.stop_spawning_particles(world, impact_effect_id)

			impact_effect_ids[impact_type] = nil
			impact_effect_variables_indices[impact_type] = nil
		end
	end
end

function _stop_impact_sfx(wwise_world, impact_source_id, impact_playing_ids, impact_stop_event_names, impact_type, force_stop)
	local old_impact_playing_ids = impact_playing_ids[impact_type]

	if old_impact_playing_ids and not force_stop then
		local stop_event_name = impact_stop_event_names[impact_type]

		if stop_event_name and not force_stop then
			WwiseWorld.trigger_resource_event(wwise_world, stop_event_name, impact_source_id)

			impact_stop_event_names[impact_type] = nil
		else
			WwiseWorld.stop_event(wwise_world, old_impact_playing_ids)
		end

		impact_playing_ids[impact_type] = nil
	end
end

MeltagunBeamEffects._stop_impact_effects = function (self, destroy)
	local world = self._world
	local wwise_world = self._wwise_world
	local impact_effect_ids = self._impact_effect_ids
	local impact_effect_variables_indices = self._impact_effect_variables_indices
	local impact_playing_ids = self._impact_playing_ids
	local impact_stop_event_names = self._impact_stop_event_names
	local impact_source_id = self._impact_source_id

	_stop_impact_vfx(world, impact_effect_ids, impact_effect_variables_indices, IMPACT_TYPES.minion, destroy)
	_stop_impact_vfx(world, impact_effect_ids, impact_effect_variables_indices, IMPACT_TYPES.surface, destroy)
	_stop_impact_sfx(wwise_world, impact_source_id, impact_playing_ids, impact_stop_event_names, IMPACT_TYPES.minion, destroy)
	_stop_impact_sfx(wwise_world, impact_source_id, impact_playing_ids, impact_stop_event_names, IMPACT_TYPES.surface, destroy)
end

function _closest_point_on_line(player_position, is_local_unit, start_position, end_position)
	if is_local_unit then
		return start_position
	end

	local closest_point = Geometry.closest_point_on_line(player_position, start_position, end_position)

	return closest_point
end

function _do_raycast(physics_world, is_server, is_local_unit, player, position, direction, max_range)
	local rewind_ms = LagCompensation.rewind_miliseconds(is_server, is_local_unit, player)
	local hits = HitScan.raycast(physics_world, position, direction, max_range, nil, "filter_player_character_shooting_raycast", rewind_ms)

	return hits
end

local GROUND_SAMPLE_RANGE = 1

function _query_surface_material(target_position, direction)
	local from = target_position - direction * GROUND_SAMPLE_RANGE
	local to = target_position + direction * GROUND_SAMPLE_RANGE
	local _, material, position, _, _, _ = MaterialQuery.query_material(from, to, "meltagun_effects")

	return material
end

implements(MeltagunBeamEffects, WieldableSlotScriptInterface)

return MeltagunBeamEffects
