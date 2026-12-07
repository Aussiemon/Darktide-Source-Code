-- chunkname: @scripts/extension_systems/behavior/nodes/actions/bt_spewer_vomit_action.lua

require("scripts/extension_systems/behavior/nodes/bt_node")

local AttackIntensity = require("scripts/utilities/attack_intensity")
local AttackSettings = require("scripts/settings/damage/attack_settings")
local Blackboard = require("scripts/extension_systems/blackboard/utilities/blackboard")
local ChaosPoxwalkerSpewerSettings = require("scripts/settings/specials/chaos_poxwalker_spewer_settings")
local Dodge = require("scripts/extension_systems/character_state_machine/character_states/utilities/dodge")
local EffectTemplates = require("scripts/settings/fx/effect_templates")
local HitScan = require("scripts/utilities/attack/hit_scan")
local LiquidArea = require("scripts/extension_systems/liquid_area/utilities/liquid_area")
local LiquidAreaTemplates = require("scripts/settings/liquid_area/liquid_area_templates")
local MinionMovement = require("scripts/utilities/minion_movement")
local MinionPerception = require("scripts/utilities/minion_perception")
local SpewerVomitCone = require("scripts/utilities/spewer_vomit_cone")
local Vo = require("scripts/utilities/vo")
local attack_types = AttackSettings.attack_types
local STATES = ChaosPoxwalkerSpewerSettings.states
local LIQUID = ChaosPoxwalkerSpewerSettings.liquid
local LIQUID_AREA_TEMPLATE = LiquidAreaTemplates[LIQUID.area_template_name]
local BtSpewerVomitAction = class("BtSpewerVomitAction", "BtNode")
local TORSO_HEIGHT = 1
local POINT_BLANK_DISTANCE_SQ = 1
local POINT_BLANK_MIN_DOT = 0
local SWEEP_OVERSHOOT = 0.5
local INDEX_ACTOR = 4
local WINDUP_REPATH_MOVE_SQ = 1
local LIQUID_POSITION_Z_OFFSET = 0.5

BtSpewerVomitAction.init_values = function (self, blackboard)
	local vomit_component = Blackboard.write_component(blackboard, "vomit")

	vomit_component.vomit_cooldown = 0
end

BtSpewerVomitAction.enter = function (self, unit, breed, blackboard, scratchpad, action_data, t)
	local behavior_component = Blackboard.write_component(blackboard, "behavior")

	behavior_component.move_state = "attacking"
	scratchpad.behavior_component = behavior_component

	local perception_component = Blackboard.write_component(blackboard, "perception")

	scratchpad.perception_component = perception_component

	local aim_component = Blackboard.write_component(blackboard, "aim")

	aim_component.controlled_aiming = true
	scratchpad.aim_component = aim_component

	local spawn_component = blackboard.spawn

	scratchpad.spawn_component = spawn_component
	scratchpad.physics_world = spawn_component.physics_world
	scratchpad.world = spawn_component.world

	local locomotion_extension = ScriptUnit.extension(unit, "locomotion_system")

	scratchpad.locomotion_extension = locomotion_extension

	local navigation_extension = ScriptUnit.extension(unit, "navigation_system")

	scratchpad.navigation_extension = navigation_extension
	scratchpad.nav_world = navigation_extension:nav_world()

	local rotation_speed = action_data.rotation_speed

	if rotation_speed then
		scratchpad.original_rotation_speed = locomotion_extension:rotation_speed()

		locomotion_extension:set_rotation_speed(rotation_speed)
	end

	scratchpad.breed = breed
	scratchpad.side_system = Managers.state.extension:system("side_system")
	scratchpad.force_field_system = Managers.state.extension:system("force_field_system")
	scratchpad.from_node = Unit.node(unit, action_data.from_node)
	scratchpad.hit_units = {}
	scratchpad.spew_direction = Vector3Box()
	scratchpad.phase = "windup"
	scratchpad.spew_start_t = t + action_data.windup_duration
	scratchpad.aim_lock_t = scratchpad.spew_start_t - action_data.aim_lock_duration
	scratchpad.locked_aim_position = Vector3Box()
	scratchpad.is_aim_locked = false

	local perception_target_distance = perception_component.target_distance
	local is_moving_vomit = perception_target_distance and perception_target_distance > action_data.still_vomit_distance

	scratchpad.is_moving_vomit = is_moving_vomit

	local animation_extension = ScriptUnit.extension(unit, "animation_system")

	scratchpad.animation_extension = animation_extension

	local anim_event = is_moving_vomit and action_data.moving_anim_event or action_data.still_anim_event

	animation_extension:anim_event(anim_event)

	if is_moving_vomit then
		navigation_extension:set_enabled(true, action_data.moving_windup_speed)

		scratchpad.enabled_navigation = true

		MinionMovement.set_anim_driven(scratchpad, true)

		scratchpad.windup_destination = Vector3Box()

		local target_unit = perception_component.target_unit
		local target_position = POSITION_LOOKUP[target_unit]

		if target_position then
			navigation_extension:move_to(target_position)
			scratchpad.windup_destination:store(target_position)
		end
	end

	local vo_event = action_data.vo_event

	if vo_event then
		Vo.enemy_generic_vo_event(unit, vo_event, breed.name)
	end

	MinionPerception.set_target_lock(unit, perception_component, true)
	self:_set_game_object_field(scratchpad, "state", STATES.aiming)

	local fx_system = Managers.state.extension:system("fx_system")

	scratchpad.fx_system = fx_system

	local effect_template = EffectTemplates[action_data.effect_template_name]

	scratchpad.effect_id = fx_system:start_template_effect(effect_template, unit)
end

BtSpewerVomitAction.leave = function (self, unit, breed, blackboard, scratchpad, action_data, t, reason, destroy)
	local effect_id = scratchpad.effect_id

	if effect_id then
		scratchpad.fx_system:stop_template_effect(effect_id)

		scratchpad.effect_id = nil
	end

	self:_set_game_object_field(scratchpad, "state", STATES.passive)

	local liquid_paint_id = scratchpad.liquid_paint_id

	if liquid_paint_id then
		LiquidArea.stop_paint(liquid_paint_id)

		scratchpad.liquid_paint_id = nil
	end

	scratchpad.aim_component.controlled_aiming = false
	scratchpad.behavior_component.move_state = "idle"

	MinionPerception.set_target_lock(unit, scratchpad.perception_component, false)

	if scratchpad.is_moving_vomit then
		scratchpad.navigation_extension:stop()
		MinionMovement.set_anim_driven(scratchpad, false)

		scratchpad.is_moving_vomit = false
	end

	if scratchpad.enabled_navigation then
		scratchpad.navigation_extension:set_enabled(false)

		scratchpad.enabled_navigation = nil
	end

	local original_rotation_speed = scratchpad.original_rotation_speed

	if original_rotation_speed then
		scratchpad.locomotion_extension:set_rotation_speed(original_rotation_speed)
	end
end

BtSpewerVomitAction.run = function (self, unit, breed, blackboard, scratchpad, action_data, dt, t)
	if scratchpad.phase == "windup" then
		self:_update_windup(unit, scratchpad, action_data, dt, t)

		if t >= scratchpad.spew_start_t then
			self:_start_spewing(unit, scratchpad, action_data, t)
		end

		return "running"
	end

	local spew_direction = scratchpad.spew_direction:unbox()

	self:_rotate_towards_direction(unit, scratchpad, action_data, spew_direction)
	self:_update_stream_fx(unit, scratchpad, action_data, spew_direction)

	if t >= scratchpad.next_hit_t then
		self:_hit_cone(unit, scratchpad, action_data, spew_direction, t)

		scratchpad.next_hit_t = t + action_data.hit_frequency
	end

	self:_update_liquid(unit, scratchpad, action_data, spew_direction, t)

	if scratchpad.aoe_bot_threat_t and t >= scratchpad.aoe_bot_threat_t then
		self:_create_aoe_bot_threat(unit, action_data, spew_direction)

		scratchpad.aoe_bot_threat_t = nil
	end

	if t >= scratchpad.spew_end_t then
		return "done"
	end

	return "running"
end

BtSpewerVomitAction._aim_target_position = function (self, scratchpad, t)
	if scratchpad.is_aim_locked then
		return scratchpad.locked_aim_position:unbox()
	end

	local target_position = POSITION_LOOKUP[scratchpad.perception_component.target_unit]

	if target_position and t >= scratchpad.aim_lock_t then
		scratchpad.locked_aim_position:store(target_position)

		scratchpad.is_aim_locked = true
	end

	return target_position
end

BtSpewerVomitAction._update_windup = function (self, unit, scratchpad, action_data, dt, t)
	local target_position = self:_aim_target_position(scratchpad, t)

	if not target_position then
		return
	end

	local flat_to_target = Vector3.flat(target_position - POSITION_LOOKUP[unit])

	if Vector3.length_squared(flat_to_target) > 0.0001 then
		self:_rotate_towards_direction(unit, scratchpad, action_data, Vector3.normalize(flat_to_target))
	end

	if scratchpad.is_moving_vomit then
		local navigation_extension = scratchpad.navigation_extension
		local last_destination = scratchpad.windup_destination:unbox()

		if Vector3.distance_squared(target_position, last_destination) > WINDUP_REPATH_MOVE_SQ then
			navigation_extension:move_to(target_position)
			scratchpad.windup_destination:store(target_position)
		end

		MinionMovement.apply_animation_wanted_movement_speed(unit, navigation_extension, dt)
	end

	scratchpad.aim_component.controlled_aim_position:store(target_position + Vector3(0, 0, TORSO_HEIGHT))
end

BtSpewerVomitAction._start_spewing = function (self, unit, scratchpad, action_data, t)
	local self_position = POSITION_LOOKUP[unit]
	local target_unit = scratchpad.perception_component.target_unit
	local target_position = self:_aim_target_position(scratchpad, t)
	local flat_to_target = target_position and Vector3.flat(target_position - self_position)
	local spew_direction

	if flat_to_target and Vector3.length_squared(flat_to_target) > 0.0001 then
		spew_direction = Vector3.normalize(flat_to_target)
	else
		spew_direction = Vector3.normalize(Vector3.flat(Quaternion.forward(Unit.local_rotation(unit, 1))))
	end

	scratchpad.spew_direction:store(spew_direction)

	if scratchpad.is_moving_vomit then
		scratchpad.navigation_extension:stop()
		MinionMovement.set_anim_driven(scratchpad, false)

		scratchpad.is_moving_vomit = false
	end

	scratchpad.phase = "spewing"
	scratchpad.spew_end_t = t + action_data.spew_duration
	scratchpad.next_hit_t = t
	scratchpad.liquid_paint_id = LiquidArea.start_paint()
	scratchpad.liquid_start_t = t
	scratchpad.next_liquid_row_distance = LIQUID.start_distance

	local aoe_bot_threat_timing = action_data.aoe_bot_threat_timing

	scratchpad.aoe_bot_threat_t = aoe_bot_threat_timing and t + aoe_bot_threat_timing

	local attack_intensities = action_data.attack_intensities

	if attack_intensities and HEALTH_ALIVE[target_unit] then
		AttackIntensity.add_intensity(target_unit, attack_intensities)
		AttackIntensity.set_attacked(target_unit)
	end

	self:_update_stream_fx(unit, scratchpad, action_data, spew_direction)
	self:_set_game_object_field(scratchpad, "state", STATES.shooting)
end

BtSpewerVomitAction._rotate_towards_direction = function (self, unit, scratchpad, action_data, flat_direction)
	if action_data.ground_normal_rotation then
		MinionMovement.update_ground_normal_rotation(unit, scratchpad, flat_direction)
	else
		scratchpad.locomotion_extension:set_wanted_rotation(Quaternion.look(flat_direction))
	end
end

local function _clamp_network_position(position)
	local network_min, network_max = NetworkConstants.min_position, NetworkConstants.max_position

	position[1] = math.clamp(position[1], network_min, network_max)
	position[2] = math.clamp(position[2], network_min, network_max)
	position[3] = math.clamp(position[3], network_min, network_max)

	return position
end

BtSpewerVomitAction._update_stream_fx = function (self, unit, scratchpad, action_data, spew_direction)
	local from_position = Unit.world_position(unit, scratchpad.from_node)
	local aim_position = _clamp_network_position(from_position + spew_direction * action_data.cone.range)

	self:_set_game_object_field(scratchpad, "aim_position", aim_position)
	scratchpad.aim_component.controlled_aim_position:store(aim_position)
end

BtSpewerVomitAction._hit_cone = function (self, unit, scratchpad, action_data, spew_direction, t)
	local cone = action_data.cone
	local range_sq = cone.range * cone.range
	local min_dot = math.cos(math.rad(cone.half_angle))
	local dodge_min_dot = math.cos(math.rad(cone.dodge_half_angle))
	local max_height_difference = cone.max_height_difference
	local self_position = POSITION_LOOKUP[unit]
	local from_position = Unit.world_position(unit, scratchpad.from_node)
	local physics_world = scratchpad.physics_world
	local force_field_system = scratchpad.force_field_system
	local side = scratchpad.side_system.side_by_unit[unit]
	local enemy_player_units = side.valid_enemy_player_units

	for i = 1, #enemy_player_units do
		repeat
			local target_unit = enemy_player_units[i]
			local target_position = POSITION_LOOKUP[target_unit]
			local flat_to_target = Vector3.flat(target_position - self_position)
			local flat_distance_sq = Vector3.length_squared(flat_to_target)
			local within_height = max_height_difference >= math.abs(target_position.z - self_position.z)

			if range_sq < flat_distance_sq or not within_height then
				break
			end

			local required_dot

			if flat_distance_sq <= POINT_BLANK_DISTANCE_SQ then
				required_dot = POINT_BLANK_MIN_DOT
			else
				local is_dodging = Dodge.is_dodging(target_unit, attack_types.ranged)

				required_dot = is_dodging and dodge_min_dot or min_dot
			end

			local dot = flat_distance_sq > 0.0001 and Vector3.dot(spew_direction, Vector3.normalize(flat_to_target)) or 1

			if dot < required_dot then
				break
			end

			local to_torso = target_position + Vector3(0, 0, TORSO_HEIGHT) - from_position
			local distance = Vector3.length(to_torso)
			local direction = distance > 0.0001 and Vector3.normalize(to_torso) or spew_direction
			local reach = SpewerVomitCone.reach(physics_world, force_field_system, from_position, direction, distance)

			if reach < distance then
				break
			end

			self:_damage_target(unit, scratchpad, action_data, target_unit, from_position, direction, distance)
			self:_apply_on_hit_buff(unit, scratchpad, action_data, target_unit, t)
		until true
	end
end

BtSpewerVomitAction._update_liquid = function (self, unit, scratchpad, action_data, spew_direction, t)
	local next_row_distance = scratchpad.next_liquid_row_distance
	local max_distance = action_data.cone.range
	local travelled_distance = (t - scratchpad.liquid_start_t) * LIQUID.place_timing_speed

	if max_distance < next_row_distance or travelled_distance < next_row_distance then
		return
	end

	local from_position = Unit.world_position(unit, scratchpad.from_node)
	local row_spacing = LIQUID.sample_spacing

	while next_row_distance <= max_distance and next_row_distance <= travelled_distance do
		self:_paint_liquid_row(unit, scratchpad, action_data, from_position, spew_direction, next_row_distance)

		next_row_distance = next_row_distance + row_spacing
	end

	scratchpad.next_liquid_row_distance = next_row_distance
end

BtSpewerVomitAction._paint_liquid_row = function (self, unit, scratchpad, action_data, from_position, spew_direction, row_distance)
	local spacing = LIQUID.sample_spacing
	local half_width = row_distance * math.tan(math.rad(action_data.cone.half_angle))
	local num_side_samples = math.floor(half_width / spacing)
	local right = Vector3.cross(spew_direction, Vector3.up())
	local physics_world, force_field_system = scratchpad.physics_world, scratchpad.force_field_system
	local nav_world = scratchpad.nav_world
	local liquid_paint_id = scratchpad.liquid_paint_id
	local side = scratchpad.side_system.side_by_unit[unit]
	local source_side = side and side:name()
	local allow_liquid_unit_creation = true
	local not_on_other_liquids = true

	for i = -num_side_samples, num_side_samples do
		local to_sample = spew_direction * row_distance + right * (i * spacing)
		local sample_distance = Vector3.length(to_sample)
		local sample_direction = Vector3.normalize(to_sample)
		local reach = SpewerVomitCone.reach(physics_world, force_field_system, from_position, sample_direction, sample_distance)
		local ground_position = sample_distance <= reach and SpewerVomitCone.ground_below(from_position + to_sample)

		if ground_position then
			local liquid_position = ground_position + Vector3.up() * LIQUID_POSITION_Z_OFFSET

			LiquidArea.paint(liquid_paint_id, LIQUID.max_paint_distance, liquid_position, nav_world, LIQUID_AREA_TEMPLATE, allow_liquid_unit_creation, LIQUID.brush_size, not_on_other_liquids, unit, nil, source_side)
		end
	end
end

local CONE_HITS = {}
local IMPACT_FX_DATA = {}

BtSpewerVomitAction._damage_target = function (self, unit, scratchpad, action_data, target_unit, from_position, direction, distance)
	local physics_world = scratchpad.physics_world
	local sweep_distance = distance + SWEEP_OVERSHOOT
	local collision_filter = action_data.collision_filter
	local sweep_radius = action_data.cone.sweep_radius
	local hits = HitScan.sphere_sweep(physics_world, from_position, direction, sweep_distance, "dynamics", collision_filter, nil, sweep_radius)

	if not hits then
		return
	end

	local target_hit

	for i = 1, #hits do
		local hit = hits[i]
		local hit_actor = hit.actor or hit[INDEX_ACTOR]

		if Actor.unit(hit_actor) == target_unit then
			target_hit = hit

			break
		end
	end

	if not target_hit then
		return
	end

	local power_level = Managers.state.difficulty:get_minion_attack_power_level(scratchpad.breed, "ranged")
	local charge_level = 1
	local shoot_template = action_data.shoot_template

	CONE_HITS[1] = target_hit

	HitScan.process_hits(true, scratchpad.world, physics_world, unit, shoot_template, CONE_HITS, from_position, direction, power_level, charge_level, IMPACT_FX_DATA, sweep_distance)
	table.clear(CONE_HITS)
end

BtSpewerVomitAction._apply_on_hit_buff = function (self, unit, scratchpad, action_data, target_unit, t)
	local on_hit_buff = action_data.on_hit_buff
	local hit_units = scratchpad.hit_units

	if not on_hit_buff or hit_units[target_unit] then
		return
	end

	hit_units[target_unit] = true

	local buff_extension = ScriptUnit.has_extension(target_unit, "buff_system")

	if buff_extension then
		buff_extension:add_internally_controlled_buff(on_hit_buff, t, "owner_unit", unit)
	end
end

BtSpewerVomitAction._create_aoe_bot_threat = function (self, unit, action_data, spew_direction)
	local cone_center = POSITION_LOOKUP[unit] + spew_direction * (action_data.cone.range * 0.5)
	local size = action_data.aoe_bot_threat_size:unbox()
	local rotation = Quaternion.look(spew_direction)
	local duration = action_data.aoe_bot_threat_duration
	local side_system = Managers.state.extension:system("side_system")
	local side = side_system.side_by_unit[unit]
	local enemy_sides = side:relation_sides("enemy")
	local group_system = Managers.state.extension:system("group_system")
	local bot_groups = group_system:bot_groups_from_sides(enemy_sides)

	for i = 1, #bot_groups do
		bot_groups[i]:aoe_threat_created(cone_center, "oobb", size, rotation, duration)
	end
end

BtSpewerVomitAction._set_game_object_field = function (self, scratchpad, key, value)
	local spawn_component = scratchpad.spawn_component

	GameSession.set_game_object_field(spawn_component.game_session, spawn_component.game_object_id, key, value)
end

return BtSpewerVomitAction
