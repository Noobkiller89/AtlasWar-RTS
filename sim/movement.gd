extends RefCounted
## Sistema de movimiento: seguir puntos de paso del campo de flujo, girar y separarse.

const Fixed = preload("res://sim/fixed.gd")
const Pathing = preload("res://sim/pathing.gd")

const MAX_PUSH := 128


static func update(sim: RefCounted) -> void:
	var world = sim.world
	var grid = sim.grid
	var types = sim.types
	for id in world.capacity:
		if world.alive[id] == 0 or world.state[id] != world.MOVING:
			continue
		var t: int = world.utype[id]
		var x: int = world.px[id]
		var y: int = world.py[id]
		var terr: int = grid.terrain_at(x, y)
		var mult: int = grid.speed_mnt[terr] if types.mounted[t] == 1 else grid.speed_inf[terr]
		var step: int = maxi(1, (types.speed_tick[t] * mult) >> Fixed.SHIFT)
		var remaining := step
		# Los empujones pueden dejar el punto de paso sin línea directa: se revisa cada 10 ticks.
		if (sim.tick + id) % 10 == 0:
			_repath(sim, id, x, y)
		# Puede consumir varios puntos de paso en el mismo tick.
		for _i in 3:
			var dx: int = world.wp_x[id] - x
			var dy: int = world.wp_y[id] - y
			var dist := Fixed.length(dx, dy)
			if dist <= remaining:
				x = world.wp_x[id]
				y = world.wp_y[id]
				remaining -= dist
				if x == world.slot_x[id] and y == world.slot_y[id]:
					world.state[id] = world.IDLE
					world.facing[id] = world.final_facing[id]
					break
				var field: PackedInt32Array = sim.orders[world.order[id]]
				var wp := Pathing.next_waypoint(grid, field, x, y, world.slot_x[id], world.slot_y[id])
				world.wp_x[id] = wp.x
				world.wp_y[id] = wp.y
				continue
			var nx := x + dx * remaining / dist
			var ny := y + dy * remaining / dist
			if grid.walkable_at(nx, ny):
				x = nx
				y = ny
			elif grid.walkable_at(nx, y):
				x = nx
			elif grid.walkable_at(x, ny):
				y = ny
			else:
				_repath(sim, id, x, y)
			_turn(world, types, id, Fixed.atan2_a(dy, dx))
			break
		world.px[id] = x
		world.py[id] = y
	_separate(sim)


static func _repath(sim: RefCounted, id: int, x: int, y: int) -> void:
	var world = sim.world
	var field: PackedInt32Array = sim.orders[world.order[id]]
	var wp := Pathing.next_waypoint(sim.grid, field, x, y, world.slot_x[id], world.slot_y[id])
	world.wp_x[id] = wp.x
	world.wp_y[id] = wp.y


static func _turn(world: RefCounted, types: RefCounted, id: int, target: int) -> void:
	var d := Fixed.angle_delta(world.facing[id], target)
	var rate: int = types.turn_tick[world.utype[id]]
	world.facing[id] = (world.facing[id] + clampi(d, -rate, rate)) & Fixed.ANGLE_MASK


## Separación: empuja pares de unidades que se solapan. Rejilla espacial por casilla.
static func _separate(sim: RefCounted) -> void:
	var world = sim.world
	var grid = sim.grid
	var w: int = grid.w
	var head := PackedInt32Array()
	head.resize(w * grid.h)
	head.fill(-1)
	var nxt := PackedInt32Array()
	nxt.resize(world.capacity)
	for id in world.capacity:
		if world.alive[id] == 0:
			continue
		var c: int = (world.py[id] >> Fixed.SHIFT) * w + (world.px[id] >> Fixed.SHIFT)
		nxt[id] = head[c]
		head[c] = id
	for id in world.capacity:
		if world.alive[id] == 0:
			continue
		var cx: int = world.px[id] >> Fixed.SHIFT
		var cy: int = world.py[id] >> Fixed.SHIFT
		for oy in range(-1, 2):
			for ox in range(-1, 2):
				if not grid.in_bounds(cx + ox, cy + oy):
					continue
				var other := head[(cy + oy) * w + cx + ox]
				while other >= 0:
					if other > id:
						_push_pair(sim, id, other)
					other = nxt[other]


static func _push_pair(sim: RefCounted, a: int, b: int) -> void:
	var world = sim.world
	var types = sim.types
	var dx: int = world.px[b] - world.px[a]
	var dy: int = world.py[b] - world.py[a]
	var min_d: int = types.radius[world.utype[a]] + types.radius[world.utype[b]]
	if absi(dx) >= min_d or absi(dy) >= min_d:
		return
	var d := Fixed.length(dx, dy)
	if d >= min_d:
		return
	if d == 0:
		# Dirección determinista a partir de los IDs.
		var ang := ((a * 977 + b * 131) & Fixed.ANGLE_MASK)
		dx = Fixed.cos_a(ang)
		dy = Fixed.sin_a(ang)
		d = Fixed.ONE
	var push := mini((min_d - d) / 2 + 1, MAX_PUSH)
	var mx := dx * push / d
	var my := dy * push / d
	# Las unidades quietas ceden menos que las que se mueven.
	_try_move(sim, a, -mx, -my)
	_try_move(sim, b, mx, my)


static func _try_move(sim: RefCounted, id: int, mx: int, my: int) -> void:
	var world = sim.world
	var nx: int = world.px[id] + mx
	var ny: int = world.py[id] + my
	if sim.grid.walkable_at(nx, ny):
		world.px[id] = nx
		world.py[id] = ny
