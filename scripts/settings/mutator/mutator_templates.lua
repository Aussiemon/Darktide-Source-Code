-- chunkname: @scripts/settings/mutator/mutator_templates.lua

local mutator_templates = {}

local function _extract_mutator_templates(path)
	local mutators = require(path)

	for name, mutator_data in pairs(mutators) do
		mutator_templates[name] = mutator_data
	end
end

_extract_mutator_templates("scripts/settings/mutator/templates/mutator_extra_trickle_templates")
_extract_mutator_templates("scripts/settings/mutator/templates/mutator_havoc_templates")
_extract_mutator_templates("scripts/settings/mutator/templates/mutator_minion_nurgle_blessing_templates")
_extract_mutator_templates("scripts/settings/mutator/templates/mutator_modify_pacing_templates")
_extract_mutator_templates("scripts/settings/mutator/templates/mutator_monster_spawner_templates")
_extract_mutator_templates("scripts/settings/mutator/templates/mutator_player_journey_templates")
_extract_mutator_templates("scripts/settings/mutator/templates/mutator_positive_templates")
_extract_mutator_templates("scripts/settings/mutator/templates/mutator_stagger_overrides_templates")
_extract_mutator_templates("scripts/settings/mutator/templates/mutator_expeditions_templates")
_extract_mutator_templates("scripts/settings/mutator/templates/mutator_live_event_templates")
_extract_mutator_templates("scripts/settings/mutator/templates/live_event_mutator_templates/mutator_live_event_saints_templates")
_extract_mutator_templates("scripts/settings/mutator/templates/live_event_mutator_templates/mutator_live_event_saints_grudge_templates")
_extract_mutator_templates("scripts/settings/mutator/templates/live_event_mutator_templates/mutator_live_event_broker_stimms_templates")
_extract_mutator_templates("scripts/settings/mutator/templates/live_event_mutator_templates/mutator_live_event_abhuman_explosions_templates")
_extract_mutator_templates("scripts/settings/mutator/templates/live_event_mutator_templates/mutator_live_event_elite_army_templates")
_extract_mutator_templates("scripts/settings/mutator/templates/live_event_mutator_templates/mutator_live_event_skulls_guns_templates")
_extract_mutator_templates("scripts/settings/mutator/templates/live_event_mutator_templates/mutator_live_event_barren_templates")
_extract_mutator_templates("scripts/settings/mutator/templates/live_event_mutator_templates/mutator_live_event_leftover_templates")
_extract_mutator_templates("scripts/settings/mutator/templates/live_event_mutator_templates/mutator_live_event_endless_hordes_templates")
_extract_mutator_templates("scripts/settings/mutator/templates/live_event_mutator_templates/mutator_live_event_endless_hordes_grudge_templates")
_extract_mutator_templates("scripts/settings/mutator/templates/live_event_mutator_templates/mutator_live_event_torment_templates")
_extract_mutator_templates("scripts/settings/mutator/templates/live_event_mutator_templates/mutator_live_story_spillway_templates")
_extract_mutator_templates("scripts/settings/mutator/templates/live_event_mutator_templates/mutator_live_event_nurgle_explosion_2026_templates")
_extract_mutator_templates("scripts/settings/mutator/templates/live_event_mutator_templates/mutator_live_event_barren_elites_templates")

for name, mutator_data in pairs(mutator_templates) do
	mutator_data.name = name
end

local odin_mutators = Odin.get_mutator_templates()

for i = 1, #odin_mutators do
	mutator_templates[odin_mutators[i].name] = odin_mutators[i]
end

return settings("MutatorTemplates", mutator_templates)
