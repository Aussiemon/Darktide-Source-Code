-- chunkname: @scripts/managers/data_service/services/grudge_marks_service.lua

local GrudgeMarksService = class("GrudgeMarksService")

GrudgeMarksService.init = function (self, backend_interface)
	self._backend_interface = backend_interface
	self._cached_data = {}
	self._cached_promise = {}
end

GrudgeMarksService.get_grudge_marks_settings_by_template = function (self, template_name, optional_version)
	return Managers.backend.interfaces.grudge_marks:settings_by_template(template_name, optional_version)
end

return GrudgeMarksService
