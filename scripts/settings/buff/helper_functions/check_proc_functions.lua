-- chunkname: @scripts/settings/buff/helper_functions/check_proc_functions.lua

local AttackSettings = require("scripts/settings/damage/attack_settings")
local Breed = require("scripts/utilities/breed")
local Breeds = require("scripts/settings/breed/breeds")
local ConditionalFunctions = require("scripts/settings/buff/helper_functions/conditional_functions")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local MinionState = require("scripts/utilities/minion_state")
local Sprint = require("scripts/extension_systems/character_state_machine/character_states/utilities/sprint")
local Dodge = require("scripts/extension_systems/character_state_machine/character_states/utilities/dodge")
local Toughness = require("scripts/utilities/toughness/toughness")
local attack_results = AttackSettings.attack_results
local stagger_results = AttackSettings.stagger_results
local attack_types = AttackSettings.attack_types
local damage_types = DamageSettings.damage_types
local CLOSE_RANGE_RANGED_SQUARED = DamageSettings.ranged_close_squared
local CheckProcFunctions = {}
local _is_within_close_distance

CheckProcFunctions.all = function (...)
	local conditions = {
		...,
	}

	return function (...)
		for i = 1, #conditions do
			if not conditions[i](...) then
				return false
			end
		end

		return true
	end
end

CheckProcFunctions.any = function (...)
	local conditions = {
		...,
	}

	return function (...)
		for i = 1, #conditions do
			if conditions[i](...) then
				return true
			end
		end

		return false
	end
end

CheckProcFunctions.always = function (params, template_data, template_context, t)
	return true
end

CheckProcFunctions.never = function (params, template_data, template_context, t)
	return false
end

CheckProcFunctions.on_kill = function (params, template_data, template_context, t)
	if params.attack_result ~= attack_results.died then
		return false
	end

	return true
end

CheckProcFunctions.on_one_hit_kill = function (params, template_data, template_context, t)
	if params.attack_result ~= attack_results.died then
		return false
	end

	return params.one_hit_kill
end

CheckProcFunctions.on_non_kill = function (params, template_data, template_context, t)
	if params.attack_result == attack_results.died then
		return false
	end

	return true
end

CheckProcFunctions.on_weakspot_kill = function (params, template_data, template_context, t)
	if params.attack_result ~= attack_results.died then
		return false
	end

	if not params.hit_weakspot then
		return false
	end

	return true
end

CheckProcFunctions.on_elite_kill = function (params, template_data, template_context, t)
	if params.attack_result ~= attack_results.died then
		return false
	end

	if not params.tags or not params.tags.elite then
		return false
	end

	return true
end

CheckProcFunctions.on_special_kill = function (params, template_data, template_context, t)
	if params.attack_result ~= attack_results.died then
		return false
	end

	if not params.tags or not params.tags.special then
		return false
	end

	return true
end

CheckProcFunctions.on_elite_or_special_kill = function (params, template_data, template_context, t)
	if params.attack_result ~= attack_results.died then
		return false
	end

	if not params.tags then
		return false
	end

	if not params.tags.elite and not params.tags.special then
		return false
	end

	return true
end

CheckProcFunctions.on_elite_or_special_hit = function (params, template_data, template_context, t)
	if not params.tags then
		return false
	end

	if not params.tags.elite and not params.tags.special then
		return false
	end

	return true
end

CheckProcFunctions.on_elite_or_special_or_monster_hit = function (params, template_data, template_context, t)
	if not params.tags then
		return false
	end

	if not params.tags.elite and not params.tags.special and not params.tags.monster then
		return false
	end

	return true
end

CheckProcFunctions.on_monster_or_captain_hit = function (params, template_data, template_context, t)
	local breed_tags = params.tags

	if not breed_tags or not breed_tags.monster and not breed_tags.captain and not breed_tags.cultist_captain then
		return false
	end

	return true
end

CheckProcFunctions.on_elite_or_monster_or_captain_hit = function (params, template_data, template_context, t)
	local breed_tags = params.tags

	if not breed_tags or not params.tags.elite and not breed_tags.monster and not breed_tags.captain and not breed_tags.cultist_captain then
		return false
	end

	return true
end

CheckProcFunctions.on_ranged_enemy_killed = function (params, template_data, template_context, t)
	if params.attack_result ~= attack_results.died then
		return false
	end

	if not params.tags then
		return false
	end

	if not params.tags.far then
		return false
	end

	return true
end

CheckProcFunctions.on_elite_or_special_minion_death = function (params, template_data, template_context, t)
	if not params.tags then
		return false
	end

	if not params.tags.elite and not params.tags.special then
		return false
	end

	return true
end

CheckProcFunctions.on_elite_or_special_melee_kill = function (params, template_data, template_context, t)
	return CheckProcFunctions.on_melee_kill(params, template_data, template_context, t) and CheckProcFunctions.on_elite_or_special_kill(params, template_data, template_context, t)
end

CheckProcFunctions.on_elite_or_special_ranged_kill = function (params, template_data, template_context, t)
	return CheckProcFunctions.on_ranged_kill(params, template_data, template_context, t) and CheckProcFunctions.on_elite_or_special_kill(params, template_data, template_context, t)
end

CheckProcFunctions.on_ranged_kill = function (params, template_data, template_context, t)
	if params.attack_result ~= attack_results.died then
		return false
	end

	local is_ranged_attack = params.attack_type == attack_types.ranged or params.damage_profile and params.damage_profile.count_as_ranged_attack

	return is_ranged_attack
end

CheckProcFunctions.on_melee_kill = function (params, template_data, template_context, t)
	if params.attack_result ~= attack_results.died then
		return false
	end

	if params.attack_type ~= attack_types.melee then
		return false
	end

	return true
end

CheckProcFunctions.on_sticky_kill = function (params, template_data, template_context, t)
	local sticky = params.sticky_attack

	if not sticky then
		return false
	end

	if params.attack_result ~= attack_results.died then
		return false
	end

	return true
end

CheckProcFunctions.on_smite_attack = function (params, template_data, template_context, t)
	return params.damage_type == damage_types.smite
end

CheckProcFunctions.on_smite_kill = function (params, template_data, template_context, t)
	if params.damage_type ~= damage_types.smite then
		return false
	end

	if params.attack_result ~= attack_results.died then
		return false
	end

	return true
end

local warp_damage_types = DamageSettings.warp_damage_types

CheckProcFunctions.on_warp_kill = function (params, template_data, template_context, t)
	if params.attack_result ~= attack_results.died then
		return false
	end

	local damage_type = params.damage_type

	if warp_damage_types[damage_type] then
		return true
	end

	return false
end

CheckProcFunctions.on_non_warp_kill = function (params, template_data, template_context, t)
	if params.attack_result ~= attack_results.died then
		return false
	end

	local damage_type = params.damage_type

	if warp_damage_types[damage_type] then
		return false
	end

	return true
end

CheckProcFunctions.on_close_kill = function (params, template_data, template_context, t)
	if params.attack_result ~= attack_results.died then
		return false
	end

	return _is_within_close_distance(params, template_data, template_context, t)
end

CheckProcFunctions.on_ranged_close_kill = function (params, template_data, template_context, t)
	if params.attack_result ~= attack_results.died then
		return false
	end

	local is_ranged_attack = params.attack_type == attack_types.ranged or params.damage_profile and params.damage_profile.count_as_ranged_attack

	if not is_ranged_attack then
		return false
	end

	return _is_within_close_distance(params, template_data, template_context, t)
end

CheckProcFunctions.on_explosion_close_kill = function (params, template_data, template_context, t)
	if params.attack_result ~= attack_results.died then
		return false
	end

	if params.attack_type ~= attack_types.explosion then
		return false
	end

	return _is_within_close_distance(params, template_data, template_context, t)
end

CheckProcFunctions.on_block_broken = function (params, template_data, template_context, t)
	return params.block_broken
end

CheckProcFunctions.on_crit = function (params, template_data, template_context, t)
	return params.is_critical_strike
end

CheckProcFunctions.on_crit_ranged = function (params, template_data, template_context, t)
	local is_ranged_attack = params.attack_type == attack_types.ranged or params.damage_profile and params.damage_profile.count_as_ranged_attack

	return params.is_critical_strike and is_ranged_attack
end

CheckProcFunctions.on_crit_melee = function (params, template_data, template_context, t)
	local is_melee_attack = CheckProcFunctions.on_melee_hit(params, template_data, template_context, t)

	return params.is_critical_strike and is_melee_attack
end

CheckProcFunctions.on_crit_kills = function (params, template_data, template_context, t)
	return params.is_critical_strike and params.attack_result == attack_results.died
end

CheckProcFunctions.on_melee_non_crit = function (params, template_data, template_context, t)
	local is_melee_attack = CheckProcFunctions.on_melee_hit(params, template_data, template_context, t)

	return is_melee_attack and not CheckProcFunctions.on_crit(params, template_data, template_context, t)
end

CheckProcFunctions.on_ranged_hit = function (params, template_data, template_context, t)
	local is_ranged_attack = params.attack_type == attack_types.ranged or params.damage_profile and params.damage_profile.count_as_ranged_attack

	return is_ranged_attack
end

CheckProcFunctions.on_melee_hit = function (params, template_data, template_context, t)
	return params.attack_type == attack_types.melee
end

CheckProcFunctions.on_push_hit = function (params, template_data, template_context, t)
	return params.attack_type == attack_types.push
end

CheckProcFunctions.on_buff_hit = function (params, template_data, template_context, t)
	return params.attack_type == attack_types.buff
end

CheckProcFunctions.on_non_buff_hit = function (params, template_data, template_context, t)
	return not CheckProcFunctions.on_buff_hit(params, template_data, template_context, t)
end

CheckProcFunctions.on_melee_weapon_special_hit = function (params, template_data, template_context, t)
	return params.weapon_special and params.attack_type == attack_types.melee
end

CheckProcFunctions.on_melee_crit_hit = function (params, template_data, template_context, t)
	return params.is_critical_strike and params.attack_type == attack_types.melee
end

CheckProcFunctions.on_shout_hit = function (params, template_data, template_context, t)
	return params.attack_type == attack_types.shout
end

CheckProcFunctions.on_shout_crit_hit = function (params, template_data, template_context, t)
	return params.is_critical_strike and params.attack_type == attack_types.shout
end

CheckProcFunctions.on_warp_slice_crit_hit = function (params, template_data, template_context, t)
	return params.is_critical_strike and params.damage_profile and params.damage_profile.warp_slice
end

CheckProcFunctions.on_first_target_melee_hit = function (params, template_data, template_context, t)
	if not CheckProcFunctions.on_melee_hit(params, template_data, template_context, t) then
		return false
	end

	local target_number = params.target_number

	return target_number == 1
end

CheckProcFunctions.on_multiple_hit = function (params, template_data, template_context, t)
	local template_override_data = template_context.template_override_data
	local template = template_context.template
	local buff_data = template_override_data and template_override_data.buff_data or template_data.buff_data or template.buff_data
	local required_num_hits = buff_data.required_num_hits
	local target_number = params.target_number

	return target_number and required_num_hits <= target_number or false
end

CheckProcFunctions.on_multiple_melee_hit = function (params, template_data, template_context, t)
	return CheckProcFunctions.on_melee_hit(params, template_data, template_context, t) and CheckProcFunctions.on_multiple_hit(params, template_data, template_context, t)
end

CheckProcFunctions.on_ranged_crit_hit = function (params, template_data, template_context, t)
	local is_ranged_attack = params.attack_type == attack_types.ranged or params.damage_profile and params.damage_profile.count_as_ranged_attack

	return params.is_critical_strike and is_ranged_attack
end

CheckProcFunctions.on_explosion_hit = function (params, template_data, template_context, t)
	return params.attack_type == attack_types.explosion
end

CheckProcFunctions.on_heavy_hit = function (params, template_data, template_context, t)
	if params.is_heavy then
		return true
	end

	local melee_attack_strength = params.melee_attack_strength

	return melee_attack_strength and melee_attack_strength == "heavy"
end

CheckProcFunctions.on_heavy_attack_started = function (params, template_data, template_context, t)
	if params.is_heavy then
		return true
	end

	local melee_attack_strength = params.melee_attack_strength

	return melee_attack_strength and melee_attack_strength == "heavy"
end

CheckProcFunctions.on_sprinting = function (params, template_data, template_context, t)
	local unit_data_extension = ScriptUnit.extension(template_context.unit, "unit_data_system")
	local sprint_character_state_component = unit_data_extension:read_component("sprint_character_state")

	return Sprint.is_sprinting(sprint_character_state_component)
end

CheckProcFunctions.on_damaging_hit = function (params, template_data, template_context, t)
	return params.damage > 0
end

CheckProcFunctions.on_damaging_attack_result = function (params, template_data, template_context, t)
	return params.damage > 0 and params.attack_result == attack_results.damaged
end

CheckProcFunctions.on_weakspot_hit = function (params, template_data, template_context, t)
	return params.hit_weakspot
end

CheckProcFunctions.on_non_weakspot_hit = function (params, template_data, template_context, t)
	return not params.hit_weakspot
end

CheckProcFunctions.on_non_weakspot_hit_melee = function (params, template_data, template_context, t)
	return not params.hit_weakspot and params.attack_type == attack_types.melee
end

CheckProcFunctions.on_non_weakspot_hit_ranged = function (params, template_data, template_context, t)
	local is_ranged_attack = params.attack_type == attack_types.ranged or params.damage_profile and params.damage_profile.count_as_ranged_attack

	return not params.hit_weakspot and is_ranged_attack
end

CheckProcFunctions.on_weakspot_hit_melee = function (params, template_data, template_context, t)
	return params.hit_weakspot and params.attack_type == attack_types.melee
end

CheckProcFunctions.on_weakspot_hit_ranged = function (params, template_data, template_context, t)
	local is_ranged_attack = params.attack_type == attack_types.ranged or params.damage_profile and params.damage_profile.count_as_ranged_attack

	return params.hit_weakspot and is_ranged_attack
end

CheckProcFunctions.on_weakspot_crit = function (params, template_data, template_context, t)
	return params.hit_weakspot and params.is_critical_strike
end

CheckProcFunctions.on_ranged_weakspot_crit = function (params, template_data, template_context, t)
	local is_ranged_attack = params.attack_type == attack_types.ranged or params.damage_profile and params.damage_profile.count_as_ranged_attack

	return is_ranged_attack and params.hit_weakspot and params.is_critical_strike
end

CheckProcFunctions.on_melee_weakspot_crit = function (params, template_data, template_context, t)
	return params.hit_weakspot and params.is_critical_strike and params.attack_type == attack_types.melee
end

CheckProcFunctions.on_ranged_weakspot_kills = function (params, template_data, template_context, t)
	return CheckProcFunctions.on_weakspot_hit(params, template_data, template_context, t) and CheckProcFunctions.on_ranged_kill(params, template_data, template_context, t)
end

CheckProcFunctions.on_melee_weakspot_kills = function (params, template_data, template_context, t)
	return CheckProcFunctions.on_weakspot_hit(params, template_data, template_context, t) and CheckProcFunctions.on_melee_kill(params, template_data, template_context, t)
end

CheckProcFunctions.on_melee_backstab_kill = function (params, template_data, template_context, t)
	return CheckProcFunctions.is_backstab(params, template_data, template_context, t) and CheckProcFunctions.on_melee_kill(params, template_data, template_context, t)
end

CheckProcFunctions.on_alternative_fire_hit = function (params, template_data, template_context, t)
	return params.alternative_fire
end

CheckProcFunctions.on_ranged_hit_weakspot = function (params, template_data, template_context, t)
	local is_ranged_attack = params.attack_type == attack_types.ranged or params.damage_profile and params.damage_profile.count_as_ranged_attack

	return params.hit_weakspot and is_ranged_attack
end

CheckProcFunctions.on_stagger_hit = function (params, template_data, template_context, t)
	local attacked_unit = params.attacked_unit

	return MinionState.is_minion(attacked_unit) and MinionState.is_staggered(attacked_unit)
end

CheckProcFunctions.on_staggering_hit = function (params, template_data, template_context, t)
	local stagger_result = params.stagger_result

	if stagger_result == stagger_results.stagger then
		return true
	end

	local talent_extension = ScriptUnit.has_extension(template_context.unit, "talent_system")
	local melee_weakspot_count_as_staggered = talent_extension and talent_extension:has_special_rule("adamant_melee_weakspots_count_as_staggered")

	if melee_weakspot_count_as_staggered and CheckProcFunctions.on_weakspot_hit_melee(params, template_data, template_context, t) then
		return true
	end

	return false
end

CheckProcFunctions.on_staggered_kill = function (params, template_data, template_context, t)
	return template_context.is_server and params.was_staggered_before_attack
end

CheckProcFunctions.on_melee_stagger_hit = function (params, template_data, template_context, t)
	return CheckProcFunctions.on_melee_hit(params, template_data, template_context, t) and CheckProcFunctions.on_stagger_hit(params, template_data, template_context, t)
end

CheckProcFunctions.on_weapon_special_kill = function (params, template_data, template_context, t)
	return params.weapon_special and params.attack_result == attack_results.died
end

CheckProcFunctions.on_weapon_special_melee_stagger_hit = function (params, template_data, template_context, t)
	return CheckProcFunctions.on_melee_weapon_special_hit(params, template_data, template_context, t) and CheckProcFunctions.on_stagger_hit(params, template_data, template_context, t)
end

CheckProcFunctions.on_ranged_stagger_hit = function (params, template_data, template_context, t)
	return CheckProcFunctions.on_ranged_hit(params, template_data, template_context, t) and CheckProcFunctions.on_stagger_hit(params, template_data, template_context, t)
end

CheckProcFunctions.on_chain_lightning_hit = function (params, template_data, template_context, t)
	return params.damage_type == damage_types.electrocution
end

CheckProcFunctions.on_shoot_hit_multiple = function (params, template_data, template_context, t)
	local template_override_data = template_context.template_override_data
	local template = template_context.template
	local buff_data = template_override_data and template_override_data.buff_data or template_data.buff_data or template.buff_data
	local required_num_hits = buff_data.required_num_hits

	return required_num_hits <= params.num_hit_units
end

CheckProcFunctions.on_explosion_hit_multiple = function (params, template_data, template_context, t)
	local template_override_data = template_context.template_override_data
	local template = template_context.template
	local buff_data = template_override_data and template_override_data.buff_data or template_data.buff_data or template.buff_data
	local required_num_hits = buff_data.required_num_hits

	return required_num_hits <= params.number_of_hit_units
end

CheckProcFunctions.on_hit_all_pellets_on_same = function (params, template_data, template_context, t)
	return params.hit_all_pellets_on_same
end

CheckProcFunctions.attacked_unit_is_minion = function (params, template_data, template_context, t)
	return MinionState.is_minion(params.attacked_unit)
end

CheckProcFunctions.attacked_unit_is_burning_minion = function (params, template_data, template_context, t)
	return MinionState.is_minion(params.attacked_unit) and MinionState.is_burning(params.attacked_unit)
end

CheckProcFunctions.is_weapon_special = function (params, template_data, template_context, t)
	return params.weapon_special
end

CheckProcFunctions.on_elite_hit = function (params, template_data, template_context, t)
	if not params.tags or not params.tags.elite then
		return false
	end

	return true
end

CheckProcFunctions.hit_has_charge_level = function (params, template_data, template_context, t)
	return params.charge_level ~= nil
end

CheckProcFunctions.attacker_is_my_companion = function (params, template_data, template_context, t)
	local breed_name = params.attack_instigator_unit_breed_name
	local breed = breed_name and Breeds[breed_name]
	local is_companion = Breed.is_companion(breed)

	if not is_companion then
		return false
	end

	local attack_instigator_unit = params.attack_instigator_unit
	local owner = Managers.state.player_unit_spawn:owner(attack_instigator_unit)

	if not owner then
		return false
	end

	local player_unit = owner.player_unit
	local unit = template_context.unit

	return player_unit == unit
end

CheckProcFunctions.would_die = function (params, template_data, template_context, t)
	local unit = template_context.unit
	local attacked_unit = params.attacked_unit

	if unit ~= attacked_unit then
		return false
	end

	local health_extension = ScriptUnit.extension(unit, "health_system")
	local damage = params.damage_amount
	local permanent_damage = params.permanent_damage
	local current_health = health_extension:current_health()
	local current_health_permanent = health_extension:current_health_permanent()
	local is_going_to_die = params.will_die or current_health <= 1 and (damage > 0 or current_health_permanent < permanent_damage)

	return is_going_to_die
end

CheckProcFunctions.check_item_slot = function (params, template_data, template_context, t)
	local item_slot_name = template_context.item_slot_name

	if not item_slot_name then
		return true
	end

	local attack_item_slot_origin = params.item_slot_origin

	if attack_item_slot_origin then
		local is_slot_active = attack_item_slot_origin == item_slot_name

		return is_slot_active
	end

	local attack_instigator_unit = params.attack_instigator_unit
	local is_instegator_alive = attack_instigator_unit and ALIVE[attack_instigator_unit]
	local projectile_damage_extension = is_instegator_alive and ScriptUnit.has_extension(attack_instigator_unit, "projectile_damage_system")

	if not projectile_damage_extension then
		return ConditionalFunctions.is_item_slot_wielded(template_data, template_context)
	end

	local projectile_origin_item_slot = projectile_damage_extension:origin_item_slot()
	local is_slot_active = projectile_origin_item_slot == item_slot_name

	return is_slot_active
end

CheckProcFunctions.on_melee_and_check_item_slot = function (params, template_data, template_context, t)
	return CheckProcFunctions.on_melee_hit(params, template_data, template_context, t) and CheckProcFunctions.check_item_slot(params, template_data, template_context, t)
end

CheckProcFunctions.on_ranged_and_check_item_slot = function (params, template_data, template_context, t)
	return CheckProcFunctions.on_ranged_hit(params, template_data, template_context, t) and CheckProcFunctions.check_item_slot(params, template_data, template_context, t)
end

CheckProcFunctions.on_explosion_and_check_item_slot = function (params, template_data, template_context, t)
	return CheckProcFunctions.on_explosion_hit(params, template_data, template_context, t) and CheckProcFunctions.check_item_slot(params, template_data, template_context, t)
end

CheckProcFunctions.is_weapon_special_active = function (params, template_data, template_context, t)
	return params.is_weapon_special_active
end

CheckProcFunctions.on_continues_fire_full_auto = function (params, template_data, template_context, t)
	return params.num_shots_fired > 1
end

CheckProcFunctions.on_continues_fire_semi_automatic = function (params, template_data, template_context, t)
	return params.combo_count > 1
end

CheckProcFunctions.on_melee_parry_kill = function (params, template_data, template_context, t)
	return params.attack_type == attack_types.melee and params.weapon_special
end

CheckProcFunctions.on_item_match = function (params, template_data, template_context, t)
	local attacking_item_name = params.attacking_item and params.attacking_item.name
	local buff_item_name = template_context.item and template_context.item.name
	local is_match = attacking_item_name == buff_item_name

	return is_match
end

CheckProcFunctions.at_max_stacks = function (params, template_data, template_context, t)
	return (template_context.stack_count or 0) >= (template_context.template.max_stacks or 1)
end

CheckProcFunctions.is_backstab = function (params, template_data, template_context, t)
	return params.is_backstab
end

CheckProcFunctions.is_damaging_backstab = function (params, template_data, template_context, t)
	return params.is_backstab and (params.damage and params.damage > 0 or params.actual_damage_dealt and params.actual_damage_dealt > 0)
end

CheckProcFunctions.can_restore_dodges = function (params, template_data, template_context, t)
	local unit = template_context.unit
	local unit_data_extension = ScriptUnit.has_extension(unit, "unit_data_system")

	return not Dodge.effective_dodges_have_reset(unit_data_extension)
end

CheckProcFunctions.on_bleeding_buff_added = function (params, template_data, template_context, t)
	return params.template_name == "bleed"
end

CheckProcFunctions.is_self = function (params, template_data, template_context, t)
	return params.unit == template_context.unit
end

CheckProcFunctions.has_toughness = function (params, template_data, template_context, t)
	return Toughness.current_toughness_percent(template_context.unit) > 0
end

CheckProcFunctions.combine = function (...)
	local functions = {
		...,
	}
	local num_functions = #functions

	return function (params, template_data, template_context, t)
		for i = 1, num_functions do
			if not functions[i](params, template_data, template_context, t) then
				return false
			end
		end

		return true
	end
end

function _is_within_close_distance(params, template_data, template_context, t)
	local hit_world_position_box = params.hit_world_position
	local hit_world_position = hit_world_position_box and hit_world_position_box:unbox()

	if not hit_world_position then
		return false
	end

	local attacking_unit = params.attacking_unit
	local close_range_squared = CLOSE_RANGE_RANGED_SQUARED
	local attacking_pos = POSITION_LOOKUP[attacking_unit] or Unit.world_position(attacking_unit, 1)
	local distance_squared = Vector3.distance_squared(hit_world_position, attacking_pos)
	local is_within_distance = distance_squared <= close_range_squared

	return is_within_distance
end

return CheckProcFunctions
