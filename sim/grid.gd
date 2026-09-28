extends RefCounted
## Rejilla de terreno de la simulación: tipo de terreno y altura (0-2) por casilla.
## Se construye de forma determinista a partir de la definición JSON del mapa.

const Fixed = preload("res://sim/fixed.gd")

enum { LLANO, AGUA, BOSQUE, VADO, CAMINO, BARRO, PUENTE }
const TERRAIN_NAMES := ["llano", "agua", "bosque", "vado", "camino", "barro", "puente"]

## Coste de paso para rutas (10 = llano). 0 = intransitable.
const MOVE_COST := [10, 0, 14, 20, 8, 16, 8]

var w: int
var h: int
var terrain: PackedByteArray
var height: PackedByteArray
## Multiplicador de velocidad por terreno en punto fijo, para infantería y montada.
var speed_inf: PackedInt32Array
var speed_mnt: PackedInt32Array


func _init(width: int, height_cells: int) -> void:
	w = width
	h = height_cells
	terrain.resize(w * h)
	height.resize(w * h)
	height.fill(1)
	speed_inf = PackedInt32Array([1024, 0, 717, 512, 1280, 614, 1280])
	speed_mnt = PackedInt32Array([1024, 0, 512, 512, 1280, 553, 1280])


## Construye la rejilla. `rules` es data/reglas/combate.json (opcional).
static func from_def(def: Dictionary, rules: Dictionary = {}) -> RefCounted:
	var g = load("res://sim/grid.gd").new(int(def["ancho"]), int(def["alto"]))
	if rules.has("terreno"):
		g._load_speeds(rules["terreno"])
	for layer: Dictionary in def.get("capas", []):
		g._apply_layer(layer)
	return g


func _load_speeds(t: Dictionary) -> void:
	speed_inf[LLANO] = _fx(t["llano"]["velocidad"])
	speed_mnt[LLANO] = speed_inf[LLANO]
	speed_inf[BOSQUE] = _fx(t["bosque"]["velocidad_infanteria"])
	speed_mnt[BOSQUE] = _fx(t["bosque"]["velocidad_montada"])
	speed_inf[VADO] = _fx(t["vado"]["velocidad"])
	speed_mnt[VADO] = speed_inf[VADO]
	speed_inf[CAMINO] = _fx(t["camino"]["velocidad"])
	speed_mnt[CAMINO] = speed_inf[CAMINO]
	speed_inf[BARRO] = _fx(t["barro"]["velocidad"])
	speed_mnt[BARRO] = _fx(float(t["barro"]["velocidad"]) * float(t["barro"]["montada_extra"]))
	speed_inf[PUENTE] = speed_inf[CAMINO]
	speed_mnt[PUENTE] = speed_inf[CAMINO]


## Número JSON (casillas o factor) a punto fijo.
static func _fx(v: Variant) -> int:
	return roundi(float(v) * Fixed.ONE)


func idx(cx: int, cy: int) -> int:
	return cy * w + cx


func in_bounds(cx: int, cy: int) -> bool:
	return cx >= 0 and cy >= 0 and cx < w and cy < h


func walkable(cx: int, cy: int) -> bool:
	return in_bounds(cx, cy) and MOVE_COST[terrain[cy * w + cx]] > 0


func walkable_at(x: int, y: int) -> bool:
	return walkable(x >> Fixed.SHIFT, y >> Fixed.SHIFT)


func terrain_at(x: int, y: int) -> int:
	return terrain[idx(x >> Fixed.SHIFT, y >> Fixed.SHIFT)]


func _apply_layer(layer: Dictionary) -> void:
	var kind: String = layer["tipo"]
	var t := -1
	var level := -1
	match kind:
		"colina":
			level = int(layer.get("nivel", 2))
		"agua", "rio":
			t = AGUA
			level = 0
		"bosque":
			t = BOSQUE
		"vado":
			t = VADO
			level = 0
		"camino":
			t = CAMINO
		"barro":
			t = BARRO
		"puente":
			t = PUENTE
			level = 0
		"isla":
			t = LLANO
			level = 0
		_:
			push_error("capa de mapa desconocida: " + kind)
			return
	if layer.has("puntos"):
		var pts: Array = layer["puntos"]
		var half := _fx(layer.get("ancho", 1)) >> 1
		for i in pts.size() - 1:
			_paint_segment(_fx(pts[i][0]), _fx(pts[i][1]), _fx(pts[i + 1][0]), _fx(pts[i + 1][1]), half, t, level)
	else:
		var r := _fx(layer["radio"])
		_paint_segment(_fx(layer["centro"][0]), _fx(layer["centro"][1]), _fx(layer["centro"][0]), _fx(layer["centro"][1]), r, t, level)


## Pinta las casillas cuyo centro está a distancia <= r del segmento AB.
func _paint_segment(ax: int, ay: int, bx: int, by: int, r: int, t: int, level: int) -> void:
	var min_cx := maxi(0, (mini(ax, bx) - r) >> Fixed.SHIFT)
	var max_cx := mini(w - 1, (maxi(ax, bx) + r) >> Fixed.SHIFT)
	var min_cy := maxi(0, (mini(ay, by) - r) >> Fixed.SHIFT)
	var max_cy := mini(h - 1, (maxi(ay, by) + r) >> Fixed.SHIFT)
	var dx := bx - ax
	var dy := by - ay
	var len2 := dx * dx + dy * dy
	var r2 := r * r
	for cy in range(min_cy, max_cy + 1):
		for cx in range(min_cx, max_cx + 1):
			var px := Fixed.cell_center(cx)
			var py := Fixed.cell_center(cy)
			var qx := ax
			var qy := ay
			if len2 > 0:
				var tt := clampi((px - ax) * dx + (py - ay) * dy, 0, len2)
				qx = ax + dx * tt / len2
				qy = ay + dy * tt / len2
			var ex := px - qx
			var ey := py - qy
			if ex * ex + ey * ey <= r2:
				var i := idx(cx, cy)
				if t >= 0:
					terrain[i] = t
				if level >= 0:
					height[i] = level


## Casilla transitable más cercana a (cx, cy), buscando en anillos. Vector2i(-1,-1) si no hay.
func nearest_walkable(cx: int, cy: int) -> Vector2i:
	if walkable(cx, cy):
		return Vector2i(cx, cy)
	for r in range(1, maxi(w, h)):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) == r and walkable(cx + dx, cy + dy):
					return Vector2i(cx + dx, cy + dy)
	return Vector2i(-1, -1)
