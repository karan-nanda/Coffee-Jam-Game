extends Control

const FONT := preload("res://player/help/font/Chewy-Regular.ttf")
const WAVE_START := 70.0
const WAVE_END := 50.0
const WAVE_GAP := 5.0
const STEP := 0.25
const MAX_MULT := 2.0

var combo := 0
var stats := {}
var in_wave := false
var combo_label := Label.new()
var banner := Label.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	style(combo_label, 34)
	combo_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	combo_label.offset_left = -300
	combo_label.offset_right = -16
	combo_label.offset_top = 160
	combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(combo_label)
	style(banner, 72)
	banner.text = "Rush hour!"
	banner.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	banner.offset_left = -400
	banner.offset_right = 400
	banner.offset_top = 10
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.hide()
	add_child(banner)
	stats = {"drinks": {}, "perfect": 0, "combo": 0, "missed": 0}
	Game.set_meta("breakdown", stats)
	Game.drink_served.connect(served)
	Game.ticket_expired.connect(missed)
	Game.drink_refused.connect(func(_d): reset())
	refresh()


func style(l: Label, size: int) -> void:
	l.add_theme_font_override("font", FONT)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color(1, 0.93, 0.78))
	l.add_theme_color_override("font_outline_color", Color(0.27, 0.19, 0.16))
	l.add_theme_constant_override("outline_size", 12)


func multiplier() -> float:
	return minf(1.0 + STEP * maxf(combo - 1, 0), MAX_MULT)


func missed(_ticket) -> void:
	stats.missed += 1
	reset()


func served(ticket, points: int, perfect: bool) -> void:
	var d: Array = stats.drinks.get(ticket.drink, [0, 0])
	stats.drinks[ticket.drink] = [d[0] + 1, d[1] + Game.DRINKS[ticket.drink]]
	if perfect:
		stats.perfect += 1
	if not perfect:
		reset()
		return
	combo += 1
	var bonus := roundi(points * (multiplier() - 1.0))
	Game.score += bonus
	stats.combo += bonus
	refresh()


func reset() -> void:
	combo = 0
	refresh()


func refresh() -> void:
	combo_label.text = "Combo x%s" % str(multiplier()) if combo > 1 else ""


func _process(_delta: float) -> void:
	var wave: bool = Game.running and Game.time_left <= WAVE_START and Game.time_left > WAVE_END
	if wave and not in_wave:
		Sound.play("order")
		Sound.play("order")
	in_wave = wave
	banner.visible = wave and int(Game.time_left * 3) % 2 == 0
	if wave:
		Game._spawn_in = minf(Game._spawn_in, WAVE_GAP)
