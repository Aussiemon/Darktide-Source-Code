-- chunkname: @scripts/extension_systems/weapon/actions/action_dauntless_whip.lua

require("scripts/extension_systems/weapon/actions/action_ability_base")

local ActionUtility = require("scripts/extension_systems/weapon/actions/utilities/action_utility")
local Attack = require("scripts/utilities/attack/attack")
local BuffSettings = require("scripts/settings/buff/buff_settings")
local HitZone = require("scripts/utilities/attack/hit_zone")
local HordesBuffsData = require("scripts/settings/buff/hordes_buffs/hordes_buffs_data")
local PlayerVoiceGrunts = require("scripts/utilities/player_voice_grunts")
local PowerLevelSettings = require("scripts/settings/damage/power_level_settings")
local SpecialRulesSettings = require("scripts/settings/ability/special_rules_settings")
local TalentSettings = require("scripts/settings/talent/talent_settings")
local Toughness = require("scripts/utilities/toughness/toughness")
local talent_settings = TalentSettings.dauntless
local DEFAULT_POWER_LEVEL = PowerLevelSettings.default_power_level
local CLOSE_RANGE = 9
local IMPACT_VFX_HIT_ZONES = {
	"head",
	"torso",
	"upper_left_arm",
	"upper_right_arm",
	"lower_left_arm",
	"lower_right_arm",
	"upper_left_leg",
	"upper_right_leg",
}
local buff_keywords = BuffSettings.keywords
local proc_events = BuffSettings.proc_events
local special_rules = SpecialRulesSettings.special_rules
local talent_settings_whip = talent_settings.abilities.whip
local ActionDauntlessWhip = class("ActionDauntlessWhip", "ActionAbilityBase")
local broadphase_results = {}
local external_properties = {}

ActionDauntlessWhip.init = function (self, action_context, action_params, action_settings)
	ActionDauntlessWhip.super.init(self, action_context, action_params, action_settings)

	local unit_data_extension = action_context.unit_data_extension

	self._weapon_action_component = unit_data_extension:read_component("weapon_action")
	self._unit_data_extension = unit_data_extension
	self._combat_ability_component = unit_data_extension:write_component("combat_ability")
	self._talent_resource_component = unit_data_extension:read_component("talent_resource")
	self._action_settings = action_settings
	self._total_hits = {}
	self._hit_angles = {}
	self._current_angle_traveled = 0
	self._attack_direction = Vector3Box(Vector3.zero())
end

ActionDauntlessWhip.start = function (self, action_settings, t, time_scale, action_start_params)
	ActionDauntlessWhip.super.start(self, action_settings, t, time_scale, action_start_params)

	local player_unit = self._player_unit
	local rotation_1p = self._first_person_component.rotation
	local shout_directions = {
		forward = Vector3.normalize(Vector3.flat(Quaternion.forward(rotation_1p))),
		backward = Vector3.normalize(Vector3.flat(-Quaternion.forward(rotation_1p))),
		left = Vector3.normalize(Vector3.flat(-Quaternion.right(rotation_1p))),
		right = Vector3.normalize(Vector3.flat(Quaternion.right(rotation_1p))),
	}
	local attack_directions = {
		forward = Vector3.normalize(Vector3.flat(Quaternion.forward(rotation_1p))),
		backward = Vector3.normalize(Vector3.flat(-Quaternion.forward(rotation_1p))),
		left = Vector3.normalize(Vector3.flat(-Quaternion.right(rotation_1p))),
		right = Vector3.normalize(Vector3.flat(Quaternion.right(rotation_1p))),
	}
	local shout_direction = shout_directions[action_settings.shout_direction]
	local attack_direction = attack_directions[action_settings.attack_direction]
	local talent_extension = ScriptUnit.has_extension(player_unit, "talent_system")
	local has_ally_hit_by_whip = talent_extension and talent_extension:has_special_rule(special_rules.dauntless_ally_hit_by_whip)
	local has_shocked_upgrade = talent_extension and talent_extension:has_special_rule(special_rules.dauntless_ability_whip_shocked_upgrade)
	local has_rending_upgrade = talent_extension and talent_extension:has_special_rule(special_rules.dauntless_ability_whip_brittleness)
	local has_holy_upgrade = talent_extension and talent_extension:has_special_rule(special_rules.dauntless_ability_whip_holy_debuff)
	local has_focused_attacks = talent_extension and talent_extension:has_special_rule(special_rules.dauntless_ability_whip_focused_attacks)
	local has_replenish_toughness = talent_extension and talent_extension:has_special_rule(special_rules.dauntless_ability_whip_replenish_toughness)

	self._has_replenish_toughness = has_replenish_toughness

	local buff_extension = ScriptUnit.has_extension(player_unit, "buff_system")

	self._has_faith_replenish_per_hit_keyword = buff_extension and buff_extension:has_keyword(buff_keywords.dauntless_whip_replenish_faith_per_hit)
	self._faith_replenished_amount_per_hit = HordesBuffsData.hordes_buff_dauntless_whip_replenish_faith_on_hit.buff_stats.faith_amount.value
	self._faith_replenished_from_hits = false

	local shocking_talent_settings = talent_settings_whip.shocking
	local shocking_distance = shocking_talent_settings.distance
	local shocking_distance_squared = shocking_distance * shocking_distance

	self._shout_direction = Vector3Box(shout_direction)
	self._attack_direction = Vector3Box(attack_direction)
	self._forward_direction = Vector3Box(attack_directions.forward)
	self._current_angle_traveled = 0
	self._finished = false
	self._shout_range = action_settings.shout_range
	self._combat_ability_component.active = true
	self._num_hits = 0
	self._shocked_distance_squared = shocking_distance_squared

	local shocked_buff_template_upgraded = has_shocked_upgrade and action_settings.shocked_buff_template_upgraded
	local rending_buff_template = has_rending_upgrade and action_settings.rending_buff_template
	local holy_buff_template = has_holy_upgrade and action_settings.holy_buff_template
	local focused_attacks_buff_template = has_focused_attacks and action_settings.focused_attacks_buff_template

	self._buff_to_apply = shocked_buff_template_upgraded or rending_buff_template or holy_buff_template or focused_attacks_buff_template or action_settings.shocked_buff_template
	self._stacks_to_apply = has_rending_upgrade and talent_settings.abilities.whip_rending.stacks or has_holy_upgrade and talent_settings.abilities.whip_holy.stacks or has_focused_attacks and talent_settings.abilities.whip_focused_attacks.stacks or has_shocked_upgrade and talent_settings.abilities.whip_shock_upgrade.stacks or shocking_talent_settings.stacks
	self._has_ally_hit_by_whip = has_ally_hit_by_whip

	local focused_attack_settings = action_settings.focused_attack
	local anim = has_focused_attacks and focused_attack_settings.anim or action_settings.anim
	local anim_3p = has_focused_attacks and focused_attack_settings.anim_3p or action_settings.anim_3p

	if anim then
		self:trigger_anim_event(anim, anim_3p)
	end

	PlayerVoiceGrunts.trigger_voice("attack_whip_vce", self._visual_loadout_extension, self._fx_extension, false)

	if not self._is_server then
		return
	end

	self._shout_performed = false
end

ActionDauntlessWhip.fixed_update = function (self, dt, t, time_in_action)
	if self._finished then
		return
	end

	local player_unit = self._player_unit
	local talent_extension = ScriptUnit.has_extension(player_unit, "talent_system")
	local has_focused_attacks = talent_extension and talent_extension:has_special_rule(special_rules.dauntless_ability_whip_focused_attacks)
	local action_settings = self._action_settings
	local focused_attack_settings = action_settings.focused_attack
	local shout_dot = has_focused_attacks and focused_attack_settings.shout_dot or action_settings.shout_dot

	if self._is_server and not self._shout_performed and ActionUtility.is_within_trigger_time(time_in_action, dt, action_settings.shout_time) then
		self._shout_performed = true

		local side_system = Managers.state.extension:system("side_system")
		local side = side_system.side_by_unit[player_unit]
		local target_enemies = action_settings.target_enemies
		local target_allies = self._has_ally_hit_by_whip

		self:_handle_targets(action_settings, side, t, target_enemies, target_allies, has_focused_attacks, shout_dot)
		self:_play_sfx("ability_shout")

		if action_settings.vfx then
			local particle_name = action_settings.vfx
			local locomotion_component = self._locomotion_component
			local locomotion_position = locomotion_component.position
			local position = locomotion_position + Vector3.up()
			local rotation = self._first_person_component.rotation

			self._fx_extension:spawn_particles(particle_name, position, rotation)
		end

		local param_table = self._buff_extension:request_proc_event_param_table()

		if param_table then
			param_table.unit = self._player_unit
			param_table.ability_cost = self._ability_cost_at_start
			param_table.remaining_ability_charges_before_use = self._remaining_ability_charges_before_use_at_start

			self._buff_extension:add_proc_event(proc_events.on_combat_ability, param_table)
		end
	end

	local sweep_right_to_left = action_settings.attack_direction == "left"
	local current_angle_traveled = self._current_angle_traveled
	local total_hits = self._total_hits
	local hit_angles = self._hit_angles
	local damage_profile = self._damage_profile
	local power_level = self._power_level
	local damage_type = self._damage_type
	local attack_type = self._attack_type
	local attack_direction = self._attack_direction:unbox()
	local shout_range = self._shout_range
	local shocked_distance_squared = self._shocked_distance_squared
	local half_angle = math.acos(shout_dot)
	local total_time = has_focused_attacks and focused_attack_settings.total_time or action_settings.total_time
	local wave_time = has_focused_attacks and focused_attack_settings.wave_time or action_settings.wave_time or total_time * 0.01
	local horizontal_speed = half_angle * 2 / wave_time

	for unit, distance in pairs(total_hits) do
		local hit_angle = hit_angles[unit]

		hit_angle = sweep_right_to_left and hit_angle or half_angle * 2 - hit_angle

		if not HEALTH_ALIVE[unit] then
			total_hits[unit] = nil
			hit_angles[unit] = nil
		elseif hit_angle <= current_angle_traveled then
			local hit_zone_name = "torso"
			local actual_distance = math.sqrt(distance)
			local min_range = 0.15 * shout_range
			local scale_factor = 1 - (math.max(actual_distance, min_range) - min_range) / (shout_range - min_range)
			local power_level_min = power_level / 4
			local power_level_max = power_level
			local scaled_power_level = math.lerp(power_level_min, power_level_max, math.easeInCubic(scale_factor))
			local actual_distance_normalized = math.normalize_01(actual_distance, min_range, shout_range)
			local attack_direction_close = attack_direction
			local attack_direction_far = self._forward_direction:unbox()
			local final_attack_direction = Vector3.lerp(attack_direction_close, attack_direction_far, actual_distance_normalized)
			local actors = HitZone.get_actor_names(unit, hit_zone_name)
			local hit_actor_name = actors and actors[1]
			local hit_actor = hit_actor_name and Unit.actor(unit, hit_actor_name)
			local hit_world_position = hit_actor and Unit.world_position(unit, Actor.node(hit_actor)) or POSITION_LOOKUP[unit]

			Attack.execute(unit, damage_profile, "attack_direction", final_attack_direction, "power_level", scaled_power_level, "hit_zone_name", hit_zone_name, "hit_actor", hit_actor, "hit_world_position", hit_world_position, "damage_type", damage_type, "attack_type", attack_type, "attacking_unit", player_unit)

			local vfx_hit_zone_name = IMPACT_VFX_HIT_ZONES[math.random(1, #IMPACT_VFX_HIT_ZONES)]
			local vfx_actors = HitZone.get_actor_names(unit, vfx_hit_zone_name) or actors
			local vfx_actor_name = vfx_actors and vfx_actors[math.random(1, #vfx_actors)]
			local vfx_actor = vfx_actor_name and Unit.actor(unit, vfx_actor_name)
			local vfx_world_position = vfx_actor and Unit.world_position(unit, Actor.node(vfx_actor)) or hit_world_position
			local impact_vfx_position = vfx_world_position - final_attack_direction * 0.35
			local impact_vfx_on_enemies = action_settings.impact_vfx_on_enemies

			self._fx_extension:spawn_particles(impact_vfx_on_enemies, impact_vfx_position, Quaternion.look(final_attack_direction), nil, nil, nil, true)

			if distance <= shocked_distance_squared then
				local enemy_buff_extension = ScriptUnit.extension(unit, "buff_system")
				local buff_template = self._buff_to_apply
				local stacks_to_apply = self._stacks_to_apply or 1

				if enemy_buff_extension and buff_template then
					enemy_buff_extension:add_internally_controlled_buff_with_stacks(buff_template, stacks_to_apply, t, "owner_unit", player_unit)
				end
			end

			total_hits[unit] = nil
			hit_angles[unit] = nil
		end
	end

	if current_angle_traveled >= half_angle * 2 then
		self._finished = true

		if self._num_hits > 0 and self._has_faith_replenish_per_hit_keyword and not self._faith_replenished_from_hits then
			self._ability_extension:restore_ability_resource("combat_ability", self._num_hits * self._faith_replenished_amount_per_hit)

			self._faith_replenished_from_hits = false
		end
	end

	self._current_angle_traveled = math.min(current_angle_traveled + horizontal_speed * dt, half_angle * 2)
end

ActionDauntlessWhip.finish = function (self, reason, data, t, time_in_action, action_settings)
	ActionDauntlessWhip.super.finish(self, reason, data, t, time_in_action)

	local wwise_state = action_settings.wwise_state

	if wwise_state then
		Wwise.set_state(wwise_state.group, wwise_state.off_state)
	end

	if self._num_hits > 0 and self._has_faith_replenish_per_hit_keyword and not self._faith_replenished_from_hits then
		self._ability_extension:restore_ability_resource("combat_ability", self._num_hits * self._faith_replenished_amount_per_hit)

		self._faith_replenished_from_hits = false
	end

	if self._is_server and self._has_replenish_toughness and self._num_hits > 0 then
		local replenish_settings = talent_settings.abilities.whip_replenish_toughness
		local toughness_percent = math.min(self._num_hits * replenish_settings.toughness_percent_per_hit, replenish_settings.max_toughness_percent)

		Toughness.replenish_percentage(self._player_unit, toughness_percent, false, "dauntless_whip")
	end

	self._combat_ability_component.active = false

	table.clear(self._total_hits)
	table.clear(self._hit_angles)
end

local function _ally_hit_by_shout(action_settings, ally_unit, t)
	local ally_buff_extension = ally_unit and ScriptUnit.has_extension(ally_unit, "buff_system")
	local ally_hit_by_shout_buff_template = action_settings.ally_hit_by_shout_buff_template

	if ally_buff_extension and ally_hit_by_shout_buff_template then
		ally_buff_extension:add_internally_controlled_buff(ally_hit_by_shout_buff_template, t)
	end
end

ActionDauntlessWhip._handle_targets = function (self, action_settings, side, t, target_enemies, target_allies, has_focused_attacks, shout_dot)
	local enemy_side_names = side:relation_side_names("enemy")
	local ally_side_name = side:name()
	local locomotion_component = self._locomotion_component
	local locomotion_position = locomotion_component.position
	local player_unit = self._player_unit
	local player_position = locomotion_position
	local player_rotation = locomotion_component.rotation
	local broadphase_system = Managers.state.extension:system("broadphase_system")
	local broadphase = broadphase_system.broadphase
	local focused_attack_settings = action_settings.focused_attack
	local damage_type = has_focused_attacks and focused_attack_settings.damage_type or action_settings.damage_type
	local attack_type = has_focused_attacks and focused_attack_settings.attack_type or action_settings.attack_type
	local power_level = has_focused_attacks and focused_attack_settings.power_level or action_settings.power_level or DEFAULT_POWER_LEVEL
	local damage_profile = has_focused_attacks and focused_attack_settings.damage_profile or action_settings.damage_profile
	local shout_range = has_focused_attacks and focused_attack_settings.shout_range or action_settings.shout_range

	self._damage_type = damage_type
	self._attack_type = attack_type
	self._power_level = power_level
	self._damage_profile = damage_profile

	local shout_direction = self._shout_direction:unbox()
	local total_hits = self._total_hits
	local hit_angles = self._hit_angles
	local allies_hit = {}
	local half_angle = math.acos(shout_dot)
	local up = Vector3.up()
	local left_direction = Quaternion.rotate(Quaternion(up, half_angle), shout_direction)
	local right_direction = Quaternion.rotate(Quaternion(up, -half_angle), shout_direction)
	local origin = player_position + up * 0.25
	local range = shout_range / 2
	local position = player_position + shout_direction * range
	local fx_extension = self._fx_extension

	table.clear(external_properties)

	if target_enemies then
		local num_hits_enemies = broadphase.query(broadphase, position, range, broadphase_results, enemy_side_names)

		for ii = 1, num_hits_enemies do
			local enemy_unit = broadphase_results[ii]
			local enemy_unit_position = POSITION_LOOKUP[enemy_unit]
			local distance_squared = Vector3.distance_squared(enemy_unit_position, player_position)
			local attack_direction = Vector3.normalize(Vector3.flat(enemy_unit_position - player_position))

			if Vector3.length_squared(attack_direction) == 0 then
				attack_direction = Quaternion.forward(player_rotation)
			end

			local dot = Vector3.dot(shout_direction, attack_direction)
			local is_valid_hit = shout_dot < dot

			if (shout_dot < dot or distance_squared < CLOSE_RANGE) and not total_hits[enemy_unit] then
				local player_to_enemy_direction = Vector3.normalize(Vector3.flat(enemy_unit_position - player_position))
				local angle_to_right_direction = math.acos(Vector3.dot(player_to_enemy_direction, right_direction))

				if is_valid_hit and not total_hits[enemy_unit] then
					self._num_hits = self._num_hits + 1
					total_hits[enemy_unit] = distance_squared
					hit_angles[enemy_unit] = angle_to_right_direction

					local fx_actor = Unit.actor(enemy_unit, "j_hips")
					local fx_world_position = fx_actor and Unit.world_position(enemy_unit, Actor.node(fx_actor)) or enemy_unit_position + Vector3(0, 0, 1)
					local fx_position = fx_world_position - attack_direction * 0.35

					external_properties.target_type = "minion"

					fx_extension:trigger_gear_wwise_event_with_position("ability_shout_hit", external_properties, fx_position, true, true)
				end
			end
		end
	end

	if target_allies then
		local num_hits_allies = broadphase.query(broadphase, position, range, broadphase_results, ally_side_name)

		for ii = 1, num_hits_allies do
			local ally_unit = broadphase_results[ii]

			if ally_unit ~= player_unit then
				local ally_unit_position = POSITION_LOOKUP[ally_unit]
				local distance_squared = Vector3.distance_squared(ally_unit_position, player_position)
				local attack_direction = Vector3.normalize(Vector3.flat(ally_unit_position - player_position))

				if Vector3.length_squared(attack_direction) == 0 then
					attack_direction = Quaternion.forward(player_rotation)
				end

				local dot = Vector3.dot(shout_direction, attack_direction)

				if (shout_dot < dot or distance_squared < CLOSE_RANGE) and not allies_hit[ally_unit] then
					_ally_hit_by_shout(action_settings, ally_unit, t)

					allies_hit[ally_unit] = true

					local ally_player = HEALTH_ALIVE[ally_unit] and Managers.player:player_by_unit(ally_unit) or nil

					if ally_player then
						local fx_actor = Unit.actor(ally_unit, "j_hips")
						local fx_world_position = fx_actor and Unit.world_position(ally_unit, Actor.node(fx_actor)) or ally_unit_position + Vector3(0, 0, 1)
						local fx_position = fx_world_position - attack_direction * 0.35
						local impact_vfx_on_allies = action_settings.impact_vfx_on_allies
						local all_clients = false

						fx_extension:spawn_particles(impact_vfx_on_allies, fx_position, Quaternion.look(attack_direction), nil, nil, nil, all_clients, nil, ally_player)

						external_properties.target_type = "player"

						fx_extension:trigger_gear_wwise_event_with_position("ability_shout_hit", external_properties, fx_position, true, true)

						local hit_react_anim_1p = action_settings.ally_hit_reaction_anim_event
						local hit_react_anim_3p = action_settings.ally_hit_reaction_anim_event_3p
						local animation_extension = ScriptUnit.extension(ally_unit, "animation_system")

						if animation_extension then
							if hit_react_anim_1p then
								animation_extension:anim_event_1p(hit_react_anim_1p)
							end

							if hit_react_anim_3p then
								animation_extension:anim_event(hit_react_anim_3p)
							end
						end
					end
				end
			end
		end
	end
end

ActionDauntlessWhip._play_sfx = function (self, sfx_alias)
	local fx_extension = ScriptUnit.extension(self._player_unit, "fx_system")

	table.clear(external_properties)

	local ability_name = self._ability_extension:equipped_ability_name(self._ability_type)

	external_properties.ability_template = ability_name

	local source_name = "head"
	local sync_to_clients = true
	local include_client = true

	fx_extension:trigger_gear_wwise_event_with_source(sfx_alias, external_properties, source_name, sync_to_clients, include_client)
end

return ActionDauntlessWhip
