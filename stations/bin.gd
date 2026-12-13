extends Station


func _ready() -> void:
	super()
	set_status("Spoiled parts here")


func interact(barista: Barista) -> void:
	if barista.held != null:
		barista.drop().queue_free()
		Sound.play("bin")
