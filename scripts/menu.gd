class_name Menu
extends Control
## Start screen: play, build your hero, choose a map. The hero stands live in the scene behind.
const TINTA := Color("151026")
const CLARO := Color("fdf8ee")
const ORO := Color("ffd25a")
var hud: Hud
var pagina := "inicio"
var pags := {}
var pest := "cuerpo"
var cuerpo: VBoxContainer
var tabs := {}
var aviso: Label
var b_jugar: Button
var b_mapa: Label
var b_super: Button
var niveles := {}             # survival: one card per difficulty
var nombre: Label
var l_mon: Label
var b_compra: Button
var prueba := {}              # piece being tried on: {clave, k}
var puesto := {}

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Soft shade on the left so text reads on any sky.
	var g := Gradient.new(); g.set_color(0, Color(TINTA, 0.78)); g.set_color(1, Color(TINTA, 0.0)); var gt := GradientTexture2D.new(); gt.gradient = g; gt.fill_to = Vector2(1, 0)
	var t := TextureRect.new(); t.texture = gt; t.anchor_bottom = 1.0; t.anchor_right = 0.62; t.stretch_mode = TextureRect.STRETCH_SCALE; t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(t)
	_inicio(); _personaje(); _mapas(); _reliquias(); _partidas(); _super()

func _l(tx: String, tam: int, f: Font, c := CLARO, borde := 0) -> Label:
	var l := Label.new(); l.text = tx; l.add_theme_font_override("font", f); l.add_theme_font_size_override("font_size", tam); l.add_theme_color_override("font_color", c); l.add_theme_color_override("font_outline_color", Color(TINTA, 0.8)); l.add_theme_constant_override("outline_size", borde); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; return l

func _pag(n: String) -> Control:
	var c := Control.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(c); pags[n] = c; c.visible = false; return c

func ir(n: String) -> void:
	if n != pagina: Sfx.ui("ui_ok", -8.0)
	if pagina == "personaje" and n != "personaje": hud.juego.giro_menu = 0.0; if not prueba.is_empty(): _suelta(); hud.juego.jugador.vestir()
	pagina = n
	for k in pags:
		pags[k].visible = k == n
		if k == n: pags[k].modulate.a = 0.0; create_tween().tween_property(pags[k], "modulate:a", 1.0, 0.2); pags[k].position.x = -36.0; create_tween().tween_property(pags[k], "position:x", 0.0, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	match n:
		"inicio":
			b_jugar.grab_focus(); var d: Dictionary = Partida.d; b_jugar.text = "Continuar" if int(d.bajas) > 0 else "Jugar"; var rs := 0; for k in d.super: rs = maxi(rs, int(d.super[k].get("ola", 0)))
			b_super.text = "Supervivencia" + ("   ·   récord %d" % rs if rs > 0 else ""); b_mapa.text = "%s  ·  %s  ·  %s, ronda %d" % [d.nombre if String(d.nombre) != "" else "Partida %d" % Partida.hueco, Partida.mundo().nombre, Partida.islas()[int(d.isla)].nombre, int(d.ronda) + 1]
		"personaje": _llena(pest)
		"mapas": _llena_mapas()
		"reliquias": _llena_reliquias()
		"partidas": _llena_partidas()
		"super": _llena_super()

func _boton(t: String, tam: int, principal := false) -> Button:
	var b: Button = hud._boton(t, tam, principal)
	if not principal: b.add_theme_stylebox_override("normal", hud._caja(Color(TINTA, 0.6), 14)); b.add_theme_stylebox_override("hover", hud._caja(Color(TINTA, 0.9), 14))
	return b

func _inicio() -> void:
	var p := _pag("inicio"); var t := _l("Bonkblade", 148, hud.f_t, CLARO, 24); p.add_child(t); hud._pon(t, 0, 0, 90, 92, 1200, 170)
	b_mapa = _l("", 26, hud.f_b, ORO, 8); p.add_child(b_mapa); hud._pon(b_mapa, 0, 0, 98, 268, 1000, 36)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 9); p.add_child(v); hud._pon(v, 0, 0, 96, 318, 460, 470)
	b_jugar = _boton("Continuar" if int(Partida.d.bajas) > 0 else "Jugar", 40, true); b_jugar.custom_minimum_size.y = 88; b_jugar.pressed.connect(func(): Sfx.ui("ui_ok"); hud.juego.empezar()); v.add_child(b_jugar)
	b_super = _boton("Supervivencia", 27); b_super.custom_minimum_size.y = 66; b_super.pressed.connect(func(): ir("super")); v.add_child(b_super)
	var gr := GridContainer.new(); gr.columns = 2; gr.add_theme_constant_override("h_separation", 10); gr.add_theme_constant_override("v_separation", 10); v.add_child(gr)
	for q in [["Partidas", func(): ir("partidas")], ["Personaje", func(): ir("personaje")], ["Habilidades", func(): hud.juego.abrir_arbol()], ["Mapas", func(): ir("mapas")], ["Reliquias", func(): ir("reliquias")], ["Tutorial", func(): Partida.repaso = true; hud.juego.empezar()], ["Ajustes", func(): hud.ajustes(true)], ["Salir", func(): get_tree().quit()]]: var b := _boton(q[0], 23); b.custom_minimum_size = Vector2(225, 56); b.pressed.connect(q[1]); gr.add_child(b)
	var ve := _l("v" + String(ProjectSettings.get_setting("application/config/version")), 17, hud.f_b, Color(CLARO, 0.75), 6); p.add_child(ve); hud._pon(ve, 1, 0, -150, 26, 120, 24); ve.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var c := _l("WASD mover   ·   Clic atacar   ·   Espacio saltar   ·   Shift o doble W esquivar   ·   F golpe especial   ·   R habilidad   ·   1 2 3 4 armas   ·   E forja   ·   H habilidades", 19, hud.f_b, CLARO, 7); p.add_child(c); hud._pon(c, 0, 1, 98, -58, 1400, 30)
	if hud.juego.args.has("cartel"): v.modulate.a = 0.0; c.visible = false; b_mapa.modulate.a = 0.0; hud._pon(t, 0, 0, 34, 300, 1200, 170)     # clean key art for the README

# --- Character ------------------------------------------------------------------------------------
func _personaje() -> void:
	var p := _pag("personaje"); var t := _l("Tu personaje", 60, hud.f_t, CLARO, 14); p.add_child(t); hud._pon(t, 0, 0, 90, 60, 900, 76)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); p.add_child(h); hud._pon(h, 0, 0, 92, 158, 700, 56)
	l_mon = _l("", 34, hud.f_t, ORO, 10); p.add_child(l_mon); hud._pon(l_mon, 1, 0, -360, 60, 300, 44); l_mon.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for q in [["cuerpo", "Cuerpo"], ["ropa", "Ropa"], ["traje", "Trajes"], ["cabeza", "Cabeza"], ["espalda", "Espalda"]]: var b := _boton(q[1], 23); b.pressed.connect(func(): Sfx.ui("ui", -6.0); _llena(q[0])); h.add_child(b); tabs[q[0]] = b
	cuerpo = VBoxContainer.new(); cuerpo.add_theme_constant_override("separation", 14); p.add_child(cuerpo); hud._pon(cuerpo, 0, 0, 96, 244, 660, 460)
	aviso = _l("", 22, hud.f_b, ORO, 6); p.add_child(aviso); hud._pon(aviso, 0, 1, 98, -190, 700, 32)
	var f := HBoxContainer.new(); f.add_theme_constant_override("separation", 12); p.add_child(f); hud._pon(f, 0, 1, 96, -138, 640, 66); b_compra = _boton("", 26, true); b_compra.pressed.connect(_comprar); p.add_child(b_compra); hud._pon(b_compra, 1, 1, -560, -150, 400, 74); b_compra.visible = false
	var s := _boton("Listo", 28, true); s.custom_minimum_size.x = 220; s.pressed.connect(listo); f.add_child(s); var a := _boton("Al azar", 24); a.pressed.connect(_azar); f.add_child(a); p.set_meta("listo", s)
	var g := _l("Arrastra con el ratón para girarlo", 19, hud.f_b, CLARO, 7); p.add_child(g); hud._pon(g, 1, 1, -520, -58, 440, 30); g.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

func listo() -> void:
	## Same wardrobe from the title and from the smith: go back to wherever it was opened.
	Partida.guardar(); if hud.juego.modo == "vestidor": hud.juego.cerrar_vestidor()
	else: ir("inicio")

func _suelta() -> void:
	## Takes off anything tried on but not bought.
	if not prueba.is_empty(): Partida.d.look[prueba.clave] = puesto.k; prueba = {}; b_compra.visible = false

func _probar(clave: String, k: String) -> void:
	_suelta()
	if Partida.tiene(clave, k): Partida.d.look[clave] = k; Sfx.ui("ui_ok", -6.0)
	elif Partida.precio(clave, k) < 0: Sfx.ui("ui_no"); _aplica(); _llena(pest); aviso.text = "No se vende: está en una sala secreta. Busca una pared agrietada en %s." % Partida.MUNDOS[Salas.SALAS.map(func(q): return q.premio).find(k)].nombre; return
	else:
		puesto = {"k": Partida.d.look[clave]}; prueba = {"clave": clave, "k": k}; Partida.d.look[clave] = k; Sfx.ui("ui", -2.0, 1.2)
	_aplica(); _llena(pest)

func _comprar() -> void:
	if prueba.is_empty(): return
	var c: String = prueba.clave; var k: String = prueba.k; Partida.d.look[c] = puesto.k
	if Partida.comprar_ropa(c, k): prueba = {}; Sfx.ui("mejora"); Sfx.ui("moneda"); _aplica(); var p: Vector3 = hud.juego.jugador.global_position + Vector3(0, 1.2, 0); Fx.particulas("confeti", p, Vector3.UP, Color.WHITE, 1.3); Fx.anillo(p - Vector3(0, 1.1, 0), 4.0, ORO); _llena(pest)
	else: Partida.d.look[c] = k; Sfx.ui("ui_no"); aviso.text = "Te faltan %d monedas. Las sueltan los enemigos y cada ronda superada." % (Partida.precio(c, k) - int(Partida.d.monedas))

func _aplica(gesto := true) -> void:
	hud.juego.jugador.vestir(); if gesto: hud.juego.jugador.anim("Cheer", 0.1); get_tree().create_timer(1.2).timeout.connect(func(): if hud.juego.modo in ["titulo", "vestidor"]: hud.juego.jugador.anim("Idle", 0.3))

func _azar() -> void:
	var l: Dictionary = Partida.d.look
	l.heroe = Partida.HEROES.keys().pick_random(); l.ropa = randi() % Partida.COLORES.size(); l.capa = randi() % Partida.COLORES.size(); l.piel = randi() % 5; l.pelo = randi() % Partida.PELOS.size(); _suelta(); l.cabeza = Partida.CABEZAS.keys().filter(func(k): return Partida.tiene("cabeza", k)).pick_random(); l.espalda = Partida.ESPALDAS.keys().filter(func(k): return Partida.tiene("espalda", k)).pick_random(); l.traje = "normal"; Sfx.ui("mejora", -10.0, 1.3); _aplica(); _llena(pest)

func _llena(n: String) -> void:
	if n != pest and not prueba.is_empty(): _suelta(); _aplica(false)
	pest = n; aviso.text = ""; l_mon.text = "%d monedas" % int(Partida.d.monedas); b_compra.visible = not prueba.is_empty()
	if not prueba.is_empty(): b_compra.text = "Comprar   %d" % Partida.precio(prueba.clave, prueba.k); b_compra.modulate.a = 1.0 if int(Partida.d.monedas) >= Partida.precio(prueba.clave, prueba.k) else 0.6
	for k in tabs: tabs[k].add_theme_stylebox_override("normal", hud._caja(ORO if k == n else Color(TINTA, 0.6), 14)); for q in ["font_color", "font_hover_color", "font_focus_color"]: tabs[k].add_theme_color_override(q, TINTA if k == n and q != "font_hover_color" else CLARO)
	for c in cuerpo.get_children(): cuerpo.remove_child(c); c.queue_free()
	match n:
		"cuerpo":
			_titulo("Héroe"); var g := _rejilla(4)
			for k in Partida.HEROES: _pieza(g, Partida.HEROES[k], Partida.d.look.heroe == k, true, func(): Partida.d.look.heroe = k; _aplica(); _llena(pest))
			_colores("Piel", "piel", Partida.PIELES); _colores("Pelo", "pelo", Partida.PELOS)
		"ropa": _colores("Color de la ropa", "ropa", Partida.COLORES); _colores("Color de la capa", "capa", Partida.COLORES)
		"traje": _titulo("Material del traje"); _lista(Partida.TRAJES, "traje")
		"cabeza": _titulo("En la cabeza"); _lista(Partida.CABEZAS, "cabeza")
		"espalda": _titulo("En la espalda"); _lista(Partida.ESPALDAS, "espalda")

func _titulo(t: String) -> void: cuerpo.add_child(_l(t, 22, hud.f_b, CLARO, 6))
func _rejilla(n: int) -> GridContainer: var g := GridContainer.new(); g.columns = n; g.add_theme_constant_override("h_separation", 12); g.add_theme_constant_override("v_separation", 12); cuerpo.add_child(g); return g

func _pieza(g: Control, t: String, act: bool, libre: bool, f: Callable, pide := "") -> void:
	var b := _boton(t, 20); b.custom_minimum_size = Vector2(150, 64); b.clip_text = true
	b.add_theme_stylebox_override("normal", hud._caja(Color(TINTA, 0.72 if libre else 0.45), 14, 3 if act else 0, ORO)); b.add_theme_stylebox_override("hover", hud._caja(Color(TINTA, 0.92), 14, 3 if act else 0, ORO))
	if not libre: for q in ["font_color", "font_hover_color", "font_focus_color"]: b.add_theme_color_override(q, Color(CLARO, 0.42))
	b.mouse_entered.connect(func(): aviso.text = pide); b.focus_entered.connect(func(): aviso.text = pide); b.pressed.connect(f if libre else func(): Sfx.ui("ui_no", -4.0); aviso.text = pide); g.add_child(b)

func _lista(t: Dictionary, clave: String) -> void:
	var g := _rejilla(4)
	for k in t:
		var mio := Partida.tiene(clave, k); var pr := Partida.precio(clave, k); _pieza(g, t[k][0] + ("" if mio else "\nSecreto" if pr < 0 else "\n%d" % pr), Partida.d.look[clave] == k, true, _probar.bind(clave, k)); var b: Button = g.get_child(-1); b.custom_minimum_size = Vector2(158, 66); b.add_theme_font_size_override("font_size", 17)
		if not mio: for q in ["font_color", "font_hover_color", "font_focus_color"]: b.add_theme_color_override(q, Color("8fe8ff") if pr >= 5000 else ORO if pr >= 2500 else Color("ffe9b8"))

func _colores(t: String, clave: String, cs: Array) -> void:
	_titulo(t); var g := _rejilla(12); g.add_theme_constant_override("h_separation", 8)
	for i in range(-1, cs.size()):
		var act: bool = int(Partida.d.look[clave]) == i; var b := Button.new(); b.custom_minimum_size = Vector2(76 if i < 0 else 48, 52); var c: Color = cs[i] if i >= 0 else Color(TINTA, 0.72)
		for q in [["normal", c], ["hover", c.lightened(0.18)], ["pressed", c.darkened(0.1)]]: b.add_theme_stylebox_override(q[0], hud._caja(q[1], 16, 4 if act else 0, ORO))
		b.add_theme_stylebox_override("focus", hud._caja(Color(CLARO, 0.0), 16, 2, CLARO)); if i < 0: b.text = "Suyo"; b.add_theme_font_override("font", hud.f_b); b.add_theme_font_size_override("font_size", 19); b.add_theme_color_override("font_color", CLARO)
		b.pressed.connect(func(): Partida.d.look[clave] = i; Sfx.ui("ui_ok", -6.0); _aplica(false); _llena(pest)); g.add_child(b)

# --- Relics ---------------------------------------------------------------------------------------
func _gemas(b: Control, i: int) -> void:
	## Three slots under the map: which relics are still out there. The fourth, a little door, is the secret room.
	var c := Control.new(); c.position = Vector2(222, 246); c.size = Vector2(170, 60); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(c)
	c.draw.connect(func():
		for k in 3: var si: bool = "%d_%d" % [i + 1, k + 1] in Partida.d.tesoros; var o := Vector2(16 + k * 38, 30); var q := PackedVector2Array([o + Vector2(0, -19), o + Vector2(14, -4), o + Vector2(0, 19), o + Vector2(-14, -4)]); c.draw_colored_polygon(q, ORO if si else Color(CLARO, 0.13)); if not si: c.draw_polyline(q + PackedVector2Array([q[0]]), Color(CLARO, 0.4), 2.0, true)
		var hs: bool = i in Partida.d.salas.map(func(x): return int(x)); var a := PackedVector2Array(); for z in 13: var t := PI * z / 12.0; a.append(Vector2(142 - 13 * cos(t), 26 - 13 * sin(t)))
		a.append(Vector2(155, 48)); a.append(Vector2(129, 48)); c.draw_colored_polygon(a, Color("ff8ad8") if hs else Color(CLARO, 0.13)); if not hs: c.draw_polyline(a + PackedVector2Array([a[0]]), Color(CLARO, 0.4), 2.0, true)
	)

func _reliquias() -> void:
	var p := _pag("reliquias"); var s := ColorRect.new(); s.color = Color(TINTA, 0.8); s.set_anchors_preset(Control.PRESET_FULL_RECT); s.offset_left = -60; p.add_child(s); var t := _l("Reliquias", 42, hud.f_t, CLARO, 12); p.add_child(t); hud._pon(t, 0, 0, 90, 26, 400, 60)
	var g := GridContainer.new(); g.columns = Partida.HISTORIA; g.name = "g"; g.add_theme_constant_override("h_separation", 12); g.add_theme_constant_override("v_separation", 10); p.add_child(g); hud._pon(g, 0.5, 0, -714, 142, 1428, 730); var b := _boton("Volver", 26); b.pressed.connect(func(): ir("inicio")); p.add_child(b); hud._pon(b, 1, 0, -310, 26, 220, 56); p.set_meta("volver", b)
	for i in Partida.HISTORIA: var l := _l(Partida.MUNDOS[i].nombre, 25, hud.f_t, ORO, 6); p.add_child(l); hud._pon(l, 0.5, 0, -714 + i * 240, 102, 228, 34); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func _llena_reliquias() -> void:
	var g: GridContainer = pags.reliquias.get_node("g"); pags.reliquias.get_meta("volver").grab_focus()
	for c in g.get_children(): g.remove_child(c); c.queue_free()
	for k in 5:
		for i in Partida.HISTORIA:
			var id := "%d_%d" % [i + 1, k + 1]; var sec := k == 4; var si: bool = i in Partida.d.salas.map(func(x): return int(x)) if sec else id in Partida.d.tesoros; var c := Panel.new(); c.custom_minimum_size = Vector2(228, 136); c.add_theme_stylebox_override("panel", hud._caja(Color(TINTA, 0.85), 18, 3 if si else 0, ORO if not sec else Color("ff8ad8"))); g.add_child(c)
			var ic := hud._icono(260); ic.v.reparent(c); ic.m.mesh = Fx.piezas["rel_" + id if not sec else "cab_" + String(Salas.SALAS[i].premio)]; ic.m.scale = Vector3.ONE * (1.45 if not sec else 1.05); ic.m.rotation = Vector3(0.22, -0.5, 0); ic.m.position.y = -0.05 if not sec else -0.75; if not si: var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = Color("3a3258"); ic.m.material_override = mt
			var t := TextureRect.new(); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.texture = ic.v.get_texture(); t.position = Vector2(69, -2); t.size = Vector2(90, 90); t.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(t)
			var n := _l((String(Salas.SALAS[i].nombre) if sec else Rutas.RELIQUIAS[id]) if si else "Sala secreta" if sec else "?", 14, hud.f_t, CLARO if si else Color(CLARO, 0.55)); n.position = Vector2(4, 82); n.size = Vector2(220, 20); n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; c.add_child(n); var d := _l("Encontrada" if si else "%s: una pared con grietas que brillan" % Partida.MUNDOS[i].islas[int(Salas.SALAS[i].zona)].nombre if sec else Rutas.pista(i, k + 1), 13, hud.f_b, Color(CLARO, 0.72)); d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; d.position = Vector2(8, 100); d.size = Vector2(212, 34); d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; c.add_child(d)

# --- Survival ---------------------------------------------------------------------------------------
func _super() -> void:
	var p := _pag("super"); var s := ColorRect.new(); s.color = Color(TINTA, 0.66); s.set_anchors_preset(Control.PRESET_FULL_RECT); s.offset_left = -60; p.add_child(s); var t := _l("Supervivencia", 56, hud.f_t, CLARO, 14); p.add_child(t); hud._pon(t, 0, 0, 90, 60, 900, 76); var u := _l("Elige dificultad. Cada una guarda su récord.", 24, hud.f_b, Color(CLARO, 0.85), 6); p.add_child(u); hud._pon(u, 0, 0, 94, 138, 900, 34)
	var h := HBoxContainer.new(); h.name = "h"; h.add_theme_constant_override("separation", 26); p.add_child(h); hud._pon(h, 0.5, 0.5, -710, -230, 1420, 460); var b := _boton("Volver", 26); b.pressed.connect(func(): ir("inicio")); p.add_child(b); hud._pon(b, 0, 1, 90, -92, 220, 60)

func _llena_super() -> void:
	var h: HBoxContainer = pags.super.get_node("h"); niveles = {}
	for c in h.get_children(): h.remove_child(c); c.queue_free()
	for k in Superviviente.NIVELES:
		var q: Dictionary = Superviviente.NIVELES[k]; var act: bool = Partida.d.super_nivel == k; var r := Partida.record_super(k); var b := Button.new(); b.custom_minimum_size = Vector2(456, 440); h.add_child(b); niveles[k] = b
		for z in [["normal", 0.85], ["hover", 0.95], ["pressed", 1.0]]: b.add_theme_stylebox_override(z[0], hud._caja(Color(TINTA, z[1]), 24, 4 if act else 0, q.color))
		b.add_theme_stylebox_override("focus", hud._caja(Color(CLARO, 0), 24, 3, CLARO))
		# One, two or three skulls, drawn: no need to read to know which is which.
		var n: int = niveles.size(); var g := Control.new(); g.position = Vector2(34, 34); g.size = Vector2(300, 84); g.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(g)
		g.draw.connect(func():
			for i in 3:
				var o := Vector2(34 + i * 82, 34); var co: Color = q.color if i < n else Color("3a3458"); g.draw_circle(o, 30, co); g.draw_rect(Rect2(o + Vector2(-17, 16), Vector2(34, 26)), co)
				for s in [-1, 1]: g.draw_circle(o + Vector2(12 * s, 2), 8.5, TINTA); g.draw_line(o + Vector2(6 * s, 28), o + Vector2(6 * s, 42), TINTA, 3.0)
		)
		var t := _l(q.nombre, 46, hud.f_t, q.color); t.position = Vector2(32, 132); b.add_child(t); var x := _l(q.texto, 23, hud.f_b, Color(CLARO, 0.88)); x.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; x.position = Vector2(34, 200); x.size = Vector2(392, 100); b.add_child(x)
		var pr := _l("Almas y experiencia x%s" % str(q.premio).replace(".", ",") if q.premio != 1.0 else "Almas y experiencia normales", 21, hud.f_b, Color("9fe8ff")); pr.position = Vector2(34, 318); b.add_child(pr); var re := _l("Récord: oleada %d   ·   %s" % [int(r.ola), Superviviente.reloj(float(r.t))] if not r.is_empty() else "Sin récord todavía", 23, hud.f_b, ORO if not r.is_empty() else Color(CLARO, 0.55)); re.position = Vector2(34, 366); b.add_child(re)
		b.pressed.connect(func(): Partida.d.super_nivel = k; Sfx.ui("ui_ok"); hud.juego.entra_super())
		if act: b.grab_focus()

# --- Saves ----------------------------------------------------------------------------------------
var nueva := {}               # new game being set up: {n, arma, heroe}
func _partidas() -> void:
	var p := _pag("partidas"); var s := ColorRect.new(); s.color = Color(TINTA, 0.72); s.set_anchors_preset(Control.PRESET_FULL_RECT); s.offset_left = -60; p.add_child(s); var t := _l("Partidas", 60, hud.f_t, CLARO, 14); p.add_child(t); hud._pon(t, 0, 0, 90, 44, 900, 76)
	var g := GridContainer.new(); g.columns = 3; g.name = "g"; g.add_theme_constant_override("h_separation", 22); g.add_theme_constant_override("v_separation", 20); p.add_child(g); hud._pon(g, 0.5, 0, -710, 150, 1420, 600)
	var b := _boton("Volver", 26); b.pressed.connect(func(): ir("inicio")); p.add_child(b); hud._pon(b, 0, 1, 90, -92, 220, 60); p.set_meta("volver", b)

func _llena_partidas() -> void:
	var g: GridContainer = pags.partidas.get_node("g"); pags.partidas.get_meta("volver").grab_focus()
	for c in g.get_children(): g.remove_child(c); c.queue_free()
	for i in range(1, Partida.HUECOS + 1):
		var f := Partida.ficha(i); var act := i == Partida.hueco and not f.is_empty(); var c := Panel.new(); c.custom_minimum_size = Vector2(458, 308); c.add_theme_stylebox_override("panel", hud._caja(Color(TINTA, 0.86 if not f.is_empty() else 0.5), 22, 3 if act else 0, ORO)); g.add_child(c)
		if nueva.get("n", 0) == i: _ficha_nueva(c, i)
		elif f.is_empty(): var b := _boton("Nueva partida", 27); b.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); b.pressed.connect(func(): nueva = {"n": i, "arma": "espada", "heroe": "Knight"}; Sfx.ui("ui_ok"); _llena_partidas()); c.add_child(b)
		else: _ficha_llena(c, i, f, act)

func _en(c: Control, x: Control, r: Rect2) -> Control:
	if x is Button or x is LineEdit:
		for q in ["normal", "hover", "focus", "pressed", "read_only"]: if x.has_theme_stylebox_override(q): var s: StyleBox = x.get_theme_stylebox(q); s.content_margin_top = 5.0; s.content_margin_bottom = 5.0
	c.add_child(x); x.position = r.position; x.size = r.size; return x

func _ficha_llena(c: Control, i: int, f: Dictionary, act: bool) -> void:
	var n := LineEdit.new(); n.text = f.nombre; n.max_length = 18; n.add_theme_font_override("font", hud.f_t); n.add_theme_font_size_override("font_size", 28); n.add_theme_color_override("font_color", ORO if act else CLARO); for q in ["normal", "focus", "read_only"]: n.add_theme_stylebox_override(q, hud._caja(Color(CLARO, 0.0 if q == "normal" else 0.14), 10)); n.tooltip_text = "Clic para cambiar el nombre"
	n.text_submitted.connect(func(t: String): Partida.renombrar(i, t); n.release_focus(); Sfx.ui("ui_ok")); n.focus_exited.connect(func(): Partida.renombrar(i, n.text)); _en(c, n, Rect2(10, 8, 438, 58))
	var w: int = clampi(int(f.get("mundo", 0)) if int(f.get("mundo", 0)) < Partida.HISTORIA else int(f.get("previo", 0)), 0, Partida.HISTORIA - 1); var mins := int(float(f.get("tiempo", 0.0)) / 60.0)
	_en(c, _l("%s  ·  %d jefes vencidos" % [Partida.MUNDOS[w].nombre, int(f.get("jefes", 0))], 20, hud.f_b, Color(CLARO, 0.85)), Rect2(26, 72, 420, 26)); _en(c, _l("%d bajas%s" % [int(f.get("bajas", 0)), "  ·  %d h %02d min" % [mins / 60, mins % 60] if mins > 0 else ""], 20, hud.f_b, Color(CLARO, 0.62)), Rect2(26, 100, 420, 26))
	# The weapons and their level: the build at a glance.
	for k in Partida.ORDEN.size():
		var a: String = Partida.ORDEN[k]; var lv := int(f.get(a, 0)); var ic := hud._icono(150); ic.v.reparent(c); var m: MeshInstance3D = ic.m; m.mesh = Fx.piezas["%s%d" % [a, clampi(lv, 1, 5)]]; hud.encuadra(m, a); var t := TextureRect.new(); t.texture = ic.v.get_texture(); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.modulate = Color.WHITE if lv > 0 else Color(0.05, 0.05, 0.1, 0.5); t.mouse_filter = Control.MOUSE_FILTER_IGNORE; _en(c, t, Rect2(16 + k * 108, 146, 64, 64)); _en(c, _l(str(lv) if lv > 0 else "-", 25, hud.f_t, ORO if f.get("arma", "") == a else CLARO), Rect2(80 + k * 108, 163, 44, 32))
	var j := _boton("Jugar", 24, true); j.pressed.connect(func(): Sfx.ui("ui_ok"); _entra(i)); _en(c, j, Rect2(20, 234, 260, 58)); var b := _boton("Borrar", 20); _en(c, b, Rect2(292, 234, 146, 58))
	b.pressed.connect(func():
		if b.text == "Borrar": b.text = "¿Seguro?"; b.add_theme_color_override("font_color", Color("ff8a8a")); Sfx.ui("ui_no"); return
		var era := i == Partida.hueco; Partida.borrar(i); Sfx.ui("ui_ok"); if era: hud.juego.reintentar(); return
		_llena_partidas())
	if act: j.grab_focus()

func _entra(i: int) -> void:
	if i == Partida.hueco: hud.juego.empezar(); return
	Partida.elegir(i); hud.fundido(true); await get_tree().create_timer(0.8).timeout; hud.juego.reintentar(true)

func _ficha_nueva(c: Control, i: int) -> void:
	var n := LineEdit.new(); n.placeholder_text = "Nombre de la partida"; n.text = nueva.get("nombre", ""); n.max_length = 18; n.add_theme_font_override("font", hud.f_t); n.add_theme_font_size_override("font_size", 23); for q in ["normal", "focus"]: n.add_theme_stylebox_override(q, hud._caja(Color(CLARO, 0.13), 10, 2 if q == "focus" else 0, ORO))
	n.text_changed.connect(func(t: String): nueva.nombre = t); _en(c, n, Rect2(18, 10, 422, 58))
	_en(c, _l("Arma con la que empiezas", 18, hud.f_b, Color(CLARO, 0.8)), Rect2(22, 76, 400, 24))
	for k in Partida.ORDEN.size(): var a: String = Partida.ORDEN[k]; _opcion(c, Partida.ARMAS[a].nombre, nueva.arma == a, Rect2(18 + k * 97, 104, 91 if k < 3 else 131, 50), func(): nueva.arma = a, 13)
	_en(c, _l("Héroe", 18, hud.f_b, Color(CLARO, 0.8)), Rect2(22, 162, 400, 24)); var hs := Partida.HEROES.keys(); for k in 4: _opcion(c, Partida.HEROES[hs[k]], nueva.heroe == hs[k], Rect2(18 + k * 106.5, 187, 100, 50), func(): nueva.heroe = hs[k], 14)
	var j := _boton("Empezar", 24, true); var cr := func(_t := ""): var q := nueva.duplicate(); nueva = {}; Sfx.ui("ui_ok"); Partida.crear_partida(i, String(q.get("nombre", "")), q.arma, q.heroe); hud.fundido(true); await get_tree().create_timer(0.8).timeout; hud.juego.reintentar(true)
	j.pressed.connect(cr); n.text_submitted.connect(cr); _en(c, j, Rect2(18, 244, 268, 54)); var b := _boton("Cancelar", 20); b.pressed.connect(func(): nueva = {}; _llena_partidas()); _en(c, b, Rect2(296, 244, 144, 54)); n.grab_focus.call_deferred()

func _opcion(c: Control, t: String, act: bool, r: Rect2, f: Callable, tam := 18) -> void:
	var b := _boton(t, tam); b.add_theme_stylebox_override("normal", hud._caja(Color(CLARO, 0.2 if act else 0.07), 12, 3 if act else 0, ORO)); b.pressed.connect(func(): f.call(); Sfx.ui("ui", -4.0); _llena_partidas()); _en(c, b, r)

# --- Maps -----------------------------------------------------------------------------------------
func _mapas() -> void:
	var p := _pag("mapas"); var s := ColorRect.new(); s.color = Color(TINTA, 0.62); s.set_anchors_preset(Control.PRESET_FULL_RECT); s.offset_left = -60; p.add_child(s); var t := _l("Elige mapa", 46, hud.f_t, CLARO, 14); p.add_child(t); hud._pon(t, 0, 0, 90, 28, 900, 60)
	var h := GridContainer.new(); h.columns = 3; h.add_theme_constant_override("h_separation", 20); h.add_theme_constant_override("v_separation", 20); h.name = "h"; p.add_child(h); hud._pon(h, 0.5, 0, -710, 110, 1420, 660); var b := _boton("Volver", 26); b.pressed.connect(func(): ir("inicio")); p.add_child(b); hud._pon(b, 0, 1, 90, -92, 220, 60)

func _llena_mapas() -> void:
	var h: GridContainer = pags.mapas.get_node("h")
	for c in h.get_children(): h.remove_child(c); c.queue_free()
	for i in Partida.HISTORIA:
		var w: Dictionary = Partida.MUNDOS[i]; var libre: bool = int(Partida.d.mundo_max) >= i; var act: bool = int(Partida.d.mundo) == i; var b := Button.new(); b.custom_minimum_size = Vector2(460, 320); h.add_child(b); b.clip_contents = true
		for q in [["normal", 0.85], ["hover", 0.95], ["pressed", 1.0]]: b.add_theme_stylebox_override(q[0], hud._caja(Color(TINTA, q[1]), 24, 4 if act else 0, ORO))
		b.add_theme_stylebox_override("focus", hud._caja(Color(CLARO, 0), 24, 3, CLARO))
		var im := TextureRect.new(); var ruta := "res://ui/mapa%d.jpg" % (i + 1); if ResourceLoader.exists(ruta): im.texture = load(ruta)
		im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; im.position = Vector2(12, 12); im.size = Vector2(196, 296); im.clip_contents = true; im.mouse_filter = Control.MOUSE_FILTER_IGNORE; im.modulate = Color.WHITE if libre else Color(0.16, 0.14, 0.26); b.add_child(im)
		var n := _l(w.nombre, 30, hud.f_t); n.position = Vector2(222, 16); b.add_child(n); var s := _l(w.sub if libre else "Vence a " + String(Partida.MUNDOS[i - 1].jefe), 21, hud.f_b, Color(CLARO, 0.85)); s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; s.position = Vector2(222, 58); s.size = Vector2(224, 90); b.add_child(s)
		if libre:
			var a: Array = [int(Partida.d.isla), int(Partida.d.ronda)] if act else Partida.d.avance[i]; var e := _l("Zona %d, ronda %d" % [int(a[0]) + 1, int(a[1]) + 1], 21, hud.f_b, ORO); e.position = Vector2(222, 176); b.add_child(e); var v := int(Partida.d.vueltas[i]); var z := _l("Jefe sin vencer" if v == 0 else "Jefe vencido %d %s" % [v, "vez" if v == 1 else "veces"], 21, hud.f_b, Color(CLARO, 0.85)); z.position = Vector2(222, 206); b.add_child(z); _gemas(b, i)
		b.mouse_entered.connect(func(): if libre: create_tween().tween_property(im, "modulate", Color(1.12, 1.12, 1.12), 0.12)); b.mouse_exited.connect(func(): if libre: create_tween().tween_property(im, "modulate", Color.WHITE, 0.15))
		b.pressed.connect(func():
			if not libre: Sfx.ui("ui_no"); return
			Sfx.ui("ui_ok"); if int(Partida.d.mundo) == i: hud.juego.empezar(); return
			Partida.ir_a(i); hud.fundido(true); await get_tree().create_timer(0.8).timeout; hud.juego.reintentar(true))
		if act: b.grab_focus()
