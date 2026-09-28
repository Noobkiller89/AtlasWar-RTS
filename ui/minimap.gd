extends Control
## Minimapa: terreno, unidades (puntos por jugador) y el área que ve la cámara.
## Tocar o arrastrar sobre él mueve la cámara.

signal jump_to(cell: Vector2)

const COLORS := [Color("#7f9444"), Color("#2f5f8e"), Color("#3f5a28"), Color("#5f8fb3"), Color("#b89a62"), Color("#6b5536"), Color("#8e887c")]

var map_size := Vector2i(128, 128)
var _tex: ImageTexture
var _dots := PackedVector2Array()
var _dot_owner := PackedInt32Array()
var _view := PackedVector2Array()
var faction_colors: Array[Color] = [Color("#f0c040"), Color("#e04a3a")]


func setup(size: Vector2i, terrain: PackedByteArray, levels: PackedByteArray) -> void:
	map_size = size
	var img := Image.create(size.x, size.y, false, Image.FORMAT_RGB8)
	for y in size.y:
		for x in size.x:
			var i := y * size.x + x
			var c: Color = COLORS[terrain[i]]
			if terrain[i] == 0 and levels[i] >= 2:
				c = Color("#a39a5c")
			img.set_pixel(x, y, c)
	_tex = ImageTexture.create_from_image(img)
	mouse_filter = Control.MOUSE_FILTER_STOP


## positions en casillas (x, z); owners en paralelo; view = 4 esquinas de la cámara sobre el suelo.
func refresh(positions: PackedVector2Array, owners: PackedInt32Array, view: PackedVector2Array) -> void:
	_dots = positions
	_dot_owner = owners
	_view = view
	queue_redraw()


func _to_local(cell: Vector2) -> Vector2:
	return cell / Vector2(map_size) * size


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size).grow(3), Color(0, 0, 0, 0.8))
	if _tex:
		draw_texture_rect(_tex, Rect2(Vector2.ZERO, size), false)
	for k in _dots.size():
		var p := _to_local(_dots[k])
		draw_rect(Rect2(p - Vector2(2, 2), Vector2(4, 4)), faction_colors[_dot_owner[k] % faction_colors.size()])
	if _view.size() == 4:
		var pts := PackedVector2Array()
		for v in _view:
			pts.append(_to_local(v))
		pts.append(pts[0])
		draw_polyline(pts, Color.WHITE, 2.0)


func _gui_input(event: InputEvent) -> void:
	var pos := Vector2.INF
	if event is InputEventScreenTouch and event.pressed:
		pos = event.position
	elif event is InputEventScreenDrag:
		pos = event.position
	elif event is InputEventMouseButton and event.pressed:
		pos = event.position
	if pos != Vector2.INF:
		jump_to.emit(pos / size * Vector2(map_size))
		accept_event()
