extends CanvasLayer

const CREAM := Color(0.96, 0.91, 0.86)
const BOX := Color(0.92, 0.86, 0.79)
const BROWN := Color(0.27, 0.19, 0.16)
const DASH := Color(0.47, 0.37, 0.3)
const GRINDER := preload("res://stations/art/krutik/bulk_coffee_grinder.png")
const MACHINE := preload("res://stations/art/krutik/espresso_bar_counter.png")
const MILK := preload("res://stations/art/jpcu/kettle.png")
const FONT := preload("res://player/help/font/Chewy-Regular.ttf")
const CUP := preload("res://art/cozy/cups/cup_white.png")
const RECIPES := [
	["#1", "Espresso", [[GRINDER, "Grinder"], [MACHINE, "Espresso\nmachine"], [CUP, "Cup"]]],
	["#2", "Latte", [[GRINDER, "Grinder"], [MACHINE, "Espresso\nmachine"], [MILK, "Milk"], [CUP, "Cup"]]],
	["#3", "Double", [[GRINDER, "Grinder x2"], [MACHINE, "Espresso\nmachine x2"], [CUP, "Cup"]]],
]

static var seen := false

var recipe_hint := Label.new()

var instructions := make_instructions()
var recipes := make_recipes()
var pause_menu := make_pause()
var pause_button := Button.new()


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(preload("res://player/help/rush.gd").new())
	add_child(instructions)
	add_child(recipes)
	recipes.hide()
	pause_button.text = "II  Pause"
	pause_button.add_theme_font_size_override("font_size", 26)
	pause_button.add_theme_color_override("font_color", BROWN)
	pause_button.add_theme_stylebox_override("normal", style(CREAM, BROWN, 4, 8))
	pause_button.add_theme_stylebox_override("hover", style(BOX, BROWN, 4, 8))
	pause_button.add_theme_stylebox_override("pressed", style(BOX, BROWN, 4, 8))
	pause_button.add_theme_font_override("font", FONT)
	pause_button.focus_mode = Control.FOCUS_NONE
	pause_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	pause_button.offset_left = -190
	pause_button.offset_right = -16
	pause_button.offset_top = 96
	pause_button.offset_bottom = 150
	pause_button.pressed.connect(set_paused.bind(true))
	add_child(pause_button)
	add_child(pause_menu)
	pause_menu.hide()
	if seen:
		instructions.hide()
	else:
		get_tree().paused = true


func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	var go: bool = event.is_action("interact") or event.keycode == KEY_ENTER
	if instructions.visible:
		if go:
			instructions.hide()
			recipes.show()
			get_viewport().set_input_as_handled()
	elif not seen:
		if go:
			recipes.hide()
			seen = true
			recipe_hint.text = "Press F to close"
			get_tree().paused = false
			get_viewport().set_input_as_handled()
	elif event.keycode == KEY_ESCAPE or event.keycode == KEY_P:
		set_paused(not pause_menu.visible)
		get_viewport().set_input_as_handled()
	elif event.physical_keycode == KEY_F and not pause_menu.visible:
		recipes.visible = not recipes.visible
		get_tree().paused = recipes.visible
		get_viewport().set_input_as_handled()


func set_paused(on: bool) -> void:
	recipes.hide()
	pause_menu.visible = on
	get_tree().paused = on


func end_game() -> void:
	set_paused(false)
	Game.time_left = 0.001


func retry() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func make_pause() -> Control:
	var page := sheet("II", "Paused", Vector2(700, 0))
	var list: VBoxContainer = page.get_node("Card/Margin/Box")
	list.add_child(button("Resume", set_paused.bind(false)))
	list.add_child(button("Retry", retry))
	list.add_child(button("End game", end_game))
	list.add_child(text("Esc or P to resume", 24))
	return page


func button(label: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = label
	b.custom_minimum_size.y = 80
	b.add_theme_font_size_override("font_size", 36)
	b.add_theme_color_override("font_color", BROWN)
	b.add_theme_color_override("font_hover_color", BROWN)
	b.add_theme_stylebox_override("normal", style(BOX, DASH, 3, 8))
	b.add_theme_stylebox_override("hover", style(Color(0.86, 0.78, 0.69), BROWN, 4, 8))
	b.add_theme_stylebox_override("pressed", style(Color(0.86, 0.78, 0.69), BROWN, 4, 8))
	b.add_theme_stylebox_override("focus", style(Color(0.86, 0.78, 0.69), BROWN, 4, 8))
	b.add_theme_font_override("font", FONT)
	b.pressed.connect(action)
	return b


func make_instructions() -> Control:
	var page := sheet("!", "Instructions", Vector2(1100, 900))
	var list: VBoxContainer = page.get_node("Card/Margin/Box")
	list.add_child(row(keys(["W", "A", "S", "D"], true), "Move around"))
	list.add_child(row(keys(["E"]), "Interact: use a station, pick up or put down"))
	list.add_child(row(keys(["F"]), "Recipe cheat sheet"))
	list.add_child(row(keys(["Q"]), "Drink coffee for stamina"))
	list.add_child(text("Put coffee on any counter while you make other orders.", 26))
	list.add_child(text("Press E for recipes", 34))
	return page


func make_recipes() -> Control:
	var page := sheet("?", "Recipes", Vector2(1400, 0))
	var list: VBoxContainer = page.get_node("Card/Margin/Box")
	list.add_child(text("Bring each part to the cup counter, then serve the cup at the pickup window.", 24))
	for r in RECIPES:
		var head := HBoxContainer.new()
		head.add_theme_constant_override("separation", 20)
		head.add_child(key(r[0], 26, Vector2(64, 48)))
		head.add_child(text(r[1], 34))
		var pts: int = Game.DRINKS[r[1].to_lower()]
		var worth := text("%d pts, %d if perfect" % [pts, pts + Game.PERFECT_BONUS], 26)
		worth.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		head.add_child(worth)
		list.add_child(head)
		var steps := HBoxContainer.new()
		steps.add_theme_constant_override("separation", 28)
		for i in r[2].size():
			steps.add_child(step(i + 1, r[2][i][0], r[2][i][1]))
		list.add_child(steps)
	recipe_hint = text("Press F to close" if seen else "Press E to start", 30)
	list.add_child(recipe_hint)
	return page


func sheet(mark: String, title: String, size: Vector2) -> Control:
	var page := Control.new()
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	page.add_child(dim)
	var card := PanelContainer.new()
	card.name = "Card"
	card.add_theme_stylebox_override("panel", style(CREAM, BROWN, 14, 0))
	card.custom_minimum_size = size
	card.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	card.grow_horizontal = Control.GROW_DIRECTION_BOTH
	card.grow_vertical = Control.GROW_DIRECTION_BOTH
	page.add_child(card)
	var margin := MarginContainer.new()
	margin.name = "Margin"
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 50)
	card.add_child(margin)
	var box := VBoxContainer.new()
	box.name = "Box"
	box.add_theme_constant_override("separation", 14)
	margin.add_child(box)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 30)
	head.add_child(key(mark, 48, Vector2(90, 90)))
	head.add_child(text(title, 64))
	box.add_child(head)
	var line := ColorRect.new()
	line.color = DASH
	line.custom_minimum_size.y = 3
	box.add_child(line)
	return page


func row(left: Control, what: String) -> Control:
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 40)
	left.custom_minimum_size.x = 330
	r.add_child(left)
	var l := text(what, 34)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.add_child(l)
	return r


func keys(letters: Array, wasd := false) -> Control:
	var grid := GridContainer.new()
	grid.columns = 3 if wasd else 1
	if wasd:
		grid.add_child(Control.new())
		grid.add_child(key("W", 30, Vector2(72, 72)))
		grid.add_child(Control.new())
		for k in ["A", "S", "D"]:
			grid.add_child(key(k, 30, Vector2(72, 72)))
	else:
		grid.add_child(key(letters[0], 40, Vector2(96, 96)))
	return grid


func key(letter: String, font: int, size: Vector2) -> Control:
	var p := PanelContainer.new()
	p.custom_minimum_size = size
	p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.add_theme_stylebox_override("panel", style(BOX, DASH, 3, 0))
	var l := text(letter, font)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	p.add_child(l)
	return p


func step(n: int, tex: Texture2D, label: String) -> Control:
	var col := VBoxContainer.new()
	col.custom_minimum_size.x = 170
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(170, 100)
	p.add_theme_stylebox_override("panel", style(BOX, DASH, 3, 0))
	var icon := TextureRect.new()
	icon.texture = tex
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	p.add_child(icon)
	col.add_child(p)
	var cap := text(str(n) + ". " + label, 22)
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(cap)
	return col


func text(s: String, font: int) -> Label:
	var l := Label.new()
	l.text = s
	l.add_theme_font_size_override("font_size", font)
	l.add_theme_color_override("font_color", BROWN)
	l.add_theme_font_override("font", FONT)
	return l


func style(bg: Color, border: Color, width: int, radius: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(width)
	s.set_corner_radius_all(radius)
	return s
