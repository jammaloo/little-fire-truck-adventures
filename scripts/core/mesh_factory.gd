class_name MeshFactory
extends RefCounted
## Procedural geometry + shared material cache.
##
## Every model in the game is built from these primitives so the whole world
## shares a small number of meshes and materials (good for modest hardware).
## The signature shape is `rounded_box()`: a subdivided cube projected onto a
## rounded-box surface, which gives the soft moulded-plastic silhouette the
## art direction asks for.

## Godot treats clockwise-wound triangles as front faces. If the world ever
## looks inside-out, flip this single constant.
const FRONT_IS_CW := true

static var _meshes: Dictionary = {}
static var _materials: Dictionary = {}


# ----------------------------------------------------------------------
# materials
# ----------------------------------------------------------------------

static func plastic(color: Color, roughness: float = 0.38, metallic: float = 0.0) -> StandardMaterial3D:
	var key := "p|%s|%.2f|%.2f" % [color.to_html(), roughness, metallic]
	if _materials.has(key):
		return _materials[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	m.metallic_specular = 0.55
	_materials[key] = m
	return m


static func plastic_unique(color: Color, roughness: float = 0.38, metallic: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	m.metallic_specular = 0.55
	return m


static func glow(color: Color, energy: float = 1.6, base: Color = Color(0.05, 0.05, 0.06)) -> StandardMaterial3D:
	var key := "g|%s|%.2f|%s" % [color.to_html(), energy, base.to_html()]
	if _materials.has(key):
		return _materials[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = base
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energy
	m.roughness = 0.3
	_materials[key] = m
	return m


static func glass(tint: Color = Color(0.62, 0.85, 0.98, 0.55)) -> StandardMaterial3D:
	var key := "gl|%s" % tint.to_html()
	if _materials.has(key):
		return _materials[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.05
	m.metallic = 0.1
	m.metallic_specular = 0.9
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_materials[key] = m
	return m


static func water() -> StandardMaterial3D:
	var key := "water"
	if _materials.has(key):
		return _materials[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.35, 0.72, 1.0, 0.72)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.05
	m.metallic = 0.1
	m.emission_enabled = true
	m.emission = Color(0.25, 0.6, 1.0)
	m.emission_energy_multiplier = 0.35
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	_materials[key] = m
	return m


static func bubble() -> StandardMaterial3D:
	var key := "bubble"
	if _materials.has(key):
		return _materials[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.85, 0.95, 1.0, 0.42)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.02
	m.metallic = 0.6
	m.metallic_specular = 1.0
	m.emission_enabled = true
	m.emission = Color(0.6, 0.85, 1.0)
	m.emission_energy_multiplier = 0.5
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_materials[key] = m
	return m


static func flat(color: Color, alpha: float = 1.0) -> StandardMaterial3D:
	var key := "f|%s|%.2f" % [color.to_html(), alpha]
	if _materials.has(key):
		return _materials[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(color.r, color.g, color.b, alpha)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA if alpha < 1.0 else BaseMaterial3D.TRANSPARENCY_DISABLED
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.no_depth_test = false
	_materials[key] = m
	return m


# ----------------------------------------------------------------------
# primitive meshes (cached)
# ----------------------------------------------------------------------

static func box(size: Vector3) -> BoxMesh:
	var key := "b|%.3f,%.3f,%.3f" % [size.x, size.y, size.z]
	if _meshes.has(key):
		return _meshes[key]
	var m := BoxMesh.new()
	m.size = size
	_meshes[key] = m
	return m


static func cylinder(radius: float, height: float, segments: int = 16, top_radius: float = -1.0) -> CylinderMesh:
	var tr := radius if top_radius < 0.0 else top_radius
	var key := "c|%.3f|%.3f|%.3f|%d" % [radius, tr, height, segments]
	if _meshes.has(key):
		return _meshes[key]
	var m := CylinderMesh.new()
	m.bottom_radius = radius
	m.top_radius = tr
	m.height = height
	m.radial_segments = segments
	m.rings = 1
	_meshes[key] = m
	return m


static func sphere(radius: float, segments: int = 16, rings: int = 8) -> SphereMesh:
	var key := "s|%.3f|%d|%d" % [radius, segments, rings]
	if _meshes.has(key):
		return _meshes[key]
	var m := SphereMesh.new()
	m.radius = radius
	m.height = radius * 2.0
	m.radial_segments = segments
	m.rings = rings
	_meshes[key] = m
	return m


static func capsule(radius: float, height: float, segments: int = 12) -> CapsuleMesh:
	var key := "cap|%.3f|%.3f|%d" % [radius, height, segments]
	if _meshes.has(key):
		return _meshes[key]
	var m := CapsuleMesh.new()
	m.radius = radius
	m.height = height
	m.radial_segments = segments
	m.rings = 4
	_meshes[key] = m
	return m


static func torus(inner: float, outer: float, rings: int = 20, ring_segments: int = 10) -> TorusMesh:
	var key := "t|%.3f|%.3f|%d|%d" % [inner, outer, rings, ring_segments]
	if _meshes.has(key):
		return _meshes[key]
	var m := TorusMesh.new()
	m.inner_radius = inner
	m.outer_radius = outer
	m.rings = rings
	m.ring_segments = ring_segments
	_meshes[key] = m
	return m


static func plane(size: Vector2) -> PlaneMesh:
	var key := "pl|%.3f,%.3f" % [size.x, size.y]
	if _meshes.has(key):
		return _meshes[key]
	var m := PlaneMesh.new()
	m.size = size
	_meshes[key] = m
	return m


static func quad(size: Vector2) -> QuadMesh:
	var key := "q|%.3f,%.3f" % [size.x, size.y]
	if _meshes.has(key):
		return _meshes[key]
	var m := QuadMesh.new()
	m.size = size
	_meshes[key] = m
	return m


# ----------------------------------------------------------------------
# rounded box
# ----------------------------------------------------------------------

static func rounded_box(size: Vector3, radius: float = 0.12, seg: int = 4) -> ArrayMesh:
	var key := "rb|%.3f,%.3f,%.3f|%.3f|%d" % [size.x, size.y, size.z, radius, seg]
	if _meshes.has(key):
		return _meshes[key]

	var half := size * 0.5
	var r: float = minf(radius, minf(half.x, minf(half.y, half.z)) * 0.98)
	var inner := half - Vector3(r, r, r)

	# face normal, tangent u, tangent v  (cross(u, v) == n)
	var faces := [
		[Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)],
		[Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1)],
		[Vector3(0, 1, 0), Vector3(0, 0, 1), Vector3(1, 0, 0)],
		[Vector3(0, -1, 0), Vector3(0, 0, -1), Vector3(1, 0, 0)],
		[Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0)],
		[Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)],
	]

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	for f in faces:
		var n: Vector3 = f[0]
		var u: Vector3 = f[1]
		var v: Vector3 = f[2]
		var hn := absf(half.dot(n))
		var hu := absf(half.dot(u))
		var hv := absf(half.dot(v))

		var grid: Array = []
		for i in range(seg + 1):
			var row: Array = []
			var s := -1.0 + 2.0 * float(i) / float(seg)
			for j in range(seg + 1):
				var t := -1.0 + 2.0 * float(j) / float(seg)
				var p := n * hn + u * (s * hu) + v * (t * hv)
				var q := Vector3(
					clampf(p.x, -inner.x, inner.x),
					clampf(p.y, -inner.y, inner.y),
					clampf(p.z, -inner.z, inner.z))
				var d := p - q
				var nrm: Vector3
				var sp: Vector3
				if d.length_squared() > 0.0000001:
					nrm = d.normalized()
					sp = q + nrm * r
				else:
					nrm = n
					sp = p
				row.append([sp, nrm])
			grid.append(row)

		for i in range(seg):
			for j in range(seg):
				var a: Array = grid[i][j]
				var b: Array = grid[i + 1][j]
				var c: Array = grid[i + 1][j + 1]
				var d2: Array = grid[i][j + 1]
				_tri(st, a, b, c, n)
				_tri(st, a, c, d2, n)

	var mesh := st.commit()
	_meshes[key] = mesh
	return mesh


static func _tri(st: SurfaceTool, a: Array, b: Array, c: Array, n: Vector3) -> void:
	var pa: Vector3 = a[0]
	var pb: Vector3 = b[0]
	var pc: Vector3 = c[0]
	var g := (pb - pa).cross(pc - pa)
	var want_positive := not FRONT_IS_CW
	if (g.dot(n) > 0.0) != want_positive:
		var tmp := b
		b = c
		c = tmp
	st.set_normal(a[1])
	st.add_vertex(a[0])
	st.set_normal(b[1])
	st.add_vertex(b[0])
	st.set_normal(c[1])
	st.add_vertex(c[0])


# ----------------------------------------------------------------------
# node helpers
# ----------------------------------------------------------------------

static func add(parent: Node, mesh: Mesh, mat: Material, pos: Vector3 = Vector3.ZERO,
		rot: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE, name: String = "") -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.scale = scl
	if name != "":
		mi.name = name
	parent.add_child(mi)
	return mi


static func rbox(parent: Node, size: Vector3, radius: float, mat: Material, pos: Vector3 = Vector3.ZERO,
		rot: Vector3 = Vector3.ZERO, seg: int = 4, name: String = "") -> MeshInstance3D:
	return add(parent, rounded_box(size, radius, seg), mat, pos, rot, Vector3.ONE, name)


static func clear_cache() -> void:
	_meshes.clear()
	_materials.clear()


# ----------------------------------------------------------------------
# soft blob shadows
# Godot 4.1's Compatibility renderer has no 3D shadow mapping, so every object
# gets a cheap soft contact shadow instead. It also reads beautifully as a
# miniature toy playset.
# ----------------------------------------------------------------------

static var _shadow_tex: ImageTexture = null


static func shadow_texture() -> ImageTexture:
	if _shadow_tex != null:
		return _shadow_tex
	var size := 64
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in range(size):
		for x in range(size):
			var dx := (float(x) + 0.5) / float(size) * 2.0 - 1.0
			var dy := (float(y) + 0.5) / float(size) * 2.0 - 1.0
			var d := sqrt(dx * dx + dy * dy)
			var a := clampf(1.0 - d, 0.0, 1.0)
			a = a * a * (3.0 - 2.0 * a)
			img.set_pixel(x, y, Color(1, 1, 1, a))
	_shadow_tex = ImageTexture.create_from_image(img)
	return _shadow_tex


static func shadow_material(strength: float = 0.30) -> StandardMaterial3D:
	var key := "sh|%.2f" % strength
	if _materials.has(key):
		return _materials[key]
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = shadow_texture()
	m.albedo_color = Color(0.06, 0.07, 0.12, strength)
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.disable_receive_shadows = true
	_materials[key] = m
	return m


static func blob_shadow(parent: Node, radius: float, pos: Vector3, strength: float = 0.30,
		stretch: Vector2 = Vector2.ONE) -> MeshInstance3D:
	var q := QuadMesh.new()
	q.size = Vector2(radius * 2.0 * stretch.x, radius * 2.0 * stretch.y)
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = shadow_material(strength)
	mi.rotation_degrees = Vector3(-90, 0, 0)
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


## Shared window glass. DayNightManager raises the emission at night so every
## window in the city lights up at once.
static func window_mat() -> StandardMaterial3D:
	var key := "window"
	if _materials.has(key):
		return _materials[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.52, 0.70, 0.86)
	m.roughness = 0.12
	m.metallic = 0.45
	m.emission_enabled = true
	m.emission = Color(1.0, 0.86, 0.58)
	m.emission_energy_multiplier = 0.0
	_materials[key] = m
	return m


## Shared street-lamp / lighthouse bulb material.
static func lamp_mat() -> StandardMaterial3D:
	var key := "lamp"
	if _materials.has(key):
		return _materials[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.98, 0.95, 0.85)
	m.roughness = 0.2
	m.emission_enabled = true
	m.emission = Color(1.0, 0.90, 0.62)
	m.emission_energy_multiplier = 0.15
	_materials[key] = m
	return m


static func dirty_window_mat() -> StandardMaterial3D:
	var key := "dirtywin"
	if _materials.has(key):
		return _materials[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.55, 0.52, 0.44)
	m.roughness = 0.85
	_materials[key] = m
	return m
