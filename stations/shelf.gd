class_name Shelf
extends Station

var item: Item = null


func _ready() -> void:
	super()
	set_status("")


func interact(barista: Barista) -> void:
	var held := barista.held
	if held == null:
		if item != null:
			barista.pick_up(item)
			item = null
	elif item == null:
		item = barista.drop()
		hold_item(item)
	elif item.kind == Item.Kind.CUP and item.can_accept(held):
		item.add_part(barista.drop())
		Sound.play("pour")
