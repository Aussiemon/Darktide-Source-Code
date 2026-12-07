-- chunkname: @scripts/extension_systems/behavior/nodes/actions/bt_chaos_poxwalker_explode_action.lua

require("scripts/extension_systems/behavior/nodes/bt_node")

local AttackingUnitResolver = require("scripts/utilities/attack/attacking_unit_resolver")
local Breed = require("scripts/utilities/breed")
local Explosion = require("scripts/utilities/attack/explosion")
local BtChaosPoxwalkerExplodeAction = class("BtChaosPoxwalkerExplodeAction", "BtNode")
local HIT_UNITS = {}

BtChaosPoxwalkerExplodeAction.enter = function (self, unit, breed, blackboard, scratchpad, action_data, t)
	local explode_position_node = action_data.explode_position_node
	local position = Unit.world_position(unit, Unit.node(unit, explode_position_node))
	local spawn_component = blackboard.spawn
	local world, physics_world = spawn_component.world, spawn_component.physics_world
	local impact_normal, charge_level, attack_type = Vector3.up(), 1
	local power_level = Managers.state.difficulty:get_minion_attack_power_level(breed)
	local optional_attacking_unit_owner_unit
	local optional_apply_owner_buffs = false
	local death_component = blackboard.death

	if action_data.staggered_during_lunge and death_component.staggered_during_lunge then
		local stagger_component = blackboard.stagger

		optional_attacking_unit_owner_unit = ALIVE[stagger_component.attacker_unit] and stagger_component.attacker_unit
	elseif death_component.damage_profile_name ~= nil and death_component.damage_profile_name ~= "default" then
		local health_extension = ScriptUnit.extension(unit, "health_system")

		optional_attacking_unit_owner_unit = health_extension:last_damaging_unit()
	end

	if optional_attacking_unit_owner_unit then
		local attacking_unit_owner_unit = AttackingUnitResolver.resolve(optional_attacking_unit_owner_unit)

		optional_attacking_unit_owner_unit = attacking_unit_owner_unit
	end

	local explosion_template

	if death_component.damage_profile_name == "default" then
		explosion_template = action_data.explosion_template_mild
	else
		explosion_template = action_data.explosion_template
	end

	local hit_player_buff = action_data.hit_player_buff
	local optional_hit_units_table = hit_player_buff and HIT_UNITS

	Explosion.create_explosion(world, physics_world, position, Quaternion.look(impact_normal), unit, explosion_template, power_level, charge_level, attack_type, false, nil, nil, nil, optional_hit_units_table, optional_attacking_unit_owner_unit, optional_apply_owner_buffs)

	if hit_player_buff then
		self:_apply_hit_player_buff(unit, physics_world, position, hit_player_buff, t)
	end
end

local PLAYER_TORSO_HEIGHT = 1
local COVER_RAYCAST_RATIO = 0.95

local function _is_behind_cover(physics_world, source_position, target_position)
	local to_source = source_position - target_position
	local distance = Vector3.length(to_source)

	if distance < 0.01 then
		return false
	end

	local hit = PhysicsWorld.raycast(physics_world, target_position, to_source / distance, distance * COVER_RAYCAST_RATIO, "closest", "types", "statics", "collision_filter", "filter_explosion_cover")

	return hit
end

BtChaosPoxwalkerExplodeAction._apply_hit_player_buff = function (self, unit, physics_world, source_position, buff_name, t)
	for hit_unit, _ in pairs(HIT_UNITS) do
		local unit_data_extension = ScriptUnit.has_extension(hit_unit, "unit_data_system")
		local hit_breed = unit_data_extension and unit_data_extension:breed()
		local buff_extension = HEALTH_ALIVE[hit_unit] and ScriptUnit.has_extension(hit_unit, "buff_system")

		if hit_breed and Breed.is_player(hit_breed) and buff_extension then
			local torso_position = POSITION_LOOKUP[hit_unit] + Vector3(0, 0, PLAYER_TORSO_HEIGHT)

			if not _is_behind_cover(physics_world, source_position, torso_position) then
				buff_extension:add_internally_controlled_buff(buff_name, t, "owner_unit", unit)
			end
		end
	end

	table.clear(HIT_UNITS)
end

BtChaosPoxwalkerExplodeAction.run = function (self, unit, breed, blackboard, scratchpad, action_data, dt, t)
	return "done"
end

return BtChaosPoxwalkerExplodeAction
