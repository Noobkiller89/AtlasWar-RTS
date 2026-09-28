extends RefCounted
## Aritmética de punto fijo para la simulación determinista.
## Distancias: 1 casilla = ONE (1024). Ángulos: 4096 unidades por vuelta, 0 = +X, crece hacia +Y.

const Trig = preload("res://sim/trig_tables.gd")

const SHIFT := 10
const ONE := 1 << SHIFT
const HALF := ONE >> 1
const ANGLE_FULL := 4096
const ANGLE_MASK := ANGLE_FULL - 1
const MASK32 := 0xFFFFFFFF


static func from_int(v: int) -> int:
	return v << SHIFT


static func to_cell(v: int) -> int:
	return v >> SHIFT


## Centro de la casilla c en punto fijo.
static func cell_center(c: int) -> int:
	return (c << SHIFT) + HALF


static func mul(a: int, b: int) -> int:
	return (a * b) >> SHIFT


static func div(a: int, b: int) -> int:
	return (a << SHIFT) / b


## Raíz cuadrada entera (floor) por Newton. Determinista.
static func isqrt(n: int) -> int:
	if n <= 0:
		return 0
	var x := n
	var y := (x + 1) >> 1
	while y < x:
		x = y
		y = (x + n / x) >> 1
	return x


static func length(dx: int, dy: int) -> int:
	return isqrt(dx * dx + dy * dy)


static func sin_a(angle: int) -> int:
	var a := angle & ANGLE_MASK
	if a <= 1024:
		return Trig.SIN_Q[a]
	if a <= 2048:
		return Trig.SIN_Q[2048 - a]
	if a <= 3072:
		return -Trig.SIN_Q[a - 2048]
	return -Trig.SIN_Q[4096 - a]


static func cos_a(angle: int) -> int:
	return sin_a(angle + 1024)


## atan2 entero: devuelve el ángulo (0..4095) del vector (dx, dy).
static func atan2_a(dy: int, dx: int) -> int:
	if dx == 0 and dy == 0:
		return 0
	var ax := absi(dx)
	var ay := absi(dy)
	var base: int
	if ax >= ay:
		base = Trig.ATAN_T[(ay << SHIFT) / ax]
	else:
		base = 1024 - Trig.ATAN_T[(ax << SHIFT) / ay]
	var angle: int
	if dx >= 0 and dy >= 0:
		angle = base
	elif dx < 0 and dy >= 0:
		angle = 2048 - base
	elif dx < 0:
		angle = 2048 + base
	else:
		angle = 4096 - base
	return angle & ANGLE_MASK


## Diferencia angular con signo más corta de a hacia b (-2048..2047).
static func angle_delta(a: int, b: int) -> int:
	return ((b - a + 2048) & ANGLE_MASK) - 2048
