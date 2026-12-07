-- chunkname: @scripts/settings/projectile_locomotion/projectile_locomotion_settings.lua

local projectile_locomotion_settings = {}

projectile_locomotion_settings.impact_results = table.enum("stagger", "stick", "removed")

local locomotion_states = table.enum("none", "carried", "deployed", "engine_physics", "manual_physics", "sleep", "socket_lock", "sticky", "true_flight")

projectile_locomotion_settings.states = locomotion_states
projectile_locomotion_settings.moving_states = {
	[locomotion_states.manual_physics] = true,
	[locomotion_states.true_flight] = true,
	[locomotion_states.engine_physics] = true,
}
projectile_locomotion_settings.valid_interaction_states = {
	[locomotion_states.sleep] = true,
	[locomotion_states.manual_physics] = true,
	[locomotion_states.engine_physics] = true,
}
projectile_locomotion_settings.MINIMUM_SPEED_TO_SLEEP = 0.1
projectile_locomotion_settings.MAX_SYNCHRONIZE_COUNTER = 0
projectile_locomotion_settings.NUM_BUFFERED_SNAPSHOTS = 5
projectile_locomotion_settings.MIN_TIME_IN_ENGINE_PHYSICS_BEFORE_SLEEP = 1
projectile_locomotion_settings.MIN_TRAVEL_DISTANCE_TO_INTEGRATE = 0.0035
projectile_locomotion_settings.MIN_SPEED_AFTER_BOUNCE = 0.3
projectile_locomotion_settings.PREDICTION_HISTORY_SIZE = 64
projectile_locomotion_settings.PREDICTION_MAX_EXTRAPOLATION_TIME = 0.5
projectile_locomotion_settings.PREDICTION_SMOOTHING_RATE = 12
projectile_locomotion_settings.PREDICTION_RECONCILE_POSITION_RATE = 8
projectile_locomotion_settings.PREDICTION_VELOCITY_DIVERGENCE_THRESHOLD = 2
projectile_locomotion_settings.PREDICTION_OFFSET_EPSILON = 0.001

return settings("ProjectileLocomotionSettings", projectile_locomotion_settings)
