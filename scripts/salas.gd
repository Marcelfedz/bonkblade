class_name Salas
extends Node3D
## Secret rooms. One cracked wall per map: break it, step through, win the game inside and take home a hat that is not for sale.
const SALAS := [
	{"nombre": "The Rainy Day Fund", "zona": 0, "juego": "lluvia", "que": "Atrapa 25 monedas antes de que pare de llover", "premio": "nube", "color": Color("8fd0ff")},
	{"nombre": "The Candle Closet", "zona": 1, "juego": "luces", "que": "Cada losa cambia las de al lado: enciéndelas todas", "premio": "cubo", "color": Color("ffb06a")},
	{"nombre": "Disco Duck", "zona": 0, "juego": "patos", "que": "Un pato baila a destiempo: dale", "premio": "pato", "color": Color("ff6ad0")},
	{"nombre": "Bonk Academy", "zona": 2, "juego": "topos", "que": "Bonk a 15 topos en 30 segundos", "premio": "minero", "color": Color("ffc05a")},
	{"nombre": "The Pharaoh's Bathroom", "zona": 0, "juego": "losas", "que": "Memoriza el camino y crúzalo", "premio": "faraon", "color": Color("6affe0")},
	{"nombre": "Kraken's Jump Rope", "zona": 1, "juego": "comba", "que": "Salta la comba 25 segundos sin que te dé", "premio": "buzo", "color": Color("7ad8ff")},
]
const ALTURA := 320.0
const R := 10.2
var juego
var mapa := 0
var dentro := false
var puerta: Node3D
var salida: Node3D
var sala: Node3D
var c := Vector3.ZERO          # centre of the room
var vuelve := Vector3.ZERO
var id := 0
var limite := R
var t_puerta := 0.0
var cosas: Array = []          # nodes of the current game
var cuenta := 0
var ganado := false
var bien_i := -1               # what the test bot should do next

func _ready() -> void: mapa = int(Partida.d.mundo)
func dato() -> Dictionary: return SALAS[mapa]
func hecha() -> bool: return mapa in Partida.d.salas.map(func(x): return int(x))

func pon(z: int) -> void:
	## Called whenever a zone is dressed: puts the crack, or the open doorway if it was already found.
	if puerta: puerta.queue_free(); puerta = null
	if mapa >= Partida.HISTORIA or z != int(dato().zona): return
	for q in juego.rutas.botin.duplicate(): if q.q == "grieta" and q.has("sala"): juego.rutas.botin.erase(q); q.n.queue_free()
	var s: Dictionary = juego.rutas.hueco_en(z); if s.is_empty(): return
	if hecha(): _abre(s.p, s.mira, true); return
	var m := Modelos.pieza("grieta"); juego.rutas.add_child(m); m.position = s.p; m.rotation.y = atan2(s.mira.x, s.mira.z); var l := OmniLight3D.new(); l.light_color = dato().color; l.omni_range = 4.5; l.light_energy = 1.3; l.position = Vector3(0, 1.4, 1.2); m.add_child(l); juego.rutas.botin.append({"q": "grieta", "n": m, "v": 5, "mira": s.mira, "sala": true})

func descubre(p: Vector3, mira: Vector3) -> void: _abre(p, mira, false); juego.hud.rotulo("¡Una sala secreta!", String(dato().nombre), 1.8); Sfx.ui("tesoro", -3.0)

func _abre(p: Vector3, mira: Vector3, ya: bool) -> void:
	puerta = _portal(p, mira, dato().color); add_child(puerta); t_puerta = 1.2
	if not ya: puerta.scale = Vector3.ONE * 0.05; create_tween().tween_property(puerta, "scale", Vector3.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _portal(p: Vector3, mira: Vector3, col: Color) -> Node3D:
	var n := Node3D.new(); n.position = p; n.rotation.y = atan2(mira.x, mira.z); n.add_child(Modelos.pieza("puerta_secreta")); var v := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(3.2, 3.2); v.mesh = q; var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/portal.gdshader"); sm.set_shader_parameter("ruido", Fx.ruido); v.material_override = sm; v.position = Vector3(0, 1.45, 0.05); v.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(v); var l := OmniLight3D.new(); l.light_color = col; l.omni_range = 7.0; l.light_energy = 2.4; l.position = Vector3(0, 1.6, 1.4); n.add_child(l); return n

func limita(p: Vector3, margen: float) -> Vector3: var v := Vector2(p.x - c.x, p.z - c.z); var m := limite - margen * 0.5; return p if v.length() <= m else Vector3(c.x + v.normalized().x * m, p.y, c.z + v.normalized().y * m)

func _physics_process(dt: float) -> void:
	t_puerta -= dt; if t_puerta > 0.0 or juego.modo != "libre": return
	var h: Vector3 = juego.jugador.global_position
	if not dentro and puerta and h.distance_to(puerta.position) < 1.5: entra()
	elif dentro and salida and h.distance_to(salida.position) < 1.5: sale()

func entra() -> void:
	t_puerta = 9.0; juego.modo = "cine"; juego.jugador.estado = "cine"; Sfx.ui("hechizo", 0.0, 0.8); juego.hud.fundido(true); await get_tree().create_timer(0.85).timeout; if not is_inside_tree(): return
	dentro = true; ganado = false; limite = R; vuelve = puerta.position + puerta.global_basis.z * 3.2 + Vector3(0, 0.4, 0); var i: Vector3 = juego.mundo.islas[juego.isla].c; c = Vector3(i.x, i.y + ALTURA, i.z); _monta(); var j: Jugador = juego.jugador; j.global_position = c + Vector3(0, 0.3, 7.6); j.velocity = Vector3.ZERO; j.girar_a(Vector3(0, 0, -1)); j.reset_physics_interpolation(); juego.yaw = 0.0; juego.pitch = -0.42; juego.cam_pos = Vector3.ZERO; j.estado = "mover"; juego.modo = "libre"; _blanco_fuera()
	juego.hud.rotulo(dato().nombre, dato().que, 2.6); juego.hud.pista(dato().que); t_puerta = 1.0; await get_tree().create_timer(2.4).timeout; if dentro and is_inside_tree(): _juega()

func _blanco_fuera() -> void:
	for x in juego.hud.raiz.get_children(): if x.has_meta("fundido"): var t := create_tween(); t.tween_property(x, "color:a", 0.0, 0.6); t.tween_callback(x.queue_free)

func sale() -> void:
	t_puerta = 9.0; id += 1; juego.modo = "cine"; juego.jugador.estado = "cine"; Sfx.ui("hechizo", 0.0, 1.1); juego.hud.fundido(true); await get_tree().create_timer(0.85).timeout; if not is_inside_tree(): return
	_limpia(); dentro = false; sala.queue_free(); sala = null; salida = null; var j: Jugador = juego.jugador; vuelve.y = juego.mundo.suelo(vuelve) + 0.1; j.global_position = vuelve; j.velocity = Vector3.ZERO; j.reset_physics_interpolation(); juego.cam_pos = Vector3.ZERO; j.estado = "mover"; juego.modo = "libre"; _blanco_fuera(); t_puerta = 2.0; juego.hud.estado_ronda(); juego.hud.pista("")

func _monta() -> void:
	sala = Node3D.new(); add_child(sala); sala.position = c; sala.add_child(Modelos.pieza("sala%d" % (mapa + 1))); var cu := StaticBody3D.new(); var cs := CollisionShape3D.new(); var cy := CylinderShape3D.new(); cy.radius = 12.0; cy.height = 1.0; cs.shape = cy; cs.position.y = -0.5; cu.add_child(cs); sala.add_child(cu)
	var b := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 70.0; s.height = 140.0; b.mesh = s; b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var m := ShaderMaterial.new(); m.shader = load("res://shaders/sala.gdshader"); m.set_shader_parameter("ruido", Fx.ruido); var k: Color = dato().color; m.set_shader_parameter("color", k); m.set_shader_parameter("fondo", k.darkened(0.88)); b.material_override = m; sala.add_child(b)
	var l := OmniLight3D.new(); l.light_color = k.lightened(0.4); l.omni_range = 24.0; l.light_energy = 1.6; l.position.y = 9.0; sala.add_child(l); salida = _portal(c + Vector3(0, 0, 9.9), Vector3(0, 0, -1), k); add_child(salida); sala.tree_exited.connect(salida.queue_free)

func _limpia() -> void:
	for q in juego.rutas.botin.duplicate(): if q.q == "enigma" and q.e == self: juego.rutas.botin.erase(q)
	for x in cosas: if is_instance_valid(x): x.queue_free()
	cosas = []; bien_i = -1; limite = R
func _pon(nombre: String, p: Vector3, tam := 1.0) -> Node3D: var n := Node3D.new(); sala.add_child(n); n.position = p; var m := Modelos.pieza(nombre); n.add_child(m); m.name = "m"; n.scale = Vector3.ONE * tam; cosas.append(n); return n
func _blanco(n: Node3D, i: int) -> void: juego.rutas.botin.append({"q": "enigma", "n": n, "i": i, "e": self})
func _t(s: float) -> void: await get_tree().create_timer(s, false).timeout
func _sigue(k: int) -> bool: return is_inside_tree() and dentro and k == id
func golpeado(i: int) -> void: ultimo = i
var ultimo := -1

func _juega() -> void:
	_limpia(); id += 1; cuenta = 0; ultimo = -1; if ganado: return
	call("_" + String(dato().juego), id)

func _falla(texto: String) -> void:
	var k := id; Sfx.ui("ui_no", 0.0, 0.7); Fx.sacudir(0.3); Fx.texto(c + Vector3(0, 3.4, 0), texto, 46, Color("ff9a8a"), 1.4); await _t(1.6); if _sigue(k): _juega()

func _gana() -> void:
	## The hat comes down in a beam of light.
	id += 1; ganado = true; bien_i = -1; var nuevo := not hecha(); var pr: String = dato().premio; _limpia(); Sfx.ui("superada", -2.0); Sfx.ui("tesoro", 0.0); Fx.sacudir(0.4); juego.hud.pista("La puerta te lleva de vuelta"); var h: Vector3 = juego.jugador.global_position; for i in 4: Fx.anillo(h, 4.0 + 2.0 * i, dato().color, 0.6 + 0.15 * i); Fx.particulas("confeti", h + Vector3(0, 2.4, 0), Vector3.UP, Color.WHITE, 1.6)
	juego.soltar_monedas(h + Vector3(0, 4, 0), 300 if nuevo else 40)
	if not nuevo: juego.hud.rotulo("¡Otra vez!", "+40 monedas", 1.6); return
	Partida.d.salas.append(mapa); if not Partida.tiene("cabeza", pr): Partida.d.comprado.append("cabeza:" + pr)
	Partida.guardar(); juego.hud.rotulo("¡%s!" % Partida.CABEZAS[pr][0], "Gorro secreto: ya está en tu vestuario   ·   +300 monedas", 3.0); var g := _pon("cab_" + pr, Vector3(0, 6.0, 0), 1.7); var hz: MeshInstance3D = juego.rutas._haz(dato().color, 14.0, 1.4); hz.material_override.set_shader_parameter("fuerza", 0.15); sala.add_child(hz); cosas.append(hz)
	var t := g.create_tween(); t.tween_property(g, "position:y", 1.6, 1.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); g.create_tween().set_loops().tween_property(g, "rotation:y", TAU, 3.0).as_relative()

# --- The games ----------------------------------------------------------------------------------------
func _lluvia(k: int) -> void:
	var caen: Array = []; var t := 28.0; var tic := 0.0
	while t > 0.0:
		await get_tree().physics_frame; if not _sigue(k): return
		var dt := get_physics_process_delta_time(); t -= dt; tic -= dt
		if tic <= 0.0: tic = 0.34; var a := randf() * TAU; var malo := randf() < 0.22; var n := _pon("bomba" if malo else "moneda", Vector3(cos(a), 0, sin(a)) * randf_range(0.5, 8.0) + Vector3(0, 13, 0), 1.5); var so := Fx.peligro(c + Vector3(n.position.x, 0, n.position.z), 0.9 if not malo else 1.6, 1.7, Color("ffe08a") if not malo else Color("ff4438")); caen.append({"n": n, "malo": malo, "s": so})
		var h: Vector3 = juego.jugador.global_position - c; bien_i = 0; var cerca := 99.0
		for q in caen.duplicate():
			q.n.position.y -= dt * 7.4; q.n.rotation.y += dt * 4.0; var v: Vector3 = q.n.position - h; var l := Vector2(v.x, v.z).length()
			if not q.malo and q.n.position.y < 11.0 and l + q.n.position.y * 0.2 < cerca: cerca = l + q.n.position.y * 0.2; objetivo = c + q.n.position
			if l < 1.35 and v.y < 2.6 and v.y > -0.5:
				caen.erase(q); q.n.queue_free(); if q.malo: Fx.particulas("fuego", c + q.n.position, Vector3.UP, Color("ff8a2e"), 1.6); Sfx.en("explosion", c + q.n.position, -4.0, 1.3); Fx.sacudir(0.4); juego.jugador.empellon(Vector3(-v.x, 0, -v.z).normalized() * 9.0, 0.0); cuenta = maxi(0, cuenta - 3); continue
				cuenta += 1; Sfx.ui("moneda", -4.0, 1.0 + 0.03 * cuenta); Fx.particulas("magia", c + q.n.position, Vector3.UP, Color("ffd25a"), 1.0)
			elif q.n.position.y < 0.1: caen.erase(q); if q.malo: Fx.particulas("fuego", c + q.n.position, Vector3.UP, Color("ff8a2e"), 1.2); Sfx.en("explosion", c + q.n.position, -8.0, 1.5)
			if is_instance_valid(q.n) and q.n.position.y < 0.1: q.n.queue_free()
		juego.hud.pista("%d de 25 monedas   ·   %d s" % [cuenta, ceili(t)]); if cuenta >= 25: _gana(); return
	_falla("¡Casi! Otra vez")
var objetivo := Vector3.ZERO    # for the test bot

func _tinta(n: Node3D, col: Color, e: float) -> void: n.get_node("m").material_override = Fx._solido(col, e)

func _luces(k: int) -> void:
	## Lights out, on foot. Built backwards from the solution, so it can always be solved.
	var L: Array = []; var on: Array = []; for i in 9: L.append(_pon("losa_luz", Vector3((i % 3 - 1) * 2.7, 0, (i / 3 - 1) * 2.7 - 1.0))); on.append(true)
	var cambia := func(i: int) -> void: for q in [[0, 0], [1, 0], [-1, 0], [0, 1], [0, -1]]: var x: int = i % 3 + q[0]; var y: int = i / 3 + q[1]; if x >= 0 and x < 3 and y >= 0 and y < 3: on[y * 3 + x] = not on[y * 3 + x]
	var ps := range(9); ps.shuffle(); camino = ps.slice(0, 4); for i in camino: cambia.call(i)
	var pinta := func() -> void: for i in 9: _tinta(L[i], Color("ffc85a") if on[i] else Color("3a3458"), 1.5 if on[i] else 0.8)
	pinta.call(); var antes := -1; juego.hud.pista("Enciende las nueve losas")
	while true:
		await get_tree().physics_frame; if not _sigue(k): return
		var h: Vector3 = juego.jugador.global_position - c; var aqui := -1; for i in 9: if absf(h.x - L[i].position.x) < 1.15 and absf(h.z - L[i].position.z) < 1.15 and h.y < 0.6: aqui = i
		if aqui >= 0 and aqui != antes: cambia.call(aqui); pinta.call(); camino.erase(aqui); cuenta += 1; Sfx.en("control", c + L[aqui].position, 0.0, 0.8 + 0.1 * on.count(true)); L[aqui].scale = Vector3(1.1, 0.5, 1.1); create_tween().tween_property(L[aqui], "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_BACK); juego.hud.pista("%d de 9 encendidas" % on.count(true))
		antes = aqui; if on.count(false) == 0: await _t(0.5); if _sigue(k): _gana()
		if on.count(false) == 0: return
var camino: Array = []

func _patos(k: int) -> void:
	## Nine ducks and one with no rhythm.
	for r in 3:
		_limpia(); ultimo = -1; var P: Array = []; var raro := randi() % 9; bien_i = raro; var paso: float = [0.62, 0.52, 0.44][r]; var des: float = [0.5, 0.35, 0.25][r]
		for i in 9: var n := _pon("rel_3_4" if i % 2 == 0 else "rel_1_4", Vector3((i % 3 - 1) * 3.6, 0.65, (i / 3 - 1) * 3.4 - 1.2), 1.5); P.append(n); _blanco(n, i)
		juego.hud.pista("¿Quién baila a destiempo?   ·   %d de 3" % (r + 1)); var t := 0.0; var tic := 0
		while ultimo < 0:
			await get_tree().physics_frame; if not _sigue(k): return
			t += get_physics_process_delta_time()
			for i in 9: var f := t / paso + (des if i == raro else 0.0); P[i].position.y = 0.65 + absf(sin(f * PI)) * 1.0; P[i].rotation.y = PI + sin(f * PI) * 0.7; P[i].scale = Vector3(1.5, 1.5 * (0.8 + 0.3 * absf(sin(f * PI))), 1.5)
			if int(t / paso) != tic: tic = int(t / paso); Sfx.en("pato" if tic % 4 == 0 else "yunque", c, -8.0 if tic % 4 != 0 else -2.0, 1.3 if tic % 2 else 1.0, 0.0); if tic % 2 == 0: Fx.anillo(c + Vector3(0, 0.1, -1.2), 7.0, [Color("ff5ab8"), Color("5ae8ff"), Color("ffe05a")][(tic / 2) % 3], 0.4)
		if ultimo != raro: Sfx.en("pato", c, 4.0, 0.7); _falla("¡Cuac! Ese iba bien"); return
		Fx.particulas("confeti", c + P[raro].position, Vector3.UP, Color.WHITE, 1.5); Sfx.ui("bien", 0.0); await _t(0.7); if not _sigue(k): return
	_gana()

func _topos(k: int) -> void:
	var H: Array = []; var M: Array = []; for i in 9: var p := Vector3((i % 3 - 1) * 3.7, 0, (i / 3 - 1) * 3.5 - 1.0); H.append(_pon("hoyo", p)); var n := _pon(["tp_cabeza", "dn_cabeza"][i % 2], p + Vector3(0, -1.6, 0), 1.35); M.append({"n": n, "t": -1.0, "i": i}); _blanco(n, i)
	var t := 30.0; var sale_t := 0.3
	while t > 0.0:
		await get_tree().physics_frame; if not _sigue(k): return
		var dt := get_physics_process_delta_time(); t -= dt; sale_t -= dt
		if sale_t <= 0.0: sale_t = lerpf(0.62, 0.95, t / 30.0); var q: Dictionary = M.pick_random(); if q.t < 0.0: q.t = lerpf(1.0, 1.7, t / 30.0); Sfx.en("piedra0", c + H[q.i].position, -6.0, 1.4)
		bien_i = -1
		for q in M:
			q.t -= dt; var y := 0.25 if q.t > 0.0 else -1.6; q.n.position.y = lerpf(q.n.position.y, y, 1.0 - exp(-16.0 * dt)); q.n.visible = q.n.position.y > -1.2; if q.t > 0.3: bien_i = q.i; objetivo = c + H[q.i].position
		if ultimo >= 0:
			# One blow may reach several holes: every mole that is up and close counts.
			for q in M: if q.t > 0.0 and Vector2(q.n.position.x - (juego.jugador.global_position.x - c.x), q.n.position.z - (juego.jugador.global_position.z - c.z)).length() < 3.4: q.t = -1.0; cuenta += 1; Fx.texto(c + H[q.i].position + Vector3(0, 2.4, 0), "¡BONK!", 46, Color("ffe08a"), 0.6); Sfx.en("golpe_pesado", c + H[q.i].position, 0.0, 1.5); Fx.particulas("chispa", c + H[q.i].position + Vector3(0, 1, 0), Vector3.UP, Color("ffd25a"), 1.2)
			ultimo = -1
		juego.hud.pista("%d de 15 topos   ·   %d s" % [cuenta, ceili(t)]); if cuenta >= 15: _gana(); return
	_falla("¡Se te escapan!")

func _losas(k: int) -> void:
	## A path across a 5 by 6 floor: shown once, walked by heart.
	var L: Array = []; for i in 30: L.append(_pon("losa_luz", Vector3((i % 5 - 2) * 2.45, 0, 5.0 - (i / 5) * 2.45), 0.98)); _tinta(L[i], Color("3a5a68"), 0.7)
	camino = []; var x := randi() % 5; for f in 6:
		camino.append(f * 5 + x)
		if f < 5: var s := clampi(x + randi_range(-2, 2), 0, 4); while x != s: x += signi(s - x); camino.append(f * 5 + x)
	juego.hud.pista("Memoriza el camino"); var j: Jugador = juego.jugador; if j.global_position.z < c.z + 6.4: j.global_position = c + Vector3(0, 0.3, 7.8); j.reset_physics_interpolation()
	for i in camino: _tinta(L[i], Color("6affe0"), 1.7); Sfx.en("bien", c + L[i].position, -6.0, 0.8 + 0.04 * camino.find(i), 0.0, 0.0); await _t(0.14); if not _sigue(k): return
	await _t(1.6); if not _sigue(k): return
	for i in 30: _tinta(L[i], Color("3a5a68"), 0.7)
	juego.hud.pista("¡Ahora! Cruza sin salirte"); var va := 0; var pisadas := {}
	while true:
		await get_tree().physics_frame; if not _sigue(k): return
		var h: Vector3 = j.global_position - c; if h.y > 0.6: continue
		for i in 30:
			if absf(h.x - L[i].position.x) > 0.95 or absf(h.z - L[i].position.z) > 0.95 or pisadas.has(i): continue
			pisadas[i] = true
			if i in camino: _tinta(L[i], Color("6affe0"), 1.5); va += 1; Sfx.en("bien", c + L[i].position, -2.0, 0.8 + 0.05 * va, 0.0, 0.0)
			else: _tinta(L[i], Color("ff4a3a"), 1.6); j.empellon(Vector3(0, 0, 8.0), 0.0); _falla("¡Por ahí no!"); return
		if pisadas.has(camino[-1]) and h.z < L[25].position.z + 0.9: _gana(); return

func _comba(k: int) -> void:
	var n := _pon("mar_barre", Vector3.ZERO, 1.25); limite = 4.4; var j: Jugador = juego.jugador; if j.global_position.distance_to(c) > 3.6: j.global_position = c + Vector3(0, 0.3, 2.8); j.reset_physics_interpolation()
	var t := 0.0; var h0: Vector3 = j.global_position - c; var a := atan2(-h0.z, h0.x) + PI / 2.0; n.rotation.y = a; var saltos := 0; juego.hud.pista("Prepárate…"); await _t(0.8); if not _sigue(k): return
	while t < 25.0:
		await get_tree().physics_frame; if not _sigue(k): return
		var dt := get_physics_process_delta_time(); t += dt; giro = lerpf(1.5, 3.1, t / 25.0); a += giro * dt; n.rotation.y = a; angulo = a; var h: Vector3 = j.global_position - c; var e := Vector3(cos(a), 0, -sin(a)); var l := h.dot(e); var lado := Vector2(h.x - e.x * l, h.z - e.z * l).length()
		if int(a / PI) != int((a - giro * dt) / PI): saltos += 1; Sfx.en("tajo_pesado", c, -6.0, 0.8 + t * 0.02)
		if h.y < 0.95 and absf(l) < 4.6 and lado < 0.42 and j.invul <= 0.0: j.empellon(Vector3(h.x, 0, h.z).normalized() * 7.0, 0.0); _falla("¡Te ha pillado!"); return
		juego.hud.pista("Aguanta   ·   %d s" % ceili(25.0 - t))
	_gana()
var angulo := 0.0
var giro := 1.0
