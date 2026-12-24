class_name Jefe
extends Node3D
## What every boss shares: health, phases, telegraphed blows, falling rocks, shock rings, death.
var juego
var tipo := "jefe"
var vida := 1.0
var vida_max := 1.0
var dano := 20.0
var almas := 160
var radio := 1.9
var alto := 5.6
var muerto := false
var estado := "piedras"      # piedras, cine, va, ataque, muere
var espera := 1.2
var mira := Vector3(0, 0, 1)
var pose := {}
var meta := {}
var suave := 9.0
var j := {}
var mallas: Array = []
var fase := 1
var invocado := 0
var ultimo := ""
var paso := 0.0
var fuego := 0.0
var fuego_d := 0.0
var _ft := 0.0
var luz: OmniLight3D
var ataque_id := 0
var tramo := 10
var tono := Color("ffa060")
var tierra := Color(0.6, 0.5, 0.6)
var refuerzo := ["esbirro", "esbirro", "esbirro", "picaro"]
var debil := 1.0             # damage multiplier while a weak spot is open
var reloj := 0.0
var dura_agonia := 2.2

func preparar(g, _isla: int) -> void:
	juego = g; vida_max = float(Partida.mundo().jefe_vida) * pow(2.0, Partida.vuelta()); vida = vida_max; dano = 20.0 * float(Partida.mundo().dano) * pow(1.35, Partida.vuelta()); almas = int(160 * Partida.mult_almas())

# Each boss fills these in.
func desmontar() -> void: pass
func montar(_dura: float) -> void: pass
func encender() -> void: pass
func rugir() -> void: pass
func _enfada() -> void: pass
func _pensar(_dt: float, _v: Vector3, _d: float) -> void: pass
func _posar(_dt: float) -> void: pass
func _agonia() -> void: pass

func _nodo(p: Node3D, pos: Vector3) -> Node3D: var n := Node3D.new(); n.position = pos; p.add_child(n); return n
func _parte(p: Node3D, nombre: String, pos := Vector3.ZERO) -> MeshInstance3D: var x := Modelos.pieza(nombre); x.position = pos; p.add_child(x); mallas.append(x); return x

func _physics_process(dt: float) -> void:
	reloj += dt
	for k in pose: pose[k] = lerpf(pose[k], meta[k], 1.0 - exp(-suave * dt))
	_posar(dt)
	if estado in ["piedras", "cine", "muere"] or muerto: return
	rotation.y = lerp_angle(rotation.y, atan2(mira.x, mira.z), 1.0 - exp(-4.5 * dt))
	if fuego > 0.0:
		fuego -= dt; _ft -= dt
		if _ft <= 0.0:
			_ft = 0.4; recibir(fuego_d, Vector3.ZERO, false, false, true)
			if muerto: return
	var h: Jugador = juego.jugador; var v := h.global_position - global_position; v.y = 0; _pensar(dt, v, v.length())

func _t(s: float) -> void: await get_tree().create_timer(s * (1.0 if fase == 1 else 0.8), false, true).timeout
func _sigue(id: int) -> bool: return not muerto and id == ataque_id and is_inside_tree()
func _acaba(s: float) -> void: estado = "va"; debil = 1.0; espera = s * (1.0 if fase == 1 else 0.6)
func _empieza(n: String) -> void: estado = "ataque"; ataque_id += 1; ultimo = n; call("_" + n)
func _hacia() -> Vector3: var v: Vector3 = juego.jugador.global_position - global_position; v.y = 0; return v
func _suelo(p: Vector3, margen := 1.5) -> Vector3: var q: Vector3 = juego.mundo.contener(p, juego.isla, true, margen); q.y = juego.mundo.suelo(q); return q
func _alcanza(p: Vector3, r: float, mult: float, fuerza := 12.0, saltable := false) -> bool:
	var v: Vector3 = juego.jugador.global_position - p; var h := v.y; v.y = 0
	return v.length() < r and h < (0.9 if saltable else 4.0) and juego.jugador.recibir(dano * mult, p, fuerza)

func _golpe(p: Vector3, r: float, mult := 1.0) -> void:
	Fx.anillo(p, r * 1.25, tono, 0.5); Fx.particulas("cascote", p, Vector3.UP, Color.WHITE, 1.2); Fx.particulas("polvo", p, Vector3.UP, tierra, 2.0); Fx.sacudir(0.75); Sfx.en("golpe_pesado", p, 6.0, 0.8); Sfx.en("explosion", p, 0.0); _alcanza(p, r, mult, 15.0)

func _roca(p: Vector3, pieza := "cascote", escala := 3.2, tarda := 1.0, r := 2.1) -> void:
	Fx.peligro(p, r, tarda); var x := Modelos.pieza(pieza); juego.add_child(x); x.scale = Vector3.ONE * escala; x.global_position = p + Vector3(3, 24, 2); x.reset_physics_interpolation()
	var t := x.create_tween(); t.tween_property(x, "global_position", p, tarda).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); t.parallel().tween_property(x, "rotation", Vector3(6, 4, 5), tarda); t.tween_callback(_cae_roca.bind(p, r)); t.tween_callback(x.queue_free)

func _cae_roca(p: Vector3, r: float) -> void:
	if muerto: return
	Fx.anillo(p, r * 1.3, tono); Fx.particulas("cascote", p, Vector3.UP); Fx.particulas("fuego", p, Vector3.UP, tono, 1.6); Fx.sacudir(0.3); Sfx.en("explosion", p, -5.0, 1.2, 0.05); _alcanza(p, r, 0.7, 10.0)

func _onda(p: Vector3) -> void:
	## Expanding ring: roll through it or jump over it.
	var x := MeshInstance3D.new(); var tm := TorusMesh.new(); tm.inner_radius = 0.955; tm.outer_radius = 1.0; tm.rings = 48; tm.ring_segments = 6; x.mesh = tm; x.material_override = Modelos.mat("lava"); x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; juego.add_child(x); x.global_position = p + Vector3(0, 0.35, 0)
	var dado := [false]; var t := x.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS); t.tween_method(_onda_paso.bind(x, p, dado), 1.5, 20.0, 1.7); t.tween_callback(x.queue_free)
func _onda_paso(r: float, x: Node3D, p: Vector3, dado: Array) -> void:
	x.scale = Vector3(r, 5.0, r); var v: Vector3 = juego.jugador.global_position - p; var h := v.y; v.y = 0
	if not dado[0] and not muerto and absf(v.length() - r * 0.98) < 0.45 and h < 0.9: dado[0] = true; juego.jugador.recibir(dano * 0.7, p, 9.0)

func congelar(_s: float) -> void: pass
func arder(x: float) -> void: fuego = 2.6; fuego_d = x

func recibir(x: float, _e: Vector3, _fuerte: bool, _crit := false, dot := false) -> void:
	if muerto or estado in ["piedras", "cine"]: return
	vida -= x * debil; Fx.flash(self, 0.05); juego.hud.jefe(vida / vida_max)
	if dot: Fx.numero(global_position + Vector3(0, alto, 0), x, false, Color("ff9a4a"))
	if vida <= 0.0: _morir(); return
	# Souls for every tenth lost: a defeat still pays for the next upgrade.
	while tramo > 0 and vida / vida_max < (tramo - 1) / 10.0: tramo -= 1; juego.soltar_almas(global_position + Vector3(0, 3, 0) - mira, int(8 * Partida.mult_almas())); juego.soltar_monedas(global_position + Vector3(0, 3, 0), 3 + 3 * int(Partida.d.mundo))
	if invocado == 0 and vida < vida_max * 0.72 or invocado == 1 and vida < vida_max * 0.3: invocado += 1; juego.refuerzos(refuerzo)
	if fase == 1 and vida < vida_max * 0.5 and _puede_enfadarse(): _cambia_fase()

func _puede_enfadarse() -> bool: return true
func _cambia_fase() -> void:
	fase = 2; ataque_id += 1; debil = 1.0; estado = "ataque"; rugir(); _enfada(); var id := ataque_id; await get_tree().create_timer(1.3, false, true).timeout
	if _sigue(id): _acaba(0.3)

func _morir() -> void:
	muerto = true; estado = "muere"; ataque_id += 1; juego.jefe_cae()

func rayos(s: float) -> void:
	## Light breaks out through the cracks, beam after beam.
	var c := _nodo(self, Vector3(0, alto * 0.42, 0)); c.create_tween().tween_property(c, "rotation:y", 1.5, s)
	for i in 14:
		var h := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = 1.5; cm.bottom_radius = 0.05; cm.height = 13.0; cm.cap_top = false; cm.cap_bottom = false; h.mesh = cm; h.position.y = 6.5; h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var m := ShaderMaterial.new(); m.shader = load("res://shaders/haz.gdshader"); m.set_shader_parameter("color", tono.lightened(0.45)); h.material_override = m; var p := _nodo(c, Vector3.ZERO); p.add_child(h); var y := 1.0 - 1.25 * (i + 0.5) / 14.0; var a := i * 2.4; var dir := Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y)); p.quaternion = Quaternion(Vector3.UP, dir); p.scale = Vector3(0.05, 0.05, 0.05)
		var t := p.create_tween(); t.tween_interval(s * 0.75 * i / 14.0); t.tween_callback(func(): Sfx.en("campo", global_position, 1.0, 0.8 + 0.06 * i, 0.0, 0.0); if i % 5 == 0: Fx.flash(self, 0.07)); t.tween_property(p, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if luz: luz.create_tween().tween_property(luz, "light_energy", 14.0, s)
	get_tree().create_timer(s + 0.2).timeout.connect(func(): if is_instance_valid(c): c.queue_free())

func _estalla() -> void:
	Fx.flash(self, 0.5); Sfx.en("explosion", global_position, 8.0, 0.7)
	for i in 3: Fx.anillo(global_position + Vector3(0, i, 0), 9.0 + 5.0 * i, tono.lightened(0.3), 0.8 + 0.2 * i)
	for i in 5: Fx.particulas("confeti" if tipo == "payaso" else "cascote", global_position + Vector3(0, 1.0 + i * 0.9, 0), Vector3.UP, Color.WHITE, 2.0); Fx.particulas("fuego", global_position + Vector3(0, 1.0 + i, 0), Vector3.UP, tono, 2.0)
	for x in mallas:
		if not is_instance_valid(x): continue
		var g: Transform3D = x.global_transform; x.top_level = true; x.global_transform = g; var d := g.origin - global_position; d.y = 0; d = d.normalized() if d.length() > 0.2 else Vector3(randf() - 0.5, 0, randf() - 0.5).normalized()
		var fin: Vector3 = g.origin + d * randf_range(5, 11); var t := create_tween(); t.tween_method(_vuela.bind(x, g.origin, fin, randf_range(3, 7), global_position.y - 0.3), 0.0, 1.0, 1.1); t.tween_property(x, "scale", Vector3.ONE * 0.01, 0.8).set_delay(0.8)
	juego.soltar_almas(global_position + Vector3(0, 3, 0), almas); juego.soltar_monedas(global_position + Vector3(0, 3, 0), 100 + 75 * int(Partida.d.mundo)); await get_tree().create_timer(3.2).timeout; queue_free()
func _vuela(k: float, x: Node3D, a: Vector3, b: Vector3, h: float, y: float) -> void: var q := a.lerp(b, k); q.y = lerpf(a.y, y, k) + sin(k * PI) * h; x.global_position = q; x.rotation += Vector3(0.09, 0.05, 0.07)
