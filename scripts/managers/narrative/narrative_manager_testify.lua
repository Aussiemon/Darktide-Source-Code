-- chunkname: @scripts/managers/narrative/narrative_manager_testify.lua

local NarrativeManagerTestify = {
	wait_for_narrative_saved = function (narrative_manager)
		narrative_manager:_process_dirty_data(0, true)

		for _, character_data in pairs(narrative_manager._characters) do
			if character_data.is_dirty or character_data.is_saving then
				return Testify.RETRY
			end
		end
	end,
}

return NarrativeManagerTestify
