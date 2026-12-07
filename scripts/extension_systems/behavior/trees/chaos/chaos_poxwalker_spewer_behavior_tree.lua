-- chunkname: @scripts/extension_systems/behavior/trees/chaos/chaos_poxwalker_spewer_behavior_tree.lua

local BreedActions = require("scripts/settings/breed/breed_actions")
local action_data = BreedActions.chaos_poxwalker_spewer
local VOMIT = {
	"BtSequenceNode",
	condition_args = {
		wanted_distance = 4.5,
	},
	{
		"BtSpewerVomitAction",
		leave_hook = "chaos_poxwalker_spewer_set_vomit_cooldown",
		name = "vomit",
		action_data = action_data.vomit,
	},
	condition = "spewer_can_vomit",
	name = "vomiting",
}
local SLAP = {
	"BtSelectorNode",
	condition_args = {
		slap_distance = 1.5,
	},
	{
		"BtMeleeAttackAction",
		condition = "attack_allowed",
		name = "melee_attack",
		condition_args = {
			attack_type = "melee",
		},
		action_data = action_data.melee_attack,
	},
	condition = "spewer_can_slap",
	name = "slap",
}
local RETREAT = {
	"BtSpewerRetreatAction",
	condition = "spewer_should_retreat",
	name = "retreat",
	condition_args = {
		cornered_distance = 1.5,
	},
	action_data = action_data.retreat,
}
local APPROACH = {
	"BtSpewerRetreatAction",
	condition = "is_aggroed",
	name = "approach",
	action_data = action_data.approach,
}
local DISABLE = {
	"BtSelectorNode",
	{
		"BtMinionVortexGrabbedAction",
		condition = "vortex_grabbed",
		name = "vortex_grabbed",
		action_data = action_data.vortex_grabbed,
	},
	{
		"BtDisableAction",
		condition = "is_minion_disabled",
		exit_state = "base",
		name = "disable",
		state = "disabled",
		action_data = action_data.disable,
	},
	name = "disable_actions",
}
local behavior_tree = {
	"BtSelectorNode",
	{
		"BtSequenceNode",
		{
			"BtChaosPoxwalkerExplodeAction",
			name = "explode",
			action_data = action_data.explode,
		},
		{
			"BtDieAction",
			name = "death",
			action_data = action_data.death,
		},
		condition = "poxwalker_spewer_is_dead",
		name = "death_sequence",
	},
	DISABLE,
	{
		"BtExitSpawnerAction",
		condition = "is_exiting_spawner",
		exit_state = "base",
		name = "exit_spawner",
		state = "exiting_spawner",
		action_data = action_data.exit_spawner,
	},
	{
		"BtSelectorNode",
		{
			"BtTeleportAction",
			condition = "at_teleport_smart_object",
			name = "teleport",
		},
		{
			"BtClimbAction",
			condition = "at_climb_smart_object",
			name = "climb",
			action_data = action_data.climb,
		},
		{
			"BtJumpAcrossAction",
			condition = "at_jump_smart_object",
			name = "jump_across",
			action_data = action_data.jump_across,
		},
		{
			"BtOpenDoorAction",
			condition = "at_door_smart_object",
			name = "open_door",
			action_data = action_data.open_door,
		},
		{
			"BtSmashObstacleAction",
			condition = "at_smashable_obstacle_smart_object",
			name = "smash_obstacle",
			action_data = action_data.smash_obstacle,
		},
		condition = "at_smart_object",
		name = "smart_object",
	},
	{
		"BtStaggerAction",
		condition = "is_staggered",
		leave_hook = "poxwalker_spewer_melee_push_explode",
		name = "stagger",
		action_data = action_data.stagger,
	},
	{
		"BtBlockedAction",
		condition = "is_blocked",
		name = "blocked",
		action_data = action_data.blocked,
	},
	VOMIT,
	RETREAT,
	SLAP,
	APPROACH,
	{
		"BtIdleAction",
		name = "idle",
		action_data = action_data.idle,
	},
	name = "chaos_poxwalker_spewer",
}

return behavior_tree
