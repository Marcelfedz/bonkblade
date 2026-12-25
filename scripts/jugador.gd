class_name Jugador
extends CharacterBody3D
## The hero: run, dodge, three weapons with chained attacks, special move.
const COMBO := {
	"espada": [["1H_Melee_Attack_Slice_Diagonal", 1.75, 1.0], ["1H_Melee_Attack_Slice_Horizontal", 1.8, 1.0], ["1H_Melee_Attack_Chop", 1.6, 1.75]],
	"martillo": [["2H_Melee_Attack_Slice", 1.35, 1.0], ["2H_Melee_Attack_Chop", 1.5, 1.6]],
	"ballesta": [["1H_Ranged_Shoot", 2.3, 1.0]],
}
const GIRO := "2H_Melee_Attack_Spinning"
var juego
var ctl := {"mov": Vector3.ZERO, "atacar": false, "especial": false, "esquivar": false, "saltar": false}
var vida := 100.0
var energia := 0.0
var estado := "mover"        # mover, atacar, esquivar, girar, herido, muerto, cine
var modelo: Node3D
var ap: AnimationPlayer
var arma := ""
var malla_arma: MeshInstance3D
var mano: BoneAttachment3D
var golpes := {}
var paso_combo := 0
var t_combo := 0.0
var reloj := 0.0
var buffer := 0.0
var dados := {}
var invul := 0.0
var enfria := 0.0
var congelado := 0.0
var mira := Vector3(0, 0, -1)
var impulso := Vector3.ZERO
var tajo: MeshInstance3D
var tajo_v := {}
var racha := 0
var t_racha := 0.0
var _paso := 0.0
var _giro_t := 0.0
var _tic := 0.0
var _anim := ""
var _disparo := false
var fantasma := 0.0
var luz: OmniLight3D
var escala := Vector3.ONE
var frio := 0.0
var burbuja: MeshInstance3D
var cargado := false
var placas: Array = []
var campo := 0.0             # shield strength, eased
var t_golpe := 9.0
var aura: ShaderMaterial
var brasas: GPUParticles3D
var columna: MeshInstance3D
var aire := false
var picado := false
var trabado := 0.0
var cuenta := {"aire": 0, "dos": 0, "esq": 0, "pic": 0}   # for the tutorial
var resorte := 0.0           # just bounced: the jump key must not cut the flight
var margen := 0.0            # coyote time
var pide_salto := 0.0
var dos := false
var a_campana := false       # this bolt is for the bell

func _ready() -> void:
	collision_layer = 0; collision_mask = 1; floor_snap_length = 0.6; floor_max_angle = deg_to_rad(60)
	var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = 0.42; s.height = 1.7; c.shape = s; c.position.y = 0.87; add_child(c)
	tajo = MeshInstance3D.new(); tajo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var m := ShaderMaterial.new(); m.shader = Fx.sh.tajo; m.set_shader_parameter("ruido", Fx.ruido); m.render_priority = 3; tajo.material_override = m; tajo.visible = false
	burbuja = MeshInstance3D.new(); var bm := SphereMesh.new(); bm.radius = 1.55; bm.height = 3.1; burbuja.mesh = bm; bm.radial_segments = 40; bm.rings = 20; var bs := ShaderMaterial.new(); bs.shader = load("res://shaders/escudo.gdshader"); bs.render_priority = 4; burbuja.material_override = bs; burbuja.position.y = 1.15; burbuja.visible = false; burbuja.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(burbuja)
	for i in 3: var pl := Modelos.pieza("bono_escudo"); pl.scale = Vector3.ONE * 0.62; pl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; pl.visible = false; add_child(pl); placas.append(pl)
	aura = ShaderMaterial.new(); aura.shader = load("res://shaders/aura.gdshader"); brasas = GPUParticles3D.new(); brasas.amount = 46; brasas.lifetime = 0.8; brasas.emitting = false; brasas.local_coords = false; brasas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var bp := ParticleProcessMaterial.new(); Fx._mat(bp, 1.2, 3.4, 18.0, 4.0, 0.5, 1.3); bp.direction = Vector3.UP; bp.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING; bp.emission_ring_axis = Vector3.UP; bp.emission_ring_radius = 0.95; bp.emission_ring_inner_radius = 0.6; bp.emission_ring_height = 0.2; brasas.process_material = bp; brasas.draw_pass_1 = Fx._caja(Vector3(0.075, 0.42, 0.075)); var bmt := StandardMaterial3D.new(); bmt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; bmt.vertex_color_use_as_albedo = true; brasas.material_override = bmt; add_child(brasas); columna = MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = 1.15; cm.bottom_radius = 0.95; cm.height = 3.0; cm.cap_top = false; cm.cap_bottom = false; columna.mesh = cm; columna.position.y = 1.5; columna.visible = false; columna.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var cs := ShaderMaterial.new(); cs.shader = load("res://shaders/haz.gdshader"); columna.material_override = cs; add_child(columna)
	luz = OmniLight3D.new(); luz.omni_range = 5.5; luz.light_energy = 0.0; luz.position = Vector3(0, 1.5, 0); add_child(luz)
	vestir(); vida = Partida.vida_max()

func vestir() -> void:
	var h: String = Partida.d.look.heroe
	if modelo: tajo.get_parent().remove_child(tajo); modelo.queue_free()
	modelo = Modelos.personaje(h); modelo.name = "heroe"; add_child(modelo); Modelos.vestir(modelo, Partida.d.look); ap = modelo.get_meta("ap"); golpes = {}
	for a in ["espada", "martillo"]:
		golpes[a] = []
		for q in COMBO[a]: golpes[a].append(Modelos.medir(modelo, q[0], 1.6 if a == "espada" else 1.75))
	golpes["ballesta"] = [{"a": 0.25, "b": 0.3, "dur": ap.get_animation("1H_Ranged_Shoot").length, "pico": 0.25, "malla": null}]
	golpes["giro"] = Modelos.medir(modelo, GIRO, 1.75)
	modelo.add_child(tajo); mano = Modelos.mano(modelo); arma = ""; _anim = ""; cargado = false; equipar(String(Partida.d.arma)); anim("Idle")

func equipar(a: String) -> void:
	if Partida.nivel(a) == 0: return
	var cambia := arma != a; arma = a; Partida.d.arma = a
	if malla_arma: malla_arma.queue_free()
	malla_arma = Modelos.pieza("%s%d" % [a, Partida.tier(a)]); mano.add_child(malla_arma)
	if a == "ballesta": malla_arma.rotation = Vector3(PI / 2, 0, 0); malla_arma.quaternion = Quaternion(0, 0.7071, 0, 0.7071); malla_arma.position = Vector3(-0.1, 0, 0)
	tajo.material_override.set_shader_parameter("color", Partida.color(a)); paso_combo = 0; if cargado: _aura.call_deferred(true)
	if not cargado: luz.light_color = Partida.color(a); luz.light_energy = 0.9 if Partida.nivel(a) >= 3 else 0.0
	if cambia and is_inside_tree(): Sfx.en("tajo0", global_position, -8.0, 1.5); malla_arma.scale = Vector3.ONE * 0.3; create_tween().tween_property(malla_arma, "scale", Vector3.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func anim(n: String, mezcla := 0.14, vel := 1.0, reinicia := false) -> void:
	if _anim == n and not reinicia and ap.is_playing(): ap.speed_scale = vel; return
	_anim = n; ap.speed_scale = vel
	if reinicia: ap.stop(true)
	ap.play(n, mezcla)

func girar_a(d: Vector3) -> void: if d.length() > 0.01: mira = Vector3(d.x, 0, d.z).normalized()

func objetivo(dir: Vector3, alcance: float) -> Node3D:
	var mejor: Node3D = null; var pm := 1e9
	for e in juego.enemigos:
		if e.muerto: continue
		var v: Vector3 = e.global_position - global_position; v.y = 0; var l: float = v.length() - e.radio; if l > alcance: continue
		var p := l + (1.0 - dir.dot(v.normalized())) * (3.0 if alcance < 10 else 7.0); if p < pm: pm = p; mejor = e
	return mejor

func _physics_process(dt: float) -> void:
	invul -= dt; enfria -= dt; buffer -= dt; t_combo -= dt; t_racha -= dt; fantasma -= dt; frio -= dt
	if t_racha <= 0.0: racha = 0
	if ctl.atacar: buffer = 0.24
	if congelado > 0.0:
		congelado -= dt
		if congelado <= 0.0: ap.active = true
		return
	var v := Vector3(velocity.x, 0, velocity.z); var quiere: Vector3 = ctl.mov
	margen = 0.11 if is_on_floor() else margen - dt; pide_salto -= dt; if ctl.saltar: pide_salto = 0.13
	if aire and is_on_floor() and velocity.y <= 0.0: _aterriza()
	resorte -= dt
	if resorte > 0.0: pide_salto = 0.0; margen = 0.0
	if pide_salto > 0.0 and (margen > 0.0 or not dos and aire) and estado in ["mover", "esquivar"] and not picado: _saltar()
	if ctl.especial and estado in ["mover", "atacar"]: _cargar()
	if t_combo <= 0.0 and estado == "mover": paso_combo = 0
	match estado:
		"mover":
			v = v.move_toward(quiere * 6.8 * _ritmo(), dt * (52.0 if quiere.length() > 0.1 else 44.0)); if quiere.length() > 0.1: girar_a(quiere)
			_mover_anim(v)
			if ctl.esquivar: _esquivar()
			elif buffer > 0.0:
				if cargado: _especial()
				elif aire: _picado()
				else: _atacar()
		"atacar": v = _en_ataque(dt, v, quiere)
		"girar":
			reloj -= dt; _tic -= dt; _giro_t += dt; v = v.move_toward(quiere * 6.0, dt * 40.0)
			tajo.visible = true; tajo.material_override.set_shader_parameter("cabeza", fmod(_giro_t * 1.6, 1.0) * 1.35); tajo.material_override.set_shader_parameter("vida", clampf(reloj * 5.0, 0, 1))
			if _tic <= 0.0:
				_tic = 0.17; dados = {}; Sfx.en("tajo%d" % (randi() % 3), global_position, -2.0, 0.9)
				_golpear(4.3, PI, 1.15, 6.0, true)
			if reloj <= 0.0: tajo.visible = false; tajo.scale = Vector3.ONE; estado = "mover"; enfria = 0.1
		"esquivar":
			reloj -= dt; v = mira * lerpf(4.0, 15.5, clampf(reloj / 0.26, 0, 1))
			if fmod(reloj, 0.06) < dt: _estela()
			if reloj <= 0.0: estado = "mover"; enfria = 0.12
		"herido":
			reloj -= dt; v = v.move_toward(Vector3.ZERO, dt * 26.0)
			if ctl.esquivar and reloj < 0.18: _esquivar()
			elif reloj <= 0.0: estado = "mover"
		"cine_aire": v = v.move_toward(quiere * 4.0, dt * 20.0)
		"muerto", "cine": v = v.move_toward(Vector3.ZERO, dt * 30.0); if estado == "cine": _mover_anim(v)
	velocity = Vector3(v.x, velocity.y - (26.0 if not picado else 90.0) * dt, v.z) + Vector3(impulso.x, 0, impulso.z); impulso = impulso.move_toward(Vector3.ZERO, dt * 60.0)
	if is_on_floor() and velocity.y < 0.0: velocity.y = -1.0
	var antes := global_position; move_and_slide()
	# A kerb can stop a capsule that starts from rest: hop over it.
	if is_on_floor() and quiere.length() > 0.3 and estado == "mover" and Vector2(global_position.x - antes.x, global_position.z - antes.z).length() < 0.004 and v.length() > 0.5: trabado += dt
	else: trabado = 0.0
	if trabado > 0.05: global_position += Vector3(0, 0.2, 0) + quiere.normalized() * 0.05; velocity = quiere * 4.0; trabado = 0.0
	var q: Vector3 = juego.rutas.pasillo(global_position) if juego.rutas.libre(global_position, is_on_floor()) else juego.mundo.contener(global_position, juego.isla, juego.cerrado()); if q != global_position: global_position = q
	velocity.x -= impulso.x; velocity.z -= impulso.z
	if global_position.y < juego.mundo.islas[0].c.y - (16.0 if juego.mundo.mapa != 3 else 60.0): global_position = juego.mundo.islas[juego.isla].c + Vector3(0, 1, 0); velocity = Vector3.ZERO
	var a := atan2(mira.x, mira.z); modelo.rotation.y = lerp_angle(modelo.rotation.y, a, 1.0 - exp(-(26.0 if estado == "atacar" else 16.0) * dt))
	var giro := wrapf(a - modelo.rotation.y, -PI, PI); modelo.rotation.z = lerpf(modelo.rotation.z, clampf(-giro * 0.25, -0.2, 0.2) if estado == "mover" else 0.0, 1.0 - exp(-10.0 * dt))
	escala = escala.lerp(Vector3.ONE, 1.0 - exp(-12.0 * dt)); modelo.scale = escala
	if juego.modo != "titulo": RenderingServer.global_shader_parameter_set("heroe", global_position)

func escudo_visual(resta: float, dt: float) -> void:
	## Hexagon field: grows in, ripples where it is hit, turns red before it breaks.
	var antes := campo; campo = move_toward(campo, 1.0 if resta > 0.0 else 0.0, dt * 3.2); burbuja.visible = campo > 0.01; t_golpe += dt; var s: ShaderMaterial = burbuja.material_override
	if not burbuja.visible: for p in placas: p.visible = false
	if not burbuja.visible: return
	if antes >= 1.0 and campo < 1.0: Sfx.en("campo_roto", global_position, 3.0); Fx.particulas("chispa", global_position + Vector3(0, 1.2, 0), Vector3.UP, Color("9fe8ff"), 2.0); Fx.anillo(global_position, 5.0, Color("8fd8ff"), 0.5)
	s.set_shader_parameter("poder", campo); s.set_shader_parameter("onda", t_golpe); s.set_shader_parameter("aviso", (0.5 + 0.5 * sin(resta * 16.0)) * 0.85 if resta < 2.2 and resta > 0.0 else 0.0); burbuja.scale = Vector3.ONE * (0.75 + 0.25 * ease(campo, 0.3) + 0.05 * exp(-t_golpe * 9.0))
	var a := Time.get_ticks_msec() * 0.0021
	for i in 3: var p: Node3D = placas[i]; var g := a + TAU * i / 3.0; p.visible = campo > 0.4; p.position = Vector3(sin(g) * 1.85, 1.15 + 0.22 * sin(a * 1.6 + i * 2.0), cos(g) * 1.85) * Vector3(campo, 1, campo); p.rotation.y = g + PI

func _ritmo() -> float: return (0.58 if frio > 0.0 else 1.0) * (1.35 if juego.bonos.has("furia") else 1.0)

func _saltar() -> void:
	dos = margen <= 0.0; cuenta["dos" if dos else "aire"] += 1; pide_salto = 0.0; margen = 0.0; aire = true; estado = "mover"; velocity.y = maxf(velocity.y, 10.4 if not dos else 9.2); escala = Vector3(0.8, 1.28, 0.8); anim("Jump_Start", 0.05, 2.2, true); Sfx.en("esquiva", global_position, -3.0, 1.4 if not dos else 1.7); Fx.particulas("polvo", global_position, Vector3.UP); if dos: Fx.anillo(global_position, 1.6, Color.WHITE, 0.3)

func rebotar(v: float) -> void:
	velocity.y = v; resorte = 0.3; aire = true; dos = false; margen = 0.0; picado = false; estado = "mover"; escala = Vector3(0.72, 1.4, 0.72); anim("Jump_Start", 0.05, 2.0, true)

func empellon(v: Vector3, x: float) -> void:
	## Trap: a shove and a scratch, never death.
	invul = 0.9; impulso = v; velocity.y = 5.0; aire = true; vida = maxf(1.0, vida - x); estado = "herido"; reloj = 0.3; Fx.flash(modelo, 0.1, juego.rojo); Fx.sacudir(0.4); Sfx.en("dano", global_position, 0.0); juego.hud.golpe(); anim("Hit_A", 0.05, 1.6, true)

func reaparecer(p: Vector3, x: float) -> void:
	vida = maxf(1.0, vida - x); global_position = p; velocity = Vector3.ZERO; impulso = Vector3.ZERO; aire = false; dos = false; picado = false; estado = "mover"; invul = 1.0; reset_physics_interpolation(); juego.cam_mira = p + Vector3(0, 1.75, 0); juego.hud.destello(); Fx.anillo(p, 2.4, Color.WHITE, 0.4); escala = Vector3(0.5, 1.5, 0.5)

func _aterriza() -> void:
	aire = false; dos = false; escala = Vector3(1.22, 0.76, 1.22); Sfx.en("paso0", global_position, 0.0); Fx.particulas("polvo", global_position + Vector3(0, 0.1, 0), Vector3.UP, Color(0.95, 0.92, 0.86), 1.0)
	if picado: picado = false; estado = "herido"; reloj = 0.28; dados = {}; _impacto(2.6, 1.2, 0.0)
	elif estado == "mover": _anim = ""

func _picado() -> void:
	## Attack in the air: straight down.
	cuenta.pic += 1; buffer = 0.0; picado = true; estado = "cine_aire"; velocity.y = -14.0; anim("1H_Melee_Attack_Chop" if arma != "martillo" else "2H_Melee_Attack_Chop", 0.05, 2.4, true); ap.seek(0.35, true); Sfx.en("tajo_pesado", global_position, 0.0, 1.2); invul = maxf(invul, 0.2)

func _cargar() -> void:
	## One full segment of energy arms the next blow.
	if cargado: return
	if energia < 50.0:
		if enfria < -0.4: Sfx.ui("ui_no", -6.0); enfria = 0.0; juego.hud.falta_energia()
		return
	energia -= 50.0; cargado = true; invul = maxf(invul, 0.4); escala = Vector3(1.25, 0.8, 1.25); _aura(true); var c := Partida.color(arma); Fx.anillo(global_position, 5.0, c, 0.55); Fx.particulas("magia", global_position + Vector3(0, 1, 0), Vector3.UP, c, 2.0); Fx.sacudir(0.35); Fx.fov_extra = -6.0; Sfx.en("mejora", global_position, -2.0, 1.5); Sfx.en("rayo", global_position, -2.0, 0.7); Fx.lento(0.35, 0.16)
	for e in juego.enemigos: if not e.muerto and e is Enemigo and e.global_position.distance_to(global_position) < 3.2: e.impulso = (e.global_position - global_position).normalized() * 7.0

func _aura(si: bool) -> void:
	var c := Partida.color(arma) if Partida.tier(arma) > 1 else Color("ffd860"); aura.set_shader_parameter("color", c); brasas.emitting = si; columna.visible = si; columna.material_override.set_shader_parameter("color", c); brasas.process_material.color = Color(c.r * 1.4, c.g * 1.4, c.b * 1.4); luz.light_color = c; luz.light_energy = 3.2 if si else (0.9 if Partida.nivel(arma) >= 3 else 0.0)
	for m in modelo.get_meta("mallas"): if is_instance_valid(m): m.material_overlay = aura if si else null
	if malla_arma: malla_arma.material_overlay = aura if si else null

func _mover_anim(v: Vector3) -> void:
	var s := v.length()
	if aire or margen < 0.0:
		if velocity.y < 1.0: anim("Jump_Idle", 0.15)
		return
	if s > 0.6:
		anim("Running_A", 0.12, clampf(s / 5.6, 0.7, 1.35)); _paso -= get_physics_process_delta_time() * s
		if _paso <= 0.0:
			_paso = 2.5; Sfx.en("paso%d" % (randi() % 3), global_position, -7.0)
			if s > 5.0: Fx.particulas("polvo", global_position + Vector3(0, 0.1, 0), Vector3(0, 1, 0), Color(0.95, 0.92, 0.86), 0.5)
	else: anim("2H_Melee_Idle" if arma == "martillo" else "Idle", 0.2)

func _esquivar() -> void:
	if enfria > 0.0: return
	if ctl.mov.length() > 0.1: girar_a(ctl.mov)
	cuenta.esq += 1; estado = "esquivar"; reloj = 0.3; invul = maxf(invul, 0.36); tajo.visible = false; anim("Dodge_Forward", 0.05, 1.25, true); escala = Vector3(0.82, 0.86, 1.3); Sfx.en("esquiva", global_position); Fx.particulas("polvo", global_position, -mira + Vector3(0, 0.4, 0)); Fx.fov_extra = 5.0

func _estela() -> void: Fx.particulas("magia", global_position + Vector3(0, 0.9, 0), -mira, Partida.color(arma), 0.6)

func _atacar() -> void:
	var lista: Array = COMBO[arma]; if paso_combo >= lista.size(): paso_combo = 0
	var g: Dictionary = golpes[arma][paso_combo]; var q: Array = lista[paso_combo]; buffer = 0.0; dados = {}; _disparo = false
	var dir: Vector3 = ctl.mov.normalized() if ctl.mov.length() > 0.1 else mira
	var e := objetivo(dir, 16.0 if arma == "ballesta" else 4.6); a_campana = false
	if e:
		var v: Vector3 = e.global_position - global_position; v.y = 0; girar_a(v); var hueco: float = v.length() - e.radio - 1.5
		if arma != "ballesta" and hueco > 0.0: impulso = mira * minf(hueco * 5.5, 13.0)
	elif arma == "ballesta":
		# Nobody to shoot at: aim where the camera looks, and lock on to the bell if it is about there.
		if ctl.mov.length() < 0.1: dir = Vector3(-sin(juego.yaw), 0, -cos(juego.yaw))
		var b: Vector3 = juego.mundo.islas[juego.isla].campana - global_position; b.y = 0; a_campana = juego.modo == "libre" and juego.interludio == "" and b.length() < 40.0 and dir.angle_to(b) < 0.42; girar_a(b if a_campana else dir)
	else: girar_a(dir); impulso = mira * 5.0
	var fu := 1.35 if juego.bonos.has("furia") else 1.0; estado = "atacar"; reloj = 0.0; anim(q[0], 0.06, q[1] * fu, true)
	var desde: float = maxf(0.0, g.a - 0.17 * q[1]) if arma != "ballesta" else 0.0
	ap.seek(desde, true); reloj = desde
	if g.malla: tajo.mesh = g.malla
	tajo_v = {"g": g, "vel": q[1] * fu, "mult": q[2], "sono": false, "fin": paso_combo == lista.size() - 1}

func _en_ataque(dt: float, v: Vector3, quiere: Vector3) -> Vector3:
	var g: Dictionary = tajo_v.g; reloj += dt * float(tajo_v.vel)
	if arma == "ballesta":
		v = v.move_toward(quiere * 4.4, dt * 40.0)
		if not _disparo and reloj >= float(g.a): _disparo = true; _disparar()
		if ctl.esquivar: _esquivar(); return v
		if reloj > 0.92: estado = "mover"
		return v
	v = v.move_toward(quiere * 1.6, dt * 40.0)
	var a := float(g.a); var b := float(g.b)
	if not tajo_v.sono and reloj >= a - 0.05: tajo_v.sono = true; Sfx.en("tajo_pesado" if arma == "martillo" else "tajo%d" % paso_combo, global_position)
	if reloj >= a and reloj < b + 0.45:
		tajo.visible = true; var u := (reloj - a) / maxf(0.05, b - a); tajo.material_override.set_shader_parameter("cabeza", minf(u, 1.0) + maxf(0.0, u - 1.0) * 0.12); tajo.material_override.set_shader_parameter("cola", lerpf(1.25, 0.45, clampf((reloj - b) / 0.42, 0, 1))); tajo.material_override.set_shader_parameter("vida", 1.0 - smoothstep(b + 0.14, b + 0.44, reloj)); tajo.scale = Vector3.ONE * (1.1 + 0.12 * clampf((reloj - b) / 0.42, 0, 1))
	else: tajo.visible = false
	if reloj >= a and reloj <= b + 0.03: _golpear(float(Partida.ARMAS[arma].alcance), 1.25 if not (tajo_v.fin and arma == "espada") else 0.95, tajo_v.mult, 5.5 if not tajo_v.fin else 11.0, tajo_v.fin)
	if tajo_v.fin and not _disparo and reloj >= b - 0.04:
		_disparo = true
		if arma == "martillo": _impacto(2.7, 0.75, 1.0)
		elif Partida.nivel(arma) >= 3: juego.proyectil(global_position + mira * 1.2 + Vector3(0, 1.1, 0), mira, Partida.dano(arma) * 0.6, "onda", Partida.color(arma), 9.0)
	if ctl.esquivar: _esquivar(); return v
	if reloj > b + 0.1 and buffer > 0.0:
		_siguiente()
		if cargado: _especial()
		else: _atacar()
	elif reloj > b + (0.34 if quiere.length() > 0.1 else 0.5): _siguiente(); estado = "mover"; tajo.visible = false
	return v

func _siguiente() -> void: paso_combo = (paso_combo + 1) % COMBO[arma].size(); t_combo = 0.55

func _golpear(alcance: float, arco: float, mult: float, fuerza: float, fin: bool) -> void:
	var dio := false
	for e in juego.enemigos.duplicate():
		if e.muerto or dados.has(e): continue
		var v: Vector3 = e.global_position - global_position; if absf(v.y) > 6.0: continue
		v.y = 0; var l := v.length(); if l - e.radio > alcance: continue
		if l > 1.0 + e.radio and acos(clampf(mira.dot(v / l), -1, 1)) > arco: continue
		dados[e] = true; dio = true; herir(e, mult, (v.normalized() + mira * 0.6).normalized() * fuerza, fin)
	if not dados.has("jarras") and juego.rutas.romper(global_position, alcance * 0.95, mira, arco): dados["jarras"] = true; Sfx.azar("golpe", 3, global_position, -5.0, 1.2)
	if not dio and not dados.has("campana"):
		var c: Vector3 = juego.mundo.islas[juego.isla].campana - global_position; c.y = 0
		if c.length() < alcance + 0.8: dados["campana"] = true; juego.campana()

func herir(e, mult: float, empuje: Vector3, fin: bool, cadena := true) -> void:
	var crit := randf() < (0.1 if not fin else 0.22); var x := Partida.dano(arma) * mult * randf_range(0.92, 1.08) * (1.7 if crit else 1.0); var col := Partida.color(arma); var n := Partida.nivel(arma); var letal: bool = juego.bonos.has("calavera")
	if letal: x = e.vida + 1.0 if e is Enemigo else x * 2.0; crit = true; col = Color("ff4d5e")
	var p: Vector3 = e.global_position + Vector3(0, e.alto * 0.55 + (e.vuela if e is Enemigo else 0.0), 0) - empuje.normalized() * e.radio * 0.6
	e.recibir(x, empuje, fin or arma == "martillo", crit)
	racha += 1; t_racha = 2.6; energia = minf(Partida.energia_max(), energia + (0.0 if estado in ["girar", "cine_aire"] else 4.0 if arma != "martillo" else 7.0)); juego.hud.racha(racha)
	Fx.particulas("chispa", p, empuje.normalized() + Vector3(0, 0.25, 0), col.lerp(Color("ffcf70"), 0.4), 1.3 if fin else 1.0); Fx.numero(e.global_position + Vector3(0, e.alto + 0.2, 0), x, crit)
	Sfx.azar("golpe", 3, p, 0.0 if not fin else 3.0, 0.85 if arma == "martillo" else 1.0)
	if arma != "ballesta" and estado == "atacar": var h := 0.085 if fin else 0.05; congelar(h); e.congelar(h)
	Fx.sacudir(0.34 if fin else 0.17); Fx.empujon(empuje.normalized() * (0.22 if fin else 0.1))
	if not is_instance_valid(e): return
	if n >= 4: e.arder(Partida.dano(arma) * 0.22)
	if n >= 5 and cadena:
		var k := 0
		for o in juego.enemigos.duplicate():
			if o == e or o.muerto or k >= 2 or o.global_position.distance_to(e.global_position) > 6.0: continue
			k += 1; Fx.rayo(p, o.global_position + Vector3(0, 1.1, 0), col); Sfx.en("rayo", p, -4.0); o.recibir(x * 0.4, Vector3.ZERO, false, false)

func _impacto(radio: float, mult: float, k: float) -> void:
	var p := global_position + mira * 1.9 * k; Fx.anillo(p, radio * 1.5, Partida.color(arma), 0.5); Fx.particulas("cascote", p, Vector3.UP, Color.WHITE, 0.8 * k); Fx.particulas("polvo", p, Vector3.UP, Color(0.93, 0.88, 0.8), 1.6); Fx.sacudir(0.5 * k); Sfx.en("golpe_pesado", p, 2.0); juego.rutas.romper(p, radio)
	for e in juego.enemigos.duplicate():
		if e.muerto or dados.has(e): continue
		var v: Vector3 = e.global_position - p; v.y = 0
		if v.length() - e.radio < radio: dados[e] = true; herir(e, mult, v.normalized() * 10.0 + Vector3(0, 5, 0), true)

func _disparar() -> void:
	var p: Vector3 = mano.global_position + mira * 0.7; var n := 3 if Partida.nivel(arma) >= 5 else 1; Sfx.en("disparo", p); Fx.particulas("chispa", p, mira, Partida.color(arma), 0.7); Fx.empujon(-mira * 0.13); Fx.sacudir(0.1); impulso = -mira * 2.2
	if a_campana: juego.proyectil(p, (juego.mundo.islas[juego.isla].campana + Vector3(0, 2.5, 0) - p).normalized(), Partida.dano(arma), "virote", Partida.color(arma), 44.0); return
	for i in n: juego.proyectil(p, mira.rotated(Vector3.UP, (i - (n - 1) / 2.0) * 0.16), Partida.dano(arma), "virote", Partida.color(arma), 26.0)

func _especial() -> void:
	## The charged blow. Everything the reels taught, at once.
	cargado = false; _aura(false); dados = {}; Fx.fov_extra = 9.0; invul = maxf(invul, 0.5); buffer = 0.0; var c := Partida.color(arma); var e := objetivo(mira, 14.0)
	if e: var h: Vector3 = e.global_position - global_position; h.y = 0; girar_a(h)
	Fx.texto(global_position + Vector3(0, 3.1, 0), {"espada": "¡WHIRLSLASH!", "martillo": "¡MEGABONK!", "ballesta": "¡SKYPIERCER!"}[arma], 50, c.lightened(0.35), 0.9)
	match arma:
		"ballesta":
			Sfx.en("explosion", global_position, 2.0, 1.5); Sfx.en("disparo", global_position, 6.0, 0.5); anim("1H_Ranged_Shoot", 0.05, 2.0, true); estado = "herido"; reloj = 0.45; impulso = -mira * 9.0; Fx.sacudir(0.8); Fx.empujon(-mira * 0.5); Fx.anillo(global_position + mira, 4.0, c, 0.4); juego.proyectil(global_position + Vector3(0, 1.1, 0) + mira, mira, Partida.dano(arma) * 7.0, "lanza", c, 34.0)
			for i in 10: juego.proyectil(global_position + Vector3(0, 1.1, 0), mira.rotated(Vector3.UP, TAU * (i + 0.5) / 10.0), Partida.dano(arma) * 1.2, "virote", c, 20.0)
		"martillo":
			invul = 1.1; aire = true; velocity.y = 13.5; impulso = mira * 6.0; Sfx.en("tajo_pesado", global_position, 3.0, 0.7); anim("2H_Melee_Attack_Chop", 0.05, 0.75, true); estado = "cine_aire"; escala = Vector3(0.75, 1.35, 0.75); await get_tree().create_timer(0.42, false).timeout
			if estado == "muerto": return
			velocity.y = -34.0; ap.speed_scale = 3.0
			while not is_on_floor(): await get_tree().physics_frame
			aire = false; _impacto(6.5, 3.4, 0.6); Fx.anillo(global_position, 12.0, Color.WHITE, 0.7); Fx.anillo(global_position, 8.0, c, 0.55); Fx.sacudir(1.0); Fx.lento(0.25, 0.22); Sfx.en("explosion", global_position, 4.0, 0.9)
			for i in 8: Fx.particulas("cascote", global_position + Vector3(cos(i * 0.785), 0, sin(i * 0.785)) * 3.6)
			estado = "herido"; reloj = 0.3; escala = Vector3(1.4, 0.6, 1.4)
		_:
			estado = "girar"; reloj = 1.35; _giro_t = 0.0; _tic = 0.0; tajo.mesh = golpes.giro.malla; tajo.scale = Vector3.ONE * 1.45; tajo.material_override.set_shader_parameter("cola", 0.95); anim(GIRO, 0.08, 1.9); Sfx.en("giro", global_position, 4.0)
			for i in 6: juego.proyectil(global_position + Vector3(0, 1.1, 0), mira.rotated(Vector3.UP, TAU * i / 6.0), Partida.dano(arma) * 1.5, "onda", c, 11.0)

func congelar(s: float) -> void: congelado = maxf(congelado, s); ap.active = false

func recibir(x: float, desde: Vector3, fuerza := 7.0) -> bool:
	if juego.bonos.has("escudo") and not estado in ["muerto", "cine"]:
		if invul <= 0.0: invul = 0.3; t_golpe = 0.0; var dg := desde - global_position; dg.y = 0.6; burbuja.material_override.set_shader_parameter("golpe", dg.normalized()); Fx.anillo(global_position, 3.0, Color("8fd8ff"), 0.35); Fx.particulas("chispa", global_position + Vector3(0, 1.1, 0) + dg.normalized() * 1.5, dg.normalized() + Vector3.UP * 0.3, Color("9fe8ff"), 1.1); Sfx.en("campo", global_position, 2.0); Fx.sacudir(0.22); Fx.empujon(-dg.normalized() * 0.12)
		return false
	if estado in ["muerto", "cine"] or invul > 0.0:
		if estado == "esquivar" and fantasma <= 0.0: fantasma = 1.0; Fx.texto(global_position + Vector3(0, 2.6, 0), "¡Esquivado!", 34, Color("9fe8ff")); energia = minf(Partida.energia_max(), energia + 12.0); Fx.lento(0.35, 0.16)
		return false
	vida -= x; invul = 0.75; racha = 0; picado = false; var d := global_position - desde; d.y = 0; d = d.normalized(); Fx.flash(modelo, 0.1, juego.rojo); Fx.sacudir(0.55); Fx.empujon(d * 0.3); Sfx.en("dano", global_position, 2.0); juego.hud.golpe()
	Fx.numero(global_position + Vector3(0, 2.5, 0), x, false, Color("ff6b61")); tajo.visible = false
	if vida <= 0.0:
		vida = 0.0; estado = "muerto"; anim("Death_A", 0.05, 0.8, true); ap.active = true; congelado = 0.0; Fx.lento(0.25, 0.7); juego.derrota()
	elif estado not in ["girar", "cine_aire"]: estado = "herido"; reloj = 0.32; anim("Hit_A", 0.05, 1.6, true); impulso = d * fuerza
	return true

func curar(x: float) -> void:
	vida = minf(Partida.vida_max(), vida + x); Fx.particulas("magia", global_position + Vector3(0, 1, 0), Vector3.UP, Color("7dffa0")); Fx.texto(global_position + Vector3(0, 2.6, 0), "+%d" % int(x), 44, Color("7dffa0")); Sfx.ui("cura", -4.0)
