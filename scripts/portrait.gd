class_name Portrait
extends SubViewport
## Takes one picture of a 3D model for the cards on the selection screen,
## hands it over, and removes itself.

signal finished(picture: Texture2D)

const FRAMES := 12

var _waited := 0


static func of_santa(style: String, surroundings: Environment) -> Portrait:
	var santa := Santa.make(style)
	santa.rotation.y = PI - 0.35
	return _make(santa, surroundings, Vector2i(288, 288), Vector3(0, 1.7, 2.6), Vector3(0, 1.67, 0), 19.5)


static func of_gun(node: String, surroundings: Environment) -> Portrait:
	var gun: Node3D = load("res://scenes/guns/%s.tscn" % node.to_snake_case()).instantiate()
	gun.rotation.y = -PI / 2 + 0.3
	# The middle of each gun, and how much height to show, so that it fills its card.
	var frame: Vector2 = {"Classic": Vector2(0.2, 0.52), "LongPipe": Vector2(0.36, 0.62), "WideHorn": Vector2(0.2, 0.76)}[node]
	var view := rad_to_deg(2.0 * atan(frame.y / 2.0 / 3.0))
	return _make(gun, surroundings, Vector2i(840, 280), Vector3(frame.x, 0.2, 3.0), Vector3(frame.x, -0.02, 0), view)


static func _make(model: Node3D, surroundings: Environment, pixels: Vector2i, from: Vector3, look: Vector3, view: float) -> Portrait:
	var picture := Portrait.new()
	picture.size = pixels
	picture.own_world_3d = true
	picture.transparent_bg = true
	picture.msaa_3d = Viewport.MSAA_4X
	picture.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	picture.add_child(model)
	var air := WorldEnvironment.new()
	air.environment = surroundings.duplicate()
	air.environment.background_mode = Environment.BG_CLEAR_COLOR
	air.environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	air.environment.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	air.environment.fog_enabled = false
	air.environment.glow_enabled = false
	picture.add_child(air)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, 35, 0)
	sun.light_color = Color(1.0, 0.92, 0.8)
	picture.add_child(sun)
	var camera := Camera3D.new()
	camera.fov = view
	camera.look_at_from_position(from, look)
	picture.add_child(camera)
	return picture


func _process(_delta: float) -> void:
	_waited += 1
	if _waited >= FRAMES:
		var image := get_texture().get_image()
		if image:
			finished.emit(ImageTexture.create_from_image(image))
		queue_free()
