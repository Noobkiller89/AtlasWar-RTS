extends Control
## Rueda de órdenes (estilo rueda de armas): mantener pulsado sobre la selección la abre bajo el dedo;
## deslizar hacia un sector lo resalta y soltar lo elige (un solo gesto).
## Si se suelta sin deslizar, queda abierta y se elige con un toque; tocar fuera la cierra.

signal chosen(action: String)

const INNER := 62.0
const OUTER := 190.0
const GOLD := Color("#d9a21b")

var center := Vector2.ZERO
var hovered := -1
## Array de [accion, texto]
var options: Array = []


func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func open(at: Vector2, p_options: Array) -> void:
	options = p_options
	var vp := get_viewport_rect().size
	center = Vector2(clampf(at.x, OUTER + 8, vp.x - OUTER - 8), clampf(at.y, OUTER + 8, vp.y - OUTER - 8))
	hovered = -1
	visible = true
	# Mientras está abierta, captura los toques (para elegir o cerrar).
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()


func close() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hovered = -1


## Sector bajo una posición de pantalla (-1 si está en el centro o muy lejos).
func segment_at(pos: Vector2) -> int:
	var d := pos - center
	if d.length() < INNER or d.length() > OUTER * 1.8 or options.is_empty():
		return -1
	var step := TAU / options.size()
	# El sector 0 está arriba; los ángulos crecen en sentido horario.
	var a := fposmod(d.angle() + PI / 2 + step / 2, TAU)
	return int(a / step) % options.size()


## Centro de un sector en pantalla (útil para pruebas y para colocar textos).
func segment_center(i: int) -> Vector2:
	var step := TAU / options.size()
	var a := -PI / 2 + i * step
	return center + Vector2(cos(a), sin(a)) * ((INNER + OUTER) / 2 + 12)


func index_of(action: String) -> int:
	for i in options.size():
		if options[i][0] == action:
			return i
	return -1


func hover(pos: Vector2) -> void:
	var h := segment_at(pos)
	if h != hovered:
		hovered = h
		queue_redraw()


## Soltar el dedo: elige el sector bajo él. Devuelve true si eligió algo.
func release(pos: Vector2) -> bool:
	var i := segment_at(pos)
	if i < 0:
		return false
	_choose(i)
	return true


func _gui_input(event: InputEvent) -> void:
	var pos := Vector2.INF
	if event is InputEventScreenTouch and event.pressed:
		pos = event.position
	elif event is InputEventMouseButton and event.pressed:
		pos = event.position
	if pos == Vector2.INF:
		return
	accept_event()
	var i := segment_at(pos)
	if i >= 0:
		_choose(i)
	else:
		close()


func _choose(i: int) -> void:
	var action: String = options[i][0]
	close()
	chosen.emit(action)


func _draw() -> void:
	if options.is_empty():
		return
	var n := options.size()
	var step := TAU / n
	var font := ThemeDB.fallback_font
	draw_circle(center, OUTER + 6, Color(0, 0, 0, 0.35))
	for i in n:
		var a0 := -PI / 2 + i * step - step / 2 + 0.02
		var a1 := a0 + step - 0.04
		var pts := PackedVector2Array()
		for k in 13:
			var a := lerpf(a0, a1, k / 12.0)
			pts.append(center + Vector2(cos(a), sin(a)) * OUTER)
		for k in range(12, -1, -1):
			var a := lerpf(a0, a1, k / 12.0)
			pts.append(center + Vector2(cos(a), sin(a)) * INNER)
		var fill := Color(GOLD, 0.85) if i == hovered else Color(0.12, 0.11, 0.09, 0.82)
		draw_colored_polygon(pts, fill)
		var text: String = options[i][1]
		var size := 19
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, size).x
		var c := segment_center(i)
		draw_string(font, c + Vector2(-w / 2, 8), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size,
			Color(0.1, 0.08, 0.05) if i == hovered else Color(0.95, 0.92, 0.85))
	draw_circle(center, INNER - 4, Color(0.12, 0.11, 0.09, 0.9))
	var label := "Desliza y suelta" if hovered < 0 else String(options[hovered][1])
	var lw := font.get_string_size(label, HORIZONTAL_ALIGNMENT_CENTER, -1, 15).x
	draw_string(font, center + Vector2(-lw / 2, 6), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, GOLD)
