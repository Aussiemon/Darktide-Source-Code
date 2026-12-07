-- chunkname: @scripts/foundation/utilities/callback.lua

function callback(...)
	local top_arg = select(1, ...)

	if type(top_arg) == "table" then
		local object = top_arg
		local func_name = select(2, ...)
		local num_args = select("#", ...) - 2

		if num_args == 0 then
			return function (...)
				return object[func_name](object, ...)
			end
		elseif num_args == 1 then
			local arg1 = select(3, ...)

			return function (...)
				return object[func_name](object, arg1, ...)
			end
		elseif num_args == 2 then
			local arg1, arg2 = select(3, ...)

			return function (...)
				return object[func_name](object, arg1, arg2, ...)
			end
		elseif num_args == 3 then
			local arg1, arg2, arg3 = select(3, ...)

			return function (...)
				return object[func_name](object, arg1, arg2, arg3, ...)
			end
		elseif num_args == 4 then
			local arg1, arg2, arg3, arg4 = select(3, ...)

			return function (...)
				return object[func_name](object, arg1, arg2, arg3, arg4, ...)
			end
		elseif num_args == 5 then
			local arg1, arg2, arg3, arg4, arg5 = select(3, ...)

			return function (...)
				return object[func_name](object, arg1, arg2, arg3, arg4, arg5, ...)
			end
		elseif num_args == 6 then
			local arg1, arg2, arg3, arg4, arg5, arg6 = select(3, ...)

			return function (...)
				return object[func_name](object, arg1, arg2, arg3, arg4, arg5, arg6, ...)
			end
		elseif num_args == 7 then
			local arg1, arg2, arg3, arg4, arg5, arg6, arg7 = select(3, ...)

			return function (...)
				return object[func_name](object, arg1, arg2, arg3, arg4, arg5, arg6, arg7, ...)
			end
		elseif num_args == 8 then
			local arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8 = select(3, ...)

			return function (...)
				return object[func_name](object, arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, ...)
			end
		elseif num_args == 9 then
			local arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9 = select(3, ...)

			return function (...)
				return object[func_name](object, arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9, ...)
			end
		elseif num_args == 10 then
			local arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9, arg10 = select(3, ...)

			return function (...)
				return object[func_name](object, arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9, arg10, ...)
			end
		else
			ferror("A maximum of 10 arguments may be provided, attempted to provide %d", num_args)
		end
	elseif type(top_arg) == "function" then
		local func = top_arg
		local num_args = select("#", ...) - 1

		if num_args == 0 then
			return func
		elseif num_args == 1 then
			local arg1 = select(2, ...)

			return function (...)
				return func(arg1, ...)
			end
		elseif num_args == 2 then
			local arg1, arg2 = select(2, ...)

			return function (...)
				return func(arg1, arg2, ...)
			end
		elseif num_args == 3 then
			local arg1, arg2, arg3 = select(2, ...)

			return function (...)
				return func(arg1, arg2, arg3, ...)
			end
		elseif num_args == 4 then
			local arg1, arg2, arg3, arg4 = select(2, ...)

			return function (...)
				return func(arg1, arg2, arg3, arg4, ...)
			end
		elseif num_args == 5 then
			local arg1, arg2, arg3, arg4, arg5 = select(2, ...)

			return function (...)
				return func(arg1, arg2, arg3, arg4, arg5, ...)
			end
		elseif num_args == 6 then
			local arg1, arg2, arg3, arg4, arg5, arg6 = select(2, ...)

			return function (...)
				return func(arg1, arg2, arg3, arg4, arg5, arg6, ...)
			end
		elseif num_args == 7 then
			local arg1, arg2, arg3, arg4, arg5, arg6, arg7 = select(2, ...)

			return function (...)
				return func(arg1, arg2, arg3, arg4, arg5, arg6, arg7, ...)
			end
		elseif num_args == 8 then
			local arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8 = select(2, ...)

			return function (...)
				return func(arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, ...)
			end
		elseif num_args == 9 then
			local arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9 = select(2, ...)

			return function (...)
				return func(arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9, ...)
			end
		elseif num_args == 10 then
			local arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9, arg10 = select(2, ...)

			return function (...)
				return func(arg1, arg2, arg3, arg4, arg5, arg6, arg7, arg8, arg9, arg10, ...)
			end
		else
			ferror("A maximum of 10 arguments may be provided, attempted to provide %d", num_args)
		end
	else
		ferror("callback(...) incorrectly called")
	end
end

return callback
