class_name Hud
extends CanvasLayer
## Everything drawn on top of the 3D world: timer, gun bar, frost and messages.

signal continue_pressed
signal quit_pressed
signal change_pressed
## +1 for the next one, -1 for the one before.
signal hero_step(step: int)
signal gun_step(step: int)

const DARK := Color(0.07, 0.12, 0.2)
const GOLD := Color(1.0, 0.76, 0.3)
const ICE := Color(0.32, 0.7, 1.0)

var _level := Label.new()
var _timer := Label.new()
var _count := Label.new()
var _crosshair := Label.new()
var _gun_text := Label.new()
var _gun_bar := ProgressBar.new()
var _gun_fill := StyleBoxFlat.new()
var _ultimate := Label.new()
var _pause_hint := Label.new()
var _frost := ColorRect.new()
var _playing := Control.new()
var _panel := PanelContainer.new()
var _title := Label.new()
var _text := Label.new()
var _button := Button.new()
var _quit := Button.new()
var _change := Button.new()
var _chooser := PanelContainer.new()
var _hero_name := Label.new()
var _hero_about := Label.new()
var _gun_name := Label.new()
var _gun_about := Label.new()
var _gun_stats := Label.new()


func _ready() -> void:
	_frost.material = ShaderMaterial.new()
	_frost.material.shader = preload("res://shaders/frost.gdshader")
	var crystals := NoiseTexture2D.new()
	crystals.noise = FastNoiseLite.new()
	crystals.noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	crystals.noise.frequency = 0.03
	crystals.seamless = true
	_frost.material.set_shader_parameter("noise", crystals)
	_place(_frost, self, Control.PRESET_FULL_RECT)
	_place(_playing, self, Control.PRESET_FULL_RECT)

	_style(_level, 26, HORIZONTAL_ALIGNMENT_LEFT)
	_place(_level, _playing, Control.PRESET_TOP_LEFT, Rect2(28, 20, 300, 40))
	_style(_timer, 50, HORIZONTAL_ALIGNMENT_CENTER)
	_place(_timer, _playing, Control.PRESET_CENTER_TOP, Rect2(-150, 10, 300, 64))
	_style(_count, 26, HORIZONTAL_ALIGNMENT_RIGHT)
	_place(_count, _playing, Control.PRESET_TOP_RIGHT, Rect2(-428, 20, 400, 40))
	_style(_crosshair, 34, HORIZONTAL_ALIGNMENT_CENTER)
	_crosshair.text = "+"
	_crosshair.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_place(_crosshair, _playing, Control.PRESET_CENTER, Rect2(-25, -25, 50, 50))
	_style(_ultimate, 30, HORIZONTAL_ALIGNMENT_CENTER)
	_ultimate.text = "ULTIMATE BLOW GUN!  Press Q or right-click"
	_ultimate.add_theme_color_override("font_color", GOLD)
	_place(_ultimate, _playing, Control.PRESET_CENTER_TOP, Rect2(-400, 80, 800, 44))
	_style(_pause_hint, 20, HORIZONTAL_ALIGNMENT_LEFT)
	_pause_hint.text = "P or Esc: pause"
	_place(_pause_hint, _playing, Control.PRESET_BOTTOM_LEFT, Rect2(28, -50, 260, 30))
	_style(_gun_text, 20, HORIZONTAL_ALIGNMENT_CENTER)
	_place(_gun_text, _playing, Control.PRESET_CENTER_BOTTOM, Rect2(-150, -78, 300, 28))

	var back := StyleBoxFlat.new()
	back.bg_color = Color(DARK, 0.6)
	back.set_corner_radius_all(9)
	_gun_fill.set_corner_radius_all(9)
	_gun_bar.add_theme_stylebox_override("background", back)
	_gun_bar.add_theme_stylebox_override("fill", _gun_fill)
	_gun_bar.show_percentage = false
	_gun_bar.max_value = 1.0
	_gun_bar.step = 0.0
	_place(_gun_bar, _playing, Control.PRESET_CENTER_BOTTOM, Rect2(-150, -46, 300, 18))

	_build_panel()
	_build_chooser()


func _build_panel() -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(DARK, 0.86)
	box.set_corner_radius_all(18)
	box.set_content_margin_all(38)
	_panel.add_theme_stylebox_override("panel", box)
	_panel.custom_minimum_size.x = 640
	var center := CenterContainer.new()
	_place(center, self, Control.PRESET_FULL_RECT)
	center.add_child(_panel)
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 20)
	_panel.add_child(lines)
	_style(_title, 50, HORIZONTAL_ALIGNMENT_CENTER)
	_style(_text, 22, HORIZONTAL_ALIGNMENT_CENTER)
	for label: Label in [_title, _text]:
		label.add_theme_constant_override("outline_size", 0)
		lines.add_child(label)
	_style_button(_button, GOLD, DARK)
	_button.pressed.connect(continue_pressed.emit)
	lines.add_child(_button)
	_change.text = "Change hero or gun"
	_style_button(_change, Color(1, 1, 1, 0.14), Color.WHITE)
	_change.pressed.connect(change_pressed.emit)
	lines.add_child(_change)
	_quit.text = "Quit game"
	_style_button(_quit, Color(1, 1, 1, 0.14), Color.WHITE)
	_quit.pressed.connect(quit_pressed.emit)
	lines.add_child(_quit)


## The bar at the bottom of the selection screen: hero, gun and the Play button.
func _build_chooser() -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(DARK, 0.86)
	box.set_corner_radius_all(18)
	box.set_content_margin_all(22)
	_chooser.add_theme_stylebox_override("panel", box)
	_place(_chooser, self, Control.PRESET_CENTER_BOTTOM, Rect2(-500, -262, 1000, 240))
	_chooser.hide()
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 14)
	_chooser.add_child(rows)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 40)
	rows.add_child(columns)
	var drag_hint := Label.new()
	drag_hint.text = "Drag the hero to turn"
	drag_hint.modulate.a = 0.65
	columns.add_child(_make_picker("Hero", hero_step, [_hero_name, _hero_about, drag_hint]))
	columns.add_child(_make_picker("Blow gun", gun_step, [_gun_name, _gun_about, _gun_stats]))
	var play := Button.new()
	play.text = "Play"
	_style_button(play, GOLD, DARK)
	play.pressed.connect(continue_pressed.emit)
	rows.add_child(play)


## One column with a heading, an arrow button on each side, and text between them.
func _make_picker(heading: String, step: Signal, texts: Array[Label]) -> Control:
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var title := Label.new()
	title.text = heading
	_style(title, 18, HORIZONTAL_ALIGNMENT_CENTER)
	title.add_theme_color_override("font_color", GOLD)
	title.add_theme_constant_override("outline_size", 0)
	column.add_child(title)
	var row := HBoxContainer.new()
	column.add_child(row)
	var middle := VBoxContainer.new()
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for text in texts:
		_style(text, 30 if text == texts[0] else 17, HORIZONTAL_ALIGNMENT_CENTER)
		text.add_theme_constant_override("outline_size", 0)
		middle.add_child(text)
	for side: int in [-1, 1]:
		var arrow := Button.new()
		arrow.text = "<" if side < 0 else ">"
		_style_button(arrow, Color(1, 1, 1, 0.14), Color.WHITE)
		arrow.custom_minimum_size = Vector2(52, 52)
		arrow.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		arrow.pressed.connect(func() -> void: step.emit(side))
		row.add_child(arrow)
		if side < 0:
			row.add_child(middle)
	return column


func show_chooser(who: Dictionary, gun: Dictionary) -> void:
	_hero_name.text = who.name
	_hero_about.text = who.about
	_gun_name.text = gun.name
	_gun_about.text = gun.about
	_gun_stats.text = "Speed %d   Reach %d m   Width %.1f m" % [gun.speed, gun.reach, gun.size * 2.0]
	_panel.hide()
	_playing.hide()
	_chooser.show()


func _style_button(button: Button, color: Color, text_color: Color) -> void:
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(300, 52)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_size_override("font_size", 24)
	for look: String in ["normal", "hover", "pressed"]:
		var box := StyleBoxFlat.new()
		box.bg_color = color.lightened(0.25) if look == "hover" else color
		box.set_corner_radius_all(12)
		button.add_theme_stylebox_override(look, box)
	for look: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		button.add_theme_color_override(look, text_color)


func _style(label: Label, size: int, align: HorizontalAlignment) -> void:
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_outline_color", DARK)
	label.add_theme_constant_override("outline_size", 8)
	label.horizontal_alignment = align


func _place(control: Control, parent: Node, preset: Control.LayoutPreset, area := Rect2()) -> void:
	parent.add_child(control)
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	control.set_anchors_preset(preset)
	control.offset_left = area.position.x
	control.offset_top = area.position.y
	control.offset_right = area.end.x
	control.offset_bottom = area.end.y


func show_message(title: String, text: String, button: String, color := Color.WHITE, can_change := false) -> void:
	_change.visible = can_change
	_chooser.hide()
	_title.text = title
	_title.add_theme_color_override("font_color", color)
	_text.text = text
	_button.text = button
	_panel.show()
	_playing.hide()


func hide_message() -> void:
	_panel.hide()
	_chooser.hide()
	_playing.show()


func update_status(level: int, seconds_left: float, blown: int, charge: float, ultimate: bool) -> void:
	_level.text = "Level %d" % level
	var left := ceili(seconds_left)
	_timer.text = "%d:%02d" % [left / 60, left % 60]
	_count.text = "Snowmen blown: %d" % blown
	_gun_bar.value = charge
	var ready := charge >= 1.0
	_gun_text.text = "Blow gun ready" if ready else "Recharging..."
	_gun_fill.bg_color = ICE if ready else Color(0.75, 0.82, 0.9)
	_crosshair.modulate = Color.WHITE if ready else Color(1, 1, 1, 0.35)
	_ultimate.visible = ultimate
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.008)
	_ultimate.add_theme_color_override("font_color", GOLD.lerp(Color.WHITE, pulse * 0.7))


func set_frost(amount: float) -> void:
	_frost.material.set_shader_parameter("amount", amount)
