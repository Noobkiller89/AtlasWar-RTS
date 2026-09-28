extends RefCounted
## Comandos: la única forma de cambiar la simulación (jugador, IA, red y replay).
## Se serializan a bytes con un formato fijo para enviarlos por red o guardarlos.

const MOVE := 1
const STOP := 2
const ATTACK := 3
const ABILITY := 4
const AB_TESTUDO := 1
const FACING_AUTO := -1


static func move(player: int, ids: PackedInt32Array, x: int, y: int, facing: int = FACING_AUTO, formation: int = 0, attack_move := false) -> Dictionary:
	return {"type": MOVE, "player": player, "ids": ids, "x": x, "y": y, "facing": facing, "formation": formation, "target": -1, "attack_move": 1 if attack_move else 0, "tick": 0, "seq": 0}


static func stop(player: int, ids: PackedInt32Array) -> Dictionary:
	return {"type": STOP, "player": player, "ids": ids, "x": 0, "y": 0, "facing": 0, "formation": 0, "target": -1, "tick": 0, "seq": 0}


static func attack(player: int, ids: PackedInt32Array, target: int) -> Dictionary:
	return {"type": ATTACK, "player": player, "ids": ids, "x": 0, "y": 0, "facing": 0, "formation": 0, "target": target, "tick": 0, "seq": 0}


static func ability(player: int, ids: PackedInt32Array, ability_id: int) -> Dictionary:
	return {"type": ABILITY, "player": player, "ids": ids, "x": ability_id, "y": 0, "facing": 0, "formation": 0, "target": -1, "tick": 0, "seq": 0}


static func encode(cmds: Array) -> PackedByteArray:
	var b := StreamPeerBuffer.new()
	b.put_u32(cmds.size())
	for c: Dictionary in cmds:
		b.put_u32(c["tick"])
		b.put_u32(c["seq"])
		b.put_u8(c["type"])
		b.put_u8(c["player"])
		b.put_32(c["x"])
		b.put_32(c["y"])
		b.put_32(c["facing"])
		b.put_u8(c.get("formation", 0))
		b.put_32(c.get("target", -1))
		b.put_u8(c.get("attack_move", 0))
		var ids: PackedInt32Array = c["ids"]
		b.put_u16(ids.size())
		for id in ids:
			b.put_u32(id)
	return b.data_array


static func decode(bytes: PackedByteArray) -> Array:
	var b := StreamPeerBuffer.new()
	b.data_array = bytes
	var out: Array = []
	var n := b.get_u32()
	for i in n:
		var c := {}
		c["tick"] = b.get_u32()
		c["seq"] = b.get_u32()
		c["type"] = b.get_u8()
		c["player"] = b.get_u8()
		c["x"] = b.get_32()
		c["y"] = b.get_32()
		c["facing"] = b.get_32()
		c["formation"] = b.get_u8()
		c["target"] = b.get_32()
		c["attack_move"] = b.get_u8()
		var ids := PackedInt32Array()
		for j in b.get_u16():
			ids.append(b.get_u32())
		c["ids"] = ids
		out.append(c)
	return out
