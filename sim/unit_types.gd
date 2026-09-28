extends RefCounted
## Tipos de unidad convertidos a enteros para la simulación.
## El índice de cada tipo es su posición en data/medieval/unidades.json (orden estable).

const Fixed = preload("res://sim/fixed.gd")

var ids: PackedStringArray
var index_of := {}
var speed_tick: PackedInt32Array   # punto fijo por tick
var radius: PackedInt32Array       # punto fijo
var turn_tick: PackedInt32Array    # unidades de ángulo por tick
var mounted: PackedByteArray
var max_hp: PackedInt32Array  # en milésimas


func _init(units: Array, tick_hz: int) -> void:
	for u: Dictionary in units:
		var i := ids.size()
		ids.append(u["id"])
		index_of[u["id"]] = i
		speed_tick.append(roundi(float(u["velocidad"]) * Fixed.ONE / tick_hz))
		var cls: String = u["clase"]
		var r := 0.3
		if cls == "montada":
			r = 0.45
		elif cls == "asedio":
			r = 0.7
		radius.append(roundi(r * Fixed.ONE))
		turn_tick.append(256 if cls == "montada" or cls == "asedio" else 512)
		mounted.append(1 if cls == "montada" else 0)
		max_hp.append(int(u["vida"]) * 1000)
