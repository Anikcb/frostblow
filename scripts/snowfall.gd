extends CPUParticles3D
## Falling snow that stays around the hero.

@export var follow: Node3D


func _process(_delta: float) -> void:
	global_position = follow.global_position + Vector3.UP * 11.0
