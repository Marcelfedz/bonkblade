class_name Payaso
extends Jefe
## Mister Boing. A jack-in-the-box with a long spring and two loose gloves.
const BASE := {"cx": 0.0, "cy": 6.0, "cz": 0.6, "inc": 0.0, "ladeo": 0.0, "man": 0.1, "tapa": -2.1, "aplasta": 1.0, "manivela": 0.0}
var aros: Array = []
var manos: Array[Node3D] = []
var destino: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]   # world targets of the gloves
var libres := [true, true]    # gloves floating beside the box
var giro_m := [Vector3.ZERO, Vector3.ZERO]
var vel_c := Vector3.ZERO
var cab := Vector3(0, 6, 0.6)
var suave_m := 7.0

func _ready() -> void:
	tipo = "payaso"; radio = 2.6; alto = 6.8; tono = Color("ff8ac0"); tierra = Color(0.9, 0.78, 0.6); pose = BASE.duplicate(); meta = BASE.duplicate(); refuerzo = ["osito", "osito", "peonza", "pato"]
	j.raiz = _nodo(self, Vector3.ZERO); j.caja = _nodo(j.raiz, Vector3.ZERO); _parte(j.caja, "py_caja"); j.tapa = _nodo(j.caja, Vector3(0, 3.55, -2.1)); _parte(j.tapa, "py_tapa"); j.man_m = _nodo(j.caja, Vector3(2.2, 1.7, 0)); _parte(j.man_m, "py_manivela")
	for i in 9: aros.append(_parte(j.raiz, "py_muelle"))
	j.cab = _nodo(j.raiz, Vector3(0, 6, 0.6)); _parte(j.cab, "py_cabeza"); j.man = _nodo(j.cab, Vector3(0, 0.5, 0)); _parte(j.man, "py_mandibula")
	for i in 2: var g := _nodo(self, Vector3(4.0 * (1 if i == 0 else -1), 3, 1)); g.top_level = true; var x := _parte(g, "py_mano"); x.scale = Vector3(1.25 * (1 if i == 0 else -1), 1.25, 1.25); manos.append(g)
	luz = OmniLight3D.new(); luz.light_color = Color("ffb0d8"); luz.omni_range = 12.0; luz.light_energy = 0.0; luz.position = Vector3(0, 4, 3); add_child(luz); set_meta("mallas", mallas)

func _posar(dt: float) -> void:
	# The head chases its target like a weight on a spring, so every move wobbles.
	var q := Vector3(pose.cx, pose.cy, pose.cz); vel_c += (q - cab) * 95.0 * dt; vel_c *= exp(-6.5 * dt); cab += vel_c * dt; if not muerto: j.cab.position = cab
	var lado := cab - Vector3(0, 3.4, 0)
	if not muerto: j.cab.rotation = Vector3(pose.inc + clampf(vel_c.z * 0.03, -0.5, 0.5), 0, pose.ladeo - clampf(vel_c.x * 0.03, -0.5, 0.5) + 0.06 * sin(reloj * 1.6))
	j.man.rotation.x = pose.man + 0.04 * sin(reloj * 3.0); j.tapa.rotation.x = pose.tapa; j.man_m.rotation.x = pose.manivela; j.caja.scale = Vector3(2.0 - pose.aplasta, pose.aplasta, 2.0 - pose.aplasta)
	for i in aros.size(): var k := (i + 0.5) / aros.size(); var p := Vector3(0, 3.0 * pose.aplasta, 0).lerp(cab, k); p += Vector3(lado.x, 0, lado.z) * (k * k - k) * 0.35; aros[i].position = p; aros[i].rotation = Vector3(lado.z, 0, -lado.x) * 0.06 * k; aros[i].scale = Vector3.ONE * (1.0 - 0.25 * k)
	for i in 2:
		if libres[i] and is_inside_tree(): var s := 1.0 if i == 0 else -1.0; destino[i] = global_transform * Vector3(4.3 * s, 3.4 + 0.5 * sin(reloj * 2.0 + i * 2.0), 1.6); giro_m[i] = Vector3(-0.5, rotation.y, 0.3 * s)
		manos[i].global_position = manos[i].global_position.lerp(destino[i], 1.0 - exp(-suave_m * dt)); manos[i].rotation = manos[i].rotation.lerp(giro_m[i], 1.0 - exp(-9.0 * dt))

func desmontar() -> void:
	estado = "cine"; meta.merge({"tapa": 0.0, "cy": 1.6, "cz": 0.0, "aplasta": 1.0}, true); pose = meta.duplicate(); cab = Vector3(0, 1.6, 0); j.cab.visible = false
	for a in aros: a.visible = false
	for i in 2: manos[i].visible = false; manos[i].global_position = global_position + Vector3(0, 1.5, 0)

func montar(dura: float) -> void:
	## The crank turns slower and slower, a pause, and out it comes.
	suave = 6.0; var n := 7
	for i in n:
		meta.manivela = -TAU * 0.5 * (i + 1); Sfx.en("alma%d" % [2, 4, 5, 4, 2, 0, 1][i], global_position, 2.0, 0.5, 0.0, 0.0); Fx.sacudir(0.08); await get_tree().create_timer(dura * 0.62 * (0.07 + 0.026 * i) / 1.04).timeout
	await get_tree().create_timer(dura * 0.2).timeout
	j.cab.visible = true
	for a in aros: a.visible = true
	for i in 2: manos[i].visible = true; manos[i].scale = Vector3.ONE * 0.2; create_tween().tween_property(manos[i], "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	suave = 30.0; meta = BASE.duplicate(); meta.cy = 6.6; Sfx.en("muelle", global_position, 8.0, 0.8, 0.0); Sfx.en("explosion", global_position, 2.0, 1.3); Fx.particulas("confeti", global_position + Vector3(0, 4, 0), Vector3.UP, Color.WHITE, 2.2); Fx.particulas("confeti", global_position + Vector3(0, 5, 0), Vector3.UP, Color.WHITE, 1.6); Fx.anillo(global_position, 9.0, tono, 0.6); Fx.sacudir(0.9)
func encender() -> void: create_tween().tween_property(luz, "light_energy", 2.4, 0.5); meta.cy = 6.0; suave = 8.0
func rugir() -> void:
	suave = 9.0; meta = BASE.duplicate(); meta.merge({"cy": 7.0, "inc": -0.35, "man": 0.75}, true); Sfx.en("risa", global_position, 9.0, 0.8 if fase == 1 else 0.66); Fx.sacudir(0.8)
	for i in 3: get_tree().create_timer(0.3 * i).timeout.connect(func(): Fx.anillo(global_position, 12.0, tono, 0.7); Fx.particulas("confeti", global_position + Vector3(0, 6, 0), Vector3.UP, Color.WHITE, 1.6); Sfx.en("bocina", global_position, 2.0, 1.0 - 0.1 * i, 0.0, 0.0))
func _enfada() -> void: luz.light_color = Color("ff5a5a"); luz.light_energy = 4.0
func _agonia() -> void:
	## The head comes loose and flies about like an untied balloon, then drops back on the box, tiny.
	dura_agonia = 3.6; suave = 30.0; libres = [true, true]; var h: Node3D = j.cab; Sfx.en("risa", global_position, 6.0, 0.6); await get_tree().create_timer(0.35).timeout; Sfx.en("deshincha", global_position, 9.0, 1.0); var c := global_position; h.top_level = true
	for a in aros: a.visible = false
	var t := create_tween(); t.tween_method(func(k: float):
		var a := k * 21.0; var r := 5.5 * sin(k * PI) + 0.4; var q := c + Vector3(cos(a) * r, 5.2 + sin(k * 27.0) * 1.9 * (1.0 - k), sin(a * 1.3) * r); h.look_at_from_position(h.global_position.lerp(q, 0.5), q + Vector3(0.01, 0, 0)); h.rotate_object_local(Vector3.FORWARD, k * 30.0); h.scale = Vector3.ONE * lerpf(1.0, 0.3, k)
		if fmod(k, 0.05) < 0.012: Fx.particulas("confeti", h.global_position), 0.0, 1.0, 2.5); await t.finished
	var p := h.global_position; t = create_tween(); t.tween_property(h, "global_position", c + Vector3(0, 3.7, 0), 0.35).from(p).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); t.parallel().tween_property(h, "rotation", Vector3(0, rotation.y, 0), 0.35); await t.finished; Sfx.en("bocina", c, 4.0, 1.7); meta.aplasta = 0.85; Fx.particulas("confeti", c + Vector3(0, 4, 0))

func _pensar(dt: float, v: Vector3, d: float) -> void:
	if estado != "va": return
	espera -= dt; if d > 0.1: mira = v.normalized()
	suave = 7.0; suave_m = 7.0; libres = [true, true]; meta = BASE.duplicate(); meta.cx = 0.5 * sin(reloj * 1.7); meta.man = 0.15 + 0.12 * sin(reloj * 5.0)
	if espera <= 0.0 and juego.jugador.estado != "muerto":
		var op: Array = ["manotazo", "palmada", "cabezazo", "bombas", "brinco"] if d < 9.0 else ["brinco", "cabezazo", "bombas", "manotazo"]
		if fase == 2: op.append("carrusel"); op.append("carrusel")
		while ultimo in op: op.erase(ultimo)
		_empieza(op.pick_random())

func _manotazo() -> void:
	var id := ataque_id
	for i in (3 if fase == 1 else 5):
		var k := i % 2; libres[k] = false; var p := _suelo(juego.jugador.global_position + juego.jugador.velocity * 0.25, 1.0); suave_m = 11.0; destino[k] = p + Vector3(0, 5.5, 0); giro_m[k] = Vector3(0, rotation.y, 0); Fx.peligro(p, 2.4, 0.68 if fase == 1 else 0.52); meta.cx = 1.2 * (1 if k == 0 else -1); await _t(0.62)
		if not _sigue(id): return
		suave_m = 38.0; destino[k] = p + Vector3(0, 0.45, 0); await _t(0.09)
		if not _sigue(id): return
		Fx.anillo(p, 3.0, tono); Fx.particulas("confeti", p, Vector3.UP); Fx.particulas("polvo", p, Vector3.UP, tierra, 1.5); Fx.sacudir(0.5); Sfx.en("golpe_pesado", p, 3.0, 1.0); Sfx.en("bocina", p, -4.0, 0.7); _alcanza(p, 2.5, 0.85, 12.0); await _t(0.2)
		if not _sigue(id): return
	await _t(0.35); if _sigue(id): _acaba(0.8)

func _palmada() -> void:
	## Two gloves close on the hero. Jumping does not help: get out from between them.
	var id := ataque_id; libres = [false, false]; var p := _suelo(juego.jugador.global_position, 1.0); var l := Vector3(mira.z, 0, -mira.x); suave_m = 9.0; Sfx.en("aviso", global_position, -3.0, 0.8)
	for i in 2: var s := 1.0 if i == 0 else -1.0; destino[i] = p + l * 6.0 * s + Vector3(0, 1.5, 0); giro_m[i] = Vector3(0, rotation.y, -PI / 2 * s)
	for i in [-1, 0, 1]: Fx.peligro(p + l * 2.0 * i, 1.7, 0.85 if fase == 1 else 0.68)
	await _t(0.85); if not _sigue(id): return
	suave_m = 34.0
	for i in 2: destino[i] = p + l * 0.6 * (1.0 if i == 0 else -1.0) + Vector3(0, 1.5, 0)
	await _t(0.1); if not _sigue(id): return
	Sfx.en("golpe_pesado", p, 6.0, 1.2); Fx.anillo(p, 4.0, tono); Fx.particulas("confeti", p + Vector3(0, 1.5, 0), Vector3.UP, Color.WHITE, 1.8); Fx.sacudir(0.7); var v: Vector3 = juego.jugador.global_position - p; v.y = 0; if absf(v.dot(l)) < 3.6 and absf(v.dot(mira)) < 1.9: juego.jugador.recibir(dano, p, 10.0)
	await _t(0.6); if _sigue(id): _acaba(0.9)

func _cabezazo() -> void:
	## Stretches across the ring and gets stuck: the moment to hit back.
	var id := ataque_id; mira = _hacia().normalized(); var d := clampf(_hacia().length(), 4.0, 12.0); var p := _suelo(global_position + mira * d, 1.0); suave = 8.0; meta = BASE.duplicate(); meta.merge({"cz": -2.6, "cy": 6.8, "inc": -0.5, "man": 0.7}, true); Fx.peligro(p, 2.7, 0.95 if fase == 1 else 0.76); Sfx.en("risa", global_position, 0.0, 1.3); await _t(0.92)
	if not _sigue(id): return
	suave = 40.0; meta.merge({"cz": global_position.distance_to(p), "cy": 0.6, "inc": 0.9, "man": 0.2}, true); vel_c = Vector3(0, -8, 40); Sfx.en("muelle", global_position, 8.0, 0.9); await _t(0.16)
	if not _sigue(id): return
	_golpe(p, 2.8, 1.1); Fx.particulas("confeti", p, Vector3.UP, Color.WHITE, 1.6); radio = maxf(2.6, global_position.distance_to(p) - 0.5); debil = 1.7; Fx.texto(p + Vector3(0, 3.6, 0), "¡Atascado! Pégale", 38, Color("9dff8a"), 1.5); await _t(1.9); radio = 2.6; debil = 1.0
	if not _sigue(id): return
	suave = 9.0; meta = BASE.duplicate(); Sfx.en("muelle", global_position, 4.0, 1.2); await _t(0.4); if _sigue(id): _acaba(0.6)

func _bombas() -> void:
	var id := ataque_id; suave = 8.0; meta = BASE.duplicate(); meta.merge({"cy": 6.8, "inc": -0.4, "man": 0.9}, true); Sfx.en("risa", global_position, 3.0, 1.0); await _t(0.5)
	for i in (6 if fase == 1 else 10):
		if not _sigue(id): return
		Sfx.en("muelle", global_position, -4.0, 1.5); meta.cx = randf_range(-1.2, 1.2); juego.lanzar_bomba(j.cab.global_position + Vector3(0, 1, 0), _suelo(juego.jugador.global_position + (juego.jugador.velocity * 0.6 if i % 3 == 0 else Vector3(randf_range(-6, 6), 0, randf_range(-6, 6)))), dano * 0.75, 1.15); await _t(0.22)
	await _t(0.9); if _sigue(id): _acaba(0.7)

func _brinco() -> void:
	var id := ataque_id
	for i in (1 if fase == 1 else 2):
		suave = 12.0; meta = BASE.duplicate(); meta.merge({"cy": 3.9, "aplasta": 0.7, "cz": 0.0}, true); await _t(0.45)
		if not _sigue(id): return
		var q := _suelo(juego.jugador.global_position, 3.0); q.y = global_position.y; Fx.peligro(q, 4.0, 0.9); Sfx.en("muelle", global_position, 8.0, 0.6); suave = 16.0; meta.merge({"cy": 7.6, "aplasta": 1.2}, true); var de := global_position; var t := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS); t.tween_method(func(k: float): global_position = de.lerp(q, k) + Vector3(0, sin(k * PI) * 7.5, 0), 0.0, 1.0, 0.9); await t.finished
		if not _sigue(id): return
		suave = 30.0; meta.merge({"cy": 4.4, "aplasta": 0.72}, true); _golpe(q, 4.0, 1.1); _onda(q); await _t(0.55)
		if not _sigue(id): return
	await _t(0.3); if _sigue(id): _acaba(0.8)

func _carrusel() -> void:
	## Gloves sweep the ring at ankle height: jump twice a turn.
	var id := ataque_id; libres = [false, false]; suave_m = 10.0; meta = BASE.duplicate(); meta.merge({"cy": 7.2, "man": 0.8}, true); suave = 7.0; Fx.peligro(global_position, 9.5, 1.0); Fx.texto(global_position + Vector3(0, 8.4, 0), "¡Salta los guantes!", 42, Color("ffd27a"), 1.2); Sfx.en("risa", global_position, 4.0, 1.15); var a := rotation.y
	for i in 2: destino[i] = global_position + Vector3(sin(a + PI * i), 0.06, cos(a + PI * i)) * 6.0
	await _t(1.0); var t0 := reloj; var pega := 0.0; suave_m = 30.0
	while reloj - t0 < 4.2:
		await get_tree().physics_frame
		if not _sigue(id): return
		var dt := get_physics_process_delta_time(); a += dt * 3.1; pega -= dt
		for i in 2:
			var q := global_position + Vector3(sin(a + PI * i), 0, cos(a + PI * i)) * 6.2; destino[i] = q + Vector3(0, 0.6, 0); giro_m[i] = Vector3(0, a + PI * i + PI / 2, 0); manos[i].rotation = giro_m[i]
			# The whole arm hurts, not just the glove.
			var v := _hacia(); var dif := absf(wrapf(atan2(v.x, v.z) - a - PI * i, -PI, PI)) * v.length()
			if pega <= 0.0 and v.length() < 7.8 and v.length() > 3.0 and dif < 1.1 and juego.jugador.global_position.y - global_position.y < 1.0: if juego.jugador.recibir(dano * 0.7, global_position, 12.0): pega = 0.8
		if fmod(reloj, 0.2) < dt: Fx.particulas("confeti", manos[0].global_position, Vector3.UP); Sfx.en("tajo_pesado", manos[1].global_position, -4.0, 1.2)
	_acaba(0.9)
