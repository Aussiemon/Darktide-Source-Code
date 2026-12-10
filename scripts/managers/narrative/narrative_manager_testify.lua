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
	set_story_to_chapter = function (narrative_manager, story_name, chapter_name)
		return narrative_manager:set_story_to_chapter(story_name, chapter_name)
	end,
	last_completed_chapter_name = function (narrative_manager, story_name)
		local chapter = narrative_manager:last_completed_chapter(story_name)

		return chapter and chapter.name or nil
	end,
}

return NarrativeManagerTestify
