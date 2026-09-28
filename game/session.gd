extends Node3D
## Sesión de juego (semana 2): carga datos, crea la simulación (C++ si está disponible),
## dibuja el Paso del Vado y dos ejércitos que maniobran solos mientras llegan los controles (semana 3).

const SimAdapter = preload("res://game/sim_adapter.gd")
const RecipeBuilder = preload("res://game/art/recipe_builder.gd")
const TerrainView = preload("res://game/view/terrain_view.gd")
const UnitView = preload("res://game/view/unit_view.gd")
const CameraRig = preload("res://game/camera_rig.gd")
const Commands = preload("res://sim/commands.gd")

const VERSION := "0.1.2"
const TICK_S := 0.1
const MAP := "res://data/mapas/paso_del_vado.json"

var sim: SimAdapter
var terrain: Node3D
var units_view: Node3D
var cam: Node3D
var hud: Label
var _acc := 0.0
var _tick_us := 0
var _units: Array
var _map: Dictionary
var _demo_step := 0


static func load_json(path: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(path))


func _ready() -> void:
	_map = load_json(MAP)
	_units = load_json("res://data/medieval/unidades.json")["unidades"]
	var rules: Dictionary = load_json("res://data/reglas/combate.json")
	var recipes: Dictionary = load_json("res://data/arte/recetas.json")
	var factions: Dictionary = load_json("res://data/medieval/facciones.json")["facciones"]
	var colors: Array[Color] = [Color(factions["imperio"]["color"]), Color(factions["estepa"]["color"])]

	sim = SimAdapter.new(_map, _units, rules, 12345)
	_setup_world()
	terrain = TerrainView.new()
	add_child(terrain)
	terrain.build(sim.grid_size(), sim.grid_terrain(), sim.grid_levels(), recipes["recetas"]["arbol"], recipes["paleta"])
	_place_buildings(recipes, colors)
	units_view = UnitView.new()
	add_child(units_view)
	units_view.setup(terrain, recipes, _units, colors)
	units_view.on_tick(sim)

	cam = CameraRig.new()
	add_child(cam)
	cam.bounds = Rect2(0, 0, sim.grid_size().x, sim.grid_size().y)
	cam.look_at_cell(40, 88)
	# Opciones para capturas: -- cam=x,z zoom=n
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("cam="):
			var xz := arg.substr(4).split(",")
			cam.look_at_cell(float(xz[0]), float(xz[1]))
		elif arg.begins_with("zoom="):
			cam.camera.size = float(arg.substr(5))
	_add_light()
	_add_hud()


func _setup_world() -> void:
	# Imperio (J1, suroeste) y Estepa (J2, noreste): ejércitos de demostración.
	var imp := ["imp_lancero", "imp_lancero", "imp_legionario", "imp_arquero", "imp_ballestero", "imp_catafracto"]
	var est := ["est_guerrero", "est_arquero_clan", "est_jinete", "est_arquero_caballo", "est_jinete_hierro", "est_jinete_tormenta"]
	for i in 36:
		sim.spawn_unit(0, imp[i % imp.size()], 30 + i % 9, 96 + i / 9, 3584)
		sim.spawn_unit(1, est[i % est.size()], 90 + i % 9, 24 + i / 9, 1536)
	for i in 4:
		sim.spawn_unit(0, "imp_buey", 20 + i, 110, 0)
		sim.spawn_unit(1, "est_jinete_recolector", 106 + i, 18, 0)


func _place_buildings(recipes: Dictionary, colors: Array[Color]) -> void:
	for start: Dictionary in _map["inicio"]:
		var mi := MeshInstance3D.new()
		mi.mesh = RecipeBuilder.build(recipes["recetas"]["cuartel_general"], recipes["paleta"], colors[start["jugador"]])
		var c: Array = start["cg"]
		mi.position = Vector3(c[0], terrain.surface_y(c[0], c[1]), c[1])
		add_child(mi)


func _add_light() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -35, 0)
	sun.light_energy = 1.1
	add_child(sun)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("#1c1a17")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("#9a927f")
	env.environment.ambient_light_energy = 0.9
	add_child(env)


func _add_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(16, 12)
	layer.add_child(panel)
	hud = Label.new()
	hud.add_theme_font_size_override("font_size", 18)
	panel.add_child(hud)


func _process(delta: float) -> void:
	_acc += delta
	var steps := 0
	while _acc >= TICK_S and steps < 5:
		_acc -= TICK_S
		steps += 1
		_demo_orders()
		var t0 := Time.get_ticks_usec()
		sim.step()
		_tick_us = Time.get_ticks_usec() - t0
		units_view.on_tick(sim)
	units_view.render(sim, clampf(_acc / TICK_S, 0.0, 1.0))
	hud.text = "Atlas War v%s · Paso del Vado\nFPS %d · simulación %s %.2f ms/tick · tick %d · %d unidades\nUn dedo: mover cámara · Dos dedos: zoom" % [
		VERSION, Engine.get_frames_per_second(), "C++" if sim.native else "GDScript", _tick_us / 1000.0, sim.tick(), sim.capacity()]


## Maniobras automáticas de demostración cada 20 s (hasta que lleguen los controles).
func _demo_orders() -> void:
	if sim.tick() % 200 != 10:
		return
	var targets := [[[48, 84], [80, 44]], [[60, 70], [68, 58]], [[34, 44], [94, 84]], [[30, 98], [98, 30]]]
	var t: Array = targets[_demo_step % targets.size()]
	_demo_step += 1
	var owners := sim.owner()
	var alive := sim.alive()
	var utypes := sim.utype()
	for p in 2:
		var ids := PackedInt32Array()
		for id in sim.capacity():
			if alive[id] == 1 and owners[id] == p and _units[utypes[id]]["rol"] != "recolector":
				ids.append(id)
		sim.queue_command(Commands.move(p, ids, t[p][0] * 1024 + 512, t[p][1] * 1024 + 512))
