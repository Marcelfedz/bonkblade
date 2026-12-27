class_name Modelos
## Loads characters and props, and measures each attack animation: when the blade is fast (the hit window) and the arc it draws.
const BUCLES := ["Idle", "Idle_B", "Idle_Combat", "2H_Melee_Idle", "Running_A", "Running_B", "Running_C", "Walking_A", "Walking_B", "Walking_C", "Walking_D_Skeletons", "Walking_Backwards", "Running_Strafe_Left", "Running_Strafe_Right", "2H_Melee_Attack_Spinning", "Spellcasting", "Cheer", "Unarmed_Idle", "Blocking"]
static var _ventanas := {}
static var _mats := {}

static func mat(n: String) -> Material:
	if _mats.has(n): return _mats[n]
	var r: Material
	match n:
		"leaf": r = ShaderMaterial.new(); r.shader = load("res://shaders/hoja.gdshader")
		"prop": r = ShaderMaterial.new(); r.shader = load("res://shaders/hoja.gdshader"); r.set_shader_parameter("vaiven", 0.0)
		"water": r = ShaderMaterial.new(); r.shader = load("res://shaders/agua.gdshader"); r.set_shader_parameter("ruido", Fx.ruido); r.set_shader_parameter("ola", 0.6); r.set_shader_parameter("hondo", Color("1f6f92")); r.set_shader_parameter("claro", Color("5cc4dc"))
		"lago": r = ShaderMaterial.new(); r.shader = load("res://shaders/agua.gdshader"); r.set_shader_parameter("ruido", Fx.ruido); r.set_shader_parameter("orilla", 1.0)
		"lavalago": r = ShaderMaterial.new(); r.shader = load("res://shaders/lava_lago.gdshader"); r.set_shader_parameter("ruido", Fx.ruido); r.set_shader_parameter("celdas", Fx.celdas)
		"roca": r = ShaderMaterial.new(); r.shader = load("res://shaders/roca.gdshader"); r.set_shader_parameter("ruido", Fx.ruido); r.set_shader_parameter("celdas", Fx.celdas)
		"arena": r = ShaderMaterial.new(); r.shader = load("res://shaders/arena.gdshader"); r.set_shader_parameter("ruido", Fx.ruido)
		"vidrio": r = ShaderMaterial.new(); r.shader = load("res://shaders/vidrio.gdshader"); r.set_shader_parameter("ruido", Fx.ruido)
		"fondo": r = ShaderMaterial.new(); r.shader = load("res://shaders/fondo.gdshader"); r.set_shader_parameter("ruido", Fx.ruido); r.set_shader_parameter("celdas", Fx.celdas)
		"lava": r = lava()
		_:
			var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.roughness = 0.95; m.metallic_specular = 0.25
			if n == "glow": m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(1.25, 1.25, 1.25)
			if n == "crystal": m.roughness = 0.12; m.metallic_specular = 0.8; m.rim_enabled = true; m.rim = 1.0; m.emission_enabled = true; m.emission = Color(0.10, 0.16, 0.24)
			if n == "metal": m.metallic = 0.55; m.roughness = 0.24; m.metallic_specular = 0.9; m.rim_enabled = true; m.rim = 0.8; m.emission_enabled = true; m.emission = Color(0.22, 0.13, 0.02)
			if n == "solid": m.roughness = 0.6; m.metallic_specular = 0.45; m.rim_enabled = true; m.rim = 0.25
			r = m
	r.resource_name = n; _mats[n] = r; return r

const LAVAS := [[Color("ee5a10"), Color("ffcf60")], [Color("1f7fe0"), Color("a8f4ff")], [Color("c02a9a"), Color("7dffe0")], [Color("ee5a10"), Color("ffcf60")], [Color("e0306a"), Color("ffd860")], [Color("f04a10"), Color("ffc850")], [Color("e07a10"), Color("ffe08a")], [Color("1f7fe0"), Color("a8f4ff")], [Color("4a9a2a"), Color("c8ff6a")]]
static func lava() -> ShaderMaterial:
	var r := ShaderMaterial.new(); r.shader = load("res://shaders/lava.gdshader"); r.set_shader_parameter("ruido", Fx.ruido); r.set_shader_parameter("celdas", Fx.celdas); r.set_shader_parameter("c1", LAVAS[Partida.tema()][0]); r.set_shader_parameter("c2", LAVAS[Partida.tema()][1]); return r

static func materiales(m: Mesh) -> void:
	for i in m.get_surface_count():
		var o := m.surface_get_material(i); if o: m.surface_set_material(i, mat(o.resource_name))

static func personaje(nombre: String) -> Node3D:
	var n: Node3D = load("res://models/kaykit/%s.glb" % nombre).instantiate()
	var ap: AnimationPlayer = n.find_children("*", "AnimationPlayer", true, false)[0]
	var sk: Skeleton3D = n.find_children("*", "Skeleton3D", true, false)[0]
	var ms: Array = []
	for m in n.find_children("*", "MeshInstance3D", true, false):
		var s := String(m.name)
		if s.contains("Sword") or s.contains("Shield") or s.contains("Axe") or s.contains("Mug") or s.contains("Knife") or s.contains("Crossbow") or s.contains("Throwable") or s.contains("Staff") or s.contains("Wand") or s.contains("Spellbook"): m.visible = false; m.queue_free(); continue
		ms.append(m)
		if s.contains("Eyes") or s.contains("Jaw") or s.contains("Cloak"): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in m.mesh.get_surface_count():
			var o = m.mesh.surface_get_material(i)
			if o is StandardMaterial3D and not o.rim_enabled:
				o.rim_enabled = true; o.rim = 0.55; o.rim_tint = 0.4; o.roughness = 0.75; o.metallic = 0.0
				if String(o.resource_name) == "Glow": o.emission_enabled = true; o.emission = Color(0.45, 0.85, 1.0); o.emission_energy_multiplier = 2.4
	# Always: a character file dropped from memory comes back without its loops (legs froze after one stride).
	for a in ap.get_animation_list():
		if a in BUCLES: ap.get_animation(a).loop_mode = Animation.LOOP_LINEAR
	n.set_meta("mallas", ms); n.set_meta("ap", ap); n.set_meta("sk", sk)
	ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE
	return n

## Palette cells (row, column) of the 8x4 texture that hold each hero's clothes.
const ROPA := {"Knight": [[0, 3], [0, 7]], "Barbarian": [[1, 0], [1, 1], [2, 3]], "Mage": [[1, 0], [1, 1], [2, 3]], "Rogue": [[1, 0], [1, 1], [2, 5]]}
static var _tex := {}

static func _pinta(im: Image, celda: Array, c: Color) -> void:
	var w := im.get_width() / 8; var h := im.get_height() / 4; var x0: int = celda[1] * w; var y0: int = celda[0] * h
	for y in h:
		# Same vertical gradient as the original palette: light on top, dark below.
		var k := float(y) / h; var q := c.lightened(0.22 * (1.0 - k)).darkened(0.42 * k); im.fill_rect(Rect2i(x0, y0 + y, w, 1), q)

static func vestir(n: Node3D, look: Dictionary) -> void:
	var hero: String = look.heroe; var ms: Array = n.get_meta("mallas"); var clave := "%s|%s|%s|%s" % [hero, look.ropa, look.piel, look.pelo]; var base: StandardMaterial3D
	for m in ms: if String(m.name).ends_with("Body"): base = m.mesh.surface_get_material(0)
	if not _tex.has(clave):
		var im: Image = base.albedo_texture.get_image(); if im.is_compressed(): im.decompress()
		im.convert(Image.FORMAT_RGBA8); im.clear_mipmaps(); im.resize(256, 128, Image.INTERPOLATE_NEAREST)
		if int(look.ropa) >= 0: for c in ROPA[hero]: _pinta(im, c, Partida.COLORES[int(look.ropa)])
		if int(look.piel) >= 0: _pinta(im, [0, 0], Partida.PIELES[int(look.piel)])
		if int(look.pelo) >= 0: _pinta(im, [0, 1], Partida.PELOS[int(look.pelo)])
		var mt: StandardMaterial3D = base.duplicate(); mt.albedo_texture = ImageTexture.create_from_image(im); _tex[clave] = mt
	var tr: String = look.get("traje", "normal"); var tela: Material = _tex[clave]
	if tr != "normal":
		if not _tex.has("traje" + tr):
			var q := StandardMaterial3D.new(); q.rim_enabled = true
			if tr == "neon": var ns := ShaderMaterial.new(); ns.shader = load("res://shaders/neon.gdshader"); _tex["trajeneon"] = ns
			match tr:
				"sombra": q.albedo_color = Color("1c1830"); q.roughness = 0.5; q.rim = 1.0; q.rim_tint = 0.0; q.emission_enabled = true; q.emission = Color(0.05, 0.02, 0.12)
				"oro": q.albedo_color = Color("f2b632"); q.metallic = 0.5; q.roughness = 0.2; q.metallic_specular = 0.95; q.rim = 0.9; q.emission_enabled = true; q.emission = Color(0.28, 0.15, 0.01)
				"diamante": q.albedo_color = Color("8fe4ff"); q.metallic = 0.25; q.roughness = 0.04; q.metallic_specular = 1.0; q.rim = 1.0; q.rim_tint = 0.1; q.emission_enabled = true; q.emission = Color(0.1, 0.3, 0.42)
			if tr != "neon": _tex["traje" + tr] = q
		tela = _tex["traje" + tr]
	var propio: bool = look.cabeza == "propio"
	for m in ms:
		var s := String(m.name); m.material_override = _tex[clave] if s.ends_with("Head") else tela
		if s.contains("Helmet") or s.contains("Hat"): m.visible = propio
		if s.contains("Cape"):
			m.visible = look.espalda == "capa"
			if int(look.capa) >= 0: var cm: StandardMaterial3D = base.duplicate(); cm.albedo_texture = null; cm.albedo_color = Partida.COLORES[int(look.capa)]; cm.cull_mode = BaseMaterial3D.CULL_DISABLED; m.material_override = cm
	for q in [["head", "cab_", look.cabeza], ["chest", "esp_", look.espalda]]:
		if Fx.piezas.has(q[1] + q[2]): var b := hueso(n, q[0]); var p := pieza(q[1] + q[2]); b.add_child(p); ms.append(p)

static func maldito(n: Node3D, hero: String, tela: Color, piel: Color, ojos := Color("ff5ae0")) -> void:
	## A hero turned enemy: dark cloth, dead skin, burning eyes.
	var clave := "maldito" + hero + tela.to_html() + piel.to_html(); var ms: Array = n.get_meta("mallas"); var base: StandardMaterial3D
	for m in ms: if String(m.name).ends_with("Body"): base = m.mesh.surface_get_material(0)
	if not _tex.has(clave):
		var im: Image = base.albedo_texture.get_image(); if im.is_compressed(): im.decompress()
		im.convert(Image.FORMAT_RGBA8); im.clear_mipmaps(); im.resize(256, 128, Image.INTERPOLATE_NEAREST)
		for c in ROPA[hero] + [[1, 0], [1, 2]]: _pinta(im, c, tela)
		_pinta(im, [0, 0], piel); _pinta(im, [0, 1], Color("2c2838")); var mt: StandardMaterial3D = base.duplicate(); mt.albedo_texture = ImageTexture.create_from_image(im); _tex[clave] = mt
	for m in ms: m.material_override = _tex[clave]
	var b := hueso(n, "head")
	for s in [-1, 1]: var o := MeshInstance3D.new(); var q := SphereMesh.new(); q.radius = 0.085; q.height = 0.2; q.radial_segments = 8; q.rings = 4; o.mesh = q; o.material_override = Fx._solido(ojos, 1.3); o.position = Vector3(0.19 * s, 0.42, 0.47); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; b.add_child(o)

static func hueso(n: Node3D, nombre: String) -> BoneAttachment3D:
	var b := BoneAttachment3D.new(); n.get_meta("sk").add_child(b); b.bone_name = nombre; return b

static func tinte(n: Node3D, c: Color) -> void:
	for m in n.get_meta("mallas"):
		for i in m.mesh.get_surface_count():
			var o: Material = m.mesh.surface_get_material(i); var k := "%s|%s" % [o.get_instance_id(), c.to_html()]
			if not _tex.has(k): var t: StandardMaterial3D = o.duplicate(); t.albedo_color = c; _tex[k] = t
			m.set_surface_override_material(i, _tex[k])

static func mano(n: Node3D, lado := "r") -> BoneAttachment3D:
	var sk: Skeleton3D = n.get_meta("sk")
	var b := BoneAttachment3D.new(); sk.add_child(b)
	for i in sk.get_bone_count():
		var s := sk.get_bone_name(i).replace(".", "_")
		if s == "handslot_" + lado: b.bone_name = sk.get_bone_name(i)
	return b

static func pieza(nombre: String) -> MeshInstance3D:
	var m := MeshInstance3D.new(); m.mesh = Fx.piezas[nombre]; return m

## The slash of each swing: [side axis, lift of the front, radius, from, to (degrees, 0 = ahead)]. They follow the real path of the
## blade, but the plane is turned towards the camera: drawn exactly on the blade, a chop seen from behind is just a line.
const ARCOS := {
	"1H_Melee_Attack_Slice_Diagonal": [Vector2(1.0, 0.42), 0.30, 2.0, 88.0, -112.0], "1H_Melee_Attack_Slice_Horizontal": [Vector2(1.0, -0.16), 0.34, 2.05, 92.0, -118.0], "1H_Melee_Attack_Chop": [Vector2(-0.72, 0.70), 0.22, 2.15, 112.0, -34.0],
	"2H_Melee_Attack_Slice": [Vector2(1.0, 0.24), 0.32, 2.2, 104.0, -66.0], "2H_Melee_Attack_Chop": [Vector2(0.74, 0.67), 0.24, 2.3, 118.0, -34.0], "onda": [Vector2(1.0, 0.0), 0.22, 2.0, 78.0, -78.0]}

static func luna(q: Array) -> ArrayMesh:
	## Crescent: full width in the middle, sharp at both ends. UV.x runs along the swing, UV.y from the inside to the edge.
	var s := Vector3(q[0].x, q[0].y, 0).normalized(); var f := Vector3(0, sin(q[1]), cos(q[1])); var c := Vector3(0, 0.95, 0.1); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 56; var filas: Array = []
	for i in n + 1:
		var u := float(i) / n; var a := deg_to_rad(lerpf(q[3], q[4], u)); var d := f * cos(a) + s * sin(a); var ancho := 0.74 * pow(sin(PI * clampf(u, 0.0, 1.0)), 0.75); filas.append([c + d * float(q[2]) * (1.0 - ancho), c + d * float(q[2]), u])
	for i in n:
		var p: Array = filas[i]; var r: Array = filas[i + 1]
		for v in [[p[0], p[2], 0.0], [p[1], p[2], 1.0], [r[1], r[2], 1.0], [p[0], p[2], 0.0], [r[1], r[2], 1.0], [r[0], r[2], 0.0]]: st.set_uv(Vector2(v[1], v[2])); st.add_vertex(v[0])
	return st.commit()

static func medir(n: Node3D, anim: String, largo: float) -> Dictionary:
	## Steps the animation offline. Returns {a, b, pico, dur, malla}: hit window in seconds and the slash mesh in model space.
	var clave := "%s|%s|%.2f" % [n.name, anim, largo]
	if _ventanas.has(clave): return _ventanas[clave]
	var ap: AnimationPlayer = n.get_meta("ap"); var sk: Skeleton3D = n.get_meta("sk"); var hueso := -1
	for i in sk.get_bone_count(): if sk.get_bone_name(i).replace(".", "_") == "handslot_r": hueso = i
	var rel := Transform3D(); var p: Node = sk
	while p != n: rel = p.transform * rel; p = p.get_parent()
	var dur := ap.get_animation(anim).length; var N := 90; var base: PackedVector3Array = []; var punta: PackedVector3Array = []
	ap.play(anim, 0.0)
	for i in N + 1:
		ap.seek(dur * i / N, true); var t := rel * sk.get_bone_global_pose(hueso); base.append(t * Vector3(0, largo * 0.22, 0)); punta.append(t * Vector3(0, largo, 0))
	ap.stop()
	var v: PackedFloat32Array = [0.0]; var pico := 0.0; var ip := 0
	for i in range(1, N + 1):
		v.append(punta[i].distance_to(punta[i - 1]))
		if v[i] > pico and i < N * 0.85: pico = v[i]; ip = i
	var a := ip; var b := ip
	while a > 1 and v[a - 1] > pico * 0.3: a -= 1
	while b < N and v[b + 1 if b < N else b] > pico * 0.3: b += 1
	var malla: Mesh = luna(ARCOS[anim]) if ARCOS.has(anim) else null
	if malla == null:
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var k := maxi(1, b - a)
		var total := 0.0; var ac: PackedFloat32Array = [0.0]
		for i in range(a, b): total += punta[i].distance_to(punta[i + 1]); ac.append(total)
		for i in range(a, b):
			var u0 := ac[i - a] / maxf(total, 0.01); var u1 := ac[i - a + 1] / maxf(total, 0.01)
			for q in [[base[i], u0, 0.0], [punta[i], u0, 1.0], [punta[i + 1], u1, 1.0], [base[i], u0, 0.0], [punta[i + 1], u1, 1.0], [base[i + 1], u1, 0.0]]: st.set_uv(Vector2(q[1], q[2])); st.add_vertex(q[0])
		malla = st.commit()
	var r := {"a": dur * a / N, "b": dur * b / N, "pico": dur * ip / N, "dur": dur, "malla": malla}
	_ventanas[clave] = r; return r
