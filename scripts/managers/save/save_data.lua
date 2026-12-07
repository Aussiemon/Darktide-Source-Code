-- chunkname: @scripts/managers/save/save_data.lua

local SaveData = class("SaveData")
local default_hold = IS_WINDOWS
local _check_apply_version_to_keybinds

SaveData.default_account_data = {
	crossplay_accepted = false,
	last_seen_store_id = nil,
	latest_backend_migration_index = -1,
	profile_preset_intro_presented = false,
	right_panel_category = nil,
	input_settings = {
		always_dodge = false,
		com_wheel_delay = 0.3,
		com_wheel_double_tap = "none",
		com_wheel_single_tap = "none",
		companion_command_tap = "double",
		controller_aim_assist = "new_full",
		controller_enable_acceleration = true,
		controller_invert_look_y = false,
		controller_layout = "default",
		controller_look_dead_zone = 0.1,
		controller_look_scale = 1,
		controller_look_scale_ranged = 1,
		controller_look_scale_ranged_alternate_fire = 1,
		controller_look_scale_vertical = 1,
		controller_look_scale_vertical_ranged = 1,
		controller_look_scale_vertical_ranged_alternate_fire = 1,
		controller_motion_acceleration_fast_multiplier = 1,
		controller_motion_acceleration_start_threshold = 75,
		controller_motion_acceleration_zone_size = 150,
		controller_motion_disabled_quick_turn_tilt = true,
		controller_motion_enabled = false,
		controller_motion_flick_stick = false,
		controller_motion_invert_look_y = false,
		controller_motion_look_ranged_alternate_fire_multiplier = 0.5,
		controller_motion_look_ranged_multiplier = 1,
		controller_motion_look_scale = 2,
		controller_motion_look_vertical_multiplier = 0.7,
		controller_motion_smoothing_threshold = 30,
		controller_motion_steadying_threshold = 5,
		controller_motion_template = "all",
		controller_motion_touchbar_disable_motion = true,
		controller_response_curve = "linear",
		controller_response_curve_ranged = "linear",
		controller_response_curve_strength = 50,
		controller_response_curve_strength_ranged = 50,
		diagonal_forward_dodge = true,
		disable_non_forward_dodges = false,
		haptic_trigger_effects_enabled = true,
		haptic_trigger_melee_resistance_strength = "strong",
		haptic_trigger_melee_vibration_strength = "strong",
		haptic_trigger_ranged_resistance_strength = "strong",
		haptic_trigger_ranged_vibration_strength = "strong",
		mouse_invert_look_y = false,
		mouse_look_scale = 1,
		mouse_look_scale_ranged = 1,
		mouse_look_scale_ranged_alternate_fire = 1,
		rumble_enabled = true,
		rumble_intensity = 50,
		rumble_intensity_combat_melee = 100,
		rumble_intensity_combat_ranged = 100,
		rumble_intensity_gameplay = 100,
		rumble_intensity_immersive = 100,
		stationary_dodge = false,
		toggle_ads = false,
		weapon_switch_scroll_wrap = true,
		hold_to_sprint = default_hold,
		hold_to_crouch = default_hold,
		custom_controller_layout = require("scripts/settings/input/custom_controller_layout").default_layout(),
	},
	interface_settings = {
		aim_trajectory_enabled = true,
		assist_notification_type = "notification",
		camera_movement_offset_sway_intensity = 100,
		character_nameplates_in_mission_type = "name_and_title",
		character_titles_color_type = "rarity_colors",
		character_titles_in_mission_color_type = "rarity_colors",
		chat_bubbles_background_opacity = 70,
		chat_bubbles_hub_enabled = true,
		chat_bubbles_lifetime_multiplier = 100,
		chat_bubbles_strike_team_enabled = true,
		chat_bubbles_text_opacity = 100,
		chat_bubbles_text_size = 24,
		combat_feed_enabled = true,
		combat_feed_max_messages = 8,
		combat_feed_message_duration = 5,
		companion_nameplate_in_hub_type = "all",
		companion_nameplate_in_mission_type = "mine_only",
		companion_outlines = "none",
		crafting_pickup_notification_type = "notification",
		crosshair_enabled = true,
		crosshair_type_override = "weapon",
		crossplay_enabled = true,
		dauntless_ability_resource_crosshair_bar_enabled = false,
		dauntless_ability_resource_insufficient_dimming_enabled = true,
		dauntless_ability_resource_threshold_notches_enabled = false,
		dot_special_crosshair_enabled = true,
		forced_dot_crosshair_enabled = false,
		group_buff_icon_in_categories = true,
		hit_indicator_duration = 0.5,
		hit_indicator_enabled = true,
		input_hints_enabled = true,
		my_title_in_hub = false,
		news_enabled = true,
		penance_category_index = false,
		penance_list_setting_show_list_view = false,
		penance_unlock_chat_message_type = "none",
		player_outlines = true,
		portrait_rendering_enabled = true,
		profanity_filter_enabled = true,
		secondary_subtitle_enabled = true,
		secondary_subtitle_font_size = 24,
		show_aura_buff_icons = true,
		show_stamina_percentage_text = true,
		show_stamina_with_fixed_dividers = true,
		stamina_and_dodge_show_together = true,
		stamina_and_dodge_visibility_setting = "dynamic",
		subtitle_background_opacity = 60,
		subtitle_enabled = true,
		subtitle_font_size = 32,
		subtitle_speaker_enabled = true,
		subtitle_text_opacity = 100,
		telemetry_enabled = true,
		voice_chat_visible_all_time = true,
		warp_charge_effects_intensity = 100,
		flash_taskbar_enabled = IS_WINDOWS,
	},
	completed_profile_prologues = {},
	viewed_news_slides = {},
	key_bindings = {
		__key_bindings_version = 1,
		by_service = {},
	},
	character_data = {},
	new_account_items_by_archetype = {},
	favorite_achievements = {},
	selected_sort_options = {},
}
SaveData.default_character_data = {
	training_grounds_danger = 3,
	new_items = {},
	new_items_by_type = {},
	new_item_notifications = {},
	new_completed_contracts = {},
	view_settings = {},
	profile_presets = {
		profile_presets_version = 2,
	},
	favorite_items = {},
	group_finder_search_tags = {},
	mission_board = {
		page = 1,
		private_match = false,
		quickplay_into_narrative = true,
	},
}

SaveData.init = function (self)
	self.save_loaded = false
	self.version = 3
	self.account_data_version = 3
	self.data = {
		account_data = {},
	}
end

SaveData.populate = function (self, save_data)
	Log.info("SaveData", "Populating save data.")

	if save_data then
		local version_match = self.version == save_data.version

		if version_match then
			local data = save_data.data

			if self.account_data_version == save_data.account_data_version then
				for account_id, account_data in pairs(data.account_data) do
					_check_apply_version_to_keybinds(account_data)

					local new_data = table.clone(SaveData.default_account_data)

					data.account_data[account_id] = table.merge_recursive(new_data, account_data)

					local character_data = data.account_data[account_id].character_data

					if character_data then
						local default_character_data = SaveData.default_character_data

						for character_id, character_id_data in pairs(character_data) do
							local new_character_data = table.clone_instance(default_character_data)

							character_data[character_id] = table.merge_recursive(new_character_data, character_id_data)
							character_id_data = character_data[character_id]

							if not character_id_data.group_finder_search_tags then
								character_id_data.group_finder_search_tags = table.clone_instance(default_character_data.group_finder_search_tags)
							end

							local profile_presets = character_id_data.profile_presets

							if profile_presets.profile_presets_version < default_character_data.profile_presets.profile_presets_version then
								Log.info("SaveData", "Profile presets for character (%s) are outdated. Current version: %s. Our default is: %s", character_id, profile_presets.profile_presets_version, default_character_data.profile_presets.profile_presets_version)

								if profile_presets.profile_presets_version == 1 then
									Log.info("SaveData", "Migrating profile presets for character (%s) from version 1 to version 2", character_id)

									for _, preset in ipairs(profile_presets) do
										local talents = preset.talents

										if talents then
											for node_name, tier in pairs(talents) do
												if type(tier) == "number" then
													talents[node_name] = {
														choice = 0,
														tier = tier,
													}
												end
											end
										end
									end
								end
							end

							profile_presets.profile_presets_version = default_character_data.profile_presets.profile_presets_version

							local found_active_profile_preset_id = false

							for i = #profile_presets, 1, -1 do
								local profile_preset = profile_presets[i]
								local id = profile_preset.id

								if not id or type(id) ~= "string" then
									Log.info("SaveData", "Invalid profile preset with index %s detected.", i)
									table.remove(profile_presets, i)
								elseif id == character_id_data.active_profile_preset_id then
									found_active_profile_preset_id = true
								end
							end

							if character_id_data.active_profile_preset_id and not found_active_profile_preset_id then
								Log.info("SaveData", "Current saved active profile preset id (%s) does not exist in profile presets", character_id_data.active_profile_preset_id)

								character_id_data.active_profile_preset_id = nil
							end
						end
					end
				end
			else
				Log.info("SaveData", "Incorrect account data version is being used: %s. The new one is: %s ", tostring(save_data.account_data_version), tostring(self.account_data_version))

				for account_id, account_data in pairs(data.account_data) do
					local new_data = table.clone(SaveData.default_account_data)
					local saved_input_settings, new_input_settings = account_data.input_settings, new_data.input_settings

					for setting, default_value in pairs(new_input_settings) do
						local saved_value = saved_input_settings[setting]

						if saved_value ~= nil then
							new_input_settings[setting] = saved_value
						end
					end

					data.account_data[account_id] = new_data
				end
			end

			self.data = data
		else
			Log.info("SaveData", "Wrong version for save file, saved: %q current: %q", save_data.version, self.version)
		end
	end

	if IS_XBS or IS_PLAYSTATION then
		if self.data.user_settings then
			UserSettings = self.data.user_settings
		else
			self.data.user_settings = UserSettings
		end
	end

	self.save_loaded = true
end

SaveData.account_data = function (self, account_id)
	local account_data = self.data.account_data[account_id]

	if account_data then
		return account_data
	else
		account_data = table.clone(SaveData.default_account_data)
		self.data.account_data[account_id] = account_data

		return account_data
	end
end

SaveData.character_data = function (self, account_id, character_id)
	local account_data = self:account_data(account_id)
	local character_data = account_data.character_data

	if character_data[character_id] then
		return character_data[character_id]
	else
		character_data[character_id] = table.clone(SaveData.default_character_data)

		return character_data[character_id]
	end
end

function _check_apply_version_to_keybinds(account_data)
	local key_bindings = account_data.key_bindings

	if key_bindings then
		local InputUtils = require("scripts/managers/input/input_utils")

		if key_bindings.__key_bindings_version == nil then
			local previous_key_bindings = key_bindings

			account_data.key_bindings = table.clone(SaveData.default_account_data.key_bindings)
			account_data.key_bindings.by_service = previous_key_bindings

			for service_name, service_overrides in pairs(account_data.key_bindings.by_service) do
				for alias, alias_table in pairs(service_overrides) do
					for index, value in pairs(alias_table) do
						local valid = false

						for device_type in pairs(InputUtils.input_device_list) do
							if string.find(value, device_type .. "_") then
								valid = true

								break
							end
						end

						if valid == false then
							alias_table[index] = nil
						end
					end

					if table.is_empty(alias_table) then
						service_overrides[alias] = nil
					end
				end
			end
		end
	end
end

return SaveData
