extends Node3D
## Game feel: camera shake, flash, particles, shock rings, damage numbers, slow motion.
var golpe_cam := 0.0          # trauma 0..1
var empuje_cam := Vector3.ZERO
var fov_extra := 0.0
var ruido: NoiseTexture2D
var celdas: NoiseTexture2D   # cracked plates: 0 on the cracks
var blanco: StandardMaterial3D
var tinte := {}
var tipos := {}
var nums: Array[Label3D] = []
var ni := 0
var fuente: FontFile
var piezas := {}             # meshes from armas.glb by name
var sh := {}
var _lento := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	fuente = load("res://ui/title.woff2")
	var n := FastNoiseLite.new(); n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; n.frequency = 0.012; n.fractal_octaves = 4
	ruido = NoiseTexture2D.new(); ruido.width = 256; ruido.height = 256; ruido.seamless = true; ruido.generate_mipmaps = true; ruido.noise = n
	var c := FastNoiseLite.new(); c.seed = 5; c.noise_type = FastNoiseLite.TYPE_CELLULAR; c.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB; c.frequency = 0.021; c.fractal_type = FastNoiseLite.FRACTAL_NONE; celdas = NoiseTexture2D.new(); celdas.width = 512; celdas.height = 512; celdas.seamless = true; celdas.generate_mipmaps = true; celdas.noise = c
	for k in ["tajo", "anillo", "barrera"]: sh[k] = load("res://shaders/%s.gdshader" % k)
	blanco = _solido(Color(1, 1, 1), 1.05)
	var esc: Node = load("res://models/armas.glb").instantiate()
	for m in esc.find_children("*", "MeshInstance3D", true, false): piezas[String(m.name)] = m.mesh
	esc.free(); esc = load("res://models/criaturas.glb").instantiate()
	for m in esc.find_children("*", "MeshInstance3D", true, false): piezas[String(m.name)] = m.mesh
	for f in ["parkour", "parajes", "mina", "noche", "fuego", "desierto", "mar", "secretas"]:
		esc.free(); esc = load("res://models/%s.glb" % f).instantiate()
		for m in esc.find_children("*", "MeshInstance3D", true, false): piezas[String(m.name)] = m.mesh
	esc.free()
	for k in piezas: Modelos.materiales(piezas[k])
	_tipo("chispa", 9, 26, func(p: ParticleProcessMaterial): _mat(p, 6.0, 13.0, 38.0, -14.0, 0.5, 1.2), _caja(Vector3(0.05, 0.05, 0.34)), 0.32, true)
	_tipo("hueso", 7, 9, func(p: ParticleProcessMaterial): _mat(p, 3.0, 7.5, 70.0, -17.0, 0.7, 1.1); p.angular_velocity_min = -600; p.angular_velocity_max = 600, piezas.hueso, 0.95, false)
	_tipo("craneo", 6, 1, func(p: ParticleProcessMaterial): _mat(p, 5.0, 7.0, 30.0, -17.0, 0.9, 1.0); p.angular_velocity_min = -400; p.angular_velocity_max = 400, piezas.calavera, 1.1, false)
	_tipo("polvo", 10, 12, func(p: ParticleProcessMaterial): _mat(p, 1.0, 3.6, 85.0, 0.6, 0.5, 1.3); p.damping_min = 3.0; p.damping_max = 5.0, _bola(0.2), 0.65, false, Color(0.93, 0.88, 0.8))
	_tipo("magia", 7, 22, func(p: ParticleProcessMaterial): _mat(p, 1.5, 5.5, 180.0, 1.0, 0.4, 1.1); p.damping_min = 3.0; p.damping_max = 6.0, _bola(0.055), 0.6, true)
	_tipo("fuego", 7, 14, func(p: ParticleProcessMaterial): _mat(p, 0.4, 1.8, 40.0, 3.5, 0.5, 1.4); p.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius = 0.4, _caja(Vector3.ONE * 0.13), 0.6, true)
	_tipo("cascote", 5, 16, func(p: ParticleProcessMaterial): _mat(p, 4.0, 11.0, 60.0, -16.0, 0.3, 1.1); p.angular_velocity_min = -400; p.angular_velocity_max = 400, piezas.cascote, 1.2, false)
	_tipo("confeti", 7, 34, func(p: ParticleProcessMaterial):
		_mat(p, 3.0, 8.5, 75.0, -7.0, 0.6, 1.3); p.damping_min = 2.0; p.damping_max = 4.0; p.angular_velocity_min = -500; p.angular_velocity_max = 500; p.particle_flag_rotate_y = true
		var g := Gradient.new(); g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT; g.offsets = PackedFloat32Array([0, 0.2, 0.4, 0.6, 0.8]); g.colors = PackedColorArray([Color("ff5a7a"), Color("ffd23a"), Color("5ac8ff"), Color("8aff8a"), Color("c08aff")]); var gt := GradientTexture1D.new(); gt.gradient = g; p.color_initial_ramp = gt, _caja(Vector3(0.13, 0.02, 0.09)), 1.3, true)
	for i in 26:
		var l := Label3D.new(); l.font = fuente; l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.no_depth_test = true; l.fixed_size = false; l.pixel_size = 0.0075; l.outline_size = 16; l.outline_modulate = Color(0.08, 0.06, 0.14, 0.9); l.render_priority = 5; l.outline_render_priority = 4; l.visible = false; add_child(l); nums.append(l)

func _solido(c: Color, e: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(c.r * e, c.g * e, c.b * e); return m

func _caja(s: Vector3) -> Mesh: var b := BoxMesh.new(); b.size = s; return b
func _bola(r: float) -> Mesh: var b := SphereMesh.new(); b.radius = r; b.height = r * 2; b.radial_segments = 8; b.rings = 4; return b

func _mat(p: ParticleProcessMaterial, v0: float, v1: float, spread: float, grav: float, s0: float, s1: float) -> void:
	p.initial_velocity_min = v0; p.initial_velocity_max = v1; p.spread = spread; p.gravity = Vector3(0, grav, 0); p.scale_min = s0; p.scale_max = s1; p.direction = Vector3(0, 0, -1)
	var c := CurveTexture.new(); var k := Curve.new(); k.add_point(Vector2(0, 1)); k.add_point(Vector2(0.6, 0.85)); k.add_point(Vector2(1, 0)); c.curve = k; p.scale_curve = c

func _tipo(n: String, copias: int, cant: int, conf: Callable, malla: Mesh, vida: float, brilla: bool, col := Color.WHITE) -> void:
	var a: Array[GPUParticles3D] = []
	for i in copias:
		var g := GPUParticles3D.new(); g.amount = cant; g.one_shot = true; g.explosiveness = 0.95; g.lifetime = vida; g.emitting = false; g.fixed_fps = 60; g.interpolate = true
		var p := ParticleProcessMaterial.new(); conf.call(p); g.process_material = p; g.draw_pass_1 = malla; g.visibility_aabb = AABB(Vector3.ONE * -8, Vector3.ONE * 16)
		if n == "chispa": p.particle_flag_align_y = false; g.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Y_TO_VELOCITY; g.draw_pass_1 = _caja(Vector3(0.05, 0.34, 0.05))
		if brilla or n == "polvo":
			var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true
			if brilla: m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.blend_mode = BaseMaterial3D.BLEND_MODE_MIX
			else: m.roughness = 1.0
			g.material_override = m; p.color = col
		else: g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if brilla: g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(g); a.append(g)
	tipos[n] = {"g": a, "i": 0}

func particulas(n: String, pos: Vector3, dir := Vector3.UP, col := Color.WHITE, fuerza := 1.0) -> void:
	var t: Dictionary = tipos[n]; var g: GPUParticles3D = t.g[t.i]; t.i = (t.i + 1) % t.g.size()
	g.global_position = pos; var d := dir.normalized() if dir.length() > 0.01 else Vector3.UP
	var p: ParticleProcessMaterial = g.process_material; p.direction = d; g.speed_scale = 1.0; g.scale = Vector3.ONE * clampf(fuerza, 0.5, 2.2)
	if g.material_override: p.color = Color(col.r * 1.05, col.g * 1.05, col.b * 1.05) if g.material_override.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED else col
	g.reset_physics_interpolation(); g.restart()

func precalentar(pos: Vector3) -> void:
	for n in tipos: particulas(n, pos)
	anillo(pos, 1.0, Color.WHITE)

func sacudir(x: float) -> void: golpe_cam = minf(1.0, golpe_cam + x)
func empujon(v: Vector3) -> void: empuje_cam += v

func lento(escala: float, s: float) -> void:
	Engine.time_scale = escala; _lento = maxf(_lento, s)

func _process(dt: float) -> void:
	var real := dt / maxf(0.01, Engine.time_scale)
	if _lento > 0.0:
		_lento -= real
		if _lento <= 0.0: Engine.time_scale = 1.0
	golpe_cam = maxf(0.0, golpe_cam - real * 1.9); empuje_cam = empuje_cam.lerp(Vector3.ZERO, 1.0 - exp(-11.0 * real)); fov_extra = lerpf(fov_extra, 0.0, 1.0 - exp(-6.0 * real))

func numero(pos: Vector3, x: float, critico := false, col := Color.WHITE) -> void: texto(pos, str(int(round(x))), 72 if critico else 46, Color("ffd54a") if critico else col)

func texto(pos: Vector3, tx: String, tam: int, col: Color, dura := 0.65) -> void:
	var l := nums[ni]; ni = (ni + 1) % nums.size()
	if l.has_meta("t"): var viejo: Tween = l.get_meta("t"); if viejo: viejo.kill()
	l.text = tx; l.font_size = tam; l.modulate = col; l.outline_modulate.a = 0.9; l.visible = true; l.global_position = pos + Vector3(randf_range(-0.35, 0.35), 0, randf_range(-0.35, 0.35)); l.scale = Vector3.ONE * 0.4; l.reset_physics_interpolation()
	var t := create_tween(); l.set_meta("t", t); t.set_parallel()
	t.tween_property(l, "scale", Vector3.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(l, "global_position:y", l.global_position.y + 1.25, dura).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(l, "modulate:a", 0.0, 0.22).set_delay(dura - 0.2); t.tween_property(l, "outline_modulate:a", 0.0, 0.22).set_delay(dura - 0.2)
	t.chain().tween_callback(func(): l.visible = false)

func fuegos(p: Vector3) -> void:
	## Distant firework.
	var c: Color = [Color("ff6a9a"), Color("ffd860"), Color("6fe0ff"), Color("9dff8a"), Color("c08aff")].pick_random(); var t: Dictionary = tipos.confeti; var g: GPUParticles3D = t.g[0].duplicate(); g.process_material = g.process_material.duplicate(); var q: ParticleProcessMaterial = g.process_material; q.color_initial_ramp = null; q.color = Color(c.r * 1.8, c.g * 1.8, c.b * 1.8); q.spread = 180.0; q.initial_velocity_min = 13.0; q.initial_velocity_max = 16.0; q.gravity = Vector3(0, -5, 0); q.scale_min = 5.0; q.scale_max = 7.0; g.amount = 70; g.lifetime = 1.7; g.visibility_aabb = AABB(Vector3.ONE * -40, Vector3.ONE * 80); add_child(g); g.global_position = p; g.restart(); Sfx.ui("explosion", -20.0, 1.5); get_tree().create_timer(2.5).timeout.connect(g.queue_free)

func anillo(pos: Vector3, radio: float, col: Color, dura := 0.45) -> void:
	var m := _disco(0, col); m.scale = Vector3.ONE * radio; add_child(m); m.global_position = pos + Vector3(0, 0.14, 0); m.reset_physics_interpolation()
	var t := create_tween(); t.tween_method(func(x: float): m.material_override.set_shader_parameter("t", x), 0.0, 1.0, dura).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); t.tween_callback(m.queue_free)

func _disco(modo: int, col: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(2, 2); m.mesh = q; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var s := ShaderMaterial.new(); s.shader = sh.anillo; s.set_shader_parameter("modo", modo); s.set_shader_parameter("color", col); s.render_priority = 2; m.material_override = s; return m

func peligro(pos: Vector3, radio: float, dura: float, col := Color("ff4438"), medio := PI, giro := 0.0) -> MeshInstance3D:
	## Telegraph on the ground: fills up and disappears exactly when the blow lands.
	var m := _disco(1 if medio >= PI else 2, col); m.material_override.set_shader_parameter("medio", medio); add_child(m); m.global_position = pos + Vector3(0, 0.16, 0); m.rotation.y = giro; m.scale = Vector3.ONE * radio; m.reset_physics_interpolation()
	var t := m.create_tween(); t.tween_method(func(x: float): m.material_override.set_shader_parameter("t", x), 0.0, 1.0, dura); t.tween_callback(m.queue_free); return m

var suave := false            # set around rapid light hits: they may not turn the target into a strobe
func flash(nodo: Node3D, s := 0.08, mat: Material = null) -> void:
	if suave:
		var ya := Time.get_ticks_msec(); if ya - int(nodo.get_meta("t_flash", -9999)) < 420: return
		nodo.set_meta("t_flash", ya); s = 0.05
	var mm := mat if mat else blanco
	var ms: Array = nodo.get_meta("mallas") if nodo.has_meta("mallas") else nodo.find_children("*", "MeshInstance3D", true, false)
	for m in ms: m.material_overlay = mm
	await get_tree().create_timer(s, true, false, true).timeout
	if is_instance_valid(nodo):
		for m in ms: if is_instance_valid(m) and m.material_overlay == mm: m.material_overlay = null

func rayo(a: Vector3, b: Vector3, col: Color) -> void:
	var im := ImmediateMesh.new(); var m := MeshInstance3D.new(); m.mesh = im; m.material_override = _solido(col.lerp(Color.WHITE, 0.5), 2.0); m.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 10:
		var p := a.lerp(b, i / 9.0) + (Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.28 if i > 0 and i < 9 else Vector3.ZERO)
		var w := 0.07 * (1.0 - absf(i / 9.0 - 0.5)); im.surface_add_vertex(p + Vector3(0, w, 0)); im.surface_add_vertex(p - Vector3(0, w, 0))
	im.surface_end(); var t := create_tween(); t.tween_property(m, "transparency", 1.0, 0.16); t.tween_callback(m.queue_free)
