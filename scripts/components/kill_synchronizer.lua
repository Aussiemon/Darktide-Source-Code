-- chunkname: @scripts/components/kill_synchronizer.lua

local KillSynchronizer = component("KillSynchronizer")

KillSynchronizer.init = function (self, unit)
	local kill_synchronizer_extension = ScriptUnit.fetch_component_extension(unit, "event_synchronizer_system")

	if kill_synchronizer_extension then
		local objective_name = self:get_data(unit, "objective_name")
		local auto_start = self:get_data(unit, "automatic_start")
		local override_group_locality = self:get_data(unit, "override_objective_group_locality")

		kill_synchronizer_extension:setup_from_component(objective_name, auto_start, override_group_locality)

		self._kill_synchronizer_extension = kill_synchronizer_extension
	end
end

KillSynchronizer.editor_init = function (self, unit)
	return
end

KillSynchronizer.editor_validate = function (self, unit)
	return true, ""
end

KillSynchronizer.start_kill_event = function (self)
	if self._kill_synchronizer_extension then
		self._kill_synchronizer_extension:start_event()
	end
end

KillSynchronizer.enable = function (self, unit)
	return
end

KillSynchronizer.disable = function (self, unit)
	return
end

KillSynchronizer.destroy = function (self, unit)
	return
end

KillSynchronizer.component_data = {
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
		ui_name = "Automatic Start On Mission Start",
		ui_type = "check_box",
		value = false,
	},
	inputs = {
		start_kill_event = {
			accessibility = "public",
			type = "event",
		},
	},
	extensions = {
		"KillSynchronizerExtension",
	},
}

return KillSynchronizer
