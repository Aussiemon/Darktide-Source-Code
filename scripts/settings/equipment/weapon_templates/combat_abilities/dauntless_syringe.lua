-- chunkname: @scripts/settings/equipment/weapon_templates/combat_abilities/dauntless_syringe.lua

local BaseTemplateSettings = require("scripts/settings/equipment/weapon_templates/base_template_settings")
local Breed = require("scripts/utilities/breed")
local BreedSettings = require("scripts/settings/breed/breed_settings")
local BuffSettings = require("scripts/settings/buff/buff_settings")
local DamageProfileTemplates = require("scripts/settings/damage/damage_profile_templates")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local FootstepIntervalsTemplates = require("scripts/settings/equipment/footstep/footstep_intervals_templates")
local HapticTriggerTemplates = require("scripts/settings/equipment/haptic_trigger_templates")
local Health = require("scripts/utilities/health")
local HordesBuffsData = require("scripts/settings/buff/hordes_buffs/hordes_buffs_data")
local LungeTemplates = require("scripts/settings/lunge/lunge_templates")
local PlayerAssistNotifications = require("scripts/utilities/player_assist_notifications")
local PlayerUnitStatus = require("scripts/utilities/attack/player_unit_status")
local PlayerCharacterConstants = require("scripts/settings/player_character/player_character_constants")
local SmartTargetingTemplates = require("scripts/settings/equipment/smart_targeting_templates")
local SpecialRulesSettings = require("scripts/settings/ability/special_rules_settings")
local TalentSettings = require("scripts/settings/talent/talent_settings")
local buff_keywords = BuffSettings.keywords
local wield_inputs = PlayerCharacterConstants.wield_inputs
local damage_types = DamageSettings.damage_types
local heal_types = DamageSettings.heal_types
local talent_settings = TalentSettings.dauntless
local special_rules = SpecialRulesSettings.special_rules
local MIN_DISTANCE_FOR_LUNGE = talent_settings.abilities.syringe.min_lunge_distance
local GROUP_HEAL_RANGE = talent_settings.abilities.syringe_group_heal.radius
local DEFAULT_GOLDEN_HEALTH_AMOUNT = talent_settings.abilities.syringe.golden_health_amount
local HORDES_SYRINGE_HEAL_TO_GOLDEN_HEALTH_RATION = HordesBuffsData.hordes_buff_dauntless_syringe_heals_corruption.buff_stats.heal_amount.value
local BROADPHASE_RESULTS = {}

local function _give_golden_health_to_unit(player_unit, target_unit, is_server, action_settings, golden_health_amount)
	if not is_server then
		return
	end

	local target_health_extension = ScriptUnit.has_extension(target_unit, "health_system")

	if not target_health_extension then
		return
	end

	local golden_health_amount_multiplier = 1
	local target_unit_data_extension = ScriptUnit.has_extension(target_unit, "unit_data_system")
	local character_state_component = target_unit_data_extension and target_unit_data_extension:read_component("character_state")

	if character_state_component then
		local assisted_state_input_component = target_unit_data_extension and target_unit_data_extension:write_component("assisted_state_input")

		if PlayerUnitStatus.requires_allied_interaction_help(character_state_component) and assisted_state_input_component then
			assisted_state_input_component.force_assist = true
			golden_health_amount_multiplier = talent_settings.abilities.syringe.percent_of_health_to_add_for_assisted_ally
		end
	end

	local amount_golden_health_given = target_health_extension:add_golden_health(golden_health_amount * golden_health_amount_multiplier)
	local fx_extension = ScriptUnit.extension(target_unit, "fx_system")
	local particle_name = "content/fx/particles/pocketables/syringe_dauntless_3p"

	fx_extension:spawn_unit_particles(particle_name, "hips", true, "destroy", nil, nil, nil, true)

	local assist_notification_type = action_settings.assist_notification_type

	if assist_notification_type and ALIVE[target_unit] then
		if action_settings.team_notification then
			PlayerAssistNotifications.show_team_notification(target_unit, player_unit, assist_notification_type)
		else
			PlayerAssistNotifications.show_notification(target_unit, player_unit, assist_notification_type)
		end
	end

	local buff_extension = ScriptUnit.has_extension(player_unit, "buff_system")
	local has_hordes_syringe_heals_keyword = buff_extension and buff_extension:has_keyword(buff_keywords.dauntless_syringe_heals_based_on_golden_health) or false

	if has_hordes_syringe_heals_keyword and amount_golden_health_given > 0 then
		Health.add(target_unit, amount_golden_health_given * HORDES_SYRINGE_HEAL_TO_GOLDEN_HEALTH_RATION, heal_types.buff_corruption_healing)
		Health.add(target_unit, amount_golden_health_given * HORDES_SYRINGE_HEAL_TO_GOLDEN_HEALTH_RATION, heal_types.buff)
	end

	local source_player = Managers.state.player_unit_spawn:owner(player_unit)

	if source_player then
		Managers.stats:record_private("hook_dauntless_syringe_total_heal", source_player, amount_golden_health_given)
	end
end

local function on_target_hit_func(player_unit, target_unit, is_server, action_settings)
	if not is_server then
		return
	end

	_give_golden_health_to_unit(player_unit, target_unit, is_server, action_settings, DEFAULT_GOLDEN_HEALTH_AMOUNT)

	local self_heal_multiplier = talent_settings.abilities.syringe.self_heal_multiplier

	if self_heal_multiplier then
		_give_golden_health_to_unit(player_unit, player_unit, is_server, action_settings, DEFAULT_GOLDEN_HEALTH_AMOUNT * self_heal_multiplier)
	end

	local talent_extension = ScriptUnit.extension(player_unit, "talent_system")
	local has_dauntless_syringe_cleanse = talent_extension:has_special_rule(special_rules.dauntless_syringe_cleanse)

	if has_dauntless_syringe_cleanse then
		local target_buff_extension = ScriptUnit.has_extension(target_unit, "buff_system")

		if target_buff_extension then
			local t = Managers.time:time("gameplay")

			target_buff_extension:add_internally_controlled_buff("dauntless_ability_syringe_cleanse", t, "owner_unit", player_unit)
		end
	end

	local has_dauntless_group_heal = talent_extension:has_special_rule(special_rules.dauntless_syringe_group_heal)

	if has_dauntless_group_heal then
		local broadphase_system = Managers.state.extension:system("broadphase_system")
		local broadphase = broadphase_system.broadphase
		local check_position = POSITION_LOOKUP[target_unit]
		local check_radius = GROUP_HEAL_RANGE
		local num_results = Broadphase.query(broadphase, check_position, check_radius, BROADPHASE_RESULTS, BreedSettings.types.player)

		for i = 1, num_results do
			local broadphase_unit = BROADPHASE_RESULTS[i]

			if broadphase_unit ~= player_unit and broadphase_unit ~= target_unit then
				local group_heal_multiplier = talent_settings.abilities.syringe_group_heal.group_heal_multiplier

				_give_golden_health_to_unit(player_unit, broadphase_unit, is_server, action_settings, DEFAULT_GOLDEN_HEALTH_AMOUNT * group_heal_multiplier)

				if has_dauntless_syringe_cleanse then
					local target_buff_extension = ScriptUnit.has_extension(broadphase_unit, "buff_system")
					local t = Managers.time:time("gameplay")

					target_buff_extension:add_internally_controlled_buff("dauntless_ability_syringe_cleanse", t, "owner_unit", player_unit)
				end
			end
		end
	end
end

local function validate_target_function(target, player_unit)
	local ability_extension = ScriptUnit.has_extension(player_unit, "ability_system")
	local ability_type = ability_extension and ability_extension:ability_type_by_ability_name("dauntless_syringe")
	local unit_data_extension = ScriptUnit.has_extension(target, "unit_data_system")
	local target_breed = unit_data_extension and unit_data_extension:breed()

	return HEALTH_ALIVE[target] and Breed.is_player(target_breed) and ability_extension and ability_extension:can_use_ability(ability_type)
end

local interrupt_to_select_aim = {
	ledge_vaulting = {
		input_name = "select_aim",
	},
	stunned = {
		input_name = "select_aim",
	},
	push = {
		input_name = "select_aim",
	},
}
local interrupt_to_attack_chain_end = {
	ledge_vaulting = {
		input_name = "attack_chain_end",
	},
	stunned = {
		input_name = "attack_chain_end",
	},
	push = {
		input_name = "attack_chain_end",
	},
}
local weapon_template = {}
local action_inputs = {
	lunge_start = {
		buffer_time = 0,
		input_sequence = nil,
	},
	use_close = {
		buffer_time = 0,
		input_sequence = nil,
	},
	select_aim = {
		buffer_time = 0,
		input_sequence = nil,
	},
	aim_start_close = {
		buffer_time = 0,
		input_sequence = nil,
	},
	aim_start_lunge = {
		buffer_time = 0,
		input_sequence = nil,
	},
	select_lunge_or_use = {
		buffer_time = 0,
		input_sequence = {
			{
				input = "action_one_pressed",
				value = true,
			},
		},
	},
	attack_chain_end = {
		buffer_time = 0,
		input_sequence = nil,
	},
	attack_push = {
		buffer_time = 0,
		clear_input_queue = true,
		input_sequence = {
			{
				input = "action_two_pressed",
				value = true,
			},
		},
	},
	wield = {
		buffer_time = 0,
		clear_input_queue = true,
		input_sequence = {
			{
				inputs = wield_inputs,
			},
		},
	},
	unwield_to_previous = {
		buffer_time = 0,
		input_sequence = nil,
	},
	unwield_to_previous_with_ability = {
		buffer_time = 0.2,
		clear_input_queue = true,
		input_sequence = {
			{
				input_alias = "wielded_input_pressed",
				value = true,
			},
		},
	},
	no_running_action_unwield_previous = {
		buffer_time = 0,
		input_sequence = nil,
	},
	inspect_start = {
		buffer_time = 0,
		input_sequence = {
			{
				input = "weapon_inspect_hold",
				value = true,
			},
			{
				duration = 0.2,
				input = "weapon_inspect_hold",
				value = true,
			},
		},
	},
	inspect_stop = {
		buffer_time = 0.02,
		input_sequence = {
			{
				input = "weapon_inspect_hold",
				value = false,
				time_window = math.huge,
			},
		},
	},
	inspect_alt_stop = {
		buffer_time = 0,
		input_sequence = {
			{
				hold_input = "weapon_inspect_hold",
				input = "action_two_pressed",
				value = true,
			},
		},
	},
	inspect_3p_start = {
		buffer_time = 0,
		input_sequence = {
			{
				hold_input = "weapon_inspect_hold",
				input = "action_two_pressed",
				value = true,
			},
		},
	},
	inspect_3p_stop = {
		buffer_time = 0,
		input_sequence = {
			{
				hold_input = "weapon_inspect_hold",
				input = "action_two_pressed",
				value = true,
			},
		},
	},
	inspect_stop_to_lunge_aim = {
		buffer_time = 0,
		input_sequence = nil,
	},
	inspect_stop_to_close_aim = {
		buffer_time = 0,
		input_sequence = nil,
	},
}
local use_syringe_hierarchy = {
	{
		input = "attack_chain_end",
		transition = "base",
	},
	{
		input = "select_aim",
		transition = "base",
	},
	{
		input = "unwield_to_previous",
		transition = "base",
	},
}
local lunge_hierarchy = {
	{
		input = "use_close",
		transition = use_syringe_hierarchy,
	},
	{
		input = "select_aim",
		transition = "base",
	},
	{
		input = "unwield_to_previous",
		transition = "base",
	},
}
local select_lunge_or_use_hierarchy = {
	{
		input = "lunge_start",
		transition = lunge_hierarchy,
	},
	{
		input = "use_close",
		transition = use_syringe_hierarchy,
	},
	{
		input = "attack_chain_end",
		transition = "base",
	},
	{
		input = "select_aim",
		transition = "base",
	},
	{
		input = "unwield_to_previous_with_ability",
		transition = "base",
	},
	{
		input = "wield",
		transition = "base",
	},
	{
		input = "unwield_to_previous",
		transition = "base",
	},
}
local attack_push_hierarchy = {
	{
		input = "attack_push",
		transition = "stay",
	},
	{
		input = "select_lunge_or_use",
		transition = select_lunge_or_use_hierarchy,
	},
	{
		input = "select_aim",
		transition = "base",
	},
	{
		input = "unwield_to_previous_with_ability",
		transition = "base",
	},
	{
		input = "wield",
		transition = "base",
	},
	{
		input = "unwield_to_previous",
		transition = "base",
	},
}
local aim_hierarchy = {
	{
		input = "select_aim",
		transition = "base",
	},
	{
		input = "select_lunge_or_use",
		transition = select_lunge_or_use_hierarchy,
	},
	{
		input = "attack_push",
		transition = attack_push_hierarchy,
	},
	{
		input = "unwield_to_previous_with_ability",
		transition = "base",
	},
	{
		input = "wield",
		transition = "base",
	},
	{
		input = "unwield_to_previous",
		transition = "base",
	},
	{
		input = "inspect_start",
		transition = {
			{
				input = "inspect_stop",
				transition = "base",
			},
			{
				input = "inspect_3p_start",
				transition = {
					{
						input = "inspect_3p_stop",
						transition = "previous",
					},
					{
						input = "inspect_stop",
						transition = "base",
					},
				},
			},
			{
				input = "unwield_to_previous_with_ability",
				transition = "base",
			},
			{
				input = "unwield_to_previous",
				transition = "base",
			},
		},
	},
}
local action_input_hierarchy = {
	{
		input = "select_aim",
		transition = {
			{
				input = "select_aim",
				transition = "stay",
			},
			{
				input = "aim_start_close",
				transition = aim_hierarchy,
			},
			{
				input = "aim_start_lunge",
				transition = aim_hierarchy,
			},
		},
	},
	{
		input = "attack_chain_end",
		transition = "base",
	},
	{
		input = "wield",
		transition = "base",
	},
	{
		input = "unwield_to_previous_with_ability",
		transition = "base",
	},
	{
		input = "unwield_to_previous",
		transition = "base",
	},
	{
		input = "no_running_action_unwield_previous",
		transition = "base",
	},
}

weapon_template.action_inputs = action_inputs
weapon_template.action_input_hierarchy = action_input_hierarchy
weapon_template.actions = {
	action_unwield = BaseTemplateSettings.generate_unwield_action({
		skip_ability_chain_action_check = true,
	}),
	action_unwield_to_previous = {
		allowed_during_sprint = true,
		kind = "unwield_to_previous",
		skip_ability_chain_action_check = true,
		start_input = "no_running_action_unwield_previous",
		total_time = 0,
		uninterruptible = true,
		allowed_chain_actions = {},
	},
	action_wield = {
		allowed_during_sprint = true,
		anim_event = "equip",
		kind = "wield",
		skip_ability_chain_action_check = true,
		sprint_ready_up_time = 0,
		total_time = 0.21,
		uninterruptible = true,
		conditional_state_to_action_input = {
			action_end = {
				input_name = "select_aim",
			},
		},
		finish_reason_to_action_input = {
			ledge_vaulting = {
				input_name = "unwield_to_previous",
			},
		},
		allowed_chain_actions = {
			select_aim = {
				action_name = "action_select_aim",
			},
			unwield_to_previous_with_ability = {
				action_name = "action_unwield_to_previous",
				chain_time = 0.2,
			},
			wield = BaseTemplateSettings.generate_wield_chain_actions({
				chain_time = 0.2,
			}),
			unwield_to_previous = {
				action_name = "action_unwield_to_previous",
			},
			attack_push = {
				action_name = "action_push",
			},
		},
		validate_target_func = validate_target_function,
	},
	action_push = {
		allowed_during_sprint = true,
		anim_event = "push",
		anim_event_3p = "attack_push",
		block_duration = 0.5,
		damage_time = 0.2,
		kind = "push",
		push_radius = 1.5,
		skip_ability_chain_action_check = true,
		start_input = "attack_push",
		total_time = 1,
		crosshair = {
			crosshair_type = "dot",
		},
		action_movement_curve = {
			{
				modifier = 1.4,
				t = 0.1,
			},
			{
				modifier = 0.5,
				t = 0.25,
			},
			{
				modifier = 0.5,
				t = 0.4,
			},
			{
				modifier = 1,
				t = 1,
			},
			start_modifier = 1.4,
		},
		inner_push_rad = math.pi * 0.1,
		outer_push_rad = math.pi * 0.2,
		inner_damage_profile = DamageProfileTemplates.default_push,
		inner_damage_type = damage_types.physical,
		outer_damage_profile = DamageProfileTemplates.light_push,
		outer_damage_type = damage_types.physical,
		haptic_trigger_template = HapticTriggerTemplates.ranged.none,
		validate_target_func = validate_target_function,
		finish_reason_to_action_input = interrupt_to_select_aim,
		conditional_state_to_action_input = {
			action_end = {
				input_name = "select_aim",
			},
		},
		allowed_chain_actions = {
			select_lunge_or_use = {
				action_name = "action_select_lunge_or_use",
				chain_time = 0.25,
			},
			attack_push = {
				action_name = "action_push",
				chain_time = 0.25,
			},
			select_aim = {
				action_name = "action_select_aim",
			},
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
		},
	},
	action_select_aim = {
		allowed_during_sprint = true,
		kind = "dummy",
		skip_ability_chain_action_check = true,
		start_input = nil,
		total_time = math.huge,
		finish_reason_to_action_input = interrupt_to_select_aim,
		conditional_state_to_action_input = {
			can_do_lunge = {
				input_name = "aim_start_lunge",
			},
			cannot_do_lunge = {
				input_name = "aim_start_close",
			},
		},
		allowed_chain_actions = {
			select_aim = {
				action_name = "action_select_aim",
			},
			aim_start_lunge = {
				action_name = "action_aim_lunge",
			},
			aim_start_close = {
				action_name = "action_aim_close",
			},
			attack_push = {
				action_name = "action_push",
			},
			unwield_to_previous_with_ability = {
				action_name = "action_unwield_to_previous",
			},
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			unwield_to_previous = {
				action_name = "action_unwield_to_previous",
			},
		},
		validate_target_func = validate_target_function,
	},
	action_aim_close = {
		allowed_during_sprint = true,
		kind = "target_ally",
		skip_ability_chain_action_check = true,
		start_input = nil,
		stop_input = nil,
		total_time = math.huge,
		validate_target_func = validate_target_function,
		smart_targeting_template = SmartTargetingTemplates.dauntless_syringe_target_ally_close,
		finish_reason_to_action_input = interrupt_to_select_aim,
		allowed_chain_actions = {
			select_aim = {
				action_name = "action_select_aim",
			},
			select_lunge_or_use = {
				action_name = "action_select_lunge_or_use",
			},
			attack_push = {
				action_name = "action_push",
			},
			unwield_to_previous_with_ability = {
				action_name = "action_unwield_to_previous",
			},
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			unwield_to_previous = {
				action_name = "action_unwield_to_previous",
			},
			inspect_start = {
				action_name = "action_inspect",
			},
		},
	},
	action_aim_lunge = {
		allowed_during_sprint = true,
		kind = "target_ally",
		skip_ability_chain_action_check = true,
		start_input = nil,
		stop_input = nil,
		total_time = math.huge,
		validate_target_func = validate_target_function,
		smart_targeting_template = SmartTargetingTemplates.dauntless_syringe_target_ally_lunge,
		finish_reason_to_action_input = interrupt_to_select_aim,
		allowed_chain_actions = {
			select_aim = {
				action_name = "action_select_aim",
			},
			select_lunge_or_use = {
				action_name = "action_select_lunge_or_use",
			},
			attack_push = {
				action_name = "action_push",
			},
			unwield_to_previous_with_ability = {
				action_name = "action_unwield_to_previous",
			},
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			unwield_to_previous = {
				action_name = "action_unwield_to_previous",
			},
			inspect_start = {
				action_name = "action_inspect",
			},
		},
	},
	action_select_lunge_or_use = {
		allowed_during_sprint = true,
		kind = "dummy",
		skip_ability_chain_action_check = true,
		start_input = nil,
		total_time = 0.1,
		finish_reason_to_action_input = interrupt_to_select_aim,
		validate_target_func = validate_target_function,
		min_distance_for_lunge = MIN_DISTANCE_FOR_LUNGE,
		conditional_state_to_action_input = {
			should_lunge_to_target_dauntless = {
				input_name = "lunge_start",
			},
			should_use_close_dauntless = {
				input_name = "use_close",
			},
			no_valid_dauntless_target = {
				input_name = "select_aim",
			},
		},
		allowed_chain_actions = {
			lunge_start = {
				action_name = "action_lunge_start",
			},
			use_close = {
				{
					action_name = "action_use_syringe",
				},
				{
					action_name = "action_unwield_to_previous",
				},
			},
			select_aim = {
				action_name = "action_select_aim",
			},
			attack_push = {
				action_name = "action_push",
			},
			unwield_to_previous_with_ability = {
				action_name = "action_unwield_to_previous",
			},
			wield = BaseTemplateSettings.generate_wield_chain_actions(),
			unwield_to_previous = {
				action_name = "action_unwield_to_previous",
			},
		},
	},
	action_lunge_start = {
		allowed_during_sprint = true,
		anim_event = "lunge_start",
		anim_event_3p = "no_anim",
		kind = "lunge_start_and_wait_for_end",
		max_distance_for_lunge_success = true,
		skip_ability_chain_action_check = true,
		start_input = nil,
		use_target_finder_as_lunge_target = true,
		total_time = math.huge,
		lunge_state_params = {
			lunge_template_name = LungeTemplates.dauntless_syringe.name,
		},
		running_action_state_to_action_input = {
			lunge_ended = {
				input_name = "use_close",
			},
			cancel = {
				input_name = "unwield_to_previous",
			},
		},
		finish_reason_to_action_input = interrupt_to_select_aim,
		allowed_chain_actions = {
			use_close = {
				{
					action_name = "action_use_syringe",
				},
				{
					action_name = "action_unwield_to_previous",
				},
			},
			select_aim = {
				action_name = "action_select_aim",
			},
			unwield_to_previous = {
				action_name = "action_unwield_to_previous",
			},
		},
	},
	action_use_syringe = {
		aim_ready_up_time = 0.4,
		allowed_during_sprint = true,
		assist_notification_type = "syringe_dauntless",
		buff_name = nil,
		consume_ability_usage_cost = true,
		exit_without_target = true,
		gear_sound_alias = "dauntless_ability_syringe",
		has_target_anim_event = "inject_syringe",
		has_target_anim_event_3p = "inject_syringe",
		hit_reaction_anim_event = "shake_light",
		hit_reaction_anim_event_3p = "hit_stun",
		hit_reaction_sound_event = "wwise/events/player/play_dauntless_ability_syringe_healed_by_ally",
		kind = "use_syringe",
		minimum_time = 0.8,
		prevent_sprint = true,
		remove_item_from_inventory = false,
		revive_ally_if_down = true,
		self_use = false,
		self_use_if_no_target = false,
		start_input = nil,
		team_notification = true,
		total_time = 0.4,
		uninterruptible = true,
		use_lunge_target = true,
		use_time = 0.1,
		vo_tag = "ability_chirurgeon_a",
		action_condition_func = function (_, condition_func_params)
			local lunge = condition_func_params.lunge_character_state_component
			local target_finder = condition_func_params.action_module_target_finder_component
			local lunge_target = lunge and lunge.lunge_target
			local target = lunge_target or target_finder and target_finder.target_unit_1
			local ability_extension = condition_func_params.ability_extension
			local ability_type = ability_extension:ability_type_by_ability_name("dauntless_syringe")
			local unit_data_extension = ScriptUnit.has_extension(target, "unit_data_system")
			local target_breed = unit_data_extension and unit_data_extension:breed()

			return HEALTH_ALIVE[target] and Breed.is_player(target_breed) and (lunge_target or ability_extension and ability_extension:can_use_ability(ability_type))
		end,
		action_movement_curve = {
			{
				modifier = 1.15,
				t = 0.1,
			},
			{
				modifier = 1,
				t = 0.2,
			},
			start_modifier = 1.3,
		},
		conditional_state_to_action_input = {
			action_end = {
				input_name = "attack_chain_end",
			},
		},
		running_action_state_to_action_input = {
			exit_without_target = {
				input_name = "select_aim",
			},
		},
		finish_reason_to_action_input = interrupt_to_attack_chain_end,
		allowed_chain_actions = {
			attack_chain_end = {
				action_name = "action_unwield_to_previous",
			},
			select_aim = {
				action_name = "action_select_aim",
			},
			unwield_to_previous = {
				action_name = "action_unwield_to_previous",
			},
		},
		validate_target_func = function (target)
			return HEALTH_ALIVE[target]
		end,
		on_target_hit_func = on_target_hit_func,
	},
	action_inspect = {
		anim_end_event = "inspect_end",
		anim_event = "inspect_start",
		kind = "inspect",
		lock_view = true,
		start_input = nil,
		stop_input = nil,
		total_time = math.huge,
		anim_event_func = function (action_settings, condition_func_params, is_chain_action, running_action)
			local previous_action_name = condition_func_params.weapon_action_component.previous_action_name

			if previous_action_name == "action_inspect_alt" then
				return "alt_inspect_stop"
			end

			return "inspect_start"
		end,
		crosshair = {
			crosshair_type = "inspect",
		},
		allowed_chain_actions = {
			inspect_stop = {
				action_name = "action_inspect_stop_transition",
			},
			inspect_3p_start = {
				action_name = "action_inspect_3p",
				chain_time = 0.75,
			},
		},
		haptic_trigger_template = HapticTriggerTemplates.ranged.none,
	},
	action_inspect_3p = BaseTemplateSettings.generate_inspect_3p_action(nil, "inspect_start"),
}
weapon_template.actions.action_inspect_3p.start_input = nil
weapon_template.actions.action_inspect_3p.stop_input = nil
weapon_template.actions.action_inspect_3p.allowed_chain_actions.inspect_stop = {
	action_name = "action_inspect_stop_transition",
}
weapon_template.actions.action_inspect_stop_transition = {
	allowed_during_sprint = true,
	kind = "dummy",
	skip_ability_chain_action_check = true,
	start_input = nil,
	total_time = 0.05,
	uninterruptible = true,
	conditional_state_to_action_input = {
		action_end = {
			input_name = "select_aim",
		},
	},
	allowed_chain_actions = {
		select_aim = {
			action_name = "action_select_aim",
		},
	},
}

table.add_missing(weapon_template.actions, BaseTemplateSettings.actions)

weapon_template.anim_state_machine_3p = "content/characters/player/human/third_person/animations/dauntless_syringe"
weapon_template.anim_state_machine_1p = "content/characters/player/human/first_person/animations/dauntless_syringe"
weapon_template.weapon_box = {
	0.15,
	0.65,
	0.15,
}
weapon_template.hud_configuration = {
	uses_ammunition = false,
	uses_overheat = false,
}
weapon_template.sprint_ready_up_time = 0.1
weapon_template.allowed_inputs_in_sprint = {
	combat_ability = true,
	select_lunge_or_use = true,
	wield = true,
}
weapon_template.max_first_person_anim_movement_speed = 5.8
weapon_template.damage_window_start_sweep_trail_offset = -0.45
weapon_template.damage_window_end_sweep_trail_offset = 0.15
weapon_template.ammo_template = "no_ammo"
weapon_template.fx_sources = {}
weapon_template.wieldable_slot_scripts = {
	"DauntlessSyringeEffects",
	"LungeAnimationCorrector",
}
weapon_template.not_scroll_wieldable = true
weapon_template.crosshair = {
	crosshair_type = "dot",
}
weapon_template.hit_marker_type = "center"
weapon_template.keywords = {
	"melee",
	"dauntless_syringe",
	"p1",
}
weapon_template.dodge_template = "support"
weapon_template.sprint_template = "support"
weapon_template.stamina_template = "default"
weapon_template.toughness_template = "default"
weapon_template.movement_curve_modifier_template = "default"
weapon_template.footstep_intervals = FootstepIntervalsTemplates.default
weapon_template.haptic_trigger_template = HapticTriggerTemplates.melee.light
weapon_template.smart_targeting_template = SmartTargetingTemplates.dauntless_syringe_target_ally_close
weapon_template.no_outline_on_missing_validate = true

weapon_template.action_inspect_3p_screen_ui_validation = function (wielded_slot_id, item, current_action, current_action_name, player)
	return current_action_name == "action_inspect_3p"
end

weapon_template.action_inspect_3p_base_screen_ui_validation = function (wielded_slot_id, item, current_action, current_action_name, player)
	return current_action_name == "action_inspect"
end

return weapon_template
