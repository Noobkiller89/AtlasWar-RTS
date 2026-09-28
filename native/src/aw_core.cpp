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
	for (auto *v : { &owner, &utype, &px, &py, &facing, &state, &hp, &order, &slot_x, &slot_y, &wp_x, &wp_y, &final_facing }) {
		v->resize(capacity);
	}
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
	if (tick % 50 == 49) {
		collect_orders();
	}
	tick += 1;
	return applied;
}

void Core::apply(const Command &c) {
	std::vector<int32_t> ids;
	for (int32_t id : c.ids) {
		if (world.is_alive(id) && world.owner[id] == c.player) ids.push_back(id);
	}
	if (ids.empty()) return;
	switch (c.type) {
		case CMD_MOVE:
			apply_move(ids, c.x, c.y, c.facing, c.formation);
			break;
		case CMD_STOP:
			for (int32_t id : ids) world.state[id] = IDLE;
			break;
		default:
			break;
	}
}

void Core::apply_move(const std::vector<int32_t> &ids, int64_t x, int64_t y, int64_t facing, int64_t formation) {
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
		int64_t wx, wy;
		next_waypoint(field, world.px[id], world.py[id], slx[i], sly[i], wx, wy);
		world.wp_x[id] = (int32_t)wx;
		world.wp_y[id] = (int32_t)wy;
	}
}

void Core::collect_orders() {
	std::unordered_set<int64_t> used;
	for (int64_t id = 0; id < world.capacity; id++) {
		if (world.alive[id] == 1 && world.state[id] == MOVING) used.insert(world.order[id]);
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
		int64_t step = std::max<int64_t>(1, (types.speed_tick[t] * mult) >> SHIFT);
		int64_t remaining = step;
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

} // namespace aw
