extends Control
## Menú radial que aparece al mantener pulsado sobre la selección.
## Botones grandes en círculo alrededor del dedo; tocar uno = elegir (2 toques en total).

signal chosen(action: String)

const SIZE := Vector2(150, 64)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


## options: Array de [accion, texto].
func open(at: Vector2, options: Array) -> void:
	for c in get_children():
		c.queue_free()
	var vp := get_viewport_rect().size
	var n := options.size()
	# Elipse que crece con el número de opciones para que los botones no se solapen.
	var rx := 90.0 + n * 16.0
	var ry := 70.0 + n * 10.0
	# Mantenerla dentro de la pantalla.
	var center := Vector2(clampf(at.x, rx + SIZE.x / 2 + 8, vp.x - rx - SIZE.x / 2 - 8), clampf(at.y, ry + SIZE.y / 2 + 8, vp.y - ry - SIZE.y / 2 - 8))
	for i in n:
		var a := -PI / 2 + TAU * i / n
		var b := Button.new()
		b.text = options[i][1]
		b.add_theme_font_size_override("font_size", 22)
		b.custom_minimum_size = SIZE
		b.size = SIZE
		b.focus_mode = Control.FOCUS_NONE
		b.position = center + Vector2(cos(a) * rx, sin(a) * ry) - SIZE / 2
		var action: String = options[i][0]
		b.pressed.connect(func(): _choose(action))
		add_child(b)
	visible = true


func close() -> void:
	visible = false
	for c in get_children():
		c.queue_free()


func _choose(action: String) -> void:
	close()
	chosen.emit(action)
