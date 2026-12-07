-- chunkname: @scripts/settings/lunge/dauntless_lunge_templates.lua

local MoodSettings = require("scripts/settings/camera/mood/mood_settings")
local TalentSettings = require("scripts/settings/talent/talent_settings")
local talent_settings = TalentSettings.dauntless
local dauntless_lunge_templates = {}

local function _generate_lunge_speed_table()
	local lunge_table = {}
	local steps = 12
	local max_speed = 24
	local min_speed = max_speed / 4
	local max_time = 0.5

	for i = 1, steps do
		local alpha = math.normalize_01(i, 0, steps)
		local a = math.lerp(0, max_time, math.easeInCubic(alpha))
		local b = math.lerp(min_speed, max_speed, math.easeInCubic(alpha))

		lunge_table[i] = {
			time_in_lunge = a,
			speed = b,
		}
	end

	return lunge_table
end

local EXTRA_LUNGE_DISTANCE = 10

dauntless_lunge_templates.dauntless_syringe = {
	block_input_cancel = false,
	directional_lunge = false,
	disable_minion_collision = true,
	hit_dot_check = 0.7,
	is_dodging = true,
	lock_direction_to_target = true,
	minimum_distance_to_target_to_stop = 3,
	move_back_cancel = false,
	on_screen_effect = "content/fx/particles/screenspace/screen_adamant_charge",
	on_screen_effect_delay = 0.01,
	sensitivity_modifier = 0.1,
	start_sound_event = "wwise/events/player/play_dauntless_ability_syringe_dash",
	stop_sound_event = "wwise/events/player/stop_dauntless_ability_syringe_dash",
	lunge_speed_at_times = _generate_lunge_speed_table(),
	distance = talent_settings.abilities.syringe.max_lunge_distance + EXTRA_LUNGE_DISTANCE,
	has_target_distance = talent_settings.abilities.syringe.max_lunge_distance + EXTRA_LUNGE_DISTANCE,
	anim_settings = {
		on_enter = {
			"move_fwd",
			"sprint",
		},
	},
	mood = MoodSettings.mood_types.adamant_combat_ability_charge,
}

return dauntless_lunge_templates
