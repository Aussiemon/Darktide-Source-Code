-- chunkname: @scripts/extension_systems/health/player_unit_health_extension.lua

local BuffSettings = require("scripts/settings/buff/buff_settings")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local HealthSettings = require("scripts/settings/health/health_settings")
local FixedFrame = require("scripts/utilities/fixed_frame")
local Health = require("scripts/utilities/health")
local HealthExtensionInterface = require("scripts/extension_systems/health/health_extension_interface")
local PlayerUnitStatus = require("scripts/utilities/attack/player_unit_status")
local proc_events = BuffSettings.proc_events
local buff_keywords = BuffSettings.keywords
local NETWORK_CONSTANT_HEALTH_SMALL = NetworkConstants.health_small
local REPORT_TIME = 1
local GOLDEN_HEALTH_DECAY_GRACE_TIME = HealthSettings.golden_health.decay_grace_time
local GOLDEN_HEALTH_DECAY_INTERVAL = HealthSettings.golden_health.decay_interval
local GOLDEN_HEALTH_DECAY_AMOUNT = HealthSettings.golden_health.decay_amount
local TEMPORARY_REDUCTION_MIN_CURRENT_HEALTH = 25
local PlayerUnitHealthExtension = class("PlayerUnitHealthExtension", "HealthExtensionBase")

PlayerUnitHealthExtension.init = function (self, extension_init_context, unit, extension_init_data, game_object_data)
	self._unit = unit
	self._player = extension_init_data.player

	local world = extension_init_context.world

	self._world = world
	self._wwise_world = Wwise.wwise_world(world)

	local health = extension_init_data.health or Unit.get_data(unit, "health")
	local knocked_down_health = extension_init_data.knocked_down_health

	self._health = health
	self._knocked_down_health = knocked_down_health
	self._is_unkillable = not not extension_init_data.is_unkillable
	self._is_invulnerable = not not extension_init_data.is_invulnerable
	self._golden_health = extension_init_data.golden_health
	self._max_golden_health = extension_init_data.max_golden_health
	self._golden_health_decay_grace_end_t = 0
	self._golden_health_decay_interval_t = 0

	local damage = 0

	if extension_init_data.optional_damage then
		damage = math.clamp(extension_init_data.optional_damage, 0, health)
	end

	local permanent_damage = 0

	if extension_init_data.optional_permanent_damage then
		permanent_damage = math.clamp(extension_init_data.optional_permanent_damage, 0, health)
	end

	self._damage = damage
	self._permanent_damage = permanent_damage
	self._knocked_down_damage = 0
	self._is_dead = false
	self._is_knocked_down = false
	self._base_max_wounds = extension_init_data.wounds
	self._temporary_max_health = nil
	game_object_data.health = self._health
	game_object_data.golden_health = self._golden_health
	game_object_data.max_golden_health = self._max_golden_health
	game_object_data.knocked_down_health = self._knocked_down_health
	game_object_data.damage = self._damage
	game_object_data.permanent_damage = self._permanent_damage
	game_object_data.knocked_down_damage = self._knocked_down_damage
	game_object_data.max_wounds = self._base_max_wounds
	game_object_data.wound_max_health = self._health

	local unit_data_extension = ScriptUnit.extension(unit, "unit_data_system")

	self._character_state_component = unit_data_extension:read_component("character_state")
	self._game_session = nil
	self._game_object_id = nil
	self._stat_record_timer = 0
end

PlayerUnitHealthExtension.extensions_ready = function (self, world, unit)
	self._toughness_extension = ScriptUnit.extension(unit, "toughness_system")
	self._buff_extension = ScriptUnit.extension(unit, "buff_system")
end

PlayerUnitHealthExtension.game_object_initialized = function (self, session, object_id)
	self._game_session = session
	self._game_object_id = object_id
end

PlayerUnitHealthExtension.pre_update = function (self, unit, dt, t)
	self._was_hit_by_critical_hit_this_render_frame = false
end

PlayerUnitHealthExtension.fixed_update = function (self, unit, dt, t)
	local is_knocked_down = PlayerUnitStatus.is_knocked_down(self._character_state_component)

	self._is_knocked_down = is_knocked_down

	self:_update_temporary_max_health()

	local max_health = self:max_health()
	local knocked_down_health = self:max_health(true)
	local max_wounds = self:max_wounds()

	GameSession.set_game_object_field(self._game_session, self._game_object_id, "health", max_health)
	GameSession.set_game_object_field(self._game_session, self._game_object_id, "knocked_down_health", knocked_down_health)
	GameSession.set_game_object_field(self._game_session, self._game_object_id, "max_wounds", max_wounds)
	GameSession.set_game_object_field(self._game_session, self._game_object_id, "wound_max_health", self:wound_max_health())

	local current_golden_health = self:golden_health()

	if current_golden_health > 0 and t >= self._golden_health_decay_grace_end_t and t >= self._golden_health_decay_interval_t then
		self._golden_health_decay_interval_t = t + GOLDEN_HEALTH_DECAY_INTERVAL

		self:remove_golden_health(GOLDEN_HEALTH_DECAY_AMOUNT)
	end

	local player = self._player
	local stats_manager = Managers.stats

	if stats_manager and player then
		local new_time = self._stat_record_timer + dt

		if new_time >= REPORT_TIME then
			max_health = self:wound_max_health()

			local current_health = max_health - self:damage_taken()
			local remaining_health_segments = max_wounds - Health.calculate_num_segments(current_health, max_health, max_wounds)

			stats_manager:record_private("hook_health_update", player, new_time, remaining_health_segments, is_knocked_down)

			new_time = 0
		end

		self._stat_record_timer = new_time
	end
end

PlayerUnitHealthExtension.is_alive = function (self)
	return not self._is_dead
end

PlayerUnitHealthExtension.is_unkillable = function (self)
	return self._is_unkillable
end

PlayerUnitHealthExtension.is_invulnerable = function (self)
	local buff_extension = self._buff_extension
	local is_invulnerable = self._is_invulnerable or not not buff_extension and not not buff_extension:has_keyword(buff_keywords.invulnerable)

	return is_invulnerable
end

PlayerUnitHealthExtension.current_health = function (self)
	local max_health = self:max_health()
	local damage_taken = self:damage_taken()

	return max_health - damage_taken
end

PlayerUnitHealthExtension.current_health_permanent = function (self)
	local max_health = self:max_health()
	local damage_taken = self:permanent_damage_taken()

	return max_health - damage_taken
end

PlayerUnitHealthExtension.current_health_percent = function (self)
	local max_health = self:max_health()
	local damage_taken = self:damage_taken()

	if damage_taken < 0 then
		return 0
	end

	return (max_health - damage_taken) / max_health
end

PlayerUnitHealthExtension.damage_taken = function (self)
	if self._is_knocked_down then
		return self._knocked_down_damage
	else
		return self._damage
	end
end

PlayerUnitHealthExtension.permanent_damage_taken = function (self)
	if self._is_knocked_down then
		return 0
	else
		return self._permanent_damage
	end
end

PlayerUnitHealthExtension.permanent_damage_taken_percent = function (self)
	local max_health = self:wound_max_health()
	local permanent_damage = self:permanent_damage_taken()

	if max_health <= 0 then
		return 0
	end

	return permanent_damage / max_health
end

PlayerUnitHealthExtension.total_damage_taken = function (self)
	return self:damage_taken()
end

PlayerUnitHealthExtension.max_health = function (self, force_knocked_down_health, ignore_temporary_reduction)
	local stat_buffs = self._buff_extension:stat_buffs()
	local health, max_health_cap = nil, math.huge

	if self._is_knocked_down or force_knocked_down_health then
		local knocked_down_health_modifier = stat_buffs.knocked_down_health_modifier or 1

		health = self._knocked_down_health * knocked_down_health_modifier
		max_health_cap = NETWORK_CONSTANT_HEALTH_SMALL.max
	else
		health = self._health
	end

	local extra_max_health = stat_buffs.max_health or 0
	local max_health_multiplier = stat_buffs.max_health_multiplier
	local max_health_modifier = stat_buffs.max_health_modifier

	health = (health + extra_max_health) * (max_health_multiplier * max_health_modifier)
	health = math.min(health, max_health_cap)
	health = math.ceil(health)

	local temporary_max_health = self._temporary_max_health
	local is_knocked_down_health = self._is_knocked_down or force_knocked_down_health

	if temporary_max_health and not is_knocked_down_health and not ignore_temporary_reduction then
		health = math.min(temporary_max_health, health)
	end

	return health
end

PlayerUnitHealthExtension.wound_max_health = function (self)
	return self:max_health(nil, true)
end

PlayerUnitHealthExtension.max_health_after_damage = function (self, damage_amount, permanent_damage)
	local max_health = self:max_health()

	if not self._temporary_max_health or permanent_damage <= 0 then
		return max_health
	end

	local health_after_hit = max_health - (self:damage_taken() + damage_amount)
	local shortfall = TEMPORARY_REDUCTION_MIN_CURRENT_HEALTH - health_after_hit
	local replaced = math.clamp(math.min(shortfall, permanent_damage), 0, self:wound_max_health() - max_health)

	return math.min(math.ceil(max_health + replaced), self:wound_max_health())
end

PlayerUnitHealthExtension._replace_temporary_max_health_reduction = function (self, damage_amount, permanent_damage)
	if not self._temporary_max_health then
		return
	end

	local new_max_health = self:max_health_after_damage(damage_amount, permanent_damage)

	if new_max_health <= self:max_health() then
		return
	end

	self._temporary_max_health = new_max_health

	GameSession.set_game_object_field(self._game_session, self._game_object_id, "health", new_max_health)
end

PlayerUnitHealthExtension._update_temporary_max_health = function (self)
	local modifier = math.max(self._buff_extension:stat_buffs().temporary_max_health_modifier, 0)

	if self._is_knocked_down or modifier >= 1 then
		self._temporary_max_health = nil

		return
	end

	local max_health = self:wound_max_health()
	local previous_max_health = math.min(self._temporary_max_health or max_health, max_health)
	local floor_max_health = math.min(self._damage + TEMPORARY_REDUCTION_MIN_CURRENT_HEALTH, previous_max_health)

	self._temporary_max_health = math.ceil(math.max(max_health * modifier, floor_max_health))
end

PlayerUnitHealthExtension.add_damage = function (self, damage_amount, permanent_damage, hit_actor, damage_profile, attack_type, attack_direction, attacking_unit)
	self:_replace_temporary_max_health_reduction(damage_amount, permanent_damage)

	local current_damage = self:damage_taken()
	local current_permanent_damage = self:permanent_damage_taken()
	local max_health = self:max_health()
	local new_damage = math.clamp(current_damage + damage_amount, 0, max_health)
	local new_permanent_damage = math.clamp(current_permanent_damage + permanent_damage, 0, max_health)

	self:_set_damage(new_damage)
	self:_set_permanent_damage(new_permanent_damage)

	local actual_damage_dealt = math.clamp(damage_amount, 0, max_health - current_damage)

	return actual_damage_dealt
end

PlayerUnitHealthExtension.add_heal = function (self, heal_amount, heal_type, clamp_to_current_wound)
	local buff_extension = self._buff_extension
	local max_health = self:wound_max_health()
	local max_wounds = self:max_wounds()
	local damage_taken = self:damage_taken()
	local permanent_damage_taken = self:permanent_damage_taken()
	local actual_heal_amount
	local has_prevent_healing_keyword = buff_extension:has_keyword(buff_keywords.prevent_all_healing)

	if has_prevent_healing_keyword then
		return 0
	end

	local new_permanent_damage, new_damage

	if DamageSettings.permanent_heal_types[heal_type] then
		local has_prevent_healing_corruption_keyword = buff_extension:has_keyword(buff_keywords.prevent_healing_corruption)

		if has_prevent_healing_corruption_keyword then
			return 0
		end

		if clamp_to_current_wound then
			local current_wounds = self:num_wounds()
			local fixed_permanent_damage_taken

			if current_wounds == max_wounds then
				fixed_permanent_damage_taken = math.floor(max_health * (1 - current_wounds / max_wounds))
			else
				fixed_permanent_damage_taken = math.floor(max_health * (1 - current_wounds / max_wounds) + 1)
			end

			new_permanent_damage = math.max(0, fixed_permanent_damage_taken, permanent_damage_taken - heal_amount)
			actual_heal_amount = permanent_damage_taken - new_permanent_damage
		else
			actual_heal_amount = math.min(permanent_damage_taken, heal_amount)
			new_permanent_damage = permanent_damage_taken - actual_heal_amount
		end

		new_damage = damage_taken
	else
		local has_prevent_healing_health_keyword = buff_extension:has_keyword(buff_keywords.prevent_healing_health)

		if has_prevent_healing_health_keyword then
			return 0
		end

		local buffs = buff_extension:stat_buffs()
		local healing_buff_modifier = buffs.healing_recieved_modifier or 1

		heal_amount = heal_amount * healing_buff_modifier
		new_permanent_damage = permanent_damage_taken

		local clamped_heal = math.min(damage_taken, heal_amount)

		new_damage = math.max(damage_taken - clamped_heal, permanent_damage_taken)

		if clamp_to_current_wound then
			local fixed_damage_taken
			local current_wounds = Health.calculate_num_segments(damage_taken, max_health, max_wounds)

			if current_wounds == max_wounds then
				fixed_damage_taken = math.floor(max_health * (1 - current_wounds / max_wounds))
			else
				fixed_damage_taken = math.floor(max_health * (1 - current_wounds / max_wounds) + 1)
			end

			new_damage = math.max(new_damage, fixed_damage_taken)
		end

		actual_heal_amount = damage_taken - new_damage
	end

	self:_set_permanent_damage(new_permanent_damage)
	self:_set_damage(new_damage)

	local param_table = self._buff_extension:request_proc_event_param_table()

	if param_table then
		param_table.damage_amount = heal_amount
		param_table.actual_heal_amount = actual_heal_amount
		param_table.heal_type = heal_type

		self._buff_extension:add_proc_event(proc_events.on_healing_taken, param_table)
	end

	return actual_heal_amount
end

PlayerUnitHealthExtension.reduce_permanent_damage = function (self, amount)
	local permanent_damage_taken = self:permanent_damage_taken()
	local max_health = self:wound_max_health()
	local max_wounds = self:max_wounds()
	local current_wounds = self:num_wounds()
	local fixed_permanent_damage

	if current_wounds == max_wounds then
		fixed_permanent_damage = math.floor(max_health * (1 - current_wounds / max_wounds))
	else
		fixed_permanent_damage = math.floor(max_health * (1 - current_wounds / max_wounds) + 1)
	end

	local new_permanent_damage = math.max(fixed_permanent_damage, permanent_damage_taken - amount)

	self:_set_permanent_damage(new_permanent_damage)
end

PlayerUnitHealthExtension.can_heal_some_amount = function (self, heal_amount, heal_type, clamp_to_current_wound)
	local max_health = self:wound_max_health()
	local max_wounds = self:max_wounds()
	local damage_taken = self:damage_taken()
	local permanent_damage_taken = self:permanent_damage_taken()
	local is_permanent_heal_type = not not DamageSettings.permanent_heal_types[heal_type]

	if not is_permanent_heal_type then
		if damage_taken <= 0 or damage_taken <= permanent_damage_taken then
			return false
		elseif not clamp_to_current_wound then
			return true
		end
	elseif is_permanent_heal_type then
		if permanent_damage_taken <= 0 then
			return false
		elseif not clamp_to_current_wound then
			return true
		end
	end

	local fixed_damage_taken
	local current_wounds = is_permanent_heal_type and self:num_wounds() or Health.calculate_num_segments(damage_taken, max_health, max_wounds)

	if current_wounds == max_wounds then
		fixed_damage_taken = math.floor(max_health * (1 - current_wounds / max_wounds))
	else
		fixed_damage_taken = math.floor(max_health * (1 - current_wounds / max_wounds) + 1)
	end

	local target_damage_taken = is_permanent_heal_type and permanent_damage_taken or damage_taken

	return fixed_damage_taken < target_damage_taken
end

PlayerUnitHealthExtension.on_player_unit_spawn = function (self, spawn_health_percentage)
	local max_health = self:max_health()
	local spawn_damage = math.ceil(max_health * (1 - spawn_health_percentage))

	self:_set_damage(spawn_damage)
end

PlayerUnitHealthExtension.on_player_unit_respawn = function (self, respawn_health_percentage)
	local max_health = self:max_health()
	local respawn_damage = math.ceil(max_health * (1 - respawn_health_percentage))

	self:_set_damage(respawn_damage)
end

PlayerUnitHealthExtension.remove_wounds = function (self, num_wounds)
	local max_health = self:wound_max_health()
	local damage = self:damage_taken()
	local max_wounds = self:max_wounds()
	local current_wounds = self:num_wounds()
	local new_wounds = current_wounds - num_wounds
	local new_permanent_damage = max_wounds > 0 and max_health * (1 - new_wounds / max_wounds) or 0

	new_permanent_damage = math.ceil(new_permanent_damage * 10) / 10

	local new_damage = damage

	if damage < new_permanent_damage then
		new_damage = new_permanent_damage

		local temporary_max_health = self._temporary_max_health

		if temporary_max_health then
			local floor_max_health = math.ceil(new_damage + TEMPORARY_REDUCTION_MIN_CURRENT_HEALTH)

			self._temporary_max_health = math.min(math.max(temporary_max_health, floor_max_health), max_health)

			GameSession.set_game_object_field(self._game_session, self._game_object_id, "health", self:max_health())
		end
	end

	self:_set_permanent_damage(new_permanent_damage)
	self:_set_damage(new_damage)
end

PlayerUnitHealthExtension.entered_knocked_down = function (self)
	local game_session = self._game_session
	local game_object_id = self._game_object_id
	local knocked_down_damage = 0

	self._knocked_down_damage = knocked_down_damage

	GameSession.set_game_object_field(game_session, game_object_id, "knocked_down_damage", knocked_down_damage)
end

PlayerUnitHealthExtension.exited_knocked_down = function (self)
	local game_session = self._game_session
	local game_object_id = self._game_object_id
	local permanent_damage = self._permanent_damage
	local new_damage = permanent_damage

	self._damage = new_damage

	GameSession.set_game_object_field(game_session, game_object_id, "damage", new_damage)
end

PlayerUnitHealthExtension.health_depleted = function (self)
	if self._is_unkillable then
		return false
	else
		local max_health = self:max_health()
		local damage = self:damage_taken()

		return max_health <= damage
	end
end

PlayerUnitHealthExtension.should_die = function (self)
	if self._is_unkillable then
		return false
	else
		local num_wounds = self:num_wounds()

		if num_wounds <= 0 then
			return true
		end

		local max_health = self:max_health()

		if max_health <= 0 then
			return true
		end

		return false
	end
end

PlayerUnitHealthExtension.set_unkillable = function (self, should_be_unkillable)
	self._is_unkillable = should_be_unkillable
end

PlayerUnitHealthExtension.set_invulnerable = function (self, should_be_invulnerable)
	self._is_invulnerable = should_be_invulnerable
end

PlayerUnitHealthExtension.set_last_damaging_unit = function (self, last_damaging_unit, hit_zone_name, last_hit_was_critical)
	self._last_damaging_unit = last_damaging_unit
	self._last_hit_zone_name = hit_zone_name
	self._last_hit_was_critical = last_hit_was_critical
	self._was_hit_by_critical_hit_this_render_frame = self._was_hit_by_critical_hit_this_render_frame or last_hit_was_critical
end

PlayerUnitHealthExtension.last_damaging_unit = function (self)
	return self._last_damaging_unit
end

PlayerUnitHealthExtension.last_hit_zone_name = function (self)
	return self._last_hit_zone_name
end

PlayerUnitHealthExtension.last_hit_was_critical = function (self)
	return self._last_hit_was_critical
end

PlayerUnitHealthExtension.was_hit_by_critical_hit_this_render_frame = function (self)
	return self._was_hit_by_critical_hit_this_render_frame
end

PlayerUnitHealthExtension.kill = function (self)
	PlayerUnitHealthExtension.super.kill(self)
	Managers.event:trigger("unit_died", self._unit)

	HEALTH_ALIVE[self._unit] = nil
	self._is_dead = true
end

PlayerUnitHealthExtension.num_wounds = function (self)
	local permanent_damage = self:permanent_damage_taken()
	local max_wounds = self:max_wounds()
	local max_health = self:wound_max_health()
	local num_wounds = Health.calculate_num_segments(permanent_damage, max_health, max_wounds)

	return num_wounds
end

PlayerUnitHealthExtension.max_wounds = function (self)
	local buff_extension = self._buff_extension
	local stat_buffs = buff_extension:stat_buffs()
	local extra_wounds = stat_buffs.extra_max_amount_of_wounds or 0

	return math.max(self._base_max_wounds + extra_wounds, 1)
end

PlayerUnitHealthExtension._set_damage = function (self, damage)
	local max_health = self:max_health()
	local network_damage = math.min(damage, max_health)

	if self._is_knocked_down then
		self._knocked_down_damage = damage

		GameSession.set_game_object_field(self._game_session, self._game_object_id, "knocked_down_damage", network_damage)
	else
		self._damage = damage

		GameSession.set_game_object_field(self._game_session, self._game_object_id, "damage", network_damage)
	end
end

PlayerUnitHealthExtension._set_permanent_damage = function (self, permanent_damage)
	if not self._is_knocked_down then
		self._permanent_damage = permanent_damage

		local max_health = self:max_health()
		local network_permanent_damage = math.min(permanent_damage, max_health)

		GameSession.set_game_object_field(self._game_session, self._game_object_id, "permanent_damage", network_permanent_damage)
	end
end

PlayerUnitHealthExtension.persistent_data = function (self)
	local max_health = self._health
	local damage_percent = math.clamp(self._damage, 0, max_health) / max_health
	local permanent_damage_percent = math.clamp(self._permanent_damage, 0, max_health) / max_health

	return damage_percent, permanent_damage_percent
end

PlayerUnitHealthExtension.apply_persistent_data = function (self, damage_percent, permanent_damage_percent)
	local max_health = self._health

	self:_set_damage(max_health * damage_percent)
	self:_set_permanent_damage(max_health * permanent_damage_percent)
end

PlayerUnitHealthExtension.add_golden_health = function (self, amount)
	local new_golden_health = self._golden_health + amount

	new_golden_health = math.min(new_golden_health, self._max_golden_health)

	local golden_health_added = new_golden_health - self._golden_health

	self._golden_health = new_golden_health

	GameSession.set_game_object_field(self._game_session, self._game_object_id, "golden_health", new_golden_health)

	local fixed_t = FixedFrame.get_latest_fixed_time()

	self._golden_health_decay_grace_end_t = fixed_t + GOLDEN_HEALTH_DECAY_GRACE_TIME
	self._golden_health_decay_interval_t = 0

	return golden_health_added
end

PlayerUnitHealthExtension.remove_golden_health = function (self, amount)
	local new_golden_health = self._golden_health - amount

	new_golden_health = math.max(new_golden_health, 0)
	self._golden_health = new_golden_health

	GameSession.set_game_object_field(self._game_session, self._game_object_id, "golden_health", new_golden_health)

	return new_golden_health
end

PlayerUnitHealthExtension.max_golden_health = function (self)
	return self._max_golden_health
end

PlayerUnitHealthExtension.golden_health = function (self)
	return self._golden_health
end

implements(PlayerUnitHealthExtension, HealthExtensionInterface)

return PlayerUnitHealthExtension
