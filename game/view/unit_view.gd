extends Node3D
## Unidades dibujadas con un MultiMesh por (tipo, jugador). Interpola entre ticks de la simulación.

const RecipeBuilder = preload("res://game/art/recipe_builder.gd")
const SimAdapter = preload("res://game/sim_adapter.gd")
const ONE := 1024.0

var _terrain: Node3D
var _recipes: Dictionary
var _units: Array
var _faction_colors: Array[Color]
## clave tipo*16 + jugador -> MultiMeshInstance3D
var _batches := {}
var _prev_x := PackedInt32Array()
var _prev_y := PackedInt32Array()
var _prev_f := PackedInt32Array()
var _cur_x := PackedInt32Array()
var _cur_y := PackedInt32Array()
var _cur_f := PackedInt32Array()
## Posición en mundo (interpolada) de cada unidad en el último fotograma. Para selección y anillos.
var positions := PackedVector3Array()


func setup(terrain: Node3D, recipes: Dictionary, units: Array, faction_colors: Array[Color]) -> void:
	_terrain = terrain
	_recipes = recipes
	_units = units
	_faction_colors = faction_colors


## Llamar justo después de cada tick de simulación.
func on_tick(sim: SimAdapter) -> void:
	_prev_x = _cur_x
	_prev_y = _cur_y
	_prev_f = _cur_f
	_cur_x = sim.px()
	_cur_y = sim.py()
	_cur_f = sim.facing()
	if _prev_x.size() != _cur_x.size():
		_prev_x = _cur_x
		_prev_y = _cur_y
		_prev_f = _cur_f


## Dibuja con interpolación alpha (0..1) entre el tick anterior y el actual.
func render(sim: SimAdapter, alpha: float) -> void:
	var alive := sim.alive()
	var owner := sim.owner()
	var utype := sim.utype()
	var per_batch := {}
	positions.resize(_cur_x.size())
	for id in _cur_x.size():
		if alive[id] == 0:
			continue
		var key := utype[id] * 16 + owner[id]
		if not per_batch.has(key):
			per_batch[key] = []
		var x := lerpf(_prev_x[id], _cur_x[id], alpha) / ONE
		var z := lerpf(_prev_y[id], _cur_y[id], alpha) / ONE
		var a := lerp_angle(_prev_f[id] * TAU / 4096.0, _cur_f[id] * TAU / 4096.0, alpha)
		var y: float = maxf(_terrain.surface_y(int(x), int(z)), 0.0)
		positions[id] = Vector3(x, y, z)
		per_batch[key].append(Transform3D(Basis(Vector3.UP, -(a + PI / 2.0)), Vector3(x, y, z)))
	for key in per_batch:
		var mmi := _batch(key)
		var list: Array = per_batch[key]
		mmi.multimesh.instance_count = list.size()
		for k in list.size():
			mmi.multimesh.set_instance_transform(k, list[k])
	for key in _batches:
		if not per_batch.has(key):
			_batches[key].multimesh.instance_count = 0


func _batch(key: int) -> MultiMeshInstance3D:
	if _batches.has(key):
		return _batches[key]
	var t := key / 16
	var player := key % 16
	var unit: Dictionary = _units[t]
	var recipe_id: String = _recipes["por_unidad"].get(unit["id"], _recipes["por_rol"].get(unit["rol"], "infante"))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = RecipeBuilder.build(_recipes["recetas"][recipe_id], _recipes["paleta"], _faction_colors[player % _faction_colors.size()])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	add_child(mmi)
	_batches[key] = mmi
	return mmi
