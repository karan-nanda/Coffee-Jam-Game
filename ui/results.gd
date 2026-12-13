extends Control
## Results screen: score, stars, Retry.


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := Panel.new() # cream background from cozy_theme
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override("separation", 12)
	add_child(box)
	var stars := Game.stars()
	for line in [
		"Rush over!" if stars > 0 else "Not enough coffee...",
		"Score: %d" % Game.score,
	]:
		var label := Label.new()
		label.text = line
		label.add_theme_font_size_override("font_size", 40)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(label)
	# stars as mugs: earned ones full color, missing ones faded
	var mugs := HBoxContainer.new()
	mugs.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(mugs)
	for i in Game.STAR_SCORES.size():
		var mug := TextureRect.new()
		mug.texture = preload("res://art/cozy/cups/mug_green.png")
		mug.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mug.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		mug.custom_minimum_size = Vector2(80, 72) # 8x the 10x9 sprite
		if i >= stars:
			mug.modulate = Color(1, 1, 1, 0.25)
		mugs.add_child(mug)
	var stats: Dictionary = Game.get_meta("breakdown", {})
	if not stats.is_empty():
		var rows := GridContainer.new()
		rows.columns = 2
		rows.add_theme_constant_override("h_separation", 60)
		box.add_child(rows)
		var lines := []
		for drink in Game.DRINKS:
			var d: Array = stats.drinks.get(drink, [0, 0])
			lines.append(["%s x%d" % [drink.capitalize(), d[0]], "+%d" % d[1]])
		lines.append(["Perfect bonus x%d" % stats.perfect, "+%d" % (stats.perfect * Game.PERFECT_BONUS)])
		lines.append(["Combo bonus", "+%d" % stats.combo])
		lines.append(["Missed orders x%d" % stats.missed, "-%d" % (stats.missed * Game.EXPIRE_PENALTY)])
		for line in lines:
			for k in 2:
				var cell := Label.new()
				cell.text = line[k]
				cell.add_theme_font_size_override("font_size", 28)
				cell.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if k == 1 else HORIZONTAL_ALIGNMENT_LEFT
				rows.add_child(cell)
	var retry := Button.new()
	retry.text = "Retry"
	retry.pressed.connect(func(): get_tree().change_scene_to_file("res://main.tscn"))
	box.add_child(retry)
	var menu := Button.new()
	menu.text = "Menu"
	menu.pressed.connect(func(): get_tree().change_scene_to_file("res://title_screen.tscn"))
	box.add_child(menu)
	retry.grab_focus()
