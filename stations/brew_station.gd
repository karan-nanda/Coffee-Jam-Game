extends Station

@export var work_time := 2.0
@export var sound := "grinder"
@export var output_kind: Item.Kind = Item.Kind.GROUNDS
@export var needs_input := false
@export var input_kind: Item.Kind = Item.Kind.GROUNDS

var time_left := 0.0
var output: Item = null
var playing: AudioStreamPlayer


func _process(delta: float) -> void:
	if time_left > 0.0:
		time_left -= delta
		if time_left <= 0.0:
			stop_sound()
			output = Item.create(output_kind)
			hold_item(output)
	if time_left > 0.0:
		set_status("%.1fs" % time_left)
	elif output != null:
		set_status("Spoiled - bin it" if output.is_spoiled() else "Ready")
	elif needs_input:
		set_status("Bring " + Item.NAMES[input_kind].to_lower())
	else:
		set_status("Press E")


func interact(barista: Barista) -> void:
	var held := barista.held
	if output != null:
		if held == null:
			barista.pick_up(output)
			output = null
		elif held.kind == Item.Kind.CUP and held.can_accept(output):
			held.add_part(output)
			output = null
			Sound.play("pour")
	elif time_left <= 0.0:
		if not needs_input:
			start_work()
		elif needs_input and barista.held != null and barista.held.kind == input_kind:
			barista.drop().queue_free()
			start_work()


func start_work() -> void:
	time_left = work_time
	playing = Sound.play(sound)


func stop_sound() -> void:
	if is_instance_valid(playing):
		playing.queue_free()


func _exit_tree() -> void:
	stop_sound()
