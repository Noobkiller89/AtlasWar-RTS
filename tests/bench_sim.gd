extends SceneTree
## Benchmark de la simulación: godot --headless --path . -s tests/bench_sim.gd -- [unidades_por_bando]

const Fixture = preload("res://tests/sim_fixture.gd")
const Fixed = preload("res://sim/fixed.gd")
const Commands = preload("res://sim/commands.gd")
const Pathing = preload("res://sim/pathing.gd")
const Movement = preload("res://sim/movement.gd")


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var per_side := int(args[0]) if args.size() > 0 else 100
	var sim = Fixture.make(Fixture.army_setup(per_side))
	var t0 := Time.get_ticks_usec()
	for i in 20:
		Pathing.flow_field(sim.grid, 40, 14)
	print("campo de flujo 64x64: %.2f ms" % ((Time.get_ticks_usec() - t0) / 20000.0))
	for p in 2:
		var ids := PackedInt32Array()
		for id in sim.world.capacity:
			if sim.world.owner[id] == p:
				ids.append(id)
		sim.queue_command(Commands.move(p, ids, Fixed.cell_center(32 if p == 0 else 20), Fixed.cell_center(20 if p == 0 else 44)))
	sim.step()
	var move_us := 0
	var sep_us := 0
	var hash_us := 0
	var n := 200
	for i in n:
		t0 = Time.get_ticks_usec()
		sim.step()
		move_us += Time.get_ticks_usec() - t0
		t0 = Time.get_ticks_usec()
		Movement._separate(sim)
		sep_us += Time.get_ticks_usec() - t0
		t0 = Time.get_ticks_usec()
		sim.state_hash()
		hash_us += Time.get_ticks_usec() - t0
	print("%d unidades: tick completo %.2f ms (de ello separación ~%.2f ms), hash %.2f ms" % [
		per_side * 2, move_us / 1000.0 / n, sep_us / 1000.0 / n, hash_us / 1000.0 / n])
	quit()
