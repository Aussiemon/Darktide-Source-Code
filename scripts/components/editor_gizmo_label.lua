-- chunkname: @scripts/components/editor_gizmo_label.lua

local EditorGizmoLabel = component("EditorGizmoLabel")

EditorGizmoLabel.init = function (self, unit)
	return false
end

EditorGizmoLabel.enable = function (self, unit)
	return
end

EditorGizmoLabel.disable = function (self, unit)
	return
end

EditorGizmoLabel.destroy = function (self, unit)
	return
end

EditorGizmoLabel.component_data = {
	mesh = {
		ui_name = "Mesh",
		ui_type = "combo_box",
		value = "none",
		options = {
			"none",
			"test_pin",
			"test_point_of_interest",
		},
	},
	text = {
		ui_name = "Text",
		ui_type = "text_box",
		validator = "AllCharactersAllowed",
		value = "",
	},
	attach_node = {
		ui_name = "Attach Node (empty = root)",
		ui_type = "text_box",
		value = "",
	},
}

return EditorGizmoLabel
