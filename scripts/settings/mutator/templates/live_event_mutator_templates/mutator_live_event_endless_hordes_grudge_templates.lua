-- chunkname: @scripts/settings/mutator/templates/live_event_mutator_templates/mutator_live_event_endless_hordes_grudge_templates.lua

local GrudgeMarksConfigs = require("scripts/settings/boss/grudge_marks/grudge_marks_configs")
local BreedSettings = require("scripts/settings/breed/breed_settings")
local Breeds = require("scripts/settings/breed/breeds")
local BOSS_BREED_TAGS = {
	BreedSettings.tags.monster,
	BreedSettings.tags.captain,
	BreedSettings.tags.cultist_captain,
}

local function _boss_breed_chances()
	local breed_chances = {}

	for breed_name, breed in pairs(Breeds) do
		local tags = breed.tags

		if tags then
			for ii = 1, #BOSS_BREED_TAGS do
				if tags[BOSS_BREED_TAGS[ii]] then
					breed_chances[breed_name] = 1

					break
				end
			end
		end
	end

	return breed_chances
end

local mutator_templates = {
	mutator_endless_hordes_grudge_pacing = {
		class = "scripts/managers/mutator/mutators/mutator_modify_pacing",
		init_modify_pacing = {
			num_monsters_by_difficulty = {
				1,
				1,
				2,
				3,
				4,
				5,
			},
		},
	},
	mutator_live_event_endless_hordes_grudge = {
		activate_on_load = true,
		class = "scripts/managers/mutator/mutators/mutator_gameplay",
		gameplay_template = {
			path = "scripts/managers/mutator/mutators/mutator_gameplay/mutator_gameplay_live_event_endless_hordes",
			start_module_on_activate = true,
			settings = {
				auto_event_template_name = "live_event_endless_hordes_grudge_auto_event_template",
			},
		},
	},
	mutator_endless_hordes_grudge_marks = {
		class = "scripts/managers/mutator/mutators/mutator_modify_pacing",
		init_modify_pacing = {
			grudge_marks_config = GrudgeMarksConfigs.live_event_saints_grudge,
		},
	},
	mutator_endless_hordes_grudge_boss_damage_brackets = {
		activate_on_load = true,
		class = "scripts/managers/mutator/mutators/mutator_base",
		random_spawn_buff_templates = {
			buffs = {
				"live_event_saints_grudge_boss_damage_brackets",
			},
			breed_chances = _boss_breed_chances(),
		},
	},
}

return mutator_templates
