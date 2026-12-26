class_name Golem
extends Jefe
## Boss of Skyshards. Built from loose rocks and animated by blending poses, so every attack reads clearly.
const BASE := {"bob": 0.0, "tx": 0.06, "ty": 0.0, "cab": 0.0, "hLx": -0.15, "hLz": 0.28, "hRx": -0.15, "hRz": -0.28, "cL": -0.45, "cR": -0.45, "pL": 0.0, "pR": 0.0}
var mat: ShaderMaterial
var m := 0

func preparar(g, isla: int) -> void: super(g, isla); m = Partida.tema() if Partida.tema() < 3 else 0; tipo = "golem"; pose = BASE.duplicate(); meta = BASE.duplicate(); tono = [Color("ffa060"), Color("7fdcff"), Color("ff8ae0")][m]; tierra = [Color(0.6, 0.5, 0.6), Color(0.85, 0.92, 1.0), Color(0.55, 0.8, 0.7)][m]

func _ready() -> void:
	var esc: Node = load(["res://models/golem.glb", "res://models/golem2.glb", "res://models/golem3.glb"][m]).instantiate(); var p := {}
	for q in esc.find_children("*", "MeshInstance3D", true, false): p[String(q.name)] = q.mesh; Modelos.materiales(q.mesh)
	esc.free(); mat = Modelos.lava(); mat.set_shader_parameter("fuerza", 0.15)
	j.raiz = _nodo(self, Vector3.ZERO); j.cadera = _nodo(j.raiz, Vector3(0, 1.85, 0)); _pieza(j.cadera, p.torso, Vector3(0, 1.3, 0)); j.cab = _nodo(j.cadera, Vector3(0, 2.75, 0.25)); _pieza(j.cab, p.cabeza, Vector3(0, 0.25, 0))
	for s in ["L", "R"]:
		var k := 1.0 if s == "L" else -1.0; j["h" + s] = _nodo(j.cadera, Vector3(k * 1.75, 2.1, 0)); _pieza(j["h" + s], p.brazo, Vector3(0, -0.45, 0)); j["c" + s] = _nodo(j["h" + s], Vector3(0, -1.15, 0)); _pieza(j["c" + s], p.puno, Vector3(0, -0.85, 0))
		j["p" + s] = _nodo(j.raiz, Vector3(k * 0.8, 1.75, 0)); _pieza(j["p" + s], p.muslo, Vector3(0, -0.4, 0)); _pieza(j["p" + s], p.pie, Vector3(0, -1.2, 0.15))
	luz = OmniLight3D.new(); luz.light_color = tono; luz.omni_range = 11.0; luz.light_energy = 0.0; luz.position = Vector3(0, 1.2, 1.8); j.cadera.add_child(luz)
	refuerzo = ["esbirro", "esbirro", "esbirro", "picaro"]; set_meta("mallas", mallas)

func _pieza(p: Node3D, m: Mesh, pos: Vector3) -> void:
	var x := MeshInstance3D.new(); x.mesh = m; x.position = pos; p.add_child(x); mallas.append(x)
	for i in m.get_surface_count(): if m.surface_get_material(i) == Modelos.mat("lava"): x.set_surface_override_material(i, mat)

func desmontar() -> void:
	## Lies around the arena as harmless rocks before the entrance.
	for i in mallas.size():
		var m: MeshInstance3D = mallas[i]; m.set_meta("casa", m.position); var a := i * 2.4; m.top_level = true
		m.global_position = global_position + Vector3(cos(a) * (2.0 + 0.35 * i), 0.1, sin(a) * (2.0 + 0.35 * i)); m.rotation = Vector3(a, a * 0.7, 0)

func montar(dura: float) -> void:
	## Feet first, head last.
	var orden := mallas.duplicate(); orden.sort_custom(func(a, b): return a.get_parent().global_position.y + a.get_meta("casa").y < b.get_parent().global_position.y + b.get_meta("casa").y)
	for i in orden.size():
		var m: MeshInstance3D = orden[i]; var t := create_tween(); var de := m.global_transform; t.tween_interval(dura * i / orden.size())
		t.tween_method(func(k: float):
			var fin: Transform3D = m.get_parent().global_transform * Transform3D(Basis(), m.get_meta("casa")); var x := de.interpolate_with(fin, k); x.origin.y += sin(k * PI) * 1.6; m.global_transform = x, 0.0, 1.0, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		t.tween_callback(func(): m.top_level = false; m.transform = Transform3D(Basis(), m.get_meta("casa")); m.reset_physics_interpolation(); Sfx.en("piedra%d" % (i % 3), m.global_position, 5.0, 0.6, 0.0); Fx.sacudir(0.28); Fx.particulas("polvo", m.global_position, Vector3.UP, tierra, 1.4))
	estado = "cine"; meta = BASE.duplicate(); meta.tx = 0.45; meta.cab = 0.5; pose = meta.duplicate()

func encender() -> void: var t := create_tween(); t.tween_method(func(x: float): mat.set_shader_parameter("fuerza", x); luz.light_energy = x * 2.6, 0.15, 1.3, 0.7)

func rugir() -> void:
	meta = BASE.duplicate(); meta.merge({"tx": -0.32, "cab": -0.5, "hLz": 1.15, "hRz": -1.15, "hLx": -0.5, "hRx": -0.5, "cL": -0.9, "cR": -0.9}, true); suave = 11.0; Sfx.en("rugido", global_position + Vector3(0, 4, 0), 10.0, 1.0 if fase == 1 else 0.9); Fx.sacudir(1.0)
	for i in 3: get_tree().create_timer(0.25 * i).timeout.connect(func(): Fx.anillo(global_position, 13.0, Color("ffb070"), 0.7); Fx.sacudir(0.5))

func _posar(_dt: float) -> void:
	var resp := sin(reloj * 1.8) * 0.05; j.raiz.position.y = pose.bob; j.cadera.rotation = Vector3(pose.tx + resp * 0.5, pose.ty, 0); j.cadera.position.y = 1.85 + resp; j.cab.rotation.x = pose.cab
	for s in ["L", "R"]: j["h" + s].rotation = Vector3(pose["h" + s + "x"], 0, pose["h" + s + "z"]); j["c" + s].rotation.x = pose["c" + s]; j["p" + s].rotation.x = pose["p" + s]

func _pensar(dt: float, v: Vector3, d: float) -> void:
	if estado != "va": return
	var h: Jugador = juego.jugador; espera -= dt; mira = v.normalized() if d > 0.1 else mira; suave = 8.0; meta = BASE.duplicate()
	if d > 4.4 and h.estado != "muerto":
		var vel := 2.3 if fase == 1 else 3.1; global_position = juego.mundo.contener(global_position + mira * vel * dt, juego.isla, true, 2.0); paso += dt * vel * 1.05; var s := sin(paso * 1.6)
		meta.pL = s * 0.5; meta.pR = -s * 0.5; meta.hLx = -0.15 - s * 0.4; meta.hRx = -0.15 + s * 0.4; meta.ty = s * 0.12
		if fmod(paso * 1.6, PI) < dt * vel * 1.7: Sfx.en("golpe_pesado", global_position, -5.0, 0.8, 0.2); Fx.sacudir(0.16); Fx.particulas("polvo", global_position, Vector3.UP, tierra)
	if espera <= 0.0 and h.estado != "muerto": _elegir(d)

func _enfada() -> void: mat.set_shader_parameter("fuerza", 2.2); luz.light_energy = 5.0
func _agonia() -> void:
	## Falls to its knees, one arm drops off, the core overloads.
	dura_agonia = 2.5; meta = BASE.duplicate(); meta.merge({"tx": -0.35, "cab": -0.7, "hLz": 1.3, "hRz": -1.3}, true); suave = 6.0; Sfx.en("rugido", global_position, 8.0, 0.7); create_tween().tween_method(func(x: float): mat.set_shader_parameter("fuerza", x), 2.0, 9.0, 4.5); await get_tree().create_timer(0.9).timeout
	suave = 9.0; meta.merge({"bob": -0.95, "tx": 0.5, "cab": 0.5, "pL": -1.0, "pR": -1.1, "hLz": 0.3, "hRx": -0.9, "hRz": -0.2}, true); await get_tree().create_timer(0.25).timeout; Sfx.en("golpe_pesado", global_position, 8.0, 0.6); Fx.sacudir(0.8); Fx.particulas("polvo", global_position, Vector3.UP, tierra, 2.2); Fx.anillo(global_position, 7.0, tono)
	await get_tree().create_timer(0.45).timeout; var x: MeshInstance3D = j.cL.get_child(0); var g := x.global_transform; x.top_level = true; x.global_transform = g; create_tween().tween_property(x, "global_position", Vector3(g.origin.x, global_position.y + 0.7, g.origin.z) + global_basis.x * 1.2, 0.45).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT); Sfx.en("piedra0", g.origin, 8.0, 0.6); await get_tree().create_timer(0.4).timeout; suave = 4.0; meta.merge({"tx": -0.15, "cab": -0.8}, true)

func _elegir(d: float) -> void:
	var op: Array = ["aplasta", "barrido"] if d < 6.5 else ["rocas", "salto"]
	if m == 1: op.append("puas")
	if m == 2: op.append("esporas")
	if fase == 2: op.append("ondas"); if d < 6.5: op.append("rocas")
	op.erase(ultimo); _empieza(op.pick_random())

func _aplasta() -> void:
	var id := ataque_id; meta = BASE.duplicate(); meta.merge({"tx": -0.3, "hLx": -2.9, "hRx": -2.9, "hLz": 0.12, "hRz": -0.12, "cL": -0.5, "cR": -0.5, "cab": -0.2}, true); suave = 6.0; var p := global_position + mira * 3.9; Fx.peligro(p, 3.7, 1.0 if fase == 1 else 0.8); Sfx.en("aviso", global_position, -4.0, 0.5)
	await _t(0.95); if not _sigue(id): return
	suave = 32.0; meta.merge({"tx": 0.75, "hLx": -1.15, "hRx": -1.15, "cL": -0.1, "cR": -0.1, "cab": -0.3, "bob": -0.25}, true); await _t(0.09); if not _sigue(id): return
	_golpe(p, 3.8); await _t(0.75); if _sigue(id): _acaba(1.0)

func _barrido() -> void:
	var id := ataque_id; meta = BASE.duplicate(); meta.merge({"ty": -1.0, "hRx": -1.2, "hRz": -1.35, "cR": -0.2, "tx": 0.15}, true); suave = 6.0; Fx.peligro(global_position, 6.0, 0.85 if fase == 1 else 0.68, Color("ff4438"), 1.45, atan2(mira.x, mira.z)); Sfx.en("aviso", global_position, -4.0, 0.6); var m := mira
	await _t(0.8); if not _sigue(id): return
	suave = 17.0; meta.merge({"ty": 1.25, "hRx": -1.45, "hRz": 0.35, "tx": 0.4}, true); Sfx.en("tajo_pesado", global_position, 6.0, 0.6); await _t(0.12); if not _sigue(id): return
	var v: Vector3 = juego.jugador.global_position - global_position; v.y = 0; Fx.sacudir(0.4); Fx.particulas("polvo", global_position + m * 3.5, m, tierra, 2.0)
	if v.length() < 6.1 and acos(clampf(m.dot(v.normalized()), -1, 1)) < 1.5: juego.jugador.recibir(dano * 0.85, global_position, 17.0)
	await _t(0.55); if _sigue(id): _acaba(0.9)

func _rocas() -> void:
	var id := ataque_id; rugir(); await _t(0.7); if not _sigue(id): return
	for i in (6 if fase == 1 else 9):
		if not _sigue(id): return
		var q: Vector3 = juego.jugador.global_position + (Vector3.ZERO if i % 3 == 0 else Vector3(randf_range(-5, 5), 0, randf_range(-5, 5))); q = juego.mundo.contener(q, juego.isla, true, 1.5); q.y = juego.mundo.suelo(q); _roca(q); await _t(0.2)
	await _t(1.0); if _sigue(id): _acaba(0.8)

func _salto() -> void:
	var id := ataque_id; meta = BASE.duplicate(); meta.merge({"bob": -0.6, "tx": 0.55, "hLx": 0.7, "hRx": 0.7}, true); suave = 9.0; await _t(0.55); if not _sigue(id): return
	var q: Vector3 = juego.mundo.contener(juego.jugador.global_position, juego.isla, true, 3.0); q.y = global_position.y; Fx.peligro(q, 4.3, 0.95); Sfx.en("tajo_pesado", global_position, 5.0, 0.5); meta.merge({"tx": -0.2, "hLx": -2.7, "hRx": -2.7}, true)
	var de := global_position; var t := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS); t.tween_method(func(k: float): global_position = de.lerp(q, k) + Vector3(0, sin(k * PI) * 6.5, 0), 0.0, 1.0, 0.95); await t.finished; if not _sigue(id): return
	suave = 30.0; meta.merge({"tx": 0.7, "hLx": -1.0, "hRx": -1.0, "bob": -0.45}, true); _golpe(q, 4.3, 1.15); if fase == 2: _onda(q)
	await _t(0.9); if _sigue(id): _acaba(1.0)

func _puas() -> void:
	## Ice spikes run along the ground towards the hero.
	var id := ataque_id; meta = BASE.duplicate(); meta.merge({"tx": -0.2, "hRx": -2.8, "cR": -0.4, "hLz": 0.6}, true); suave = 7.0; Sfx.en("aviso", global_position, -4.0, 0.8); await _t(0.55); if not _sigue(id): return
	suave = 26.0; meta.merge({"tx": 0.65, "hRx": -1.0, "bob": -0.2}, true); _golpe(global_position + mira * 3.0, 2.4, 0.7)
	for giro in ([0.0] if fase == 1 else [-0.38, 0.0, 0.38]):
		var d: Vector3 = (juego.jugador.global_position - global_position); d.y = 0; d = d.normalized().rotated(Vector3.UP, giro)
		for i in 7: _pua(global_position + d * (4.2 + 2.1 * i), 0.35 + 0.13 * i)
	await _t(1.5); if _sigue(id): _acaba(0.8)

func _pua(p: Vector3, tarda: float) -> void:
	if juego.mundo.contener(p, juego.isla, true, 0.5).distance_to(p) > 0.4: return
	p.y = juego.mundo.suelo(p); Fx.peligro(p, 1.35, tarda, Color("4cc8ff")); await get_tree().create_timer(tarda, false, true).timeout; if muerto or not is_inside_tree(): return
	var x := Modelos.pieza("pua"); juego.add_child(x); x.global_position = p - Vector3(0, 3.0, 0); x.rotation.y = randf() * TAU; x.reset_physics_interpolation(); Sfx.en("piedra2", p, 2.0, 1.5, 0.04); Fx.particulas("magia", p, Vector3.UP, Color("a8f0ff")); Fx.sacudir(0.12)
	var t := x.create_tween(); t.tween_property(x, "global_position:y", p.y, 0.1); t.tween_interval(0.5); t.tween_property(x, "global_position:y", p.y - 3.2, 0.35); t.tween_callback(x.queue_free)
	var v: Vector3 = juego.jugador.global_position - p; v.y = 0; if v.length() < 1.45: if juego.jugador.recibir(dano * 0.7, p, 8.0): juego.jugador.frio = 1.6

func _esporas() -> void:
	## Poison clouds that stay on the ground for a while.
	var id := ataque_id; rugir(); await _t(0.6); if not _sigue(id): return
	for i in (4 if fase == 1 else 6):
		var q: Vector3 = juego.jugador.global_position + (Vector3.ZERO if i == 0 else Vector3(randf_range(-7, 7), 0, randf_range(-7, 7))); q = juego.mundo.contener(q, juego.isla, true, 1.5); q.y = juego.mundo.suelo(q); juego.veneno(q, 2.5, 5.0, dano * 0.3)
	await _t(0.9); if _sigue(id): _acaba(0.6)

func _ondas() -> void:
	var id := ataque_id; meta = BASE.duplicate(); meta.merge({"tx": -0.35, "hLx": -3.0, "hRx": -3.0, "hLz": 0.5, "hRz": -0.5}, true); suave = 7.0; Fx.texto(global_position + Vector3(0, 6.6, 0), "¡Esquiva la onda!", 40, Color("ffd27a"), 1.0); await _t(0.9)
	for i in 3:
		if not _sigue(id): return
		suave = 28.0; meta.merge({"tx": 0.7, "hLx": -1.1, "hRx": -1.1, "bob": -0.2}, true); await _t(0.1); if not _sigue(id): return
		_golpe(global_position + mira * 2.5, 2.6, 0.8); _onda(global_position); await _t(0.45); if not _sigue(id): return
		suave = 9.0; meta.merge({"tx": -0.35, "hLx": -3.0, "hRx": -3.0, "bob": 0.0}, true); await _t(0.55)
	if _sigue(id): _acaba(1.3)

