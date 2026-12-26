class_name Tutorial
extends Node
## Grumbolt the smith teaches one thing at a time, and waits until it has been done.
var juego
var muneco: Node3D
var golpes := 0
var danado := false
var vivo := true
var meta := Vector3.ZERO

class Diana extends Node3D:
	## Training dummy: answers like an enemy but never dies.
	var vida := 1e9
	var vida_max := 1e9
	var muerto := false
	var radio := 0.6
	var alto := 2.2
	var vuela := 0.0
	var estado := "va"
	var gira := 0.0
	var reloj := 9.0
	var tut
	var m: MeshInstance3D
	var g := 0.0
	var vg := 0.0
	func _ready() -> void: m = Modelos.pieza("muneco"); add_child(m); set_meta("mallas", [m])
	func _physics_process(dt: float) -> void: vg += (-g * 160.0 - vg * 7.0) * dt; g += vg * dt; m.rotation.x = g
	func congelar(_s: float) -> void: pass
	func arder(_x: float) -> void: pass
	func recibir(_x: float, _e: Vector3, fuerte: bool, _c := false, dot := false) -> void:
		if dot: return
		vg -= 5.0 if not fuerte else 9.0; Fx.flash(self, 0.07); tut.golpes += 1

func empezar() -> void:
	var j: Jugador = juego.jugador; var hud: Hud = juego.hud; var c: Vector3 = juego.mundo.islas[0].c; juego.modo = "tutorial"; hud.estado_ronda(); hud.pista("T para saltar el tutorial"); await _pausa(1.2)
	# 1. Move to the light.
	meta = c + (juego.mundo.puentes[0].d as Vector3).rotated(Vector3.UP, 0.9) * 7.0; var haz: MeshInstance3D = juego.rutas._haz(Color("ffd25a"), 9.0, 0.9); juego.add_child(haz); haz.position = meta + Vector3(0, 4.5, 0)
	if not await _leccion("Soy Grumbolt, el herrero. Ven hasta la luz.", ["W", "A", "S", "D"], 1, func() -> int: return int(Vector2(j.global_position.x - meta.x, j.global_position.z - meta.z).length() < 1.6)): haz.queue_free(); return
	haz.queue_free()
	if not await _leccion("Mueve la cámara y mira a tu alrededor.", ["Ratón"], 1, func() -> int: return int(_girado())): return
	# 2. Jump, double jump, dodge.
	var antes := [false, 0]
	if not await _leccion("¡Salta! Hazlo tres veces.", ["Espacio"], 3, _cuenta.bind(antes, "aire")): return
	antes = [false, 0]
	if not await _leccion("En el aire, salta otra vez para llegar más alto.", ["Espacio", "Espacio"], 2, _cuenta.bind(antes, "dos")): return
	antes = [false, 0]
	if not await _leccion("Esquiva con Shift o tocando dos veces W. Nada te toca.", ["Shift", "W", "W"], 3, _cuenta.bind(antes, "esq")): return
	# 3. The red circle.
	var n := 0; var fallos := 0
	while n < 3:
		hud.leccion("El rojo avisa de un golpe. ¡Sal antes de que se llene!", ["Shift"], n, 3); var p := j.global_position; Fx.peligro(p, 2.4, 1.15 + 0.25 * mini(fallos, 3)); Sfx.en("aviso", p, -4.0); await _pausa(1.15 + 0.25 * mini(fallos, 3))
		if not _sigue(): return
		Fx.anillo(p, 3.0, Color("ffb09a")); Fx.particulas("cascote", p, Vector3.UP); Sfx.en("golpe_pesado", p); Fx.sacudir(0.3); var v := j.global_position - p; v.y = 0
		if v.length() < 2.4 and j.estado != "esquivar": fallos += 1; j.empellon(v.normalized() * 6.0, 1.0); Fx.texto(j.global_position + Vector3(0, 2.8, 0), "¡Casi!", 38, Color("ff9a8a"))
		else: n += 1; Sfx.ui("bien", -4.0, 1.0 + 0.08 * n)
		await _pausa(0.7)
		if not _sigue(): return
	# 4. Fight the dummy.
	muneco = Diana.new(); muneco.tut = self; juego.add_child(muneco); var d := (c - j.global_position); d.y = 0; muneco.global_position = c + Vector3(0, 0.05, 0) if d.length() > 4.0 else c + d.normalized() * 5.0; muneco.global_position.y = juego.mundo.suelo(muneco.global_position); muneco.look_at(Vector3(j.global_position.x, muneco.global_position.y, j.global_position.z)); muneco.rotate_y(PI); juego.enemigos.append(muneco); Fx.particulas("polvo", muneco.global_position); Fx.anillo(muneco.global_position, 3.0, Color("ffd25a"))
	if not await _leccion("Dale al muñeco. Tres golpes seguidos hacen un combo.", ["Clic"], 9, func() -> int: return golpes): return
	antes = [false, 0]
	if not await _leccion("Salta y golpea en el aire: caes en picado.", ["Espacio", "Clic"], 2, _cuenta.bind(antes, "pic")): return
	# 5. The power bar.
	if not await _leccion("Cada golpe llena la barra de Poder, abajo a la izquierda. ¡Llénala!", ["Clic"], 1, func() -> int: j.energia = minf(j.energia, 50.0) if j.energia > 50.0 else j.energia; return int(j.energia >= 50.0 or j.cargado)): return
	if not await _leccion("Barra llena. Cárgate de poder.", ["F"], 1, func() -> int: j.energia = maxf(j.energia, 50.0) if not j.cargado else j.energia; return int(j.cargado)): return
	if not await _leccion("Estás cargado: tu siguiente golpe es el especial. ¡Suéltalo!", ["Clic"], 1, func() -> int: return int(not j.cargado)): return
	await _pausa(1.4); juego.enemigos.erase(muneco); Fx.particulas("confeti", muneco.global_position + Vector3(0, 1, 0), Vector3.UP, Color.WHITE, 1.4); Sfx.en("rompe", muneco.global_position); muneco.queue_free(); muneco = null
	# 6. Forge.
	juego.modo = "libre"
	var ar: String = Partida.d.arma
	if Partida.nivel(ar) == 1 and not Partida.repaso:
		Partida.d.almas = maxi(int(Partida.d.almas), Partida.coste(ar)); hud.almas(true)
		if not await _leccion("Toma unas almas. Ven a mi forja y mejora %s." % {"espada": "la espada", "martillo": "el martillo", "ballesta": "la ballesta", "lanzallamas": "el lanzallamas"}[ar], ["E"], 1, func() -> int: return int(Partida.nivel(ar) > 1)): return
	elif not await _leccion("Ven a mi tienda. Aquí se compra todo.", ["E"], 1, func() -> int: return int(juego.modo == "forja")): return
	# 7. The rest of the shop: skills and clothes.
	if not Partida.repaso and Habilidades.puntos() == 0 and Habilidades.gastados() == 0: Partida.d.xp = Habilidades.xp_de(2)
	var gasta := Habilidades.gastados(); var hay := Habilidades.puntos() > 0
	if not await _leccion("Las armas cuestan almas. Mira ahora las habilidades.", ["Habilidades"], 1, func() -> int: return int(juego.modo == "arbol")): return
	if hay and not await _leccion("Tienes un punto: aprende algo.", ["Aprender"], 1, func() -> int: return int(Habilidades.gastados() > gasta)): return
	if not Partida.repaso and int(Partida.d.monedas) < 150: Partida.d.monedas = 150; hud.monedas(true)
	if not await _leccion("Vuelve y entra en Aspecto: la ropa se paga con monedas.", ["Volver", "Aspecto"], 1, func() -> int: return int(juego.modo == "vestidor")): return
	if not await _leccion("Pruébate lo que quieras y pulsa Listo.", ["Listo"], 1, func() -> int: return int(juego.modo != "vestidor")): return
	if not await _leccion("Vuelve a mi tienda siempre que quieras. Ciérrala y a pelear.", ["Volver"], 1, func() -> int: return int(juego.modo == "libre")): return
	_fin(true)

func _cuenta(antes: Array, que: String) -> int:
	## How many times the hero has done something since the lesson began.
	var n: int = juego.jugador.cuenta[que]
	if not antes[0]: antes[0] = true; antes[1] = n
	return n - int(antes[1])

func _girado() -> bool: return absf(wrapf(juego.yaw - _yaw0, -PI, PI)) > 0.9
var _yaw0 := 0.0

func _sigue() -> bool: return vivo and is_inside_tree()
func _pausa(s: float) -> void: await get_tree().create_timer(s, false).timeout

func _leccion(texto: String, teclas: Array, total: int, mide: Callable) -> bool:
	var ant := -1; _yaw0 = juego.yaw; golpes = 0
	while _sigue():
		var n: int = clampi(mide.call(), 0, total)
		if n != ant: juego.hud.leccion(texto, teclas, n, total); if ant >= 0 and n > ant and n < total: Sfx.ui("bien", -8.0, 0.9 + 0.5 * n / total)
		ant = n
		if n >= total: Sfx.ui("bien", -2.0); Sfx.ui("control", -6.0); juego.hud.leccion_ok(); await _pausa(0.85); return _sigue()
		await get_tree().physics_frame
	return false

func saltar() -> void: if vivo: vivo = false; _fin(false)

func _fin(entero: bool) -> void:
	vivo = false; juego.hud.leccion("", [], 0, 0); Partida.d.tutorial = true; if muneco and is_instance_valid(muneco): juego.enemigos.erase(muneco); muneco.queue_free()
	if Partida.repaso: Partida.repaso = false; juego.hud.rotulo("Tutorial completado" if entero else "Tutorial cerrado", "", 1.2); await _pausa(1.8); juego.reintentar(); return
	Partida.guardar(); juego.modo = "libre"; juego.hud.rotulo("¡Listo para pelear!" if entero else "A pelear", "Golpea la campana para empezar la primera ronda", 2.4); juego.hud.pista("Golpea la campana para empezar la ronda"); juego.hud.estado_ronda(); juego.tutorial = null; queue_free()
