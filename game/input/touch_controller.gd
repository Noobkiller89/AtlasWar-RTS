extends Node
## Gestos táctiles → selección, cámara y comandos (docs/07_ui_tactil.md).
## Toque = seleccionar / mover · doble toque = todas las del tipo en pantalla ·
## arrastrar desde la selección = mover con orientación · arrastrar en vacío = cámara ·
## mantener en vacío sin selección = selección de área · pinza = zoom.

signal selection_changed(ids: PackedInt32Array)
signal order_issued(from: Vector3, to: Vector3)

const Commands = preload("res://sim/commands.gd")

const DRAG_PX := 14.0
const LONG_PRESS_S := 0.45
const DOUBLE_TAP_S := 0.3
const PICK_PX := 30.0

enum Mode { NONE, CANDIDATE, PAN, ORDER, AREA, PINCH }

var session: Node
var player := 0
var selection := PackedInt32Array()
var formation := 0

var _mode := Mode.NONE
var _touches := {}
var _start := Vector2.ZERO
var _start_time := 0.0
var _start_unit := -1
var _last_tap_time := -10.0
var _last_tap_type := -1
var _pinch_dist := 0.0
var _pinch_size := 0.0
var _area_center := Vector3.ZERO

var overlay: Node2D
var _arrow: Line2D
var _area_ring: Line2D


func _ready() -> void:
	_arrow = Line2D.new()
	_arrow.width = 6.0
	_arrow.default_color = Color(1, 1, 1, 0.85)
	_arrow.visible = false
	overlay.add_child(_arrow)
	_area_ring = Line2D.new()
	_area_ring.width = 3.0
	_area_ring.default_color = Color(0.7, 1, 0.7, 0.9)
	_area_ring.closed = true
	_area_ring.visible = false
	overlay.add_child(_area_ring)


func _process(_delta: float) -> void:
	if _mode == Mode.CANDIDATE and _now() - _start_time > LONG_PRESS_S and _start_unit < 0 and selection.is_empty():
		_mode = Mode.AREA
		_area_center = _ground(_start)
		_area_ring.visible = true


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_on_touch(event)
	elif event is InputEventScreenDrag:
		_on_drag(event)


func _on_touch(e: InputEventScreenTouch) -> void:
	if e.pressed:
		_touches[e.index] = e.position
		if _touches.size() == 1:
			_mode = Mode.CANDIDATE
			_start = e.position
			_start_time = _now()
			_start_unit = session.pick_unit(e.position, PICK_PX, player)
		elif _touches.size() == 2:
			_cancel_gesture()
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
	if _touches.is_empty():
		_mode = Mode.NONE
		_arrow.visible = false
		_area_ring.visible = false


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
		Mode.ORDER:
			_arrow.points = PackedVector2Array([_start, e.position])
		Mode.AREA:
			var r := _area_center.distance_to(_ground(e.position))
			var pts := PackedVector2Array()
			for k in 24:
				var a := TAU * k / 24.0
				pts.append(session.cam.camera.unproject_position(_area_center + Vector3(cos(a) * r, 0, sin(a) * r)))
			_area_ring.points = pts
		Mode.PINCH:
			if _touches.size() == 2:
				var p: Array = _touches.values()
				var d := (p[0] as Vector2).distance_to(p[1])
				session.cam.set_zoom(_pinch_size * _pinch_dist / maxf(d, 1.0))


func _tap(pos: Vector2) -> void:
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
	if selection.is_empty():
		return
	# Toque en un enemigo con selección = atacarlo (concentrar fuego); en terreno = mover.
	var enemy: int = session.pick_unit(pos, PICK_PX, -1)
	if enemy >= 0 and session.sim.owner()[enemy] != player:
		_issue_attack(enemy)
		return
	_issue_move(_ground(pos), Commands.FACING_AUTO)


func _finish_order(pos: Vector2) -> void:
	var from := _ground(_start)
	var to := _ground(pos)
	var enemy: int = session.pick_unit(pos, PICK_PX, -1)
	if enemy >= 0 and session.sim.owner()[enemy] != player:
		_issue_attack(enemy)
		return
	var dir := Vector2(to.x - from.x, to.z - from.z)
	var facing := int(round(fposmod(atan2(dir.y, dir.x), TAU) / TAU * 4096.0)) & 4095
	_issue_move(to, facing)


func _finish_area(pos: Vector2) -> void:
	var r := _area_center.distance_to(_ground(pos))
	_set_selection(session.units_in_radius(player, _area_center, maxf(r, 1.0)))


func _issue_move(target: Vector3, facing: int) -> void:
	if selection.is_empty():
		return
	var cmd := Commands.move(player, selection, int(target.x * 1024.0), int(target.z * 1024.0), facing, formation)
	session.sim.queue_command(cmd)
	order_issued.emit(session.selection_center(selection), target)


func _issue_attack(enemy: int) -> void:
	if selection.is_empty():
		return
	session.sim.queue_command(Commands.attack(player, selection, enemy))
	order_issued.emit(session.selection_center(selection), session.unit_position(enemy))


func _set_selection(ids: PackedInt32Array) -> void:
	selection = ids
	selection_changed.emit(selection)


func _cancel_gesture() -> void:
	_arrow.visible = false
	_area_ring.visible = false


func _ground(screen: Vector2) -> Vector3:
	return session.cam.screen_to_ground(screen, session.terrain.surface_y)


func _now() -> float:
	return Time.get_ticks_msec() / 1000.0
