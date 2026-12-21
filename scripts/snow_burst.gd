class_name SnowBurst
extends CPUParticles3D
## A puff of snow that plays once and removes itself.


static func make(parent: Node, at: Vector3, push: Vector3, flakes: int, seconds: float) -> void:
	var burst := SnowBurst.new()
	burst.process_mode = PROCESS_MODE_PAUSABLE
	burst.amount = flakes
	burst.lifetime = seconds
	burst.one_shot = true
	burst.explosiveness = 0.9
	var ball := SphereMesh.new()
	ball.radius = 0.09
	ball.height = 0.18
	ball.radial_segments = 8
	ball.rings = 4
	var snow := StandardMaterial3D.new()
	snow.albedo_color = Color(0.93, 0.96, 1.0)
	ball.material = snow
	burst.mesh = ball
	burst.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	burst.emission_sphere_radius = 0.5
	burst.direction = push.normalized() if push.length() > 0.01 else Vector3.UP
	burst.spread = 55.0
	burst.initial_velocity_min = 2.0
	burst.initial_velocity_max = 4.0 + push.length()
	burst.scale_amount_min = 0.3
	burst.scale_amount_max = 1.4
	burst.finished.connect(burst.queue_free)
	parent.add_child(burst)
	burst.global_position = at
	burst.emitting = true
