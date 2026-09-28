extends "res://tests/test_case.gd"
## Paridad entre la simulación C++ (AWSim) y la referencia GDScript (sim/sim.gd).

const Fixture = preload("res://tests/sim_fixture.gd")
const Fixed = preload("res://sim/fixed.gd")
const Commands = preload("res://sim/commands.gd")
const Rng = preload("res://sim/rng.gd")
const Grid = preload("res://sim/grid.gd")
const Pathing = preload("res://sim/pathing.gd")


func _native(map_def: Dictionary, setup: Array, seed_value: int) -> Object:
	var n: Object = ClassDB.instantiate("AWSim")
	n.setup(map_def, Fixture.units(), Fixture.rules(), seed_value)
	# La referencia GDScript está congelada en el movimiento: sin combate para comparar.
	n.set_combat_enabled(false)
	for s: Array in setup:
		n.spawn_unit(s[0], s[1], s[2], s[3], s[4])
	return n


func test_extension_cargada() -> void:
	check(ClassDB.class_exists("AWSim"), "la extensión nativa AWSim no está cargada (¿falta compilar con scons?)")


func test_rejilla_identica() -> void:
	if not ClassDB.class_exists("AWSim"):
		return
	for path in ["res://data/mapas/prueba_0_1.json", "res://data/mapas/paso_del_vado.json"]:
		var def: Dictionary = Fixture.load_json(path)
		var g = Grid.from_def(def, Fixture.rules())
		var n := _native(def, [], 1)
		check_eq(n.grid_terrain(), g.terrain, "terreno " + path)
		check_eq(n.grid_levels(), g.height, "alturas " + path)
		check_eq(n.flow_field(104 % g.w, 24), Pathing.flow_field(g, 104 % g.w, 24), "campo de flujo " + path)


func test_paridad_hash_por_tick() -> void:
	if not ClassDB.class_exists("AWSim"):
		return
	var setup := Fixture.army_setup(100)
	var ref = Fixture.make(setup, 7)
	var nat := _native(Fixture.map_def(), setup, 7)
	var r := Rng.new(99)
	for i in 1000:
		if ref.tick % 20 == 0:
			for player in 2:
				var ids := PackedInt32Array()
				for id in ref.world.capacity:
					if ref.world.alive[id] == 1 and ref.world.owner[id] == player and r.range_i(3) == 0:
						ids.append(id)
				if ids.size() > 0:
					var x: int = r.range_i(64 * Fixed.ONE)
					var y: int = r.range_i(64 * Fixed.ONE)
					var f: int = Commands.FACING_AUTO if r.range_i(2) == 0 else r.range_i(4096)
					var cmd := Commands.move(player, ids, x, y, f, r.range_i(5))
					nat.queue_command(cmd.duplicate(true))
					ref.queue_command(cmd)
		ref.step()
		nat.step()
		if ref.state_hash() != nat.state_hash():
			check(false, "C++ y GDScript divergen en el tick %d" % ref.tick)
			return
	check_eq(nat.get_tick(), 1000, "ticks")
	check_eq(nat.get_command_log().size(), ref.command_log.size(), "registro de comandos")
