-- chunkname: @scripts/extension_systems/health/player_husk_health_extension.lua

local DamageSettings = require("scripts/settings/damage/damage_settings")
local Health = require("scripts/utilities/health")
local HealthExtensionInterface = require("scripts/extension_systems/health/health_extension_interface")
local PlayerUnitStatus = require("scripts/utilities/attack/player_unit_status")
local PlayerHuskHealthExtension = class("PlayerHuskHealthExtension", "HealthExtensionBase")

PlayerHuskHealthExtension.init = function (self, extension_init_context, unit, extension_init_data, game_session, game_object_id, owner_id)
	self._game_session = game_session
	self._game_object_id = game_object_id
	self._world = extension_init_context.world
	self._wwise_world = Wwise.wwise_world(self._world)
	self._is_dead = false
	self._is_knocked_down = false
	self._health = 0
	self._golden_health = 0
	self._max_golden_health = 0
	self._damage = 0
	self._permanent_damage = 0
	self._knocked_down_health = 0
	self._knocked_down_damage = 0
	self._wound_max_health = 0
	self._unit = unit
	self._is_local_unit = extension_init_data.is_local_unit
	self._max_wounds = extension_init_data.wounds

	local unit_data_extension = ScriptUnit.extension(unit, "unit_data_system")

	self._character_state_read_component = unit_data_extension:read_component("character_state")
end

PlayerHuskHealthExtension.pre_update = function (self, unit, dt, t)
	self._was_hit_by_critical_hit_this_render_frame = false
end

PlayerHuskHealthExtension.fixed_update = function (self, unit, dt, t)
	self._is_knocked_down = PlayerUnitStatus.is_knocked_down(self._character_state_read_component)

	local game_session = self._game_session
	local game_object_id = self._game_object_id

	self._health = GameSession.game_object_field(game_session, game_object_id, "health")
	self._golden_health = GameSession.game_object_field(game_session, game_object_id, "golden_health")
	self._max_golden_health = GameSession.game_object_field(game_session, game_object_id, "max_golden_health")
	self._damage = GameSession.game_object_field(game_session, game_object_id, "damage")
	self._permanent_damage = GameSession.game_object_field(game_session, game_object_id, "permanent_damage")
	self._knocked_down_health = GameSession.game_object_field(game_session, game_object_id, "knocked_down_health")
	self._knocked_down_damage = GameSession.game_object_field(game_session, game_object_id, "knocked_down_damage")
	self._max_wounds = GameSession.game_object_field(game_session, game_object_id, "max_wounds")
	self._wound_max_health = GameSession.game_object_field(game_session, game_object_id, "wound_max_health")
end

PlayerHuskHealthExtension.is_alive = function (self)
	return not self._is_dead
end

PlayerHuskHealthExtension.is_unkillable = function (self)
	return false
end

PlayerHuskHealthExtension.is_invulnerable = function (self)
	return false
end

PlayerHuskHealthExtension.current_health = function (self)
	local max_health = self:max_health()
	local damage_taken = self:damage_taken()

	return math.max(0, max_health - damage_taken)
end

PlayerHuskHealthExtension.current_health_permanent = function (self)
	local max_health = self:max_health()
	local damage_taken = self:permanent_damage_taken()

	return math.max(0, max_health - damage_taken)
end

PlayerHuskHealthExtension.add_golden_health = function (self, amount)
	return
end

PlayerHuskHealthExtension.remove_golden_health = function (self, amount)
	return self._golden_health
end

PlayerHuskHealthExtension.golden_health = function (self)
	return self._golden_health
end

PlayerHuskHealthExtension.max_golden_health = function (self)
	return self._max_golden_health
end

PlayerHuskHealthExtension.current_health_percent = function (self)
	local max_health = self:max_health()
	local damage_taken = self:damage_taken()

	if max_health <= 0 then
		return 0
	end

	return math.max(0, 1 - damage_taken / max_health)
end

PlayerHuskHealthExtension.damage_taken = function (self)
	if self._is_knocked_down then
		return self._knocked_down_damage
	else
		return self._damage
	end
end

PlayerHuskHealthExtension.permanent_damage_taken = function (self)
	if self._is_knocked_down then
		return 0
	else
		return self._permanent_damage
	end
end

PlayerHuskHealthExtension.permanent_damage_taken_percent = function (self)
	local max_health = self:wound_max_health()
	local permanent_damage = self:permanent_damage_taken()

	if max_health <= 0 then
		return 0
	end

	return permanent_damage / max_health
end

PlayerHuskHealthExtension.total_damage_taken = function (self)
	local max_health = self:max_health()
	local damage_taken = self:damage_taken()

	return math.min(max_health, damage_taken)
end

PlayerHuskHealthExtension.max_health = function (self)
	if self._is_knocked_down then
		return self._knocked_down_health
	else
		return self._health
	end
end

PlayerHuskHealthExtension.add_damage = function (self)
	return
end

PlayerHuskHealthExtension.add_heal = function (self)
	return
end

PlayerHuskHealthExtension.remove_wounds = function (self)
	return
end

PlayerHuskHealthExtension.entered_knocked_down = function (self)
	return
end

PlayerHuskHealthExtension.exited_knocked_down = function (self)
	return
end

PlayerHuskHealthExtension.health_depleted = function (self)
	local max_health = self:max_health()
	local damage = self:damage_taken()

	return max_health <= damage
end

PlayerHuskHealthExtension.should_die = function (self)
	local num_wounds = self:num_wounds()

	if num_wounds <= 0 then
		return true
	end

	local max_health = self:wound_max_health()
	local permanent_damage = self:permanent_damage_taken()

	if max_health <= 0 then
		return true
	end

	return permanent_damage / max_health > 1 / num_wounds
end

PlayerHuskHealthExtension.can_heal_some_amount = function (self, heal_amount, heal_type, clamp_to_current_wound)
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

PlayerHuskHealthExtension.set_unkillable = function (self, should_be_unkillable)
	return
end

PlayerHuskHealthExtension.set_invulnerable = function (self, should_be_invulnerable)
	return
end

PlayerHuskHealthExtension.set_last_damaging_unit = function (self, last_damaging_unit, hit_zone_name, last_hit_was_critical)
	self._last_damaging_unit = last_damaging_unit
	self._last_hit_zone_name = hit_zone_name
	self._last_hit_was_critical = last_hit_was_critical
	self._was_hit_by_critical_hit_this_render_frame = self._was_hit_by_critical_hit_this_render_frame or last_hit_was_critical
end

PlayerHuskHealthExtension.last_damaging_unit = function (self)
	return self._last_damaging_unit
end

PlayerHuskHealthExtension.last_hit_zone_name = function (self)
	return self._last_hit_zone_name
end

PlayerHuskHealthExtension.last_hit_was_critical = function (self)
	return self._last_hit_was_critical
end

PlayerHuskHealthExtension.was_hit_by_critical_hit_this_render_frame = function (self)
	return self._was_hit_by_critical_hit_this_render_frame
end

PlayerHuskHealthExtension.kill = function (self)
	PlayerHuskHealthExtension.super.kill(self)
	Managers.event:trigger("unit_died", self._unit)

	HEALTH_ALIVE[self._unit] = nil
	self._is_dead = true
end

PlayerHuskHealthExtension.num_wounds = function (self)
	local permanent_damage = self:permanent_damage_taken()
	local max_wounds = self:max_wounds()
	local max_health = self:wound_max_health()
	local num_wounds = Health.calculate_num_segments(permanent_damage, max_health, max_wounds)

	return num_wounds
end

PlayerHuskHealthExtension.wound_max_health = function (self)
	if self._is_knocked_down then
		return self:max_health()
	end

	return self._wound_max_health
end

PlayerHuskHealthExtension.max_wounds = function (self)
	return self._max_wounds
end

implements(PlayerHuskHealthExtension, HealthExtensionInterface)

return PlayerHuskHealthExtension
