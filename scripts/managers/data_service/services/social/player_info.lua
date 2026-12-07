-- chunkname: @scripts/managers/data_service/services/social/player_info.lua

local FriendInterface = require("scripts/managers/data_service/services/social/friend_interface")
local PresenceInterface = require("scripts/managers/presence/presence_entry")
local PresenceSettings = require("scripts/settings/presence/presence_settings")
local SocialConstants = require("scripts/managers/data_service/services/social/social_constants")
local Promise = require("scripts/foundation/utilities/promise")
local ProfileUtils = require("scripts/utilities/profile_utils")
local PlayerInfo = class("PlayerInfo")
local OnlineStatus = SocialConstants.OnlineStatus
local PartyStatus = SocialConstants.PartyStatus
local FriendStatus = SocialConstants.FriendStatus
local Platforms = SocialConstants.Platforms

PlayerInfo.init = function (self, presence_account_id_change_callback)
	self._presence = nil
	self._platform_social = nil
	self._account_id = nil
	self._account_name = nil
	self._activity_id = nil
	self._friend_status = FriendStatus.none
	self._is_blocked = false
	self._is_party_member = false
	self._is_text_muted = false
	self._is_voice_muted = false
	self._online_status = OnlineStatus.offline
	self._player_unique_id = nil
	self._last_time_played_with = nil
	self._presence_account_id_change_callback = presence_account_id_change_callback
	self._platform_id = nil
	self._platform = nil
end

PlayerInfo.destroy = function (self)
	return
end

PlayerInfo.set_account = function (self, account_id, account_name)
	if account_id ~= self._account_id or account_name ~= self._account_name then
		self._account_id = account_id
		self._account_name = account_id and account_name

		self:_update_presence()
	end
end

PlayerInfo.set_platform_social = function (self, platform_social)
	if not platform_social then
		self._platform_social = platform_social

		self:_update_presence()

		return
	end

	local old_platform_social = self._platform_social

	if platform_social == old_platform_social then
		return
	elseif platform_social and old_platform_social and platform_social:id() == old_platform_social:id() then
		self._platform_social = platform_social

		return
	end

	self._platform_social = platform_social

	self:_update_presence()
end

PlayerInfo.platform_social = function (self)
	return self._platform_social
end

PlayerInfo.account_id = function (self)
	local presence = self:_get_presence()

	return self._account_id or presence and presence:account_id() ~= "" and presence:account_id()
end

PlayerInfo.user_display_name = function (self, use_stale, no_platform_icon)
	local name = self._user_display_name

	if use_stale and name then
		return name
	end

	local presence = self:_get_presence()
	local platform_social = self._platform_social

	name = presence and presence:platform_persona_name_or_account_name(self._platform, self._platform_id) or platform_social and platform_social:name() or self._account_name or "N/A"

	local platform_icon, color_override = self:platform_icon()

	if platform_icon and not no_platform_icon then
		name = string.format("%s %s", platform_icon, name)
	end

	if not no_platform_icon then
		color_override = nil
	end

	self._user_display_name = name

	return name, color_override
end

PlayerInfo.platform_icon = function (self)
	local presence = self:_get_presence()
	local platform_social = self._platform_social

	if presence then
		return presence:platform_icon(self._platform)
	elseif platform_social then
		return platform_social:platform_icon()
	end

	return nil
end

PlayerInfo.online_status = function (self, use_stale)
	local online_status = self._online_status

	if use_stale and online_status then
		return online_status
	end

	local platform_social = self._platform_social
	local presence = self:_get_presence()

	if presence and presence:is_online() then
		online_status = OnlineStatus.online
	elseif platform_social then
		online_status = platform_social:online_status()
	elseif presence then
		online_status = OnlineStatus.offline
	end

	if (online_status == OnlineStatus.offline or online_status == OnlineStatus.platform_online) and self._is_party_member then
		online_status = OnlineStatus.reconnecting
	end

	if online_status ~= self._online_status then
		self:_update_presence()
	end

	self._online_status = online_status

	return online_status
end

PlayerInfo.is_friend = function (self)
	local platform_social = self._platform_social

	if platform_social then
		return not self._is_blocked and not platform_social:is_blocked() and (self._friend_status == FriendStatus.friend or platform_social:is_friend())
	else
		return not self._is_blocked and self._friend_status == FriendStatus.friend
	end
end

PlayerInfo.friend_status = function (self)
	return self._friend_status
end

PlayerInfo.set_friend_status = function (self, status)
	self._friend_status = status
end

PlayerInfo.platform_friend_status = function (self)
	local platform_social = self._platform_social

	return platform_social and (platform_social:is_friend() and FriendStatus.friend or FriendStatus.none)
end

PlayerInfo.is_blocked = function (self)
	local platform_social = self._platform_social

	return self._is_blocked or self._friend_status == FriendStatus.ignored or platform_social and platform_social:is_blocked() or false
end

PlayerInfo.is_platform_blocked = function (self)
	local platform_social = self._platform_social

	return platform_social and platform_social:is_blocked() or false
end

PlayerInfo.set_is_blocked = function (self, is_blocked)
	self._is_blocked = is_blocked
	self._is_text_muted = is_blocked
	self._is_voice_muted = is_blocked

	Managers.event:trigger("player_mute_status_changed", self._account_id)
end

PlayerInfo.is_text_muted = function (self)
	return self._is_text_muted
end

PlayerInfo.set_is_text_muted = function (self, is_muted)
	self._is_text_muted = is_muted

	Managers.event:trigger("player_mute_status_changed", self._account_id)
end

PlayerInfo.is_voice_muted = function (self)
	local platform_user_id = self:platform_user_id()
	local is_platform_muted = Managers.account:is_muted(platform_user_id)

	return is_platform_muted or self._is_voice_muted
end

PlayerInfo.set_is_voice_muted = function (self, is_muted)
	self._is_voice_muted = is_muted

	Managers.event:trigger("player_mute_status_changed", self._account_id)
end

PlayerInfo.last_time_played_with = function (self)
	return self._last_time_played_with
end

PlayerInfo.set_last_time_played_with = function (self, time)
	self._last_time_played_with = time
end

PlayerInfo.cross_play_disabled = function (self)
	local presence = self:_get_presence()

	return presence and presence:cross_play_disabled()
end

PlayerInfo.cross_play_disabled_in_party = function (self)
	local presence = self:_get_presence()

	return presence and presence:cross_play_disabled_in_party()
end

PlayerInfo.is_cross_playing = function (self)
	local presence = self:_get_presence()

	return presence and presence:is_cross_playing()
end

PlayerInfo.is_myself = function (self)
	local presence = self:_get_presence()

	return presence and presence:is_myself()
end

PlayerInfo.is_platform_friend = function (self)
	return self._platform_social ~= nil and self:is_friend()
end

PlayerInfo.platform = function (self)
	local platform_social = self._platform_social
	local presence = self:_get_presence()
	local saved_platform = self._platform ~= "" and self._platform or nil

	return saved_platform or platform_social and platform_social:platform() or presence and presence:platform() or "Unknown"
end

PlayerInfo.set_platform = function (self, platform)
	if platform ~= "" then
		self._platform = platform
	end
end

PlayerInfo.platform_user_id = function (self)
	local platform_social = self._platform_social
	local presence = self:_get_presence()
	local saved_platform_id = self._platform_id ~= "" and self._platform_id or nil

	return saved_platform_id or platform_social and platform_social:id() or presence and presence:platform_user_id() or ""
end

PlayerInfo.set_platform_user_id = function (self, platform_id)
	if platform_id ~= "" then
		self._platform_id = platform_id
	end
end

PlayerInfo.player_activity_id = function (self)
	local presence = self:_get_presence()

	return presence and presence:activity_id()
end

PlayerInfo.player_activity_loc_string = function (self)
	local activity_id = self:player_activity_id()

	if activity_id then
		return PresenceSettings.settings[activity_id].hud_localization
	end

	return nil
end

PlayerInfo.character_name = function (self)
	if self:is_blocked() then
		return Localize("loc_blocking_player")
	else
		local account_manager = Managers.account
		local user_has_restrictions = account_manager:user_has_restriction() or account_manager:user_generated_content_restricted()
		local is_own_player = self:is_own_player()
		local profile = self:profile()

		if user_has_restrictions and not is_own_player then
			return profile and ProfileUtils.character_archetype_title(profile, true) or ""
		else
			return profile and profile.name or ""
		end
	end
end

PlayerInfo.character_level = function (self)
	local profile = self:profile()

	return profile and profile.current_level or 0
end

PlayerInfo.character_id = function (self)
	local profile = self:profile()

	return profile and profile.character_id or ""
end

PlayerInfo.is_own_player = function (self)
	return Managers.presence:presence_entry_myself():account_id() == self._account_id
end

PlayerInfo.num_party_members = function (self)
	local presence = self:_get_presence()

	return presence and presence:num_party_members() or 1
end

PlayerInfo.num_mission_members = function (self)
	local presence = self:_get_presence()

	return presence and presence:num_mission_members() or 1
end

PlayerInfo.party_status = function (self)
	local presence = self:_get_presence()
	local party_manager = Managers.party_immaterium

	if presence and party_manager then
		local account_id = self:account_id()
		local party_member = party_manager:member_from_account_id(account_id)

		if party_manager:get_invite_by_account_id(account_id) then
			return PartyStatus.invite_pending
		elseif party_member and presence:num_party_members() > 1 then
			return PartyStatus.mine
		elseif self._is_party_member then
			return PartyStatus.same_mission
		elseif presence:num_party_members() > 1 then
			return PartyStatus.other
		end
	end

	return PartyStatus.none
end

PlayerInfo.set_is_party_member = function (self, is_member)
	self._is_party_member = is_member
end

PlayerInfo.party_id = function (self)
	local presence = self:_get_presence()

	return presence and presence:party_id()
end

PlayerInfo.peer_id = function (self)
	local presence = self:_get_presence()

	if presence then
		local account_id = self:account_id()
		local players = Managers.player:players()

		for _, player in pairs(players) do
			if player:account_id() == account_id then
				return player:peer_id()
			end
		end
	end

	return nil
end

PlayerInfo.profile = function (self)
	local player_unique_id = self._player_unique_id
	local player = player_unique_id and Managers.player:human_player(player_unique_id)

	if player then
		return player:profile()
	else
		local account_id = self:account_id()
		local players = Managers.player:human_players()

		for unique_id, player in pairs(players) do
			if player:account_id() == account_id then
				self._player_unique_id = unique_id

				return player:profile()
			end
		end
	end

	local presence = self:_get_presence()
	local profile = presence and presence:character_profile()

	return profile
end

PlayerInfo.first_update_promise = function (self)
	local presence = self:_get_presence()

	return presence:first_update_promise():next(function (presence)
		return self
	end)
end

PlayerInfo._update_presence = function (self)
	local platform_social = self._platform_social

	if self._account_id then
		self._presence = Managers.presence:get_presence(self._account_id)
	elseif platform_social and (platform_social:online_status() == OnlineStatus.platform_online or platform_social:platform() == Platforms.xbox) then
		local promise

		self._presence, promise = Managers.presence:get_presence_by_platform(self._platform_social:platform(), self._platform_social:id())

		promise:next(function ()
			local presence = self._presence
			local account_id = self._account_id or ""

			if presence:account_id() ~= account_id then
				self._account_id = presence:account_id()
				self._account_name = presence:account_name()

				self._presence_account_id_change_callback(self)
			end
		end)
	end
end

PlayerInfo._get_presence = function (self)
	local presence = self._presence

	if presence and presence:is_alive() then
		return presence
	else
		self._presence = nil

		self:_update_presence()

		return self._presence
	end
end

PlayerInfo.__tostring = function (self)
	return string.format("account_id: [%s], has platform_social: %s, has presence: %s", self._account_id, self._platform_social and "Yes" or "No", self._presence and "Yes" or "No")
end

return PlayerInfo
