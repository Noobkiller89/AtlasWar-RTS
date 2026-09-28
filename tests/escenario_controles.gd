extends SceneTree
## Escenario automático de controles táctiles (necesita render: xvfb-run).
##   xvfb-run godot --path . --rendering-driver opengl3 --resolution 1600x720 -s tests/escenario_controles.gd -- [captura.png]
## Simula toques reales y comprueba selección, órdenes y pausa. Sale con 1 si algo falla.

var session: Node
var fails: Array[String] = []
var _out := ""


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	_out = args[0] if args.size() > 0 else ""
	session = (load("res://game/main.tscn") as PackedScene).instantiate()
	root.add_child(session)
	_run.call_deferred()


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _touch(pos: Vector2, pressed: bool, index := 0) -> void:
	var e := InputEventScreenTouch.new()
	e.index = index
	e.position = pos
	e.pressed = pressed
	root.push_input(e)


func _drag(from: Vector2, to: Vector2, steps := 8) -> void:
	var prev := from
	for k in range(1, steps + 1):
		var p := from.lerp(to, float(k) / steps)
		var e := InputEventScreenDrag.new()
		e.index = 0
		e.position = p
		e.relative = p - prev
		prev = p
		root.push_input(e)
		await process_frame


func _screen_of(id: int) -> Vector2:
	return session.cam.camera.unproject_position(session.units_view.positions[id] + Vector3(0, 0.4, 0))


func _check(cond: bool, msg: String) -> void:
	print(("  ok    " if cond else "  FALLO ") + msg)
	if not cond:
		fails.append(msg)


func _first_own_visible() -> int:
	var rect := root.get_visible_rect()
	var owners: PackedInt32Array = session.sim.owner()
	var types: PackedInt32Array = session.sim.utype()
	for id in session.units_view.positions.size():
		if owners[id] == 0 and session._units[types[id]]["id"] == "imp_lancero" and rect.grow(-40).has_point(_screen_of(id)):
			return id
	return -1


func _run() -> void:
	await _frames(20)
	var c: Node = session.controller
	var id := _first_own_visible()
	_check(id >= 0, "hay un lancero propio visible")
	if id < 0:
		_finish()
		return
	var p := _screen_of(id)

	# 1. Toque = seleccionar una.
	_touch(p, true)
	_touch(p, false)
	await _frames(2)
	_check(c.selection.size() == 1 and c.selection[0] == id, "toque selecciona la unidad")

	# 2. Doble toque = todas las del tipo en pantalla (dos toques seguidos, < 0,3 s).
	_touch(p, true)
	_touch(p, false)
	_touch(p, true)
	_touch(p, false)
	await _frames(2)
	_check(c.selection.size() > 1, "doble toque selecciona varias (%d)" % c.selection.size())
	var sel_size: int = c.selection.size()

	# 3. Arrastrar desde la selección = orden de movimiento con orientación.
	p = _screen_of(id)
	var dest := p + Vector2(260, -120)
	_touch(p, true)
	await _drag(p, dest)
	_touch(dest, false)
	await _frames(15)
	var moving := 0
	var states: PackedInt32Array = session.sim.state()
	for u in c.selection:
		if states[u] == 1:
			moving += 1
	_check(moving == sel_size, "arrastrar desde la selección las pone en marcha (%d/%d)" % [moving, sel_size])

	# 4. Arrastrar en vacío = mover la cámara, sin órdenes.
	var cam_before: Vector3 = session.cam.position
	var empty := Vector2(root.get_visible_rect().size.x * 0.85, root.get_visible_rect().size.y * 0.8)
	_touch(empty, true)
	await _drag(empty, empty + Vector2(-200, -60))
	_touch(empty + Vector2(-200, -60), false)
	await _frames(2)
	_check(session.cam.position.distance_to(cam_before) > 1.0, "arrastrar en vacío mueve la cámara")

	# 5. Botón de formación cicla.
	var f0: int = c.formation
	session.hud.formation_button.pressed.emit()
	await _frames(2)
	_check(c.formation != f0, "el botón cambia la formación (%d → %d)" % [f0, c.formation])

	# 6. Pausa táctica: la simulación se detiene y admite órdenes.
	session.hud.pause_button.button_pressed = true
	await _frames(3)
	var t_paused: int = session.sim.tick()
	id = _first_own_visible()
	if id >= 0 and c.selection.has(id):
		p = _screen_of(id)
		_touch(p, true)
		await _drag(p, p + Vector2(-220, 140))
		_touch(p + Vector2(-220, 140), false)
	await _frames(30)
	_check(session.sim.tick() == t_paused, "en pausa la simulación no avanza")
	if _out != "":
		root.get_viewport().get_texture().get_image().save_png(_out)
		print("captura en pausa: ", _out)
	session.hud.pause_button.button_pressed = false
	await _frames(30)
	_check(session.sim.tick() > t_paused, "al reanudar la simulación avanza")
	_finish()


func _finish() -> void:
	print("%d fallos en el escenario de controles" % fails.size())
	quit(1 if fails.size() > 0 else 0)
