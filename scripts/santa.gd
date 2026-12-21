class_name Santa
extends Node3D
## Builds the four Santas from curves: velvet coats, fluffy fur, belts and boots.
## Every Santa faces -Z and has the parts LegLeft and LegRight, which hero.gd swings.

const FUR := preload("res://shaders/fur.gdshader")
const CLOTH := preload("res://shaders/cloth.gdshader")
const FUR_LAYERS := 32

## Outline of the closed coat as (radius, height), from the hem to the neck.
const COAT: Array[Vector2] = [
	Vector2(0.45, 0.4), Vector2(0.415, 0.56), Vector2(0.385, 0.74), Vector2(0.375, 0.9),
	Vector2(0.36, 1.03), Vector2(0.325, 1.18), Vector2(0.27, 1.3), Vector2(0.18, 1.4), Vector2(0.09, 1.46),
]
const DEPTH := 0.92

var _skin := _plain(Color(0.9, 0.62, 0.5), 0.0, 0.55)
var _black := _plain(Color(0.025, 0.025, 0.03), 0.1, 0.18)
var _gold := _plain(Color(0.98, 0.7, 0.28), 0.9, 0.2)
var _silver := _plain(Color(0.86, 0.88, 0.93), 0.9, 0.18)


static func make(style: String) -> Santa:
	var santa := Santa.new()
	santa.name = "Santa"
	santa.call("_make_" + style)
	return santa


# --- The four looks ---------------------------------------------------------

func _make_neon() -> void:
	var velvet := _cloth(Color(0.46, 0.003, 0.012), Color(1.0, 0.2, 0.18))
	var white := _fur(Color(0.95, 0.94, 0.95), 0.05, 95.0)
	_coat(velvet, white)
	_legs(velvet, white)
	_arms(velvet, white, _plain(Color(0.9, 0.92, 0.95), 0.0, 0.5))
	_face(Color(0.96, 0.95, 0.96), 0.026, 1.0)
	_beard(_fur(Color(0.96, 0.95, 0.96), 0.055, 75.0, 0.55, 0.03), 1.12, 0.215, 0.022)
	_hat(velvet, white)
	_belt(_black, _gold)
	_goggles()


func _make_silver() -> void:
	var silk := _cloth(Color(0.62, 0.64, 0.72), Color(0.9, 0.93, 1), 1, Color(0.97, 0.98, 1.0), Vector2(21, 11))
	var satin := _cloth(Color(0.4, 0.41, 0.47), Color(1, 1, 1))
	var grey := _fur(Color(0.42, 0.41, 0.53), 0.05, 95.0)
	# A long open coat over a patterned vest.
	var robe := Shape.new()
	robe.add_lathe([
		Vector2(0.53, 0.32), Vector2(0.48, 0.5), Vector2(0.435, 0.72), Vector2(0.405, 0.9),
		Vector2(0.38, 1.05), Vector2(0.34, 1.19), Vector2(0.28, 1.31), Vector2(0.19, 1.41), Vector2(0.1, 1.46),
	], DEPTH, 0.03, 0.52)
	_add(robe, silk)
	var trim := Shape.new()
	var hem: Array[Vector3] = []
	for i in 25:
		var angle := PI / 2 + 0.52 + (TAU - 1.04) * i / 24
		hem.append(Vector3(cos(angle) * 0.53, 0.33, -sin(angle) * 0.53 * DEPTH))
	trim.add_tube(hem, [0.055])
	for side: float in [-1.0, 1.0]:
		var edge: Array[Vector3] = []
		for spot: Vector2 in [Vector2(0.53, 0.33), Vector2(0.46, 0.6), Vector2(0.415, 0.86), Vector2(0.385, 1.04), Vector2(0.33, 1.2), Vector2(0.21, 1.36)]:
			var angle := PI / 2 + side * 0.52
			edge.append(Vector3(cos(angle) * spot.x, spot.y, -sin(angle) * spot.x * DEPTH))
		trim.add_tube(edge, [0.05, 0.05, 0.05, 0.05, 0.05, 0.045])
	_add_fur(trim, grey)
	var vest := Shape.new()
	vest.add_lathe([Vector2(0.33, 0.68), Vector2(0.355, 0.8), Vector2(0.355, 0.95), Vector2(0.33, 1.1), Vector2(0.27, 1.25), Vector2(0.1, 1.42)], DEPTH)
	_add(vest, _cloth(Color(0.1, 0.1, 0.13), Color(1, 1, 1), 2, Color(0.82, 0.83, 0.88), Vector2(14, 10)))
	var lace := Shape.new()
	lace.add_tube([Vector3(0, 0.68, -0.31), Vector3(0, 0.82, -0.335), Vector3(0, 0.97, -0.33), Vector3(0, 1.1, -0.31)], [0.012])
	for y: float in [0.76, 0.88, 1.0]:
		lace.add_ball(Vector3(0, y, -0.345), Vector3.ONE * 0.026, Vector3.ZERO, 14)
	_add(lace, _silver)
	_legs(satin, grey, true)
	_arms(silk, grey, _plain(Color(0.93, 0.93, 0.96), 0.0, 0.8))
	_face(Color(0.97, 0.97, 0.98), 0.02, 1.0)
	_beard(_fur(Color(0.97, 0.97, 0.98), 0.06, 100.0, 0.14), 1.04, 0.2, 0.004)
	_hat(silk, grey)
	_glasses()
	_sack_with_teddy(silk, grey)
	_gift(Vector3(-0.46, 0.8, -0.12))


func _make_royal() -> void:
	var velvet := _cloth(Color(0.02, 0.035, 0.17), Color(0.3, 0.45, 1.0), 3, Color(0.95, 0.68, 0.26), Vector2(14, 7))
	var plain := _cloth(Color(0.02, 0.035, 0.17), Color(0.3, 0.45, 1.0))
	var ermine := _fur(Color(0.96, 0.94, 0.89), 0.045, 100.0)
	_coat(velvet, ermine)
	_legs(plain, ermine)
	_arms(plain, ermine, _plain(Color(0.95, 0.93, 0.88), 0.0, 0.5))
	_face(Color(0.93, 0.93, 0.95), 0.02, 0.9)
	_beard(_fur(Color(0.93, 0.93, 0.95), 0.05, 90.0, 0.25, 0.012), 1.16, 0.19, 0.01)
	_hat(plain, ermine)
	_belt(_plain(Color(0.45, 0.02, 0.05), 0.0, 0.35), _gold)
	# A short royal cape of fur with small dark tails.
	var cape := Shape.new()
	cape.add_lathe([Vector2(0.405, 1.12), Vector2(0.38, 1.22), Vector2(0.32, 1.32), Vector2(0.21, 1.42), Vector2(0.12, 1.47)], DEPTH, 0.0, 0.5)
	_add_fur(cape, ermine)
	var tails := Shape.new()
	for row in 2:
		for i in 11:
			var angle := PI / 2 + 0.7 + (TAU - 1.4) * (i + row * 0.5) / 10.5
			var r := 0.435 - row * 0.05
			tails.add_ball(Vector3(cos(angle) * r, 1.19 + row * 0.1, -sin(angle) * r * DEPTH), Vector3(0.012, 0.032, 0.012), Vector3.ZERO, 8)
	_add(tails, _black)
	_crown()
	_medal()


func _make_forest() -> void:
	var wool := _cloth(Color(0.015, 0.12, 0.055), Color(0.4, 0.85, 0.5), 4, Color(0.85, 0.72, 0.42), Vector2(26, 11))
	var plain := _cloth(Color(0.015, 0.12, 0.055), Color(0.4, 0.85, 0.5))
	var brown := _fur(Color(0.42, 0.25, 0.14), 0.055, 90.0)
	var leather := _plain(Color(0.2, 0.09, 0.04), 0.0, 0.4)
	_coat(wool, brown)
	_legs(plain, brown)
	_arms(plain, brown, leather)
	_face(Color(0.86, 0.8, 0.72), 0.022, 1.0)
	var hair := _fur(Color(0.88, 0.82, 0.74), 0.045, 90.0, 0.3, 0.012)
	_beard(hair, 1.24, 0.195, 0.012)
	var braids := Shape.new()
	var rings := Shape.new()
	for side: float in [-1.0, 1.0]:
		for k in 5:
			var size := 0.043 - k * 0.004
			braids.add_ball(Vector3(side * (0.075 + 0.006 * (k % 2)), 1.27 - k * 0.055, -0.36 - k * 0.012), Vector3(size, 0.036, size), Vector3(0, 0, side * (0.5 if k % 2 else -0.5)), 14)
		rings.add_ball(Vector3(side * 0.078, 1.015, -0.415), Vector3(0.034, 0.022, 0.034), Vector3.ZERO, 14)
		braids.add_ball(Vector3(side * 0.078, 0.975, -0.415), Vector3(0.026, 0.04, 0.026), Vector3.ZERO, 12)
	_add_fur(braids, _fur(Color(0.88, 0.82, 0.74), 0.018, 130.0, 0.3))
	_add(rings, _gold)
	_hat(plain, brown)
	_belt(leather, _gold)
	_holly()
	_lantern(Vector3(-0.44, 0.7, 0.12))


# --- Clothes ----------------------------------------------------------------

func _coat(cloth: Material, fur: ShaderMaterial) -> void:
	var coat := Shape.new()
	coat.add_lathe(COAT, DEPTH, 0.028)
	_add(coat, cloth)
	var trim := Shape.new()
	trim.add_tube(_circle(0.45, 0.41, 24, DEPTH), [0.06], true, 16)
	var front: Array[Vector3] = []
	for spot in COAT.slice(0, 7):
		front.append(Vector3(0, spot.y, -spot.x * DEPTH))
	trim.add_tube(front, [0.045], false, 14, Vector2(1.25, 0.5))
	trim.add_tube(_circle(0.13, 1.44, 12, 1.0), [0.055], true)
	_add_fur(trim, fur)


func _belt(leather: Material, metal: Material) -> void:
	var belt := Shape.new()
	belt.add_tube(_circle(0.378, 0.88, 28, DEPTH), [0.05], true, 14, Vector2(0.45, 1.0))
	_add(belt, leather)
	var z := -0.44
	_box(Vector3(0, 0.88, z + 0.02), Vector3(0.19, 0.105, 0.05), leather)
	for part: Array in [[0.0, 0.065, 0.19, 0.026], [0.0, -0.065, 0.19, 0.026], [-0.083, 0.0, 0.026, 0.156], [0.083, 0.0, 0.026, 0.156], [0.03, 0.0, 0.09, 0.016]]:
		_box(Vector3(part[0], 0.88 + part[1], z), Vector3(part[2], part[3], 0.028), metal)


func _legs(cloth: Material, fur: ShaderMaterial, cuffs := false) -> void:
	for side: float in [-1.0, 1.0]:
		var leg := Node3D.new()
		leg.name = "LegLeft" if side < 0 else "LegRight"
		leg.position = Vector3(side * 0.15, 0.72, 0)
		add_child(leg)
		var trouser := Shape.new()
		trouser.add_tube([Vector3(0, 0.06, 0), Vector3(0, -0.2, 0), Vector3(0, -0.42, 0), Vector3(0, -0.52, 0)], [0.15, 0.145, 0.125, 0.1], false, 20)
		_add(trouser, cloth, leg)
		var cuff := Shape.new()
		cuff.add_tube(_circle(0.095, -0.47, 12, 1.0), [0.055 if cuffs else 0.035], true)
		_add_fur(cuff, fur, leg)
		var boot := Shape.new()
		boot.add_tube([Vector3(0, -0.44, 0), Vector3(0, -0.55, 0), Vector3(0, -0.66, 0)], [0.1, 0.09, 0.092], false, 20)
		boot.add_ball(Vector3(0, -0.635, -0.075), Vector3(0.1, 0.08, 0.17))
		boot.add_ball(Vector3(0, -0.695, -0.06), Vector3(0.108, 0.025, 0.185))
		_add(boot, _black, leg)


## The right hand holds the grip of the gun and the left hand supports the front.
func _arms(cloth: Material, fur: ShaderMaterial, glove: Material) -> void:
	var paths: Array = [
		[Vector3(0.2, 1.33, 0.0), Vector3(0.36, 1.2, 0.0), Vector3(0.43, 1.03, -0.12), Vector3(0.345, 0.98, -0.37)],
		[Vector3(-0.2, 1.33, 0.0), Vector3(-0.36, 1.19, -0.05), Vector3(-0.27, 1.03, -0.36), Vector3(0.1, 1.0, -0.53)],
	]
	for path: Array in paths:
		var line: Array[Vector3] = []
		line.assign(path)
		var sleeve := Shape.new()
		sleeve.add_tube(line, [0.09, 0.118, 0.105, 0.092], false, 20)
		_add(sleeve, cloth)
		var end := line[3]
		var way := (end - line[2]).normalized()
		var cuff := Shape.new()
		cuff.add_ball(end + way * 0.01, Vector3(0.108, 0.108, 0.052), Basis.looking_at(way).get_euler(), 22)
		_add_fur(cuff, fur)
		var hand := Shape.new()
		var turn := Basis.looking_at(way).get_euler()
		hand.add_ball(end + way * 0.11, Vector3(0.062, 0.055, 0.075), turn, 18)
		for k in 4:
			var knuckle := end + way * 0.13 + Vector3(0, 0.04 - k * 0.027, 0)
			hand.add_tube([knuckle, knuckle + way * 0.05, knuckle + way * 0.045 + Vector3(0.045 if path == paths[1] else -0.045, 0.01, -0.01)], [0.02, 0.02, 0.016], false, 8)
		hand.add_tube([end + way * 0.08 + Vector3(0, 0.045, 0), end + way * 0.13 + Vector3(0, 0.085, 0)], [0.024, 0.018], false, 8)
		_add(hand, glove)


func _hat(cloth: Material, fur: ShaderMaterial) -> void:
	var hat := Shape.new()
	hat.add_tube([
		Vector3(0, 1.75, 0.0), Vector3(0, 1.85, 0.005), Vector3(0.005, 1.96, 0.03), Vector3(0.05, 2.04, 0.09),
		Vector3(0.13, 2.04, 0.17), Vector3(0.19, 1.95, 0.225), Vector3(0.215, 1.85, 0.24),
	], [0.212, 0.2, 0.16, 0.115, 0.085, 0.06, 0.04], false, 28)
	_add(hat, cloth)
	var trim := Shape.new()
	trim.add_tube([
		Vector3(0, 1.805, -0.2), Vector3(-0.145, 1.795, -0.145), Vector3(-0.205, 1.775, 0.0), Vector3(-0.145, 1.75, 0.145),
		Vector3(0, 1.74, 0.205), Vector3(0.145, 1.75, 0.145), Vector3(0.205, 1.775, 0.0), Vector3(0.145, 1.795, -0.145),
	], [0.048], true, 16, Vector2(0.8, 1.15))
	trim.add_ball(Vector3(0.22, 1.785, 0.245), Vector3.ONE * 0.065)
	_add_fur(trim, fur)


# --- Face and hair ----------------------------------------------------------

func _face(hair: Color, brow_length: float, cheeks: float) -> void:
	var head := Shape.new()
	head.add_ball(Vector3(0, 1.62, -0.01), Vector3(0.185, 0.2, 0.19), Vector3.ZERO, 32)
	head.add_ball(Vector3(0, 1.607, -0.205), Vector3(0.036, 0.032, 0.038), Vector3.ZERO, 18)
	for side: float in [-1.0, 1.0]:
		head.add_ball(Vector3(side * 0.018, 1.6, -0.19), Vector3(0.024, 0.02, 0.026), Vector3.ZERO, 12)
	_add(head, _skin)
	var rosy := Shape.new()
	var eyes := Shape.new()
	var pupils := Shape.new()
	var glint := Shape.new()
	var brows := Shape.new()
	for side: float in [-1.0, 1.0]:
		rosy.add_ball(Vector3(side * 0.092, 1.6, -0.138), Vector3(0.055, 0.042, 0.03) * cheeks)
		eyes.add_ball(Vector3(side * 0.066, 1.655, -0.166), Vector3(0.027, 0.02, 0.016), Vector3.ZERO, 16)
		pupils.add_ball(Vector3(side * 0.064, 1.655, -0.177), Vector3(0.0135, 0.0145, 0.009), Vector3.ZERO, 14)
		glint.add_ball(Vector3(side * 0.064 + 0.005, 1.661, -0.1855), Vector3.ONE * 0.0035, Vector3.ZERO, 8)
		brows.add_tube([Vector3(side * 0.025, 1.69, -0.183), Vector3(side * 0.07, 1.705, -0.178), Vector3(side * 0.118, 1.688, -0.145)], [0.012, 0.016, 0.007], false, 10)
	_add(rosy, _plain(Color(0.9, 0.54, 0.44), 0.0, 0.6))
	_add(eyes, _plain(Color(0.95, 0.95, 0.95), 0.0, 0.15))
	_add(pupils, _plain(Color(0.05, 0.12, 0.22), 0.0, 0.05))
	_add(glint, _glow(Color.WHITE, 1.0))
	_add_fur(brows, _fur(hair, brow_length, 130.0, 0.5))
	var back := Shape.new()
	back.add_ball(Vector3(0, 1.575, 0.045), Vector3(0.195, 0.165, 0.17), Vector3.ZERO, 26)
	_add_fur(back, _fur(hair, 0.045, 85.0, 0.4, 0.015))


## `tip` is how far down the beard reaches, `wide` its width and `lumps` its curls.
func _beard(fur: ShaderMaterial, tip: float, wide: float, lumps: float) -> void:
	var beard := Shape.new()
	var grid: Array[PackedVector3Array] = []
	var along := PackedFloat32Array()
	var rows := 26
	var columns := 40
	for j in rows + 1:
		var t := float(j) / rows # 0 at the tip, 1 at the cheeks
		var y := lerpf(tip, 1.605, t)
		# Narrow at the tip, full in the middle, and a little slimmer at the cheeks.
		var width := wide * sin(PI * pow(t, 0.62) * 0.93 + 0.04) * lerpf(0.95, 1.12, t)
		width = maxf(width, wide * 0.78 * smoothstep(0.7, 1.0, t))
		var thick := 0.105 * sin(PI * clampf(t * 0.9 + 0.08, 0.0, 1.0))
		var z := lerpf(-0.36, -0.075, smoothstep(0.12, 1.0, t))
		var line := PackedVector3Array()
		for i in columns + 1:
			var angle := TAU * i / columns
			var bump := lumps * (sin(angle * 7.0 + y * 34.0) + sin(angle * 5.0 - y * 47.0 + 2.0)) * sin(PI * t)
			# The sides of the beard follow the round face.
			var x := cos(angle) * (width + bump)
			line.append(Vector3(x, y, z - sin(angle) * (thick + bump) + absf(x) * 0.35 * t))
		grid.append(line)
		along.append(y)
	beard.add_grid(grid, true, along)
	_add_fur(beard, fur)
	var moustache := Shape.new()
	for side: float in [-1.0, 1.0]:
		moustache.add_tube([Vector3(side * 0.004, 1.572, -0.212), Vector3(side * 0.05, 1.56, -0.222), Vector3(side * 0.105, 1.535, -0.2), Vector3(side * 0.15, 1.548, -0.155)], [0.024, 0.032, 0.026, 0.008], false, 14)
	_add_fur(moustache, _fur(fur.get_shader_parameter("color") * 1.03, 0.03, 110.0, 0.6))
	var lip := Shape.new()
	lip.add_ball(Vector3(0, 1.527, -0.212), Vector3(0.03, 0.012, 0.02), Vector3.ZERO, 12)
	_add(lip, _plain(Color(0.65, 0.22, 0.2), 0.0, 0.4))


# --- Extras -----------------------------------------------------------------

func _goggles() -> void:
	var outline: Array[Vector3] = []
	var lens_grid: Array[PackedVector3Array] = []
	var around := 32
	for ring in 5:
		var line := PackedVector3Array()
		for i in around + 1:
			var spot := _goggle_point(TAU * i / around, float(ring) / 4.0)
			line.append(spot)
			if ring == 4 and i < around and i % 2 == 0:
				outline.append(spot)
		lens_grid.append(line)
	var lens := Shape.new()
	lens_grid.reverse()
	lens.add_grid(lens_grid, true, PackedFloat32Array([0, 0.25, 0.5, 0.75, 1]))
	var glass := _plain(Color(0.02, 0.02, 0.04), 0.7, 0.05)
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	_add(lens, glass)
	var frame := Shape.new()
	frame.add_tube(outline, [0.017], true, 10)
	_add(frame, _plain(Color(0.25, 0.01, 0.03), 0.2, 0.25))
	var neon := Shape.new()
	var front: Array[Vector3] = []
	for spot in outline:
		front.append(spot + Vector3(0, 0, -0.012))
	neon.add_tube(front, [0.01], true, 8)
	_add(neon, _glow(Color(1.0, 0.02, 0.06), 2.2))
	var strap := Shape.new()
	var band: Array[Vector3] = []
	for i in 13:
		var angle := lerpf(-0.35, PI + 0.35, i / 12.0)
		band.append(Vector3(cos(angle) * 0.225, 1.655, sin(angle) * 0.225 + 0.0))
	strap.add_tube(band, [0.026], false, 10, Vector2(0.35, 1.0))
	_add(strap, _black)


func _goggle_point(angle: float, out: float) -> Vector3:
	var c := cos(angle)
	var s := sin(angle)
	# A rounded rectangle, with a notch where the nose is.
	var x := signf(c) * pow(absf(c), 0.55) * 0.158 * out
	var y := signf(s) * pow(absf(s), 0.6) * 0.062 * out
	if s < 0.0:
		y += 0.034 * out * exp(-pow(x / 0.035, 2.0))
	return Vector3(x, 1.658 + y, -sqrt(maxf(0.0, 0.232 * 0.232 - x * x)) - 0.012)


func _glasses() -> void:
	var wire := Shape.new()
	for side: float in [-1.0, 1.0]:
		var loop: Array[Vector3] = []
		for i in 14:
			var angle := TAU * i / 14
			loop.append(Vector3(side * 0.066 + cos(angle) * 0.044, 1.643 + sin(angle) * 0.038, -0.205 + absf(side * 0.066 + cos(angle) * 0.044) * 0.12))
		loop.append(loop[0])
		wire.add_tube(loop, [0.0042], false, 8)
		wire.add_tube([Vector3(side * 0.11, 1.65, -0.19), Vector3(side * 0.195, 1.655, -0.05)], [0.004], false, 6)
	wire.add_tube([Vector3(-0.023, 1.652, -0.202), Vector3(0, 1.66, -0.212), Vector3(0.023, 1.652, -0.202)], [0.004], false, 6)
	_add(wire, _silver)


## On the back, so the teddy looks at the player during the game.
func _sack_with_teddy(cloth: Material, trim: ShaderMaterial) -> void:
	var sack := Shape.new()
	sack.add_lathe([Vector2(0.03, 0.74), Vector2(0.17, 0.77), Vector2(0.225, 0.92), Vector2(0.21, 1.08), Vector2(0.16, 1.2), Vector2(0.17, 1.25)], 0.85, 0.0, 0.0, Vector3(-0.05, 0, 0.5), 32)
	_add(sack, cloth)
	var rim := Shape.new()
	rim.add_tube(_circle(0.165, 1.245, 14, 0.85, Vector3(-0.05, 0, 0.5)), [0.035], true)
	_add_fur(rim, trim)
	var bear := Shape.new()
	var c := Vector3(-0.05, 1.41, 0.52)
	bear.add_ball(c, Vector3(0.092, 0.085, 0.085))
	bear.add_ball(c + Vector3(0, -0.13, 0), Vector3(0.085, 0.085, 0.075))
	bear.add_ball(c + Vector3(0, -0.02, 0.075), Vector3(0.04, 0.032, 0.034))
	for side: float in [-1.0, 1.0]:
		bear.add_ball(c + Vector3(side * 0.07, 0.07, 0), Vector3(0.032, 0.032, 0.02))
		bear.add_ball(c + Vector3(side * 0.095, -0.13, 0.06), Vector3(0.035, 0.035, 0.07))
	_add_fur(bear, _fur(Color(0.97, 0.96, 0.95), 0.014, 150.0))
	var face := Shape.new()
	face.add_ball(c + Vector3(0, -0.005, 0.12), Vector3(0.014, 0.01, 0.01), Vector3.ZERO, 10)
	for side: float in [-1.0, 1.0]:
		face.add_ball(c + Vector3(side * 0.034, 0.025, 0.092), Vector3.ONE * 0.011, Vector3.ZERO, 10)
	_add(face, _black)
	var bow := Shape.new()
	for side: float in [-1.0, 1.0]:
		bow.add_ball(c + Vector3(side * 0.035, -0.085, 0.09), Vector3(0.034, 0.022, 0.012), Vector3(0, 0, side * 0.4), 12)
	_add(bow, _plain(Color(0.03, 0.42, 0.5), 0.3, 0.3))
	_pine(Vector3(-0.17, 1.24, 0.5), Vector3(-0.35, 1, 0.05), 0.34)
	_pine(Vector3(0.06, 1.24, 0.47), Vector3(0.45, 1, -0.05), 0.28)


func _pine(from: Vector3, way: Vector3, length: float) -> void:
	way = way.normalized()
	var needles := Shape.new()
	needles.add_tube([from, from + way * length], [0.006, 0.003], false, 5)
	var side := way.cross(Vector3.FORWARD).normalized()
	for k in 60:
		var at := from + way * length * k / 60.0
		var out := side.rotated(way, k * 2.4)
		needles.add_tube([at, at + (out + way * 0.9).normalized() * 0.075], [0.0035, 0.001], false, 4)
	_add(needles, _plain(Color(0.03, 0.2, 0.09), 0.0, 0.6))


func _gift(at: Vector3) -> void:
	_box(at, Vector3(0.13, 0.12, 0.13), _silver)
	_box(at + Vector3(0, 0.065, 0), Vector3(0.142, 0.03, 0.142), _silver)
	var ribbon := _plain(Color(0.97, 0.97, 1.0), 0.1, 0.35)
	_box(at, Vector3(0.028, 0.124, 0.134), ribbon)
	_box(at, Vector3(0.134, 0.124, 0.028), ribbon)
	var bow := Shape.new()
	for k in 6:
		var angle := TAU * k / 6
		bow.add_ball(at + Vector3(cos(angle) * 0.036, 0.1, sin(angle) * 0.036), Vector3(0.036, 0.012, 0.018), Vector3(0, -angle, 0.5), 10)
	bow.add_tube([at + Vector3(0, 0.09, 0), at + Vector3(0.05, 0.2, 0.0)], [0.004], false, 5)
	_add(bow, ribbon)


func _crown() -> void:
	var band := Shape.new()
	band.add_tube(_circle(0.207, 1.87, 24, 1.0), [0.022], true, 10, Vector2(0.4, 1.0))
	var gems := Shape.new()
	for i in 10:
		var angle := TAU * i / 10 + PI / 2
		var out := Vector3(cos(angle), 0, -sin(angle))
		band.add_tube([out * 0.207 + Vector3.UP * 1.875, out * 0.216 + Vector3.UP * 1.935, out * 0.224 + Vector3.UP * 1.98], [0.024, 0.013, 0.003], false, 8)
		band.add_ball(out * 0.225 + Vector3.UP * 1.987, Vector3.ONE * 0.014, Vector3.ZERO, 10)
		gems.add_ball(out * 0.217 + Vector3.UP * 1.872, Vector3.ONE * 0.0145, Vector3.ZERO, 10)
	_add(band, _gold)
	_add(gems, _plain(Color(0.75, 0.01, 0.06), 0.3, 0.05))


func _medal() -> void:
	var chain := Shape.new()
	for i in 22:
		var angle := PI * 1.25 * i / 21.0 - PI * 0.125
		chain.add_ball(Vector3(-cos(angle) * 0.27, 1.27 - sin(angle) * 0.22 * maxf(sin(angle), 0.0), -0.21 - 0.17 * maxf(sin(angle), 0.0)), Vector3.ONE * 0.015, Vector3.ZERO, 8)
	chain.add_ball(Vector3(0, 1.03, -0.4), Vector3(0.05, 0.05, 0.014), Vector3.ZERO, 20)
	_add(chain, _gold)
	var gem := Shape.new()
	gem.add_ball(Vector3(0, 1.03, -0.413), Vector3(0.025, 0.025, 0.012), Vector3.ZERO, 14)
	_add(gem, _plain(Color(0.75, 0.01, 0.06), 0.3, 0.05))


func _holly() -> void:
	var leaves := Shape.new()
	var berries := Shape.new()
	for spot: Array in [[Vector3(-0.14, 1.845, -0.215), 0.5], [Vector3(-0.21, 1.845, -0.15), 2.5], [Vector3(-0.165, 1.905, -0.17), 1.5]]:
		leaves.add_ball(spot[0], Vector3(0.062, 0.027, 0.012), Vector3(0.1, 0.65, spot[1]), 12)
	for spot: Vector3 in [Vector3(-0.165, 1.85, -0.225), Vector3(-0.19, 1.87, -0.2), Vector3(-0.155, 1.875, -0.218)]:
		berries.add_ball(spot, Vector3.ONE * 0.02, Vector3.ZERO, 12)
	_add(leaves, _plain(Color(0.03, 0.27, 0.08), 0.0, 0.25))
	_add(berries, _plain(Color(0.8, 0.02, 0.03), 0.0, 0.12))


func _lantern(at: Vector3) -> void:
	var metal := Shape.new()
	metal.add_ball(at + Vector3(0, 0.085, 0), Vector3(0.062, 0.03, 0.062), Vector3.ZERO, 16)
	metal.add_ball(at + Vector3(0, -0.08, 0), Vector3(0.062, 0.018, 0.062), Vector3.ZERO, 16)
	for k in 4:
		var out := Vector3(cos(TAU * k / 4 + 0.4), 0, sin(TAU * k / 4 + 0.4)) * 0.052
		metal.add_tube([at + out + Vector3(0, -0.08, 0), at + out + Vector3(0, 0.08, 0)], [0.005], false, 6)
	metal.add_tube([at + Vector3(0.0, 0.1, 0), at + Vector3(0.03, 0.17, 0)], [0.006], false, 6)
	_add(metal, _gold)
	var flame := Shape.new()
	flame.add_ball(at, Vector3(0.038, 0.06, 0.038), Vector3.ZERO, 14)
	_add(flame, _glow(Color(1.0, 0.55, 0.15), 3.0))


# --- Helpers ----------------------------------------------------------------

func _circle(r: float, y: float, count: int, depth: float, center := Vector3.ZERO) -> Array[Vector3]:
	var result: Array[Vector3] = []
	for i in count:
		var angle := PI / 2 + TAU * i / count
		result.append(center + Vector3(cos(angle) * r, y, -sin(angle) * r * depth))
	return result


func _add(shape: Shape, material: Material, parent: Node3D = self) -> void:
	var part := MeshInstance3D.new()
	part.mesh = shape.to_mesh(material)
	parent.add_child(part)


func _box(at: Vector3, size: Vector3, material: Material) -> void:
	var box := BoxMesh.new()
	box.size = size
	box.material = material
	var part := MeshInstance3D.new()
	part.mesh = box
	part.position = at
	add_child(part)


func _add_fur(shape: Shape, fur: ShaderMaterial, parent: Node3D = self) -> void:
	var layers := MultiMesh.new()
	layers.transform_format = MultiMesh.TRANSFORM_3D
	layers.mesh = shape.to_mesh(fur)
	layers.instance_count = FUR_LAYERS
	for i in FUR_LAYERS:
		layers.set_instance_transform(i, Transform3D.IDENTITY)
	var part := MultiMeshInstance3D.new()
	part.multimesh = layers
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(part)


func _fur(color: Color, length: float, density: float, comb := 1.0, curl := 0.0) -> ShaderMaterial:
	var fur := ShaderMaterial.new()
	fur.shader = FUR
	for setting: Array in [["color", color], ["hair_length", length], ["layers", float(FUR_LAYERS)], ["density", density * 1.75], ["comb", comb], ["curl", curl]]:
		fur.set_shader_parameter(setting[0], setting[1])
	return fur


func _cloth(color: Color, sheen: Color, pattern := 0, thread := Color.WHITE, repeat := Vector2.ONE) -> ShaderMaterial:
	var cloth := ShaderMaterial.new()
	cloth.shader = CLOTH
	for setting: Array in [["color", color], ["sheen", sheen], ["pattern", pattern], ["thread", thread], ["repeat", repeat]]:
		cloth.set_shader_parameter(setting[0], setting[1])
	return cloth


func _plain(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material


func _glow(color: Color, strength: float) -> StandardMaterial3D:
	var material := _plain(color, 0.0, 0.4)
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = strength
	return material
