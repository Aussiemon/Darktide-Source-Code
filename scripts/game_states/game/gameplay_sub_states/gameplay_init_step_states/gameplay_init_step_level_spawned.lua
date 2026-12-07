-- chunkname: @scripts/game_states/game/gameplay_sub_states/gameplay_init_step_states/gameplay_init_step_level_spawned.lua

local GameplayInitStepFinalizeExtensions = require("scripts/game_states/game/gameplay_sub_states/gameplay_init_step_states/gameplay_init_step_finalize_extensions")
local GameplayInitStepInterface = require("scripts/game_states/game/gameplay_sub_states/gameplay_init_step_states/gameplay_init_step_state_interface")
local GameplayInitStepLevelSpawned = class("GameplayInitStepLevelSpawned")

GameplayInitStepLevelSpawned.on_enter = function (self, parent, params)
	local shared_state = params.shared_state
	local level = shared_state.level

	self._shared_state = shared_state

	self:_trigger_level_spawned(level)
end

GameplayInitStepLevelSpawned.update = function (self, main_dt, main_t)
	self._shared_state.initialized_steps.GameplayInitStepLevelSpawned = true

	local next_step_params = {
		shared_state = self._shared_state,
	}

	return GameplayInitStepFinalizeExtensions, next_step_params
end

GameplayInitStepLevelSpawned._trigger_level_spawned = function (self, level)
	local nested_levels = Level.nested_levels(level)
	local num_nested_levels = Level.num_nested_levels(level)

	for i = 1, num_nested_levels do
		self:_trigger_level_spawned(nested_levels[i])
	end

	Level.trigger_level_spawned(level)

	local game_mode_manager = Managers.state.game_mode
	local game_mode_settings = game_mode_manager:settings()
	local flying_navigation_settings = game_mode_settings.flying_navigation

	if flying_navigation_settings.enable then
		local flying_navigation_system = Managers.state.extension:system("flying_navigation_system")

		flying_navigation_system:register_nav_units(Level.units(level))
	end
end

implements(GameplayInitStepLevelSpawned, GameplayInitStepInterface)

return GameplayInitStepLevelSpawned
