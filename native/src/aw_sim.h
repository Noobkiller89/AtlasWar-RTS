// AWSim: clase de Godot que envuelve el núcleo determinista (aw::Core).
// Misma interfaz que sim/sim.gd para que el juego y los tests puedan usar cualquiera de las dos.
#pragma once

#include "aw_core.h"

#include <godot_cpp/classes/ref_counted.hpp>
#include <godot_cpp/variant/array.hpp>
#include <godot_cpp/variant/dictionary.hpp>
#include <godot_cpp/variant/packed_byte_array.hpp>
#include <godot_cpp/variant/packed_int32_array.hpp>

namespace godot {

class AWSim : public RefCounted {
	GDCLASS(AWSim, RefCounted)

	aw::Core core;
	Array command_log;

	void build_grid(const Dictionary &map_def, const Dictionary &rules);
	void apply_layer(const Dictionary &layer);
	void load_rules(const Dictionary &rules);

protected:
	static void _bind_methods();

public:
	void setup(const Dictionary &map_def, const Array &units, const Dictionary &rules, int64_t seed_value);
	int64_t spawn_unit(int64_t player, const String &type_id, int64_t cx, int64_t cy, int64_t facing = 0);
	Dictionary queue_command(const Dictionary &cmd, int64_t at_tick = -1);
	void step();
	int64_t state_hash() const;
	int64_t get_tick() const { return core.tick; }
	Array get_command_log() const { return command_log; }

	// Lectura del mundo para la vista (copias compactas).
	int64_t get_capacity() const { return core.world.capacity; }
	PackedByteArray get_alive() const;
	PackedInt32Array get_owner() const;
	PackedInt32Array get_utype() const;
	PackedInt32Array get_px() const;
	PackedInt32Array get_py() const;
	PackedInt32Array get_facing() const;
	PackedInt32Array get_state() const;
	PackedInt32Array get_hp() const;

	// Rejilla.
	int64_t grid_width() const { return core.grid.w; }
	int64_t grid_height() const { return core.grid.h; }
	PackedByteArray grid_terrain() const;
	PackedByteArray grid_levels() const;
	PackedInt32Array flow_field(int64_t tx, int64_t ty) const;

	// Combate.
	void set_combat_enabled(bool enabled);
	Array get_events() const;
	PackedInt32Array get_shots() const;
	PackedInt32Array get_target() const;
	PackedInt32Array get_morale() const;
	PackedInt32Array get_formation() const;
	PackedInt32Array get_ability_until() const;
	void set_player(int64_t player, int64_t home_cx, int64_t home_cy, double morale_loss);
};

} // namespace godot
