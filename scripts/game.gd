class_name Game
extends Node3D

@onready var world: World = $World
@onready var hero: Hero = $Hero


func _enter_tree() -> void:
	Controls.setup()


func _ready() -> void:
	hero.play_radius = world.play_radius
	hero.global_position = world.ground_point(0, 0) + Vector3.UP * 0.1
	hero.capture_mouse()
