extends RefCounted
## Rutas deterministas: campo de flujo (Dijkstra entero desde el destino) y línea de visión.
## Un campo por orden de grupo: todas las unidades de la orden lo comparten.

const Fixed = preload("res://sim/fixed.gd")
const Grid = preload("res://sim/grid.gd")

const INF := 1 << 30
# Vecinos en orden fijo: (dx, dy, coste base). Los diagonales van después.
const NEIGHBORS := [[1, 0, 10], [0, 1, 10], [-1, 0, 10], [0, -1, 10],
		[1, 1, 14], [-1, 1, 14], [-1, -1, 14], [1, -1, 14]]


## Distancia de cada casilla hasta (tx, ty). INF si es inalcanzable.
static func flow_field(grid: RefCounted, tx: int, ty: int) -> PackedInt32Array:
	var w: int = grid.w
	var n: int = w * grid.h
	var dist := PackedInt32Array()
	dist.resize(n)
	dist.fill(INF)
	var heap := PackedInt64Array()
	var start: int = grid.idx(tx, ty)
	dist[start] = 0
	_heap_push(heap, start)
	var terrain: PackedByteArray = grid.terrain
	while heap.size() > 0:
		var key := _heap_pop(heap)
		var cur := key & 0xFFFF
		var d := key >> 16
		if d > dist[cur]:
			continue
		var cx := cur % w
		var cy := cur / w
		for nb: Array in NEIGHBORS:
			var nx: int = cx + nb[0]
			var ny: int = cy + nb[1]
			if not grid.walkable(nx, ny):
				continue
			if nb[2] == 14 and not (grid.walkable(cx + nb[0], cy) and grid.walkable(cx, cy + nb[1])):
				continue
			var ni := ny * w + nx
			var nd: int = d + nb[2] * Grid.MOVE_COST[terrain[ni]] / 10
			if nd < dist[ni]:
				dist[ni] = nd
				_heap_push(heap, (nd << 16) | ni)
	return dist


## ¿Se puede ir en línea recta de A a B sin pisar casillas intransitables?
static func line_of_sight(grid: RefCounted, ax: int, ay: int, bx: int, by: int) -> bool:
	var dx := bx - ax
	var dy := by - ay
	var steps := maxi(absi(dx), absi(dy)) / 256 + 1
	for i in range(steps + 1):
		if not grid.walkable_at(ax + dx * i / steps, ay + dy * i / steps):
			return false
	return true


## Siguiente punto de paso hacia el hueco (sx, sy) siguiendo el campo de flujo.
static func next_waypoint(grid: RefCounted, field: PackedInt32Array, x: int, y: int, sx: int, sy: int) -> Vector2i:
	if line_of_sight(grid, x, y, sx, sy):
		return Vector2i(sx, sy)
	var w: int = grid.w
	var c: int = grid.idx(x >> Fixed.SHIFT, y >> Fixed.SHIFT)
	var best := -1
	for step in 8:
		var cx := c % w
		var cy := c / w
		var nxt := -1
		var nxt_d: int = field[c]
		for nb: Array in NEIGHBORS:
			var nx: int = cx + nb[0]
			var ny: int = cy + nb[1]
			if not grid.walkable(nx, ny):
				continue
			if nb[2] == 14 and not (grid.walkable(cx + nb[0], cy) and grid.walkable(cx, cy + nb[1])):
				continue
			var ni := ny * w + nx
			if field[ni] < nxt_d:
				nxt_d = field[ni]
				nxt = ni
		if nxt < 0:
			break
		c = nxt
		var px := Fixed.cell_center(c % w)
		var py := Fixed.cell_center(c / w)
		if best >= 0 and not line_of_sight(grid, x, y, px, py):
			break
		best = c
	if best < 0:
		return Vector2i(sx, sy)
	return Vector2i(Fixed.cell_center(best % w), Fixed.cell_center(best / w))


static func _heap_push(heap: PackedInt64Array, v: int) -> void:
	heap.append(v)
	var i := heap.size() - 1
	while i > 0:
		var p := (i - 1) >> 1
		if heap[p] <= v:
			break
		heap[i] = heap[p]
		i = p
	heap[i] = v


static func _heap_pop(heap: PackedInt64Array) -> int:
	var top := heap[0]
	var last := heap[heap.size() - 1]
	heap.resize(heap.size() - 1)
	var n := heap.size()
	if n == 0:
		return top
	var i := 0
	while true:
		var l := 2 * i + 1
		if l >= n:
			break
		var r := l + 1
		var m := l if r >= n or heap[l] <= heap[r] else r
		if heap[m] >= last:
			break
		heap[i] = heap[m]
		i = m
	heap[i] = last
	return top
