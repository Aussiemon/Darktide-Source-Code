-- chunkname: @scripts/ui/views/main_menu_view/main_menu_view_testify.lua

local DLCUtils = require("scripts/utilities/dlc_utils")
local ProfileUtils = require("scripts/utilities/profile_utils")
local _availability_checks = setmetatable({}, {
	__mode = "k",
})
local MainMenuViewTestify = {
	delete_all_characters = function (main_menu_view)
		local character_profiles, character_ids = main_menu_view:character_profiles(), {}

		for i = 1, #character_profiles do
			local character_id = character_profiles[i].character_id

			character_ids[#character_ids + 1] = character_id
		end

		Managers.event:trigger("event_request_delete_multiple_characters", character_ids)
	end,
	delete_character_by_name = function (main_menu_view, name)
		local character_profiles, character_ids = main_menu_view:character_profiles(), {}

		for i = 1, #character_profiles do
			local character_name = ProfileUtils.character_name(character_profiles[i])

			if character_name == name then
				local character_id = character_profiles[i].character_id

				character_ids[#character_ids + 1] = character_id
			end
		end

		Managers.event:trigger("event_request_delete_multiple_characters", character_ids)
	end,
	navigate_to_create_character_from_main_menu = function (main_menu_view)
		main_menu_view:on_create_character_pressed()
	end,
	press_play_main_menu = function (main_menu_view)
		main_menu_view:on_play_pressed()
	end,
	select_character_widget = function (main_menu_view, index)
		main_menu_view:on_character_widget_selected(index)
	end,
	select_character_by_archetype = function (main_menu_view, archetype_name)
		local widgets = main_menu_view._character_list_widgets or {}

		for i = 1, #widgets do
			local profile = widgets[i].content.profile

			if profile and profile.archetype.name == archetype_name then
				main_menu_view:on_character_widget_selected(i)

				return
			end
		end

		if #widgets > 0 then
			ferror("No character with archetype %q among the %d character widgets", archetype_name, #widgets)
		end

		return Testify.RETRY
	end,
	select_available_character = function (main_menu_view)
		local widgets = main_menu_view._character_list_widgets or {}
		local profile = main_menu_view._selected_profile

		if #widgets == 0 or not profile then
			return Testify.RETRY
		end

		local check = _availability_checks[main_menu_view]

		if not check or check.profile ~= profile then
			local promise = DLCUtils.is_archetype_available(profile.archetype)

			promise:catch(function ()
				return
			end)

			check = {
				profile = profile,
				promise = promise,
			}
			_availability_checks[main_menu_view] = check
		end

		if check.promise:is_pending() then
			return Testify.RETRY
		end

		_availability_checks[main_menu_view] = nil

		if check.promise:is_fulfilled() and check.promise.value.available then
			return true
		end

		for i = 1, #widgets do
			local widget_profile = widgets[i].content.profile

			if widget_profile and widget_profile.archetype.requires_dlc == nil then
				main_menu_view:on_character_widget_selected(i)

				return true
			end
		end

		return false
	end,
	is_any_character_created = function (main_menu_view)
		local character_profiles = main_menu_view:character_profiles()
		local number_profiles = #character_profiles

		return number_profiles ~= 0
	end,
	wait_for_in_hub = function (main_menu_view)
		main_menu_view:on_play_pressed()

		return Testify.RETRY
	end,
	wait_for_main_menu_play_button_enabled = function (main_menu_view)
		local play_button = main_menu_view._widgets_by_name.play_button.content

		if play_button.visible and play_button.hotspot.disabled ~= true then
			return
		else
			return Testify.RETRY
		end
	end,
}

return MainMenuViewTestify
