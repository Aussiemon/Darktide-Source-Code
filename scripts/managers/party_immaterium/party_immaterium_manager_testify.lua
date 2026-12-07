-- chunkname: @scripts/managers/party_immaterium/party_immaterium_manager_testify.lua

local joinable_presence_wait_request, joinable_presence_wait_started_at

local function joinable_presence_failure(activity_id, is_joinable, can_join_party, join_rejection_reason, timeout_seconds)
	local failed_checks = {}

	if not is_joinable then
		failed_checks[#failed_checks + 1] = "local_player_is_joinable"
	end

	if not can_join_party then
		failed_checks[#failed_checks + 1] = string.format("local_player_can_join_party (%s)", tostring(join_rejection_reason))
	end

	return string.format("presence '%s' still fails %s after %ss", tostring(activity_id), table.concat(failed_checks, ", "), tostring(timeout_seconds))
end

local PartyImmateriumManagerTestify = {
	accept_join_party = function (_, wait_for_popup)
		local constant_elements = Managers.ui:ui_constant_elements()
		local constant_element_popup_handler = constant_elements:element("ConstantElementPopupHandler")
		local widgets_by_name = constant_element_popup_handler:widgets_by_name()
		local accept_button = widgets_by_name.popup_widget_1

		if accept_button then
			constant_element_popup_handler:trigger_widget_callback(accept_button)
		elseif wait_for_popup == false then
			return
		else
			return Testify.RETRY
		end
	end,
	immaterium_join_party = function (party_immaterium_manager, party_id)
		party_immaterium_manager:join_party(party_id)
	end,
	wait_for_joinable_presence = function (_, timeout_seconds)
		local social_service = Managers.data_service.social
		local is_joinable, activity_id = social_service:local_player_is_joinable()
		local can_join_party, join_rejection_reason = social_service:local_player_can_join_party()

		if is_joinable and can_join_party then
			return true
		end

		if type(timeout_seconds) ~= "number" then
			return Testify.RETRY
		end

		local now = Managers.time:time("main")
		local request = Testify:poll_request("wait_for_joinable_presence")

		if request ~= joinable_presence_wait_request or joinable_presence_wait_started_at == nil then
			joinable_presence_wait_request = request
			joinable_presence_wait_started_at = now
		end

		if timeout_seconds > now - joinable_presence_wait_started_at then
			return Testify.RETRY
		end

		return false, joinable_presence_failure(activity_id, is_joinable, can_join_party, join_rejection_reason, timeout_seconds)
	end,
	immaterium_party_id = function (party_immaterium_manager)
		return party_immaterium_manager:party_id()
	end,
	leave_party_immaterium = function (party_immaterium_manager)
		return party_immaterium_manager:leave_party():next(function ()
			return
		end)
	end,
}

return PartyImmateriumManagerTestify
