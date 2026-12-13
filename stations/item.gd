class_name Item
extends Node2D

enum Kind { GROUNDS, SHOT, MILK, CUP }

const FRESH_TIME := 20.0
const PERFECT_TIME := 10.0
const TEXTURES := {
	Kind.GROUNDS: preload("res://art/cozy/counter/jar_4.png"),
	Kind.SHOT: preload("res://art/cozy/cups/glass_mocha.png"),
	Kind.MILK: preload("res://art/cozy/cups/glass_milk.png"),
	Kind.CUP: preload("res://art/cozy/cups/cup_white.png"),
}
const DRINKS := {
	"Espresso": preload("res://art/cozy/cups/cup_coffee.png"),
	"Latte": preload("res://art/cozy/cups/mug_green.png"),
	"Double": preload("res://art/cozy/cups/mug_purple.png"),
}
const NAMES := {Kind.GROUNDS: "Grounds", Kind.SHOT: "Shot", Kind.MILK: "Milk", Kind.CUP: "Cup"}

var kind: Kind = Kind.GROUNDS
var age := 0.0
var parts: Array[Item] = []
var ticking: AudioStreamPlayer

var visual := Sprite2D.new()
var label := Label.new()


static func create(k: Kind) -> Item:
	var it := Item.new()
	it.kind = k
	return it


func _ready() -> void:
	visual.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visual.scale = Vector2(2, 2)
	add_child(visual)
	label.add_theme_font_size_override("font_size", 11)
	label.add_theme_color_override("font_color", Color.BLACK)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = Vector2(-40, 13)
	label.size = Vector2(80, 16)
	add_child(label)
	refresh()


func _process(delta: float) -> void:
	if has_freshness() and age < FRESH_TIME and not get_parent() is Item:
		var was_perfect := age < PERFECT_TIME
		age = minf(age + delta, FRESH_TIME)
		if was_perfect and age >= PERFECT_TIME and not get_parent() is Item:
			ticking = Sound.play("freshness")
		if age == FRESH_TIME:
			stop_ticking()
			refresh()
	queue_redraw()


func stop_ticking() -> void:
	if is_instance_valid(ticking):
		ticking.queue_free()


func _exit_tree() -> void:
	stop_ticking()


func has_freshness() -> bool:
	return kind == Kind.SHOT or kind == Kind.MILK


func is_spoiled() -> bool:
	if kind == Kind.CUP:
		return parts.any(func(p): return p.is_spoiled())
	return has_freshness() and age >= FRESH_TIME


func is_perfect() -> bool:
	if kind == Kind.CUP:
		return not parts.is_empty() and parts.all(func(p): return p.is_perfect())
	return has_freshness() and age < PERFECT_TIME


func worst_age() -> float:
	if kind == Kind.CUP:
		var worst := -1.0
		for p in parts:
			worst = maxf(worst, p.age)
		return worst
	return age if has_freshness() else -1.0


func count_of(k: Kind) -> int:
	return parts.filter(func(p): return p.kind == k).size()


func can_accept(part: Item) -> bool:
	if not part.has_freshness() or part.is_spoiled() or parts.size() >= 2:
		return false
	return not (part.kind == Kind.MILK and count_of(Kind.MILK) > 0)


func add_part(part: Item) -> void:
	parts.append(part)
	part.reparent(self, false)
	part.position = Vector2.ZERO
	part.visible = false
	refresh()


func drink_name() -> String:
	var shots := count_of(Kind.SHOT)
	var milk := count_of(Kind.MILK)
	if shots == 1 and milk == 0:
		return "Espresso"
	if shots == 1 and milk == 1:
		return "Latte"
	if shots == 2 and milk == 0:
		return "Double"
	return ""


func refresh() -> void:
	visual.texture = TEXTURES[kind]
	label.text = NAMES[kind]
	if kind == Kind.CUP and not parts.is_empty():
		label.text = drink_name() if drink_name() != "" else "Milk"
		visual.texture = DRINKS.get(drink_name(), TEXTURES[kind])
	elif is_spoiled():
		visual.modulate = Color(0.5, 0.6, 0.3)
		label.text = "Sour" if kind == Kind.SHOT else "Scorched"


func _draw() -> void:
	var a := worst_age()
	if a < 0.0:
		return
	draw_arc(Vector2.ZERO, 21, 0, TAU, 32, Color(0.4, 0.4, 0.4), 5)
	if a < FRESH_TIME:
		var col := Color(0.25, 0.75, 0.3) if a < PERFECT_TIME else Color(0.95, 0.7, 0.15)
		draw_arc(Vector2.ZERO, 21, -PI / 2, -PI / 2 + TAU * (1.0 - a / FRESH_TIME), 32, col, 5)
