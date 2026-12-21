class_name World
extends Node3D
## Builds the snowy ground and the leafless trees when the game starts.

const GROUND := 1
const TREES := 2

## The hero can walk this far from the middle of the map.
@export var play_radius := 60.0
@export var trees_inside := 130
@export var trees_around_edge := 150
@export var hill_height := 2.2
## Change this number to get a different forest.
@export var forest_seed := 7

var _noise := FastNoiseLite.new()
var _rng := RandomNumberGenerator.new()
var _tree_spots: Array[Vector2] = []


func _ready() -> void:
	_rng.seed = forest_seed
	_noise.seed = forest_seed
	_noise.frequency = 0.018
	_build_ground()
	_plant_trees()


func height_at(x: float, z: float) -> float:
	return _noise.get_noise_2d(x, z) * hill_height


func ground_point(x: float, z: float) -> Vector3:
	return Vector3(x, height_at(x, z), z)


## True when no tree stands within `gap` metres of the spot.
func is_clear(spot: Vector2, gap: float) -> bool:
	for tree in _tree_spots:
		if tree.distance_to(spot) < gap:
			return false
	return true


func _build_ground() -> void:
	var plane := PlaneMesh.new()
	plane.size = Vector2(260, 260)
	plane.subdivide_width = 129
	plane.subdivide_depth = 129
	var arrays := plane.get_mesh_arrays()
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	for i in points.size():
		var p := points[i]
		points[i].y = height_at(p.x, p.z)
		normals[i] = Vector3(
			height_at(p.x - 1, p.z) - height_at(p.x + 1, p.z),
			2.0,
			height_at(p.x, p.z - 1) - height_at(p.x, p.z + 1)
		).normalized()
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

	var bumps := NoiseTexture2D.new()
	bumps.noise = FastNoiseLite.new()
	bumps.noise.frequency = 0.02
	bumps.seamless = true
	bumps.as_normal_map = true
	bumps.bump_strength = 6.0
	var snow := StandardMaterial3D.new()
	snow.albedo_color = Color(0.86, 0.91, 0.98)
	snow.roughness = 0.9
	snow.normal_enabled = true
	snow.normal_texture = bumps
	snow.normal_scale = 0.6
	snow.uv1_triplanar = true
	snow.uv1_scale = Vector3.ONE * 0.12

	var ground := MeshInstance3D.new()
	ground.mesh = mesh
	ground.material_override = snow
	add_child(ground)

	var body := StaticBody3D.new()
	body.collision_layer = GROUND
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	shape.shape = mesh.create_trimesh_shape()
	body.add_child(shape)
	add_child(body)


func _plant_trees() -> void:
	var material := ShaderMaterial.new()
	material.shader = preload("res://shaders/tree.gdshader")
	var kinds: Array[ArrayMesh] = []
	for i in 7:
		var mesh := _make_tree_mesh()
		mesh.surface_set_material(0, material)
		kinds.append(mesh)

	var tries := 0
	while _tree_spots.size() < trees_inside and tries < 5000:
		tries += 1
		var spot := Vector2.from_angle(_rng.randf() * TAU) * play_radius * sqrt(_rng.randf())
		# Keep the starting place open, and leave room to run between trees.
		if spot.length() < 7.0 or not is_clear(spot, 4.2):
			continue
		_tree_spots.append(spot)
	for i in trees_around_edge:
		_tree_spots.append(Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(play_radius + 1.5, play_radius + 28.0))

	for spot in _tree_spots:
		var tree := StaticBody3D.new()
		tree.collision_layer = TREES
		tree.collision_mask = 0
		tree.position = ground_point(spot.x, spot.y) + Vector3.DOWN * 0.15
		tree.rotation.y = _rng.randf() * TAU
		var size := _rng.randf_range(0.85, 1.45)
		var look := MeshInstance3D.new()
		look.mesh = kinds[_rng.randi() % kinds.size()]
		look.scale = Vector3.ONE * size
		tree.add_child(look)
		var trunk := CylinderShape3D.new()
		trunk.radius = 0.3 * size
		trunk.height = 5.0
		var shape := CollisionShape3D.new()
		shape.shape = trunk
		shape.position.y = 2.5
		tree.add_child(shape)
		add_child(tree)


func _make_tree_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lean := Vector3(_rng.randf_range(-0.12, 0.12), 1, _rng.randf_range(-0.12, 0.12)).normalized()
	_add_branch(st, Vector3.ZERO, lean, _rng.randf_range(1.7, 2.3), 0.24, 5)
	return st.commit()


## Adds one branch, then smaller branches growing from its end.
func _add_branch(st: SurfaceTool, from: Vector3, dir: Vector3, length: float, radius: float, depth: int) -> void:
	var to := from + dir * length
	var tip := radius * 0.68 if depth > 0 else 0.004
	_add_limb(st, from, to, radius, tip, depth + 3)
	if depth == 0:
		return
	var side := dir.cross(Vector3.RIGHT if absf(dir.x) < 0.8 else Vector3.FORWARD).normalized()
	var children := 3 if _rng.randf() < 0.45 else 2
	var turn := _rng.randf() * TAU
	for i in children:
		var axis := side.rotated(dir, turn + TAU * i / children + _rng.randf_range(-0.4, 0.4))
		var new_dir := dir.rotated(axis, deg_to_rad(_rng.randf_range(18, 46)))
		new_dir = (new_dir + Vector3.UP * 0.12).normalized()
		_add_branch(st, to, new_dir, length * _rng.randf_range(0.62, 0.85), tip, depth - 1)


func _add_limb(st: SurfaceTool, from: Vector3, to: Vector3, r0: float, r1: float, sides: int) -> void:
	var dir := (to - from).normalized()
	var u := dir.cross(Vector3.RIGHT if absf(dir.x) < 0.8 else Vector3.FORWARD).normalized()
	var v := dir.cross(u)
	for i in sides:
		var a := u * cos(TAU * i / sides) + v * sin(TAU * i / sides)
		var b := u * cos(TAU * (i + 1) / sides) + v * sin(TAU * (i + 1) / sides)
		for corner: Array in [[a, from, r0], [a, to, r1], [b, to, r1], [a, from, r0], [b, to, r1], [b, from, r0]]:
			st.set_normal(corner[0])
			st.add_vertex(corner[1] + corner[0] * corner[2])
