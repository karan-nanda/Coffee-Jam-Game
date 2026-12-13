class_name Shelf
extends Station

const SPOTS := [Vector2(-28, 0), Vector2(0, 0), Vector2(28, 0)]

var items: Array[Item] = []
var lit := false


func _ready() -> void:
	super()
	set_status("")


func _process(_delta: float) -> void:
	var pick := nearest()
	for it in items:
		it.modulate = Color(1.4, 1.3, 1.0) if lit and it == pick else Color.WHITE


func set_highlight(on: bool) -> void:
	super(on)
	lit = on


func nearest() -> Item:
	var b := get_parent().get_node_or_null("Barista") as Node2D
	var best: Item = null
	for it in items:
		if best == null or (b and it.global_position.distance_to(b.global_position) < best.global_position.distance_to(b.global_position)):
			best = it
	return best


func interact(barista: Barista) -> void:
	var held := barista.held
	if held == null:
		var it := nearest()
		if it:
			items.erase(it)
			it.modulate = Color.WHITE
			barista.pick_up(it)
		return
	for it in items:
		if it.kind == Item.Kind.CUP and it.can_accept(held):
			it.add_part(barista.drop())
			Sound.play("pour")
			return
	if items.size() < SPOTS.size():
		var used := items.map(func(x): return x.position)
		var it := barista.drop()
		hold_item(it)
		items.append(it)
		for s in SPOTS:
			if not used.has(s):
				it.position = s
				break
