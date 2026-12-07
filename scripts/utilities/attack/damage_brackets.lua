-- chunkname: @scripts/utilities/attack/damage_brackets.lua

local DamageBrackets = {}

DamageBrackets.apply = function (damage, max_health, brackets)
	if damage <= 0 or not max_health or max_health <= 0 or not brackets then
		return damage
	end

	local num_brackets = #brackets

	if num_brackets == 0 then
		Log.info("DamageBrackets", "No damage brackets give for current damage calculation")

		return damage
	end

	local hit_fraction = damage / max_health
	local first_threshold = brackets[1].threshold

	if hit_fraction <= first_threshold then
		Log.info("DamageBrackets", "Damage did not surpass first Threshold, Damage Dealt: %f", damage)

		return damage
	end

	local reduction_fraction = first_threshold

	for ii = 1, num_brackets do
		local bracket = brackets[ii]
		local lower = bracket.threshold

		if hit_fraction <= lower then
			break
		end

		local next_bracket = brackets[ii + 1]
		local upper = next_bracket and math.min(next_bracket.threshold, hit_fraction) or hit_fraction

		reduction_fraction = reduction_fraction + (upper - lower) * bracket.multiplier
	end

	return reduction_fraction * max_health
end

return DamageBrackets
