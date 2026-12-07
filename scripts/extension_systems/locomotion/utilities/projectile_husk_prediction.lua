-- chunkname: @scripts/extension_systems/locomotion/utilities/projectile_husk_prediction.lua

local ProjectileIntegration = require("scripts/extension_systems/locomotion/utilities/projectile_integration")
local ProjectileIntegrationData = require("scripts/extension_systems/locomotion/utilities/projectile_integration_data")
local ProjectileLocomotion = require("scripts/extension_systems/locomotion/utilities/projectile_locomotion")
local ProjectileLocomotionSettings = require("scripts/settings/projectile_locomotion/projectile_locomotion_settings")
local MIN_SPEED_AFTER_BOUNCE = ProjectileLocomotionSettings.MIN_SPEED_AFTER_BOUNCE
local MIN_TRAVEL_DISTANCE_TO_INTEGRATE = ProjectileLocomotionSettings.MIN_TRAVEL_DISTANCE_TO_INTEGRATE
local PREDICTION_HISTORY_SIZE = ProjectileLocomotionSettings.PREDICTION_HISTORY_SIZE
local PREDICTION_MAX_EXTRAPOLATION_TIME = ProjectileLocomotionSettings.PREDICTION_MAX_EXTRAPOLATION_TIME
local PREDICTION_OFFSET_EPSILON = ProjectileLocomotionSettings.PREDICTION_OFFSET_EPSILON
local PREDICTION_RECONCILE_POSITION_RATE = ProjectileLocomotionSettings.PREDICTION_RECONCILE_POSITION_RATE
local PREDICTION_SMOOTHING_RATE = ProjectileLocomotionSettings.PREDICTION_SMOOTHING_RATE
local PREDICTION_VELOCITY_DIVERGENCE_THRESHOLD = ProjectileLocomotionSettings.PREDICTION_VELOCITY_DIVERGENCE_THRESHOLD
local ProjectileHuskPrediction = {}

local function _history_index(step)
	return step % PREDICTION_HISTORY_SIZE + 1
end

local function _has_history(data, step)
	return step <= data.step and step > data.step - data.history_count
end

local function _store_history(data, step)
	local index = _history_index(step)

	data.history_position[index]:store(data.position:unbox())
	data.history_velocity[index]:store(data.velocity:unbox())
end

local function _set_visual_offset(data, offset)
	data.visual_offset:store(offset)

	data.has_visual_offset = Vector3.length(offset) > PREDICTION_OFFSET_EPSILON
end

local function _decay_visual_offset(data, rate, dt)
	local offset = data.visual_offset:unbox() * math.exp(-rate * dt)

	_set_visual_offset(data, offset)

	return offset
end

local function _find_hit(data, physics_world, from, to, travel_direction, travel_distance, bounce_unit)
	local integrator_parameters = data.integrator_parameters
	local hits = ProjectileLocomotion.projectile_cast(physics_world, from, to, travel_direction, travel_distance, integrator_parameters.collision_filter, data.radius, false, integrator_parameters.statics_radius, integrator_parameters.statics_raycast, integrator_parameters.collision_types)

	for ii = 1, #hits do
		local hit = hits[ii]
		local hit_position = hit.position or hit[1]
		local hit_unit = Actor.unit(hit.actor or hit[4])

		if ProjectileLocomotion.check_collision(hit_unit, hit_position, data, bounce_unit) then
			return hit_position, hit.normal or hit[3], hit_unit
		end
	end

	return nil
end

local function _resolve_collision(data, physics_world, step, position, new_position, new_velocity, dt)
	local integrator_parameters = data.integrator_parameters
	local coefficient_of_restitution = integrator_parameters.coefficient_of_restitution
	local radius = data.radius
	local bounce_unit

	for _ = 1, 2 do
		local travel_vector = new_position - position
		local travel_distance = Vector3.length(travel_vector)

		if travel_distance <= MIN_TRAVEL_DISTANCE_TO_INTEGRATE then
			break
		end

		local travel_direction = Vector3.normalize(travel_vector)
		local hit_position, hit_normal, hit_unit = _find_hit(data, physics_world, position, new_position, travel_direction, travel_distance, bounce_unit)

		if not hit_position then
			break
		end

		bounce_unit = hit_unit

		local current_speed = Vector3.length(new_velocity)
		local bounce_position = Geometry.closest_point_on_line(hit_position + hit_normal * radius, position, new_position)
		local time_to_bounce = current_speed > 0 and Vector3.distance(bounce_position, position) / current_speed or 0
		local time_left = dt - math.min(time_to_bounce, dt)
		local has_bounced_once = data.first_bounce_step ~= nil

		data.first_bounce_step = data.first_bounce_step or step

		local glide_surface = ProjectileLocomotion.is_glide_surface(integrator_parameters, hit_normal)

		if coefficient_of_restitution <= 0 and not glide_surface then
			data.integrating = false

			return bounce_position, Vector3.zero()
		end

		local new_speed

		if glide_surface then
			new_velocity = new_velocity - Vector3.dot(new_velocity, hit_normal) * hit_normal
			new_speed = Vector3.length(new_velocity)
		else
			local dot = Vector3.dot(travel_direction, hit_normal)

			new_speed = current_speed * coefficient_of_restitution
			new_velocity = new_speed * (travel_direction - 2 * dot * hit_normal)
		end

		position = bounce_position
		new_position = bounce_position + new_velocity * time_left

		if has_bounced_once and new_speed < MIN_SPEED_AFTER_BOUNCE and not integrator_parameters.glide then
			data.integrating = false

			return new_position, Vector3.zero()
		end
	end

	return new_position, new_velocity
end

local function _step(data, physics_world, dt)
	local step = data.step + 1
	local position = data.position:unbox()
	local rotation = data.rotation:unbox()

	data.previous_position:store(position)
	data.previous_rotation:store(rotation)

	if data.integrating then
		local new_position, new_velocity, new_acceleration = ProjectileIntegration.integrate_step(position, data.velocity:unbox(), data.acceleration:unbox(), data.air_drag, data.gravity, dt)

		new_position, new_velocity = _resolve_collision(data, physics_world, step, position, new_position, new_velocity, dt)

		local integrator_parameters = data.integrator_parameters

		if integrator_parameters.glide and data.integrating then
			local at_rest

			new_position, new_velocity, at_rest = ProjectileIntegration.glide(physics_world, integrator_parameters, data.radius, new_position, new_velocity, rotation, step * dt, dt)
			data.integrating = not at_rest
		end

		data.position:store(new_position)
		data.velocity:store(new_velocity)
		data.acceleration:store(new_acceleration)

		local upright_rate = data.upright_rate

		if upright_rate then
			data.rotation:store(ProjectileIntegration.rotate_upright(rotation, upright_rate, dt))
		end
	end

	data.step = step
	data.history_count = math.min(data.history_count + 1, PREDICTION_HISTORY_SIZE)

	_store_history(data, step)
end

local function _simulate_to_step(data, physics_world, target_step, fixed_time_step)
	local num_steps = math.min(target_step - data.step, PREDICTION_HISTORY_SIZE)

	for _ = 1, num_steps do
		_step(data, physics_world, fixed_time_step)
	end
end

local function _resimulate(data, physics_world, server_step, server_position, server_rotation, server_velocity, fixed_time_step)
	local target_step = data.step
	local old_position = data.position:unbox()

	data.step = server_step
	data.integrating = true

	if data.first_bounce_step and server_step < data.first_bounce_step then
		data.first_bounce_step = nil
	end

	data.position:store(server_position)
	data.previous_position:store(server_position)
	data.rotation:store(server_rotation)
	data.previous_rotation:store(server_rotation)
	data.velocity:store(server_velocity)
	data.acceleration:store(ProjectileIntegration.acceleration(server_velocity, data.air_drag, data.gravity))

	data.history_count = 1

	_store_history(data, server_step)
	_simulate_to_step(data, physics_world, target_step, fixed_time_step)
	_set_visual_offset(data, data.visual_offset:unbox() + old_position - data.position:unbox())
end

local function _shift(data, correction)
	data.position:store(data.position:unbox() + correction)
	data.previous_position:store(data.previous_position:unbox() + correction)
	_set_visual_offset(data, data.visual_offset:unbox() - correction)

	local history_position = data.history_position

	for step = data.step - data.history_count + 1, data.step do
		local box = history_position[_history_index(step)]

		box:store(box:unbox() + correction)
	end
end

ProjectileHuskPrediction.create_data = function (locomotion_template, locomotion_extension, projectile_unit)
	local integrator_parameters = locomotion_template.integrator_parameters
	local mass, radius = ProjectileIntegrationData.mass_radius(locomotion_template, locomotion_extension)
	local history_position = Script.new_array(PREDICTION_HISTORY_SIZE)
	local history_velocity = Script.new_array(PREDICTION_HISTORY_SIZE)

	for i = 1, PREDICTION_HISTORY_SIZE do
		history_position[i] = Vector3Box()
		history_velocity[i] = Vector3Box()
	end

	local data = {
		first_bounce_step = nil,
		has_visual_offset = false,
		history_count = 0,
		integrating = false,
		is_predicting = false,
		last_server_t = 0,
		launch_frame = 0,
		launch_t = 0,
		owner_unit = nil,
		server_launch_seen = false,
		step = 0,
		projectile_unit = projectile_unit,
		position = Vector3Box(),
		previous_position = Vector3Box(),
		velocity = Vector3Box(),
		acceleration = Vector3Box(),
		rotation = QuaternionBox(Quaternion.identity()),
		previous_rotation = QuaternionBox(Quaternion.identity()),
		visual_offset = Vector3Box(),
		history_position = history_position,
		history_velocity = history_velocity,
		air_drag = ProjectileIntegrationData.air_drag(integrator_parameters, mass, radius),
		gravity = integrator_parameters.gravity,
		upright_rate = integrator_parameters.upright_rate,
		radius = radius,
		integrator_parameters = integrator_parameters,
	}

	return data
end

ProjectileHuskPrediction.launch = function (data, position, rotation, velocity, owner_unit, launch_frame, t)
	data.is_predicting = true
	data.integrating = true
	data.launch_frame = launch_frame
	data.launch_t = t
	data.last_server_t = t
	data.server_launch_seen = false
	data.step = 0
	data.first_bounce_step = nil
	data.owner_unit = owner_unit

	data.position:store(position)
	data.previous_position:store(position)
	data.velocity:store(velocity)
	data.acceleration:store(Vector3.zero())
	data.rotation:store(rotation)
	data.previous_rotation:store(rotation)

	data.history_count = 1

	_store_history(data, 0)
end

ProjectileHuskPrediction.fixed_update = function (data, physics_world, frame, fixed_time_step)
	_simulate_to_step(data, physics_world, frame - data.launch_frame + 1, fixed_time_step)
end

ProjectileHuskPrediction.reconcile = function (data, physics_world, server_step, server_position, server_rotation, previous_server_step, previous_server_position, fixed_time_step, t)
	data.last_server_t = t
	data.server_launch_seen = true

	if not _has_history(data, server_step) then
		return
	end

	local history_position = data.history_position[_history_index(server_step)]:unbox()

	if previous_server_step and previous_server_step < server_step and _has_history(data, previous_server_step) then
		local span_t = (server_step - previous_server_step) * fixed_time_step
		local server_velocity = (server_position - previous_server_position) / span_t
		local predicted_velocity = (history_position - data.history_position[_history_index(previous_server_step)]:unbox()) / span_t

		if Vector3.distance(server_velocity, predicted_velocity) > PREDICTION_VELOCITY_DIVERGENCE_THRESHOLD then
			local velocity = server_velocity + 0.5 * span_t * ProjectileIntegration.acceleration(server_velocity, data.air_drag, data.gravity)

			_resimulate(data, physics_world, server_step, server_position, server_rotation, velocity, fixed_time_step)

			return
		end
	end

	local correction = server_position - history_position
	local correction_distance = Vector3.length(correction)

	if correction_distance <= MIN_TRAVEL_DISTANCE_TO_INTEGRATE then
		return
	end

	local position = data.position:unbox()

	if _find_hit(data, physics_world, position, position + correction, correction / correction_distance, correction_distance) then
		local history_velocity = data.history_velocity[_history_index(server_step)]:unbox()

		_resimulate(data, physics_world, server_step, server_position, server_rotation, history_velocity, fixed_time_step)

		return
	end

	_shift(data, correction)
end

ProjectileHuskPrediction.settle = function (data, server_position, t)
	data.last_server_t = t
	data.server_launch_seen = true

	local position = data.position:unbox()

	data.integrating = false

	data.velocity:store(Vector3.zero())
	data.position:store(server_position)
	data.previous_position:store(server_position)
	data.previous_rotation:store(data.rotation:unbox())
	_set_visual_offset(data, data.visual_offset:unbox() + position - server_position)
end

ProjectileHuskPrediction.set_visual_offset = function (data, offset)
	_set_visual_offset(data, offset)
end

ProjectileHuskPrediction.render_transform = function (data, dt, t, last_fixed_t, fixed_time_step)
	local alpha = math.clamp((t - last_fixed_t) / fixed_time_step, 0, 1)
	local position = Vector3.lerp(data.previous_position:unbox(), data.position:unbox(), alpha)
	local rotation = Quaternion.lerp(data.previous_rotation:unbox(), data.rotation:unbox(), alpha)

	return position + _decay_visual_offset(data, PREDICTION_RECONCILE_POSITION_RATE, dt), rotation
end

ProjectileHuskPrediction.has_expired = function (data, t)
	local reference_t = data.server_launch_seen and data.last_server_t or data.launch_t

	return t - reference_t > PREDICTION_MAX_EXTRAPOLATION_TIME
end

ProjectileHuskPrediction.stop = function (data, rendered_position, authoritative_position)
	data.is_predicting = false

	_set_visual_offset(data, rendered_position - authoritative_position)
end

ProjectileHuskPrediction.converge_offset = function (data, dt)
	return _decay_visual_offset(data, PREDICTION_SMOOTHING_RATE, dt)
end

return ProjectileHuskPrediction
