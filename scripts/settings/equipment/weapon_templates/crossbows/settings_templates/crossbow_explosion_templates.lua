-- chunkname: @scripts/settings/equipment/weapon_templates/crossbows/settings_templates/crossbow_explosion_templates.lua

local DamageProfileTemplates = require("scripts/settings/damage/damage_profile_templates")
local DamageSettings = require("scripts/settings/damage/damage_settings")
local damage_types = DamageSettings.damage_types
local explosion_templates = {}
local overrides = {}

table.make_unique(explosion_templates)
table.make_unique(overrides)

return {
	base_templates = explosion_templates,
	overrides = overrides,
}
