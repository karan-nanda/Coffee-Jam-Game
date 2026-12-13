extends Station

var cup: Item = null


func _ready() -> void:
	super()
	new_cup()


func _process(_delta: float) -> void:
	if cup.is_spoiled():
		set_status("Spoiled - bin it")
	elif cup.parts.is_empty():
		set_status("Drop shots / milk here")
	else:
		set_status("Press E to pick up")


func interact(barista: Barista) -> void:
	var held := barista.held
	if held == null:
		if not cup.parts.is_empty():
			barista.pick_up(cup)
			new_cup()
	elif held.kind == Item.Kind.CUP:
		if cup.parts.is_empty():
			cup.queue_free()
			cup = barista.drop()
			hold_item(cup)
	elif cup.can_accept(held):
		cup.add_part(barista.drop())
		Sound.play("pour")


func new_cup() -> void:
	cup = Item.create(Item.Kind.CUP)
	hold_item(cup)
