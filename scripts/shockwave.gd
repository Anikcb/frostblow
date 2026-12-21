class_name Shockwave
extends Node3D
## The ultimate blow: a wall of wind that grows from the hero and clears the map.

signal finished

const SECONDS := 1.8
const WIDEST := 125.0

var radius := 0.5
var _wall := MeshInstance3D.new()
var _air := StandardMaterial3D.new()


func _ready() -> void:
	_air.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_air.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_air.cull_mode = BaseMaterial3D.CULL_DISABLED
	_air.albedo_color = Color(1.0, 0.76, 0.3, 0.55)
	var ring := CylinderMesh.new()
	ring.top_radius = 1.06
	ring.bottom_radius = 1.0
	ring.height = 1.0
	ring.radial_segments = 96
	ring.cap_top = false
	ring.cap_bottom = false
	ring.material = _air
	_wall.mesh = ring
	_wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_wall)
	var grow := create_tween().set_parallel()
	grow.tween_property(self, "radius", WIDEST, SECONDS).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	grow.tween_property(_air, "albedo_color:a", 0.15, SECONDS)
	grow.chain().tween_callback(func() -> void:
		finished.emit()
		queue_free())


func _physics_process(_delta: float) -> void:
	_wall.scale = Vector3(radius, 5.0, radius)
	for snowman: Snowman in get_tree().get_nodes_in_group("snowmen"):
		var away := snowman.global_position - global_position
		away.y = 0.0
		if away.length() < radius:
			snowman.blow_away(away.normalized())
