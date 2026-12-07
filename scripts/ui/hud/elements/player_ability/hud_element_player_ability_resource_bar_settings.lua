-- chunkname: @scripts/ui/hud/elements/player_ability/hud_element_player_ability_resource_bar_settings.lua

local UIHudSettings = require("scripts/settings/ui/ui_hud_settings")
local BAR_SIZE = {
	300,
	14,
}
local OUTLINE_EXPANSION = 1
local OUTLINE_THICKNESS = 2
local OUTLINE_GAP = 1
local BAR_HEIGHT_ADDITION = 1
local RESOURCE_BAR_FILL_OPACITY = 0.48
local RESOURCE_BAR_SPENT_OPACITY = 0.26
local BASE_OUTLINE_OPACITY = 0.64
local RESOURCE_BAR_UNAVAILABLE_FILL_OPACITY = 0.48
local RESOURCE_BAR_UNAVAILABLE_BASE_OUTLINE_OPACITY = 0.3
local OUTLINE_BAR_SIZE = {
	BAR_SIZE[1] + OUTLINE_EXPANSION * 2,
	BAR_SIZE[2] + OUTLINE_EXPANSION * 2 + BAR_HEIGHT_ADDITION,
}
local INNER_BAR_SIZE = {
	OUTLINE_BAR_SIZE[1] - (OUTLINE_THICKNESS + OUTLINE_GAP) * 2,
	OUTLINE_BAR_SIZE[2] - (OUTLINE_THICKNESS + OUTLINE_GAP) * 2,
}
local BAR_INSET = (BAR_SIZE[1] - INNER_BAR_SIZE[1]) * 0.5

local function _ability_resource_color(opacity)
	return {
		255 * opacity,
		UIHudSettings.color_tint_main_1[2],
		UIHudSettings.color_tint_main_1[3],
		UIHudSettings.color_tint_main_1[4],
	}
end

local hud_element_ability_resource_bar_settings = {
	fill_decrease_lerp_speed = 8,
	half_distance = 1,
	max_glow_alpha = 130,
	notch_width = 3,
	resource_spent_drain_speed = 1,
	position_offset = {
		-440,
		-115,
	},
	bar_size = BAR_SIZE,
	bar_inset = BAR_INSET,
	inner_bar_size = INNER_BAR_SIZE,
	outline_bar_size = OUTLINE_BAR_SIZE,
	outline_thickness = OUTLINE_THICKNESS,
	area_size = {
		220,
		40,
	},
	text_opacity = BASE_OUTLINE_OPACITY,
	RESOURCE_BAR_BACKGROUND_COLOR = _ability_resource_color(0),
	RESOURCE_NODGES_COLOR = {
		filled = _ability_resource_color(BASE_OUTLINE_OPACITY),
	},
	RESOURCE_BAR_COLOR = {
		outline = _ability_resource_color(BASE_OUTLINE_OPACITY),
		spent = _ability_resource_color(RESOURCE_BAR_SPENT_OPACITY),
		fill = _ability_resource_color(RESOURCE_BAR_FILL_OPACITY),
	},
	RESOURCE_BAR_UNAVAILABLE_OPACITY = {
		outline = 255 * RESOURCE_BAR_UNAVAILABLE_BASE_OUTLINE_OPACITY,
		spent = 255 * RESOURCE_BAR_SPENT_OPACITY,
		fill = 255 * RESOURCE_BAR_UNAVAILABLE_FILL_OPACITY,
	},
}

return settings("HudElementAbilityResourceBarSettings", hud_element_ability_resource_bar_settings)
