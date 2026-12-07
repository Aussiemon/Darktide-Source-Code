-- chunkname: @scripts/backend/grudge_marks.lua

local BackendUtilities = require("scripts/foundation/managers/backend/utilities/backend_utilities")
local GrudgeMarks = class("GrudgeMarks")

GrudgeMarks.settings_by_template = function (self, template_name, optional_version)
	local builder = BackendUtilities.url_builder():path("/data/grudge-marks/settings/"):path(template_name):query("version", optional_version)

	return Managers.backend:title_request(builder:to_string(), {
		method = "GET",
	}):next(function (data)
		return data.body
	end):catch(function (error)
		Log.error("GrudgeMarks", "Failed to fetch grudge marks settings for template '%s': %s", template_name, tostring(error))

		return nil
	end)
end

return GrudgeMarks
