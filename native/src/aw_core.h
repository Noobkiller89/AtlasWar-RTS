// Núcleo determinista de Atlas War en C++.
// Port fiel de sim/*.gd: mismo algoritmo, mismo orden, mismos enteros.
// Si cambias algo aquí, cambia también la referencia GDScript (o el test de paridad fallará).
#pragma once

#include <cstdint>
#include <cstdlib>
#include <string>
#include <unordered_map>
#include <unordered_set>
#include <vector>

#include "trig_tables.h"

namespace aw {

// ---------- Punto fijo ----------
constexpr int SHIFT = 10;
constexpr int64_t ONE = 1 << SHIFT;
constexpr int64_t HALF = ONE >> 1;
constexpr int64_t ANGLE_MASK = 4095;
constexpr int64_t MASK32 = 0xFFFFFFFFLL;

inline int64_t cell_center(int64_t c) { return (c << SHIFT) + HALF; }

inline int64_t isqrt(int64_t n) {
	if (n <= 0) {
		return 0;
	}
	int64_t x = n;
	int64_t y = (x + 1) >> 1;
	while (y < x) {
		x = y;
		y = (x + n / x) >> 1;
	}
	return x;
}

inline int64_t length(int64_t dx, int64_t dy) { return isqrt(dx * dx + dy * dy); }

inline int64_t sin_a(int64_t angle) {
	int64_t a = angle & ANGLE_MASK;
	if (a <= 1024) return SIN_Q[a];
	if (a <= 2048) return SIN_Q[2048 - a];
	if (a <= 3072) return -SIN_Q[a - 2048];
	return -SIN_Q[4096 - a];
}

inline int64_t cos_a(int64_t angle) { return sin_a(angle + 1024); }

inline int64_t atan2_a(int64_t dy, int64_t dx) {
	if (dx == 0 && dy == 0) return 0;
	int64_t ax = std::llabs(dx);
	int64_t ay = std::llabs(dy);
	int64_t base;
	if (ax >= ay) {
		base = ATAN_T[(ay << SHIFT) / ax];
	} else {
		base = 1024 - ATAN_T[(ax << SHIFT) / ay];
	}
	int64_t angle;
	if (dx >= 0 && dy >= 0) angle = base;
	else if (dx < 0 && dy >= 0) angle = 2048 - base;
	else if (dx < 0) angle = 2048 + base;
	else angle = 4096 - base;
	return angle & ANGLE_MASK;
}

inline int64_t angle_delta(int64_t a, int64_t b) { return ((b - a + 2048) & ANGLE_MASK) - 2048; }

// ---------- RNG ----------
struct Rng {
	int64_t state = 0x1234ABCD;
	void seed(int64_t s) {
		state = s & MASK32;
		if (state == 0) state = 0x1234ABCD;
	}
	int64_t next_u32() {
		int64_t x = state;
		x ^= (x << 13) & MASK32;
		x ^= x >> 17;
		x ^= (x << 5) & MASK32;
		state = x & MASK32;
		return state;
	}
};

// ---------- Rejilla ----------
enum Terrain : uint8_t { LLANO, AGUA, BOSQUE, VADO, CAMINO, BARRO, PUENTE, TERRAIN_COUNT };
static const int32_t MOVE_COST[TERRAIN_COUNT] = { 10, 0, 14, 20, 8, 16, 8 };

struct Grid {
	int64_t w = 0, h = 0;
	std::vector<uint8_t> terrain;
	std::vector<uint8_t> height;
	int64_t speed_inf[TERRAIN_COUNT] = { 1024, 0, 717, 512, 1280, 614, 1280 };
	int64_t speed_mnt[TERRAIN_COUNT] = { 1024, 0, 512, 512, 1280, 553, 1280 };

	void init(int64_t width, int64_t height_cells) {
		w = width;
		h = height_cells;
		terrain.assign(w * h, LLANO);
		height.assign(w * h, 1);
	}
	int64_t idx(int64_t cx, int64_t cy) const { return cy * w + cx; }
	bool in_bounds(int64_t cx, int64_t cy) const { return cx >= 0 && cy >= 0 && cx < w && cy < h; }
	bool walkable(int64_t cx, int64_t cy) const { return in_bounds(cx, cy) && MOVE_COST[terrain[cy * w + cx]] > 0; }
	bool walkable_at(int64_t x, int64_t y) const { return walkable(x >> SHIFT, y >> SHIFT); }
	uint8_t terrain_at(int64_t x, int64_t y) const { return terrain[idx(x >> SHIFT, y >> SHIFT)]; }

	void paint_segment(int64_t ax, int64_t ay, int64_t bx, int64_t by, int64_t r, int t, int level);
	void nearest_walkable(int64_t cx, int64_t cy, int64_t &ox, int64_t &oy) const;
};

// ---------- Tipos de unidad ----------
struct UnitTypes {
	std::vector<std::string> ids;
	std::unordered_map<std::string, int> index_of;
	std::vector<int64_t> speed_tick, radius, turn_tick, max_hp;
	std::vector<uint8_t> mounted;
};

// ---------- Mundo ----------
enum UnitState : int32_t { IDLE = 0, MOVING = 1 };

struct World {
	int64_t capacity = 0;
	std::vector<uint8_t> alive;
	std::vector<int32_t> owner, utype, px, py, facing, state, hp, order, slot_x, slot_y, wp_x, wp_y, final_facing;
	std::vector<int32_t> free_ids;

	int64_t spawn(int64_t p_owner, int64_t p_type, int64_t x, int64_t y, int64_t p_facing, int64_t p_hp);
	bool is_alive(int64_t id) const { return id >= 0 && id < capacity && alive[id] == 1; }
	void grow();
};

// ---------- Comandos ----------
enum CommandType : int64_t { CMD_MOVE = 1, CMD_STOP = 2 };
constexpr int64_t FACING_AUTO = -1;

enum Formation : int64_t { F_LINEA = 0, F_COLUMNA = 1, F_CUADRADO = 2, F_DISPERSA = 3, F_CUNA = 4 };

struct Command {
	int64_t type = 0, player = 0, x = 0, y = 0, facing = 0, formation = 0, tick = 0, seq = 0;
	std::vector<int32_t> ids;
};

// ---------- Simulación ----------
class Core {
public:
	static constexpr int64_t TICK_HZ = 10;

	int64_t tick = 0;
	Grid grid;
	UnitTypes types;
	World world;
	Rng rng;
	std::unordered_map<int64_t, std::vector<int32_t>> orders;
	int64_t next_order = 0;
	std::unordered_map<int64_t, std::vector<Command>> queue;
	int64_t seq = 0;

	int64_t spawn_unit(int64_t player, const std::string &type_id, int64_t cx, int64_t cy, int64_t facing);
	// Devuelve el comando con tick y seq asignados.
	Command queue_command(Command cmd, int64_t at_tick);
	// Aplica los comandos del tick, avanza y devuelve los aplicados (para el registro).
	std::vector<Command> step();
	int64_t state_hash() const;

	std::vector<int32_t> flow_field(int64_t tx, int64_t ty) const;

private:
	void apply(const Command &c);
	void apply_move(const std::vector<int32_t> &ids, int64_t x, int64_t y, int64_t facing, int64_t formation);
	void collect_orders();
	void formation_slots(const std::vector<int32_t> &ids, int64_t tx, int64_t ty, int64_t facing, int64_t formation, std::vector<int64_t> &sx, std::vector<int64_t> &sy) const;
	bool line_of_sight(int64_t ax, int64_t ay, int64_t bx, int64_t by) const;
	void next_waypoint(const std::vector<int32_t> &field, int64_t x, int64_t y, int64_t sx, int64_t sy, int64_t &ox, int64_t &oy) const;
	void movement_update();
	void repath(int64_t id, int64_t x, int64_t y);
	void turn(int64_t id, int64_t target);
	void separate();
	void push_pair(int64_t a, int64_t b);
	void try_move(int64_t id, int64_t mx, int64_t my);
};

} // namespace aw
