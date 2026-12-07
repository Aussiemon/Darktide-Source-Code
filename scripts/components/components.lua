-- chunkname: @scripts/components/components.lua

Components = Components or {}

local destroyed_mt = {}

destroyed_mt.__index = function (t, k)
	ferror("Tried accessing %s on destroyed component of type %s", tostring(k), rawget(t, "__component_name") or "<unknown>")
end

local special_functions = {
	__component_name = true,
	__index = true,
	__interfaces = true,
	delete = true,
	name = true,
	new = true,
	super = true,
}

local function _component_data_default_value(component_data, unit, guid, variable_name)
	if not component_data then
		return nil
	end

	local data = component_data[variable_name]

	if not data then
		return nil
	end

	if data.value ~= nil then
		return data.value
	end

	Log.error("Component", "[_component_data_default_value][Unit: %s][Component: %s] Missing default value for variable(%s)", Unit.id_string(unit), guid, variable_name)

	return nil
end

local function _component_data_default_array_values(component_data, unit, guid, data_type, variable_name)
	if not component_data then
		return nil
	end

	local data = component_data[variable_name]

	if not data then
		return nil
	end

	if data.values then
		return data.values
	elseif data.size then
		local result = Script.new_array(data.size)

		if data_type == "text_box_array" then
			for j = 1, data.size do
				result[j] = ""
			end

			return result
		elseif data_type == "check_box_array" then
			for j = 1, data.size do
				result[j] = false
			end

			return result
		elseif data_type == "number_array" then
			for j = 1, data.size do
				result[j] = 0
			end

			return result
		elseif data_type == "resource_array" then
			for j = 1, data.size do
				result[j] = ""
			end

			return result
		end
	elseif data.is_optional then
		return nil
	end

	Log.error("Component", "[_component_data_default_array_values][Unit: %s][Component: %s] Missing default values for array(%s)", Unit.id_string(unit), guid, variable_name)

	return nil
end

local function _component_data_type(component_data, variable_name)
	if not component_data then
		return nil
	end

	local data = component_data[variable_name]

	if not data then
		return nil
	end

	return data.ui_type, data.definition
end

local function _is_vector3(type_name)
	return type_name == "vector"
end

local function _is_struct_array(type_name)
	return type_name == "struct_array"
end

local function _is_color(type_name)
	return type_name == "color"
end

local function _is_resource(type_name)
	return type_name == "resource"
end

local function _is_min_max_slider(type_name)
	return type_name == "min_max_slider"
end

local function _is_array(type_name)
	return type_name == "text_box_array" or type_name == "check_box_array" or type_name == "combo_box_array" or type_name == "number_array" or type_name == "resource_array"
end

local EMPTY_TABLE = {}

local function _component_data_get_array(self, unit, data_type, variable_name)
	local unit_array_size = Unit.data_table_size(unit, "components", self.guid, "component_data", variable_name) or 0

	if unit_array_size <= 0 then
		return nil
	end

	local default_data = self.component_data[variable_name]

	default_data = default_data or nil

	local default_values = default_data and default_data.values or EMPTY_TABLE
	local default_size = default_data and default_data.size or 0
	local default_value

	if default_size > 0 then
		default_value = data_type == "text_box_array" and "" or (data_type ~= "check_box_array" or true) and (data_type == "number_array" and 0 or data_type == "resource_array" and "")
	end

	local num_default_values = #default_values
	local array = Script.new_array(unit_array_size + math.max(num_default_values, default_size))
	local found_array_elements = 0
	local data
	local index = 1
	local ii = 1

	if data_type == "resource_array" then
		while found_array_elements < unit_array_size or ii <= num_default_values or ii <= default_size do
			data = Unit.get_data(unit, "components", self.guid, "component_data", variable_name, ii, "resource") or Unit.get_data(unit, "components", self.guid, "component_data", variable_name, ii)

			if data then
				found_array_elements = found_array_elements + 1
				array[index] = data
				index = index + 1
			elseif index <= num_default_values then
				array[index] = default_values[index]
				index = index + 1
			end

			ii = ii + 1
		end
	else
		while found_array_elements < unit_array_size or ii <= num_default_values or ii <= default_size do
			data = Unit.get_data(unit, "components", self.guid, "component_data", variable_name, ii)

			if data then
				found_array_elements = found_array_elements + 1
				array[index] = data
				index = index + 1
			elseif index <= num_default_values then
				array[index] = default_values[index]
				index = index + 1
			elseif index <= default_size then
				array[index] = default_value
				index = index + 1
			end

			ii = ii + 1
		end
	end

	if #array == 0 then
		return nil
	end

	return array
end

local function _component_data_get_vector3(self, unit, guid, variable_name)
	local vector = Vector3(0, 0, 0)
	local default_boxed_vector = _component_data_default_value(self.component_data, unit, guid, variable_name)

	if default_boxed_vector then
		vector = default_boxed_vector:unbox()
	end

	for i = 1, 3 do
		local data = Unit.get_data(unit, "components", guid, "component_data", variable_name, i)

		if data then
			vector[i] = data
		end
	end

	return Vector3Box(Vector3(vector[1], vector[2], vector[3]))
end

local function _component_data_get_color(self, unit, guid, variable_name)
	local elements = {
		255,
		255,
		255,
		255,
	}
	local default_boxed_color = _component_data_default_value(self.component_data, unit, guid, variable_name)

	if default_boxed_color then
		local _, r, g, b = Quaternion.to_elements(default_boxed_color:unbox())

		elements = {
			255,
			r * 255,
			g * 255,
			b * 255,
		}
	end

	for i = 1, 4 do
		local data = Unit.get_data(unit, "components", guid, "component_data", variable_name, i)

		if data then
			elements[i] = data * 255
		end
	end

	return QuaternionBox(Color(elements[1], elements[2], elements[3], elements[4]))
end

local function _component_data_get_min_max_slider(self, unit, guid, variable_name)
	local default_values = _component_data_default_value(self.component_data, unit, guid, variable_name)
	local values = {
		0,
		0,
	}

	for i = 1, 2 do
		local value = Unit.get_data(unit, "components", guid, "component_data", variable_name, i) or default_values and default_values[i] or 0

		if value then
			values[i] = value
		end
	end

	return values
end

local function _component_data_get_resource(component_data, unit, guid, variable_name)
	return Unit.get_data(unit, "components", guid, "component_data", variable_name, "resource") or Unit.get_data(unit, "components", guid, "component_data", variable_name)
end

local function _component_data_get_struct_array(self, definition, unit, guid, variable_name)
	local result_array = {}
	local array_entry_index = 1
	local child_info_exists = Unit.has_data(unit, "components", guid, "component_data", variable_name, array_entry_index)

	while child_info_exists do
		local new_entry = {}

		for member_name, member_data in pairs(definition) do
			local member_type_name = member_data.ui_type

			if _is_resource(member_type_name) then
				local value = Unit.get_data(unit, "components", guid, "component_data", variable_name, array_entry_index, member_name, "resource")

				if value == nil then
					value = member_data.value
				end

				new_entry[member_name] = value
			elseif _is_vector3(member_type_name) then
				local vector = Vector3(0, 0, 0)
				local default_boxed_vector = member_data.value

				if default_boxed_vector then
					vector = default_boxed_vector:unbox()
				end

				for i = 1, 3 do
					local data = Unit.get_data(unit, "components", guid, "component_data", variable_name, array_entry_index, member_name, i)

					if data then
						vector[i] = data
					end
				end

				new_entry[member_name] = Vector3Box(Vector3(vector[1], vector[2], vector[3]))
			elseif _is_color(member_type_name) then
				local color_elements = {
					255,
					255,
					255,
					255,
				}
				local default_boxed_color = member_data.value

				if default_boxed_color then
					local x, y, z, _ = Quaternion.to_elements(default_boxed_color:unbox())

					color_elements = {
						x * 255,
						y * 255,
						z * 255,
						255,
					}
				end

				for i = 1, 4 do
					local data = Unit.get_data(unit, "components", guid, "component_data", variable_name, array_entry_index, member_name, i)

					if data then
						color_elements[i] = data * 255
					end
				end

				new_entry[member_name] = QuaternionBox(Color(color_elements[1], color_elements[2], color_elements[3], color_elements[4]))
			elseif _is_min_max_slider(member_type_name) then
				local min = Unit.get_data(unit, "components", guid, "component_data", variable_name, array_entry_index, member_name, 1) or member_data.value[1]
				local max = Unit.get_data(unit, "components", guid, "component_data", variable_name, array_entry_index, member_name, 2) or member_data.value[2]

				new_entry[member_name] = {
					min,
					max,
				}
			else
				local value = Unit.get_data(unit, "components", guid, "component_data", variable_name, array_entry_index, member_name)

				if value == nil then
					value = member_data.value
				end

				new_entry[member_name] = value
			end
		end

		table.insert(result_array, new_entry)

		array_entry_index = array_entry_index + 1
		child_info_exists = Unit.has_data(unit, "components", guid, "component_data", variable_name, array_entry_index)
	end

	return result_array
end

function component(component_name, super_name, ...)
	local component_table = Components[component_name]
	local super

	if super_name then
		super = Components[super_name]
	end

	if not component_table then
		component_table = {
			super = super,
			__component_name = component_name,
		}
		component_table.__index = component_table
		component_table.__interfaces = {}
		component_table.events = {}

		component_table.new = function (self, guid, network_index, unit, is_server, ...)
			local object = {}

			setmetatable(object, component_table)

			object.guid = guid
			object.network_index = network_index
			object.unit = unit
			object.is_server = is_server

			local run_update

			if EDITOR and object.editor_init or rawget(_G, "EditorApi") and object.editor_init then
				run_update = object:editor_init(unit, is_server, ...)
			elseif object.init then
				run_update = object:init(unit, is_server, ...)
			end

			object.run_update_on_enable = run_update

			return object, run_update
		end

		component_table.delete = function (self, ...)
			self:destroy(...)

			self.__component_name = component_name

			setmetatable(self, destroyed_mt)
		end

		component_table.get_data = function (self, unit, variable_name)
			local data_type, array_struct_definition = _component_data_type(self.component_data, variable_name)

			if data_type ~= nil then
				if _is_resource(data_type) then
					return _component_data_get_resource(self.component_data, unit, self.guid, variable_name) or _component_data_default_value(self.component_data, unit, self.guid, variable_name)
				end

				if _is_vector3(data_type) then
					return _component_data_get_vector3(self, unit, self.guid, variable_name)
				end

				if _is_struct_array(data_type) then
					return _component_data_get_struct_array(self, array_struct_definition, unit, self.guid, variable_name)
				end

				if _is_color(data_type) then
					return _component_data_get_color(self, unit, self.guid, variable_name)
				end

				if _is_min_max_slider(data_type) then
					return _component_data_get_min_max_slider(self, unit, self.guid, variable_name)
				end

				if _is_array(data_type) then
					return _component_data_get_array(self, unit, data_type, variable_name) or _component_data_default_array_values(self.component_data, unit, self.guid, data_type, variable_name)
				end
			end

			local value = Unit.get_data(unit, "components", self.guid, "component_data", variable_name)

			if value == nil then
				value = _component_data_default_value(self.component_data, unit, self.guid, variable_name)
			end

			return value
		end

		component_table.get_data_raw = function (self, unit, ...)
			return Unit.get_data(unit, "components", self.guid, "component_data", ...)
		end

		component_table.name = function (self)
			return self.__component_name
		end

		Components[component_name] = component_table
	end

	if super then
		for k, v in pairs(super) do
			if not special_functions[k] then
				component_table[k] = v
			end
		end
	end

	return component_table
end

local function _require_component(component_path)
	local in_game = not rawget(_G, "EditorApi")

	if in_game then
		require(component_path)
	else
		local index = #package.load_order + 1
		local valid, err = pcall(require, component_path)

		Utils.component_print_info(valid, component_path, err)

		if not valid then
			while index <= #package.load_order do
				local pack = package.load_order[#package.load_order]

				package.loaded[pack] = nil

				table.remove(package.load_order, #package.load_order)

				local name = Utils.path_to_class_name(pack)

				Components[name] = nil
			end
		end
	end
end

local Component = require("scripts/utilities/component")

_require_component("scripts/components/airlock")
_require_component("scripts/components/ammo_belt")
_require_component("scripts/components/ammo_display")
_require_component("scripts/components/animation_variable_setter")
_require_component("scripts/components/annotation")
_require_component("scripts/components/area_buff_drone")
_require_component("scripts/components/auto_event")
_require_component("scripts/components/baked_physics")
_require_component("scripts/components/barrel_overheat")
_require_component("scripts/components/beast_of_nurgle")
_require_component("scripts/components/boss_handler_position")
_require_component("scripts/components/boss_handler")
_require_component("scripts/components/bot_jump_assist")
_require_component("scripts/components/breach_charge_addon")
_require_component("scripts/components/broadphase")
_require_component("scripts/components/buff_volume")
_require_component("scripts/components/chain_sword_blur")
_require_component("scripts/components/chain_sword_spin")
_require_component("scripts/components/chest")
_require_component("scripts/components/cinematic_scene")
_require_component("scripts/components/companion_customization")
_require_component("scripts/components/corruptor_arm")
_require_component("scripts/components/corruptor")
_require_component("scripts/components/count_player_hits")
_require_component("scripts/components/cover")
_require_component("scripts/components/crossbow_chain_spin")
_require_component("scripts/components/crossbow_magazine_ammo")
_require_component("scripts/components/cryptic_character_create_voice_screen")
_require_component("scripts/components/cutscene_camera")
_require_component("scripts/components/cutscene_character")
_require_component("scripts/components/cutscene_companion")
_require_component("scripts/components/cutscene_minion_dissolve")
_require_component("scripts/components/damage_volume")
_require_component("scripts/components/decal")
_require_component("scripts/components/decoder_device")
_require_component("scripts/components/decoder_synchronizer")
_require_component("scripts/components/demolition_synchronizer")
_require_component("scripts/components/destructible")
_require_component("scripts/components/dialogue")
_require_component("scripts/components/door_control_panel")
_require_component("scripts/components/door")
_require_component("scripts/components/driven_keys")
_require_component("scripts/components/druglab_tank_shield")
_require_component("scripts/components/druglab_tank")
_require_component("scripts/components/editor_gizmo_label")
_require_component("scripts/components/electric_floor")
_require_component("scripts/components/emissive_light")
_require_component("scripts/components/enemy_event_spawner")
_require_component("scripts/components/expedition_airstrike_danger_zone")
_require_component("scripts/components/expedition_animated_platform")
_require_component("scripts/components/expedition_hologram_table")
_require_component("scripts/components/expedition_level_slot_template")
_require_component("scripts/components/expedition_level_slot")
_require_component("scripts/components/expedition_loot_converter")
_require_component("scripts/components/expedition_opportunity_counter")
_require_component("scripts/components/expedition_transition_activator")
_require_component("scripts/components/explosion_spawner")
_require_component("scripts/components/explosive_luggable")
_require_component("scripts/components/explosive_on_impact")
_require_component("scripts/components/explosive")
_require_component("scripts/components/foot_ik")
_require_component("scripts/components/gyroscope_particle_effect")
_require_component("scripts/components/hazard_prop")
_require_component("scripts/components/health_bar_gauge")
_require_component("scripts/components/health_station")
_require_component("scripts/components/heresy_finale_material_variables")
_require_component("scripts/components/hideable_ammo")
_require_component("scripts/components/holo_sight")
_require_component("scripts/components/hostile_area_checker")
_require_component("scripts/components/interactable")
_require_component("scripts/components/interpolate_animation_variable")
_require_component("scripts/components/kill_synchronizer")
_require_component("scripts/components/ladder")
_require_component("scripts/components/level_prop_customization")
_require_component("scripts/components/level_scriptdata_tester_component")
_require_component("scripts/components/light_array")
_require_component("scripts/components/light_controller")
_require_component("scripts/components/light_cycle")
_require_component("scripts/components/liquid_spawner")
_require_component("scripts/components/luggable_socket")
_require_component("scripts/components/luggable_synchronizer")
_require_component("scripts/components/magazine_ammo")
_require_component("scripts/components/minigame")
_require_component("scripts/components/minion_customization")
_require_component("scripts/components/minion_multi_teleporter")
_require_component("scripts/components/minion_roamer_group")
_require_component("scripts/components/minion_spawner")
_require_component("scripts/components/mission_board_outline")
_require_component("scripts/components/mission_luggable_spawner")
_require_component("scripts/components/mission_objective_target")
_require_component("scripts/components/mission_objective_zone_capture")
_require_component("scripts/components/mission_objective_zone_flow")
_require_component("scripts/components/mission_objective_zone_scan")
_require_component("scripts/components/mission_objective_zone_scannable")
_require_component("scripts/components/mission_objective_zone_synchronizer")
_require_component("scripts/components/mission_path_blocker")
_require_component("scripts/components/monster_spawner")
_require_component("scripts/components/motion_triggered_explosive")
_require_component("scripts/components/moveable_platform")
_require_component("scripts/components/mutator_spawner")
_require_component("scripts/components/nav_block")
_require_component("scripts/components/nav_box_obstacle")
_require_component("scripts/components/nav_crossroad_spawn_block")
_require_component("scripts/components/nav_graph")
_require_component("scripts/components/networked_timer")
_require_component("scripts/components/networked_unique_randomize")
_require_component("scripts/components/npc_animation")
_require_component("scripts/components/nurgle_manifestation")
_require_component("scripts/components/onboarding_objective_target")
_require_component("scripts/components/overheat_display")
_require_component("scripts/components/particle_effect")
_require_component("scripts/components/payload_path_node")
_require_component("scripts/components/payload")
_require_component("scripts/components/perlin_light")
_require_component("scripts/components/pickup_spawner")
_require_component("scripts/components/placement_visibility")
_require_component("scripts/components/plasma_coil")
_require_component("scripts/components/player_customization")
_require_component("scripts/components/player_spawner")
_require_component("scripts/components/point_of_interest")
_require_component("scripts/components/prop_animation")
_require_component("scripts/components/prop_collision")
_require_component("scripts/components/prop_health")
_require_component("scripts/components/prop_on_hit_physics")
_require_component("scripts/components/prop_outline")
_require_component("scripts/components/prop_shield")
_require_component("scripts/components/prop_unit_data")
_require_component("scripts/components/randomized_friend_rock_unit")
_require_component("scripts/components/randomized_throwing_shard_unit")
_require_component("scripts/components/respawn_beacon")
_require_component("scripts/components/ritual_shield")
_require_component("scripts/components/safe_volume")
_require_component("scripts/components/scanner_display")
_require_component("scripts/components/scanner_light")
_require_component("scripts/components/servo_skull_activator")
_require_component("scripts/components/servo_skull")
_require_component("scripts/components/shading_environment_volume")
_require_component("scripts/components/shock_mine")
_require_component("scripts/components/side_mission_pickup_synchronizer")
_require_component("scripts/components/smart_tag_target")
_require_component("scripts/components/smoke_fog_area_spawner")
_require_component("scripts/components/sound_reflection")
_require_component("scripts/components/spillway_boss_tooth")
_require_component("scripts/components/spline_follower")
_require_component("scripts/components/spline_group")
_require_component("scripts/components/stats_trigger")
_require_component("scripts/components/sweep_trail")
_require_component("scripts/components/syringe_case_color")
_require_component("scripts/components/syringe_injector_color")
_require_component("scripts/components/timed_explosive")
_require_component("scripts/components/timed_synchronizer")
_require_component("scripts/components/toxic_gas_corals")
_require_component("scripts/components/toxic_gas_fog_spawner")
_require_component("scripts/components/toxic_gas_fog")
_require_component("scripts/components/train_backdrop")
_require_component("scripts/components/trigger")
_require_component("scripts/components/twin_captain_spawner")
_require_component("scripts/components/valkyrie_customization")
_require_component("scripts/components/valkyrie_gameplay")
_require_component("scripts/components/vector_field_direction")
_require_component("scripts/components/vector_field_push_pull")
_require_component("scripts/components/vector_field_sine")
_require_component("scripts/components/vector_field_swirl")
_require_component("scripts/components/visibility_group_hider")
_require_component("scripts/components/volumetric_fog")
_require_component("scripts/components/weapon_customization")
_require_component("scripts/components/weapon_flashlight")
_require_component("scripts/components/weapon_material_variables")
_require_component("scripts/components/weapon_special_display")
_require_component("scripts/components/weather_volume")
_require_component("scripts/components/wizard_boss_dance_walls")
_require_component("scripts/components/wizard_boss_shockwave")
_require_component("scripts/components/world_marker")
_require_component("scripts/components/wwise_emitter_occlusion")
_require_component("scripts/components/wwise_portal_volume")
_require_component("scripts/components/wwise_room_volume")
Component.parse_components(Components, _is_array, _is_struct_array)

return Components
