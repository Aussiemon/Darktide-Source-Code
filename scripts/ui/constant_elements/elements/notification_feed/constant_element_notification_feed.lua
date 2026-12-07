-- chunkname: @scripts/ui/constant_elements/elements/notification_feed/constant_element_notification_feed.lua

local AchievementUiHelper = require("scripts/managers/achievements/utility/achievement_ui_helper")
local ConstantElementNotificationFeedSettings = require("scripts/ui/constant_elements/elements/notification_feed/constant_element_notification_feed_settings")
local ContractCriteriaParser = require("scripts/utilities/contract_criteria_parser")
local Definitions = require("scripts/ui/constant_elements/elements/notification_feed/constant_element_notification_feed_definitions")
local Items = require("scripts/utilities/items")
local Text = require("scripts/utilities/ui/text")
local UiSettings = require("scripts/settings/ui/ui_settings")
local UiSoundEvents = require("scripts/settings/ui/ui_sound_events")
local UiWidget = require("scripts/managers/ui/ui_widget")
local WalletSettings = require("scripts/settings/wallet_settings")
local ITEM_TYPE_LOCALIZATION_LOOKUP = UiSettings.item_type_localization_lookup
local DEFAULT_ALPHA_VALUE = ConstantElementNotificationFeedSettings.default_alpha_value
local ENTRY_SPACING = ConstantElementNotificationFeedSettings.entry_spacing
local MAX_VISIBLE_NOTIFICATIONS = ConstantElementNotificationFeedSettings.max_visible_notifications
local SOUND_EVENT_BY_ITEM_TYPE = ConstantElementNotificationFeedSettings.sound_event_by_item_type
local TRAIT_SOUND_EVENTS_BY_RARITY = ConstantElementNotificationFeedSettings.trait_sound_events_by_rarity
local _localization_context = {}

local function _apply_package_item_icon_cb_func(widget, item)
	local icon = item.icon
	local icon_style = widget.style.icon
	local material_values = icon_style.material_values

	if item.icon_material and item.icon_material ~= "" then
		if material_values.texture_icon then
			material_values.texture_icon = nil
		end

		widget.content.old_icon = widget.content.icon
		widget.content.icon = item.icon_material
	else
		material_values.icon_size = {
			icon_style.size[1],
			icon_style.size[2],
		}
		material_values.texture_icon = icon
	end

	material_values.use_placeholder_texture = 0
	material_values.use_render_target = 0
	widget.content.use_placeholder_texture = material_values.use_placeholder_texture
end

local function _remove_package_item_icon_cb_func(widget, ui_renderer)
	UiWidget.set_visible(widget, ui_renderer, false)

	if widget.content.old_icon then
		widget.content.icon = widget.content.old_icon
		widget.content.old_icon = nil
	end

	local material_values = widget.style.icon.material_values

	widget.style.icon.material_values.texture_icon = nil
	material_values.use_placeholder_texture = 1
	material_values.use_render_target = 0
end

local function _apply_live_item_icon_cb_func(widget, grid_index, rows, columns, render_target)
	local material_values = widget.style.icon.material_values

	material_values.use_placeholder_texture = 0
	material_values.use_render_target = 1
	material_values.rows = rows
	material_values.columns = columns
	material_values.grid_index = grid_index - 1
	material_values.render_target = render_target
end

local function _remove_live_item_icon_cb_func(widget, ui_renderer)
	UiWidget.set_visible(widget, ui_renderer, false)

	local material_values = widget.style.icon.material_values

	material_values.use_placeholder_texture = 1
	material_values.texture_icon = nil
	material_values.use_render_target = 0
end

local function _apply_player_portrait_icon_cb_func(widget, grid_index, rows, columns, render_target)
	local material_values = widget.style.icon.material_values

	material_values.use_placeholder_texture = 0
	material_values.rows = rows
	material_values.columns = columns
	material_values.grid_index = grid_index - 1
	material_values.texture_icon = render_target
	widget.dirty = true
end

local function _remove_player_portrait_icon_cb_func(widget, ui_renderer)
	UiWidget.set_visible(widget, ui_renderer, false)

	local material_values = widget.style.icon.material_values

	material_values.use_placeholder_texture = 1
	material_values.texture_icon = nil
	widget.dirty = true
end

local function _add_player_frame_cb_func(widget, item)
	local icon

	if item.icon then
		icon = item.icon
	else
		icon = "content/ui/textures/nameplates/portrait_frames/default"
	end

	local material_values = widget.style.icon.material_values

	material_values.portrait_frame_texture = icon
	widget.dirty = true
end

local function _remove_player_frame_cb_func(widget, ui_renderer)
	UiWidget.set_visible(widget, ui_renderer, false)

	local material_values = widget.style.icon.material_values

	material_values.portrait_frame_texture = nil
	widget.dirty = true
end

local function _remove_raw_icon_cb_func(widget, ui_renderer)
	UiWidget.set_visible(widget, ui_renderer, false)

	local material_values = widget.style.icon.material_values

	material_values.use_placeholder_texture = 1
	material_values.texture_icon = nil
end

local ConstantElementNotificationFeed = class("ConstantElementNotificationFeed", "ConstantElementBase")
local MESSAGE_TYPES = table.enum("default", "alert", "mission", "item_granted", "currency", "achievement", "contract", "custom", "voting", "matchmaking", "penance_item_can_be_claimed", "player_assist", "collectible", "helped_collect_collectible", "destructible", "minion_loot_steal", "minion_loot_drop", "player_loot_drop", "mutator", "havoc_status", "player_assist_assisting_and_assisted")

ConstantElementNotificationFeed.init = function (self, parent, draw_layer, start_scale)
	ConstantElementNotificationFeed.super.init(self, parent, draw_layer, start_scale, Definitions)

	self._notifications = {}
	self._queue_notifications = {}
	self._notification_message_delay_queue = {}
	self._num_notifications = 0
	self._notification_id_counter = 0
	self._notification_templates = {
		default = {
			animation_enter = "popup_enter",
			animation_exit = "popup_leave",
			priority_order = 2,
			total_time = 5,
			widget_definition = Definitions.notification_message,
		},
		alert = {
			animation_enter = "popup_enter",
			animation_exit = "popup_leave",
			priority_order = 1,
			total_time = 5,
			widget_definition = Definitions.notification_message,
		},
		mission = {
			animation_enter = "popup_enter",
			animation_exit = "popup_leave",
			priority_order = 1,
			widget_definition = Definitions.notification_message,
		},
		item_granted = {
			animation_enter = "popup_enter",
			animation_exit = "popup_leave",
			priority_order = 1,
			total_time = 5,
			widget_definition = Definitions.notification_message,
		},
		currency = {
			animation_enter = "popup_enter",
			animation_exit = "popup_leave",
			priority_order = 1,
			total_time = 5,
			widget_definition = Definitions.notification_message,
		},
		player_assist = {
			animation_enter = "popup_enter",
			animation_exit = "popup_leave",
			priority_order = 1,
			total_time = 5,
			widget_definition = Definitions.notification_message,
		},
		contract = {
			animation_enter = "popup_enter",
			animation_exit = "popup_leave",
			priority_order = 1,
			total_time = 5,
			widget_definition = Definitions.notification_message,
		},
		achievement = {
			animation_enter = "popup_enter",
			animation_exit = "popup_leave",
			priority_order = 1,
			total_time = 5,
			widget_definition = Definitions.notification_message,
		},
		custom = {
			animation_enter = "popup_enter",
			animation_exit = "popup_leave",
			priority_order = 1,
			total_time = 5,
			widget_definition = Definitions.notification_message,
		},
		matchmaking = {
			animation_enter = "popup_enter",
			animation_exit = "popup_leave",
			priority_order = 1,
			widget_definition = Definitions.notification_message,
		},
		voting = {
			animation_enter = "popup_enter",
			animation_exit = "popup_leave",
			priority_order = 1,
			widget_definition = Definitions.notification_message,
		},
		collectible = {
			animation_enter = "popup_enter",
			animation_exit = "popup_leave",
			priority_order = 1,
			total_time = 8,
			widget_definition = Definitions.notification_message,
		},
		helped_collect_collectible = {
			animation_enter = "popup_enter",
			animation_exit = "popup_leave",
			priority_order = 1,
			total_time = 8,
			widget_definition = Definitions.notification_message,
		},
		destructible = {
			animation_enter = "popup_enter",
			animation_exit = "popup_leave",
			priority_order = 2,
			total_time = 4,
			widget_definition = Definitions.notification_message,
		},
		minion_loot_steal = {
			animation_enter = "popup_enter",
			animation_exit = "popup_leave",
			priority_order = 2,
			total_time = 4,
			widget_definition = Definitions.notification_message,
		},
		minion_loot_drop = {
			animation_enter = "popup_enter",
			animation_exit = "popup_leave",
			priority_order = 2,
			total_time = 4,
			widget_definition = Definitions.notification_message,
		},
		player_loot_drop = {
			animation_enter = "popup_enter",
			animation_exit = "popup_leave",
			priority_order = 2,
			total_time = 4,
			widget_definition = Definitions.notification_message,
		},
		penance_item_can_be_claimed = {
			animation_enter = "popup_enter",
			animation_exit = "popup_leave",
			priority_order = 1,
			total_time = 5,
			widget_definition = Definitions.notification_message,
		},
		mutator = {
			animation_enter = "popup_enter",
			animation_exit = "popup_leave",
			priority_order = 1,
			total_time = 3,
			widget_definition = Definitions.notification_message,
		},
		havoc_status = {
			animation_enter = "popup_enter",
			animation_exit = "popup_leave",
			priority_order = 1,
			widget_definition = Definitions.notification_message,
		},
		player_assist_assisting_and_assisted = {
			animation_enter = "popup_enter",
			animation_exit = "popup_leave",
			priority_order = 1,
			total_time = 5,
			widget_definition = Definitions.notification_message,
		},
	}
	self._assist_notifications_enabled = true
	self._crafting_pickup_notifications_enabled = true

	local event_manager = Managers.event
	local events = ConstantElementNotificationFeedSettings.events

	for i = 1, #events do
		local event = events[i]

		event_manager:register(self, event[1], event[2])
	end

	event_manager:register(self, "event_player_authenticated", "_event_player_authenticated")
end

ConstantElementNotificationFeed._event_player_authenticated = function (self)
	local save_manager = Managers.save
	local assist_notifications_enabled = true
	local crafting_pickup_notifications_enabled = true

	if save_manager then
		local account_data = save_manager:account_data()

		assist_notifications_enabled = account_data.interface_settings.assist_notification_type == "notification"
		crafting_pickup_notifications_enabled = account_data.interface_settings.crafting_pickup_notification_type == "notification"
	end

	self._assist_notifications_enabled = assist_notifications_enabled
	self._crafting_pickup_notifications_enabled = crafting_pickup_notifications_enabled
end

ConstantElementNotificationFeed._on_raw_icon_loaded = function (self, notification, icon)
	local widget = notification.widget
	local material_values = widget.style.icon.material_values

	material_values.use_placeholder_texture = 0
end

ConstantElementNotificationFeed._on_item_icon_loaded = function (self, notification, item, grid_index, rows, columns, render_target)
	local widget = notification.widget
	local item_type = item.item_type

	if item_type == "PORTRAIT_FRAME" or item_type == "CHARACTER_INSIGNIA" or item_type == "EMOTE" then
		_apply_package_item_icon_cb_func(widget, item)
	elseif item_type ~= "CHARACTER_TITLE" then
		_apply_live_item_icon_cb_func(widget, grid_index, rows, columns, render_target)
	end
end

ConstantElementNotificationFeed._on_player_portrait_loaded = function (self, notification, player, grid_index, rows, columns, render_target)
	local widget = notification.widget

	_apply_player_portrait_icon_cb_func(widget, grid_index, rows, columns, render_target)
end

ConstantElementNotificationFeed._on_player_frame_loaded = function (self, notification, item)
	local widget = notification.widget

	_add_player_frame_cb_func(widget, item)
end

ConstantElementNotificationFeed.event_update_assist_notification_type = function (self, value)
	self._assist_notifications_enabled = value == "notification"
end

ConstantElementNotificationFeed.event_update_crafting_pickup_notification_type = function (self, value)
	self._crafting_pickup_notifications_enabled = value == "notification"
end

ConstantElementNotificationFeed.event_add_notification_message = function (self, message_type, data, add_callback, sound_event, done_callback, delay, start_callback)
	local notification_id = self:_get_new_id()

	if add_callback then
		add_callback(notification_id)
	end

	if delay then
		self._notification_message_delay_queue[#self._notification_message_delay_queue + 1] = {
			message_type = message_type,
			data = data,
			start_callback = start_callback,
			sound_event = sound_event,
			done_callback = done_callback,
			delay = delay,
			id = notification_id,
		}
	else
		self:_add_notification_message(message_type, data, notification_id, start_callback, sound_event, done_callback)
	end
end

ConstantElementNotificationFeed.event_update_notification_progress = function (self, notification_id, progress)
	local notification = self:_notification_by_id(notification_id)

	if notification then
		notification.data.progress = progress

		local widget = notification.widget

		widget.content.progress = progress

		if progress then
			widget.style.progress.size[1] = widget.style.progress.full_width * math.clamp(progress, 0, 1)
		end
	end
end

ConstantElementNotificationFeed.event_update_notification_message = function (self, notification_id, texts)
	local notification = self:_notification_by_id(notification_id)

	if notification then
		self:_set_texts(notification, texts)

		return
	end

	local queue = self._queue_notifications

	for i = #queue, 1, -1 do
		if queue[i].id == notification_id then
			for ii = 1, #texts do
				local text = texts[ii]

				queue[i].data.texts[ii] = text
			end

			return
		end
	end
end

ConstantElementNotificationFeed._set_texts = function (self, notification, texts)
	local widget = notification.widget

	for i = 1, #texts do
		local text = texts[i]

		widget.content[string.format("text_%d", i)] = text
	end
end

ConstantElementNotificationFeed.event_remove_notification = function (self, notification_id)
	local notification = self:_notification_by_id(notification_id)

	if notification then
		notification.time, notification.total_time = 0, 0

		return
	end

	local queue = self._queue_notifications

	for i = #queue, 1, -1 do
		if queue[i].id == notification_id then
			table.remove(queue, i)
			self:_update_notification_queue_counter()

			return
		end
	end
end

ConstantElementNotificationFeed.event_clear_notifications = function (self)
	table.clear(self._queue_notifications)

	for _, notification in pairs(self._notifications) do
		notification.time, notification.total_time = 0, 0
	end

	self:_update_notification_queue_counter()
end

ConstantElementNotificationFeed._get_new_id = function (self)
	self._notification_id_counter = self._notification_id_counter + 1

	return self._notification_id_counter
end

ConstantElementNotificationFeed.clear = function (self, ui_renderer)
	local notifications = self._notifications

	while #notifications > 0 do
		local notification = notifications[1]

		self:_remove_notification(notification, ui_renderer)
	end
end

ConstantElementNotificationFeed.destroy = function (self)
	ConstantElementNotificationFeed.super.destroy(self)

	local event_manager = Managers.event
	local events = ConstantElementNotificationFeedSettings.events

	for i = 1, #events do
		local event = events[i]

		event_manager:unregister(self, event[1])
	end

	event_manager:unregister(self, "event_player_authenticated")
end

ConstantElementNotificationFeed._generate_notification_data = function (self, message_type, data)
	local notification_data
	local difficulty_manager = Managers.state.difficulty
	local challenge = difficulty_manager and difficulty_manager:get_challenge()

	if message_type == MESSAGE_TYPES.default then
		notification_data = {
			texts = {
				{
					display_name = data,
				},
			},
		}
	elseif message_type == MESSAGE_TYPES.mission then
		notification_data = {
			texts = {
				{
					display_name = data,
				},
			},
		}
	elseif message_type == MESSAGE_TYPES.alert then
		local var_1_0 = {
			enter_sound_event = nil,
			icon = nil,
			icon_color = nil,
			texts = {
				{
					display_name = data.text,
					color = {
						255,
						255,
						101,
						101,
					},
				},
			},
			color = {
				255 * DEFAULT_ALPHA_VALUE,
				85,
				26,
				26,
			},
			line_color = {
				255,
				255,
				101,
				101,
			},
		}

		if data.type == "server" then
			-- Nothing
		end

		var_1_0.icon_color = {
			255,
			255,
			208,
			208,
		}
		var_1_0.enter_sound_event = UiSoundEvents.notification_warning
		notification_data = var_1_0
	elseif message_type == MESSAGE_TYPES.item_granted and not data.ignore_in_notifications then
		local item, reason = data

		if data.reason then
			reason = data.reason
			item = data.item
		end

		local visual_item = item
		local has_rarity = not not visual_item.rarity and visual_item.rarity >= 0
		local item_type = visual_item.item_type
		local texts, rarity_color, background_rarity_color
		local enter_sound_event = UiSoundEvents.notification_item_received_rarity_1
		local icon_material_values

		if has_rarity then
			local sound_event_name = string.format("notification_item_received_rarity_%d", visual_item.rarity)

			enter_sound_event = UiSoundEvents[sound_event_name] or enter_sound_event
			rarity_color, background_rarity_color = Items.rarity_color(visual_item)
			rarity_color = table.clone(rarity_color)

			local rarity_display_name = Items.rarity_display_name(visual_item)
			local item_type_display_name = ITEM_TYPE_LOCALIZATION_LOOKUP[item_type]

			if not item_type_display_name then
				Log.exception("ConstantElementNotificationFeed", "Item type %q is not defined in UiSettings.item_type_localization_lookup!", item_type)
			end

			texts = {
				{
					display_name = (item_type == "WEAPON_MELEE" or item_type == "WEAPON_RANGED") and string.format("%s • %s", Items.weapon_card_display_name(visual_item), Items.weapon_card_sub_display_name(visual_item)) or Items.display_name(visual_item),
				},
				{
					display_name = string.format("{#color(%d, %d, %d)}%s{#reset()} • %s", rarity_color[2], rarity_color[3], rarity_color[4], rarity_display_name, item_type_display_name and Localize(item_type_display_name) or "N/A"),
				},
				{
					display_name = Localize("loc_notification_desc_added_to_inventory"),
				},
			}
		else
			enter_sound_event = SOUND_EVENT_BY_ITEM_TYPE[item_type] or enter_sound_event

			local item_type_display_name = ITEM_TYPE_LOCALIZATION_LOOKUP[item_type]

			if not item_type_display_name then
				Log.exception("ConstantElementNotificationFeed", "Item type %q is not defined in UiSettings.item_type_localization_lookup!", item_type)
			end

			texts = {
				{
					display_name = Items.display_name(visual_item),
				},
				{
					display_name = item_type_display_name and Localize(item_type_display_name) or "N/A",
					color = Color.white(255, true),
				},
				{
					display_name = Localize("loc_notification_desc_added_to_inventory"),
				},
			}
		end

		local icon, icon_size

		if item_type == "END_OF_ROUND" or item_type == "EMOTE" then
			icon = "content/ui/materials/icons/items/containers/item_container_square"
			icon_size = "large"
		elseif item_type == "PORTRAIT_FRAME" then
			icon = "content/ui/materials/icons/items/containers/item_container_square"
			icon_size = "portrait_frame"
		elseif item_type == "CHARACTER_INSIGNIA" then
			icon = "content/ui/materials/icons/items/containers/item_container_square"
			icon_size = "insignia"
		elseif item_type == "WEAPON_MELEE" or item_type == "WEAPON_RANGED" then
			icon = "content/ui/materials/icons/items/containers/item_container_landscape"
			icon_size = "large_weapon"
		elseif item_type == "WEAPON_TRINKET" then
			icon = "content/ui/materials/icons/items/containers/item_container_square"
			icon_size = "large_item"
		elseif item_type == "WEAPON_SKIN" then
			icon = "content/ui/materials/icons/items/containers/item_container_landscape"
			icon_size = "weapon_skin"
		elseif item_type == "GADGET" then
			icon = "content/ui/materials/icons/items/containers/item_container_landscape"
			icon_size = "large_gadget"
		elseif item_type == "TRAIT" then
			icon = "content/ui/materials/icons/traits/traits_container"
			icon_size = "medium"

			local rarity = visual_item.rarity
			local texture_icon, texture_frame = Items.trait_textures(visual_item, rarity)

			icon_material_values = {
				icon = texture_icon,
				frame = texture_frame,
			}
			enter_sound_event = TRAIT_SOUND_EVENTS_BY_RARITY[rarity]
		elseif item_type == "CHARACTER_TITLE" then
			icon = nil
			icon_size = nil

			local item_type_display_name = ITEM_TYPE_LOCALIZATION_LOOKUP[item_type]

			if not item_type_display_name then
				Log.exception("ConstantElementNotificationFeed", "Item type %q is not defined in UiSettings.item_type_localization_lookup!", item_type)
			end

			texts = {
				{
					display_name = string.format("'%s'", Items.display_name(visual_item)),
				},
				{
					display_name = item_type_display_name and Localize(item_type_display_name) or "N/A",
				},
				{
					display_name = Localize("loc_notification_desc_added_to_inventory"),
				},
			}
		else
			icon = "content/ui/materials/icons/items/containers/item_container_landscape"
			icon_size = "large_cosmetic"
		end

		if background_rarity_color then
			background_rarity_color = table.clone(background_rarity_color)
			background_rarity_color[1] = background_rarity_color[1] * DEFAULT_ALPHA_VALUE
		end

		if reason and texts[3] then
			texts[3].display_name = reason
		end

		notification_data = {
			glow_opacity = 0.35,
			scale_icon = true,
			show_shine = true,
			texts = texts,
			icon = icon,
			item = visual_item,
			icon_size = icon_size,
			icon_material_values = icon_material_values,
			color = background_rarity_color,
			line_color = rarity_color,
			enter_sound_event = enter_sound_event,
		}
	elseif message_type == MESSAGE_TYPES.currency and self:_can_show_currency_of_type(data.currency) then
		local currency_type = data.currency
		local amount = data.amount
		local amount_size = data.amount_size
		local player_name = data.player_name
		local reason = data.reason
		local optional_localization_key = data.optional_localization_key
		local wallet_settings = WalletSettings[currency_type]
		local ignore_wallet_display_name = false

		if amount_size and type(amount_size) == "string" and wallet_settings then
			local pickup_localization_by_size = wallet_settings.pickup_localization_by_size
			local localization_key = pickup_localization_by_size[amount_size]

			amount_size = Localize(localization_key)
			ignore_wallet_display_name = true
		end

		if wallet_settings then
			local icon_texture_large = wallet_settings and wallet_settings.icon_texture_big
			local selected_color = Color.terminal_corner_selected(255, true)

			amount = string.format("{#color(%d,%d,%d)}%s %s{#reset()}", selected_color[2], selected_color[3], selected_color[4], amount_size or Text.format_currency(amount), not ignore_wallet_display_name and Localize(wallet_settings.display_name) or "")

			local text = Localize(optional_localization_key or "loc_notification_feed_currency_acquired", true, {
				amount = amount,
				player_name = player_name,
			})
			local enter_sound_event = wallet_settings.notification_sound_event
			local texts = {}

			texts[#texts + 1] = reason and {
				display_name = reason,
			}
			texts[#texts + 1] = {
				display_name = text,
			}
			notification_data = {
				icon_size = "currency",
				texts = texts,
				icon = icon_texture_large,
				color = Color.terminal_grid_background(100, true),
				enter_sound_event = enter_sound_event,
			}
		end
	elseif message_type == MESSAGE_TYPES.collectible and challenge then
		local player_name = data.player_name
		local player = data.player
		local num_plasteel = challenge * 2 * 10

		notification_data = {
			icon = "content/ui/materials/base/ui_portrait_frame_base",
			icon_size = "large",
			use_player_portrait = true,
			texts = {
				{
					display_name = Localize("loc_notification_collectible_picked_up", true, {
						player_name = player_name,
					}),
					color = {
						255,
						224,
						224,
						224,
					},
				},
				{
					display_name = string.format("+%d %s", num_plasteel, Localize("loc_currency_name_plasteel")),
					color = {
						255,
						224,
						224,
						224,
					},
				},
			},
			player = player,
			line_color = {
				255,
				255,
				179,
				37,
			},
			color = {
				255 * DEFAULT_ALPHA_VALUE,
				255,
				215,
				0,
			},
			enter_sound_event = UiSoundEvents.notification_collectible_pickup,
		}
	elseif message_type == MESSAGE_TYPES.helped_collect_collectible and challenge then
		local helped_string = data.helped_string
		local player = data.player
		local num_plasteel = challenge * 2 * 10

		notification_data = {
			icon = "content/ui/materials/base/ui_portrait_frame_base",
			icon_size = "large",
			use_player_portrait = true,
			texts = {
				{
					display_name = Localize("loc_notification_helped_collectible_picked_up", true, {
						player_names = helped_string,
					}),
					color = {
						255,
						224,
						224,
						224,
					},
				},
				{
					display_name = string.format("+%d %s", num_plasteel, Localize("loc_currency_name_plasteel")),
					color = {
						255,
						224,
						224,
						224,
					},
				},
			},
			player = player,
			line_color = {
				255,
				255,
				179,
				37,
			},
			color = {
				255 * DEFAULT_ALPHA_VALUE,
				255,
				215,
				0,
			},
			enter_sound_event = UiSoundEvents.notification_collectible_pickup_helped,
		}
	elseif message_type == MESSAGE_TYPES.minion_loot_drop then
		local currency_type = "expedition_loot"
		local wallet_settings = WalletSettings[currency_type]

		if wallet_settings then
			local icon_texture_large = wallet_settings and wallet_settings.icon_texture_big
			local amount = data.amount
			local amount_color = Color.terminal_corner_selected(255, true)
			local amount_text = Text.apply_color_to_text(amount, amount_color)
			local breed_color = Color.ui_hud_red_light(255, true)
			local breed_name = data.breed_display_name
			local breed_name_localized = Text.apply_color_to_text(Localize(breed_name), breed_color)
			local header_text = Localize("loc_notification_minion_loot_drop", true, {
				breed_name = breed_name_localized,
				amount = amount_text,
			})

			notification_data = {
				icon_size = "currency",
				texts = {
					{
						display_name = header_text,
						color = {
							255,
							224,
							224,
							224,
						},
					},
				},
				icon = icon_texture_large,
				line_color = Color.terminal_text_body(255, true),
				color = Color.terminal_grid_background(100, true),
				enter_sound_event = UiSoundEvents.notification_collectible_pickup_helped,
			}
		end
	elseif message_type == MESSAGE_TYPES.minion_loot_steal then
		local player = data.player
		local player_name = player and player:name()
		local player_slot = player and player.slot and player:slot()
		local player_slot_colors = UiSettings.player_slot_colors
		local player_slot_color = player_slot and player_slot_colors[player_slot]

		if player_name and player_slot_color then
			player_name = Text.apply_color_to_text(player_name, player_slot_color)
		end

		local amount = data.amount
		local amount_color = Color.terminal_corner_selected(255, true)
		local amount_text = Text.apply_color_to_text(amount, amount_color)
		local breed_color = Color.ui_hud_red_light(255, true)
		local breed_name = data.breed_display_name
		local breed_name_localized = Text.apply_color_to_text(Localize(breed_name), breed_color)
		local header_text = Localize("loc_notification_player_loot_stolen", true, {
			player_name = player_name,
			breed_name = breed_name_localized,
			amount = amount_text,
		})
		local line_color = Color.ui_hud_red_light(255, true)
		local background_color = Color.ui_hud_red_medium(255 * DEFAULT_ALPHA_VALUE, true)

		notification_data = {
			icon = "content/ui/materials/icons/notifications/tech_dropped",
			icon_size = "currency",
			texts = {
				{
					display_name = header_text,
					color = {
						255,
						224,
						224,
						224,
					},
				},
			},
			player = player,
			line_color = line_color,
			color = background_color,
			enter_sound_event = UiSoundEvents.notification_collectible_pickup_helped,
		}
	elseif message_type == MESSAGE_TYPES.player_loot_drop then
		local player = data.player
		local player_name = data.player_name

		if not player.__deleted then
			local player_slot = player and player.slot and player:slot()
			local player_slot_colors = UiSettings.player_slot_colors
			local player_slot_color = player_slot and player_slot_colors[player_slot]

			if player_name and player_slot_color then
				player_name = Text.apply_color_to_text(player_name, player_slot_color)
			end
		end

		local amount = data.amount
		local amount_color = Color.terminal_corner_selected(255, true)
		local amount_text = Text.apply_color_to_text(amount, amount_color)
		local header_text = Localize("loc_expedition_drop_loot", true, {
			player_name = player_name,
			amount = amount_text,
		})
		local line_color = Color.ui_hud_red_light(255, true)
		local background_color = Color.ui_hud_red_medium(255 * DEFAULT_ALPHA_VALUE, true)

		notification_data = {
			icon = "content/ui/materials/icons/notifications/tech_dropped",
			icon_size = "currency",
			texts = {
				{
					display_name = header_text,
					color = {
						255,
						224,
						224,
						224,
					},
				},
			},
			player = player,
			line_color = line_color,
			color = background_color,
			enter_sound_event = UiSoundEvents.notification_collectible_pickup_helped,
		}
	elseif message_type == MESSAGE_TYPES.destructible and challenge then
		local player_name = data.player_name
		local player = data.player
		local num_collected = data.num_collected
		local num_total = data.num_total
		local header_text = Localize("loc_notification_destructible_destroyed", true, {
			player_name = player_name,
		})
		local num_plasteel = challenge * 10

		notification_data = {
			icon = "content/ui/materials/base/ui_portrait_frame_base",
			icon_size = "large",
			use_player_portrait = true,
			texts = {
				{
					display_name = header_text,
					color = {
						255,
						248,
						240,
						222,
					},
				},
				{
					display_name = string.format("%d/%d \n+%d %s", num_collected, num_total, num_plasteel, Localize("loc_currency_name_plasteel")),
					color = {
						255,
						200,
						182,
						149,
					},
				},
			},
			player = player,
			line_color = {
				255,
				200,
				182,
				149,
			},
			color = {
				255 * DEFAULT_ALPHA_VALUE,
				82,
				73,
				45,
			},
			enter_sound_event = UiSoundEvents.notification_destroyed_destructible,
		}
	elseif message_type == MESSAGE_TYPES.player_assist and self:_can_show_assist_notification() then
		local assist_type = data.assist_type
		local player = data.player
		local player_name = player and player:name()
		local player_slot = player and player.slot and player:slot()
		local player_slot_colors = UiSettings.player_slot_colors
		local player_slot_color = player_slot and player_slot_colors[player_slot]

		if player_name and player_slot_color then
			player_name = Text.apply_color_to_text(player_name, player_slot_color)
		end

		local localization_context = _localization_context

		table.clear(localization_context)

		localization_context.player_name = player_name

		local text = Localize(UiSettings.assist_type_localization_lookup[assist_type], true, localization_context)
		local enter_sound_event_alias = UiSettings.assist_type_enter_sound_lookup[assist_type]
		local enter_sound_event = enter_sound_event_alias and UiSoundEvents[enter_sound_event_alias]

		notification_data = {
			icon = "content/ui/materials/base/ui_portrait_frame_base",
			icon_size = "large",
			use_player_portrait = true,
			texts = {
				{
					display_name = text,
				},
			},
			color = Color.citadel_elysian_green(100, true),
			player = player,
			enter_sound_event = enter_sound_event,
		}
	elseif message_type == MESSAGE_TYPES.player_assist_assisting_and_assisted and self:_can_show_assist_notification() then
		local assist_type = data.assist_type
		local player = data.player
		local player_name = player and player:name()
		local other_player = data.other_player
		local other_player_name = other_player and other_player:name()
		local player_slot = player and player.slot and player:slot()
		local player_slot_colors = UiSettings.player_slot_colors
		local player_slot_color = player_slot and player_slot_colors[player_slot]

		if player_name and player_slot_color then
			player_name = Text.apply_color_to_text(player_name, player_slot_color)
		end

		local other_player_slot = other_player and other_player.slot and other_player:slot()
		local other_player_slot_color = other_player_slot and player_slot_colors[other_player_slot]

		if other_player_name and other_player_slot_color then
			other_player_name = Text.apply_color_to_text(other_player_name, other_player_slot_color)
		end

		local context = Localize(UiSettings.player_assist_assisting_and_assisted_localization_lookup[assist_type].name)
		local localization_context = _localization_context

		table.clear(localization_context)

		localization_context.player_name = player_name
		localization_context.target_name = other_player_name
		localization_context.context = context

		local text = Localize(UiSettings.player_assist_assisting_and_assisted_localization_lookup[assist_type].format, true, localization_context)
		local enter_sound_event_alias = UiSettings.player_assist_assisting_and_assisted_localization_lookup[assist_type].enter_sound
		local enter_sound_event = enter_sound_event_alias and UiSoundEvents[enter_sound_event_alias]

		notification_data = {
			icon = "content/ui/materials/base/ui_portrait_frame_base",
			icon_size = "large",
			use_player_portrait = true,
			texts = {
				{
					display_name = text,
				},
			},
			color = Color.citadel_elysian_green(100, true),
			player = other_player,
			enter_sound_event = enter_sound_event,
		}
	elseif message_type == MESSAGE_TYPES.achievement then
		local achievement_title = AchievementUiHelper.localized_title(data)

		notification_data = {
			icon = "content/ui/materials/icons/achievements/achievement_icon_container_v2",
			icon_size = "medium",
			texts = {
				{
					display_name = string.format("\"%s\"", achievement_title),
					color = {
						255,
						248,
						240,
						222,
					},
				},
				{
					display_name = Localize("loc_notification_desc_achievement_completed"),
					color = {
						255,
						200,
						182,
						149,
					},
				},
			},
			icon_material_values = {
				icon = data.icon,
			},
			line_color = {
				255,
				200,
				182,
				149,
			},
			color = {
				255 * DEFAULT_ALPHA_VALUE,
				82,
				73,
				45,
			},
			enter_sound_event = UiSoundEvents.notification_achievement,
		}
	elseif message_type == MESSAGE_TYPES.contract then
		local criteria = data.criteria
		local title, _, _ = ContractCriteriaParser.localize_criteria(criteria)
		local type = criteria.taskType

		notification_data = {
			icon = "content/ui/materials/icons/contracts/contract_task",
			icon_size = "medium",
			texts = {
				{
					display_name = title,
					color = Color.terminal_corner_selected(255, true),
				},
				{
					display_name = Localize("loc_notification_desc_contract_task_completed"),
				},
			},
			icon_material_values = {
				checkbox = 1,
				contract_type = type and UiSettings.contracts_icons_by_type[type] or UiSettings.contracts_icons_by_type.default,
			},
			icon_color = Color.terminal_text_header(255, true),
		}
	elseif message_type == MESSAGE_TYPES.custom then
		notification_data = {
			texts = {
				{
					display_name = data.line_1,
					color = data.line_1_color,
				},
				{
					display_name = data.line_2,
					color = data.line_2_color,
				},
				{
					display_name = data.line_3,
					color = data.line_3_color,
				},
			},
			icon = data.icon,
			icon_size = data.icon_size,
			color = data.color,
			line_color = data.line_color,
			icon_color = data.icon_color,
			glow_opacity = data.glow_opacity or 0,
			show_shine = data.show_shine or false,
			scale_icon = data.scale_icon or false,
		}
	elseif message_type == MESSAGE_TYPES.matchmaking then
		notification_data = {
			texts = {
				{
					display_name = data.texts[1],
					color = {
						255,
						200,
						200,
						200,
					},
				},
				{
					font_size = 18,
					display_name = data.texts[2],
					color = {
						255,
						140,
						140,
						140,
					},
				},
				{
					display_name = data.texts[3],
					color = {
						255,
						200,
						182,
						149,
					},
				},
			},
		}
	elseif message_type == MESSAGE_TYPES.voting then
		notification_data = {
			texts = {
				{
					font_size = 22,
					display_name = data.texts[1],
					color = {
						255,
						232,
						238,
						219,
					},
				},
				{
					font_size = 20,
					display_name = data.texts[2],
					color = Color.text_default(255, true),
				},
				{
					font_size = 20,
					display_name = data.texts[3],
					color = Color.text_default(255, true),
				},
			},
		}
	elseif message_type == MESSAGE_TYPES.penance_item_can_be_claimed and not data.ignore_in_notifications then
		local item = data
		local visual_item = item
		local has_rarity = not not visual_item.rarity and visual_item.rarity >= 0
		local item_type = visual_item.item_type
		local texts, rarity_color, background_rarity_color
		local enter_sound_event = UiSoundEvents.notification_item_received_rarity_1
		local icon_material_values

		if has_rarity then
			local sound_event_name = string.format("notification_item_received_rarity_%d", visual_item.rarity)

			enter_sound_event = UiSoundEvents[sound_event_name] or enter_sound_event
			rarity_color, background_rarity_color = Items.rarity_color(visual_item)
			rarity_color = table.clone(rarity_color)

			local rarity_display_name = Items.rarity_display_name(data)
			local item_type_display_name = ITEM_TYPE_LOCALIZATION_LOOKUP[item_type]

			if not item_type_display_name then
				Log.exception("ConstantElementNotificationFeed", "Item type %q is not defined in UiSettings.item_type_localization_lookup!", item_type)
			end

			texts = {
				{
					display_name = (item_type == "WEAPON_MELEE" or item_type == "WEAPON_RANGED") and string.format("%s • %s", Items.weapon_card_display_name(visual_item), Items.weapon_card_sub_display_name(visual_item)) or Items.display_name(visual_item),
				},
				{
					display_name = string.format("{#color(%d, %d, %d)}%s{#reset()} • %s", rarity_color[2], rarity_color[3], rarity_color[4], rarity_display_name, item_type_display_name and Localize(item_type_display_name) or "N/A"),
				},
				{
					display_name = Localize("loc_notification_desc_added_to_inventory"),
				},
			}
		else
			enter_sound_event = SOUND_EVENT_BY_ITEM_TYPE[item_type] or enter_sound_event

			local item_type_display_name = ITEM_TYPE_LOCALIZATION_LOOKUP[item_type]

			if not item_type_display_name then
				Log.exception("ConstantElementNotificationFeed", "Item type %q is not defined in UiSettings.item_type_localization_lookup!", item_type)
			end

			texts = {
				{
					display_name = Items.display_name(visual_item),
				},
				{
					display_name = item_type_display_name and Localize(item_type_display_name) or "N/A",
					color = Color.white(255, true),
				},
				{
					display_name = Localize("loc_notification_desc_penance_item_can_be_claimed"),
				},
			}
		end

		local icon, icon_size

		if item_type == "END_OF_ROUND" or item_type == "EMOTE" then
			icon = "content/ui/materials/icons/items/containers/item_container_square"
			icon_size = "large"
		elseif item_type == "PORTRAIT_FRAME" then
			icon = "content/ui/materials/icons/items/containers/item_container_square"
			icon_size = "portrait_frame"
		elseif item_type == "CHARACTER_INSIGNIA" then
			icon = "content/ui/materials/icons/items/containers/item_container_square"
			icon_size = "insignia"
		elseif item_type == "WEAPON_MELEE" or item_type == "WEAPON_RANGED" then
			icon = "content/ui/materials/icons/items/containers/item_container_landscape"
			icon_size = "large_weapon"
		elseif item_type == "WEAPON_TRINKET" then
			icon = "content/ui/materials/icons/items/containers/item_container_square"
			icon_size = "large_item"
		elseif item_type == "WEAPON_SKIN" then
			icon = "content/ui/materials/icons/items/containers/item_container_landscape"
			icon_size = "weapon_skin"
		elseif item_type == "GADGET" then
			icon = "content/ui/materials/icons/items/containers/item_container_landscape"
			icon_size = "large_gadget"
		elseif item_type == "TRAIT" then
			icon = "content/ui/materials/icons/traits/traits_container"
			icon_size = "medium"

			local rarity = visual_item.rarity
			local texture_icon, texture_frame = Items.trait_textures(visual_item, rarity)

			icon_material_values = {
				icon = texture_icon,
				frame = texture_frame,
			}
			enter_sound_event = TRAIT_SOUND_EVENTS_BY_RARITY[rarity]
		elseif item_type == "CHARACTER_TITLE" then
			icon = nil
			icon_size = nil

			local item_type_display_name = ITEM_TYPE_LOCALIZATION_LOOKUP[item_type]

			if not item_type_display_name then
				Log.exception("ConstantElementNotificationFeed", "Item type %q is not defined in UiSettings.item_type_localization_lookup!", item_type)
			end

			texts = {
				{
					display_name = string.format("'%s'", Items.display_name(visual_item)),
				},
				{
					display_name = item_type_display_name and Localize(item_type_display_name) or "N/A",
				},
				{
					display_name = Localize("loc_notification_desc_added_to_inventory"),
				},
			}
		else
			icon = "content/ui/materials/icons/items/containers/item_container_landscape"
			icon_size = "large_cosmetic"
		end

		if background_rarity_color then
			background_rarity_color = table.clone(background_rarity_color)
			background_rarity_color[1] = background_rarity_color[1] * DEFAULT_ALPHA_VALUE
		end

		notification_data = {
			glow_opacity = 0.35,
			scale_icon = true,
			show_shine = true,
			texts = texts,
			icon = icon,
			item = visual_item,
			icon_size = icon_size,
			icon_material_values = icon_material_values,
			color = background_rarity_color,
			line_color = rarity_color,
			enter_sound_event = enter_sound_event,
		}
	elseif message_type == MESSAGE_TYPES.havoc_status then
		notification_data = {
			texts = {
				{
					display_name = data,
					color = Color.terminal_text_body(255, true),
				},
			},
			line_color = Color.terminal_text_body(255, true),
			color = Color.terminal_grid_background(100, true),
		}
	elseif message_type == MESSAGE_TYPES.mutator then
		notification_data = data.data_formatter(data.data)
	end

	if not notification_data then
		return
	end

	notification_data.type = message_type
	notification_data.enter_sound_event = notification_data.enter_sound_event or UiSoundEvents.notification_default_enter
	notification_data.exit_sound_event = notification_data.exit_sound_event or UiSoundEvents.notification_default_exit

	return notification_data
end

ConstantElementNotificationFeed._can_show_currency_of_type = function (self, currency_type)
	if currency_type ~= "plasteel" and currency_type ~= "diamantine" then
		return true
	end

	return self._crafting_pickup_notifications_enabled
end

ConstantElementNotificationFeed._can_show_assist_notification = function (self)
	return self._assist_notifications_enabled
end

ConstantElementNotificationFeed._add_notification_message = function (self, message_type, data, notification_id, start_callback, sound_event, done_callback)
	local notifications = self._notifications
	local num_notifications = #notifications

	if num_notifications >= MAX_VISIBLE_NOTIFICATIONS then
		self._queue_notifications[#self._queue_notifications + 1] = {
			message_type = message_type,
			data = data,
			start_callback = start_callback,
			done_callback = done_callback,
			sound_event = sound_event,
			id = notification_id,
		}

		self:_update_notification_queue_counter()

		return
	end

	local notification_data = self:_generate_notification_data(message_type, data)

	if notification_data then
		local notification = self:_create_notification_entry(notification_data, notification_id)

		notification.done_callback = done_callback

		if start_callback then
			start_callback(notification_id)
		end

		if notification.animation_enter then
			sound_event = sound_event or notification.enter_sound_event

			if sound_event then
				Managers.ui:play_2d_sound(sound_event)
			end

			self:_start_animation(notification.animation_enter, notification.widget)
		end
	end
end

ConstantElementNotificationFeed._remove_notification = function (self, notification_to_remove, ui_renderer)
	local notifications = self._notifications

	for i = 1, #notifications do
		local notification = notifications[i]
		local data = notification and notification.data
		local widget = notification_to_remove.widget

		if notification == notification_to_remove then
			if data.item then
				local item = data.item
				local item_type = item.item_type

				if item_type == "PORTRAIT_FRAME" or item_type == "CHARACTER_INSIGNIA" then
					_remove_package_item_icon_cb_func(widget, ui_renderer)
				else
					_remove_live_item_icon_cb_func(widget, ui_renderer)
				end
			end

			if notification.icon_loaded_info then
				_remove_raw_icon_cb_func(widget, ui_renderer)

				local icon_loaded_info = notification.icon_loaded_info
				local icon_load_id = icon_loaded_info.icon_load_id

				Managers.package:release(icon_load_id)

				notification.icon_loaded_info = nil
			end

			if notification.item_loaded_info then
				local item_loaded_info = notification.item_loaded_info
				local icon_load_id = item_loaded_info.icon_load_id

				Managers.ui:unload_item_icon(icon_load_id)

				notification.item_loaded_info = nil
			end

			if notification.portrait_loaded_info then
				_remove_player_portrait_icon_cb_func(widget, ui_renderer)

				local portrait_loaded_info = notification.portrait_loaded_info
				local icon_load_id = portrait_loaded_info.icon_load_id

				Managers.ui:unload_profile_portrait(icon_load_id)

				notification.portrait_loaded_info = nil
			end

			if notification.frame_loaded_info then
				_remove_player_frame_cb_func(widget, ui_renderer)

				local frame_loaded_info = notification.frame_loaded_info
				local icon_load_id = frame_loaded_info.icon_load_id

				Managers.ui:unload_item_icon(icon_load_id)

				notification.frame_loaded_info = nil
			end

			self:_unregister_widget_name(widget.name)
			UiWidget.destroy(ui_renderer, widget)
			table.remove(notifications, i)

			local done_callback = notification.done_callback

			if done_callback then
				done_callback()
			end

			if self._queue_notifications[1] and not (#self._notifications >= MAX_VISIBLE_NOTIFICATIONS) then
				local queued_notification = self._queue_notifications[1]
				local message_type = queued_notification.message_type
				local queued_data = queued_notification.data
				local callback = queued_notification.callback
				local sound_event = queued_notification.sound_event
				local notification_id = queued_notification.id

				self:_add_notification_message(message_type, queued_data, notification_id, callback, sound_event)
				table.remove(self._queue_notifications, 1)
				self:_update_notification_queue_counter()
			end
		end
	end
end

ConstantElementNotificationFeed._create_notification_entry = function (self, notification_data, notification_id)
	local notification_type = notification_data.type
	local notification_template = self._notification_templates[notification_type]
	local priority_order = notification_template.priority_order
	local name = "notification_" .. notification_id
	local pass_template_function = notification_template.widget_definition.pass_template_function
	local pass_template = pass_template_function and pass_template_function(self) or notification_template.widget_definition.pass_template
	local widget_definition = UiWidget.create_definition(pass_template, "background", nil)
	local widget = self:_create_widget(name, widget_definition)
	local notification = {}

	notification.priority_order = notification_template.priority_order
	notification.total_time = notification_template.total_time
	notification.widget = widget
	notification.id = notification_id
	notification.time = 0
	notification.data = notification_data
	notification.animation_enter = notification_template.animation_enter
	notification.animation_exit = notification_template.animation_exit
	notification.enter_sound_event = notification_data.enter_sound_event
	notification.exit_sound_event = notification_data.exit_sound_event

	local notifications = self._notifications
	local num_notifications = #notifications
	local init = notification_template.widget_definition.init

	if init then
		init(self, widget, notification_data)
	end

	local icon = notification_data.icon

	if icon then
		local on_load_callback = callback(self, "_on_raw_icon_loaded", notification, icon)
		local can_load = Application.can_get_resource("package", icon)

		if can_load then
			local reference_name = name
			local icon_load_id = Managers.package:load(icon, reference_name, on_load_callback, true, false)

			notification.icon_loaded_info = {
				icon_load_id = icon_load_id,
				reference_name = reference_name,
			}
		else
			on_load_callback()
		end
	end

	local item = notification_data.item

	if item then
		local slots = item.slots

		if slots then
			local slot_name = slots[1]
			local item_state_machine = item.state_machine
			local item_animation_event = item.animation_event
			local item_companion_state_machine = item.companion_state_machine ~= nil and item.companion_state_machine ~= "" and item.companion_state_machine or nil
			local item_companion_animation_event = item.companion_animation_event ~= nil and item.companion_animation_event ~= "" and item.companion_animation_event or nil
			local render_context = {
				camera_focus_slot_name = slot_name,
				state_machine = item_state_machine,
				animation_event = item_animation_event,
				companion_state_machine = item_companion_state_machine,
				companion_animation_event = item_companion_animation_event,
			}
			local on_load_callback = callback(self, "_on_item_icon_loaded", notification, item)
			local icon_load_id = Managers.ui:load_item_icon(item, on_load_callback, render_context)

			notification.item_loaded_info = {
				icon_load_id = icon_load_id,
			}
		end
	end

	local player = notification_data.player
	local use_player_portrait = notification_data.use_player_portrait

	if player and use_player_portrait then
		local on_player_icon_load_callback = callback(self, "_on_player_portrait_loaded", notification, player)
		local profile = player:profile()
		local player_portrait_icon_load_id = Managers.ui:load_profile_portrait(profile, on_player_icon_load_callback)

		notification.portrait_loaded_info = {
			icon_load_id = player_portrait_icon_load_id,
			character_id = profile.character_id,
		}

		local loadout = profile.loadout

		if loadout then
			local frame_item = loadout.slot_portrait_frame
			local frame_item_gear_id = frame_item and frame_item.gear_id

			if frame_item_gear_id ~= self._frame_item_gear_id then
				local on_player_frame_loaded_callback = callback(self, "_on_player_frame_loaded", notification)
				local player_frame_icon_load_id = Managers.ui:load_item_icon(frame_item, on_player_frame_loaded_callback)

				notification.frame_loaded_info = {
					icon_load_id = player_frame_icon_load_id,
				}
			end
		end
	end

	local start_index

	if num_notifications > 0 then
		for i = 1, num_notifications do
			if priority_order <= notifications[i].priority_order then
				start_index = i

				break
			elseif i == num_notifications then
				start_index = i + 1
			end
		end
	end

	start_index = start_index or 1

	local start_height = self:_get_height_of_notification_index(start_index)

	self:_set_widget_position(widget, nil, start_height)
	table.insert(notifications, start_index, notification)

	return notification
end

ConstantElementNotificationFeed._notification_by_id = function (self, notification_id)
	local notifications = self._notifications

	for i = 1, #notifications do
		local notification = notifications[i]

		if notification.id == notification_id then
			return notification
		end
	end
end

ConstantElementNotificationFeed._get_notifications_text_height = function (self, notification, ui_renderer)
	local widget = notification.widget
	local content = widget.content
	local text = content.text
	local style = widget.style
	local text_style = style.text
	local text_size = text_style.size
	local text_height = Text.text_size(ui_renderer, text, text_style, text_size)

	return text_height
end

ConstantElementNotificationFeed.update = function (self, dt, t, ui_renderer, render_settings, input_service)
	local notification_message_delay_queue = self._notification_message_delay_queue

	for i = #notification_message_delay_queue, 1, -1 do
		local message_data = notification_message_delay_queue[i]
		local delay = message_data.delay

		if delay <= 0 then
			local message_type = message_data.message_type
			local data = message_data.data
			local start_callback = message_data.start_callback
			local sound_event = message_data.sound_event
			local done_callback = message_data.done_callback
			local notification_id = message_data.id

			self:_add_notification_message(message_type, data, notification_id, start_callback, sound_event, done_callback)
			table.remove(notification_message_delay_queue, i)
		else
			message_data.delay = delay - dt
		end
	end

	self:_align_notification_widgets(dt)
	ConstantElementNotificationFeed.super.update(self, dt, t, ui_renderer, render_settings, input_service)
end

ConstantElementNotificationFeed._align_notification_widgets = function (self, dt)
	local offset_y = 0
	local notifications = self._notifications

	for i = 1, #notifications do
		local notification = notifications[i]

		if notification then
			local widget = notification.widget
			local widget_offset = widget.offset
			local widget_height = widget.size[2]

			if offset_y > widget_offset[2] then
				widget_offset[2] = math.lerp(widget_offset[2], offset_y, math.min(dt * 6, 1))
			else
				widget_offset[2] = math.lerp(widget_offset[2], offset_y, math.min(dt * 2, 1))
			end

			offset_y = offset_y + widget_height + ENTRY_SPACING
		end
	end
end

ConstantElementNotificationFeed._get_height_of_notification_index = function (self, index)
	local notifications = self._notifications
	local notification = notifications[index - 1]

	if not notification then
		return 0
	else
		local widget = notification.widget
		local widget_offset = widget.offset

		return widget_offset[2]
	end
end

ConstantElementNotificationFeed._set_widget_position = function (self, widget, x, y)
	local widget_offset = widget.offset

	if x then
		widget_offset[1] = x
	end

	if y then
		widget_offset[2] = y
	end
end

ConstantElementNotificationFeed._draw_widgets = function (self, dt, t, input_service, ui_renderer, render_settings)
	ConstantElementNotificationFeed.super._draw_widgets(self, dt, t, input_service, ui_renderer, render_settings)

	local notifications = self._notifications

	for i = #notifications, 1, -1 do
		local notification = notifications[i]

		if notification then
			notification.time = (notification.time or 0) + dt

			local widget = notification.widget

			UiWidget.draw(widget, ui_renderer)

			local total_time = notification.total_time
			local time = notification.time

			if time and total_time and total_time <= time then
				self:_evaluate_notification_removal(notification, ui_renderer)
			end
		end
	end
end

ConstantElementNotificationFeed._evaluate_notification_removal = function (self, notification, ui_renderer)
	local widget = notification.widget

	if notification.animation_exit_id and not self:_is_animation_completed(notification.animation_exit_id) then
		return
	elseif notification.animation_exit and not notification.animation_exit_id then
		local sound_event = notification.exit_sound_event

		if sound_event then
			Managers.ui:play_2d_sound(sound_event)
		end

		notification.animation_exit_id = self:_start_animation(notification.animation_exit, widget)
	else
		notification.animation_exit_id = nil

		self:_remove_notification(notification, ui_renderer)
	end
end

ConstantElementNotificationFeed._update_notification_queue_counter = function (self)
	self._widgets_by_name.queue_notification_counter.content.visible = #self._queue_notifications > 0
	self._widgets_by_name.queue_notification_counter.content.queue_counter = Localize("loc_notification_queue_more", true, {
		queue = #self._queue_notifications,
	})
end

return ConstantElementNotificationFeed
