-- chunkname: @scripts/utilities/workflow_state.lua

local WORKFLOW_STATES_ARRAY = {
	"TEMPLATE",
	"BLOCKOUT",
	"PROTOTYPE",
	"FUNCTIONAL",
	"SHIPPABLE",
	"RELEASABLE",
}
local WORKFLOW_STATES = table.enum_from_array(WORKFLOW_STATES_ARRAY)
local WORKFLOW_STATE_ORDER = table.mirror_array_inplace(WORKFLOW_STATES_ARRAY)
local WorkflowState = {}

WorkflowState.available_workflow_states_array = function ()
	return WORKFLOW_STATES_ARRAY
end

WorkflowState.available_workflow_states = function ()
	return WORKFLOW_STATES
end

WorkflowState.workflow_state_index = function (workflow_state)
	return WORKFLOW_STATE_ORDER[workflow_state]
end

return WorkflowState
