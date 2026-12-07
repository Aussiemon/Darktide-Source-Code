-- chunkname: @scripts/extension_systems/dauntless_banner/dauntless_banner_system.lua

local TalentSettings = require("scripts/settings/talent/talent_settings")
local Toughness = require("scripts/utilities/toughness/toughness")
local talent_settings = TalentSettings.dauntless
local DauntlessBannerSystem = class("DauntlessBannerSystem", "ExtensionSystemBase")

DauntlessBannerSystem.init = function (self, ...)
	self._banner_owner_players_by_banner_unit = Script.new_map(4)
	self._banner_units_per_ally_in_line_of_sight = Script.new_map(4)
	self._num_banners_in_line_of_sight_per_ally = Script.new_map(4)
	self._toughness_bonus_buff_template_name = talent_settings.abilities.banner.buff_settings.toughness_bonus_buff_template_name
	self._toughness_replenish_interval = talent_settings.abilities.banner.buff_settings.interval
	self._toughness_bonus_per_tick = talent_settings.abilities.banner.buff_settings.max_toughness / talent_settings.abilities.banner.buff_settings.max_stacks
	self._next_toughness_replenish_t = 0

	return DauntlessBannerSystem.super.init(self, ...)
end

DauntlessBannerSystem.on_add_extension = function (self, world, unit, extension_name, extension_init_data, ...)
	local owner_player = extension_init_data.owner_player

	self._banner_owner_players_by_banner_unit[unit] = owner_player

	return DauntlessBannerSystem.super.on_add_extension(self, world, unit, extension_name, extension_init_data, ...)
end

DauntlessBannerSystem.on_remove_extension = function (self, unit, extension_name)
	self._banner_owner_players_by_banner_unit[unit] = nil

	for ally_unit, affecting_banners in pairs(self._banner_units_per_ally_in_line_of_sight) do
		if affecting_banners[unit] then
			affecting_banners[unit] = nil
			self._num_banners_in_line_of_sight_per_ally[ally_unit] = self._num_banners_in_line_of_sight_per_ally[ally_unit] - 1
		end
	end

	return DauntlessBannerSystem.super.on_remove_extension(self, unit, extension_name)
end

DauntlessBannerSystem.on_ally_entered_line_of_sight = function (self, banner_unit, ally_unit)
	if not self._banner_units_per_ally_in_line_of_sight[ally_unit] then
		self._banner_units_per_ally_in_line_of_sight[ally_unit] = {}
		self._num_banners_in_line_of_sight_per_ally[ally_unit] = 0
	end

	self._banner_units_per_ally_in_line_of_sight[ally_unit][banner_unit] = true
	self._num_banners_in_line_of_sight_per_ally[ally_unit] = self._num_banners_in_line_of_sight_per_ally[ally_unit] + 1
end

DauntlessBannerSystem.on_ally_exited_line_of_sight = function (self, banner_unit, ally_unit)
	local target_unit_banners_in_line_of_sight = self._banner_units_per_ally_in_line_of_sight[ally_unit]

	if not target_unit_banners_in_line_of_sight or not target_unit_banners_in_line_of_sight[banner_unit] then
		return
	end

	target_unit_banners_in_line_of_sight[banner_unit] = nil
	self._num_banners_in_line_of_sight_per_ally[ally_unit] = self._num_banners_in_line_of_sight_per_ally[ally_unit] - 1
end

DauntlessBannerSystem.update = function (self, unit, dt, t, context, ...)
	if not self._is_server then
		return
	end

	if t >= self._next_toughness_replenish_t then
		self._next_toughness_replenish_t = t + self._toughness_replenish_interval

		for ally_unit, affecting_banners in pairs(self._banner_units_per_ally_in_line_of_sight) do
			if ALIVE[ally_unit] and HEALTH_ALIVE[ally_unit] and self._num_banners_in_line_of_sight_per_ally[ally_unit] > 0 then
				self:_replenish_toughness_for_unit(ally_unit, affecting_banners, t)
			end
		end
	end
end

DauntlessBannerSystem._replenish_toughness_for_unit = function (self, target_unit, affecting_banners, t)
	if Toughness.current_toughness_percent(target_unit) >= 1 then
		local buff_extension = ScriptUnit.has_extension(target_unit, "buff_system")

		if buff_extension then
			buff_extension:add_internally_controlled_buff(self._toughness_bonus_buff_template_name, t)

			local banner_owner_players_by_banner_unit = self._banner_owner_players_by_banner_unit

			for banner_unit, _ in pairs(affecting_banners) do
				local banner_owner_player = banner_owner_players_by_banner_unit[banner_unit]

				if banner_owner_player then
					Managers.stats:record_private("hook_dauntless_icon_of_purity_granted_golden_toughness", banner_owner_player, self._toughness_bonus_per_tick)
				end
			end
		end
	else
		Toughness.replenish_flat(target_unit, self._toughness_bonus_per_tick, false, "dauntless_banner")
	end

	local recover_toughness_effect = talent_settings.abilities.banner.buff_settings.recover_toughness_effect

	if recover_toughness_effect then
		local fx_extension = ScriptUnit.extension(target_unit, "fx_system")

		fx_extension:spawn_exclusive_particle(recover_toughness_effect, Vector3(0, 0, 1))
	end
end

return DauntlessBannerSystem
