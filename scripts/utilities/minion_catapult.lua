-- chunkname: @scripts/utilities/minion_catapult.lua

local Blackboard = require("scripts/extension_systems/blackboard/utilities/blackboard")
local MinionCatapult = {}

MinionCatapult.catapult_unit = function (unit, velocity)
	local blackboard = BLACKBOARDS[unit]
	local has_catapulted_component = Blackboard.has_component(blackboard, "catapulted")

	if not has_catapulted_component then
		return
	end

	local locomotion_extension = ScriptUnit.extension(unit, "locomotion_system")
	local ignore_forced_mover_kill = true

	locomotion_extension:set_movement_type("constrained_by_mover", nil, ignore_forced_mover_kill)
	locomotion_extension:set_wanted_velocity(velocity)
	locomotion_extension:set_affected_by_gravity(false)

	local navigation_extension = ScriptUnit.extension(unit, "navigation_system")

	navigation_extension:set_enabled(false)

	local catapulted_component = Blackboard.write_component(blackboard, "catapulted")

	catapulted_component.velocity:store(velocity)

	catapulted_component.is_catapulted = true
end

return MinionCatapult
