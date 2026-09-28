extends Node3D
## Cámara ortográfica isométrica. Un dedo en terreno vacío = desplazar; dos dedos = zoom.
## Ratón (escritorio): arrastrar = desplazar, rueda = zoom.

const MIN_SIZE := 10.0
const MAX_SIZE := 44.0

var camera: Camera3D
var bounds := Rect2(0, 0, 128, 128)
var _touches := {}
var _pinch_start_dist := 0.0
var _pinch_start_size := 0.0
## Si es falso, el arrastre con un dedo no mueve la cámara (lo usa otra capa, p. ej. órdenes).
var pan_enabled := true


func _ready() -> void:
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 20.0
	camera.near = 0.1
	camera.far = 400.0
	add_child(camera)
	rotation_degrees = Vector3(0, 45, 0)
	camera.rotation_degrees = Vector3(-35.264, 0, 0)
	camera.position = camera.transform.basis.z * 80.0


func look_at_cell(x: float, z: float) -> void:
	position = Vector3(x, 0, z)
	_clamp()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_touches[event.index] = event.position
		else:
			_touches.erase(event.index)
		if _touches.size() == 2:
			var p: Array = _touches.values()
			_pinch_start_dist = (p[0] as Vector2).distance_to(p[1])
			_pinch_start_size = camera.size
	elif event is InputEventScreenDrag:
		_touches[event.index] = event.position
		if _touches.size() == 1 and pan_enabled:
			_pan(event.relative)
		elif _touches.size() == 2 and _pinch_start_dist > 0.0:
			var p: Array = _touches.values()
			var d := (p[0] as Vector2).distance_to(p[1])
			camera.size = clampf(_pinch_start_size * _pinch_start_dist / maxf(d, 1.0), MIN_SIZE, MAX_SIZE)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camera.size = clampf(camera.size * 0.9, MIN_SIZE, MAX_SIZE)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camera.size = clampf(camera.size * 1.1, MIN_SIZE, MAX_SIZE)


func _pan(relative: Vector2) -> void:
	var vp := get_viewport().get_visible_rect().size
	var units_per_px := camera.size / vp.y
	var right := global_transform.basis.x
	var forward := -global_transform.basis.z
	# En isométrica el eje vertical de pantalla recorre el suelo 1/sin(35º) más rápido.
	position -= right * relative.x * units_per_px
	position += forward * relative.y * units_per_px / sin(deg_to_rad(35.264)) * -1.0
	_clamp()


func _clamp() -> void:
	position.x = clampf(position.x, bounds.position.x, bounds.end.x)
	position.z = clampf(position.z, bounds.position.y, bounds.end.y)
