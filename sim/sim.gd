extends RefCounted
## Simulación determinista de Atlas War. No depende de nodos ni del reloj:
## avanza solo con step(), a TICK_HZ ticks por segundo de juego.

const Fixed = preload("res://sim/fixed.gd")
const Rng = preload("res://sim/rng.gd")
const Grid = preload("res://sim/grid.gd")
const UnitTypes = preload("res://sim/unit_types.gd")
const World = preload("res://sim/world.gd")
const Commands = preload("res://sim/commands.gd")
const Formation = preload("res://sim/formation.gd")
const Pathing = preload("res://sim/pathing.gd")
const Movement = preload("res://sim/movement.gd")

const TICK_HZ := 10
const MASK32 := 0xFFFFFFFF

var tick := 0
var grid: RefCounted
var types: RefCounted
var world: RefCounted
var rng: RefCounted
## order_id -> campo de flujo (PackedInt32Array).
var orders := {}
var _next_order := 0
var _queue := {}
var _seq := 0
## Registro de todos los comandos aplicados (para replays).
var command_log: Array = []


func _init(map_def: Dictionary, units_data: Array, rules: Dictionary, seed_value: int) -> void:
	grid = Grid.from_def(map_def, rules)
	types = UnitTypes.new(units_data, TICK_HZ)
	world = World.new()
	rng = Rng.new(seed_value)


## Crea una unidad en la casilla (cx, cy). Solo para preparar la partida (tick 0).
func spawn_unit(player: int, type_id: String, cx: int, cy: int, facing: int = 0) -> int:
	if not types.index_of.has(type_id):
		return -1
	var t: int = types.index_of[type_id]
	# Fuera del mapa o sobre agua: a la casilla transitable más cercana.
	var c: Vector2i = grid.nearest_walkable(clampi(cx, 0, grid.w - 1), clampi(cy, 0, grid.h - 1))
	if c.x < 0:
		return -1
	return world.spawn(player, t, Fixed.cell_center(c.x), Fixed.cell_center(c.y), facing, types.max_hp[t])


## Encola un comando para `at_tick` (>= tick actual). Devuelve el comando encolado.
func queue_command(cmd: Dictionary, at_tick: int = -1) -> Dictionary:
	cmd["tick"] = maxi(tick, at_tick)
	cmd["seq"] = _seq
	_seq += 1
	if not _queue.has(cmd["tick"]):
		_queue[cmd["tick"]] = []
	_queue[cmd["tick"]].append(cmd)
	return cmd


func step() -> void:
	if _queue.has(tick):
		var cmds: Array = _queue[tick]
		_queue.erase(tick)
		cmds.sort_custom(func(a, b): return a["player"] < b["player"] or (a["player"] == b["player"] and a["seq"] < b["seq"]))
		for c: Dictionary in cmds:
			_apply(c)
			command_log.append(c)
	Movement.update(self)
	if tick % 50 == 49:
		_collect_orders()
	tick += 1


func _apply(c: Dictionary) -> void:
	var ids := PackedInt32Array()
	for id in c["ids"]:
		if world.is_alive(id) and world.owner[id] == c["player"]:
			ids.append(id)
	if ids.is_empty():
		return
	match c["type"]:
		Commands.MOVE:
			_apply_move(ids, c["x"], c["y"], c["facing"], c.get("formation", 0))
		Commands.STOP:
			for id in ids:
				world.state[id] = World.IDLE


func _apply_move(ids: PackedInt32Array, x: int, y: int, facing: int, formation: int = 0) -> void:
	var target: Vector2i = grid.nearest_walkable(clampi(x >> Fixed.SHIFT, 0, grid.w - 1), clampi(y >> Fixed.SHIFT, 0, grid.h - 1))
	if target.x < 0:
		return
	if not grid.walkable_at(x, y):
		x = Fixed.cell_center(target.x)
		y = Fixed.cell_center(target.y)
	if facing == Commands.FACING_AUTO:
		var sx := 0
		var sy := 0
		for id in ids:
			sx += world.px[id]
			sy += world.py[id]
		facing = Fixed.atan2_a(y - sy / ids.size(), x - sx / ids.size())
	var field := Pathing.flow_field(grid, target.x, target.y)
	var oid := _next_order
	_next_order += 1
	orders[oid] = field
	var slots := Formation.slots(self, ids, x, y, facing, formation)
	for i in ids.size():
		var id := ids[i]
		world.state[id] = World.MOVING
		world.order[id] = oid
		world.slot_x[id] = slots[i].x
		world.slot_y[id] = slots[i].y
		world.final_facing[id] = facing
		var wp := Pathing.next_waypoint(grid, field, world.px[id], world.py[id], slots[i].x, slots[i].y)
		world.wp_x[id] = wp.x
		world.wp_y[id] = wp.y


func _collect_orders() -> void:
	var used := {}
	for id in world.capacity:
		if world.alive[id] == 1 and world.state[id] == World.MOVING:
			used[world.order[id]] = true
	for oid in orders.keys():
		if not used.has(oid):
			orders.erase(oid)


## Hash FNV-1a del estado. Dos simulaciones sincronizadas deben dar el mismo valor en cada tick.
func state_hash() -> int:
	var h := 2166136261
	h = _mix(h, tick)
	h = _mix(h, rng.state)
	for id in world.capacity:
		if world.alive[id] == 0:
			continue
		h = _mix(h, id)
		h = _mix(h, world.px[id])
		h = _mix(h, world.py[id])
		h = _mix(h, world.facing[id])
		h = _mix(h, world.state[id])
		h = _mix(h, world.hp[id])
	return h


static func _mix(h: int, v: int) -> int:
	for shift in [0, 8, 16, 24]:
		h = ((h ^ ((v >> shift) & 0xFF)) * 16777619) & MASK32
	return h
