class_name Game
extends Node3D
## The rules: levels, the survival timer, snowmen appearing, winning and freezing.

enum State { TITLE, PLAYING, ULTIMATE, FROZEN, CLEARED, CHOOSING }

const SNOWMAN := preload("res://scenes/snowman.tscn")

@export_group("Survival time in seconds")
@export var first_level_time := 120.0
@export var extra_time_per_level := 30.0
@export var longest_time := 180.0

@export_group("Blow gun recharge in seconds")
@export var first_recharge := 2.0
@export var extra_recharge_per_level := 0.25
@export var longest_recharge := 3.0

@export_group("Snowmen")
@export var first_speed := 2.6
@export var extra_speed_per_level := 0.35
@export var top_speed := 5.2
## Seconds between new snowmen at the start of level 1.
@export var first_gap := 4.0
@export var shorter_gap_per_level := 0.4
@export var shortest_gap := 1.6
@export var first_crowd_limit := 12
@export var extra_crowd_per_level := 4
@export var biggest_crowd := 36

var state := State.TITLE
var level := 1
var level_time := 0.0
var time_left := 0.0
var blown := 0
var has_ultimate := false

var _hero_choice := 0
var _gun_choice := 0
var _next_snowman := 0.0
var _ignore_start_until := 0

@onready var world: World = $World
@onready var hero: Hero = $Hero
@onready var snowmen: Node3D = $Snowmen
@onready var hud: Hud = $Hud
@onready var choose_camera: Camera3D = $ChooseCamera


func _enter_tree() -> void:
	Controls.setup()


func _ready() -> void:
	Sounds.start_wind(self)
	hero.play_radius = world.play_radius
	_reset_level()
	hero.can_play = false
	hud.continue_pressed.connect(_continue)
	hud.quit_pressed.connect(get_tree().quit)
	hud.change_pressed.connect(_open_chooser)
	hud.chooser.build($WorldEnvironment.environment)
	hud.chooser.hero_picked.connect(func(index: int) -> void: _choose(index - _hero_choice, 0))
	hud.chooser.gun_picked.connect(func(index: int) -> void: _choose(0, index - _gun_choice))
	_show_title()


func _show_title() -> void:
	state = State.TITLE
	hud.show_message(
		"Frostblow",
		"Do not let a snowman touch you, or you will freeze.\nStay alive until the timer ends to get the Ultimate Blow Gun.\n\n"
		+ "Move:  W A S D     Look:  mouse or left / right arrows\n"
		+ "Blow:  left click or Space     Ultimate:  Q or right-click\nPause and free the pointer:  P or Esc",
		"Start"
	)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
		_pause()


## Runs even while paused, so the player can continue again.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("start"):
		_continue()
	elif state == State.CHOOSING:
		if event.is_action_pressed("move_left") or event.is_action_pressed("turn_left"):
			_choose(-1, 0)
		elif event.is_action_pressed("move_right") or event.is_action_pressed("turn_right"):
			_choose(1, 0)
		elif event.is_action_pressed("move_forward"):
			_choose(0, -1)
		elif event.is_action_pressed("move_back"):
			_choose(0, 1)
	elif event.is_action_pressed("pause"):
		_pause()
	elif event.is_action_pressed("ultimate") and has_ultimate and not get_tree().paused:
		use_ultimate()


## The main button of whichever message is showing, or the Enter key.
func _continue() -> void:
	if get_tree().paused:
		get_tree().paused = false
		hud.hide_message()
		hero.capture_mouse()
	elif Time.get_ticks_msec() > _ignore_start_until:
		match state:
			State.CLEARED:
				level += 1
				start_level()
			State.TITLE:
				_open_chooser()
			State.FROZEN, State.CHOOSING:
				start_level()


## Shows the hero up close, so the player can pick a person and a gun.
func _open_chooser() -> void:
	if Time.get_ticks_msec() < _ignore_start_until:
		return
	if state == State.CLEARED:
		level += 1
	state = State.CHOOSING
	_reset_level()
	# Turn the hero to the sun and look at the face.
	hero.rotation.y = PI
	hero.posing = true
	var ground := world.ground_point(0, 0)
	$Stage.position = ground + Vector3.UP * Hero.STAGE_HEIGHT
	$Stage.show()
	choose_camera.position = ground + Vector3(0, 1.75, 5.5)
	choose_camera.look_at(ground + Vector3(0, 0.9, 0))
	choose_camera.make_current()
	_choose(0, 0)


func _choose(hero_step: int, gun_step: int) -> void:
	_hero_choice = posmod(_hero_choice + hero_step, Choices.HEROES.size())
	_gun_choice = posmod(_gun_choice + gun_step, Choices.GUNS.size())
	hero.wear(Choices.HEROES[_hero_choice])
	hero.hold(Choices.GUNS[_gun_choice])
	hud.show_chooser(_hero_choice, _gun_choice)
	if hero_step != 0:
		Sounds.play(self, "recharged", -18.0)
	elif gun_step != 0:
		# Let the player hear the gun before choosing it.
		Sounds.play(self, Choices.GUNS[_gun_choice].sound, -9.0)


func _pause() -> void:
	if get_tree().paused or not (state == State.PLAYING or state == State.ULTIMATE):
		return
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hud.show_message("Paused", "The snowmen are waiting.", "Resume")


func _reset_level() -> void:
	for child in snowmen.get_children():
		child.queue_free()
	level_time = minf(first_level_time + extra_time_per_level * (level - 1), longest_time)
	time_left = level_time
	blown = 0
	has_ultimate = false
	_next_snowman = 1.5
	hero.recharge_time = minf(first_recharge + extra_recharge_per_level * (level - 1), longest_recharge)
	hero.reset(world.ground_point(0, 0) + Vector3.UP * 0.1)
	hud.set_frost(0.0)


func start_level() -> void:
	_reset_level()
	state = State.PLAYING
	hero.posing = false
	$Stage.hide()
	hero.camera.make_current()
	hero.can_play = true
	hero.capture_mouse()
	hud.hide_message()


func _physics_process(delta: float) -> void:
	if get_tree().paused:
		return
	if state == State.PLAYING:
		time_left = maxf(0.0, time_left - delta)
		if time_left <= 0.0 and not has_ultimate:
			has_ultimate = true
			hero.show_ultimate_gun(true)
			Sounds.play(self, "ultimate_ready", -7.0)
		_next_snowman -= delta
		if _next_snowman <= 0.0:
			_next_snowman = _gap_between_snowmen()
			_spawn_snowman()
	if state == State.PLAYING or state == State.ULTIMATE:
		hud.update_status(level, time_left, blown, hero.charge, has_ultimate)
		hud.set_frost(_danger())


## New snowmen come faster on higher levels, and faster as each level goes on.
func _gap_between_snowmen() -> float:
	var gap := maxf(first_gap - shorter_gap_per_level * (level - 1), shortest_gap)
	return gap * lerpf(1.0, 0.7, 1.0 - time_left / level_time)


## Makes a snowman rise from the snow somewhere around the hero.
func _spawn_snowman() -> void:
	var limit := mini(first_crowd_limit + extra_crowd_per_level * (level - 1), biggest_crowd)
	if get_tree().get_node_count_in_group("snowmen") >= limit:
		return
	var middle := Vector2(hero.global_position.x, hero.global_position.z)
	for attempt in 30:
		var spot := middle + Vector2.from_angle(randf() * TAU) * randf_range(12.0, 26.0)
		if spot.length() > world.play_radius or not world.is_clear(spot, 1.6):
			continue
		var snowman: Snowman = SNOWMAN.instantiate()
		snowman.hero = hero
		snowman.speed = minf(first_speed + extra_speed_per_level * (level - 1), top_speed) * randf_range(0.85, 1.1)
		snowman.position = world.ground_point(spot.x, spot.y)
		snowman.touched_hero.connect(_on_hero_touched)
		snowman.blown_away.connect(func() -> void: blown += 1)
		snowmen.add_child(snowman)
		return


## 0 when every snowman is far away, 1 when one is about to touch the hero.
func _danger() -> float:
	var nearest := INF
	for snowman: Snowman in get_tree().get_nodes_in_group("snowmen"):
		if snowman.state == Snowman.State.CHASING:
			nearest = minf(nearest, snowman.global_position.distance_to(hero.global_position))
	return clampf(remap(nearest, 7.0, 1.5, 0.0, 0.8), 0.0, 0.8)


func use_ultimate() -> void:
	has_ultimate = false
	state = State.ULTIMATE
	hero.show_ultimate_gun(false)
	Sounds.play(self, "ultimate_blow", -3.0)
	var wave := Shockwave.new()
	wave.process_mode = PROCESS_MODE_PAUSABLE
	wave.position = hero.global_position
	add_child(wave)
	await wave.finished
	_end_level(State.CLEARED)
	Sounds.play(self, "level_cleared", -7.0)
	var next := level + 1
	hud.show_message(
		"Level %d cleared!" % level,
		"You blew away %d snowmen.\n\nLevel %d is harder: more snowmen, and they are faster." % [blown, next],
		"Play level %d" % next,
		Hud.GOLD,
		true
	)


func _on_hero_touched() -> void:
	if state != State.PLAYING:
		return
	_end_level(State.FROZEN)
	hero.freeze()
	hud.set_frost(0.8)
	# Let the player see the frozen hero before the message covers the view.
	_ignore_start_until = Time.get_ticks_msec() + 2000
	await get_tree().create_timer(1.8).timeout
	hud.show_message(
		"You froze!",
		"A snowman touched you on level %d.\nYou blew away %d snowmen and had %d seconds left." % [level, blown, ceili(time_left)],
		"Try again",
		Hud.ICE,
		true
	)


func _end_level(new_state: State) -> void:
	state = new_state
	has_ultimate = false
	hero.can_play = false
	# Always give the pointer back when the player is not playing.
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for snowman: Snowman in get_tree().get_nodes_in_group("snowmen"):
		snowman.set_physics_process(false)
	# A short wait, so a late shot does not skip the message.
	_ignore_start_until = Time.get_ticks_msec() + 900
