-- chunkname: @scripts/managers/mutator/mutators/mutator_gameplay/mutator_gameplay_live_event_saints_grudge_shrine_buffs.lua

require("scripts/managers/mutator/mutators/mutator_gameplay/mutator_gameplay_base")

local FixedFrame = require("scripts/utilities/fixed_frame")
local PLAYER_SHRINE_BUFF = "live_event_saints_grudge_shrine_buff"
local MutatorGameplayLiveEventSaintsGrudgeShrineBuffs = class("MutatorGameplayLiveEventSaintsGrudgeShrineBuffs", "MutatorGameplayBase")

local function _add_shrine_buff_stacks(player_unit, stacks, fixed_t)
	local buff_extension = ScriptUnit.has_extension(player_unit, "buff_system")

	if not buff_extension then
		return
	end

	for _ = 1, stacks do
		buff_extension:add_internally_controlled_buff(PLAYER_SHRINE_BUFF, fixed_t)
	end
end

MutatorGameplayLiveEventSaintsGrudgeShrineBuffs.init = function (self, owner, settings, triggered_by_level)
	MutatorGameplayLiveEventSaintsGrudgeShrineBuffs.super.init(self, owner, settings, triggered_by_level)

	if not self._is_server then
		return
	end

	self._shrines_completed = 0

	Managers.event:register(self, "saints_grudge_shrine_challenge_completed", "_on_shrine_challenge_completed")
	Managers.event:register(self, "mission_buffs_event_player_spawned", "_on_event_mission_buffs_event_player_spawned")
end

MutatorGameplayLiveEventSaintsGrudgeShrineBuffs.destroy = function (self)
	if self._is_server then
		Managers.event:unregister(self, "saints_grudge_shrine_challenge_completed")
		Managers.event:unregister(self, "mission_buffs_event_player_spawned")
	end

	MutatorGameplayLiveEventSaintsGrudgeShrineBuffs.super.destroy(self)
end

MutatorGameplayLiveEventSaintsGrudgeShrineBuffs._on_shrine_challenge_completed = function (self)
	self._shrines_completed = self._shrines_completed + 1

	local fixed_t = FixedFrame.get_latest_fixed_time()
	local players = Managers.player:human_players()

	for _, player in pairs(players) do
		local player_unit = player.player_unit

		if HEALTH_ALIVE[player_unit] then
			_add_shrine_buff_stacks(player_unit, 1, fixed_t)
		end
	end
end

MutatorGameplayLiveEventSaintsGrudgeShrineBuffs._on_event_mission_buffs_event_player_spawned = function (self, player, is_respawn, player_unit)
	if self._shrines_completed <= 0 then
		return
	end

	if not player:is_human_controlled() then
		return
	end

	if not ALIVE[player_unit] then
		return
	end

	_add_shrine_buff_stacks(player_unit, self._shrines_completed, FixedFrame.get_latest_fixed_time())
end

return MutatorGameplayLiveEventSaintsGrudgeShrineBuffs
