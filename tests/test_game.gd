extends SceneTree
## Run: godot --headless --path . --script tests/test_game.gd


func _init() -> void:
	var g = load("res://ui/game.gd").new()
	g.start()
	g.tick(0.1)
	assert(g.tickets.size() == 1, "first ticket arrives at once")
	var drink: String = g.tickets[0].drink
	var wrong: String = "latte" if drink != "latte" else "espresso"
	var refused := [""]
	g.drink_refused.connect(func(d): refused[0] = d)
	assert(not g.serve(wrong, true), "wrong drink refused")
	assert(refused[0] == wrong, "refusal is signalled for the bad-serve sound")
	assert(g.serve(drink, true), "right drink accepted")
	assert(g.score == g.DRINKS[drink] + 100, "price + perfect bonus")

	g.start()
	g.tick(0.1)
	var t0 = g.tickets[0]
	assert(t0.caffeine >= g.CAFFEINE_GAIN[0] and t0.caffeine <= g.CAFFEINE_GAIN[1], "each ticket rolls caffeine")
	g.tick(20.0)
	var before: float = g.caffeine
	assert(before < g.CAFFEINE_MAX, "caffeine drains")
	assert(g.drink(t0.drink) == t0.caffeine, "drinking gives that ticket's caffeine")
	assert(is_equal_approx(g.caffeine, minf(before + t0.caffeine, g.CAFFEINE_MAX)), "caffeine goes up, capped")
	assert(t0 in g.tickets, "drinking does not close the ticket")
	g.caffeine = 0.0
	assert(g.speed_scale() == g.SLOW_SPEED, "no caffeine = slow")
	g.caffeine = g.CAFFEINE_MAX
	assert(g.speed_scale() == 1.0, "full caffeine = full speed")

	g.start()
	for i in 120:
		g.tick(1.0)
	assert(g.tickets.size() == 3, "never more than 3 tickets")
	assert(g.score < 0, "expired tickets cost points")

	g.start()
	g.score = 600
	assert(g.stars() == 2, "550 = 2 stars")
	var ended := [false]
	g.rush_over.connect(func(_s, _st): ended[0] = true)
	g.tick(181.0)
	assert(ended[0] and not g.running, "rush ends after 3 minutes")
	assert(not g.serve("latte", false), "no serving after the rush")

	g.free()
	print("all game tests passed")
	quit()
