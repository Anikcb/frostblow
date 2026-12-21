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

const STAGE_HEIGHT := 0.22
## Seconds for one full turn on the selection screen.
const TURN_SECONDS := 9.0

## True on the selection screen, where the hero stands on a stage and turns
## all the way around. Dragging with the mouse turns the hero by hand.
var posing := false:
	set(on):
		posing = on
		model.rotation.y = 0.5 if on else 0.0

## The chosen gun, one of Choices.GUNS.
var gun: Dictionary = Choices.GUNS[0]

## The glowing part of the gun. It gets brighter as the gun recharges.
var _glow: StandardMaterial3D
var _stride := 0.0
var _ignore_mouse_until := 0

@onready var pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/Arm/Camera
@onready var model: Node3D = $Model


func _ready() -> void:
	$CameraPivot/Arm.add_excluded_object(get_rid())
	wear(Choices.HEROES[0])
	hold(gun)


## Dresses the model as one of Choices.HEROES.
func wear(who: Dictionary) -> void:
	model.scale = Vector3(who.width, 1.0, who.width)
	for hat in $Model/Hats.get_children():
		hat.visible = hat.name == who.hat
	for extra in $Model/Extras.get_children():
		extra.visible = extra.name == who.extra
	_paint(["Coat", "ArmLeft", "ArmRight"], who.coat)
	_paint(["Hats/Pom/Shell", "Hats/Beanie/Shell", "Hats/Beanie/Fold", "Hats/EarFlaps/Shell", "Hats/Hood/Shell"], who.hat_color)
	_paint(["Scarf"], who.scarf)
	_paint(["Head", "Nose"], who.skin)
	_paint(["Hair", "Extras/Beard/Hairs"], who.hair)
	_paint(["LegLeft/TrouserLeft", "LegRight/TrouserRight"], who.trousers)


func _paint(parts: Array, color: Color) -> void:
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = color
	cloth.roughness = 0.85
	for part: String in parts:
		model.get_node(part).material_override = cloth


## Puts one of Choices.GUNS in the hero's hands.
func hold(new_gun: Dictionary) -> void:
	gun = new_gun
	for choice: Dictionary in Choices.GUNS:
		model.get_node("Gun").get_node(choice.node).visible = choice == gun
	$Model/Gun/Muzzle.position.z = -gun.length
	var core: MeshInstance3D = model.get_node("Gun").get_node(gun.node).find_child("Core*")
	_glow = core.mesh.material


func _unhandled_input(event: InputEvent) -> void:
	if Time.get_ticks_msec() < _ignore_mouse_until:
		return
	if posing and event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		model.rotation.y += event.relative.x * 0.01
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
	_glow.emission_energy_multiplier = lerpf(0.15, 2.8, charge * charge)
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
	Sounds.play(get_parent(), gun.sound, -4.0, 0.03)
	var muzzle: Vector3 = $Model/Gun/Muzzle.global_position
	Gust.shoot(get_parent(), muzzle, _aim_point() - muzzle, gun)
	var held: Node3D = $Model/Gun
	held.position.z = -0.25
	create_tween().tween_property(held, "position:z", -0.45, 0.25)


func _aim_point() -> Vector3:
	var ahead := -camera.global_basis.z
	# Start level with the hero, so things behind the hero are never the target.
	var from := camera.global_position + ahead * camera.global_position.distance_to(pivot.global_position)
	var query := PhysicsRayQueryParameters3D.create(from, from + ahead * gun.reach, 1 | 2 | 8)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit and from.distance_to(hit.position) > 2.5:
		return hit.position
	return from + ahead * gun.reach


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
	if posing:
		model.position.y = STAGE_HEIGHT
		if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			model.rotation.y += delta * TAU / TURN_SECONDS
