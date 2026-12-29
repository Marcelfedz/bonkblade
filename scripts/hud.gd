class_name Hud
extends CanvasLayer
## Everything on screen: bars, titles, forge, pause, title and end screens.
const TINTA := Color("151026")
const CLARO := Color("fdf8ee")
const ORO := Color("ffd25a")
const VERDE := Color("7dffa0")
var juego
var f_t: FontFile
var f_b: FontFile
var raiz: Control
var barras: Control
var l_almas: Label
var l_mon: Label
var l_poder: Label
var falta := 0.0
var p_lec: Panel
var lec := {"t": "", "k": [], "n": 0, "m": 0, "ok": false}
var l_lec: Label
var l_ronda: Label
var l_ronda2: Label
var l_grande: Label
var l_sub: Label
var l_pista: Label
var l_racha: Label
var l_racha2: Label
var l_jefe: Label
var b_arr: ColorRect
var b_aba: ColorRect
var vin: ColorRect
var p_forja: Control
var menu: Menu
var arbol: Arbol
var t_nivel := 0.0           # seconds left of the "new points" reminder
var bono_ic := {}
var p_pausa: Control
var p_fin: Control
var iconos := {}
var ranuras := {}
var v_vis := 1.0
var v_lag := 1.0
var e_vis := 0.0
var j_v := -1.0
var j_lag := 1.0
var dano_t := 0.0
var filas := {}
var det_n: Label
var det_t: Label
var det_p: Label
var sel := "espada"
var forjando := false
var tw_r: Tween
var _aviso_f := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; f_t = load("res://ui/title.woff2"); f_b = load("res://ui/body.woff2"); layer = 5
	var th := Theme.new(); th.default_font = f_b; th.default_font_size = 22
	raiz = Control.new(); raiz.theme = th; raiz.set_anchors_preset(Control.PRESET_FULL_RECT); raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(raiz)
	vin = ColorRect.new(); vin.set_anchors_preset(Control.PRESET_FULL_RECT); vin.mouse_filter = Control.MOUSE_FILTER_IGNORE; var sm := ShaderMaterial.new(); sm.shader = Shader.new(); sm.shader.code = "shader_type canvas_item; uniform float rojo = 0.0; uniform float base = 0.28; void fragment(){ float d = smoothstep(0.42, 0.95, length((UV - 0.5) * vec2(1.15, 1.05))); COLOR = vec4(mix(vec3(0.05,0.03,0.12), vec3(0.85,0.08,0.08), rojo), d * mix(base, 0.85, rojo)); }"; vin.material = sm; raiz.add_child(vin)
	barras = Control.new(); barras.set_anchors_preset(Control.PRESET_FULL_RECT); barras.mouse_filter = Control.MOUSE_FILTER_IGNORE; barras.draw.connect(_dibuja); raiz.add_child(barras)
	l_almas = _l(34, f_t, CLARO); _pon(l_almas, 1, 0, -260, 30, 200, 44); l_almas.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l_mon = _l(26, f_t, ORO); _pon(l_mon, 1, 0, -260, 78, 200, 36); l_mon.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; l_poder = _l(21, f_t, ORO, 8); _pon(l_poder, 0, 1, 42, -132, 620, 30)
	l_ronda = _l(28, f_t, CLARO); _pon(l_ronda, 0, 0, 44, 30, 500, 36); l_ronda2 = _l(21, f_b, CLARO); _pon(l_ronda2, 0, 0, 44, 66, 500, 30)
	l_grande = _l(84, f_t, CLARO, 20); _pon(l_grande, 0.5, 0.27, -700, 0, 1400, 100); l_grande.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l_sub = _l(28, f_b, CLARO, 9); _pon(l_sub, 0.5, 0.27, -700, 104, 1400, 40); l_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l_grande.modulate.a = 0; l_sub.modulate.a = 0; l_grande.pivot_offset = Vector2(700, 50)
	l_pista = _l(23, f_b, CLARO, 8); _pon(l_pista, 0.5, 1, -500, -178, 1000, 32); l_pista.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l_racha = _l(72, f_t, ORO, 16); _pon(l_racha, 1, 0.4, -270, 0, 220, 84); l_racha.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; l_racha.pivot_offset = Vector2(180, 42); l_racha2 = _l(20, f_t, CLARO, 8); _pon(l_racha2, 1, 0.4, -270, 78, 220, 26); l_racha2.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; l_racha2.text = "golpes"; l_racha.modulate.a = 0; l_racha2.modulate.a = 0
	l_jefe = _l(26, f_t, CLARO, 8); _pon(l_jefe, 0.5, 0, -400, 26, 800, 34); l_jefe.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l_jefe.visible = false
	for k in Partida.ORDEN: ranuras[k] = _ranura(k)
	for q in [true, false]:
		var r := ColorRect.new(); r.color = Color.BLACK; r.mouse_filter = Control.MOUSE_FILTER_IGNORE; raiz.add_child(r); r.set_anchors_preset(Control.PRESET_TOP_WIDE if q else Control.PRESET_BOTTOM_WIDE); r.offset_left = 0; r.offset_right = 0; r.offset_bottom = 0; r.offset_top = 0
		if q: b_arr = r
		else: b_aba = r
	raiz.move_child(barras, -1); raiz.move_child(l_jefe, -1)
	_hacer_forja(); _hacer_titulo(); _hacer_pausa(); _hacer_bonos(); _hacer_leccion(); arbol = Arbol.new(); arbol.hud = self; raiz.add_child(arbol); raiz.move_child(p_lec, -1); armas(); almas(); monedas(); fundido(false)

func _l(t: int, f: Font, c: Color, borde := 7) -> Label:
	var l := Label.new(); l.add_theme_font_override("font", f); l.add_theme_font_size_override("font_size", t); l.add_theme_color_override("font_color", c); l.add_theme_color_override("font_outline_color", Color(TINTA, 0.85)); l.add_theme_constant_override("outline_size", borde); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; raiz.add_child(l); return l
func _pon(c: Control, ax: float, ay: float, x: float, y: float, w: float, h: float) -> void: c.anchor_left = ax; c.anchor_right = ax; c.anchor_top = ay; c.anchor_bottom = ay; c.offset_left = x; c.offset_top = y; c.offset_right = x + w; c.offset_bottom = y + h
func _caja(c: Color, r := 14, borde := 0, cb := Color.WHITE) -> StyleBoxFlat: var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(r); s.set_border_width_all(borde); s.border_color = cb; s.set_content_margin_all(16); s.anti_aliasing = true; return s

func _icono(tam: int) -> Dictionary:
	var v := SubViewport.new(); v.size = Vector2i(tam, tam); v.transparent_bg = true; v.own_world_3d = true; v.render_target_update_mode = SubViewport.UPDATE_ONCE; v.msaa_3d = Viewport.MSAA_4X; raiz.add_child(v)
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 2.1; c.position = Vector3(0, 0, 5); v.add_child(c); var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-40, 30, 0); l.light_energy = 1.4; v.add_child(l)
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("b9c4ff"); e.ambient_light_energy = 0.7; c.environment = e
	var m := MeshInstance3D.new(); v.add_child(m); return {"v": v, "m": m}

func _ranura(k: String) -> Control:
	var i := Partida.ORDEN.find(k); var c := Control.new(); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; raiz.add_child(c); _pon(c, 0.5, 1, -209 + i * 106, -128, 98, 98); var ic := _icono(196); iconos[k] = ic
	var p := Panel.new(); p.set_anchors_preset(Control.PRESET_FULL_RECT); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.name = "p"; c.add_child(p); var t := TextureRect.new(); t.texture = ic.v.get_texture(); t.set_anchors_preset(Control.PRESET_FULL_RECT); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.name = "t"; t.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(t)
	var n := _l(18, f_t, CLARO, 6); n.reparent(c); n.position = Vector2(9, 4); n.text = str(i + 1); c.pivot_offset = Vector2(49, 98); return c

func armas() -> void:
	for k in Partida.ORDEN:
		var n := Partida.nivel(k); var c: Control = ranuras[k]; var act: bool = Partida.d.arma == k; var col := Partida.color(k)
		c.get_node("p").add_theme_stylebox_override("panel", _caja(Color(TINTA, 0.72 if act else 0.42), 18, 3 if act else 0, col)); var m: MeshInstance3D = iconos[k].m; m.mesh = Fx.piezas["%s%d" % [k, Partida.tier(k)]]; encuadra(m, k); iconos[k].v.render_target_update_mode = SubViewport.UPDATE_ONCE
		c.get_node("t").modulate = Color.WHITE if n > 0 else Color(0.03, 0.03, 0.08, 0.55); create_tween().tween_property(c, "scale", Vector2.ONE * (1.12 if act else 0.92), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func encuadra(m: MeshInstance3D, k: String) -> void:
	## Turns and scales a weapon to fill its icon.
	m.rotation = Vector3(0, 0.5, -0.75) if not k in ["ballesta", "lanzallamas"] else Vector3(0.9, 0.7, 0.0); var ab: AABB = m.mesh.get_aabb(); m.scale = Vector3.ONE * (1.9 / maxf(ab.size.y, ab.size.z)); m.position = -(m.basis * ab.get_center())

func _hacer_leccion() -> void:
	p_lec = Panel.new(); p_lec.mouse_filter = Control.MOUSE_FILTER_IGNORE; p_lec.add_theme_stylebox_override("panel", _caja(Color(TINTA, 0.86), 24)); raiz.add_child(p_lec); _pon(p_lec, 0.5, 0, -430, 108, 860, 176); p_lec.pivot_offset = Vector2(430, 88); p_lec.visible = false; l_lec = _l(29, f_t, CLARO, 0); l_lec.reparent(p_lec); l_lec.position = Vector2(30, 14); l_lec.size = Vector2(800, 76); l_lec.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l_lec.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l_lec.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	p_lec.draw.connect(func():
		# Keys on the left of the centre, progress dots on the right.
		var ws: Array = lec.k.map(func(k: String) -> float: return maxf(50.0, f_t.get_string_size(k, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x + 30.0)); var tot := 0.0
		for w in ws: tot += w + 10.0
		var np: int = lec.m if lec.m > 1 else 0; var x: float = (860.0 - tot - np * 30.0 - (24.0 if np > 0 else 0.0)) / 2.0; var pul := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.006)
		for i in ws.size(): p_lec.draw_style_box(_caja(Color("b9b0c8"), 12), Rect2(x, 108, ws[i], 48)); p_lec.draw_style_box(_caja(CLARO if not lec.ok else Color("9dffb0"), 12), Rect2(x, 103 + 3.0 * pul * float(not lec.ok), ws[i], 46)); p_lec.draw_string(f_t, Vector2(x, 134 + 3.0 * pul * float(not lec.ok)), lec.k[i], HORIZONTAL_ALIGNMENT_CENTER, ws[i], 23, TINTA); x += ws[i] + 10.0
		x += 26.0
		for i in np: p_lec.draw_circle(Vector2(x + i * 30.0, 128), 10, VERDE if i < lec.n or lec.ok else Color(CLARO, 0.22)))

func leccion(t: String, teclas: Array, n: int, m: int) -> void:
	var nueva: bool = t != lec.t; lec = {"t": t, "k": teclas, "n": n, "m": m, "ok": false}; p_lec.visible = t != ""; l_lec.text = t
	if nueva and t != "": p_lec.scale = Vector2.ONE * 0.8; p_lec.modulate.a = 0.0; var w := create_tween().set_parallel(); w.tween_property(p_lec, "scale", Vector2.ONE * p_lec.get_meta("k", 1.0), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); w.tween_property(p_lec, "modulate:a", 1.0, 0.15); Sfx.ui("ui_ok", -8.0)
func _sitio_leccion() -> void:
	## Out of the way: over the shop screens the lesson shrinks into a gap at the top.
	var m: String = juego.modo; var k := 0.6 if m in ["arbol", "vestidor"] else 0.8 if m == "forja" else 1.0; var c := Vector2(826, 58) if m == "arbol" else Vector2(986, 58) if m == "vestidor" else Vector2(470, 110) if m == "forja" else Vector2(800, 196)
	p_lec.position = p_lec.position.lerp(c / Vector2(1600, 900) * raiz.size - p_lec.pivot_offset, 0.25); if absf(p_lec.get_meta("k", 1.0) - k) > 0.001: p_lec.set_meta("k", k); create_tween().tween_property(p_lec, "scale", Vector2.ONE * k, 0.2)

func leccion_ok() -> void: lec.ok = true; var k: float = p_lec.get_meta("k", 1.0); p_lec.scale = Vector2.ONE * 1.06 * k; create_tween().tween_property(p_lec, "scale", Vector2.ONE * k, 0.2)

func destello(a := 0.8, dura := 0.4) -> void:
	var c := ColorRect.new(); c.color = Color(1, 1, 1, a); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; raiz.add_child(c); var t := create_tween().set_ignore_time_scale(true); t.tween_property(c, "color:a", 0.0, dura); t.tween_callback(c.queue_free)

func _hacer_bonos() -> void:
	## Active pickups: icon with a ring that empties.
	for k in Partida.BONOS:
		var c := Control.new(); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; raiz.add_child(c); _pon(c, 0.5, 0, 0, 108, 78, 78); var ic := _icono(156); ic.m.mesh = Fx.piezas["bono_" + k]; ic.m.scale = Vector3.ONE * 1.35; ic.m.rotation = Vector3(0.1, -0.35, 0); c.visible = false; bono_ic[k] = c
		c.draw.connect(func():
			var b: Dictionary = Partida.BONOS[k]; var f := clampf(float(juego.bonos.get(k, 0.0)) / float(b.dura), 0, 1); c.draw_circle(Vector2(39, 39), 38, Color(TINTA, 0.75)); c.draw_texture_rect(ic.v.get_texture(), Rect2(7, 7, 64, 64), false); c.draw_arc(Vector2(39, 39), 35, -PI / 2, -PI / 2 + TAU * f, 48, b.color, 6.0, true))

func almas(salto := false) -> void:
	l_almas.text = str(int(Partida.d.almas)); if salto: l_almas.pivot_offset = Vector2(200, 22); l_almas.scale = Vector2.ONE * 1.22; create_tween().tween_property(l_almas, "scale", Vector2.ONE, 0.15)
	if p_forja and p_forja.visible: _refresca()

func monedas(salto := false) -> void:
	l_mon.text = str(int(Partida.d.monedas))
	if salto: l_mon.pivot_offset = Vector2(200, 18); l_mon.scale = Vector2.ONE * 1.25; create_tween().tween_property(l_mon, "scale", Vector2.ONE, 0.15)
func falta_energia() -> void: falta = 1.0

func estado_ronda() -> void:
	if juego.sup: var rec := int(Partida.record_super(Partida.d.super_nivel).get("ola", 0)); l_ronda.text = "Oleada %d%s" % [juego.sup.ola, "  ·  " + juego.sup.tema[1] if not juego.sup.tema.is_empty() else ""]; l_ronda2.text = "%s   ·   %s   ·   %d bajas%s" % [juego.sup.nivel.nombre, Superviviente.reloj(juego.sup.t), juego.sup.bajas, "   ·   récord %d" % rec if rec > 0 else ""] + ("   ·   vida extra" if juego.jugador.vida_extra else ""); return
	var rs: Array = Partida.islas()[juego.isla].rondas; var n: int = juego.enemigos.size() + juego.cola.size(); var zona: String = Partida.islas()[juego.isla].nombre; var rel := "Reliquias %d de 3" % Partida.tesoros(int(Partida.d.mundo))
	if juego.modo == "tutorial": l_ronda.text = "Tutorial"; l_ronda2.text = zona
	elif juego.modo == "ronda": l_ronda.text = "Ronda %d de %d" % [mini(juego.ronda + 1, rs.size()), rs.size()]; l_ronda2.text = "Aguanta %d s" % ceili(juego.aguanta) if juego.aguanta > 0.0 else "Quedan %d" % n if juego.golem == null and juego.minis.is_empty() else ""
	elif juego.interludio != "" or juego.mundo.portal: l_ronda.text = "Explora"; l_ronda2.text = zona + "   ·   " + rel
	else: l_ronda.text = "Ronda %d de %d" % [mini(juego.ronda + 1, rs.size()), rs.size()]; l_ronda2.text = zona + "   ·   " + rel

func _dibuja() -> void:
	var a := barras.size; var g := barras
	if not juego.modo in ["titulo", "vestidor", "arbol"] and b_arr.offset_bottom < 5.0:
		var y := a.y - 92; var mx := Partida.vida_max(); var w := minf(250.0 + mx * 0.75, a.x / 2.0 - 285.0); g.draw_style_box(_caja(Color(TINTA, 0.78), 13), Rect2(40, y, w, 30)); var rw := (w - 8)
		if v_lag > 0.01: g.draw_style_box(_caja(Color(1, 1, 1, 0.85), 9), Rect2(44, y + 4, maxf(18, rw * v_lag), 22))
		if v_vis > 0.0: var cv := Color("ff4f5e") if v_vis > 0.3 else Color("ff4f5e").lerp(Color("ffb3a0"), 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.012)); g.draw_style_box(_caja(cv, 9), Rect2(44, y + 4, maxf(18, rw * v_vis), 22)); g.draw_style_box(_caja(Color(1, 1, 1, 0.22), 5), Rect2(50, y + 7, maxf(6, rw * v_vis - 12), 6))
		g.draw_string_outline(f_t, Vector2(56, y + 22), "%d / %d" % [ceili(juego.jugador.vida), int(mx)], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, 6, Color(TINTA, 0.8)); g.draw_string(f_t, Vector2(56, y + 22), "%d / %d" % [ceili(juego.jugador.vida), int(mx)], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, CLARO)
		# Heat of the flamethrower, over the weapon slots.
		var ca: float = juego.jugador.calor
		if ca > 0.01 and juego.jugador.arma == "lanzallamas":
			var ah: bool = juego.jugador.ahogado; var o := Vector2(a.x / 2.0 - 110, a.y - 24); g.draw_style_box(_caja(Color(TINTA, 0.78), 9), Rect2(o, Vector2(220, 18))); g.draw_style_box(_caja(Color("ff4438") if ah and fmod(Time.get_ticks_msec() * 0.001, 0.24) < 0.14 else Color("ffd23a").lerp(Color("ff4a2a"), ca), 6), Rect2(o + Vector2(3, 3), Vector2(maxf(12, 214 * ca), 12)))
		# Power bar: every full segment is one charged blow.
		var n := int(Partida.energia_max() / 50.0); var e := e_vis * Partida.energia_max(); var sw := 96.0; var puls := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.008); var jj: Jugador = juego.jugador
		for i in n:
			var x := 40.0 + i * (sw + 6); var lleno := clampf((e - i * 50.0) / 50.0, 0, 1); g.draw_style_box(_caja(Color("8a2030") if falta > 0.0 and fmod(falta, 0.24) > 0.12 else Color(TINTA, 0.78), 9), Rect2(x, y + 36, sw, 22))
			if lleno > 0.03: g.draw_style_box(_caja(ORO.lerp(Color("fff3c0"), puls * 0.6) if lleno >= 0.995 else Color("8f7bd6"), 6), Rect2(x + 3, y + 39, maxf(12, (sw - 6) * lleno), 16))
		if jj.cargado: l_poder.text = "¡Golpe cargado! Ataca"; l_poder.modulate = Color(1, 1, 1, 0.7 + 0.3 * puls)
		elif jj.energia >= 50.0: l_poder.text = "F   Cargar golpe especial"; l_poder.modulate = Color(1, 1, 1, 0.65 + 0.35 * puls)
		elif falta > 0.0: l_poder.text = "Sin energía: golpea para llenarla"; l_poder.modulate = Color("ff9a8a")
		else: l_poder.text = "Poder"; l_poder.modulate = Color(1, 1, 1, 0.55)
		# Level, experience and the R skill.
		var ny := y - 74.0; var nv := "Nivel %d" % Habilidades.nivel(); var pt := Habilidades.puntos(); g.draw_string_outline(f_t, Vector2(42, ny), nv, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 7, Color(TINTA, 0.8)); g.draw_string(f_t, Vector2(42, ny), nv, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, CLARO); g.draw_style_box(_caja(Color(TINTA, 0.7), 5), Rect2(40, ny + 8, 190, 10)); if Habilidades.avance() > 0.03: g.draw_style_box(_caja(Color("ffd25a"), 4), Rect2(42, ny + 10, 186.0 * Habilidades.avance(), 6))
		if pt > 0 and (t_nivel > 0.0 or juego.modo == "libre"): var av := "%d %s   H" % [pt, "punto" if pt == 1 else "puntos"]; var wx := 56.0 + f_t.get_string_size(nv, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x; g.draw_string_outline(f_t, Vector2(wx, ny), av, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, 7, Color(TINTA, 0.8)); g.draw_string(f_t, Vector2(wx, ny), av, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(ORO, 0.7 + 0.3 * puls))
		var ac: String = Partida.d.activa
		if ac != "" and juego.modo != "forja":
			var o2 := Vector2(a.x / 2 + 226, a.y - 78); var rc: Color = Habilidades.RAMAS[ac[0]].color; var q := clampf(jj.t_hab / jj.espera_hab(), 0, 1); g.draw_circle(o2, 45, Color(TINTA, 0.78)); Arbol.glifo(g, Habilidades.N[ac][2], o2, 21.0, Color(CLARO, 0.35 if q > 0.0 else 1.0)); g.draw_arc(o2, 42, -PI / 2, -PI / 2 + TAU * (1.0 - q), 48, rc, 5.0, true); g.draw_string_outline(f_t, o2 + Vector2(24, -26), "R", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, 7, Color(TINTA, 0.9)); g.draw_string(f_t, o2 + Vector2(24, -26), "R", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, ORO)
			if q > 0.0: var sg := str(ceili(jj.t_hab)); g.draw_string(f_t, o2 + Vector2(-f_t.get_string_size(sg, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x / 2, 10), sg, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, CLARO)
		var tm := l_mon.text.length() * 18.5; g.draw_circle(Vector2(a.x - 78 - tm, 97), 12, Color("c98a1e")); g.draw_circle(Vector2(a.x - 78 - tm, 97), 9, ORO)
		var ts := l_almas.text.length() * 24.0; var o := Vector2(a.x - 84 - ts, 52); g.draw_colored_polygon(PackedVector2Array([o + Vector2(0, -17), o + Vector2(11, -2), o + Vector2(0, 17), o + Vector2(-11, -2)]), Color("9fe8ff")); g.draw_colored_polygon(PackedVector2Array([o + Vector2(0, -17), o + Vector2(0, 17), o + Vector2(-11, -2)]), Color("e4faff"))
	if juego.sup and juego.modo == "ronda":
		# Where the smith and the supplies are, on the edge of the screen when out of sight.
		var ms: Array = [[juego.mundo.islas[0].forja + Vector3(0, 2.4, 0), ORO, "martillo"]]; for q in juego.sup.cajas: ms.append([q.n.global_position + Vector3(0, 1.6, 0), Color("8ff0ff"), "bomba"])
		var pt2: Puertas = juego.sup.puertas
		if pt2.lista and pt2.cuantas() < 6 and int(Partida.d.almas) >= pt2.precio():
			# Enough souls for a gate: point at the nearest one.
			var h2: Vector3 = juego.jugador.global_position; var cr := Vector3.INF
			for i in 6: var pu := Puertas.dir(Puertas.ZONAS[i].puerta) * Puertas.RH; if not pt2.abiertas[i] and h2.distance_squared_to(pu) < h2.distance_squared_to(cr): cr = pu
			ms.append([cr + Vector3(0, 2.4, 0), Color("9dffb0"), "puerta"])
		for q in ms:
			var ds: float = q[0].distance_to(juego.jugador.global_position); if ds < 9.0: continue
			var cm: Camera3D = juego.cam; var pr := cm.unproject_position(q[0]) * (a / Vector2(cm.get_viewport().get_visible_rect().size)); var dt3 := cm.is_position_behind(q[0]); var ce := a / 2.0; var vd := pr - ce; if dt3: vd = -vd
			var me := Vector2(a.x / 2 - 330, a.y / 2 - 150); var es := maxf(absf(vd.x) / me.x, absf(vd.y) / me.y); if es > 1.0 or dt3: vd /= maxf(es, 0.001)
			var o := ce + vd; o.y = minf(o.y, a.y - 215.0); g.draw_circle(o, 25, Color(TINTA, 0.72)); g.draw_arc(o, 25, 0, TAU, 32, q[1], 3.0, true); if q[2] == "martillo": Arbol.glifo(g, "martillo", o, 13.0, q[1])
			elif q[2] == "puerta": g.draw_arc(o + Vector2(0, -3), 7, PI, TAU, 16, q[1], 3.5, true); g.draw_rect(Rect2(o + Vector2(-10, -3), Vector2(20, 15)), q[1])
			else: g.draw_rect(Rect2(o - Vector2(9, 9), Vector2(18, 18)), q[1]); g.draw_line(o - Vector2(0, 10), o + Vector2(0, 10), Color("ffd25a"), 4.0); g.draw_line(o - Vector2(10, 2), o + Vector2(10, -2), Color("ffd25a"), 4.0)
			var mt := "%d m" % int(ds); var wm := f_t.get_string_size(mt, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x; g.draw_string_outline(f_t, o + Vector2(-wm / 2, 43), mt, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, 6, Color(TINTA, 0.8)); g.draw_string(f_t, o + Vector2(-wm / 2, 43), mt, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, CLARO)
	if j_v >= 0.0:
		var w := 760.0; var x := (a.x - w) / 2; g.draw_style_box(_caja(Color(TINTA, 0.82), 12), Rect2(x, 66, w, 28)); if j_lag > 0.01: g.draw_style_box(_caja(Color(1, 0.95, 0.8, 0.9), 8), Rect2(x + 4, 70, maxf(16, (w - 8) * j_lag), 20))
		if j_v > 0.0: g.draw_style_box(_caja([Color("ff7a2e"), Color("3fb4ff"), Color("e05ac0"), Color("ff5a3a"), Color("ff6aa8"), Color("ffa03a"), Color("ffc83a"), Color("ff7ac0"), Color("9adf6a")][Partida.tema()], 8), Rect2(x + 4, 70, maxf(16, (w - 8) * j_v), 20)); g.draw_style_box(_caja(Color(1, 1, 1, 0.25), 4), Rect2(x + 10, 73, maxf(4, (w - 8) * j_v - 12), 5))
		for i in range(1, 10): g.draw_rect(Rect2(x + 4 + (w - 8) * i / 10.0 - 1, 70, 2, 20), Color(TINTA, 0.55))

func _process(dt: float) -> void:
	var r := dt / maxf(0.05, Engine.time_scale); var j: Jugador = juego.jugador; var v := j.vida / Partida.vida_max(); v_vis = lerpf(v_vis, v, 1.0 - exp(-22.0 * r)); if absf(v_vis - v) < 0.004: v_lag = move_toward(v_lag, v, r * 0.55); v_lag = maxf(v_lag, v_vis)
	e_vis = lerpf(e_vis, j.energia / Partida.energia_max(), 1.0 - exp(-10.0 * r)); if j_v >= 0.0: j_lag = move_toward(j_lag, j_v, r * 0.09)
	t_nivel = maxf(0.0, t_nivel - r); falta = maxf(0.0, falta - r); dano_t = maxf(0.0, dano_t - r * 1.7); vin.material.set_shader_parameter("rojo", maxf(dano_t, 0.35 + 0.12 * sin(Time.get_ticks_msec() * 0.006) if v < 0.3 and juego.modo == "ronda" else 0.0))
	if j.t_racha <= 0.0 and l_racha.modulate.a > 0.0: l_racha.modulate.a -= r * 3.0; l_racha2.modulate.a = l_racha.modulate.a
	var ver: bool = juego.modo in ["libre", "ronda", "muerto", "tutorial"]; for k in ranuras: ranuras[k].visible = ver
	for l in [l_almas, l_mon, l_ronda, l_ronda2, l_poder]: l.visible = ver or (l == l_almas and juego.modo == "forja")
	l_racha.visible = ver; l_racha2.visible = ver; l_pista.visible = ver; p_lec.queue_redraw(); if p_lec.visible: _sitio_leccion()
	barras.queue_redraw(); var act: Array = juego.bonos.keys()
	for k in bono_ic:
		var c: Control = bono_ic[k]; var i := act.find(k); c.visible = i >= 0 and ver
		if c.visible: var x := (i - (act.size() - 1) / 2.0) * 90.0 - 39.0; c.offset_left = x; c.offset_right = x + 78; c.queue_redraw()

func golpe() -> void: dano_t = 0.85
func tinta() -> void:
	## Ink all over the screen: slides down and clears by itself.
	for i in 9:
		var p := Panel.new(); var r := randf_range(130.0, 330.0); p.add_theme_stylebox_override("panel", _caja(Color("150a2a"), int(r / 2.0))); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; raiz.add_child(p); var a := raiz.size; p.size = Vector2(r, r * randf_range(0.8, 1.1)); p.position = Vector2(randf_range(0.04, 0.9) * a.x, randf_range(0.02, 0.62) * a.y) - p.size / 2.0; p.pivot_offset = p.size / 2.0; p.scale = Vector2.ZERO; p.modulate.a = 0.93
		var t := create_tween(); t.tween_property(p, "scale", Vector2.ONE, 0.12).set_delay(0.03 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_property(p, "position:y", p.position.y + randf_range(60, 200), 2.6).set_ease(Tween.EASE_IN); t.parallel().tween_property(p, "modulate:a", 0.0, 2.6).set_ease(Tween.EASE_IN); t.tween_callback(p.queue_free)
	Sfx.ui("chapuzon", 0.0, 0.7)
func racha(n: int) -> void:
	if n < 3: return
	l_racha.text = str(n); l_racha.modulate.a = 1.0; l_racha2.modulate.a = 1.0; l_racha.scale = Vector2.ONE * 1.35; create_tween().tween_property(l_racha, "scale", Vector2.ONE, 0.14); l_racha.add_theme_color_override("font_color", ORO if n < 25 else Color("ff8a3a") if n < 60 else Color("c79bff"))

func rotulo(t: String, s := "", dura := 2.0, alto := 0.27) -> void:
	for q in [l_grande, l_sub]: q.anchor_top = alto; q.anchor_bottom = alto
	if tw_r: tw_r.kill()
	l_grande.text = t; l_sub.text = s; l_grande.scale = Vector2.ONE * 1.5; l_grande.modulate.a = 0; l_sub.modulate.a = 0; tw_r = create_tween().set_ignore_time_scale(true); tw_r.tween_property(l_grande, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw_r.parallel().tween_property(l_grande, "modulate:a", 1.0, 0.14); tw_r.tween_property(l_sub, "modulate:a", 1.0, 0.25); tw_r.tween_interval(dura); tw_r.tween_property(l_grande, "modulate:a", 0.0, 0.35); tw_r.parallel().tween_property(l_sub, "modulate:a", 0.0, 0.35)

func nombre_jefe(t: String, sub := "") -> void: rotulo(t, sub if sub != "" else "Jefe de " + String(Partida.mundo().nombre), 1.7, 0.27 if sub == "" else 0.66); l_grande.scale = Vector2.ONE * 3.2; Sfx.ui("golpe_pesado", 4.0, 0.8); Fx.sacudir(0.7); l_jefe.text = t
func jefe(x: float, nuevo := false) -> void:
	if nuevo: j_v = 0.0; j_lag = 0.0; l_jefe.visible = true; create_tween().tween_method(func(k: float): j_v = k; j_lag = k, 0.0, 1.0, 1.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC); return
	j_v = x if x < 0.0 else clampf(x, 0, 1); if x < 0.0: l_jefe.visible = false
func pista(t: String) -> void: l_pista.text = t; l_pista.set_meta("base", t)
func aviso_forja(si: bool) -> void:
	if si == _aviso_f: return
	_aviso_f = si; l_pista.text = "E  Forjar" if si else String(l_pista.get_meta("base", ""))
func bandas(si: bool) -> void: var t := create_tween().set_parallel(); t.tween_property(b_arr, "offset_bottom", 92.0 if si else 0.0, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT); t.tween_property(b_aba, "offset_top", -92.0 if si else 0.0, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _boton(t: String, tam := 28, principal := false) -> Button:
	var b := Button.new(); b.text = t; b.add_theme_font_override("font", f_t); b.add_theme_font_size_override("font_size", tam); b.focus_mode = Control.FOCUS_ALL
	for q in [["normal", Color(ORO if principal else CLARO, 1.0 if principal else 0.12)], ["hover", Color("ffe08a") if principal else Color(CLARO, 0.26)], ["focus", Color(CLARO, 0.0)], ["pressed", Color("e8b83a") if principal else Color(CLARO, 0.34)]]: b.add_theme_stylebox_override(q[0], _caja(q[1], 14, 2 if q[0] == "focus" else 0, CLARO))
	for q in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]: b.add_theme_color_override(q, TINTA if principal else CLARO)
	b.mouse_entered.connect(func(): Sfx.ui("ui", -8.0)); return b

# --- Forge ----------------------------------------------------------------------------------------
func _hacer_forja() -> void:
	p_forja = Panel.new(); p_forja.add_theme_stylebox_override("panel", _caja(Color(TINTA, 0.88), 26)); raiz.add_child(p_forja); _pon(p_forja, 1, 0.5, -620, -392, 570, 784); p_forja.visible = false
	var v := VBoxContainer.new(); v.set_anchors_preset(Control.PRESET_FULL_RECT); v.offset_left = 32; v.offset_right = -32; v.offset_top = 24; v.offset_bottom = -24; v.add_theme_constant_override("separation", 8); p_forja.add_child(v)
	det_n = _l(36, f_t, CLARO, 0); det_n.reparent(v); det_t = _l(21, f_b, Color(CLARO, 0.82), 0); det_t.reparent(v); det_t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; det_t.custom_minimum_size.y = 54; det_p = _l(22, f_b, VERDE, 0); det_p.reparent(v); det_p.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; det_p.custom_minimum_size.y = 62
	for k in Partida.ORDEN + ["vida", "energia"]:
		var b := _boton("", 24); b.custom_minimum_size = Vector2(0, 70); v.add_child(b); b.pressed.connect(_compra.bind(k)); b.focus_entered.connect(_elige.bind(k)); b.mouse_entered.connect(func(): b.grab_focus())
		b.draw.connect(func():
			var n := int(Partida.d[k]); var tope := 5 if k != "energia" else 3; b.draw_string(f_t, Vector2(20, 32), {"vida": "Vida", "energia": "Energía"}.get(k, Partida.ARMAS[k].nombre if k in Partida.ARMAS else ""), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, CLARO)
			for i in tope: b.draw_style_box(_caja(Partida.COLOR[i] if i < n and k in Partida.ORDEN else (Color("ff6b78") if k == "vida" else ORO) if i < n else Color(CLARO, 0.16), 4), Rect2(20 + i * 44, 46, 38, 11))
			if n > tope: b.draw_string(f_t, Vector2(28 + tope * 44, 57), "+%d" % (n - tope), HORIZONTAL_ALIGNMENT_LEFT, -1, 18, ORO)
			var c := Partida.coste(k); var tx := "Al máximo" if c < 0 else str(c); var puede := c >= 0 and int(Partida.d.almas) >= c; var w := f_t.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x; var x := b.size.x - 22 - w; b.draw_string(f_t, Vector2(x, 46), tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, ORO if puede else Color(CLARO, 0.45))
			if c >= 0: var o := Vector2(x - 18, 37); b.draw_colored_polygon(PackedVector2Array([o + Vector2(0, -13), o + Vector2(8, -1), o + Vector2(0, 13), o + Vector2(-8, -1)]), Color("9fe8ff") if puede else Color(CLARO, 0.35)))
		filas[k] = b
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); v.add_child(h); p_forja.set_meta("h", h)
	for q in [["Habilidades", func(): juego.abrir_arbol()], ["Aspecto", func(): juego.abrir_vestidor()], ["Volver", func(): juego.cerrar_forja()]]:
		var s := _boton(q[0], 20); s.pressed.connect(func(): if not forjando: q[1].call()); s.custom_minimum_size.y = 52; s.size_flags_horizontal = Control.SIZE_EXPAND_FILL; for z in ["normal", "hover", "pressed", "focus"]: s.get_theme_stylebox(z).content_margin_left = 6.0; s.get_theme_stylebox(z).content_margin_right = 6.0
		h.add_child(s); p_forja.set_meta(q[0], s)

func _elige(k: String) -> void:
	if forjando: return
	if sel != k: juego.exponer(k); Sfx.ui("ui", -8.0)
	sel = k; _refresca()

func _refresca() -> void:
	for k in filas: filas[k].queue_redraw()
	if sel in Partida.ORDEN:
		var n := Partida.nivel(sel); var a: Dictionary = Partida.ARMAS[sel]; det_n.text = a.tiers[Partida.tier(sel) - 1] + (" +%d" % (n - 5) if n > 5 else ""); det_t.text = a.texto; var pd: Array = Partida.PODER_B if sel == "ballesta" else Partida.PODER_L if sel == "lanzallamas" else Partida.PODER
		if n == 0: det_p.text = "Consíguela: %d de daño" % a.dano[0]
		elif n < 5: det_p.text = "Siguiente: %s, daño %d → %d%s" % [a.tiers[n], a.dano[n - 1], a.dano[n], "\n" + pd[n] if pd[n] != "" else ""]
		else: det_p.text = "Refinar: daño %d → %d" % [int(Partida.dano_en(sel, n)), int(Partida.dano_en(sel, n + 1))]
	elif sel == "vida": det_n.text = "Vida"; det_t.text = "Aguantas más golpes."; det_p.text = "Vida %d → %d" % [Partida.vida_max(), Partida.vida_max() + 25] if Partida.coste("vida") >= 0 else "Al máximo"
	else: det_n.text = "Energía"; det_t.text = "Guardas más golpes cargados."; det_p.text = "Energía %d → %d" % [Partida.energia_max(), Partida.energia_max() + 35] if Partida.coste("energia") >= 0 else "Al máximo"

func _compra(k: String) -> void:
	if forjando: return
	sel = k; forjando = true; await juego.forjar(k); forjando = false; armas(); almas()

func forja(si: bool) -> void:
	var pu := Habilidades.puntos(); p_forja.get_meta("Habilidades").text = "Habilidades" + (" (%d)" % pu if pu > 0 else ""); p_forja.visible = si; l_pista.text = ""; _aviso_f = false; if si: sel = juego.jugador.arma; _refresca(); filas[sel].grab_focus()

# --- Title, pause, end ----------------------------------------------------------------------------
func _hacer_titulo() -> void:
	menu = Menu.new(); menu.hud = self; raiz.add_child(menu); menu.visible = false
func titulo(si: bool) -> void:
	menu.visible = si
	if si: menu.ir("super" if Partida.pide_super else "inicio"); Partida.pide_super = false
func fundido(si: bool) -> void:
	var c := ColorRect.new(); c.color = Color(1, 1, 1, 0.0 if si else 1.0); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.set_meta("fundido", true); raiz.add_child(c); var t := create_tween(); t.tween_property(c, "color:a", 1.0 if si else 0.0, 0.8); if not si: t.tween_callback(c.queue_free)

func _hacer_pausa() -> void:
	p_pausa = _tapa(); var v: VBoxContainer = p_pausa.get_meta("v"); var t := _l(60, f_t, CLARO, 0); t.text = "Pausa"; t.reparent(v); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; var b := _boton("Seguir", 30, true); b.pressed.connect(_cierra_pausa); v.add_child(b); p_pausa.set_meta("foco", b); p_pausa.set_meta("tit", t)
	for q in [["Sensibilidad", "sens", 0.3, 2.5], ["Volumen", "volumen", 0.0, 1.0]]:
		var l := _l(20, f_b, CLARO, 0); l.text = q[0]; l.reparent(v); var s := HSlider.new(); s.min_value = q[2]; s.max_value = q[3]; s.step = 0.05; s.value = float(Partida.d[q[1]]); s.custom_minimum_size = Vector2(340, 26); v.add_child(s); s.value_changed.connect(func(x: float): Partida.d[q[1]] = x; if q[1] == "volumen": AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.0001, x))))
	var vi := _boton("Volver a la isla", 24); vi.pressed.connect(func(): _cierra_pausa(); juego.rutas.a_la_isla()); v.add_child(vi); vi.visible = false; p_pausa.set_meta("isla", vi)
	var m := _boton("Menú principal", 24); m.pressed.connect(func(): Partida.guardar(); juego.reintentar()); v.add_child(m); p_pausa.set_meta("menu", m)

func _tapa() -> Control:
	var c := ColorRect.new(); c.color = Color(TINTA, 0.72); c.set_anchors_preset(Control.PRESET_FULL_RECT); raiz.add_child(c); c.visible = false; var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 14); c.add_child(v); _pon(v, 0.5, 0.5, -230, -250, 460, 500); v.alignment = BoxContainer.ALIGNMENT_CENTER; c.set_meta("v", v); return c

func pausa(si: bool) -> void: p_pausa.get_meta("isla").visible = juego.modo == "libre" and juego.rutas.en_ruta; get_tree().paused = si; p_pausa.visible = si; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if si else Input.MOUSE_MODE_CAPTURED; _tras_pausa(si)
func ajustes(si: bool) -> void:
	## Same panel, opened from the title.
	p_pausa.visible = si; p_pausa.get_meta("tit").text = "Ajustes" if si else "Pausa"; p_pausa.get_meta("foco").text = "Volver" if si else "Seguir"; p_pausa.get_meta("menu").visible = not si; _tras_pausa(si)
	if not si: menu.ir("inicio")
func _cierra_pausa() -> void:
	if juego.modo == "titulo": ajustes(false)
	else: pausa(false)
func _tras_pausa(si: bool) -> void:
	if si: p_pausa.get_meta("foco").grab_focus()
	else: Partida.guardar()
func _input(e: InputEvent) -> void:
	if p_pausa.visible and e is InputEventKey and e.pressed and e.physical_keycode == KEY_ESCAPE: _cierra_pausa(); get_viewport().set_input_as_handled()

func fin(gana: bool, fs := {}) -> void:
	p_fin = _tapa(); var v: VBoxContainer = p_fin.get_meta("v"); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; var t := _l(64, f_t, ORO if gana else CLARO, 0); t.text = "Cielo reparado" if gana else "Has caído"; t.reparent(v); t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var s := _l(23, f_b, CLARO, 0); s.text = "Has derribado al gólem. Conservas todo lo forjado." if gana else "Conservas tus almas y tus armas. Mejora en la forja y vuelve a intentar la ronda."; s.reparent(v); s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; s.custom_minimum_size = Vector2(460, 100)
	if not fs.is_empty():
		t.text = "¡Nuevo récord!" if fs.record else "Oleada %d" % fs.ola; t.add_theme_color_override("font_color", ORO if fs.record else CLARO); s.text = "%s: oleada %d en %s, con %d bajas.%s\nConservas almas, monedas y experiencia." % [fs.nivel, fs.ola, Superviviente.reloj(fs.t), fs.bajas, "" if fs.record else " Tu récord es la oleada %d." % fs.antes]
	var b := _boton("Siguiente vuelta" if gana else "Volver a intentarlo", 28, true); b.pressed.connect(func(): juego.reintentar(true)); v.add_child(b)
	if not fs.is_empty(): b.text = "Otra vez"; var sd := _boton("Cambiar dificultad", 24); sd.pressed.connect(func(): Partida.pide_super = true; juego.reintentar()); v.add_child(sd); var sa := _boton("Volver a la aventura", 24); sa.pressed.connect(func(): juego.reintentar()); v.add_child(sa)
	p_fin.visible = true; p_fin.modulate.a = 0; create_tween().set_ignore_time_scale(true).tween_property(p_fin, "modulate:a", 1.0, 0.4); b.grab_focus()
