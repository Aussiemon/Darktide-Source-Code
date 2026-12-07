-- chunkname: @scripts/extension_systems/boss/boss_extension.lua

local BossExtension = class("BossExtension")
local BossNameTemplates = require("scripts/settings/boss/boss_name_templates")
local GrudgeMarksUtils = require("scripts/settings/boss/grudge_marks/grudge_marks_utils")
local _setup_twins_special_names

BossExtension.init = function (self, extension_init_context, unit, extension_init_data, game_session, game_object_id)
	self._unit = unit

	local seed = extension_init_data.seed

	self._seed = seed

	local breed = extension_init_data.breed

	self._breed = breed
	self._is_server = extension_init_context.is_server
	self._nav_world = extension_init_context.nav_world
	self._physics_world = extension_init_context.physics_world
	self._world = extension_init_context.world
	self._wwise_world = extension_init_context.wwise_world
	self._boss_encounter_started = false

	self:_generate_display_name()

	self._start_depleted = extension_init_data.start_depleted

	if self._start_depleted then
		self._boss_is_depleted_interrupter = true
	end

	self._override_grudge_marks_config = extension_init_data.grudge_marks_config

	local boss_template = breed.boss_template

	if not self._is_server and boss_template then
		self:_start_boss_template(boss_template)
	end

	Managers.event:register(self, "event_player_hud_created", "_event_player_hud_created")
end

BossExtension.game_object_initialized = function (self, session, object_id)
	local breed = self._breed
	local boss_template = breed.boss_template

	if boss_template then
		self:_start_boss_template(boss_template)
	end

	self._game_object_id = object_id
end

BossExtension.extensions_ready = function (self)
	local breed = self._breed

	self:_init_grudge_marks(self._unit, breed)

	if not breed.trigger_boss_health_bar_on_aggro and not breed.trigger_boss_health_bar_on_damaged and not breed.boss_health_bar_disabled then
		self:start_boss_encounter()
	end

	local health_extension = ScriptUnit.extension(self._unit, "health_system")
	local max_health = health_extension:max_health()
	local breed_name = ScriptUnit.extension(self._unit, "unit_data_system"):breed().name
	local initial_max_health = Managers.state.difficulty:get_minion_max_health(breed_name)

	if max_health < initial_max_health then
		self._is_weakened = true
	end
end

BossExtension.hot_join_sync = function (self, unit, sender, channel_id)
	if self._boss_encounter_started then
		RPC.rpc_start_boss_encounter(channel_id, self._game_object_id)
	end
end

BossExtension._event_player_hud_created = function (self, player)
	if self._boss_encounter_started then
		self:start_boss_encounter()
	end
end

BossExtension.update = function (self, unit, dt, t)
	local boss_template = self._boss_template

	if boss_template then
		boss_template.update(self._template_data, self._template_context, dt, t)
	end

	if self._start_boss_encounter then
		Managers.event:trigger("boss_encounter_start", self._unit, self)

		self._boss_encounter_started = true
		self._start_boss_encounter = nil
	end
end

BossExtension.destroy = function (self)
	Managers.event:trigger("boss_encounter_end", self._unit, self)

	local boss_template = self._boss_template

	if boss_template then
		boss_template.stop(self._template_data, self._template_context)
	end

	Managers.event:unregister(self, "event_player_hud_created")
end

BossExtension.damaged = function (self)
	if self._first_damaged_at == nil then
		self._first_damaged_at = Managers.time:time("main")

		local breed = self._breed

		if breed.trigger_boss_health_bar_on_damaged and not breed.boss_health_bar_disabled then
			self:start_boss_encounter()

			if self._is_server then
				Managers.state.game_session:send_rpc_clients("rpc_start_boss_encounter", self._game_object_id)
			end
		end
	end
end

BossExtension.time_since_first_damage = function (self)
	if self._first_damaged_at ~= nil then
		return Managers.time:time("main") - self._first_damaged_at
	end

	return math.huge
end

BossExtension.start_boss_encounter = function (self)
	self._start_boss_encounter = true

	if self._is_server then
		Managers.telemetry_events:boss_encounter_started(self._breed.name)
		Managers.event:trigger("boss_encounter_started", self._breed)
	end
end

BossExtension._generate_display_name = function (self)
	local breed = self._breed
	local display_name = breed.boss_display_name

	if display_name then
		local seed = self._seed

		if type(display_name) == "table" then
			local next_seed, index = math.next_random(seed, 1, #display_name)

			display_name = display_name[index]
			self._seed = next_seed
		end

		display_name = _setup_twins_special_names(display_name, breed)
		self._display_name = display_name
	end
end

BossExtension.display_name = function (self)
	return self._display_name
end

BossExtension.is_weakened = function (self)
	return self._is_weakened
end

BossExtension._init_grudge_marks = function (self, unit, breed)
	if not self._is_server then
		return
	end

	if breed.tags.lord then
		return
	end

	local pacing_manager = Managers.state.pacing
	local use_debug_grudge_marks = false

	if pacing_manager:grudge_marks_promise_pending() and not use_debug_grudge_marks then
		return
	end

	local override_config = self._override_grudge_marks_config
	local grudge_marks_config = override_config or pacing_manager:get_grudge_marks_config()
	local optional_backend_templates

	if pacing_manager:should_use_grudge_marks_backend_data() and not override_config and not use_debug_grudge_marks then
		grudge_marks_config, optional_backend_templates = pacing_manager:get_grudge_marks_backend_data()
	end

	self._grudge_marks_data = GrudgeMarksUtils.apply_grudge_marks(unit, breed, grudge_marks_config, self._seed, optional_backend_templates)

	local grudge_marks_data = self._grudge_marks_data

	if grudge_marks_data then
		local grudge_mark_names = {}

		for i = 1, #grudge_marks_data do
			grudge_mark_names[i] = grudge_marks_data[i].name
		end

		table.sort(grudge_mark_names)

		self._grudge_mark_names = grudge_mark_names
	end
end

BossExtension.grudge_mark_names = function (self)
	return self._grudge_mark_names
end

BossExtension.set_empowered = function (self, prefix)
	self._is_empowered = prefix
end

BossExtension.is_empowered = function (self)
	return self._is_empowered
end

BossExtension.boss_is_depleted_interrupter = function (self)
	return self._boss_is_depleted_interrupter
end

BossExtension._start_boss_template = function (self, boss_template)
	self._template_context = {
		is_server = self._is_server,
		physics_world = self._physics_world,
		nav_world = self._nav_world,
		world = self._world,
		wwise_world = self._wwise_world,
	}
	self._template_data = {
		unit = self._unit,
	}

	boss_template.start(self._template_data, self._template_context)

	self._boss_template = boss_template
end

BossExtension.set_boss_handler = function (self, boss_handler)
	self._boss_handler = boss_handler
end

BossExtension.get_boss_handler = function (self)
	return self._boss_handler
end

local ALLOWED_BREEDS = {
	renegade_twin_captain = true,
	renegade_twin_captain_two = true,
}

function _setup_twins_special_names(display_name, breed)
	local game_mode_name = Managers.state.game_mode:game_mode_name()

	if Managers.state.game_mode:game_mode():extension("havoc") or Managers.state.mutator:mutator("mutator_enable_twin_havoc_inventory") or game_mode_name == "expedition" then
		local name = breed.name

		if ALLOWED_BREEDS[name] then
			local concatenated_name = "havoc_" .. name
			local possible_display_names = BossNameTemplates[concatenated_name]

			if type(possible_display_names) == "table" then
				local next_seed = math.random(1, #possible_display_names)

				display_name = possible_display_names[next_seed]
				breed.display_name = display_name
			end

			return display_name
		end

		return display_name
	end

	return display_name
end

return BossExtension
