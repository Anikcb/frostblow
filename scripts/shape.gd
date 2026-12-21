class_name Shape
## A small tool for building smooth 3D shapes from curves.

var points := PackedVector3Array()
var normals := PackedVector3Array()
var uvs := PackedVector2Array()
var faces := PackedInt32Array()


func to_mesh(material: Material = null) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = faces
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, material)
	return mesh


## Adds a curved sheet. `grid[row][column]` goes around in columns and along in rows.
func add_grid(grid: Array[PackedVector3Array], closed: bool, along: PackedFloat32Array) -> void:
	var first := points.size()
	var rows := grid.size()
	var columns := grid[0].size()
	for j in rows:
		for i in columns:
			var before := i - 1 if i > 0 else (columns - 2 if closed else 0)
			var after := i + 1 if i < columns - 1 else (1 if closed else columns - 1)
			var row := clampi(j, 1, rows - 2) if rows > 2 else j
			var across := grid[j][after] - grid[j][before]
			if across.length_squared() < 1e-7:
				across = grid[row][after] - grid[row][before]
			var forward := grid[mini(j + 1, rows - 1)][i] - grid[maxi(j - 1, 0)][i]
			points.append(grid[j][i])
			normals.append(across.cross(forward).normalized())
			uvs.append(Vector2(float(i) / (columns - 1), along[j]))
	for j in rows - 1:
		for i in columns - 1:
			var a := first + j * columns + i
			faces.append_array([a, a + columns, a + columns + 1, a, a + columns + 1, a + 1])


## Turns an outline of (radius, height) points around the middle, like a potter's wheel.
## `folds` makes soft waves near the bottom, and `gap` leaves the front open.
func add_lathe(outline: Array[Vector2], depth := 1.0, folds := 0.0, gap := 0.0, center := Vector3.ZERO, columns := 48) -> void:
	var smooth := _smooth(outline)
	var grid: Array[PackedVector3Array] = []
	var along := PackedFloat32Array()
	var low := outline[0].y
	var high := outline[-1].y
	for spot in smooth:
		var line := PackedVector3Array()
		var wave := folds * pow(clampf(1.0 - (spot.y - low) / maxf(high - low, 0.01), 0.0, 1.0), 1.6)
		for i in columns + 1:
			var angle := PI / 2 + gap + (TAU - 2 * gap) * i / columns
			var r := spot.x + wave * sin(angle * 11.0) + wave * 0.5 * sin(angle * 17.0 + 1.0)
			line.append(center + Vector3(cos(angle) * r, spot.y, -sin(angle) * r * depth))
		grid.append(line)
		along.append(spot.y)
	add_grid(grid, gap == 0.0, along)


func _smooth(outline: Array[Vector2]) -> Array[Vector2]:
	var curve := Curve2D.new()
	for i in outline.size():
		var pull := Vector2.ZERO
		if i > 0 and i < outline.size() - 1:
			pull = (outline[i + 1] - outline[i - 1]) / 6.0
		curve.add_point(outline[i], -pull, pull)
	var result: Array[Vector2] = []
	for spot in curve.tessellate(3, 6.0):
		result.append(spot)
	return result


## A soft round shape, bent and stretched by `size`.
func add_ball(center: Vector3, size: Vector3, turn := Vector3.ZERO, columns := 24) -> void:
	var basis := Basis.from_euler(turn)
	var rows := maxi(columns / 2, 4)
	var grid: Array[PackedVector3Array] = []
	var along := PackedFloat32Array()
	for j in rows + 1:
		var up := -PI / 2 + PI * j / rows
		var line := PackedVector3Array()
		for i in columns + 1:
			var angle := TAU * i / columns
			line.append(center + basis * (Vector3(cos(angle) * cos(up), sin(up), -sin(angle) * cos(up)) * size))
		grid.append(line)
		along.append(center.y + sin(up) * size.y)
	add_grid(grid, true, along)


## A tube through `path`, with one thickness per point. `flat` squeezes it.
func add_tube(path: Array[Vector3], thick: Array[float], loop := false, columns := 14, flat := Vector2.ONE) -> void:
	var curve := Curve3D.new()
	var count := path.size()
	var size_curve: Array[Vector2] = []
	for i in count + (1 if loop else 0):
		var at := i % count
		var pull := Vector3.ZERO
		if loop:
			pull = (path[(at + 1) % count] - path[(at - 1 + count) % count]) / 6.0
		elif at > 0 and at < count - 1:
			pull = (path[at + 1] - path[at - 1]) / 6.0
		curve.add_point(path[at], -pull, pull)
	var steps := count * 5 if not loop else count * 4
	var last := curve.point_count - 1
	var grid: Array[PackedVector3Array] = []
	var along := PackedFloat32Array()
	var side := Vector3.ZERO
	var total := 0.0
	var old := curve.samplef(0.0)
	for j in steps + 1:
		var t := float(last) * j / steps
		var here := curve.samplef(t)
		var way := (curve.samplef(minf(t + 0.05, last)) - curve.samplef(maxf(t - 0.05, 0.0))).normalized()
		if loop and (j == 0 or j == steps):
			way = (curve.samplef(0.05) - curve.samplef(last - 0.05)).normalized()
		if loop:
			side = Vector3.UP.cross(way).normalized()
		elif side == Vector3.ZERO:
			side = way.cross(Vector3.UP if absf(way.y) < 0.9 else Vector3.RIGHT).normalized()
		else:
			side = (side - way * side.dot(way)).normalized()
		var other := way.cross(side)
		var index := mini(int(t), last - 1)
		var r := lerpf(thick[index % thick.size()], thick[(index + 1) % thick.size()], smoothstep(0.0, 1.0, t - index))
		var line := PackedVector3Array()
		for i in columns + 1:
			var angle := TAU * i / columns
			line.append(here + side * cos(angle) * r * flat.x + other * sin(angle) * r * flat.y)
		grid.append(line)
		total += here.distance_to(old)
		old = here
		along.append(total)
	add_grid(grid, true, along)
