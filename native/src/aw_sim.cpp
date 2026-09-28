#include "aw_sim.h"

#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/variant/utility_functions.hpp>

#include <cmath>

using namespace godot;

// Número JSON (casillas o factor) a punto fijo. Igual que Grid._fx en GDScript: roundi(float(v) * 1024).
static int64_t fx(const Variant &v) {
	return (int64_t)std::round((double)v * (double)aw::ONE);
}

void AWSim::_bind_methods() {
	ClassDB::bind_method(D_METHOD("setup", "map_def", "units", "rules", "seed_value"), &AWSim::setup);
	ClassDB::bind_method(D_METHOD("spawn_unit", "player", "type_id", "cx", "cy", "facing"), &AWSim::spawn_unit, DEFVAL(0));
	ClassDB::bind_method(D_METHOD("queue_command", "cmd", "at_tick"), &AWSim::queue_command, DEFVAL(-1));
	ClassDB::bind_method(D_METHOD("step"), &AWSim::step);
	ClassDB::bind_method(D_METHOD("state_hash"), &AWSim::state_hash);
	ClassDB::bind_method(D_METHOD("get_tick"), &AWSim::get_tick);
	ClassDB::bind_method(D_METHOD("get_command_log"), &AWSim::get_command_log);
	ClassDB::bind_method(D_METHOD("get_capacity"), &AWSim::get_capacity);
	ClassDB::bind_method(D_METHOD("get_alive"), &AWSim::get_alive);
	ClassDB::bind_method(D_METHOD("get_owner"), &AWSim::get_owner);
	ClassDB::bind_method(D_METHOD("get_utype"), &AWSim::get_utype);
	ClassDB::bind_method(D_METHOD("get_px"), &AWSim::get_px);
	ClassDB::bind_method(D_METHOD("get_py"), &AWSim::get_py);
	ClassDB::bind_method(D_METHOD("get_facing"), &AWSim::get_facing);
	ClassDB::bind_method(D_METHOD("get_state"), &AWSim::get_state);
	ClassDB::bind_method(D_METHOD("get_hp"), &AWSim::get_hp);
	ClassDB::bind_method(D_METHOD("grid_width"), &AWSim::grid_width);
	ClassDB::bind_method(D_METHOD("grid_height"), &AWSim::grid_height);
	ClassDB::bind_method(D_METHOD("grid_terrain"), &AWSim::grid_terrain);
	ClassDB::bind_method(D_METHOD("grid_levels"), &AWSim::grid_levels);
	ClassDB::bind_method(D_METHOD("flow_field", "tx", "ty"), &AWSim::flow_field);
}

void AWSim::setup(const Dictionary &map_def, const Array &units, const Dictionary &rules, int64_t seed_value) {
	core = aw::Core();
	command_log.clear();
	build_grid(map_def, rules);
	aw::UnitTypes &t = core.types;
	for (int64_t i = 0; i < units.size(); i++) {
		Dictionary u = units[i];
		std::string id = String(u["id"]).utf8().get_data();
		t.index_of[id] = (int)t.ids.size();
		t.ids.push_back(id);
		t.speed_tick.push_back((int64_t)std::round((double)u["velocidad"] * (double)aw::ONE / (double)aw::Core::TICK_HZ));
		String cls = u["clase"];
		double r = 0.3;
		if (cls == "montada") r = 0.45;
		else if (cls == "asedio") r = 0.7;
		t.radius.push_back((int64_t)std::round(r * (double)aw::ONE));
		t.turn_tick.push_back((cls == "montada" || cls == "asedio") ? 256 : 512);
		t.mounted.push_back(cls == "montada" ? 1 : 0);
		t.max_hp.push_back((int64_t)u["vida"]);
	}
	core.rng.seed(seed_value);
}

void AWSim::build_grid(const Dictionary &map_def, const Dictionary &rules) {
	aw::Grid &g = core.grid;
	g.init((int64_t)map_def["ancho"], (int64_t)map_def["alto"]);
	if (rules.has("terreno")) {
		Dictionary t = rules["terreno"];
		Dictionary llano = t["llano"], bosque = t["bosque"], vado = t["vado"], camino = t["camino"], barro = t["barro"];
		g.speed_inf[aw::LLANO] = fx(llano["velocidad"]);
		g.speed_mnt[aw::LLANO] = g.speed_inf[aw::LLANO];
		g.speed_inf[aw::BOSQUE] = fx(bosque["velocidad_infanteria"]);
		g.speed_mnt[aw::BOSQUE] = fx(bosque["velocidad_montada"]);
		g.speed_inf[aw::VADO] = fx(vado["velocidad"]);
		g.speed_mnt[aw::VADO] = g.speed_inf[aw::VADO];
		g.speed_inf[aw::CAMINO] = fx(camino["velocidad"]);
		g.speed_mnt[aw::CAMINO] = g.speed_inf[aw::CAMINO];
		g.speed_inf[aw::BARRO] = fx(barro["velocidad"]);
		g.speed_mnt[aw::BARRO] = fx((double)barro["velocidad"] * (double)barro["montada_extra"]);
		g.speed_inf[aw::PUENTE] = g.speed_inf[aw::CAMINO];
		g.speed_mnt[aw::PUENTE] = g.speed_inf[aw::CAMINO];
	}
	Array layers = map_def.get("capas", Array());
	for (int64_t i = 0; i < layers.size(); i++) {
		apply_layer(layers[i]);
	}
}

void AWSim::apply_layer(const Dictionary &layer) {
	String kind = layer["tipo"];
	int t = -1;
	int level = -1;
	if (kind == "colina") {
		level = (int)(int64_t)layer.get("nivel", 2);
	} else if (kind == "agua" || kind == "rio") {
		t = aw::AGUA;
		level = 0;
	} else if (kind == "bosque") {
		t = aw::BOSQUE;
	} else if (kind == "vado") {
		t = aw::VADO;
		level = 0;
	} else if (kind == "camino") {
		t = aw::CAMINO;
	} else if (kind == "barro") {
		t = aw::BARRO;
	} else if (kind == "puente") {
		t = aw::PUENTE;
		level = 1;
	} else if (kind == "isla") {
		t = aw::LLANO;
		level = 1;
	} else {
		UtilityFunctions::push_error("capa de mapa desconocida: ", kind);
		return;
	}
	if (layer.has("puntos")) {
		Array pts = layer["puntos"];
		int64_t half = fx(layer.get("ancho", 1)) >> 1;
		for (int64_t i = 0; i < pts.size() - 1; i++) {
			Array a = pts[i], b = pts[i + 1];
			core.grid.paint_segment(fx(a[0]), fx(a[1]), fx(b[0]), fx(b[1]), half, t, level);
		}
	} else {
		Array c = layer["centro"];
		int64_t r = fx(layer["radio"]);
		core.grid.paint_segment(fx(c[0]), fx(c[1]), fx(c[0]), fx(c[1]), r, t, level);
	}
}

int64_t AWSim::spawn_unit(int64_t player, const String &type_id, int64_t cx, int64_t cy, int64_t facing) {
	return core.spawn_unit(player, type_id.utf8().get_data(), cx, cy, facing);
}

Dictionary AWSim::queue_command(const Dictionary &cmd, int64_t at_tick) {
	aw::Command c;
	c.type = cmd["type"];
	c.player = cmd["player"];
	c.x = cmd["x"];
	c.y = cmd["y"];
	c.facing = cmd["facing"];
	c.formation = cmd.get("formation", 0);
	PackedInt32Array ids = cmd["ids"];
	for (int64_t i = 0; i < ids.size(); i++) {
		c.ids.push_back(ids[i]);
	}
	aw::Command q = core.queue_command(c, at_tick);
	// Igual que la versión GDScript: el diccionario recibido queda con tick y seq.
	Dictionary out = cmd;
	out["tick"] = q.tick;
	out["seq"] = q.seq;
	return out;
}

void AWSim::step() {
	std::vector<aw::Command> applied = core.step();
	for (const aw::Command &c : applied) {
		Dictionary d;
		d["type"] = c.type;
		d["player"] = c.player;
		d["x"] = c.x;
		d["y"] = c.y;
		d["facing"] = c.facing;
		d["formation"] = c.formation;
		d["tick"] = c.tick;
		d["seq"] = c.seq;
		PackedInt32Array ids;
		for (int32_t id : c.ids) {
			ids.push_back(id);
		}
		d["ids"] = ids;
		command_log.push_back(d);
	}
}

int64_t AWSim::state_hash() const {
	return core.state_hash();
}

template <typename T>
static PackedInt32Array to_packed(const std::vector<T> &v) {
	PackedInt32Array out;
	out.resize((int64_t)v.size());
	for (size_t i = 0; i < v.size(); i++) {
		out.set((int64_t)i, v[i]);
	}
	return out;
}

static PackedByteArray to_bytes(const std::vector<uint8_t> &v) {
	PackedByteArray out;
	out.resize((int64_t)v.size());
	if (!v.empty()) {
		memcpy(out.ptrw(), v.data(), v.size());
	}
	return out;
}

PackedByteArray AWSim::get_alive() const { return to_bytes(core.world.alive); }
PackedInt32Array AWSim::get_owner() const { return to_packed(core.world.owner); }
PackedInt32Array AWSim::get_utype() const { return to_packed(core.world.utype); }
PackedInt32Array AWSim::get_px() const { return to_packed(core.world.px); }
PackedInt32Array AWSim::get_py() const { return to_packed(core.world.py); }
PackedInt32Array AWSim::get_facing() const { return to_packed(core.world.facing); }
PackedInt32Array AWSim::get_state() const { return to_packed(core.world.state); }
PackedInt32Array AWSim::get_hp() const { return to_packed(core.world.hp); }
PackedByteArray AWSim::grid_terrain() const { return to_bytes(core.grid.terrain); }
PackedByteArray AWSim::grid_levels() const { return to_bytes(core.grid.height); }
PackedInt32Array AWSim::flow_field(int64_t tx, int64_t ty) const { return to_packed(core.flow_field(tx, ty)); }
