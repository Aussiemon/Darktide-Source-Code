-- chunkname: @scripts/extension_systems/behavior/minion_behavior_extension.lua

local AiBrain = require("scripts/extension_systems/behavior/ai_brain")
local Blackboard = require("scripts/extension_systems/blackboard/utilities/blackboard")
local MinionBehaviorExtension = class("MinionBehaviorExtension")

MinionBehaviorExtension.init = function (self, extension_init_context, unit, extension_init_data, game_object_data)
	local blackboard = BLACKBOARDS[unit]

	self._blackboard = blackboard
	self._unit = unit
	self._behavior_system = extension_init_context.owner_system

	local breed = extension_init_data.breed

	self._breed = breed
	self._nearby_units_broadphase_config = breed.nearby_units_broadphase_config

	local game_session = Managers.state.game_session:game_session()
	local world, physics_world = extension_init_context.world, extension_init_context.physics_world
	local selected_attack_names_or_nil = extension_init_data.selected_attack_names
	local owner_unit_or_nil = extension_init_data.owner_unit

	self:_init_blackboard_components(blackboard, breed, unit, world, physics_world, game_session, selected_attack_names_or_nil, owner_unit_or_nil, extension_init_data)

	local behavior_tree_name = extension_init_data.behavior_tree_name

	self:_init_brain(unit, breed, blackboard, behavior_tree_name)

	self._units_dodged = {}
	self._pounced_by_units = {}
	self._units_blocked_damage = {}
end

MinionBehaviorExtension._init_brain = function (self, unit, breed, blackboard, behavior_tree_name)
	local behavior_system = Managers.state.extension:system("behavior_system")
	local behavior_tree = behavior_system:behavior_tree(behavior_tree_name)

	self._brain = AiBrain:new(unit, breed, blackboard, behavior_tree, self)
	self._brain_name = behavior_tree_name
end

MinionBehaviorExtension.behavior_state_event = function (self, state_name)
	self._brain:state_event(state_name)
end

MinionBehaviorExtension.override_brain = function (self, behavior_tree_name, t)
	self._brain:shutdown_behavior_tree(t, false)
	self:_init_brain(self._unit, self._breed, self._blackboard, behavior_tree_name)
end

MinionBehaviorExtension.set_brain_enabled = function (self, is_enabled)
	self._brain:set_active(is_enabled)
end

MinionBehaviorExtension._init_blackboard_components = function (self, blackboard, breed, unit, world, physics_world, game_session, optional_selected_attack_names, optional_owner_unit, extension_init_data)
	local spawn_component = Blackboard.write_component(blackboard, "spawn")

	spawn_component.unit = unit
	spawn_component.world = world
	spawn_component.physics_world = physics_world
	spawn_component.game_session = game_session
	spawn_component.game_object_id = -math.huge
	spawn_component.is_exiting_spawner = false
	spawn_component.spawner_unit = nil
	spawn_component.spawner_spawn_index = -1
	spawn_component.anim_translation_scale_factor = 1
	spawn_component.spawn_source = "default"

	if Blackboard.has_component(blackboard, "group_data") then
		local group_data_component = Blackboard.write_component(blackboard, "group_data")

		group_data_component.group_target = extension_init_data.group_target
		group_data_component.owning_auto_event_id = extension_init_data.owning_auto_event_id or ""
	end

	if Blackboard.has_component(blackboard, "weapon_malfunction") then
		local weapon_malfunction_component = Blackboard.write_component(blackboard, "weapon_malfunction")

		weapon_malfunction_component.is_malfunctioning = false
		weapon_malfunction_component.refresh_malfunctioning_time = false
		weapon_malfunction_component.malfunctioning_time = 0
		weapon_malfunction_component.malfunction_buff_id = -1
	end

	if Blackboard.has_component(blackboard, "catapulted") then
		local catapulted_component = Blackboard.write_component(blackboard, "catapulted")

		catapulted_component.is_catapulted = false

		catapulted_component.velocity:store(Vector3.zero())
	end

	if Blackboard.has_component(blackboard, "vortex_grabbed") then
		local vortex_grabbed_component = Blackboard.write_component(blackboard, "vortex_grabbed")

		vortex_grabbed_component.in_vortex = false
		vortex_grabbed_component.landing_finished = false
		vortex_grabbed_component.in_vortex_state = ""
		vortex_grabbed_component.eject_height = 0

		vortex_grabbed_component.ejected_from_vortex:store(Vector3(0, 0, 0))
	end

	if Blackboard.has_component(blackboard, "chase_target") then
		local chase_target_component = Blackboard.write_component(blackboard, "chase_target")

		chase_target_component.wander_state = "recalc_path"
		chase_target_component.num_players_inside = 0
		chase_target_component.idle_time = 0
		chase_target_component.wander_time = 0
		chase_target_component.kill_time = -1
		chase_target_component.new_target_time = 0
		chase_target_component.target_unit = nil
	end

	local behavior_component = Blackboard.write_component(blackboard, "behavior")

	behavior_component.move_state = ""

	if self._breed.airbound then
		behavior_component.move_medium = "air"
	else
		behavior_component.move_medium = "ground"
	end

	if optional_owner_unit then
		behavior_component.owner_unit = optional_owner_unit
	end

	local component_config = Blackboard.component_config(blackboard)
	local available_attacks_fields = component_config.available_attacks

	if available_attacks_fields then
		local available_attacks_component = Blackboard.write_component(blackboard, "available_attacks")

		for field_name, _ in pairs(available_attacks_fields) do
			local is_available = optional_selected_attack_names[field_name] or false

			available_attacks_component[field_name] = is_available
		end
	end

	local nearby_units_broadphase_config = self._nearby_units_broadphase_config

	if nearby_units_broadphase_config then
		local nearby_units_broadphase_component = Blackboard.write_component(blackboard, "nearby_units_broadphase")

		nearby_units_broadphase_component.num_units = 0
		nearby_units_broadphase_component.next_broadphase_t = 0
		self._nearby_units_broadphase_component = nearby_units_broadphase_component
	end
end

MinionBehaviorExtension.game_object_initialized = function (self, game_session, game_object_id)
	local blackboard = self._blackboard
	local spawn_component = Blackboard.write_component(blackboard, "spawn")

	spawn_component.game_object_id = game_object_id
end

MinionBehaviorExtension.destroy = function (self)
	table.clear(self._pounced_by_units)
	table.clear(self._units_blocked_damage)

	local time_manager = Managers.time
	local t = time_manager:time("gameplay")

	self._brain:destroy(t)
end

local BROADPHASE_RESULTS = {}
local FULL_FOV = math.degrees_to_radians(360)

MinionBehaviorExtension.update_nearby_units_broadphase = function (self, unit, blackboard, dt, t)
	local nearby_units_broadphase_component = self._nearby_units_broadphase_component
	local next_broadphase_t = nearby_units_broadphase_component.next_broadphase_t

	if t < next_broadphase_t then
		return
	end

	local broadphase_config = self._nearby_units_broadphase_config
	local interval = broadphase_config.interval

	nearby_units_broadphase_component.next_broadphase_t = t + interval

	local broadphase_system = Managers.state.extension:system("broadphase_system")
	local broadphase = broadphase_system.broadphase
	local relation = broadphase_config.relation
	local side_system = Managers.state.extension:system("side_system")
	local side = side_system.side_by_unit[unit]
	local target_side_names = side:relation_side_names(relation)
	local valid_breeds = broadphase_config.valid_breeds
	local from, angle, radius = POSITION_LOOKUP[unit], broadphase_config.angle, broadphase_config.radius
	local num_results = broadphase.query(broadphase, from, radius, BROADPHASE_RESULTS, target_side_names)

	if angle and angle < FULL_FOV then
		local num_units = 0
		local rotation = Unit.world_rotation(unit, 1)
		local forward = Quaternion.forward(rotation)

		for i = 1, num_results do
			local hit_unit = BROADPHASE_RESULTS[i]

			if hit_unit ~= unit then
				local to = POSITION_LOOKUP[hit_unit]
				local direction, length = Vector3.direction_length(to - from)

				if length > 0.001 then
					local angle_to_target = Vector3.angle(direction, forward)

					if angle_to_target < angle then
						if valid_breeds then
							local unit_data_extension = ScriptUnit.extension(hit_unit, "unit_data_system")
							local breed = unit_data_extension:breed()

							if valid_breeds[breed.name] then
								num_units = num_units + 1
							end
						else
							num_units = num_units + 1
						end
					end
				end
			end
		end

		nearby_units_broadphase_component.num_units = num_units
	else
		nearby_units_broadphase_component.num_units = num_results
	end
end

MinionBehaviorExtension.staggered_update_brain = function (self, cumulative_dt, t)
	local brain = self._brain

	brain:update(self._unit, cumulative_dt, t)
end

MinionBehaviorExtension.staggered_update_rate = function (self)
	return self._brain:update_rate()
end

MinionBehaviorExtension.prioritize_staggered_update = function (self)
	self._behavior_system:prioritize_brain(self)
end

MinionBehaviorExtension.brain = function (self)
	return self._brain
end

MinionBehaviorExtension.running_action = function (self)
	return self._brain:running_action()
end

MinionBehaviorExtension.dodged_before = function (self, unit)
	if self._units_dodged[unit] then
		return true
	end

	self._units_dodged[unit] = true

	return false
end

MinionBehaviorExtension.blocked_before = function (self, unit)
	if self._units_blocked_damage[unit] then
		return true
	end

	self._units_blocked_damage[unit] = true

	return false
end

MinionBehaviorExtension.pounced_by_companion_before = function (self, companion_unit)
	if self._pounced_by_units[companion_unit] then
		return true
	end

	self._pounced_by_units[companion_unit] = true

	return false
end

return MinionBehaviorExtension
