extends Node2D

const CUSTOMER := preload("res://player/customers/customer.tscn")
const LANE_IN := 6.8
const LANE_OUT := 7.1
const AISLE := 8.2

@export var regulars := 4

var looks := []
var line: Array[Customer] = []
var waiting := {}

@onready var spots := [$"../Queue/Spot1", $"../Queue/Spot2", $"../Queue/Spot3", $"../Queue/Spot4"]


func _ready() -> void:
	Game.ticket_added.connect(_on_order)
	Game.ticket_expired.connect(_on_expired)
	Game.drink_served.connect(_on_served)
	for i in regulars:
		seat_regular.call_deferred()


func tile(i: float, j: float) -> Vector2:
	return Vector2(576 + (i - j) * 64, 172 + (i + j) * 32)


func tile_i(p: Vector2) -> float:
	return (p.x - 576) / 128 + (p.y - 172) / 64


func tile_j(p: Vector2) -> float:
	return (p.y - 172) / 64 - (p.x - 576) / 128


func add_customer(at: Vector2) -> Customer:
	var c: Customer = CUSTOMER.instantiate()
	c.position = at
	add_child(c)
	if looks.is_empty():
		looks = range(1, 15)
		looks.shuffle()
	c.visual.texture = load("res://art/characters/customer_%02d.png" % looks.pop_back())
	return c


func _on_order(ticket: Game.Ticket) -> void:
	var c := add_customer(tile(0, LANE_OUT))
	c.fade_in()
	waiting[ticket] = c
	line.append(c)
	var spot := spot_at(line.size() - 1)
	c.walk([tile(tile_i(spot), LANE_IN), spot])


func step_out(ticket: Game.Ticket) -> Customer:
	var c: Customer = waiting[ticket]
	waiting.erase(ticket)
	line.erase(c)
	for i in line.size():
		line[i].walk([spot_at(i)])
	return c


func spot_at(k: int) -> Vector2:
	if k < spots.size():
		return spots[k].position
	return tile(minf(1.0 + (k - spots.size()) * 0.8, 7.0), 7.6)


func _on_expired(ticket: Game.Ticket) -> void:
	leave(step_out(ticket))


func _on_served(ticket: Game.Ticket, _points: int, _perfect: bool) -> void:
	var c := step_out(ticket)
	c.walk([tile(tile_i(c.position), LANE_IN), tile(4.6, LANE_IN), tile(4.6, 6)])
	await c.arrived
	c.take_drink(ticket.drink)
	var seat := free_seat()
	if seat == null:
		leave(c)
		return
	seat.taken = true
	var j := tile_j(seat.position)
	c.walk([tile(5, 6.5), tile(AISLE, 6.5), tile(AISLE, j), seat.position])
	await c.arrived
	enjoy(c, seat)


func enjoy(c: Customer, seat: Seat) -> void:
	c.sit(seat)
	await c.sip(randi_range(5, 9))
	var j := tile_j(seat.position)
	c.stand_up()
	c.walk([tile(AISLE, j), tile(AISLE, LANE_OUT)])
	await c.arrived
	leave(c)


func leave(c: Customer) -> void:
	c.walk([tile(tile_i(c.position), LANE_OUT), tile(0, LANE_OUT)])
	await c.arrived
	c.fade_out()


func free_seat() -> Seat:
	var free := get_tree().get_nodes_in_group("seats").filter(func(s): return not s.taken)
	return free.pick_random() if not free.is_empty() else null


func seat_regular() -> void:
	var seat := free_seat()
	seat.taken = true
	var c := add_customer(seat.position)
	c.take_drink(Game.DRINKS.keys().pick_random())
	enjoy(c, seat)
