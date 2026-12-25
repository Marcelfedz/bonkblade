class_name Gusano
extends Jefe
## Gulpworm. Lives under the arena: only its front half ever shows, and the hole it comes out of keeps moving.
## The body is a curve from the hole to the head ("pie") or an arc through the air ("arco"); rings are laid along it.
const BASE := {"boca": 0.25}
const N := 12
const PASO := 1.42
var anillos: Array[Node3D] = []
var cab := Vector3.ZERO       # where the head is, where it wants to be, and where the mouth points
var cab_q := Vector3.ZERO
var dir_c := Vector3.UP
var dir_q := Vector3.UP
var suave_c := 6.0
var bajo := true
var arco := {}
var ondea := 1.0
var petalos: Array[Node3D] = []

func _ready() -> void:
	tipo = "gusano"; radio = 2.4; alto = 6.4; tono = Color("ff7aa0"); tierra = Color(0.6, 0.45, 0.48); pose = BASE.duplicate(); meta = BASE.duplicate(); refuerzo = ["topo", "murci", "topo", "murci"]
	j.cab = _nodo(self, Vector3.ZERO); j.cab.top_level = true; _parte(j.cab, "gu_cabeza")
	for i in 4: var g := _nodo(j.cab, Vector3.ZERO); g.rotation.y = i * PI / 2; var h := _nodo(g, Vector3(1.45, 0.95, 0)); _parte(h, "gu_petalo"); petalos.append(h)
	for i in N: var a := _nodo(self, Vector3.ZERO); a.top_level = true; var x := _parte(a, "gu_seg"); x.scale = Vector3.ONE * (1.04 if i < 8 else 0.95); anillos.append(a)
	luz = OmniLight3D.new(); luz.light_color = Color("ff8a6a"); luz.omni_range = 12.0; luz.light_energy = 0.0; j.cab.add_child(luz); luz.position = Vector3(0, 2.4, 0); set_meta("mallas", mallas); cab = global_position - Vector3(0, 6, 0); cab_q = cab

func _base(y: Vector3) -> Basis: var l := Vector3.UP.cross(mira).normalized(); return Basis(l, y, l.cross(y)).orthonormalized()

func _de_pie(h: float, fuera: float, inclina := 0.75) -> void:
	## Standing out of the hole, leaning towards the hero.
	cab_q = global_position + Vector3(0, h, 0) + mira * fuera; dir_q = (mira + Vector3.UP * (1.0 - inclina)).normalized()

func _posar(dt: float) -> void:
	for p in petalos: p.rotation.z = 0.32 - pose.boca * 1.35 + 0.05 * sin(reloj * 7.0)
	if not arco.is_empty(): _pon_arco(); return
	var k := 1.0 - exp(-suave_c * dt); cab = cab.lerp(cab_q + Vector3(sin(reloj * 1.3) * 0.5, sin(reloj * 2.1) * 0.25, cos(reloj * 1.1) * 0.4) * ondea, k); dir_c = dir_c.lerp(dir_q, k).normalized(); j.cab.global_transform = Transform3D(_base(dir_c), cab)
	# Cubic curve from deep in the hole to the neck, then rings from the head backwards.
	var h := global_position; var alta := maxf(0.0, cab.y - h.y); var a := h - Vector3(0, 9, 0); var b := h + Vector3(0, alta * 0.75 + 1.0, 0) - mira * 1.3 * clampf(alta / 4.0, 0, 1); var c := cab - dir_c * 2.8; var pts: Array[Vector3] = []
	for i in 41: var u := 1.0 - i / 40.0; pts.append(a.bezier_interpolate(b, c, cab, u))
	var ac := 0.0; var n := 0
	for i in range(1, pts.size()):
		ac += pts[i].distance_to(pts[i - 1])
		while n < N and ac >= PASO * (n + 0.85): anillos[n].global_transform = Transform3D(_base((pts[i - 1] - pts[i]).normalized()), pts[i]); n += 1
	for i in range(n, N): anillos[i].global_position = a

func _en_arco(u: float) -> Vector3:
	var L: float = arco.L; var x := u * L; var y: float = 4.0 * arco.h * u * (1.0 - u) if u >= 0.0 and u <= 1.0 else -4.0 * arco.h * (absf(u - 0.5) - 0.5); return arco.a + arco.d * x + Vector3(0, y - 0.6, 0)
func _pon_arco() -> void:
	var u: float = arco.u; var paso: float = PASO / (arco.L * 1.35)
	for i in N + 1:
		var q := u - (i + 0.0 if i == 0 else i - 0.15) * paso; var p := _en_arco(q); var t := (_en_arco(q + 0.01) - _en_arco(q - 0.01)).normalized(); var n: Node3D = j.cab if i == 0 else anillos[i - 1]; n.global_transform = Transform3D(_base(t), p)
	cab = j.cab.global_position; dir_c = j.cab.global_basis.y

func desmontar() -> void: estado = "cine"; cab_q = global_position - Vector3(0, 7, 0); cab = cab_q; ondea = 0.0
func montar(dura: float) -> void:
	## A mound circles the arena, stops, and up it comes.
	var c := global_position; var t0 := reloj
	while reloj - t0 < dura * 0.55:
		await get_tree().physics_frame
		if not is_inside_tree(): return
		var a := (reloj - t0) * 5.0; if fmod(reloj, 0.06) < 0.017: Fx.particulas("polvo", c + Vector3(cos(a), 0, sin(a)) * 4.5, Vector3.UP, tierra, 1.8); Fx.sacudir(0.05)
	_brota(5.6); ondea = 1.0; dir_c = Vector3.UP; Fx.anillo(c, 13.0, tono, 0.8)
func encender() -> void: create_tween().tween_property(luz, "light_energy", 3.0, 0.4); _de_pie(5.2, 2.0)
func rugir() -> void: meta.boca = 1.0; suave = 12.0; suave_c = 8.0; _de_pie(6.6, 0.6, 0.55); Sfx.en("dragon", global_position, 9.0, 0.72); Fx.sacudir(1.0); for i in 3: get_tree().create_timer(0.25 * i).timeout.connect(func(): if is_inside_tree(): Fx.anillo(global_position, 13.0, tono, 0.7); Fx.sacudir(0.4))
func _enfada() -> void: luz.light_color = Color("ff4a3a"); luz.light_energy = 6.0

func recibir(x: float, e: Vector3, fuerte: bool, crit := false, dot := false) -> void:
	if bajo:
		if not dot and not muerto: Fx.texto(global_position + Vector3(0, 2.6, 0), "¡Bajo tierra!", 30, Color("ffd0c0"), 0.6)
		return
	super(x, e, fuerte, crit, dot)
func _puede_enfadarse() -> bool: return arco.is_empty() and not bajo

func _brota(h: float) -> void:
	bajo = false; suave_c = 16.0; cab = global_position - Vector3(0, 1.5, 0); cab_q = global_position + Vector3(0, h, 0); dir_q = Vector3.UP; dir_c = Vector3.UP; meta.boca = 1.0; suave = 14.0; Sfx.en("explosion", global_position, 6.0, 0.8); Sfx.en("rugido", global_position, 4.0, 1.2); Fx.sacudir(0.9)
	for i in 3: Fx.particulas("cascote", global_position, Vector3.UP, Color.WHITE, 2.0); Fx.particulas("polvo", global_position + Vector3(0, i, 0), Vector3.UP, tierra, 2.2)
func _hunde() -> void: suave_c = 7.0; cab_q = global_position - Vector3(0, 6, 0); dir_q = Vector3.UP; meta.boca = 0.0; ondea = 0.0; Sfx.en("temblor", global_position, 3.0, 1.2); Fx.particulas("cascote", global_position, Vector3.UP, Color.WHITE, 1.4)

func _agonia() -> void:
	## Whips about, stands bolt upright, swells, and topples.
	dura_agonia = 3.3; arco = {}; bajo = false; ondea = 0.0; suave_c = 9.0; meta.boca = 1.0; suave = 14.0; Sfx.en("dragon", global_position, 8.0, 1.2); var t0 := reloj
	while reloj - t0 < 1.7:
		await get_tree().physics_frame
		if not is_inside_tree(): return
		var a := (reloj - t0) * 6.5; cab_q = global_position + Vector3(cos(a) * 4.5, 4.5 + 1.5 * sin(a * 1.7), sin(a) * 4.5); dir_q = Vector3(-sin(a), 0.5, cos(a)).normalized(); if fmod(reloj, 0.2) < 0.017: Fx.sacudir(0.25); Fx.particulas("cascote", global_position, Vector3.UP)
	cab_q = global_position + Vector3(0, 8.2, 0); dir_q = Vector3.UP; suave_c = 14.0; Sfx.en("deshincha", global_position, 4.0, 0.6); await get_tree().create_timer(0.7).timeout
	suave_c = 5.0; cab_q = global_position + mira * 7.0 + Vector3(0, 1.2, 0); dir_q = (mira - Vector3.UP * 0.1).normalized(); await get_tree().create_timer(0.5).timeout; Sfx.en("golpe_pesado", cab_q, 8.0, 0.6); Fx.sacudir(0.9); Fx.particulas("polvo", cab_q, Vector3.UP, tierra, 2.2); Fx.anillo(cab_q, 8.0, tono)

func _pensar(dt: float, v: Vector3, d: float) -> void:
	if estado != "va": return
	espera -= dt; if d > 0.1: mira = mira.slerp(v / d, 1.0 - exp(-5.0 * dt)).normalized() if mira.dot(v / d) > -0.95 else mira.rotated(Vector3.UP, 0.08)
	radio = 2.4; ondea = 1.0; suave_c = 5.0; suave = 8.0; meta.boca = 0.2 + 0.15 * sin(reloj * 3.0); _de_pie(4.9, 2.2)
	if espera > 0.0 or juego.jugador.estado == "muerto": return
	var op: Array = ["muerde", "muerde", "cava", "escupe", "cola"] if d < 10.5 else ["cava", "salto", "escupe", "cola"]; op.append("salto"); if fase == 2: op.append_array(["ondas", "salto"])
	while ultimo in op: op.erase(ultimo)
	_empieza(op.pick_random())

func _muerde() -> void:
	## Lunges with its whole neck. The teeth stick: that is the moment.
	var id := ataque_id
	for i in (1 if fase == 1 else 2):
		mira = _hacia().normalized(); var p := _suelo(global_position + mira * clampf(_hacia().length(), 3.5, 10.0), 1.0); var s := 0.95 if i == 0 else 0.62; suave_c = 7.0; _de_pie(6.8, -1.6, 0.4); meta.boca = 1.0; Fx.peligro(p, 3.0, s); Sfx.en("aviso", global_position, -2.0, 0.5); await get_tree().create_timer(s, false, true).timeout
		if not _sigue(id): return
		suave_c = 34.0; cab_q = p + Vector3(0, 1.5, 0); dir_q = (mira * 0.55 - Vector3.UP).normalized(); ondea = 0.0; await _t(0.1)
		if not _sigue(id): return
		_golpe(p, 3.1, 1.1); meta.boca = 0.0
		if i == (0 if fase == 1 else 1): radio = maxf(2.4, global_position.distance_to(p) - 0.4); debil = 1.7; Fx.texto(p + Vector3(0, 3.8, 0), "¡Dientes clavados! Pégale", 38, Color("9dff8a"), 1.6); await _t(2.0)
		else: await _t(0.35)
		radio = 2.4; debil = 1.0
		if not _sigue(id): return
	_acaba(0.7)

func _cava() -> void:
	## Follows the hero underground and comes up mouth first.
	var id := ataque_id
	for i in (2 if fase == 1 else 3):
		_hunde(); await _t(0.55)
		if not _sigue(id): return
		bajo = true; var t0 := reloj; var dura := (1.7 if i == 0 else 1.1) * (1.0 if fase == 1 else 0.85)
		while reloj - t0 < dura:
			await get_tree().physics_frame
			if not _sigue(id): return
			var dt := get_physics_process_delta_time(); var v := _hacia(); global_position = juego.mundo.contener(global_position + v.limit_length(1.0) * minf(9.0, v.length() * 5.0) * dt, juego.isla, true, 3.0); if fmod(reloj, 0.06) < dt: Fx.particulas("polvo", global_position, Vector3.UP, tierra, 1.9); Fx.particulas("cascote", global_position, Vector3.UP, Color.WHITE, 0.5); Fx.sacudir(0.05)
		Fx.peligro(global_position, 4.2, 0.6); Sfx.en("aviso", global_position, 0.0, 0.5); await get_tree().create_timer(0.6, false, true).timeout
		if not _sigue(id): return
		_brota(6.6); _golpe(global_position, 4.2, 1.15); await _t(0.75)
		if not _sigue(id): return
	_acaba(1.3)

func _salto() -> void:
	## Dives over the arena from one hole to another.
	var id := ataque_id
	for i in (1 if fase == 1 else 3):
		_hunde(); await _t(0.5)
		if not _sigue(id): return
		bajo = true; var a := global_position; var d := _hacia(); d = d.normalized() if d.length() > 0.5 else mira; var b := _suelo(a + d * clampf(_hacia().length() + 5.0, 13.0, 24.0), 3.0); b.y = a.y; if a.distance_to(b) < 9.0: b = _suelo(a - d * 15.0, 3.0); b.y = a.y
		d = (b - a).normalized(); mira = d; Fx.peligro(a, 2.6, 0.75); Fx.peligro(b, 3.8, 1.75 if fase == 1 else 1.55); for k in range(1, 5): Fx.peligro(a.lerp(b, k / 5.0), 1.5, 0.75 + 0.2 * k, Color("ff8a6a"))
		Sfx.en("aviso", a, -1.0, 0.6); await get_tree().create_timer(0.75, false, true).timeout
		if not _sigue(id): return
		bajo = false; arco = {"a": a, "d": d, "L": a.distance_to(b), "h": 6.2, "u": 0.0}; meta.boca = 0.9; Sfx.en("explosion", a, 3.0, 0.9); Sfx.en("dragon", a, 3.0, 1.4); Fx.particulas("cascote", a, Vector3.UP, Color.WHITE, 2.0); Fx.sacudir(0.6); var t0 := reloj; var dura := 1.0 if fase == 1 else 0.8; var cayo := false; var fin: float = 1.0 + (N + 1) * PASO / (arco.L * 1.35)
		while arco.u < fin:
			await get_tree().physics_frame
			if not _sigue(id): arco = {}; return
			arco.u = (reloj - t0) / dura; global_position = a.lerp(b, clampf(arco.u, 0.0, 1.0))
			if not cayo and arco.u >= 0.96: cayo = true; _golpe(b, 3.8, 1.1); if fase == 2: _onda(b)
			for n in anillos: var v: Vector3 = juego.jugador.global_position + Vector3(0, 0.9, 0) - n.global_position; if v.length() < 2.0: juego.jugador.recibir(dano * 0.7, n.global_position, 12.0)
		arco = {}; bajo = true; global_position = b; cab = b - Vector3(0, 6, 0); cab_q = cab
	await _t(0.3); if not _sigue(id): return
	_brota(5.4); await _t(0.4); if _sigue(id): _acaba(1.4)

func _escupe() -> void:
	var id := ataque_id; suave_c = 7.0; _de_pie(6.6, 0.4, 0.5); meta.boca = 1.0; Sfx.en("rugido", global_position, 2.0, 0.8); await _t(0.6)
	for i in (7 if fase == 1 else 11):
		if not _sigue(id): return
		var q := _suelo(juego.jugador.global_position + (juego.jugador.velocity * 0.55 if i % 3 == 0 else Vector3(randf_range(-6, 6), 0, randf_range(-6, 6)))); Sfx.en("muelle", cab, -2.0, 0.6); Fx.particulas("magia", cab + dir_c * 2.0, dir_c, Color("9dff6a"), 1.6)
		if i % 3 == 2: juego.veneno(q, 2.5, 4.5, dano * 0.3)
		else: juego.lanzar_bomba(cab + dir_c * 1.8, q, dano * 0.75, 1.1)
		await _t(0.2)
	await _t(0.8); if _sigue(id): _acaba(1.0)

func _cola() -> void:
	## The tail comes up somewhere else.
	var id := ataque_id; suave_c = 5.0; _de_pie(4.0, 1.0, 0.3); meta.boca = 0.1; Sfx.en("temblor", global_position, 1.0, 1.5)
	for i in (5 if fase == 1 else 8):
		if not _sigue(id): return
		_aguijon(_suelo(juego.jugador.global_position + juego.jugador.velocity * 0.45, 1.0), 0.72 if fase == 1 else 0.6); await _t(0.42)
	await _t(0.9); if _sigue(id): _acaba(1.0)

func _aguijon(p: Vector3, tarda: float) -> void:
	Fx.peligro(p, 1.8, tarda); await get_tree().create_timer(tarda, false, true).timeout; if muerto or not is_inside_tree(): return
	var x := Modelos.pieza("gu_cola"); juego.add_child(x); x.global_position = p - Vector3(0, 6, 0); x.rotation = Vector3(randf_range(-0.2, 0.2), randf() * TAU, 0); x.reset_physics_interpolation(); var t := x.create_tween(); t.tween_property(x, "global_position:y", p.y, 0.1); t.tween_interval(0.35); t.tween_property(x, "global_position:y", p.y - 6.0, 0.35); t.tween_callback(x.queue_free)
	Sfx.en("golpe_pesado", p, 2.0, 1.2); Fx.particulas("cascote", p, Vector3.UP); Fx.particulas("polvo", p, Vector3.UP, tierra, 1.5); Fx.sacudir(0.3); _alcanza(p, 1.9, 0.8, 11.0)

func _ondas() -> void:
	var id := ataque_id; Fx.texto(global_position + Vector3(0, 8.0, 0), "¡Salta las ondas!", 42, Color("ffd27a"), 1.2)
	for i in 3:
		suave_c = 7.0; _de_pie(7.6, 0.0, 0.2); await _t(0.62)
		if not _sigue(id): return
		suave_c = 26.0; _de_pie(2.2, 3.4, 1.0); await _t(0.12)
		if not _sigue(id): return
		_golpe(global_position + mira * 3.0, 2.8, 0.8); _onda(global_position); await _t(0.5)
		if not _sigue(id): return
	_acaba(1.3)
