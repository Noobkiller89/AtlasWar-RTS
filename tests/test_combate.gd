extends "res://tests/test_case.gd"
## Combate en la simulación C++ (AWSim).

const Fixture = preload("res://tests/sim_fixture.gd")
const Fixed = preload("res://sim/fixed.gd")
const Commands = preload("res://sim/commands.gd")

const VALOR := {"comida": 1.0, "madera": 1.0, "piedra": 1.0, "oro": 1.3, "hierro": 1.5}


func _unit(id: String) -> Dictionary:
	for u in Fixture.units():
		if u["id"] == id:
			return u
	return {}


func _cost(id: String) -> float:
	var total := 0.0
	var c: Dictionary = _unit(id)["coste"]
	for k in c:
		total += VALOR.get(k, 1.0) * c[k]
	return total


func _sim(seed_value := 3) -> Object:
	var n: Object = ClassDB.instantiate("AWSim")
	n.setup(Fixture.map_def(), Fixture.units(), Fixture.rules(), seed_value)
	return n


## Dos grupos del mismo valor (budget) enfrentados en campo abierto. Devuelve [vivos_a, vivos_b].
func _battle(type_a: String, type_b: String, budget := 900.0) -> Array:
	var n := _sim()
	var na := maxi(1, roundi(budget / _cost(type_a)))
	var nb := maxi(1, roundi(budget / _cost(type_b)))
	var ids_a := PackedInt32Array()
	var ids_b := PackedInt32Array()
	for i in na:
		ids_a.append(n.spawn_unit(0, type_a, 20 + i % 10, 46 + i / 10, 3072))
	for i in nb:
		ids_b.append(n.spawn_unit(1, type_b, 20 + i % 10, 38 - i / 10, 1024))
	n.queue_command(Commands.attack(0, ids_a, ids_b[0]))
	n.queue_command(Commands.attack(1, ids_b, ids_a[0]))
	for t in 3000:
		n.step()
		var alive: PackedByteArray = n.get_alive()
		var owners: PackedInt32Array = n.get_owner()
		var ca := 0
		var cb := 0
		for id in alive.size():
			if alive[id] == 1:
				if owners[id] == 0:
					ca += 1
				else:
					cb += 1
		if ca == 0 or cb == 0:
			return [ca, cb]
	return [-1, -1]


func test_determinismo_con_combate() -> void:
	var setup := Fixture.army_setup(60)
	var a := _sim(11)
	var b := _sim(11)
	for s: Array in setup:
		a.spawn_unit(s[0], s[1], s[2], s[3], s[4])
		b.spawn_unit(s[0], s[1], s[2], s[3], s[4])
	# Ambos ejércitos al centro: chocan y combaten.
	for p in 2:
		var ids := PackedInt32Array()
		var owners: PackedInt32Array = a.get_owner()
		for id in owners.size():
			if owners[id] == p:
				ids.append(id)
		var cmd := Commands.move(p, ids, Fixed.cell_center(24 + p * 6), Fixed.cell_center(38 - p * 6))
		a.queue_command(cmd.duplicate(true))
		b.queue_command(cmd)
	var deaths := 0
	for t in 1500:
		a.step()
		b.step()
		for e in a.get_events():
			if e["type"] == 1:
				deaths += 1
		if a.state_hash() != b.state_hash():
			check(false, "desincronización con combate en el tick %d" % a.get_tick())
			return
	check(deaths > 10, "hubo combate (%d muertes)" % deaths)


func test_triangulo_asta_vence_a_caballeria() -> void:
	var r := _battle("imp_lancero", "est_jinete")
	check(r[0] > 0 and r[1] == 0, "Lancero de la Muralla contra Jinete de Estepa: %s" % str(r))


func test_triangulo_caballeria_vence_a_arqueros() -> void:
	var r := _battle("est_jinete", "imp_arquero")
	check(r[0] > 0 and r[1] == 0, "Jinete de Estepa contra Arquero de Torre: %s" % str(r))


func test_triangulo_arqueros_vencen_a_asta() -> void:
	var r := _battle("imp_arquero", "est_guerrero")
	check(r[0] > 0 and r[1] == 0, "Arquero de Torre contra Guerrero de Clan: %s" % str(r))


func test_ballesta_vence_a_pesados() -> void:
	var r := _battle("imp_ballestero", "est_jinete_hierro")
	check(r[0] > 0 and r[1] == 0, "Ballestero Imperial contra Jinete de Hierro: %s" % str(r))


func test_flanco_trasero_hace_mas_danio() -> void:
	# La víctima (un buey, que no combate ni se gira) mira al este (0).
	# Un golpe desde el oeste le llega por la espalda.
	var hits := []
	for from_x in [22, 18]:
		var n := _sim()
		var def: int = n.spawn_unit(1, "imp_buey", 20, 40, 0)
		var atk: int = n.spawn_unit(0, "imp_legionario", from_x, 40, 0)
		n.queue_command(Commands.attack(0, PackedInt32Array([atk]), def))
		var dmg := 0
		for t in 80:
			n.step()
			for e in n.get_events():
				if e["type"] == 2 and dmg == 0:
					dmg = e["b"]
			if dmg > 0:
				break
		hits.append(dmg)
	# Frontal: 9×1,0−1 = 8. Trasero: 9×1,5−1 = 12,5 (≈1,56 veces).
	check(hits[0] > 0 and hits[1] > hits[0], "golpe trasero (%d) > frontal (%d)" % [hits[1], hits[0]])
	check(absf(float(hits[1]) / hits[0] - 1.5) < 0.2, "proporción trasero/frontal ≈ 1,5 (%.2f)" % (float(hits[1]) / maxf(hits[0], 1)))


func test_flecha_esquivable() -> void:
	# Un arquero dispara a un jinete que ya cabalga de lado a su máximo alcance: la flecha no le alcanza.
	var n := _sim()
	var archer: int = n.spawn_unit(0, "imp_arquero", 20, 40, 0)
	var rider: int = n.spawn_unit(1, "est_jinete", 26, 40, 2048)
	n.queue_command(Commands.move(1, PackedInt32Array([rider]), Fixed.cell_center(26), Fixed.cell_center(56)))
	n.queue_command(Commands.attack(0, PackedInt32Array([archer]), rider))
	var fired := false
	var hit := false
	for t in 40:
		n.step()
		for e in n.get_events():
			if e["type"] == 3 and not fired:
				fired = true
			if e["type"] == 2 and e["a"] == rider:
				hit = true
		if fired and n.get_shots().size() == 0:
			break
	check(fired, "el arquero disparó")
	check(not hit, "el jinete esquivó la flecha al moverse")


func test_flecha_alcanza_a_quien_carga_de_frente() -> void:
	# Un guerrero que corre directo hacia el arquero recibe la flecha por el camino.
	var n := _sim()
	var archer: int = n.spawn_unit(0, "imp_arquero", 20, 40, 0)
	var foe: int = n.spawn_unit(1, "est_guerrero", 26, 40, 2048)
	n.queue_command(Commands.attack(1, PackedInt32Array([foe]), archer))
	n.queue_command(Commands.attack(0, PackedInt32Array([archer]), foe))
	var hit := false
	for t in 40:
		n.step()
		for e in n.get_events():
			if e["type"] == 2 and e["a"] == foe:
				hit = true
	check(hit, "la flecha alcanza al que carga de frente")
