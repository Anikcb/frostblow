class_name Gust
extends Node3D
## One shot of the blow gun: a ring of wind that blows away the first snowman it meets.

## The gun that made this wind, one of Choices.GUNS.
var gun: Dictionary
var direction := Vector3.FORWARD
var _travelled := 0.0


static func shoot(parent: Node, from: Vector3, towards: Vector3, from_gun: Dictionary) -> void:
	var gust := Gust.new()
	gust.gun = from_gun
	gust.direction = towards.normalized()
	gust.process_mode = PROCESS_MODE_PAUSABLE
	parent.add_child(gust)
	gust.global_position = from
	gust.look_at(from + gust.direction, Vector3.UP if absf(gust.direction.y) < 0.95 else Vector3.RIGHT)


func _ready() -> void:
	var air := StandardMaterial3D.new()
	air.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	air.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	air.albedo_color = Color(0.35, 0.72, 1.0, 0.6)
	for i in 3:
		var ring := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.outer_radius = 0.42 - i * 0.1
		torus.inner_radius = torus.outer_radius - 0.07
		torus.material = air
		ring.mesh = torus
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ring.rotation.x = PI / 2
		ring.position.z = i * 0.45
		add_child(ring)
	scale = Vector3.ONE * 0.4
	create_tween().tween_property(self, "scale", Vector3.ONE * 1.36 * gun.size, 0.6)


func _physics_process(delta: float) -> void:
	var from := global_position
	var to: Vector3 = from + direction * gun.speed * delta

	# The first thing on the way stops the wind: a tree, the ground or a snowman.
	var query := PhysicsRayQueryParameters3D.create(from, to, World.GROUND | World.TREES)
	var wall := get_world_3d().direct_space_state.intersect_ray(query)
	if wall:
		to = wall.position

	var hit: Snowman = null
	var hit_distance := INF
	for snowman: Snowman in get_tree().get_nodes_in_group("snowmen"):
		var middle := snowman.middle()
		var near := Geometry3D.get_closest_point_to_segment(middle, from, to)
		if near.distance_to(middle) < gun.size and from.distance_to(middle) < hit_distance:
			hit = snowman
			hit_distance = from.distance_to(middle)
	if hit:
		var push := direction
		push.y = 0.0
		hit.blow_away(push.normalized())
		queue_free()
		return

	global_position = to
	_travelled += gun.speed * delta
	if wall:
		SnowBurst.make(get_parent(), to, wall.normal * 2.0, 14, 0.7)
		queue_free()
	elif _travelled > gun.reach:
		queue_free()
