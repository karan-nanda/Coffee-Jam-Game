extends Control

@onready var open_sign = $OpenButton
var hovering := false

func _ready():
	$AnimatedSprite2D.play("Frames Background")
	open_sign.pressed.connect(_on_open_pressed)
	open_sign.mouse_entered.connect(_on_sign_hover)
	open_sign.mouse_exited.connect(_on_sign_unhover)
	$ExitButton.pressed.connect(_on_exit_pressed)
	_flicker_loop()

func _on_sign_hover():
	hovering = true
	open_sign.modulate = Color.WHITE   # stays fully lit while hovered

func _on_sign_unhover():
	hovering = false

func _flicker_loop():
	while is_inside_tree():
		# shorter waits between flicker bursts
		await get_tree().create_timer(randf_range(0.4, 1.5)).timeout
		if hovering or not is_inside_tree():
			continue

		# sometimes a long blackout, sometimes a quick stutter
		if randf() < 0.2:
			open_sign.modulate = Color(0.15, 0.15, 0.2)   # nearly off
			await get_tree().create_timer(randf_range(0.3, 0.8)).timeout
		else:
			for i in randi_range(2, 6):                   # more flickers per burst
				if hovering:
					break
				open_sign.modulate = Color(randf_range(0.15, 0.5), randf_range(0.15, 0.5), randf_range(0.2, 0.6))
				await get_tree().create_timer(randf_range(0.02, 0.08)).timeout
				open_sign.modulate = Color.WHITE
				await get_tree().create_timer(randf_range(0.02, 0.06)).timeout

		if is_inside_tree():
			open_sign.modulate = Color.WHITE

func _on_open_pressed():
	get_tree().change_scene_to_file("res://main.tscn")

func _on_exit_pressed():
	get_tree().quit()
