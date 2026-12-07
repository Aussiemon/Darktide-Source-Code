-- chunkname: @scripts/settings/ability/player_abilities/abilities/broker_abilities.lua

local TalentSettings = require("scripts/settings/talent/talent_settings")
local LungeTemplates = require("scripts/settings/lunge/lunge_templates")
local talent_settings = TalentSettings.broker
local abilities = {
	broker_ability_focus = {
		ability_group = "broker_focus_stance",
		ability_template = "broker_focus",
		hud_icon = "content/ui/textures/icons/abilities/hud/broker/broker_ability_focus",
		required_weapon_type = "ranged",
		resource_regen_per_second = 1,
		usage_cost_type = "charges",
		ability_template_tweak_data = {
			buff_to_add = "broker_focus_stance",
		},
		max_charges = talent_settings.combat_ability.focus.max_charges,
		resource_cost_per_charge = talent_settings.combat_ability.focus.cooldown,
		archetypes = {
			"broker",
		},
		pause_resource_regen_settings = {
			duration_tracking_buff = "broker_focus_stance",
			pause_fulfilled_func = function (context)
				local buff_extension = context.buff_extension

				if buff_extension:has_buff_using_buff_template("broker_focus_stance") then
					return false
				end

				return true
			end,
		},
	},
	broker_ability_focus_improved = {
		ability_group = "broker_focus_stance",
		ability_template = "broker_focus",
		hud_icon = "content/ui/textures/icons/abilities/hud/broker/broker_ability_focus_improved",
		required_weapon_type = "ranged",
		resource_regen_per_second = 1,
		usage_cost_type = "charges",
		ability_template_tweak_data = {
			buff_to_add = "broker_focus_stance_improved",
		},
		max_charges = talent_settings.combat_ability.focus.max_charges,
		resource_cost_per_charge = talent_settings.combat_ability.focus.cooldown,
		archetypes = {
			"broker",
		},
		pause_resource_regen_settings = {
			duration_tracking_buff = "broker_focus_stance_improved",
			pause_fulfilled_func = function (context)
				local buff_extension = context.buff_extension

				if buff_extension:has_buff_using_buff_template("broker_focus_stance_improved") then
					return false
				end

				return true
			end,
		},
	},
	broker_ability_punk_rage = {
		ability_group = "broker_punk_rage_stance",
		ability_template = "broker_punk_rage",
		hud_icon = "content/ui/textures/icons/abilities/hud/broker/broker_ability_punk_rage",
		required_weapon_type = "melee",
		resource_regen_per_second = 1,
		usage_cost_type = "charges",
		ability_template_tweak_data = {
			anim = "ability_buff",
			buff_to_add = "broker_punk_rage_stance",
		},
		max_charges = talent_settings.combat_ability.punk_rage.max_charges,
		resource_cost_per_charge = talent_settings.combat_ability.punk_rage.cooldown,
		archetypes = {
			"broker",
		},
		pause_resource_regen_settings = {
			duration_tracking_buff = "broker_punk_rage_stance",
			pause_fulfilled_func = function (context)
				local buff_extension = context.buff_extension

				if buff_extension:has_buff_using_buff_template("broker_punk_rage_stance") then
					return false
				end

				return true
			end,
		},
	},
	broker_ability_stimm_field = {
		ability_group = "broker_stimm_field",
		can_be_previously_wielded_to = false,
		can_be_wielded_when_depleted = false,
		hud_icon = "content/ui/textures/icons/abilities/hud/broker/broker_ability_stimm_field",
		inventory_item_name = "content/items/weapons/player/broker_stimm_field_crate",
		resource_regen_per_second = 1,
		usage_cost_type = "charges",
		max_charges = talent_settings.combat_ability.stimm_field.max_charges,
		resource_cost_per_charge = talent_settings.combat_ability.stimm_field.cooldown,
		archetypes = {
			"broker",
		},
		pause_resource_regen_settings = {
			manual_pause = true,
			pause_fulfilled_func = function (context, component)
				if not context.is_server then
					local is_paused = component.resource_regen_paused

					return not is_paused
				end

				local proximity_system = Managers.state.extension:system("proximity_system")
				local proximity_units = proximity_system:proximity_units_by_owner(context.unit)

				if proximity_units then
					for i = 1, #proximity_units do
						local proximity_extension = ScriptUnit.extension(proximity_units[i], "proximity_system")
						local has_job, job_instance = proximity_extension:has_job()

						if has_job and job_instance.__class_name == "ProximityBrokerStimmField" then
							return false
						end
					end
				end

				return true
			end,
		},
	},
	broker_ability_syringe = {
		ability_group = "broker_syringe",
		can_be_previously_wielded_to = false,
		can_be_wielded_when_depleted = false,
		hud_icon = "content/ui/textures/icons/abilities/hud/psyker/psyker_ability_warp_barrier",
		inventory_item_name = "content/items/pocketable/syringe_broker_pocketable",
		max_charges = 1,
		resource_regen_per_second = 1,
		stat_buff = "ability_extra_charges",
		usage_cost_type = "charges",
		resource_cost_per_charge = {
			max = 75,
			min = 15,
		},
		resource_cost_per_charge_lerp_func = function (profile, min, max, override_viscosity)
			local TalentLayoutParser = require("scripts/ui/views/talent_builder_view/utilities/talent_layout_parser")
			local used_points, max_points = TalentLayoutParser.profile_specialization_node_points_spent(profile)

			if used_points <= 1 then
				override_viscosity = nil

				if used_points <= 0 then
					min = 0
				end
			end

			local viscosity = override_viscosity

			viscosity = viscosity or math.clamp01((used_points - 1) / (max_points - 1))

			return math.ceil(math.lerp(min, max, viscosity))
		end,
		archetypes = {
			"broker",
		},
		pause_resource_regen_settings = {
			manual_pause = true,
			pause_fulfilled_func = function (context)
				local buff_extension = context.buff_extension

				if buff_extension:has_buff_using_buff_template("syringe_broker_buff") then
					return false
				end

				return true
			end,
		},
	},
	broker_flash_grenade = {
		hud_icon = "content/ui/materials/icons/throwables/hud/quick_flash_grenade",
		hud_icon_small = "content/ui/materials/icons/throwables/hud/small/party_non_grenade",
		inventory_item_reference = "content/items/weapons/player/grenade_quick_flash",
		only_uses_charges = true,
		stat_buff = "extra_max_amount_of_grenades",
		usage_cost_type = "charges",
		hud_configuration = {
			uses_ammunition = true,
		},
		max_charges = talent_settings.blitz.flash_grenade.max_charges_default,
		archetypes = {
			"broker",
		},
	},
	broker_flash_grenade_improved = {
		hud_icon = "content/ui/materials/icons/throwables/hud/quick_flash_grenade",
		hud_icon_small = "content/ui/materials/icons/throwables/hud/small/party_non_grenade",
		inventory_item_reference = "content/items/weapons/player/grenade_quick_flash",
		only_uses_charges = true,
		stat_buff = "extra_max_amount_of_grenades",
		usage_cost_type = "charges",
		hud_configuration = {
			uses_ammunition = true,
		},
		max_charges = talent_settings.blitz.flash_grenade.max_charges_improved,
		archetypes = {
			"broker",
		},
	},
	broker_tox_grenade = {
		inventory_item_name = "content/items/weapons/player/grenade_tox",
		only_uses_charges = true,
		stat_buff = "extra_max_amount_of_grenades",
		usage_cost_type = "charges",
		max_charges = talent_settings.blitz.tox_grenade.max_charges,
		archetypes = {
			"broker",
		},
	},
	broker_missile_launcher = {
		inventory_item_name = "content/items/weapons/player/ranged/missile_launcher",
		only_uses_charges = true,
		stat_buff = "extra_max_amount_of_grenades",
		usage_cost_type = "charges",
		max_charges = talent_settings.blitz.missile_launcher.max_charges,
		archetypes = {
			"broker",
		},
	},
}

return abilities
