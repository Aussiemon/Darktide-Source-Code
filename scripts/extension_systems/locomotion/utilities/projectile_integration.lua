-- chunkname: @scripts/extension_systems/locomotion/utilities/projectile_integration.lua

local ProjectileLocomotion = require("scripts/extension_systems/locomotion/utilities/projectile_locomotion")
local GLIDE_GROUND_TOLERANCE = 0.05
local GLIDE_REST_HEIGHT_TOLERANCE = 0.01
local GLIDE_REST_UPRIGHT_ANGLE = 0.01
local ProjectileIntegration = {}

ProjectileIntegration.acceleration = function (velocity, air_drag, gravity)
	local acceleration = -air_drag * Vector3.length(velocity) * velocity

	acceleration.z = acceleration.z - gravity

	return acceleration
end

ProjectileIntegration.integrate_step = function (position, velocity, acceleration, air_drag, gravity, dt)
	local new_position = position + dt * velocity + dt * dt * 0.5 * acceleration
	local new_acceleration = ProjectileIntegration.acceleration(velocity, air_drag, gravity)
	local new_velocity = velocity + dt * 0.5 * (acceleration + new_acceleration)

	return new_position, new_velocity, new_acceleration
end

ProjectileIntegration.rotate_upright = function (rotation, upright_rate, dt)
	return Quaternion.lerp(rotation, Quaternion.flat_no_roll(rotation), 1 - math.exp(-upright_rate * dt))
end

ProjectileIntegration.glide = function (physics_world, integrator_parameters, radius, position, velocity, rotation, time_since_start, dt)
	local glide = integrator_parameters.glide
	local collision_filter = integrator_parameters.collision_filter
	local clearance_alpha = math.min(time_since_start / glide.ground_clearance_time, 1)
	local clearance = math.lerp(radius, glide.ground_clearance, math.ease_in_out_sine(clearance_alpha))
	local ground_hit, _, ground_distance, ground_normal = PhysicsWorld.raycast(physics_world, position, Vector3.down(), clearance + GLIDE_GROUND_TOLERANCE, "closest", "types", "statics", "collision_filter", collision_filter)

	if not ground_hit or Vector3.dot(ground_normal, Vector3.up()) < glide.min_ground_normal_dot then
		return position, velocity, false
	end

	local penetration = clearance - ground_distance
	local frequency = glide.spring_frequency
	local gravity_compensation = integrator_parameters.gravity * math.clamp(penetration / GLIDE_GROUND_TOLERANCE + 1, 0, 1)
	local spring_acceleration = frequency * frequency * math.max(penetration, 0) + gravity_compensation
	local vertical_speed = velocity.z
	local new_vertical_speed = (vertical_speed + spring_acceleration * dt) / (1 + 2 * glide.spring_damping_ratio * frequency * dt)
	local rise = (new_vertical_speed - vertical_speed) * dt

	if radius > ground_distance + rise then
		rise = radius - ground_distance
		new_vertical_speed = math.max(new_vertical_speed, 0)
	end

	local blocked_by_ceiling = false

	if rise > 0 then
		local ceiling_hit, _, ceiling_distance = PhysicsWorld.raycast(physics_world, position, Vector3.up(), rise + radius, "closest", "types", "statics", "collision_filter", collision_filter)

		if ceiling_hit then
			rise = math.max(ceiling_distance - radius, 0)
			new_vertical_speed = math.min(new_vertical_speed, 0)
			blocked_by_ceiling = true
		end
	end

	local friction = math.exp(-glide.ground_friction * dt)

	position = position + Vector3(0, 0, rise)
	velocity = Vector3(velocity.x * friction, velocity.y * friction, new_vertical_speed)

	local is_upright = not integrator_parameters.upright_rate or Quaternion.angle(rotation, Quaternion.flat_no_roll(rotation)) < GLIDE_REST_UPRIGHT_ANGLE
	local at_clearance = blocked_by_ceiling or math.abs(penetration - rise) <= GLIDE_REST_HEIGHT_TOLERANCE
	local at_rest = clearance_alpha >= 1 and at_clearance and Vector3.length(velocity) < glide.rest_speed and is_upright

	return position, velocity, at_rest
end

ProjectileIntegration.integrate_position = function (physics_world, integration_data, dt, t, time_step_multiplier, dont_draw)
	local velocity = integration_data.velocity
	local position = integration_data.position
	local acceleration = integration_data.acceleration
	local gravity = integration_data.gravity
	local air_drag = integration_data.air_drag
	local collision_filter = integration_data.collision_filter

	time_step_multiplier = time_step_multiplier or 1

	local new_position = position
	local new_velocity = velocity
	local new_acceleration = acceleration

	for i = 1, time_step_multiplier do
		new_position, new_velocity, new_acceleration = ProjectileIntegration.integrate_step(new_position, new_velocity, new_acceleration, air_drag, gravity, dt)
	end

	dt = dt * time_step_multiplier

	local position_after_impact, velocity_after_impact = ProjectileLocomotion.impact_detection_and_resolution(integration_data, new_position, new_velocity, physics_world, collision_filter, dt, dont_draw, false)
	local integrator_parameters = integration_data.integrator_parameters

	if integrator_parameters.glide and integration_data.integrate then
		local at_rest

		position_after_impact, velocity_after_impact, at_rest = ProjectileIntegration.glide(physics_world, integrator_parameters, integration_data.radius, position_after_impact, velocity_after_impact, integration_data.rotation, integration_data.time_since_start + dt, dt)
		integration_data.last_hit_detection_position = position_after_impact
		integration_data.integrate = not at_rest
	end

	integration_data.previous_position = position
	integration_data.position = position_after_impact
	integration_data.velocity = velocity_after_impact
	integration_data.acceleration = new_acceleration
	integration_data.time_since_start = integration_data.time_since_start + dt

	return position_after_impact
end

ProjectileIntegration.integrate_rotation = function (physics_world, integration_data, dt, t)
	local angular_velocity = integration_data.angular_velocity
	local have_bounced = integration_data.have_bounced
	local rotate_towards_direction = integration_data.rotate_towards_direction

	if not have_bounced and rotate_towards_direction then
		local previous_rotation = integration_data.rotation
		local previous_up = Quaternion.up(previous_rotation)
		local direction = integration_data.velocity
		local angle = -angular_velocity.x * dt
		local up_rotator = Quaternion.axis_angle(direction, angle)
		local new_up = Quaternion.rotate(up_rotator, previous_up)
		local rotation = Quaternion.look(direction, new_up)

		integration_data.rotation = rotation
	else
		local new_rotation = Quaternion.from_elements(angular_velocity.x, angular_velocity.y, angular_velocity.z, 0)

		new_rotation = Quaternion.multiply_scalar(new_rotation, 0.5)

		local rotation = integration_data.rotation
		local spin = Quaternion.multiply(rotation, new_rotation)

		spin = Quaternion.multiply_scalar(spin, dt)
		rotation = Quaternion.add_elements(rotation, spin)
		rotation = Quaternion.normalize(rotation)
		integration_data.rotation = rotation

		return rotation
	end
end

ProjectileIntegration.integrate = function (physics_world, integration_data, dt, t, is_server, time_step_multiplier, dont_draw)
	if integration_data.integrate then
		local previus_position = integration_data.position
		local new_position = ProjectileIntegration.integrate_position(physics_world, integration_data, dt, t, time_step_multiplier, dont_draw)
		local _ = ProjectileIntegration.integrate_rotation(physics_world, integration_data, dt, t)
		local upright_rate = integration_data.upright_rate

		if upright_rate then
			integration_data.rotation = ProjectileIntegration.rotate_upright(integration_data.rotation, upright_rate, dt)
		end

		ProjectileLocomotion.check_suppression(physics_world, integration_data, previus_position, new_position, is_server, dt, t)
	end
end

return ProjectileIntegration
