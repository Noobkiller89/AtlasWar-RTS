extends SceneTree
## Benchmark de la simulación C++: godot --headless --path . -s tests/bench_nativo.gd -- [unidades_por_bando]

const Fixture = preload("res://tests/sim_fixture.gd")
const Fixed = preload("res://sim/fixed.gd")
const Commands = preload("res://sim/commands.gd")


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var per_side := int(args[0]) if args.size() > 0 else 100
	for map_path in ["res://data/mapas/prueba_0_1.json", "res://data/mapas/paso_del_vado.json"]:
		var def: Dictionary = Fixture.load_json(map_path)
		var n: Object = ClassDB.instantiate("AWSim")
		n.setup(def, Fixture.units(), Fixture.rules(), 7)
		var t0 := Time.get_ticks_usec()
		for i in 50:
			n.flow_field(def["ancho"] - 24, 24)
		var ff_ms := (Time.get_ticks_usec() - t0) / 50000.0
		for s: Array in Fixture.army_setup(per_side):
			n.spawn_unit(s[0], s[1], s[2], s[3], s[4])
		for p in 2:
			var ids := PackedInt32Array()
			var owners: PackedInt32Array = n.get_owner()
			for id in n.get_capacity():
				if owners[id] == p:
					ids.append(id)
			n.queue_command(Commands.move(p, ids, Fixed.cell_center(40 if p == 0 else 20), Fixed.cell_center(20 if p == 0 else 44)))
		n.step()
		t0 = Time.get_ticks_usec()
		var ticks := 300
		for i in ticks:
			n.step()
		var tick_ms := (Time.get_ticks_usec() - t0) / 1000.0 / ticks
		print("%s · %d unidades: tick %.3f ms · campo de flujo %.3f ms" % [def["id"], per_side * 2, tick_ms, ff_ms])
	quit()
