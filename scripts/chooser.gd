class_name Chooser
extends Control
## The selection screen: Santa cards on the left, gun cards on the right,
## and the Play button under the Santa in the middle.

signal hero_picked(index: int)
signal gun_picked(index: int)
signal play_pressed

const NIGHT := Color(0.03, 0.055, 0.13)
const GOLD := Color(0.93, 0.74, 0.4)
const CREAM := Color(0.97, 0.94, 0.87)
const MIST := Color(0.7, 0.76, 0.87)

var _elegant := SystemFont.new()
var _hero_cards: Array[Button] = []
var _gun_cards: Array[Button] = []
var _name: Label
var _about: Label


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_elegant.font_names = PackedStringArray(["Didot", "Bodoni 72", "Georgia", "Times New Roman", "serif"])


## `surroundings` is the world's environment, so the pictures get the same light.
func build(surroundings: Environment) -> void:
	var title := _label("Choose your Santa", 46, NIGHT, true)
	_put(title, PRESET_CENTER_TOP, Rect2(-300, 22, 600, 60))

	var left := _column(PRESET_LEFT_WIDE, Rect2(34, 34, 300, -34), "SANTA", "A / D")
	for i in Choices.HEROES.size():
		var who: Dictionary = Choices.HEROES[i]
		var card := _card(left, hero_picked, i)
		_hero_cards.append(card)
		var row := _fill(card, HBoxContainer.new(), 10)
		row.add_theme_constant_override("separation", 14)
		row.add_child(_framed(_picture(Portrait.of_santa(who.style, surroundings), Vector2(118, 118))))
		var texts := _stack(row, 4)
		texts.add_child(_label(who.name, 25, CREAM, true, HORIZONTAL_ALIGNMENT_LEFT))
		var about := _label(who.about, 14, MIST, false, HORIZONTAL_ALIGNMENT_LEFT)
		about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		texts.add_child(about)

	var right := _column(PRESET_RIGHT_WIDE, Rect2(-334, 34, 300, -34), "BLOW GUN", "W / S")
	for i in Choices.GUNS.size():
		var gun: Dictionary = Choices.GUNS[i]
		var card := _card(right, gun_picked, i)
		_gun_cards.append(card)
		var texts := _fill(card, VBoxContainer.new(), 12)
		texts.add_theme_constant_override("separation", 3)
		texts.add_child(_picture(Portrait.of_gun(gun.node, surroundings), Vector2(0, 92)))
		texts.add_child(_label(gun.name, 23, CREAM, true))
		var bars := HBoxContainer.new()
		bars.add_theme_constant_override("separation", 12)
		texts.add_child(bars)
		bars.add_child(_bar("Speed", gun.speed / 62.0))
		bars.add_child(_bar("Reach", gun.reach / 65.0))
		bars.add_child(_bar("Width", gun.size / 2.1))

	var play := Button.new()
	play.text = "Play"
	play.focus_mode = FOCUS_NONE
	play.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	play.add_theme_font_override("font", _elegant)
	play.add_theme_font_size_override("font_size", 30)
	for look: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		play.add_theme_color_override(look, NIGHT)
	play.add_theme_stylebox_override("normal", _box(GOLD, GOLD, 0, 30))
	play.add_theme_stylebox_override("hover", _box(GOLD.lightened(0.3), GOLD, 0, 30))
	play.add_theme_stylebox_override("pressed", _box(GOLD.darkened(0.15), GOLD, 0, 30))
	play.pressed.connect(play_pressed.emit)
	_put(play, PRESET_CENTER_BOTTOM, Rect2(-130, -88, 260, 58))
	_name = _label("", 32, NIGHT, true)
	_put(_name, PRESET_CENTER_BOTTOM, Rect2(-260, -164, 520, 42))
	_about = _label("", 16, NIGHT, false)
	_put(_about, PRESET_CENTER_BOTTOM, Rect2(-260, -122, 520, 26))
	_put(_label("Drag the Santa to turn", 13, Color(NIGHT, 0.6), false), PRESET_CENTER_BOTTOM, Rect2(-260, -27, 520, 20))


func select(hero: int, gun: int) -> void:
	for i in _hero_cards.size():
		_mark(_hero_cards[i], i == hero)
	for i in _gun_cards.size():
		_mark(_gun_cards[i], i == gun)
	_name.text = "%s  &  %s" % [Choices.HEROES[hero].name, Choices.GUNS[gun].name]
	_about.text = Choices.GUNS[gun].about


# --- Building blocks --------------------------------------------------------

func _mark(card: Button, chosen: bool) -> void:
	var back := Color(0.1, 0.15, 0.3, 0.94) if chosen else Color(NIGHT, 0.8)
	var line := GOLD if chosen else Color(GOLD, 0.28)
	card.add_theme_stylebox_override("normal", _box(back, line, 3 if chosen else 1, 14))
	card.add_theme_stylebox_override("pressed", _box(back, GOLD, 3, 14))
	card.add_theme_stylebox_override("hover", _box(back.lightened(0.07), GOLD, 3 if chosen else 2, 14))


func _box(back: Color, line: Color, width: int, corner: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = back
	box.border_color = line
	box.set_border_width_all(width)
	box.set_corner_radius_all(corner)
	box.shadow_color = Color(NIGHT, 0.25)
	box.shadow_size = 8
	return box


func _put(control: Control, preset: LayoutPreset, area: Rect2) -> void:
	add_child(control)
	control.set_anchors_preset(preset)
	control.offset_left = area.position.x
	control.offset_top = area.position.y
	control.offset_right = area.position.x + area.size.x
	control.offset_bottom = area.size.y if preset in [PRESET_LEFT_WIDE, PRESET_RIGHT_WIDE] else area.end.y


## A side column with a small gold heading and the keys that move through it.
func _column(preset: LayoutPreset, area: Rect2, heading: String, keys: String) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.mouse_filter = MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 12)
	_put(column, preset, area)
	var top := HBoxContainer.new()
	var name_label := _label(heading, 17, NIGHT, false, HORIZONTAL_ALIGNMENT_LEFT)
	name_label.size_flags_horizontal = SIZE_EXPAND_FILL
	top.add_child(name_label)
	top.add_child(_label(keys, 14, Color(NIGHT, 0.6), false))
	column.add_child(top)
	return column


func _card(column: Control, picked: Signal, index: int) -> Button:
	var card := Button.new()
	card.focus_mode = FOCUS_NONE
	card.size_flags_vertical = SIZE_EXPAND_FILL
	card.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	card.pressed.connect(func() -> void: picked.emit(index))
	column.add_child(card)
	return card


## Fills a card with a container. The card itself still gets the clicks.
func _fill(card: Button, inside: BoxContainer, margin: int) -> BoxContainer:
	card.add_child(inside)
	inside.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, margin)
	inside.alignment = BoxContainer.ALIGNMENT_CENTER
	inside.mouse_filter = MOUSE_FILTER_IGNORE
	return inside


func _stack(parent: Control, gap: int) -> VBoxContainer:
	var stack := VBoxContainer.new()
	stack.size_flags_horizontal = SIZE_EXPAND_FILL
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.mouse_filter = MOUSE_FILTER_IGNORE
	stack.add_theme_constant_override("separation", gap)
	parent.add_child(stack)
	return stack


func _picture(portrait: Portrait, smallest: Vector2) -> TextureRect:
	var picture := TextureRect.new()
	portrait.finished.connect(func(image: Texture2D) -> void: picture.texture = image)
	add_child(portrait)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = smallest
	picture.mouse_filter = MOUSE_FILTER_IGNORE
	return picture


## Puts a picture in a small rounded window that cuts off its corners.
func _framed(picture: TextureRect) -> Control:
	var frame := Panel.new()
	frame.custom_minimum_size = picture.custom_minimum_size
	frame.size_flags_vertical = SIZE_SHRINK_CENTER
	frame.mouse_filter = MOUSE_FILTER_IGNORE
	frame.clip_children = CLIP_CHILDREN_AND_DRAW
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.2, 0.29, 0.48)
	back.set_corner_radius_all(10)
	frame.add_theme_stylebox_override("panel", back)
	frame.add_child(picture)
	picture.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	return frame


func _bar(text: String, amount: float) -> Control:
	var stack := VBoxContainer.new()
	stack.size_flags_horizontal = SIZE_EXPAND_FILL
	stack.mouse_filter = MOUSE_FILTER_IGNORE
	stack.add_theme_constant_override("separation", 3)
	stack.add_child(_label(text, 13, MIST, false))
	var bar := ProgressBar.new()
	bar.max_value = 1.0
	bar.step = 0.0
	bar.value = amount
	bar.show_percentage = false
	bar.custom_minimum_size.y = 6
	bar.mouse_filter = MOUSE_FILTER_IGNORE
	for look: Array in [["background", Color(1, 1, 1, 0.14)], ["fill", GOLD]]:
		var box := StyleBoxFlat.new()
		box.bg_color = look[1]
		box.set_corner_radius_all(3)
		bar.add_theme_stylebox_override(look[0], box)
	stack.add_child(bar)
	return stack


func _label(text: String, size_px: int, color: Color, elegant: bool, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = align
	label.mouse_filter = MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", size_px)
	label.add_theme_color_override("font_color", color)
	if elegant:
		label.add_theme_font_override("font", _elegant)
	return label
