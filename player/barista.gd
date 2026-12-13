class_name Barista
extends CharacterBody2D

@export var speed := 340.0
@export var reach := 110.0

var held: Item = null
var target: Station = null

@onready var hold_point: Node2D = $HoldPoint
@onready var visual: Sprite2D = $Visual


func _physics_process(_delta: float) -> void:
	velocity = Input.get_vector("move_left", "move_right", "move_up", "move_down") * Vector2(1, 0.5) * speed * Game.speed_scale()
	move_and_slide()
	animate()
	update_target()
	if Input.is_action_just_pressed("interact") and target != null:
		target.interact(self)
	if Input.is_action_just_pressed("drink"):
		drink_held()


func animate() -> void:
	if velocity.x != 0:
		visual.flip_h = velocity.x < 0
	if velocity != Vector2.ZERO:
		visual.position.y = -absf(sin(Time.get_ticks_msec() * 0.012)) * 5
	else:
		visual.position.y = 0


func update_target() -> void:
	var best: Station = null
	var best_d := INF
	for s in get_tree().get_nodes_in_group("stations"):
		var d: float = ((s.global_position - global_position) * Vector2(1, 2)).length()
		if d >= reach:
			continue
		if s is Shelf:
			d += reach
		if d < best_d:
			best_d = d
			best = s
	if best != target:
		if target != null:
			target.set_highlight(false)
		target = best
		if target != null:
			target.set_highlight(true)


func drink_held() -> void:
	if held == null or held.kind != Item.Kind.CUP or held.drink_name() == "" or held.is_spoiled():
		return
	Game.drink(held.drink_name().to_lower())
	drop().queue_free()


func pick_up(item: Item) -> void:
	held = item
	item.reparent(hold_point, false)
	item.position = Vector2.ZERO


func drop() -> Item:
	var item := held
	held = null
	return item
