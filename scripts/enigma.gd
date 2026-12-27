class_name Enigma
extends Node3D
## A game that opens a gate, instead of a key. "obeliscos": repeat the notes in order. "conchas": follow the pearl.
const COLOR := [Color("ff5a5a"), Color("ffc83a"), Color("4ad88a"), Color("4aa8ff")]
const TONO := [0.75, 0.94, 1.12, 1.5]
var juego
var tipo := "obeliscos"
var isla := 0
var piezas: Array = []       # {n, gema, luz, i}
var serie: Array[int] = []
var va := 0
var ronda := 0
var modo := "mira"           # mira: watch; toca: your turn; fin
var fallos := 0
var perla := 0
var extra := false           # the hard rerun that hides a relic
signal resuelto

func montar(g, t: String, z: int) -> void:
	juego = g; tipo = t; isla = z; var isl: Dictionary = juego.mundo.islas[z]; var c: Vector3 = isl.c; var pu: Vector3 = juego.mundo.puentes[z].d; var n := 4 if tipo == "obeliscos" else 3
	for i in n:
		var p: Vector3 = c + (pu.rotated(Vector3.UP, (1.5 - i) * 0.52) * 8.6 if tipo == "obeliscos" else pu * 6.0 + pu.cross(Vector3.UP) * (i - 1) * 4.6); p.y = juego.mundo.suelo(p); var a := Node3D.new(); add_child(a); a.global_position = p; a.rotation.y = atan2(-pu.x, -pu.z)
		var q := {"n": a, "i": i}
		if tipo == "obeliscos":
			a.add_child(Modelos.pieza("obelisco")); var ge := Modelos.pieza("gema"); ge.position.y = 3.9; ge.scale = Vector3.ONE * 0.9; ge.material_override = Fx._solido(COLOR[i], 0.55); a.add_child(ge); var l := OmniLight3D.new(); l.light_color = COLOR[i]; l.omni_range = 8.0; l.light_energy = 0.6; l.position.y = 3.6; a.add_child(l); q.gema = ge; q.luz = l; a.position.y -= 5.0; create_tween().tween_property(a, "position:y", p.y, 0.8).set_delay(0.15 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		else:
			a.add_child(Modelos.pieza("cj_base")); var tp := Node3D.new(); tp.position = Vector3(0, 0.12, 0); a.add_child(tp); tp.add_child(Modelos.pieza("cj_tapa")); q.tapa = tp; a.scale = Vector3.ONE * 0.05; create_tween().tween_property(a, "scale", Vector3.ONE * 1.35, 0.5).set_delay(0.15 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); q.sitio = p
		piezas.append(q); juego.rutas.botin.append({"q": "enigma", "n": a, "i": i, "e": self}); Fx.particulas("polvo", p, Vector3.UP, Color(0.9, 0.8, 0.6), 1.8)
	if tipo == "conchas": bola = Modelos.pieza("perla"); piezas[1].n.add_child(bola); bola.position = Vector3(0, 0.55, 0.75)
	Sfx.en("temblor", c, 2.0, 1.2)

func empieza() -> void: await _t(0.8); _ronda()
func _t(s: float) -> void: await get_tree().create_timer(s, false).timeout
func largo() -> int: return 3 + ronda

var bola: Node3D

func _abre(i: int, si: bool, s := 0.3) -> void: create_tween().tween_property(piezas[i].tapa, "rotation:x", -1.15 if si else 0.0, s).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); Sfx.en("cofre" if si else "escudo", piezas[i].n.global_position, -6.0, 1.5)

func _trile() -> void:
	## Three clams, one pearl, and hands quicker than the eye.
	modo = "mira"; perla = randi() % 3; bola.reparent(piezas[perla].n, false); bola.position = Vector3(0, 0.55, 0.75); bola.visible = true; juego.hud.pista("No pierdas de vista la perla   ·   %d de 3" % (ronda + 1)); await _t(0.3)
	for i in 3: _abre(i, true)
	await _t(1.5); if not is_inside_tree(): return
	for i in 3: _abre(i, false)
	await _t(0.45); if not is_inside_tree(): return
	bola.visible = false; var s: float = [0.55, 0.42, 0.32][ronda]
	for k in 4 + 2 * ronda:
		var a := randi() % 3; var b := (a + randi_range(1, 2)) % 3; var A: Vector3 = piezas[a].sitio; var B: Vector3 = piezas[b].sitio; var l: Vector3 = (B - A).cross(Vector3.UP).normalized() * 1.9; Sfx.en("tajo0", (A + B) / 2.0, -4.0, 0.8 + 0.1 * ronda)
		var t := create_tween().set_parallel(); t.tween_method(func(x: float): piezas[a].n.global_position = A.lerp(B, x) + l * sin(x * PI), 0.0, 1.0, s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT); t.tween_method(func(x: float): piezas[b].n.global_position = B.lerp(A, x) - l * sin(x * PI), 0.0, 1.0, s).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT); await t.finished; if not is_inside_tree(): return
		piezas[a].sitio = B; piezas[b].sitio = A; await _t(0.05)
	modo = "toca"; juego.hud.pista("¿Dónde está? Golpea una concha   ·   %d de 3" % (ronda + 1))

func _elige(i: int) -> void:
	modo = "mira"; bola.visible = true; _abre(i, true); var p: Vector3 = piezas[i].n.global_position; Fx.particulas("polvo", p + Vector3(0, 0.8, 0), Vector3.UP, Color(0.7, 0.95, 1.0), 1.4); await _t(0.5); if not is_inside_tree(): return
	if i == perla:
		ronda += 1; Sfx.ui("superada", -6.0, 1.2); Fx.anillo(p, 4.0, Color("ffd0f0"), 0.5); Fx.particulas("magia", p + Vector3(0, 1, 0), Vector3.UP, Color("ffd0f0"), 2.0); Fx.texto(p + Vector3(0, 3.0, 0), "¡Ahí estaba!", 50, Color("c8ffb0"), 1.0)
	else: fallos += 1; Sfx.ui("ui_no", 0.0, 0.7); Fx.sacudir(0.3); Fx.texto(p + Vector3(0, 3.0, 0), "Vacía…", 46, Color("ff9a8a"), 1.1); await _t(0.3); _abre(perla, true)
	await _t(1.2); if not is_inside_tree(): return
	for k in 3: _abre(k, false)
	await _t(0.4); if not is_inside_tree(): return
	if ronda < 3: _trile()
	else: modo = "fin"; juego.hud.pista(""); resuelto.emit()

func _ronda() -> void:
	if tipo == "conchas": _trile(); return
	modo = "mira"; va = 0; serie = []; for i in largo(): serie.append(randi() % 4 if serie.is_empty() else (serie[-1] + randi_range(1, 3)) % 4 if randf() < 0.85 else serie[-1])
	_ensena()

func _ensena() -> void:
	modo = "mira"; va = 0; juego.hud.pista("Mira y escucha   ·   %d de 3" % (ronda + 1)); await _t(0.7)
	for i in serie:
		if not is_inside_tree(): return
		_brilla(i, 0.45); await _t(0.62 - 0.05 * ronda)
	modo = "toca"; juego.hud.pista("Golpéalos en el mismo orden   ·   %d de 3" % (ronda + 1))

func _brilla(i: int, s: float) -> void:
	var q: Dictionary = piezas[i]; var p: Vector3 = q.gema.global_position; Sfx.en("yunque", p, 2.0, TONO[i], 0.0); Sfx.en("bien", p, 0.0, TONO[i], 0.0, 0.0); q.gema.material_override = Fx._solido(COLOR[i].lightened(0.35), 2.2); q.luz.light_energy = 6.0; Fx.anillo(q.n.global_position + Vector3(0, 0.2, 0), 3.4, COLOR[i], 0.5); Fx.particulas("magia", p, Vector3.UP, COLOR[i], 1.6)
	var t := create_tween(); t.tween_property(q.gema, "scale", Vector3.ONE * 1.5, 0.08); t.tween_property(q.gema, "scale", Vector3.ONE * 0.9, s); t.parallel().tween_property(q.luz, "light_energy", 0.6, s); t.tween_callback(func(): q.gema.material_override = Fx._solido(COLOR[i], 0.55))

func _process(dt: float) -> void: for q in piezas: if q.has("gema"): q.gema.rotation.y += dt * 0.9

func quiere() -> int: return serie[va] if modo == "toca" and tipo == "obeliscos" else perla if modo == "toca" else -1      # what the bot should hit

func golpeado(i: int) -> void:
	if modo != "toca": return
	if tipo == "conchas": _elige(i); return
	_brilla(i, 0.35)
	if i != serie[va]:
		fallos += 1; modo = "mira"; Sfx.ui("ui_no", 0.0, 0.7); Fx.sacudir(0.4); Fx.texto(piezas[i].n.global_position + Vector3(0, 5.4, 0), "¡Ese no!", 46, Color("ff9a8a"), 1.1); await _t(1.0); if is_inside_tree(): _ensena()
		return
	va += 1; if va < serie.size(): return
	modo = "mira"; ronda += 1; Sfx.ui("superada", -6.0, 1.2); for k in 4: get_tree().create_timer(0.1 * k).timeout.connect(_brilla.bind(k, 0.4))
	Fx.texto(piezas[i].n.global_position + Vector3(0, 5.4, 0), "¡Bien!", 50, Color("c8ffb0"), 1.0); await _t(1.3); if not is_inside_tree(): return
	if ronda < 3: _ronda()
	else: modo = "fin"; juego.hud.pista(""); resuelto.emit()

func retirar() -> void:
	for q in juego.rutas.botin.duplicate(): if q.q == "enigma": juego.rutas.botin.erase(q)
	for q in piezas: create_tween().tween_property(q.n, "position:y", q.n.position.y - 6.0, 1.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	Sfx.en("temblor", piezas[0].n.global_position, 0.0, 1.3); get_tree().create_timer(1.4).timeout.connect(queue_free)
