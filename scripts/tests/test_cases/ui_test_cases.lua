-- chunkname: @scripts/tests/test_cases/ui_test_cases.lua

local TestifySnippets = require("scripts/tests/testify_snippets")
local ArchetypeSettings = require("scripts/settings/archetype/archetype_settings")
local Archetypes = require("scripts/settings/archetype/archetypes")

UITestCases = {}

UITestCases.change_render_settings = function ()
	Testify:run_case(function (dt, t)
		TestifySnippets.skip_splash_and_title_screen()
		Testify:make_request("wait_for_profile_synchronization")
		TestifySnippets.wait(1)

		local render_settings = Testify:make_request("display_and_graphics_presets_settings")

		for i = 1, #render_settings do
			local setting = render_settings[i]
			local setting_display_name = setting.display_name
			local options = setting.options

			if options then
				for j = 1, #options do
					local old_value = Testify:make_request("setting_value", setting)
					local new_value = setting_display_name == "loc_setting_resolution" and j or options[j].id

					if new_value ~= old_value then
						local option_data = {
							setting = setting,
							old_value = old_value,
							new_value = new_value,
						}

						Testify:make_request("setting_on_activated", option_data)
					end
				end
			elseif setting_display_name == "loc_vsync" then
				local old_value = Testify:make_request("setting_value", setting)
				local new_value = not old_value
				local option_data = {
					setting = setting,
					old_value = old_value,
					new_value = new_value,
				}

				Testify:make_request("setting_on_activated", option_data)
			end
		end
	end)
end

local function _archetype_gender_combinations()
	local archetype_list = {}

	for _, archetype in pairs(Archetypes) do
		archetype_list[#archetype_list + 1] = archetype
	end

	table.sort(archetype_list, function (a, b)
		return a.ui_selection_order < b.ui_selection_order
	end)

	local combinations = {}

	for i = 1, #archetype_list do
		local archetype = archetype_list[i]
		local genders = archetype.genders

		for j = 1, #genders do
			combinations[#combinations + 1] = {
				archetype = archetype.name,
				gender = genders[j],
			}
		end
	end

	return combinations
end

UITestCases.create_characters = function ()
	Testify:run_case(function (dt, t)
		local combinations = _archetype_gender_combinations()

		TestifySnippets.skip_splash_and_title_screen()
		Testify:make_request("wait_for_profile_synchronization")
		TestifySnippets.delete_all_characters()

		for i = 1, #combinations do
			local combination = combinations[i]

			TestifySnippets.create_character_from_main_menu(combination.archetype, combination.gender)
			TestifySnippets.exit_to_main_menu_and_wait()
			Testify:make_request("wait_for_profile_synchronization")
			TestifySnippets.delete_all_characters()
		end
	end)
end
