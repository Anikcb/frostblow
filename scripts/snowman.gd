class_name Snowman
extends CharacterBody3D
## Rises out of the snow, then chases the hero. One touch freezes the hero.

signal touched_hero
signal blown_away

enum State { RISING, CHASING, BLOWN }

const TOUCH_DISTANCE := 1.05
const RISE_SECONDS := 1.6
const HIDDEN_DEPTH := -2.4

var hero: Node3D
var speed := 2.6
var state := State.RISING

var _hop := randf() * TAU
var _sidestep := 0.0
var _sidestep_turn := 1.0

@onready var model: Node3D = $Model


func _ready() -> void:
	add_to_group("snowmen")
	$Shape.disabled = true
	model.position.y = HIDDEN_DEPTH
	_face_hero(1.0)
	SnowBurst.make(get_parent(), global_position, Vector3.UP, 24, 1.0)
	Sounds.play_at(get_parent(), position, "snowman_rise", -2.0, 0.1)
	var rise := create_tween()
	rise.tween_property(model, "position:y", 0.0, RISE_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	rise.tween_callback(_start_chasing)


## The point the blow gun has to hit.
func middle() -> Vector3:
	return global_position + Vector3.UP * 1.1


func _start_chasing() -> void:
	if state == State.RISING:
		state = State.CHASING
		$Shape.disabled = false


func _physics_process(delta: float) -> void:
	if state != State.CHASING:
		return
	var way := hero.global_position - global_position
	var height_gap := absf(way.y)
	way.y = 0.0
	if way.length() < TOUCH_DISTANCE and height_gap < 2.0:
		touched_hero.emit()
		return

	# When a tree or another snowman is in the way, step around it.
	var moved := get_real_velocity()
	moved.y = 0.0
	_sidestep -= delta
	if _sidestep < -0.4 and moved.length() < speed * 0.4:
		_sidestep = 0.7
		_sidestep_turn = [-1.0, 1.0].pick_random()
	var heading := way.normalized()
	if _sidestep > 0.0:
		heading = heading.rotated(Vector3.UP, 1.2 * _sidestep_turn)

	velocity.x = heading.x * speed
	velocity.z = heading.z * speed
	velocity.y -= 20.0 * delta
	move_and_slide()

	_face_hero(minf(1.0, 8.0 * delta))
	var hops := floori(_hop / PI)
	_hop += delta * (4.0 + speed)
	# Each landing can be heard nearby, so you notice a snowman behind you.
	if floori(_hop / PI) > hops and way.length() < 14.0:
		Sounds.play_at(get_parent(), position, "snow_step", -6.0, 0.12, 14.0)
	model.position.y = absf(sin(_hop)) * 0.16
	model.rotation.z = sin(_hop) * 0.09


func _face_hero(amount: float) -> void:
	var way := hero.global_position - global_position
	rotation.y = lerp_angle(rotation.y, atan2(-way.x, -way.z), amount)


## Throws the snowman away and breaks it into snow.
func blow_away(push: Vector3) -> void:
	if state == State.BLOWN:
		return
	state = State.BLOWN
	remove_from_group("snowmen")
	$Shape.set_deferred("disabled", true)
	blown_away.emit()
	Sounds.play_at(get_parent(), position, "snowman_burst", 0.0, 0.12)
	SnowBurst.make(get_parent(), middle(), push * 7.0 + Vector3.UP * 3.0, 70, 1.3)
	var fly := create_tween().set_parallel()
	fly.tween_property(self, "global_position", global_position + push * 7.0 + Vector3.UP * 3.0, 0.55).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	fly.tween_property(model, "rotation:x", -5.0, 0.55)
	fly.tween_property(model, "scale", Vector3.ONE * 0.05, 0.55).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	fly.chain().tween_callback(queue_free)
