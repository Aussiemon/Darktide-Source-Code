-- chunkname: @scripts/settings/buff/hordes_buffs/hordes_legendary_buff_templates/hordes_legendary_dauntless_buff_templates.lua

local Attack = require("scripts/utilities/attack/attack")
local BuffSettings = require("scripts/settings/buff/buff_settings")
local DamageProfileTemplates = require("scripts/settings/damage/damage_profile_templates")
local HordesBuffsData = require("scripts/settings/buff/hordes_buffs/hordes_buffs_data")
local HordesBuffsUtilities = require("scripts/settings/buff/hordes_buffs/hordes_buffs_utilities")
local TalentSettings = require("scripts/settings/talent/talent_settings")
local talent_settings = TalentSettings.dauntless
local buff_categories = BuffSettings.buff_categories
local buff_keywords = BuffSettings.keywords
local stat_buffs = BuffSettings.stat_buffs
local proc_events = BuffSettings.proc_events
local EPSILON = 0.0001
local SFX_NAMES = HordesBuffsUtilities.SFX_NAMES
local templates = {}

table.make_unique(templates)

local dauntless_extra_ability_resource = HordesBuffsData.hordes_buff_dauntless_extra_ability_resource.buff_stats.faith_amount.value

templates.hordes_buff_dauntless_extra_ability_resource = {
	class_name = "buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	buff_category = buff_categories.hordes_buff,
	stat_buffs = {
		[stat_buffs.combat_ability_max_resource] = dauntless_extra_ability_resource,
	},
}
templates.hordes_buff_dauntless_holy_grenade_infininte_smoke_fog = {
	class_name = "server_only_proc_buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	buff_category = buff_categories.hordes_buff,
	proc_events = {
		[proc_events.on_fog_spawned] = 1,
	},
	proc_func = function (params, template_data, template_context)
		local fog_unit = params.fog_unit
		local fog_template_name = params.smoke_fog_template_name

		if fog_template_name == "holy_grenade_smoke_fog" then
			local current_fog_unit_extension = template_data.current_infininte_fog_unit and ScriptUnit.has_extension(template_data.current_infininte_fog_unit, "smoke_fog_system")

			if current_fog_unit_extension then
				current_fog_unit_extension:set_fog_infinite(false)
			end

			template_data.current_infininte_fog_unit = nil

			local fog_extension = ScriptUnit.has_extension(fog_unit, "smoke_fog_system")

			if fog_extension then
				fog_extension:set_fog_infinite(true)

				template_data.current_infininte_fog_unit = fog_unit
			end
		end
	end,
	stop_func = function (template_data, template_context, extension_destroyed)
		local current_fog_unit_extension = template_data.current_infininte_fog_unit and ScriptUnit.has_extension(template_data.current_infininte_fog_unit, "smoke_fog_system")

		if current_fog_unit_extension then
			current_fog_unit_extension:set_fog_infinite(false)
		end
	end,
}
templates.hordes_buff_dauntless_prayer_explodes_on_expire = {
	class_name = "buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	buff_category = buff_categories.hordes_buff,
	keywords = {
		buff_keywords.dauntless_prayer_explodes_on_expire,
	},
}
templates.hordes_buff_dauntless_whip_replenish_faith_on_hit = {
	class_name = "buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	buff_category = buff_categories.hordes_buff,
	keywords = {
		buff_keywords.dauntless_whip_replenish_faith_per_hit,
	},
}
templates.hordes_buff_dauntless_syringe_heals_corruption = {
	class_name = "buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	buff_category = buff_categories.hordes_buff,
	keywords = {
		buff_keywords.dauntless_syringe_heals_based_on_golden_health,
	},
}

local function _get_new_oldest_job_start_time(template_data, template_context)
	local oldest_start_time

	for drone_unit, job_start_time in pairs(template_data.buff_drones_in_proximity_job_start_time) do
		if not oldest_start_time or job_start_time < oldest_start_time then
			oldest_start_time = job_start_time
		end
	end

	return oldest_start_time
end

local dauntless_max_power_level_modifier_from_buff_drone = HordesBuffsData.hordes_buff_dauntless_buff_drone_gives_strength_over_time.buff_stats.strength.value

templates.hordes_buff_dauntless_buff_drone_gives_strength_over_time = {
	class_name = "buff",
	predicted = false,
	buff_category = buff_categories.hordes_buff,
	lerped_stat_buffs = {
		[stat_buffs.power_level_modifier] = {
			min = 0,
			max = dauntless_max_power_level_modifier_from_buff_drone,
		},
	},
	lerp_t_func = function (t, start_time, duration, template_data, template_context)
		if not template_context.is_server then
			return 0.75
		end

		return template_data.lerp_t
	end,
	keywords = {
		buff_keywords.dauntless_buff_drone_gives_strength_over_time,
	},
	start_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		template_data.buff_drones_in_proximity_job_start_time = Script.new_map(4)
		template_data.oldest_buff_drone_in_proximity_job_start_time = nil
		template_data.buff_drone_life_time = talent_settings.abilities.buff_drone.duration
		template_data.lerp_t = 0

		template_context.buff.hordes_dauntless_drone_player_proximity_status_change = function (buff, drone_unit, player_owner_unit, target_unit, job_start_time, is_in_proximity)
			if is_in_proximity then
				template_data.buff_drones_in_proximity_job_start_time[drone_unit] = job_start_time
			else
				template_data.buff_drones_in_proximity_job_start_time[drone_unit] = nil
			end

			template_data.oldest_buff_drone_in_proximity_job_start_time = _get_new_oldest_job_start_time(template_data, template_context)
		end

		template_context.buff.hordes_dauntless_drone_finished = function (buff, drone_unit)
			local was_in_proximity = template_data.buff_drones_in_proximity_job_start_time[drone_unit]

			if was_in_proximity then
				template_data.buff_drones_in_proximity_job_start_time[drone_unit] = nil
				template_data.oldest_buff_drone_in_proximity_job_start_time = _get_new_oldest_job_start_time(template_data, template_context)
			end
		end

		Managers.event:register(template_context.buff, "hordes_dauntless_drone_player_proximity_status_change", "hordes_dauntless_drone_player_proximity_status_change")
		Managers.event:register(template_context.buff, "hordes_dauntless_drone_finished", "hordes_dauntless_drone_finished")
	end,
	stop_func = function (template_data, template_context)
		if not template_context.is_server then
			return
		end

		Managers.event:unregister(template_context.buff, "hordes_dauntless_drone_player_proximity_status_change")
		Managers.event:unregister(template_context.buff, "hordes_dauntless_drone_finished")
	end,
	update_func = function (template_data, template_context, dt, t)
		if not template_data.oldest_buff_drone_in_proximity_job_start_time then
			template_data.lerp_t = 0

			return
		end

		local time_since_start = math.clamp(t - template_data.oldest_buff_drone_in_proximity_job_start_time, 0, template_data.buff_drone_life_time)
		local strength_increase_progress = math.clamp01(time_since_start / template_data.buff_drone_life_time)

		template_data.lerp_t = strength_increase_progress
	end,
}

local dauntless_banner_ogryn_instakill_time = HordesBuffsData.hordes_buff_dauntless_banner_kills_ogryns_after_time.buff_stats.duration.value

templates.hordes_buff_dauntless_banner_kills_ogryns_after_time = {
	class_name = "buff",
	max_stacks = 1,
	max_stacks_cap = 1,
	predicted = false,
	buff_category = buff_categories.hordes_buff,
	keywords = {
		buff_keywords.dauntless_banner_kills_ogryns_after_time,
	},
}
templates.hordes_buff_dauntless_banner_ogryn_time_bomb = {
	class_name = "buff",
	predicted = false,
	buff_category = buff_categories.hordes_buff,
	start_func = function (template_data, template_context)
		template_data.triggered = false
	end,
	update_func = function (template_data, template_context, dt, t)
		if template_data.triggered or not template_context.is_server then
			return
		end

		local start_time = template_context.buff:start_time()
		local time_since_start = t - start_time
		local minion_unit = template_context.unit

		if time_since_start >= dauntless_banner_ogryn_instakill_time and HEALTH_ALIVE[minion_unit] then
			local damage_profile = DamageProfileTemplates.hordes_dauntless_banner_ogryn_instakill
			local player_unit = template_context.owner_unit

			if player_unit then
				Attack.execute(minion_unit, damage_profile, "instakill", true, "attack_direction", Vector3.up(), "attacking_unit", player_unit, "hit_zone_name", "head")
			else
				Attack.execute(minion_unit, damage_profile, "instakill", true, "attack_direction", Vector3.up(), "hit_zone_name", "head")
			end

			template_data.triggered = true

			template_context.buff:force_finish()
		end
	end,
}

return templates
