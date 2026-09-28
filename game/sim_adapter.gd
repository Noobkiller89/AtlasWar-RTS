extends RefCounted
## Interfaz única sobre la simulación: usa la extensión C++ (AWSim) si está cargada
## y, si no, la referencia GDScript (sim/sim.gd). El resto del juego solo habla con esto.

const Sim = preload("res://sim/sim.gd")

var native: bool
var _n: Object
var _g: RefCounted
var unit_ids: PackedStringArray


func _init(map_def: Dictionary, units: Array, rules: Dictionary, seed_value: int, force_gdscript := false) -> void:
	for u: Dictionary in units:
		unit_ids.append(u["id"])
	native = ClassDB.class_exists("AWSim") and not force_gdscript
	if native:
		_n = ClassDB.instantiate("AWSim")
		_n.setup(map_def, units, rules, seed_value)
	else:
		_g = Sim.new(map_def, units, rules, seed_value)


func spawn_unit(player: int, type_id: String, cx: int, cy: int, facing := 0) -> int:
	return _n.spawn_unit(player, type_id, cx, cy, facing) if native else _g.spawn_unit(player, type_id, cx, cy, facing)


func queue_command(cmd: Dictionary) -> void:
	if native:
		_n.queue_command(cmd)
	else:
		_g.queue_command(cmd)


func step() -> void:
	if native:
		_n.step()
	else:
		_g.step()


func tick() -> int:
	return _n.get_tick() if native else _g.tick


func state_hash() -> int:
	return _n.state_hash() if native else _g.state_hash()


func capacity() -> int:
	return _n.get_capacity() if native else _g.world.capacity


func alive() -> PackedByteArray:
	return _n.get_alive() if native else _g.world.alive


func owner() -> PackedInt32Array:
	return _n.get_owner() if native else _g.world.owner


func utype() -> PackedInt32Array:
	return _n.get_utype() if native else _g.world.utype


func px() -> PackedInt32Array:
	return _n.get_px() if native else _g.world.px


func py() -> PackedInt32Array:
	return _n.get_py() if native else _g.world.py


func facing() -> PackedInt32Array:
	return _n.get_facing() if native else _g.world.facing


func state() -> PackedInt32Array:
	return _n.get_state() if native else _g.world.state


func grid_size() -> Vector2i:
	return Vector2i(_n.grid_width(), _n.grid_height()) if native else Vector2i(_g.grid.w, _g.grid.h)


func grid_terrain() -> PackedByteArray:
	return _n.grid_terrain() if native else _g.grid.terrain


func grid_levels() -> PackedByteArray:
	return _n.grid_levels() if native else _g.grid.height


func hp() -> PackedInt32Array:
	return _n.get_hp() if native else _g.world.hp


func events() -> Array:
	return _n.get_events() if native else []


## Proyectiles en vuelo: [x, y, tx, ty, tipo_atacante] × n (punto fijo).
func shots() -> PackedInt32Array:
	return _n.get_shots() if native else PackedInt32Array()


## Casa del jugador (a donde huyen las unidades) y multiplicador de pérdida de moral (Disciplina).
func set_player(player: int, home_cx: int, home_cy: int, morale_loss: float) -> void:
	if native:
		_n.set_player(player, home_cx, home_cy, morale_loss)


func morale() -> PackedInt32Array:
	return _n.get_morale() if native else PackedInt32Array()
