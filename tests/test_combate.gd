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
	# Frontal: 9×1,0 − (1 defensa + 1 de la Línea de frente) = 7. Trasero: 9×1,5 − 1 = 12,5.
	check_eq(hits[0], 7000, "golpe frontal (milésimas)")
	check_eq(hits[1], 12500, "golpe trasero (milésimas)")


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



# ---------- Semana 5: carga, formaciones, moral y habilidades ----------

func _first_hit(n: Object, victim: int, max_ticks := 120) -> int:
	for t in max_ticks:
		n.step()
		for e in n.get_events():
			if e["type"] == 2 and e["a"] == victim:
				return e["b"]
	return 0


func test_carga_tras_cinco_casillas_hace_mas_danio() -> void:
	var dmg := []
	for start_x in [30, 22]:  # 10 casillas de carrera frente a 2
		var n := _sim()
		var victim: int = n.spawn_unit(1, "imp_buey", 20, 40, 0)
		var rider: int = n.spawn_unit(0, "imp_catafracto", start_x, 40, 2048)
		n.queue_command(Commands.attack(0, PackedInt32Array([rider]), victim))
		var total := 0
		for t in 150:
			n.step()
			for e in n.get_events():
				if e["type"] == 2 and e["a"] == victim:
					total += e["b"]
			if total > 0:
				break
		dmg.append(total)
	# Golpe normal del Catafracto al buey: 11×1,0 − (1 + 1 de la Línea de frente) = 9. Con carga: +8.
	check_eq(dmg[1], 9000, "golpe sin carrera")
	check_eq(dmg[0], 17000, "golpe con carga (+8)")


func _morale_after_charge(victim_formation: int, rider_formation: int) -> Array:
	var n := _sim()
	var line := PackedInt32Array()
	for i in 5:
		line.append(n.spawn_unit(1, "est_guerrero", 20, 38 + i, 0))
	# Colocar la línea enemiga en su formación (orden de mover en el sitio).
	n.queue_command(Commands.move(1, line, Fixed.cell_center(20), Fixed.cell_center(40), 0, victim_formation))
	var riders := PackedInt32Array([n.spawn_unit(0, "imp_catafracto", 34, 40, 2048)])
	for t in 40:
		n.step()
	n.queue_command(Commands.move(0, riders, Fixed.cell_center(34), Fixed.cell_center(40), 2048, rider_formation))
	n.step()
	n.queue_command(Commands.attack(0, riders, line[2]))
	var charged := false
	for t in 200:
		n.step()
		for e in n.get_events():
			if e["type"] == 6:
				charged = true
		if charged:
			break
	var morale: PackedInt32Array = n.get_morale()
	var hp: PackedInt32Array = n.get_hp()
	return [charged, morale[line[2]], hp[riders[0]]]


func test_cuna_rompe_la_linea_y_cuadrado_para_la_carga() -> void:
	const Formation = preload("res://sim/formation.gd")
	var vs_line := _morale_after_charge(Formation.LINEA, Formation.CUNA)
	var vs_square := _morale_after_charge(Formation.CUADRADO, Formation.CUNA)
	check(vs_line[0] and vs_square[0], "hubo carga en ambos casos")
	# Cuña contra línea: -15 de la carga y -20 de la ruptura.
	check(vs_line[1] <= 65000, "la línea rota pierde ≥35 de moral (%d)" % vs_line[1])
	# El cuadrado no pierde moral por la carga y el jinete recibe daño de vuelta (8×2 = 16).
	check(vs_square[1] >= 99000, "el cuadrado aguanta la moral (%d)" % vs_square[1])
	check(vs_square[2] < vs_line[2], "el jinete sale peor parado contra el cuadrado (%d < %d)" % [vs_square[2], vs_line[2]])


func test_moral_baja_provoca_huida_hacia_casa() -> void:
	# Un grupo de lanceros (mismo grupo: cada muerte resta 10 de moral) arrollado por caballería pesada.
	var n := _sim()
	n.set_player(0, 10, 56, 1.0)
	var mine := PackedInt32Array()
	for i in 16:
		mine.append(n.spawn_unit(0, "est_guerrero", 30 + i % 4, 40 + i / 4, 0))
	n.queue_command(Commands.move(0, mine, Fixed.cell_center(31), Fixed.cell_center(41), 0))
	for t in 30:
		n.step()
	var foes := PackedInt32Array()
	for i in 14:
		foes.append(n.spawn_unit(1, "imp_catafracto", 40 + i % 4, 38 + i / 4, 2048))
	n.queue_command(Commands.attack(1, foes, mine[0]))
	var fled := -1
	var d0 := 0.0
	for t in 900:
		n.step()
		for e in n.get_events():
			if e["type"] == 7 and fled < 0:
				fled = e["a"]
				d0 = Vector2(e["x"] / 1024.0 - 10.5, e["y"] / 1024.0 - 56.5).length()
		if fled >= 0:
			break
	check(fled >= 0, "alguna unidad huyó")
	if fled < 0:
		return
	var states: PackedInt32Array = n.get_state()
	check_eq(states[fled], 3, "estado de huida")
	# No obedece órdenes mientras huye.
	n.queue_command(Commands.move(0, PackedInt32Array([fled]), Fixed.cell_center(40), Fixed.cell_center(40)))
	for t in 20:
		n.step()
	var alive: PackedByteArray = n.get_alive()
	if alive[fled] == 1:
		states = n.get_state()
		check_eq(states[fled], 3, "sigue huyendo pese a la orden")
		var px: PackedInt32Array = n.get_px()
		var py: PackedInt32Array = n.get_py()
		var d1 := Vector2(px[fled] / 1024.0 - 10.5, py[fled] / 1024.0 - 56.5).length()
		check(d1 < d0, "la unidad que huye se acerca a casa (%.1f → %.1f)" % [d0, d1])


func test_disciplina_reduce_perdida_de_moral() -> void:
	var losses := []
	for loss in [1.0, 0.75]:
		var n := _sim()
		n.set_player(1, 60, 10, loss)
		var victim: int = n.spawn_unit(1, "imp_buey", 20, 40, 0)
		var atk: int = n.spawn_unit(0, "imp_legionario", 18, 40, 0)
		n.queue_command(Commands.attack(0, PackedInt32Array([atk]), victim))
		_first_hit(n, victim)
		var m: PackedInt32Array = n.get_morale()
		losses.append(100000 - m[victim])
	# Golpe por la espalda: -4 de moral (Disciplina: -3).
	check_eq(losses[0], 4000, "pérdida sin Disciplina")
	check_eq(losses[1], 3000, "pérdida con Disciplina (x0,75)")


func test_testudo_reduce_danio_de_flechas() -> void:
	var dmg := []
	for use in [false, true]:
		var n := _sim()
		var leg: int = n.spawn_unit(1, "imp_legionario", 20, 40, 0)
		var arc: int = n.spawn_unit(0, "est_arquero_clan", 25, 40, 2048)
		if use:
			n.queue_command(Commands.ability(1, PackedInt32Array([leg]), Commands.AB_TESTUDO))
		n.step()
		n.queue_command(Commands.attack(0, PackedInt32Array([arc]), leg))
		dmg.append(_first_hit(n, leg))
	# Flecha contra pesada: 6×0,7 − (3+1 de frente) = 1 (mínimo). Contra el Legionario de lado/espalda es más.
	check(dmg[0] > 0 and dmg[1] > 0, "hubo impactos (%s)" % str(dmg))
	check(dmg[1] <= dmg[0], "con Testudo el daño no es mayor (%d ≤ %d)" % [dmg[1], dmg[0]])
	var n2 := _sim()
	var leg2: int = n2.spawn_unit(1, "imp_legionario", 20, 40, 0)
	n2.queue_command(Commands.ability(1, PackedInt32Array([leg2]), Commands.AB_TESTUDO))
	n2.step()
	var until: PackedInt32Array = n2.get_ability_until()
	check_eq(until[leg2], 80, "Testudo activo 8 s (80 ticks)")


func test_disparo_de_parto_dispara_en_marcha() -> void:
	var n := _sim()
	var ha: int = n.spawn_unit(0, "est_arquero_caballo", 20, 40, 0)
	n.spawn_unit(1, "imp_lancero", 24, 44, 0)
	n.queue_command(Commands.move(0, PackedInt32Array([ha]), Fixed.cell_center(20), Fixed.cell_center(60)))
	var shots_while_moving := 0
	for t in 60:
		n.step()
		var st: PackedInt32Array = n.get_state()
		for e in n.get_events():
			if e["type"] == 3 and st[ha] == 1:
				shots_while_moving += 1
	check(shots_while_moving > 0, "el Arquero a Caballo dispara mientras cabalga (%d)" % shots_while_moving)



func test_ataque_en_marcha_combate_y_sigue() -> void:
	var n := _sim()
	var mine := PackedInt32Array()
	for i in 4:
		mine.append(n.spawn_unit(0, "imp_legionario", 10, 38 + i, 0))
	var foe: int = n.spawn_unit(1, "imp_buey", 18, 40, 0)
	n.queue_command(Commands.move(0, mine, Fixed.cell_center(30), Fixed.cell_center(40), 0, 0, true))
	var fought := false
	for t in 600:
		n.step()
		for e in n.get_events():
			if e["type"] == 1:
				fought = true
	var alive: PackedByteArray = n.get_alive()
	check(fought and alive[foe] == 0, "combatieron por el camino y mataron al enemigo")
	var px: PackedInt32Array = n.get_px()
	check(px[mine[0]] / 1024 >= 27, "retomaron la marcha hasta el destino (x=%d)" % (px[mine[0]] / 1024))
