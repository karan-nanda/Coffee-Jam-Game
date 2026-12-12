extends Node
## Rush state: tickets, score, clock and stars. Autoloaded as `Game`.
## Gameplay: the pickup window calls Game.serve(drink, perfect).
## Audio: connect to the signals below to play sounds.

signal ticket_added(ticket: Ticket)
signal ticket_expired(ticket: Ticket)
signal drink_served(ticket: Ticket, points: int, perfect: bool)
signal drink_refused(drink: String)
signal rush_over(score: int, stars: int)

# Tuning: Corner Cafe numbers from the design doc.
const RUSH_TIME := 180.0
const TICKET_TIME := 50.0
const MAX_TICKETS := 3
const SPAWN_GAP := 10.0 # ponytail: fixed gap between orders, not in the doc; tune in playtests
const DRINKS := {"espresso": 40, "latte": 60, "double": 70}
const PERFECT_BONUS := 100
const EXPIRE_PENALTY := 20
const STAR_SCORES := [300, 550, 800]

class Ticket:
	var drink: String
	var time_left: float

var score := 0
var time_left := 0.0
var tickets: Array[Ticket] = [] # oldest first
var running := false
var _spawn_in := 0.0


func start() -> void:
	score = 0
	time_left = RUSH_TIME
	tickets.clear()
	_spawn_in = 0.0
	running = true


func _process(delta: float) -> void:
	if running:
		tick(delta)


func tick(delta: float) -> void:
	time_left -= delta
	for i in range(tickets.size() - 1, -1, -1):
		var t := tickets[i]
		t.time_left -= delta
		if t.time_left <= 0.0:
			tickets.remove_at(i)
			score -= EXPIRE_PENALTY
			ticket_expired.emit(t)
	_spawn_in -= delta
	if _spawn_in <= 0.0 and tickets.size() < MAX_TICKETS:
		_spawn_in = SPAWN_GAP
		var t := Ticket.new()
		t.drink = DRINKS.keys().pick_random()
		t.time_left = TICKET_TIME
		tickets.append(t)
		ticket_added.emit(t)
	if time_left <= 0.0:
		time_left = 0.0
		running = false
		rush_over.emit(score, stars())


## Serve a drink ("espresso", "latte" or "double"). perfect = every part was still green.
## Fills the oldest matching ticket and returns true; returns false if no ticket wants it (refused).
func serve(drink: String, perfect: bool) -> bool:
	if not running:
		return false
	for t in tickets:
		if t.drink == drink:
			tickets.erase(t)
			var points: int = DRINKS[drink] + (PERFECT_BONUS if perfect else 0)
			score += points
			drink_served.emit(t, points, perfect)
			return true
	drink_refused.emit(drink)
	return false


func stars() -> int:
	return STAR_SCORES.filter(func(s): return score >= s).size()
