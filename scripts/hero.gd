class_name Hero
extends CharacterBody3D
## The player: walking, looking around, and the camera behind the back.

const FROST_SKIN := preload("res://scenes/frost_skin.tres")

@export var walk_speed := 6.0
@export var mouse_sensitivity := 0.0025
## How fast the arrow keys turn the camera, in turns per second.
@export var key_turn_speed := 0.35

## Seconds the blow gun needs before it can blow again.
@export var recharge_time := 2.0

## The game switches this on while a level is being played.
var can_play := true
## How far from the middle of the map the hero may go.
var play_radius := 60.0

## How full the blow gun is, from 0 (empty) to 1 (ready).
var charge := 0.0

var _stride := 0.0
var _ignore_mouse_until := 0

@onready var pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/Arm/Camera
@onready var model: Node3D = $Model


func _ready() -> void:
	$CameraPivot/Arm.add_excluded_object(get_rid())


func _unhandled_input(event: InputEvent) -> void:
	if Time.get_ticks_msec() < _ignore_mouse_until:
		return
	if can_play and event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		look(-event.relative.x * mouse_sensitivity, -event.relative.y * mouse_sensitivity)


## Hides the pointer. Capturing it makes the mouse jump once, so skip that jump.
func capture_mouse() -> void:
	_ignore_mouse_until = Time.get_ticks_msec() + 150
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func look(turn: float, tilt: float) -> void:
	rotate_y(turn)
	pivot.rotation.x = clampf(pivot.rotation.x + tilt, -0.7, 0.45)


func _physics_process(delta: float) -> void:
	var move := Vector2.ZERO
	if can_play:
		move = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		look(Input.get_axis("turn_right", "turn_left") * key_turn_speed * TAU * delta, 0.0)

	var goal := global_basis * Vector3(move.x, 0, move.y) * walk_speed
	velocity.x = move_toward(velocity.x, goal.x, 40.0 * delta)
	velocity.z = move_toward(velocity.z, goal.z, 40.0 * delta)
	velocity.y -= 20.0 * delta
	move_and_slide()

	var flat := Vector2(global_position.x, global_position.z)
	if flat.length() > play_radius:
		flat = flat.normalized() * play_radius
		global_position.x = flat.x
		global_position.z = flat.y

	var was_empty := charge < 1.0
	charge = minf(1.0, charge + delta / recharge_time)
	if can_play and was_empty and charge >= 1.0:
		Sounds.play(get_parent(), "recharged", -15.0)
	if can_play and charge >= 1.0 and Input.is_action_pressed("blow"):
		blow()
	_animate(delta)


## Puts the hero back at the start of a level, warm and with an empty gun.
func reset(at: Vector3) -> void:
	global_position = at
	velocity = Vector3.ZERO
	rotation = Vector3.ZERO
	pivot.rotation.x = -0.12
	charge = 0.0
	show_ultimate_gun(false)
	_set_ice(false)


func freeze() -> void:
	velocity = Vector3.ZERO
	_set_ice(true)
	Sounds.play(get_parent(), "freeze", -4.0)
	SnowBurst.make(get_parent(), global_position + Vector3.UP, Vector3.UP * 2.0, 40, 1.2)


func _set_ice(frozen: bool) -> void:
	$Ice.visible = frozen
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D"):
		part.material_overlay = FROST_SKIN if frozen else null


## The ultimate gun is the same gun, but big and glowing.
func show_ultimate_gun(on: bool) -> void:
	$Model/Gun.scale = Vector3.ONE * (1.7 if on else 1.0)
	$Model/Gun/Glow.visible = on


## Shoots one gust at whatever is under the crosshair.
func blow() -> void:
	charge = 0.0
	Sounds.play(get_parent(), "blow", -5.0, 0.06)
	var muzzle: Vector3 = $Model/Gun/Muzzle.global_position
	Gust.shoot(get_parent(), muzzle, _aim_point() - muzzle)
	var gun: Node3D = $Model/Gun
	gun.position.z = -0.25
	create_tween().tween_property(gun, "position:z", -0.45, 0.25)


func _aim_point() -> Vector3:
	var ahead := -camera.global_basis.z
	# Start level with the hero, so things behind the hero are never the target.
	var from := camera.global_position + ahead * camera.global_position.distance_to(pivot.global_position)
	var query := PhysicsRayQueryParameters3D.create(from, from + ahead * Gust.REACH, 1 | 2 | 8)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit and from.distance_to(hit.position) > 2.5:
		return hit.position
	return from + ahead * Gust.REACH


func _animate(delta: float) -> void:
	var speed := Vector2(velocity.x, velocity.z).length() / walk_speed
	var steps := floori(_stride / PI)
	_stride += delta * 11.0 * speed
	if floori(_stride / PI) > steps:
		Sounds.play(get_parent(), "snow_step", -17.0, 0.15)
	var swing := sin(_stride) * 0.7 * speed
	$Model/LegLeft.rotation.x = swing
	$Model/LegRight.rotation.x = -swing
	model.position.y = absf(sin(_stride)) * 0.05 * speed
