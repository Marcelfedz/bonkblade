class_name Superviviente
extends Node
## Survival: one big moor, waves with no pause between them, and a smith in the middle that stops time.
const DURA := 30.0
## kind, first wave, weight
const TROPA := [["zombi", 1, 10], ["zombicorre", 2, 5], ["esbirro", 2, 5], ["calabaza", 3, 3], ["zombigordo", 4, 3], ["mago", 4, 2], ["murci", 5, 4], ["hechicera", 6, 3], ["guerrero", 7, 3], ["bruja", 8, 1.2], ["bomba", 9, 2], ["ballestero", 11, 2]]
const JEFES := ["rattle", "clank", "oso", "arana", "topo"]
## One-kind waves: kind, name, hint, how many at once, seconds between them at first
const TEMAS := [["zombicorre", "Estampida", "Solo corredores: no te quedes quieto", 18, 0.55], ["calabaza", "Cosecha maldita", "Solo calabazas: hazlas estallar entre ellas", 16, 0.6], ["murci", "Nube negra", "Solo murciélagos: esquiva los picados", 14, 0.7], ["hechicera", "Aquelarre", "Solo brujas: acércate y no pares", 9, 1.1], ["zombigordo", "Los pesos pesados", "Solo gordos: lentos, pero revientan el suelo", 8, 1.3], ["esbirro", "Revuelta de huesos", "Solo esqueletos, uno detrás de otro", 14, 0.35]]
var tema: Array = []          # the current one-kind wave, or empty
var juego
var ola := 0
var t := 0.0
var t_ola := 0.0
var t_sale := 1.5
var t_caja := 26.0
var bajas := 0
var base_v := 1.0
var base_d := 1.0
var cajas: Array = []
var toque := 0.0

func _ready() -> void:
	if juego.args.has("oleada"): ola = int(juego.args.oleada) - 1
	# The moor measures up to whoever walks in, so a strong hero does not spend ten minutes on easy waves.
	var a: String = Partida.d.arma; var fu := Partida.dano(a) / float(Partida.ARMAS[a].dano[0]) * (1.0 + 0.012 * Habilidades.gastados()); base_v = pow(maxf(1.0, fu), 0.82); base_d = pow(Partida.vida_max() / 100.0, 0.85); Partida.super_a = [1.0, 1.4, 2.0, 2.8, 3.4][clampi(int(Partida.d.mundo_max) + int(int(Partida.d.vueltas[3]) > 0), 0, 4)]; _nueva_ola()

func _nueva_ola() -> void:
	if not tema.is_empty(): _premio()
	ola += 1; t_ola = DURA; tema = TEMAS[(ola / 5) % TEMAS.size()] if ola % 5 == 3 else []; Partida.super_v = base_v * pow(1.11, ola - 1); Partida.super_d = base_d * pow(1.06, ola - 1); juego.jugador.aliento = false
	var jefe := ola % 5 == 0; juego.mundo.tono_meta = 1.0 if jefe or not tema.is_empty() else 0.0
	if not tema.is_empty(): juego.hud.rotulo(tema[1], "Oleada %d  ·  %s" % [ola, tema[2]], 2.4); Sfx.ui("ronda", -2.0, 0.75); Fx.sacudir(0.5)
	else: juego.hud.rotulo("Oleada %d" % ola, "¡Viene algo grande!" if jefe else {2: "Algunos corren más de lo que parece", 4: "Los gordos revientan el suelo", 6: "Las brujas lanzan de tres en tres", 9: "Atráelos a las bombas"}.get(ola, ""), 1.7); Sfx.ui("ronda", -4.0, 1.0 - 0.01 * minf(ola, 20)); Fx.sacudir(0.25)
	if ola > 1: juego.soltar_monedas(juego.jugador.global_position + Vector3(0, 3, 0), 8 + 3 * ola)
	if jefe: _jefe(JEFES[(ola / 5 - 1) % JEFES.size()])
	juego.hud.estado_ronda()

func _jefe(id: String) -> void:
	if not juego.minis.is_empty(): return
	var h: Jugador = juego.jugador; var a := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU); var c: Vector3 = juego.mundo.contener(h.global_position + a * 12.0, 0, true, 6.0); var v: Array = []
	if id == "arana": var l := a.cross(Vector3.UP); var x: Mini = juego._pon_mini(id, c + l * 3.5); var y: Mini = juego._pon_mini(id, c - l * 3.5); y.hermana = x; juego.add_child(y); x.hermana = y; juego.add_child(x); v = [x, y]
	else: var x: Mini = juego._pon_mini(id, c); juego.add_child(x); v = [x]
	juego.mini_total = 0.0
	for m in v:
		m.vida_max = 620.0 * Partida.super_v * (0.62 if id == "arana" else 0.72 if id == "oso" else 1.0); m.vida = m.vida_max; m.dano = 15.0 * Partida.super_d; m.almas = int(40 * Partida.mult_almas()); juego.mini_total += m.vida_max * (1.72 if id == "oso" else 1.0); m.mira = -a; m.piso_y = m.position.y; m.bulto = 0.5; m.estado = "va"; m.espera = 1.4 + 0.7 * v.find(m); juego.minis.append(m); juego.enemigos.append(m); m.reset_physics_interpolation()
		Fx.anillo(m.global_position, 9.0, m.tono, 0.7); Fx.particulas("cascote", m.global_position, Vector3.UP); Fx.particulas("polvo", m.global_position, Vector3.UP, Color(0.7, 0.7, 0.75), 2.2)
	Sfx.en("golpe_pesado", c, 8.0, 0.7); Fx.sacudir(0.8); v[0].presentarse(); juego.hud.nombre_jefe(Partida.MINIS[id].nombre, "Oleada %d" % ola); juego.hud.jefe(1.0, true); Sfx.musica(0.0, 1.0, 0.6)

func _premio() -> void:
	## Coming through a one-kind wave pays.
	var h: Vector3 = juego.jugador.global_position; juego.soltar_monedas(h + Vector3(0, 3, 0), 20 + 4 * ola); juego.soltar_almas(h + Vector3(0, 3, 0), int((10 + 2 * ola) * Partida.mult_almas())); juego.soltar_bono(["calavera", "doble", "furia", "iman"].pick_random(), juego.mundo.contener(h + Vector3(3.0, 0, 0), 0, true, 1.5)); Fx.texto(h + Vector3(0, 3.4, 0), "¡%s superada!" % tema[1], 46, Color("ffe08a"), 1.8); Sfx.ui("superada", -4.0)

func _elige() -> String:
	if not tema.is_empty(): return tema[0]
	var ps: Array = TROPA.filter(func(q): return ola >= q[1]); var s := 0.0; for q in ps: s += q[2]
	var x := randf() * s; for q in ps: x -= q[2]; if x <= 0.0: return q[0]
	return "zombi"

func _sitio() -> Vector3:
	## Somewhere around the hero, out of arm's reach and never inside the square.
	var h: Vector3 = juego.jugador.global_position
	for i in 12:
		var a := randf() * TAU; var p: Vector3 = juego.mundo.contener(h + Vector3(cos(a), 0, sin(a)) * randf_range(13.0, 21.0), 0, true, 1.5); if p.distance_to(h) < 9.0 or Vector2(p.x, p.z).length() < 11.0: continue
		if juego.mundo.islas[0].obst.any(func(o): return Vector2(p.x - o.x, p.z - o.z).length() < o.r + 0.6): continue
		p.y = juego.mundo.suelo(p) + 0.05; return p
	return juego._punto_libre()

func _physics_process(dt: float) -> void:
	if juego.modo != "ronda": return
	t += dt; t_ola -= dt; t_sale -= dt; t_caja -= dt; toque -= dt
	if t_ola <= 0.0 and (juego.minis.is_empty() or t_ola < -40.0): _nueva_ola()
	var tope := mini(9 + 2 * ola, 20) if tema.is_empty() else mini(int(tema[3]), 6 + 2 * ola)
	if t_sale <= 0.0 and juego.enemigos.size() < tope: t_sale = (maxf(0.35, 1.25 - 0.08 * ola) if tema.is_empty() else float(tema[4])) * randf_range(0.7, 1.3); juego.crear(_elige(), _sitio())
	if toque <= 0.0:
		toque = 1.0; juego.hud.estado_ronda()
		# Stragglers do not trek across the moor: they come up again near the hero.
		for e in juego.enemigos: if e is Enemigo and not e.muerto and e.global_position.distance_to(juego.jugador.global_position) > 34.0: e.global_position = _sitio(); e.velocity = Vector3.ZERO; e.reset_physics_interpolation(); Fx.particulas("polvo", e.global_position)
	if t_caja <= 0.0: t_caja = randf_range(38.0, 50.0); _caja()
	for q in cajas.duplicate():
		q.t -= dt; if q.t <= 0.0: cajas.erase(q); q.n.queue_free(); continue
		if q.lista and q.n.global_position.distance_to(juego.jugador.global_position) < 1.9: cajas.erase(q); _abre(q.n)

func _caja() -> void:
	## Supplies from the sky: a reason to cross the moor.
	var h: Vector3 = juego.jugador.global_position; var p := h
	for i in 14:
		var a := randf() * TAU; p = juego.mundo.contener(h + Vector3(cos(a), 0, sin(a)) * randf_range(20.0, 34.0), 0, true, 4.0); if p.distance_to(h) > 15.0 and not juego.mundo.islas[0].obst.any(func(o): return Vector2(p.x - o.x, p.z - o.z).length() < o.r + 1.4): break
	p.y = juego.mundo.suelo(p); var n := Node3D.new(); juego.add_child(n); n.global_position = p + Vector3(0, 30, 0); n.add_child(Modelos.pieza("caja_cielo")); var pc := Modelos.pieza("paracaidas"); pc.position.y = 3.4; n.add_child(pc); var hz: MeshInstance3D = juego.rutas._haz(Color("8ff0ff"), 40.0, 0.8); juego.add_child(hz); hz.position = p + Vector3(0, 20, 0); n.tree_exited.connect(hz.queue_free)
	var q := {"n": n, "t": 60.0, "lista": false}; cajas.append(q); Sfx.ui("campo", -6.0, 0.7); juego.hud.pista("Cae una caja: sigue el rayo azul"); get_tree().create_timer(5.0, false).timeout.connect(func(): juego.hud.pista(""))
	var tw := n.create_tween(); tw.tween_property(n, "global_position:y", p.y, 5.0); tw.tween_callback(func(): q.lista = true; Fx.particulas("polvo", p, Vector3.UP, Color.WHITE, 1.6); Sfx.en("golpe_pesado", p, 2.0, 1.2)); tw.tween_property(pc, "scale", Vector3(1.2, 0.05, 1.2), 0.5); tw.tween_callback(pc.queue_free)

func _abre(n: Node3D) -> void:
	var p := n.global_position; n.queue_free(); Sfx.en("cofre", p, 4.0); Sfx.ui("tesoro", -6.0, 1.2); Fx.anillo(p, 6.0, Color("8ff0ff"), 0.6); Fx.particulas("confeti", p + Vector3(0, 1, 0), Vector3.UP, Color.WHITE, 1.6); juego.jugador.curar(Partida.vida_max() * 0.35); juego.soltar_almas(p + Vector3(0, 1, 0), int((14 + 3 * ola) * Partida.mult_almas())); juego.soltar_monedas(p + Vector3(0, 1, 0), 12 + 2 * ola); juego.soltar_bono(["calavera", "doble", "escudo", "furia", "iman"].pick_random(), juego.mundo.contener(p + Vector3(2.2, 0, 0), 0, true, 1.5)); juego.hud.pista("")

func termina() -> Dictionary:
	## Closes the run. Returns what to show, and whether it is a record.
	var r: Dictionary = Partida.d.super; var mejor := ola > int(r.get("ola", 0)) or ola == int(r.get("ola", 0)) and t > float(r.get("t", 0.0)); if mejor: Partida.d.super = {"ola": ola, "bajas": bajas, "t": t}
	return {"ola": ola, "bajas": bajas, "t": t, "record": mejor, "antes": int(r.get("ola", 0))}

static func reloj(s: float) -> String: return "%d:%02d" % [int(s) / 60, int(s) % 60]
