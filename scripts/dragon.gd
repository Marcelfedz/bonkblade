class_name Dragon
extends Jefe
## Scorchwing. Bites, sweeps its tail, breathes fire, takes off and bombs the arena.
const BASE := {"y": 2.35, "tx": 0.0, "cu": 0.0, "cy": 0.0, "cab": 0.0, "man": 0.08, "ala": 0.55, "plie": 1.0, "cola": 0.0, "colay": 0.0, "pata": 0.0, "giro": 0.0}
var cuello: Array = []
var cola: Array = []
var alas: Array = []
var patas: Array = []
var chorro: GPUParticles3D
var volando := 0.0           # 0 ground, 1 flapping hard

func _ready() -> void:
	tipo = "dragon"; radio = 2.5; alto = 5.2; tono = Color("ff8a3a"); tierra = Color(0.6, 0.55, 0.6); pose = BASE.duplicate(); meta = BASE.duplicate(); refuerzo = ["guardia", "ballestero", "gargola", "gargola"]
	j.raiz = _nodo(self, Vector3.ZERO); j.cuerpo = _nodo(j.raiz, Vector3(0, 2.35, 0)); _parte(j.cuerpo, "dr_cuerpo")
	var p: Node3D = _nodo(j.cuerpo, Vector3(0, 0.45, 1.9))
	for i in 5: cuello.append(p); _parte(p, "dr_cuello"); p = _nodo(p, Vector3(0, 0, 0.8))
	j.cab = p; _parte(p, "dr_cabeza"); j.man = _nodo(p, Vector3(0, -0.12, 0.35)); _parte(j.man, "dr_mandibula"); j.boca = _nodo(p, Vector3(0, 0.0, 2.3)); p = _nodo(j.cuerpo, Vector3(0, 0.05, -2.0))
	for i in 7:
		cola.append(p); var x := _parte(p, "dr_cola"); x.scale = Vector3.ONE * (1.0 - 0.105 * i); p = _nodo(p, Vector3(0, 0, -0.9 * (1.0 - 0.09 * i)))
	cola.append(p); var fin := _parte(p, "dr_colafin"); fin.scale = Vector3.ONE * 0.62
	for s in [1.0, -1.0]:
		var a := _nodo(j.cuerpo, Vector3(0.95 * s, 0.85, 0.7)); var x := _parte(a, "dr_ala"); x.scale.x = s; x.rotation.x = -PI / 2; alas.append(a)
		for z in [1.25, -1.35]: var q := _nodo(j.cuerpo, Vector3(1.15 * s, -0.35, z)); _parte(q, "dr_muslo"); var pie := _nodo(q, Vector3(0, -1.62, 0.12)); _parte(pie, "dr_pie"); patas.append(q)
	luz = OmniLight3D.new(); luz.light_color = Color("ff8a3a"); luz.omni_range = 12.0; luz.light_energy = 0.0; j.boca.add_child(luz)
	chorro = GPUParticles3D.new(); chorro.amount = 150; chorro.lifetime = 0.75; chorro.emitting = false; chorro.local_coords = false; chorro.visibility_aabb = AABB(Vector3.ONE * -20, Vector3.ONE * 40); var pm := ParticleProcessMaterial.new(); Fx._mat(pm, 15.0, 20.0, 9.0, 2.0, 0.6, 1.7); pm.direction = Vector3(0, 0, 1)
	var c := CurveTexture.new(); var k := Curve.new(); k.max_value = 4.0; k.add_point(Vector2(0, 0.5)); k.add_point(Vector2(0.6, 2.2)); k.add_point(Vector2(1, 0)); c.curve = k; pm.scale_curve = c; var g := Gradient.new(); g.set_color(0, Color(1.0, 0.78, 0.2)); g.set_color(1, Color(0.45, 0.05, 0.03)); g.add_point(0.35, Color(1.0, 0.42, 0.06)); var gt := GradientTexture1D.new(); gt.gradient = g; pm.color_ramp = gt
	chorro.process_material = pm; chorro.draw_pass_1 = Fx._bola(0.2); var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.vertex_color_use_as_albedo = true; chorro.material_override = mt; chorro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; j.boca.add_child(chorro)
	set_meta("mallas", mallas)

func _posar(_dt: float) -> void:
	var r := reloj; var res := sin(r * 1.7) * 0.05; j.cuerpo.position.y = pose.y + res + volando * sin(r * 7.0) * 0.25; j.cuerpo.rotation = Vector3(pose.tx, pose.giro, 0)
	# The neck is an S: up from the shoulders, then level towards the prey.
	var forma := [-0.85, -0.35, 0.15, 0.4, 0.45]
	for i in 5: cuello[i].rotation = Vector3(forma[i] + pose.cu * (0.5 if i < 2 else -0.22) + sin(r * 1.7 - i * 0.6) * 0.03, pose.cy * 0.24 + sin(r * 0.9 - i * 0.5) * 0.035, 0)
	j.cab.rotation = Vector3(0.22 + pose.cab, pose.cy * 0.2, 0); j.man.rotation.x = pose.man + 0.03 * sin(r * 2.0)
	for i in cola.size(): cola[i].rotation = Vector3(-0.13 + 0.05 * i + pose.cola * 0.1 + sin(r * 1.3 - i * 0.6) * 0.03, pose.colay * 0.2 + sin(r * 1.1 - i * 0.55) * 0.09, 0)
	var bate := sin(r * 7.0) * 0.75 * volando
	for i in 2: var s := 1.0 if i == 0 else -1.0; alas[i].rotation = Vector3(0.0, s * (pose.plie * 1.05), s * (pose.ala + bate)); alas[i].scale = Vector3.ONE * lerpf(1.0, 0.72, clampf(pose.plie, 0, 1))
	for i in 4: patas[i].rotation.x = sin(paso * 2.0 + (0.0 if i in [0, 3] else PI)) * 0.45 * (1.0 if estado == "va" and volando < 0.1 else 0.0) + pose.pata

func desmontar() -> void: visible = false
func montar(dura: float) -> void:
	## Comes down out of the dark in a spiral and lands hard.
	visible = true; estado = "cine"; volando = 1.0; meta.merge({"y": 2.6, "plie": 0.0, "ala": 0.2, "pata": 0.7, "cola": 0.5}, true); pose = meta.duplicate(); var c := global_position; var ry := rotation.y; Sfx.en("dragon", c, 8.0, 1.1)
	var t := create_tween(); t.tween_method(func(k: float): var a := (1.0 - k) * 4.4; var r := (1.0 - k) * 24.0; global_position = c + Vector3(sin(a) * r, (1.0 - k) * (1.0 - k) * 26.0, cos(a) * r); rotation.y = lerp_angle(a - PI / 2, ry, smoothstep(0.75, 1.0, k)), 0.0, 1.0, maxf(0.3, dura)).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	for i in 5: get_tree().create_timer(dura * i / 5.0).timeout.connect(func(): Sfx.en("aleteo", global_position, 6.0, 0.8, 0.0))
	t.tween_callback(func(): volando = 0.0; suave = 14.0; meta = BASE.duplicate(); meta.y = 1.9; Fx.anillo(c, 13.0, tono, 0.7); Fx.particulas("polvo", c, Vector3.UP, tierra, 2.2); Fx.particulas("cascote", c, Vector3.UP, Color.WHITE, 1.4); Fx.sacudir(1.0); Sfx.en("golpe_pesado", c, 8.0, 0.6))
func encender() -> void: suave = 7.0; meta = BASE.duplicate(); create_tween().tween_property(luz, "light_energy", 1.6, 0.5)

func rugir() -> void:
	suave = 8.0; meta = BASE.duplicate(); meta.merge({"cu": -0.9, "cab": -0.35, "man": 0.85, "plie": 0.0, "ala": 0.95, "y": 2.7, "tx": -0.12}, true); Sfx.en("dragon", global_position, 10.0, 0.9 if fase == 1 else 0.78); Fx.sacudir(1.0); _sopla(0.7)
	for i in 3: get_tree().create_timer(0.25 * i).timeout.connect(func(): Fx.anillo(global_position, 13.0, tono, 0.7); Fx.sacudir(0.5))

func _sopla(s: float) -> void: chorro.emitting = true; luz.light_energy = 6.0; Sfx.en("fuego", global_position, 6.0, 1.0, 0.3); get_tree().create_timer(s).timeout.connect(func(): chorro.emitting = false; luz.light_energy = 1.6)
func _enfada() -> void: tono = Color("ff5a2a")
func _puede_enfadarse() -> bool: return volando < 0.1
func _agonia() -> void:
	## Tries to take off one last time and comes down on its side.
	dura_agonia = 3.4; chorro.emitting = false; var y0: float = juego.mundo.suelo(global_position); suave = 7.0; volando = 1.0; meta = BASE.duplicate(); meta.merge({"cu": -0.9, "cab": -0.4, "man": 0.9, "plie": 0.0, "ala": 0.3, "pata": 0.8, "y": 2.6}, true); Sfx.en("dragon", global_position, 9.0, 0.85); var t := create_tween(); t.tween_property(self, "global_position:y", y0 + 6.5, 1.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	for i in 4: get_tree().create_timer(0.3 * i).timeout.connect(func(): Sfx.en("aleteo", global_position, 8.0, 0.7, 0.0, 0.0))
	await t.finished; volando = 0.0; suave = 5.0; meta.merge({"cu": 0.9, "cab": 0.6, "man": 0.5, "plie": -0.1, "ala": 0.9, "tx": 0.35}, true); Sfx.en("dragon", global_position, 6.0, 0.6); t = create_tween(); t.tween_property(self, "global_position:y", y0, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); t.parallel().tween_property(self, "rotation:z", 0.3, 0.7); await t.finished
	suave = 22.0; meta.merge({"y": 1.25, "cu": 1.15, "cab": 0.5, "ala": -0.3, "tx": 0.0, "cola": -0.6, "pata": 1.0}, true); Sfx.en("golpe_pesado", global_position, 10.0, 0.5); Fx.sacudir(1.0); Fx.anillo(global_position, 12.0, tierra, 0.8)
	for i in 6: Fx.particulas("polvo", global_position + Vector3(cos(i), 0, sin(i)) * 3.0, Vector3.UP, tierra, 2.2)
	await get_tree().create_timer(0.7).timeout; suave = 3.0; meta.merge({"cu": -0.3, "cab": -0.5, "man": 0.7}, true)

func _pensar(dt: float, v: Vector3, d: float) -> void:
	if estado != "va": return
	var h: Jugador = juego.jugador; espera -= dt; if d > 0.1: mira = v.normalized()
	suave = 7.0; meta = BASE.duplicate(); meta.cy = clampf(wrapf(atan2(v.x, v.z) - rotation.y, -PI, PI), -1.3, 1.3)
	if d > 6.0 and h.estado != "muerto":
		var vel := 3.0 if fase == 1 else 4.0; global_position = juego.mundo.contener(global_position + mira * vel * dt, juego.isla, true, 3.0); paso += dt * vel
		if fmod(paso, 1.57) < dt * vel: Sfx.en("golpe_pesado", global_position, -8.0, 0.9, 0.15); Fx.sacudir(0.12)
	if espera <= 0.0 and h.estado != "muerto":
		var op: Array = ["mordisco", "coletazo", "aliento"] if d < 8.5 else ["aliento", "vuelo", "embestida"]
		if fase == 2: op.append("vuelo")
		op.erase(ultimo); _empieza(op.pick_random())

func _mordisco() -> void:
	var id := ataque_id
	for i in (1 if fase == 1 else 2):
		meta = BASE.duplicate(); meta.merge({"cu": -0.8, "cab": -0.2, "man": 0.75, "tx": -0.08}, true); suave = 8.0; mira = _hacia().normalized(); var p := global_position + mira * clampf(_hacia().length(), 4.0, 6.8); Fx.peligro(p, 2.5, 0.75 if fase == 1 else 0.6); Sfx.en("aviso", global_position, -4.0, 0.6); await _t(0.75)
		if not _sigue(id): return
		suave = 30.0; meta.merge({"cu": 1.25, "cab": 0.25, "man": 0.05, "tx": 0.12, "y": 2.0}, true); Sfx.en("tajo_pesado", p, 5.0, 0.7); await _t(0.1)
		if not _sigue(id): return
		Fx.particulas("cascote", p, Vector3.UP); Fx.sacudir(0.55); Sfx.en("golpe_pesado", p, 2.0); _alcanza(p, 2.6, 1.0, 14.0); await _t(0.45)
		if not _sigue(id): return
	_acaba(0.8)

func _coletazo() -> void:
	## Full turn with the tail along the floor. Jump it.
	var id := ataque_id; meta = BASE.duplicate(); meta.merge({"colay": 1.4, "cola": -0.9, "y": 2.0, "cu": -0.3}, true); suave = 7.0; Fx.peligro(global_position, 8.0, 0.9 if fase == 1 else 0.72); Fx.texto(global_position + Vector3(0, 6.2, 0), "¡Salta!", 42, Color("ffd27a"), 0.9); Sfx.en("aviso", global_position, -2.0, 0.5); await _t(0.9)
	if not _sigue(id): return
	Sfx.en("tajo_pesado", global_position, 8.0, 0.5); var dado := [false]; var t := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS); suave = 20.0; var g0: float = pose.giro
	t.tween_method(func(k: float):
		pose.giro = g0 + k * TAU; meta.giro = pose.giro; var a: float = rotation.y + pose.giro + PI + 0.4; var v := _hacia(); var dif := absf(wrapf(atan2(v.x, v.z) - a, -PI, PI))
		if fmod(k, 0.12) < 0.03: Fx.particulas("polvo", global_position + Vector3(sin(a), 0, cos(a)) * 6.0, Vector3.UP, tierra, 1.2)
		if not dado[0] and not muerto and dif < 0.55 and v.length() < 8.0 and juego.jugador.global_position.y - global_position.y < 0.9: dado[0] = true; juego.jugador.recibir(dano * 0.9, global_position, 16.0), 0.0, 1.0, 0.75)
	await t.finished; pose.giro = 0.0; meta.giro = 0.0
	if not _sigue(id): return
	await _t(0.3); if _sigue(id): _acaba(0.8)

func _aliento() -> void:
	var id := ataque_id; meta = BASE.duplicate(); meta.merge({"cu": -1.0, "cab": -0.3, "man": 0.3, "tx": -0.1}, true); suave = 6.0; Fx.peligro(global_position, 14.0, 0.95 if fase == 1 else 0.76, Color("ff6a2a"), 0.42, atan2(_hacia().x, _hacia().z)); mira = _hacia().normalized(); Sfx.en("aviso", global_position, -2.0, 0.4); Fx.particulas("fuego", j.boca.global_position, Vector3.UP, tono, 1.4); await _t(0.95)
	if not _sigue(id): return
	suave = 12.0; meta.merge({"cu": 0.35, "cab": 0.32, "man": 0.9}, true); var dura := 1.7 if fase == 1 else 2.3; _sopla(dura / (1.0 if fase == 1 else 0.8)); var t0 := reloj; var tic := 0.0
	while reloj - t0 < dura:
		await get_tree().physics_frame
		if not _sigue(id): chorro.emitting = false; return
		# Follows the hero slowly: keep running round it.
		var v := _hacia(); mira = mira.slerp(v.normalized(), 0.018 if fase == 1 else 0.026).normalized(); rotation.y = lerp_angle(rotation.y, atan2(mira.x, mira.z), 0.3); tic -= get_physics_process_delta_time(); Fx.golpe_cam = maxf(Fx.golpe_cam, 0.28)
		if tic <= 0.0: tic = 0.14; Fx.particulas("fuego", global_position + mira * randf_range(5, 12), Vector3.UP, tono, 1.5)
		if v.length() < 13.5 and mira.angle_to(v.normalized()) < 0.36: juego.jugador.recibir(dano * 0.6, global_position, 5.0)
	_acaba(0.9)

func _embestida() -> void:
	var id := ataque_id; meta = BASE.duplicate(); meta.merge({"tx": 0.14, "cu": 0.7, "y": 2.0, "plie": 0.1, "ala": 0.9}, true); suave = 7.0; mira = _hacia().normalized(); var d := mira; var L := minf(16.0, _hacia().length() + 4.0); Sfx.en("aviso", global_position, -2.0, 0.6)
	for i in 5: Fx.peligro(global_position + d * (3.0 + (L - 3.0) * i / 4.0), 2.3, 0.75)
	await _t(0.8); if not _sigue(id): return
	volando = 0.6; Sfx.en("aleteo", global_position, 8.0, 0.7); var de := global_position; var a := _suelo(de + d * L, 3.0); var dado := [false]; var t := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	t.tween_method(func(k: float):
		global_position = de.lerp(a, k); Fx.particulas("polvo", global_position, Vector3.UP, tierra)
		if not dado[0] and not muerto and _alcanza(global_position + d * 2.0, 2.8, 1.0, 18.0): dado[0] = true, 0.0, 1.0, 0.55); await t.finished; volando = 0.0
	if not _sigue(id): return
	Fx.sacudir(0.5); await _t(0.5); if _sigue(id): _acaba(0.8)

func _vuelo() -> void:
	## Up, a pass over the arena dropping fire, and a landing that shakes the floor.
	var id := ataque_id; suave = 6.0; meta = BASE.duplicate(); meta.merge({"plie": 0.0, "ala": 0.2, "pata": 0.7, "cola": 0.4, "y": 2.6}, true); volando = 1.0; Sfx.en("dragon", global_position, 4.0, 1.2); var y0 := global_position.y; var t := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS); t.tween_property(self, "global_position:y", y0 + 9.0, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); await t.finished
	if not _sigue(id): return
	var c: Vector3 = juego.mundo.islas[juego.isla].c if juego.sup == null else juego.mundo.contener(global_position, 0, true, 16.0); c.y = y0; var a0 := atan2(global_position.x - c.x, global_position.z - c.z); var t0 := reloj; var n := 0; var dura := 3.0
	while reloj - t0 < dura:
		await get_tree().physics_frame
		if not _sigue(id): return
		var k := (reloj - t0) / dura; var a := a0 + k * 4.6; var q := c + Vector3(sin(a) * 13.0, 0, cos(a) * 13.0); q.y = y0 + 9.0; mira = (q - global_position); mira.y = 0; mira = mira.normalized(); global_position = global_position.lerp(q, 0.08)
		if fmod(reloj, 0.45) < 0.017: Sfx.en("aleteo", global_position, 4.0, 0.8)
		if k * (6 if fase == 1 else 9) > n: n += 1; meta.man = 0.8; Sfx.en("hechizo", global_position, 4.0, 0.5); _roca(_suelo(juego.jugador.global_position + (juego.jugador.velocity * 0.35 if n % 2 else Vector3(randf_range(-4, 4), 0, randf_range(-4, 4)))), "bomba", 2.6, 0.95, 2.3)
	var fin := _suelo(juego.jugador.global_position, 3.5); fin.y = y0; Fx.peligro(fin, 4.6, 1.0); var de := global_position; mira = (fin - de); mira.y = 0; mira = mira.normalized(); t = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS); t.tween_property(self, "global_position", fin, 0.95).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); await t.finished; volando = 0.0
	if not _sigue(id): return
	suave = 18.0; meta = BASE.duplicate(); meta.y = 1.7; _golpe(fin, 4.6, 1.1); _onda(fin); await _t(1.1); if _sigue(id): _acaba(1.0)
