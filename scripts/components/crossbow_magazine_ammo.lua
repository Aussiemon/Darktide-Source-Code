-- chunkname: @scripts/components/crossbow_magazine_ammo.lua

local CrossbowMagazineAmmo = component("CrossbowMagazineAmmo")

CrossbowMagazineAmmo.editor_init = function (self, unit)
	self._ammo = self:get_data(unit, "ammo")
	self._max_ammo = self:get_data(unit, "max_ammo")
	self._ammo_material_slot_name = self:get_data(unit, "ammo_material_slot_name")
	self._unit = unit
	self._show_magazine = true

	self:_update_ammo_representation(unit)
end

CrossbowMagazineAmmo.editor_validate = function (self, unit)
	local success = true
	local error_message = ""

	if rawget(_G, "LevelEditor") and not Unit.has_visibility_group(unit, "vg_bullet_01") then
		success = false
		error_message = error_message .. "\nCouldn't find visibility group 'vg_bullet_01'"
	end

	if rawget(_G, "LevelEditor") and not Unit.has_visibility_group(unit, "vg_bullet_01") then
		success = false
		error_message = error_message .. "\nCouldn't find visibility group 'vg_bullet_01'"
	end

	if rawget(_G, "LevelEditor") and not Unit.has_node(unit, "j_mag_feed") then
		success = false
		error_message = error_message .. "\nCouldn't find joint 'j_mag_feed'"
	end

	return success, error_message
end

CrossbowMagazineAmmo.init = function (self, unit)
	self._ammo = self:get_data(unit, "ammo")
	self._max_ammo = self:get_data(unit, "max_ammo")
	self._ammo_material_slot_name = self:get_data(unit, "ammo_material_slot_name")
	self._unit = unit
	self._show_magazine = true

	self:enable(unit)
end

CrossbowMagazineAmmo.enable = function (self, unit)
	self:_update_ammo_representation(unit)
end

CrossbowMagazineAmmo.disable = function (self, unit)
	return
end

CrossbowMagazineAmmo.destroy = function (self, unit)
	return
end

local POSITION_MAGIC_NUMBER = 0.016
local MATERIAL_MAGIC_NUMBER = 0.05

CrossbowMagazineAmmo._update_ammo_representation = function (self, unit)
	local ammo = self._ammo
	local max_ammo = self._max_ammo

	ammo = math.clamp(ammo, 0, max_ammo)

	local position_z = (math.max(1, ammo) - 1) * POSITION_MAGIC_NUMBER

	Unit.set_local_position(unit, Unit.node(unit, "j_mag_feed"), Vector3(0, 0, position_z))

	local material_scalar = ammo * MATERIAL_MAGIC_NUMBER

	Unit.set_scalar_for_material(unit, self._ammo_material_slot_name, "mask_limit", material_scalar)
	Unit.set_unit_visibility(unit, self._show_magazine, true)
	Unit.set_visibility(unit, "vg_bullet_01", ammo > 0, true)
	Unit.set_visibility(unit, "vg_bullet_02", ammo > 1, true)
end

CrossbowMagazineAmmo.set_ammo = function (self, unit, ammo, max_ammo, show_magazine)
	if self._max_ammo ~= max_ammo then
		self._max_ammo = max_ammo
	end

	if self._ammo ~= ammo or self._show_magazine ~= show_magazine then
		self._ammo = ammo
		self._show_magazine = show_magazine

		self:_update_ammo_representation(unit)
	end
end

CrossbowMagazineAmmo.component_data = {
	max_ammo = {
		decimals = 0,
		max = 18,
		min = 1,
		step = 1,
		ui_name = "Max Ammo",
		ui_type = "slider",
		value = 18,
	},
	ammo = {
		decimals = 0,
		max = 18,
		min = 0,
		step = 1,
		ui_name = "Ammo",
		ui_type = "slider",
		value = 14,
	},
	ammo_material_slot_name = {
		ui_name = "Ammo Material Slot Name",
		ui_type = "text_box",
		value = "ammunition_01",
	},
}

return CrossbowMagazineAmmo
