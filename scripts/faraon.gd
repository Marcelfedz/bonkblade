class_name Faraon
extends Jefe
## Napkhamun. A floating head in a nightcap and two loose hands. Every big effort sends him back to sleep: that is the moment.
const BASE := {"y": 2.1, "tx": 0.0, "tz": 0.0, "ab": 1.0}
var man := {}                # hands: where they are and where they want to be
var fuera := Vector3.ZERO    # while getting up, how far from his place
var ojos: Node3D
var parp: Node3D
var haces: Node3D
var t_z := 0.0

func _ready() -> void:
	tipo = "faraon"; radio = 2.5; alto = 6.2; tono = Color("ffd25a"); tierra = Color(0.92, 0.78, 0.52); pose = BASE.duplicate(); meta = BASE.duplicate(); refuerzo = ["momia", "momia", "escarabajo", "momia"]
	j.cab = _nodo(self, Vector3(0, 2.1, 0)); _parte(j.cab, "fa_cabeza"); ojos = _parte(j.cab, "fa_ojos"); parp = _parte(j.cab, "fa_parpados")
	for s in [-1.0, 1.0]: var n := _nodo(self, Vector3.ZERO); n.top_level = true; var x := _parte(n, "fa_mano"); x.scale = Vector3(1.0 if s < 0 else -1.0, 1, 1); man[s] = {"n": n, "p": global_position, "q": global_position, "b": Basis(), "v": 7.0, "libre": true}
	luz = OmniLight3D.new(); luz.light_color = Color("ffe08a"); luz.omni_range = 13.0; luz.light_energy = 0.0; luz.position = Vector3(0, 2.0, 2.6); j.cab.add_child(luz); set_meta("mallas", mallas)

func _lado() -> Vector3: return Vector3.UP.cross(mira).normalized()
func _pon(s: float, p: Vector3, abajo: Vector3, dedos: Vector3, v := 9.0) -> void:
	## Sends a hand somewhere: which way the palm faces, which way the fingers point.
	var h: Dictionary = man[s]; h.libre = false; h.q = p; h.v = v; var y := -abajo.normalized(); var x := y.cross(dedos).normalized(); h.b = Basis(x, y, x.cross(y))

func _posar(dt: float) -> void:
	var y: float = pose.y + sin(reloj * 1.6) * 0.18 * pose.ab; j.cab.position = Vector3(0, y, 0) + global_basis.inverse() * fuera; j.cab.rotation = Vector3(pose.tx + 0.04 * sin(reloj * 1.1), 0, pose.tz + 0.05 * sin(reloj * 0.9)); ojos.visible = pose.ab > 0.5; parp.visible = not ojos.visible
	var l := _lado()
	for s in man:
		var h: Dictionary = man[s]; if h.libre: h.q = global_position + fuera + l * -s * 4.3 + mira * 1.3 + Vector3(0, 2.7 + sin(reloj * 1.9 + s) * 0.35, 0) + (Vector3(0, -2.2, 0) if pose.ab < 0.5 else Vector3.ZERO); h.b = Basis(l, Vector3.UP, mira).rotated(l, 0.5 if pose.ab > 0.5 else 0.0); h.v = 6.0
		var k := 1.0 - exp(-float(h.v) * dt); h.p = (h.p as Vector3).lerp(h.q, k); h.n.global_transform = Transform3D(h.n.global_basis.orthonormalized().slerp((h.b as Basis).orthonormalized(), k), h.p)
	if pose.ab < 0.5 and not muerto or estado == "muere" and pose.ab < 0.5:
		t_z -= dt; if t_z <= 0.0: t_z = 0.55; _zeta()

func _zeta() -> void:
	var x := Modelos.pieza("zeta"); x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; juego.add_child(x); x.global_position = j.cab.global_position + Vector3(0, 3.4, 0) + mira * 1.6; x.rotation.y = atan2(mira.x, mira.z); x.scale = Vector3.ONE * 0.2; x.reset_physics_interpolation(); var a := x.global_position + Vector3(randf_range(-1.6, 1.6), 3.2, 0)
	var t := x.create_tween().set_parallel(); t.tween_property(x, "global_position", a, 1.7); t.tween_property(x, "scale", Vector3.ONE * 0.95, 1.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_property(x, "rotation:z", randf_range(-0.6, 0.6), 1.7); t.chain().tween_property(x, "scale", Vector3.ONE * 0.01, 0.2); t.chain().tween_callback(x.queue_free)

func desmontar() -> void: estado = "cine"; fuera = -mira * 17.0 + Vector3(0, 0.6, 0); meta = {"y": 1.2, "tx": -1.3, "tz": 0.0, "ab": 0.0}; pose = meta.duplicate(); for s in man: man[s].p = global_position + fuera; man[s].q = man[s].p
func montar(dura: float) -> void:
	## Both hands grab the edge of the bed, and up he comes, half asleep.
	var c := global_position; var b := -mira * 17.0; var l := _lado(); for s in man: _pon(s, c + b * 0.86 + l * -s * 3.2 + Vector3(0, 4.0, 0), Vector3.DOWN, mira, 8.0)
	Sfx.en("piedra1", c + b, 8.0, 0.6); Fx.sacudir(0.6); await get_tree().create_timer(dura * 0.35).timeout; if not is_inside_tree(): return
	Sfx.en("deshincha", c + b, 4.0, 0.5); meta = {"y": 4.6, "tx": -0.45, "tz": 0.2, "ab": 0.0}; suave = 3.0; var t := create_tween(); t.tween_property(self, "fuera", b * 0.92 + Vector3(0, 1.5, 0), dura * 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT); t.tween_property(self, "fuera", Vector3.ZERO, dura * 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT); await t.finished
	if is_inside_tree(): for s in man: man[s].libre = true
func encender() -> void: meta = BASE.duplicate(); pose.ab = 1.0; Sfx.en("bien", global_position, 6.0, 0.6); luz.create_tween().tween_property(luz, "light_energy", 2.6, 0.3)
func rugir() -> void:
	meta = {"y": 3.3, "tx": -0.35, "tz": 0.0, "ab": 1.0}; suave = 10.0; Sfx.en("rugido", global_position + Vector3(0, 4, 0), 10.0, 0.75 if fase == 1 else 0.9); Fx.sacudir(1.0); var l := _lado(); for s in man: _pon(s, global_position + l * -s * 5.6 + Vector3(0, 6.0, 0), mira, Vector3.UP, 9.0)
	for i in 3: get_tree().create_timer(0.25 * i).timeout.connect(func(): if is_inside_tree(): Fx.anillo(global_position, 13.0, tono, 0.7); Fx.sacudir(0.4))
	get_tree().create_timer(1.2).timeout.connect(func(): if is_inside_tree(): for s in man: man[s].libre = true)
func _enfada() -> void: ojos.material_override = Fx._solido(Color("ff4a3a"), 1.6); luz.light_color = Color("ff6a4a"); luz.light_energy = 5.0; tono = Color("ff9a4a")

func _agonia() -> void:
	## One last enormous yawn. This time nobody will wake him.
	dura_agonia = 3.4; _fuera_haces(); suave = 4.0; meta = {"y": 4.4, "tx": -0.55, "tz": 0.0, "ab": 1.0}; Sfx.en("deshincha", global_position, 8.0, 0.4); var l := _lado(); for s in man: _pon(s, global_position + l * -s * 5.0 + Vector3(0, 7.0, 0), -mira, Vector3.UP, 4.0)
	await get_tree().create_timer(1.3).timeout; if not is_inside_tree(): return
	pose.ab = 0.0; meta = {"y": 0.0, "tx": -0.2, "tz": 1.15, "ab": 0.0}; suave = 5.0; for s in man: _pon(s, global_position + mira * 2.6 + l * -s * 1.2 + Vector3(0, 0.6, 0), Vector3.DOWN, l * s + mira * 0.3, 4.0)
	await get_tree().create_timer(0.55).timeout; if is_inside_tree(): Sfx.en("golpe_pesado", global_position, 8.0, 0.6); Fx.sacudir(0.9); Fx.particulas("polvo", global_position, Vector3.UP, tierra, 2.2); Fx.anillo(global_position, 9.0, tono)

func _pensar(dt: float, v: Vector3, d: float) -> void:
	if estado != "va": return
	espera -= dt; if d > 0.1: mira = mira.slerp(v / d, 1.0 - exp(-4.0 * dt)).normalized() if mira.dot(v / d) > -0.95 else mira.rotated(Vector3.UP, 0.08)
	suave = 6.0; meta = BASE.duplicate(); if d > 6.0: global_position = juego.mundo.contener(global_position + mira * (2.6 if fase == 1 else 3.6) * dt, juego.isla, true, 3.0)
	if espera > 0.0 or juego.jugador.estado == "muerto": return
	var op := ["palma", "palmada", "mirada", "tormenta"]; op.erase(ultimo); _empieza(op.pick_random())

func _siesta(id: int, s: float) -> void:
	## Out like a light. In the second half he snores hard enough to shake the floor.
	if not _sigue(id): return
	meta = {"y": 0.15, "tx": 0.12, "tz": 0.42, "ab": 0.0}; suave = 7.0; pose.ab = 0.0; debil = 1.8; for q in man: man[q].libre = true
	Fx.texto(global_position + Vector3(0, 7.0, 0), "¡Se ha dormido! Pégale", 42, Color("9dff8a"), 1.7); Sfx.en("bien", global_position, 4.0); var t0 := reloj; var ronca := 1.0
	while reloj - t0 < s:
		await get_tree().physics_frame
		if not _sigue(id): return
		if reloj - t0 > ronca: ronca += 1.35; Sfx.en("deshincha", global_position, 0.0, 0.45, 0.05); if fase == 2: _onda(global_position)
	pose.ab = 1.0; Sfx.en("bien", global_position, 2.0, 0.6); _acaba(0.7)

func _palma() -> void:
	## Swats at the hero like a fly.
	var id := ataque_id; var n := 3 if fase == 1 else 5; meta.y = 3.0
	for i in n:
		var s := 1.0 if i % 2 == 0 else -1.0; var t0 := reloj; var sigue := 0.55 if fase == 1 else 0.4; var q := Vector3.ZERO
		while reloj - t0 < sigue:
			await get_tree().physics_frame
			if not _sigue(id): return
			mira = _hacia().normalized(); q = _suelo(juego.jugador.global_position + juego.jugador.velocity * 0.12, 1.5); _pon(s, q + Vector3(0, 7.5, 0), Vector3.DOWN, mira, 11.0)
		var av := 0.6 if fase == 1 else 0.48; Fx.peligro(q, 2.9, av); Sfx.en("aviso", q, -3.0, 0.7); await get_tree().create_timer(av - 0.12, false, true).timeout
		if not _sigue(id): return
		_pon(s, q + Vector3(0, 0.45, 0), Vector3.DOWN, mira, 34.0); await get_tree().create_timer(0.12, false, true).timeout
		if not _sigue(id): return
		_golpe(q, 2.9, 1.0); if fase == 2 and i == n - 1: _onda(q)
		await _t(0.22); if not _sigue(id): return
		man[s].libre = true
	_siesta(id, 3.0)

func _palmada() -> void:
	## Both hands close on whoever stands between them.
	var id := ataque_id
	for i in (2 if fase == 1 else 3):
		mira = _hacia().normalized(); var l := _lado(); var q := _suelo(juego.jugador.global_position + juego.jugador.velocity * 0.2, 1.5); var av := 0.95 if i == 0 else 0.7
		for s in man: _pon(s, q + l * -s * 7.0 + Vector3(0, 1.7, 0), l * s, mira, 12.0)
		Fx.peligro(q, 2.7, av); Sfx.en("aviso", q, -2.0, 0.9); await get_tree().create_timer(av - 0.1, false, true).timeout
		if not _sigue(id): return
		for s in man: _pon(s, q + l * -s * 0.75 + Vector3(0, 1.7, 0), l * s, mira, 38.0)
		await get_tree().create_timer(0.1, false, true).timeout; if not _sigue(id): return
		Sfx.en("campo_roto", q, 4.0, 0.7); _golpe(q, 2.7, 1.05); await _t(0.4)
		if not _sigue(id): return
	for s in man: man[s].libre = true
	_acaba(1.0)

func _fuera_haces() -> void: if haces: haces.queue_free(); haces = null
func _mirada() -> void:
	## Eye beams sweep the floor. They can be jumped.
	var id := ataque_id; var n := 2 if fase == 1 else 3; meta = {"y": 1.3, "tx": 0.18, "tz": 0.0, "ab": 1.0}; Fx.texto(global_position + Vector3(0, 7.2, 0), "¡Salta los rayos!", 42, Color("8ffff0"), 1.2); Sfx.en("hechizo", global_position, 4.0, 0.6)
	haces = Node3D.new(); add_child(haces); haces.top_level = true; haces.global_position = Vector3(global_position.x, juego.mundo.suelo(global_position) + 0.55, global_position.z); var col := Color("5affe8") if fase == 1 else Color("ff6a4a"); var a0 := atan2(mira.x, mira.z) + PI / n
	for i in n:
		var p := Node3D.new(); p.rotation.y = i * TAU / n; haces.add_child(p)
		for q in [[0.55, 0.9, col], [0.2, 1.5, Color.WHITE]]: var x := MeshInstance3D.new(); x.mesh = Fx._caja(Vector3(q[0], q[0], 24.0)); var mt := Fx._solido(q[2], q[1]); mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mt.albedo_color.a = 0.5 if q[0] > 0.3 else 1.0; x.material_override = mt; x.position.z = 13.5; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; p.add_child(x)
	haces.rotation.y = a0; haces.scale = Vector3(0.12, 0.12, 1.0); haces.reset_physics_interpolation(); await _t(0.9); if not _sigue(id): _fuera_haces(); return
	haces.scale = Vector3.ONE; Sfx.en("rayo", global_position, 4.0, 0.6); Fx.sacudir(0.4); var giro := 1.0 if randf() < 0.5 else -1.0; var w := (0.85 if fase == 1 else 0.8) * giro; var t0 := reloj; var dura := 4.6
	while reloj - t0 < dura:
		await get_tree().physics_frame
		if not _sigue(id): _fuera_haces(); return
		var dt := get_physics_process_delta_time(); haces.rotation.y += w * dt; mira = Vector3(sin(haces.rotation.y), 0, cos(haces.rotation.y)); var v: Vector3 = juego.jugador.global_position - haces.global_position; if fmod(reloj, 0.5) < dt: Sfx.en("campo", global_position, -4.0, 0.6)
		if fmod(reloj, 0.08) < dt: Fx.particulas("chispa", juego.mundo.contener(haces.global_position + mira * randf_range(4, 20), juego.isla, true, 1.0), Vector3.UP, col, 0.8)
		if v.y > 0.35: continue
		for i in n: var d := Vector3(sin(haces.rotation.y + i * TAU / n), 0, cos(haces.rotation.y + i * TAU / n)); var f := Vector3(v.x, 0, v.z).dot(d); if f > 1.5 and Vector2(v.x - d.x * f, v.z - d.z * f).length() < 0.62: juego.jugador.recibir(dano * 0.8, haces.global_position, 8.0)
	_fuera_haces(); _siesta(id, 2.8)

func _tormenta() -> void:
	## Breathes in: everything slides towards him. Then breathes out.
	var id := ataque_id; meta = {"y": 1.6, "tx": -0.25, "tz": 0.0, "ab": 1.0}; var l := _lado(); for s in man: _pon(s, global_position + l * -s * 3.4 + mira * 1.5 + Vector3(0, 3.2, 0), mira, Vector3.UP, 6.0)
	Fx.texto(global_position + Vector3(0, 7.2, 0), "¡Corre, que aspira!", 42, Color("ffe0a0"), 1.2); Sfx.en("deshincha", global_position, 6.0, 0.6); var R := 6.4; Fx.peligro(global_position, R, 3.0); var t0 := reloj
	while reloj - t0 < 3.0:
		await get_tree().physics_frame
		if not _sigue(id): return
		var h: Jugador = juego.jugador; var v := _hacia(); if h.estado in ["mover", "atacar", "herido"] and v.length() > 1.5: h.impulso = -v.normalized() * (4.6 if fase == 1 else 5.4)
		if fmod(reloj, 0.05) < 0.017: var a := randf() * TAU; var p := global_position + Vector3(cos(a), 0, sin(a)) * randf_range(6, 15); Fx.particulas("polvo", p + Vector3(0, 0.6, 0), (global_position - p).normalized() + Vector3(0, 0.2, 0), tierra, 2.0)
		for e in juego.enemigos: if e is Enemigo and not e.muerto and e.global_position.distance_to(global_position) > 3.0: e.impulso = (global_position - e.global_position).normalized() * 4.0
	Sfx.en("rugido", global_position, 6.0, 1.1); _golpe(global_position, R, 1.2); if fase == 2: _onda(global_position)
	for i in 10: Fx.particulas("polvo", global_position + Vector3(cos(i * 0.63), 0.1, sin(i * 0.63)) * 4.0, Vector3(cos(i * 0.63), 0.4, sin(i * 0.63)), tierra, 2.4)
	for s in man: man[s].libre = true
	await _t(0.5); _siesta(id, 2.6)

func _morir() -> void: _fuera_haces(); super()
