extends RefCounted
## Generador pseudoaleatorio determinista (xorshift32). Sin multiplicaciones,
## así no depende de desbordamientos de enteros de 64 bits.

const MASK32 := 0xFFFFFFFF

var state: int


func _init(seed_value: int = 0x1234ABCD) -> void:
	state = seed_value & MASK32
	if state == 0:
		state = 0x1234ABCD


func next_u32() -> int:
	var x := state
	x ^= (x << 13) & MASK32
	x ^= x >> 17
	x ^= (x << 5) & MASK32
	state = x & MASK32
	return state


## Entero uniforme en [0, n).
func range_i(n: int) -> int:
	return next_u32() % n
