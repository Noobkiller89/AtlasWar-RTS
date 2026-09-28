#include "aw_core.h"

#include <algorithm>
#include <array>
#include <queue>

namespace aw {

// Vecinos en el mismo orden fijo que sim/pathing.gd.
static const int64_t NEIGHBORS[8][3] = {
	{ 1, 0, 10 }, { 0, 1, 10 }, { -1, 0, 10 }, { 0, -1, 10 },
	{ 1, 1, 14 }, { -1, 1, 14 }, { -1, -1, 14 }, { 1, -1, 14 }
};
static constexpr int32_t INF = 1 << 30;
static constexpr int64_t MAX_PUSH = 128;

// ---------- Grid ----------
void Grid::paint_segment(int64_t ax, int64_t ay, int64_t bx, int64_t by, int64_t r, int t, int level) {
	int64_t min_cx = std::max<int64_t>(0, (std::min(ax, bx) - r) >> SHIFT);
	int64_t max_cx = std::min<int64_t>(w - 1, (std::max(ax, bx) + r) >> SHIFT);
	int64_t min_cy = std::max<int64_t>(0, (std::min(ay, by) - r) >> SHIFT);
	int64_t max_cy = std::min<int64_t>(h - 1, (std::max(ay, by) + r) >> SHIFT);
	int64_t dx = bx - ax;
	int64_t dy = by - ay;
	int64_t len2 = dx * dx + dy * dy;
	int64_t r2 = r * r;
	for (int64_t cy = min_cy; cy <= max_cy; cy++) {
		for (int64_t cx = min_cx; cx <= max_cx; cx++) {
			int64_t px = cell_center(cx);
			int64_t py = cell_center(cy);
			int64_t qx = ax;
			int64_t qy = ay;
			if (len2 > 0) {
				int64_t tt = std::clamp<int64_t>((px - ax) * dx + (py - ay) * dy, 0, len2);
				qx = ax + dx * tt / len2;
				qy = ay + dy * tt / len2;
			}
			int64_t ex = px - qx;
			int64_t ey = py - qy;
			if (ex * ex + ey * ey <= r2) {
				int64_t i = idx(cx, cy);
				if (t >= 0) terrain[i] = (uint8_t)t;
				if (level >= 0) height[i] = (uint8_t)level;
			}
		}
	}
}

void Grid::nearest_walkable(int64_t cx, int64_t cy, int64_t &ox, int64_t &oy) const {
	if (walkable(cx, cy)) {
		ox = cx;
		oy = cy;
		return;
	}
	for (int64_t r = 1; r < std::max(w, h); r++) {
		for (int64_t dy = -r; dy <= r; dy++) {
			for (int64_t dx = -r; dx <= r; dx++) {
				if (std::max(std::llabs(dx), std::llabs(dy)) == r && walkable(cx + dx, cy + dy)) {
					ox = cx + dx;
					oy = cy + dy;
					return;
				}
			}
		}
	}
	ox = -1;
	oy = -1;
}

// ---------- World ----------
void World::grow() {
	alive.resize(capacity);
	for (auto *v : { &owner, &utype, &px, &py, &facing, &state, &hp, &order, &slot_x, &slot_y, &wp_x, &wp_y, &final_facing, &target, &cooldown,
				 &morale, &formation, &charge_dist, &heading, &charge_cd, &last_hit, &ability_until, &ability_cd }) {
		v->resize(capacity);
	}
	explicit_target.resize(capacity);
	attack_move.resize(capacity);
}

int64_t World::spawn(int64_t p_owner, int64_t p_type, int64_t x, int64_t y, int64_t p_facing, int64_t p_hp) {
	int64_t id;
	if (!free_ids.empty()) {
		id = free_ids.back();
		free_ids.pop_back();
	} else {
		id = capacity;
		capacity += 1;
		grow();
	}
	alive[id] = 1;
	owner[id] = (int32_t)p_owner;
	utype[id] = (int32_t)p_type;
	px[id] = (int32_t)x;
	py[id] = (int32_t)y;
	facing[id] = (int32_t)p_facing;
	state[id] = IDLE;
	hp[id] = (int32_t)p_hp;
	order[id] = -1;
	slot_x[id] = (int32_t)x;
	slot_y[id] = (int32_t)y;
	wp_x[id] = (int32_t)x;
	wp_y[id] = (int32_t)y;
	final_facing[id] = (int32_t)p_facing;
	target[id] = -1;
	cooldown[id] = 0;
	explicit_target[id] = 0;
	attack_move[id] = 0;
	morale[id] = 100000;
	formation[id] = 0;
	charge_dist[id] = 0;
	heading[id] = (int32_t)p_facing;
	charge_cd[id] = 0;
	last_hit[id] = -100000;
	ability_until[id] = 0;
	ability_cd[id] = 0;
	return id;
}

// ---------- Core ----------
int64_t Core::spawn_unit(int64_t player, const std::string &type_id, int64_t cx, int64_t cy, int64_t facing) {
	auto it = types.index_of.find(type_id);
	if (it == types.index_of.end()) return -1;
	int64_t t = it->second;
	// Fuera del mapa o sobre agua: a la casilla transitable más cercana.
	int64_t wx, wy;
	grid.nearest_walkable(std::clamp<int64_t>(cx, 0, grid.w - 1), std::clamp<int64_t>(cy, 0, grid.h - 1), wx, wy);
	if (wx < 0) return -1;
	return world.spawn(player, t, cell_center(wx), cell_center(wy), facing, types.max_hp[t]);
}

Command Core::queue_command(Command cmd, int64_t at_tick) {
	cmd.tick = std::max(tick, at_tick);
	cmd.seq = seq++;
	queue[cmd.tick].push_back(cmd);
	return cmd;
}

std::vector<Command> Core::step() {
	events.clear();
	std::vector<Command> applied;
	auto it = queue.find(tick);
	if (it != queue.end()) {
		applied = std::move(it->second);
		queue.erase(it);
		std::sort(applied.begin(), applied.end(), [](const Command &a, const Command &b) {
			return a.player < b.player || (a.player == b.player && a.seq < b.seq);
		});
		for (const Command &c : applied) {
			apply(c);
		}
	}
	movement_update();
	if (combat_enabled) {
		combat_update();
	}
	if (tick % 50 == 49) {
		collect_orders();
	}
	tick += 1;
	return applied;
}

void Core::apply(const Command &c) {
	std::vector<int32_t> ids;
	for (int32_t id : c.ids) {
		// Las unidades que huyen no obedecen hasta reagruparse.
		if (world.is_alive(id) && world.owner[id] == c.player && world.state[id] != FLEEING) ids.push_back(id);
	}
	if (ids.empty()) return;
	switch (c.type) {
		case CMD_MOVE:
			apply_move(ids, c.x, c.y, c.facing, c.formation, c.attack_move);
			break;
		case CMD_STOP:
			for (int32_t id : ids) {
				world.state[id] = IDLE;
				world.target[id] = -1;
				world.explicit_target[id] = 0;
				world.attack_move[id] = 0;
			}
			break;
		case CMD_ABILITY:
			if (c.x == AB_TESTUDO) {
				for (int32_t id : ids) {
					if (types.testudo[world.utype[id]] && world.ability_cd[id] <= tick) {
						world.ability_until[id] = (int32_t)(tick + rules.testudo_ticks);
						world.ability_cd[id] = (int32_t)(tick + rules.testudo_cd);
					}
				}
			}
			break;
		case CMD_ATTACK:
			if (!world.is_alive(c.target) || world.owner[c.target] == c.player) break;
			for (int32_t id : ids) {
				world.state[id] = ATTACKING;
				world.target[id] = (int32_t)c.target;
				world.explicit_target[id] = 1;
				world.attack_move[id] = 0;
			}
			break;
		default:
			break;
	}
}

void Core::apply_move(const std::vector<int32_t> &ids, int64_t x, int64_t y, int64_t facing, int64_t formation, int64_t attack_move) {
	int64_t tx, ty;
	grid.nearest_walkable(std::clamp<int64_t>(x >> SHIFT, 0, grid.w - 1), std::clamp<int64_t>(y >> SHIFT, 0, grid.h - 1), tx, ty);
	if (tx < 0) return;
	if (!grid.walkable_at(x, y)) {
		x = cell_center(tx);
		y = cell_center(ty);
	}
	int64_t n = (int64_t)ids.size();
	if (facing == FACING_AUTO) {
		int64_t sx = 0, sy = 0;
		for (int32_t id : ids) {
			sx += world.px[id];
			sy += world.py[id];
		}
		facing = atan2_a(y - sy / n, x - sx / n);
	}
	int64_t oid = next_order++;
	orders[oid] = flow_field(tx, ty);
	const std::vector<int32_t> &field = orders[oid];
	std::vector<int64_t> slx, sly;
	formation_slots(ids, x, y, facing, formation, slx, sly);
	for (int64_t i = 0; i < n; i++) {
		int32_t id = ids[i];
		world.state[id] = MOVING;
		world.order[id] = (int32_t)oid;
		world.slot_x[id] = (int32_t)slx[i];
		world.slot_y[id] = (int32_t)sly[i];
		world.final_facing[id] = (int32_t)facing;
		world.formation[id] = (int32_t)formation;
		world.attack_move[id] = attack_move ? 1 : 0;
		world.target[id] = -1;
		world.explicit_target[id] = 0;
		int64_t wx, wy;
		next_waypoint(field, world.px[id], world.py[id], slx[i], sly[i], wx, wy);
		world.wp_x[id] = (int32_t)wx;
		world.wp_y[id] = (int32_t)wy;
	}
}

void Core::collect_orders() {
	std::unordered_set<int64_t> used;
	for (int64_t id = 0; id < world.capacity; id++) {
		if (world.alive[id] == 1 && (world.state[id] == MOVING || (world.state[id] == ATTACKING && world.attack_move[id]))) used.insert(world.order[id]);
	}
	for (auto it = orders.begin(); it != orders.end();) {
		if (!used.count(it->first)) it = orders.erase(it);
		else ++it;
	}
}

int64_t Core::state_hash() const {
	auto mix = [](int64_t h, int64_t v) {
		for (int shift : { 0, 8, 16, 24 }) {
			h = ((h ^ ((v >> shift) & 0xFF)) * 16777619LL) & MASK32;
		}
		return h;
	};
	int64_t h = 2166136261LL;
	h = mix(h, tick);
	h = mix(h, rng.state);
	for (int64_t id = 0; id < world.capacity; id++) {
		if (world.alive[id] == 0) continue;
		h = mix(h, id);
		h = mix(h, world.px[id]);
		h = mix(h, world.py[id]);
		h = mix(h, world.facing[id]);
		h = mix(h, world.state[id]);
		h = mix(h, world.hp[id]);
		if (world.state[id] == ATTACKING) {
			h = mix(h, world.target[id]);
			h = mix(h, world.cooldown[id]);
		}
		if (combat_enabled) {
			h = mix(h, world.morale[id]);
			h = mix(h, world.formation[id]);
		}
	}
	for (const Shot &sh : shots) {
		h = mix(h, sh.x);
		h = mix(h, sh.y);
	}
	return h;
}

// ---------- Pathing ----------
std::vector<int32_t> Core::flow_field(int64_t tx, int64_t ty) const {
	const int64_t w = grid.w;
	std::vector<int32_t> dist(grid.w * grid.h, INF);
	std::priority_queue<int64_t, std::vector<int64_t>, std::greater<int64_t>> heap;
	int64_t start = grid.idx(tx, ty);
	dist[start] = 0;
	heap.push(start);
	while (!heap.empty()) {
		int64_t key = heap.top();
		heap.pop();
		int64_t cur = key & 0xFFFF;
		int64_t d = key >> 16;
		if (d > dist[cur]) continue;
		int64_t cx = cur % w;
		int64_t cy = cur / w;
		for (const auto &nb : NEIGHBORS) {
			int64_t nx = cx + nb[0];
			int64_t ny = cy + nb[1];
			if (!grid.walkable(nx, ny)) continue;
			if (nb[2] == 14 && !(grid.walkable(cx + nb[0], cy) && grid.walkable(cx, cy + nb[1]))) continue;
			int64_t ni = ny * w + nx;
			int64_t nd = d + nb[2] * MOVE_COST[grid.terrain[ni]] / 10;
			if (nd < dist[ni]) {
				dist[ni] = (int32_t)nd;
				heap.push((nd << 16) | ni);
			}
		}
	}
	return dist;
}

bool Core::line_of_sight(int64_t ax, int64_t ay, int64_t bx, int64_t by) const {
	int64_t dx = bx - ax;
	int64_t dy = by - ay;
	int64_t steps = std::max(std::llabs(dx), std::llabs(dy)) / 256 + 1;
	for (int64_t i = 0; i <= steps; i++) {
		if (!grid.walkable_at(ax + dx * i / steps, ay + dy * i / steps)) return false;
	}
	return true;
}

void Core::next_waypoint(const std::vector<int32_t> &field, int64_t x, int64_t y, int64_t sx, int64_t sy, int64_t &ox, int64_t &oy) const {
	if (line_of_sight(x, y, sx, sy)) {
		ox = sx;
		oy = sy;
		return;
	}
	const int64_t w = grid.w;
	int64_t c = grid.idx(x >> SHIFT, y >> SHIFT);
	int64_t best = -1;
	for (int step = 0; step < 8; step++) {
		int64_t cx = c % w;
		int64_t cy = c / w;
		int64_t nxt = -1;
		int64_t nxt_d = field[c];
		for (const auto &nb : NEIGHBORS) {
			int64_t nx = cx + nb[0];
			int64_t ny = cy + nb[1];
			if (!grid.walkable(nx, ny)) continue;
			if (nb[2] == 14 && !(grid.walkable(cx + nb[0], cy) && grid.walkable(cx, cy + nb[1]))) continue;
			int64_t ni = ny * w + nx;
			if (field[ni] < nxt_d) {
				nxt_d = field[ni];
				nxt = ni;
			}
		}
		if (nxt < 0) break;
		c = nxt;
		int64_t px = cell_center(c % w);
		int64_t py = cell_center(c / w);
		if (best >= 0 && !line_of_sight(x, y, px, py)) break;
		best = c;
	}
	if (best < 0) {
		ox = sx;
		oy = sy;
		return;
	}
	ox = cell_center(best % w);
	oy = cell_center(best / w);
}

// ---------- Formación ----------
// Unidades por fila, de delante hacia atrás. Igual que Formation.row_counts en GDScript.
static std::vector<int64_t> row_counts(int64_t n, int64_t formation) {
	std::vector<int64_t> counts;
	int64_t cols = n;
	if (formation == F_COLUMNA) {
		cols = std::min<int64_t>(n, 3);
	} else if (formation == F_CUADRADO) {
		cols = std::max<int64_t>(1, isqrt(n));
		if (cols * cols < n) cols += 1;
	} else if (formation == F_CUNA) {
		int64_t rem = n;
		for (int64_t r = 0; rem > 0; r++) {
			int64_t c = std::min<int64_t>(2 * r + 1, rem);
			counts.push_back(c);
			rem -= c;
		}
		return counts;
	} else {
		int64_t rows = std::max<int64_t>(1, isqrt((n + 2) / 3));
		cols = (n + rows - 1) / rows;
	}
	for (int64_t left = n; left > 0;) {
		int64_t c = std::min(cols, left);
		counts.push_back(c);
		left -= c;
	}
	return counts;
}

void Core::formation_slots(const std::vector<int32_t> &ids, int64_t tx, int64_t ty, int64_t facing, int64_t formation, std::vector<int64_t> &out_x, std::vector<int64_t> &out_y) const {
	int64_t n = (int64_t)ids.size();
	int64_t spacing = 0;
	for (int32_t id : ids) spacing = std::max(spacing, types.radius[world.utype[id]] * 2 + 256);
	if (formation == F_DISPERSA) spacing *= 2;
	std::vector<int64_t> counts = row_counts(n, formation);
	int64_t fx = cos_a(facing);
	int64_t fy = sin_a(facing);
	int64_t rx = -fy;
	int64_t ry = fx;

	struct Entry { int64_t fwd, lat, id; };
	std::vector<Entry> order;
	order.reserve(n);
	for (int32_t id : ids) {
		int64_t ox = world.px[id] - tx;
		int64_t oy = world.py[id] - ty;
		order.push_back({ -(ox * fx + oy * fy), ox * rx + oy * ry, id });
	}
	std::sort(order.begin(), order.end(), [](const Entry &a, const Entry &b) {
		return a.fwd < b.fwd || (a.fwd == b.fwd && a.id < b.id);
	});
	std::unordered_map<int64_t, std::pair<int64_t, int64_t>> assigned;
	int64_t start = 0;
	for (int64_t row = 0; row < (int64_t)counts.size(); row++) {
		int64_t count = counts[row];
		std::vector<Entry> chunk(order.begin() + start, order.begin() + start + count);
		start += count;
		std::sort(chunk.begin(), chunk.end(), [](const Entry &a, const Entry &b) {
			return a.lat < b.lat || (a.lat == b.lat && a.id < b.id);
		});
		for (int64_t col = 0; col < count; col++) {
			int64_t lat = (col * 2 - (count - 1)) * spacing / 2;
			int64_t back = row * spacing;
			int64_t sx = tx + ((rx * lat) >> SHIFT) - ((fx * back) >> SHIFT);
			int64_t sy = ty + ((ry * lat) >> SHIFT) - ((fy * back) >> SHIFT);
			if (!grid.walkable_at(sx, sy)) {
				int64_t cx, cy;
				grid.nearest_walkable(sx >> SHIFT, sy >> SHIFT, cx, cy);
				sx = cell_center(cx);
				sy = cell_center(cy);
			}
			assigned[chunk[col].id] = { sx, sy };
		}
	}
	out_x.clear();
	out_y.clear();
	for (int32_t id : ids) {
		out_x.push_back(assigned[id].first);
		out_y.push_back(assigned[id].second);
	}
}

// ---------- Movimiento ----------
void Core::movement_update() {
	for (int64_t id = 0; id < world.capacity; id++) {
		if (world.alive[id] == 0 || world.state[id] != MOVING) continue;
		int64_t t = world.utype[id];
		int64_t x = world.px[id];
		int64_t y = world.py[id];
		uint8_t terr = grid.terrain_at(x, y);
		int64_t mult = types.mounted[t] == 1 ? grid.speed_mnt[terr] : grid.speed_inf[terr];
		int64_t step = std::max<int64_t>(1, ((types.speed_tick[t] * mult) >> SHIFT) * speed_mult(id) / 1000);
		int64_t remaining = step;
		int64_t x0 = x, y0 = y;
		if ((tick + id) % 10 == 0) repath(id, x, y);
		for (int i = 0; i < 3; i++) {
			int64_t dx = world.wp_x[id] - x;
			int64_t dy = world.wp_y[id] - y;
			int64_t dist = length(dx, dy);
			if (dist <= remaining) {
				x = world.wp_x[id];
				y = world.wp_y[id];
				remaining -= dist;
				if (x == world.slot_x[id] && y == world.slot_y[id]) {
					world.state[id] = IDLE;
					world.facing[id] = world.final_facing[id];
					break;
				}
				int64_t wx, wy;
				next_waypoint(orders.at(world.order[id]), x, y, world.slot_x[id], world.slot_y[id], wx, wy);
				world.wp_x[id] = (int32_t)wx;
				world.wp_y[id] = (int32_t)wy;
				continue;
			}
			int64_t nx = x + dx * remaining / dist;
			int64_t ny = y + dy * remaining / dist;
			if (grid.walkable_at(nx, ny)) {
				x = nx;
				y = ny;
			} else if (grid.walkable_at(nx, y)) {
				x = nx;
			} else if (grid.walkable_at(x, ny)) {
				y = ny;
			} else {
				repath(id, x, y);
			}
			turn(id, atan2_a(dy, dx));
			break;
		}
		world.px[id] = (int32_t)x;
		world.py[id] = (int32_t)y;
		if (combat_enabled) track_charge(id, x - x0, y - y0, length(x - x0, y - y0));
	}
	separate();
}

void Core::repath(int64_t id, int64_t x, int64_t y) {
	int64_t wx, wy;
	next_waypoint(orders.at(world.order[id]), x, y, world.slot_x[id], world.slot_y[id], wx, wy);
	world.wp_x[id] = (int32_t)wx;
	world.wp_y[id] = (int32_t)wy;
}

void Core::turn(int64_t id, int64_t target) {
	int64_t d = angle_delta(world.facing[id], target);
	int64_t rate = types.turn_tick[world.utype[id]];
	world.facing[id] = (int32_t)((world.facing[id] + std::clamp(d, -rate, rate)) & ANGLE_MASK);
}

void Core::separate() {
	const int64_t w = grid.w;
	std::vector<int32_t> head(grid.w * grid.h, -1);
	std::vector<int32_t> nxt(world.capacity, 0);
	for (int64_t id = 0; id < world.capacity; id++) {
		if (world.alive[id] == 0) continue;
		int64_t c = (int64_t)(world.py[id] >> SHIFT) * w + (world.px[id] >> SHIFT);
		nxt[id] = head[c];
		head[c] = (int32_t)id;
	}
	for (int64_t id = 0; id < world.capacity; id++) {
		if (world.alive[id] == 0) continue;
		int64_t cx = world.px[id] >> SHIFT;
		int64_t cy = world.py[id] >> SHIFT;
		for (int64_t oy = -1; oy <= 1; oy++) {
			for (int64_t ox = -1; ox <= 1; ox++) {
				if (!grid.in_bounds(cx + ox, cy + oy)) continue;
				int64_t other = head[(cy + oy) * w + cx + ox];
				while (other >= 0) {
					if (other > id) push_pair(id, other);
					other = nxt[other];
				}
			}
		}
	}
}

void Core::push_pair(int64_t a, int64_t b) {
	int64_t dx = (int64_t)world.px[b] - world.px[a];
	int64_t dy = (int64_t)world.py[b] - world.py[a];
	int64_t min_d = types.radius[world.utype[a]] + types.radius[world.utype[b]];
	if (std::llabs(dx) >= min_d || std::llabs(dy) >= min_d) return;
	int64_t d = length(dx, dy);
	if (d >= min_d) return;
	if (d == 0) {
		int64_t ang = (a * 977 + b * 131) & ANGLE_MASK;
		dx = cos_a(ang);
		dy = sin_a(ang);
		d = ONE;
	}
	int64_t push = std::min<int64_t>((min_d - d) / 2 + 1, MAX_PUSH);
	int64_t mx = dx * push / d;
	int64_t my = dy * push / d;
	try_move(a, -mx, -my);
	try_move(b, mx, my);
}

void Core::try_move(int64_t id, int64_t mx, int64_t my) {
	int64_t nx = world.px[id] + mx;
	int64_t ny = world.py[id] + my;
	if (grid.walkable_at(nx, ny)) {
		world.px[id] = (int32_t)nx;
		world.py[id] = (int32_t)ny;
	}
}

// ---------- Combate ----------
int64_t Core::level_at(int64_t x, int64_t y) const {
	int64_t cx = std::clamp<int64_t>(x >> SHIFT, 0, grid.w - 1);
	int64_t cy = std::clamp<int64_t>(y >> SHIFT, 0, grid.h - 1);
	return grid.height[grid.idx(cx, cy)];
}

int64_t Core::effective_range(int64_t id, int64_t tgt) const {
	int64_t t = world.utype[id];
	int64_t r = types.range[t];
	// Los tiradores ganan alcance desde la altura (+1 casilla por nivel, máx. 2).
	if (types.projectile[t] != PROJ_NONE) {
		int64_t diff = level_at(world.px[id], world.py[id]) - level_at(world.px[tgt], world.py[tgt]);
		if (diff > 0) r += std::min(diff, rules.range_levels_max) * rules.range_per_level;
	}
	return r;
}

// Objetivo automático: el enemigo más cercano en visión, con preferencia por el que su daño castiga.
int64_t Core::acquire(int64_t id) const {
	int64_t t = world.utype[id];
	int64_t vis = types.vision[t];
	int64_t cr = (vis >> SHIFT) + 1;
	int64_t cx = world.px[id] >> SHIFT;
	int64_t cy = world.py[id] >> SHIFT;
	int64_t dt = types.dmg_type[t];
	int64_t best = -1;
	int64_t best_score = INT64_MAX;
	for (int64_t oy = -cr; oy <= cr; oy++) {
		for (int64_t ox = -cr; ox <= cr; ox++) {
			if (!grid.in_bounds(cx + ox, cy + oy)) continue;
			for (int64_t o = head_[(cy + oy) * grid.w + cx + ox]; o >= 0; o = next_[o]) {
				if (world.owner[o] == world.owner[id] || world.alive[o] == 0) continue;
				int64_t d = length((int64_t)world.px[o] - world.px[id], (int64_t)world.py[o] - world.py[id]);
				if (d > vis) continue;
				int64_t arm = types.armor[world.utype[o]];
				bool pref = (dt == DMG_ASTA && arm == ARM_MONTADA) || (dt == DMG_PERFORANTE && arm == ARM_LIGERA) ||
						(dt == DMG_PERFORANTE_PESADO && (arm == ARM_PESADA || arm == ARM_MONTADA)) ||
						(types.mounted[t] && dt == DMG_CORTE && types.projectile[world.utype[o]] != PROJ_NONE);
				int64_t score = pref ? d * 7 / 10 : d;
				if (score < best_score || (score == best_score && o < best)) {
					best_score = score;
					best = o;
				}
			}
		}
	}
	return best;
}

void Core::chase(int64_t id, int64_t tx, int64_t ty, int64_t smult) {
	int64_t t = world.utype[id];
	int64_t x = world.px[id];
	int64_t y = world.py[id];
	uint8_t terr = grid.terrain_at(x, y);
	int64_t mult = types.mounted[t] == 1 ? grid.speed_mnt[terr] : grid.speed_inf[terr];
	int64_t step = std::max<int64_t>(1, ((types.speed_tick[t] * mult) >> SHIFT) * smult / 1000);
	int64_t x0 = x, y0 = y;
	int64_t gx = tx, gy = ty;
	if (!line_of_sight(x, y, tx, ty)) {
		// Sin línea directa: campo de flujo hacia la casilla del objetivo. Es una función pura de esa
		// casilla, así que la caché no altera el resultado (seguro para guardar/cargar y lockstep).
		int64_t cell = grid.idx(tx >> SHIFT, ty >> SHIFT);
		auto it = chase_fields_.find(cell);
		if (it == chase_fields_.end()) {
			it = chase_fields_.emplace(cell, flow_field(tx >> SHIFT, ty >> SHIFT)).first;
		}
		next_waypoint(it->second, x, y, tx, ty, gx, gy);
	}
	int64_t dx = gx - x;
	int64_t dy = gy - y;
	int64_t dist = length(dx, dy);
	if (dist == 0) return;
	int64_t mv = std::min(step, dist);
	int64_t nx = x + dx * mv / dist;
	int64_t ny = y + dy * mv / dist;
	if (grid.walkable_at(nx, ny)) {
		x = nx;
		y = ny;
	} else if (grid.walkable_at(nx, y)) {
		x = nx;
	} else if (grid.walkable_at(x, ny)) {
		y = ny;
	}
	turn(id, atan2_a(dy, dx));
	world.px[id] = (int32_t)x;
	world.py[id] = (int32_t)y;
	track_charge(id, x - x0, y - y0, length(x - x0, y - y0));
}

// Suelta el objetivo: si iba en ataque en marcha, retoma la marcha; si no, queda quieta.
void Core::drop_target(int64_t id) {
	world.target[id] = -1;
	world.explicit_target[id] = 0;
	if (world.state[id] != ATTACKING) return;
	if (world.attack_move[id] && orders.count(world.order[id])) {
		world.state[id] = MOVING;
		repath(id, world.px[id], world.py[id]);
	} else {
		world.state[id] = IDLE;
	}
}

int64_t Core::speed_mult(int64_t id) const {
	if (!combat_enabled) return 1000;
	int64_t m = rules.formation[world.formation[id]].speed;
	if (world.morale[id] < rules.waver_below && types.armor[world.utype[id]] != ARM_ASEDIO) m = m * rules.waver_speed / 1000;
	if (tick < world.ability_until[id]) m = m * rules.testudo_speed / 1000;
	return m;
}

void Core::track_charge(int64_t id, int64_t dx, int64_t dy, int64_t moved) {
	if (!types.charge[world.utype[id]] || moved <= 0) return;
	int64_t ang = atan2_a(dy, dx);
	if (world.charge_dist[id] > 0 && std::llabs(angle_delta(world.heading[id], ang)) <= rules.charge_straight) {
		world.charge_dist[id] = (int32_t)std::min<int64_t>(world.charge_dist[id] + moved, 64 * ONE);
	} else {
		world.charge_dist[id] = (int32_t)moved;
	}
	world.heading[id] = (int32_t)ang;
}

void Core::morale_hit(int64_t id, int64_t amount) {
	if (!world.is_alive(id) || types.armor[world.utype[id]] == ARM_ASEDIO) return;
	int64_t loss = amount * players[world.owner[id] & 7].morale_loss / 1000;
	world.morale[id] = (int32_t)std::max<int64_t>(0, world.morale[id] - loss);
}

void Core::charge_impact(int64_t a, int64_t v) {
	const FormationFx &af = rules.formation[world.formation[a]];
	const FormationFx &vf = rules.formation[world.formation[v]];
	int64_t bonus = rules.charge_bonus * af.charge_bonus / 1000;
	bonus = bonus * vf.charge_recv / 1000;
	events.push_back({ EV_CHARGE, world.px[a], world.py[a], a, v });
	int64_t ax = world.px[a], ay = world.py[a];
	strike(world.utype[a], a, world.owner[a], ax, ay, level_at(ax, ay), v, 0, 1000);
	if (world.is_alive(v) && bonus > 0) {
		world.hp[v] -= (int32_t)bonus;
		events.push_back({ EV_HIT, world.px[v], world.py[v], v, bonus });
		if (world.hp[v] <= 0) {
			kill(v);
		}
	}
	// El cuadrado para la carga y castiga al jinete.
	if (vf.counter_charge > 0 && world.is_alive(a)) {
		world.hp[a] -= (int32_t)(rules.charge_bonus * vf.counter_charge / 1000);
		if (world.hp[a] <= 0) kill(a);
	}
	// Moral: la víctima y sus vecinos. La cuña contra una línea la rompe.
	bool rupture = af.breaks_line && world.formation[v] == 0;
	if (!vf.no_flanks) {
		int64_t vx = world.px[v], vy = world.py[v];
		int64_t cr = (rules.charge_radius >> SHIFT) + 1;
		for (int64_t oy = -cr; oy <= cr; oy++) {
			for (int64_t ox = -cr; ox <= cr; ox++) {
				int64_t cx = (vx >> SHIFT) + ox, cy = (vy >> SHIFT) + oy;
				if (!grid.in_bounds(cx, cy)) continue;
				for (int64_t o = head_[cy * grid.w + cx]; o >= 0; o = next_[o]) {
					if (world.alive[o] == 0 || world.owner[o] == world.owner[a]) continue;
					if (length((int64_t)world.px[o] - vx, (int64_t)world.py[o] - vy) > rules.charge_radius) continue;
					morale_hit(o, rules.charge_morale + (rupture ? rules.break_line_morale : 0));
				}
			}
		}
		// Empuje en la dirección de la carga.
		if (world.is_alive(v)) {
			int64_t dx = vx - ax, dy = vy - ay;
			int64_t d = length(dx, dy);
			if (d > 0) try_move(v, dx * rules.charge_push / d, dy * rules.charge_push / d);
		}
	}
	if (world.is_alive(a)) {
		world.charge_cd[a] = (int32_t)rules.charge_cd_ticks;
		world.charge_dist[a] = 0;
	}
}

void Core::morale_update() {
	for (int64_t id = 0; id < world.capacity; id++) {
		if (world.alive[id] == 0 || types.armor[world.utype[id]] == ARM_ASEDIO) continue;
		const PlayerInfo &pl = players[world.owner[id] & 7];
		int64_t home_d = length((int64_t)world.px[id] - pl.home_x, (int64_t)world.py[id] - pl.home_y);
		bool calm = tick - world.last_hit[id] >= rules.calm_ticks;
		if (calm) {
			int64_t regen = home_d <= rules.home_radius ? rules.regen_home : rules.regen_idle;
			world.morale[id] = (int32_t)std::min<int64_t>(rules.morale_max, world.morale[id] + regen);
		}
		if (world.state[id] != FLEEING && world.morale[id] < rules.flee_below) {
			world.state[id] = FLEEING;
			world.target[id] = -1;
			world.explicit_target[id] = 0;
			world.order[id] = -1;
			events.push_back({ EV_FLEE, world.px[id], world.py[id], id, world.owner[id] });
		}
		if (world.state[id] == FLEEING) {
			if (world.morale[id] >= rules.rally_at) {
				world.state[id] = IDLE;
				events.push_back({ EV_RALLY, world.px[id], world.py[id], id, world.owner[id] });
				continue;
			}
			if (home_d > 4 * ONE) chase(id, pl.home_x, pl.home_y, speed_mult(id) * rules.flee_speed / 1000);
		}
	}
}

int64_t Core::strike(int64_t atype, int64_t attacker, int64_t aowner, int64_t fx, int64_t fy, int64_t flevel, int64_t v, int kind, int64_t mult) {
	if (!world.is_alive(v)) return 0;
	(void)aowner;
	int64_t t = world.utype[v];
	int64_t dtp = types.dmg_type[atype];
	const FormationFx &vf = rules.formation[world.formation[v]];
	const FormationFx &af = attacker >= 0 ? rules.formation[world.formation[attacker]] : rules.formation[0];
	// Flanco: ángulo entre hacia dónde mira la víctima y de dónde viene el golpe. El cuadrado no tiene flancos.
	int64_t from_ang = atan2_a(fy - world.py[v], fx - world.px[v]);
	int64_t off = std::llabs(angle_delta(world.facing[v], from_ang));
	int64_t fl = off >= rules.flank_rear_from ? 2 : (off >= rules.flank_side_from ? 1 : 0);
	if (vf.no_flanks) fl = 0;
	int64_t vl = level_at(world.px[v], world.py[v]);
	int64_t hm = flevel > vl ? rules.height_up : (flevel < vl ? rules.height_down : 1000);
	int64_t dmg = types.attack[atype] * 1000;
	dmg = dmg * rules.matrix[dtp][types.armor[t]] / 1000;
	dmg = dmg * rules.flank_mult[fl] / 1000;
	dmg = dmg * hm / 1000;
	dmg = dmg * (kind == 0 ? af.melee_atk : af.ranged_atk) / 1000;
	dmg = dmg * af.atk_all / 1000;
	if (attacker >= 0 && world.morale[attacker] < rules.waver_below) dmg = dmg * rules.waver_atk / 1000;
	dmg = dmg * mult / 1000;
	if (kind == 1) dmg = dmg * vf.ranged_recv / 1000;
	if (kind == 2) dmg = dmg * vf.area_recv / 1000;
	if (kind == 1 && (dtp == DMG_PERFORANTE || dtp == DMG_PERFORANTE_PESADO) && tick < world.ability_until[v]) {
		dmg = dmg * rules.testudo_ranged_recv / 1000;
	}
	int64_t def = rules.ignores_defense[dtp] ? 0 : types.defense[t] * 1000;
	def += vf.def_add * 1000;
	if (fl == 0) def += vf.def_front * 1000;
	dmg = std::max<int64_t>(1000, dmg - def);
	world.hp[v] -= (int32_t)dmg;
	world.last_hit[v] = (int32_t)tick;
	events.push_back({ EV_HIT, world.px[v], world.py[v], v, dmg });
	if (dmg >= rules.crater_from) {
		events.push_back({ EV_CRATER, world.px[v], world.py[v], dmg, 0 });
	}
	if (fl == 1) morale_hit(v, rules.hit_side);
	if (fl == 2) morale_hit(v, rules.hit_rear);
	if (world.hp[v] <= 0) {
		if (attacker >= 0 && world.is_alive(attacker)) {
			world.morale[attacker] = (int32_t)std::min<int64_t>(rules.morale_max, world.morale[attacker] + rules.kill_bonus);
		}
		kill(v);
	}
	return dmg;
}

void Core::kill(int64_t id) {
	events.push_back({ EV_DEATH, world.px[id], world.py[id], world.owner[id], world.utype[id] });
	// Ver morir al de al lado: los aliados cercanos pierden moral (más si eran del mismo grupo).
	if (!head_.empty()) {
		int64_t vx = world.px[id], vy = world.py[id];
		int64_t cr = (rules.death_radius >> SHIFT) + 1;
		for (int64_t oy = -cr; oy <= cr; oy++) {
			for (int64_t ox = -cr; ox <= cr; ox++) {
				int64_t cx = (vx >> SHIFT) + ox, cy = (vy >> SHIFT) + oy;
				if (!grid.in_bounds(cx, cy)) continue;
				for (int64_t o = head_[cy * grid.w + cx]; o >= 0; o = next_[o]) {
					if (o == id || world.alive[o] == 0 || world.owner[o] != world.owner[id]) continue;
					if (length((int64_t)world.px[o] - vx, (int64_t)world.py[o] - vy) > rules.death_radius) continue;
					bool same_group = world.order[id] >= 0 && world.order[o] == world.order[id];
					int64_t loss = same_group ? rules.death_group : rules.death_near;
					morale_hit(o, loss * rules.formation[world.formation[o]].neighbor_death / 1000);
				}
			}
		}
	}
	world.alive[id] = 0;
	world.state[id] = IDLE;
	world.target[id] = -1;
	world.order[id] = -1;
	world.free_ids.push_back((int32_t)id);
}

// Distancia² de un punto al segmento AB y posición a lo largo (0..len2) del punto más cercano.
static int64_t seg_dist2(int64_t px, int64_t py, int64_t ax, int64_t ay, int64_t bx, int64_t by, int64_t &along) {
	int64_t dx = bx - ax, dy = by - ay;
	int64_t len2 = dx * dx + dy * dy;
	int64_t qx = ax, qy = ay;
	along = 0;
	if (len2 > 0) {
		along = std::clamp<int64_t>((px - ax) * dx + (py - ay) * dy, 0, len2);
		qx = ax + dx * along / len2;
		qy = ay + dy * along / len2;
	}
	int64_t ex = px - qx, ey = py - qy;
	return ex * ex + ey * ey;
}

void Core::update_shots() {
	std::vector<Shot> keep;
	keep.reserve(shots.size());
	for (Shot &sh : shots) {
		int64_t dx = sh.tx - sh.x;
		int64_t dy = sh.ty - sh.y;
		int64_t dist = length(dx, dy);
		bool arrives = dist <= sh.speed;
		int64_t nx = arrives ? sh.tx : sh.x + dx * sh.speed / dist;
		int64_t ny = arrives ? sh.ty : sh.y + dy * sh.speed / dist;
		int64_t area = types.area[sh.atype];
		if (area > 0) {
			// Asedio: cae en el punto apuntado y daña a todos (también aliados) en el área.
			if (arrives) {
				for (int64_t v = 0; v < world.capacity; v++) {
					if (world.alive[v] == 0) continue;
					if (length((int64_t)world.px[v] - sh.tx, (int64_t)world.py[v] - sh.ty) <= area) {
						strike(sh.atype, world.is_alive(sh.shooter) ? sh.shooter : -1, sh.owner, sh.sx, sh.sy, sh.level, v, 2, sh.mult);
					}
				}
				continue;
			}
		} else {
			// Flecha o virote: golpea al primer enemigo que cruza en este tramo.
			// Sin predicción: quien se aparta de lado esquiva; quien carga de frente la recibe.
			int64_t r = rules.proj_radius[types.projectile[sh.atype]];
			int64_t r2 = r * r;
			int64_t best = -1, best_along = INT64_MAX;
			for (int64_t v = 0; v < world.capacity; v++) {
				if (world.alive[v] == 0 || world.owner[v] == sh.owner) continue;
				int64_t along;
				if (seg_dist2(world.px[v], world.py[v], sh.x, sh.y, nx, ny, along) <= r2 && along < best_along) {
					best_along = along;
					best = v;
				}
			}
			if (best >= 0) {
				strike(sh.atype, world.is_alive(sh.shooter) ? sh.shooter : -1, sh.owner, sh.sx, sh.sy, sh.level, best, 1, sh.mult);
				continue;
			}
			if (arrives) continue; // fallo: la flecha cae al suelo
		}
		sh.x = nx;
		sh.y = ny;
		keep.push_back(sh);
	}
	shots.swap(keep);
}

void Core::combat_update() {
	if (tick % 100 == 0) chase_fields_.clear(); // solo memoria: no cambia resultados
	// Rejilla espacial del tick para buscar objetivos.
	head_.assign(grid.w * grid.h, -1);
	next_.assign(world.capacity, -1);
	for (int64_t id = 0; id < world.capacity; id++) {
		if (world.alive[id] == 0) continue;
		int64_t c = (int64_t)(world.py[id] >> SHIFT) * grid.w + (world.px[id] >> SHIFT);
		next_[id] = head_[c];
		head_[c] = (int32_t)id;
	}
	morale_update();
	for (int64_t id = 0; id < world.capacity; id++) {
		if (world.alive[id] == 0) continue;
		int64_t t = world.utype[id];
		if (world.charge_cd[id] > 0) world.charge_cd[id]--;
		if (types.attack[t] == 0 || !types.attacks_units[t]) continue;
		if (world.cooldown[id] > 0) world.cooldown[id]--;
		if (world.state[id] == FLEEING) continue;
		int64_t tgt = world.target[id];
		if (tgt >= 0 && !world.is_alive(tgt)) {
			tgt = -1;
			drop_target(id);
		}
		if (world.state[id] == MOVING) {
			// Ataque en marcha: combate lo que encuentre y luego retoma la marcha.
			if (world.attack_move[id] && (tick + id) % 5 == 0) {
				int64_t m = acquire(id);
				if (m >= 0) {
					world.target[id] = (int32_t)m;
					world.explicit_target[id] = 0;
					world.state[id] = ATTACKING;
					continue;
				}
			}
			// En marcha no se distrae... salvo quien sabe disparar cabalgando (Disparo de Parto).
			if (types.move_fire[t] > 0 && world.cooldown[id] == 0 && (tick + id) % 2 == 0) {
				int64_t m = acquire(id);
				if (m >= 0) {
					int64_t d = length((int64_t)world.px[m] - world.px[id], (int64_t)world.py[m] - world.py[id]);
					if (d <= effective_range(id, m) + types.radius[world.utype[m]]) {
						world.cooldown[id] = (int32_t)types.cadence_ticks[t];
						int64_t pt = types.projectile[t];
						shots.push_back({ world.px[id], world.py[id], world.px[id], world.py[id], world.px[m], world.py[m], rules.proj_speed[pt], types.move_fire[t],
								world.owner[id], (int32_t)t, (int32_t)level_at(world.px[id], world.py[id]), (int32_t)id });
						events.push_back({ EV_SHOT, world.px[id], world.py[id], world.px[m], world.py[m] });
					}
				}
			}
			continue;
		}
		if (tgt < 0) {
			world.charge_dist[id] = 0;
			if ((tick + id) % 5 != 0) continue;
			tgt = acquire(id);
			if (tgt < 0) continue;
			world.target[id] = (int32_t)tgt;
			world.explicit_target[id] = 0;
			world.state[id] = ATTACKING;
		}
		int64_t dx = (int64_t)world.px[tgt] - world.px[id];
		int64_t dy = (int64_t)world.py[tgt] - world.py[id];
		int64_t dist = length(dx, dy);
		int64_t reach = effective_range(id, tgt) + types.radius[world.utype[tgt]];
		if (dist > reach) {
			if (!world.explicit_target[id] && dist > types.vision[t] + rules.leash_extra) {
				drop_target(id);
				continue;
			}
			chase(id, world.px[tgt], world.py[tgt], speed_mult(id));
			continue;
		}
		if (types.min_range[t] > 0 && dist < types.min_range[t]) continue;
		turn(id, atan2_a(dy, dx));
		if (world.cooldown[id] > 0) continue;
		world.cooldown[id] = (int32_t)types.cadence_ticks[t];
		int64_t lvl = level_at(world.px[id], world.py[id]);
		if (types.projectile[t] == PROJ_NONE) {
			events.push_back({ EV_MELEE, world.px[id], world.py[id], id, tgt });
			if (types.charge[t] && world.charge_dist[id] >= rules.charge_min && world.charge_cd[id] == 0) {
				charge_impact(id, tgt);
			} else {
				strike(t, id, world.owner[id], world.px[id], world.py[id], lvl, tgt, 0, 1000);
				world.charge_dist[id] = 0;
			}
		} else {
			int64_t pt = types.projectile[t];
			shots.push_back({ world.px[id], world.py[id], world.px[id], world.py[id], world.px[tgt], world.py[tgt], rules.proj_speed[pt], 1000,
					world.owner[id], (int32_t)t, (int32_t)lvl, (int32_t)id });
			events.push_back({ EV_SHOT, world.px[id], world.py[id], world.px[tgt], world.py[tgt] });
		}
	}
	update_shots();
}

} // namespace aw
