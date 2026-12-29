extends Node3D
## Rounds, camera, cutscenes, forge, input and the test bot.
var mundo: Mundo
var jugador: Jugador
var hud: Hud
var cam: Camera3D
var enemigos: Array = []
var isla := 0
var ronda := 0
var modo := "titulo"         # titulo, libre, ronda, cine, forja, muerto, pausa
var cola: Array = []
var t_sale := 0.0
var turnos: Array = []
var yaw := 0.0
var toque_k := 0              # last direction key, for the double tap
var toque_t := -1.0
var gatillo := false          # tests: holds the attack button
var huye := Vector3.ZERO      # tests: runs this way instead of reading the keys
var pitch := -0.42
var cam_pos := Vector3.ZERO
var cam_mira := Vector3.ZERO
var cine := {}
var almas_vivas: Array = []
var tiros: Array = []
var tocadas := 0
var sh_barra: Shader
var rojo: StandardMaterial3D
var aviso: StandardMaterial3D
var golem: Jefe
var sup: Superviviente          # survival run, if this is one
var aguanta := 0.0            # seconds left in a hold-out round
var t_vagon := 3.0
var vagones: Array = []
var minis: Array = []           # mini bosses on stage
var mini_total := 1.0
var herrero: Node3D
var martillo_h: Node3D
var expuesta: Node3D
var racha_alma := 0
var t_alma := 0.0
var args := {}
var bot := false
var bot_t := 0.0
var ruido_t := 0.0
var saltar := false
var fps_mal := 0.0
var t_total := 0.0
var bot_ini := {}
var id_partida := 0
var bonos := {}               # active pickups -> seconds left
var sueltos: Array = []
var sin_bono := 0
var charcos: Array = []
var hielo: StandardMaterial3D
var giro_menu := 0.0
var zoom_menu := 0.0
var racha_moneda := 0
var rutas: Rutas
var enigma: Enigma
var salas: Salas
var olas: Array = []            # waves crossing the room: {d, s}
var tutorial: Tutorial
var interludio := ""          # "llave" after zone 1, "parkour" after zone 2
var br: Array[int] = []
var br_k := 0
var br_t := 0.0
var caidas := 0
var abierto := 1.0
var bombas: Array = []
var cam_L := 8.2

func _ready() -> void:
	get_window().title = "Bonkblade"
	for a in OS.get_cmdline_user_args(): var p := a.trim_prefix("--").split("="); args[p[0]] = p[1] if p.size() > 1 else "1"
	if args.has("mundo") and not Partida.args_hechos: Partida.d.mundo = int(args.mundo) - 1
	if args.has("nivel"): Partida.d.super_nivel = args.nivel
	if args.has("super") and not Partida.args_hechos: Partida.entrar_super()
	bot = args.has("bot"); seed(int(args.get("semilla", "0"))) if args.has("semilla") else randomize()
	sh_barra = Shader.new(); sh_barra.code = "shader_type spatial; render_mode unshaded, depth_test_disabled, shadows_disabled, cull_disabled; uniform float v = 1.0; void vertex(){ MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); } void fragment(){ vec2 p = UV; vec2 q = abs(p - 0.5) * vec2(1.15, 0.13); float d = length(max(q - vec2(0.51, 0.0), 0.0)); if (d > 0.065) discard; float b = step(0.045, d); vec3 c = p.x < v ? mix(vec3(1.0,0.28,0.25), vec3(1.0,0.5,0.35), 1.0-p.y) : vec3(0.16,0.12,0.2); ALBEDO = mix(c, vec3(0.06,0.04,0.1), b); ALPHA = 0.95; }"
	rojo = Fx._solido(Color("ff3b30"), 1.4); aviso = Fx._solido(Color("ffc34d"), 1.5); hielo = Fx._solido(Color("9fe0ff"), 1.0); hielo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; hielo.albedo_color.a = 0.55
	mundo = Mundo.new(); add_child(mundo); jugador = Jugador.new(); jugador.juego = self; add_child(jugador); rutas = Rutas.new(); rutas.juego = self; add_child(rutas); salas = Salas.new(); salas.juego = self; add_child(salas); mundo.sala = salas; cam = Camera3D.new(); cam.fov = 62; cam.far = 600; cam.near = 0.15; add_child(cam); cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; hud = Hud.new(); hud.juego = self; add_child(hud)
	herrero = Modelos.personaje("Barbarian"); herrero.name = "herrero"; add_child(herrero); martillo_h = Modelos.pieza("martillo2"); martillo_h.scale = Vector3.ONE * 0.62; Modelos.mano(herrero).add_child(martillo_h); herrero.get_meta("ap").play("Idle")
	if not Partida.args_hechos: _aplica_args()
	colocar(); Fx.precalentar(Vector3(0, -8, 0)); _estados_iniciales()

func _aplica_args() -> void:
	Partida.args_hechos = true; 
	if args.has("isla"): Partida.d.isla = int(args.isla) - 1; Partida.d.ronda = 0
	if args.has("ronda"): Partida.d.ronda = int(args.ronda) - 1
	for k in ["espada", "martillo", "ballesta", "lanzallamas", "vida", "energia", "almas", "monedas", "bajas", "jefes", "mundo_max"]: if args.has(k): Partida.d[k] = int(args[k])
	if args.has("vuelta"): for i in Partida.d.vueltas.size(): Partida.d.vueltas[i] = int(args.vuelta)
	if args.has("arma"): Partida.d.arma = args.arma

func _estados_iniciales() -> void:
	if (bot or args.has("shots") or args.has("jugar")) and not args.has("menu") or Partida.directo: Partida.directo = false; empezar()
	elif args.has("alumno") and not args.has("repaso"): empezar()
	else: titulo()
	if args.has("repaso") and modo == "titulo" and not Partida.d.has("visto"): Partida.d.visto = 1; get_tree().create_timer(0.6).timeout.connect(func(): Partida.repaso = true; empezar())
	elif args.has("repaso") and modo == "titulo": print("[bot] BIEN repaso terminado: mundo=%d espada=%d" % [int(Partida.d.mundo) + 1, Partida.nivel("espada")]); get_tree().quit()
	if args.has("teclas"): _teclas()
	if args.has("cofres4"): _cofres4()
	if args.has("huecos"): _huecos()
	if args.has("prueba_hab"): _prueba_hab()
	if args.has("prueba_super"): _prueba_super()
	if args.has("prueba_campana"): _prueba_campana()
	if args.has("choques"): _choques()
	if args.has("nueva"): hud.menu.nueva = {"n": int(args.nueva), "arma": "ballesta", "heroe": "Rogue"}
	if args.has("pagina"): hud.menu.ir(args.pagina); if args.has("pest"): hud.menu._llena(args.pest)
	if args.has("look"): var q: PackedStringArray = args.look.split(","); var l: Dictionary = Partida.d.look; l.heroe = q[0]; l.ropa = int(q[1]); l.capa = int(q[2]); l.piel = int(q[3]); l.pelo = int(q[4]); l.cabeza = q[5]; l.espalda = q[6]; if q.size() > 7: l.traje = q[7]
	if args.has("look"): jugador.vestir()
	if args.has("bono"): for b in args.bono.split(","): activar_bono(b); soltar_bono(b, jugador.global_position + Vector3(randf_range(-4, 4), 0, -4))
	if args.has("mata"): get_tree().create_timer(16.0).timeout.connect(func(): if golem: golem.vida = 1.0; golem.recibir(99.0, Vector3.ZERO, true))
	if args.has("cargado"): jugador.energia = 100.0; get_tree().create_timer(0.8).timeout.connect(jugador._cargar)
	if args.has("tropa"): var nt := 0; modo = "ronda"; for t in args.tropa.split(","): crear(t, jugador.global_position + Vector3(-5.0 + 2.6 * nt, 0.2, -5.0 + 0.8 * (nt % 2))); nt += 1; jugador.invul = 99.0
	if args.has("portal"): mundo.abrir_portal(isla)
	if args.has("forja"): get_tree().create_timer(1.0).timeout.connect(func(): abrir_forja(); if args.forja != "1": _demo_forja(args.forja))
	if args.has("prueba_brote"): _prueba_brote()
	if args.has("prueba_caza"): _prueba_caza()
	if args.has("prueba_minigun"): _prueba_minigun()
	if args.has("ve_puertas"):
		# Stills of the gates: --ve_puertas=<zone>, before paying, while it opens and from inside.
		get_tree().create_timer(1.2).timeout.connect(func():
			var i := int(args.ve_puertas); var d := Puertas.dir(Puertas.ZONAS[i].puerta); jugador.invul = 9e9; var p := d * 16.0; p.y = mundo.suelo(p) + 0.3; jugador.global_position = p; jugador.girar_a(d); yaw = atan2(-d.x, -d.z); Partida.d.almas = 900; await get_tree().create_timer(3.0).timeout; sup.puertas.abre(i); await get_tree().create_timer(5.0).timeout; p = sup.puertas._sitio(i) - d * 6.0; p.y = mundo.suelo(p) + 0.3; jugador.global_position = p; var h: Vector3 = sup.puertas._sitio(i) - p; yaw = atan2(-h.x, -h.z); jugador.girar_a(h))
	if args.has("prueba_puertas"): _prueba_puertas()
	if args.has("prueba_llamas"): _prueba_llamas()
	if args.has("prueba_sala"): _prueba_sala()
	if args.has("muestra_tajo"): _muestra_tajo()
	if args.has("dios"): get_tree().create_timer(0.5).timeout.connect(func(): jugador.invul = 99999.0)
	if args.has("xp"): Partida.d.xp = int(args.xp)
	if args.has("hab"): for q in args.hab.split(","): var z: PackedStringArray = q.split(":"); Partida.d.hab[z[0]] = int(z[1]) if z.size() > 1 else 1; if Habilidades.ACTIVAS.has(z[0]): Partida.d.activa = z[0]
	if args.has("hab"): jugador.vida = Partida.vida_max()
	if args.has("arbol"): get_tree().create_timer(0.6).timeout.connect(func(): abrir_arbol(); hud.arbol.botones[args.arbol if args.arbol != "1" else "g1"].grab_focus())
	if args.has("vestidor"): get_tree().create_timer(1.0).timeout.connect(func(): abrir_forja(); abrir_vestidor())
	if args.has("puente"): get_tree().create_timer(1.0).timeout.connect(_puente)
	if args.has("abre"): rutas.abrir("llave", 0, true); rutas.abrir("parkour", mundo.pk, true); rutas.abrir("secreto", 1, true)
	if args.has("shots"): _capturas()

func _teclas() -> void:
	## Real input events through the whole interface.
	var tecla := func(k: int, s := 0.06) -> void:
		for on in [true, false]: var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = on; Input.parse_input_event(e); await get_tree().create_timer(s, true).timeout
	var raton := func(b: int) -> void:
		for on in [true, false]: var e := InputEventMouseButton.new(); e.button_index = b; e.pressed = on; Input.parse_input_event(e); await get_tree().process_frame
	var ok := func(n: String, x: bool) -> void: print("[bot] %s %s" % ["BIEN" if x else "MAL ", n])
	await get_tree().create_timer(0.6).timeout; ok.call("menu", modo == "titulo"); hud.menu.ir("personaje"); await get_tree().process_frame; hud.menu.pags.personaje.get_meta("listo").grab_focus(); await tecla.call(KEY_ENTER); ok.call("Listo vuelve al inicio", hud.menu.pagina == "inicio"); hud.menu.ir("mapas"); await tecla.call(KEY_ESCAPE); ok.call("Esc sale de mapas", hud.menu.pagina == "inicio"); hud.ajustes(true); await tecla.call(KEY_ESCAPE); ok.call("Esc sale de ajustes", not hud.p_pausa.visible and not get_tree().paused); await tecla.call(KEY_ENTER); await get_tree().create_timer(0.3).timeout; ok.call("empieza con Enter", modo == "libre")
	var p := jugador.global_position; await tecla.call(KEY_S, 0.5); ok.call("mover con S", jugador.global_position.distance_to(p) > 1.5)
	await raton.call(MOUSE_BUTTON_LEFT); await get_tree().physics_frame; await get_tree().physics_frame; ok.call("clic ataca", jugador.estado == "atacar"); await get_tree().create_timer(0.9).timeout
	await tecla.call(KEY_SHIFT, 0.03); ok.call("shift esquiva", jugador.estado == "esquivar"); await get_tree().create_timer(0.6).timeout; toque_k = 0; await tecla.call(KEY_W, 0.05); await get_tree().create_timer(0.45).timeout; await tecla.call(KEY_W, 0.05); ok.call("dos W lentas no esquivan", jugador.estado != "esquivar"); await get_tree().create_timer(0.4).timeout; await tecla.call(KEY_W, 0.05); await tecla.call(KEY_W, 0.05); ok.call("doble W esquiva", jugador.estado == "esquivar"); await get_tree().create_timer(0.6).timeout; var y0 := jugador.global_position.y; await tecla.call(KEY_SPACE, 0.12); ok.call("espacio salta", jugador.global_position.y > y0 + 1.0); await get_tree().create_timer(1.0).timeout; ok.call("aterriza", jugador.is_on_floor() and jugador.estado == "mover")
	Partida.d.martillo = 1; await tecla.call(KEY_2); ok.call("tecla 2 martillo", jugador.arma == "martillo"); jugador.energia = 100.0; await tecla.call(KEY_F); ok.call("F carga el golpe", jugador.cargado and jugador.energia <= 50.0); await get_tree().create_timer(0.5).timeout; await raton.call(MOUSE_BUTTON_LEFT); await get_tree().physics_frame; await get_tree().physics_frame; ok.call("el siguiente golpe es especial", not jugador.cargado and jugador.estado == "cine_aire"); await get_tree().create_timer(2.0).timeout; ok.call("vuelve al control", jugador.estado == "mover")
	# Legs: change hero twice (this used to lose the running loop) and run for a while.
	for q in ["Mage", "Knight"]: Partida.d.look.heroe = q; jugador.vestir(); await get_tree().create_timer(0.3).timeout
	jugador.global_position = mundo.islas[isla].c + Vector3(0, 0.5, 6); var ev := InputEventKey.new(); ev.physical_keycode = KEY_W; ev.keycode = KEY_W; ev.pressed = true; Input.parse_input_event(ev); await get_tree().create_timer(1.3).timeout; var s1 := jugador.ap.current_animation_position; await get_tree().create_timer(0.1).timeout; ok.call("corre sin bloquearse", jugador.ap.is_playing() and jugador.ap.current_animation_position != s1); ev = ev.duplicate(); ev.pressed = false; Input.parse_input_event(ev)
	await tecla.call(KEY_ESCAPE); ok.call("pausa", get_tree().paused and hud.p_pausa.visible); await tecla.call(KEY_ESCAPE); ok.call("sigue", not get_tree().paused)
	rutas.abrir("llave", 0, true); await get_tree().physics_frame; jugador.global_position = rutas.plats[3].casa + Vector3(0, 0.3, 0); await get_tree().create_timer(0.5).timeout; hud.pausa(true); var vb: Button = hud.p_pausa.get_meta("isla"); var se_ve := vb.visible; vb.pressed.emit(); await get_tree().create_timer(0.8).timeout; var lj: Vector3 = jugador.global_position - mundo.islas[0].c; ok.call("pausa: volver a la isla", se_ve and not get_tree().paused and not rutas.en_ruta and Vector2(lj.x, lj.z).length() < float(mundo.islas[0].R))
	jugador.global_position = mundo.islas[isla].forja + mundo.islas[isla].forja_dir * 3.0 + Vector3(0, 0.5, 0); await get_tree().create_timer(0.4).timeout; Partida.d.almas = 100; await tecla.call(KEY_E); ok.call("E abre forja", modo == "forja")
	await get_tree().create_timer(1.0).timeout; hud.filas.espada.grab_focus(); await tecla.call(KEY_ENTER); await get_tree().create_timer(1.8).timeout; ok.call("Enter forja la espada", Partida.nivel("espada") == 2 and int(Partida.d.almas) == 70); await tecla.call(KEY_ESCAPE); ok.call("Esc cierra forja", modo == "libre"); await tecla.call(KEY_E); await get_tree().create_timer(0.5).timeout; hud.p_forja.get_meta("Aspecto").pressed.emit(); await get_tree().create_timer(0.4).timeout; ok.call("el mercader abre el vestuario", modo == "vestidor" and hud.menu.visible and jugador.visible); hud.menu._probar("cabeza", "nada"); await tecla.call(KEY_ESCAPE); ok.call("Listo vuelve a la forja con la ropa puesta", modo == "forja" and Partida.d.look.cabeza == "nada" and not hud.menu.visible); await tecla.call(KEY_ESCAPE); ok.call("y de ahi al juego", modo == "libre" and not get_tree().paused); Partida.d.xp = Habilidades.xp_de(8); await tecla.call(KEY_H); await get_tree().create_timer(0.4).timeout; ok.call("H abre las habilidades", modo == "arbol" and hud.arbol.visible); hud.arbol.botones.t1.grab_focus(); await tecla.call(KEY_ENTER); ok.call("Enter aprende", Habilidades.rango("t1") == 1 and Habilidades.puntos() == 6); await tecla.call(KEY_ESCAPE); ok.call("Esc cierra las habilidades", modo == "libre" and jugador.estado == "mover" and not hud.arbol.visible); Partida.d.hab = {"t7": 1}; Partida.d.activa = "t7"; await tecla.call(KEY_R); ok.call("R usa la habilidad", bonos.has("escudo") and jugador.t_hab > 0.0); bonos.clear(); Partida.d.hab = {}; Partida.d.activa = ""
	Partida.d.ballesta = 1; await tecla.call(KEY_3); var bq: Vector3 = mundo.islas[isla].campana; var bd: Vector3 = (mundo.islas[isla].c - bq); bd.y = 0; jugador.global_position = bq + bd.normalized() * 15.0 + Vector3(0, 0.6, 0); yaw = atan2(bd.x, bd.z) + 0.2; await get_tree().create_timer(0.6).timeout; await raton.call(MOUSE_BUTTON_LEFT); await get_tree().create_timer(1.6).timeout; ok.call("la ballesta toca la campana a 15 m", modo == "ronda"); await get_tree().create_timer(3.0).timeout; ok.call("salen enemigos", enemigos.size() > 0)
	activar_bono("calavera"); var e0 = enemigos[0]; jugador.herir(e0, 0.01, Vector3(1, 0, 0), false); ok.call("calavera mata de un golpe", e0.muerto); activar_bono("escudo"); jugador.invul = 0.0; var v0 := jugador.vida; jugador.recibir(20.0, Vector3.ZERO); ok.call("escudo protege", jugador.vida == v0)
	activar_bono("doble"); var a0 := int(Partida.d.almas); soltar_almas(jugador.global_position + Vector3(0, 1, 0), 3); await get_tree().create_timer(1.6).timeout; ok.call("almas dobles", int(Partida.d.almas) >= a0 + 6); soltar_bono("furia", jugador.global_position); await get_tree().create_timer(0.4).timeout; ok.call("recoge del suelo", bonos.has("furia")); var m0 := int(Partida.d.monedas); soltar_monedas(jugador.global_position + Vector3(0, 1, 0), 5); await get_tree().create_timer(1.6).timeout; ok.call("monedas", int(Partida.d.monedas) > m0); var a1 := int(Partida.d.almas); bonos.clear(); for zi in 5: soltar_almas(jugador.global_position + Vector3(12.0 + 3.0 * zi, 1, 8), 4)
	activar_bono("iman"); await get_tree().create_timer(3.4).timeout; ok.call("el iman trae las almas de lejos", int(Partida.d.almas) >= a1 + 20); Partida.d.monedas = 600; ok.call("tienda cobra", Partida.comprar_ropa("cabeza", "pirata") and int(Partida.d.monedas) == 100 and not Partida.comprar_ropa("cabeza", "bufon")); bonos.clear()
	jugador.vida = 1.0; jugador.invul = 0.0; jugador.recibir(50.0, Vector3.ZERO); await get_tree().create_timer(2.6, true, false, true).timeout; ok.call("pantalla de derrota", hud.p_fin != null and hud.p_fin.visible); get_tree().quit()

func _choques() -> void:
	## Does any step, pillar or jump go through the scenery? --choques --jugar --mundo=N --abre
	await get_tree().create_timer(1.0).timeout; var caras: Array = []      # [name, body]
	for x in mundo.find_children("*", "MeshInstance3D", true, false) + rutas.get_children():
		if not x is MeshInstance3D or x.mesh == null or x in mundo.barreras or x in mundo.cabinas or x in mundo.vagones or x.material_override == mundo.nube_mat or x == mundo.noria: continue
		var dep: bool = x.get_parent() == rutas; var hito := false
		if dep: for k in ["arbol", "reloj", "aro_isla", "aro_cas", "aro_fer", "aro_min", "aro_pir", "aro_mar", "pato_g", "anillas"]: hito = hito or x.mesh == Fx.piezas.get(k)
		if dep and not hito or x.mesh.get_aabb().size.length() < 1.5: continue
		var cu := StaticBody3D.new(); cu.collision_layer = 1 << 8; cu.collision_mask = 0; x.add_child(cu); var cs := CollisionShape3D.new(); var sh := ConcavePolygonShape3D.new(); sh.backface_collision = true; sh.set_faces(x.mesh.get_faces()); cs.shape = sh; cu.add_child(cs); var nom := String(x.name); for k in Fx.piezas: if Fx.piezas[k] == x.mesh: nom = k
		cu.set_meta("n", nom)
	# Columns under the steps, one body each, tagged with the step they hold.
	for d in rutas.plats:
		if not d.has("columna"): continue
		var cu := StaticBody3D.new(); cu.collision_layer = 1 << 9; cu.collision_mask = 0; rutas.add_child(cu); var cs := CollisionShape3D.new(); var cy := CylinderShape3D.new(); var y0: float = d.columna; cy.radius = 0.95; cy.height = d.casa.y - 0.9 - y0; cs.shape = cy; cu.add_child(cs); cu.position = Vector3(d.casa.x, (d.casa.y - 0.9 + y0) / 2.0, d.casa.z); cu.set_meta("n", "columna%d" % rutas.plats.find(d))
	await get_tree().physics_frame; await get_tree().physics_frame; var es := get_world_3d().direct_space_state; var total := 0; var propia := [""]; var mira := func(forma: Shape3D, t: Transform3D) -> String:
		var q := PhysicsShapeQueryParameters3D.new(); q.shape = forma; q.transform = t; q.collision_mask = 3 << 8; var r := es.intersect_shape(q, 4); r = r.filter(func(z): return z.collider.has_meta("n") and z.collider.get_meta("n") != propia[0]); return "" if r.is_empty() else ",".join(r.map(func(z): return z.collider.get_meta("n")))
	var cap := CapsuleShape3D.new(); cap.radius = 0.4; cap.height = 1.9
	for i in rutas.plats.size():
		var d := rutas.plats[i]; if d.op.has("cab") or int(d.orden) > 0: continue
		propia[0] = "columna%d" % i; var malo: Array = []; var r: float = d.r; var cy := CylinderShape3D.new(); cy.radius = r * 0.92; cy.height = 0.5
		for k in (9 if d.mov.length() > 0.1 else 1):
			var c: Vector3 = d.casa + d.mov * (sin(k * TAU / 9.0) if d.mov.length() > 0.1 else 0.0); var pi: String
			if d.tipo == "viga": var bx := BoxShape3D.new(); bx.size = Vector3(5.0, 0.4, 0.8); pi = mira.call(bx, Transform3D(d.n.basis, c - Vector3(0, 0.3, 0)))
			else: pi = mira.call(cy, Transform3D(Basis(), c - Vector3(0, 0.35, 0)))
			if pi != "" and not "pieza:" + pi in malo: malo.append("pieza:" + pi)
			var so: String = mira.call(cap, Transform3D(Basis(), c + Vector3(0, 1.15, 0))); if so != "" and not "encima:" + so in malo: malo.append("encima:" + so)
		if d.op.has("orb"): for k in 16: var c: Vector3 = d.casa + Vector3(cos(k * TAU / 16), 0, sin(k * TAU / 16)) * float(d.op.orb[0]); var o: String = mira.call(cap, Transform3D(Basis(), c + Vector3(0, 1.1, 0))); if o != "" and not "orbita:" + o in malo: malo.append("orbita:" + o)
		if int(d.de) >= 0 and not rutas.plats[d.de].op.has("cab"):
			var a: Vector3 = rutas.plats[d.de].casa; for k in range(1, 12): var u := k / 12.0; var s: String = mira.call(cap, Transform3D(Basis(), a.lerp(d.casa, u) + Vector3(0, 1.1 + 1.7 * sin(u * PI), 0))); if s != "" and not "salto:" + s in malo: malo.append("salto:" + s)
		if not malo.is_empty(): total += 1; print("[bot] CHOCA %s %d %s en %s -> %s" % [d.cual, i, d.tipo, d.casa.snapped(Vector3.ONE), " ".join(malo)])
	for i in rutas.plats.size():
		var d := rutas.plats[i]; if not d.has("columna"): continue
		var cy := CylinderShape3D.new(); cy.radius = 0.9; cy.height = maxf(0.5, d.casa.y - 5.0 - float(d.columna)); propia[0] = "columna%d" % i; var s: String = mira.call(cy, Transform3D(Basis(), Vector3(d.casa.x, (d.casa.y - 1.6 + float(d.columna) + 3.4) / 2.0, d.casa.z))); if s != "": print("[bot] COLUMNA %d %s en %s -> %s" % [i, d.cual, d.casa.snapped(Vector3.ONE), s])
	# And the hero: run against the first column, and stand on the scenery.
	var col := -1; for i in rutas.plats.size(): if rutas.plats[i].has("columna") and rutas.plats[i].casa.y - float(rutas.plats[i].columna) > 5.0 and col < 0: col = i
	if col >= 0:
		var pc: Vector3 = rutas.plats[col].casa; modo = "libre"; interludio = rutas.plats[col].cual; isla = 0 if interludio == "llave" else mundo.pk; rutas.en_ruta = true; rutas.cp_i = col; rutas.cp = pc + Vector3(0, 0.3, 0); jugador.estado = "mover"; jugador.global_position = pc + Vector3(3.2, -2.6, 0); jugador.velocity = Vector3.ZERO; var minimo := 9.0
		for k in 20: jugador.velocity = Vector3(-9, 0, 0); jugador.ctl.mov = Vector3(-1, 0, 0); await get_tree().physics_frame; jugador.global_position.y = pc.y - 2.6; minimo = minf(minimo, Vector2(jugador.global_position.x - pc.x, jugador.global_position.z - pc.z).length())
		print("[bot] %s la columna para al heroe (llega a %.2f m del centro)" % ["BIEN" if minimo > 1.1 else "MAL ", minimo])
	print("[bot] choques mapa %d: %d pasos de %d" % [mundo.mapa + 1, total, rutas.plats.size()]); get_tree().quit()

func _prueba_campana() -> void:
	## Forty shots at the bell from everywhere, with jars and props in the way: --prueba_campana --jugar --ballesta=3 --arma=ballesta
	await get_tree().create_timer(1.0).timeout; var b: Vector3 = mundo.islas[isla].campana; var dio := 0; var fallos: Array = []
	for i in 40:
		rutas.adornar(isla); var a := i * TAU / 40.0; var p: Vector3 = mundo.contener(b + Vector3(cos(a), 0, sin(a)) * randf_range(7.0, 24.0), isla, true, 1.0); p.y = mundo.suelo(p) + 0.1; if p.distance_to(b) < 5.0: dio += 1; continue
		jugador.global_position = p; jugador.velocity = Vector3.ZERO; jugador.estado = "mover"; await get_tree().create_timer(0.25).timeout; var v := b - jugador.global_position; yaw = atan2(-v.x, -v.z) + randf_range(-0.3, 0.3); modo = "libre"; jugador.ctl.atacar = true; await get_tree().create_timer(1.5).timeout
		if modo == "ronda": dio += 1
		else: fallos.append("%s a %.0f m" % [p.snapped(Vector3.ONE), p.distance_to(b)])
		modo = "libre"; cola.clear(); for e in enemigos.duplicate(): enemigos.erase(e); e.queue_free()
		mundo.barrera(false, isla); tiros = tiros.filter(func(t): t.m.queue_free(); return false)
	print("[bot] %s campana a tiros: %d de 40 en %s %s" % ["BIEN" if dio == 40 else "MAL ", dio, Partida.islas()[isla].nombre, fallos]); get_tree().quit()

func _prueba_super() -> void:
	## A whole survival run through the interface, on test saves: --saves=prueba --prueba_super
	var ok := func(n: String, x: bool, v = "") -> void: print("[bot] %s %s %s" % ["BIEN" if x else "MAL ", n, v])
	var tecla := func(k: int) -> void:
		for on in [true, false]: var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = on; Input.parse_input_event(e); await get_tree().create_timer(0.06, true).timeout
	var paso: int = Partida.get_meta("paso", 0); await get_tree().create_timer(0.8).timeout
	if paso == 0:
		if Partida.base == "user://": print("[bot] MAL  hace falta --saves="); get_tree().quit(); return
		Partida.nueva(); Partida.d.tutorial = true; Partida.d.mundo = 1; Partida.d.mundo_max = 1; Partida.d.isla = 1; Partida.d.ronda = 2; Partida.d.espada = 4; Partida.d.almas = 5000; Partida.set_meta("paso", 1); hud.menu.b_super.pressed.emit(); await get_tree().create_timer(0.3).timeout; ok.call("se elige dificultad", hud.menu.pagina == "super" and hud.menu.niveles.size() == 3); hud.menu.niveles.dificil.pressed.emit(); return
	if paso == 2:
		ok.call("vuelve a la aventura donde estaba", modo == "titulo" and int(Partida.d.mundo) == 1 and int(Partida.d.isla) == 1 and int(Partida.d.ronda) == 2 and mundo.mapa == 1); ok.call("el boton ensena el record", hud.menu.b_super.text.contains("récord"), hud.menu.b_super.text); var j := Partida._lee(Partida.archivo(Partida.hueco)); ok.call("record guardado en disco", int(j.super.dificil.ola) == 3 and int(j.mundo) == 1); get_tree().quit(); return
	ok.call("entra directo a pelear", modo == "ronda" and sup != null and mundo.mapa == Partida.HISTORIA); await get_tree().create_timer(3.0).timeout; ok.call("salen zombis", enemigos.size() > 0, enemigos.size()); jugador.invul = 9999.0
	for i in 6: crear("zombi", mundo.islas[0].c + Vector3(18 + i, 0.3, 3))
	jugador.global_position = mundo.islas[0].forja + mundo.islas[0].forja_dir * 3.0 + Vector3(0, 0.3, 0); await get_tree().create_timer(0.4).timeout; var br := Brote.abre(self, mundo.islas[0].c + Vector3(15, 0.1, 0), 1.0, Color.WHITE); await tecla.call(KEY_E); await get_tree().create_timer(0.3).timeout; ok.call("E abre la tienda y para el tiempo", modo == "forja" and get_tree().paused)
	var ps: Array = enemigos.map(func(x): return x.global_position); var t0 := sup.t; await get_tree().create_timer(1.5).timeout; var quietos := true; for i in ps.size(): quietos = quietos and is_instance_valid(enemigos[i]) and enemigos[i].global_position.distance_to(ps[i]) < 0.01
	ok.call("los agujeros tambien se paran", is_instance_valid(br))
	ok.call("nadie se mueve mientras compras", quietos and sup.t == t0); hud.filas.espada.grab_focus(); await tecla.call(KEY_ENTER); await get_tree().create_timer(1.8).timeout; ok.call("se puede forjar", Partida.nivel("espada") == 5); hud.p_forja.get_meta("Habilidades").pressed.emit(); await get_tree().create_timer(0.3).timeout; ok.call("habilidades desde la tienda", modo == "arbol"); await tecla.call(KEY_ESCAPE); ok.call("y vuelve", modo == "forja"); hud.p_forja.get_meta("Aspecto").pressed.emit(); await get_tree().create_timer(0.3).timeout; ok.call("vestuario tambien", modo == "vestidor" and get_tree().paused); await tecla.call(KEY_ESCAPE); await get_tree().create_timer(0.2).timeout; await tecla.call(KEY_ESCAPE)
	await get_tree().create_timer(1.5).timeout; ok.call("al salir sigue la pelea", modo == "ronda" and not get_tree().paused and sup.t > t0); await tecla.call(KEY_ESCAPE); ok.call("Esc es pausa", get_tree().paused and hud.p_pausa.visible); await tecla.call(KEY_ESCAPE); ok.call("sigue", not get_tree().paused)
	sup._caja(); await get_tree().create_timer(5.4).timeout; var q: Dictionary = sup.cajas[-1]; jugador.vida = 10.0; jugador.global_position = q.n.global_position + Vector3(0, 0.3, 0.5); await get_tree().create_timer(0.4).timeout; ok.call("la caja cura", jugador.vida > 10.0 and not q in sup.cajas)
	sup._nueva_ola(); sup._nueva_ola(); ok.call("oleada 3", sup.ola == 3); var otros := enemigos.duplicate(); await get_tree().create_timer(2.5).timeout; ok.call("la 3 es de un solo tipo", not sup.tema.is_empty() and enemigos.all(func(x): return x in otros or x.clase == sup.tema[0])); sup._jefe("clank"); await get_tree().create_timer(1.0).timeout; ok.call("mini jefe en el paramo", minis.size() == 1 and hud.j_v > 0.0); minis[0].estado = "va"; minis[0].bloquea = false; minis[0].recibir(1e9, Vector3.ZERO, true); await get_tree().create_timer(0.8).timeout; ok.call("cae y la partida sigue", minis.is_empty() and modo == "ronda")
	for ra in Enemigo.RASGOS:
		charcos.clear(); var nn := enemigos.size(); sup._campeon("zombi", ra); var ca: Enemigo = enemigos[-1]; ca.global_position = jugador.global_position + Vector3(4, 0.2, 0); await get_tree().create_timer(Brote.AVISO + Brote.SALE + 0.15).timeout; ca.t_rasgo = 0.0; var nor: float = float(Partida.ENEMIGO.zombi.vida) * Partida.super_v; ok.call("campeon %s" % ra, ca.rasgo == ra and is_equal_approx(ca.vida_max, nor * 6.5) and ca.aro != null); await get_tree().create_timer(1.7).timeout
		match ra:
			"blindado": var w0 := ca.vida; ca.recibir(10.0, Vector3.ZERO, false); ok.call("   para la mitad", is_equal_approx(w0 - ca.vida, 4.5))
			"eterno": ca.vida = ca.vida_max * 0.5; ca.t_ileso = 9.0; ca.set_physics_process(false); ca._poder(1.0); ok.call("   se cura", ca.vida > ca.vida_max * 0.54); ca.set_physics_process(true)
			"ardiente": ca.t_rasgo = 0.0; ca.estado = "va"; ca._poder(0.01); await get_tree().create_timer(0.9).timeout; ok.call("   deja fuego", not charcos.is_empty())
			"invocador": ca.t_rasgo = 0.0; ca._poder(0.01); ok.call("   llama zombis", enemigos.size() > nn + 1)
		var su := sueltos.size(); if is_instance_valid(ca) and not ca.muerto: ca.recibir(1e9, Vector3(1, 0, 0), true)
		await get_tree().create_timer(0.4).timeout; ok.call("   suelta premio", sueltos.size() > su or sueltos.size() >= 2)
	jugador.invul = 0.0; jugador.vida = 1.0; bonos.clear(); jugador.recibir(99.0, Vector3.ZERO); await get_tree().create_timer(2.8, true, false, true).timeout; ok.call("resumen y record", modo == "muerto" and hud.p_fin.visible and int(Partida.d.super.dificil.ola) == 3)
	Partida.set_meta("paso", 2); hud.p_fin.get_meta("v").get_child(-1).pressed.emit()

func _prueba_hab() -> void:
	## One check per skill: --prueba_hab --jugar
	var ok := func(n: String, x: bool, v = "") -> void: print("[bot] %s %s %s" % ["BIEN" if x else "MAL ", n, v])
	var pon := func(q: Dictionary) -> void: Partida.d.hab = q; Partida.d.activa = ""; for k in q: if Habilidades.ACTIVAS.has(k): Partida.d.activa = k
	var blanco := func(p := Vector3(0, 0, 2.0), t := "guerrero") -> Enemigo: var e := crear(t, jugador.global_position + p + Vector3(0, 0.3, 0), 3); e.vida_max = 1e6; e.vida = 1e6; e.estado = "va"; e.espera = 99.0; e.set_physics_process(false); return e
	var dano := func(e: Enemigo, m := 1.0, fin := false) -> float:
		var s := 0.0; for i in 400: var a := e.vida; jugador.herir(e, m, Vector3.ZERO, fin, false); s += a - e.vida
		return s / 400.0
	await get_tree().create_timer(1.0).timeout; modo = "ronda"; jugador.invul = 0.0; Partida.d.xp = 0; ok.call("nivel 1 sin puntos", Habilidades.nivel() == 1 and Habilidades.puntos() == 0); Partida.d.xp = Habilidades.xp_de(9); ok.call("nivel 9 son 8 puntos", Habilidades.nivel() == 9 and Habilidades.puntos() == 8)
	ok.call("no salta pasos", not Habilidades.subir("g4") and Habilidades.subir("g1") and Habilidades.subir("g2") and Habilidades.subir("g4") and Habilidades.puntos() == 5); ok.call("la R pide cinco puntos", Habilidades.falta("g7") != ""); for i in 2: Habilidades.subir("g1")
	Habilidades.subir("g5"); ok.call("ya deja aprender el grito", Habilidades.falta("g7") == "" and Habilidades.subir("g7") and Partida.d.activa == "g7"); Habilidades.reiniciar(); ok.call("reiniciar devuelve los puntos", Habilidades.puntos() == 8)
	pon.call({}); var e: Enemigo = blanco.call(); var b0: float = dano.call(e); pon.call({"g1": 5}); var b1: float = dano.call(e); ok.call("Filo", b1 / b0 > 1.2 and b1 / b0 < 1.42, "x%.2f" % (b1 / b0)); pon.call({"g3": 4}); var b2: float = dano.call(e); ok.call("Ojo critico", b2 > b0 * 1.04, "x%.2f" % (b2 / b0)); pon.call({"g6": 3}); var f1: float = dano.call(e, 1.0, true); pon.call({}); var f0: float = dano.call(e, 1.0, true); ok.call("Remate", f1 / f0 > 1.45, "x%.2f" % (f1 / f0))
	pon.call({"g5": 3}); e.vida = 2e5; var v1: float = dano.call(e); ok.call("Verdugo", v1 / b0 > 1.45, "x%.2f" % (v1 / b0)); e.vida = 1e6; pon.call({"g4": 3}); jugador.vida = 50.0; jugador.al_matar(); ok.call("Vampiro", jugador.vida == 56.0); pon.call({"g8": 1}); jugador.al_matar(); ok.call("Sed de sangre", jugador.sed)
	pon.call({"h2": 3}); e.fuego = 0.0; dano.call(e); ok.call("Ascuas", e.fuego > 0.0); pon.call({"h3": 3}); dano.call(e); ok.call("Escarcha", e.helado > 0.0); pon.call({"h4": 3}); var o: Enemigo = blanco.call(Vector3(2.0, 0, 3.0)); for i in 40: jugador.herir(e, 1.0, Vector3.ZERO, false)
	ok.call("Chispa", o.vida < 1e6); pon.call({"h1": 5}); jugador.energia = 0.0; jugador.herir(e, 1.0, Vector3.ZERO, false); ok.call("Poder", is_equal_approx(jugador.energia, 6.0), jugador.energia)
	pon.call({"t1": 5}); ok.call("Aguante", Partida.vida_max() == 200.0); pon.call({"t8": 1}); ok.call("Coloso", is_equal_approx(Partida.vida_max(), 115.0)); jugador.vida = 100.0; jugador.invul = 0.0; jugador.estado = "mover"; jugador.recibir(10.0, e.global_position); ok.call("Coloso no se interrumpe", jugador.estado == "mover")
	pon.call({"t2": 4}); jugador.vida = 100.0; jugador.invul = 0.0; jugador.recibir(50.0, e.global_position); ok.call("Piel dura", is_equal_approx(jugador.vida, 62.0), jugador.vida); pon.call({"t3": 1, "t4": 1}); e.vida = 1e6; jugador.vida = 100.0; jugador.invul = 0.0; jugador.t_bloqueo = 0.0; jugador.recibir(50.0, e.global_position); ok.call("Escudo para el golpe", jugador.vida == 100.0 and jugador.t_bloqueo > 13.0); ok.call("Espinas", e.vida < 1e6); jugador.invul = 0.0; jugador.recibir(50.0, e.global_position); ok.call("y el siguiente entra", jugador.vida == 50.0)
	pon.call({"t6": 2}); jugador.aliento = false; jugador.vida = 5.0; jugador.invul = 0.0; jugador.recibir(500.0, e.global_position); ok.call("Segundo aliento", jugador.vida == 50.0 and jugador.estado != "muerto"); await get_tree().create_timer(0.8).timeout
	Partida.d.ballesta = 2; jugador.estado = "mover"; jugador.equipar("ballesta"); pon.call({}); var c0: float = dano.call(e); pon.call({"a1": 5}); var c1: float = dano.call(e); ok.call("Punteria", c1 / c0 > 1.25, "x%.2f" % (c1 / c0)); e.global_position += Vector3(0, 0, 12); pon.call({"a5": 3}); var c2: float = dano.call(e); ok.call("Cazador", c2 / c0 > 1.25, "x%.2f" % (c2 / c0)); pon.call({"a6": 4}); ok.call("Pies ligeros", is_equal_approx(jugador._ritmo(), 1.16))
	for x in enemigos.duplicate(): enemigos.erase(x); x.queue_free()
	var fila: Array = []; for i in 4: fila.append(blanco.call(Vector3(0, 0, 4.0 + 2.2 * i)))
	for q in [[{}, 1, "sin Perforar da a uno"], [{"a3": 2}, 3, "Perforar da a tres"]]:
		pon.call(q[0]); for x in fila: x.vida = 1e6
		proyectil(jugador.global_position + Vector3(0, 1.1, 0), Vector3(0, 0, 1), 20.0, "virote", Color.WHITE, 26.0); await get_tree().create_timer(1.0).timeout; var n := fila.filter(func(x): return x.vida < 1e6).size(); ok.call(q[2], n == q[1], n)
	var ve: Enemigo = blanco.call(Vector3(1.8, 0, 4.0)); pon.call({"a8": 1}); proyectil(jugador.global_position + Vector3(0, 1.1, 0), Vector3(0, 0, 1), 20.0, "virote", Color.WHITE, 26.0); await get_tree().create_timer(0.8).timeout; ok.call("Virotes explosivos", ve.vida < 1e6); pon.call({"a4": 3}); var tot := 0; for i in 60: tiros.clear(); jugador._disparar(); tot += tiros.size()
	tiros.clear(); ok.call("Doble disparo", tot > 80, tot / 60.0)
	for q in [["g7", func(): return jugador.t_grito > 0.0 and jugador._ritmo() > 1.1], ["t7", func(): return bonos.has("escudo")], ["h7", func(): return ve.vida < 1e6 and ve.fuego > 0.0], ["a7", func(): return fila.any(func(x): return x.vida < 1e6)]]:
		pon.call({q[0]: 1}); jugador.t_hab = 0.0; ve.vida = 1e6; ve.fuego = 0.0; for x in fila: x.vida = 1e6
		jugador.mira = Vector3(0, 0, 1); jugador.ctl.habilidad = true; await get_tree().create_timer(2.4).timeout; ok.call("R: " + Habilidades.N[q[0]][0], q[1].call()); ok.call("   y se recarga", jugador.t_hab > 10.0)
	pon.call({"h5": 4}); jugador.cargado = true; jugador._especial(); ok.call("Sobrecarga", tiros.any(func(t): return is_equal_approx(t.x, Partida.dano("ballesta") * 7.0 * 1.6))); pon.call({"h6": 3}); var al := int(Partida.d.almas); soltar_almas(jugador.global_position + Vector3(9, 1, 0), 100); await get_tree().create_timer(3.5).timeout; ok.call("Iman", int(Partida.d.almas) - al >= 118, int(Partida.d.almas) - al); get_tree().quit()

func _huecos() -> void:
	## Several saves, on real files in their own folder: --saves=prueba --huecos (never the player's own).
	var ok := func(n: String, x: bool) -> void: print("[bot] %s %s" % ["BIEN" if x else "MAL ", n])
	if Partida.base == "user://": print("[bot] MAL  hace falta --saves="); get_tree().quit(); return
	for i in Partida.HUECOS: DirAccess.remove_absolute(ProjectSettings.globalize_path(Partida.archivo(i + 1)))
	Partida.hueco = 1; Partida.nueva(); Partida.d.almas = 77; Partida.d.bajas = 5; Partida.d.tutorial = true; Partida.guardar(); ok.call("la partida de siempre es la 1", Partida.ficha(1).nombre == "Partida 1")
	Partida.crear_partida(2, "  Full ballesta  ", "ballesta", "Rogue"); ok.call("nueva con ballesta", Partida.nivel("ballesta") == 1 and Partida.nivel("espada") == 0 and Partida.d.arma == "ballesta" and Partida.d.nombre == "Full ballesta" and Partida.d.look.heroe == "Rogue"); ok.call("quien ya jugo no repite tutorial", Partida.d.tutorial); jugador.vestir(); ok.call("empuna la ballesta", jugador.arma == "ballesta"); ok.call("la espada se compra", Partida.coste("espada") == 40)
	Partida.d.almas = 500; Partida.crear_partida(3, "Full martillo", "martillo", "Barbarian"); ok.call("la 2 se guardo al cambiar", int(Partida.ficha(2).almas) == 500 and int(Partida.ficha(1).almas) == 77)
	Partida.elegir(1); ok.call("volver a la 1", int(Partida.d.almas) == 77 and Partida.nivel("espada") == 1); Partida.renombrar(3, "Mazazo"); ok.call("renombrar otra", Partida.ficha(3).nombre == "Mazazo"); Partida.renombrar(1, "La buena"); ok.call("renombrar la actual", Partida.ficha(1).nombre == "La buena")
	hud.menu.ir("partidas"); await get_tree().create_timer(0.5).timeout; ok.call("tres fichas y tres huecos", hud.menu.pags.partidas.get_node("g").get_child_count() == 6)
	Partida.borrar(2); ok.call("borrar otra", not Partida.hay(2) and int(Partida.d.almas) == 77); Partida.borrar(1); ok.call("borrar la actual pasa a la que queda", Partida.hueco == 3 and Partida.d.nombre == "Mazazo"); ok.call("recuerda cual era", int(Partida._lee(Partida.base + "actual.json").hueco) == 3)
	if args.has("deja"): Partida.crear_partida(1, "La buena", "espada", "Knight"); Partida.d.bajas = 431; Partida.d.espada = 9; Partida.d.jefes = 4; Partida.d.tiempo = 9000.0; Partida.crear_partida(2, "Full ballesta", "ballesta", "Rogue")
	get_tree().quit()

func _cofres4() -> void:
	## Underbonk's two chests that are not on a route: the hollow wall and the one the sisters guard. Run with --mundo=4 --isla=2.
	await get_tree().create_timer(1.0).timeout; var g := {}; for q in rutas.botin: if q.q == "grieta": g = q
	print("[bot] %s pared hueca en %s" % ["MAL" if g.is_empty() else "BIEN", mundo.islas[isla].nodo.position if g.is_empty() else g.n.position]); if g.is_empty(): get_tree().quit(); return
	var p: Vector3 = g.n.position; jugador.global_position = p + g.mira * 2.0 + Vector3(0, 0.3, 0); for i in 5: rutas.romper(jugador.global_position, 3.0); await get_tree().create_timer(0.2).timeout
	await get_tree().create_timer(0.8).timeout; jugador.global_position = p + g.mira * 1.0 + Vector3(0, 0.3, 0); await get_tree().create_timer(6.0).timeout; print("[bot] %s reliquia 1: %s" % ["BIEN" if "4_1" in Partida.d.tesoros else "MAL", Partida.d.tesoros])
	var c: Vector3 = mundo.islas[isla].c; rutas.cofre_suelo(c, Vector3(0, 0, 1), 2); await get_tree().create_timer(0.8).timeout; jugador.global_position = c + Vector3(0, 0.3, 0.9); await get_tree().create_timer(6.0).timeout; print("[bot] %s reliquia 2: %s" % ["BIEN" if "4_2" in Partida.d.tesoros else "MAL", Partida.d.tesoros]); get_tree().quit()

func _demo_forja(k: String) -> void: await get_tree().create_timer(2.0).timeout; hud._compra(k)

func colocar() -> void:
	## Puts everything where the save says.
	rutas.paisaje()
	isla = clampi(int(Partida.d.isla), 0, mundo.ult) if not Partida.repaso else 0; ronda = int(Partida.d.ronda) if not Partida.repaso else 0
	for i in isla: if i != mundo.pk: mundo.construir(i, true)
	if isla == 0 and not Partida.superando() and Partida.paso(0) == "llave": rutas.cerrojo(true)
	if isla == mundo.pk + 1: rutas.abrir("parkour", mundo.pk, true)
	_adornar()
	mundo.tono = isla; mundo.tono_meta = isla; mundo.aplicar(isla)
	var q: Dictionary = mundo.islas[isla]; var c: Vector3 = q.c; jugador.global_position = c + Vector3(0, 0.6, 2.5); jugador.velocity = Vector3.ZERO; var h: Vector3 = q.campana - c; h.y = 0
	jugador.girar_a(h); yaw = atan2(-h.x, -h.z); pitch = -0.36; jugador.reset_physics_interpolation(); jugador.vida = Partida.vida_max(); jugador.estado = "mover"; jugador.equipar(String(Partida.d.arma)); hud.armas(); hud.almas(); _herrero()

func _adornar() -> void:
	for i in 3: await get_tree().physics_frame
	rutas.adornar(isla)

func _herrero() -> void:
	var q: Dictionary = mundo.islas[isla]; var d: Vector3 = q.forja_dir; var l := Vector3(-d.z, 0, d.x); herrero.global_position = q.forja + l * 1.25 - d * 0.35 + Vector3(0, 0.12, 0); herrero.rotation.y = atan2(-l.x + d.x * 0.5, -l.z + d.z * 0.5); herrero.reset_physics_interpolation()

func cerrado() -> bool: return modo == "ronda" or modo == "muerto"

# --- Title, start, defeat -------------------------------------------------------------------------
func titulo() -> void:
	modo = "titulo"; var pu: Vector3 = mundo.puentes[mini(isla, mundo.ult - 1)].d; yaw = atan2(-pu.x, -pu.z); jugador.global_position = mundo.islas[isla].c + Vector3(0, 0.5, 0) + (pu if isla < mundo.ult else -pu) * -1.0; jugador.estado = "cine"; hud.titulo(true); Sfx.musica(1.0, 0.0, 0.0); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func entra_super() -> void: Partida.entrar_super(); hud.fundido(true); await get_tree().create_timer(0.8).timeout; reintentar(true)

func _empieza_super() -> void:
	## Straight into it: no bell, no rounds.
	hud.titulo(false); jugador.estado = "mover"; jugador.vida = Partida.vida_max(); cam_pos = Vector3.ZERO; if not bot and not args.has("shots"): Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	modo = "ronda"; sup = Superviviente.new(); sup.juego = self; add_child(sup); Sfx.musica(0.0, 1.0, 0.0); hud.pista("E en la forja: el tiempo se para mientras compras"); get_tree().create_timer(9.0, false).timeout.connect(func(): if sup: hud.pista(""))

func empezar() -> void:
	if Partida.superando(): _empieza_super(); return
	if (not Partida.d.tutorial or Partida.repaso) and not bot and not args.has("jugar") and not args.has("teclas"):
		if isla != 0 or ronda != 0 or int(Partida.d.mundo) != 0: Partida.repaso = true; Partida.repaso_atras = int(Partida.d.mundo); reintentar(true); return
		hud.titulo(false); jugador.estado = "mover"; jugador.vida = Partida.vida_max(); cam_pos = Vector3.ZERO; Input.mouse_mode = Input.MOUSE_MODE_CAPTURED; Sfx.musica(1.0, 0.0, 0.0); tutorial = Tutorial.new(); tutorial.juego = self; add_child(tutorial); tutorial.empezar(); return
	hud.titulo(false); modo = "libre"; jugador.estado = "mover"; jugador.vida = Partida.vida_max(); cam_pos = Vector3.ZERO; if not bot and not args.has("shots"): Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var nom: Dictionary = Partida.islas()[isla]; hud.rotulo(nom.nombre, "Zona %d de %d" % [isla + 1, mundo.ult + 1] + (" · vuelta %d" % (Partida.vuelta() + 1) if Partida.vuelta() > 0 else "")); hud.pista("Golpea la campana, o dispárale, para empezar la ronda" if ronda < Partida.islas()[isla].rondas.size() - 1 or isla < mundo.ult else "La última campana despierta al jefe"); hud.estado_ronda()
	if ronda >= Partida.islas()[isla].rondas.size(): _interludio()

func campana() -> void:
	if salas.dentro: return
	mundo.tocar_campana(isla); Fx.sacudir(0.2)
	if modo == "libre": iniciar_ronda()

func iniciar_ronda() -> void:
	if mundo.portal or interludio != "": return
	var r: Dictionary = Partida.islas()[isla].rondas[ronda]; hud.pista("")
	if r.has("jefe"): _entrada_jefe(); return
	if r.has("mini"): _entrada_mini(r.mini); return
	modo = "ronda"; cola = []; jugador.aliento = false
	if r.has("aguanta"): _aguanta(r); return
	for k in r: if k != "nido": for i in r[k]: cola.append(k)
	cola.shuffle(); t_sale = 1.0; mundo.barrera(true, isla); Sfx.musica(0.55, 1.0, 0.0); Sfx.ui("ronda", -4.0); hud.rotulo("Ronda %d" % (ronda + 1), "%d enemigos" % cola.size(), 1.6); hud.estado_ronda()
	if r.has("nido"):
		var c: Vector3 = mundo.islas[isla].c; var de := randf() * TAU
		for i in int(r.nido):
			var a := Vector3(cos(de + i * TAU / r.nido), 0, sin(de + i * TAU / r.nido)); var p := c + a * mundo.radio(isla, a) * 0.52
			for k in 12:
				if p.distance_to(mundo.islas[isla].forja) > 5.0 and p.distance_to(mundo.islas[isla].campana) > 4.5: break
				a = a.rotated(Vector3.UP, 0.16); p = c + a * mundo.radio(isla, a) * 0.52
			p.y = mundo.suelo(p); crear("nido", p)
		hud.rotulo("Ronda %d" % (ronda + 1), "Rompe los %d nidos: no dejan de salir bichos" % int(r.nido), 2.4); hud.pista("Rompe los nidos")

func _aguanta(r: Dictionary) -> void:
	## Hold out while runaway carts cross the room. They hit everyone.
	aguanta = float(r.aguanta); t_sale = 1.0; t_vagon = 4.0; mundo.barrera(true, isla); Sfx.musica(0.3, 1.0, 0.0); Sfx.ui("ronda", -4.0); hud.rotulo("¡Aguanta %d segundos!" % int(aguanta), "Las olas barren a cualquiera: sáltalas" if r.has("marea") else "La bola aplasta a cualquiera: úsala" if r.has("bola") else "Las vagonetas arrollan a cualquiera: úsalas", 2.6); hud.pista("Salta justo cuando llegue la ola" if r.has("marea") else "Sal del surco cuando se ponga rojo" if r.has("bola") else "Apártate de las vías cuando se pongan rojas"); hud.estado_ronda()

func _en_aguante(dt: float) -> void:
	var r: Dictionary = Partida.islas()[isla].rondas[ronda]; var antes := aguanta; aguanta -= dt; t_vagon -= dt; t_sale -= dt
	if int(antes) != int(aguanta): hud.estado_ronda()
	if int(antes) != int(aguanta) and aguanta < 5.0: Sfx.ui("ui_no", -8.0, 2.0)
	if aguanta <= 0.0:
		aguanta = 0.0; Fx.sacudir(0.8); Sfx.ui("supernova", -6.0, 1.3); hud.destello(0.6)
		if enemigos.is_empty(): superada(); return
		for e in enemigos.duplicate(): if is_instance_valid(e) and not e.muerto: e.hondo = 0.0; e.recibir(9999999.0, (e.global_position - jugador.global_position).normalized() * 6.0 + Vector3(0, 4, 0), true)
		return
	if t_sale <= 0.0 and enemigos.size() < 8: t_sale = randf_range(1.0, 1.9); crear(r.de.pick_random(), Vector3.INF)
	if t_vagon <= 0.0 and aguanta > 2.0: t_vagon = lerpf(2.4, 4.2, aguanta / float(r.aguanta)) * (1.5 if r.has("marea") else 1.0); (_ola if r.has("marea") else _suelta_vagon).call()

func _ola() -> void:
	## A wall of water from one side of the room to the other. Low enough to jump, and it does not take sides.
	var c: Vector3 = mundo.islas[isla].c; var R: float = mundo.islas[isla].R; var a := randf() * TAU; var d := Vector3(cos(a), 0, sin(a)); var l := d.cross(Vector3.UP); var id := id_partida
	for i in 9: var p := c - d * (R - 3.0) + l * (i - 4) * 3.4; if Vector2(p.x - c.x, p.z - c.z).length() < R: Fx.peligro(Vector3(p.x, mundo.suelo(c), p.z), 1.8, 1.2, Color("5ad8ff"))
	Sfx.en("temblor", c - d * R, 6.0, 1.4); Sfx.en("aviso", c - d * R * 0.5, 0.0, 0.7); await get_tree().create_timer(1.2, false, true).timeout; if id != id_partida or modo != "ronda": return
	var w := MeshInstance3D.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var pf := [Vector2(-1.7, 0.0), Vector2(-0.9, 0.75), Vector2(-0.1, 1.3), Vector2(0.55, 1.25), Vector2(0.75, 0.9), Vector2(0.45, 0.5), Vector2(0.6, 0.0)]; var F := pf.size(); var C := 26
	for i in C + 1: for k in F: st.set_uv(Vector2(float(i) / C, float(k) / F)); st.add_vertex(Vector3((float(i) / C - 0.5) * 2.0 * R, pf[k].y * (0.94 + 0.12 * sin(i * 1.7)), pf[k].x + 0.3 * sin(i * 0.9)))
	for i in C: for k in F - 1: var q := i * F + k; for x in [q, q + 1, q + F + 1, q, q + F + 1, q + F]: st.add_index(x)
	st.generate_normals(); w.mesh = st.commit(); var wm: ShaderMaterial = Modelos.mat("water").duplicate(); w.material_override = wm; w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(w); w.rotation.y = atan2(d.x, d.z); var s := -R; var dados := {}; Sfx.en("chapuzon", c - d * R, 8.0, 0.6)
	var yo := {"d": d, "s": s}; olas.append(yo)
	while s < R:
		await get_tree().physics_frame; if id != id_partida or modo != "ronda": break
		var dt := get_physics_process_delta_time(); s += dt * 13.0; yo.s = s; var an := sqrt(maxf(0.05, R * R - s * s)) / R; w.global_position = Vector3(c.x + d.x * s, mundo.suelo(c) - 0.05, c.z + d.z * s); w.scale = Vector3(an, 1.0 if s < R - 3.0 else maxf(0.05, (R - s) / 3.0), 1.0)
		if fmod(s, 0.8) < dt * 13.0: Fx.particulas("polvo", w.global_position + l * randf_range(-R, R) * an + Vector3(0, 1.2, 0), d + Vector3.UP, Color(0.85, 0.97, 1.0), 1.3)
		var v := jugador.global_position - c; if absf(v.dot(d) - s) < 0.8 and v.y < 0.95 and not dados.has(jugador): dados[jugador] = true; if jugador.recibir(14.0 * float(Partida.mundo().dano) * pow(1.35, Partida.vuelta()), jugador.global_position - d, 17.0): Fx.particulas("polvo", jugador.global_position, d + Vector3.UP, Color(0.85, 0.97, 1.0), 2.0)
		for e in enemigos.duplicate(): if e is Enemigo and not e.muerto and e.vuela == 0.0 and not dados.has(e) and absf((e.global_position - c).dot(d) - s) < 0.9: dados[e] = true; e.recibir(e.vida_max * 0.45, d * 9.0 + Vector3(0, 5, 0), true)
	olas.erase(yo); w.queue_free()

func _suelta_vagon() -> void:
	var v: Array = mundo.islas[isla].vias.pick_random(); var a: Vector3 = v[0]; var b: Vector3 = v[1]; if randf() < 0.5: a = v[1]; b = v[0]
	var L := a.distance_to(b)
	for i in int(L / 2.6) + 1: Fx.peligro(a.lerp(b, i * 2.6 / L), 1.6, 1.25)
	Sfx.en("cadenas", a, 6.0, 1.5); Sfx.en("aviso", a, 2.0, 0.6); var id := id_partida; await get_tree().create_timer(1.25, false, true).timeout; if id != id_partida or modo != "ronda": return
	if Partida.islas()[isla].rondas[ronda].has("bola"):
		var bo := Modelos.pieza("bola_gorda"); add_child(bo); bo.global_position = a + Vector3(0, 1.5, 0); bo.rotation.y = atan2(-(b - a).z, (b - a).x); bo.reset_physics_interpolation(); vagones.append({"m": bo, "a": a, "b": b, "L": L, "x": 0.0, "dados": {}, "bola": true}); Sfx.en("temblor", a, 9.0, 0.8); return
	for k in 3: var m := Modelos.pieza("vagoneta"); add_child(m); m.global_position = a; m.rotation.y = atan2(-(b - a).z, (b - a).x); m.reset_physics_interpolation(); vagones.append({"m": m, "a": a, "b": b, "L": L, "x": -2.9 * k, "dados": {}})
	Sfx.en("temblor", a, 6.0, 1.6)

func _vagones(dt: float) -> void:
	for q in vagones.duplicate():
		var bol: bool = q.has("bola"); q.x += dt * (17.0 if bol else 25.0); if bol: q.m.rotate_object_local(Vector3.BACK, -dt * 17.0 / 1.5); Fx.sacudir(0.05)
		var m: Node3D = q.m; m.visible = q.x > 0.0; m.global_position = q.a.lerp(q.b, clampf(q.x / q.L, 0, 1)) + Vector3(0, 1.5 if bol else 0.0, 0)
		if fmod(q.x, 1.5) < dt * 25.0: Fx.particulas("chispa", m.global_position, Vector3.UP, Color("ffd23a"), 0.8); Fx.sacudir(0.05)
		if q.x >= q.L: vagones.erase(q); Fx.particulas("polvo", q.b, Vector3.UP); m.queue_free(); continue
		if q.x <= 0.0: continue
		var v := jugador.global_position - m.global_position; if v.y < 1.5 and Vector2(v.x, v.z).length() < (1.85 if bol else 1.55): jugador.recibir(26.0 * float(Partida.mundo().dano) * pow(1.35, Partida.vuelta()), m.global_position, 16.0)
		for e in enemigos.duplicate():
			if not e is Enemigo or e.muerto or e.vuela > 0.0 or e.hondo > 0.5 or q.dados.has(e): continue
			if e.global_position.distance_to(m.global_position) < 1.7 + e.radio * 0.4: q.dados[e] = true; Fx.texto(e.global_position + Vector3(0, 2.6, 0), "¡Arrollado!", 40, Color("ffd54a")); Sfx.en("golpe_pesado", e.global_position, 3.0, 1.2); e.recibir(e.vida_max * 2.0, (e.global_position - m.global_position).normalized() * 8.0 + Vector3(0, 6, 0), true)

func _punto_libre() -> Vector3:
	var c: Vector3 = mundo.islas[isla].c; var mejor := c; var md := -1.0
	for i in 8:
		var a := randf() * TAU; var d := Vector3(cos(a), 0, sin(a)); var p := c + d * mundo.radio(isla, d) * randf_range(0.3, 0.68); var l := p.distance_to(jugador.global_position); var s := -absf(l - 8.5); if p.distance_to(mundo.islas[isla].forja) < 3.5 or p.distance_to(mundo.islas[isla].campana) < 2.5: s -= 20.0
		if s > md or i == 0: md = s; mejor = p
	mejor.y = mundo.suelo(mejor) + 0.05; return mejor

func crear(t: String, p := Vector3.INF, almas := -1, rasgo := "") -> Enemigo:
	var e := Enemigo.new(); e.preparar(self, t, isla); if rasgo != "": e.campeon(rasgo)
	if almas >= 0: e.almas = almas
	if p == Vector3.INF: p = sup._sitio() if sup else _punto_libre()
	e.position = p; add_child(e); enemigos.append(e); e.reset_physics_interpolation(); return e

func pedir_turno(e) -> bool:
	turnos = turnos.filter(func(x): return is_instance_valid(x) and not x.muerto); if e in turnos: return true
	if turnos.size() < (3 + mini(isla, 3) if sup == null else mini(4 + sup.ola / 3, 8) + int(sup.nivel.turnos)): turnos.append(e); return true
	return false
func soltar_turno(e) -> void: turnos.erase(e)

func baja(e) -> void:
	if sup: sup.bajas += 1
	enemigos.erase(e); Partida.d.bajas = int(Partida.d.bajas) + 1; _experiencia(e); jugador.al_matar(); hud.estado_ronda(); if e is Enemigo: _quiza_bono(e)
	if modo == "ronda" and enemigos.is_empty() and cola.is_empty() and aguanta <= 0.0 and sup == null: Fx.lento(0.2, 0.55); Fx.fov_extra = -9.0; get_tree().create_timer(0.9).timeout.connect(superada)

func _experiencia(e) -> void:
	var antes := Habilidades.nivel(); var x := 60.0; if e is Enemigo: x = 1.0 if e.almas <= 1 else float(Partida.ENEMIGO[e.clase].almas)
	Partida.d.xp = int(Partida.d.xp) + maxi(1, int(round(x * (Partida.super_a * Partida.super_p if sup else float(Partida.mundo().almas)) * (1.0 + 0.25 * Partida.vuelta())))); _sube_nivel(antes)
func _sube_nivel(antes: int) -> void:
	var n := Habilidades.nivel(); if n <= antes: return
	Sfx.ui("mejora", -2.0, 1.25); Fx.anillo(jugador.global_position, 6.0, Color("ffd25a"), 0.7); Fx.particulas("magia", jugador.global_position + Vector3(0, 1.2, 0), Vector3.UP, Color("ffd25a"), 2.2); Fx.texto(jugador.global_position + Vector3(0, 3.2, 0), "¡Nivel %d!  +%d" % [n, n - antes], 48, Color("ffe08a"), 1.5); hud.t_nivel = 6.0

func refuerzos(q: Array) -> void: for t in q: crear(t)

func superada() -> void:
	if modo != "ronda": return
	mundo.barrera(false, isla); Sfx.ui("superada", -2.0); Sfx.musica(1.0, 0.0, 0.0); jugador.curar(35.0 + Partida.vida_max() * 0.15); ronda += 1; soltar_monedas(jugador.global_position + Vector3(0, 3, 0), 15 + 10 * isla + 15 * int(Partida.d.mundo))
	for a in almas_vivas: a.iman = true
	if ronda < Partida.islas()[isla].rondas.size():
		modo = "libre"; Partida.d.ronda = ronda; Partida.guardar(); hud.rotulo("Ronda superada", "Mejora tus armas en la forja y vuelve a tocar la campana", 2.4); hud.estado_ronda(); hud.pista("E en la forja para mejorar · campana para seguir"); return
	Partida.d.ronda = ronda; Partida.guardar(); _interludio()

# --- Between fights -------------------------------------------------------------------------------
func _plataforma_de(op: String) -> Dictionary:
	for d in rutas.plats: if d.op.has(op): return d
	return {}

func _interludio() -> void:
	## Zone 1: find the key. Zone 2: parkour to the boss. Both hide a relic.
	br.clear(); br_k = 0; caidas = 0; interludio = Partida.paso(isla)
	if interludio == "puerta": interludio = ""; Partida.d.isla = isla + 1; Partida.d.ronda = 0; Partida.guardar(); _puente(); return
	if interludio == "enigma": _acertijo(); return
	modo = "cine"; jugador.estado = "cine"; hud.bandas(true); saltar = false; await _espera(0.9); var pu: Dictionary = mundo.puentes[isla]; var l := Vector3(-pu.d.z, 0, pu.d.x)
	if interludio == "llave":
		mundo.barrera(true, 0); Sfx.en("cadenas", pu.a, 2.0); plano(pu.a - pu.d * 9.0 + l * 2.5 + Vector3(0, 3.4, 0), pu.a + Vector3(0, 2.0, 0), pu.a - pu.d * 7.4 + Vector3(0, 2.9, 0), pu.a + Vector3(0, 2.6, 0), 1.9, 58, 52); hud.rotulo("Puerta cerrada", "Hay una llave escondida cerca", 1.7); await _espera(2.1)
		rutas.abrir("llave", 0); var c: Vector3 = mundo.islas[0].c
		# Fly over the whole way: the length of the trip is the message.
		Sfx.en("temblor", c, 0.0); sobrevuela("llave", 6.0); hud.rotulo("La llave está lejos", ["En la copa del árbol gigante", "En lo alto de la torre del reloj", "Arriba del todo de la noria"][mundo.mapa], 3.0, 1.6); await _espera(6.2); hud.pista("Sigue las plataformas hasta la llave"); var v: Vector3 = rutas.plats[0].casa - jugador.global_position; yaw = atan2(-v.x, -v.z)
	else:
		rutas.abrir("parkour", mundo.pk); if mundo.mapa < 3: rutas.abrir("secreto", 1)
		if mundo.mapa > 0: mundo._abre(mundo.pk, true)
		Sfx.en("temblor", pu.a, 2.0); sobrevuela("parkour", 7.0); hud.rotulo("Un largo camino", String(Partida.jefe()) + " te espera al otro lado" if mundo.mapa != 3 else "No toques la lava", 2.6); await _espera(7.2); hud.pista("Llega al otro lado · los desvíos esconden tesoros"); yaw = atan2(-pu.d.x, -pu.d.z)
	cine = {}; hud.bandas(false); jugador.estado = "mover"; modo = "libre"; saltar = false; pitch = -0.32; hud.estado_ronda()

func _acertijo() -> void:
	## The gate opens for whoever wins the game.
	modo = "cine"; jugador.estado = "cine"; hud.bandas(true); saltar = false; await _espera(0.8); var pu: Dictionary = mundo.puentes[isla]; var l := Vector3(-pu.d.z, 0, pu.d.x); var c: Vector3 = mundo.islas[isla].c; enigma = Enigma.new(); add_child(enigma); enigma.montar(self, "conchas" if mundo.mapa == 5 else "obeliscos", isla)
	var h: Vector3 = c + pu.d * 1.5; h.y = mundo.suelo(h) + 0.05; jugador.global_position = h; jugador.velocity = Vector3.ZERO; jugador.reset_physics_interpolation(); jugador.girar_a(pu.d); yaw = atan2(-pu.d.x, -pu.d.z); pitch = -0.3
	plano(c - pu.d * 7.0 + l * 5.0 + Vector3(0, 5.0, 0), c + pu.d * 8.0 + Vector3(0, 1.5, 0), c - pu.d * 4.0 + l * 1.5 + Vector3(0, 4.2, 0), pu.a + Vector3(0, 2.4, 0), 2.6, 60, 54); hud.rotulo("La puerta no se abre a golpes" if mundo.mapa != 5 else "Un pulpo tramposo la ha cerrado", "Repite las notas de los obeliscos" if mundo.mapa != 5 else "Sigue la perla y golpea su concha", 2.0); await _espera(2.8)
	cine = {}; hud.bandas(false); jugador.estado = "mover"; modo = "libre"; saltar = false; hud.estado_ronda(); enigma.resuelto.connect(_resuelve); enigma.empieza()

func _resuelve() -> void:
	print("[bot] BIEN enigma resuelto con %d fallos" % enigma.fallos) if bot else null
	soltar_monedas(jugador.global_position + Vector3(0, 3, 0), 40 if enigma.fallos == 0 else 20); hud.rotulo("¡Resuelto!", "Sin un solo fallo: monedas dobles" if enigma.fallos == 0 else "", 1.4); Sfx.ui("tesoro", -4.0); enigma.retirar(); enigma = null; interludio = ""; Partida.d.isla = isla + 1; Partida.d.ronda = 0; Partida.guardar(); _puente()

func coge_llave() -> void:
	Sfx.ui("llave", 0.0); Fx.anillo(jugador.global_position, 6.0, Color("ffd25a"), 0.7); Fx.particulas("magia", jugador.global_position + Vector3(0, 1.4, 0), Vector3.UP, Color("ffd25a"), 2.0); hud.rotulo("¡Tienes la llave!", "Llévala a la puerta", 1.6); hud.pista("El trampolín grande te lleva de vuelta a la puerta"); rutas.abre_vuelta()

func volar(a: Vector3, plat := -1) -> void:
	## Ballistic trip home, with the whole map below.
	modo = "cine"; var de := jugador.global_position; var alto := maxf(9.0, de.distance_to(a) * 0.16); var dura := 2.2 + de.distance_to(a) / 70.0; jugador.set_physics_process(false); jugador.velocity = Vector3.ZERO; jugador.girar_a(a - de); jugador.modelo.rotation.y = atan2(jugador.mira.x, jugador.mira.z); jugador.anim("Jump_Idle", 0.1); yaw = atan2(-(a - de).x, -(a - de).z); pitch = -0.5; Fx.fov_extra = 26.0; Fx.particulas("confeti", de, Vector3.UP, Color.WHITE, 2.0); Sfx.ui("supernova", -8.0, 1.4)
	var t := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS); t.tween_method(func(k: float): var p := de.lerp(a, k); p.y = lerpf(de.y, a.y, k) + 4.0 * alto * k * (1.0 - k); jugador.global_position = p; jugador.modelo.rotation.x = lerpf(-0.5, 0.7, k); Fx.fov_extra = maxf(Fx.fov_extra, 10.0); if randf() < 0.3: Fx.particulas("magia", p, Vector3.UP, Color("ffe08a"), 0.7), 0.0, 1.0, dura); await t.finished
	jugador.modelo.rotation.x = 0.0; jugador.set_physics_process(true); jugador.aire = true; jugador.velocity = Vector3(0, -3, 0); rutas.en_ruta = plat >= 0; rutas.cp_i = plat; rutas.cp = a + Vector3(0, 0.2, 0); modo = "libre"; bot_ini.volvio = plat; pitch = -0.32; Fx.sacudir(0.5); Fx.anillo(a, 5.0, Color("ffe08a"), 0.5); Fx.particulas("polvo", a, Vector3.UP, Color.WHITE, 1.6); Sfx.en("golpe_pesado", a, 0.0, 0.9)

func _abre_cerrojo() -> void:
	modo = "cine"; jugador.estado = "cine"; var k := rutas.con_llave; rutas.con_llave = null; var c := rutas.candado; var p := c.global_position; var d: Vector3 = mundo.puentes[0].d; hud.bandas(true); plano(cam.global_position, p, p - d * 4.2 + Vector3(0, 0.7, 0) + Vector3(-d.z, 0, d.x) * 1.4, p, 0.8, cam.fov, 44)
	var t := create_tween(); t.tween_property(k, "global_position", p - d * 0.9, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT); t.tween_property(k, "rotation", Vector3(PI / 2, atan2(d.x, d.z), 0), 0.25); t.tween_property(k, "rotation:z", PI / 2, 0.25); await t.finished; Sfx.en("escudo", p, 4.0, 1.3); Sfx.en("llave", p, 0.0); Fx.particulas("chispa", p, -d + Vector3.UP, Color("ffd25a"), 1.8); Fx.particulas("magia", p, Vector3.UP, Color("ffd25a"), 2.0); Fx.anillo(p - Vector3(0, 2, 0), 5.0, Color("ffd25a")); Fx.sacudir(0.4); k.queue_free()
	t = create_tween(); t.tween_property(c, "scale", c.scale * 1.35, 0.12); t.tween_property(c, "scale", Vector3.ONE * 0.01, 0.2); await t.finished; rutas.cerrojo(false); mundo.barrera(false, 0); interludio = ""; Partida.d.isla = 1; Partida.d.ronda = 0; Partida.guardar(); _puente()

func halla_tesoro(id: String, n: Node3D) -> void:
	## Relic held up high, the way every adventure game taught us.
	var pato := id.ends_with("_4")
	if id in Partida.d.tesoros: gana_monedas(25); Sfx.en("pato", n.global_position, 4.0); Fx.particulas("confeti", n.global_position); n.queue_free(); return
	Partida.d.tesoros.append(id); var w := int(Partida.d.mundo); var tot := Partida.tesoros(w); var antes := modo; modo = "cine"; jugador.estado = "cine"; hud.bandas(true); saltar = false; var h := jugador.global_position; var f := cam.global_position - h; f.y = 0; f = f.normalized(); jugador.girar_a(f); jugador.anim("Cheer", 0.1); Sfx.ui("tesoro", 0.0); if pato: Sfx.ui("pato", 0.0, 0.9)
	var haz := rutas._haz(Color("ffd87a"), 12.0, 1.1); add_child(haz); haz.position = h + Vector3(0, 6.0, 0); haz.material_override.set_shader_parameter("fuerza", 0.16); var t := create_tween(); t.tween_property(n, "global_position", h + Vector3(0, 3.25, 0), 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.parallel().tween_property(n, "scale", Vector3.ONE * 1.15, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); var g := create_tween().set_loops(3); g.tween_property(n, "rotation:y", TAU, 1.6).as_relative()
	plano(h + f * 6.0 + Vector3(0, 2.0, 0), h + Vector3(0, 2.0, 0), h + f * 5.4 + Vector3(f.z, 0, -f.x) * 1.4 + Vector3(0, 2.0, 0), h + Vector3(0, 1.75, 0), 2.6, 60, 52); Fx.anillo(h, 6.0, Color("ffd87a"), 0.8)
	var premio := 150 if pato else (500 if tot == 3 else 0); hud.rotulo(Rutas.RELIQUIAS[id], "¡Secreto de %s! +150 monedas" % Partida.mundo().nombre if pato else ("Colección de %s completa: +500 monedas" % Partida.mundo().nombre if tot == 3 else "Reliquia %d de 3 · %s" % [tot, Partida.mundo().nombre]), 2.2, 0.7)
	for i in 4: Fx.particulas("confeti", h + Vector3(0, 3.0, 0), Vector3.UP, Color.WHITE, 1.4); await _espera(0.7)
	if premio > 0: gana_monedas(premio)
	Partida.guardar(); g.kill(); n.queue_free(); haz.queue_free(); cine = {}; hud.bandas(false); jugador.estado = "mover"; modo = antes; saltar = false; hud.estado_ronda()

func gana_monedas(n: int) -> void: Partida.d.monedas = int(Partida.d.monedas) + n; Sfx.ui("moneda", -7.0, 1.0 + 0.04 * minf(racha_alma, 10)); racha_alma += 1; t_alma = 1.0; hud.monedas(true)

# --- Cutscenes ------------------------------------------------------------------------------------
func plano(p0: Vector3, m0: Vector3, p1: Vector3, m1: Vector3, s: float, fov0 := 55.0, fov1 := 55.0) -> void:
	cine = {"p0": p0, "m0": m0, "p1": p1, "m1": m1, "s": s, "t": 0.0, "f0": fov0, "f1": fov1}

func sobrevuela(cual: String, s: float) -> void:
	## Camera follows the main steps of a route from above and behind.
	var v: Array[Vector3] = []; var r := rutas.traza(cual, isla)
	for q in r:
		if q.op.has("rama") or q.op.has("hito") and cual == "llave" or q.op.has("cab"): break
		v.append(q.p)
	# Smooth the zigzag out.
	for k in 3: var w: Array[Vector3] = v.duplicate(); for i in range(1, v.size() - 1): v[i] = (w[i - 1] + w[i] * 2.0 + w[i + 1]) / 4.0
	cine = {"via": v, "s": s, "t": 0.0, "f0": 66.0, "f1": 58.0}; if cual == "llave": cine.fin = _plataforma_de("llave").casa

func _en_via(v: Array, x: float) -> Vector3:
	var f := clampf(x, 0.0, 1.0) * (v.size() - 1); var i := mini(int(f), v.size() - 2); return v[i].lerp(v[i + 1], smoothstep(0.0, 1.0, f - i) * 0.5 + (f - i) * 0.5)

func orbita(c: Vector3, r0: float, r1: float, a0: float, a1: float, y0: float, y1: float, ym: float, s: float, f0: float, f1: float) -> void:
	cine = {"orb": true, "c": c, "r0": r0, "r1": r1, "a0": a0, "a1": a1, "y0": y0, "y1": y1, "ym": ym, "s": s, "t": 0.0, "f0": f0, "f1": f1}

func _espera(s: float) -> void:
	var t := 0.0
	while t < s and not saltar: await get_tree().process_frame; t += get_process_delta_time()

func _puente() -> void:
	modo = "cine"; jugador.estado = "cine"; hud.bandas(true); saltar = false; await _espera(0.9); var pu: Dictionary = mundo.puentes[isla]; var l := Vector3(-pu.d.z, 0, pu.d.x); var fin: Vector3 = mundo.islas[isla + 1].c
	if int(Partida.d.mundo) > 0: plano(pu.a - pu.d * 11.0 + l * 3.0 + Vector3(0, 4.2, 0), pu.a + pu.d * 2.0 + Vector3(0, 2.4, 0), pu.a - pu.d * 4.5 + l * 0.6 + Vector3(0, 2.4, 0), pu.b + Vector3(0, 3.0, 0), 3.4, 58, 50)
	else: plano(pu.a - pu.d * 7.0 + l * 6.0 + Vector3(0, 5.5, 0), pu.a + pu.d * 5.0, pu.a + pu.d * 1.0 + l * 11.0 + Vector3(0, 6.0, 0), fin + Vector3(0, 1, 0), 4.0, 60, 52)
	Sfx.en("temblor", pu.a, 2.0); var s := mundo.construir(isla); await _espera(maxf(3.6, s + 0.3))
	hud.rotulo(Partida.islas()[isla + 1].nombre, "Zona desbloqueada", 2.2); await _espera(1.5); cine = {}; hud.bandas(false); jugador.estado = "mover"; modo = "libre"; var d: Vector3 = pu.d; yaw = atan2(-d.x, -d.z); hud.pista("Cruza el puente" if int(Partida.d.mundo) == 0 else "Sigue adelante"); saltar = false; hud.estado_ronda()

func _llegada(k: int) -> void:
	if args.get("meta", "") in ["llave", "fin"]: print("[bot] BIEN llega a la zona %d en %.0f s con %d caidas" % [k + 1, t_total, caidas]); get_tree().quit()
	isla = k; ronda = int(Partida.d.ronda); mundo.tono_meta = k; _herrero(); jugador.curar(Partida.vida_max()); hud.rotulo(Partida.islas()[k].nombre, "Zona %d de %d" % [k + 1, mundo.ult + 1]); hud.pista("Golpea la campana, o dispárale, para empezar la ronda"); hud.estado_ronda(); Sfx.ui("ronda", -6.0); rutas.adornar(k); rutas.en_ruta = false; rutas.cp_i = -1

func _entrada_jefe() -> void:
	## The eight beats of a good boss entrance: no way back, build-up, reveal from the feet, name card, bar, music, scale, roar.
	modo = "cine"; jugador.estado = "cine"; hud.bandas(true); saltar = false; Sfx.musica(0.0, 0.0, 0.0); var q: Dictionary = mundo.islas[isla]; var c: Vector3 = q.c; var pu: Dictionary = mundo.puentes[isla - 1]
	var hacia: Vector3 = pu.d; golem = [Golem, Dragon, Payaso, Gusano, Faraon, Kraken][int(Partida.d.mundo)].new(); golem.preparar(self, isla); golem.position = Vector3(c.x, mundo.suelo(c), c.z) + hacia * 3.0; golem.rotation.y = atan2(-hacia.x, -hacia.z); golem.mira = -hacia; add_child(golem); golem.desmontar()
	jugador.global_position = c - hacia * 8.5 + Vector3(0, 0.4, 0); jugador.velocity = Vector3.ZERO; jugador.girar_a(hacia); jugador.reset_physics_interpolation(); var g := golem.global_position; var l := Vector3(-hacia.z, 0, hacia.x)
	plano(pu.b + hacia * 5.0 + l * 3.0 + Vector3(0, 3.2, 0), pu.b - hacia * 5.0, pu.b + hacia * 7.5 + l * 4.0 + Vector3(0, 4.2, 0), pu.b - hacia * 6.0 - Vector3(0, 2, 0), 2.2); mundo.derrumbar(isla - 1); rutas.hundir(); await _espera(2.1)
	Sfx.en("temblor", g, 8.0); plano(jugador.global_position - hacia * 3.4 + l * 1.7 + Vector3(0, 2.6, 0), g + Vector3(0, 1.2, 0), jugador.global_position - hacia * 2.6 + l * 1.5 + Vector3(0, 2.4, 0), g + Vector3(0, 1.6, 0), 1.7, 50, 46)
	for i in 6: if not saltar: Fx.sacudir(0.15 + 0.06 * i); Fx.particulas("polvo", g + Vector3(randf_range(-4, 4), 0, randf_range(-4, 4)), Vector3.UP, Color(0.55, 0.45, 0.55), 1.6); await _espera(0.27)
	golem.montar(2.4 if not saltar else 0.1); if int(Partida.d.mundo) == 0: plano(g - hacia * 5.2 + l * 1.2 + Vector3(0, 0.7, 0), g + Vector3(0, 0.6, 0), g - hacia * 6.4 + l * 1.6 + Vector3(0, 1.0, 0), g + Vector3(0, 4.6, 0), 3.0, 52, 58)
	elif int(Partida.d.mundo) == 1: plano(g - hacia * 13.0 + l * 4.0 + Vector3(0, 1.0, 0), g + Vector3(0, 12.0, 0), g - hacia * 14.0 + l * 2.0 + Vector3(0, 1.4, 0), g + Vector3(0, 4.6, 0), 2.6, 70, 62)
	elif int(Partida.d.mundo) == 3: plano(g - hacia * 9.0 + l * 4.5 + Vector3(0, 1.4, 0), g + Vector3(0, 0.4, 0), g - hacia * 10.0 + l * 3.6 + Vector3(0, 1.6, 0), g + Vector3(0, 4.4, 0), 2.4, 62, 62)
	elif int(Partida.d.mundo) == 4: plano(g + hacia * 2.0 + l * 4.0 + Vector3(0, 2.4, 0), g + hacia * 17.0 + Vector3(0, 3.0, 0), g - hacia * 9.0 + l * 3.0 + Vector3(0, 1.8, 0), g + Vector3(0, 5.6, 0), 3.0, 50, 62)
	elif int(Partida.d.mundo) == 5: plano(g - hacia * 10.0 + l * 7.0 + Vector3(0, 2.0, 0), g + Vector3(0, 0.5, 0), g - hacia * 14.0 + l * 5.0 + Vector3(0, 2.6, 0), g + Vector3(0, 5.0, 0), 3.0, 58, 66)
	else: plano(g - hacia * 5.0 + l * 4.2 + Vector3(0, 1.6, 0), g + Vector3(0, 1.6, 0), g - hacia * 12.5 + l * 2.5 + Vector3(0, 1.8, 0), g + Vector3(0, 4.6, 0), 3.0, 46, 64)
	await _espera(3.1)
	golem.encender(); Sfx.en("explosion", g, 2.0, 0.6); var lj: float = [6.6, 14.0, 13.0, 9.6, 10.5, 14.5][int(Partida.d.mundo)]; var hj: float = [4.0, 4.8, 4.9, 4.4, 4.4, 4.6][int(Partida.d.mundo)]; plano(g - hacia * lj - l * 2.4 + Vector3(0, 1.2, 0), g + Vector3(0, hj, 0), g - hacia * (lj + 0.8) - l * 2.8 + Vector3(0, 1.4, 0), g + Vector3(0, hj - 0.3, 0), 3.0, 50, 56); await _espera(0.6)
	hud.nombre_jefe(Partida.jefe()); await _espera(1.1); hud.jefe(1.0, true); Sfx.musica(0.0, 0.0, 1.0); golem.rugir(); Fx.fov_extra = 14.0; await _espera(1.5)
	if saltar: await get_tree().create_timer(0.9).timeout
	cine = {}; hud.bandas(false); jugador.estado = "mover"; modo = "ronda"; golem.estado = "va"; golem.espera = 1.0; golem.meta = golem.BASE.duplicate(); enemigos.append(golem); yaw = atan2(-hacia.x, -hacia.z); pitch = -0.3; hud.estado_ronda(); saltar = false

func _pon_mini(id: String, p: Vector3, n := 2) -> Mini:
	var m := Mini.new(); m.iniciar(self, id, n); m.position = Vector3(p.x, mundo.suelo(p), p.z); return m

func _entrada_mini(id: String) -> void:
	## Shorter than a boss entrance: drop in, name, bar, go.
	modo = "cine"; jugador.estado = "cine"; hud.bandas(true); saltar = false; Sfx.musica(0.0, 0.0, 0.0); mundo.barrera(true, isla); var c: Vector3 = mundo.islas[isla].c; var a: Vector3 = jugador.global_position - c; a.y = 0; a = a.normalized() if a.length() > 1.0 else Vector3(0, 0, 1); var l := Vector3(-a.z, 0, a.x); minis = []
	if id == "arana": var x := _pon_mini(id, c - a * 3.0 + l * 3.6); var y := _pon_mini(id, c - a * 3.0 - l * 3.6); y.hermana = x; add_child(y); x.hermana = y; x.set_meta("sola", true); add_child(x); minis = [x, y]
	else: var x := _pon_mini(id, c - a * 3.0); add_child(x); minis = [x]
	var h: Vector3 = mundo.contener(c + a * 7.5, isla, true, 1.5); h.y = mundo.suelo(h) + 0.05; jugador.global_position = h; jugador.velocity = Vector3.ZERO; jugador.reset_physics_interpolation(); jugador.girar_a(-a); mini_total = 0.0; var al: float = maxf(4.2, minis[0].alto); var g: Vector3 = c - a * 3.0
	for m in minis: m.mira = a; m.rotation.y = atan2(a.x, a.z); mini_total += m.vida_max * (1.0 if id != "oso" else 1.72); enemigos.append(m); m.reset_physics_interpolation()
	g.y = minis[0].position.y; plano(g + a * (al * 1.5 + 2.0) + l * 2.4 + Vector3(0, 0.8, 0), g + Vector3(0, al * 1.6, 0), g + a * (al * 1.6 + 2.4) + l * 2.0 + Vector3(0, 1.0, 0), g + Vector3(0, al * 0.55, 0), 1.3, 58, 50)
	for m in minis:
		var y: float = m.position.y; m.position.y = y + (16.0 if id != "topo" else 0.0); m.reset_physics_interpolation(); m.hondo = 1.0 if id == "topo" else 0.0; var t := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS); t.tween_interval(0.35 + 0.2 * minis.find(m)); if id == "topo": t.tween_property(m, "hondo", 0.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		else: t.tween_property(m, "position:y", y, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_callback(func(): m.bulto = 0.6; Sfx.en("golpe_pesado", m.global_position, 6.0, 0.8); Fx.anillo(m.global_position, 8.0, m.tono, 0.6); Fx.particulas("cascote", m.global_position, Vector3.UP); Fx.particulas("polvo", m.global_position, Vector3.UP, Color(0.9, 0.86, 0.8), 2.0); Fx.sacudir(0.8))
	await _espera(1.35); for m in minis: m.presentarse()
	hud.nombre_jefe(Partida.MINIS[id].nombre, "Mini jefe"); await _espera(0.5); hud.jefe(1.0, true); Sfx.musica(0.0, 1.0, 0.7); await _espera(1.4)
	if saltar: await get_tree().create_timer(0.9).timeout
	for m in minis: m.position.y = mundo.suelo(m.position); m.piso_y = m.position.y; m.hondo = 0.0; m.estado = "va"; m.espera = 0.6 + 0.8 * minis.find(m)
	cine = {}; hud.bandas(false); jugador.estado = "mover"; modo = "ronda"; yaw = atan2(a.x, a.z); pitch = -0.32; hud.estado_ronda(); saltar = false

func barra_mini() -> void:
	## One bar for all of them, counting the halves still inside Big Cuddles.
	var s := 0.0; for m in minis: if is_instance_valid(m) and not m.muerto: s += maxf(0.0, m.vida) + (m.vida_max * 0.72 if m.cual == "oso" and m.nivel == 2 else 0.0)
	hud.jefe(s / mini_total)

func mini_cae(m: Mini) -> void:
	if bot: print("[bot] MINI %s cae t=%.0f vida=%.0f/%.0f espada=%d" % [m.cual, t_total, jugador.vida, Partida.vida_max(), Partida.nivel("espada")])
	minis.erase(m); Fx.lento(0.15, 0.5); hud.destello(0.5, 0.3); Fx.empujon((jugador.global_position - m.global_position).normalized() * 0.5); var p := m.global_position
	if m.cual == "oso":
		if m.nivel == 2: for s in [-1.0, 1.0]: var x := _pon_mini("oso", mundo.contener(p + Vector3(2.6 * s, 0, 0), isla, true, 1.5), 1); add_child(x); x.estado = "va"; x.espera = 0.9 + 0.5 * s; x.bulto = 0.4; minis.append(x); enemigos.append(x)
		else: for s in [-1.0, 1.0]: crear("osito", mundo.contener(p + Vector3(1.2 * s, 0.2, 0), isla, true, 1.0), 3)
	m.reventar(); barra_mini(); if not minis.is_empty(): baja(m); return
	var nombre: String = Partida.MINIS[m.cual].nombre; hud.jefe(-1.0); hud.rotulo("¡%s ha caído!" % nombre, "", 1.5); Sfx.ui("tesoro", -4.0); Sfx.musica(0.4 if sup == null else 0.0, 0.6 if sup == null else 1.0, 0.0); if m.cual != "oso" and sup == null: for e in enemigos.duplicate(): if e is Enemigo: e.recibir(99999, Vector3(0, 4, 0), true)
	var cz := Modelos.pieza("corazon"); add_child(cz); cz.scale = Vector3.ONE * 2.0; cz.global_position = p + Vector3(0, 1, 0); almas_vivas.append({"m": cz, "v": Vector3(0, 7, 0), "x": 0, "t": 0.0, "iman": false})
	if m.cual in ["arana", "gata", "pinza"] and sup == null: rutas.cofre_suelo(Vector3(mundo.islas[isla].c.x, mundo.suelo(mundo.islas[isla].c), mundo.islas[isla].c.z), Vector3(0, 0, 1), 2 if m.cual == "arana" else 1)
	baja(m)

func grandes() -> Array:
	var v: Array = minis.filter(func(x): return is_instance_valid(x) and not x.muerto)
	if golem and is_instance_valid(golem): v.append(golem)
	return v

func jefe_cae() -> void:
	## Finale in five beats: frozen last blow, the boss's own way of dying, light breaking out, silence and blast, the hero.
	if sup: sup.jefe_muere(golem); return
	var g: Jefe = golem; enemigos.erase(g); cola = []; modo = "cine"; jugador.invul = 99.0; jugador.estado = "cine"; jugador.cargado = false; jugador._aura(false); jugador.tajo.visible = false; saltar = false; bonos.clear(); hud.jefe(0.0); hud.bandas(true); Sfx.musica(0.0, 0.0, 0.0)
	for e in enemigos.duplicate(): if e is Enemigo: e.recibir(99999, Vector3(0, 4, 0), true)
	for t in tiros: t.m.queue_free()
	tiros.clear(); charcos.clear(); var c := g.global_position; var h := jugador.global_position; var d := h - c; d.y = 0; d = d.normalized() if d.length() > 0.5 else Vector3(0, 0, 1); var l := Vector3(-d.z, 0, d.x); var al := g.alto; jugador.girar_a(-d)
	hud.destello(0.95); Sfx.ui("golpe_pesado", 4.0, 0.6); Fx.lento(0.06, 0.55); plano(h + d * 2.4 + l * 3.2 + Vector3(0, 1.0, 0), c + Vector3(0, al * 0.6, 0), h + d * 2.0 + l * 3.6 + Vector3(0, 0.9, 0), c + Vector3(0, al * 0.62, 0), 1.0, 62, 58); await _espera(0.55 * 0.06 + 0.1)
	hud.jefe(-1.0); Fx.lento(0.6, 1.0); var nv := Habilidades.nivel(); Partida.d.xp = int(Partida.d.xp) + int(250 * float(Partida.mundo().almas)); _sube_nivel(nv); g._agonia(); orbita(c, al * 2.3 + 3.0, al * 2.0 + 2.0, atan2(d.x, d.z) - 0.5, atan2(d.x, d.z) + 0.9, 2.0, al * 0.9, al * 0.5, g.dura_agonia + 0.2, 58, 54); await _espera(g.dura_agonia)
	c = g.global_position; g.rayos(2.5); Sfx.ui("carga_final", 2.0); orbita(c, al * 2.0 + 2.0, al * 1.5 + 2.0, atan2(d.x, d.z) + 0.9, atan2(d.x, d.z) + 1.7, 1.2, 1.0, al * 0.5, 2.5, 54, 40)
	for i in 10: if not saltar: Fx.sacudir(0.12 + 0.05 * i); Fx.particulas("magia", c + Vector3(randf_range(-3, 3), randf_range(0, al), randf_range(-3, 3)), Vector3.UP, g.tono, 1.6); await _espera(0.24)
	# One breath of silence, then everything.
	var lejos := h + d * 5.0; lejos = mundo.contener(lejos, isla, true, 1.0); h = mundo.contener(c + d * 8.0, isla, true, 1.5); h.y = mundo.suelo(h) + 0.05; jugador.global_position = h; jugador.reset_physics_interpolation(); jugador.girar_a(-d); plano(h + d * 4.6 + l * 0.9 + Vector3(0, 1.1, 0), c + Vector3(0, al * 0.45, 0), h + d * 6.4 + l * 1.2 + Vector3(0, 1.5, 0), c + Vector3(0, al * 0.6, 0), 2.4, 66, 74); await _espera(0.22)
	hud.destello(1.0, 1.1); Sfx.ui("supernova", 3.0); g._estalla(); Fx.sacudir(1.0); Fx.empujon(d * 1.4); Fx.lento(0.3, 0.7)
	for i in 5: Fx.anillo(c + Vector3(0, 0.4 * i, 0), 10.0 + 6.0 * i, g.tono.lightened(0.25 + 0.1 * i), 0.7 + 0.25 * i)
	var haz := rutas._haz(g.tono.lightened(0.3), 60.0, 3.4); add_child(haz); haz.position = c + Vector3(0, 30, 0); haz.scale = Vector3(0.05, 1, 0.05); var th := create_tween(); th.tween_property(haz, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); th.tween_interval(1.0); th.tween_property(haz, "scale", Vector3(0.01, 1, 0.01), 0.7); th.tween_callback(haz.queue_free); await _espera(2.3)
	Sfx.ui("superada"); Sfx.ui("tesoro", -3.0); Sfx.musica(1.0, 0.0, 0.0); for a in almas_vivas: a.iman = true
	jugador.girar_a(d); jugador.anim("Cheer", 0.15); jugador.columna.visible = true; jugador.columna.material_override.set_shader_parameter("color", Color("ffd87a")); orbita(h, 6.6, 5.3, atan2(d.x, d.z) - 0.7, atan2(d.x, d.z) + 0.35, 0.7, 1.5, 1.7, 3.4, 56, 46); hud.rotulo("¡%s ha caído!" % Partida.jefe(), "+%d almas   ·   +%d monedas" % [g.almas, 100 + 75 * int(Partida.d.mundo)], 2.6, 0.7)
	for i in 4: if not saltar: Fx.particulas("confeti", h + Vector3(randf_range(-2, 2), 3.5, randf_range(-2, 2)), Vector3.UP, Color.WHITE, 1.6); Fx.fuegos(c + Vector3(randf_range(-26, 26), randf_range(18, 30), randf_range(-26, 26))); await _espera(0.85)
	jugador.columna.visible = false; cine = {}; hud.bandas(false); jugador.estado = "mover"; saltar = false; cam_pos = Vector3.ZERO
	var t := t_total; if bot and args.bot != "viaje": print("[bot] VICTORIA t=%.0f vida=%.0f almas=%d espada=%d vida+=%d" % [t, jugador.vida, int(Partida.d.almas), Partida.nivel("espada"), int(Partida.d.vida)]); get_tree().quit(); return
	var w := int(Partida.d.mundo); Partida.d.vueltas[w] = Partida.vuelta() + 1; Partida.d.jefes = int(Partida.d.jefes) + 1; var tope := Partida.HISTORIA; var nuevo := w < tope - 1 and int(Partida.d.mundo_max) <= w; Partida.d.mundo_max = maxi(int(Partida.d.mundo_max), mini(tope - 1, w + 1)); Partida.d.isla = 0; Partida.d.ronda = 0; Partida.d.avance[w] = [0, 0]
	Partida.ir_a((w + 1) % tope); jugador.invul = 0.0; modo = "libre"; golem = null; mundo.abrir_portal(isla); var sig: Dictionary = Partida.MUNDOS[(w + 1) % tope]; hud.rotulo("Mapa desbloqueado" if nuevo else "Jefe derrotado", sig.nombre if nuevo else "El portal lleva a: " + String(sig.nombre), 3.0); hud.pista("Entra en el portal")

func _viajar() -> void:
	modo = "cine"; jugador.estado = "cine"; Sfx.ui("hechizo", 2.0, 0.6); Sfx.ui("superada", -4.0); Fx.sacudir(0.6); Fx.fov_extra = 40.0; hud.fundido(true); await get_tree().create_timer(0.9).timeout; reintentar(true)

func derrota() -> void:
	id_partida += 1; aguanta = 0.0; modo = "muerto"; Sfx.musica(0.0, 0.0, 0.0); Sfx.ui("muerte");
	if bot:
		print("[bot] DERROTA %s isla=%d ronda=%d t=%.0f espada=%d jefe=%.2f" % [minis.map(func(x): return "%s %.2f" % [x.cual, x.vida / x.vida_max]), isla + 1, ronda + 1, t_total, Partida.nivel("espada"), golem.vida / golem.vida_max if golem else 1.0])
		if sup: print("[bot] SUPERVIVIENTE oleada=%d bajas=%d t=%.0f" % [sup.ola, sup.bajas, sup.t])
		get_tree().quit(); return
	var fs := sup.termina() if sup else {}; Partida.guardar(); await get_tree().create_timer(1.6, true, false, true).timeout; hud.fin(false, fs)

func reintentar(directo := false) -> void:
	if sup: sup.termina()
	if Partida.superando() and not directo: Partida.salir_super(); Partida.guardar()
	if Partida.repaso_atras >= 0 and not Partida.repaso: Partida.d.mundo = Partida.repaso_atras; Partida.repaso_atras = -1
	if Partida.repaso and int(Partida.d.mundo) != 0: Partida.d.mundo = 0
	Partida.directo = directo; get_tree().paused = false; Engine.time_scale = 1.0; get_tree().reload_current_scene()

# --- Souls and projectiles ------------------------------------------------------------------------
func _quiza_bono(e) -> void:
	## About one pickup every ten kills; the longer without one, the likelier.
	sin_bono += 1; if modo != "ronda" or e.almas <= 1 and sin_bono < 8 or randf() > 0.02 + 0.014 * sin_bono or sueltos.size() >= 2: return
	var ks: Array = Partida.BONOS.keys().filter(func(k): return not bonos.has(k)); if ks.is_empty(): return
	var ki: String = ks.pick_random(); if ks.has("iman") and almas_vivas.size() > 30 and randf() < 0.5: ki = "iman"      # the more lies about, the likelier the magnet
	sin_bono = 0; soltar_bono(ki, mundo.contener(e.global_position if not e.caida else jugador.global_position + Vector3(2, 0, 0), isla, true, 1.5))

func soltar_bono(k: String, p: Vector3) -> void:
	p.y = mundo.suelo(p); var n := Node3D.new(); add_child(n); n.global_position = p; var m := Modelos.pieza("bono_" + k); m.position.y = 1.1; m.scale = Vector3.ONE * 1.35; n.add_child(m); var col: Color = Partida.BONOS[k].color
	var haz := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = 0.42; cm.bottom_radius = 0.6; cm.height = 9.0; cm.cap_top = false; cm.cap_bottom = false; haz.mesh = cm; haz.position.y = 4.5; haz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var s := ShaderMaterial.new(); s.shader = load("res://shaders/haz.gdshader"); s.set_shader_parameter("color", col); haz.material_override = s; n.add_child(haz)
	var l := OmniLight3D.new(); l.light_color = col; l.omni_range = 5.0; l.light_energy = 1.6; l.position.y = 1.2; n.add_child(l); n.scale = Vector3.ONE * 0.05; create_tween().tween_property(n, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	sueltos.append({"n": n, "m": m, "k": k, "t": 14.0}); Sfx.en("cura", p, 2.0, 1.25); Fx.anillo(p, 3.0, col, 0.6)

func _bonos(dt: float) -> void:
	for k in bonos.keys():
		bonos[k] -= dt; if bonos[k] <= 0.0: bonos.erase(k); Sfx.ui("ui_no", -10.0, 1.4)
	for s in sueltos.duplicate():
		s.t -= dt; s.m.rotation.y += dt * 2.2; s.m.position.y = 1.1 + 0.14 * sin(t_total * 3.0); s.n.visible = s.t > 4.0 or fmod(s.t, 0.3) > 0.11; var v: Vector3 = s.n.global_position - jugador.global_position; v.y = 0
		if v.length() < 1.5 and jugador.estado != "muerto": activar_bono(s.k); s.t = -1.0
		if s.t <= 0.0: sueltos.erase(s); s.n.queue_free()
	for c in charcos.duplicate():
		c.t -= dt; c.tic -= dt; var v: Vector3 = c.p - jugador.global_position; v.y = 0
		if c.tic <= 0.0: c.tic = 0.35; Fx.particulas("magia", c.p + Vector3(randf_range(-1, 1), 0.3, randf_range(-1, 1)), Vector3.UP, c.get("col", Color("7dffb0")), 1.5); if v.length() < c.r: jugador.recibir(c.x, c.p, 1.0)
		if c.t <= 0.0: charcos.erase(c)

func activar_bono(k: String) -> void:
	if k == "iman": Sfx.ui("campo", -2.0, 0.6); Fx.anillo(jugador.global_position, 22.0, Color("ff8a9a"), 0.9); Fx.anillo(jugador.global_position, 13.0, Color("8ff0ff"), 0.7)
	var b: Dictionary = Partida.BONOS[k]; bonos[k] = float(b.dura); hud.rotulo(b.nombre, b.texto, 0.9); Sfx.ui("mejora", -3.0, 1.2); Fx.anillo(jugador.global_position, 7.0, b.color, 0.6); Fx.particulas("magia", jugador.global_position + Vector3(0, 1.2, 0), Vector3.UP, b.color, 2.0); Fx.sacudir(0.35); Fx.lento(0.3, 0.2)

func veneno(p: Vector3, r: float, dura: float, x: float, col := Color("7dff9a")) -> void:
	Fx.peligro(p, r, 0.7, col); get_tree().create_timer(0.7, false).timeout.connect(func(): charcos.append({"p": p, "r": r, "t": dura, "tic": 0.0, "x": x, "col": col}); Fx.peligro(p, r, dura, col.darkened(0.15)); Sfx.en("onda", p, 0.0, 0.6))

func estallido(p: Vector3, r: float, x: float) -> void:
	## Bombs hurt everyone, so luring them into a crowd pays off.
	Fx.anillo(p, r * 1.4, Color("ff9a4a"), 0.45); Fx.particulas("fuego", p + Vector3(0, 0.8, 0), Vector3.UP, Color("ff8a2e"), 2.0); Fx.particulas("polvo", p, Vector3.UP, Color(0.8, 0.75, 0.75), 1.6); Fx.sacudir(0.45); Sfx.en("explosion", p, 0.0, 1.1, 0.04); var v := jugador.global_position - p; v.y = 0
	if v.length() < r: jugador.recibir(x, p, 13.0)
	for o in enemigos.duplicate():
		if o is Enemigo and not o.muerto: var q: Vector3 = o.global_position - p; q.y = 0; if q.length() < r + 0.4: o.recibir(Partida.dano(jugador.arma) * 2.2, q.normalized() * 9.0 + Vector3(0, 3, 0), true)

func soltar_almas(p: Vector3, n: int) -> void:
	var piezas := mini(n, 14)
	for i in piezas:
		var m := Modelos.pieza("alma"); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.scale = Vector3.ONE * (0.8 if n < 20 else 1.2); add_child(m); m.global_position = p; m.reset_physics_interpolation(); var a := randf() * TAU
		almas_vivas.append({"m": m, "v": Vector3(cos(a) * randf_range(2, 5), randf_range(5, 9), sin(a) * randf_range(2, 5)), "x": n / piezas + (1 if i < n % piezas else 0), "t": 0.0, "iman": false})
	if n < 20 and randf() < 0.09: var m := Modelos.pieza("corazon"); add_child(m); m.scale = Vector3.ONE * 1.6; m.global_position = p; almas_vivas.append({"m": m, "v": Vector3(0, 7, 0), "x": 0, "t": 0.0, "iman": false})

func _almas(dt: float) -> void:
	t_alma -= dt; if t_alma <= 0.0: racha_alma = 0
	var h := jugador.global_position + Vector3(0, 1.1, 0); var tira := bonos.has("iman"); var solas := 9.0 if sup == null else 20.0
	for a in almas_vivas.duplicate():
		if tira and not a.iman and a.t > 0.3: a.iman = true; a.t = maxf(a.t, 1.2)
		var m: Node3D = a.m; a.t += dt; var d := h - m.global_position; m.rotation.y += dt * 4.0
		if a.t > 0.55 and (d.length() < 5.5 + 2.5 * Habilidades.rango("h6") or a.iman or a.t > solas) and jugador.estado != "muerto": a.iman = true; a.v = a.v.lerp(d.normalized() * (10.0 + a.t * 7.0), 1.0 - exp(-9.0 * dt))
		else:
			a.v.y -= 20.0 * dt; if m.global_position.y < mundo.islas[isla].c.y + 0.6 and a.v.y < 0: a.v = Vector3(a.v.x * 0.5, -a.v.y * 0.4, a.v.z * 0.5)
		m.global_position += a.v * dt
		if a.iman and d.length() < 0.9:
			almas_vivas.erase(a); m.queue_free()
			if a.x == 0: jugador.curar(25.0); continue
			if a.x < 0: Partida.d.monedas = int(Partida.d.monedas) - int(a.x) * (2 if bonos.has("doble") else 1); Sfx.ui("moneda", -7.0, 1.0 + 0.04 * minf(racha_alma, 10)); racha_alma += 1; t_alma = 1.0; hud.monedas(true); continue
			var ga := float(a.x) * (2.0 if bonos.has("doble") else 1.0) * (1.0 + Habilidades.pct("h6")); Partida.d.almas = int(Partida.d.almas) + int(ga) + int(randf() < ga - int(ga)); t_alma = 1.2; Sfx.ui("alma%d" % mini(racha_alma, 7), -9.0); racha_alma += 1; Fx.particulas("magia", h, Vector3.UP, Color("4cc8ff"), 0.5) if racha_alma % 3 == 0 else null; hud.almas(true)

func proyectil(p: Vector3, d: Vector3, x: float, tipo: String, col: Color, alcance: float) -> void:
	var m: MeshInstance3D
	if tipo == "onda":
		m = MeshInstance3D.new(); m.mesh = Modelos.luna(Modelos.ARCOS.onda); var s: ShaderMaterial = jugador.tajo.material_override.duplicate(); s.set_shader_parameter("cabeza", 1.4); s.set_shader_parameter("cola", 3.0); s.set_shader_parameter("vida", 1.0); m.material_override = s; p.y -= 1.1; Sfx.en("onda", p)
	elif tipo == "posta": m = MeshInstance3D.new(); m.mesh = Fx._caja(Vector3(0.1, 0.1, 1.7)); m.material_override = Fx._solido(col, 1.7)
	else: m = Modelos.pieza("virote"); m.scale = Vector3.ONE * (1.3 if tipo == "virote" else 5.0)
	if tipo == "lanza": m.material_overlay = jugador.aura; var ll := OmniLight3D.new(); ll.light_color = col; ll.omni_range = 9.0; ll.light_energy = 4.0; m.add_child(ll)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); m.global_position = p; m.rotation.y = atan2(d.x, d.z); m.reset_physics_interpolation(); tiros.append({"m": m, "d": d, "x": x, "v": {"virote": 34.0, "posta": 48.0, "onda": 19.0, "lanza": 30.0}[tipo], "q": alcance, "tipo": tipo, "dados": {}, "malo": false, "col": col})

func bola(p: Vector3, d: Vector3, x: float, col := Color("6dff9a")) -> void:
	var m := Modelos.pieza("alma"); m.scale = Vector3.ONE * 1.9; m.material_overlay = Fx._solido(col, 1.5); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); m.global_position = p; m.reset_physics_interpolation(); tiros.append({"m": m, "d": d, "x": x, "v": 9.5, "q": 24.0, "tipo": "bola", "dados": {}, "malo": true, "col": col})

func soltar_monedas(p: Vector3, n: int) -> void:
	var k := mini(n, 10)
	for i in k:
		var m := Modelos.pieza("moneda"); m.scale = Vector3.ONE * 0.85; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); m.global_position = p; m.reset_physics_interpolation(); var a := randf() * TAU
		almas_vivas.append({"m": m, "v": Vector3(cos(a) * randf_range(2, 5), randf_range(6, 9), sin(a) * randf_range(2, 5)), "x": -(n / k + (1 if i < n % k else 0)), "t": 0.0, "iman": false})

func lanzar_bomba(de: Vector3, a: Vector3, x: float, dura: float) -> void:
	## Lobbed bomb: the circle shows where it lands.
	a.y = mundo.suelo(a); Fx.peligro(a, 2.3, dura); var m := Modelos.pieza("bomba"); m.scale = Vector3.ONE * 1.25; add_child(m); m.global_position = de; m.reset_physics_interpolation(); var h := maxf(4.0, de.y - a.y + 3.0)
	var t := m.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS); t.tween_method(func(k: float): var q := de.lerp(a, k); q.y = lerpf(de.y, a.y, k) + sin(k * PI) * h * 0.55; m.global_position = q; m.rotation += Vector3(0.12, 0.07, 0), 0.0, 1.0, dura); t.tween_callback(estallido.bind(a, 2.3, x)); t.tween_callback(m.queue_free)

func bala(p: Vector3, d: Vector3, x: float, col: Color) -> void:
	var m := Modelos.pieza("virote"); m.scale = Vector3.ONE * 1.5; m.material_override = Fx._solido(col, 1.4); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); m.global_position = p; m.rotation.y = atan2(d.x, d.z); m.reset_physics_interpolation(); tiros.append({"m": m, "d": d, "x": x, "v": 23.0, "q": 24.0, "tipo": "bala", "dados": {}, "malo": true, "col": col})

func _tiros(dt: float) -> void:
	for t in tiros.duplicate():
		var m: Node3D = t.m; m.global_position += t.d * t.v * dt; t.q -= t.v * dt; var fin: bool = t.q <= 0.0
		if t.malo:
			if t.tipo == "bola": m.rotation += Vector3(3, 5, 0) * dt
			var v := jugador.global_position + Vector3(0, 1.0, 0) - m.global_position
			if v.length() < 0.85:
				if jugador.recibir(t.x, m.global_position - t.d): jugador.frio = maxf(jugador.frio, float(t.get("frio", 0.0))); fin = true
				elif jugador.invul <= 0.0: fin = true
			if m.global_position.y < mundo.islas[isla].c.y - 0.2: fin = true
			if fin: Fx.particulas("magia", m.global_position, Vector3.UP, t.col)
		else:
			for e in enemigos.duplicate():
				if e.muerto or t.dados.has(e): continue
				var v: Vector3 = e.global_position - m.global_position; v.y = 0
				if t.tipo == "posta":
					if v.length() < e.radio + 0.55: tocadas += 1; jugador.picar(e, t.x, t.d * 3.0 if tocadas % 5 == 0 else Vector3.ZERO, t.col); fin = true; break
					continue
				if v.length() < e.radio + (0.45 if t.tipo == "virote" else 1.7):
					t.dados[e] = true; jugador.herir(e, t.x / Partida.dano(jugador.arma), t.d * (5.0 if t.tipo == "virote" else 8.0), t.tipo != "virote"); if t.tipo == "virote": _estalla_virote(t, e)
					if t.tipo == "virote" and Partida.nivel("ballesta") < 3 and t.dados.size() > int(Habilidades.valor("a3")): fin = true; break
			# Bolts ring the bell and break jars from afar.
			if not fin and not t.dados.has("campana"):
				var bc: Vector3 = mundo.islas[isla].campana - m.global_position; if Vector2(bc.x, bc.z).length() < 1.25: t.dados["campana"] = true; Fx.particulas("chispa", m.global_position, -t.d + Vector3.UP, Color("ffd97a"), 1.4); campana(); fin = t.tipo in ["virote", "posta"]
			if not fin and t.tipo in ["virote", "posta"] and modo == "libre": rutas.romper(m.global_position - Vector3(0, 0.6, 0), 0.95)      # jars break but never stop a bolt
			if t.tipo == "onda": m.material_override.set_shader_parameter("vida", clampf(t.q / 3.0, 0, 1))
		if fin: tiros.erase(t); m.queue_free()

func _estalla_virote(t: Dictionary, e) -> void:
	if Habilidades.rango("a8") == 0: return
	var p: Vector3 = t.m.global_position; Fx.anillo(p - Vector3(0, 0.9, 0), 3.0, Color("ffb04a"), 0.3); Fx.particulas("fuego", p, Vector3.UP, Color("ff9a3a"), 1.2); Sfx.en("explosion", p, -10.0, 1.7, 0.1, 0.06)
	for o in enemigos.duplicate(): if o != e and is_instance_valid(o) and not o.muerto and o.global_position.distance_to(p) < 2.6 + o.radio: var v: Vector3 = (o.global_position - p); v.y = 0; o.recibir(t.x * 0.5 * (1.0 + Habilidades.pct("a1")), v.normalized() * 4.0, false)

# --- Forge ----------------------------------------------------------------------------------------
func _para_tiempo(si: bool) -> void:
	## Survival never waits, except at the smith: everything pauses but this scene's own menus.
	if sup == null: return
	process_mode = Node.PROCESS_MODE_ALWAYS if si else Node.PROCESS_MODE_INHERIT
	for x in enemigos + [sup]: if is_instance_valid(x): x.process_mode = Node.PROCESS_MODE_PAUSABLE if si else Node.PROCESS_MODE_INHERIT
	get_tree().paused = si

func abrir_forja() -> void:
	_para_tiempo(true)
	modo = "forja"; jugador.estado = "cine"; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; Sfx.ui("ui_ok", -4.0); hud.forja(true); var q: Dictionary = mundo.islas[isla]; var d: Vector3 = q.forja_dir; var l := Vector3(-d.z, 0, d.x); var y: Vector3 = q.forja + Vector3(0, 2.3, 0)
	jugador.visible = false; plano(cam.global_position, cam.global_position - cam.global_basis.z * 5, y + d * 4.6 + Vector3(0, 0.7, 0) + l * 0.4, y + l * -1.5 + Vector3(0, -0.1, 0), 0.9, cam.fov, 50); exponer(jugador.arma)

func exponer(k: String) -> void:
	if expuesta: expuesta.queue_free(); expuesta = null
	if k in Partida.ORDEN:
		expuesta = Modelos.pieza("%s%d" % [k, Partida.tier(k)]); add_child(expuesta); expuesta.global_position = mundo.islas[isla].forja + Vector3(0, 1.75, 0); expuesta.scale = Vector3.ONE * 0.2; create_tween().tween_property(expuesta, "scale", Vector3.ONE * 1.05, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if k in ["ballesta", "lanzallamas"]: expuesta.global_position.y += 0.55

func forjar(k: String) -> bool:
	if not Partida.comprar(k): Sfx.ui("ui_no"); return false
	hud.almas(); var ap: AnimationPlayer = herrero.get_meta("ap"); var p: Vector3 = mundo.islas[isla].forja + Vector3(0, 1.6, 0)
	for i in 3:
		ap.stop(); ap.play("1H_Melee_Attack_Chop", 0.05, 2.4); await get_tree().create_timer(0.2).timeout; Sfx.en("yunque", p, 2.0, 1.0 + i * 0.12, 0.0); Fx.particulas("chispa", p, Vector3.UP, Color("ffb84d"), 1.4); Fx.sacudir(0.22 + 0.1 * i)
		if expuesta: Fx.flash(expuesta, 0.08)
		await get_tree().create_timer(0.17).timeout
	ap.play("Cheer", 0.15); ap.queue("Idle"); var col: Color = Partida.color(k) if k in Partida.ORDEN else Color("7dffa0"); Sfx.ui("mejora"); Fx.particulas("magia", p + Vector3(0, 0.6, 0), Vector3.UP, col, 2.0); Fx.anillo(p - Vector3(0, 1.3, 0), 6.0, col, 0.8); Fx.sacudir(0.4)
	if k in Partida.ORDEN:
		exponer(k); jugador.equipar(k)
		if expuesta: Fx.flash(expuesta, 0.25)
	else: jugador.vida = minf(Partida.vida_max(), jugador.vida + 25.0)
	get_tree().create_timer(1.8).timeout.connect(func(): if is_instance_valid(ap): ap.play("Idle", 0.3)); return true

func cerrar_forja() -> void:
	_para_tiempo(false); modo = "libre" if sup == null else "ronda"; if sup: jugador.invul = 1.5
	jugador.visible = true; jugador.estado = "mover"; cine = {}; hud.forja(false); if expuesta: expuesta.queue_free(); expuesta = null
	if not bot: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

var de_arbol := "libre"
func abrir_arbol() -> void:
	## The skill map opens at the smith, from the menu, or anywhere between rounds with H.
	de_arbol = modo; modo = "arbol"; hud.p_forja.visible = false; hud.menu.visible = false; if de_arbol == "libre": jugador.estado = "cine"
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; hud.l_pista.visible = false; hud.arbol.mostrar(true); Sfx.ui("ui_ok", -4.0)

func cerrar_arbol() -> void:
	hud.arbol.mostrar(false); modo = de_arbol; Sfx.ui("ui_ok", -8.0); jugador.vida = minf(jugador.vida, Partida.vida_max())
	match de_arbol:
		"titulo": hud.titulo(true)
		"forja": hud.forja(true)
		_: jugador.estado = "mover"; if not bot: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func abrir_vestidor() -> void:
	## The smith also keeps the wardrobe: the hero steps out in front of the forge and tries things on.
	hud.p_forja.visible = false; if expuesta: expuesta.queue_free(); expuesta = null
	var q: Dictionary = mundo.islas[isla]; var d: Vector3 = q.forja_dir; var p: Vector3 = q.forja + d * 3.4; p.y = mundo.suelo(p) + 0.05; jugador.global_position = p; jugador.velocity = Vector3.ZERO; jugador.reset_physics_interpolation(); jugador.visible = true; jugador.estado = "cine"; jugador.cargado = false; jugador._aura(false)
	modo = "vestidor"; cine = {}; giro_menu = 0.0; zoom_menu = 1.0; yaw = atan2(d.x, d.z); hud.menu.visible = true; hud.menu.ir("personaje"); hud.menu.pags.personaje.get_meta("listo").grab_focus(); Sfx.ui("ui_ok", -4.0)

func cerrar_vestidor() -> void:
	hud.menu.ir("inicio"); hud.menu.visible = false; giro_menu = 0.0; hud.armas(); yaw += PI; abrir_forja()

# --- Input ----------------------------------------------------------------------------------------
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: var s := 0.0026 * float(Partida.d.sens); yaw -= e.relative.x * s; pitch = clampf(pitch - e.relative.y * s, -1.15, 0.25)
	if modo in ["titulo", "vestidor"] and e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT: giro_menu += e.relative.x * 0.01
	var pulsa: bool = (e is InputEventKey and e.pressed and not e.echo) or (e is InputEventMouseButton and e.pressed) or (e is InputEventJoypadButton and e.pressed); if not pulsa: return
	var k: int = e.physical_keycode if e is InputEventKey else 0; var b: int = e.button_index if e is InputEventMouseButton else 0; var g: int = e.button_index if e is InputEventJoypadButton else -1
	if k == KEY_F11: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_WINDOWED)
	if modo == "cine":
		if k in [KEY_SPACE, KEY_ESCAPE, KEY_ENTER] or g == JOY_BUTTON_A: saltar = true
	elif modo == "titulo":
		if k == KEY_ESCAPE or g == JOY_BUTTON_B: hud.menu.ir("inicio")
	elif modo == "arbol":
		if k in [KEY_ESCAPE, KEY_H] or g == JOY_BUTTON_B: cerrar_arbol()
	elif modo == "vestidor":
		if k == KEY_ESCAPE or g == JOY_BUTTON_B: hud.menu.listo()
	elif modo == "forja":
		if k in [KEY_ESCAPE, KEY_E] or g == JOY_BUTTON_B: cerrar_forja()
	elif modo in ["libre", "ronda", "tutorial"]:
		if k == KEY_T and tutorial: tutorial.saltar(); return
		if k == KEY_ESCAPE or g == JOY_BUTTON_START: hud.pausa(true); return
		if b == MOUSE_BUTTON_LEFT or g == JOY_BUTTON_X or k == KEY_J: jugador.ctl.atacar = true
		if b == MOUSE_BUTTON_RIGHT or g == JOY_BUTTON_Y or k in [KEY_K, KEY_F]: jugador.ctl.especial = true
		if k == KEY_SPACE or g == JOY_BUTTON_A: jugador.ctl.saltar = true
		if k == KEY_R or g == JOY_BUTTON_LEFT_STICK or g == JOY_BUTTON_RIGHT_STICK: jugador.ctl.habilidad = true
		if k == KEY_H and modo == "libre" and not rutas.en_ruta: abrir_arbol(); return
		if k in [KEY_SHIFT, KEY_CTRL] or g == JOY_BUTTON_B: jugador.ctl.esquivar = true
		if k in [KEY_W, KEY_A, KEY_S, KEY_D, KEY_UP, KEY_LEFT, KEY_DOWN, KEY_RIGHT]:
			# Two quick taps of the same direction: dash that way.
			if k == toque_k and t_total - toque_t < 0.24: jugador.ctl.esquivar = true; toque_k = 0
			else: toque_k = k; toque_t = t_total
		if (k == KEY_E or g == JOY_BUTTON_DPAD_UP) and (modo == "libre" or sup):
			if cerca_forja(): abrir_forja()
			elif sup: sup.puertas.usar()
			elif sup == null and jugador.global_position.distance_to(mundo.islas[isla].campana) < 3.6: campana()
		for i in Partida.ORDEN.size(): if k == KEY_1 + i: cambiar(Partida.ORDEN[i])
		if b in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] or g in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER] or k == KEY_Q: _rota(1 if b == MOUSE_BUTTON_WHEEL_DOWN or g == JOY_BUTTON_RIGHT_SHOULDER or k == KEY_Q else -1)

func cambiar(a: String) -> void: if Partida.nivel(a) > 0 and jugador.estado == "mover" and jugador.arma != a: jugador.equipar(a); hud.armas()
func _rota(s: int) -> void:
	var i := Partida.ORDEN.find(jugador.arma)
	for k in Partida.ORDEN.size() - 1: i = posmod(i + s, Partida.ORDEN.size()); if Partida.nivel(Partida.ORDEN[i]) > 0: cambiar(Partida.ORDEN[i]); return
func cerca_forja() -> bool: return jugador.global_position.distance_to(mundo.islas[isla].forja) < 4.3

func _physics_process(dt: float) -> void:
	t_total += dt; if modo != "titulo": Partida.d.tiempo = float(Partida.d.get("tiempo", 0.0)) + dt
	if bot and args.has("dbg") and modo == "libre" and fmod(t_total, 2.0) < dt: print("[bot] libre isla=%d d.isla=%d hecho=%s ctl=%s pos=%s a=%s cruza=%s col=%s" % [isla, int(Partida.d.isla), mundo.puentes[0].hecho, jugador.ctl.mov, jugador.global_position, mundo.puentes[0].a, bot_ini, jugador.get_last_slide_collision().get_normal() if jugador.get_last_slide_collision() else null])
	if bot and fmod(t_total, 15.0) < dt: print("[bot] .. t=%.0f %s/%s isla=%d ronda=%d vida=%.0f enemigos=%d pos=%s" % [t_total, modo, jugador.estado, isla + 1, ronda + 1, jugador.vida, enemigos.size(), jugador.global_position.snapped(Vector3.ONE)])
	if args.has("tope") and t_total > float(args.tope): get_tree().quit()
	if modo in ["libre", "ronda", "tutorial"]:
		if args.has("lab"): hud.l_grande.visible = false; hud.l_sub.visible = false; hud.l_pista.visible = false; jugador.ctl.atacar = args.lab != "especial"; jugador.ctl.especial = args.lab == "especial"; jugador.energia = 100.0
		elif modo == "tutorial" and args.has("alumno") or args.has("alumno") and tutorial: _alumno(dt)
		elif bot: _bot(dt)
		else:
			var v := Vector2(float(Input.is_physical_key_pressed(KEY_D)) + float(Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A)) - float(Input.is_physical_key_pressed(KEY_LEFT)), float(Input.is_physical_key_pressed(KEY_S)) + float(Input.is_physical_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W)) - float(Input.is_physical_key_pressed(KEY_UP)))
			var s := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)); if s.length() > 0.2: v = s
			v = v.limit_length(1.0); jugador.ctl.mov = Vector3(v.x, 0, v.y).rotated(Vector3.UP, yaw)
			if huye != Vector3.ZERO: jugador.ctl.mov = huye
			var r := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)); if r.length() > 0.15: yaw -= r.x * dt * 3.0; pitch = clampf(pitch - r.y * dt * 2.0, -1.15, 0.25)
	else: jugador.ctl.mov = Vector3.ZERO
	jugador.ctl.mantiene = modo in ["libre", "ronda", "tutorial"] and (jugador.ctl.atacar if bot or args.has("alumno") else gatillo or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_physical_key_pressed(KEY_J) or Input.is_joy_button_pressed(0, JOY_BUTTON_X))
	(func(): jugador.ctl.atacar = false; jugador.ctl.especial = false; jugador.ctl.esquivar = false; jugador.ctl.saltar = false; jugador.ctl.habilidad = false).call_deferred()
	if modo == "ronda" and not cola.is_empty():
		t_sale -= dt; if t_sale <= 0.0 and enemigos.size() < 7 + 2 * mini(isla, 2): crear(cola.pop_back()); t_sale = randf_range(0.35, 1.0); hud.estado_ronda()
	if mundo.mapa == 3: mundo.calor_meta = 1.0 if rutas.en_ruta or cine.has("via") or args.has("planta") else 0.0
	if modo == "ronda" and aguanta > 0.0: _en_aguante(dt)
	if not vagones.is_empty(): _vagones(dt)
	if not (sup and get_tree().paused): _almas(dt); _tiros(dt); _bonos(dt)
	mundo.clima.global_position = jugador.global_position + Vector3(0, 4, 0)
	jugador.escudo_visual(float(bonos.get("escudo", 0.0)), dt)
	if modo == "libre" and interludio == "llave" and rutas.con_llave and rutas.candado and jugador.global_position.distance_to(rutas.candado.global_position) < 5.0 and jugador.is_on_floor(): _abre_cerrojo()
	if modo == "libre" and interludio == "parkour" and jugador.is_on_floor():
		var c2: Vector3 = mundo.islas[isla + 1].c; if Vector2(jugador.global_position.x - c2.x, jugador.global_position.z - c2.z).length() < float(mundo.islas[isla + 1].R) - 2.2 and absf(jugador.global_position.y - c2.y) < 1.2: interludio = ""; Partida.d.isla = isla + 1; Partida.d.ronda = 0; Partida.guardar(); _llegada(isla + 1)
	if modo == "libre" and mundo.portal and jugador.global_position.distance_to(mundo.portal.global_position) < 2.3: _viajar()
	if modo == "libre":
		var k := mundo.isla_en(jugador.global_position); if k == isla + 1 and int(Partida.d.isla) == k and Vector2(jugador.global_position.x - mundo.islas[k].c.x, jugador.global_position.z - mundo.islas[k].c.z).length() < float(mundo.islas[k].R) - 1.5: _llegada(k)

# --- Camera ---------------------------------------------------------------------------------------
func _process(dt: float) -> void:
	var real := dt / maxf(0.05, Engine.time_scale); ruido_t += real * 28.0; var p: Vector3; var m: Vector3; var f := 62.0
	if modo in ["titulo", "vestidor"]:
		# Hero in the foreground on the right, the way ahead behind.
		var h := jugador.global_position; var fr := Vector3(sin(yaw), 0, cos(yaw)); var la := Vector3(fr.z, 0, -fr.x); zoom_menu = lerpf(zoom_menu, 1.0 if hud.menu.pagina == "personaje" else 0.0, 1.0 - exp(-6.0 * real)); var d := lerpf(6.4, 4.7, zoom_menu); var vaiven := sin(Time.get_ticks_msec() * 0.0004) * 0.35
		p = h + fr * d + la * vaiven + Vector3(0, lerpf(1.5, 1.7, zoom_menu), 0); m = h + la * lerpf(-1.75, -1.15, zoom_menu) + Vector3(0, lerpf(1.95, 1.35, zoom_menu), 0); f = 48.0; jugador.girar_a(fr.rotated(Vector3.UP, giro_menu)); cam_pos = Vector3.ZERO
	elif args.has("planta"):
		# Whole map from above, or from a corner with --planta=x,y,z,mx,my,mz
		var q := String(args.planta).split_floats(","); hud.visible = false; p = Vector3(-30, 190, -80) if q.size() < 6 else Vector3(q[0], q[1], q[2]); m = Vector3(-30, 0, -81) if q.size() < 6 else Vector3(q[3], q[4], q[5]); f = 75.0; mundo.env.fog_enabled = q.size() >= 6
	elif args.has("postal"): var c: Vector3 = mundo.islas[isla].c; hud.visible = false; var po: Array = [[Vector3(17, 9, 27), Vector3(-3, 1.5, -6)], [Vector3(34, 24, 52), Vector3(-4, 2, -34)], [Vector3(20, 11, 30), Vector3(-10, 3, -24)], [Vector3(11, 5.5, 9), Vector3(-6, 2.2, -8)], [Vector3(17, 5.5, 24), Vector3(-3, 7.5, -22)], [Vector3(15, 9, 21), Vector3(-6, 3, -20)], [Vector3(26, 15, 34), Vector3(-8, 2, -14)]][mundo.mapa]; p = c + po[0]; m = c + po[1]; f = 50.0
	elif not cine.is_empty():
		cine.t += real; var k := smoothstep(0.0, 1.0, clampf(cine.t / cine.s, 0, 1)); 
		if cine.has("orb"): var an := lerpf(cine.a0, cine.a1, k); var rr := lerpf(cine.r0, cine.r1, k); p = cine.c + Vector3(sin(an) * rr, lerpf(cine.y0, cine.y1, k), cos(an) * rr); m = cine.c + Vector3(0, cine.ym, 0)
		elif cine.has("via"):
			var q := _en_via(cine.via, k * 0.94 - 0.0); var sig := _en_via(cine.via, k * 0.94 + 0.16); var at := q - sig; at.y = 0; at = at.normalized() if at.length() > 0.5 else Vector3(0, 0, 1); p = q + at * 11.0 + Vector3(0, 9.0, 0); m = sig + Vector3(0, 1.0, 0); if cine.has("fin"): m = m.lerp(cine.fin, smoothstep(0.35, 0.95, k)); p.y = minf(p.y, sig.y + 9.0)
			p = cam_pos.lerp(p, 1.0 - exp(-4.0 * real)) if cine.t > real * 1.5 else p; m = cam_mira.lerp(m, 1.0 - exp(-4.0 * real)) if cine.t > real * 1.5 else m
		else: p = cine.p0.lerp(cine.p1, k); m = cine.m0.lerp(cine.m1, k)
		f = lerpf(cine.f0, cine.f1, k); cam_pos = p; cam_mira = m
	else:
		var h := jugador.get_global_transform_interpolated().origin + Vector3(0, 1.75, 0); var d := Vector3(0, 0, 1).rotated(Vector3.RIGHT, pitch).rotated(Vector3.UP, yaw); var L := 8.2 if golem == null or not is_instance_valid(golem) else float({"golem": 11.5, "dragon": 13.0, "payaso": 14.0, "gusano": 13.5, "faraon": 13.5, "kraken": 15.5}.get(golem.tipo, 12.0)); if not minis.is_empty(): L = 10.5
		if L > 12.0: h.y += 1.3
		if rutas.en_ruta: L = 10.5
		abierto = lerpf(abierto, 2.6 if rutas.en_ruta else 1.0, 1.0 - exp(-4.0 * real)); RenderingServer.global_shader_parameter_set("agujero", abierto)
		if cam_pos == Vector3.ZERO: cam_mira = h
		cam_mira = cam_mira.lerp(h, 1.0 - exp(-14.0 * real)); var lado := Vector3(1, 0, 0).rotated(Vector3.UP, yaw) * 0.55; p = cam_mira + lado + d * L; var suelo := mundo.islas[isla].c.y + 0.5 as float; if salas.dentro: suelo = salas.c.y + 0.6
		if p.y < suelo and mundo.isla_en(p) >= 0 and not rutas.en_ruta: p.y = suelo
		if mundo.mapa > 0 and not rutas.en_ruta and jugador.global_position.y < mundo.islas[isla].c.y + 4.5:
			# Indoors: come closer instead of going through a wall.
			var q := L; while q > 2.6 and not mundo.dentro(cam_mira + lado + d * q): q -= 0.3
			cam_L = minf(q, lerpf(cam_L, q, 1.0 - exp(-5.0 * real))); p = cam_mira + lado * clampf(cam_L / 6.0, 0.2, 1.0) + d * cam_L + Vector3(0, clampf((6.0 - cam_L) * 0.28, 0.0, 1.2), 0); if p.y < cam_mira.y - 1.3: p.y = cam_mira.y - 1.3
		p.y = minf(p.y, mundo.techo(p)); cam_pos = p; m = cam_mira + lado
	f += Fx.fov_extra; var s := Fx.golpe_cam * Fx.golpe_cam; var n := func(o: float) -> float: return sin(ruido_t * 1.1 + o * 7.1) * 0.6 + sin(ruido_t * 2.3 + o * 3.7) * 0.4
	cam.global_position = p + Fx.empuje_cam; if p.distance_to(m) > 0.01: cam.look_at(m)
	cam.rotate_object_local(Vector3.RIGHT, n.call(1.0) * s * 0.035); cam.rotate_object_local(Vector3.UP, n.call(2.0) * s * 0.035); cam.rotate_object_local(Vector3.BACK, n.call(3.0) * s * 0.05); cam.fov = lerpf(cam.fov, f, 1.0 - exp(-12.0 * real)) if cine.is_empty() else f
	if expuesta: expuesta.rotation.y += real * 1.1; expuesta.position.y += sin(Time.get_ticks_msec() * 0.002) * 0.0008
	for gr in (grandes() if cine.is_empty() else []):
		# See through whatever part of the boss stands between the camera and the hero.
		var o := jugador.global_position + Vector3(0, 1.2, 0); var ej := (o - cam.global_position); var lo := ej.length(); ej /= maxf(lo, 0.1)
		for x in gr.mallas:
			if not is_instance_valid(x): continue
			var q: Vector3 = x.global_transform * x.mesh.get_aabb().get_center() - cam.global_position; var pr := q.dot(ej); x.transparency = move_toward(x.transparency, 0.72 if pr < lo - 1.0 and (q - ej * pr).length() < 2.0 or q.length() < 3.5 else 0.0, real * 5.0)
	herrero.visible = cam.global_position.distance_to(herrero.global_position + Vector3(0, 1.2, 0)) > 2.6
	if modo == "libre" or sup and modo == "ronda": hud.aviso_forja(cerca_forja())
	# Quality drops by itself when the frame rate does.
	if Engine.get_frames_per_second() < 43 and t_total > 6.0 and not args.has("shots"):
		fps_mal += real
		if fps_mal > 3.0 and get_viewport().scaling_3d_scale > 0.62: fps_mal = 0.0; get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR; get_viewport().scaling_3d_scale -= 0.12
	else: fps_mal = maxf(0.0, fps_mal - real)

# --- Bot: proves the demo can be beaten --------------------------------------------------------------
func _bot(dt: float) -> void:
	var c := jugador.ctl; var p := jugador.global_position; c.mov = Vector3.ZERO; bot_t -= dt; var torpe: bool = args.bot == "torpe"
	if modo == "libre":
		if interludio == "enigma":
			var qi := enigma.quiere() if enigma else -1; if qi < 0: return
			var en: Vector3 = enigma.piezas[qi].n.global_position; c.mov = _hacia(en) if p.distance_to(en) > 1.9 else Vector3.ZERO; jugador.girar_a(en - p) if c.mov == Vector3.ZERO else null; c.atacar = p.distance_to(en) < 2.1 and fmod(t_total, 0.7) < dt; return
		if interludio != "": _bot_ruta(dt); return
		if mundo.portal: c.mov = _hacia(mundo.portal.global_position); return
		if args.bot == "viaje" and isla == 0: print("[bot] BIEN viaje: mundo %d isla %d, jefes %d, vueltas %s, avance %s" % [int(Partida.d.mundo) + 1, isla + 1, int(Partida.d.jefes), Partida.d.vueltas, Partida.d.avance]); get_tree().quit(); return
		if int(Partida.d.isla) > isla:
			c.mov = _hacia(mundo.puentes[isla].a if p.distance_to(mundo.puentes[isla].a) > 2.0 and not bot_ini.has("cruza%d" % isla) else mundo.islas[isla + 1].c)
			if p.distance_to(mundo.puentes[isla].a) < 2.2: bot_ini["cruza%d" % isla] = true
		else:
			if not torpe:
				for k in ["espada", "vida", "espada", "energia"]: if Partida.coste(k) > 0 and int(Partida.d.almas) >= Partida.coste(k) and (k == "espada" or Partida.nivel("espada") >= 2): Partida.comprar(k); print("[bot] compra %s -> %d" % [k, int(Partida.d[k])]); jugador.equipar(jugador.arma)
			if args.has("arma"): jugador.equipar(args.arma) if jugador.arma != args.arma else null
			var b: Vector3 = mundo.islas[isla].campana; c.mov = _hacia(b)
			if args.has("dbg") and fmod(t_total, 1.0) < dt: print("[bot] campana=%s mov=%s p=%s" % [b, c.mov, p])
			if p.distance_to(b) < 2.7: c.atacar = fmod(t_total, 0.5) < dt; print("[bot] isla %d ronda %d t=%.0f vida=%.0f almas=%d" % [isla + 1, ronda + 1, t_total, jugador.vida, int(Partida.d.almas)]) if c.atacar and jugador.estado == "mover" else null
		return
	var e := jugador.objetivo(jugador.mira, 60.0)
	for x in enemigos: if x is Enemigo and x.tipo == "nido" and not x.muerto: e = x; break
	if e == null: return
	var v: Vector3 = e.global_position - p; v.y = 0; var l: float = v.length() - e.radio; var peligro := false; var huye := Vector3.ZERO
	for o in enemigos:
		if o is Enemigo and (o.estado == "avisa" and o.reloj < 0.18 or o.gira > 0.0) and o.global_position.distance_to(p) < 4.0: peligro = true; huye += (p - o.global_position).normalized()
	for t in tiros: if t.malo and t.m.global_position.distance_to(p) < 2.4: peligro = true; huye += t.d.cross(Vector3.UP)
	for gr in grandes(): if gr.estado == "ataque" and gr.debil == 1.0 and gr.global_position.distance_to(p) < 7.5: huye = (p - gr.global_position).normalized(); if fmod(t_total, 0.9) < dt * 3: peligro = true
	var lejos := 6.5 if jugador.arma == "ballesta" or bonos.has("minigun") else 3.4 if jugador.arma == "lanzallamas" else 1.4
	if peligro and not torpe and bot_t <= 0.0: huye.y = 0; c.mov = huye.normalized().rotated(Vector3.UP, 0.5); c.esquivar = true; bot_t = 0.55
	elif l > lejos: c.mov = v.normalized()
	elif jugador.arma == "ballesta" and l < 4.5: c.mov = -v.normalized().rotated(Vector3.UP, 0.7)
	if l < lejos + (8.0 if lejos > 6.0 else 1.8 if lejos > 3.0 else 1.2): c.atacar = true
	if jugador.energia >= 50.0 and l < 5.0 and not torpe: c.especial = true
	if Partida.d.activa != "" and jugador.t_hab <= 0.0 and l < 7.0: c.habilidad = true
	for q in olas: var fo: float = (p - mundo.islas[isla].c).dot(q.d) - q.s; if fo > 0.0 and fo < 4.2 and jugador.is_on_floor() and not torpe: c.saltar = true; c.esquivar = false
	for m in minis: if is_instance_valid(m) and m.cual == "pinza" and m.debil == 1.0 and l < 3.5 and not torpe: c.saltar = jugador.is_on_floor(); c.atacar = not jugador.is_on_floor() and jugador.velocity.y < 6.0
	if golem and is_instance_valid(golem) and not torpe and (golem.ultimo in ["coletazo", "carrusel", "ondas", "mirada", "estrella"] and golem.estado == "ataque") and jugador.is_on_floor(): c.saltar = true; c.esquivar = false

func _hacia(q: Vector3) -> Vector3: var v := q - jugador.global_position; v.y = 0; return v.normalized() if v.length() > 0.4 else Vector3.ZERO

func _prueba_brote() -> void:
	## Every arrival in front of the camera, and what must hold while it lasts: --super --jugar --prueba_brote
	await get_tree().create_timer(1.0).timeout; var ok := func(n: String, x: bool, v = "") -> void: print("[bot] %s %s %s" % ["BIEN" if x else "MAL ", n, v])
	jugador.invul = 99999.0; sup.t_sale = 9999.0; sup.t_ola = 9999.0; for e in enemigos.duplicate(): e.queue_free()
	enemigos.clear(); var h: Vector3 = jugador.global_position; var ad: Vector3 = -cam.global_basis.z; ad.y = 0; ad = ad.normalized(); var la := ad.cross(Vector3.UP); var ks := ["zombi", "hechicera", "esbirro", "murci", "calabaza", "zombigordo", "mago", "zombicorre", "sabueso"]; var v: Array = []
	for i in ks.size(): var p: Vector3 = h + ad * (6.0 + 3.5 * (i % 2)) + la * (i - 3.5) * 2.3; p.y = mundo.suelo(p) + 0.05; v.append(crear(ks[i], p, -1, "ardiente" if i == 5 else ""))
	await get_tree().create_timer(0.4).timeout; ok.call("avisan antes de verse", v.all(func(e): return e.oculto and not e.modelo.visible))
	var antes: Array = v.map(func(e): return e.vida); for e in v: jugador.herir(e, 5.0, Vector3.FORWARD, true)
	ok.call("dentro no reciben golpes", range(v.size()).all(func(i): return v[i].vida == antes[i])); await get_tree().create_timer(1.25).timeout
	for e in v: ok.call("sale entero: " + e.clase, is_instance_valid(e) and not e.muerto and not e.oculto and e.modelo.visible and e.estado != "nace" and absf(e.modelo.position.y) < 0.01 and e.talla == 1.0, e.estado)
	ok.call("el campeon lleva su aro", v[5].aro != null); await get_tree().create_timer(0.6).timeout; ok.call("no quedan agujeros", get_children().filter(func(x): return x is Brote).is_empty())
	var peor := 99.0; for i in 200: jugador.velocity = Vector3(8, 0, 0).rotated(Vector3.UP, randf() * TAU); peor = minf(peor, sup._sitio().distance_to(jugador.global_position))
	ok.call("ninguno se abre encima", peor > 7.0, "%.1f m" % peor)
	for e in enemigos.duplicate(): e.queue_free()
	enemigos.clear(); for q in ["rattle", "clank", "oso", "topo", "arana"]:
		sup._jefe(q); await get_tree().create_timer(2.0).timeout; ok.call("sale mini jefe " + q, not minis.is_empty() and minis.all(func(m): return m.visible and m.estado != "cine" and absf(m.global_position.y - mundo.suelo(m.global_position)) < 1.5), minis.map(func(m): return [m.visible, m.estado, snappedf(m.global_position.y - mundo.suelo(m.global_position), 0.1)])); for m in minis: m.queue_free()
		minis.clear(); enemigos.clear()
	sup._grande(2); await get_tree().create_timer(3.5).timeout; ok.call("sale Mister Boing", golem != null and golem.visible and absf(golem.global_position.y - mundo.suelo(golem.global_position)) < 1.5, golem.estado)
	get_tree().quit()

func _prueba_caza() -> void:
	## Runs away in a straight line from each kind, 8 m ahead: only the hound may catch the hero. --super --jugar --prueba_caza
	await get_tree().create_timer(1.0).timeout; sup.t_sale = 9999.0; sup.t_ola = 9999.0; sup.t_caja = 9999.0; var o := Vector3.ZERO; var d := Vector3.FORWARD
	for i in 6: sup.puertas.abre(i, true)
	for i in 4000:      # a clear lane, 46 m long
		o = Vector3(randf_range(-40, 40), 0, randf_range(-40, 40)); d = Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU)
		if range(24).all(func(n): var p: Vector3 = o + d * 2.0 * n; return p.length() < 54.0 and not mundo.islas[0].obst.any(func(x): return Vector2(p.x - x.x, p.z - x.z).length() < x.r + 1.6)): break
	for k in ["zombi", "zombicorre", "sabueso"] if args.prueba_caza != "sabueso" else ["sabueso"]:
		for e in enemigos.duplicate(): e.queue_free()
		enemigos.clear(); turnos.clear(); jugador.invul = 0.0; jugador.vida = 9999.0; jugador.velocity = Vector3.ZERO; var q := o + d * 8.0; q.y = mundo.suelo(q) + 0.3; jugador.global_position = q; yaw = atan2(-d.x, -d.z) + PI; var p := o; p.y = mundo.suelo(o) + 0.1; var e := crear(k, p); await get_tree().create_timer(Brote.AVISO + Brote.SALE + 0.1).timeout
		var t := 0.0; while t < 5.4 and jugador.vida >= 9999.0: huye = d; await get_tree().physics_frame; t += 1.0 / 60.0
		huye = Vector3.ZERO; var pilla := jugador.vida < 9999.0; print("[bot] %s %s %s (%.1f s, a %.1f m; el heroe corrio %.0f m)" % ["BIEN" if pilla == (k == "sabueso") else "MAL ", k, "te pilla corriendo" if pilla else "no te alcanza", t, e.global_position.distance_to(jugador.global_position), jugador.global_position.distance_to(q)])
	# And it can be dodged: a roll to the side when it barks.
	var fallos := 0; jugador.vida = 9999.0; var e2: Enemigo = enemigos[-1]
	for i in 8:
		while e2.estado != "avisa" and is_instance_valid(e2): await get_tree().physics_frame
		await get_tree().create_timer(0.24).timeout; var v0 := jugador.vida; huye = d.cross(Vector3.UP) * (1.0 if i % 2 == 0 else -1.0); await get_tree().physics_frame; jugador._esquivar(); await get_tree().create_timer(0.9).timeout; huye = Vector3.ZERO; fallos += int(jugador.vida < v0)
	print("[bot] %s esquivar el salto: %d mordiscos de 8" % ["BIEN" if fallos <= 2 else "MAL ", fallos]); get_tree().quit()

func _prueba_minigun() -> void:
	## --super --jugar --prueba_minigun
	await get_tree().create_timer(1.0).timeout; var ok := func(n: String, x: bool, v = "") -> void: print("[bot] %s %s %s" % ["BIEN" if x else "MAL ", n, v])
	jugador.invul = 99999.0; sup.t_sale = 9999.0; sup.t_ola = 9999.0; for e in enemigos.duplicate(): e.queue_free()
	enemigos.clear(); var ad := Vector3(-sin(yaw), 0, -cos(yaw)); var h: Vector3 = jugador.global_position; var p := h + ad * 11.0; p.y = mundo.suelo(p) + 0.1; var e := crear("zombigordo", p); e.vida = 1e6; e.vida_max = 1e6; e.vel = 0.0; await get_tree().create_timer(1.6).timeout
	ok.call("sin minigun no hay balas", tiros.is_empty()); activar_bono("minigun"); yaw += float(args.get("lado", "0")); await get_tree().create_timer(0.8).timeout; gatillo = true; await get_tree().create_timer(3.0).timeout
	ok.call("hace dano sin gastar nada", e.vida < 1e6, "%.0f por segundo con fuerza %.0f" % [(1e6 - e.vida) / 2.75, Partida.fuerza()]); ok.call("se ve en la mano y esconde el arma", jugador.fuego_m != null and not jugador.malla_arma.visible)
	huye = ad.cross(Vector3.UP); var x0 := jugador.global_position; await get_tree().create_timer(1.0).timeout; ok.call("corre mientras dispara", jugador.global_position.distance_to(x0) > 3.0 and jugador.disparando and jugador.ap.current_animation.begins_with("Running_Strafe") and jugador.torso.is_playing(), jugador.ap.current_animation)
	huye = Vector3.ZERO; jugador._esquivar(); await get_tree().create_timer(0.1).timeout; ok.call("puede esquivar", jugador.estado == "esquivar"); await get_tree().create_timer(8.0).timeout
	ok.call("se acaba y vuelve el arma", not bonos.has("minigun") and jugador.fuego_m == null and jugador.malla_arma.visible and not jugador.torso.is_playing()); gatillo = false; await get_tree().create_timer(1.0).timeout; ok.call("no quedan balas", tiros.is_empty()); get_tree().quit()

func _prueba_sala() -> void:
	## Finds the secret room of a map, wins its game and comes back: --mundo=N --isla=Z --jugar --prueba_sala  (Z: see Salas.SALAS)
	var ok := func(n: String, x: bool, v = "") -> void: print("[bot] %s %s %s" % ["BIEN" if x else "MAL ", n, v])
	await get_tree().create_timer(1.4).timeout; var g := {}; for q in rutas.botin: if q.q == "grieta" and q.has("sala"): g = q
	ok.call("hay una pared agrietada", not g.is_empty()); if g.is_empty(): get_tree().quit(); return
	var p: Vector3 = g.n.position + g.mira * 1.8; p.y = mundo.suelo(p) + 0.2; jugador.global_position = p; jugador.girar_a(-g.mira); await get_tree().create_timer(0.3).timeout; ok.call("se llega andando", jugador.global_position.distance_to(p) < 0.8 and jugador.is_on_floor())
	for i in 5: rutas.romper(jugador.global_position, 2.6, -g.mira, 1.0); await get_tree().create_timer(0.1).timeout
	ok.call("se rompe a golpes", salas.puerta != null); await get_tree().create_timer(1.6).timeout; jugador.global_position = salas.puerta.position + Vector3(0, 0.3, 0); await get_tree().create_timer(1.6).timeout; ok.call("la puerta lleva a la sala", salas.dentro and jugador.is_on_floor() and jugador.global_position.y > 200.0); var de: Vector3 = jugador.global_position; huye = Vector3(0, 0, 1); salas.t_puerta = 9.0; await get_tree().create_timer(1.0).timeout; huye = Vector3.ZERO; ok.call("no te caes por el borde", Vector2(jugador.global_position.x - salas.c.x, jugador.global_position.z - salas.c.z).length() <= Salas.R + 0.1); jugador.global_position = de; var t := 0.0; var m0 := int(Partida.d.monedas); var t_g := 0.0
	while not salas.ganado and t < 120.0:
		await get_tree().physics_frame; t += 1.0 / 60.0; t_g -= 1.0 / 60.0; var h: Vector3 = jugador.global_position - salas.c; huye = Vector3.ZERO; jugador.invul = 0.0
		match String(salas.dato().juego):
			"lluvia": if salas.bien_i == 0: var v: Vector3 = salas.objetivo - jugador.global_position; v.y = 0; huye = v.normalized() if v.length() > 0.5 else Vector3.ZERO
			"luces": if not salas.camino.is_empty() and t_g <= 0.0: t_g = 0.5; var i: int = salas.camino[0]; jugador.global_position = salas.c + Vector3(4.6, 0.2, 5.0); await get_tree().create_timer(0.1).timeout; jugador.global_position = salas.c + Vector3((i % 3 - 1) * 2.7, 0.2, (i / 3 - 1) * 2.7 - 1.0); await get_tree().create_timer(0.1).timeout; jugador.global_position = salas.c + Vector3(4.6, 0.2, 5.0)
			"patos": if salas.bien_i >= 0 and t_g <= 0.0: t_g = 1.2; salas.golpeado(salas.bien_i)
			"topos": if salas.bien_i >= 0 and t_g <= 0.0: t_g = 0.4; jugador.global_position = salas.objetivo + Vector3(0, 0.1, 1.6); jugador.girar_a(Vector3(0, 0, -1)); jugador.ctl.atacar = true
			"losas": if hud.l_pista.text.begins_with("¡Ahora") and t_g <= 0.0: t_g = 0.12; var i: int = salas.camino[clampi(salas.get_meta("k", 0), 0, salas.camino.size() - 1)]; salas.set_meta("k", int(salas.get_meta("k", 0)) + 1); jugador.global_position = salas.c + Vector3((i % 5 - 2) * 2.45, 0.1, 5.0 - (i / 5) * 2.45)
			"comba": var ph := atan2(-h.z, h.x); if fposmod(ph - salas.angulo, PI) / salas.giro < 0.24 and jugador.is_on_floor(): jugador.ctl.saltar = true
	huye = Vector3.ZERO; ok.call("se gana: " + String(salas.dato().juego), salas.ganado, "en %.0f s" % t); await get_tree().create_timer(2.6).timeout; var pr: String = salas.dato().premio; ok.call("gorro en el vestuario", Partida.tiene("cabeza", pr) and mundo.mapa in Partida.d.salas); ok.call("300 monedas", int(Partida.d.monedas) >= m0 + 250, int(Partida.d.monedas) - m0)
	Partida.d.look.cabeza = pr; jugador.vestir(); if args.has("foto"): await get_tree().create_timer(0.4).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://shots/sala%d.png" % (mundo.mapa + 1))
	jugador.global_position = salas.salida.position + Vector3(0, 0.3, 0); salas.t_puerta = 0.0; await get_tree().create_timer(1.8).timeout; ok.call("se vuelve a la zona", not salas.dentro and jugador.global_position.y < 60.0 and modo == "libre" and mundo.isla_en(jugador.global_position) == isla); campana(); ok.call("y la campana sigue funcionando", modo in ["ronda", "cine"]); get_tree().quit()

func _prueba_llamas() -> void:
	## --super --jugar --prueba_llamas --lanzallamas=5 --arma=lanzallamas
	await get_tree().create_timer(1.0).timeout; var ok := func(n: String, x: bool, v = "") -> void: print("[bot] %s %s %s" % ["BIEN" if x else "MAL ", n, v])
	jugador.invul = 99999.0; sup.t_sale = 9999.0; sup.t_ola = 9999.0; Partida.d.arma = "lanzallamas"; jugador.equipar("lanzallamas"); hud.armas(); for e in enemigos.duplicate(): e.queue_free()
	enemigos.clear(); var ad := Vector3(-sin(yaw), 0, -cos(yaw)); var la := ad.cross(Vector3.UP); var h: Vector3 = jugador.global_position; var v: Array = []
	for q in [[4.0, 0.0, "zombi"], [4.4, 1.3, "zombigordo"], [4.4, -1.3, "esbirro"], [12.0, 0.0, "zombi"], [-4.0, 0.0, "zombi"]]: var p: Vector3 = h + ad * q[0] + la * q[1]; p.y = mundo.suelo(p) + 0.1; var e := crear(q[2], p); e.vida = 1e6; e.vida_max = 1e6; e.vel = 0.0; e.espera = 9999.0; v.append(e)
	yaw += float(args.get("lado", "0")); await get_tree().create_timer(1.6).timeout; gatillo = true; await get_tree().create_timer(2.0).timeout
	ok.call("quema a los tres de delante", v.slice(0, 3).all(func(e): return e.vida < 1e6 and e.fuego > 0.0), "%.0f por segundo a cada uno (dano %d)" % [(1e6 - v[0].vida) / 2.0, int(Partida.dano("lanzallamas"))]); ok.call("no llega a lo lejos ni atras", v[3].vida == 1e6 and v[4].vida == 1e6)
	if Partida.nivel("lanzallamas") >= 3: ok.call("el fuego azul frena", v[0].helado > 0.0)
	var t := 2.0; while not jugador.ahogado and t < 8.0: await get_tree().create_timer(0.1).timeout; t += 0.1
	ok.call("se recalienta", jugador.ahogado, "a los %.1f s" % t); await get_tree().create_timer(0.3).timeout; ok.call("y deja de echar fuego", not jugador.disparando and not jugador.llama.emitting); await get_tree().create_timer(1.6).timeout; ok.call("se enfria solo y sigue", not jugador.ahogado and jugador.disparando)
	gatillo = false; await get_tree().create_timer(0.5).timeout; ok.call("al soltar guarda el arma en la mano", jugador.fuego_m == null and jugador.malla_arma.visible); for e in v: e.fuego = 0.0
	var x0: float = v[0].vida; jugador.energia = 100.0; jugador._cargar(); jugador.buffer = 0.2; await get_tree().create_timer(3.4).timeout; ok.call("tornado", not jugador.cargado and x0 - v[0].vida > Partida.dano("lanzallamas") * 10.0, "%.0f de dano" % (x0 - v[0].vida)); await get_tree().create_timer(0.6).timeout; get_tree().quit()

func _prueba_puertas() -> void:
	## Gates of survival, with the real E key: --super --jugar --prueba_puertas
	var ok := func(n: String, x: bool, v = "") -> void: print("[bot] %s %s %s" % ["BIEN" if x else "MAL ", n, v])
	var tecla := func(k: int) -> void:
		for on in [true, false]: var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = on; Input.parse_input_event(e); await get_tree().create_timer(0.06).timeout
	await get_tree().create_timer(1.2).timeout; var pu: Puertas = sup.puertas; jugador.invul = 99999.0; sup.t_sale = 9999.0; sup.t_ola = 9999.0; sup.t_caja = 9999.0; for e in enemigos.duplicate(): e.queue_free()
	enemigos.clear(); var pon := func(p: Vector3) -> void: p.y = mundo.suelo(p) + 0.3; jugador.global_position = p; jugador.velocity = Vector3.ZERO; await get_tree().create_timer(0.15).timeout
	var plano := func(p: Vector3) -> float: return Vector2(p.x, p.z).length()
	var choca: Array = mundo.islas[0].obst.filter(func(o): var p := Vector3(o.x, 0, o.z); var l: float = p.length(); if l < 20.0: return false; if absf(l - Puertas.RH) < o.r + 0.4: return true; return l > Puertas.RH and Puertas.ZONAS.any(func(z): return p.dot(Puertas.dir(z.a)) > 0.0 and absf(p.dot(Puertas.dir(z.a + 90.0))) < o.r + 0.4))
	ok.call("ningun objeto dentro de un muro", choca.is_empty(), choca.map(func(o): return [snappedf(o.x, 0.1), snappedf(o.z, 0.1), o.r]))
	ok.call("cerrado, todo sale en la plaza", range(300).all(func(_i): return plano.call(sup._sitio()) < Puertas.RH))
	for i in 6: await pon.call(Puertas.dir(Puertas.ZONAS[i].puerta) * 20.0); huye = Puertas.dir(Puertas.ZONAS[i].puerta); await get_tree().create_timer(1.0).timeout; huye = Vector3.ZERO; ok.call("puerta cerrada: " + Puertas.ZONAS[i].nombre, plano.call(jugador.global_position) < Puertas.RH, "%.1f m, %s" % [plano.call(jugador.global_position), hud.l_pista.text])
	Partida.d.almas = 0; await tecla.call(KEY_E); ok.call("sin almas no abre", pu.cuantas() == 0)
	for k in 6:
		var i: int = [4, 3, 2, 1, 0, 5][k]; var z: Dictionary = Puertas.ZONAS[i]; var pr := pu.precio(); Partida.d.almas = pr + 7; await pon.call(Puertas.dir(z.puerta) * 20.5); await get_tree().create_timer(0.1).timeout; await tecla.call(KEY_E); ok.call("E abre y cobra: " + z.nombre, pu.abiertas[i] and int(Partida.d.almas) == 7, "%d almas" % pr); await get_tree().create_timer(2.3).timeout
		huye = Puertas.dir(z.puerta); await get_tree().create_timer(2.6).timeout; huye = Vector3.ZERO; ok.call("se pasa andando", plano.call(jugador.global_position) > 30.0 and Puertas.zona(jugador.global_position) == i, "%.0f m" % plano.call(jugador.global_position))
		if k == 0:
			for lado in [z.de, z.a]: var q := Puertas.dir(lado) * 42.0; q = pu.limita(q + Puertas.dir(lado + 90.0) * 3.0 * (1.0 if lado == z.de else -1.0), 0.7); await pon.call(q); huye = Puertas.dir(lado + 90.0) * (-1.0 if lado == z.de else 1.0); await get_tree().create_timer(1.2).timeout; huye = Vector3.ZERO; ok.call("el muro del lado aguanta", Puertas.zona(jugador.global_position) == i)
			await pon.call(Puertas.dir(z.puerta) * 37.0); sup.toque = 9999.0; var es: Array = []
			for w in 12: var p := Puertas.dir(30.0 * w) * (8.0 + 6.5 * (w % 3)); p.y = mundo.suelo(p) + 0.1; var e := crear("zombicorre", p); e.vel = 5.0; es.append(e)
			await get_tree().create_timer(14.5).timeout; var fuera: Array = es.filter(func(e): return Puertas.zona(e.global_position) != i or plano.call(e.global_position) < Puertas.RH); ok.call("doce enemigos entran por la puerta", fuera.is_empty(), fuera.map(func(e): return [e.global_position.snapped(Vector3.ONE * 0.1), e.estado])); sup.toque = 0.0
			for e in es: enemigos.erase(e); e.queue_free()
		if k == 1: ok.call("cae el muro entre vecinas", not pu.lindes[i].visible); await pon.call(Puertas.dir(z.a - 4.0) * 40.0); huye = Puertas.dir(z.a + 90.0); await get_tree().create_timer(1.4).timeout; huye = Vector3.ZERO; ok.call("y se pasa de una a otra", Puertas.zona(jugador.global_position) == 4)
	ok.call("todas abiertas, sin muros", range(6).all(func(i): return not pu.muros[i].visible and not pu.lindes[i].visible)); await get_tree().create_timer(3.2).timeout
	# What each zone sells.
	var v: Array = []; jugador.vida = 5.0
	for i in 6:
		bonos.clear(); await pon.call(pu._sitio(i) + Vector3(0.8, 0, 0.8))
		if i in [0, 5]:
			for e in enemigos.duplicate(): e.queue_free()
			enemigos.clear(); v = []; for w in 4: var p := pu._sitio(i) + Vector3(-3.0 + 2.0 * w, 0.1, 5.0); p.y = mundo.suelo(p) + 0.1; var e := crear("zombigordo", p); e.vida = 1e6; e.vida_max = 1e6; e.vel = 0.0; v.append(e)
			await get_tree().create_timer(1.7).timeout
		await get_tree().create_timer(0.3).timeout; var c := pu.coste(i); Partida.d.almas = c; sueltos.clear(); jugador.t_grito = 0.0; await tecla.call(KEY_E); await get_tree().create_timer(0.3 if i != 5 else 3.6).timeout
		var bien: bool = [func(): return v.all(func(e): return e.congelado > 3.0), func(): return jugador.vida_extra, func(): return sueltos.size() + bonos.size() > 0, func(): return jugador.t_grito > 25.0, func(): return jugador.vida == Partida.vida_max(), func(): return v.any(func(e): return e.vida < 1e6)][i].call()
		ok.call("%s: %s" % [Puertas.ZONAS[i].puesto, Puertas.ZONAS[i].que], bien and int(Partida.d.almas) < c, "%d almas" % c)
	Partida.d.almas = 9999; var a0 := int(Partida.d.almas); await tecla.call(KEY_E); ok.call("hay que esperar para repetir", int(Partida.d.almas) == a0)
	jugador.invul = 0.0; jugador.recibir(99999.0, jugador.global_position + Vector3(1, 0, 0)); ok.call("la vida extra te levanta", jugador.estado != "muerto" and jugador.vida > 1.0 and not jugador.vida_extra); get_tree().quit()

func _muestra_tajo() -> void:
	## Swings the whole combo of the weapon at nothing, to look at the slash frame by frame: --jugar --muestra_tajo --arma=espada
	await get_tree().create_timer(3.4).timeout; yaw = float(args.get("lado", "0"))
	for i in 12:
		jugador.global_position = mundo.islas[isla].c + Vector3(0, 0.3, 6); jugador.velocity = Vector3.ZERO; jugador.mira = Vector3(0, 0, -1); jugador.ctl.atacar = true; await get_tree().physics_frame; jugador.ctl.atacar = true; print("[bot] golpe %d f=%d" % [jugador.paso_combo, Engine.get_process_frames()]); await get_tree().create_timer(0.5).timeout

func _capturas() -> void:
	## --shots=3,8,12 saves real frames and the frame rate.
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://shots")); var pre: String = args.get("pre", "s"); var ini := Time.get_ticks_msec(); var fr := 0; var tiempos: Array = []; var u := Time.get_ticks_usec()
	for x in String(args.shots).split(","):
		while (Time.get_ticks_msec() - ini) / 1000.0 < float(x): await get_tree().process_frame; fr += 1; var w := Time.get_ticks_usec(); tiempos.append(w - u); u = w
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://shots/%s_%s.png" % [pre, x]); u = Time.get_ticks_usec()
	tiempos.sort(); print("[fps] mediana %.0f, p95 %.0f, dibujos %d, tris %d" % [1e6 / tiempos[tiempos.size() / 2], 1e6 / tiempos[int(tiempos.size() * 0.95)], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)]); get_tree().quit()

func camino(i: int) -> Array[int]:
	var r: Array[int] = []; var k := i
	while k >= 0: r.push_front(k); k = int(rutas.plats[k].de)
	return r

func _meta_final() -> int:
	for i in rutas.plats.size(): if rutas.plats[i].op.has("llave") or rutas.plats[i].op.has("fin"): return i
	return -1

func _bot_ruta(dt: float) -> void:
	## Climbs a route jump by jump: if the bot can do it with plain and double jumps, so can a player.
	var c := jugador.ctl; var p := jugador.global_position; var z: Vector3 = mundo.islas[isla].c; br_t += dt
	if rutas.con_llave and rutas.candado and args.get("meta", "") != "1":
		if args.get("meta", "") == "llave" and not bot_ini.has("ll"): bot_ini.ll = true; print("[bot] LLEGA a la llave en %.0f s con %d caidas" % [t_total, caidas])
		if not rutas.en_ruta: c.mov = _hacia(rutas.candado.global_position); return
		var u: Dictionary = rutas.plats[-1]; c.mov = _hacia(u.n.position) if u.lista else Vector3.ZERO; if jugador.is_on_floor() and u.lista and p.distance_to(u.n.position) < 4.0: c.saltar = true
		return
	if br.is_empty():
		var fin := -1; var quiero: String = args.get("meta", ""); if quiero in ["llave", "fin"]: quiero = ""
		for i in rutas.plats.size(): var d := rutas.plats[i]; if quiero != "" and (d.op.has("cofre") and str(int(d.op.cofre)) == quiero or quiero == "4" and d.op.has("pato")): fin = i
		if fin < 0: for i in rutas.plats.size(): var d := rutas.plats[i]; if d.op.has("llave") or d.op.has("fin"): fin = i
		br = camino(fin); br_k = 0; br_t = 0.0; print("[bot] ruta %s: %d plataformas" % [interludio, br.size()])
	if br_k > 0 and br_k < br.size() and jugador.is_on_floor() and not rutas.en_ruta and p.y < z.y + 0.9: print("[bot] cae al suelo yendo a %d" % br_k); caidas += 1; br_k = 0; rutas.cp_i = -1
	if br_t > 75.0 or caidas > 25: print("[bot] ATASCADO en la plataforma %d de %d, caidas=%d pos=%s" % [br_k, br.size(), caidas, p]); get_tree().quit(); return
	if br_k >= br.size() and args.get("meta", "") in ["1", "2", "3"] and not Partida.d.tesoros.is_empty():
		# With the relic: fall once on purpose, come back to the chest, take the spring, then finish the main way.
		if not bot_ini.has("tirado"): bot_ini.tirado = true; bot_ini.erase("volvio"); jugador.global_position += Vector3(0, -25, 0); return
		if not bot_ini.has("volvio"):
			for x in rutas.plats: if x.tipo == "vuelta" and x.de == br[-1]: c.mov = _hacia(x.n.position); c.saltar = jugador.is_on_floor() and p.distance_to(x.n.position) < 4.0
			return
		print("[bot] VUELVE del cofre %s a %s" % [args.meta, p.snapped(Vector3.ONE)]); var tras: int = bot_ini.volvio; args.meta = "llave" if interludio == "llave" else "fin"; br = camino(_meta_final()); br_k = br.find(tras) + 1; br_t = 0.0; rutas.cp_i = tras; return
	if br_k >= br.size():
		if args.has("meta") and not args.meta in ["llave", "fin"]: print("[bot] %s cofre %s: %.0f s, %d caidas, tesoros=%s" % ["BIEN" if not Partida.d.tesoros.is_empty() else "MAL", args.meta, br_t, caidas, Partida.d.tesoros]); get_tree().quit(); return
		c.mov = _hacia(mundo.islas[isla + 1].c if interludio == "parkour" else z); if jugador.is_on_floor() and interludio == "parkour" and p.distance_to(rutas.plats[br[-1]].n.position) > 0.9 or jugador.velocity.y < 0.0 and not jugador.dos and jugador.aire: c.saltar = true
		return
	var d := rutas.plats[br[br_k]]; var q: Vector3 = d.n.position; var v := q - p; var h := v.y; v.y = 0; var l := v.length(); var r: float = d.r
	if l < r * (0.8 if d.tipo != "viga" else 2.0) + (0.8 if d.tipo == "xl" else 0.0) and absf(h) < 0.6 and jugador.is_on_floor() and d.tipo != "bote" or d.tipo == "bote" and jugador.resorte > 0.0 and l < r + 1.0: br_k += 1; br_t = 0.0; print("[bot] piso %d %s" % [br_k - 1, p.snapped(Vector3.ONE * 0.1)]) if args.has("dbg") else null; return
	if args.has("dbg") and br_t > 6.0 and fmod(t_total, 1.0) < dt: print("[bot] espera %d %s l=%.1f h=%.1f suelo=%s est=%s ruta=%s p=%s q=%s vel=%s" % [br_k, d.tipo, l, h, jugador.is_on_floor(), jugador.estado, rutas.en_ruta, p.snapped(Vector3.ONE * 0.1), q.snapped(Vector3.ONE * 0.1), jugador.velocity.snapped(Vector3.ONE * 0.1)])
	c.mov = v.normalized() * clampf(l / 0.8, 0.0, 1.0); var qued := rutas.resta(d); var suelo := jugador.is_on_floor()
	var aqui: Dictionary = rutas.plats[br[maxi(0, br_k - 1)]]
	for x in [d, aqui]:
		# Sweeping arm about to arrive: hop.
		if suelo and x.has("brazo") and Vector2(p.x - x.casa.x, p.z - x.casa.z).length() < 4.0:
			var w: float = x.op.barre; var ph := atan2(-(p.z - x.casa.z), p.x - x.casa.x); var falta := fposmod((ph - rutas.giro_brazo(x)) * signf(w), PI) / absf(w); if falta < 0.26: c.saltar = true; return
	if suelo and aqui.op.has("dardos") and rutas.dardo(aqui) > rutas.DARDOS - 0.12: c.saltar = true; return
	if rutas.calma(aqui) < 0.35 and suelo and not d.has("fuego"): c.saltar = true
	if suelo and br_k > 0 and h > 0.6 and l < r + 1.2: c.saltar = true; return
	if suelo:
		if br_k == 0: c.saltar = l < r + 3.4
		else:
			var o: Vector3 = p - aqui.n.position; o.y = 0; var borde := o.dot(v.normalized()); var lim: float = float(aqui.r) - 0.35
			if aqui.tipo == "viga": lim = maxf(0.2, 2.3 * absf((aqui.vigas as Vector3).dot(v.normalized())))
			var hueco := l + borde - lim - r; var movil: bool = d.mov.length() > 3.0 or d.op.has("orb") or d.op.has("cab") or aqui.mov.length() > 3.0 or aqui.op.has("orb") or aqui.op.has("cab")
			var arde := rutas.calma(d); var da := rutas.dardo(d); if qued < 1.3 or arde < 1.2 or da < 9.0 and (da < 0.3 or da > 1.7) or movil and (hueco > (4.6 if mundo.mapa != 5 else 7.4) or h > (2.6 if mundo.mapa != 5 else 4.6) or h < -4.0): c.mov = _hacia(aqui.n.position) * 0.9; return
			if borde > lim: c.saltar = true
	elif jugador.velocity.y < 1.0 and not jugador.dos and (l > r + 0.9 or h > -0.2): c.saltar = true

func _alumno(_dt: float) -> void:
	## Follows the lesson on screen: proves the tutorial can be finished.
	var c := jugador.ctl; var t: String = hud.lec.t; var p := jugador.global_position; var suelo := jugador.is_on_floor(); c.mov = Vector3.ZERO
	if t != ruido_leccion: ruido_leccion = t; print("[bot] leccion t=%.0f: %s" % [t_total, t])
	if hud.lec.ok or fmod(t_total, 0.4) > 0.02 and not t.begins_with("Soy") and not t.begins_with("Mueve") and not t.begins_with("Dale") and not t.begins_with("Toma") and not t.begins_with("Ven a mi") and not t.begins_with("Cada"): return
	if t.begins_with("Soy"): c.mov = _hacia(tutorial.meta)
	elif t.begins_with("Mueve"): yaw += 0.03
	elif t.begins_with("¡Salta"): c.saltar = suelo
	elif t.begins_with("En el aire"): c.saltar = true
	elif t.begins_with("Esquiva") or t.begins_with("El rojo"): c.mov = Vector3(sin(t_total), 0, cos(t_total)); c.esquivar = true
	elif t.begins_with("Dale") or t.begins_with("Cada"): _al_muneco(p)
	elif t.begins_with("Salta y"): c.saltar = suelo; c.atacar = not suelo
	elif t.begins_with("Barra"): c.especial = true
	elif t.begins_with("Estás"): c.atacar = true
	elif (t.begins_with("Toma") or t.begins_with("Ven a mi tienda")) and modo == "libre":
		c.mov = _hacia(mundo.islas[0].forja)
		if cerca_forja() and jugador.is_on_floor(): _compras_alumno()
func _compras_alumno() -> void:
	## Goes through the whole shop with its real buttons.
	abrir_forja(); var pasos: Array = [["compra", 1.0], ["Habilidades", 3.2], ["foto", 1.2], ["aprende", 0.6], ["volver", 2.2], ["Aspecto", 1.6], ["foto", 1.4], ["listo", 1.0], ["cerrar", 2.4]]
	for q in pasos:
		await get_tree().create_timer(q[1]).timeout
		match q[0]:
			"compra": if not Partida.repaso: hud._compra(Partida.d.arma)
			"Habilidades", "Aspecto": hud.p_forja.get_meta(q[0]).pressed.emit()
			"aprende": hud.arbol._sube()
			"volver": cerrar_arbol()
			"listo": hud.menu.listo()
			"cerrar": cerrar_forja()
			"foto": if DisplayServer.get_name() != "headless": await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://shots/tu_%d.png" % (0 if modo == "arbol" else 1))
var ruido_leccion := ""
func _al_muneco(p: Vector3) -> void:
	var e := tutorial.muneco; if e == null: return
	var l := p.distance_to(e.global_position); jugador.ctl.mov = _hacia(e.global_position) if l > 2.0 else Vector3.ZERO; jugador.ctl.atacar = l < 2.6
