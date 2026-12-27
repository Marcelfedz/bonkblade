class_name Mini
extends Jefe
## Mini bosses. One idea each, so no two fights are solved the same way:
## rattle hides behind his guards · clank blocks from the front until he runs into a wall · oso splits in two
## topo digs and overheats · arana comes in pairs, and the last one standing goes mad.
var cual := "rattle"
var nivel := 2                # Big Cuddles: 2 whole, 1 half
var modelo: Node3D
var ap: AnimationPlayer
var _anim := ""
var medidas := {}
var inmune := false
var guardias: Array = []
var burbuja: MeshInstance3D
var veces := 0
var bulto := 1.0
var esc := 2.0
var pz := {}
var hondo := 0.0              # how deep under the ground
var fase_p := 0.0
var rueda := 0.0
var patas: Array = []
var hermana: Mini
var bloquea := false
var piso_y := 0.0
var gesto := ""
var toque := 0                # blows taken while hiding among mirages
var anda_v := 0.0

func iniciar(g, id: String, niv := 2) -> void:
	juego = g; cual = id; nivel = niv; tipo = "mini"; var q: Dictionary = Partida.MINIS[id]; var k := pow(2.0, Partida.vuelta()); vida_max = float(q.vida) * k * (1.0 if niv == 2 else 0.36); vida = vida_max; dano = float(q.dano) * pow(1.35, Partida.vuelta()) * (1.0 if niv == 2 else 0.8); almas = int(float(q.almas) * Partida.mult_almas() * (1.0 if niv == 2 else 0.3)); tono = q.color; tramo = 5 if niv == 2 else 0
	esc = float(q.escala) * (1.0 if niv == 2 else 0.58); radio = float(q.radio) * (1.0 if niv == 2 else 0.6); alto = float(q.alto) * (1.0 if niv == 2 else 0.6)

func _ready() -> void:
	estado = "cine"; piso_y = global_position.y
	match cual:
		"rattle", "clank": _personaje()
		"oso": _oso()
		"topo": _topo()
		"arana": _arana()
		"gata": _gata()
		"pinza": _pinza()
	# The stock weapons were just dropped and are still in the tree for one frame: leave them out.
	mallas = modelo.find_children("*", "MeshInstance3D", true, false).filter(func(x): return not x.is_queued_for_deletion()); set_meta("mallas", mallas)

func _personaje() -> void:
	var rey := cual == "rattle"; modelo = Modelos.personaje("Skeleton_Warrior" if rey else "Knight"); modelo.name = "mini_" + cual; modelo.scale = Vector3.ONE * esc; add_child(modelo); ap = modelo.get_meta("ap")
	if rey: Modelos.tinte(modelo, Color(1.0, 0.86, 0.62))
	else: Modelos.maldito(modelo, "Knight", Color("2a2440"), Color("8fa08a"))
	for a in ["2H_Melee_Attack_Chop", "2H_Melee_Attack_Slice"]: medidas[a] = Modelos.medir(modelo, a, 1.6)
	mallas = modelo.get_meta("mallas"); var m := Modelos.mano(modelo); var w := Modelos.pieza("hacha_esq" if rey else "espada2"); w.scale = Vector3.ONE * (1.25 if rey else 1.1); m.add_child(w); mallas.append(w)
	if rey: var b := Modelos.hueso(modelo, "head"); var c := Modelos.pieza("cab_rey"); c.scale = Vector3.ONE * 0.92; b.add_child(c); mallas.append(c)
	else: var o := Modelos.mano(modelo, "l"); var e := Modelos.pieza("escudo"); e.scale = Vector3.ONE * 1.35; e.position.z = 0.2; o.add_child(e); mallas.append(e)
	burbuja = MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = alto * 0.62; s.height = alto * 1.24; burbuja.mesh = s; var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/escudo.gdshader"); sm.render_priority = 4; sm.set_shader_parameter("poder", 1.0); sm.set_shader_parameter("onda", 9.0); burbuja.material_override = sm; burbuja.position.y = alto * 0.45; burbuja.visible = false; burbuja.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(burbuja)

func _oso() -> void:
	modelo = Node3D.new(); modelo.scale = Vector3.ONE * esc; add_child(modelo); pz.raiz = _nodo(modelo, Vector3.ZERO); pz.eje = _nodo(pz.raiz, Vector3(0, 0.95, 0)); var P: Dictionary = Enemigo.PARTES.osito
	for k in P: var n := _nodo(pz.eje, P[k][1] - Vector3(0, 0.95, 0)); pz[k] = n; _parte(n, P[k][0])
	var l := _parte(pz.cuerpo, "llave", Vector3(0, 0.45, -0.5)); l.scale = Vector3.ONE * 1.3; pz.llave = l

func _topo() -> void:
	modelo = Node3D.new(); modelo.scale = Vector3.ONE * esc; add_child(modelo); pz.raiz = _nodo(modelo, Vector3.ZERO); pz.cuerpo = _nodo(pz.raiz, Vector3(0, 1.0, 0)); _parte(pz.cuerpo, "dr2_cuerpo"); pz.cab = _nodo(pz.cuerpo, Vector3(0, 1.05, 0.12)); _parte(pz.cab, "dr2_cabeza")
	for s in [-1.0, 1.0]: var n := _nodo(pz.raiz, Vector3(0.62 * s, 0.85, 0)); _parte(n, "dr2_pierna"); pz["pD" if s < 0 else "pI"] = n
	pz.bD = _nodo(pz.cuerpo, Vector3(-0.98, 0.62, 0.1)); _parte(pz.bD, "dr2_hombro"); pz.broca = _nodo(pz.bD, Vector3(0, -0.35, 0.72)); _parte(pz.broca, "dr2_broca"); pz.bI = _nodo(pz.cuerpo, Vector3(0.98, 0.62, 0.1)); _parte(pz.bI, "dr2_garra"); luz = OmniLight3D.new(); luz.light_color = Color("ffd27a"); luz.omni_range = 9.0; luz.light_energy = 1.6; luz.position = Vector3(0, 2.6, 1.6); modelo.add_child(luz)

func _arana() -> void:
	modelo = Node3D.new(); modelo.scale = Vector3.ONE * esc; add_child(modelo); pz.raiz = _nodo(modelo, Vector3.ZERO); pz.cuerpo = _nodo(pz.raiz, Vector3(0, 0.95, 0)); _parte(pz.cuerpo, "ar_cuerpo_" + ("a" if hermana == null else "b")); pz.cab = _nodo(pz.cuerpo, Vector3(0, 0, 0.62)); _parte(pz.cab, "ar_cabeza")
	for s in [1.0, -1.0]:
		for i in 4: var n := _nodo(pz.cuerpo, Vector3(0.42 * s, 0.05, 0.42 - 0.28 * i)); n.rotation.y = (-0.75 + 0.5 * i) * s + (PI if s < 0 else 0.0); _parte(n, "ar_pata"); patas.append([n, n.rotation.y, s, i])

func _pinza() -> void:
	modelo = Node3D.new(); modelo.scale = Vector3.ONE * esc; add_child(modelo); pz.raiz = _nodo(modelo, Vector3.ZERO); pz.eje = _nodo(pz.raiz, Vector3(0, 1.0, 0)); pz.cuerpo = _nodo(pz.eje, Vector3(0, -0.2, 0.55)); _parte(pz.cuerpo, "cr_cuerpo"); pz.concha = _nodo(pz.eje, Vector3(0, -0.1, -0.55)); pz.concha.rotation.x = -0.3; _parte(pz.concha, "cr_concha")
	for s in [-1.0, 1.0]:
		var n := _nodo(pz.cuerpo, Vector3(0.85 * s, 0.05, 0.35)); _parte(n, "cr_pinza"); pz["bD" if s < 0 else "bI"] = n
		for i in 3: var q := _nodo(pz.eje, Vector3(0.62 * s, -0.25, 0.35 - 0.42 * i)); q.rotation.y = (-0.45 + 0.45 * i) * s + (PI if s < 0 else 0.0); _parte(q, "cr_pata"); patas.append([q, q.rotation.y, s, i])

func _gata() -> void:
	modelo = Node3D.new(); modelo.scale = Vector3.ONE * esc; add_child(modelo); pz.raiz = _nodo(modelo, Vector3.ZERO); pz.cuerpo = _nodo(pz.raiz, Vector3(0, 1.0, 0)); _parte(pz.cuerpo, "gt_cuerpo"); pz.cab = _nodo(pz.cuerpo, Vector3(0, 0.52, 0.92)); _parte(pz.cab, "gt_cabeza"); pz.cola = _nodo(pz.cuerpo, Vector3(0, 0.15, -0.86)); pz.cola.rotation.y = PI; _parte(pz.cola, "gt_cola").rotation.y = PI
	for q in [["bD", -0.27, 0.5], ["bI", 0.27, 0.5], ["pD", -0.28, -0.52], ["pI", 0.28, -0.52]]: var n := _nodo(pz.cuerpo, Vector3(q[1], -0.05, q[2])); _parte(n, "gt_pata"); pz[q[0]] = n
	pz.cascabel = _nodo(pz.cuerpo, Vector3(0, 0.02, 1.08)); _parte(pz.cascabel, "gt_cascabel"); luz = OmniLight3D.new(); luz.light_color = Color("7dffc0"); luz.omni_range = 8.0; luz.light_energy = 1.4; luz.position = Vector3(0, 1.2, 1.6); modelo.add_child(luz)

func anim(n: String, v := 1.0, re := false, mezcla := 0.12) -> void:
	if ap == null: return
	if _anim == n and not re and ap.is_playing(): ap.speed_scale = v; return
	_anim = n; ap.speed_scale = v
	if re: ap.stop(true)
	ap.play(n, mezcla)

func _golpe_anim(n: String, tarda: float) -> void:
	## Winds up slowly so the blade lands exactly when the red circle fills.
	anim(n, maxf(0.1, float(medidas[n].pico) / tarda), true, 0.08)

func presentarse() -> void:
	Sfx.en({"rattle": "rugido", "clank": "cadenas", "oso": "muelle", "topo": "temblor", "arana": "hechizo", "gata": "rugido", "pinza": "cadenas"}[cual], global_position + Vector3(0, 2, 0), 8.0, 0.75); Fx.sacudir(0.8)
	match cual:
		"rattle": anim("Taunt", 1.0, true)
		"clank": anim("Cheer", 0.8, true)
	for i in 2: get_tree().create_timer(0.25 * i).timeout.connect(func(): if is_inside_tree(): Fx.anillo(global_position, 9.0, tono, 0.7))

# --- Damage -----------------------------------------------------------------------------------------
func recibir(x: float, e: Vector3, fuerte: bool, _crit := false, dot := false) -> void:
	if senuelo: _desvanece(); return
	if muerto or estado == "cine": return
	var cerca := global_position + Vector3(0, alto * 0.6, 0)
	if inmune or hondo > 0.5:
		if not dot: Sfx.en("campo", cerca, 0.0, 0.9); Fx.texto(cerca + Vector3(0, 1.4, 0), "¡Acaba con sus guardianes!" if inmune else "¡Bajo tierra!", 34, Color("bfe6ff"), 0.8); if burbuja: burbuja.material_override.set_shader_parameter("onda", 0.0); burbuja.material_override.set_shader_parameter("golpe", Vector3(-e.x, 0.4, -e.z).normalized())
		return
	if cual == "pinza" and debil == 1.0 and not dot:
		# The shell stops nearly everything, except a hero falling on top of it.
		if juego.jugador.golpe_caida: _parte_concha(); return
		x *= 0.35 if fuerte else 0.16; Sfx.en("escudo", cerca, 0.0, 0.7, 0.1, 0.08); Fx.particulas("chispa", cerca, Vector3.UP, Color("ffd8a0"), 1.0); if fmod(reloj, 2.5) < 0.5: Fx.texto(cerca + Vector3(0, 2.2, 0), "¡Salta y cáele encima!", 36, Color("ffe08a"), 1.0)
	if bloquea and not dot and mira.dot(Vector3(e.x, 0, e.z).normalized()) < -0.15 and e.length() > 0.1:
		x *= 0.3 if fuerte else 0.1; Sfx.en("escudo", cerca, 2.0, 0.85); Fx.particulas("chispa", cerca + mira * radio, mira + Vector3.UP, Color("cfe0ff"), 1.3); Fx.texto(cerca + Vector3(0, 1.6, 0), "¡Bloqueado!", 34, Color("cfe0ff")); if estado == "va": anim("Block_Hit", 1.4, true)
	if estado == "espejo": toque += 1
	vida -= x * debil; Fx.flash(self, 0.05); if debil == 1.0: bulto = minf(bulto, 0.93)
	if dot: Fx.numero(global_position + Vector3(0, alto, 0), x, false, Color("ff9a4a"))
	juego.barra_mini()
	if vida <= 0.0: _morir(); return
	while tramo > 0 and vida / vida_max < (tramo - 1) / 5.0: tramo -= 1; juego.soltar_almas(cerca, int(5 * Partida.mult_almas())); juego.soltar_monedas(cerca, 2 + int(Partida.d.mundo))
	if cual == "rattle" and estado != "guardia" and (veces == 0 and vida < vida_max * 0.68 or veces == 1 and vida < vida_max * 0.34): veces += 1; _llama_guardia()
	if fase == 1 and cual != "arana" and vida < vida_max * 0.5: fase = 2

func _morir() -> void:
	muerto = true; estado = "muere"; ataque_id += 1; if ap: ap.active = false
	_quita_senuelos()
	if burbuja: burbuja.visible = false
	if hermana and is_instance_valid(hermana) and not hermana.muerto: hermana.enfurecer()
	juego.mini_cae(self)

func enfurecer() -> void:
	fase = 2; ataque_id += 1; estado = "ataque"; hondo = 0.0; tono = Color("ff5a5a"); Sfx.en("rugido", global_position, 6.0, 1.7); Fx.anillo(global_position, 9.0, tono, 0.7); Fx.sacudir(0.6); Fx.texto(global_position + Vector3(0, alto + 1.4, 0), "¡Furiosa!", 48, tono, 1.4); vida = minf(vida_max, vida + vida_max * 0.2); juego.barra_mini(); var id := ataque_id; await _t(0.8); if _sigue(id): _acaba(0.2)

func reventar() -> void:
	## The body flies apart. Big Cuddles leaves two halves behind.
	var p := global_position + Vector3(0, alto * 0.45, 0); Fx.flash(self, 0.4); Sfx.en("explosion", p, 4.0, 0.9); Fx.sacudir(0.7)
	for i in 3: Fx.anillo(global_position, 5.0 + 3.0 * i, tono.lightened(0.2), 0.5 + 0.15 * i)
	for i in 4: var q := p + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * radio; Fx.particulas("confeti" if cual == "oso" else "hueso" if cual == "rattle" else "cascote", q, Vector3.UP, Color.WHITE, 1.7); Fx.particulas("magia", q, Vector3.UP, tono, 2.0)
	Fx.particulas("polvo", global_position, Vector3.UP, Color(0.95, 0.92, 0.88), 2.2); juego.soltar_almas(p, almas); juego.soltar_monedas(p, int(18 + 14 * int(Partida.d.mundo)) if nivel == 2 else 6)
	var t := create_tween(); t.tween_property(modelo, "scale", modelo.scale * Vector3(1.25, 1.2, 1.25), 0.09); t.tween_property(modelo, "scale", Vector3.ONE * 0.01, 0.1); t.tween_callback(queue_free)

# --- Every frame ------------------------------------------------------------------------------------
func _posar(dt: float) -> void:
	if modelo == null: return
	bulto = lerpf(bulto, 1.0, 1.0 - exp(-12.0 * dt)); if not muerto: modelo.scale = Vector3(2.0 - bulto, bulto, 2.0 - bulto) * esc
	if burbuja and burbuja.visible: burbuja.material_override.set_shader_parameter("onda", float(burbuja.material_override.get_shader_parameter("onda")) + dt)
	var k := 1.0 - exp(-14.0 * dt); var av := gesto
	match cual:
		"oso":
			var paso := sin(fase_p); var anda := anda_v; pz.eje.rotation.x = rueda if rueda != 0.0 else lerpf(pz.eje.rotation.x, {"carga": -0.45, "vuela": 1.2, "corre": 0.35}.get(av, 0.0), k); pz.raiz.rotation.z = paso * 0.13 * anda
			var b: float = {"carga": -2.7, "vuela": -2.9, "corre": -1.5}.get(av, -0.4 - paso * 0.6 * anda); pz.bD.rotation.x = lerpf(pz.bD.rotation.x, b, k); pz.bI.rotation.x = lerpf(pz.bI.rotation.x, b if av != "" else -0.4 + paso * 0.6 * anda, k); var ab := 0.9 if av == "corre" else 0.25; pz.bD.rotation.z = lerpf(pz.bD.rotation.z, -ab, k); pz.bI.rotation.z = lerpf(pz.bI.rotation.z, ab, k); pz.pD.rotation.x = paso * 0.8 * anda; pz.pI.rotation.x = -paso * 0.8 * anda; pz.llave.rotation.z += dt * 4.0
		"topo":
			modelo.position.y = -hondo * alto * 1.15; var paso := sin(fase_p) * anda_v; pz.pD.rotation.x = paso * 0.6; pz.pI.rotation.x = -paso * 0.6; pz.broca.rotation.z += dt * (34.0 if av != "" else 5.0); pz.cuerpo.rotation.x = lerpf(pz.cuerpo.rotation.x, {"taladra": 0.35, "lanza": -0.3, "cala": 1.1, "roto": 0.55}.get(av, 0.0) + 0.04 * sin(reloj * 24.0) * float(av == "taladra"), k); pz.bD.rotation.x = lerpf(pz.bD.rotation.x, {"taladra": -0.35, "cala": 0.6, "roto": 0.7}.get(av, 0.1), k); pz.bI.rotation.x = lerpf(pz.bI.rotation.x, {"lanza": -2.6, "roto": 0.6}.get(av, 0.1 - paso * 0.4), k); pz.cab.rotation.z = 0.3 * sin(reloj * 9.0) if av == "roto" else 0.0
			if av == "roto" and fmod(reloj, 0.16) < dt: Fx.particulas("polvo", global_position + Vector3(0, alto, 0), Vector3.UP, Color(0.9, 0.9, 0.95), 1.4)
		"pinza":
			var anda := anda_v; pz.eje.rotation.x = rueda if rueda != 0.0 else lerpf(pz.eje.rotation.x, {"carga": -0.18, "roto": PI}.get(av, 0.0), k); pz.eje.position.y = lerpf(pz.eje.position.y, 1.25 if rueda != 0.0 else 1.55 if av == "roto" else 1.0 + 0.05 * sin(reloj * 3.0), k); pz.cuerpo.scale = pz.cuerpo.scale.lerp(Vector3.ONE * (0.35 if rueda != 0.0 else 1.0), k)
			var pa: float = {"carga": -1.5, "pega": 0.55, "roto": -0.6 + 0.5 * sin(reloj * 14.0)}.get(av, -0.25 + 0.12 * sin(reloj * 2.4)); pz.bD.rotation = Vector3(lerpf(pz.bD.rotation.x, pa, k), 0.35, 0); pz.bI.rotation = Vector3(lerpf(pz.bI.rotation.x, pa, k), -0.35, 0)
			for q in patas: var f: float = fase_p * 1.8 + q[3] * 2.1 + (PI if q[2] > 0 else 0.0); q[0].rotation.y = q[1] + sin(f) * 0.3 * anda; q[0].rotation.z = maxf(0.0, cos(f)) * 0.35 * anda + (0.5 * sin(reloj * 17.0 + q[3]) if av == "roto" else 0.0); q[0].visible = rueda == 0.0
		"gata":
			var g := fase_p * (1.0 if anda_v < 2.0 else 1.5); var z := minf(1.0, anda_v); var sal := av == "salta"; var ag := av == "agacha"; var za := av == "zarpa"
			for q in [["bD", 0.0], ["bI", PI], ["pD", PI], ["pI", 0.0]]: var de: bool = q[0][0] == "b"; pz[q[0]].rotation.x = lerpf(pz[q[0]].rotation.x, (-1.2 if de else 1.1) if sal else (-0.5 if de else 0.5) if ag else (-1.9 if de and q[0] == ("bD" if veces % 2 == 0 else "bI") and za else sin(g + q[1]) * 0.6 * z), k)
			pz.cuerpo.position.y = lerpf(pz.cuerpo.position.y, 0.66 if ag else 1.0, k); pz.cuerpo.rotation.x = lerpf(pz.cuerpo.rotation.x, -0.3 if sal or za else 0.12 if ag else 0.0, k); pz.cab.rotation = Vector3(0.1 * sin(reloj * 1.7), 0.3 * sin(reloj * 0.9) * float(estado == "cine"), 0.12 * sin(reloj * 1.3)); pz.cola.rotation = Vector3(0.25 * sin(reloj * 2.2), PI + 0.5 * sin(reloj * 1.7), 0); pz.cascabel.rotation.z = 0.5 * sin(reloj * 7.0) * z; pz.cascabel.visible = not senuelo; luz.visible = not senuelo
		"arana":
			var anda := anda_v; pz.cuerpo.position.y = lerpf(pz.cuerpo.position.y, {"agacha": 0.55, "salta": 1.1, "alza": 1.35}.get(av, 0.95) + 0.04 * sin(reloj * 3.0), k); pz.cuerpo.rotation.x = lerpf(pz.cuerpo.rotation.x, {"agacha": 0.15, "alza": -0.55}.get(av, 0.0), k)
			for q in patas: var f: float = fase_p * 1.5 + q[3] * PI + (PI if q[2] > 0 else 0.0); q[0].rotation.y = q[1] + sin(f) * 0.28 * anda; q[0].rotation.z = maxf(0.0, cos(f)) * 0.35 * anda + ({"salta": 0.6, "agacha": 0.25}.get(av, 0.0) as float) + (0.8 + 0.2 * sin(reloj * 18.0) if av == "alza" and q[3] == 0 else 0.0)

func _anda_a(v: Vector3, vel: float, dt: float) -> void:
	var p: Vector3 = juego.mundo.contener(global_position + v * vel * dt, juego.isla, true, radio * 0.8); var y: float = juego.mundo.suelo(p); if absf(y - piso_y) < 1.0: p.y = lerpf(global_position.y, y, 1.0 - exp(-10.0 * dt))
	global_position = p; fase_p += dt * vel * 2.6 / maxf(1.0, esc * 0.6)

func _pensar(dt: float, v: Vector3, d: float) -> void:
	var h: Jugador = juego.jugador; for m in guardias.duplicate(): if not is_instance_valid(m) or m.muerto: guardias.erase(m)
	if estado == "guardia" and guardias.is_empty(): _cae_guardia()
	if estado != "va": return
	gesto = ""; anda_v = 0.0; espera -= dt; bloquea = cual == "clank"; var n := v.normalized() if d > 0.1 else mira
	# The knight turns slowly: his back is a way in.
	mira = mira.slerp(n, 1.0 - exp(-(1.5 if cual == "clank" else 7.0) * dt)).normalized() if mira.dot(n) > -0.99 else mira.rotated(Vector3.UP, 0.05)
	if h.estado == "muerto": anim("Taunt" if cual == "rattle" else "Cheer"); return
	var cerca: float = {"rattle": 3.6, "clank": 3.6, "oso": 3.4, "topo": 5.0, "arana": 6.5, "gata": 5.5, "pinza": 5.0}[cual]; var vel: float = {"rattle": 2.7, "clank": 2.4, "oso": 2.8 if nivel == 2 else 3.7, "topo": 2.6, "arana": 4.4, "gata": 5.6, "pinza": 2.9}[cual] * (1.0 if fase == 1 else 1.25)
	if cual == "arana": var tg := Vector3(-n.z, 0, n.x) * (1.0 if hermana == null or get_instance_id() % 2 == 0 else -1.0); _anda_a((tg + n * clampf(d - cerca, -1.0, 1.0)).normalized(), vel, dt); anda_v = 1.0
	elif d > cerca: _anda_a(mira, vel, dt); anda_v = 1.0; anim("Running_A" if cual == "clank" else "Walking_D_Skeletons", 0.8)
	else: anim("Blocking" if cual == "clank" else "Idle_Combat", 0.8)
	if anda_v > 0.0 and cual in ["oso", "topo", "rattle"] and fmod(fase_p, PI) < dt * 4.0: Sfx.en("golpe_pesado", global_position, -14.0, 0.9, 0.05, 0.25)
	if espera > 0.0: return
	if cual == "arana" and fase == 1 and hermana and is_instance_valid(hermana) and hermana.estado == "ataque" and randf() < 0.97: return      # they take turns
	var op: Array = {"rattle": ["tajo", "molinete", "brinco"] if d < 7.0 else ["brinco", "molinete"], "clank": ["tajo", "barre", "carga"] if d < 5.0 else ["carga"], "oso": ["panzazo", "achucha", "rueda"] if nivel == 2 else ["panzazo", "achucha"], "topo": ["excava", "taladra", "dinamita"], "arana": ["brinco", "hilo", "puas"], "gata": ["zarpazo", "brinco", "espejismo"] if d < 9.0 else ["brinco", "espejismo"], "pinza": ["pinzada", "canones", "rueda"] if d < 8.0 else ["canones", "rueda"]}[cual]
	if op.size() > 1: op.erase(ultimo)
	_empieza(op.pick_random())

func _gesto(g: String) -> void: gesto = g; anda_v = 0.0
func _roto(id: int, s: float, texto: String) -> void:
	## The opening every pattern leads to.
	debil = 1.7; bloquea = false; Fx.texto(global_position + Vector3(0, alto + 1.2, 0), texto, 42, Color("9dff8a"), 1.6); Sfx.en("bien", global_position, 4.0); var t0 := reloj
	while reloj - t0 < s:
		await get_tree().physics_frame
		if not _sigue(id): return
		if fmod(reloj, 0.4) < 0.017: Fx.particulas("magia", global_position + Vector3(0, alto + 0.3, 0), Vector3.UP, Color("ffe08a"), 1.0)
	if _sigue(id): _acaba(0.5)

func _vuela_hasta(q: Vector3, s: float, alza: float) -> void:
	var de := global_position; var t := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS); t.tween_method(func(k: float): global_position = de.lerp(q, k) + Vector3(0, sin(k * PI) * alza, 0), 0.0, 1.0, s); await t.finished

# --- King Rattlebone --------------------------------------------------------------------------------
func _tajo() -> void:
	var id := ataque_id
	for i in (1 if fase == 1 else 2):
		mira = _hacia().normalized(); var p := global_position + mira * 3.3; var s := 0.85 if i == 0 else 0.6; Fx.peligro(p, 3.0, s); Sfx.en("aviso", global_position, -5.0, 0.6); _golpe_anim("2H_Melee_Attack_Chop", s); await get_tree().create_timer(s, false, true).timeout
		if not _sigue(id): return
		ap.speed_scale = 1.0; _golpe(p, 3.0, 0.9); await _t(0.4)
		if not _sigue(id): return
	await _t(0.3); if _sigue(id): _acaba(0.8)

func _molinete() -> void:
	var id := ataque_id; Fx.peligro(global_position, 4.0, 0.9); Sfx.en("aviso", global_position, -4.0, 0.7); anim("2H_Melee_Idle"); await _t(0.9); if not _sigue(id): return
	anim("2H_Melee_Attack_Spinning", 1.4, true); var t0 := reloj; var tic := 0.0; Sfx.en("giro", global_position, 4.0, 0.7)
	while reloj - t0 < 2.6:
		await get_tree().physics_frame
		if not _sigue(id): return
		var dt := get_physics_process_delta_time(); tic -= dt; var v := _hacia(); _anda_a(v.normalized(), 4.4 if fase == 1 else 5.4, dt); if _alcanza(global_position, 3.4, 0.6, 13.0): tic = 0.5
		if fmod(reloj, 0.36) < dt: Sfx.en("tajo_pesado", global_position, -3.0, 0.8); Fx.particulas("polvo", global_position, Vector3.UP, tierra, 1.4)
	anim("Idle_Combat"); _roto(id, 1.6, "¡Mareado!")

func _llama_guardia() -> void:
	## Kneels under a dome until his three guards are gone.
	ataque_id += 1; estado = "guardia"; inmune = true; debil = 1.0; burbuja.visible = true; burbuja.scale = Vector3.ONE * 0.2; create_tween().tween_property(burbuja, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); anim("Spellcasting", 1.0, true); Sfx.en("rugido", global_position, 6.0, 0.9); Sfx.en("campo", global_position, 4.0, 0.7); Fx.sacudir(0.5); Fx.anillo(global_position, 10.0, Color("8fd8ff"), 0.7); juego.hud.rotulo("¡A mí la guardia!", "Acaba con sus guardianes para romper el escudo", 1.6)
	for i in 3 + veces: var a := i * TAU / (3 + veces); var e: Enemigo = juego.crear("guerrero" if i < veces else "esbirro", _suelo(global_position + Vector3(cos(a), 0, sin(a)) * 5.0) + Vector3(0, 0.1, 0), 2); guardias.append(e); Fx.rayo(global_position + Vector3(0, alto * 0.6, 0), e.global_position + Vector3(0, 1, 0), Color("8fd8ff"))

func _cae_guardia() -> void:
	inmune = false; estado = "ataque"; ataque_id += 1; burbuja.visible = false; Sfx.en("campo_roto", global_position, 6.0); Fx.particulas("chispa", global_position + Vector3(0, alto * 0.5, 0), Vector3.UP, Color("9fe8ff"), 2.2); Fx.anillo(global_position, 7.0, Color("8fd8ff"), 0.5); anim("Hit_B", 0.5, true); _roto(ataque_id, 2.8, "¡Escudo roto!")

func _brinco() -> void:
	## King and spiders share the leap.
	var id := ataque_id; var ar := cual in ["arana", "gata"]; var n := 1 if fase == 1 else (3 if ar else 2)
	for i in n:
		_gesto("agacha"); anim("2H_Melee_Idle"); mira = _hacia().normalized(); await _t(0.4)
		if not _sigue(id): return
		var q := _suelo(juego.jugador.global_position + juego.jugador.velocity * 0.15, radio); var s := 0.8 if fase == 1 else 0.66; var r := 2.8 if ar else 3.6; Fx.peligro(q, r, s); Sfx.en("tajo_pesado", global_position, 2.0, 0.7 if not ar else 1.3); _gesto("salta"); if ap: _golpe_anim("2H_Melee_Attack_Chop", s)
		await _vuela_hasta(q, s, 5.0)
		if not _sigue(id): return
		if ap: ap.speed_scale = 1.0
		_gesto("agacha"); bulto = 0.7; _golpe(q, r, 0.95); if not ar: _onda(q)
		await _t(0.35)
		if not _sigue(id): return
	await _t(0.4); if _sigue(id): _acaba(0.9)

# --- Sir Clankalot ----------------------------------------------------------------------------------
func _carga() -> void:
	## Runs to the wall. If nobody is in the way he hits it, and that is the only time his guard is down.
	var id := ataque_id; mira = _hacia().normalized(); rotation.y = atan2(mira.x, mira.z); anim("Blocking"); Sfx.en("aviso", global_position, -2.0, 0.5); var s := 1.0 if fase == 1 else 0.8; var fin: Vector3 = juego.mundo.contener(global_position + mira * 60.0, juego.isla, true, radio); var L := minf(global_position.distance_to(fin), 26.0 if juego.sup else 99.0)
	for i in int(L / 3.0) + 1: Fx.peligro(_suelo(global_position + mira * minf(L, 3.0 * i), 0.5), 1.9, s)
	await get_tree().create_timer(s, false, true).timeout; if not _sigue(id): return
	anim("Running_A", 2.0, true); Sfx.en("cadenas", global_position, 4.0, 1.5); var dio := false; var hecho := 0.0
	while hecho < L - 0.3:
		await get_tree().physics_frame
		if not _sigue(id): return
		var dt := get_physics_process_delta_time(); var antes := global_position; _anda_a(mira, 17.0, dt); hecho += maxf(0.05, antes.distance_to(global_position)); if fmod(reloj, 0.08) < dt: Fx.particulas("polvo", global_position, Vector3.UP, tierra, 1.4)
		if not dio and _alcanza(global_position + mira * 1.0, 2.2, 1.1, 18.0): dio = true
	Fx.sacudir(0.9); Fx.particulas("cascote", global_position + mira * radio + Vector3(0, 1.5, 0), -mira + Vector3.UP, Color.WHITE, 1.8); Sfx.en("golpe_pesado", global_position, 8.0, 0.7); Sfx.en("escudo", global_position, 6.0, 0.6); bulto = 0.75; anim("Hit_B", 0.35, true); _roto(id, 3.4 if fase == 1 else 2.8, "¡Estampado! Pégale")

func _barre() -> void:
	var id := ataque_id
	for i in (1 if fase == 1 else 2):
		mira = _hacia().normalized(); var s := 0.8 if i == 0 else 0.6; Fx.peligro(global_position, 4.6, s, Color("ff4438"), 1.3, atan2(mira.x, mira.z)); Sfx.en("aviso", global_position, -5.0, 0.8); _golpe_anim("2H_Melee_Attack_Slice", s); await get_tree().create_timer(s, false, true).timeout
		if not _sigue(id): return
		ap.speed_scale = 1.0; Sfx.en("tajo_pesado", global_position, 5.0, 0.8); Fx.sacudir(0.35); Fx.particulas("polvo", global_position + mira * 3.0, mira, tierra, 1.6); var v := _hacia(); if v.length() < 4.7 and mira.angle_to(v.normalized()) < 1.35: juego.jugador.recibir(dano * 0.85, global_position, 13.0)
		await _t(0.35)
		if not _sigue(id): return
	await _t(0.3); if _sigue(id): _acaba(0.7)

# --- Big Cuddles ------------------------------------------------------------------------------------
func _panzazo() -> void:
	var id := ataque_id; _gesto("carga"); bulto = 0.8; await _t(0.45); if not _sigue(id): return
	var q := _suelo(juego.jugador.global_position, radio); var r := 4.0 if nivel == 2 else 2.7; Fx.peligro(q, r, 0.85); Sfx.en("muelle", global_position, 5.0, 0.8 if nivel == 2 else 1.2); _gesto("vuela"); await _vuela_hasta(q, 0.85, 5.5); if not _sigue(id): return
	bulto = 0.55; _golpe(q, r, 1.0); Fx.particulas("confeti", q, Vector3.UP, Color.WHITE, 1.4); if nivel == 2: _onda(q)
	_roto(id, 1.3 if nivel == 2 else 0.8, "¡Panza arriba!")

func _achucha() -> void:
	## Runs with open arms.
	var id := ataque_id; _gesto("carga"); Sfx.en("risa", global_position, -2.0, 1.4); Fx.peligro(global_position, radio + 1.2, 0.7); await _t(0.7); if not _sigue(id): return
	var t0 := reloj; var vel := 6.6 if nivel == 2 else 7.6
	while reloj - t0 < 1.7:
		await get_tree().physics_frame
		if not _sigue(id): return
		_gesto("corre"); anda_v = 1.0; var dt := get_physics_process_delta_time(); mira = mira.slerp(_hacia().normalized(), 1.0 - exp(-2.2 * dt)).normalized(); _anda_a(mira, vel, dt); if _alcanza(global_position + mira * radio * 0.6, radio + 0.5, 0.9, 15.0): break
	_acaba(1.0)

func _rueda() -> void:
	## Curls up and bounces off the edges like a ball.
	var id := ataque_id; _gesto("carga"); Fx.texto(global_position + Vector3(0, alto + 1.0, 0), "¡A rodar!", 44, Color("ffd27a"), 1.0); await _t(0.7); if not _sigue(id): return
	var d := _hacia().normalized(); var t0 := reloj; Sfx.en("giro", global_position, 4.0, 0.8); rueda = 0.01
	while reloj - t0 < 4.0:
		await get_tree().physics_frame
		if not _sigue(id): rueda = 0.0; return
		var dt := get_physics_process_delta_time(); mira = d; rueda += dt * 11.0; var va := global_position + d * 12.5 * dt; var c: Vector3 = juego.mundo.contener(va, juego.isla, true, radio)
		if c.distance_to(va) > 0.02: d = (d.bounce((c - va).normalized()) * 0.75 + _hacia().normalized() * 0.45).normalized(); Sfx.en("golpe_pesado", c, 4.0, 1.1); Sfx.en("muelle", c, 2.0, 1.0); Fx.sacudir(0.35); bulto = 0.8
		_anda_a(d, 12.5, dt); _alcanza(global_position, radio + 0.6, 0.85, 16.0); if fmod(reloj, 0.1) < dt: Fx.particulas("polvo", global_position, Vector3.UP, tierra, 1.2)
	rueda = 0.0; if cual == "pinza": _gesto("roto")
	_roto(id, 1.8, "¡Mareado!")

# --- Foreman Drillbert ------------------------------------------------------------------------------
func _excava() -> void:
	## Dives, follows the hero as a moving mound and bursts out. The third time the engine overheats.
	var id := ataque_id
	for i in 3:
		_gesto("cala"); Sfx.en("temblor", global_position, 2.0, 1.4); var t0 := reloj
		while hondo < 1.0:
			await get_tree().physics_frame
			if not _sigue(id): return
			hondo = minf(1.0, (reloj - t0) / 0.5); if fmod(reloj, 0.1) < 0.017: Fx.particulas("cascote", global_position, Vector3.UP, Color.WHITE, 0.9)
		t0 = reloj; var dura := (1.5 if i == 0 else 1.0) * (1.0 if fase == 1 else 0.8)
		while reloj - t0 < dura:
			await get_tree().physics_frame
			if not _sigue(id): return
			var dt := get_physics_process_delta_time(); var v := _hacia(); if v.length() > 0.4: _anda_a(v.normalized(), minf(9.5, v.length() * 5.0), dt)
			if fmod(reloj, 0.07) < dt: Fx.particulas("polvo", global_position, Vector3.UP, Color(0.62, 0.5, 0.45), 1.4); Fx.sacudir(0.04)
		var p := global_position; Fx.peligro(p, 3.4, 0.5); Sfx.en("aviso", p, 0.0, 0.7); await get_tree().create_timer(0.5, false, true).timeout
		if not _sigue(id): return
		hondo = 0.0; _gesto("taladra"); bulto = 1.3; _golpe(p, 3.4, 1.0); var q := _suelo(p + _hacia().normalized() * 1.5, radio); await _vuela_hasta(q, 0.45, 3.0)
		if not _sigue(id): return
	_gesto("roto"); _roto(id, 3.0, "¡Sobrecalentado!")

func _taladra() -> void:
	var id := ataque_id; mira = _hacia().normalized(); _gesto("taladra"); Sfx.en("giro", global_position, 5.0, 0.6); for i in 4: Fx.peligro(_suelo(global_position + mira * (2.0 + 2.6 * i), 0.5), 1.8, 0.8)
	await _t(0.8); if not _sigue(id): return
	var t0 := reloj
	while reloj - t0 < 1.1:
		await get_tree().physics_frame
		if not _sigue(id): return
		var dt := get_physics_process_delta_time(); _anda_a(mira, 10.0, dt); _alcanza(global_position + mira * 2.0, 2.0, 0.9, 15.0); if fmod(reloj, 0.06) < dt: Fx.particulas("chispa", global_position + mira * 2.4 + Vector3(0, 1.0, 0), -mira + Vector3.UP, Color("ffd23a"), 1.2)
	_acaba(1.0)

func _dinamita() -> void:
	var id := ataque_id
	for i in (4 if fase == 1 else 7):
		_gesto("lanza" if i % 2 == 0 else ""); mira = _hacia().normalized(); juego.lanzar_bomba(global_position + Vector3(0, alto, 0), _suelo(juego.jugador.global_position + (juego.jugador.velocity * 0.6 if i % 2 == 0 else Vector3(randf_range(-4, 4), 0, randf_range(-4, 4)))), dano * 0.75, 1.05); Sfx.en("muelle", global_position, -6.0, 0.8); await _t(0.28)
		if not _sigue(id): return
	await _t(0.6); if _sigue(id): _acaba(0.8)

# --- Old Pinchbeard ---------------------------------------------------------------------------------
func _parte_concha() -> void:
	## Flipped on his back, legs in the air.
	ataque_id += 1; estado = "ataque"; rueda = 0.0; _gesto("roto"); Sfx.en("campo_roto", global_position, 6.0, 0.7); Sfx.en("golpe_pesado", global_position, 6.0, 1.0); Fx.particulas("cascote", global_position + Vector3(0, 3, 0), Vector3.UP, Color.WHITE, 1.6); Fx.anillo(global_position, 7.0, tono, 0.5); Fx.sacudir(0.7); juego.jugador.rebotar(12.0); _roto(ataque_id, 3.6 if fase == 1 else 3.0, "¡Panza arriba! Pégale")

func _pinzada() -> void:
	var id := ataque_id
	for i in (2 if fase == 1 else 3):
		mira = _hacia().normalized(); var l := mira.cross(Vector3.UP); var s := 0.85 if i == 0 else 0.6; _gesto("carga"); Sfx.en("aviso", global_position, -4.0, 0.7); var ps := [global_position + mira * 4.0 + l * 1.7, global_position + mira * 4.0 - l * 1.7]; for p in ps: Fx.peligro(p, 2.4, s)
		await get_tree().create_timer(s, false, true).timeout; if not _sigue(id): return
		_gesto("pega"); _golpe(ps[0], 2.4, 0.9); _golpe(ps[1], 2.4, 0.9); await _t(0.4); if not _sigue(id): return
	await _t(0.4); if _sigue(id): _acaba(0.9)

func _canones() -> void:
	## Six cannons, all round, twice.
	var id := ataque_id; _gesto("carga"); Fx.texto(global_position + Vector3(0, alto + 1.4, 0), "¡Fuego a discreción!", 40, Color("ffd8a0"), 1.0); Sfx.en("canones", global_position, 4.0, 0.7); await _t(0.7)
	for w in (2 if fase == 1 else 4):
		if not _sigue(id): return
		var a0 := randf() * TAU; bulto = 0.8; Sfx.en("explosion", global_position, 4.0, 1.3); Fx.sacudir(0.4)
		for i in 6: var d := Vector3(cos(a0 + i * TAU / 6), 0, sin(a0 + i * TAU / 6)); juego.lanzar_bomba(global_position + Vector3(0, 3.0, 0) + d * 2.0, _suelo(global_position + d * randf_range(5.0, 13.0), 1.0), dano * 0.7, 1.15); Fx.particulas("fuego", global_position + Vector3(0, 2.6, 0) + d * 2.4, d, Color("ffb04a"), 1.2)
		juego.lanzar_bomba(global_position + Vector3(0, 3.6, 0), _suelo(juego.jugador.global_position + juego.jugador.velocity * 0.5, 1.0), dano * 0.7, 1.0); await _t(0.75)
	await _t(0.5); if _sigue(id): _acaba(1.0)

# --- Cleocatra --------------------------------------------------------------------------------------
var senuelo := false          # a mirage: bursts at a touch
var senuelos: Array = []

func _desvanece() -> void:
	if muerto: return
	muerto = true; juego.enemigos.erase(self); var p := global_position + Vector3(0, 1.8, 0); Fx.particulas("polvo", p, Vector3.UP, Color(0.95, 0.82, 0.55), 2.4); Fx.particulas("magia", p, Vector3.UP, tono, 1.6); Sfx.en("deshincha", p, -6.0, 1.8); Fx.texto(p + Vector3(0, 1.6, 0), "¡Espejismo!", 34, Color("ffe8b0"), 0.8); queue_free()
func _quita_senuelos() -> void:
	for s in senuelos: if is_instance_valid(s) and not s.muerto: s._desvanece()
	senuelos = []

func _zarpazo() -> void:
	var id := ataque_id
	for i in (3 if fase == 1 else 5):
		veces = i; mira = _hacia().normalized(); var L := clampf(_hacia().length() - 1.6, 0.5, 4.5); var p := _suelo(global_position + mira * (L + 1.6), 0.6); var s := 0.55 if i == 0 else 0.4; _gesto("agacha"); Fx.peligro(p, 2.2, s); if i == 0: Sfx.en("aviso", global_position, -4.0, 1.2)
		await get_tree().create_timer(s - 0.12, false, true).timeout; if not _sigue(id): return
		_gesto("zarpa"); await _vuela_hasta(_suelo(global_position + mira * L, radio), 0.12, 0.5); if not _sigue(id): return
		Sfx.en("tajo_pesado", p, 2.0, 1.4); Fx.particulas("chispa", p + Vector3(0, 0.8, 0), mira + Vector3.UP * 0.3, tono, 1.4); Fx.anillo(p, 2.6, tono, 0.3); _alcanza(p, 2.2, 0.65, 9.0); await _t(0.14); if not _sigue(id): return
	await _t(0.5); if _sigue(id): _acaba(0.8)

func _espejismo() -> void:
	## Three cats, one bell. Hit the one that rings and she comes undone.
	var id := ataque_id; var c := global_position; Fx.particulas("polvo", c + Vector3(0, 1, 0), Vector3.UP, Color(0.95, 0.82, 0.55), 2.4); Sfx.en("hechizo", c, 4.0, 1.4); Fx.texto(c + Vector3(0, alto + 1.4, 0), "¿Cuál lleva el cascabel?", 40, tono, 1.6); var n := 3 if fase == 1 else 4
	for i in n - 1: var x := Mini.new(); x.iniciar(juego, "gata"); x.senuelo = true; x.position = c; juego.add_child(x); x.estado = "espejo"; juego.enemigos.append(x); senuelos.append(x); x.mira = mira
	var todos: Array = [self]; todos.append_array(senuelos); todos.shuffle(); var a0 := randf() * TAU; var t0 := reloj; estado = "espejo"; var h: Jugador = juego.jugador; var dura := 3.6; toque = 0
	while reloj - t0 < dura:
		await get_tree().physics_frame
		if not is_inside_tree() or muerto or id != ataque_id: return
		var u := reloj - t0; if fmod(u, 0.45) < 0.017: Sfx.en("moneda", global_position + Vector3(0, 2, 0), 2.0, 1.5, 0.05)
		for k in todos.size():
			var g = todos[k]; if not is_instance_valid(g) or g.muerto: continue      # untyped: a burst mirage is already gone
			var a: float = a0 + k * TAU / todos.size() + u * 1.15; var q: Vector3 = juego.mundo.contener(h.global_position + Vector3(cos(a), 0, sin(a)) * 6.6, juego.isla, true, 1.5); q.y = juego.mundo.suelo(q); var v: Vector3 = q - g.global_position; v.y = 0; g.mira = v.normalized() if v.length() > 0.3 else g.mira; g.rotation.y = lerp_angle(g.rotation.y, atan2(g.mira.x, g.mira.z), 0.2); g.anda_v = 1.0; g.gesto = ""; g.fase_p += 0.22; g.global_position = g.global_position.lerp(q, 0.09)
		if toque > 0: _quita_senuelos(); _gesto("agacha"); estado = "ataque"; anda_v = 0.0; Sfx.en("campo_roto", global_position, 4.0); _roto(id, 3.0, "¡Era esta!"); return
	# Nobody found her: they all pounce, one after another.
	estado = "ataque"
	for g in todos:
		if not is_instance_valid(g) or g.muerto: continue
		var q := _suelo(h.global_position + h.velocity * 0.15, 1.5); Fx.peligro(q, 2.6, 0.6); g.gesto = "salta"; g.mira = (q - g.global_position).normalized(); g.rotation.y = atan2(g.mira.x, g.mira.z); Sfx.en("tajo_pesado", g.global_position, 0.0, 1.3); g._vuela_hasta(q, 0.6, 4.0); await get_tree().create_timer(0.62, false, true).timeout; if not _sigue(id): return      # never wait on a mirage: it may burst in the air
		if is_instance_valid(g) and not g.muerto: _golpe(q, 2.6, 0.8 if g == self else 0.45); g.gesto = "agacha"
	_quita_senuelos(); await _t(0.4); if _sigue(id): _acaba(1.0)

# --- Itsy and Bitsy ---------------------------------------------------------------------------------
func _hilo() -> void:
	## Sticky shots: they slow you down.
	var id := ataque_id; _gesto("alza"); Sfx.en("hechizo", global_position, 2.0, 1.3); await _t(0.6)
	for i in (2 if fase == 1 else 4):
		if not _sigue(id): return
		var p := global_position + Vector3(0, 1.6, 0) + mira * 1.4; var d: Vector3 = (juego.jugador.global_position + Vector3(0, 1, 0) - p).normalized()
		for g in [-0.3, 0.0, 0.3]: juego.bola(p, d.rotated(Vector3.UP, g + 0.15 * (i % 2)), dano * 0.55, Color("e8f4ff")); juego.tiros[-1].frio = 1.4
		Sfx.en("onda", p, 0.0, 1.6); await _t(0.4)
	await _t(0.3); if _sigue(id): _acaba(0.9)

func _puas() -> void:
	var id := ataque_id; _gesto("agacha"); Fx.peligro(global_position, 2.4, 0.6); Sfx.en("aviso", global_position, -2.0, 1.2); await _t(0.6); if not _sigue(id): return
	_gesto("alza"); Sfx.en("golpe_pesado", global_position, 2.0, 1.3); var n := 6 if fase == 1 else 9; var g0 := randf() * TAU
	for i in n: for k in 5: _pua(global_position + Vector3(cos(g0 + i * TAU / n), 0, sin(g0 + i * TAU / n)) * (2.4 + 2.1 * k), 0.3 + 0.16 * k)
	await _t(1.1); if _sigue(id): _acaba(0.9)

func _pua(p: Vector3, tarda: float) -> void:
	if juego.mundo.contener(p, juego.isla, true, 0.5).distance_to(p) > 0.4: return
	p.y = juego.mundo.suelo(p); Fx.peligro(p, 1.15, tarda, tono); await get_tree().create_timer(tarda, false, true).timeout; if muerto or not is_inside_tree(): return
	var x := Modelos.pieza("pua"); juego.add_child(x); x.scale = Vector3(0.8, 0.75, 0.8); x.material_overlay = Fx._solido(tono, 0.7); x.material_overlay.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; x.material_overlay.albedo_color.a = 0.5; x.global_position = p - Vector3(0, 3.0, 0); x.rotation.y = randf() * TAU; x.reset_physics_interpolation(); Sfx.en("piedra2", p, 0.0, 1.7, 0.04); Fx.particulas("magia", p, Vector3.UP, tono)
	var t := x.create_tween(); t.tween_property(x, "global_position:y", p.y, 0.09); t.tween_interval(0.4); t.tween_property(x, "global_position:y", p.y - 3.2, 0.3); t.tween_callback(x.queue_free); _alcanza(p, 1.25, 0.7, 8.0, false)
