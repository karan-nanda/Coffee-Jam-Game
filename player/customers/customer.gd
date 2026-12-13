class_name Customer
extends Node2D

signal arrived

@export var speed := 130.0

var path: Array[Vector2] = []
var seat: Seat = null

@onready var visual: Sprite2D = $Visual
@onready var cup: Sprite2D = $Visual/Cup


func _process(delta: float) -> void:
	if path.is_empty():
		return
	if path[0].x != position.x:
		face(path[0].x < position.x)
	position = position.move_toward(path[0], speed * delta)
	visual.position.y = -absf(sin(Time.get_ticks_msec() * 0.012)) * 5
	if position == path[0]:
		path.pop_front()
		if path.is_empty():
			visual.position.y = 0
			arrived.emit()


func walk(points: Array[Vector2]) -> void:
	path = points


func face(left: bool) -> void:
	visual.flip_h = left
	cup.position.x = -5 if left else 5


func fade_in() -> void:
	modulate.a = 0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.4)


func fade_out() -> void:
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, 0.4)
	t.tween_callback(queue_free)


func take_drink(drink: String) -> void:
	cup.texture = Item.DRINKS[drink.capitalize()]
	cup.show()


func sit(where: Seat) -> void:
	seat = where
	position = seat.position + Vector2(0, -1 if seat.back_to_us else 1)
	visual.position.y = -seat.height
	visual.region_rect.size.y -= seat.hide_legs
	visual.offset.y -= seat.hide_legs / 2.0
	face(seat.face_left)


func stand_up() -> void:
	visual.position.y = 0
	visual.region_rect.size.y += seat.hide_legs
	visual.offset.y += seat.hide_legs / 2.0
	seat.taken = false
	seat = null


func sip(times: int) -> void:
	for i in times:
		var t := create_tween()
		t.tween_interval(randf_range(1.5, 3.5))
		t.tween_property(cup, "position:y", -10.0, 0.3)
		t.tween_interval(0.6)
		t.tween_property(cup, "position:y", -5.0, 0.3)
		await t.finished
	cup.hide()
