extends CanvasLayer
## Top bar: ticket rail on the left, score and clock on the right. Starts the rush.
## Each ticket gets its own card: it pops in when ordered, shakes red when it expires, floats away when served.
## Bottom left: the barista's caffeine meter, one spinning coffee bean per point, red and pulsing when low.

const GREEN := Color("6a9c3c")
const YELLOW := Color("e0a030")
const RED := Color("c0442a")
const COFFEE := Color("7b4a2a")
const GOLD := Color(1.4, 1.2, 0.7) # modulate above 1 = glow, for the new-order flash
const CUP := preload("res://art/cozy/cups/cup_coffee.png")
const MUG := preload("res://art/cozy/cups/mug_green.png")
const BEAN_SHEET := preload("res://art/cozy/counter/rotatingCoffeeBean-Sheet.png") # 8 frames, 16x16
const BEAN_FPS := 10.0
const ICONS := {"espresso": [CUP], "latte": [MUG], "double": [CUP, CUP]}

var rail := HBoxContainer.new()
var score_label := Label.new()
var clock_label := Label.new()
var cards := {} # Game.Ticket -> its card
var order_number := 0
var caffeine_card := PanelContainer.new()
var beans: Array[TextureRect] = []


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
	_make_caffeine_meter()
	Game.caffeine_gained.connect(func(_amount): _bounce(caffeine_card))
	Game.ticket_added.connect(_on_ticket_added)
	Game.ticket_expired.connect(_on_ticket_expired)
	Game.drink_served.connect(func(t, _points, _perfect): _on_ticket_served(t))
	Game.rush_over.connect(func(_score, _stars): get_tree().change_scene_to_file("res://ui/results.tscn"))
	Game.start()


func _process(_delta: float) -> void:
	rail.add_theme_constant_override("separation", 12 if cards.size() <= 6 else 12 - (cards.size() - 6) * 20)
	for t in cards:
		var fraction: float = t.time_left / Game.TICKET_TIME
		var timer: ProgressBar = cards[t].get_node("Box/Timer")
		timer.value = fraction
		timer.get_theme_stylebox("fill").bg_color = GREEN if fraction > 0.5 else YELLOW if fraction > 0.2 else RED
	var low := Game.caffeine <= Game.CAFFEINE_LOW
	var tint := Color(1, 0.55, 0.5) if low else Color.WHITE
	var frame := int(Time.get_ticks_msec() / 1000.0 * BEAN_FPS)
	for i in beans.size():
		var amount := clampf(Game.caffeine - i, 0.0, 1.0) # the rightmost bean empties first
		beans[i].modulate = Color(tint, lerpf(0.2, 1.0, amount))
		# full beans spin, one frame apart so the row ripples; draining and empty ones hold still
		beans[i].texture.region.position.x = 16 * ((frame + i) % 8 if amount >= 1.0 else 0)
	# pulse while low so it's noticed mid-rush
	caffeine_card.modulate = Color(1, 1, 1).lerp(Color(1, 0.6, 0.55), (sin(Time.get_ticks_msec() / 150.0) + 1) / 2) if low else Color.WHITE
	score_label.text = "%d pts" % Game.score
	var secs := ceili(Game.time_left)
	clock_label.text = "%d:%02d" % [secs / 60, secs % 60]


func _on_ticket_added(t) -> void:
	var card := _make_card(t.drink, t.caffeine)
	rail.add_child(card)
	cards[t] = card
	# pop in: grow from half size with a little overshoot, flash gold, settle
	card.modulate = Color(GOLD, 0.0)
	var tw := card.create_tween().set_parallel()
	# .from(): the rail resets scale to 1 when it lays the card out, so set the start here
	tw.tween_property(card, "scale", Vector2.ONE, 0.4).from(Vector2(0.5, 0.5)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(card, "modulate:a", 1.0, 0.15)
	tw.chain().tween_property(card, "modulate", Color.WHITE, 0.5)


func _on_ticket_expired(t) -> void:
	var card = _take_card(t)
	if not card:
		return
	# flash red and shake, then shrink away
	var tw: Tween = card.create_tween()
	tw.tween_property(card, "modulate", Color(1, 0.45, 0.4), 0.08)
	for angle in [-0.12, 0.12, -0.08, 0.08, 0.0]:
		tw.tween_property(card, "rotation", angle, 0.05)
	tw.tween_property(card, "scale", Vector2(0.3, 0.3), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(card, "modulate:a", 0.0, 0.2)
	tw.tween_callback(card.queue_free)


func _on_ticket_served(t) -> void:
	var card = _take_card(t)
	if not card:
		return
	# float up and fade
	var tw: Tween = card.create_tween().set_parallel()
	tw.tween_property(card, "position:y", card.position.y - 30, 0.3).set_ease(Tween.EASE_OUT)
	tw.tween_property(card, "modulate:a", 0.0, 0.3)
	tw.chain().tween_callback(card.queue_free)


## Forget the card so _process stops updating it; the caller animates it out and frees it.
func _take_card(t) -> Control:
	var card: Control = cards.get(t)
	if not card:
		return null
	cards.erase(t)
	return card


func _make_caffeine_meter() -> void:
	caffeine_card.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 16)
	caffeine_card.grow_vertical = Control.GROW_DIRECTION_BEGIN
	caffeine_card.resized.connect(func(): caffeine_card.pivot_offset = caffeine_card.size / 2)
	add_child(caffeine_card)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	caffeine_card.add_child(row)
	var label := Label.new()
	label.text = "Caffeine"
	row.add_child(label)
	var bean_row := HBoxContainer.new()
	bean_row.add_theme_constant_override("separation", 0)
	row.add_child(bean_row)
	for i in int(Game.CAFFEINE_MAX):
		var bean := TextureRect.new()
		var atlas := AtlasTexture.new() # one frame of the sheet; _process moves the region
		atlas.atlas = BEAN_SHEET
		atlas.region = Rect2(0, 0, 16, 16)
		bean.texture = atlas
		bean.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bean.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		bean.custom_minimum_size = Vector2(32, 32) # 2x the 16x16 frame
		bean_row.add_child(bean)
		beans.append(bean)


func _bounce(node: Control) -> void:
	node.create_tween().tween_property(node, "scale", Vector2.ONE, 0.3).from(Vector2(1.15, 1.15)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _make_card(drink_name: String, caffeine: int) -> PanelContainer:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(150, 0)
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color(0.99, 0.96, 0.89)
	paper.border_color = COFFEE
	paper.border_width_top = 10
	paper.border_width_left = 2
	paper.border_width_right = 2
	paper.border_width_bottom = 2
	paper.shadow_color = Color(0, 0, 0, 0.3)
	paper.shadow_size = 4
	paper.shadow_offset = Vector2(2, 3)
	paper.set_content_margin_all(10)
	paper.content_margin_top = 16
	card.add_theme_stylebox_override("panel", paper)
	card.rotation = randf_range(-0.05, 0.05)
	order_number += 1
	card.resized.connect(func(): card.pivot_offset = card.size / 2) # scale and shake around the middle
	var box := VBoxContainer.new()
	box.name = "Box"
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(box)
	var icons := HBoxContainer.new()
	icons.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(icons)
	for tex in ICONS[drink_name]:
		var icon := TextureRect.new()
		icon.texture = tex
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(40, 36) # 4x the 10x9 sprite
		icons.add_child(icon)
	var number := Label.new()
	number.text = "Order #%d" % order_number
	number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	number.add_theme_font_size_override("font_size", 16)
	number.add_theme_color_override("font_color", COFFEE)
	box.add_child(number)
	box.move_child(number, 0)
	var drink := Label.new()
	drink.text = drink_name.capitalize()
	drink.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(drink)
	var buzz := Label.new() # what drinking this order would give the barista instead
	buzz.text = "%d pts  +%d caffeine" % [Game.DRINKS[drink_name], caffeine]
	buzz.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	buzz.add_theme_font_size_override("font_size", 16)
	buzz.add_theme_color_override("font_color", COFFEE)
	box.add_child(buzz)
	var timer := ProgressBar.new()
	timer.name = "Timer"
	timer.max_value = 1.0
	timer.show_percentage = false
	timer.custom_minimum_size.y = 12
	timer.add_theme_stylebox_override("fill", StyleBoxFlat.new()) # own copy so each card's color is separate
	box.add_child(timer)
	return card
