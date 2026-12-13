extends Node2D

const SNOW := Color(0.62, 0.66, 0.78)
const SNOW_DARK := Color(0.52, 0.56, 0.69)
const SIDEWALK := Color(0.4, 0.41, 0.5)
const CURB := Color(0.3, 0.3, 0.38)
const ROAD := Color(0.2, 0.2, 0.27)
const LINE := Color(0.85, 0.75, 0.45)
const CROSSING := Color(0.75, 0.77, 0.84)
const PINE := Color(0.16, 0.3, 0.27)
const PINE_LIGHT := Color(0.22, 0.4, 0.33)
const TRUNK := Color(0.33, 0.22, 0.17)
const CAP := Color(0.9, 0.93, 0.98)
const SHADOW := Color(0.1, 0.1, 0.2, 0.28)
const LAMP := Color(1, 0.86, 0.55)
const TREES := [
	Vector2(-1.0, 1.2), Vector2(-1.0, 4.0), Vector2(-7.5, -1.5), Vector2(-7.5, 2), Vector2(-7.5, 5.5),
	Vector2(-7.5, 9), Vector2(-8.5, 12), Vector2(12.6, 0.5), Vector2(12.6, 4), Vector2(12.8, 7.5),
	Vector2(1.5, 10.6), Vector2(5, 10.8), Vector2(9, 10.6), Vector2(2, -2.2), Vector2(5.5, -2.4),
	Vector2(9, -2.2), Vector2(14, 10), Vector2(-3, 13),
]
const LAMPS := [Vector2(-1.4, -0.5), Vector2(-1.4, 5.3), Vector2(-1.4, 9.6), Vector2(11.5, 9.6)]


func g(i: float, j: float) -> Vector2:
	return Vector2(576 + (i - j) * 64, 140 + (i + j) * 32)


func quad(i0: float, j0: float, i1: float, j1: float, c: Color) -> void:
	draw_colored_polygon(PackedVector2Array([g(i0, j0), g(i1, j0), g(i1, j1), g(i0, j1)]), c)


func _draw() -> void:
	quad(-30, -30, 40, 40, SNOW)
	for k in 40:
		var i := float((k * 37) % 50) - 20.0
		var j := float((k * 53) % 46) - 18.0
		quad(i, j, i + 1.5, j + 0.8, SNOW_DARK)
	quad(-6, -30, -1.6, 40, ROAD)
	quad(-1.8, -30, -1.6, 40, CURB)
	for j in range(-30, 40, 2):
		quad(-3.9, j, -3.7, j + 1, LINE)
	for k in 6:
		quad(-5.8 + k * 0.7, 5.6, -5.5 + k * 0.7, 8.4, CROSSING)
	quad(-1.6, -1.2, 11.2, 9.2, CURB)
	quad(-1.6, -1.2, 11, 9, SIDEWALK)
	for i in range(-1, 11):
		quad(i, -1.2, i + 0.04, 9.2, CURB)
	quad(-0.5, 0, 0, 8, SHADOW)
	quad(0, -0.5, 10, 0, SHADOW)
	var things := []
	for t in TREES:
		things.append([g(t.x, t.y), true])
	for l in LAMPS:
		things.append([g(l.x, l.y), false])
	things.sort_custom(func(a, b): return a[0].y < b[0].y)
	for t in things:
		if t[1]:
			tree(t[0])
		else:
			lamp(t[0])


func tree(p: Vector2) -> void:
	draw_set_transform(p, 0, Vector2(1, 0.5))
	draw_circle(Vector2.ZERO, 26, SHADOW)
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(p + Vector2(-5, -16), Vector2(10, 18)), TRUNK)
	for k in 3:
		var w := 34.0 - k * 9
		var y := p.y - 12 - k * 24
		var tip := Vector2(p.x, y - 40)
		draw_colored_polygon(PackedVector2Array([Vector2(p.x - w, y), Vector2(p.x + w, y), tip]), PINE)
		draw_colored_polygon(PackedVector2Array([Vector2(p.x, y), Vector2(p.x + w, y), tip]), PINE_LIGHT)
		draw_colored_polygon(PackedVector2Array([tip.lerp(Vector2(p.x - w, y), 0.4), tip.lerp(Vector2(p.x + w, y), 0.4), tip]), CAP)
		draw_rect(Rect2(p.x - w, y - 4, w * 2, 4), CAP)


func lamp(p: Vector2) -> void:
	draw_circle(p + Vector2(0, -78), 30, Color(LAMP, 0.12))
	draw_rect(Rect2(p + Vector2(-3, -72), Vector2(6, 72)), Color(0.14, 0.14, 0.18))
	draw_rect(Rect2(p + Vector2(-9, -88), Vector2(18, 16)), Color(0.14, 0.14, 0.18))
	draw_rect(Rect2(p + Vector2(-6, -85), Vector2(12, 11)), LAMP)
