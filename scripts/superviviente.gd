class_name Superviviente
extends Node
## Survival: one big moor, waves with no pause between them, and a smith in the middle that stops time.
const DURA := 30.0
## Difficulty: life and damage of everyone, how much both grow per wave, reward, how many at once, seconds between them, how many attack at a time, extra champions per wave
const NIVELES := {
	"facil": {"nombre": "Fácil", "texto": "Menos enemigos, y pegan más flojo. Para probar armas y dar un paseo.", "color": Color("7dff9a"), "vida": 0.65, "dano": 0.55, "sube_v": 1.08, "sube_d": 1.04, "premio": 0.7, "tope": 0.7, "ritmo": 1.4, "turnos": -1, "camp": -1},
	"dificil": {"nombre": "Difícil", "texto": "La supervivencia de siempre. Se ajusta a la fuerza de tu equipo.", "color": Color("ffd25a"), "vida": 1.0, "dano": 1.0, "sube_v": 1.11, "sube_d": 1.06, "premio": 1.0, "tope": 1.0, "ritmo": 1.0, "turnos": 0, "camp": 0},
	"extremo": {"nombre": "Extremo", "texto": "Más enemigos, más duros, y campeones desde la primera oleada.", "color": Color("ff5a5a"), "vida": 1.35, "dano": 1.4, "sube_v": 1.13, "sube_d": 1.075, "premio": 1.7, "tope": 1.3, "ritmo": 0.7, "turnos": 2, "camp": 1},
}
var nivel: Dictionary = NIVELES.dificil
## kind, first wave, weight
const TROPA := [["zombi", 1, 10], ["zombicorre", 2, 5], ["esbirro", 2, 5], ["calabaza", 3, 3], ["zombigordo", 4, 3], ["sabueso", 4, 3.5], ["mago", 4, 2], ["murci", 5, 4], ["hechicera", 6, 3], ["guerrero", 7, 3], ["bruja", 8, 1.2], ["bomba", 9, 2], ["ballestero", 11, 2]]
## Every ten waves, one of the big bosses of the adventure
const GRANDES := ["Magmaw", "Scorchwing", "Mister Boing", "Gulpworm", "Napkhamun", "Krakabloop"]
const JEFES := ["rattle", "clank", "oso", "arana", "topo", "gata", "pinza"]
## One-kind waves: kind, name, hint, how many at once, seconds between them at first
const TEMAS := [["zombicorre", "Estampida", "Solo corredores: no te quedes quieto", 18, 0.55], ["sabueso", "La jauría", "Solo sabuesos: corren más que tú, esquiva el salto", 7, 1.1], ["calabaza", "Cosecha maldita", "Solo calabazas: hazlas estallar entre ellas", 16, 0.6], ["murci", "Nube negra", "Solo murciélagos: esquiva los picados", 14, 0.7], ["hechicera", "Aquelarre", "Solo brujas: acércate y no pares", 9, 1.1], ["zombigordo", "Los pesos pesados", "Solo gordos: lentos, pero revientan el suelo", 8, 1.3], ["esbirro", "Revuelta de huesos", "Solo esqueletos, uno detrás de otro", 14, 0.35]]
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

var puertas: Puertas

func _ready() -> void:
	nivel = NIVELES[Partida.d.super_nivel]; Partida.super_p = nivel.premio; puertas = Puertas.new(); puertas.juego = juego; juego.add_child(puertas)
	if juego.args.has("oleada"): ola = int(juego.args.oleada) - 1
	# The moor measures up to whoever walks in, so a strong hero does not spend ten minutes on easy waves.
	var a: String = Partida.d.arma; var fu := Partida.dano(a) / float(Partida.ARMAS[a].dano[0]) * (1.0 + 0.012 * Habilidades.gastados()); base_v = pow(maxf(1.0, fu), 0.82) * nivel.vida; base_d = pow(Partida.vida_max() / 100.0, 0.85) * nivel.dano; Partida.super_a = [1.0, 1.4, 2.0, 2.8, 3.4, 4.0, 4.6][clampi(int(Partida.d.mundo_max) + int(int(Partida.d.vueltas[Partida.HISTORIA - 1]) > 0), 0, 6)]; _nueva_ola()

func _nueva_ola() -> void:
	if not tema.is_empty(): _premio()
	if juego.bot: print("[bot] oleada %d: %d almas" % [ola, int(Partida.d.almas)])
	ola += 1; t_ola = DURA; tema = TEMAS[(ola / 5) % TEMAS.size()] if ola % 5 == 3 else []; Partida.super_v = base_v * pow(nivel.sube_v, ola - 1); Partida.super_d = base_d * pow(nivel.sube_d, ola - 1); juego.jugador.aliento = false
	var jefe := ola % 5 == 0; juego.mundo.tono_meta = 1.0 if jefe or not tema.is_empty() else 0.0
	if not tema.is_empty(): juego.hud.rotulo(tema[1], "Oleada %d  ·  %s" % [ola, tema[2]], 2.4); Sfx.ui("ronda", -2.0, 0.75); Fx.sacudir(0.5)
	else: juego.hud.rotulo("Oleada %d" % ola, "¡Un jefe de la aventura!" if ola % 10 == 0 else "¡Viene algo grande!" if jefe else {2: "Algunos corren más de lo que parece", 4: "Sabuesos: corren más que tú, esquiva el salto", 6: "Las brujas lanzan de tres en tres", 9: "Atráelos a las bombas"}.get(ola, ""), 1.7); Sfx.ui("ronda", -4.0, 1.0 - 0.01 * minf(ola, 20)); Fx.sacudir(0.25)
	if ola > 1: juego.soltar_monedas(juego.jugador.global_position + Vector3(0, 3, 0), 8 + 3 * ola)
	if ola % 10 == 0: _grande((ola / 10 - 1) % GRANDES.size())
	elif jefe: _jefe(JEFES[(ola / 10) % JEFES.size()])
	elif tema.is_empty() and ola > 1 - int(nivel.camp): for i in clampi(1 + ola / 6 + int(nivel.camp), 0, 5): get_tree().create_timer(3.0 + 5.0 * i, false).timeout.connect(_campeon)
	juego.hud.estado_ronda()

func _campeon(clase := "", rasgo := "") -> void:
	if juego.modo != "ronda" and clase == "": return
	var ps: Array = ["zombi", "zombicorre", "zombigordo", "hechicera", "esbirro", "guerrero", "sabueso"].filter(func(k): return ola >= {"sabueso": 5, "zombigordo": 4, "hechicera": 6, "guerrero": 7}.get(k, 1)); var rs: Array = Enemigo.RASGOS.keys().filter(func(k): return ola >= {"invocador": 6, "explosivo": 4, "eterno": 4}.get(k, 1))
	juego.crear(clase if clase != "" else ps.pick_random(), _sitio(), -1, rasgo if rasgo != "" else rs.pick_random())

func _grande(k: int) -> void:
	## A boss from the adventure steps onto the moor, without its cutscene.
	if juego.golem and is_instance_valid(juego.golem): return
	var h: Jugador = juego.jugador; var a := _a_la_vista(); var c: Vector3 = juego.mundo.contener(h.global_position + a * 15.0, 0, true, 9.0); c.y = juego.mundo.suelo(c); var g: Jefe = [Golem, Dragon, Payaso, Gusano, Faraon, Kraken][k].new(); juego.golem = g; g.preparar(juego, 0); g.vida_max = 1100.0 * Partida.super_v * pow(1.11, -0.45 * (ola - 10)); g.vida = g.vida_max; g.dano = 15.0 * Partida.super_d; g.almas = int(120 * Partida.mult_almas()); g.position = c; g.mira = (h.global_position - c).normalized(); g.mira.y = 0; g.rotation.y = atan2(g.mira.x, g.mira.z); juego.add_child(g); g.refuerzo = ["zombi", "zombicorre", "zombi", "hechicera"]; g.reset_physics_interpolation(); juego.enemigos.append(g); g.estado = "cine"
	juego.hud.nombre_jefe(GRANDES[k], "Oleada %d" % ola); juego.hud.jefe(1.0, true); Sfx.musica(0.0, 0.0, 1.0)
	if k != 3: Fx.peligro(c, 4.5, 0.8)
	match k:
		2: Brote.abre(juego, c, 3.6, Color("ff4a8a")); g.position.y = c.y - 7.0; g.visible = false; get_tree().create_timer(Brote.AVISO, false).timeout.connect(func(): if is_instance_valid(g): g.visible = true; g.reset_physics_interpolation(); Fx.sacudir(0.8); var tp := g.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS); tp.tween_property(g, "position:y", c.y, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
		0: g.position.y = c.y + 22.0; var t := g.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS); t.tween_property(g, "position:y", c.y, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); t.tween_callback(func(): Fx.sacudir(1.0); Fx.anillo(c, 13.0, g.tono, 0.7); Fx.particulas("cascote", c, Vector3.UP, Color.WHITE, 2.0); Fx.particulas("polvo", c, Vector3.UP, g.tierra, 2.2); Sfx.en("golpe_pesado", c, 8.0, 0.6))
		1: g.montar(1.7)
		4, 5: g.montar(1.7)
		3: g.cab = c - Vector3(0, 6, 0); g._brota(5.6); g.ondea = 1.0
	await get_tree().create_timer(1.9, false).timeout; if not is_instance_valid(g) or g.muerto: return
	g.encender(); g.rugir(); await get_tree().create_timer(1.1, false).timeout; if not is_instance_valid(g) or g.muerto: return
	g.global_position.y = juego.mundo.suelo(g.global_position); g.meta = g.BASE.duplicate(); g.estado = "va"; g.espera = 0.8

func jefe_muere(g: Jefe) -> void:
	## Its own death scene, but the horde does not wait for it.
	if juego.bot: print("[bot] JEFE %s cae en oleada %d t=%.0f vida=%.0f" % [g.tipo, ola, t, juego.jugador.vida])
	juego.enemigos.erase(g); juego.hud.jefe(-1.0); juego.hud.destello(0.7); Sfx.ui("golpe_pesado", 4.0, 0.6); Fx.lento(0.1, 0.5); var nv := Habilidades.nivel(); Partida.d.bajas = int(Partida.d.bajas) + 1; bajas += 1; Partida.d.xp = int(Partida.d.xp) + int(200 * Partida.super_a * Partida.super_p); juego._sube_nivel(nv); g._agonia(); await get_tree().create_timer(g.dura_agonia, false).timeout; if not is_instance_valid(g): return
	g.rayos(1.5); Sfx.ui("carga_final", -2.0); await get_tree().create_timer(1.5, false).timeout; if not is_instance_valid(g): return
	Sfx.ui("supernova", 0.0); juego.hud.destello(0.8, 0.8); Fx.sacudir(1.0); g._estalla(); juego.golem = null; juego.hud.rotulo("¡%s ha caído!" % GRANDES[clampi(ola / 10 - 1, 0, 99) % GRANDES.size()], "", 1.8); Sfx.ui("tesoro", -3.0); Sfx.musica(0.0, 1.0, 0.0); for b in 2: juego.soltar_bono(Partida.BONOS.keys().pick_random(), juego.mundo.contener(g.global_position + Vector3(4.0 - 8.0 * b, 0, 2), 0, true, 1.5))
	t_ola = minf(t_ola, 4.0)

func _a_la_vista() -> Vector3:
	## Big arrivals open where the player is looking.
	var a: Vector3 = -juego.cam.global_basis.z; a.y = 0.0; return (a.normalized() if a.length() > 0.05 else Vector3.FORWARD).rotated(Vector3.UP, randf_range(-0.45, 0.45))

func _jefe(id: String) -> void:
	if not juego.minis.is_empty(): return
	var h: Jugador = juego.jugador; var a := _a_la_vista(); var c: Vector3 = juego.mundo.contener(h.global_position + a * 12.0, 0, true, 6.0); var v: Array = []
	if id == "arana": var l := a.cross(Vector3.UP); var x: Mini = juego._pon_mini(id, c + l * 3.5); var y: Mini = juego._pon_mini(id, c - l * 3.5); y.hermana = x; juego.add_child(y); x.hermana = y; juego.add_child(x); v = [x, y]
	else: var x: Mini = juego._pon_mini(id, c); juego.add_child(x); v = [x]
	juego.mini_total = 0.0
	for m in v:
		m.vida_max = 620.0 * Partida.super_v * (0.62 if id == "arana" else 0.72 if id == "oso" else 1.0); m.vida = m.vida_max; m.dano = 15.0 * Partida.super_d; m.almas = int(40 * Partida.mult_almas()); juego.mini_total += m.vida_max * (1.72 if id == "oso" else 1.0); m.mira = -a; m.piso_y = m.position.y; m.bulto = 1.0; _asoma(m, m.tono); m.espera = 1.4 + 0.7 * v.find(m); juego.minis.append(m); juego.enemigos.append(m); m.reset_physics_interpolation()
	Fx.sacudir(0.4); juego.hud.nombre_jefe(Partida.MINIS[id].nombre, "Oleada %d" % ola); juego.hud.jefe(1.0, true); Sfx.musica(0.0, 1.0, 0.6)

func _asoma(m: Mini, c: Color) -> void:
	## Mini bosses climb out of a hole big enough for them.
	var y := m.position.y; m.estado = "cine"; m.visible = false; m.position.y = y - m.alto - 1.0; Brote.abre(juego, Vector3(m.position.x, y, m.position.z), 3.4, c)
	await get_tree().create_timer(Brote.AVISO, false).timeout; if not is_instance_valid(m) or m.muerto: return
	m.visible = true; m.reset_physics_interpolation(); m.presentarse(); Fx.sacudir(0.7); Sfx.en("golpe_pesado", m.global_position, 6.0, 0.7)
	var t := m.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS); t.tween_property(m, "position:y", y, 0.75).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); await t.finished
	if is_instance_valid(m) and not m.muerto: m.position.y = y; m.piso_y = y; m.estado = "va"; m.espera = maxf(m.espera, 1.0); Fx.particulas("polvo", m.global_position, Vector3.UP, Color(0.4, 0.32, 0.48), 2.0)

func _premio() -> void:
	## Coming through a one-kind wave pays.
	var h: Vector3 = juego.jugador.global_position; juego.soltar_monedas(h + Vector3(0, 3, 0), 20 + 4 * ola); juego.soltar_almas(h + Vector3(0, 3, 0), int((10 + 2 * ola) * Partida.mult_almas())); juego.soltar_bono(["calavera", "doble", "furia", "iman", "minigun"].pick_random(), juego.mundo.contener(h + Vector3(3.0, 0, 0), 0, true, 1.5)); Fx.texto(h + Vector3(0, 3.4, 0), "¡%s superada!" % tema[1], 46, Color("ffe08a"), 1.8); Sfx.ui("superada", -4.0)

func _elige() -> String:
	if not tema.is_empty(): return tema[0]
	var ps: Array = TROPA.filter(func(q): return ola >= q[1]); var s := 0.0; for q in ps: s += q[2]
	var x := randf() * s; for q in ps: x -= q[2]; if x <= 0.0: return q[0]
	return "zombi"

func _sitio() -> Vector3:
	## Somewhere around the hero, out of arm's reach and never inside the square.
	## Counts where the hero is running to, so nobody opens under their feet.
	var h: Vector3 = juego.jugador.global_position; var va: Vector3 = h + juego.jugador.velocity * Vector3(1, 0, 1) * 1.2; var lejos: Vector3 = juego.mundo.contener(h + Vector3(16, 0, 0), 0, true, 1.5); var md := -1.0
	for i in 16:
		var a := randf() * TAU; var p: Vector3 = juego.mundo.contener(h + Vector3(cos(a), 0, sin(a)) * randf_range(13.0, 21.0), 0, true, 1.5); if Vector2(p.x, p.z).length() < 11.0: continue
		if juego.mundo.islas[0].obst.any(func(o): return Vector2(p.x - o.x, p.z - o.z).length() < o.r + 0.6): continue
		var l := minf(p.distance_to(h), p.distance_to(va)); if l > md: md = l; lejos = p
		if p.distance_to(h) > 11.0 and p.distance_to(va) > 7.0: break
	lejos.y = juego.mundo.suelo(lejos) + 0.05; return lejos

func _physics_process(dt: float) -> void:
	if juego.modo != "ronda": return
	t += dt; t_ola -= dt; t_sale -= dt; t_caja -= dt; toque -= dt
	var hay_jefe: bool = not juego.minis.is_empty() or juego.golem != null
	if t_ola <= 0.0 and (not hay_jefe or t_ola < -60.0): _nueva_ola()
	var tope := mini(int((9 + 2 * ola if tema.is_empty() else mini(int(tema[3]), 6 + 2 * ola)) * float(nivel.tope)), 20); if juego.golem: tope = 7
	if t_sale <= 0.0 and juego.enemigos.size() < tope: t_sale = (maxf(0.35, 1.25 - 0.08 * ola) if tema.is_empty() else float(tema[4])) * float(nivel.ritmo) * randf_range(0.7, 1.3); juego.crear(_elige(), _sitio())
	if toque <= 0.0:
		toque = 1.0; juego.hud.estado_ronda()
		# Stragglers do not trek across the moor: they come up again near the hero.
		for e in juego.enemigos: if e is Enemigo and not e.muerto and e.estado != "nace" and e.global_position.distance_to(juego.jugador.global_position) > 34.0: e.global_position = _sitio(); e.velocity = Vector3.ZERO; e.reset_physics_interpolation(); e.brotar()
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
	var p := n.global_position; n.queue_free(); Sfx.en("cofre", p, 4.0); Sfx.ui("tesoro", -6.0, 1.2); Fx.anillo(p, 6.0, Color("8ff0ff"), 0.6); Fx.particulas("confeti", p + Vector3(0, 1, 0), Vector3.UP, Color.WHITE, 1.6); juego.jugador.curar(Partida.vida_max() * 0.35); juego.soltar_almas(p + Vector3(0, 1, 0), int((14 + 3 * ola) * Partida.mult_almas())); juego.soltar_monedas(p + Vector3(0, 1, 0), 12 + 2 * ola); juego.soltar_bono(["calavera", "doble", "escudo", "furia", "iman", "minigun"].pick_random(), juego.mundo.contener(p + Vector3(2.2, 0, 0), 0, true, 1.5)); juego.hud.pista("")

func termina() -> Dictionary:
	## Closes the run. Returns what to show, and whether it is a record.
	var k: String = Partida.d.super_nivel; var r := Partida.record_super(k); var mejor := ola > int(r.get("ola", 0)) or ola == int(r.get("ola", 0)) and t > float(r.get("t", 0.0)); if mejor: Partida.d.super[k] = {"ola": ola, "bajas": bajas, "t": t}
	return {"ola": ola, "bajas": bajas, "t": t, "record": mejor, "nivel": nivel.nombre, "antes": int(r.get("ola", 0))}

static func reloj(s: float) -> String: return "%d:%02d" % [int(s) / 60, int(s) % 60]
