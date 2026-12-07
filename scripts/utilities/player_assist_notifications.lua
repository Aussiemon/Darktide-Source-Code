-- chunkname: @scripts/utilities/player_assist_notifications.lua

local PlayerAssistNotifications = {}

PlayerAssistNotifications.show_notification = function (assisted_unit, assisting_unit, assist_type)
	if assisted_unit == assisting_unit then
		return
	end

	if not assisting_unit or not ALIVE[assisting_unit] then
		return
	end

	local assisting_player = Managers.state.player_unit_spawn:owner(assisting_unit)

	if not assisting_player then
		return
	end

	if not assisting_player:is_human_controlled() then
		return
	end

	local player_unit_spawn_manager = Managers.state.player_unit_spawn
	local peer_id = assisting_player:peer_id()
	local assist_type_lookup = NetworkLookup.assist_type_lookup[assist_type]
	local assisted_player = player_unit_spawn_manager:owner(assisted_unit)
	local assisted_player_channel_id = assisted_player:channel_id()

	if assisted_player_channel_id then
		RPC.rpc_player_assisted(assisted_player_channel_id, peer_id, assist_type_lookup)
	elseif not DEDICATED_SERVER and Managers.player:local_player(1).player_unit == assisted_unit then
		Managers.player:_show_assist_notification(peer_id, assist_type)
	end
end

PlayerAssistNotifications.show_team_notification = function (assisted_unit, assisting_unit, assist_type)
	if assisted_unit == assisting_unit then
		return
	end

	if not assisting_unit or not ALIVE[assisting_unit] then
		return
	end

	if not assisted_unit or not ALIVE[assisted_unit] then
		return
	end

	local assisting_player = Managers.state.player_unit_spawn:owner(assisting_unit)
	local assisted_player = Managers.state.player_unit_spawn:owner(assisted_unit)

	if not assisting_player or not assisted_player then
		return
	end

	local assist_type_lookup = NetworkLookup.assist_type_lookup[assist_type]
	local assisting_peer_id = assisting_player:peer_id()
	local assisting_local_player_id = assisting_player:local_player_id()
	local assisted_peer_id = assisted_player:peer_id()
	local assisted_local_player_id = assisted_player:local_player_id()

	Managers.state.game_session:send_rpc_clients("rpc_player_assisted_team", assisting_peer_id, assisting_local_player_id, assisted_peer_id, assisted_local_player_id, assist_type_lookup)

	if not DEDICATED_SERVER then
		Managers.player:_show_team_assist_notification(assisting_peer_id, assisting_local_player_id, assisted_peer_id, assisted_local_player_id, assist_type)
	end
end

return PlayerAssistNotifications
