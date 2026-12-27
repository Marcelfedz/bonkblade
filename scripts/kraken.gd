class_name Kraken
extends Jefe
## Krakabloop. Never leaves its drain: it fights with eight arms. An arm that hits the floor stays there a moment, and hurts as much as the head.
const BASE := {"y": 0.0, "tx": 0.0, "infla": 1.0, "ojo": 1.0}
const N := 7                  # rings per arm
var brazos: Array = []       # {a, nodos, tip, q, lift, l, v, libre, punto}
var ojos: Array[Node3D] = []
var nudo := 0.0
var bajo := false

## What the hero actually hits when an arm lies on the floor: follows the nearest point of it.
class Punto extends Jefe:
	var dueno: Kraken
	var b := {}
	func _ready() -> void: tipo = "brazo"; radio = 1.1; alto = 1.6; vida = 1e9; vida_max = 1e9; estado = "cine"
	func _physics_process(_dt: float) -> void:
		var h: Vector3 = juego.jugador.global_position; var a: Vector3 = dueno.global_position + dueno._dir(b.a) * 4.0; var c: Vector3 = b.tip; var p := Geometry3D.get_closest_point_to_segment(Vector3(h.x, a.y, h.z), a, Vector3(c.x, a.y, c.z)); global_position = p
	func recibir(x: float, e: Vector3, f: bool, c := false, d := false) -> void: if not muerto and dueno._hacia().length() > dueno.radio + 3.2: dueno.recibir(x * 1.25, e, f, c, d); Fx.particulas("magia", global_position + Vector3(0, 0.8, 0), Vector3.UP, Color("ff9ad0"), 1.0)

func _ready() -> void:
	tipo = "kraken"; radio = 4.0; alto = 6.4; tono = Color("ff7ac0"); tierra = Color(0.6, 0.85, 0.95); pose = BASE.duplicate(); meta = BASE.duplicate(); refuerzo = ["pirana", "globo", "pirana", "globo"]
	j.cab = _nodo(self, Vector3.ZERO); _parte(j.cab, "kr_cabeza"); for s in [-1.0, 1.0]: var o := _nodo(j.cab, Vector3(1.35 * s, 2.5, 2.05)); _parte(o, "kr_ojo"); ojos.append(o)
	for i in 8:
		var b := {"a": (i + 0.5) * TAU / 8, "nodos": [], "tip": global_position, "q": global_position, "lift": 3.0, "l": 3.0, "v": 5.0, "libre": true, "punto": null}
		for k in N: var n := _nodo(self, Vector3.ZERO); n.top_level = true; _parte(n, "kr_seg" if k < N - 1 else "kr_punta"); b.nodos.append(n)
		brazos.append(b)
	luz = OmniLight3D.new(); luz.light_color = Color("ff9ad8"); luz.omni_range = 15.0; luz.light_energy = 0.0; luz.position = Vector3(0, 3.5, 4.0); j.cab.add_child(luz); set_meta("mallas", mallas)

func _dir(a: float) -> Vector3: return Vector3(sin(a), 0, cos(a))
func _posar(dt: float) -> void:
	var c := global_position; j.cab.position = Vector3(0, pose.y + 0.2 * sin(reloj * 1.7), 0); j.cab.rotation = Vector3(pose.tx, 0, 0.05 * sin(reloj * 1.2) + 0.35 * sin(reloj * 16.0) * nudo * 0.15); var f: float = pose.infla * (1.0 + 0.03 * sin(reloj * 3.0)); j.cab.scale = Vector3(f, 2.0 - f, f)
	for o in ojos: o.scale = Vector3(1, clampf(pose.ojo * (0.1 if fmod(reloj, 3.7) < 0.12 else 1.0), 0.06, 1.3), 1)
	nudo = maxf(0.0, nudo - dt)
	for b in brazos:
		var d := _dir(b.a); var i := brazos.find(b)
		if b.libre:
			var alza := 4.6 + 1.3 * sin(reloj * 1.5 + i * 1.9); b.q = c + d * (6.4 + 1.2 * sin(reloj * 1.1 + i)) + d.cross(Vector3.UP) * sin(reloj * 1.3 + i * 2.2) * 1.8 + Vector3(0, alza if not bajo else -7.0, 0); b.lift = 3.4; b.v = 4.0
			if nudo > 0.0: b.q = c + _dir(b.a + PI * 0.8) * 2.6 + Vector3(0, 5.2 + 0.7 * sin(i * 2.0 + reloj * 9.0), 0); b.v = 7.0
		var k := 1.0 - exp(-float(b.v) * dt); b.tip = (b.tip as Vector3).lerp(b.q, k); b.l = lerpf(b.l, b.lift, k); var p0 := c + d * 3.1 + Vector3(0, -1.4, 0); var tip: Vector3 = b.tip; var p1: Vector3 = c + d * 4.4 + Vector3(0, b.l, 0); var p2: Vector3 = tip.lerp(p1, 0.35) + Vector3(0, float(b.l) * 0.35, 0); var ant := p0
		for n in N:
			var u := (n + 1.0) / N; var p := p0.bezier_interpolate(p1, p2, tip, u); var t := p - ant; var x: Node3D = b.nodos[n]; var y := t.normalized() if t.length() > 0.01 else Vector3.UP; var z := (d - y * d.dot(y)); z = z.normalized() if z.length() > 0.05 else Vector3.UP.cross(y).normalized(); var g := 1.0 - 0.62 * n / N; x.global_transform = Transform3D(Basis(y.cross(z) * g, y * maxf(0.2, t.length()) , z * g), ant.lerp(p, 0.5)); ant = p

func _brazo(b: Dictionary, q: Vector3, lift: float, v: float) -> void: b.libre = false; b.q = q; b.lift = lift; b.v = v
func _suelta(b: Dictionary) -> void:
	b.libre = true; if b.punto and is_instance_valid(b.punto): b.punto.muerto = true; juego.enemigos.erase(b.punto); b.punto.queue_free()
	b.punto = null
func _tumbado(b: Dictionary) -> void: var p := Punto.new(); p.juego = juego; p.dueno = self; p.b = b; juego.add_child(p); juego.enemigos.append(p); b.punto = p
func _todos_fuera() -> void: for b in brazos: _suelta(b)
func _cerca(a: float) -> Dictionary:
	var r: Dictionary = brazos[0]; var m := 9.0
	for b in brazos: var x := absf(wrapf(b.a - a, -PI, PI)); if b.libre and x < m: m = x; r = b
	return r

func desmontar() -> void: estado = "cine"; bajo = true; meta = {"y": -8.5, "tx": 0.0, "infla": 1.0, "ojo": 1.0}; pose = meta.duplicate(); if juego.sup == null: var c: Vector3 = juego.mundo.islas[juego.isla].c; global_position = Vector3(c.x, juego.mundo.suelo(c), c.z)
func montar(dura: float) -> void:
	## One arm, then another, then all of them, and then what they were holding up.
	var c := global_position; if juego.sup: bajo = true; pose.y = -8.5; for b in brazos: b.tip = c - Vector3(0, 6, 0)
	for i in 8:
		var b: Dictionary = brazos[(i * 3) % 8]; if i == 0: bajo = false; for o in brazos: o.libre = false; o.q = c - Vector3(0, 7, 0); o.tip = o.q
		_brazo(b, c + _dir(b.a) * 9.0 + Vector3(0, 1.0, 0), 6.0, 7.0); Sfx.en("chapuzon", c + _dir(b.a) * 4.0, 6.0, 0.8); Fx.particulas("polvo", c + _dir(b.a) * 4.0, Vector3.UP, tierra, 2.0); Fx.sacudir(0.25); await get_tree().create_timer(dura * 0.07).timeout; if not is_inside_tree(): return
	meta = BASE.duplicate(); meta.infla = 1.12; suave = 5.0; Sfx.en("explosion", c, 4.0, 0.7); Sfx.en("chapuzon", c, 10.0, 0.5); Fx.sacudir(0.9); for i in 5: Fx.particulas("polvo", c + Vector3(0, i, 0), Vector3.UP, tierra, 2.4)
	for i in 3: Fx.anillo(c, 9.0 + 5.0 * i, Color("bff4ff"), 0.7 + 0.2 * i)
func encender() -> void: bajo = false; pose.y = 0.0; meta = BASE.duplicate(); for b in brazos: b.libre = true
func rugir() -> void:
	luz.create_tween().tween_property(luz, "light_energy", 3.0, 0.3); meta = {"y": 1.0, "tx": -0.25, "infla": 1.2, "ojo": 1.25}; suave = 10.0; Sfx.en("rugido", global_position + Vector3(0, 4, 0), 10.0, 0.6 if fase == 1 else 0.75); Fx.sacudir(1.0); for b in brazos: _brazo(b, global_position + _dir(b.a) * 8.0 + Vector3(0, 9.0, 0), 5.0, 9.0)
	for i in 3: get_tree().create_timer(0.25 * i).timeout.connect(func(): if is_inside_tree(): Fx.anillo(global_position, 14.0, tono, 0.7); Fx.sacudir(0.4))
	get_tree().create_timer(1.2).timeout.connect(func(): if is_inside_tree() and not muerto: for b in brazos: b.libre = true)
func _enfada() -> void: _todos_fuera(); tono = Color("ff4a6a"); luz.light_color = tono; luz.light_energy = 5.5; for o in ojos: for x in o.get_children(): x.material_overlay = Fx._solido(Color("ff3a3a"), 0.9); x.material_overlay.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; x.material_overlay.albedo_color.a = 0.35
func _morir() -> void: _todos_fuera(); super()

func _agonia() -> void:
	## Thrashes, swells like a balloon and goes down the drain it came from. Almost.
	dura_agonia = 3.6; suave = 5.0; nudo = 0.0; Sfx.en("deshincha", global_position, 8.0, 0.7); var t0 := reloj
	while reloj - t0 < 2.0:
		await get_tree().physics_frame
		if not is_inside_tree(): return
		for i in 8: if fmod(reloj + i * 0.07, 0.42) < 0.017: var b: Dictionary = brazos[i]; _brazo(b, global_position + _dir(b.a + randf_range(-0.5, 0.5)) * randf_range(6, 14) + Vector3(0, [0.3, 8.0].pick_random(), 0), randf_range(1, 7), 14.0)
		if fmod(reloj, 0.2) < 0.017: Fx.sacudir(0.25); Fx.particulas("polvo", global_position + Vector3(0, 1, 0), Vector3.UP, tierra, 2.0); Sfx.en("chapuzon", global_position, 0.0, 0.8)
	meta = {"y": 1.6, "tx": -0.2, "infla": 1.42, "ojo": 1.3}; for b in brazos: _brazo(b, global_position + _dir(b.a) * 9.0 + Vector3(0, 7.0, 0), 6.0, 5.0)
	await get_tree().create_timer(0.8).timeout; if not is_inside_tree(): return
	meta = {"y": -1.2, "tx": 0.5, "infla": 1.15, "ojo": 0.06}; for b in brazos: _brazo(b, global_position + _dir(b.a) * 13.0 + Vector3(0, 0.3, 0), 0.8, 9.0)
	Sfx.en("golpe_pesado", global_position, 8.0, 0.6); Fx.sacudir(0.9); Fx.anillo(global_position, 14.0, tono)

func _pensar(dt: float, v: Vector3, d: float) -> void:
	if estado != "va": return
	espera -= dt; if d > 0.1: mira = mira.slerp(v / d, 1.0 - exp(-4.0 * dt)).normalized() if mira.dot(v / d) > -0.95 else mira.rotated(Vector3.UP, 0.08)
	suave = 6.0; meta = BASE.duplicate(); if espera > 0.0 or juego.jugador.estado == "muerto": return
	var op := ["latigo", "latigo", "estrella", "tinta", "burbujas", "remolino", "tromba"]; while ultimo in op: op.erase(ultimo)
	_empieza(op.pick_random())

func _cae_brazo(b: Dictionary, L: float, av: float, quieto: float) -> void:
	## Raise, warn along the whole line, slam. Low enough to jump over.
	var id := ataque_id; var d := _dir(b.a); var c := global_position; _brazo(b, c + d * 6.5 + Vector3(0, 9.5, 0), 7.0, 8.0)
	for i in 6: Fx.peligro(_suelo(c + d * (4.5 + (L - 4.5) * i / 5.0), 0.4), 1.7, av)
	await get_tree().create_timer(av - 0.1, false, true).timeout; if not _sigue(id): return
	_brazo(b, c + d * L + Vector3(0, 0.55, 0), 1.0, 30.0); await get_tree().create_timer(0.1, false, true).timeout; if not _sigue(id): return
	Sfx.en("golpe_pesado", c + d * L * 0.6, 6.0, 0.8); Fx.sacudir(0.5); for i in 4: Fx.particulas("polvo", c + d * (5.0 + 3.6 * i), Vector3.UP, tierra, 1.7); Fx.particulas("cascote", c + d * (5.0 + 3.6 * i), Vector3.UP, Color.WHITE, 0.7)
	var v := _hacia(); var f := v.dot(d); if f > 1.0 and f < L + 1.4 and (v - d * f).length() < 1.75 and juego.jugador.global_position.y - c.y < 1.3: juego.jugador.recibir(dano, c + d * f - d, 14.0)
	_tumbado(b); await _t(quieto); _suelta(b)

func _latigo() -> void:
	var id := ataque_id; var n := 4 if fase == 1 else 6; if fase == 1: Fx.texto(global_position + Vector3(0, 8.0, 0), "¡Pega al tentáculo cuando caiga!", 36, Color("ffd0ec"), 1.3)
	for i in n:
		var v: Vector3 = _hacia() + juego.jugador.velocity * Vector3(1, 0, 1) * 0.3; var b := _cerca(atan2(v.x, v.z)); b.a = atan2(v.x, v.z); _cae_brazo(b, clampf(v.length() + 3.0, 11.0, 19.0), 0.8 if fase == 1 else 0.66, 1.5); await _t(0.85 if fase == 1 else 0.7); if not _sigue(id): return
	await _t(1.2); if _sigue(id): _reparte(); _acaba(0.9)

func _reparte() -> void: for i in 8: brazos[i].a = (i + 0.5) * TAU / 8

func _estrella() -> void:
	## All eight at once, twice, and they end up in a knot.
	var id := ataque_id; Fx.texto(global_position + Vector3(0, 8.0, 0), "¡Métete entre dos brazos!", 40, Color("ffd0ec"), 1.2); var a0 := randf() * 0.7
	for w in (2 if fase == 1 else 3):
		for i in 8: brazos[i].a = a0 + (i + 0.5 * w) * TAU / 8; _cae_brazo(brazos[i], 18.0, 1.15 if w == 0 else 0.95, 0.5)
		meta.y = 0.8; meta.infla = 1.12; await _t(1.75 if w == 0 else 1.6); if not _sigue(id): return
	_reparte(); nudo = 3.4; meta = {"y": -0.8, "tx": 0.25, "infla": 0.95, "ojo": 0.6}; debil = 1.8; Fx.texto(global_position + Vector3(0, 8.0, 0), "¡Se ha hecho un nudo! Pégale", 42, Color("9dff8a"), 1.7); Sfx.en("bien", global_position, 4.0); Sfx.en("muelle", global_position, 4.0, 0.6); var t0 := reloj
	while reloj - t0 < 3.4:
		await get_tree().physics_frame
		if not _sigue(id): return
		if fmod(reloj, 0.5) < 0.017: Fx.particulas("magia", global_position + Vector3(0, 6.5, 0), Vector3.UP, Color("ffe08a"), 1.2)
	_acaba(0.6)

func _tinta() -> void:
	var id := ataque_id; meta.infla = 1.25; Sfx.en("deshincha", global_position, 4.0, 1.4); await _t(0.7)
	for i in (6 if fase == 1 else 10):
		if not _sigue(id): return
		var q := _suelo(juego.jugador.global_position + (juego.jugador.velocity * 0.6 if i % 2 == 0 else Vector3(randf_range(-6, 6), 0, randf_range(-6, 6)))); Sfx.en("muelle", global_position, -2.0, 0.5); meta.infla = 0.92 if i % 2 == 0 else 1.15; Fx.particulas("magia", global_position + Vector3(0, 2, 0) + mira * 3.0, mira + Vector3.UP, Color("4a2a8a"), 1.8); juego.lanzar_bomba(global_position + Vector3(0, 3.0, 0) + mira * 2.6, q, dano * 0.6, 1.0); juego.veneno(q, 2.3, 4.0, dano * 0.25, Color("6a4ad8")); await _t(0.24)
	if fase == 2 and _hacia().length() < 14.0: juego.hud.tinta()
	await _t(0.8); if _sigue(id): _acaba(0.9)

func _burbujas() -> void:
	## Slow walls of bubbles with a gap in them.
	var id := ataque_id; meta.infla = 1.2; Sfx.en("hechizo", global_position, 3.0, 0.8); await _t(0.6)
	for w in (3 if fase == 1 else 5):
		if not _sigue(id): return
		var a0 := atan2(mira.x, mira.z); var hueco := randi_range(2, 8); Sfx.en("chapuzon", global_position, 2.0, 1.5); meta.infla = 0.92 if w % 2 == 0 else 1.15
		for i in 11:
			if i == hueco or i == hueco + 1: continue
			var d := _dir(a0 + (i - 5) * 0.2); juego.bola(global_position + d * 4.2 + Vector3(0, 1.1, 0), d, dano * 0.7, Color("8ff0ff")); juego.tiros[-1].v = 8.0; juego.tiros[-1].q = 20.0
		await _t(0.75)
	await _t(0.6); if _sigue(id): _acaba(1.0)

func _remolino() -> void:
	## Somebody pulled the plug.
	var id := ataque_id; Fx.texto(global_position + Vector3(0, 8.0, 0), "¡Nada hacia fuera!", 42, Color("bff4ff"), 1.2); Sfx.en("deshincha", global_position, 6.0, 0.4); meta = {"y": -1.5, "tx": 0.0, "infla": 1.1, "ojo": 1.2}; var R := 8.2; Fx.peligro(global_position, R, 3.2, Color("ff5a8a")); var t0 := reloj
	while reloj - t0 < 3.2:
		await get_tree().physics_frame
		if not _sigue(id): return
		var h: Jugador = juego.jugador; var v := _hacia(); if h.estado in ["mover", "atacar", "herido"] and v.length() > 2.0: var n := v.normalized(); h.impulso = -n * (4.2 if fase == 1 else 4.9) + n.cross(Vector3.UP) * 3.0
		if fmod(reloj, 0.04) < 0.017: var a := reloj * 5.0 + randf(); var p := global_position + _dir(a) * randf_range(6, 16); Fx.particulas("polvo", p + Vector3(0, 0.4, 0), (_dir(a + 1.9)), tierra, 1.8)
	Sfx.en("chapuzon", global_position, 10.0, 0.6); _golpe(global_position, R, 1.2); meta.y = 1.2; if fase == 2: _onda(global_position)
	await _t(0.7); if _sigue(id): _acaba(1.0)

func _tromba() -> void:
	## Jets of water chase the hero.
	var id := ataque_id
	for i in (7 if fase == 1 else 11):
		if not _sigue(id): return
		_chorro(_suelo(juego.jugador.global_position + juego.jugador.velocity * 0.5, 0.8)); await _t(0.36)
	await _t(0.9); if _sigue(id): _acaba(0.9)

func _chorro(p: Vector3) -> void:
	Fx.peligro(p, 2.0, 0.75, Color("5ad8ff")); await get_tree().create_timer(0.75, false, true).timeout; if muerto or not is_inside_tree(): return
	Sfx.en("chapuzon", p, 3.0, 1.1); Fx.sacudir(0.2); for i in 4: Fx.particulas("polvo", p + Vector3(0, i * 1.2, 0), Vector3.UP, tierra, 2.2)
	Fx.anillo(p, 2.8, Color("bff4ff"), 0.4); _alcanza(p, 2.1, 0.75, 8.0)
