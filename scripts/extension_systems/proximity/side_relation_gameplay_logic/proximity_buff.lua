-- chunkname: @scripts/extension_systems/proximity/side_relation_gameplay_logic/proximity_buff.lua

local EffectTemplates = require("scripts/settings/fx/effect_templates")
local JobInterface = require("scripts/managers/unit_job/job_interface")
local ProximityBuff = class("ProximityBuff")

ProximityBuff.init = function (self, logic_context, init_data, owner_unit_or_nil)
	local unit = logic_context.unit

	self._unit = unit
	self._owner_unit_or_nil = owner_unit_or_nil
	self._units_in_proximity = {}

	local settings = init_data

	self._buff_to_add = settings.buff_to_add

	local owner_buff_extension = owner_unit_or_nil and ScriptUnit.has_extension(owner_unit_or_nil, "buff_system")

	self._buff_to_add_func = settings.buff_to_add_func or nil
	self._owner_buff_keywords = owner_buff_extension and table.shallow_copy(owner_buff_extension:keywords()) or nil
	self._effect_template_name = settings.effect_template
	self._effect_template_context = settings.effect_template_context or {}
	self._is_player_effect_template = self._effect_template_context.is_player_effect_template or false
	self._template_effect_id_by_unit = {}
	self._start_time = nil
	self._current_t = nil
	self._life_time = settings.life_time or math.huge
	self._fx_system = Managers.state.extension:system("fx_system")
end

ProximityBuff.destroy = function (self)
	local units_in_proximity = self._units_in_proximity

	for unit in pairs(units_in_proximity) do
		self:_remove_buff_from_unit(unit)
	end
end

ProximityBuff.unit_entered_proximity = function (self, t, unit, context)
	self._units_in_proximity[unit] = {
		proximity_context = context,
	}

	self:_add_buff_to_unit(t, unit)
end

ProximityBuff.unit_proximity_context_changed = function (self, t, unit, context)
	local owner_unit = self._owner_unit_or_nil

	if self._template_effect_id_by_unit[unit] then
		if self._is_player_effect_template then
			self._fx_system:stop_player_template_effect(self._template_effect_id_by_unit[unit])
		else
			self._fx_system:stop_template_effect(self._template_effect_id_by_unit[unit])
		end

		local effect_template = EffectTemplates[self._effect_template_name]
		local from_node = self._effect_template_context.from_node
		local to_node = context

		if self._is_player_effect_template then
			self._template_effect_id_by_unit[unit] = self._fx_system:start_player_template_effect(effect_template, owner_unit, self._unit, from_node, nil, unit, to_node)
		else
			self._template_effect_id_by_unit[unit] = self._fx_system:start_template_effect(effect_template, self._unit, from_node, nil, unit, to_node)
		end
	end
end

ProximityBuff.unit_left_proximity = function (self, t, unit)
	self:_remove_buff_from_unit(unit)
end

ProximityBuff.unit_in_proximity_deleted = function (self, unit)
	self._units_in_proximity[unit] = nil
end

ProximityBuff.update = function (self, dt, t)
	self._current_t = t
end

ProximityBuff.start_job = function (self, is_job)
	if self:is_job_completed() or self:is_job_canceled() then
		return
	end

	local t = Managers.time:time("gameplay")

	self._start_time = t
	self._current_t = t
	self._started = true

	local units_in_proximity = self._units_in_proximity

	for unit in pairs(units_in_proximity) do
		self:_add_buff_to_unit(t, unit)
	end
end

ProximityBuff.is_job_completed = function (self)
	if not self._started then
		return false
	end

	local life_span = self._current_t - self._start_time

	return life_span >= self._life_time
end

ProximityBuff.extend_life_time = function (self, extra_time)
	self._life_time = self._life_time + extra_time
end

ProximityBuff.cancel_job = function (self)
	self._is_canceled = true
end

ProximityBuff.is_job_canceled = function (self)
	return not not self._is_canceled
end

ProximityBuff._add_buff_to_unit = function (self, t, unit)
	if not self._started then
		return
	end

	local owner_unit = self._owner_unit_or_nil
	local buff_extension = ScriptUnit.has_extension(unit, "buff_system")

	if not buff_extension or not HEALTH_ALIVE[unit] then
		return
	end

	local _, index, component_index
	local buff_to_add = self._buff_to_add
	local buff_name = buff_to_add
	local buff_to_add_func = self._buff_to_add_func

	if buff_to_add_func then
		local unit_data_extension = ScriptUnit.has_extension(unit, "unit_data_system")
		local breed = unit_data_extension and unit_data_extension:breed()
		local breed_tags = breed and breed.tags or nil

		buff_name = buff_to_add_func(breed_tags, self._owner_buff_keywords)
	end

	if buff_name then
		_, index, component_index = buff_extension:add_externally_controlled_buff(buff_name, t, "owner_unit", owner_unit or self._unit, "source_unit", self._unit)
	end

	local proximity_data = self._units_in_proximity[unit]

	proximity_data.buff_extension = buff_extension
	proximity_data.local_index = index
	proximity_data.component_index = component_index

	if self._effect_template_name then
		local effect_template = EffectTemplates[self._effect_template_name]
		local from_node = self._effect_template_context.from_node
		local to_node = proximity_data.proximity_context

		if self._is_player_effect_template then
			self._template_effect_id_by_unit[unit] = self._fx_system:start_player_template_effect(effect_template, owner_unit, self._unit, from_node, nil, unit, to_node)
		else
			self._template_effect_id_by_unit[unit] = self._fx_system:start_template_effect(effect_template, self._unit, from_node, nil, unit, to_node)
		end
	end
end

ProximityBuff._remove_buff_from_unit = function (self, unit)
	if not self._started then
		self._units_in_proximity[unit] = nil

		return
	end

	local units_in_proximity = self._units_in_proximity
	local unit_settings = units_in_proximity[unit]

	if not unit_settings then
		return
	end

	if HEALTH_ALIVE[unit] then
		local index = unit_settings.local_index
		local buff_extension = unit_settings.buff_extension

		if index and buff_extension then
			local component_index = unit_settings.component_index

			buff_extension:remove_externally_controlled_buff(index, component_index)
		end
	end

	if self._template_effect_id_by_unit[unit] then
		if self._is_player_effect_template then
			self._fx_system:stop_template_effect(self._template_effect_id_by_unit[unit])
		else
			self._fx_system:stop_player_template_effect(self._template_effect_id_by_unit[unit])
		end

		self._template_effect_id_by_unit[unit] = nil
	end

	units_in_proximity[unit] = nil
end

implements(ProximityBuff, JobInterface)

return ProximityBuff
