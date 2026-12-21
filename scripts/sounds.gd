class_name Sounds
## Plays the sound effects. Replace a file in the sounds folder to change a sound.

const FILES := {
	"blow_classic": preload("res://sounds/blow_classic.wav"),
	"blow_long_pipe": preload("res://sounds/blow_long_pipe.wav"),
	"blow_wide_horn": preload("res://sounds/blow_wide_horn.wav"),
	"recharged": preload("res://sounds/recharged.wav"),
	"snowman_rise": preload("res://sounds/snowman_rise.wav"),
	"snowman_burst": preload("res://sounds/snowman_burst.wav"),
	"snow_step": preload("res://sounds/snow_step.wav"),
	"freeze": preload("res://sounds/freeze.wav"),
	"ultimate_ready": preload("res://sounds/ultimate_ready.wav"),
	"ultimate_blow": preload("res://sounds/ultimate_blow.wav"),
	"level_cleared": preload("res://sounds/level_cleared.wav"),
}


## Plays a sound at the same loudness wherever the hero is.
static func play(parent: Node, sound: String, volume_db := 0.0, vary := 0.0) -> void:
	var player := AudioStreamPlayer.new()
	player.volume_db = volume_db
	_start(player, parent, sound, vary)


## Plays a sound at a place in the world, so you can hear where it comes from.
static func play_at(parent: Node, at: Vector3, sound: String, volume_db := 0.0, vary := 0.0, reach := 40.0) -> void:
	var player := AudioStreamPlayer3D.new()
	player.volume_db = volume_db
	player.unit_size = 7.0
	player.max_distance = reach
	player.position = at
	_start(player, parent, sound, vary)


static func _start(player: Node, parent: Node, sound: String, vary: float) -> void:
	player.stream = FILES[sound]
	player.pitch_scale = randf_range(1.0 - vary, 1.0 + vary)
	player.process_mode = Node.PROCESS_MODE_PAUSABLE
	player.finished.connect(player.queue_free)
	parent.add_child(player)
	player.play()


## Wind that blows all the time, and a limiter so many sounds together stay clean.
static func start_wind(parent: Node) -> void:
	AudioServer.add_bus_effect(0, AudioEffectHardLimiter.new())
	var wind: AudioStreamWAV = preload("res://sounds/wind.wav")
	wind.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wind.loop_end = roundi(wind.get_length() * wind.mix_rate)
	var player := AudioStreamPlayer.new()
	player.stream = wind
	player.volume_db = -17.0
	player.process_mode = Node.PROCESS_MODE_PAUSABLE
	parent.add_child(player)
	player.play()
