-- chunkname: @scripts/extension_systems/behavior/nodes/generated/bt_chaos_poxwalker_spewer_selector_node.lua

require("scripts/extension_systems/behavior/nodes/bt_node")

local Profiler_start = Profiler.start
local Profiler_stop = Profiler.stop
local BtChaosPoxwalkerSpewerSelectorNode = class("BtChaosPoxwalkerSpewerSelectorNode", "BtNode")

BtChaosPoxwalkerSpewerSelectorNode.init = function (self, ...)
	BtChaosPoxwalkerSpewerSelectorNode.super.init(self, ...)

	self._selector_children = {}
end

BtChaosPoxwalkerSpewerSelectorNode.add_child = function (self, node)
	BtChaosPoxwalkerSpewerSelectorNode.super.add_child(self, node)

	if not node.tree_node.state then
		self._selector_children[#self._selector_children + 1] = node
	end
end

BtChaosPoxwalkerSpewerSelectorNode.evaluate = function (self, unit, blackboard, scratchpad, dt, t, evaluate_utility, node_data, old_running_child_nodes, new_running_child_nodes, last_leaf_node_running)
	local node_identifier = self.identifier
	local last_running_node = old_running_child_nodes[node_identifier]
	local children = self._selector_children

	do
		local node_death_sequence = children[1]
		local condition_result

		repeat
			local death_component = blackboard.death
			local is_dead = death_component.is_dead

			condition_result = is_dead and true or false
		until true

		if condition_result then
			local leaf_node = node_death_sequence:evaluate(unit, blackboard, scratchpad, dt, t, evaluate_utility, node_data, old_running_child_nodes, new_running_child_nodes, last_leaf_node_running)

			if leaf_node then
				new_running_child_nodes[node_identifier] = node_death_sequence

				return leaf_node
			end
		end
	end

	do
		local node_disable_actions = children[2]
		local leaf_node = node_disable_actions:evaluate(unit, blackboard, scratchpad, dt, t, evaluate_utility, node_data, old_running_child_nodes, new_running_child_nodes, last_leaf_node_running)

		if leaf_node then
			new_running_child_nodes[node_identifier] = node_disable_actions

			return leaf_node
		end
	end

	do
		local node_smart_object = children[3]
		local condition_result

		repeat
			local nav_smart_object_component = blackboard.nav_smart_object
			local smart_object_id = nav_smart_object_component.id
			local smart_object_is_next = smart_object_id ~= -1

			if not smart_object_is_next then
				condition_result = false

				break
			end

			local navigation_extension = ScriptUnit.extension(unit, "navigation_system")
			local is_smart_objecting = navigation_extension:is_using_smart_object()

			if is_smart_objecting then
				condition_result = true

				break
			end

			local smart_object_unit = nav_smart_object_component.unit

			if not ALIVE[smart_object_unit] then
				condition_result = false

				break
			end

			local nav_graph_extension = ScriptUnit.extension(smart_object_unit, "nav_graph_system")
			local nav_graph_added = nav_graph_extension:nav_graph_added(smart_object_id)

			if not nav_graph_added then
				condition_result = false

				break
			end

			local behavior_component = blackboard.behavior
			local is_in_moving_state = behavior_component.move_state == "moving"
			local entrance_is_at_bot_progress_on_path = nav_smart_object_component.entrance_is_at_bot_progress_on_path

			condition_result = is_in_moving_state and entrance_is_at_bot_progress_on_path
		until true

		if condition_result then
			local leaf_node = node_smart_object:evaluate(unit, blackboard, scratchpad, dt, t, evaluate_utility, node_data, old_running_child_nodes, new_running_child_nodes, last_leaf_node_running)

			if leaf_node then
				new_running_child_nodes[node_identifier] = node_smart_object

				return leaf_node
			end
		end
	end

	do
		local node_stagger = children[4]
		local stagger_component = blackboard.stagger
		local is_staggered = stagger_component.num_triggered_staggers > 0
		local condition_result = is_staggered

		if condition_result then
			new_running_child_nodes[node_identifier] = node_stagger

			return node_stagger
		end
	end

	do
		local node_blocked = children[5]
		local blocked_component = blackboard.blocked
		local is_blocked = blocked_component.is_blocked
		local condition_result = is_blocked

		if condition_result then
			new_running_child_nodes[node_identifier] = node_blocked

			return node_blocked
		end
	end

	do
		local node_vomiting = children[6]
		local tree_node = node_vomiting.tree_node
		local condition_args = tree_node.condition_args
		local is_running = last_leaf_node_running and last_running_node == node_vomiting
		local condition_result

		repeat
			local vomit = blackboard.vomit
			local vomit_cooldown = vomit.vomit_cooldown
			local t = Managers.time:time("gameplay")

			if t < vomit_cooldown then
				condition_result = false

				break
			end

			local sub_condition_result_01

			do
				local condition_result

				repeat
					local sub_condition_result_01

					do
						local condition_result

						repeat
							local perception_component = blackboard.perception

							if not is_running and perception_component.lock_target then
								condition_result = false

								break
							end

							local target_unit = perception_component.target_unit

							condition_result = HEALTH_ALIVE[target_unit]
						until true

						sub_condition_result_01 = condition_result
					end

					local has_target_unit = sub_condition_result_01

					if not has_target_unit then
						condition_result = false

						break
					end

					local perception_component = blackboard.perception
					local is_aggroed = perception_component.aggro_state == "aggroed"

					condition_result = is_aggroed
				until true

				sub_condition_result_01 = condition_result
			end

			local is_aggroed = sub_condition_result_01

			if not is_aggroed then
				condition_result = false

				break
			end

			if is_running then
				condition_result = true

				break
			end

			local perception_component = blackboard.perception

			if not perception_component.has_line_of_sight then
				condition_result = false

				break
			end

			local target_unit = perception_component.target_unit
			local line_of_sight_id = "eyes"
			local perception_extension = ScriptUnit.extension(unit, "perception_system")
			local has_clear_shot = perception_extension:has_line_of_sight_by_id(target_unit, line_of_sight_id)

			if not has_clear_shot then
				condition_result = false

				break
			end

			local target_distance_z = perception_component.target_distance_z

			if target_distance_z >= 3 then
				condition_result = false

				break
			end

			local target_distance = perception_component.target_distance
			local wanted_distance = condition_args.wanted_distance

			condition_result = not (wanted_distance < target_distance)
		until true

		if condition_result then
			local leaf_node = node_vomiting:evaluate(unit, blackboard, scratchpad, dt, t, evaluate_utility, node_data, old_running_child_nodes, new_running_child_nodes, last_leaf_node_running)

			if leaf_node then
				new_running_child_nodes[node_identifier] = node_vomiting

				return leaf_node
			end
		end
	end

	do
		local node_retreat = children[7]
		local tree_node = node_retreat.tree_node
		local condition_args = tree_node.condition_args
		local is_running = last_leaf_node_running and last_running_node == node_retreat
		local condition_result

		repeat
			local sub_condition_result_01

			do
				local condition_result

				repeat
					local sub_condition_result_01

					do
						local condition_result

						repeat
							local perception_component = blackboard.perception

							if not is_running and perception_component.lock_target then
								condition_result = false

								break
							end

							local target_unit = perception_component.target_unit

							condition_result = HEALTH_ALIVE[target_unit]
						until true

						sub_condition_result_01 = condition_result
					end

					local has_target_unit = sub_condition_result_01

					if not has_target_unit then
						condition_result = false

						break
					end

					local perception_component = blackboard.perception
					local is_aggroed = perception_component.aggro_state == "aggroed"

					condition_result = is_aggroed
				until true

				sub_condition_result_01 = condition_result
			end

			local is_aggroed = sub_condition_result_01

			if not is_aggroed then
				condition_result = false

				break
			end

			local vomit = blackboard.vomit
			local t = Managers.time:time("gameplay")

			if t >= vomit.vomit_cooldown then
				condition_result = false

				break
			end

			if is_running then
				condition_result = true

				break
			end

			local perception_component = blackboard.perception
			local target_distance = perception_component.target_distance
			local cornered_distance = condition_args.cornered_distance or 1.5

			condition_result = cornered_distance < target_distance
		until true

		if condition_result then
			new_running_child_nodes[node_identifier] = node_retreat

			return node_retreat
		end
	end

	do
		local node_slap = children[8]
		local tree_node = node_slap.tree_node
		local condition_args = tree_node.condition_args
		local is_running = last_leaf_node_running and last_running_node == node_slap
		local condition_result

		repeat
			local sub_condition_result_01

			do
				local condition_result

				repeat
					local sub_condition_result_01

					do
						local condition_result

						repeat
							local perception_component = blackboard.perception

							if not is_running and perception_component.lock_target then
								condition_result = false

								break
							end

							local target_unit = perception_component.target_unit

							condition_result = HEALTH_ALIVE[target_unit]
						until true

						sub_condition_result_01 = condition_result
					end

					local has_target_unit = sub_condition_result_01

					if not has_target_unit then
						condition_result = false

						break
					end

					local perception_component = blackboard.perception
					local is_aggroed = perception_component.aggro_state == "aggroed"

					condition_result = is_aggroed
				until true

				sub_condition_result_01 = condition_result
			end

			local is_aggroed = sub_condition_result_01

			if not is_aggroed then
				condition_result = false

				break
			end

			if is_running then
				condition_result = true

				break
			end

			local vomit = blackboard.vomit
			local t = Managers.time:time("gameplay")

			if t >= vomit.vomit_cooldown then
				condition_result = false

				break
			end

			local perception_component = blackboard.perception
			local target_distance = perception_component.target_distance
			local slap_distance = condition_args.slap_distance or 3.5

			condition_result = target_distance <= slap_distance
		until true

		if condition_result then
			local leaf_node = node_slap:evaluate(unit, blackboard, scratchpad, dt, t, evaluate_utility, node_data, old_running_child_nodes, new_running_child_nodes, last_leaf_node_running)

			if leaf_node then
				new_running_child_nodes[node_identifier] = node_slap

				return leaf_node
			end
		end
	end

	do
		local node_approach = children[9]
		local is_running = last_leaf_node_running and last_running_node == node_approach
		local condition_result

		repeat
			local sub_condition_result_01

			do
				local condition_result

				repeat
					local perception_component = blackboard.perception

					if not is_running and perception_component.lock_target then
						condition_result = false

						break
					end

					local target_unit = perception_component.target_unit

					condition_result = HEALTH_ALIVE[target_unit]
				until true

				sub_condition_result_01 = condition_result
			end

			local has_target_unit = sub_condition_result_01

			if not has_target_unit then
				condition_result = false

				break
			end

			local perception_component = blackboard.perception
			local is_aggroed = perception_component.aggro_state == "aggroed"

			condition_result = is_aggroed
		until true

		if condition_result then
			new_running_child_nodes[node_identifier] = node_approach

			return node_approach
		end
	end

	local node_idle = children[10]

	new_running_child_nodes[node_identifier] = node_idle

	return node_idle
end

BtChaosPoxwalkerSpewerSelectorNode.run = function (self, unit, breed, blackboard, scratchpad, action_data, dt, t, node_data, running_child_nodes)
	local node_identifier = self.identifier
	local running_node = running_child_nodes[node_identifier]
	local running_tree_node = running_node.tree_node
	local running_action_data = running_tree_node.action_data
	local result, evaluate_utility_next_frame, update_rate = running_node:run(unit, breed, blackboard, scratchpad, running_action_data, dt, t, node_data, running_child_nodes)

	return result, evaluate_utility_next_frame, update_rate
end

return BtChaosPoxwalkerSpewerSelectorNode
