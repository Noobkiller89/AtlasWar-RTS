extends Node3D
## Sesión de juego: carga datos, crea la simulación (C++ si está disponible), dibuja el
## Paso del Vado y conecta los controles táctiles. Juegas con el Imperio (J1, dorado);
## la Estepa (J2, rojo) maniobra sola hasta que llegue la IA (semana 10).

const SimAdapter = preload("res://game/sim_adapter.gd")
const RecipeBuilder = preload("res://game/art/recipe_builder.gd")
const TerrainView = preload("res://game/view/terrain_view.gd")
const UnitView = preload("res://game/view/unit_view.gd")
const EffectsView = preload("res://game/view/effects_view.gd")
const CameraRig = preload("res://game/camera_rig.gd")
const TouchController = preload("res://game/input/touch_controller.gd")
const Hud = preload("res://ui/hud.gd")
const Formation = preload("res://sim/formation.gd")
const Commands = preload("res://sim/commands.gd")

const VERSION := "0.1.7"
const TICK_S := 0.1
const MAP := "res://data/mapas/paso_del_vado.json"

var sim: SimAdapter
var terrain: TerrainView
var units_view: UnitView
var effects: EffectsView
var _rules: Dictionary
var cam: CameraRig
var hud: CanvasLayer
var controller: Node
var rings: MultiMeshInstance3D
var _acc := 0.0
var _tick_us := 0
var _units: Array
var _map: Dictionary
var _demo_step := 0
var _battle := false


static func load_json(path: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(path))


func _ready() -> void:
	_map = load_json(MAP)
	_units = load_json("res://data/medieval/unidades.json")["unidades"]
	var rules: Dictionary = load_json("res://data/reglas/combate.json")
	_rules = rules
	var recipes: Dictionary = load_json("res://data/arte/recetas.json")
	var factions: Dictionary = load_json("res://data/medieval/facciones.json")["facciones"]
	var colors: Array[Color] = [Color(factions["imperio"]["color"]), Color(factions["estepa"]["color"])]

	sim = SimAdapter.new(_map, _units, rules, 12345)
	var faction_ids := ["imperio", "estepa"]
	for start: Dictionary in _map["inicio"]:
		var j: int = start["jugador"]
		var f: Dictionary = factions[faction_ids[j]]
		sim.set_player(j, int(start["cg"][0]), int(start["cg"][1]), float(f.get("moral_perdida_mult", 1.0)))
	_setup_world()
	terrain = TerrainView.new()
	add_child(terrain)
	terrain.build(sim.grid_size(), sim.grid_terrain(), sim.grid_levels(), recipes["recetas"]["arbol"], recipes["paleta"])
	_place_buildings(recipes, colors)
	units_view = UnitView.new()
	add_child(units_view)
	units_view.setup(terrain, recipes, _units, colors)
	units_view.on_tick(sim)
	effects = EffectsView.new()
	add_child(effects)
	effects.setup(terrain, _units, rules, colors)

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
	_add_controls()
	# En móvil, el 3D se dibuja al 80 % de la resolución (la interfaz sigue nítida).
	if OS.get_name() == "Android":
		get_viewport().scaling_3d_scale = 0.8


func _setup_world() -> void:
	if "escena=batalla" in OS.get_cmdline_user_args():
		_setup_battle()
		return
	# Imperio (J1, suroeste) y Estepa (J2, noreste): ejércitos de demostración.
	var imp := ["imp_lancero", "imp_lancero", "imp_legionario", "imp_arquero", "imp_ballestero", "imp_catafracto"]
	var est := ["est_guerrero", "est_arquero_clan", "est_jinete", "est_arquero_caballo", "est_jinete_hierro", "est_jinete_tormenta"]
	for i in 36:
		sim.spawn_unit(0, imp[i % imp.size()], 30 + i % 9, 96 + i / 9, 3584)
		sim.spawn_unit(1, est[i % est.size()], 90 + i % 9, 24 + i / 9, 1536)
	for i in 4:
		sim.spawn_unit(0, "imp_buey", 20 + i, 110, 0)
		sim.spawn_unit(1, "est_jinete_recolector", 106 + i, 18, 0)


## Escena de prueba: dos ejércitos frente a frente en campo abierto junto a la Colina del Cuervo.
func _setup_battle() -> void:
	_battle = true
	var imp := ["imp_lancero", "imp_lancero", "imp_legionario", "imp_arquero", "imp_arquero", "imp_ballestero"]
	var est := ["est_guerrero", "est_jinete", "est_jinete", "est_arquero_clan", "est_jinete_hierro", "est_arquero_caballo"]
	for i in 30:
		sim.spawn_unit(0, imp[i % imp.size()], 36 + i % 10, 100 + i / 10, 3072)
		sim.spawn_unit(1, est[i % est.size()], 36 + i % 10, 90 - i / 10, 1024)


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
	hud = Hud.new()
	add_child(hud)
	hud.formation_cycled.connect(_cycle_formation)
	hud.overlay.draw.connect(func(): effects.draw_health(hud.overlay, cam.camera, sim, units_view.positions))


func _add_controls() -> void:
	controller = TouchController.new()
	controller.session = self
	controller.overlay = hud.overlay
	add_child(controller)
	controller.selection_changed.connect(_on_selection)
	controller.order_issued.connect(func(a, b, atk): hud.add_order_line(a, b, atk))
	controller.radial_requested.connect(_open_radial)
	hud.radial.chosen.connect(_on_radial)
	hud.select_army.connect(func(): controller.set_selection(army(0)))
	hud.area_mode_toggled.connect(func(on): controller.area_mode = on)
	hud.engage_toggled.connect(func(on): controller.engage = on)
	hud.minimap.setup(sim.grid_size(), sim.grid_terrain(), sim.grid_levels())
	hud.minimap.jump_to.connect(func(c: Vector2): cam.look_at_cell(c.x, c.y))
	# Anillos de selección: un disco plano por unidad seleccionada.
	var disc := CylinderMesh.new()
	disc.top_radius = 0.42
	disc.bottom_radius = 0.42
	disc.height = 0.03
	disc.radial_segments = 12
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(0.55, 1.0, 0.55, 0.55)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	disc.material = mat
	rings = MultiMeshInstance3D.new()
	rings.multimesh = MultiMesh.new()
	rings.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	rings.multimesh.mesh = disc
	add_child(rings)


# ---------- Consultas para el controlador ----------

## Unidad más cercana a una posición de pantalla (dentro de max_px).
## owner_filter -1 = cualquiera; exclude_owner = descartar las de ese jugador (p. ej. para buscar enemigos).
func pick_unit(screen: Vector2, max_px: float, owner_filter: int, exclude_owner := -1) -> int:
	return _pick(screen, max_px, owner_filter, exclude_owner)[0]


## Distancia en píxeles a la unidad más cercana que cumple el filtro (INF si no hay).
func pick_distance(screen: Vector2, max_px: float, owner_filter: int, exclude_owner := -1) -> float:
	return _pick(screen, max_px, owner_filter, exclude_owner)[1]


func _pick(screen: Vector2, max_px: float, owner_filter: int, exclude_owner: int) -> Array:
	var alive := sim.alive()
	var owners := sim.owner()
	var best := -1
	var best_d := max_px
	var pos: PackedVector3Array = units_view.positions
	for id in pos.size():
		if alive[id] == 0 or (owner_filter >= 0 and owners[id] != owner_filter) or owners[id] == exclude_owner:
			continue
		var d := cam.camera.unproject_position(pos[id] + Vector3(0, 0.4, 0)).distance_to(screen)
		if d < best_d:
			best_d = d
			best = id
	return [best, best_d if best >= 0 else INF]


func units_in_screen_rect(player: int, rect: Rect2) -> PackedInt32Array:
	var out := PackedInt32Array()
	var alive := sim.alive()
	var owners := sim.owner()
	var types := sim.utype()
	var pos: PackedVector3Array = units_view.positions
	for id in pos.size():
		if alive[id] == 1 and owners[id] == player and _units[types[id]]["rol"] != "recolector" \
				and rect.has_point(cam.camera.unproject_position(pos[id] + Vector3(0, 0.4, 0))):
			out.append(id)
	return out


func army(player: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	var alive := sim.alive()
	var owners := sim.owner()
	var types := sim.utype()
	for id in alive.size():
		if alive[id] == 1 and owners[id] == player and _units[types[id]]["rol"] != "recolector":
			out.append(id)
	return out


func units_on_screen(player: int, type_index: int) -> PackedInt32Array:
	var out := PackedInt32Array()
	var alive := sim.alive()
	var owners := sim.owner()
	var types := sim.utype()
	var rect := get_viewport().get_visible_rect()
	var pos: PackedVector3Array = units_view.positions
	for id in pos.size():
		if alive[id] == 1 and owners[id] == player and types[id] == type_index and rect.has_point(cam.camera.unproject_position(pos[id])):
			out.append(id)
	return out


func units_in_radius(player: int, center: Vector3, r: float) -> PackedInt32Array:
	var out := PackedInt32Array()
	var alive := sim.alive()
	var owners := sim.owner()
	var pos: PackedVector3Array = units_view.positions
	for id in pos.size():
		if alive[id] == 1 and owners[id] == player and Vector2(pos[id].x - center.x, pos[id].z - center.z).length() <= r:
			out.append(id)
	return out


func unit_position(id: int) -> Vector3:
	return units_view.positions[id]


func selection_center(ids: PackedInt32Array) -> Vector3:
	var c := Vector3.ZERO
	for id in ids:
		c += units_view.positions[id]
	return c / maxf(ids.size(), 1)


# ---------- Selección y formación ----------

func _on_selection(ids: PackedInt32Array) -> void:
	# Ciclo de formaciones según la selección (docs/07): la cuña solo con montadas, el cuadrado solo con infantería.
	var options := _formation_options(ids)
	if not options.has(controller.formation):
		controller.formation = options[0]
		hud.set_formation(controller.formation)
	var counts := {}
	var types := sim.utype()
	for id in ids:
		var name: String = _units[types[id]]["nombre"]
		counts[name] = counts.get(name, 0) + 1
	var parts: Array = []
	for k in counts:
		parts.append("%s ×%d" % [k, counts[k]])
	hud.selection_label.text = "Seleccionadas %d: %s" % [ids.size(), ", ".join(parts)] if ids.size() > 0 else "Sin selección"


func _formation_options(ids: PackedInt32Array) -> Array:
	var mounted := 0
	var types := sim.utype()
	for id in ids:
		if _units[types[id]]["clase"] == "montada":
			mounted += 1
	if ids.size() > 0 and mounted == ids.size():
		return [Formation.LINEA, Formation.CUNA, Formation.COLUMNA, Formation.DISPERSA]
	if mounted == 0:
		return [Formation.LINEA, Formation.CUADRADO, Formation.COLUMNA, Formation.DISPERSA]
	return [Formation.LINEA, Formation.COLUMNA, Formation.DISPERSA]


const FORMATION_NAMES := {0: "▭ Línea", 1: "▯ Columna", 2: "◻ Cuadrado", 3: "⁘ Dispersa", 4: "▲ Cuña"}


func _open_radial(at: Vector2) -> void:
	var options: Array = []
	for f in _formation_options(controller.selection):
		options.append(["form:%d" % f, FORMATION_NAMES[f]])
	options.append(["stop", "■ Detener"])
	options.append(["retreat", "↩ Retirada"])
	options.append(["engage", "➜ Solo mover" if controller.engage else "⚔ Combatir"])
	var types := sim.utype()
	for id in controller.selection:
		if _units[types[id]].get("activa", "") == "testudo":
			options.append(["testudo", "🛡 Testudo"])
			break
	hud.radial.open(at, options)


func _on_radial(action: String) -> void:
	var sel: PackedInt32Array = controller.selection
	if sel.is_empty():
		return
	if action.begins_with("form:"):
		controller.formation = int(action.substr(5))
		hud.set_formation(controller.formation)
		var c := selection_center(sel)
		sim.queue_command(Commands.move(0, sel, int(c.x * 1024.0), int(c.z * 1024.0), Commands.FACING_AUTO, controller.formation, controller.engage))
	elif action == "stop":
		sim.queue_command(Commands.stop(0, sel))
	elif action == "retreat":
		var home: Array = _map["inicio"][0]["cg"]
		sim.queue_command(Commands.move(0, sel, int(home[0]) * 1024 + 512, int(home[1]) * 1024 + 512 - 4096, Commands.FACING_AUTO, 1, false))
		hud.add_order_line(selection_center(sel), Vector3(home[0], 0.6, home[1] - 4))
	elif action == "engage":
		hud.engage_button.button_pressed = not controller.engage
	elif action == "testudo":
		sim.queue_command(Commands.ability(0, sel, Commands.AB_TESTUDO))


func _cycle_formation() -> void:
	var options := _formation_options(controller.selection)
	var i := options.find(controller.formation)
	controller.formation = options[(i + 1) % options.size()]
	hud.set_formation(controller.formation)
	# Aplicar al instante: reordenar la selección en su sitio con la nueva formación.
	if controller.selection.size() > 0:
		var c := selection_center(controller.selection)
		sim.queue_command(Commands.move(0, controller.selection, int(c.x * 1024.0), int(c.z * 1024.0), Commands.FACING_AUTO, controller.formation))


func _process(delta: float) -> void:
	if not hud.is_paused():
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
		effects.on_tick(sim)
	var alpha := clampf(_acc / TICK_S, 0.0, 1.0)
	units_view.render(sim, alpha)
	effects.render(alpha, delta)
	_update_rings()
	hud.update_orders(cam.camera, delta)
	if Engine.get_process_frames() % 3 == 0:
		_update_minimap()
	hud.info.text = "Atlas War v%s · FPS %d · %s %.2f ms · tick %d" % [
		VERSION, Engine.get_frames_per_second(), "C++" if sim.native else "GDScript", _tick_us / 1000.0, sim.tick()]


func _update_minimap() -> void:
	var alive := sim.alive()
	var owners := sim.owner()
	var pos: PackedVector3Array = units_view.positions
	var dots := PackedVector2Array()
	var dot_owner := PackedInt32Array()
	for id in pos.size():
		if alive[id] == 1:
			dots.append(Vector2(pos[id].x, pos[id].z))
			dot_owner.append(owners[id])
	var vp := get_viewport().get_visible_rect().size
	var view := PackedVector2Array()
	for corner in [Vector2.ZERO, Vector2(vp.x, 0), vp, Vector2(0, vp.y)]:
		var g := cam.screen_to_ground(corner, terrain.surface_y)
		view.append(Vector2(g.x, g.z))
	hud.minimap.refresh(dots, dot_owner, view)


func _update_rings() -> void:
	var alive := sim.alive()
	var sel := PackedInt32Array()
	for id in controller.selection:
		if id < alive.size() and alive[id] == 1:
			sel.append(id)
	rings.multimesh.instance_count = sel.size()
	for k in sel.size():
		rings.multimesh.set_instance_transform(k, Transform3D(Basis(), units_view.positions[sel[k]] + Vector3(0, 0.03, 0)))


## Maniobras automáticas de la Estepa cada 20 s (hasta que llegue la IA).
func _demo_orders() -> void:
	if _battle or sim.tick() % 200 != 10:
		return
	var targets := [[[48, 84], [80, 44]], [[60, 70], [68, 58]], [[34, 44], [94, 84]], [[30, 98], [98, 30]]]
	var t: Array = targets[_demo_step % targets.size()]
	_demo_step += 1
	var owners: PackedInt32Array = sim.owner()
	var alive: PackedByteArray = sim.alive()
	var utypes: PackedInt32Array = sim.utype()
	# Solo la Estepa (J2) maniobra sola; el Imperio (J1) lo controlas tú.
	var ids := PackedInt32Array()
	for id in sim.capacity():
		if alive[id] == 1 and owners[id] == 1 and _units[utypes[id]]["rol"] != "recolector":
			ids.append(id)
	sim.queue_command(Commands.move(1, ids, t[1][0] * 1024 + 512, t[1][1] * 1024 + 512))
