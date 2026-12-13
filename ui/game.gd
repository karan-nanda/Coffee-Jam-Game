extends Node
## Rush state: tickets, score, clock and stars. Autoloaded as `Game`.
## Gameplay: the pickup window calls Game.serve(drink, perfect); drinking a cup calls Game.drink(drink);
## the barista's move speed is multiplied by Game.speed_scale().
## Audio: connect to the signals below to play sounds.

signal ticket_added(ticket: Ticket)
signal ticket_expired(ticket: Ticket)
signal drink_served(ticket: Ticket, points: int, perfect: bool)
signal drink_refused(drink: String)
signal rush_over(score: int, stars: int)
signal caffeine_gained(amount: int)

# Tuning: Corner Cafe numbers from the design doc.
const RUSH_TIME := 180.0
const TICKET_TIME := 50.0
const MAX_TICKETS := 3
const SPAWN_GAP := 10.0 # ponytail: fixed gap between orders, not in the doc; tune in playtests
const DRINKS := {"espresso": 40, "latte": 60, "double": 70}
const PERFECT_BONUS := 100
const EXPIRE_PENALTY := 20
const STAR_SCORES := [300, 550, 800]
# Caffeine: the barista's stamina. Not in the design doc; tune in playtests.
const CAFFEINE_MAX := 10.0
const CAFFEINE_DRAIN := CAFFEINE_MAX / 120.0 # per second: full to empty in 120 s
const CAFFEINE_GAIN := [1, 5] # each ticket rolls its own amount, whatever the drink
const CAFFEINE_LOW := 3.0 # at or below this the meter is red and the barista slows down...
const SLOW_SPEED := 0.5 # ...down to this speed scale at 0

class Ticket:
	var drink: String
	var time_left: float
	var caffeine: int # what drinking this order gives instead of serving it

var score := 0
var time_left := 0.0
var tickets: Array[Ticket] = [] # oldest first
var running := false
var caffeine := CAFFEINE_MAX
var _spawn_in := 0.0


func start() -> void:
	score = 0
	time_left = RUSH_TIME
	tickets.clear()
	caffeine = CAFFEINE_MAX
	_spawn_in = 0.0
	running = true


func _process(delta: float) -> void:
	if running:
		tick(delta)


func tick(delta: float) -> void:
	time_left -= delta
	caffeine = maxf(caffeine - CAFFEINE_DRAIN * delta, 0.0)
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
		t.caffeine = randi_range(CAFFEINE_GAIN[0], CAFFEINE_GAIN[1])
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


## The barista drinks a finished cup instead of serving it. Gains the caffeine shown on the
## oldest ticket for that drink (a random roll if none wants it). The ticket stays open.
func drink(drink_name: String) -> int:
	if not running:
		return 0
	var amount := randi_range(CAFFEINE_GAIN[0], CAFFEINE_GAIN[1])
	for t in tickets:
		if t.drink == drink_name:
			amount = t.caffeine
			break
	caffeine = minf(caffeine + amount, CAFFEINE_MAX)
	caffeine_gained.emit(amount)
	return amount


## Multiply the barista's move speed by this: 1.0 normally, down to SLOW_SPEED when out of caffeine.
func speed_scale() -> float:
	return lerpf(SLOW_SPEED, 1.0, clampf(caffeine / CAFFEINE_LOW, 0.0, 1.0))


func stars() -> int:
	return STAR_SCORES.filter(func(s): return score >= s).size()
