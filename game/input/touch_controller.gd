extends Node
## Gestos táctiles → selección, cámara y comandos (docs/07_ui_tactil.md).
## Toque = seleccionar / mover / atacar · doble toque = todas las del tipo en pantalla ·
## arrastrar desde la selección = mover con orientación · arrastrar en vacío = cámara ·
## modo Área (botón) o mantener en vacío = selección por rectángulo ·
## mantener sobre tus unidades = menú radial · pinza = zoom.

signal selection_changed(ids: PackedInt32Array)
signal order_issued(from: Vector3, to: Vector3, attack: bool)
signal radial_requested(at: Vector2)

const Commands = preload("res://sim/commands.gd")

const DRAG_PX := 14.0
const LONG_PRESS_S := 0.45
const DOUBLE_TAP_S := 0.3
const PICK_PX := 34.0

enum Mode { NONE, CANDIDATE, PAN, ORDER, AREA, PINCH, CONSUMED, RADIAL }

var session: Node
var player := 0
var selection := PackedInt32Array()
var formation := 0
## Si es verdadero, las órdenes de movimiento son "ataque en marcha" (combaten lo que encuentran).
var engage := true
## Modo Área activado por el botón: el siguiente arrastre dibuja un rectángulo de selección.
var area_mode := false

var _mode := Mode.NONE
var _touches := {}
var _start := Vector2.ZERO
var _start_time := 0.0
var _start_unit := -1
var _last_tap_time := -10.0
var _last_tap_type := -1
var _pinch_dist := 0.0
var _pinch_size := 0.0

var overlay: Node2D
var _arrow: Line2D


func _ready() -> void:
	_arrow = Line2D.new()
	_arrow.width = 6.0
	_arrow.default_color = Color(1, 1, 1, 0.85)
	_arrow.visible = false
	overlay.add_child(_arrow)


func _process(_delta: float) -> void:
	if _mode != Mode.CANDIDATE or _now() - _start_time < LONG_PRESS_S:
		return
	if _start_unit >= 0:
		# Mantener sobre una unidad propia: seleccionarla (si no lo estaba) y abrir el menú radial.
		if not selection.has(_start_unit):
			_set_selection(PackedInt32Array([_start_unit]))
		_mode = Mode.RADIAL
		radial_requested.emit(_start)
	else:
		# Mantener en vacío: selección por rectángulo (siempre, haya o no selección).
		_mode = Mode.AREA
		session.hud.area_rect = Rect2(_start, Vector2(1, 1))
		session.hud.show_hint("Arrastra para seleccionar")
		Input.vibrate_handheld(30)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_on_touch(event)
	elif event is InputEventScreenDrag:
		_on_drag(event)


func _on_touch(e: InputEventScreenTouch) -> void:
	if e.pressed:
		_touches[e.index] = e.position
		if _touches.size() == 1:
			_mode = Mode.AREA if area_mode else Mode.CANDIDATE
			_start = e.position
			_start_time = _now()
			_start_unit = session.pick_unit(e.position, PICK_PX, player)
		elif _touches.size() == 2:
			_arrow.visible = false
			session.hud.area_rect = Rect2()
			_mode = Mode.PINCH
			var p: Array = _touches.values()
			_pinch_dist = (p[0] as Vector2).distance_to(p[1])
			_pinch_size = session.cam.camera.size
		return
	_touches.erase(e.index)
	match _mode:
		Mode.CANDIDATE:
			_tap(e.position)
		Mode.ORDER:
			_finish_order(e.position)
		Mode.AREA:
			_finish_area(e.position)
		Mode.RADIAL:
			# Soltar sobre un sector lo elige; si no, la rueda queda abierta para elegir con un toque.
			session.hud.radial.release(e.position)
	if _touches.is_empty():
		_mode = Mode.NONE
		_arrow.visible = false
		session.hud.area_rect = Rect2()


func _on_drag(e: InputEventScreenDrag) -> void:
	_touches[e.index] = e.position
	match _mode:
		Mode.CANDIDATE:
			if e.position.distance_to(_start) > DRAG_PX:
				if _start_unit >= 0 and selection.has(_start_unit):
					_mode = Mode.ORDER
					_arrow.visible = true
				else:
					_mode = Mode.PAN
					session.cam.pan(e.position - _start)
		Mode.PAN:
			session.cam.pan(e.relative)
		Mode.RADIAL:
			session.hud.radial.hover(e.position)
		Mode.ORDER:
			_arrow.points = PackedVector2Array([_start, e.position])
			var enemy := _enemy_near(e.position)
			_arrow.default_color = Color(1, 0.3, 0.25, 0.9) if enemy >= 0 else Color(1, 1, 1, 0.85)
		Mode.AREA:
			session.hud.area_rect = Rect2(_start, Vector2.ZERO).expand(e.position)
		Mode.PINCH:
			if _touches.size() == 2:
				var p: Array = _touches.values()
				var d := (p[0] as Vector2).distance_to(p[1])
				session.cam.set_zoom(_pinch_size * _pinch_dist / maxf(d, 1.0))


func _tap(pos: Vector2) -> void:
	# Con selección: si el enemigo está más cerca del dedo que cualquier unidad propia, se ataca.
	if not selection.is_empty():
		var enemy := _enemy_near(pos)
		if enemy >= 0:
			var own_d: float = session.pick_distance(pos, PICK_PX, player)
			var enemy_d: float = session.pick_distance(pos, PICK_PX, -1, player)
			if enemy_d <= own_d:
				_issue_attack(enemy)
				return
	var own: int = session.pick_unit(pos, PICK_PX, player)
	if own >= 0:
		var t: int = session.sim.utype()[own]
		if _now() - _last_tap_time < DOUBLE_TAP_S and t == _last_tap_type:
			_set_selection(session.units_on_screen(player, t))
		else:
			_set_selection(PackedInt32Array([own]))
		_last_tap_time = _now()
		_last_tap_type = t
		return
	# Doble toque en terreno vacío: todas las tropas propias visibles en pantalla.
	if _now() - _last_tap_time < DOUBLE_TAP_S and _last_tap_type == -2:
		_last_tap_time = -10.0
		_set_selection(session.units_in_screen_rect(player, session.get_viewport().get_visible_rect()))
		return
	var was_empty := selection.is_empty()
	_last_tap_time = _now()
	_last_tap_type = -2
	if was_empty:
		return
	_issue_move(_ground(pos), Commands.FACING_AUTO)


func _finish_order(pos: Vector2) -> void:
	var enemy := _enemy_near(pos)
	if enemy >= 0:
		_issue_attack(enemy)
		return
	var from := _ground(_start)
	var to := _ground(pos)
	var dir := Vector2(to.x - from.x, to.z - from.z)
	var facing := int(round(fposmod(atan2(dir.y, dir.x), TAU) / TAU * 4096.0)) & 4095
	_issue_move(to, facing)


func _finish_area(pos: Vector2) -> void:
	var rect := Rect2(_start, Vector2.ZERO).expand(pos)
	if rect.size.length() < DRAG_PX:
		# Toque sin arrastre en modo Área: se comporta como un toque normal.
		_tap(pos)
	else:
		_set_selection(session.units_in_screen_rect(player, rect))
	session.hud.show_hint("")
	if area_mode:
		area_mode = false
		session.hud.area_button.button_pressed = false


func _enemy_near(pos: Vector2) -> int:
	return session.pick_unit(pos, PICK_PX, -1, player)


func _issue_move(target: Vector3, facing: int) -> void:
	if selection.is_empty():
		return
	var cmd := Commands.move(player, selection, int(target.x * 1024.0), int(target.z * 1024.0), facing, formation, engage)
	session.sim.queue_command(cmd)
	order_issued.emit(session.selection_center(selection), target, false)


func _issue_attack(enemy: int) -> void:
	if selection.is_empty():
		return
	session.sim.queue_command(Commands.attack(player, selection, enemy))
	order_issued.emit(session.selection_center(selection), session.unit_position(enemy), true)


func set_selection(ids: PackedInt32Array) -> void:
	_set_selection(ids)


func _set_selection(ids: PackedInt32Array) -> void:
	selection = ids
	selection_changed.emit(selection)


func _ground(screen: Vector2) -> Vector3:
	return session.cam.screen_to_ground(screen, session.terrain.surface_y)


func _now() -> float:
	return Time.get_ticks_msec() / 1000.0
