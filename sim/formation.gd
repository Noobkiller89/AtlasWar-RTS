extends RefCounted
## Huecos de formación para una orden de movimiento en grupo, orientados según `facing`.
## Las filas se reparten según la formación; dentro de cada fila, por posición lateral.

const Fixed = preload("res://sim/fixed.gd")

enum { LINEA, COLUMNA, CUADRADO, DISPERSA, CUNA }
const NAMES := ["linea", "columna", "cuadrado", "dispersa", "cuna"]


## Número de unidades por fila, de delante hacia atrás.
static func row_counts(n: int, formation: int) -> PackedInt32Array:
	var counts := PackedInt32Array()
	var cols := n
	match formation:
		COLUMNA:
			cols = mini(n, 3)
		CUADRADO:
			cols = maxi(1, Fixed.isqrt(n))
			if cols * cols < n:
				cols += 1
		CUNA:
			var rem := n
			var r := 0
			while rem > 0:
				var c := mini(2 * r + 1, rem)
				counts.append(c)
				rem -= c
				r += 1
			return counts
		_:
			var rows := maxi(1, Fixed.isqrt((n + 2) / 3))
			cols = (n + rows - 1) / rows
	var left := n
	while left > 0:
		var c := mini(cols, left)
		counts.append(c)
		left -= c
	return counts


## Devuelve un Array de Vector2i (punto fijo) con un hueco por unidad, en el mismo orden que `ids`.
static func slots(sim: RefCounted, ids: PackedInt32Array, tx: int, ty: int, facing: int, formation: int = LINEA) -> Array:
	var world = sim.world
	var n := ids.size()
	var spacing := 0
	for id in ids:
		spacing = maxi(spacing, sim.types.radius[world.utype[id]] * 2 + 256)
	if formation == DISPERSA:
		spacing *= 2
	var counts := row_counts(n, formation)
	var fx := Fixed.cos_a(facing)
	var fy := Fixed.sin_a(facing)
	var rx := -fy
	var ry := fx

	# Orden de asignación: filas por avance (más adelantadas delante), columnas por posición lateral.
	var order: Array = []
	for id in ids:
		var ox: int = world.px[id] - tx
		var oy: int = world.py[id] - ty
		order.append([-(ox * fx + oy * fy), ox * rx + oy * ry, id])
	order.sort_custom(func(a, b): return a[0] < b[0] or (a[0] == b[0] and (a[2] < b[2])))
	var assigned := {}
	var start := 0
	for row in counts.size():
		var count := counts[row]
		var chunk := order.slice(start, start + count)
		start += count
		chunk.sort_custom(func(a, b): return a[1] < b[1] or (a[1] == b[1] and a[2] < b[2]))
		for col in count:
			var lat := (col * 2 - (count - 1)) * spacing / 2
			var back := row * spacing
			var sx := tx + ((rx * lat) >> Fixed.SHIFT) - ((fx * back) >> Fixed.SHIFT)
			var sy := ty + ((ry * lat) >> Fixed.SHIFT) - ((fy * back) >> Fixed.SHIFT)
			if not sim.grid.walkable_at(sx, sy):
				var c: Vector2i = sim.grid.nearest_walkable(sx >> Fixed.SHIFT, sy >> Fixed.SHIFT)
				sx = Fixed.cell_center(c.x)
				sy = Fixed.cell_center(c.y)
			assigned[chunk[col][2]] = Vector2i(sx, sy)
	var out: Array = []
	for id in ids:
		out.append(assigned[id])
	return out
