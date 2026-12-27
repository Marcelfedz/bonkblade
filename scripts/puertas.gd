class_name Puertas
extends Node3D
## Survival: a wall around the square and six gates to pay for. Each one opens a part of the moor with something to buy in it.
## Angles in degrees as in art/noche.py: 0 = +x, counter-clockwise seen from above (z grows the other way).
const RH := 24.0
const ZONAS := [
	{"nombre": "Círculo de runas", "puerta": -43.0, "de": -58.0, "a": -16.5, "sitio": Vector2(30.4, -28.8), "puesto": "Hielo eterno", "que": "congela a todos 6 segundos", "coste": 60, "espera": 40.0, "color": Color("8fdcff")},
	{"nombre": "Cementerio", "puerta": 10.0, "de": -16.5, "a": 50.0, "sitio": Vector2(44.6, 13.0), "puesto": "Pacto de la cripta", "que": "una vida extra", "coste": 160, "espera": 0.0, "color": Color("9dffb0")},
	{"nombre": "Iglesia en ruinas", "puerta": 90.0, "de": 50.0, "a": 113.0, "sitio": Vector2(0.0, 45.4), "puesto": "Altar", "que": "un premio al azar", "coste": 70, "espera": 12.0, "color": Color("ffd25a")},
	{"nombre": "Aldea", "puerta": 136.0, "de": 113.0, "a": 162.5, "sitio": Vector2(-25.4, 23.2), "puesto": "Pozo de la rabia", "que": "30 segundos pegando un 40 % más", "coste": 60, "espera": 45.0, "color": Color("ff8a5a")},
	{"nombre": "Estanque", "puerta": 189.0, "de": 162.5, "a": 232.0, "sitio": Vector2(-30.6, -5.6), "puesto": "Agua clara", "que": "te cura del todo", "coste": 45, "espera": 45.0, "color": Color("6fd0ff")},
	{"nombre": "Calabazar", "puerta": 275.5, "de": 232.0, "a": 302.0, "sitio": Vector2(-9.0, -40.6), "puesto": "Lluvia de calabazas", "que": "bombardea a los enemigos", "coste": 70, "espera": 35.0, "color": Color("ffa03a")},
]
const PRECIOS := [70, 130, 200, 290, 390, 500]      # by how many are open already
var juego
var abiertas := [false, false, false, false, false, false]
var muros: Array = []          # the stretch of inner wall of each zone
var lindes: Array = []         # the wall between zone i and the next
var hojas: Array = []
var puestos: Array = []
var carteles: Array = []
var cerca := {}                # what E would do now
var lista := false

static func dir(g: float) -> Vector3: var a := deg_to_rad(g); return Vector3(cos(a), 0, -sin(a))
static func zona(p: Vector3) -> int:
	var g := rad_to_deg(atan2(-p.z, p.x)); for i in ZONAS.size(): if fposmod(g - ZONAS[i].de, 360.0) < ZONAS[i].a - ZONAS[i].de: return i
	return 0
func cuantas() -> int: return abiertas.count(true)
func precio() -> int: return int(round(PRECIOS[mini(cuantas(), 5)] * Partida.super_a / 5.0)) * 5
func coste(i: int) -> int: return int(round(ZONAS[i].coste * Partida.super_a * pow(1.3, puestos[i].usos) / 5.0)) * 5

func limita(p: Vector3, m: float) -> Vector3:
	## Nobody walks through a wall that is still standing.
	var plano := Vector3(p.x, 0, p.z); var l := plano.length(); var tope := RH - 0.6 - m; if l <= tope: return p
	var i := zona(plano)
	if abiertas[i]:
		for q in [[(i + 5) % 6, ZONAS[i].de, 1.0], [(i + 1) % 6, ZONAS[i].a, -1.0]]:
			if abiertas[q[0]]: continue
			var n: Vector3 = dir(q[1] + 90.0) * q[2]; var d := plano.dot(n); if d < m + 0.5 and plano.dot(dir(q[1])) > 0.0: p += n * (m + 0.5 - d)
		return p
	# Behind a closed gate: back to the square, or to the open zone next door if that is nearer.
	var mejor := plano / l * tope; var dm := l - tope
	for q in [[(i + 5) % 6, ZONAS[i].de, -1.0], [(i + 1) % 6, ZONAS[i].a, 1.0]]:
		if not abiertas[q[0]]: continue
		var n: Vector3 = dir(q[1] + 90.0) * q[2]; var d := m + 0.5 - plano.dot(n); if d < dm and plano.dot(dir(q[1])) > 0.0: dm = d; mejor = plano + n * d
	return Vector3(mejor.x, p.y, mejor.z)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE; juego.mundo.puertas = self
	for i in ZONAS.size(): puestos.append({"usos": 0, "t": 0.0})
	await get_tree().physics_frame; await get_tree().physics_frame
	for i in ZONAS.size(): _levanta(i)
	for q in juego.rutas.botin.duplicate(): if q.q == "jarra" and limita(q.n.position, 0.6).distance_to(limita(q.n.position, 1.6)) > 0.01 and absf(Vector2(q.n.position.x, q.n.position.z).length() - RH) < 2.5: juego.rutas.botin.erase(q); q.n.queue_free()
	lista = true; if juego.args.has("puertas"): for i in ZONAS.size(): abre(i, true)

func _tramo(ps: Array) -> Node3D:
	## Wall sections as two multimeshes, so a whole stretch costs two draws and sinks as one.
	var n := Node3D.new(); add_child(n)
	for k in 2:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Fx.piezas["pu_muro%d" % (k + 1)]; var mios: Array = range(ps.size()).filter(func(j): return j % 2 == k); mm.instance_count = mios.size()
		for j in mios.size(): var q: Array = ps[mios[j]]; var p: Vector3 = q[0]; p.y = juego.mundo.suelo(p); mm.set_instance_transform(j, Transform3D(Basis(Vector3.UP, q[1]), p))
		var x := MultiMeshInstance3D.new(); x.multimesh = mm; n.add_child(x)
	return n

func _levanta(i: int) -> void:
	var z: Dictionary = ZONAS[i]; var ps: Array = []; var paso := rad_to_deg(2.6 / RH); var hueco := rad_to_deg(3.3 / RH)
	for q in [[z.de, z.puerta - hueco], [z.puerta + hueco, z.a]]:
		var n: int = maxi(1, roundi((q[1] - q[0]) / paso)); for j in n: var g: float = lerpf(q[0], q[1], (j + 0.5) / n); ps.append([dir(g) * RH, deg_to_rad(g) + PI / 2])
	muros.append(_tramo(ps)); ps = []
	for j in 14: ps.append([dir(z.a) * (RH + 1.6 + 2.62 * j), deg_to_rad(z.a)])
	lindes.append(_tramo(ps))
	# The gate itself stays as a landmark, so its pillars are solid.
	var g := Node3D.new(); add_child(g); g.position = dir(z.puerta) * RH; g.position.y = juego.mundo.suelo(g.position); g.rotation.y = deg_to_rad(z.puerta) - PI / 2; g.add_child(Modelos.pieza("pu_arco")); var hs: Array = []
	for s in [-1.0, 1.0]:
		var h := Modelos.pieza("pu_hoja"); h.position.x = 2.12 * s; h.rotation.y = 0.0 if s < 0.0 else PI; g.add_child(h); hs.append(h)
		var cu := StaticBody3D.new(); var cs := CollisionShape3D.new(); var cy := CylinderShape3D.new(); cy.radius = 0.75; cy.height = 5.0; cs.shape = cy; cu.add_child(cs); cu.position = Vector3(2.75 * s, 2.0, 0); g.add_child(cu)
	hojas.append(hs); var l := _cartel(g.position + Vector3(0, 3.1, 0) - dir(z.puerta) * 1.1, 40); carteles.append(l); _pinta(i)

func _cartel(p: Vector3, tam: int) -> Label3D:
	var l := Label3D.new(); l.font = Fx.fuente; l.font_size = tam; l.pixel_size = 0.011; l.outline_size = 14; l.outline_modulate = Color("1a1430"); l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.visibility_range_end = 40.0; l.render_priority = 7; l.outline_render_priority = 6; add_child(l); l.position = p; return l

func _pinta(i: int) -> void:
	var l: Label3D = carteles[i]; var si := int(Partida.d.almas) >= (coste(i) if abiertas[i] else precio())
	if abiertas[i]:
		var t: float = puestos[i].t; l.text = "%s\n%s" % [ZONAS[i].puesto, ("%d s" % ceili(t)) if t > 0.0 else "Ya la llevas" if i == 1 and juego.jugador.vida_extra else "%d almas" % coste(i)]; l.modulate = Color(1, 1, 1, 0.55) if t > 0.0 else ZONAS[i].color if si else Color("d8cfe8")
	else: l.text = "%s\n%d almas" % [ZONAS[i].nombre, precio()]; l.modulate = Color("9dffb0") if si else Color("e8dcff")

func _physics_process(dt: float) -> void:
	if not lista: return
	for i in puestos.size():
		var u: Dictionary = puestos[i]; if u.t > 0.0: u.t -= dt; if u.t <= 0.0: Sfx.en("bien", _sitio(i), -2.0)
		if u.has("aro"): u.aro.rotation.y += dt * 0.7; u.aro.visible = u.t <= 0.0 or fmod(u.t, 1.0) < 0.12
	if fmod(juego.t_total, 0.25) < dt: for i in ZONAS.size(): _pinta(i)
	var antes: String = cerca.get("t", ""); cerca = {}; var h: Vector3 = juego.jugador.global_position; h.y = 0.0
	for i in ZONAS.size():
		if not abiertas[i]:
			if h.distance_to(dir(ZONAS[i].puerta) * RH) < 5.2: cerca = {"i": i, "t": "E   Abrir %s   ·   %d almas" % [ZONAS[i].nombre, precio()], "coste": precio()}
		elif h.distance_to(_sitio(i) * Vector3(1, 0, 1)) < 3.2 and puestos[i].t <= 0.0 and not (i == 1 and juego.jugador.vida_extra): cerca = {"i": i, "t": "E   %s: %s   ·   %d almas" % [ZONAS[i].puesto, ZONAS[i].que, coste(i)], "coste": coste(i)}
	if cerca.get("t", "") != antes: juego.hud.pista(cerca.get("t", ""))

func _sitio(i: int) -> Vector3: var s: Vector2 = ZONAS[i].sitio; var p := Vector3(s.x, 0, -s.y); p.y = puestos[i].get("y", 0.0); return p

func usar() -> bool:
	## E: pays for whatever is at hand.
	if cerca.is_empty(): return false
	if int(Partida.d.almas) < int(cerca.coste): Sfx.ui("ui_no", -4.0); Fx.texto(juego.jugador.global_position + Vector3(0, 2.9, 0), "Te faltan %d almas" % (int(cerca.coste) - int(Partida.d.almas)), 34, Color("ffb0a0")); return false
	Partida.d.almas = int(Partida.d.almas) - int(cerca.coste); juego.hud.almas(true); var i: int = cerca.i
	if abiertas[i]: _sirve(i)
	else: abre(i)
	Partida.guardar(); return true

func abre(i: int, ya := false) -> void:
	if abiertas[i]: return
	abiertas[i] = true; var z: Dictionary = ZONAS[i]; var p := dir(z.puerta) * RH; var caen: Array = [muros[i]]
	if abiertas[(i + 1) % 6]: caen.append(lindes[i])
	if abiertas[(i + 5) % 6]: caen.append(lindes[(i + 5) % 6])
	for m in caen: var t := create_tween(); t.tween_interval(0.0 if ya else 0.55); t.tween_property(m, "position:y", -5.0, 0.01 if ya else 1.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); t.tween_callback(m.hide)
	for k in 2: create_tween().tween_property(hojas[i][k], "rotation:y", hojas[i][k].rotation.y + (1.9 if k == 0 else -1.9), 0.01 if ya else 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# The sign moves to what the zone sells.
	var s: Vector3 = _sitio(i); s.y = juego.mundo.suelo(s); puestos[i].y = s.y; carteles[i].position = s + Vector3(0, 3.0, 0); carteles[i].font_size = 34; var aro := Modelos.pieza("pu_aro"); add_child(aro); aro.position = s; puestos[i].aro = aro
	var haz: MeshInstance3D = juego.rutas._haz(z.color, 12.0, 0.5); add_child(haz); haz.position = s + Vector3(0, 6, 0); _pinta(i)
	if ya: return
	Sfx.en("cadenas", p, 4.0, 0.8); Sfx.en("temblor", p, 4.0); Fx.sacudir(0.6); Fx.anillo(p, 9.0, z.color, 0.7); juego.hud.rotulo(z.nombre, "%s: %s" % [z.puesto, z.que], 2.2); Sfx.ui("superada", -4.0); juego.soltar_monedas(p - dir(z.puerta) * 2.0 + Vector3(0, 1, 0), 10 + 5 * cuantas())
	for k in 7: get_tree().create_timer(0.6 + 0.16 * k, false).timeout.connect(func(): var q := dir(lerpf(z.de, z.a, randf())) * RH; q.y = juego.mundo.suelo(q); Fx.particulas("polvo", q, Vector3.UP, Color(0.6, 0.56, 0.7), 2.0); Fx.particulas("cascote", q, Vector3.UP, Color.WHITE, 0.9); Sfx.en("piedra%d" % (k % 3), q, 0.0, 0.8))
	if cuantas() == 6: get_tree().create_timer(3.0, false).timeout.connect(func(): juego.hud.rotulo("Moonrot es tuyo", "Has abierto todas las puertas", 2.4); Sfx.ui("tesoro", -2.0); juego.soltar_monedas(juego.jugador.global_position + Vector3(0, 3, 0), 120))

func _sirve(i: int) -> void:
	var z: Dictionary = ZONAS[i]; var p := _sitio(i); puestos[i].usos += 1; puestos[i].t = z.espera; var j: Jugador = juego.jugador; Sfx.ui("mejora", -2.0); Fx.anillo(p, 6.0, z.color, 0.6); Fx.particulas("magia", p + Vector3(0, 1.2, 0), Vector3.UP, z.color, 2.0)
	match i:
		0:
			Sfx.ui("campo", 0.0, 0.7); Fx.anillo(j.global_position, 34.0, z.color, 1.1); juego.hud.destello(0.35, 0.5)
			for e in juego.enemigos: if e is Enemigo and not e.muerto and not e.oculto and e.estado != "nace": e.congelar(6.0); Fx.flash(e.modelo, 6.0, juego.hielo); Fx.particulas("magia", e.global_position + Vector3(0, 1, 0), Vector3.UP, z.color, 1.2)
		1: j.vida_extra = true; juego.hud.rotulo("Vida extra", "Si caes, te levantas una vez", 1.6); juego.hud.estado_ronda()
		2: juego.soltar_bono(Partida.BONOS.keys().filter(func(k): return not juego.bonos.has(k)).pick_random(), p - dir(90.0) * 1.0)
		3: j.t_grito = 30.0; Sfx.en("rugido", j.global_position, 0.0, 1.5); Fx.texto(j.global_position + Vector3(0, 3, 0), "¡Rabia!", 48, z.color, 1.0)
		4: j.curar(Partida.vida_max()); Sfx.en("chapuzon", p, 0.0, 1.2)
		5: _calabazas()

func _calabazas() -> void:
	for k in 12:
		var vs: Array = juego.enemigos.filter(func(e): return is_instance_valid(e) and not e.muerto and not (e is Enemigo and e.oculto)); if vs.is_empty(): await get_tree().create_timer(0.25, false).timeout; continue
		var b: Vector3 = vs.pick_random().global_position; b.y = juego.mundo.suelo(b); var m := Modelos.pieza("cz_cuerpo"); m.scale = Vector3.ONE * 1.5; add_child(m); m.position = b + Vector3(randf_range(-3, 3), 22, randf_range(-3, 3)); m.reset_physics_interpolation(); Fx.peligro(b, 3.4, 0.55, Color("ffa03a"))
		var t := m.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS); t.tween_property(m, "position", b, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); t.parallel().tween_property(m, "rotation", Vector3(5, 3, 2), 0.55); t.tween_callback(func(): _revienta(b); m.queue_free()); await get_tree().create_timer(0.22, false).timeout

func _revienta(b: Vector3) -> void:
	Fx.anillo(b, 5.0, Color("ffa03a"), 0.4); Fx.particulas("fuego", b + Vector3(0, 0.6, 0), Vector3.UP, Color("ff9a3a"), 1.8); Fx.particulas("cascote", b, Vector3.UP, Color.WHITE, 0.9); Fx.sacudir(0.3); Sfx.en("explosion", b, 0.0, 1.2, 0.1, 0.06)
	for e in juego.enemigos.duplicate(): if is_instance_valid(e) and not e.muerto: var v: Vector3 = e.global_position - b; v.y = 0; if v.length() < 3.4 + e.radio: juego.jugador.picar(e, Partida.fuerza() * 5.0, v.normalized() * 7.0 + Vector3(0, 3, 0), Color("ffa03a"), "golpe", true, 0.0)
