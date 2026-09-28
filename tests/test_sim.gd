extends "res://tests/test_case.gd"

const Fixture = preload("res://tests/sim_fixture.gd")
const Fixed = preload("res://sim/fixed.gd")
const Commands = preload("res://sim/commands.gd")
const Replay = preload("res://sim/replay.gd")
const Rng = preload("res://sim/rng.gd")


## Emite órdenes aleatorias (pero deterministas) a grupos de unidades.
func _random_orders(sim: RefCounted, orders_rng: RefCounted) -> void:
	if sim.tick % 20 != 0:
		return
	for player in 2:
		var ids := PackedInt32Array()
		for id in sim.world.capacity:
			if sim.world.alive[id] == 1 and sim.world.owner[id] == player and orders_rng.range_i(3) == 0:
				ids.append(id)
		if ids.size() > 0:
			var x: int = orders_rng.range_i(64 * Fixed.ONE)
			var y: int = orders_rng.range_i(64 * Fixed.ONE)
			var f: int = Commands.FACING_AUTO if orders_rng.range_i(2) == 0 else orders_rng.range_i(4096)
			sim.queue_command(Commands.move(player, ids, x, y, f, orders_rng.range_i(5)))


func test_mapa_se_construye() -> void:
	var sim = Fixture.make([])
	var g = sim.grid
	check_eq(g.terrain[g.idx(32, 32)], g.VADO, "vado central")
	check_eq(g.terrain[g.idx(20, 28)], g.AGUA, "río")
	check_eq(g.height[g.idx(18, 44)], 2, "colina")
	check_eq(g.terrain[g.idx(10, 12)], g.BOSQUE, "bosque")
	check(g.walkable(16, 50), "inicio transitable")


func test_grupo_cruza_el_rio_por_el_vado() -> void:
	var sim = Fixture.make(Fixture.army_setup(10))
	var mine := PackedInt32Array()
	for id in sim.world.capacity:
		if sim.world.owner[id] == 0:
			mine.append(id)
	sim.queue_command(Commands.move(0, mine, Fixed.cell_center(40), Fixed.cell_center(14), 0))
	for i in 600:
		sim.step()
	var arrived := 0
	for id in mine:
		check(sim.grid.walkable_at(sim.world.px[id], sim.world.py[id]), "unidad %d en casilla intransitable" % id)
		if sim.world.state[id] == sim.world.IDLE and (sim.world.py[id] >> Fixed.SHIFT) < 24:
			arrived += 1
	check_eq(arrived, mine.size(), "unidades llegadas al otro lado del río")


func test_determinismo_dos_simulaciones() -> void:
	var setup := Fixture.army_setup(100)
	var a = Fixture.make(setup)
	var b = Fixture.make(setup)
	var ra := Rng.new(99)
	var rb := Rng.new(99)
	for i in 1000:
		_random_orders(a, ra)
		_random_orders(b, rb)
		a.step()
		b.step()
		if a.state_hash() != b.state_hash():
			check(false, "desincronización en el tick %d" % a.tick)
			return
	check_eq(a.tick, 1000, "ticks")


func test_replay_reproduce_el_mismo_hash() -> void:
	var setup := Fixture.army_setup(40)
	var sim = Fixture.make(setup, 1234)
	var r := Rng.new(5)
	for i in 400:
		_random_orders(sim, r)
		sim.step()
	var bytes := Replay.to_bytes(1234, Fixture.map_def(), setup, sim)
	var replay := Replay.from_bytes(bytes)
	var again = Replay.play(replay, Fixture.units(), Fixture.rules())
	check_eq(again.tick, sim.tick, "tick final")
	check_eq(again.state_hash(), sim.state_hash(), "hash final")
	check_eq(replay["end_hash"], sim.state_hash(), "hash guardado")


func test_comandos_serializacion() -> void:
	var c := Commands.move(1, PackedInt32Array([3, 7, 900]), 12345, -6789, 2048, 4, true)
	c["tick"] = 42
	c["seq"] = 9
	var back: Dictionary = Commands.decode(Commands.encode([c]))[0]
	for k in c.keys():
		check_eq(back[k], c[k], "campo " + k)


func test_no_obedece_ordenes_de_otro_jugador() -> void:
	var sim = Fixture.make([[0, "imp_lancero", 10, 50, 0]])
	sim.queue_command(Commands.move(1, PackedInt32Array([0]), Fixed.cell_center(20), Fixed.cell_center(50)))
	sim.step()
	check_eq(sim.world.state[0], sim.world.IDLE, "estado")


func test_paso_del_vado_conectado_por_puente_y_vados() -> void:
	const Grid = preload("res://sim/grid.gd")
	const Pathing = preload("res://sim/pathing.gd")
	var def: Dictionary = Fixture.load_json("res://data/mapas/paso_del_vado.json")
	var g = Grid.from_def(def, Fixture.rules())
	check_eq(g.terrain[g.idx(64, 64)], Grid.LLANO, "isla central")
	check_eq(g.terrain[g.idx(60, 68)], Grid.PUENTE, "puente")
	check_eq(g.terrain[g.idx(34, 38)], Grid.VADO, "vado norte")
	var field := Pathing.flow_field(g, 104, 24)
	check(field[g.idx(24, 104)] < Pathing.INF, "J1 llega a J2 con puente")
	# Sin puente (derrumbado), se debe poder cruzar por los vados.
	var sin_puente: Dictionary = def.duplicate(true)
	sin_puente["capas"] = sin_puente["capas"].filter(func(c): return c["tipo"] != "puente")
	var g2 = Grid.from_def(sin_puente, Fixture.rules())
	var field2 := Pathing.flow_field(g2, 104, 24)
	check(field2[g2.idx(24, 104)] < Pathing.INF, "J1 llega a J2 por los vados")
	check(field2[g2.idx(24, 104)] > field[g.idx(24, 104)], "el rodeo por los vados es más largo")
	# Simetría rotacional: mismo coste desde J1 a J2 que al revés.
	var back := Pathing.flow_field(g, 24, 104)
	check_eq(back[g.idx(104, 24)], field[g.idx(24, 104)], "simetría de distancias")


func test_formaciones_reparto_de_filas() -> void:
	const Formation = preload("res://sim/formation.gd")
	check_eq(Formation.row_counts(12, Formation.CUNA), PackedInt32Array([1, 3, 5, 3]), "cuña 12")
	check_eq(Formation.row_counts(10, Formation.CUADRADO), PackedInt32Array([4, 4, 2]), "cuadrado 10")
	check_eq(Formation.row_counts(7, Formation.COLUMNA), PackedInt32Array([3, 3, 1]), "columna 7")
	check_eq(Formation.row_counts(20, Formation.LINEA), PackedInt32Array([10, 10]), "línea 20")
	for f in 5:
		var total := 0
		for c in Formation.row_counts(37, f):
			total += c
		check_eq(total, 37, "suma formación %d" % f)
