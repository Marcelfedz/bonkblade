class_name Rutas
extends Node3D
## What happens between fights: the climb to the key, the parkour to the boss, chests, relics, jars and the hidden duck.
## A route is a list of [piece, forward, sideways, height, options] in the frame of a zone's edge.
const PIEZA := {"s": 1.15, "m": 1.6, "l": 2.3, "viga": 0.45, "bote": 1.2}      # walkable radius
const TEMA := ["isla", "cas", "fer"]
const LLAVE := [["s", 2.4, 0.0, 0.7], ["m", 5.6, 2.6, 1.9], ["s", 7.6, 6.4, 3.1, {"mov": Vector3(0, 0, 1.5), "per": 4.5}], ["m", 5.2, 10.2, 4.3, {"cp": true}], ["bote", 1.9, 13.2, 4.5], ["l", 5.0, 16.8, 8.2, {"llave": true}],
	["s", 9.0, 12.2, 5.6, {"cae": true, "rama": 3}], ["s", 12.4, 10.2, 6.8, {"rama": 6}], ["m", 15.4, 7.2, 7.8, {"rama": 7, "cofre": 1}]]
const LLAVE_CASTILLO := [["s", -2.2, 2.6, 1.1], ["s", -2.0, 6.2, 2.4], ["m", -2.0, 10.2, 3.7, {"cp": true}], ["s", -1.4, 13.6, 5.1, {"mov": Vector3(0, 0.5, 0), "per": 4.0}], ["m", 1.6, 10.6, 6.9], ["bote", 1.8, 6.4, 7.2], ["l", 2.4, 1.0, 10.9, {"llave": true}],
	["s", 5.2, 12.8, 7.9, {"cae": true, "rama": 4}], ["s", 8.6, 10.6, 8.9, {"rama": 7}], ["m", 11.8, 7.2, 9.6, {"rama": 8, "cofre": 1}]]
const PARKOUR := [["m", 2.6, 0.0, 0.2], ["s", 5.4, -3.6, 1.3], ["s", 5.6, -8.0, 2.1, {"mov": Vector3(0, 0, 1.6), "per": 4.6}], ["l", 4.6, -13.2, 2.9, {"cp": true}], ["s", 8.0, -16.8, 4.2], ["bote", 11.4, -14.8, 4.8], ["m", 12.0, -10.0, 8.5],
	["viga", 10.6, -4.6, 8.8, {"trampa": true, "giro": 0.0}], ["l", 9.0, 1.2, 8.9, {"cp": true}], ["s", 7.4, 5.9, 9.6, {"mov": Vector3(0, 1.1, 0), "per": 4.0}], ["s", 8.4, 10.2, 10.0, {"cae": true}], ["s", 11.4, 13.4, 9.4, {"cae": true}], ["viga", 14.0, 9.6, 8.2, {"trampa": true, "giro": 0.9}], ["m", 14.8, 4.8, 7.0], ["s", 15.2, 0.8, 5.6],
	["s", 8.6, 17.0, 10.2, {"rama": 11, "mov": Vector3(1.4, 0, 0), "per": 4.4}], ["m", 5.2, 20.6, 11.0, {"rama": 15, "cofre": 3}]]
const SECRETO := [["s", 2.4, 0.0, 0.9], ["s", 5.4, 2.9, 2.2, {"cae": true}], ["bote", 8.2, 0.2, 2.5], ["s", 9.4, -4.4, 6.2, {"mov": Vector3(0, 0, 1.3), "per": 4.2}], ["m", 6.8, -8.8, 7.2, {"cofre": 2}]]
const SECRETO_CASTILLO := [["s", -11.0, 6.0, 1.3], ["s", -11.0, 2.4, 2.6], ["s", -10.8, -1.2, 3.9], ["s", -10.4, -4.8, 5.3], ["s", -9.4, -8.2, 6.7], ["s", -6.0, -10.0, 7.9], ["m", -1.6, -12.4, 8.1], ["s", 2.8, -13.6, 8.6, {"mov": Vector3(1.0, 0, 0), "per": 4.2}], ["m", 7.6, -13.8, 8.4, {"cofre": 2}]]
const RELIQUIAS := {"1_1": "Cloud in a Jar", "1_2": "Star Compass", "1_3": "Sunbeetle", "1_4": "Captain Quack", "2_1": "Dragon Egg", "2_2": "King's Goblet", "2_3": "Grandma's Croquette", "2_4": "Sir Quackalot", "3_1": "Golden Ticket", "3_2": "Haunted Music Box", "3_3": "Admiral Teddy", "3_4": "Party Quack"}
const PISTAS := {"1": "En una rama del camino a la llave", "2": "Una subida secreta en la segunda zona", "3": "Se ve desde el parkour del jefe", "4": "Escucha: hace cuac"}
var juego
var mapa := 0
var plats: Array[Dictionary] = []
var botin: Array[Dictionary] = []      # coins, key, chests, jars, duck
var cp := Vector3.ZERO
var cp_i := -1
var en_ruta := false
var con_llave: Node3D
var candado: Node3D
var pozo := -999.0
var t := 0.0
var fuera := 0.0
var ruta_bot: Array[int] = []

func _ready() -> void: mapa = int(Partida.d.mundo)

# --- Building ---------------------------------------------------------------------------------------
func _marco(o: Vector3, a: Vector3, b: Vector3, q: Array) -> Vector3: return o + a * float(q[1]) + b * float(q[2]) + Vector3(0, q[3], 0)

func _holgura(o: Vector3, a: Vector3, b: Vector3, lista: Array, z: int) -> float:
	## How far a route stays from props, bell, forge and (at the fair) the rides.
	var isl: Dictionary = juego.mundo.islas[z]; var m := 99.0
	for q in lista:
		var p := _marco(o, a, b, q)
		for c in isl.obst: var d := Vector2(p.x - c.x, p.z - c.z).length() - 2.0; if float(q[3]) < 5.0: m = minf(m, d)
		if mapa == 0:
			for v in [Vector2(-44, -14), Vector2(40, -12), Vector2(-38, -62), Vector2(56, -78), Vector2(-50, 28), Vector2(33, 34), Vector2(-46, -120)]: m = minf(m, Vector2(p.x, p.z).distance_to(v) - 10.0)
		if mapa == 2:
			for v in juego.mundo.via: if absf(v.y - p.y) < 4.0: m = minf(m, Vector2(p.x - v.x, p.z - v.z).length() - 3.0)
			m = minf(m, Vector2(p.x - 28.5, p.z - 13.0).length() - 10.0); m = minf(m, Vector2(p.x, p.z - 18.6).length() - 6.5)
	return m

func _mejor_marco(z: int, lista: Array) -> Array:
	var isl: Dictionary = juego.mundo.islas[z]; var c: Vector3 = isl.c; var mejor: Array = []; var ms := -INF
	for i in 48:
		var ang := TAU * i / 48.0; var a := Vector3(cos(ang), 0, sin(ang)); var malo := false
		for k in 2: var pu: Dictionary = juego.mundo.puentes[k]; var g: Vector3 = (pu.a if k == z else pu.b) - c; g.y = 0; if (k == z or k == z - 1) and a.angle_to(g.normalized()) < 0.6: malo = true
		if malo: continue
		var o: Vector3 = c + a * float(juego.mundo.radio(z, a)); o.y = c.y
		for s in [1.0, -1.0]: var b := Vector3(-a.z, 0, a.x) * s as Vector3; var h := _holgura(o, a, b, lista, z); if h > ms: ms = h; mejor = [o, a, b]
	return mejor

func abrir(cual: String, z: int, ya := false) -> void:
	var lista: Array; var o: Vector3; var a: Vector3; var b: Vector3; var c: Vector3 = juego.mundo.islas[z].c
	match cual:
		"llave":
			if mapa == 1: lista = LLAVE_CASTILLO; o = c + Vector3(0, 0, 17); a = Vector3(0, 0, 1); b = Vector3(1, 0, 0)
			else: lista = LLAVE; var m := _mejor_marco(z, lista); o = m[0]; a = m[1]; b = m[2]
		"secreto":
			if mapa == 1: lista = SECRETO_CASTILLO; o = c; a = Vector3(1, 0, 0); b = Vector3(0, 0, 1)
			else: lista = SECRETO; var m := _mejor_marco(z, lista); o = m[0]; a = m[1]; b = m[2]
		"parkour":
			lista = PARKOUR.duplicate(true); var pu: Dictionary = juego.mundo.puentes[1]; o = pu.a; a = pu.d; b = Vector3(-a.z, 0, a.x); var L: float = Vector2(pu.b.x - pu.a.x, pu.b.z - pu.a.z).length(); var dy: float = pu.b.y - pu.a.y
			for q in lista: q[1] = float(q[1]) * (L / 16.4) if float(q[1]) > 9.0 else q[1]
			# The last three steps come down to the height of the arena.
			lista[12][3] = maxf(8.2, dy + 4.2); lista[13][3] = maxf(6.0, dy + 2.6); lista[14][3] = dy + 1.6; lista[14][1] = L - 1.6
	var base := plats.size(); pozo = c.y - ([9.0, 5.3, 0.45][mapa] as float)
	for i in lista.size():
		var q: Array = lista[i]; var op: Dictionary = q[4] if q.size() > 4 else {}; var p := _marco(o, a, b, q); var de: int = base + int(op.rama) if op.has("rama") else (plats.size() - 1 if i > 0 else -1); var previo: Vector3 = plats[de].casa if de >= 0 else o; _plataforma(q[0], p, op, a, b, cual, de, i * 0.09 if not ya else -1.0, previo)
		if not ya:
			var n := 2 if de >= 0 else 0
			for k in n: var f := (k + 1.0) / (n + 1.0); _moneda(previo.lerp(p, f) + Vector3(0, 1.4 + sin(f * PI) * 1.3, 0), i * 0.09)
	if cual == "parkour" and mapa == 2: _bolas(o, a, b)

func _plataforma(pieza: String, p: Vector3, op: Dictionary, a: Vector3, b: Vector3, cual: String, de: int, espera: float, previo: Vector3) -> void:
	var n := AnimatableBody3D.new(); n.sync_to_physics = false; n.collision_layer = 1; n.collision_mask = 0; add_child(n); var m := Modelos.pieza(TEMA[mapa] + "_" + pieza); n.add_child(m)
	if mapa == 0 and Partida.tema() > 0: for i in m.mesh.get_surface_count(): var o: Material = m.mesh.surface_get_material(i); if o is StandardMaterial3D and o.shading_mode != BaseMaterial3D.SHADING_MODE_UNSHADED: var t2: StandardMaterial3D = o.duplicate(); t2.albedo_color = [Color.WHITE, Color(1.15, 1.2, 1.7), Color(1.0, 0.75, 1.5)][Partida.tema()]; m.set_surface_override_material(i, t2)
	var cs := CollisionShape3D.new(); var r: float = PIEZA[pieza]
	if pieza == "viga": var bx := BoxShape3D.new(); bx.size = Vector3(5.2, 0.5, 0.95); cs.shape = bx
	elif mapa == 0 or pieza == "bote" or (mapa == 2 and pieza == "l"): var cy := CylinderShape3D.new(); cy.radius = r + 0.1; cy.height = 0.5; cs.shape = cy
	else: var bx := BoxShape3D.new(); bx.size = Vector3(r * 1.95, 0.5, r * 1.9); cs.shape = bx
	cs.position.y = -0.25; n.add_child(cs); var v := p - previo; v.y = 0
	n.rotation.y = atan2(-b.z, b.x) + float(op.get("giro", 0.0)) if pieza == "viga" else (atan2(v.x, v.z) if mapa > 0 else p.x)
	var d := {"n": n, "m": m, "casa": p, "r": r, "op": op, "tipo": pieza, "cual": cual, "de": de, "cs": cs, "fase": plats.size() * 1.3, "cae": -1.0, "mov": Vector3.ZERO, "lista": espera < 0.0, "vigas": Vector3(1, 0, 0).rotated(Vector3.UP, n.rotation.y)}
	if op.has("mov"): var q: Vector3 = op.mov; d.mov = a * q.x + b * q.z + Vector3(0, q.y, 0)
	plats.append(d); n.position = p
	if espera >= 0.0:
		# Rises from below, like the stones of the first bridge.
		n.position = p - Vector3(0, 22, 0); var tw := create_tween(); tw.tween_interval(espera); tw.tween_property(n, "position", p, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_callback(func(): d.lista = true; Sfx.en("piedra%d" % (plats.size() % 3), p, -2.0, randf_range(0.9, 1.4), 0.0); Fx.particulas("polvo", p))
	if op.has("cp"): _bandera(d)
	if op.has("trampa"): _trampa(d)
	if op.has("cofre"): _cofre(d, int(op.cofre))
	if op.has("llave"): _pon_llave(d)

func _bandera(d: Dictionary) -> void:
	var g := Node3D.new(); d.n.add_child(g); g.position = Vector3(d.r * 0.65, 0, 0); g.add_child(Modelos.pieza("banderin_palo")); var t2 := Modelos.pieza("banderin"); t2.position = Vector3(0, 2.0, 0); g.add_child(t2); d.tela = t2

func _trampa(d: Dictionary) -> void:
	var x := Modelos.pieza("cas_trampa" if mapa == 1 else "fer_trampa"); add_child(x); x.position = d.casa + Vector3(0, 5.15, 0); x.rotation.y = d.n.rotation.y; d.trampa = x
	if mapa == 0: x.mesh = Fx.piezas["fer_trampa"]; var mt := StandardMaterial3D.new(); mt.albedo_color = Color("8a8494"); mt.roughness = 0.9; x.material_override = mt

func _cofre(d: Dictionary, k: int) -> void:
	var g := Node3D.new(); d.n.add_child(g); g.position = Vector3(0, 0, -0.35); var de: Vector3 = plats[d.de].casa - d.casa if d.de >= 0 else Vector3(0, 0, 1); g.rotation.y = atan2(de.x, de.z) - d.n.rotation.y; g.add_child(Modelos.pieza("cofre_base")); var tapa := Modelos.pieza("cofre_tapa"); tapa.position = Vector3(0, 0.74, -0.5); g.add_child(tapa); var id := "%d_%d" % [mapa + 1, k]
	var l := OmniLight3D.new(); l.light_color = Color("ffd87a"); l.omni_range = 5.0; l.light_energy = 1.4; l.position.y = 1.3; g.add_child(l); botin.append({"q": "cofre", "n": g, "tapa": tapa, "id": id, "ya": id in Partida.d.tesoros, "abierto": false})

func _pon_llave(d: Dictionary) -> void:
	var p := Modelos.pieza("pedestal"); d.n.add_child(p); var k := Modelos.pieza("llave_oro"); k.position = Vector3(0, 2.0, 0); k.scale = Vector3.ONE * 1.25; d.n.add_child(k); var h := _haz(Color("ffd25a"), 26.0, 0.9); d.n.add_child(h); botin.append({"q": "llave", "n": k, "haz": h, "plat": d})

func _haz(col: Color, alto: float, r: float) -> MeshInstance3D:
	var h := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = r * 0.8; cm.bottom_radius = r; cm.height = alto; cm.cap_top = false; cm.cap_bottom = false; h.mesh = cm; h.position.y = alto / 2; h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var s := ShaderMaterial.new(); s.shader = load("res://shaders/haz.gdshader"); s.set_shader_parameter("color", col); h.material_override = s; return h

func _moneda(p: Vector3, espera: float) -> void:
	var m := Modelos.pieza("moneda"); m.scale = Vector3.ONE * 0.01; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); m.position = p; botin.append({"q": "moneda", "n": m}); var tw := create_tween(); tw.tween_interval(espera + 0.7); tw.tween_property(m, "scale", Vector3.ONE * 0.9, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _bolas(o: Vector3, a: Vector3, b: Vector3) -> void:
	## Funfear catches you in a ball pit.
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; var s := SphereMesh.new(); s.radius = 0.62; s.height = 1.24; s.radial_segments = 10; s.rings = 5; mm.mesh = s; var ps: Array[Vector3] = []; var r := RandomNumberGenerator.new(); r.seed = 3
	while ps.size() < 1500:
		var p := o + a * r.randf_range(-6, 24) + b * r.randf_range(-24, 27); var libre := true
		for z in [1, 2]: var c: Vector3 = juego.mundo.islas[z].c; if Vector2(p.x - c.x, p.z - c.z).length() < float(juego.mundo.islas[z].R) + (1.6 if z == 1 else 9.0): libre = false
		if libre: p.y = r.randf_range(-0.75, -0.2); ps.append(p)
	mm.instance_count = ps.size(); var cs := [Color("ff5a7a"), Color("ffd23a"), Color("5ac8ff"), Color("8aff8a"), Color("c08aff")]
	for i in ps.size(): mm.set_instance_transform(i, Transform3D(Basis(), ps[i])); mm.set_instance_color(i, cs[i % 5].srgb_to_linear())
	var x := MultiMeshInstance3D.new(); x.multimesh = mm; var mt := StandardMaterial3D.new(); mt.vertex_color_use_as_albedo = true; mt.roughness = 0.45; x.material_override = mt; x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(x)

func cerrojo(si: bool) -> void:
	## Padlock floating at the first gate until the key turns up.
	if si and candado == null: var pu: Dictionary = juego.mundo.puentes[0]; candado = Modelos.pieza("candado"); candado.scale = Vector3.ONE * 1.7; add_child(candado); candado.position = pu.a - pu.d * 0.5 + Vector3(0, 2.2, 0); candado.rotation.y = atan2(-pu.d.x, -pu.d.z)
	elif not si and candado: candado.queue_free(); candado = null

func adornar(z: int) -> void:
	## Jars to smash round the edge, and the duck in the second zone.
	for q in botin.duplicate(): if q.q in ["jarra", "pato"]: botin.erase(q); q.n.queue_free()
	var isl: Dictionary = juego.mundo.islas[z]; var c: Vector3 = isl.c; var r := RandomNumberGenerator.new(); r.randomize(); var pr: Array = []
	for i in 240:
		if pr.size() >= 10: break
		var ang := r.randf() * TAU; var a := Vector3(cos(ang), 0, sin(ang)); var p: Vector3 = c + a * (float(juego.mundo.radio(z, a)) * 0.975 - r.randf_range(1.1, 3.2)); var ok := true
		for o in isl.obst: if Vector2(p.x - o.x, p.z - o.z).length() < o.r + 0.7: ok = false
		for k in 2: var pu: Dictionary = juego.mundo.puentes[k]; if Vector2(p.x - pu.a.x, p.z - pu.a.z).length() < 4.5 or Vector2(p.x - pu.b.x, p.z - pu.b.z).length() < 4.5: ok = false
		for o in pr: if o.distance_to(p) < 1.1: ok = false
		if p.distance_to(isl.forja) < 4.2 or p.distance_to(isl.campana) < 3.0: ok = false
		if ok: p.y = juego.mundo.suelo(p); pr.append(p)
	for p in pr: var m := Modelos.pieza("rompe%d" % (mapa + 1)); add_child(m); m.position = p; m.rotation.y = r.randf() * TAU; m.scale = Vector3.ONE * r.randf_range(0.95, 1.2); botin.append({"q": "jarra", "n": m})
	if z == 1:
		# Behind the prop farthest from the centre of attention: you hear it before you see it.
		var mejor := Vector3.ZERO; var md := -1.0
		for o in isl.obst: var q := Vector3(o.x, 0, o.z); var d: float = q.distance_to(Vector3(isl.campana.x, 0, isl.campana.z)) + q.distance_to(Vector3(isl.forja.x, 0, isl.forja.z)); if o.r < 1.2 and d > md and Vector2(o.x - c.x, o.z - c.z).length() < float(juego.mundo.radio(z, q - Vector3(c.x, 0, c.z))) - 2.2: md = d; mejor = q + (q - Vector3(c.x, 0, c.z)).normalized() * (float(o.r) + 0.75)
		if md > 0.0:
			var m := Modelos.pieza("rel_%d_4" % (mapa + 1)); add_child(m); mejor.y = c.y; var ys: float = juego.mundo.suelo(mejor); mejor.y = (ys if absf(ys - c.y) < 0.9 else c.y) + 0.55; m.position = mejor; botin.append({"q": "pato", "n": m, "id": "%d_4" % (mapa + 1), "t": 3.0})
			if juego.bot: print("[bot] pato %d en %s, a %.1f del borde" % [mapa + 1, (mejor - c).snapped(Vector3.ONE * 0.1), float(juego.mundo.radio(z, mejor - c)) * 0.975 - 0.7 - Vector2(mejor.x - c.x, mejor.z - c.z).length()])

func hundir() -> void:
	## The way back falls apart.
	for i in plats.size():
		var d := plats[i]; d.lista = false; d.cs.disabled = true; var tw := create_tween(); tw.tween_interval(0.06 * i); tw.tween_callback(func(): Sfx.en("piedra%d" % (i % 3), d.n.global_position, 0.0, 0.7, 0.1); Fx.particulas("polvo", d.n.global_position)); tw.tween_property(d.n, "position:y", d.n.position.y - 45.0, 1.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); tw.tween_callback(d.n.hide)
		if d.has("trampa"): d.trampa.hide()

# --- Every frame -------------------------------------------------------------------------------------
func _physics_process(dt: float) -> void:
	t += dt; var j: Jugador = juego.jugador; var h := j.global_position; var sobre := -1
	for i in plats.size():
		var d := plats[i]; if not d.lista: continue
		var n: AnimatableBody3D = d.n; var pos: Vector3 = d.casa + d.mov * sin(t * TAU / float(d.op.get("per", 4.0)) + d.fase)
		if d.cae >= 0.0:
			d.cae += dt
			if d.cae < 0.65: pos += Vector3(sin(t * 60.0), 0, cos(t * 53.0)) * 0.05
			elif d.cae < 3.2: pos.y -= pow(d.cae - 0.65, 2.0) * 14.0
			else: d.cae = -1.0; d.m.scale = Vector3.ONE * 0.05; create_tween().tween_property(d.m, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		# One way: solid only from above, so nobody bumps their head.
		d.cs.disabled = h.y < pos.y - 0.4 or d.cae > 1.0
		n.position = pos; d.m.scale.y = lerpf(d.m.scale.y, 1.0, 1.0 - exp(-10.0 * dt)); var v := h - pos
		if absf(v.y) < 0.35 and Vector2(v.x, v.z).length() < (float(d.r) + 0.45 if d.tipo != "viga" else 2.9) and j.is_on_floor(): sobre = i
		if d.has("trampa"): _golpea_trampa(d, j)
		if d.has("tela"): d.tela.rotation.y = 0.35 * sin(t * 3.0 + d.fase)
	if sobre >= 0: _pisa(sobre, j)
	_mira_botin(dt, j)
	if con_llave: var q := h + Vector3(0, 2.6, 0) - j.mira * 1.1 + Vector3(0, 0.15 * sin(t * 3.0), 0); con_llave.global_position = con_llave.global_position.lerp(q, 1.0 - exp(-7.0 * dt)); con_llave.rotation.y += dt * 2.0
	if candado: candado.position.y += sin(t * 2.0) * 0.002
	if en_ruta and h.y < pozo: caer()

func _pisa(i: int, j: Jugador) -> void:
	var d := plats[i]
	if d.tipo == "bote" and j.velocity.y <= 0.5: j.rebotar(17.2); d.m.scale.y = 0.45; Sfx.en("trampolin", d.n.global_position, 3.0); Fx.anillo(d.n.global_position, 2.2, Color.WHITE, 0.35); Fx.particulas("confeti" if mapa == 2 else "polvo", d.n.global_position); return
	if d.op.has("cae") and d.cae < 0.0: d.cae = 0.0; Sfx.en("piedra1", d.n.global_position, -2.0, 1.5)
	if d.op.has("cp") and cp_i != i:
		cp_i = i; cp = d.casa + Vector3(0, 0.3, 0); d.tela.material_override = Fx._solido(Color("ffd23a"), 1.0); Sfx.en("control", d.casa, 2.0, 1.0, 0.0); Fx.anillo(d.casa, 3.4, Color("ffd23a"), 0.6); Fx.texto(d.casa + Vector3(0, 3.0, 0), "Punto de control", 34, Color("ffe08a"), 1.1)

func _golpea_trampa(d: Dictionary, j: Jugador) -> void:
	# Swings across the beam; a clear gap opens twice per cycle.
	var x: MeshInstance3D = d.trampa; var g := sin(t * 1.9 + d.fase) * 1.15; var eje: Vector3 = d.vigas; x.basis = Basis(eje, g) * Basis(Vector3.UP, d.n.rotation.y + PI / 2); var punta: Vector3 = x.position + Vector3(0, -4.3, 0).rotated(eje, g)
	if fmod(t * 1.9 + d.fase, PI) < 0.035: Sfx.en("tajo_pesado", punta, -6.0, 0.8)
	if punta.distance_to(j.global_position + Vector3(0, 0.9, 0)) < 1.45 and j.invul <= 0.0 and j.estado != "muerto": var dir := Vector3(0, -4.3, 0).rotated(eje, g + 0.1 * signf(cos(t * 1.9 + d.fase))) - Vector3(0, -4.3, 0).rotated(eje, g); dir.y = 0; j.empellon(dir.normalized() * 15.0, Partida.vida_max() * 0.06)

func _mira_botin(dt: float, j: Jugador) -> void:
	var h := j.global_position + Vector3(0, 1.0, 0); if j.estado == "muerto": return
	for q in botin.duplicate():
		var n: Node3D = q.n; var p := n.global_position
		match q.q:
			"moneda":
				n.rotation.y += dt * 3.0
				if p.distance_to(h) < 1.5: botin.erase(q); n.queue_free(); juego.gana_monedas(1); Fx.particulas("magia", p, Vector3.UP, Color("ffd25a"), 0.5)
			"llave":
				n.rotation.y += dt * 1.6; n.position.y = 2.0 + 0.15 * sin(t * 2.4)
				if p.distance_to(h) < 2.0: botin.erase(q); q.haz.queue_free(); n.reparent(self); con_llave = n; n.scale = Vector3.ONE * 0.9; juego.coge_llave()
			"cofre": if not q.abierto and Vector2(p.x - h.x, p.z - h.z).length() < 1.75 and absf(p.y + 1.0 - h.y) < 0.8 and juego.modo == "libre": q.abierto = true; _abre_cofre(q)
			"pato":
				q.t -= dt; n.rotation.y = atan2(h.x - p.x, h.z - p.z)
				if q.t <= 0.0: q.t = randf_range(3.5, 6.5); Sfx.en("pato", p, 3.0, 1.15); create_tween().tween_property(n, "scale", Vector3.ONE, 0.25).from(Vector3(1.25, 0.7, 1.25)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				if p.distance_to(h) < 1.9 and juego.modo == "libre": botin.erase(q); juego.halla_tesoro(q.id, n)

func _abre_cofre(q: Dictionary) -> void:
	var p: Vector3 = q.n.global_position; Sfx.en("cofre", p, 4.0, 1.0, 0.0); create_tween().tween_property(q.tapa, "rotation:x", -1.9, 0.6).set_delay(0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if q.ya: await get_tree().create_timer(0.6).timeout; juego.soltar_monedas(p + Vector3(0, 1, 0), 25); Fx.texto(p + Vector3(0, 2.2, 0), "Ya tenías esta reliquia", 30, Color("ffe08a"), 1.4); return
	var r := Modelos.pieza("rel_" + q.id); r.scale = Vector3.ONE * 0.05; add_child(r); r.global_position = p + Vector3(0, 0.7, 0); juego.halla_tesoro(q.id, r)

func romper(p: Vector3, r: float, mira := Vector3.ZERO, arco := PI) -> bool:
	var dio := false
	for q in botin.duplicate():
		if q.q != "jarra" and q.q != "pato": continue
		var v: Vector3 = q.n.global_position - p; v.y = 0; if v.length() > r or v.length() > 0.8 and mira != Vector3.ZERO and mira.angle_to(v.normalized()) > arco: continue
		if q.q == "pato": q.t = 0.0; continue
		dio = true; botin.erase(q); var x: Vector3 = q.n.global_position + Vector3(0, 0.5, 0); q.n.queue_free(); Sfx.en("rompe", x, 0.0, randf_range(0.9, 1.2)); Fx.particulas("confeti" if mapa == 2 else "cascote", x, Vector3.UP, Color.WHITE, 0.6); Fx.particulas("polvo", x); Fx.sacudir(0.1)
		if randf() < 0.75: juego.soltar_monedas(x, randi_range(1, 3 + mapa))
		else: juego.soltar_almas(x, randi_range(2, 5))
	return dio

# --- Where the hero may go ------------------------------------------------------------------------------
func libre(p: Vector3, en_suelo: bool) -> bool:
	## True while the hero is on a route: no invisible walls, and falling is possible.
	if plats.is_empty(): return false
	if juego.modo in ["cine", "forja"]: return en_ruta      # cutscenes happen wherever the hero stands
	if juego.modo != "libre": en_ruta = false; return false
	for z in [juego.isla, juego.isla + 1]:
		if z > 2 or (z != juego.isla and juego.interludio != "parkour"): continue
		var c: Vector3 = juego.mundo.islas[z].c; var v := Vector3(p.x - c.x, 0, p.z - c.z)
		if v.length() < float(juego.mundo.radio(z, v)) * 0.975 - 0.72:
			if en_suelo and p.y < c.y + 1.0: en_ruta = false
			return en_ruta or mapa == 1 and p.y > c.y + 1.0
	if en_ruta: return true
	for d in plats: if d.lista and Vector2(p.x - d.casa.x, p.z - d.casa.z).length() < 4.0: en_ruta = true; return true
	return false

func pasillo(p: Vector3) -> Vector3:
	## The castle gate is narrow.
	if mapa != 1 or juego.interludio != "parkour": return p
	var pu: Dictionary = juego.mundo.puentes[1]; var v: Vector3 = p - pu.a; var s := v.dot(pu.d); var b := Vector3(-pu.d.z, 0, pu.d.x); var l := v.dot(b); return p - b * (l - clampf(l, -1.9, 1.9)) if s > -0.4 and s < 1.7 else p

func caer() -> void:
	var j: Jugador = juego.jugador; var p := j.global_position; Sfx.en("chapuzon" if mapa == 1 else "trampolin" if mapa == 2 else "tajo_pesado", p, 2.0, 0.9); Fx.particulas("confeti" if mapa == 2 else "magia", p + Vector3(0, 1, 0), Vector3.UP, Color("8fd8ff"), 1.8); var q := cp if cp_i >= 0 else _inicio(); en_ruta = cp_i >= 0; juego.caidas += 1; _traza(p); juego.br_k = maxi(0, juego.br.find(cp_i)) if cp_i >= 0 else 0; j.reaparecer(q, Partida.vida_max() * 0.05)
func _inicio() -> Vector3:
	var c: Vector3 = juego.mundo.islas[juego.isla].c; var d: Vector3 = plats[0].casa - c
	for x in plats:
		if x.cual == "parkour": d = x.casa - c; break
	d.y = 0; return c + d.normalized() * (float(juego.mundo.radio(juego.isla, d)) * 0.975 - 2.2) + Vector3(0, 0.6, 0)
func _traza(p: Vector3) -> void: if juego.bot: print("[bot] cae #%d yendo a %d desde %s" % [juego.caidas, juego.br_k, p.snapped(Vector3.ONE * 0.1)])
