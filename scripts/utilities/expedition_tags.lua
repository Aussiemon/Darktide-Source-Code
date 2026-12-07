-- chunkname: @scripts/utilities/expedition_tags.lua

local ExpeditionTags = {}
local RADIUS_BY_LEVEL_TAG = {
	level_size_16 = 8,
	level_size_32 = 16,
	level_size_48 = 24,
	level_size_64 = 32,
}

ExpeditionTags.get_first_available_radius_by_tags = function (tags)
	for _, tag in ipairs(tags) do
		local radius = RADIUS_BY_LEVEL_TAG[tag]

		if radius then
			return radius
		end
	end
end

return ExpeditionTags
