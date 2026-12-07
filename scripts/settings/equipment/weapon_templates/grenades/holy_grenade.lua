-- chunkname: @scripts/settings/equipment/weapon_templates/grenades/holy_grenade.lua

local ProjectileTemplates = require("scripts/settings/projectile/projectile_templates")
local grenade_weapon_template_generator = require("scripts/settings/equipment/weapon_templates/weapon_template_generators/grenade_weapon_template_generator")
local weapon_template = grenade_weapon_template_generator("grenade_ability")

weapon_template.projectile_template = ProjectileTemplates.holy_grenade
weapon_template.anim_state_machine_1p = "content/characters/player/human/first_person/animations/blessed_grenade"
weapon_template.anim_state_machine_3p = "content/characters/player/human/third_person/animations/blessed_grenade"
weapon_template.actions.action_wield.allowed_chain_actions.aim_hold = {
	action_name = "action_aim",
	chain_time = 0.8,
}
weapon_template.actions.action_wield.allowed_chain_actions.short_hand_aim_hold = {
	action_name = "action_aim_underhand",
	chain_time = 0.8,
}
weapon_template.hud_icon_small = "content/ui/materials/icons/throwables/hud/small/party_grenade"
weapon_template.hide_slot = true
weapon_template.not_scroll_wieldable = true

return weapon_template
