extends Control
## Title screen: Play, How to Play, Credits.

# Placeholder text: Shoeb owns the final UI text.
const HOW_TO_PLAY := """Move: WASD or arrow keys.  Use a station: E or Space.
Grind beans, pull a shot, steam milk if the drink needs it, combine in a cup, serve at the window.
Shots and milk stay fresh for 8 seconds. Serve while green for +100.
Reach 300 points before the 3-minute rush ends."""
const CREDITS := "Made by Sameer, Karan, Krutik, Shoeb and our artist."

var info := Label.new()


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.add_theme_constant_override("separation", 12)
	add_child(box)
	var title := Label.new()
	title.text = "Coffee Jam Game"
	title.add_theme_font_size_override("font_size", 56)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	_button(box, "Play", func(): get_tree().change_scene_to_file("res://main.tscn"))
	_button(box, "How to Play", func(): info.text = HOW_TO_PLAY)
	_button(box, "Credits", func(): info.text = CREDITS)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(info)
	box.get_child(1).grab_focus()


func _button(parent: Node, text: String, action: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.pressed.connect(action)
	parent.add_child(b)
