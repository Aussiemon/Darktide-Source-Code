-- chunkname: @scripts/utilities/breed_queries.lua

local Breed = require("scripts/utilities/breed")
local Breeds = require("scripts/settings/breed/breeds")
local minion_breeds_array = {}
local minion_breeds_by_name = {}
local minion_breed_names_array = {}

for name, breed in pairs(Breeds) do
	if Breed.is_minion(breed) then
		minion_breeds_array[#minion_breeds_array + 1] = breed
		minion_breeds_by_name[name] = breed
		minion_breed_names_array[#minion_breed_names_array + 1] = name
	end
end

local player_breeds_array = {}
local player_breeds_by_name = {}
local player_breed_names_array = {}

for name, breed in pairs(Breeds) do
	if Breed.is_player(breed) then
		player_breeds_array[#player_breeds_array + 1] = breed
		player_breeds_by_name[name] = breed
		player_breed_names_array[#player_breed_names_array + 1] = name
	end
end

local minion_companion_breeds_array = {}
local minion_companion_breeds_by_name = {}
local minion_companion_breed_names_array = {}

for name, breed in pairs(Breeds) do
	if Breed.is_companion(breed) then
		minion_companion_breeds_array[#minion_companion_breeds_array + 1] = breed
		minion_companion_breeds_by_name[name] = breed
		minion_companion_breed_names_array[#minion_companion_breed_names_array + 1] = name
	end
end

local BreedQueries = {}

BreedQueries.match_minions_by_tags = function (template_breed_tags, optional_excluded_breed_tags, wanted_sub_faction)
	local best_breeds = {}
	local num_template_breed_tags = #template_breed_tags

	for ii = 1, #minion_breeds_array do
		repeat
			local breed = minion_breeds_array[ii]
			local sub_faction = breed.sub_faction_name

			if not breed.can_be_used_for_all_factions and sub_faction ~= wanted_sub_faction then
				break
			end

			local minion_breed_tags = breed.tags

			if optional_excluded_breed_tags then
				local is_excluded = false

				for h = 1, #optional_excluded_breed_tags do
					local excluded_tag = optional_excluded_breed_tags[h]

					if minion_breed_tags[excluded_tag] then
						is_excluded = true

						break
					end
				end

				if is_excluded then
					break
				end
			end

			for jj = 1, num_template_breed_tags do
				local tags = template_breed_tags[jj]
				local has_all_tags = true

				for kk = 1, #tags do
					local tag = tags[kk]

					if not minion_breed_tags[tag] then
						has_all_tags = false

						break
					end
				end

				if has_all_tags then
					best_breeds[#best_breeds + 1] = breed
				end
			end
		until true
	end

	return best_breeds
end

local affordable_breeds = {}

BreedQueries.pick_random_minion_by_points = function (minion_breeds, points)
	table.clear_array(affordable_breeds, #affordable_breeds)

	for ii = 1, #minion_breeds do
		local breed = minion_breeds[ii]
		local cost = breed.point_cost

		if cost and cost <= points then
			affordable_breeds[#affordable_breeds + 1] = breed
		end
	end

	if #affordable_breeds > 0 then
		local breed_index = math.random(#affordable_breeds)
		local breed = affordable_breeds[breed_index]
		local cost = breed.point_cost
		local amount = math.round(points / cost)

		return breed, amount
	end
end

local cart_amounts = {}
local cart_entries_by_breed = {}

local function _gather_affordable_breeds(minion_breeds, remaining_points, optional_max_per_breed)
	table.clear_array(affordable_breeds, #affordable_breeds)

	for ii = 1, #minion_breeds do
		local breed = minion_breeds[ii]
		local cost = breed.point_cost
		local under_per_breed_cap = not optional_max_per_breed or optional_max_per_breed > (cart_amounts[breed] or 0)

		if cost and cost <= remaining_points and under_per_breed_cap then
			affordable_breeds[#affordable_breeds + 1] = breed
		end
	end

	return #affordable_breeds
end

BreedQueries.pick_random_minion_cart_by_points = function (minion_breeds, points, optional_max_total_amount, optional_max_per_breed)
	table.clear(cart_amounts)
	table.clear(cart_entries_by_breed)

	local cart = {}
	local remaining_points = points
	local total_amount = 0

	while not optional_max_total_amount or total_amount < optional_max_total_amount do
		local num_affordable = _gather_affordable_breeds(minion_breeds, remaining_points, optional_max_per_breed)
		local is_final_purchase = false

		if num_affordable == 0 then
			num_affordable = _gather_affordable_breeds(minion_breeds, remaining_points * 2, optional_max_per_breed)

			if num_affordable == 0 then
				break
			end

			is_final_purchase = true
		end

		local breed = affordable_breeds[math.random(num_affordable)]
		local entry = cart_entries_by_breed[breed]

		if entry then
			entry.amount = entry.amount + 1
		else
			entry = {
				amount = 1,
				breed = breed,
				breed_name = breed.name,
			}
			cart[#cart + 1] = entry
			cart_entries_by_breed[breed] = entry
		end

		cart_amounts[breed] = entry.amount
		remaining_points = remaining_points - breed.point_cost
		total_amount = total_amount + 1

		if is_final_purchase then
			break
		end
	end

	if total_amount == 0 then
		return nil
	end

	return cart, total_amount
end

BreedQueries.add_spawns_mixed_breeds = function (spawners, cart, spawn_side_id, target_side_id, spawned_minion_data, optional_mission_objective_id, optional_aggro_state, optional_group_id, optional_max_health_modifier, optional_spawn_delay)
	local num_spawners = #spawners
	local spawner_queue_id = spawned_minion_data.spawner_queue_id

	if not spawner_queue_id then
		spawner_queue_id = Script.new_map(num_spawners)
		spawned_minion_data.spawner_queue_id = spawner_queue_id
	end

	local spawner_index = 0

	for ii = 1, #cart do
		local entry = cart[ii]
		local breed_name = entry.breed_name
		local breed_lists = {}

		for _ = 1, entry.amount do
			spawner_index = spawner_index % num_spawners + 1

			local breed_list = breed_lists[spawner_index]

			if breed_list then
				breed_list[#breed_list + 1] = breed_name
			else
				breed_lists[spawner_index] = {
					breed_name,
				}
			end
		end

		for list_spawner_index, breed_list in pairs(breed_lists) do
			local spawner = spawners[list_spawner_index]
			local param_table = spawner:request_param_table()

			param_table.target_side_id = target_side_id
			param_table.spawn_delay = optional_spawn_delay
			param_table.mission_objective_id = optional_mission_objective_id
			param_table.group_id = optional_group_id
			param_table.attack_selection_template_name = entry.attack_selection_template_name
			param_table.aggro_state = optional_aggro_state
			param_table.max_health_modifier = optional_max_health_modifier

			local queue_id = spawner:add_spawns(breed_list, spawn_side_id, param_table)
			local queue_ids = spawner_queue_id[spawner]

			if queue_ids then
				queue_ids[#queue_ids + 1] = queue_id
			else
				spawner_queue_id[spawner] = {
					queue_id,
				}
			end
		end
	end
end

BreedQueries.add_spawns_single_breed = function (spawners, breed_name, breed_amount, spawn_side_id, target_side_id, spawned_minion_data, optional_mission_objective_id, optional_attack_selection_template_name, optional_aggro_state, optional_group_id, optional_max_health_modifier, optional_spawn_delay)
	local num_spawners = #spawners
	local breed_lists = {}
	local breed_index = 1

	while breed_index <= breed_amount do
		local spawner_index = (breed_index - 1) % num_spawners + 1
		local breed_list = breed_lists[spawner_index]

		if breed_list then
			breed_list[#breed_list + 1] = breed_name
		else
			breed_lists[spawner_index] = {
				breed_name,
			}
		end

		breed_index = breed_index + 1
	end

	local spawner_queue_id = spawned_minion_data.spawner_queue_id

	if not spawner_queue_id then
		spawner_queue_id = Script.new_map(num_spawners)
		spawned_minion_data.spawner_queue_id = spawner_queue_id
	end

	for ii = 1, #breed_lists do
		local spawner = spawners[ii]
		local param_table = spawner:request_param_table()

		param_table.target_side_id = target_side_id
		param_table.spawn_delay = optional_spawn_delay
		param_table.mission_objective_id = optional_mission_objective_id
		param_table.group_id = optional_group_id
		param_table.attack_selection_template_name = optional_attack_selection_template_name
		param_table.aggro_state = optional_aggro_state
		param_table.max_health_modifier = optional_max_health_modifier

		local queue_id = spawner:add_spawns(breed_lists[ii], spawn_side_id, param_table)
		local queue_ids = spawner_queue_id[spawner]

		if queue_ids then
			queue_ids[#queue_ids + 1] = queue_id
		else
			spawner_queue_id[spawner] = {
				queue_id,
			}
		end
	end
end

BreedQueries.minion_breeds_by_name = function ()
	return minion_breeds_by_name
end

BreedQueries.minion_breeds_array = function ()
	return minion_breeds_array
end

BreedQueries.minion_breed_names_array = function ()
	return minion_breed_names_array
end

BreedQueries.player_breeds_by_name = function ()
	return player_breeds_by_name
end

BreedQueries.player_breeds_array = function ()
	return player_breeds_array
end

BreedQueries.player_breed_names_array = function ()
	return player_breed_names_array
end

BreedQueries.minion_companion_breeds_by_name = function ()
	return minion_companion_breeds_by_name
end

BreedQueries.minion_companion_breeds_array = function ()
	return minion_companion_breeds_array
end

BreedQueries.minion_companion_breed_names_array = function ()
	return minion_companion_breed_names_array
end

return BreedQueries
