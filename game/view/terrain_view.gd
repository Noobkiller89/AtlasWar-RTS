extends Node3D
## Terreno 3D a partir de la rejilla de la simulación: casillas escalonadas por nivel,
## laterales de acantilado, agua y árboles instanciados. 1 casilla = 1 unidad de mundo.

const RecipeBuilder = preload("res://game/art/recipe_builder.gd")

const LEVEL_HEIGHT := 0.6
const WATER_Y := -0.3
# Orden: llano, agua, bosque, vado, camino, barro, puente
const COLORS := [Color("#7f9444"), Color("#2f5f8e"), Color("#4d6b2e"), Color("#5f8fb3"),
		Color("#b89a62"), Color("#6b5536"), Color("#8e887c")]
const HILL_TINT := Color("#a39a5c")
const CLIFF := Color("#6d5f45")

var w: int
var h: int
var terrain: PackedByteArray
var levels: PackedByteArray


func build(size: Vector2i, p_terrain: PackedByteArray, p_levels: PackedByteArray, tree_parts: Array, palette: Dictionary) -> void:
	w = size.x
	h = size.y
	terrain = p_terrain
	levels = p_levels
	_build_ground()
	_build_trees(tree_parts, palette)


## Altura de la superficie en la casilla (cx, cy).
func surface_y(cx: int, cy: int) -> float:
	if cx < 0 or cy < 0 or cx >= w or cy >= h:
		return 0.0
	var i := cy * w + cx
	if terrain[i] == 1:
		return WATER_Y
	return levels[i] * LEVEL_HEIGHT


func _cell_color(i: int, cx: int, cy: int) -> Color:
	var t := terrain[i]
	var c: Color = COLORS[t]
	if t == 0 and levels[i] >= 2:
		c = HILL_TINT
	# Ruido determinista por casilla: rompe la uniformidad sin texturas.
	var hsh := (cx * 73856093) ^ (cy * 19349663)
	hsh = (hsh ^ (hsh >> 13)) * 1274126177
	var n := float((hsh >> 8) & 0xFF) / 255.0 - 0.5
	return c.lightened(0.05 * n) if n > 0.0 else c.darkened(-0.05 * n)


func _build_ground() -> void:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	for cy in h:
		for cx in w:
			var i := cy * w + cx
			var y := surface_y(cx, cy)
			var c := _cell_color(i, cx, cy)
			_quad(verts, normals, colors,
				Vector3(cx, y, cy), Vector3(cx + 1, y, cy), Vector3(cx + 1, y, cy + 1), Vector3(cx, y, cy + 1), Vector3.UP, c)
			# Laterales hacia vecinos más bajos (o borde del mapa).
			for d in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
				var ny := surface_y(cx + d[0], cy + d[1]) if (cx + d[0] >= 0 and cy + d[1] >= 0 and cx + d[0] < w and cy + d[1] < h) else -1.0
				if ny >= y:
					continue
				var side := CLIFF if terrain[i] != 1 else COLORS[1].darkened(0.2)
				match d:
					[1, 0]:
						_quad(verts, normals, colors, Vector3(cx + 1, y, cy + 1), Vector3(cx + 1, y, cy), Vector3(cx + 1, ny, cy), Vector3(cx + 1, ny, cy + 1), Vector3.RIGHT, side)
					[-1, 0]:
						_quad(verts, normals, colors, Vector3(cx, y, cy), Vector3(cx, y, cy + 1), Vector3(cx, ny, cy + 1), Vector3(cx, ny, cy), Vector3.LEFT, side)
					[0, 1]:
						_quad(verts, normals, colors, Vector3(cx, y, cy + 1), Vector3(cx + 1, y, cy + 1), Vector3(cx + 1, ny, cy + 1), Vector3(cx, ny, cy + 1), Vector3.BACK, side)
					[0, -1]:
						_quad(verts, normals, colors, Vector3(cx + 1, y, cy), Vector3(cx, y, cy), Vector3(cx, ny, cy), Vector3(cx + 1, ny, cy), Vector3.FORWARD, side)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, RecipeBuilder.material())
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	add_child(mi)


## Cuadrilátero a-b-c-d (sentido horario visto desde fuera).
func _quad(v: PackedVector3Array, n: PackedVector3Array, col: PackedColorArray, a: Vector3, b: Vector3, c: Vector3, d: Vector3, normal: Vector3, color: Color) -> void:
	for p in [a, b, c, a, c, d]:
		v.append(p)
		n.append(normal)
		col.append(color)


func _build_trees(tree_parts: Array, palette: Dictionary) -> void:
	var transforms: Array[Transform3D] = []
	for cy in h:
		for cx in w:
			var i := cy * w + cx
			if terrain[i] != 2:
				continue
			var hsh := ((cx * 2654435761) ^ (cy * 40503)) & 0xFFFF
			if hsh % 10 < 3:
				continue
			var jx := float(hsh & 0xF) / 16.0 * 0.6 + 0.2
			var jz := float((hsh >> 4) & 0xF) / 16.0 * 0.6 + 0.2
			var s := 0.8 + float((hsh >> 8) & 0xF) / 16.0 * 0.5
			var basis := Basis(Vector3.UP, float(hsh % 360)).scaled(Vector3(s, s, s))
			transforms.append(Transform3D(basis, Vector3(cx + jx, surface_y(cx, cy), cy + jz)))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = RecipeBuilder.build(tree_parts, palette, Color.WHITE)
	mm.instance_count = transforms.size()
	for k in transforms.size():
		mm.set_instance_transform(k, transforms[k])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	add_child(mmi)
