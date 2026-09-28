extends Node3D
## Efectos de combate: flechas en vuelo (interpoladas), cadáveres que se desvanecen,
## cráteres permanentes y barras de vida (dibujadas en la capa 2D del HUD).

const SimAdapter = preload("res://game/sim_adapter.gd")
const ONE := 1024.0
const CORPSE_S := 30.0
const MAX_CORPSES := 300

enum { EV_DEATH = 1, EV_HIT = 2, EV_SHOT = 3, EV_CRATER = 4 }

var _terrain: Node3D
var _units: Array
var _speed_by_type := PackedFloat32Array()  # velocidad del proyectil (casillas/tick) por tipo de unidad
var _max_hp := PackedInt32Array()
var _shots_mm: MultiMeshInstance3D
var _craters_mm: MultiMeshInstance3D
var _crater_list: Array[Transform3D] = []
var _corpses: Array = []  # [MeshInstance3D, t_restante]
var _corpse_mesh: CylinderMesh
var _shots := PackedInt32Array()
var _colors: Array[Color]


func setup(terrain: Node3D, units: Array, rules: Dictionary, colors: Array[Color]) -> void:
	_terrain = terrain
	_units = units
	_colors = colors
	for u: Dictionary in units:
		var proj: String = u.get("proyectil", "")
		var spd := 0.0
		if proj != "" and rules["proyectiles"].has(proj):
			spd = float(rules["proyectiles"][proj]["velocidad"]) / 10.0
		_speed_by_type.append(spd)
		_max_hp.append(int(u["vida"]) * 1000)
	# Flechas: un listón fino orientado a lo largo del vuelo.
	var arrow := BoxMesh.new()
	arrow.size = Vector3(0.05, 0.05, 0.55)
	var arrow_mat := StandardMaterial3D.new()
	arrow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	arrow_mat.albedo_color = Color("#3b2a1a")
	arrow.material = arrow_mat
	_shots_mm = _multimesh(arrow)
	# Cráteres: discos oscuros y aplastados. Permanentes.
	var crater := CylinderMesh.new()
	crater.top_radius = 0.55
	crater.bottom_radius = 0.7
	crater.height = 0.04
	crater.radial_segments = 8
	var crater_mat := StandardMaterial3D.new()
	crater_mat.albedo_color = Color("#3a3024")
	crater_mat.roughness = 1.0
	crater.material = crater_mat
	_craters_mm = _multimesh(crater)
	_corpse_mesh = CylinderMesh.new()
	_corpse_mesh.top_radius = 0.28
	_corpse_mesh.bottom_radius = 0.28
	_corpse_mesh.height = 0.05
	_corpse_mesh.radial_segments = 6


func _multimesh(mesh: Mesh) -> MultiMeshInstance3D:
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = MultiMesh.new()
	mmi.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	mmi.multimesh.mesh = mesh
	add_child(mmi)
	return mmi


## Llamar tras cada tick de simulación.
func on_tick(sim: SimAdapter) -> void:
	_shots = sim.shots()
	for e: Dictionary in sim.events():
		match int(e["type"]):
			EV_DEATH:
				_add_corpse(e["x"] / ONE, e["y"] / ONE, int(e["a"]))
			EV_CRATER:
				var x: float = e["x"] / ONE
				var z: float = e["y"] / ONE
				_crater_list.append(Transform3D(Basis(Vector3.UP, x * 1.7 + z), Vector3(x, _y(x, z) + 0.02, z)))
				_craters_mm.multimesh.instance_count = _crater_list.size()
				for k in _crater_list.size():
					_craters_mm.multimesh.set_instance_transform(k, _crater_list[k])


func render(alpha: float, delta: float) -> void:
	var n := _shots.size() / 5
	_shots_mm.multimesh.instance_count = n
	for k in n:
		var x := _shots[k * 5] / ONE
		var z := _shots[k * 5 + 1] / ONE
		var tx := _shots[k * 5 + 2] / ONE
		var tz := _shots[k * 5 + 3] / ONE
		var dir := Vector2(tx - x, tz - z)
		var dist := dir.length()
		var step := minf(_speed_by_type[_shots[k * 5 + 4]] * alpha, dist)
		var p := Vector2(x, z) + (dir / maxf(dist, 0.001)) * step
		# Parábola simple: más alto a mitad de vuelo.
		var h := 0.6 + minf(dist, 3.0) * 0.25
		var basis := Basis.looking_at(Vector3(dir.x, -0.1, dir.y).normalized() if dist > 0.01 else Vector3.FORWARD)
		_shots_mm.multimesh.set_instance_transform(k, Transform3D(basis, Vector3(p.x, _y(p.x, p.y) + h, p.y)))
	var keep: Array = []
	for c in _corpses:
		c[1] -= delta
		if c[1] <= 0.0:
			c[0].queue_free()
			continue
		if c[1] < 5.0:
			(c[0] as MeshInstance3D).transparency = 1.0 - c[1] / 5.0
		keep.append(c)
	_corpses = keep


func _add_corpse(x: float, z: float, owner: int) -> void:
	if _corpses.size() >= MAX_CORPSES:
		_corpses[0][0].queue_free()
		_corpses.pop_front()
	var mi := MeshInstance3D.new()
	mi.mesh = _corpse_mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = _colors[owner % _colors.size()].darkened(0.55)
	mi.material_override = mat
	mi.position = Vector3(x, _y(x, z) + 0.03, z)
	mi.scale = Vector3(1.4, 1.0, 0.7)
	mi.rotation.y = x * 3.1 + z
	add_child(mi)
	_corpses.append([mi, CORPSE_S])


## Barras de vida de las unidades heridas (capa 2D).
func draw_health(canvas: CanvasItem, cam: Camera3D, sim: SimAdapter, positions: PackedVector3Array) -> void:
	var alive := sim.alive()
	var hp := sim.hp()
	var types := sim.utype()
	var owners := sim.owner()
	var rect := canvas.get_viewport_rect()
	for id in positions.size():
		if id >= alive.size() or alive[id] == 0:
			continue
		var maxh := _max_hp[types[id]]
		if hp[id] >= maxh:
			continue
		var sp := cam.unproject_position(positions[id] + Vector3(0, 1.1, 0))
		if not rect.has_point(sp):
			continue
		var frac := clampf(float(hp[id]) / maxh, 0.0, 1.0)
		var w := 30.0
		canvas.draw_rect(Rect2(sp.x - w / 2 - 1, sp.y - 1, w + 2, 6), Color(0, 0, 0, 0.7))
		var col := Color.from_hsv(0.33 * frac, 0.85, 0.9) if owners[id] == 0 else Color(0.9, 0.25, 0.2).lerp(Color(1, 0.6, 0.2), frac)
		canvas.draw_rect(Rect2(sp.x - w / 2, sp.y, w * frac, 4), col)


func _y(x: float, z: float) -> float:
	return maxf(_terrain.surface_y(int(x), int(z)), 0.0)
