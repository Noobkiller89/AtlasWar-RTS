extends RefCounted
## Replay = semilla + mapa + unidades iniciales + comandos. Reproducirlo da exactamente la misma partida.

const Commands = preload("res://sim/commands.gd")
const Sim = preload("res://sim/sim.gd")

const FORMAT_VERSION := 2


## `setup` es un Array de [jugador, tipo, cx, cy, orientación] para las unidades iniciales.
static func to_bytes(seed_value: int, map_def: Dictionary, setup: Array, sim: RefCounted) -> PackedByteArray:
	return var_to_bytes({
		"v": FORMAT_VERSION,
		"seed": seed_value,
		"map": JSON.stringify(map_def),
		"setup": setup,
		"end_tick": sim.tick,
		"end_hash": sim.state_hash(),
		"cmds": Commands.encode(sim.command_log),
	})


static func from_bytes(bytes: PackedByteArray) -> Dictionary:
	var d: Dictionary = bytes_to_var(bytes)
	d["map"] = JSON.parse_string(d["map"])
	d["cmds"] = Commands.decode(d["cmds"])
	return d


static func make_sim(replay: Dictionary, units_data: Array, rules: Dictionary) -> RefCounted:
	var sim = Sim.new(replay["map"], units_data, rules, replay["seed"])
	for s: Array in replay["setup"]:
		sim.spawn_unit(s[0], s[1], s[2], s[3], s[4])
	return sim


## Reproduce hasta el tick final grabado y devuelve la simulación.
static func play(replay: Dictionary, units_data: Array, rules: Dictionary) -> RefCounted:
	var sim = make_sim(replay, units_data, rules)
	var by_tick := {}
	for c: Dictionary in replay["cmds"]:
		if not by_tick.has(c["tick"]):
			by_tick[c["tick"]] = []
		by_tick[c["tick"]].append(c)
	while sim.tick < replay["end_tick"]:
		for c: Dictionary in by_tick.get(sim.tick, []):
			sim.queue_command(c.duplicate(), c["tick"])
		sim.step()
	return sim
