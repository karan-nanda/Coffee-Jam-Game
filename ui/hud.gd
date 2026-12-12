extends CanvasLayer
## Top bar: ticket rail on the left, score and clock on the right. Starts the rush.

const GREEN := Color("6a9c3c")
const YELLOW := Color("e0a030")
const RED := Color("c0442a")
const CUP := preload("res://art/cozy/cups/cup_coffee.png")
const MUG := preload("res://art/cozy/cups/mug_green.png")
const ICONS := {"espresso": [CUP], "latte": [MUG], "double": [CUP, CUP]}

var rail := HBoxContainer.new()
var score_label := Label.new()
var clock_label := Label.new()


func _ready() -> void:
	var bar := HBoxContainer.new()
	bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE, Control.PRESET_MODE_MINSIZE, 16)
	bar.add_theme_constant_override("separation", 16)
	add_child(bar)
	rail.add_theme_constant_override("separation", 12)
	rail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(rail)
	for label in [score_label, clock_label]:
		label.add_theme_font_size_override("font_size", 32)
		var card := PanelContainer.new()
		card.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		card.add_child(label)
		bar.add_child(card)
	Game.rush_over.connect(func(_score, _stars): get_tree().change_scene_to_file("res://ui/results.tscn"))
	Game.start()


func _process(_delta: float) -> void:
	while rail.get_child_count() < Game.tickets.size():
		rail.add_child(_make_card())
	while rail.get_child_count() > Game.tickets.size():
		var extra := rail.get_child(-1)
		rail.remove_child(extra)
		extra.queue_free()
	for i in Game.tickets.size():
		var t = Game.tickets[i]
		var card := rail.get_child(i)
		if card.get_meta("drink", "") != t.drink:
			card.set_meta("drink", t.drink)
			card.get_node("Box/Drink").text = t.drink.capitalize()
			_set_icons(card.get_node("Box/Icons"), ICONS[t.drink])
		var fraction: float = t.time_left / Game.TICKET_TIME
		var timer: ProgressBar = card.get_node("Box/Timer")
		timer.value = fraction
		timer.get_theme_stylebox("fill").bg_color = GREEN if fraction > 0.5 else YELLOW if fraction > 0.2 else RED
	score_label.text = "%d pts" % Game.score
	var secs := ceili(Game.time_left)
	clock_label.text = "%d:%02d" % [secs / 60, secs % 60]


func _make_card() -> PanelContainer:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(150, 0)
	var box := VBoxContainer.new()
	box.name = "Box"
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(box)
	var icons := HBoxContainer.new()
	icons.name = "Icons"
	icons.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(icons)
	var drink := Label.new()
	drink.name = "Drink"
	drink.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(drink)
	var timer := ProgressBar.new()
	timer.name = "Timer"
	timer.max_value = 1.0
	timer.show_percentage = false
	timer.custom_minimum_size.y = 12
	timer.add_theme_stylebox_override("fill", StyleBoxFlat.new()) # own copy so each card's color is separate
	box.add_child(timer)
	return card


func _set_icons(row: HBoxContainer, textures: Array) -> void:
	for c in row.get_children():
		c.queue_free()
	for tex in textures:
		var icon := TextureRect.new()
		icon.texture = tex
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(40, 36) # 4x the 10x9 sprite
		row.add_child(icon)
