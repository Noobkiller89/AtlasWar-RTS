extends RefCounted
## Base de los tests. Cada método que empieza por "test_" es un test.

var failures: Array[String] = []


func check(cond: bool, msg: String) -> void:
	if not cond:
		failures.append(msg)


func check_eq(got: Variant, expected: Variant, msg: String = "") -> void:
	if got != expected:
		failures.append("%s: esperado %s, obtenido %s" % [msg, str(expected), str(got)])
