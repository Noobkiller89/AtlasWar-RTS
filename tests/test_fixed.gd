extends "res://tests/test_case.gd"

const Fixed = preload("res://sim/fixed.gd")
const Rng = preload("res://sim/rng.gd")


func test_isqrt() -> void:
	for n in [0, 1, 2, 3, 4, 15, 16, 17, 1000000, 1048576, 123456789]:
		var r := Fixed.isqrt(n)
		check(r * r <= n and (r + 1) * (r + 1) > n, "isqrt(%d) = %d" % [n, r])


func test_seno_coseno_ejes() -> void:
	check_eq(Fixed.sin_a(0), 0, "sin 0")
	check_eq(Fixed.sin_a(1024), 1024, "sin 90")
	check_eq(Fixed.sin_a(2048), 0, "sin 180")
	check_eq(Fixed.sin_a(3072), -1024, "sin 270")
	check_eq(Fixed.cos_a(0), 1024, "cos 0")
	check_eq(Fixed.cos_a(2048), -1024, "cos 180")


func test_atan2_cuadrantes() -> void:
	check_eq(Fixed.atan2_a(0, 5), 0, "este")
	check_eq(Fixed.atan2_a(5, 5), 512, "sureste 45")
	check_eq(Fixed.atan2_a(5, 0), 1024, "sur 90")
	check_eq(Fixed.atan2_a(0, -5), 2048, "oeste")
	check_eq(Fixed.atan2_a(-5, 0), 3072, "norte")
	check_eq(Fixed.atan2_a(-5, 5), 3584, "noreste")


func test_atan2_inverso_de_seno_coseno() -> void:
	for a in range(0, 4096, 37):
		var back := Fixed.atan2_a(Fixed.sin_a(a) * 100, Fixed.cos_a(a) * 100)
		check(absi(Fixed.angle_delta(a, back)) <= 2, "ángulo %d -> %d" % [a, back])


func test_rng_reproducible() -> void:
	var a := Rng.new(42)
	var b := Rng.new(42)
	for i in 1000:
		check_eq(a.next_u32(), b.next_u32(), "paso %d" % i)
	# Valor fijo: si cambia, se rompe la compatibilidad de replays.
	var c := Rng.new(1)
	check_eq(c.next_u32(), 270369, "primer valor xorshift32(1)")
