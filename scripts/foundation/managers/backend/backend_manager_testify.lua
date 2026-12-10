-- chunkname: @scripts/foundation/managers/backend/backend_manager_testify.lua

local skip_campaign_popup_requested = {}
local BackendManagerTestify = {
	fail_on_not_authenticated = function (backend_manager)
		if not backend_manager:authenticated() then
			ferror("The client is not authenticated. The test needs client authentification to run.\n" .. "Check that testify has correctly started Steam and that the steam_appid.txt file is present " .. "in the engine directory. eg: C:\\BitSquidBinaries\\bishop\\engine\\win64\\dev.\n" .. "If those 2 conditions are met and the problem persists, ping @TestAutomation on Slack.")
		end
	end,
	load_mission_in_mission_board = function (backend_manager, params)
		local map = params.map
		local challenge = params.challenge
		local resistance = params.resistance
		local circumstance_name = params.circumstance_name
		local side_mission = params.side_mission

		Managers.backend.interfaces.mission_board:create_mission({
			credits = 0,
			xp = 0,
			map = map,
			flags = {},
			circumstance = circumstance_name,
			sideMission = side_mission,
			bonuses = {},
			challenge = challenge,
			resistance = resistance,
		}):next(function (response)
			return response.mission
		end):next(function (mission)
			local mission_id = mission.id
			local party_manager = Managers.party_immaterium

			party_manager:wanted_mission_selected(mission_id)
		end):catch(function (error)
			Log.error("BackendManagerTestify", "Could not create debug mission " .. table.tostring(error, 5))
		end)
	end,
	mark_skip_campaign_popup_shown = function (backend_manager)
		local mission_board_service = Managers.data_service.mission_board
		local player = Managers.player:local_player(1)
		local character_id = player:character_id()

		if not math.is_uuid(character_id) then
			return
		end

		local state = skip_campaign_popup_requested[character_id]

		if state == nil then
			skip_campaign_popup_requested[character_id] = "setting"

			local account_id = player:account_id()

			mission_board_service:set_character_has_been_shown_skip_campaign_popup(account_id, character_id):next(function (result)
				if type(result) == "table" and result.__class_name == "BackendError" then
					skip_campaign_popup_requested[character_id] = nil

					return
				end

				skip_campaign_popup_requested[character_id] = "set"

				mission_board_service:fetch_character_campaign_skip_data(account_id, character_id)
			end)

			return Testify.RETRY
		end

		if state ~= "set" or not mission_board_service:get_has_character_been_asked_to_skip_campaign() then
			return Testify.RETRY
		end

		skip_campaign_popup_requested[character_id] = nil
	end,
	force_completed_story_missions = function (backend_manager, mission_names)
		local mission_board_service = Managers.data_service.mission_board

		mission_board_service.get_filtered_missions_data = nil

		local get_filtered_missions_data = mission_board_service.get_filtered_missions_data
		local completed_by_name = table.set(mission_names)

		mission_board_service.get_filtered_missions_data = function (service)
			local missions_data = table.clone(get_filtered_missions_data(service))
			local story_missions = missions_data.story or {}

			missions_data.story = story_missions

			for mission_name, mission_data in pairs(story_missions) do
				mission_data.completed = completed_by_name[mission_name] == true
			end

			for mission_name in pairs(completed_by_name) do
				story_missions[mission_name] = story_missions[mission_name] or {
					completed = true,
				}
			end

			return missions_data
		end
	end,
	clear_forced_completed_story_missions = function (backend_manager)
		Managers.data_service.mission_board.get_filtered_missions_data = nil
	end,
}

return BackendManagerTestify
