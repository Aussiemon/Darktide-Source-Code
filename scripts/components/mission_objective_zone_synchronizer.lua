-- chunkname: @scripts/components/mission_objective_zone_synchronizer.lua

local MissionObjectiveZoneSynchronizer = component("MissionObjectiveZoneSynchronizer")

MissionObjectiveZoneSynchronizer.init = function (self, unit)
	local mission_objective_zone_synchronizer_extension = ScriptUnit.fetch_component_extension(unit, "event_synchronizer_system")

	if mission_objective_zone_synchronizer_extension then
		local num_zones_in_mission_objective = self:get_data(unit, "num_zones_in_mission_objective")
		local objective_name = self:get_data(unit, "objective_name")
		local automatic_start = self:get_data(unit, "automatic_start")
		local register_on_spawn = self:get_data(unit, "register_on_spawn")
		local override_group_locality = self:get_data(unit, "override_objective_group_locality")

		mission_objective_zone_synchronizer_extension:setup_from_component(num_zones_in_mission_objective, objective_name, automatic_start, register_on_spawn, override_group_locality)

		self._mission_objective_zone_synchronizer_extension = mission_objective_zone_synchronizer_extension
	end
end

MissionObjectiveZoneSynchronizer.editor_init = function (self, unit)
	return
end

MissionObjectiveZoneSynchronizer.editor_validate = function (self, unit)
	return true, ""
end

MissionObjectiveZoneSynchronizer.start_mission_objective_zone_event = function (self)
	self._mission_objective_zone_synchronizer_extension:start_event()
end

MissionObjectiveZoneSynchronizer.synchronizer_register = function (self)
	self._mission_objective_zone_synchronizer_extension:register()
end

MissionObjectiveZoneSynchronizer.enable = function (self, unit)
	return
end

MissionObjectiveZoneSynchronizer.disable = function (self, unit)
	return
end

MissionObjectiveZoneSynchronizer.destroy = function (self, unit)
	return
end

MissionObjectiveZoneSynchronizer.component_data = {
	num_zones_in_mission_objective = {
		ui_name = "Number of zones in mission objective",
		ui_type = "number",
		value = 1,
	},
	objective_name = {
		ui_name = "Objective name",
		ui_type = "text_box",
		value = "default",
	},
	override_objective_group_locality = {
		ui_name = "Override Objective Group Locality",
		ui_type = "combo_box",
		value = false,
		options_keys = {
			"No Override",
			"Global",
			"Level",
			"Sublevel",
		},
		options_values = {
			false,
			"global",
			"level",
			"sub_level",
		},
	},
	automatic_start = {
		ui_name = "Auto start on mission start",
		ui_type = "check_box",
		value = false,
	},
	register_on_spawn = {
		ui_name = "Register on Spawn",
		ui_type = "check_box",
		value = true,
	},
	inputs = {
		start_mission_objective_zone_event = {
			accessibility = "public",
			type = "event",
		},
		synchronizer_register = {
			accessibility = "public",
			type = "event",
		},
	},
	extensions = {
		"MissionObjectiveZoneSynchronizerExtension",
	},
}

return MissionObjectiveZoneSynchronizer
