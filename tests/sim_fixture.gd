extends RefCounted
## Utilidades compartidas por los tests de simulación.

const Sim = preload("res://sim/sim.gd")


static func load_json(path: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(path))


static func map_def() -> Dictionary:
	return load_json("res://data/mapas/prueba_0_1.json")


static func units() -> Array:
	return load_json("res://data/medieval/unidades.json")["unidades"]


static func rules() -> Dictionary:
	return load_json("res://data/reglas/combate.json")


## Setup con `per_side` unidades por bando: [jugador, tipo, cx, cy, orientación].
static func army_setup(per_side: int) -> Array:
	var setup: Array = []
	for i in per_side:
		setup.append([0, "imp_lancero" if i % 3 != 0 else "imp_catafracto", 8 + i % 12, 46 + i / 12, 3072])
		setup.append([1, "est_guerrero" if i % 3 != 0 else "est_jinete", 42 + i % 12, 10 + i / 12, 1024])
	return setup


static func make(setup: Array, seed_value: int = 7) -> RefCounted:
	var sim = Sim.new(map_def(), units(), rules(), seed_value)
	for s: Array in setup:
		sim.spawn_unit(s[0], s[1], s[2], s[3], s[4])
	return sim
