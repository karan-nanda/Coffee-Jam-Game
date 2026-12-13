class_name Seat
extends StaticBody2D

@export var face_left := false
@export var back_to_us := false
@export var height := 20.0
@export var hide_legs := 3.0

var taken := false


func _ready() -> void:
	add_to_group("seats")
