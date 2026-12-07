-- chunkname: @scripts/extension_systems/weapon/actions/action_place_predicted_unit.lua

require("scripts/extension_systems/weapon/actions/action_weapon_base")

local ActionUtility = require("scripts/extension_systems/weapon/actions/utilities/action_utility")
local ShoutAbility = require("scripts/extension_systems/ability/utilities/shout_ability")
local SpecialRulesSettings = require("scripts/settings/ability/special_rules_settings")
local Vo = require("scripts/utilities/vo")
local special_rules = SpecialRulesSettings.special_rules
local ActionPlacePredictedUnit = class("ActionPlacePredictedUnit", "ActionWeaponBase")

ActionPlacePredictedUnit.init = function (self, action_context, action_params, action_settings)
	ActionPlacePredictedUnit.super.init(self, action_context, action_params, action_settings)

	self._predicted_unit_spawner_system = Managers.state.extension:system("predicted_unit_spawner_system")
end

ActionPlacePredictedUnit._place_unit = function (self, t, frame)
	local player = self._player
	local peer_id = player:peer_id()
	local local_player_id = player:local_player_id()
	local action_component_name = self._weapon_action_component.__name
	local visual_loadout_extension = ScriptUnit.extension(self._player_unit, "visual_loadout_system")
	local reference_unit_1p = visual_loadout_extension:unit_and_attachments_from_slot(self._wielded_slot)
	local position = Unit.world_position(reference_unit_1p, 1)
	local rotation = Unit.world_rotation(reference_unit_1p, 1)
	local max_angle = self._action_settings.max_lean_angle
	local max_lean_angle = max_angle and math.degrees_to_radians(max_angle)

	if max_lean_angle then
		local rot_up = Quaternion.up(rotation)
		local current_angle = math.acos(Vector3.dot(rot_up, Vector3.up()))

		if max_lean_angle < current_angle and not self._action_settings.exit_speed then
			local lean_horizontal = Vector3.normalize(Vector3.flat(rot_up))
			local right = Vector3.cross(Vector3.up(), lean_horizontal)

			rotation = Quaternion.multiply(Quaternion.axis_angle(right, max_lean_angle - current_angle), rotation)
		end
	end

	if self._action_settings.stick_to_static_geometry then
		local pose, extents = Unit.box(reference_unit_1p, false, true)

		extents = Vector3.multiply_elements(extents, Matrix4x4.scale(pose))

		local ray_pos = Matrix4x4.translation(pose) + Quaternion.rotate(rotation, Vector3(0, 0, -extents.z))
		local hit, hit_position = PhysicsWorld.raycast(self._physics_world, ray_pos + Vector3.up(), Vector3(0, 0, -1), 3, "closest", "types", "statics")

		if hit then
			if hit_position.z < ray_pos.z then
				local depth = Vector3(0, 0, -0.14)

				position = position + (hit_position - ray_pos) + depth
			end
		else
			return false
		end
	end

	local launch_position = position

	if not self._player.remote then
		local viewport_name = self._player.viewport_name
		local camera = Managers.state.camera:camera(viewport_name)
		local cam_pos = Camera.world_position(camera)
		local cam_rot = Camera.world_rotation(camera)
		local world_fov = Camera.vertical_fov(camera)
		local custom_fov = Camera.custom_vertical_fov(camera)
		local k = math.tan(world_fov * 0.5) / math.tan(custom_fov * 0.5)
		local forward = Quaternion.forward(cam_rot)
		local offset = position - cam_pos
		local depth = Vector3.dot(offset, forward)
		local lateral = offset - depth * forward

		position = cam_pos + lateral + depth / k * forward
	end

	if self._unit_data_extension.is_resimulating then
		local unit = self._predicted_unit_spawner_system:peek_unit_by_action(peer_id, local_player_id, action_component_name)
		local predicted_extension = ScriptUnit.has_extension(unit, "predicted_unit_spawner_system")

		if predicted_extension then
			local resolved_position, resolved_rotation = predicted_extension:resolved_transform()

			if resolved_position then
				position, rotation = resolved_position:unbox(), resolved_rotation:unbox()
				launch_position = position
			else
				return true
			end
		end
	end

	local unit = self._predicted_unit_spawner_system:try_consume_unit_by_action(peer_id, local_player_id, action_component_name, position, rotation)

	if not unit then
		return false
	end

	if self._action_settings.place_sfx then
		self._fx_extension:trigger_wwise_event_synced(self._action_settings.place_sfx, true, true, nil, unit)
	end

	self:_destroy_old_units_if_needed(unit)
	self:_handle_shout_on_place_unit(position, rotation, t)
	self:_launch_unit(unit, self._is_server and position or launch_position, rotation, t, frame)

	local vo_tag = self._action_settings.vo_tag

	if vo_tag then
		Vo.play_combat_ability_event(self._player_unit, vo_tag)
	end

	return true
end

ActionPlacePredictedUnit._launch_unit = function (self, unit, position, rotation, t, frame)
	local exit_speed = self._action_settings.exit_speed

	if not exit_speed then
		return
	end

	local inherit_velocity_modifier = self._action_settings.inherit_velocity_modifier or 1
	local owner_velocity = self._locomotion_component.velocity_current
	local direction = Quaternion.forward(self._first_person_component.rotation)
	local final_velocity = direction * exit_speed + owner_velocity * inherit_velocity_modifier
	local actual_direction, actual_speed = Vector3.direction_length(final_velocity)
	local locomotion_extension = ScriptUnit.extension(unit, "locomotion_system")

	if self._is_server then
		locomotion_extension:switch_to_manual_physics(position, rotation, actual_direction, actual_speed, Vector3.zero())
	else
		locomotion_extension:inject_predicted_launch(position, rotation, actual_direction * actual_speed, self._player_unit, frame, t)
	end
end

ActionPlacePredictedUnit._reset = function (self)
	self._unit_placed_frame = nil
end

ActionPlacePredictedUnit.start = function (self, dt, t, time_in_action, frame)
	ActionPlacePredictedUnit.super.start(self, dt, t, time_in_action, frame)

	if self._is_server then
		local player = self._player
		local peer_id = player:peer_id()
		local local_player_id = player:local_player_id()
		local action_component_name = self._weapon_action_component.__name
		local unit_name = self._action_settings.unit_name
		local unit_template_name = self._action_settings.unit_template_name
		local game_object_name = self._action_settings.game_object_name

		self._predicted_unit_spawner_system:prepare_unit_by_action(peer_id, local_player_id, action_component_name, unit_name, unit_template_name, game_object_name, Vector3.zero(), Quaternion.identity())

		self._talent_extension = ScriptUnit.has_extension(self._player_unit, "talent_system")
	end

	self:_reset()
end

ActionPlacePredictedUnit.fixed_update = function (self, dt, t, time_in_action, frame)
	ActionPlacePredictedUnit.super.fixed_update(self, dt, t, time_in_action, frame)

	local action_settings = self._action_settings
	local spawn_at_time = action_settings.spawn_at_time

	if not self._unit_placed_frame and ActionUtility.is_within_trigger_time(time_in_action, dt, spawn_at_time, math.huge) and self:_place_unit(t, frame) then
		self._unit_placed_frame = frame
		self._inventory_slot_component.unwield_slot = true

		local consume_ability_usage_cost = action_settings.consume_ability_usage_cost

		if consume_ability_usage_cost then
			self:_consume_ability_usage_cost()
		end
	end
end

ActionPlacePredictedUnit.server_correction_occurred = function (self, unit, from_frame, to_frame, correction_method, ...)
	ActionPlacePredictedUnit.super.server_correction_occurred(self, unit, from_frame, to_frame, correction_method, ...)

	if self._unit_placed_frame and from_frame <= self._unit_placed_frame then
		self._unit_placed_frame = nil

		self._predicted_unit_spawner_system:unconsume_unit_by_action(self._player:peer_id(), self._player:local_player_id(), self._weapon_action_component.__name)
	end

	if correction_method == "new_action" then
		self:_reset()
	end
end

ActionPlacePredictedUnit.finish = function (self, reason, data, t, time_in_action, action_settings, next_action_params)
	if not self._unit_placed_frame and self._is_server then
		self._predicted_unit_spawner_system:unprepare_unit_by_action(self._player:peer_id(), self._player:local_player_id(), self._weapon_action_component.__name)
	end
end

ActionPlacePredictedUnit._destroy_old_units_if_needed = function (self, current_placed_unit)
	if not self._is_server then
		return
	end

	local talent_extension = self._talent_extension

	if not talent_extension then
		return
	end

	if talent_extension:has_special_rule(special_rules.dauntless_banner_network) then
		self:_restore_timer_on_units(current_placed_unit)

		return
	end

	local player = self._player

	if not player then
		return
	end

	if self._action_settings.destroy_other_units_on_place_identifier then
		for unit, _ in pairs(player.owned_units) do
			if current_placed_unit ~= unit and Unit.get_data(unit, self._action_settings.destroy_other_units_on_place_identifier) then
				local proximity_extension = ScriptUnit.has_extension(unit, "proximity_system")

				if proximity_extension then
					proximity_extension:cancel_job()
				else
					Managers.state.unit_spawner:mark_for_deletion(unit)
				end
			end
		end
	end
end

ActionPlacePredictedUnit._restore_timer_on_units = function (self, current_placed_unit)
	if not self._is_server then
		return
	end

	local player = self._player

	if not player then
		return
	end

	if self._action_settings.destroy_other_units_on_place_identifier then
		for unit, _ in pairs(player.owned_units) do
			if current_placed_unit ~= unit and Unit.get_data(unit, self._action_settings.destroy_other_units_on_place_identifier) then
				local proximity_extension = ScriptUnit.has_extension(unit, "proximity_system")

				if proximity_extension then
					local has_job, job_logic = proximity_extension:has_job()

					if has_job then
						job_logic:extend_life_time(self._action_settings.network_life_time_restored)
					end
				end
			end
		end
	end
end

ActionPlacePredictedUnit._handle_shout_on_place_unit = function (self, position, rotation, t)
	if not self._is_server then
		return
	end

	local action_settings = self._action_settings
	local shout_radius = action_settings.shout_radius
	local shout_target_template = action_settings.shout_target_template

	if not shout_radius or not shout_target_template then
		return
	end

	local shout_conditional_func = action_settings.shout_conditional_func

	if shout_conditional_func and not shout_conditional_func(self._talent_extension) then
		return
	end

	ShoutAbility.execute(shout_radius, shout_target_template, self._player_unit, t, nil, nil, position, rotation)
end

return ActionPlacePredictedUnit
