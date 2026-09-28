extends RefCounted
## Entidades de la simulación en arrays compactos (estructura de arrays).
## Un ID es un índice estable; los IDs libres se reutilizan en orden LIFO determinista.

enum { IDLE, MOVING }

var capacity := 0
var alive: PackedByteArray
var owner: PackedInt32Array
var utype: PackedInt32Array
var px: PackedInt32Array
var py: PackedInt32Array
var facing: PackedInt32Array
var state: PackedInt32Array
var hp: PackedInt32Array
# Movimiento.
var order: PackedInt32Array
var slot_x: PackedInt32Array
var slot_y: PackedInt32Array
var wp_x: PackedInt32Array
var wp_y: PackedInt32Array
var final_facing: PackedInt32Array
var free_ids: PackedInt32Array


func spawn(p_owner: int, p_type: int, x: int, y: int, p_facing: int, p_hp: int) -> int:
	var id: int
	if free_ids.size() > 0:
		id = free_ids[free_ids.size() - 1]
		free_ids.resize(free_ids.size() - 1)
	else:
		id = capacity
		capacity += 1
		_grow()
	alive[id] = 1
	owner[id] = p_owner
	utype[id] = p_type
	px[id] = x
	py[id] = y
	facing[id] = p_facing
	state[id] = IDLE
	hp[id] = p_hp
	order[id] = -1
	slot_x[id] = x
	slot_y[id] = y
	wp_x[id] = x
	wp_y[id] = y
	final_facing[id] = p_facing
	return id


func despawn(id: int) -> void:
	alive[id] = 0
	state[id] = IDLE
	order[id] = -1
	free_ids.append(id)


func is_alive(id: int) -> bool:
	return id >= 0 and id < capacity and alive[id] == 1


func _grow() -> void:
	alive.resize(capacity)
	owner.resize(capacity)
	utype.resize(capacity)
	px.resize(capacity)
	py.resize(capacity)
	facing.resize(capacity)
	state.resize(capacity)
	hp.resize(capacity)
	order.resize(capacity)
	slot_x.resize(capacity)
	slot_y.resize(capacity)
	wp_x.resize(capacity)
	wp_y.resize(capacity)
	final_facing.resize(capacity)
