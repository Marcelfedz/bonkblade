class_name Mundo
extends Node3D
## Islands, sky, clouds, bridges and barriers.
const TONOS := [[
	{"alto": Color("2f7fe0"), "medio": Color("72bdf2"), "bajo": Color("c4e4f8"), "sol": Color("ffeac2"), "e_sol": 1.12, "ang": Vector3(-48, -35, 0), "amb": Color("9dbdf0"), "e_amb": 0.52, "niebla": Color("b4d9f4"), "est": 0.0, "nl": Color("ffffff"), "ns": Color("b9cdec")},
	{"alto": Color("4a5fb8"), "medio": Color("f2a878"), "bajo": Color("ffe0ae"), "sol": Color("ffc987"), "e_sol": 1.4, "ang": Vector3(-26, -58, 0), "amb": Color("c9a6c8"), "e_amb": 0.6, "niebla": Color("f7c9a0"), "est": 0.12, "nl": Color("fff0d8"), "ns": Color("cf98ad")},
	{"alto": Color("120c30"), "medio": Color("53276a"), "bajo": Color("c8506a"), "sol": Color("ff9f86"), "e_sol": 1.15, "ang": Vector3(-33, -120, 0), "amb": Color("8a78c8"), "e_amb": 0.75, "niebla": Color("74386a"), "est": 1.0, "nl": Color("e58a94"), "ns": Color("4c2f6e")},
], [
	{"alto": Color("2b6cc8"), "medio": Color("8cc4ee"), "bajo": Color("d8ecf8"), "sol": Color("fff2dc"), "e_sol": 0.92, "ang": Vector3(-38, -35, 0), "amb": Color("8fb0ee"), "e_amb": 0.5, "niebla": Color("c4dcf2"), "est": 0.0, "nl": Color("ffffff"), "ns": Color("a8bfe8")},
	{"alto": Color("3a4a9c"), "medio": Color("d08cb4"), "bajo": Color("ffd0c0"), "sol": Color("ffb8a0"), "e_sol": 1.1, "ang": Vector3(-24, -58, 0), "amb": Color("8c96dc"), "e_amb": 0.6, "niebla": Color("dcb0cc"), "est": 0.2, "nl": Color("ffe4e0"), "ns": Color("9a88c4")},
	{"alto": Color("050a24"), "medio": Color("102c5c"), "bajo": Color("2f7a98"), "sol": Color("e6e4ff"), "e_sol": 0.95, "ang": Vector3(-42, -120, 0), "amb": Color("8c96cc"), "e_amb": 0.68, "niebla": Color("245a80"), "est": 1.0, "aur": 1.0, "nl": Color("7fb4d8"), "ns": Color("24406e")},
], [
	{"alto": Color("0e2248"), "medio": Color("1f6a78"), "bajo": Color("8fd0a0"), "sol": Color("ffe0a8"), "e_sol": 1.0, "ang": Vector3(-30, -35, 0), "amb": Color("70a8c0"), "e_amb": 0.7, "niebla": Color("5aa090"), "est": 0.5, "nl": Color("a8e0c0"), "ns": Color("2f6078")},
	{"alto": Color("140a34"), "medio": Color("5a2a88"), "bajo": Color("e088bc"), "sol": Color("ffb0e0"), "e_sol": 1.0, "ang": Vector3(-28, -58, 0), "amb": Color("9080dc"), "e_amb": 0.75, "niebla": Color("9a5aa4"), "est": 0.9, "nl": Color("e8a0d0"), "ns": Color("5a3a88")},
	{"alto": Color("060a26"), "medio": Color("123a5c"), "bajo": Color("2fa090"), "sol": Color("a0ffe0"), "e_sol": 0.9, "ang": Vector3(-40, -120, 0), "amb": Color("6a90d0"), "e_amb": 0.8, "niebla": Color("1f6a70"), "est": 1.0, "aur": 0.7, "nl": Color("70c8b8"), "ns": Color("1f3f68")},
], [
	{"alto": Color("0c1436"), "medio": Color("2c3f7c"), "bajo": Color("7f86b8"), "sol": Color("bccaff"), "e_sol": 0.95, "ang": Vector3(-40, -32, 0), "amb": Color("7682c4"), "e_amb": 0.72, "niebla": Color("4a5690"), "est": 0.9, "nl": Color("8c98cc"), "ns": Color("37406e"), "luna": 1.0},
	{"alto": Color("0c1030"), "medio": Color("33306e"), "bajo": Color("8a74a8"), "sol": Color("a8b4ff"), "e_sol": 0.6, "ang": Vector3(-46, -40, 0), "amb": Color("8c7cb4"), "e_amb": 0.78, "niebla": Color("4a3f70"), "est": 0.9, "nl": Color("8c88c0"), "ns": Color("37305e"), "luna": 1.0},
	{"alto": Color("120a20"), "medio": Color("4a1f3a"), "bajo": Color("c8603a"), "sol": Color("ffb48c"), "e_sol": 0.95, "ang": Vector3(-34, -150, 0), "amb": Color("8c6c9c"), "e_amb": 0.75, "niebla": Color("6a3448"), "est": 0.5, "nl": Color("c87a6a"), "ns": Color("40203c"), "luna": 0.0},
], [
	{"alto": Color("0e1040"), "medio": Color("4a2c8a"), "bajo": Color("e0708c"), "sol": Color("c8c0ff"), "e_sol": 0.8, "ang": Vector3(-38, -25, 0), "amb": Color("9078c8"), "e_amb": 0.8, "niebla": Color("5c3f86"), "est": 0.8, "nl": Color("b088cc"), "ns": Color("42306e"), "luna": 1.0},
	{"alto": Color("0a1040"), "medio": Color("2c3f94"), "bajo": Color("b070c0"), "sol": Color("c0ccff"), "e_sol": 0.8, "ang": Vector3(-42, -60, 0), "amb": Color("7c84d0"), "e_amb": 0.8, "niebla": Color("44488c"), "est": 1.0, "nl": Color("9c94d8"), "ns": Color("343a78"), "luna": 1.0},
	{"alto": Color("0c0a30"), "medio": Color("3c2270"), "bajo": Color("b04a88"), "sol": Color("ffd8b8"), "e_sol": 0.75, "ang": Vector3(-62, -120, 0), "amb": Color("a084b8"), "e_amb": 0.85, "niebla": Color("56306c"), "est": 1.0, "nl": Color("b080c0"), "ns": Color("44285e"), "luna": 1.0},
], [
	{"alto": Color("140e1c"), "medio": Color("2a1c2c"), "bajo": Color("4a3034"), "sol": Color("ffd8a0"), "e_sol": 0.62, "ang": Vector3(-74, -40, 0), "amb": Color("a08898"), "e_amb": 0.72, "niebla": Color("3a2a34"), "est": 0.0, "nl": Color("8a7aa8"), "ns": Color("3a3058")},
	{"alto": Color("0c1224"), "medio": Color("1c3048"), "bajo": Color("2c5068"), "sol": Color("bfe4ff"), "e_sol": 0.6, "ang": Vector3(-74, -40, 0), "amb": Color("8098c8"), "e_amb": 0.78, "niebla": Color("24405c"), "est": 0.0, "nl": Color("8a7aa8"), "ns": Color("3a3058")},
	{"alto": Color("1a1016"), "medio": Color("3a2020"), "bajo": Color("5c3426"), "sol": Color("ffcf98"), "e_sol": 0.68, "ang": Vector3(-74, -40, 0), "amb": Color("b08c84"), "e_amb": 0.75, "niebla": Color("4a2c26"), "est": 0.0, "nl": Color("8a7aa8"), "ns": Color("3a3058")},
	{"alto": Color("0e1a1a"), "medio": Color("24382e"), "bajo": Color("3c5a40"), "sol": Color("e0ffc8"), "e_sol": 0.62, "ang": Vector3(-74, -40, 0), "amb": Color("88a890"), "e_amb": 0.76, "niebla": Color("2a4034"), "est": 0.0, "nl": Color("8a7aa8"), "ns": Color("3a3058")},
	{"alto": Color("180e28"), "medio": Color("342050"), "bajo": Color("5a3878"), "sol": Color("e4c8ff"), "e_sol": 0.62, "ang": Vector3(-74, -40, 0), "amb": Color("9c84c8"), "e_amb": 0.8, "niebla": Color("3a2858"), "est": 0.0, "nl": Color("8a7aa8"), "ns": Color("3a3058")},
	{"alto": Color("200a14"), "medio": Color("481a28"), "bajo": Color("7c3038"), "sol": Color("ffb8a0"), "e_sol": 0.68, "ang": Vector3(-74, -40, 0), "amb": Color("b8848c"), "e_amb": 0.8, "niebla": Color("521e2a"), "est": 0.0, "nl": Color("8a7aa8"), "ns": Color("3a3058")},
], [
	{"alto": Color("3a78c8"), "medio": Color("f0b878"), "bajo": Color("ffe2a8"), "sol": Color("ffd89a"), "e_sol": 1.32, "ang": Vector3(-34, 38, 0), "amb": Color("c8a8b0"), "e_amb": 0.62, "niebla": Color("f4cf9a"), "est": 0.0, "nl": Color("fff2dc"), "ns": Color("e0a890")},
	{"alto": Color("3a2c5c"), "medio": Color("a85a4a"), "bajo": Color("f0a860"), "sol": Color("ffc07a"), "e_sol": 0.9, "ang": Vector3(-58, 34, 0), "amb": Color("b08a80"), "e_amb": 0.68, "niebla": Color("8a5a50"), "est": 0.3, "nl": Color("e0a890"), "ns": Color("7a4a5a")},
	{"alto": Color("1c1440"), "medio": Color("4a2a68"), "bajo": Color("a85a78"), "sol": Color("e8b0c8"), "e_sol": 0.72, "ang": Vector3(-62, 30, 0), "amb": Color("8a78b0"), "e_amb": 0.78, "niebla": Color("4c3260"), "est": 1.0, "nl": Color("a07898"), "ns": Color("402a58")},
	{"alto": Color("060a28"), "medio": Color("182a68"), "bajo": Color("3a5a98"), "sol": Color("c0d0ff"), "e_sol": 0.95, "ang": Vector3(-52, 26, 0), "amb": Color("7484c8"), "e_amb": 0.78, "niebla": Color("28407c"), "est": 1.0, "nl": Color("8c98cc"), "ns": Color("37406e"), "luna": 1.0, "aur": 0.35},
], [
	{"alto": Color("0f6a9a"), "medio": Color("1a7ea8"), "bajo": Color("0c4a78"), "sol": Color("d8fbff"), "e_sol": 0.95, "ang": Vector3(-68, 30, 0), "amb": Color("78b8d8"), "e_amb": 0.72, "niebla": Color("14648c"), "est": 0.0, "nl": Color("bfeaff"), "ns": Color("4a90b8")},
	{"alto": Color("1c4a94"), "medio": Color("2f5ea8"), "bajo": Color("1a3470"), "sol": Color("e0dcff"), "e_sol": 0.85, "ang": Vector3(-66, 20, 0), "amb": Color("8a98dc"), "e_amb": 0.76, "niebla": Color("284e90"), "est": 0.0, "nl": Color("bfcaff"), "ns": Color("4a60b0")},
	{"alto": Color("0f5a78"), "medio": Color("1d7a84"), "bajo": Color("0a4252"), "sol": Color("fff0c8"), "e_sol": 0.85, "ang": Vector3(-64, 36, 0), "amb": Color("7ab8b8"), "e_amb": 0.74, "niebla": Color("125a68"), "est": 0.0, "nl": Color("c8f4e8"), "ns": Color("3a8a88")},
	{"alto": Color("0a1a50"), "medio": Color("1a2f7c"), "bajo": Color("34206a"), "sol": Color("c8d8ff"), "e_sol": 0.85, "ang": Vector3(-70, 24, 0), "amb": Color("7c84d8"), "e_amb": 0.8, "niebla": Color("20286c"), "est": 0.0, "nl": Color("a8b0ff"), "ns": Color("3a3a8c")},
], [
	{"alto": Color("0a1230"), "medio": Color("23386a"), "bajo": Color("7a8cb0"), "sol": Color("c4d4ff"), "e_sol": 0.95, "ang": Vector3(-38, -28, 0), "amb": Color("7488c4"), "e_amb": 0.72, "niebla": Color("42587c"), "est": 1.0, "nl": Color("8c98cc"), "ns": Color("37406e"), "luna": 1.0},
	{"alto": Color("1a0c30"), "medio": Color("4a2458"), "bajo": Color("b0607a"), "sol": Color("ffc4c0"), "e_sol": 0.9, "ang": Vector3(-34, -28, 0), "amb": Color("9478b8"), "e_amb": 0.74, "niebla": Color("5a3a60"), "est": 1.0, "nl": Color("b07a9a"), "ns": Color("402a58"), "luna": 1.0},
]]
## Light over the lava lake: blends in while the hero crosses it.
const LAVA := {"alto": Color("1c0c12"), "medio": Color("2a1216"), "bajo": Color("3a181a"), "sol": Color("ffb890"), "e_sol": 0.75, "amb": Color("c08078"), "e_amb": 0.85, "niebla": Color("5a2420"), "nl": Color("8a7aa8"), "ns": Color("3a3058")}
const HIERBA := [[[Color("4f9a3a"), Color("c4ea72")], [Color("b0762c"), Color("ffd877")], [Color("b0762c"), Color("ffd877")]], [[Color("8fb0d0"), Color("f4fbff")], [Color("7a9ccc"), Color("dcecff")], [Color("7a9ccc"), Color("dcecff")]], [[Color("1f6a60"), Color("7dffc8")], [Color("4a2f80"), Color("f09aff")], [Color("174a5c"), Color("5fe8e0")]]]
const FLORES_NOCHE := [Color("9ab8ff"), Color("e8e4ff"), Color("c08aff"), Color("8affc0")]
const FLORES := [[Color("ffffff"), Color("ff8fb8"), Color("ffe066"), Color("a98bff")], [Color("ffffff"), Color("a8dcff"), Color("c8b8ff"), Color("ffffff")], [Color("7dffe0"), Color("ff9ae0"), Color("b9a0ff"), Color("ffe08a")], [Color("ff6f4e"), Color("fff0d0"), Color("ffb03a"), Color("e04a5a")]]
var islas: Array[Dictionary] = []
var m := 0                   # theme: 0-2 islands, 3 castle, 4 fair, 5 mine, 6 survival moor
var mapa := 0
var giran: Array = []
var noria: Node3D
var cabinas: Array = []
var vagones: Array = []
var via: PackedVector3Array = []
var t_via := 0.0
var t_fuegos := 3.0
var clima: GPUParticles3D
var portal: Node3D
var puentes: Array[Dictionary] = []
var pk := 1                  # which passage is the parkour
var ult := 2                 # last zone
var barreras: Array[MeshInstance3D] = []
var env: Environment
var cielo: ShaderMaterial
var sol: DirectionalLight3D
var nube_mat: ShaderMaterial
var tono := 0.0
var tono_meta := 0.0
var calor := 0.0
var cav := {}                # lava cavern: shape, falls, grotto
var cortina: Array[ShaderMaterial] = []   # the fall that hides the grotto
var brasas: GPUParticles3D
var calor_meta := 0.0
var losa: Mesh
var campanas: Array[Node3D] = []
var luces: Array[OmniLight3D] = []

func _ready() -> void:
	m = Partida.tema(); mapa = int(Partida.d.mundo); ult = Partida.zonas() - 1; for i in ult: if Partida.paso(i) == "parkour": pk = i
	Sfx.mapa(mapa); var lv: ShaderMaterial = Modelos.mat("lava"); lv.set_shader_parameter("c1", Modelos.LAVAS[m][0]); lv.set_shader_parameter("c2", Modelos.LAVAS[m][1]); lv.set_shader_parameter("escala", 0.05 if mapa == 3 else 0.12); _ambiente(); _cargar(); _decorado(); _clima()

func _ambiente() -> void:
	cielo = ShaderMaterial.new(); cielo.shader = load("res://shaders/cielo.gdshader"); cielo.set_shader_parameter("ruido", Fx.ruido)
	var s := Sky.new(); s.sky_material = cielo; s.radiance_size = Sky.RADIANCE_SIZE_64; s.process_mode = Sky.PROCESS_MODE_QUALITY
	env = Environment.new(); env.background_mode = Environment.BG_SKY; env.sky = s; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC; env.tonemap_white = 1.6; env.glow_enabled = true; env.glow_intensity = 0.55; env.glow_bloom = 0.04; env.glow_hdr_threshold = 1.05; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.fog_enabled = true; env.fog_mode = Environment.FOG_MODE_DEPTH; env.fog_depth_begin = 75.0; env.fog_depth_end = 400.0; env.fog_density = 0.6; env.fog_sky_affect = 0.0; env.fog_height = -14.0; env.fog_height_density = 0.05
	env.adjustment_enabled = true; env.adjustment_saturation = 1.12; env.adjustment_contrast = 1.04
	var w := WorldEnvironment.new(); w.environment = env; add_child(w)
	sol = DirectionalLight3D.new(); sol.shadow_enabled = true; sol.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS; sol.directional_shadow_max_distance = 52.0; sol.shadow_blur = 1.2; sol.shadow_bias = 0.05; sol.shadow_normal_bias = 1.2; add_child(sol)

func aplicar(x: float) -> void:
	var i := clampi(int(floor(x)), 0, TONOS[m].size() - 2); var k := clampf(x - i, 0, 1); var a: Dictionary = TONOS[m][i]; var b: Dictionary = TONOS[m][i + 1]
	var c := func(n: String) -> Color: return a[n].lerp(b[n], k).lerp(LAVA[n], calor)
	for p in [["alto", "alto"], ["medio", "medio"], ["bajo", "bajo"], ["sol_c", "sol"]]: cielo.set_shader_parameter(p[0], c.call(p[1]))
	cielo.set_shader_parameter("estrellas", lerpf(a.est, b.est, k)); cielo.set_shader_parameter("luna", lerpf(a.get("luna", 0.0), b.get("luna", 0.0), k)); cielo.set_shader_parameter("aurora", lerpf(a.get("aur", 0.0), b.get("aur", 0.0), k)); sol.light_color = c.call("sol"); sol.light_energy = lerpf(lerpf(a.e_sol, b.e_sol, k), LAVA.e_sol, calor); sol.rotation_degrees = a.ang.lerp(b.ang, k)
	env.ambient_light_color = c.call("amb"); env.ambient_light_energy = lerpf(lerpf(a.e_amb, b.e_amb, k), LAVA.e_amb, calor); env.fog_light_color = c.call("niebla")
	for q in ["water", "lago"]: Modelos.mat(q).set_shader_parameter("cielo", c.call("bajo").lerp(c.call("medio"), 0.4))
	nube_mat.set_shader_parameter("luz", c.call("nl")); nube_mat.set_shader_parameter("sombra", c.call("ns")); nube_mat.set_shader_parameter("lejos", c.call("niebla")); nube_mat.set_shader_parameter("sol", sol.basis.z)

func _process(dt: float) -> void:
	if absf(tono - tono_meta) > 0.001 or calor != calor_meta: tono = move_toward(tono, tono_meta, dt * 0.4); calor = move_toward(calor, calor_meta, dt * 0.8); aplicar(tono)
	if mapa == 2: _anima_feria(dt)
	if mapa == 5: _nadan()

func _cargar() -> void:
	var pre: String = ["", "m2_", "m3_", "cas", "fer", "min", "pir", "mar", "sup"][m]
	for i in ult + 1:
		var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://models/%s%d.json" % [pre + ("isla" if m < 3 else ""), i + 1]))
		var c := Vector3(j.centro[0], j.centro[1], j.centro[2]); var n := Node3D.new(); n.position = c; add_child(n)
		var esc: Node3D = load("res://models/%s%d.glb" % [pre + ("isla" if m < 3 else ""), i + 1]).instantiate(); n.add_child(esc)
		var suelo: PackedVector3Array = []
		for x in esc.find_children("*", "MeshInstance3D", true, false):
			var m: MeshInstance3D = x
			for q in m.mesh.get_surface_count():
				var o: Material = m.mesh.surface_get_material(q)
				if o and (o.resource_name == "ground" or (o.resource_name == "lava")):
					var arr: Array = m.mesh.surface_get_arrays(q)
					if arr[Mesh.ARRAY_INDEX]:
						for ix in arr[Mesh.ARRAY_INDEX]: suelo.append(arr[Mesh.ARRAY_VERTEX][ix])
					else: suelo.append_array(arr[Mesh.ARRAY_VERTEX])
			Modelos.materiales(m.mesh)
			if mapa == 0 and i == 2: _volcan(m, c)
			if String(m.name).begins_with("campana"): m.queue_free()
			else: m.extra_cull_margin = 2.0
			if String(m.name).begins_with("techo") or String(m.name).begins_with("suelo_"): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var cuerpo := StaticBody3D.new(); n.add_child(cuerpo); var cs := CollisionShape3D.new(); var sh := ConcavePolygonShape3D.new(); sh.backface_collision = true; sh.set_faces(suelo); cs.shape = sh; cuerpo.add_child(cs)
		for q in j.col:
			var k := CollisionShape3D.new(); var y := CylinderShape3D.new(); y.radius = q[3]; y.height = q[4] + 1.0; k.shape = y; k.position = Vector3(q[0], q[4] * 0.5, q[2]); cuerpo.add_child(k)
		var borde: Array = j.borde; var f := Vector3(j.forja[0], j.forja[1], j.forja[2]); var b := Vector3(j.campana[0], j.campana[1], j.campana[2])
		var ob: Array = []; for q in j.col: ob.append({"x": c.x + float(q[0]), "z": c.z + float(q[2]), "r": float(q[3])})
		islas.append({"obst": ob, "c": c, "R": float(j.R), "borde": borde, "forja": c + f, "forja_dir": Vector3(-f.x, 0, -f.z).normalized(), "campana": c + b - Vector3(0, 2.85, 0), "nodo": n, "vias": j.get("vias", []).map(func(q): return [c + Vector3(q[0][0], q[0][1], q[0][2]), c + Vector3(q[1][0], q[1][1], q[1][2])])})
		var cam := MeshInstance3D.new(); cam.mesh = _malla("res://models/isla1.glb", "campana"); cam.position = b; n.add_child(cam); campanas.append(cam)
		var l := OmniLight3D.new(); l.position = f + Vector3(f.x, 0, f.z).normalized() * 0.7 + Vector3(0, 1.6, 0); l.light_color = Color("ff9a45"); l.omni_range = 7.0; l.light_energy = 2.2; n.add_child(l); luces.append(l)
		for q in j.get("luces", []):
			var o := OmniLight3D.new(); o.position = Vector3(q[0], q[1], q[2]); o.light_color = Color(String(q[3])); o.omni_range = q[4]; o.light_energy = 2.0; o.omni_attenuation = 1.3; o.light_specular = 0.2; o.distance_fade_enabled = true; o.distance_fade_begin = 55.0; o.distance_fade_length = 12.0; n.add_child(o)
		for q in j.get("haces", []):
			# Shafts of light coming down into the halls.
			var h := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = q[3] * 0.6; cm.bottom_radius = q[3]; cm.height = 24.0; cm.cap_top = false; cm.cap_bottom = false; h.mesh = cm; h.position = Vector3(q[0], q[1] + 12.0, q[2]); h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var hs := ShaderMaterial.new(); hs.shader = load("res://shaders/haz.gdshader"); hs.set_shader_parameter("color", Color("ffe2b0") if i < 2 else Color("b0c0ff")); hs.set_shader_parameter("fuerza", 0.10); h.material_override = hs; n.add_child(h)
		if j.has("cartel"):
			for s in [0, 1]: var l3 := Label3D.new(); l3.text = "FUNFEAR"; l3.font = Fx.fuente; l3.font_size = 150; l3.pixel_size = 0.0115; l3.outline_size = 22; l3.modulate = Color(1.3, 1.1, 0.5); l3.outline_modulate = Color("5a1a48"); l3.position = Vector3(j.cartel[0], j.cartel[1], j.cartel[2] - (0.0 if s == 0 else -1.05)); l3.rotation.y = PI if s == 0 else 0.0; n.add_child(l3)
		if not j.hierba.is_empty(): _hierba(n, j, i)
	if mapa > 0: _pasos(); return
	losa = _malla("res://models/decor.glb", "losa")
	for i in 2:
		var a: Vector3 = islas[i].c; var b: Vector3 = islas[i + 1].c; var d := Vector3(b.x - a.x, 0, b.z - a.z).normalized()
		var p0 := a + d * (float(islas[i].R) - 0.7); var p1 := b - d * (float(islas[i + 1].R) - 0.7)
		var ini := p0; if i == 1: p0 = p1 - d * 15.0      # only the last stretch: the rest is parkour
		var cu := StaticBody3D.new(); add_child(cu); var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(3.2, 0.4, p0.distance_to(p1) + 1.4); cs.shape = bx; cs.disabled = i == 0; cu.add_child(cs); cu.look_at_from_position((p0 + p1) / 2 - Vector3(0, 0.2, 0), p1 - Vector3(0, 0.2, 0))
		var N := int(p0.distance_to(p1) / 1.55) ; var ls: Array[MeshInstance3D] = []
		for k in N:
			var m := MeshInstance3D.new(); m.mesh = losa; add_child(m); var pos := p0.lerp(p1, (k + 0.5) / N); m.look_at_from_position(pos, pos + d); m.rotate_object_local(Vector3.UP, 0.12 * sin(k * 2.7)); m.scale = Vector3.ONE * (1.0 + 0.1 * sin(k * 1.9)); m.set_meta("y", pos.y + 0.02); m.visible = i == 1; ls.append(m)
		puentes.append({"a": ini, "b": p1, "d": d, "losas": ls, "col": cs, "hecho": false, "llega": p0 - d * 2.8 + Vector3(0, 0.3, 0)})
		for q in [ini + d * 0.3, p1 - d * 0.3]: _barrera(q, d)

func _barrera(q: Vector3, d: Vector3) -> void:
			var v := MeshInstance3D.new(); var pl := QuadMesh.new(); pl.size = Vector2(6.0, 4.2); v.mesh = pl; v.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var sm := ShaderMaterial.new(); sm.shader = Fx.sh.barrera; sm.set_shader_parameter("ruido", Fx.ruido); v.material_override = sm; add_child(v); v.look_at_from_position(q + Vector3(0, 1.9, 0), q + Vector3(0, 1.9, 0) + d); v.visible = false; barreras.append(v)

func _volcan(x: MeshInstance3D, c: Vector3) -> void:
	for q in x.mesh.get_surface_count():
		var n: String = x.mesh.surface_get_material(q).resource_name; if not n in ["ground", "lava"]: continue
		var r := ShaderMaterial.new(); r.shader = load("res://shaders/suelo_lava.gdshader"); r.set_shader_parameter("ruido", Fx.ruido); r.set_shader_parameter("celdas", Fx.celdas); r.set_shader_parameter("c1", Modelos.LAVAS[m][0]); r.set_shader_parameter("c2", Modelos.LAVAS[m][1]); r.set_shader_parameter("fijo", n == "lava"); r.set_shader_parameter("roca", [Color("4a3448"), Color("6f86a8"), Color("2c3f58")][m]); r.set_shader_parameter("centro", Vector2(c.x, c.z)); x.set_surface_override_material(q, r)

func _pasos() -> void:
	## Castle and fair: zones joined by a passage with a gate that opens.
	var ruta: String = ["", "res://models/cas_mundo.glb", "res://models/fer_mundo.glb", "res://models/min_mundo.glb", "res://models/pir_mundo.glb", "res://models/mar_mundo.glb", "res://models/sup_mundo.glb"][mapa]; var e := MeshInstance3D.new(); e.mesh = _malla(ruta, "entorno"); e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(e); e.set_meta("solido", true)
	for i in ult:
		var a: Vector3 = islas[i].c; var b: Vector3 = islas[i + 1].c; var d := Vector3(b.x - a.x, 0, b.z - a.z).normalized(); var p0 := a + d * (radio(i, d) - 0.7); var p1 := b - d * (radio(i + 1, -d) - 0.7)
		var ps := MeshInstance3D.new(); ps.mesh = _malla(ruta, "paso%d" % (i + 1)); add_child(ps); var cu := StaticBody3D.new(); add_child(cu); var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); var pe := b - d * (radio(i + 1, -d) + 0.05); var de := pe - d * (14.0 if mapa == 2 else 10.0) if i == pk else p0; bx.size = Vector3(5.4, 0.4, de.distance_to(pe) + 0.5); cs.shape = bx; cu.add_child(cs); cu.look_at_from_position((de + pe) / 2 - Vector3(0, 0.17, 0), pe - Vector3(0, 0.17, 0))
		var g := Node3D.new(); add_child(g); g.position = p0 + d * 1.35; g.rotation.y = atan2(-d.x, -d.z); var hojas: Array = []
		for n in (["reja"] if i == 0 or mapa >= 3 else ["puerta_i", "puerta_d"]):
			var h := MeshInstance3D.new(); h.mesh = _malla(ruta, n); g.add_child(h); hojas.append(h)
			if n != "reja": h.position.x = -2.35 if n == "puerta_i" else 2.35
		puentes.append({"a": p0, "b": p1, "d": d, "losas": [], "col": cs, "hecho": false, "hojas": hojas, "llega": de - d * 2.6 + Vector3(0, 0.35, 0)}); _barrera(p0 + d * 0.3, d); _barrera(p1 - d * 0.3, d)
	if mapa == 2: _feria(ruta)
	if mapa == 4: _desierto(ruta)
	if mapa == 5: _marino(ruta)
	if mapa == 3: env.background_mode = Environment.BG_COLOR; env.background_color = Color("0b060b"); _caverna(ruta)

var peces: Array = []        # schools of fish: {mm, c, r, v, y, n}
func _marino(ruta: String) -> void:
	## Glass domes, light dancing on every floor, a drowned city outside and fish that go round it.
	env.fog_depth_begin = 34.0; env.fog_depth_end = 230.0; env.fog_density = 1.0; env.fog_sky_affect = 0.55; var fm: Material = Modelos.mat("fondo")
	for q in ["fondo", "pie_mar1", "pie_mar2", "pie_mar3", "pie_mar4"]: var x := MeshInstance3D.new(); x.mesh = _malla(ruta, q); x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(x); x.material_override = fm if q == "fondo" else null; x.set_meta("solido" if q != "fondo" else "blando", true)
	for x in get_children(): if x is MeshInstance3D and x.mesh: for q in x.mesh.get_surface_count(): var o: Material = x.mesh.surface_get_material(q); if o and o.resource_name in ["ground", "solid"]: x.set_surface_override_material(q, fm)
	for i in islas.size():
		for x in islas[i].nodo.find_children("isla*", "MeshInstance3D", true, false): for q in x.mesh.get_surface_count(): if x.mesh.surface_get_material(q).resource_name == "ground": x.set_surface_override_material(q, fm)
		var R := float(islas[i].R) + 3.4; var s := SphereMesh.new(); s.radius = R; s.height = R; s.is_hemisphere = true; s.radial_segments = 48; s.rings = 18; var d := MeshInstance3D.new(); d.mesh = s; var vm: ShaderMaterial = Modelos.mat("vidrio").duplicate(); vm.set_shader_parameter("cupula", 1.0); d.material_override = vm; d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; d.position = islas[i].c - Vector3(0, 0.4, 0); d.scale.y = 0.82; add_child(d)
	var r := RandomNumberGenerator.new(); r.seed = 8; var cs := [Color("ffb84a"), Color("ff7a9a"), Color("8ff0ff"), Color("d8a0ff"), Color("fff0a0")]
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); for t in [[Vector3(0, 0, 0.6), Vector3(0.16, 0.0, 0.05), Vector3(0, 0.26, 0.0)], [Vector3(0, 0, 0.6), Vector3(0, 0.26, 0.0), Vector3(-0.16, 0, 0.05)], [Vector3(0, 0, 0.6), Vector3(0, -0.24, 0), Vector3(0.16, 0, 0.05)], [Vector3(0, 0, 0.6), Vector3(-0.16, 0, 0.05), Vector3(0, -0.24, 0)], [Vector3(0.16, 0, 0.05), Vector3(0, 0, -0.5), Vector3(0, 0.26, 0)], [Vector3(-0.16, 0, 0.05), Vector3(0, 0.26, 0), Vector3(0, 0, -0.5)], [Vector3(0.16, 0, 0.05), Vector3(0, -0.24, 0), Vector3(0, 0, -0.5)], [Vector3(-0.16, 0, 0.05), Vector3(0, 0, -0.5), Vector3(0, -0.24, 0)], [Vector3(0, 0, -0.42), Vector3(0, 0.26, -0.85), Vector3(0, -0.26, -0.85)]]: for v in t: st.add_vertex(v)
	st.generate_normals(); var malla := st.commit(); var mt := StandardMaterial3D.new(); mt.vertex_color_use_as_albedo = true; mt.cull_mode = BaseMaterial3D.CULL_DISABLED; mt.roughness = 0.4; mt.emission_enabled = true; mt.emission = Color(0.08, 0.1, 0.12)
	for i in 11:
		var n := r.randi_range(22, 46); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = malla; mm.instance_count = n; var off: Array = []; for k in n: mm.set_instance_color(k, cs[i % 5].lerp(Color.WHITE, r.randf() * 0.3).srgb_to_linear()); off.append(Vector3(r.randfn() * 1.7, r.randfn() * 1.0, r.randfn() * 3.2))
		var x := MultiMeshInstance3D.new(); x.multimesh = mm; x.material_override = mt; x.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; x.custom_aabb = AABB(Vector3(-90, -20, -90), Vector3(180, 40, 180)); var ce: Vector3 = islas[i % 4].c if i < 7 else Vector3(30.0 - 20.0 * (i - 7), 0, -170.0 - 14.0 * (i - 7)); x.position = ce; add_child(x); peces.append({"mm": mm, "o": off, "r": (float(islas[i % 4].R) + r.randf_range(9, 20) if i < 7 else r.randf_range(26, 50)), "v": r.randf_range(0.05, 0.12) * (1 if i % 2 == 0 else -1), "y": r.randf_range(2, 14), "f": r.randf() * TAU, "e": r.randf_range(0.8, 1.7)})

func _nadan() -> void:
	if DisplayServer.get_name() == "headless": return
	var t := Time.get_ticks_msec() * 0.001; var par := Engine.get_process_frames() % 2
	for z in peces.size():
		if z % 2 != par: continue      # half of the schools each frame
		var q: Dictionary = peces[z]
		var a: float = q.f + t * q.v; var s := signf(q.v); var c := Vector3(cos(a) * q.r, q.y + sin(t * 0.3 + q.f) * 2.0, sin(a) * q.r); var d := Vector3(-sin(a), 0.08 * cos(t * 0.3 + q.f), cos(a)) * s; var b := Basis.looking_at(-d, Vector3.UP)
		for k in q.o.size(): var o: Vector3 = q.o[k]; q.mm.set_instance_transform(k, Transform3D((b * Basis(Vector3.UP, 0.28 * sin(t * 9.0 + k * 1.7))).scaled(Vector3.ONE * q.e), c + b * (o + Vector3(0.3 * sin(t * 1.3 + k), 0.2 * cos(t * 1.1 + k * 2.0), 0))))

func _desierto(ruta: String) -> void:
	## Dunes outside, and inside the pyramid a well with a slow whirlpool of sand at the bottom.
	var w := MeshInstance3D.new(); w.mesh = _malla(ruta, "dunas"); w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(w)
	for x in islas[0].nodo.find_children("isla*", "MeshInstance3D", true, false): for q in x.mesh.get_surface_count(): if x.mesh.surface_get_material(q).resource_name == "ground": x.set_surface_override_material(q, Modelos.mat("arena"))
	var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://models/pir_mundo.json")); var f: Array = j.foso; var s := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(f[3], f[4]) * 2.4; s.mesh = pm; var sm: ShaderMaterial = Modelos.mat("arena").duplicate(); sm.set_shader_parameter("flujo", 1.0); sm.set_shader_parameter("tinte", Color("c89858")); sm.set_shader_parameter("centro", Vector2(f[0], f[2])); s.material_override = sm; s.position = Vector3(f[0], f[1] + 1.0, f[2]); s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(s)
	for q in j.caidas:
		var p := Vector3(q[0], q[1], q[2]); var n := Vector3(cos(q[3]), 0, -sin(q[3])); var l := n.cross(Vector3.UP); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var F := 16; var C := 6; var alto: float = p.y - float(f[1])
		for i in F + 1: for k in C + 1: var v := alto * i / F; var u := float(k) / C; st.set_uv(Vector2(u, v)); st.set_normal(n); st.add_vertex(p + n * (-0.5 + 2.6 * (1.0 - exp(-v * 0.35)) + 0.7 * sin(u * PI)) + l * (u - 0.5) * float(q[4]) * (1.0 + 0.015 * v) - Vector3(0, v, 0))
		for i in F: for k in C: var a := i * (C + 1) + k; for x in [a, a + 1, a + C + 2, a, a + C + 2, a + C + 1]: st.add_index(x)
		var m2 := MeshInstance3D.new(); m2.mesh = st.commit(); var am := ShaderMaterial.new(); am.shader = load("res://shaders/arena_cae.gdshader"); am.set_shader_parameter("ruido", Fx.ruido); am.set_shader_parameter("alto", alto); m2.material_override = am; m2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m2)

func _caverna(ruta: String) -> void:
	cav = JSON.parse_string(FileAccess.get_file_as_string("res://models/min_mundo.json")); var w := MeshInstance3D.new(); w.mesh = _malla(ruta, "muro"); w.set_meta("solido", true); var rm: ShaderMaterial = Modelos.mat("roca").duplicate(); rm.set_shader_parameter("lava_y", cav.lago[1]); w.material_override = rm; w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(w)
	for i in [3, 4]: for x in islas[i].nodo.find_children("techo_fuera*", "MeshInstance3D", true, false): x.material_override = rm
	var lago := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(cav.lago[3], cav.lago[4]) * 2.0; lago.mesh = pm; var lm: ShaderMaterial = Modelos.mat("lavalago"); lago.material_override = lm; lago.position = Vector3(cav.lago[0], cav.lago[1], cav.lago[2]); lago.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(lago)
	var im: Array = []; for q in cav.caidas: im.append(_cascada(Vector3(q[0], q[1], q[2]), q[3], q[4], q[5] > 0))
	while im.size() < 8: im.append(Vector4.ZERO)
	lm.set_shader_parameter("caidas", im); var g: Array = cav.gruta; var cu := StaticBody3D.new(); add_child(cu); var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(19.0, 1.0, 12.0); cs.shape = bx; cs.position = Vector3(g[0] + 8.2, g[1] - 0.5, g[2]); cu.add_child(cs)
	for q in cav.luces: var o := OmniLight3D.new(); o.position = Vector3(q[0], q[1], q[2]); o.light_color = Color(String(q[3])); o.omni_range = q[4]; o.light_energy = 2.2; o.distance_fade_enabled = true; o.distance_fade_begin = 70.0; add_child(o)
	# Embers drifting up from the whole lake.
	brasas = _chispas(130, 9.0, Vector3(52, 1, 40), Vector2(1.0, 3.4), 0.35, 0.16, 70.0); brasas.position = lago.position + Vector3(0, 2, 0)

func _chispas(n: int, vida: float, caja: Vector3, vel: Vector2, sube: float, tam: float, alcance: float) -> GPUParticles3D:
	var c := GPUParticles3D.new(); c.amount = n; c.lifetime = vida; c.preprocess = vida; c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; c.visibility_aabb = AABB(Vector3(-alcance, -8, -alcance), Vector3(alcance * 2, 60, alcance * 2)); var p := ParticleProcessMaterial.new(); p.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; p.emission_box_extents = caja; p.direction = Vector3.UP; p.spread = 32.0; p.initial_velocity_min = vel.x; p.initial_velocity_max = vel.y; p.gravity = Vector3(0, sube, 0); p.scale_min = 0.4; p.scale_max = 1.2; p.turbulence_enabled = n > 60; p.turbulence_noise_strength = 1.2; p.turbulence_influence_min = 0.05; p.turbulence_influence_max = 0.12
	var gr := Gradient.new(); gr.offsets = PackedFloat32Array([0.0, 0.55, 1.0]); gr.colors = PackedColorArray([Color(2.0, 1.1, 0.35), Color(1.5, 0.35, 0.05), Color(0.35, 0.03, 0.0)]); var gt := GradientTexture1D.new(); gt.gradient = gr; gt.use_hdr = true; p.color_ramp = gt; var cv := Curve.new(); cv.add_point(Vector2(0, 1)); cv.add_point(Vector2(0.7, 0.8)); cv.add_point(Vector2(1, 0)); var ct := CurveTexture.new(); ct.curve = cv; p.scale_curve = ct
	c.process_material = p; var me := SphereMesh.new(); me.radius = tam; me.height = tam * 2.0; me.radial_segments = 6; me.rings = 3; c.draw_pass_1 = me; var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.vertex_color_use_as_albedo = true; c.material_override = mt; add_child(c); return c

func _cascada(p: Vector3, a: float, ancho: float, tapa: bool) -> Vector4:
	## Pours out of the wall, bends over the lip and drops to the lake: a full sheet and a ragged one in front.
	var n := Vector3(-cos(a), 0, sin(a)); var l := Vector3(sin(a), 0, cos(a)); var y0: float = cav.lago[1]; var alto := p.y - y0; var C := 14; var F := 34; var g: Array = cav.gruta; var pie := Vector3.ZERO
	for capa in 2:
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var W := ancho * (1.0 - 0.18 * capa)
		for f in F + 1:
			var s := float(f) / F; var v := s * s * (alto + 2.5) if s > 0.0 else 0.0; var d := -2.2 + minf(v, 2.2) + 1.5 * (1.0 - exp(-maxf(0.0, v - 1.6) * 0.32)) + 0.55 * capa; var y := p.y - maxf(0.0, v - 1.5) + 0.25 * sin(clampf(v / 1.6, 0, 1) * PI)
			for k in C + 1: var u := float(k) / C; var q := p + n * (d - 1.5 * pow(absf(2.0 * u - 1.0), 2.2) * smoothstep(1.0, 9.0, v)) + l * (u - 0.5) * W * (1.0 + 0.16 * s); q.y = y - 1.7 * pow(absf(2.0 * u - 1.0), 2.4) * smoothstep(0.0, 1.5, v) + 0.35 * sin(u * 9.0 + capa * 2.0) * smoothstep(0.0, 1.0, v) * (1.0 - smoothstep(1.0, 6.0, v)); st.set_uv(Vector2(u, v)); st.add_vertex(q); pie = p + n * d
		for f in F: for k in C: var i := f * (C + 1) + k; for x in [i, i + 1, i + C + 2, i, i + C + 2, i + C + 1]: st.add_index(x)
		st.generate_normals(); var m := MeshInstance3D.new(); m.mesh = st.commit(); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/lava_cae.gdshader"); sm.set_shader_parameter("ruido", Fx.ruido); sm.set_shader_parameter("ancho", W); sm.set_shader_parameter("capa", float(capa)); sm.set_shader_parameter("base", y0); sm.set_shader_parameter("dintel", float(g[1]) + 5.6); m.material_override = sm; m.extra_cull_margin = 1.0; add_child(m); if tapa: cortina.append(sm)
	pie.y = y0; var c := _chispas(34, 1.5, Vector3(ancho * 0.36, 0.3, ancho * 0.36), Vector2(5.0, 13.0), -15.0, 0.24, 14.0); c.position = pie + n * 0.8; var o := OmniLight3D.new(); o.light_color = Color("ff7a2a"); o.omni_range = 26.0; o.light_energy = 5.0; o.position = pie + n * 5.0 + Vector3(0, 7, 0); o.distance_fade_enabled = true; o.distance_fade_begin = 90.0; add_child(o); return Vector4(pie.x, pie.z, ancho * 0.6, 1.0)

func descorre(x: float) -> void: for m in cortina: m.set_shader_parameter("abre", x)

func roca_libre(p: Vector3, radio := 0.7) -> Vector3:
	## Keeps the hero inside the lava cavern: the walls are walls, except the mouth of the grotto.
	if cav.is_empty(): return p
	var g: Array = cav.gruta; if p.x > float(g[0]) - 9.0 and p.x < float(g[0]) - 1.2 and absf(p.z - float(g[2])) < 4.6 and p.y > float(g[1]) - 0.9: return p
	if p.x >= float(g[0]) - 1.2 and absf(p.z - float(g[2])) < 6.5 and p.y > float(g[1]) - 0.9 and p.y < float(g[1]) + 7.0: return Vector3(minf(p.x, float(g[0]) + float(g[4])), p.y, float(g[2]) + clampf(p.z - float(g[2]), -float(g[3]), float(g[3])))
	var e: Array = cav.elipse; var v := Vector2((p.x - e[0]) / e[2], (p.z - e[1]) / e[3]); var l := v.length(); if l < 0.7: return p
	var a := fposmod(atan2(-v.y, v.x), TAU) / TAU * 72.0; var k := int(a); var lim: float = lerpf(cav.muro[k % 72], cav.muro[(k + 1) % 72], a - k) - (radio + 0.6) / 80.0
	return p if l < lim else Vector3(e[0] + v.x / l * lim * e[2], p.y, e[1] + v.y / l * lim * e[3])

func _feria(ruta: String) -> void:
	var pie := MeshInstance3D.new(); pie.mesh = _malla(ruta, "noria_pie"); pie.position = Vector3(-78, -0.3, 0); pie.rotation.y = PI / 2; add_child(pie); var rueda := MeshInstance3D.new(); rueda.mesh = _malla(ruta, "noria"); rueda.position = Vector3(-78, 16.6, 0); rueda.rotation.y = PI / 2; add_child(rueda); noria = rueda
	var cab := _malla(ruta, "cabina")
	for i in 12: var c := MeshInstance3D.new(); c.mesh = cab; var mt := StandardMaterial3D.new(); mt.albedo_color = [Color("ff5a7a"), Color("ffd23a"), Color("5ac8ff"), Color("9dff8a")][i % 4]; mt.roughness = 0.6; c.material_override = mt; add_child(c); c.set_meta("i", i); cabinas.append(c)
	var car := MeshInstance3D.new(); car.mesh = _malla(ruta, "carrusel"); car.position = Vector3(28.5, 0, 13); add_child(car); giran.append([car, "carrusel"]); var l := OmniLight3D.new(); l.position = car.position + Vector3(0, 4, 0); l.light_color = Color("ffe0a0"); l.omni_range = 13.0; l.light_energy = 2.5; add_child(l)
	var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://models/fer_mundo.json")); for q in j.via: via.append(Vector3(q[0], q[1], q[2]))
	var vm := _malla(ruta, "vagon")
	for i in 5: var v := MeshInstance3D.new(); v.mesh = vm; var mt := StandardMaterial3D.new(); mt.albedo_color = [Color("ff5a5a"), Color("ffd23a"), Color("5ac8ff"), Color("9dff8a"), Color("c08aff")][i]; mt.roughness = 0.5; v.material_override = mt; v.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(v); vagones.append(v)

func cabina(i: int) -> Vector3:
	var a := noria.rotation.z + TAU * i / 12.0; return noria.position + Vector3(0, sin(a) * 15.0 - 0.4, -cos(a) * 15.0)

func _physics_process(dt: float) -> void:
	# The big wheel can be ridden: it moves with the physics.
	if noria: noria.rotation.z += dt * 0.2; for i in cabinas.size(): cabinas[i].position = cabina(i)

func techo(p: Vector3) -> float:
	## Canvas of the big top: the camera stays under it.
	if sala and sala.dentro: return INF
	if mapa == 3:
		for q in islas: if Vector2(p.x - q.c.x, p.z - q.c.z).length() < float(q.R) + 1.0: return q.c.y + 10.0
		return INF
	if mapa != 2: return INF
	var r := Vector2(p.x - islas[2].c.x, p.z - islas[2].c.z).length(); return (lerpf(31.0, 24.0, r / 22.0) if r < 11.0 else remap(r, 11.0, 22.0, 32.0, 24.0) if r < 22.0 else remap(r, 22.0, 31.0, 24.0, 17.0)) - 1.6 if r < 31.0 else INF

func _anima_feria(dt: float) -> void:
	for q in giran:
		match q[1]:
			"carrusel": q[0].rotation.y += dt * 0.5
	if via.size() > 0:
		# The train speeds up downhill, like it should.
		var n := via.size(); var alto := via[int(t_via) % n].y; t_via = fposmod(t_via + dt * (5.0 + (18.0 - alto) * 0.75), n)
		for i in vagones.size(): var s := fposmod(t_via - i * 1.05, n); var k := int(s); var p := via[k].lerp(via[(k + 1) % n], s - k); var p2 := via[(k + 1) % n].lerp(via[(k + 2) % n], s - k); vagones[i].position = p; if p.distance_to(p2) > 0.01: vagones[i].look_at(p2); vagones[i].rotate_object_local(Vector3.UP, PI / 2)
	t_fuegos -= dt
	if t_fuegos <= 0.0: t_fuegos = randf_range(4.0, 9.0); Fx.fuegos(islas[0].c + Vector3(randf_range(-60, 60), randf_range(34, 48), randf_range(-150, -60)))

func dentro(p: Vector3) -> bool:
	## Is a camera position clear of the walls?
	var holgura: Array = [[0, 0, 0], [-0.3, -0.4, 5.0], [4.0, 4.0, 1.0], [0.4, 0.4, 0.4, 0.4, 0.4, 0.4], [9.0, -0.3, -0.3, 0.6], [2.2, 2.2, 2.2, 2.2], [40.0]][mapa]
	for i in ult + 1:
		var v := Vector3(p.x - islas[i].c.x, 0, p.z - islas[i].c.z); if v.length() < 0.1 or v.length() < radio(i, v) + float(holgura[i]): return true
	for pu in puentes: var v: Vector3 = p - pu.a; var s: float = v.dot(pu.d); if s > -2.0 and s < pu.a.distance_to(pu.b) + 2.0 and absf(v.dot(Vector3(-pu.d.z, 0, pu.d.x))) < 2.3: return true
	return false

func _malla(ruta: String, nombre: String) -> Mesh:
	var e: Node = load(ruta).instantiate(); var r: Mesh
	for m in e.find_children("*", "MeshInstance3D", true, false): if String(m.name) == nombre: r = m.mesh
	e.free(); Modelos.materiales(r); return r

func _hierba(n: Node3D, j: Dictionary, i: int) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 5:
		var a := k * 2.4; var o := Vector3(cos(a), 0, sin(a)) * 0.13; var l := Vector3(-sin(a), 0, cos(a)) * 0.055; var h := 0.42 + 0.13 * sin(k * 3.0); var in_ := o * 1.1
		for v in [[o - l, 0.0], [o + l, 0.0], [o + in_ + Vector3(0, h, 0), 1.0]]: st.set_uv(Vector2(0, v[1])); st.set_normal(Vector3.UP); st.add_vertex(v[0])
	var hm := ShaderMaterial.new(); hm.shader = load("res://shaders/hierba.gdshader"); hm.set_shader_parameter("base", (HIERBA[m][i][0] if m < 3 else Color("2f5148"))); hm.set_shader_parameter("punta", (HIERBA[m][i][1] if m < 3 else Color("8fb87a"))); var mata: Mesh = st.commit(); var sup := Partida.superando(); var lado := 1000.0 if not sup else 15.0
	# The moor's grass goes in squares: only the ones near the camera are drawn.
	var trozos := {}; for q in j.hierba: var z := Vector2i(int(floorf(q[0] / lado)), int(floorf(q[2] / lado))) if sup else Vector2i.ZERO; if not trozos.has(z): trozos[z] = []; 
	for q in j.hierba: trozos[Vector2i(int(floorf(q[0] / lado)), int(floorf(q[2] / lado))) if sup else Vector2i.ZERO].append(q)
	for z in trozos:
		var pts: Array = trozos[z]; var o := Vector3((z.x + 0.5) * lado, 0, (z.y + 0.5) * lado) if sup else Vector3.ZERO; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mata; mm.instance_count = pts.size()
		for k in pts.size(): mm.set_instance_transform(k, Transform3D(Basis(Vector3.UP, k * 1.7).scaled(Vector3.ONE * randf_range(0.7, 1.3)), Vector3(pts[k][0], pts[k][1] - 0.03, pts[k][2]) - o))
		var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.position = o; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.material_override = hm; n.add_child(mi); if sup: mi.visibility_range_end = 42.0; mi.visibility_range_end_margin = 6.0
	var fl: Array = j.flores; var f := MultiMesh.new(); f.transform_format = MultiMesh.TRANSFORM_3D; f.use_colors = true; f.mesh = _malla("res://models/decor.glb", "flor"); f.instance_count = fl.size()
	var cs: Array = FLORES[m if m > 0 else (3 if i == 1 else 0)] if m < 4 else FLORES_NOCHE
	for k in fl.size(): f.set_instance_transform(k, Transform3D(Basis(Vector3.UP, k * 2.1).scaled(Vector3.ONE * randf_range(0.9, 1.4)), Vector3(fl[k][0], fl[k][1], fl[k][2]))); f.set_instance_color(k, cs[k % 4])
	var fi := MultiMeshInstance3D.new(); fi.multimesh = f; fi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(fi)

func _decorado() -> void:
	nube_mat = ShaderMaterial.new(); nube_mat.shader = load("res://shaders/nube.gdshader")
	nube_mat.set_shader_parameter("ruido", Fx.ruido); var formas := [_malla("res://models/nubes.glb", "nube1"), _malla("res://models/nubes.glb", "nube2"), _malla("res://models/nubes.glb", "nube3")]; var r := RandomNumberGenerator.new(); r.seed = 4
	var cuantas: int = [120, 0, 34, 0, 26, 0, 40][mapa]
	for i in cuantas:
		# One node each: hidden ones cost nothing and distant ones use fewer triangles.
		var a: float = r.randf() * TAU; var d := 28.0 + 225.0 * sqrt(r.randf()); var alto := i % 9 == 0 or mapa > 0; var n := MeshInstance3D.new(); n.mesh = formas[i % 3]; n.material_override = nube_mat; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n)
		n.transform = Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(1.6, 4.2) * (0.7 if alto else 1.5)), Vector3(cos(a) * d, (r.randf_range(12, 34) if mapa == 0 else r.randf_range(44, 80)) if alto else r.randf_range(-46, -27), sin(a) * d - 90))
	if mapa > 0: aplicar(0.0); return
	var dec: String = ["res://models/decor.glb", "res://models/decor2.glb", "res://models/decor3.glb"][m]
	for q in [["mini1", Vector3(-52, 9, -30), 1.1], ["mini2", Vector3(46, 9, -8), 1.2], ["mini3", Vector3(-62, 16, -84), 1.3], ["mini1", Vector3(84, 26, -150), 1.6], ["mini2", Vector3(-18, -8, 66), 1.3], ["mini3", Vector3(38, 2, 40), 1.1], ["mini2", Vector3(-82, 30, -150), 1.4], ["mini3", Vector3(30, 34, -210), 1.3], ["coloso", Vector3(-120, 6, -300), 1.2]]:
		var m := MeshInstance3D.new(); m.mesh = _malla(dec, q[0]); m.position = q[1]; m.scale = Vector3.ONE * q[2]; m.rotation.y = q[1].x; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
		if q[0] != "coloso": var t := create_tween().set_loops(); var y: float = q[1].y; t.tween_property(m, "position:y", y + 0.9, 4.0 + absf(q[1].x) * 0.03).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT); t.tween_property(m, "position:y", y, 4.0 + absf(q[1].x) * 0.03).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	aplicar(0.0)

func _clima() -> void:
	## Petals, snow or spores around the hero.
	clima = GPUParticles3D.new(); clima.amount = [70, 420, 170, 90, 130, 80, 150, 160, 110][m]; clima.lifetime = 7.0; clima.preprocess = 6.0; clima.local_coords = false; clima.visibility_aabb = AABB(Vector3(-30, -20, -30), Vector3(60, 40, 60)); clima.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var p := ParticleProcessMaterial.new(); p.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; p.emission_box_extents = Vector3(22, 7, 22); p.direction = Vector3(1, 0.1, 0.4); p.spread = 60.0
	p.initial_velocity_min = 0.3; p.initial_velocity_max = 1.0; p.gravity = [Vector3(0.05, -0.12, 0), Vector3(0.12, -0.4, 0.05), Vector3(0, 0.08, 0), Vector3(0.1, 0.14, 0), Vector3(0.04, -0.2, 0.02), Vector3(0.02, 0.05, 0.02), Vector3(0.5, 0.02, 0.2), Vector3(0, 0.55, 0), Vector3(0.05, 0.06, 0)][m]; p.scale_min = 0.5; p.scale_max = 1.3; p.turbulence_enabled = true; p.turbulence_noise_strength = 0.6; p.turbulence_influence_min = 0.03; p.turbulence_influence_max = 0.09; p.angular_velocity_min = -90; p.angular_velocity_max = 90
	var me: Mesh
	if m in [0, 4]: var q := QuadMesh.new(); q.size = Vector2(0.13, 0.09); me = q
	else: var q := SphereMesh.new(); q.radius = 0.045; q.height = 0.09; q.radial_segments = 6; q.rings = 3; me = q
	var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.cull_mode = BaseMaterial3D.CULL_DISABLED; mt.albedo_color = [Color("ffb0cc"), Color("ffffff"), Color(0.6, 1.5, 1.25), Color(1.4, 0.7, 0.3), Color.WHITE, Color(1.3, 1.05, 0.7), Color(1.3, 1.05, 0.65), Color(0.75, 1.25, 1.4), Color(0.8, 1.5, 0.7)][m]; if m == 4: mt.vertex_color_use_as_albedo = true; p.color_initial_ramp = Fx.tipos.confeti.g[0].process_material.color_initial_ramp
	clima.process_material = p; clima.draw_pass_1 = me; clima.material_override = mt; add_child(clima)

func abrir_portal(i: int) -> void:
	portal = Node3D.new(); add_child(portal); portal.global_position = islas[i].c + Vector3(0, suelo(islas[i].c) - islas[i].c.y + 1.9, 0); var a := Modelos.pieza("portal"); portal.add_child(a)
	var v := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(3.3, 3.3); v.mesh = q; var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/portal.gdshader"); sm.set_shader_parameter("ruido", Fx.ruido); v.material_override = sm; portal.add_child(v)
	var l := OmniLight3D.new(); l.light_color = Color("8fe8ff"); l.omni_range = 9.0; l.light_energy = 3.0; portal.add_child(l); portal.scale = Vector3.ONE * 0.01; create_tween().tween_property(portal, "scale", Vector3.ONE, 0.9).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT); Sfx.ui("mejora"); Fx.anillo(portal.global_position - Vector3(0, 1.6, 0), 9.0, Color("8fe8ff"), 0.9); Fx.sacudir(0.5)

var puertas: Puertas          # survival only
var sala: Salas               # secret room of this map
func radio(i: int, dir: Vector3) -> float:
	var b: Array = islas[i].borde; var a := fposmod(atan2(dir.z, dir.x), TAU) / TAU * 72.0; var k := int(a); return lerpf(b[k % 72], b[(k + 1) % 72], a - k)

func isla_en(p: Vector3) -> int:
	for i in ult + 1: if Vector2(p.x - islas[i].c.x, p.z - islas[i].c.z).length() < float(islas[i].R) * 1.12: return i
	return -1

func contener(p: Vector3, isla: int, cerrada: bool, margen := 0.7) -> Vector3:
	## Keeps a position on the island, or on a finished bridge when the round is over.
	if sala and sala.dentro: return sala.limita(p, margen)
	if not cerrada:
		var ancho := 1.15 if mapa == 0 else 1.9
		for pu in puentes:
			if not pu.hecho: continue
			var v: Vector3 = p - pu.a; var L: float = Vector2(pu.b.x - pu.a.x, pu.b.z - pu.a.z).length(); var s: float = v.dot(pu.d)
			if s > -1.6 and s < L + 1.6:
				var lado := Vector3(-pu.d.z, 0, pu.d.x); var q := v.dot(lado)
				if absf(q) < 3.0: return p - lado * (q - clampf(q, -ancho, ancho)) if s > 0.4 and s < L - 0.4 else p
	var k := isla_en(p) if not cerrada else isla
	if k < 0: k = isla
	var c: Vector3 = islas[k].c; var d := Vector3(p.x - c.x, 0, p.z - c.z); var l := d.length(); if l < 0.01: return p
	var r := radio(k, d) * 0.975 - margen
	if l > r: d = d / l * r; p = Vector3(c.x + d.x, p.y, c.z + d.z)
	if puertas: return puertas.limita(p, margen)
	return p

func suelo(p: Vector3) -> float:
	var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 6, 0), p - Vector3(0, 9, 0), 1); var h := get_world_3d().direct_space_state.intersect_ray(q); return h.position.y if h else p.y

func barrera(on: bool, i: int) -> void:
	for k in barreras.size():
		var es := k == 2 * i or k == 2 * i - 1
		if not es and on: continue
		var b := barreras[k]; if on: b.visible = true
		var t := create_tween(); t.tween_method(func(x: float): b.material_override.set_shader_parameter("poder", x), 0.0 if on else 1.0, 1.0 if on else 0.0, 0.6) if b.visible else t.tween_interval(0.01)
		if not on: t.tween_callback(func(): b.visible = false)

func construir(i: int, ya := false) -> float:
	## Stones fly up one after another. Returns how long it takes.
	if mapa > 0: return _abre(i, true, ya)
	var pu := puentes[i]; pu.hecho = true; pu.col.disabled = false; var ls: Array = pu.losas; var paso := 0.16
	for k in ls.size():
		var m: MeshInstance3D = ls[k]; var y: float = m.get_meta("y"); m.visible = true; m.position.y = y
		if ya: continue
		m.position.y = y - 26.0; var gy := m.rotation.y; m.rotation.y = gy + 3.0; m.reset_physics_interpolation()
		var t := create_tween(); t.tween_interval(k * paso); t.tween_property(m, "position:y", y, 0.75).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.parallel().tween_property(m, "rotation:y", gy, 0.75).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		t.parallel().tween_callback(func(): Sfx.en("piedra%d" % (k % 3), m.global_position, 2.0, pow(2.0, float(k) / ls.size() * 0.9), 0.0); Fx.particulas("polvo", Vector3(m.position.x, y - 0.4, m.position.z)); Fx.sacudir(0.12)).set_delay(0.42)
	return ls.size() * paso + 0.8

func _abre(i: int, si: bool, ya := false) -> float:
	var pu := puentes[i]; pu.hecho = si; var hs: Array = pu.hojas; var T := 1.6 if si else 0.45
	for k in hs.size():
		var h: Node3D = hs[k]; var t := create_tween(); var s := 1.0 if k == 0 else -1.0
		if hs.size() == 1: t.tween_property(h, "position:y", (4.9 if mapa != 2 else -3.9) if si else 0.0, 0.01 if ya else T).set_trans(Tween.TRANS_BACK if si else Tween.TRANS_BOUNCE).set_ease(Tween.EASE_IN_OUT if si else Tween.EASE_OUT)
		elif mapa == 1: t.tween_property(h, "rotation:y", 1.75 * s if si else 0.0, 0.01 if ya else T).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT if si else Tween.EASE_IN)
		else: t.tween_property(h, "scale:x", 0.22 if si else 1.0, 0.01 if ya else T).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	if ya: return 0.0
	Sfx.en("cadenas", pu.a, 6.0, 1.0 if mapa != 2 else 1.4, 0.0); Fx.sacudir(0.25)
	get_tree().create_timer(T).timeout.connect(func(): Sfx.en("golpe_pesado", pu.a, 4.0, 0.8); Fx.sacudir(0.4); Fx.particulas("polvo" if mapa != 2 else "confeti", pu.a + pu.d * 1.3 + Vector3(0, 0.3, 0), Vector3.UP, Color(0.8, 0.78, 0.8), 1.6))
	return T + 0.6

func derrumbar(i: int) -> float:
	if mapa > 0: return _abre(i, false)
	var pu := puentes[i]; pu.hecho = false; pu.col.disabled = true; var ls: Array = pu.losas
	for k in ls.size():
		var m: MeshInstance3D = ls[k]; var t := create_tween(); t.tween_interval(k * 0.1); t.tween_callback(func(): Sfx.en("piedra%d" % (k % 3), m.global_position, 0.0, 0.7, 0.1); Fx.particulas("polvo", m.global_position))
		t.tween_property(m, "position:y", m.position.y - 40.0, 1.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.parallel().tween_property(m, "rotation:x", randf_range(-3, 3), 1.5); t.tween_callback(func(): m.visible = false; m.rotation.x = 0.0)
	return ls.size() * 0.1 + 0.6

func tocar_campana(i: int) -> void:
	var c := campanas[i]; Sfx.en("campana", c.global_position, 5.0, 1.0 - i * 0.1, 0.0); Fx.anillo(islas[i].campana + Vector3(0, 0.3, 0), 9.0, Color("ffd97a"), 0.8); Fx.particulas("magia", c.global_position, Vector3.UP, Color("ffd97a"))
	var t := create_tween(); for k in 7: t.tween_property(c, "rotation:x", 0.55 * pow(0.68, k) * (1 if k % 2 == 0 else -1), 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(c, "rotation:x", 0.0, 0.3)
