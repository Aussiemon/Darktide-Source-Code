-- chunkname: @scripts/foundation/utilities/error.lua

local _stringified_args = {}

local function _format_error_message(format, ...)
	local num_args = select("#", ...)

	for i = 1, num_args do
		_stringified_args[i] = tostring(select(i, ...))
	end

	return string.format(format, unpack(_stringified_args, 1, num_args))
end

Application.warning = function (...)
	if BUILD ~= "release" then
		Application.console_send({
			level = "warning",
			system = "Lua",
			type = "message",
			message = _format_error_message(...),
		})
	end
end

Application.error = function (...)
	if BUILD ~= "release" then
		Application.console_send({
			level = "error",
			system = "Lua",
			type = "message",
			message = _format_error_message(...),
		})
	end
end

local function _fassert(condition, ...)
	if condition then
		return
	end

	local error_message = _format_error_message(...)

	return error(error_message)
end

debug_fassert = _fassert
release_fassert = _fassert

function fassert(...)
	return _fassert(...)
end

function ferror(message, ...)
	local error_message = _format_error_message(message, ...)

	return error(error_message)
end

function expand_error_source(error_message)
	local src, line = error_message:match("^(.-):(%d+): ")

	if not src then
		return error_message
	end

	local level = 1

	while true do
		local info = debug.getinfo(level, "Sl")

		if not info then
			break
		end

		if info.currentline == tonumber(line) and info.short_src == src then
			local full_src = info.source:gsub("^@", "")

			return full_src .. error_message:sub(#src + 1)
		end

		level = level + 1
	end

	return error_message
end

function crash_with_callstack_hash(error_message, callstack_hash)
	local chunk_name = callstack_hash and string.format("<callstack hash:%s>", callstack_hash) or "<error in coroutine error handler>"

	loadstring(string.format("error(%q, 0)", error_message), chunk_name)()
	error("UNREACHABLE")
end
