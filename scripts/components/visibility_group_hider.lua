-- chunkname: @scripts/components/visibility_group_hider.lua

local VisibilityGroupHider = component("VisibilityGroupHider")
local unit_has_visibility_group = Unit.has_visibility_group
local unit_set_visibility = Unit.set_visibility
local EMPTY_TABLE = {}

local function _create_visibility_states(unit, visible_groups, other_groups)
	local states = {}

	for i = 1, #visible_groups do
		local group_name = visible_groups[i]

		if group_name ~= "" and unit_has_visibility_group(unit, group_name) then
			states[group_name] = true
		end
	end

	for i = 1, #other_groups do
		local group_name = other_groups[i]

		if group_name ~= "" and states[group_name] == nil and unit_has_visibility_group(unit, group_name) then
			states[group_name] = false
		end
	end

	return states
end

VisibilityGroupHider.init = function (self, unit)
	self._unit = unit

	local visibility_groups_1p = self:get_data(unit, "visibility_groups_1p") or EMPTY_TABLE
	local visibility_groups_3p = self:get_data(unit, "visibility_groups_3p") or EMPTY_TABLE

	self._visibility_states_1p = _create_visibility_states(unit, visibility_groups_1p, visibility_groups_3p)
	self._visibility_states_3p = _create_visibility_states(unit, visibility_groups_3p, visibility_groups_1p)

	self:_apply_visibility_states(self._visibility_states_3p)
end

VisibilityGroupHider.enable = function (self, unit)
	return
end

VisibilityGroupHider.disable = function (self, unit)
	return
end

VisibilityGroupHider.destroy = function (self, unit)
	return
end

VisibilityGroupHider.editor_validate = function (self, unit)
	local success = true
	local error_message = ""

	if not rawget(_G, "LevelEditor") then
		return success, error_message
	end

	local visibility_groups_1p = self:get_data(unit, "visibility_groups_1p") or EMPTY_TABLE
	local visibility_groups_3p = self:get_data(unit, "visibility_groups_3p") or EMPTY_TABLE
	local checked_group_names = {}

	for _, visibility_groups in ipairs({
		visibility_groups_1p,
		visibility_groups_3p,
	}) do
		for i = 1, #visibility_groups do
			local group_name = visibility_groups[i]

			if group_name ~= "" and not checked_group_names[group_name] then
				checked_group_names[group_name] = true

				if not unit_has_visibility_group(unit, group_name) then
					success = false
					error_message = error_message .. string.format("\nMissing visibility group %q", group_name)
				end
			end
		end
	end

	return success, error_message
end

VisibilityGroupHider._apply_visibility_states = function (self, visibility_states)
	local unit = self._unit

	for group_name, visible in pairs(visibility_states) do
		unit_set_visibility(unit, group_name, visible)
	end
end

VisibilityGroupHider.events.show_first_person_visibility_groups = function (self)
	self:_apply_visibility_states(self._visibility_states_1p)
end

VisibilityGroupHider.events.show_third_person_visibility_groups = function (self)
	self:_apply_visibility_states(self._visibility_states_3p)
end

VisibilityGroupHider.component_data = {
	visibility_groups_1p = {
		ui_name = "Visibility Groups 1P",
		ui_type = "text_box_array",
		values = {
			"Arms",
		},
	},
	visibility_groups_3p = {
		ui_name = "Visibility Groups 3P",
		ui_type = "text_box_array",
		values = {
			"Arms",
			"Shoulders",
		},
	},
	inputs = {
		show_first_person_visibility_groups = {
			accessibility = "public",
			type = "event",
		},
		show_third_person_visibility_groups = {
			accessibility = "public",
			type = "event",
		},
	},
}

return VisibilityGroupHider
