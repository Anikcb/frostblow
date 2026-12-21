class_name Game
extends Node3D

const SNOWMAN := preload("res://scenes/snowman.tscn")

var _next_snowman := 1.5

@onready var world: World = $World
@onready var hero: Hero = $Hero
@onready var snowmen: Node3D = $Snowmen


func _enter_tree() -> void:
	Controls.setup()


func _ready() -> void:
	hero.play_radius = world.play_radius
	hero.global_position = world.ground_point(0, 0) + Vector3.UP * 0.1
	hero.capture_mouse()


func _physics_process(delta: float) -> void:
	_next_snowman -= delta
	if _next_snowman <= 0.0:
		_next_snowman = 4.0
		_spawn_snowman()


## Makes a snowman rise from the snow somewhere around the hero.
func _spawn_snowman() -> void:
	var middle := Vector2(hero.global_position.x, hero.global_position.z)
	for attempt in 30:
		var spot := middle + Vector2.from_angle(randf() * TAU) * randf_range(12.0, 26.0)
		if spot.length() > world.play_radius or not world.is_clear(spot, 1.6):
			continue
		var snowman: Snowman = SNOWMAN.instantiate()
		snowman.hero = hero
		snowman.position = world.ground_point(spot.x, spot.y)
		snowmen.add_child(snowman)
		return
