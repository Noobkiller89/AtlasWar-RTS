extends Node3D
## Cámara ortográfica isométrica. No lee la entrada: la mueve el controlador táctil
## (un dedo en terreno vacío = desplazar, dos dedos = zoom) o la rueda del ratón.

const MIN_SIZE := 10.0
const MAX_SIZE := 44.0
const PITCH := -35.264

var camera: Camera3D
var bounds := Rect2(0, 0, 128, 128)


func _ready() -> void:
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 20.0
	camera.near = 0.1
	camera.far = 400.0
	add_child(camera)
	rotation_degrees = Vector3(0, 45, 0)
	camera.rotation_degrees = Vector3(PITCH, 0, 0)
	camera.position = camera.transform.basis.z * 80.0


func look_at_cell(x: float, z: float) -> void:
	position = Vector3(x, 0, z)
	_clamp()


func pan(relative: Vector2) -> void:
	var vp := get_viewport().get_visible_rect().size
	var units_per_px := camera.size / vp.y
	var right := global_transform.basis.x
	var back := global_transform.basis.z
	# En isométrica, el eje vertical de pantalla recorre el suelo 1/sin(35º) más rápido.
	position -= right * relative.x * units_per_px
	position -= back * relative.y * units_per_px / sin(deg_to_rad(-PITCH))
	_clamp()


func set_zoom(size: float) -> void:
	camera.size = clampf(size, MIN_SIZE, MAX_SIZE)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			set_zoom(camera.size * 0.9)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			set_zoom(camera.size * 1.1)


## Punto del terreno bajo una posición de pantalla.
func screen_to_ground(screen: Vector2, surface_y: Callable) -> Vector3:
	var o := camera.project_ray_origin(screen)
	var d := camera.project_ray_normal(screen)
	var y := 0.6
	var p := o
	for i in 3:
		if absf(d.y) < 0.0001:
			break
		p = o + d * ((y - o.y) / d.y)
		y = maxf(surface_y.call(int(floor(p.x)), int(floor(p.z))), 0.0)
	return p


func _clamp() -> void:
	position.x = clampf(position.x, bounds.position.x, bounds.end.x)
	position.z = clampf(position.z, bounds.position.y, bounds.end.y)
