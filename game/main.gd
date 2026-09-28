extends Node3D
## Escena de arranque de la Fase 0.1.1: comprueba que el APK abre y renderiza.
## Se sustituye en los siguientes hitos por el bucle de juego real.

const VERSION := "0.1.1"

var _fps_label: Label


func _ready() -> void:
	_build_world()
	_build_hud()


func _build_world() -> void:
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 24.0
	cam.rotation_degrees = Vector3(-35.264, 45.0, 0.0)
	cam.position = Vector3(20, 20, 20)
	add_child(cam)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -30, 0)
	add_child(sun)

	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("#2b2720")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("#8a8070")
	add_child(env)

	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(32, 32)
	ground.mesh = plane
	ground.material_override = _mat(Color("#6b7a3a"))
	add_child(ground)

	# Dos bandos de marcadores para comprobar colores de facción.
	for i in 8:
		_marker(Vector3(-6 + (i % 4) * 1.5, 0, -3 - (i / 4) * 1.5), Color("#d9a21b"))
		_marker(Vector3(3 + (i % 4) * 1.5, 0, 3 + (i / 4) * 1.5), Color("#b5382e"))


func _marker(pos: Vector3, color: Color) -> void:
	var m := MeshInstance3D.new()
	var prism := PrismMesh.new()
	prism.size = Vector3(0.8, 1.2, 0.8)
	m.mesh = prism
	m.material_override = _mat(color)
	m.position = pos + Vector3(0, 0.6, 0)
	add_child(m)


func _mat(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	return mat


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var title := Label.new()
	title.text = "Atlas War  v%s" % VERSION
	title.position = Vector2(24, 16)
	title.add_theme_font_size_override("font_size", 28)
	layer.add_child(title)
	_fps_label = Label.new()
	_fps_label.position = Vector2(24, 56)
	_fps_label.add_theme_font_size_override("font_size", 20)
	layer.add_child(_fps_label)


func _process(_delta: float) -> void:
	_fps_label.text = "FPS: %d" % Engine.get_frames_per_second()
