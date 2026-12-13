class_name Station
extends StaticBody2D

@export var station_name := "Station"

@onready var status_label: Label = $StatusLabel
@onready var item_slot: Node2D = $ItemSlot


func _ready() -> void:
	add_to_group("stations")
	$NameLabel.text = station_name


func interact(_barista: Barista) -> void:
	pass


func set_highlight(on: bool) -> void:
	$Visual.modulate = Color(1.5, 1.4, 1.1) if on else Color.WHITE


func set_status(text: String) -> void:
	status_label.text = text


func hold_item(item: Item) -> void:
	if item.get_parent():
		item.reparent(item_slot, false)
	else:
		item_slot.add_child(item)
	item.position = Vector2.ZERO
