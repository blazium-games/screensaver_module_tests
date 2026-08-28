extends Node2D

var angle := 0.0

func _ready() -> void:
	if Screensaver.get_mode() == Screensaver.MODE_PREVIEW:
		return

func _process(delta: float) -> void:
	angle += delta
	queue_redraw()

func _draw() -> void:
	var size := get_viewport_rect().size
	var center := size * 0.5
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.03, 0.08))
	for i in 36:
		var a := angle * 0.4 + i * TAU / 36.0
		var r := 40.0 + (i % 6) * 18.0
		draw_circle(center + Vector2(cos(a), sin(a)) * r, 3.0, Color(0.9, 0.95, 1, 0.8))
	draw_circle(center + Vector2(cos(angle), sin(angle)) * 90.0, 22.0, Color(1, 0.92, 0.45))
