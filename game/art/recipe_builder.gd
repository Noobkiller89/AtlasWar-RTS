extends RefCounted
## Ensambla un modelo low-poly a partir de una receta de data/arte/recetas.json.
## Todas las piezas se funden en una sola malla con colores por vértice y normales planas.

const SEGMENTS := 6


static func build(parts: Array, palette: Dictionary, faction_color: Color) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for part: Dictionary in parts:
		var color := _color(part.get("color", "#ff00ff"), palette, faction_color)
		var arrays := _primitive(part).get_mesh_arrays()
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var t := _transform(part)
		# Variación ligera de tono por cara para que el facetado se lea sin texturas.
		for i in range(0, idx.size(), 3):
			var shade := 0.94 + 0.06 * float((i / 3) % 2)
			st.set_color(Color(color.r * shade, color.g * shade, color.b * shade))
			st.add_vertex(t * verts[idx[i]])
			st.add_vertex(t * verts[idx[i + 1]])
			st.add_vertex(t * verts[idx[i + 2]])
	st.generate_normals()
	var mesh := st.commit()
	mesh.surface_set_material(0, material())
	return mesh


static var _material: StandardMaterial3D


static func material() -> StandardMaterial3D:
	if _material == null:
		_material = StandardMaterial3D.new()
		_material.vertex_color_use_as_albedo = true
		_material.roughness = 1.0
	return _material


static func _primitive(part: Dictionary) -> PrimitiveMesh:
	var s: Array = part.get("tam", [1, 1, 1])
	match part["forma"]:
		"caja":
			var m := BoxMesh.new()
			m.size = Vector3(s[0], s[1], s[2])
			return m
		"cilindro":
			var m := CylinderMesh.new()
			m.top_radius = s[0] / 2.0
			m.bottom_radius = s[0] / 2.0
			m.height = s[1]
			m.radial_segments = SEGMENTS
			m.rings = 1
			return m
		"cono":
			var m := CylinderMesh.new()
			m.top_radius = 0.0
			m.bottom_radius = s[0] / 2.0
			m.height = s[1]
			m.radial_segments = SEGMENTS
			m.rings = 1
			return m
		"esfera":
			var m := SphereMesh.new()
			m.radius = s[0] / 2.0
			m.height = s[1]
			m.radial_segments = SEGMENTS
			m.rings = 3
			return m
		"prisma":
			var m := PrismMesh.new()
			m.size = Vector3(s[0], s[1], s[2])
			return m
	push_error("forma desconocida: " + str(part["forma"]))
	return BoxMesh.new()


static func _transform(part: Dictionary) -> Transform3D:
	var p: Array = part.get("pos", [0, 0, 0])
	var r: Array = part.get("rot", [0, 0, 0])
	var basis := Basis.from_euler(Vector3(deg_to_rad(r[0]), deg_to_rad(r[1]), deg_to_rad(r[2])))
	return Transform3D(basis, Vector3(p[0], p[1], p[2]))


static func _color(key: String, palette: Dictionary, faction_color: Color) -> Color:
	if key == "faccion":
		return faction_color
	if key == "faccion_osc":
		return faction_color.darkened(0.35)
	if palette.has(key):
		return Color(palette[key])
	return Color(key)
