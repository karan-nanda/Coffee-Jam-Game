extends Station


func _ready() -> void:
	super()
	set_status("Serve here")


func interact(barista: Barista) -> void:
	var cup := barista.held
	if cup == null or cup.kind != Item.Kind.CUP:
		return
	if cup.drink_name() == "" or cup.is_spoiled():
		set_status("Can't serve that")
		Sound.play("bad")
		return
	var perfect := cup.is_perfect()
	if not Game.serve(cup.drink_name().to_lower(), perfect):
		set_status("Nobody ordered that")
		return
	barista.drop().queue_free()
	set_status("Perfect!" if perfect else "Served")
