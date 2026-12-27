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
var ctl := {"mov": Vector3.ZERO, "atacar": false, "especial": false, "esquivar": false, "saltar": false, "habilidad": false, "mantiene": false}
const TORSO := ["spine", "chest", "upperarm.l", "lowerarm.l", "wrist.l", "hand.l", "upperarm.r", "lowerarm.r", "wrist.r", "hand.r", "head"]
var torso: AnimationPlayer    # aims with the arms while the legs keep running
var fuego_m: Node3D           # the gun held while a firearm is in use
var canones: Node3D
var fogonazo: Node3D
const SITIO_F := Vector3(-0.62, 0.98, 0.25)      # at the right hip, clear of the body seen from behind
var disparando := false
var giro_c := 0.0
var t_fuego := 0.0
var calor := 0.0              # flamethrower: at 1 it chokes until it cools down
var ahogado := false
var llama: GPUParticles3D
var t_llama := 0.0
var tic_l := 0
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
var especial_k := 1.0
var resorte := 0.0           # just bounced: the jump key must not cut the flight
var margen := 0.0            # coyote time
var pide_salto := 0.0
var dos := false
var sed := false             # next blow is a sure critical
var t_grito := 0.0
var t_hab := 0.0             # cooldown of the R skill
var t_bloqueo := 0.0
var vida_extra := false      # survival: bought at the crypt
var aliento := false         # second wind already used this round
var escudo_m: MeshInstance3D
var a_campana := false       # this bolt is for the bell

func _ready() -> void:
	collision_layer = 0; collision_mask = 1; floor_snap_length = 0.6; floor_max_angle = deg_to_rad(60)
	var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = 0.42; s.height = 1.7; c.shape = s; c.position.y = 0.87; add_child(c)
	tajo = MeshInstance3D.new(); tajo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var m := ShaderMaterial.new(); m.shader = Fx.sh.tajo; m.set_shader_parameter("ruido", Fx.ruido); m.render_priority = 3; tajo.material_override = m; tajo.visible = false
	burbuja = MeshInstance3D.new(); var bm := SphereMesh.new(); bm.radius = 1.55; bm.height = 3.1; burbuja.mesh = bm; bm.radial_segments = 40; bm.rings = 20; var bs := ShaderMaterial.new(); bs.shader = load("res://shaders/escudo.gdshader"); bs.render_priority = 4; burbuja.material_override = bs; burbuja.position.y = 1.15; burbuja.visible = false; burbuja.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(burbuja)
	for i in 3: var pl := Modelos.pieza("bono_escudo"); pl.scale = Vector3.ONE * 0.62; pl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; pl.visible = false; add_child(pl); placas.append(pl)
	aura = ShaderMaterial.new(); aura.shader = load("res://shaders/aura.gdshader"); brasas = GPUParticles3D.new(); brasas.amount = 46; brasas.lifetime = 0.8; brasas.emitting = false; brasas.local_coords = false; brasas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var bp := ParticleProcessMaterial.new(); Fx._mat(bp, 1.2, 3.4, 18.0, 4.0, 0.5, 1.3); bp.direction = Vector3.UP; bp.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING; bp.emission_ring_axis = Vector3.UP; bp.emission_ring_radius = 0.95; bp.emission_ring_inner_radius = 0.6; bp.emission_ring_height = 0.2; brasas.process_material = bp; brasas.draw_pass_1 = Fx._caja(Vector3(0.075, 0.42, 0.075)); var bmt := StandardMaterial3D.new(); bmt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; bmt.vertex_color_use_as_albedo = true; brasas.material_override = bmt; add_child(brasas); columna = MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = 1.15; cm.bottom_radius = 0.95; cm.height = 3.0; cm.cap_top = false; cm.cap_bottom = false; columna.mesh = cm; columna.position.y = 1.5; columna.visible = false; columna.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var cs := ShaderMaterial.new(); cs.shader = load("res://shaders/haz.gdshader"); columna.material_override = cs; add_child(columna)
	_monta_llama(); luz = OmniLight3D.new(); luz.omni_range = 5.5; luz.light_energy = 0.0; luz.position = Vector3(0, 1.5, 0); add_child(luz)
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
	modelo.add_child(tajo); mano = Modelos.mano(modelo); fuego_m = null; _monta_torso(); escudo_m = Modelos.pieza("escudo"); escudo_m.scale = Vector3.ONE * 0.95; escudo_m.position.z = 0.16; Modelos.mano(modelo, "l").add_child(escudo_m); escudo_m.visible = false; arma = ""; _anim = ""; cargado = false; equipar(String(Partida.d.arma)); anim("Idle")

func equipar(a: String) -> void:
	if Partida.nivel(a) == 0: return
	var cambia := arma != a; arma = a; Partida.d.arma = a
	if malla_arma: malla_arma.queue_free()
	malla_arma = Modelos.pieza("%s%d" % [a, Partida.tier(a)]); mano.add_child(malla_arma)
	if a in ["ballesta", "lanzallamas"]: malla_arma.rotation = Vector3(PI / 2, 0, 0); malla_arma.quaternion = Quaternion(0, 0.7071, 0, 0.7071); malla_arma.position = Vector3(-0.1, 0, 0)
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
		if e.muerto or e is Enemigo and e.oculto: continue
		var v: Vector3 = e.global_position - global_position; v.y = 0; var l: float = v.length() - e.radio; if l > alcance: continue
		var p := l + (1.0 - dir.dot(v.normalized())) * (3.0 if alcance < 10 else 7.0); if p < pm: pm = p; mejor = e
	return mejor

func _physics_process(dt: float) -> void:
	invul -= dt; enfria -= dt; buffer -= dt; t_combo -= dt; t_racha -= dt; fantasma -= dt; frio -= dt; t_grito -= dt; t_hab -= dt; t_bloqueo -= dt; if escudo_m: escudo_m.visible = Habilidades.rango("t3") > 0 and t_bloqueo <= 0.0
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
	_fuego(dt)
	if ctl.especial and estado in ["mover", "atacar"] and not juego.bonos.has("minigun"): _cargar()
	if ctl.habilidad and not estado in ["muerto", "cine"]: _habilidad()
	if t_combo <= 0.0 and estado == "mover": paso_combo = 0
	match estado:
		"mover":
			v = v.move_toward(quiere * 6.8 * _ritmo() * (0.74 if disparando else 1.0), dt * (52.0 if quiere.length() > 0.1 else 44.0)); if quiere.length() > 0.1 and not disparando: girar_a(quiere)
			_mover_anim(v)
			if ctl.esquivar: _esquivar()
			elif buffer > 0.0:
				if cargado: _especial()
				elif aire: _picado()
				elif arma != "lanzallamas": _atacar()
		"atacar": v = _en_ataque(dt, v, quiere)
		"girar":
			reloj -= dt; _tic -= dt; _giro_t += dt; v = v.move_toward(quiere * 6.0, dt * 40.0)
			tajo.visible = true; tajo.material_override.set_shader_parameter("cabeza", fmod(_giro_t * 1.6, 1.0) * 1.35); tajo.material_override.set_shader_parameter("vida", clampf(reloj * 5.0, 0, 1))
			if _tic <= 0.0:
				_tic = 0.17; dados = {}; Sfx.en("tajo%d" % (randi() % 3), global_position, -2.0, 0.9)
				_golpear(4.3, PI, 1.15 * especial_k, 6.0, true)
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
	velocity = Vector3(v.x, velocity.y - (90.0 if picado else 26.0 if not flota() else 14.0) * dt, v.z) + Vector3(impulso.x, 0, impulso.z); impulso = impulso.move_toward(Vector3.ZERO, dt * 60.0)
	if is_on_floor() and velocity.y < 0.0: velocity.y = -1.0
	var antes := global_position; move_and_slide()
	# A kerb can stop a capsule that starts from rest: hop over it.
	if is_on_floor() and quiere.length() > 0.3 and estado == "mover" and Vector2(global_position.x - antes.x, global_position.z - antes.z).length() < 0.004 and v.length() > 0.5: trabado += dt
	else: trabado = 0.0
	if trabado > 0.05: global_position += Vector3(0, 0.2, 0) + quiere.normalized() * 0.05; velocity = quiere * 4.0; trabado = 0.0
	var q: Vector3 = juego.rutas.pasillo(global_position) if not juego.salas.dentro and juego.rutas.libre(global_position, is_on_floor()) else juego.mundo.contener(global_position, juego.isla, juego.cerrado()); if q != global_position: global_position = q
	velocity.x -= impulso.x; velocity.z -= impulso.z
	if global_position.y < juego.mundo.islas[0].c.y - (16.0 if juego.mundo.mapa < 3 else 60.0): global_position = juego.mundo.islas[juego.isla].c + Vector3(0, 1, 0); velocity = Vector3.ZERO
	var a := atan2(mira.x, mira.z); modelo.rotation.y = lerp_angle(modelo.rotation.y, a, 1.0 - exp(-(26.0 if estado == "atacar" or disparando else 16.0) * dt))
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

func _ritmo() -> float: return (0.58 if frio > 0.0 else 1.0) * (1.35 if juego.bonos.has("furia") else 1.0) * (1.0 + Habilidades.pct("a6")) * (1.15 if t_grito > 0.0 else 1.0)

func _saltar() -> void:
	dos = margen <= 0.0; cuenta["dos" if dos else "aire"] += 1; pide_salto = 0.0; margen = 0.0; aire = true; estado = "mover"; velocity.y = maxf(velocity.y, 10.4 if not dos else 9.2); escala = Vector3(0.8, 1.28, 0.8); anim("Jump_Start", 0.05, 2.2, true); Sfx.en("esquiva", global_position, -3.0, 1.4 if not dos else 1.7); Fx.particulas("polvo", global_position, Vector3.UP); if dos: Fx.anillo(global_position, 1.6, Color.WHITE, 0.3)

func rebotar(v: float) -> void:
	velocity.y = v; resorte = 0.3; aire = true; dos = false; margen = 0.0; picado = false; estado = "mover"; escala = Vector3(0.72, 1.4, 0.72); anim("Jump_Start", 0.05, 2.0, true)

func empellon(v: Vector3, x: float) -> void:
	## Trap: a shove and a scratch, never death.
	invul = 0.9; impulso = v; velocity.y = 5.0; aire = true; vida = maxf(1.0, vida - x); estado = "herido"; reloj = 0.3; Fx.flash(modelo, 0.1, juego.rojo); Fx.sacudir(0.4); Sfx.en("dano", global_position, 0.0); juego.hud.golpe(); anim("Hit_A", 0.05, 1.6, true)

func reaparecer(p: Vector3, x: float) -> void:
	vida = maxf(1.0, vida - x); global_position = p; velocity = Vector3.ZERO; impulso = Vector3.ZERO; aire = false; dos = false; picado = false; estado = "mover"; invul = 1.0; reset_physics_interpolation(); juego.cam_mira = p + Vector3(0, 1.75, 0); juego.hud.destello(); Fx.anillo(p, 2.4, Color.WHITE, 0.4); escala = Vector3(0.5, 1.5, 0.5)

func flota() -> bool: return juego.mundo.mapa == 5 and juego.rutas.en_ruta      # open sea: long, lazy jumps

var golpe_caida := false     # this blow comes from above
func _aterriza() -> void:
	aire = false; dos = false; escala = Vector3(1.22, 0.76, 1.22); Sfx.en("paso0", global_position, 0.0); Fx.particulas("polvo", global_position + Vector3(0, 0.1, 0), Vector3.UP, Color(0.95, 0.92, 0.86), 1.0)
	if picado: picado = false; estado = "herido"; reloj = 0.28; dados = {}; golpe_caida = true; _impacto(2.6, 1.2, 0.0); golpe_caida = false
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
		var de := v.normalized().dot(mira); var la := v.normalized().dot(mira.cross(Vector3.UP))
		anim("Running_A" if not disparando or de > 0.55 else "Walking_Backwards" if de < -0.55 else "Running_Strafe_Right" if la > 0.0 else "Running_Strafe_Left", 0.12, clampf(s / 5.6, 0.7, 1.35)); _paso -= get_physics_process_delta_time() * s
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
	var fu := (1.35 if juego.bonos.has("furia") else 1.0) * (1.0 + Habilidades.pct("a2" if arma == "ballesta" else "g2")); estado = "atacar"; reloj = 0.0; anim(q[0], 0.06, q[1] * fu, true)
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
		tajo.visible = true; var u := (reloj - a) / maxf(0.05, b - a); var du := 1.5 if tajo_v.fin else 1.0; tajo.material_override.set_shader_parameter("cabeza", minf(u, 1.0) + maxf(0.0, u - 1.0) * 0.12); tajo.material_override.set_shader_parameter("cola", lerpf(1.25, 0.5, clampf((reloj - b) / (0.32 * du), 0, 1))); tajo.material_override.set_shader_parameter("vida", 1.0 - smoothstep(b + 0.08 * du, b + 0.33 * du, reloj)); tajo.scale = Vector3.ONE * (1.1 + 0.12 * clampf((reloj - b) / 0.42, 0, 1))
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
		if e.muerto or dados.has(e) or e is Enemigo and e.oculto: continue
		var v: Vector3 = e.global_position - global_position; if absf(v.y) > 6.0: continue
		v.y = 0; var l := v.length(); if l - e.radio > alcance: continue
		if l > 1.0 + e.radio and acos(clampf(mira.dot(v / l), -1, 1)) > arco: continue
		dados[e] = true; dio = true; herir(e, mult, (v.normalized() + mira * 0.6).normalized() * fuerza, fin)
	if not dados.has("jarras") and juego.rutas.romper(global_position, alcance * 0.95, mira, arco): dados["jarras"] = true; Sfx.azar("golpe", 3, global_position, -5.0, 1.2)
	if not dio and not dados.has("campana"):
		var c: Vector3 = juego.mundo.islas[juego.isla].campana - global_position; c.y = 0
		if c.length() < alcance + 0.8: dados["campana"] = true; juego.campana()

# --- Firearms: held down, not clicked ---------------------------------------------------------------
func _monta_torso() -> void:
	## A second player with only the upper half of the aiming pose. It comes later in the tree, so it wins over the legs' animation.
	torso = AnimationPlayer.new(); modelo.add_child(torso); torso.root_node = torso.get_path_to(ap.get_node(ap.root_node)); var li := AnimationLibrary.new(); var an: Animation = ap.get_animation("2H_Ranged_Aiming").duplicate(true)
	for i in range(an.get_track_count() - 1, -1, -1): if not String(an.track_get_path(i)).get_slice(":", 1).replace("_", ".") in TORSO: an.remove_track(i)
	an.loop_mode = Animation.LOOP_LINEAR; li.add_animation("apunta", an); torso.add_animation_library("", li)

func _hace_fogonazo() -> Node3D:
	var n := Node3D.new(); n.visible = false
	for i in 4: var x := MeshInstance3D.new(); var me := PrismMesh.new(); me.size = Vector3(0.16, 0.5 if i < 3 else 0.75, 0.03); x.mesh = me; x.material_override = Fx._solido(Color("ffe9a0") if i == 3 else Color("ffae3a"), 1.6); x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(x); x.rotation = Vector3(PI / 2, 0, 0) if i == 3 else Vector3(0.7, 0, TAU * i / 3.0); x.position = x.basis * Vector3(0, 0.25, 0)
	return n

func _mira_fuego(alcance: float) -> Node3D:
	## Aims where the camera looks and locks on to whoever is about there.
	var dir := mira if juego.bot else Vector3(-sin(juego.yaw), 0, -cos(juego.yaw)); var e := objetivo(dir, alcance)
	if e: var v: Vector3 = e.global_position - global_position; v.y = 0; if juego.bot or dir.angle_to(v) < 0.65 or v.length() < 4.0: girar_a(v); return e
	girar_a(dir); return null

func _fuego(dt: float) -> void:
	var vivo := not estado in ["muerto", "cine"]; t_llama -= dt; t_fuego -= dt
	var af := "minigun" if juego.bonos.has("minigun") and vivo else ""
	if af == "minigun": buffer = 0.0
	elif arma == "lanzallamas" and vivo and not cargado:
		if ctl.mantiene and estado == "mover" and not ahogado: t_llama = 0.22
		elif ctl.atacar and ahogado: Sfx.en("vapor", global_position, -10.0, 1.4)
		if t_llama > 0.0: af = "lanzallamas"
	var hay: String = fuego_m.get_meta("af") if fuego_m else ""
	if hay != af:
		if fuego_m: fuego_m.queue_free(); fuego_m = null; canones = null; fogonazo = null
		if af == "minigun":
			fuego_m = Modelos.pieza("mini_cuerpo"); canones = Modelos.pieza("mini_canon"); fuego_m.add_child(canones); fuego_m.scale = Vector3.ONE * 1.55; fogonazo = _hace_fogonazo(); fuego_m.add_child(fogonazo); fogonazo.position.z = 1.15
		elif af == "lanzallamas": fuego_m = Modelos.pieza("lanzallamas%d" % Partida.tier(arma)); fuego_m.scale = Vector3.ONE * 1.4
		if fuego_m: fuego_m.set_meta("af", af); modelo.add_child(fuego_m); fuego_m.position = SITIO_F
		if malla_arma: malla_arma.visible = fuego_m == null
	disparando = af != "" and ctl.mantiene and estado == "mover" and not (af == "lanzallamas" and ahogado)
	var apunta := af != "" and estado == "mover"
	if apunta and not torso.is_playing(): torso.play("apunta", 0.1)
	elif not apunta and torso.is_playing(): torso.stop(true)
	_soplar(dt, af == "lanzallamas" and disparando); _ametrallar(dt, af == "minigun")

func _ametrallar(dt: float, si: bool) -> void:
	if not si: giro_c = 0.0; return
	if disparando and giro_c < 0.05: Sfx.en("canones", global_position, -4.0)
	giro_c = move_toward(giro_c, 1.0 if disparando else 0.0, dt * (4.0 if disparando else 1.6)); canones.rotation.z += dt * 34.0 * giro_c
	if not disparando or giro_c < 0.7: return
	var e := _mira_fuego(24.0)
	if t_fuego > 0.0: return
	t_fuego = 0.07 / (1.35 if juego.bonos.has("furia") else 1.0); var p: Vector3 = fuego_m.global_transform * Vector3(0, 0, 1.0); var d := mira
	if e: d = (e.global_position + Vector3(0, e.alto * 0.5 + (e.vuela if e is Enemigo else 0.0), 0) - p).normalized()
	d = (d + Vector3(randf_range(-0.05, 0.05), randf_range(-0.03, 0.03), randf_range(-0.05, 0.05))).normalized()
	juego.proyectil(p, d, Partida.fuerza() * 0.5, "posta", Color("ffc04a"), 27.0); Sfx.en("metralla", p, -5.0, 1.0, 0.08, 0.05); Fx.particulas("chispa", p, mira, Color("ffd97a"), 0.6); Fx.sacudir(0.05); Fx.empujon(-mira * 0.03); _destella(Color("ffb84a"), 0.08)
	var fo := fogonazo; fuego_m.position = SITIO_F - Vector3(0, 0, 0.07 * randf()); fo.visible = true; fo.rotation.z = randf() * TAU; fo.scale = Vector3.ONE * randf_range(0.8, 1.35); get_tree().create_timer(0.035, false).timeout.connect(func(): if is_instance_valid(fo): fo.visible = false)

func _destella(c: Color, s: float) -> void:
	luz.light_color = c; luz.light_energy = 2.6; var t := create_tween(); t.tween_property(luz, "light_energy", 0.9 if Partida.nivel(arma) >= 3 else 0.0, s); t.tween_callback(func(): luz.light_color = Partida.color(arma))

func _monta_llama() -> void:
	llama = GPUParticles3D.new(); llama.amount = 110; llama.lifetime = 0.45; llama.emitting = false; llama.local_coords = false; llama.fixed_fps = 60; llama.interpolate = true; llama.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; llama.visibility_aabb = AABB(Vector3.ONE * -12, Vector3.ONE * 24)
	var p := ParticleProcessMaterial.new(); p.direction = Vector3(0, 0, 1); p.spread = 7.5; p.initial_velocity_min = 16.0; p.initial_velocity_max = 21.0; p.damping_min = 5.0; p.damping_max = 10.0; p.gravity = Vector3(0, 3.0, 0); p.scale_min = 0.8; p.scale_max = 1.25
	var ct := CurveTexture.new(); var cu := Curve.new(); cu.max_value = 2.0; cu.add_point(Vector2(0, 0.2)); cu.add_point(Vector2(0.4, 0.85)); cu.add_point(Vector2(1, 1.95)); ct.curve = cu; p.scale_curve = ct
	var g := Gradient.new(); g.set_color(0, Color(1, 1, 1, 1)); g.set_color(1, Color(1, 1, 1, 0)); var gt := GradientTexture1D.new(); gt.gradient = g; p.color_ramp = gt; llama.process_material = p
	var q := QuadMesh.new(); q.size = Vector2.ONE * 1.05; llama.draw_pass_1 = q; var m := ShaderMaterial.new(); m.shader = load("res://shaders/llama.gdshader"); m.set_shader_parameter("ruido", Fx.ruido); m.render_priority = 2; llama.material_override = m; add_child(llama)

func alcance_llama() -> float: return float(Partida.ARMAS.lanzallamas.alcance) * (1.2 if Partida.nivel("lanzallamas") >= 4 else 1.0)

func _soplar(dt: float, si: bool) -> void:
	## A cone of fire that hits everyone in front eight times a second.
	llama.emitting = si; calor = clampf(calor + (dt / 4.5 if si else -dt / 2.4), 0.0, 1.0)
	if ahogado and calor < 0.35: ahogado = false; Sfx.ui("ui_ok", -8.0, 1.3)
	if not si: return
	if calor >= 1.0: ahogado = true; Sfx.en("vapor", global_position, 2.0); Fx.particulas("polvo", fuego_m.global_transform * Vector3(0, 0.1, 0.6), Vector3.UP, Color(0.9, 0.9, 0.95), 1.3); Fx.texto(global_position + Vector3(0, 2.9, 0), "¡Recalentado!", 36, Color("ffb08a")); return
	var n := Partida.nivel(arma); var col: Color = Partida.LLAMA[Partida.tier(arma) - 1]; var al := alcance_llama(); _mira_fuego(al + 1.5); var p: Vector3 = fuego_m.global_transform * Vector3(0, 0, 0.75)
	llama.global_transform = Transform3D(Basis.looking_at(-mira, Vector3.UP), p); llama.material_override.set_shader_parameter("color", col); llama.speed_scale = al / 6.2; luz.light_color = col; luz.light_energy = 2.2 + randf()
	if t_fuego > 0.0: return
	t_fuego = 0.12 / (1.35 if juego.bonos.has("furia") else 1.0); tic_l += 1; Sfx.en("llamas", p, -7.0, 1.0, 0.12, 0.2); Fx.sacudir(0.03); var salta := n >= 5 and tic_l % 4 == 0; var x := Partida.dano(arma) * (1.0 + Habilidades.pct("h2"))
	for e in juego.enemigos.duplicate():
		if e.muerto or e is Enemigo and e.oculto: continue
		var v: Vector3 = e.global_position - global_position; var dy := v.y; v.y = 0; var l := v.length()
		if l - e.radio > al or absf(dy) > 5.0 or l > 1.2 + e.radio and mira.angle_to(v) > 0.4 + e.radio / l: continue
		picar(e, x, v.normalized() * 2.5 if tic_l % 6 == 0 else Vector3.ZERO, col, "", tic_l % 2 == 0, 0.35)
		if not is_instance_valid(e) or e.muerto: continue
		e.arder(x * (1.4 if n >= 4 else 0.7))
		if n >= 3 and e is Enemigo: e.helado = maxf(e.helado, 0.5)
		if salta:
			for o in juego.enemigos.duplicate():
				if o == e or o.muerto or o is Enemigo and o.oculto or o.global_position.distance_to(e.global_position) > 6.0: continue
				salta = false; Fx.rayo(e.global_position + Vector3(0, 1.1, 0), o.global_position + Vector3(0, 1.1, 0), col); Sfx.en("rayo", p, -8.0); picar(o, x * 2.5, Vector3.ZERO, col, "", true, 0.0); break
	if juego.modo == "libre": for i in 3: juego.rutas.romper(global_position + mira * (1.4 + 1.9 * i), 1.0)
	var c: Vector3 = juego.mundo.islas[juego.isla].campana - global_position; c.y = 0
	if juego.modo == "libre" and juego.interludio == "" and c.length() < al and mira.angle_to(c) < 0.35: juego.campana()

func _tornado(po: float) -> void:
	## Special: a whirl of fire that walks ahead, drags the small ones in and bursts.
	var col: Color = Partida.LLAMA[Partida.tier(arma) - 1]; var x := Partida.dano(arma) * 5.0 * po * (1.0 + Habilidades.pct("h2")); var n := Node3D.new(); juego.add_child(n); n.global_position = global_position + mira * 2.4; var d := mira; var capas: Array = []
	for i in 3:
		var m := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 2.9 - 0.75 * i; cy.bottom_radius = 0.9 - 0.2 * i; cy.height = 6.4 - 0.7 * i; cy.cap_top = false; cy.cap_bottom = false; cy.radial_segments = 28; cy.rings = 6; m.mesh = cy; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var s := ShaderMaterial.new(); s.shader = load("res://shaders/tornado.gdshader"); s.set_shader_parameter("ruido", Fx.ruido); s.set_shader_parameter("color", col.lerp(Color("ffe08a"), 0.2 * i)); s.set_shader_parameter("semilla", 0.31 * i); s.set_shader_parameter("alto", cy.height); s.render_priority = 2 + i; m.material_override = s; m.position.y = cy.height / 2.0; n.add_child(m); capas.append(m)
	var l := OmniLight3D.new(); l.light_color = col; l.light_energy = 4.0; l.omni_range = 11.0; l.position.y = 2.5; n.add_child(l); n.global_position.y = juego.mundo.suelo(n.global_position); n.reset_physics_interpolation(); n.scale = Vector3(0.2, 0.05, 0.2); n.create_tween().tween_property(n, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); Sfx.en("explosion", n.global_position, 2.0, 1.2); Sfx.en("fuego", n.global_position, 6.0, 0.8); Fx.sacudir(0.7); Fx.anillo(global_position, 6.0, col, 0.5)
	var t := 0.0; var tic := 0.0; var dt := 1.0 / Engine.physics_ticks_per_second
	while t < 2.6:
		await get_tree().physics_frame; if not is_instance_valid(n) or not is_inside_tree(): return
		if get_tree().paused: continue
		t += dt; tic -= dt; var p: Vector3 = juego.mundo.contener(n.global_position + d * 5.6 * dt, juego.isla, true, 1.5); p.y = juego.mundo.suelo(p); n.global_position = p; for i in 3: capas[i].rotation.y -= dt * (7.0 + 3.0 * i)
		if tic > 0.0: continue
		tic = 0.2; Fx.particulas("fuego", p + Vector3(randf_range(-1, 1), 0.4, randf_range(-1, 1)), Vector3.UP, col, 1.6); Sfx.en("llamas", p, -2.0, 0.7, 0.1, 0.1)
		for e in juego.enemigos.duplicate():
			if e.muerto or e is Enemigo and e.oculto: continue
			var v: Vector3 = p - e.global_position; v.y = 0; var q: float = v.length() - e.radio
			if q < 7.0 and e is Enemigo and e.rasgo == "" and not e.tipo in ["caja", "nido"]: e.impulso += v.normalized() * 3.2
			if q < 3.2: picar(e, x, Vector3.ZERO, col, "golpe", true, 0.0); if is_instance_valid(e) and not e.muerto: e.arder(x * 0.2)
	var f := n.global_position; Fx.anillo(f, 8.0, col, 0.6); Fx.particulas("fuego", f + Vector3(0, 1, 0), Vector3.UP, col, 2.2); Fx.sacudir(0.6); Sfx.en("explosion", f, 4.0, 0.9)
	for e in juego.enemigos.duplicate(): if not e.muerto and e.global_position.distance_to(f) < 4.5 + e.radio: var v: Vector3 = e.global_position - f; v.y = 0; picar(e, x * 2.5, v.normalized() * 9.0 + Vector3(0, 4, 0), col, "golpe", true, 0.0)
	var tw := n.create_tween(); tw.tween_property(n, "scale", Vector3(1.6, 0.02, 1.6), 0.25); tw.tween_callback(n.queue_free)

func picar(e, x: float, empuje: Vector3, col: Color, sonido := "golpe", ve := true, poder := 0.7) -> void:
	## A light hit, for things that hit many times a second: no freeze, little noise.
	if e.muerto or e is Enemigo and e.oculto: return
	var crit := randf() < 0.06 + Habilidades.pct("g3"); var k := 1.0 + (Habilidades.pct("g5") if "vida_max" in e and e.vida < e.vida_max * 0.33 else 0.0); x *= k * (1.4 if t_grito > 0.0 else 1.0) * (1.7 if crit else 1.0) * randf_range(0.92, 1.08) * (0.5 if e is Jefe or e is Mini else 1.0)
	if juego.bonos.has("calavera"): x = e.vida + 1.0 if e is Enemigo else x * 2.0; crit = true
	var p: Vector3 = e.global_position + Vector3(0, e.alto * 0.55 + (e.vuela if e is Enemigo else 0.0), 0); energia = minf(Partida.energia_max(), energia + poder * (1.0 + Habilidades.pct("h1")))
	if ve: racha += 1; t_racha = 2.6; juego.hud.racha(racha); Fx.particulas("chispa", p, -mira + Vector3(0, 0.6, 0), col, 0.6); Fx.numero(p + Vector3(randf_range(-0.4, 0.4), e.alto * 0.5, 0), x * (1.0 if sonido != "" else 2.0), crit)
	if sonido != "": Sfx.azar(sonido, 3, p, -9.0, 1.3)
	Fx.suave = true; e.recibir(x, empuje, false, crit); Fx.suave = false

func herir(e, mult: float, empuje: Vector3, fin: bool, cadena := true) -> void:
	if e is Enemigo and e.oculto: return
	if arma == "lanzallamas": mult *= 3.0      # its numbers are per lick of flame; a dive is a whole blow
	var crit := sed or randf() < (0.1 if not fin else 0.22) + Habilidades.pct("g3"); sed = false; var x := Partida.dano(arma) * mult * _pericia(e, fin) * randf_range(0.92, 1.08) * (1.7 if crit else 1.0); var col := Partida.color(arma); var n := Partida.nivel(arma); var letal: bool = juego.bonos.has("calavera")
	if letal: x = e.vida + 1.0 if e is Enemigo else x * 2.0; crit = true; col = Color("ff4d5e")
	var p: Vector3 = e.global_position + Vector3(0, e.alto * 0.55 + (e.vuela if e is Enemigo else 0.0), 0) - empuje.normalized() * e.radio * 0.6
	e.recibir(x, empuje, fin or arma == "martillo", crit)
	racha += 1; t_racha = 2.6; energia = minf(Partida.energia_max(), energia + (0.0 if estado in ["girar", "cine_aire"] else 4.0 if arma != "martillo" else 7.0) * (1.0 + Habilidades.pct("h1"))); juego.hud.racha(racha)
	Fx.particulas("chispa", p, empuje.normalized() + Vector3(0, 0.25, 0), col.lerp(Color("ffcf70"), 0.4), 1.3 if fin else 1.0); Fx.numero(e.global_position + Vector3(0, e.alto + 0.2, 0), x, crit)
	Sfx.azar("golpe", 3, p, 0.0 if not fin else 3.0, 0.85 if arma == "martillo" else 1.0)
	if arma != "ballesta" and estado == "atacar": var h := 0.085 if fin else 0.05; congelar(h); e.congelar(h)
	Fx.sacudir(0.34 if fin else 0.17); Fx.empujon(empuje.normalized() * (0.22 if fin else 0.1))
	if not is_instance_valid(e): return
	if e.muerto: return
	if n >= 4 or randf() < Habilidades.pct("h2"): e.arder(Partida.dano(arma) * 0.22)
	if e is Enemigo and randf() < Habilidades.pct("h3"): e.helar(2.2)
	if cadena and (n >= 5 or randf() < Habilidades.pct("h4")):
		var k := 0
		for o in juego.enemigos.duplicate():
			if o == e or o.muerto or o is Enemigo and o.oculto or k >= 2 or o.global_position.distance_to(e.global_position) > 6.0: continue
			k += 1; Fx.rayo(p, o.global_position + Vector3(0, 1.1, 0), col); Sfx.en("rayo", p, -4.0); o.recibir(x * 0.4, Vector3.ZERO, false, false)

func _impacto(radio: float, mult: float, k: float) -> void:
	if arma == "martillo": radio *= 1.0 + Habilidades.pct("t5")
	var p := global_position + mira * 1.9 * k; Fx.anillo(p, radio * 1.5, Partida.color(arma), 0.5); Fx.particulas("cascote", p, Vector3.UP, Color.WHITE, 0.8 * k); Fx.particulas("polvo", p, Vector3.UP, Color(0.93, 0.88, 0.8), 1.6); Fx.sacudir(0.5 * k); Sfx.en("golpe_pesado", p, 2.0); juego.rutas.romper(p, radio)
	for e in juego.enemigos.duplicate():
		if e.muerto or dados.has(e) or e is Enemigo and e.oculto: continue
		var v: Vector3 = e.global_position - p; v.y = 0
		if v.length() - e.radio < radio: dados[e] = true; herir(e, mult, v.normalized() * 10.0 + Vector3(0, 5, 0), true)

func _disparar() -> void:
	var p: Vector3 = mano.global_position + mira * 0.7; var n := 3 if Partida.nivel(arma) >= 5 else 1; if randf() < Habilidades.pct("a4"): n += 2
	Sfx.en("disparo", p); Fx.particulas("chispa", p, mira, Partida.color(arma), 0.7); Fx.empujon(-mira * 0.13); Fx.sacudir(0.1); impulso = -mira * 2.2
	if a_campana: juego.proyectil(p, (juego.mundo.islas[juego.isla].campana + Vector3(0, 2.5, 0) - p).normalized(), Partida.dano(arma), "virote", Partida.color(arma), 44.0); return
	for i in n: juego.proyectil(p, mira.rotated(Vector3.UP, (i - (n - 1) / 2.0) * 0.16), Partida.dano(arma), "virote", Partida.color(arma), 26.0)

func _especial() -> void:
	## The charged blow. Everything the reels taught, at once.
	var po := 1.0 + Habilidades.pct("h5"); especial_k = po; if Habilidades.rango("h8") > 0 and randf() < 0.34: energia = minf(Partida.energia_max(), energia + 50.0); Fx.texto(global_position + Vector3(0, 4.0, 0), "¡Eco!", 38, Color("d8b0ff"))
	cargado = false; _aura(false); dados = {}; Fx.fov_extra = 9.0; invul = maxf(invul, 0.5); buffer = 0.0; var c := Partida.color(arma); var e := objetivo(mira, 14.0)
	if e: var h: Vector3 = e.global_position - global_position; h.y = 0; girar_a(h)
	Fx.texto(global_position + Vector3(0, 3.1, 0), {"espada": "¡WHIRLSLASH!", "martillo": "¡MEGABONK!", "ballesta": "¡SKYPIERCER!", "lanzallamas": "¡FIRESTORM!"}[arma], 50, c.lightened(0.35), 0.9)
	match arma:
		"lanzallamas": anim("2H_Ranged_Shoot", 0.05, 1.6, true); estado = "herido"; reloj = 0.4; impulso = -mira * 5.0; _tornado(po)
		"ballesta":
			Sfx.en("explosion", global_position, 2.0, 1.5); Sfx.en("disparo", global_position, 6.0, 0.5); anim("1H_Ranged_Shoot", 0.05, 2.0, true); estado = "herido"; reloj = 0.45; impulso = -mira * 9.0; Fx.sacudir(0.8); Fx.empujon(-mira * 0.5); Fx.anillo(global_position + mira, 4.0, c, 0.4); juego.proyectil(global_position + Vector3(0, 1.1, 0) + mira, mira, Partida.dano(arma) * 7.0 * po, "lanza", c, 34.0)
			for i in 10: juego.proyectil(global_position + Vector3(0, 1.1, 0), mira.rotated(Vector3.UP, TAU * (i + 0.5) / 10.0), Partida.dano(arma) * 1.2 * po, "virote", c, 20.0)
		"martillo":
			invul = 1.1; aire = true; velocity.y = 13.5; impulso = mira * 6.0; Sfx.en("tajo_pesado", global_position, 3.0, 0.7); anim("2H_Melee_Attack_Chop", 0.05, 0.75, true); estado = "cine_aire"; escala = Vector3(0.75, 1.35, 0.75); await get_tree().create_timer(0.42, false).timeout
			if estado == "muerto": return
			velocity.y = -34.0; ap.speed_scale = 3.0
			while not is_on_floor(): await get_tree().physics_frame
			aire = false; _impacto(6.5, 3.4 * po, 0.6); Fx.anillo(global_position, 12.0, Color.WHITE, 0.7); Fx.anillo(global_position, 8.0, c, 0.55); Fx.sacudir(1.0); Fx.lento(0.25, 0.22); Sfx.en("explosion", global_position, 4.0, 0.9)
			for i in 8: Fx.particulas("cascote", global_position + Vector3(cos(i * 0.785), 0, sin(i * 0.785)) * 3.6)
			estado = "herido"; reloj = 0.3; escala = Vector3(1.4, 0.6, 1.4)
		_:
			estado = "girar"; reloj = 1.35; _giro_t = 0.0; _tic = 0.0; tajo.mesh = golpes.giro.malla; tajo.scale = Vector3.ONE * 1.45; tajo.material_override.set_shader_parameter("cola", 0.95); anim(GIRO, 0.08, 1.9); Sfx.en("giro", global_position, 4.0)
			for i in 6: juego.proyectil(global_position + Vector3(0, 1.1, 0), mira.rotated(Vector3.UP, TAU * i / 6.0), Partida.dano(arma) * 1.5 * po, "onda", c, 11.0)

func congelar(s: float) -> void: congelado = maxf(congelado, s); ap.active = false

func recibir(x: float, desde: Vector3, fuerza := 7.0) -> bool:
	if juego.bonos.has("escudo") and not estado in ["muerto", "cine"]:
		if invul <= 0.0: invul = 0.3; t_golpe = 0.0; var dg := desde - global_position; dg.y = 0.6; burbuja.material_override.set_shader_parameter("golpe", dg.normalized()); Fx.anillo(global_position, 3.0, Color("8fd8ff"), 0.35); Fx.particulas("chispa", global_position + Vector3(0, 1.1, 0) + dg.normalized() * 1.5, dg.normalized() + Vector3.UP * 0.3, Color("9fe8ff"), 1.1); Sfx.en("campo", global_position, 2.0); Fx.sacudir(0.22); Fx.empujon(-dg.normalized() * 0.12)
		return false
	if estado in ["muerto", "cine"] or invul > 0.0:
		if estado == "esquivar" and fantasma <= 0.0: fantasma = 1.0; Fx.texto(global_position + Vector3(0, 2.6, 0), "¡Esquivado!", 34, Color("9fe8ff")); energia = minf(Partida.energia_max(), energia + 12.0); Fx.lento(0.35, 0.16)
		return false
	if Habilidades.rango("t3") > 0 and t_bloqueo <= 0.0:
		t_bloqueo = Habilidades.valor("t3"); invul = 0.55; var de := (desde - global_position); de.y = 0; de = de.normalized(); Sfx.en("escudo", global_position, 5.0, 0.9); Fx.particulas("chispa", global_position + de * 0.8 + Vector3(0, 1.1, 0), de + Vector3.UP, Color("bfe0ff"), 1.5); Fx.texto(global_position + Vector3(0, 2.7, 0), "¡Bloqueado!", 40, Color("9fd0ff")); Fx.anillo(global_position, 2.6, Color("9fd0ff"), 0.3); Fx.sacudir(0.3); impulso = -de * 4.0; _espinas(desde); return false
	x *= 1.0 - Habilidades.pct("t2"); vida -= x; invul = 0.75; racha = 0; picado = false; var d := global_position - desde; d.y = 0; d = d.normalized(); Fx.flash(modelo, 0.1, juego.rojo); Fx.sacudir(0.55); Fx.empujon(d * 0.3); Sfx.en("dano", global_position, 2.0); juego.hud.golpe()
	Fx.numero(global_position + Vector3(0, 2.5, 0), x, false, Color("ff6b61")); tajo.visible = false
	_espinas(desde)
	if vida <= 0.0 and vida_extra:
		vida_extra = false; vida = Partida.vida_max() * 0.6; invul = 2.5; Fx.lento(0.25, 0.5); juego.hud.destello(0.6); Sfx.ui("mejora", 0.0, 0.8); Fx.anillo(global_position, 9.0, Color("9dffb0"), 0.8); Fx.particulas("magia", global_position + Vector3(0, 1, 0), Vector3.UP, Color("9dffb0"), 2.2); Fx.texto(global_position + Vector3(0, 3.0, 0), "¡Vida extra!", 48, Color("c8ffd4"), 1.0); juego.hud.estado_ronda()
	if vida <= 0.0 and Habilidades.rango("t6") > 0 and not aliento:
		aliento = true; vida = Partida.vida_max() * Habilidades.pct("t6"); invul = 2.2; Fx.lento(0.25, 0.5); juego.hud.destello(0.6); Sfx.ui("mejora", 0.0, 0.8); Fx.anillo(global_position, 8.0, Color("9fd0ff"), 0.8); Fx.particulas("magia", global_position + Vector3(0, 1, 0), Vector3.UP, Color("9fd0ff"), 2.2); Fx.texto(global_position + Vector3(0, 3.0, 0), "¡Segundo aliento!", 48, Color("bfe0ff"), 1.4); return true
	if vida <= 0.0:
		vida = 0.0; estado = "muerto"; anim("Death_A", 0.05, 0.8, true); ap.active = true; congelado = 0.0; Fx.lento(0.25, 0.7); juego.derrota()
	elif estado not in ["girar", "cine_aire"] and Habilidades.rango("t8") == 0: estado = "herido"; reloj = 0.32; anim("Hit_A", 0.05, 1.6, true); impulso = d * fuerza
	return true

# --- Skills ---------------------------------------------------------------------------------------
func _pericia(e, fin: bool) -> float:
	## Everything the skill map adds to a blow.
	var k := 1.0
	if arma == "ballesta": k += Habilidades.pct("a1") + (Habilidades.pct("a5") if e.global_position.distance_to(global_position) > 10.0 else 0.0)
	else: k += Habilidades.pct("g1") + (Habilidades.pct("t5") if arma == "martillo" else 0.0) + (Habilidades.pct("g6") if fin else 0.0)
	if "vida_max" in e and e.vida < e.vida_max * 0.33: k += Habilidades.pct("g5")
	return k * (1.4 if t_grito > 0.0 else 1.0)

func _espinas(desde: Vector3) -> void:
	if Habilidades.rango("t4") == 0: return
	for e in juego.enemigos.duplicate(): if is_instance_valid(e) and not e.muerto and e.global_position.distance_to(desde) < 1.6 + e.radio and e.global_position.distance_to(global_position) < 4.5: var v: Vector3 = (e.global_position - global_position).normalized(); Fx.particulas("chispa", e.global_position + Vector3(0, 1, 0), v, Color("9fd0ff"), 1.0); e.recibir(Partida.dano(arma) * Habilidades.pct("t4"), v * 3.0, false); return

func al_matar() -> void:
	if Habilidades.rango("g4") > 0 and estado != "muerto": vida = minf(Partida.vida_max(), vida + Habilidades.valor("g4"))
	if Habilidades.rango("g8") > 0: sed = true

func espera_hab() -> float: var a: String = Partida.d.activa; return Habilidades.ACTIVAS[a] - 2.0 * (Habilidades.rango(a) - 1) if a != "" else 1.0

func _habilidad() -> void:
	## R: the skill you chose on the map.
	var a: String = Partida.d.activa; ctl.habilidad = false
	if a == "" or Habilidades.rango(a) == 0 or juego.modo == "tutorial": return
	if t_hab > 0.0: Sfx.ui("ui_no", -8.0); return
	t_hab = espera_hab(); var r := Habilidades.rango(a); var c: Color = Habilidades.RAMAS[a[0]].color; escala = Vector3(1.25, 0.8, 1.25); Fx.texto(global_position + Vector3(0, 3.2, 0), "¡%s!" % String(Habilidades.N[a][0]), 46, c.lightened(0.35), 0.9); Fx.sacudir(0.5); Fx.anillo(global_position, 7.0, c, 0.55)
	match a:
		"g7": t_grito = Habilidades.valor(a); Sfx.en("rugido", global_position, 4.0, 1.5); Fx.particulas("magia", global_position + Vector3(0, 1.2, 0), Vector3.UP, c, 2.2); for e in juego.enemigos: if e is Enemigo and not e.muerto and e.global_position.distance_to(global_position) < 5.0: e.impulso = (e.global_position - global_position).normalized() * 9.0
		"t7": juego.bonos["escudo"] = maxf(float(juego.bonos.get("escudo", 0.0)), Habilidades.valor(a)); Sfx.en("campo", global_position, 4.0, 0.8)
		"h7": _nova(Habilidades.valor(a), 1.8 + 0.7 * r)
		"a7": _lluvia(int(Habilidades.valor(a)))

func _nova(radio: float, mult: float) -> void:
	Sfx.en("explosion", global_position, 5.0, 1.1); Sfx.en("fuego", global_position, 4.0, 1.4); Fx.anillo(global_position, radio * 1.5, Color("ff9a3a"), 0.6); Fx.sacudir(0.7); invul = maxf(invul, 0.4)
	for i in 7: var d := Vector3(cos(i * TAU / 7), 0, sin(i * TAU / 7)); Fx.particulas("fuego", global_position + d * radio * 0.55 + Vector3(0, 0.6, 0), d + Vector3.UP * 0.5, Color("ff8a2e"), 2.2)
	for e in juego.enemigos.duplicate():
		if not is_instance_valid(e) or e.muerto: continue
		var v: Vector3 = e.global_position - global_position; v.y = 0; if v.length() - e.radio > radio: continue
		herir(e, mult, v.normalized() * 11.0 + Vector3(0, 4, 0), true, false); if is_instance_valid(e) and not e.muerto: e.arder(Partida.dano(arma) * 0.35)

func _lluvia(n: int) -> void:
	var o := objetivo(mira, 18.0); var c: Vector3 = o.global_position if o else global_position + mira * 7.0; var y: float = juego.mundo.suelo(c); Fx.peligro(Vector3(c.x, y, c.z), 5.2, 1.9, Color("9dff8a")); Sfx.en("disparo", global_position, 5.0, 0.6)
	for i in n:
		var a := randf() * TAU; var q := Vector3(c.x, y, c.z) + Vector3(cos(a), 0, sin(a)) * 5.0 * sqrt(randf()); var m := Modelos.pieza("virote"); m.scale = Vector3.ONE * 1.7; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; juego.add_child(m); m.global_position = q + Vector3(0.8, 17, 0.8); m.rotation.x = PI / 2; m.reset_physics_interpolation(); m.visible = false
		var t := m.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS); t.tween_interval(0.25 + 1.5 * i / n); t.tween_callback(m.show); t.tween_property(m, "global_position", q, 0.24); t.tween_callback(_clava.bind(q)); t.tween_interval(0.35); t.tween_callback(m.queue_free)

func _clava(q: Vector3) -> void:
	Fx.particulas("chispa", q, Vector3.UP, Color("9dff8a"), 0.8); Sfx.en("golpe0", q, -8.0, 1.5, 0.1, 0.05)
	for e in juego.enemigos.duplicate(): if is_instance_valid(e) and not e.muerto and Vector2(e.global_position.x - q.x, e.global_position.z - q.z).length() < 1.5 + e.radio: herir(e, 0.75, Vector3(0, 2, 0), false, false)

func curar(x: float) -> void:
	vida = minf(Partida.vida_max(), vida + x); Fx.particulas("magia", global_position + Vector3(0, 1, 0), Vector3.UP, Color("7dffa0")); Fx.texto(global_position + Vector3(0, 2.6, 0), "+%d" % int(x), 44, Color("7dffa0")); Sfx.ui("cura", -4.0)
