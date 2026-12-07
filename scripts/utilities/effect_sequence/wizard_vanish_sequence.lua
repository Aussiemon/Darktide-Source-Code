-- chunkname: @scripts/utilities/effect_sequence/wizard_vanish_sequence.lua

local RenegadeWizardVanishSettings = require("scripts/settings/fx/effect_sequences/renegade_wizard_vanish_settings")
local SETTINGS = RenegadeWizardVanishSettings.renegade_wizard_vanish
local REVERSE_DIRECTION = RenegadeWizardVanishSettings.DIRECTION_BOTTOM_UP
local MIN_EMITTER_SCALE = 1
local _build_sets, _segment_durations, _total_weight, _update_emitter_scale, _spawn_section, _start_next_set, _finish_section, _update_section, _stop_active_sections
local RenegadeWizardVanishDefinition = {}

RenegadeWizardVanishDefinition.init = function (instance, direction, optional_duration)
	local unit = instance.unit
	local sets = _build_sets(unit, direction == REVERSE_DIRECTION)
	local duration = optional_duration or SETTINGS.duration

	instance.world = Unit.world(unit)
	instance.sets = sets
	instance.time_scale = duration / _total_weight(sets)
	instance.set_index = 0
	instance.next_set_t = nil
	instance.active_sections = {}

	_start_next_set(instance)
end

RenegadeWizardVanishDefinition.update = function (instance, dt, t)
	local next_set_t = instance.next_set_t

	if next_set_t then
		if t < next_set_t then
			return false
		end

		instance.next_set_t = nil

		if _start_next_set(instance) then
			return true
		end
	end

	local unit = instance.unit
	local world = instance.world
	local active_sections = instance.active_sections
	local all_done = true

	for i = 1, #active_sections do
		local section = active_sections[i]

		if not section.done then
			_update_section(section, dt, unit, world)
		end

		all_done = all_done and section.done
	end

	if not all_done then
		return false
	end

	if instance.set_index >= #instance.sets then
		return true
	end

	local delay = SETTINGS.set_delay_weight * instance.time_scale

	if delay > 0 then
		instance.next_set_t = t + delay

		return false
	end

	return _start_next_set(instance)
end

RenegadeWizardVanishDefinition.exit = function (instance)
	_stop_active_sections(instance.active_sections, instance.world)
end

function _build_sets(unit, reversed)
	local source_sets = SETTINGS.sets
	local num_sets = #source_sets
	local sets = Script.new_array(num_sets)

	for i = 1, num_sets do
		local source_set = source_sets[reversed and num_sets - i + 1 or i]
		local set = {}

		for j = 1, #source_set do
			local config = source_set[j]
			local bone_names = reversed and table.reverse(config.bones) or config.bones
			local chain = Script.new_array(#bone_names)
			local valid = true

			for k = 1, #bone_names do
				local bone_name = bone_names[k]

				if Unit.has_node(unit, bone_name) then
					chain[k] = Unit.node(unit, bone_name)
				else
					valid = false

					break
				end
			end

			if valid and #chain > 1 then
				set[#set + 1] = {
					config = config,
					chain = chain,
				}
			else
				Log.warning("RenegadeWizardVanishDefinition", "Skipping section %q on unit %s, it needs at least two valid bones", config.name, tostring(unit))
			end
		end

		sets[i] = set
	end

	return sets
end

function _segment_durations(unit, chain, total_duration)
	local num_segments = #chain - 1
	local durations = Script.new_array(num_segments)
	local lengths = Script.new_array(num_segments)
	local total_length = 0

	for i = 1, num_segments do
		local length = Vector3.distance(Unit.world_position(unit, chain[i]), Unit.world_position(unit, chain[i + 1]))

		lengths[i] = length
		total_length = total_length + length
	end

	for i = 1, num_segments do
		if total_length > 0 then
			durations[i] = total_duration * (lengths[i] / total_length)
		else
			durations[i] = total_duration / num_segments
		end
	end

	return durations
end

function _total_weight(sets)
	local set_delay_weight = SETTINGS.set_delay_weight
	local num_sets = #sets
	local total = 0

	for i = 1, num_sets do
		local longest = 0

		for j = 1, #sets[i] do
			longest = math.max(longest, sets[i][j].config.duration_weight)
		end

		total = total + longest

		if i < num_sets then
			total = total + set_delay_weight
		end
	end

	return total > 0 and total or 1
end

function _update_emitter_scale(section, world)
	local material = section.material

	if not material then
		return
	end

	local config = section.config
	local start_scale = config.start_scale or MIN_EMITTER_SCALE
	local end_scale = config.end_scale or start_scale
	local scale = math.lerp(start_scale, end_scale, section.progress)
	local safe_scale = math.max(scale, MIN_EMITTER_SCALE)

	Material.set_scalar(material, SETTINGS.scale_variable, safe_scale)
	World.set_particles_variable(world, section.effect_id, 1, Vector3(safe_scale, 0, 0))
end

function _spawn_section(section, unit, world)
	local first_node = section.chain[1]
	local position = Unit.world_position(unit, first_node)
	local rotation = Unit.world_rotation(unit, first_node)
	local effect_id = World.create_particles(world, SETTINGS.vfx_name, position, rotation)

	section.effect_id = effect_id
	section.material = World.get_particles_material(world, effect_id, SETTINGS.cloud_name)

	_update_emitter_scale(section, world)
end

function _start_next_set(instance)
	local set_index = instance.set_index + 1

	instance.set_index = set_index

	local set = instance.sets[set_index]

	if not set then
		return true
	end

	local active_sections = instance.active_sections

	table.clear(active_sections)

	local time_scale = instance.time_scale
	local unit = instance.unit
	local world = instance.world

	for i = 1, #set do
		local section = set[i]
		local duration = section.config.duration_weight * time_scale

		active_sections[#active_sections + 1] = {
			done = false,
			effect_id = nil,
			material = nil,
			progress = 0,
			segment_index = 1,
			segment_t = 0,
			config = section.config,
			chain = section.chain,
			segment_durations = _segment_durations(unit, section.chain, duration),
		}
	end

	for i = 1, #active_sections do
		_spawn_section(active_sections[i], unit, world)
	end

	return false
end

function _finish_section(section, unit, world)
	local last_node = section.chain[#section.chain]

	section.progress = 1
	section.done = true

	World.move_particles(world, section.effect_id, Unit.world_position(unit, last_node), Unit.world_rotation(unit, last_node))
	_update_emitter_scale(section, world)
	World.stop_spawning_particles(world, section.effect_id)
end

function _update_section(section, dt, unit, world)
	local chain = section.chain
	local durations = section.segment_durations
	local remaining = dt

	while remaining > 0 do
		local segment_duration = durations[section.segment_index]

		if not segment_duration then
			_finish_section(section, unit, world)

			return
		end

		local step = math.min(remaining, (1 - section.segment_t) * segment_duration)

		section.segment_t = section.segment_t + (segment_duration > 0 and step / segment_duration or 1)
		remaining = remaining - step

		if section.segment_t >= 1 then
			section.segment_index = section.segment_index + 1
			section.segment_t = 0

			if section.segment_index > #chain - 1 then
				_finish_section(section, unit, world)

				return
			end
		end
	end

	local current_node = chain[section.segment_index]
	local target_node = chain[section.segment_index + 1]
	local position = Vector3.lerp(Unit.world_position(unit, current_node), Unit.world_position(unit, target_node), section.segment_t)
	local rotation = Unit.world_rotation(unit, current_node)

	section.progress = (section.segment_index - 1 + section.segment_t) / (#chain - 1)

	World.move_particles(world, section.effect_id, position, rotation)
	_update_emitter_scale(section, world)
end

function _stop_active_sections(active_sections, world)
	for i = 1, #active_sections do
		local section = active_sections[i]

		if section.effect_id and not section.done then
			World.stop_spawning_particles(world, section.effect_id)
		end
	end

	table.clear(active_sections)
end

return RenegadeWizardVanishDefinition
