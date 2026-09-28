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
	ClassDB::bind_method(D_METHOD("set_combat_enabled", "enabled"), &AWSim::set_combat_enabled);
	ClassDB::bind_method(D_METHOD("get_events"), &AWSim::get_events);
	ClassDB::bind_method(D_METHOD("get_shots"), &AWSim::get_shots);
	ClassDB::bind_method(D_METHOD("get_target"), &AWSim::get_target);
	ClassDB::bind_method(D_METHOD("get_morale"), &AWSim::get_morale);
	ClassDB::bind_method(D_METHOD("get_formation"), &AWSim::get_formation);
	ClassDB::bind_method(D_METHOD("get_ability_until"), &AWSim::get_ability_until);
	ClassDB::bind_method(D_METHOD("set_player", "player", "home_cx", "home_cy", "morale_loss"), &AWSim::set_player);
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
		t.max_hp.push_back((int64_t)u["vida"] * 1000);
		// Combate
		static const char *DMG[] = { "corte", "perforante", "perforante_pesado", "asta", "contundente" };
		static const char *ARM[] = { "ligera", "pesada", "montada", "asedio", "estructura" };
		static const char *PROJ[] = { "", "flecha", "virote", "piedra_asedio" };
		String tipo = u.get("tipo", "corte");
		int dt = 0;
		for (int k = 0; k < aw::DMG_COUNT; k++) if (tipo == DMG[k]) dt = k;
		int arm = 0;
		for (int k = 0; k < aw::ARM_COUNT; k++) if (cls == ARM[k]) arm = k;
		String proj = u.get("proyectil", "");
		int pr = 0;
		for (int k = 1; k < aw::PROJ_COUNT; k++) if (proj == PROJ[k]) pr = k;
		t.attack.push_back((int64_t)u.get("ataque", 0));
		t.defense.push_back((int64_t)u.get("defensa", 0));
		t.cadence_ticks.push_back(std::max<int64_t>(1, (int64_t)std::round((double)u.get("cadencia_s", 1.0) * (double)aw::Core::TICK_HZ)));
		t.range.push_back(fx(u.get("alcance", 0.8)));
		t.min_range.push_back(fx(u.get("alcance_min", 0)));
		t.vision.push_back(fx(u.get("vision", 6)));
		t.area.push_back(fx(u.get("area", 0)));
		t.dmg_type.push_back(dt);
		t.armor.push_back(arm);
		t.projectile.push_back(pr);
		Array solo = u.get("solo_ataca", Array());
		t.attacks_units.push_back(solo.has("estructura") ? 0 : 1);
		t.charge.push_back((bool)u.get("carga", false) ? 1 : 0);
		t.testudo.push_back(String(u.get("activa", "")) == "testudo" ? 1 : 0);
		t.move_fire.push_back((int64_t)std::round((double)u.get("dispara_en_movimiento", 0.0) * 1000.0));
	}
	load_rules(rules);
	core.rng.seed(seed_value);
}

void AWSim::load_rules(const Dictionary &rules) {
	static const char *DMG[] = { "corte", "perforante", "perforante_pesado", "asta", "contundente" };
	static const char *ARM[] = { "ligera", "pesada", "montada", "asedio", "estructura" };
	aw::CombatRules &r = core.rules;
	if (rules.has("matriz")) {
		Dictionary m = rules["matriz"];
		for (int d = 0; d < aw::DMG_COUNT; d++) {
			Dictionary row = m.get(DMG[d], Dictionary());
			for (int a = 0; a < aw::ARM_COUNT; a++) {
				r.matrix[d][a] = (int64_t)std::round((double)row.get(ARM[a], 1.0) * 1000.0);
			}
		}
	}
	Dictionary ign = rules.get("ignora_defensa", Dictionary());
	for (int d = 0; d < aw::DMG_COUNT; d++) r.ignores_defense[d] = (bool)ign.get(DMG[d], false);
	if (rules.has("flanco")) {
		Dictionary f = rules["flanco"];
		r.flank_mult[1] = (int64_t)std::round((double)((Dictionary)f["lateral"])["mult"] * 1000.0);
		r.flank_mult[2] = (int64_t)std::round((double)((Dictionary)f["trasero"])["mult"] * 1000.0);
		r.flank_side_from = (int64_t)std::round((double)((Dictionary)f["frontal"])["max_grados"] * 4096.0 / 360.0);
		r.flank_rear_from = (int64_t)std::round((double)((Dictionary)f["lateral"])["max_grados"] * 4096.0 / 360.0);
	}
	if (rules.has("altura")) {
		Dictionary h = rules["altura"];
		r.height_up = (int64_t)std::round((double)((Dictionary)h["atacante_mas_alto"])["mult"] * 1000.0);
		r.height_down = (int64_t)std::round((double)((Dictionary)h["atacante_mas_bajo"])["mult"] * 1000.0);
		r.range_levels_max = (int64_t)h.get("alcance_extra_max", 2);
	}
	if (rules.has("proyectiles")) {
		static const char *PROJ[] = { "", "flecha", "virote", "piedra_asedio" };
		Dictionary p = rules["proyectiles"];
		for (int k = 1; k < aw::PROJ_COUNT; k++) {
			Dictionary pk = p.get(PROJ[k], Dictionary());
			r.proj_speed[k] = (int64_t)std::round((double)pk.get("velocidad", 10) * (double)aw::ONE / (double)aw::Core::TICK_HZ);
			r.proj_radius[k] = fx(pk.get("radio_impacto", 0.45));
		}
	}
	auto milli = [](const Dictionary &d, const char *k, double def) { return (int64_t)std::round((double)d.get(k, def) * 1000.0); };
	if (rules.has("formaciones")) {
		static const char *F[] = { "linea", "columna", "cuadrado", "dispersa", "cuna" };
		Dictionary fs = rules["formaciones"];
		for (int k = 0; k < 5; k++) {
			Dictionary f = fs.get(F[k], Dictionary());
			aw::FormationFx &x = r.formation[k];
			x.speed = milli(f, "velocidad", 1.0);
			x.def_front = (int64_t)f.get("def_frontal", 0);
			x.def_add = (int64_t)f.get("defensa_mod", 0);
			x.ranged_atk = milli(f, "ataque_distancia", 1.0);
			x.melee_atk = milli(f, "ataque_cuerpo", 1.0);
			x.atk_all = milli(f, "ataque_mod", 1.0);
			x.charge_recv = milli(f, "danio_recibido_carga", 1.0);
			x.charge_bonus = milli(f, "bonus_carga", 1.0);
			x.counter_charge = milli(f, "contra_carga_mult", 0.0);
			x.ranged_recv = milli(f, "danio_recibido_distancia", 1.0);
			x.area_recv = milli(f, "danio_recibido_area", 1.0);
			x.neighbor_death = milli(f, "moral_muerte_vecina", 1.0);
			x.no_flanks = (bool)f.get("sin_flancos", false);
			x.breaks_line = (bool)f.get("rompe_linea", false);
		}
	}
	if (rules.has("carga")) {
		Dictionary c = rules["carga"];
		r.charge_min = fx(c.get("distancia_minima", 5));
		r.charge_bonus = (int64_t)c.get("bonus_danio_base", 8) * 1000;
		r.charge_morale = -(int64_t)c.get("moral_objetivo", -15) * 1000;
		r.charge_radius = fx(c.get("radio_moral", 1.5));
		r.charge_cd_ticks = (int64_t)std::round((double)c.get("recarga_s", 12) * 10.0);
		r.charge_push = fx(c.get("empuje_casillas", 0.6));
	}
	if (rules.has("moral")) {
		Dictionary m = rules["moral"];
		Dictionary ev = m.get("eventos", Dictionary());
		Dictionary rg = m.get("regeneracion_por_s", Dictionary());
		r.waver_below = (int64_t)m.get("vacilante_bajo", 40) * 1000;
		r.flee_below = (int64_t)m.get("huida_bajo", 20) * 1000;
		r.rally_at = (int64_t)m.get("reagrupar_al_llegar_a", 50) * 1000;
		Dictionary wv = m.get("vacilante_efecto", Dictionary());
		r.waver_atk = milli(wv, "ataque", 0.85);
		r.waver_speed = milli(wv, "velocidad", 0.9);
		r.death_near = -(int64_t)ev.get("muerte_aliada_radio_5", -6) * 1000;
		r.death_group = -(int64_t)ev.get("muerte_aliada_mismo_grupo", -10) * 1000;
		r.hit_side = -(int64_t)ev.get("golpe_por_flanco_lateral", -2) * 1000;
		r.hit_rear = -(int64_t)ev.get("golpe_por_retaguardia", -4) * 1000;
		r.break_line_morale = -(int64_t)ev.get("ruptura_de_linea", -20) * 1000;
		r.kill_bonus = (int64_t)ev.get("matar_enemigo", 3) * 1000;
		r.regen_home = (int64_t)std::round((double)rg.get("en_territorio_propio_sin_combate", 3) * 100.0);
		r.regen_idle = (int64_t)std::round((double)rg.get("fuera_de_combate", 0.5) * 100.0);
		r.home_radius = fx(m.get("desde_casa_radio", 16));
		r.flee_speed = milli(m, "huida_velocidad", 1.15);
	}
	if (rules.has("habilidades")) {
		Dictionary t = ((Dictionary)rules["habilidades"]).get("testudo", Dictionary());
		r.testudo_ticks = (int64_t)std::round((double)t.get("duracion_s", 8) * 10.0);
		r.testudo_cd = (int64_t)std::round((double)t.get("recarga_s", 30) * 10.0);
		r.testudo_ranged_recv = milli(t, "danio_distancia_recibido", 0.4);
		r.testudo_speed = milli(t, "velocidad", 0.5);
	}
	if (rules.has("cadaveres_y_huellas")) {
		r.crater_from = (int64_t)((Dictionary)rules["cadaveres_y_huellas"]).get("crater_permanente_desde_danio", 60) * 1000;
	}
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
	c.target = cmd.get("target", -1);
	c.attack_move = cmd.get("attack_move", 0);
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
		d["target"] = c.target;
		d["attack_move"] = c.attack_move;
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

void AWSim::set_combat_enabled(bool enabled) {
	core.combat_enabled = enabled;
}

Array AWSim::get_events() const {
	Array out;
	for (const aw::Event &e : core.events) {
		Dictionary d;
		d["type"] = e.type;
		d["x"] = e.x;
		d["y"] = e.y;
		d["a"] = e.a;
		d["b"] = e.b;
		out.push_back(d);
	}
	return out;
}

PackedInt32Array AWSim::get_shots() const {
	PackedInt32Array out;
	for (const aw::Shot &s : core.shots) {
		out.push_back((int32_t)s.x);
		out.push_back((int32_t)s.y);
		out.push_back((int32_t)s.tx);
		out.push_back((int32_t)s.ty);
		out.push_back(s.atype);
	}
	return out;
}

PackedInt32Array AWSim::get_target() const { return to_packed(core.world.target); }

PackedInt32Array AWSim::get_morale() const { return to_packed(core.world.morale); }
PackedInt32Array AWSim::get_formation() const { return to_packed(core.world.formation); }
PackedInt32Array AWSim::get_ability_until() const { return to_packed(core.world.ability_until); }

void AWSim::set_player(int64_t player, int64_t home_cx, int64_t home_cy, double morale_loss) {
	if (player < 0 || player >= 8) return;
	core.players[player].home_x = aw::cell_center(home_cx);
	core.players[player].home_y = aw::cell_center(home_cy);
	core.players[player].morale_loss = (int64_t)std::round(morale_loss * 1000.0);
}
