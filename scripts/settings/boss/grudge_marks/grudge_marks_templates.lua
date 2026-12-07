-- chunkname: @scripts/settings/boss/grudge_marks/grudge_marks_templates.lua

local GrudgeMarksSettings = require("scripts/settings/boss/grudge_marks/grudge_marks_settings")
local MISSION_TYPE = GrudgeMarksSettings.rules.mission_type
local GrudgeMarksTemplates = {}
local _registered_names = {}
local _registered_buff_names = {}
local _templates_by_name = {}

local function _extract_grudge_marks_templates(path)
	local templates = require(path)

	for i = 1, #templates do
		local template = templates[i]
		local name = template.name
		local buff_name = template.buff_name
		local required_mission_types = template.required_mission_types

		if required_mission_types then
			for j = 1, #required_mission_types do
				-- Nothing
			end
		end

		_registered_names[name] = path
		_registered_buff_names[buff_name] = name
		_templates_by_name[name] = template
		GrudgeMarksTemplates[#GrudgeMarksTemplates + 1] = template
	end
end

local function _validate_mutual_exclusivity()
	for name, template in pairs(_templates_by_name) do
		local mutually_exclusive_with = template.mutually_exclusive_with

		if mutually_exclusive_with then
			for i = 1, #mutually_exclusive_with do
				do
					local other_name = mutually_exclusive_with[i]
					local other_template = _templates_by_name[other_name]

					if other_template then
						-- Nothing
					end

					::label_1_0::

					local other_mutually_exclusive_with = other_template.mutually_exclusive_with
				end

				::label_1_1::
			end
		end
	end
end

_extract_grudge_marks_templates("scripts/settings/boss/grudge_marks/base_grudge_marks_templates")
_extract_grudge_marks_templates("scripts/settings/boss/grudge_marks/live_event_saints_grudge_grudge_marks_templates")
_validate_mutual_exclusivity()

return GrudgeMarksTemplates
