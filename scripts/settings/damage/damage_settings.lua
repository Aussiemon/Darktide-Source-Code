-- chunkname: @scripts/settings/damage/damage_settings.lua

local damage_settings = {}

damage_settings.damage_types = table.enum("chaos_hound_tearing", "daemonhost_execute", "daemonhost_melee", "minion_mutant_smash_ogryn", "minion_mutant_smash", "minion_ogryn_executor_pommel", "minion_ogryn_kick", "minion_ogryn_punch", "minion_beast_of_nurgle_weakspot_hit", "minion_auto_bullet", "minion_large_caliber", "minion_laser", "minion_laser_yellow", "minion_melee_blunt_elite", "minion_melee_blunt", "minion_melee_sharp", "minion_monster_blunt", "minion_monster_eat", "minion_monster_sharp", "minion_pellet_captain", "minion_pellet", "minion_plasma", "minion_charge", "minion_direct_flamer", "minion_powered_blunt", "minion_powered_sharp", "minion_vomit", "companion_dog_pin", "companion_dog_pounce", "axe_light", "bash", "blunt_arc_active", "blunt_heavy", "blunt_light", "blunt_powermaul_active", "blunt_shock_active", "blunt_shock", "blunt_thunder", "blunt", "combat_blade", "crowbar_rip_heavy", "crowbar_rip_light", "crowbar_stick_heavy", "crowbar_stick_light", "dauntless_whip", "knife", "maul_2h_p1_blunt", "maul_2h_p1_blunt_fire", "maul_2h_p1_blunt_heavy", "maul_2h_p1_blunt_heavy_fire", "metal_slashing_heavy", "metal_slashing_light", "metal_slashing_medium", "ogryn_hook", "ogryn_lunge", "ogryn_physical", "ogryn_pipe_club_heavy", "ogryn_pipe_club", "ogryn_punch", "ogryn_shovel_fold_special", "ogryn_shovel_smack", "ogryn_slap", "ogryn_2h_hammer", "ogryn_2h_hammer_heavy", "physical", "piercing_heavy", "power_sword_2h", "power_sword_p2", "power_sword_p3_light", "power_sword_p3_heavy", "power_sword", "punch", "saw_heavy", "saw_light", "saw_rip_heavy", "saw_rip_light", "sawing_2h", "sawing_stuck", "sawing", "shield_push", "shock_stuck", "shovel_heavy", "shovel_light", "shovel_medium", "shovel_smack", "slabshield_push", "slashing_force_stuck", "slashing_force", "spiked_blunt", "transonic_claw_rip", "transonic_claw_stick", "transonic_claw", "transonic", "weapon_butt", "arc_rifle", "auto_bullet", "boltshell_big", "boltshell_non_armed", "boltshell_small", "boltshell", "crossbow_p1_stake_holy", "crossbow_p1_stake_stopped_holy", "crossbow_p1_stake_stopped", "crossbow_p1_stake", "galvanic", "heavy_stubber_bullet", "laser_bfg", "laser_charged", "laser", "needle", "overheat", "pellet_heavy", "pellet_incendiary", "pellet_shock", "pellet", "phosphor", "plasma_heavy", "plasma", "rippergun_flechette", "rippergun_pellet", "throwing_knife_zealot", "throwing_knife", "grenade_fire", "grenade_frag_ogryn", "grenade_frag", "grenade_holy", "grenade_krak", "minion_grenade", "ogryn_friend_rock", "ogryn_grenade_box", "shock_mine", "arc_chain", "bleeding", "burning", "toxin", "corruption", "grimoire", "kinetic", "ogryn_bullet_bounce", "buff", "holy", "biomancer_soul", "electrocution", "force_staff_bfg", "force_staff_explosion", "force_staff_single_target", "force_sword_cleave", "forcesword_force_slash_high", "forcesword_force_slash_low", "forcesword_force_slash_middle", "psyker_biomancer_discharge", "smite", "warp", "warpfire", "warp_overload")
damage_settings.heal_types = table.enum("knocked_down", "medkit", "healing_station", "blessing", "blessing_grim", "blessing_health_station", "syringe", "blessing_syringe", "heal_over_time_tick", "buff", "buff_corruption_healing", "leech")

local heal_types = damage_settings.heal_types

damage_settings.permanent_heal_types = {
	[heal_types.blessing] = true,
	[heal_types.blessing_health_station] = true,
	[heal_types.blessing_grim] = true,
	[heal_types.buff_corruption_healing] = true,
	[heal_types.blessing_syringe] = true,
}

local CLOSE_RANGE = 12.5
local FAR_RANGE = 30
local MELEE_RANGE = 8

damage_settings.ranged_close = CLOSE_RANGE
damage_settings.ranged_close_squared = CLOSE_RANGE * CLOSE_RANGE
damage_settings.ranged_far = FAR_RANGE
damage_settings.ranged_far_squared = FAR_RANGE * FAR_RANGE
damage_settings.in_melee_range = MELEE_RANGE
damage_settings.in_melee_range_squared = MELEE_RANGE * MELEE_RANGE

local damage_types = damage_settings.damage_types

damage_settings.warp_damage_types = {
	[damage_types.biomancer_soul] = true,
	[damage_types.electrocution] = true,
	[damage_types.force_staff_bfg] = true,
	[damage_types.force_staff_explosion] = true,
	[damage_types.force_staff_single_target] = true,
	[damage_types.force_sword_cleave] = true,
	[damage_types.forcesword_force_slash_high] = true,
	[damage_types.forcesword_force_slash_low] = true,
	[damage_types.forcesword_force_slash_middle] = true,
	[damage_types.psyker_biomancer_discharge] = true,
	[damage_types.smite] = true,
	[damage_types.throwing_knife] = true,
	[damage_types.warp] = true,
	[damage_types.warpfire] = true,
}

return settings("DamageSettings", damage_settings)
