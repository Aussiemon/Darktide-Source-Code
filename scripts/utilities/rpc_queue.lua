-- chunkname: @scripts/utilities/rpc_queue.lua

local RPCQueue = class("RPCQueue")
local REMAINING_BUFFER_SIZE_MINIMUM = 8000

RPCQueue.init = function (self, channel_id, settings)
	self._max_rpcs = settings.max_rpcs
	self._max_args = settings.max_args
	self._stride = 2 + self._max_args
	self._rpcs_per_second = settings.rpcs_per_second

	local queue_size = self._max_rpcs * self._stride

	self._queue = Script.new_array(queue_size)
	self._channel_id = channel_id
	self._num_queued = 0
	self._queue_index = 1
	self._send_index = 1
	self._send_budget = 0
	self._overflow_logged = false
end

RPCQueue.update = function (self, dt)
	local budget = self._send_budget + self._rpcs_per_second * math.min(dt, 0.1)
	local num_to_send = math.floor(budget)

	for i = 1, num_to_send do
		if not self:_can_send_next_rpc() then
			break
		end

		self:_send_next_rpc()
	end

	self._send_budget = budget - num_to_send
end

RPCQueue._can_send_next_rpc = function (self)
	if self._num_queued == 0 then
		return false
	end

	local channel_id = self._channel_id
	local peer_id = Network.peer_id(channel_id)
	local remaining_buffer_size = Network.reliable_send_buffer_left(peer_id)

	if remaining_buffer_size < REMAINING_BUFFER_SIZE_MINIMUM then
		return false
	end

	return true
end

RPCQueue._send_next_rpc = function (self)
	local send_index = self._send_index
	local base = (send_index - 1) * self._stride
	local queue = self._queue
	local rpc_name = queue[base + 1]
	local num_args = queue[base + 2]

	RPC[rpc_name](self._channel_id, unpack(queue, base + 3, base + 2 + num_args))

	queue[base + 1] = nil
	queue[base + 2] = nil

	for i = 1, num_args do
		queue[base + 2 + i] = nil
	end

	local num_queued = self._num_queued - 1

	self._num_queued = num_queued

	if num_queued == 0 then
		self._overflow_logged = false
	end

	local next_send_index = send_index + 1

	if next_send_index > self._max_rpcs then
		next_send_index = 1
	end

	self._send_index = next_send_index

	return send_index
end

RPCQueue.queue_rpc = function (self, rpc_name, ...)
	local num_args = select("#", ...)

	if self._num_queued == self._max_rpcs then
		if not self._overflow_logged then
			self._overflow_logged = true

			Log.error("RPCQueue", "Queue full (%d rpcs), dropping %q. Increase max_rpcs.", self._max_rpcs, rpc_name)
		end

		return
	end

	local base = (self._queue_index - 1) * self._stride
	local queue = self._queue

	queue[base + 1] = rpc_name
	queue[base + 2] = num_args

	for i = 1, num_args do
		queue[base + 2 + i] = select(i, ...)
	end

	self._num_queued = self._num_queued + 1

	local queue_index = self._queue_index + 1

	if queue_index > self._max_rpcs then
		queue_index = 1
	end

	self._queue_index = queue_index
end

RPCQueue.destroy = function (self)
	self._queue = nil
end

return RPCQueue
