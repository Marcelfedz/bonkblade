class_name Arbol
extends Control
## Screen of the skill map: four paths growing out of the hero.
const TINTA := Color("151026")
const CLARO := Color("fdf8ee")
const ORO := Color("ffd25a")
const C := Vector2(556, 496)
var hud: Hud
var botones := {}
var sel := "g1"
var t := 0.0
var brillo := {}
var l_pun: Label
var l_nom: Label
var l_ram: Label
var l_txt: Label
var l_sig: Label
var l_fal: Label
var l_tit: Label
var b_sube: Button
var b_act: Button
var b_rei: Button

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); visible = false; mouse_filter = Control.MOUSE_FILTER_STOP
	_et("Habilidades", 46, hud.f_t, CLARO, Rect2(60, 26, 500, 60)); l_tit = _et("", 22, hud.f_b, Color(CLARO, 0.75), Rect2(420, 48, 460, 30))
	l_pun = _et("", 30, hud.f_t, ORO, Rect2(1120, 40, 420, 40)); l_ram = _et("", 20, hud.f_b, CLARO, Rect2(1150, 150, 380, 28)); l_nom = _et("", 34, hud.f_t, CLARO, Rect2(1150, 178, 390, 46)); l_txt = _et("", 22, hud.f_b, CLARO, Rect2(1150, 250, 380, 100), true); l_sig = _et("", 21, hud.f_b, Color("7dffa0"), Rect2(1150, 356, 380, 100), true); l_fal = _et("", 20, hud.f_b, Color("ffb39a"), Rect2(1150, 466, 380, 60), true)
	b_sube = _bo("Mejorar", 26, true, Rect2(1150, 536, 380, 66), func(): _sube()); b_act = _bo("Poner en la tecla R", 20, false, Rect2(1150, 622, 380, 54), func(): Partida.d.activa = sel; Partida.guardar(); Sfx.ui("ui_ok"); _refresca()); b_rei = _bo("Reiniciar puntos", 18, false, Rect2(1150, 724, 380, 50), func():
		if b_rei.text != "¿Seguro? Es gratis": b_rei.text = "¿Seguro? Es gratis"; return
		Habilidades.reiniciar(); Sfx.ui("mejora", -4.0, 0.8); _refresca())
	_bo("Volver", 24, false, Rect2(1150, 806, 380, 58), func(): hud.juego.cerrar_arbol()).name = "volver"
	for id in Habilidades.N:
		var b := Button.new(); b.focus_mode = Control.FOCUS_ALL; b.flat = true; for q in ["normal", "hover", "pressed", "focus"]: b.add_theme_stylebox_override(q, StyleBoxEmpty.new())
		b.size = Vector2(84, 84); b.position = sitio(id) - Vector2(42, 42); add_child(b); botones[id] = b; b.mouse_entered.connect(func(): b.grab_focus()); b.focus_entered.connect(func(): if sel != id: Sfx.ui("ui", -10.0); sel = id; _refresca()); b.pressed.connect(func(): sel = id; _sube())

static func sitio(id: String) -> Vector2: return C + Habilidades.SITIO[int(id[1]) - 1] * Habilidades.RAMAS[id[0]].s

func _et(tx: String, tam: int, f: Font, c: Color, r: Rect2, parte := false) -> Label:
	var l := Label.new(); l.text = tx; l.add_theme_font_override("font", f); l.add_theme_font_size_override("font_size", tam); l.add_theme_color_override("font_color", c); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(l); l.position = r.position; l.size = r.size; if parte: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l
func _bo(tx: String, tam: int, pr: bool, r: Rect2, f: Callable) -> Button: var b: Button = hud._boton(tx, tam, pr); b.pressed.connect(f); add_child(b); b.position = r.position; b.size = r.size; return b

func mostrar(si: bool) -> void:
	visible = si; if not si: return
	b_rei.text = "Reiniciar puntos"; modulate.a = 0.0; create_tween().tween_property(self, "modulate:a", 1.0, 0.2); botones[sel].grab_focus(); _refresca()

func _sube() -> void:
	if Habilidades.subir(sel): brillo[sel] = 1.0; Sfx.ui("mejora", -4.0, 1.0 + 0.06 * Habilidades.rango(sel)); Sfx.ui("bien", -6.0)
	else: Sfx.ui("ui_no", -4.0)
	_refresca()

func _refresca() -> void:
	var r: Dictionary = Habilidades.RAMAS[sel[0]]; var q: Array = Habilidades.N[sel]; var n := Habilidades.rango(sel); var p := Habilidades.puntos(); var fa := Habilidades.falta(sel)
	l_pun.text = "%d %s" % [p, "punto" if p == 1 else "puntos"] + "   ·   Nivel %d" % Habilidades.nivel(); l_tit.text = "Tu héroe: %s" % Habilidades.titulo(); l_ram.text = "%s  ·  %s" % [r.nombre, r.lema]; l_ram.add_theme_color_override("font_color", r.color); l_nom.text = q[0]
	l_txt.text = Habilidades.texto(sel, maxi(1, n)); l_sig.text = ("Siguiente nivel: " + Habilidades.texto(sel, n + 1)) if n > 0 and n < int(q[1]) else ""; l_fal.text = fa if fa != "Al máximo" else ""; b_sube.text = "Al máximo" if n >= int(q[1]) else "Aprender" if n == 0 else "Mejorar a nivel %d" % (n + 1); b_sube.modulate.a = 1.0 if fa == "" else 0.45
	b_act.visible = Habilidades.ACTIVAS.has(sel) and n > 0; b_act.text = "En la tecla R" if Partida.d.activa == sel else "Poner en la tecla R"; queue_redraw()

func _process(dt: float) -> void:
	if not visible: return
	t += dt; for k in brillo.keys(): brillo[k] = maxf(0.0, brillo[k] - dt * 1.6)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(TINTA, 0.93)); draw_style_box(hud._caja(Color(CLARO, 0.055), 26), Rect2(1112, 112, 456, 776)); var p := Habilidades.puntos()
	for r in Habilidades.RAMAS:
		var q: Dictionary = Habilidades.RAMAS[r]; var g := Habilidades.gastados(r); var a: Vector2 = C + Vector2(360, 362 if q.s.y < 0 else 356) * q.s; draw_circle(C + Vector2(250, 180) * q.s, 300.0, Color(q.color, 0.035 + 0.02 * minf(1.0, g / 15.0)))
		var tx: String = q.nombre; var w := hud.f_t.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x; draw_string(hud.f_t, a - Vector2(w / 2, 0), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 25, q.color); draw_string(hud.f_b, a + Vector2(w / 2 + 12, 0), str(g), HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color(CLARO, 0.6))
		_linea(C, sitio(r + "1"), q.color, Habilidades.rango(r + "1") > 0)
		for i in 8: for k in Habilidades.DE[i]: _linea(sitio(r + str(k + 1)), sitio(r + str(i + 1)), q.color, Habilidades.rango(r + str(k + 1)) > 0 and Habilidades.rango(r + str(i + 1)) > 0)
	draw_circle(C, 40, Color("2a2248")); draw_arc(C, 40, 0, TAU, 48, ORO, 4.0, true); draw_arc(C, 48, -PI / 2, -PI / 2 + TAU * Habilidades.avance(), 48, Color(ORO, 0.55), 5.0, true); var nt := str(Habilidades.nivel()); draw_string(hud.f_t, C + Vector2(-hud.f_t.get_string_size(nt, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x / 2, 12), nt, HORIZONTAL_ALIGNMENT_LEFT, -1, 32, CLARO)
	for id in Habilidades.N:
		var o := sitio(id); var col: Color = Habilidades.RAMAS[id[0]].color; var n := Habilidades.rango(id); var m := int(Habilidades.N[id][1]); var pu := Habilidades.falta(id) == ""; var R := 36.0 if not Habilidades.ACTIVAS.has(id) and id[1] != "8" else 41.0
		if id == sel: draw_circle(o, R + 9.0, Color(CLARO, 0.22))
		if pu and p > 0: draw_arc(o, R + 5.0 + 2.0 * sin(t * 4.0), 0, TAU, 40, Color(col, 0.55), 2.5, true)
		var fo := Color("241c40").lerp(col, 0.62 if n >= m else 0.38 if n > 0 else 0.05)
		if Habilidades.ACTIVAS.has(id): draw_colored_polygon(_hexa(o, R), fo); draw_polyline(_hexa(o, R, true), col if n > 0 else Color(col, 0.35), 3.5, true)
		else: draw_circle(o, R, fo); draw_arc(o, R, 0, TAU, 40, col if n > 0 else Color(col, 0.3), 3.5, true)
		glifo(self, Habilidades.N[id][2], o, 19.0, CLARO if n > 0 else Color(CLARO, 0.75 if pu else 0.32)); if brillo.get(id, 0.0) > 0.0: draw_circle(o, R + 40.0 * (1.0 - brillo[id]), Color(col, brillo[id] * 0.5))
		for k in m: draw_circle(o + Vector2((k - (m - 1) / 2.0) * 11.0, R + 11.0), 4.0, col if k < n else Color(CLARO, 0.2))
		if Partida.d.activa == id: draw_circle(o + Vector2(R * 0.75, -R * 0.75), 13, ORO); draw_string(hud.f_t, o + Vector2(R * 0.75 - 7, -R * 0.75 + 7), "R", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, TINTA)

func _linea(a: Vector2, b: Vector2, c: Color, si: bool) -> void: draw_line(a, b, Color(c, 0.85 if si else 0.2), 5.0 if si else 3.0, true)
static func _hexa(o: Vector2, r: float, cierra := false) -> PackedVector2Array:
	var v: PackedVector2Array = []; for i in 7 if cierra else 6: v.append(o + Vector2.from_angle(i * TAU / 6.0 + PI / 6.0) * r)
	return v

static func _pol(ci: CanvasItem, o: Vector2, s: float, c: Color, p: Array) -> void:
	var v: PackedVector2Array = []; for i in range(0, p.size(), 2): v.append(o + Vector2(p[i], p[i + 1]) * s)
	ci.draw_colored_polygon(v, c)

static func glifo(ci: CanvasItem, n: String, o: Vector2, s: float, c: Color) -> void:
	## Small flat icons, drawn in a box from -1 to 1.
	var w := s * 0.2
	match n:
		"espada": _pol(ci, o, s, c, [0.95, -0.95, 0.95, -0.6, -0.25, 0.6, -0.6, 0.25, 0.6, -0.95]); ci.draw_line(o + Vector2(-0.75, -0.05) * s, o + Vector2(0.05, 0.75) * s, c, w); ci.draw_line(o + Vector2(-0.45, 0.45) * s, o + Vector2(-0.95, 0.95) * s, c, w)
		"rayo": _pol(ci, o, s, c, [0.25, -1, -0.6, 0.15, -0.05, 0.15, -0.25, 1, 0.6, -0.2, 0.05, -0.2])
		"ojo": ci.draw_arc(o, s * 0.62, 0, TAU, 28, c, w, true); ci.draw_circle(o, s * 0.2, c); for i in 4: var d := Vector2.from_angle(i * PI / 2); ci.draw_line(o + d * s * 0.5, o + d * s, c, w)
		"diana": for q in [0.9, 0.52]: ci.draw_arc(o, s * q, 0, TAU, 32, c, w * 0.9, true)
		"gota": ci.draw_circle(o + Vector2(0, 0.3) * s, s * 0.58, c); _pol(ci, o, s, c, [0, -1, 0.52, 0.08, -0.52, 0.08])
		"calavera": ci.draw_circle(o + Vector2(0, -0.2) * s, s * 0.72, c); _pol(ci, o, s, c, [-0.38, 0.3, 0.38, 0.3, 0.34, 0.92, -0.34, 0.92]); for x in [-0.27, 0.27]: ci.draw_circle(o + Vector2(x, -0.12) * s, s * 0.19, TINTA)
		"puno": _pol(ci, o, s, c, [-0.8, -0.3, 0.2, -0.7, 0.8, -0.3, 0.8, 0.5, 0.3, 0.8, -0.8, 0.6]); for i in 3: ci.draw_line(o + Vector2(-0.4 + 0.36 * i, -0.4) * s, o + Vector2(-0.4 + 0.36 * i, 0.05) * s, TINTA, w * 0.45)
		"grito": _pol(ci, o, s, c, [-0.95, -0.25, -0.45, -0.25, 0.15, -0.75, 0.15, 0.75, -0.45, 0.25, -0.95, 0.25]); for q in [0.35, 0.7]: ci.draw_arc(o + Vector2(0.15, 0) * s, s * q, -0.8, 0.8, 12, c, w * 0.8, true)
		"corona": _pol(ci, o, s, c, [-0.9, -0.5, -0.42, 0.0, 0, -0.85, 0.42, 0.0, 0.9, -0.5, 0.7, 0.7, -0.7, 0.7])
		"corazon": for x in [-0.4, 0.4]: ci.draw_circle(o + Vector2(x, -0.25) * s, s * 0.47, c)
		"armadura": _pol(ci, o, s, c, [-0.85, -0.75, -0.35, -0.9, 0, -0.6, 0.35, -0.9, 0.85, -0.75, 0.7, 0.0, 0.5, 0.9, -0.5, 0.9, -0.7, 0.0]); ci.draw_line(o + Vector2(0, -0.45) * s, o + Vector2(0, 0.8) * s, TINTA, w * 0.4)
		"escudo": _pol(ci, o, s, c, [-0.75, -0.8, 0, -0.95, 0.75, -0.8, 0.7, 0.15, 0, 1, -0.7, 0.15]); ci.draw_line(o + Vector2(0, -0.6) * s, o + Vector2(0, 0.55) * s, TINTA, w * 0.55); ci.draw_line(o + Vector2(-0.45, -0.25) * s, o + Vector2(0.45, -0.25) * s, TINTA, w * 0.55)
		"pinchos": ci.draw_circle(o, s * 0.42, c); for i in 8: var d := Vector2.from_angle(i * PI / 4); var l := d.orthogonal() * 0.17; _pol(ci, o, s, c, [d.x + 0.0, d.y, d.x * 0.35 + l.x, d.y * 0.35 + l.y, d.x * 0.35 - l.x, d.y * 0.35 - l.y])
		"martillo": _pol(ci, o, s, c, [-0.2, -0.95, 0.95, 0.2, 0.5, 0.65, -0.65, -0.5]); ci.draw_line(o + Vector2(0.1, -0.1) * s, o + Vector2(-0.9, 0.9) * s, c, w * 1.2)
		"fenix": _pol(ci, o, s, c, [0, -0.9, 0.3, -0.2, 1, -0.6, 0.65, 0.35, 0.2, 0.35, 0, 1, -0.2, 0.35, -0.65, 0.35, -1, -0.6, -0.3, -0.2])
		"burbuja": ci.draw_arc(o, s * 0.88, 0, TAU, 32, c, w * 0.8, true); ci.draw_arc(o, s * 0.55, 3.5, 4.7, 10, c, w * 0.8, true); ci.draw_circle(o + Vector2(0, 0.15) * s, s * 0.26, c)
		"montana": _pol(ci, o, s, c, [-1, 0.75, -0.35, -0.35, -0.05, 0.1, 0.3, -0.8, 1, 0.75])
		"flecha": ci.draw_line(o + Vector2(-0.95, 0.95) * s, o + Vector2(0.5, -0.5) * s, c, w); _pol(ci, o, s, c, [0.95, -0.95, 0.75, -0.1, 0.1, -0.75])
		"doble": for x in [-0.42, 0.42]: ci.draw_line(o + Vector2(x, 0.95) * s, o + Vector2(x, -0.4) * s, c, w * 0.85); _pol(ci, o + Vector2(x, 0) * s, s, c, [0, -0.95, 0.32, -0.3, -0.32, -0.3])
		"bota": _pol(ci, o, s, c, [-0.55, -0.9, 0.1, -0.9, 0.15, 0.1, 0.9, 0.35, 0.9, 0.8, -0.6, 0.8]); for i in 2: ci.draw_line(o + Vector2(-1.0, -0.35 + 0.45 * i) * s, o + Vector2(-0.7, -0.35 + 0.45 * i) * s, c, w * 0.6)
		"lluvia": for x in [-0.65, 0.0, 0.65]: ci.draw_line(o + Vector2(x, -0.95 + absf(x) * 0.4) * s, o + Vector2(x, 0.3 + absf(x) * 0.4) * s, c, w * 0.7); _pol(ci, o + Vector2(x, absf(x) * 0.4) * s, s, c, [0, 0.75, 0.27, 0.15, -0.27, 0.15])
		"bomba": ci.draw_circle(o + Vector2(-0.12, 0.22) * s, s * 0.66, c); ci.draw_line(o + Vector2(0.3, -0.25) * s, o + Vector2(0.62, -0.62) * s, c, w); ci.draw_circle(o + Vector2(0.72, -0.72) * s, s * 0.2, ORO)
		"orbe": ci.draw_circle(o, s * 0.5, c); ci.draw_arc(o, s * 0.88, 0.4, 2.4, 16, c, w * 0.7, true); ci.draw_arc(o, s * 0.88, 3.54, 5.54, 16, c, w * 0.7, true)
		"llama": _pol(ci, o, s, c, [0.05, -1, 0.5, -0.3, 0.72, 0.3, 0.45, 0.85, -0.45, 0.85, -0.72, 0.3, -0.42, -0.2, -0.15, 0.05]); _pol(ci, o, s, TINTA, [0.05, 0.1, 0.28, 0.5, 0.0, 0.8, -0.25, 0.5])
		"copo": for i in 6: var d := Vector2.from_angle(i * PI / 3 + PI / 6); ci.draw_line(o, o + d * s * 0.95, c, w * 0.75); for z in [-0.6, 0.6]: ci.draw_line(o + d * s * 0.55, o + d * s * 0.55 + d.rotated(z) * s * 0.33, c, w * 0.6)
		"estrella", "nova":
			var v: PackedVector2Array = []; var k := 5 if n == "estrella" else 9
			for i in k * 2: v.append(o + Vector2.from_angle(i * PI / k - PI / 2) * s * (1.0 if i % 2 == 0 else 0.48))
			ci.draw_colored_polygon(v, c); if n == "nova": ci.draw_circle(o, s * 0.27, TINTA)
		"iman": ci.draw_arc(o + Vector2(0, -0.1) * s, s * 0.62, PI, TAU, 20, c, w * 1.9, true); for x in [-0.62, 0.62]: ci.draw_line(o + Vector2(x, -0.12) * s, o + Vector2(x, 0.45) * s, c, w * 1.9); ci.draw_line(o + Vector2(x, 0.6) * s, o + Vector2(x, 0.9) * s, ORO, w * 1.9)
		"eco": for q in [0.3, 0.62, 0.94]: ci.draw_arc(o + Vector2(-0.35 + q * 0.35, 0) * s, s * q, -1.15, 1.15, 16, c, w * 0.75, true)
	if n == "corazon": _pol(ci, o, s, c, [-0.82, -0.05, 0.82, -0.05, 0, 0.95])
	if n == "diana": ci.draw_circle(o, s * 0.18, c)
