-- chunkname: @scripts/utilities/memory_resources_parser.lua

local MemoryResourcesParser = {}
local TYPE_HEADER_PATTERN = "^Number of (%S+) instances %((%d+)%):"
local RESOURCE_LINE_PATTERN = "^(%d+) kB %- ([^%s,]+)"
local REFCOUNT_PATTERN = "refcount: (%d+)"
local TYPE_TOTAL_PATTERN = "^Total Memory for %S+ %- (%d+) kB"
local ID_PATTERN = "^#ID%[(%x+)%]$"

local function _id_or_name(token)
	local hash = token:match(ID_PATTERN)

	if hash then
		return hash, nil
	end

	return nil, token
end

MemoryResourcesParser.parse_list_all = function (output, max_resources_per_type)
	local resources = {}
	local current

	for line in (output .. "\n"):gmatch("(.-)\r?\n") do
		local type_token, count = line:match(TYPE_HEADER_PATTERN)

		if type_token then
			local hash, name = _id_or_name(type_token)

			current = {
				count = tonumber(count),
				details = {},
			}
			resources[name or hash] = current
		elseif current then
			local size_kb, resource_token = line:match(RESOURCE_LINE_PATTERN)
			local type_total = not size_kb and line:match(TYPE_TOTAL_PATTERN)

			if type_total then
				current.size = tonumber(type_total)
			elseif size_kb then
				size_kb = tonumber(size_kb)

				local details = current.details

				if not max_resources_per_type or max_resources_per_type > #details then
					local hash, name = _id_or_name(resource_token)

					details[#details + 1] = {
						hash = hash,
						name = name,
						size_kb = size_kb,
						refcount = tonumber(line:match(REFCOUNT_PATTERN)),
					}
				end
			end
		end
	end

	return resources
end

return MemoryResourcesParser
