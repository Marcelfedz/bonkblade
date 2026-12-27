class_name Enemigo
extends CharacterBody3D
## Every enemy: approach, warn, strike, recover. Skeletons and cursed guards use animated characters;
## toys and gargoyles are built from parts and moved by code (_mueve_partes).
## Attack animation and reach.
const GOLPE := {"esbirro": ["1H_Melee_Attack_Chop", 1.9], "picaro": ["1H_Melee_Attack_Stab", 2.2], "guerrero": ["2H_Melee_Attack_Chop", 3.0], "mago": ["Spellcast_Shoot", 14.0], "bomba": ["1H_Melee_Attack_Chop", 2.2], "bruja": ["Spellcast_Raise", 17.0],
	"guardia": ["1H_Melee_Attack_Slice_Diagonal", 2.2], "ballestero": ["1H_Ranged_Shoot", 15.0], "verdugo": ["2H_Melee_Attack_Chop", 3.2], "hechicero": ["Spellcast_Shoot", 14.0], "gargola": ["", 7.0],
	"osito": ["", 2.2], "soldado": ["", 13.0], "peonza": ["", 9.0], "pato": ["", 2.1], "caja": ["", 18.0], "topo": ["", 2.2], "murci": ["", 7.0], "cangrejo": ["", 7.5], "dinamitero": ["", 14.0], "nido": ["", 60.0], "sabueso": ["", 5.2], "medusa": ["", 3.4]}
const AVISO := {"esbirro": 0.5, "picaro": 0.42, "guerrero": 0.95, "mago": 0.7, "bomba": 0.75, "bruja": 0.9, "guardia": 0.5, "ballestero": 0.75, "verdugo": 0.95, "hechicero": 0.65, "gargola": 0.55, "osito": 0.5, "soldado": 0.65, "peonza": 0.65, "pato": 0.75, "caja": 0.7, "topo": 0.5, "murci": 0.5, "cangrejo": 0.8, "dinamitero": 0.7, "nido": 1.2, "sabueso": 0.36, "medusa": 0.9}
const LEJOS := ["mago", "bruja", "ballestero", "hechicero", "soldado", "caja", "dinamitero", "nido"]
## Parts: name -> [mesh, joint position]. b_/p_ are arms and legs, right then left.
const PARTES := {
	"osito": {"cuerpo": ["os_cuerpo", Vector3(0, 0.5, 0)], "cab": ["os_cabeza", Vector3(0, 1.38, 0)], "bD": ["os_brazo", Vector3(-0.52, 1.28, 0)], "bI": ["os_brazo", Vector3(0.52, 1.28, 0)], "pD": ["os_pierna", Vector3(-0.27, 0.62, 0)], "pI": ["os_pierna", Vector3(0.27, 0.62, 0)]},
	"soldado": {"cuerpo": ["so_cuerpo", Vector3(0, 0.62, 0)], "cab": ["so_cabeza", Vector3(0, 1.58, 0)], "bD": ["so_brazo", Vector3(-0.5, 1.45, 0)], "bI": ["so_brazo", Vector3(0.5, 1.45, 0)], "pD": ["so_pierna", Vector3(-0.2, 0.62, 0)], "pI": ["so_pierna", Vector3(0.2, 0.62, 0)]},
	"peonza": {"cuerpo": ["pe_cuerpo", Vector3.ZERO]},
	"pato": {"cuerpo": ["pa_cuerpo", Vector3(0, 0.3, 0)], "pD": ["pa_pata", Vector3(-0.25, 0.28, 0)], "pI": ["pa_pata", Vector3(0.25, 0.28, 0)]},
	"caja": {"cuerpo": ["ca_caja", Vector3.ZERO]},
	"gargola": {"cuerpo": ["ga_cuerpo", Vector3.ZERO]},
	"calabaza": {"cuerpo": ["cz_cuerpo", Vector3(0, 0.3, 0)], "pD": ["pa_pata", Vector3(-0.28, 0.28, 0)], "pI": ["pa_pata", Vector3(0.28, 0.28, 0)]},
	"murci": {"cuerpo": ["mu_cuerpo", Vector3.ZERO]},
	"sabueso": {"cuerpo": ["sb_cuerpo", Vector3(0, 0.82, 0)], "cab": ["sb_cabeza", Vector3(0, 1.02, 0.62)], "bD": ["sb_mano", Vector3(-0.22, 0.72, 0.42)], "bI": ["sb_mano", Vector3(0.22, 0.72, 0.42)], "pD": ["sb_pata", Vector3(-0.22, 0.72, -0.5)], "pI": ["sb_pata", Vector3(0.22, 0.72, -0.5)], "cola": ["sb_cola", Vector3(0, 0.95, -0.76)]},
	"topo": {"cuerpo": ["tp_cuerpo", Vector3(0, 0.45, 0)], "cab": ["tp_cabeza", Vector3(0, 1.3, 0)], "bD": ["tp_pico", Vector3(-0.52, 1.22, 0)], "bI": ["tp_brazo", Vector3(0.52, 1.22, 0)], "pD": ["tp_pierna", Vector3(-0.24, 0.52, 0)], "pI": ["tp_pierna", Vector3(0.24, 0.52, 0)]},
	"dinamitero": {"cuerpo": ["tp_cuerpo", Vector3(0, 0.45, 0)], "cab": ["dn_cabeza", Vector3(0, 1.3, 0)], "bD": ["tp_brazo", Vector3(-0.52, 1.22, 0)], "bI": ["tp_brazo", Vector3(0.52, 1.22, 0)], "pD": ["tp_pierna", Vector3(-0.24, 0.52, 0)], "pI": ["tp_pierna", Vector3(0.24, 0.52, 0)]},
	"cangrejo": {"cuerpo": ["cg_cuerpo", Vector3(0, 0.42, 0)], "pats": ["cg_patas", Vector3(0, 0.42, 0)], "bD": ["cg_pinza", Vector3(-0.72, 0.55, 0.45)], "bI": ["cg_pinza", Vector3(0.72, 0.55, 0.45)]},
	"momia": {"cuerpo": ["mm_cuerpo", Vector3(0, 0.48, 0)], "cab": ["mm_cabeza", Vector3(0, 1.26, 0)], "bD": ["mm_brazo", Vector3(-0.52, 1.18, 0)], "bI": ["mm_brazo", Vector3(0.52, 1.18, 0)], "pD": ["mm_pierna", Vector3(-0.2, 0.52, 0)], "pI": ["mm_pierna", Vector3(0.2, 0.52, 0)]},
	"escarabajo": {"cuerpo": ["es_bola", Vector3(0, 0.78, 0)], "bicho": ["es_cuerpo", Vector3(0, 1.42, 0)]},
	"cobra": {"cuerpo": ["cb_caja", Vector3.ZERO]},
	"halcon": {"cuerpo": ["hc_cuerpo", Vector3.ZERO]},
	"pirana": {"cuerpo": ["pn_cuerpo", Vector3.ZERO]},
	"globo": {"cuerpo": ["gl_cuerpo", Vector3(0, 0.55, 0)], "pD": ["gl_aleta", Vector3(-0.66, 1.0, 0)], "pI": ["gl_aleta", Vector3(0.66, 1.0, 0)]},
	"buzo": {"cuerpo": ["bz_cuerpo", Vector3(0, 0.55, 0)], "cab": ["bz_cabeza", Vector3(0, 1.4, 0)], "bD": ["bz_brazo", Vector3(-0.55, 1.28, 0)], "bI": ["bz_brazo", Vector3(0.55, 1.28, 0)], "pD": ["bz_pierna", Vector3(-0.24, 0.55, 0)], "pI": ["bz_pierna", Vector3(0.24, 0.55, 0)]},
	"medusa": {"cuerpo": ["md_campana", Vector3.ZERO], "cola": ["md_hilos", Vector3(0, 0.1, 0)]},
	"ostra": {"cuerpo": ["ot_caja", Vector3.ZERO]},
	"nido": {"cuerpo": ["ni_base", Vector3.ZERO], "cab": ["ni_corazon", Vector3(0, 1.35, 0)]},
}
## Champions of survival: several times tougher than their kind, with one power each. No boss bar, no boss life.
const RASGOS := {
	"veloz": {"nombre": "Veloz", "color": Color("5ad8ff")}, "blindado": {"nombre": "Blindado", "color": Color("c8d0e0")}, "ardiente": {"nombre": "Ardiente", "color": Color("ff7a2e")},
	"explosivo": {"nombre": "Explosivo", "color": Color("ff4a5a")}, "eterno": {"nombre": "Eterno", "color": Color("7dff8a")}, "invocador": {"nombre": "Invocador", "color": Color("c08aff")},
}
const APODO := {"zombi": "Zombi", "zombicorre": "Corredor", "zombigordo": "Gordo", "hechicera": "Bruja", "esbirro": "Esqueleto", "guerrero": "Guerrero", "mago": "Mago", "sabueso": "Sabueso", "momia": "Momia"}
var juego
var tipo := "esbirro"        # how it behaves
var clase := "esbirro"       # which enemy it is: looks and numbers
var vida := 1.0
var vida_max := 1.0
var dano := 1.0
var vel := 1.0
var almas := 1
var radio := 0.5
var alto := 2.2
var muerto := false
var estado := "nace"
var reloj := 0.0
var modelo: Node3D
var ap: AnimationPlayer
var congelado := 0.0
var impulso := Vector3.ZERO
var mira := Vector3(0, 0, 1)
var turno := false
var medida := {"a": 0.3, "b": 0.5, "pico": 0.3, "dur": 1.0}
var espera := 0.0
var lado := 1.0
var fuego := 0.0
var fuego_d := 0.0
var _fuego_t := 0.0
var _anim := ""
var _hecho := false
var esc := 1.0
var barra: MeshInstance3D
var caida := false
var bulto := 1.0
var lejos := false
var pz := {}                 # joints of a creature made of parts
var fase := 0.0
var vuela := 0.0
var y_vuelo := 0.0
var escudo := 0
var tiros_q := 0
var gira := 0.0
var rumbo := Vector3.ZERO
var laser: MeshInstance3D
var salto := 0.0
var muro := 0.0
var mano_p: Node3D
var hondo := 0.0             # moles travel under the ground
var cava := false
var helado := 0.0
var rasgo := ""              # champions: which power this one has
var aro: MeshInstance3D
var t_rasgo := 2.0
var t_ileso := 0.0
var oculto := false          # still inside its hole or orb: cannot be seen, aimed at or hurt
var sale := -1.0             # survival: seconds until it is out (see brote.gd)
var talla := 1.0
var atasco := 0.0
var rodeo := 0.0             # seconds left walking round an obstacle
var lado_r := 1.0
var ovillo := false          # mummies get up once
var esquel := true           # skeletons have their own animations

func preparar(g, t: String, isla: int) -> void:
	juego = g; clase = t; var q: Dictionary = Partida.ENEMIGO[t]; tipo = q.get("como", t); vida_max = float(q.vida) * Partida.mult_vida(isla); vida = vida_max; dano = float(q.dano) * Partida.mult_dano(isla); vel = float(q.vel) * randf_range(0.9, 1.12); almas = maxi(1, int(round(int(q.almas) * Partida.mult_almas()))); esc = float(q.escala); alto = 2.2 * esc; radio = 0.5 * esc; lado = 1.0 if randf() < 0.5 else -1.0; vuela = float(q.get("vuela", 0.0)); lejos = tipo in LEJOS
	if tipo in ["guardia", "cangrejo"]: escudo = 3
	if tipo == "nido": radio = 1.7; alto = 3.0
	if tipo == "cangrejo": radio = 1.0; alto = 2.0
	if tipo in ["caja", "peonza"]: radio = 0.8
	if tipo in ["pato", "peonza"]: alto = 1.7
	if tipo == "sabueso": alto = 1.6; radio = 0.7

func campeon(q: String) -> void:
	## Called before entering the scene.
	rasgo = q; vida_max *= 6.5; vida = vida_max; dano *= 1.4; almas *= 6; esc *= 1.5; alto *= 1.5; radio *= 1.4; if q == "veloz": vel *= 1.5

func _corona() -> void:
	## Ring at the feet, light and name, so you see which power is coming.
	var c: Color = RASGOS[rasgo].color; aro = MeshInstance3D.new(); var tm := TorusMesh.new(); tm.inner_radius = 0.92; tm.outer_radius = 1.05; tm.rings = 36; tm.ring_segments = 5; aro.mesh = tm; aro.material_override = Fx._solido(c, 1.6); aro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; aro.position.y = 0.12; aro.scale = Vector3(1.25, 0.6, 1.25) * esc; add_child(aro)
	var l := OmniLight3D.new(); l.light_color = c; l.omni_range = 5.5; l.light_energy = 2.4; l.position.y = 1.6; add_child(l); var n := Label3D.new(); n.text = "%s %s" % [APODO.get(clase, "Campeón"), String(RASGOS[rasgo].nombre).to_lower()]; n.font = Fx.fuente; n.font_size = 46; n.pixel_size = 0.0085; n.outline_size = 14; n.modulate = c.lightened(0.35); n.outline_modulate = Color("1a1430"); n.billboard = BaseMaterial3D.BILLBOARD_ENABLED; n.no_depth_test = true; n.position.y = alto + 0.95 + vuela; add_child(n); barra.scale = Vector3(1.7, 1.7, 1.7); barra.visible = true; Fx.anillo(global_position, 6.0, c, 0.7); Sfx.en("rugido", global_position, 0.0, 1.5)

func _poder(dt: float) -> void:
	aro.rotation.y += dt * 2.0; t_rasgo -= dt; t_ileso += dt
	match rasgo:
		"ardiente": if t_rasgo <= 0.0 and estado == "va": t_rasgo = 1.3; juego.veneno(global_position, 1.7, 3.2, dano * 0.35, Color("ff8a2e"))
		"eterno": if t_ileso > 2.5 and vida < vida_max: vida = minf(vida_max, vida + vida_max * 0.045 * dt); barra.material_override.set_shader_parameter("v", vida / vida_max); if fmod(juego.t_total, 0.3) < dt: Fx.particulas("magia", global_position + Vector3(0, 1.2, 0), Vector3.UP, Color("7dff8a"), 1.0)
		"invocador": if t_rasgo <= 0.0: t_rasgo = 7.0; if juego.enemigos.size() < 20: Fx.anillo(global_position, 5.0, Color("c08aff"), 0.6); Sfx.en("hechizo", global_position, 2.0, 0.6); for i in 2: juego.crear("zombi", juego.mundo.contener(global_position + Vector3(randf_range(-3, 3), 0.2, randf_range(-3, 3)), juego.isla, true, 1.5), 1)

func _ready() -> void:
	collision_layer = 0; collision_mask = 1; floor_snap_length = 0.5
	var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = 0.4 * esc; s.height = 1.7 * esc; c.shape = s; c.position.y = 0.86 * esc; add_child(c)
	if PARTES.has(clase): _montar_partes()
	else: _montar_personaje()
	barra = MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(1.15, 0.13); barra.mesh = qm; var sm := ShaderMaterial.new(); barra.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sm.shader = juego.sh_barra; barra.material_override = sm; barra.position.y = alto + 0.45 + vuela; barra.visible = false; add_child(barra)
	if rasgo != "" and juego.sup == null: _corona()
	estado = "nace"; reloj = 1.5; espera = randf_range(0.2, 1.0); girar_a(juego.jugador.global_position - global_position); modelo.rotation.y = atan2(mira.x, mira.z)
	var tm := Partida.tema(); esquel = String(Partida.ENEMIGO[clase].get("modelo", "")).begins_with("Skeleton")
	if juego.sup: brotar()
	elif esquel: anim("Skeletons_Awaken_Floor", 0.0, 1.5); Fx.particulas("polvo", global_position, Vector3.UP, Color(0.8, 0.75, 0.7), 1.4); Fx.particulas("magia", global_position, Vector3.UP, Color("7fe8ff")); Sfx.en("huesos1", global_position, -8.0, 0.7)
	elif vuela > 0.0: y_vuelo = 16.0; reloj = 1.1; Sfx.en("aleteo", global_position, 0.0, 1.2)
	elif ap: anim("Lie_StandUp", 0.0, 1.7); Fx.particulas("magia", global_position, Vector3.UP, Color("c07aff") if tm == 3 else Color("9adf6a"), 1.6); Fx.anillo(global_position, 2.2, Color("c07aff") if tm == 3 else Color("9adf6a"), 0.6); Fx.particulas("polvo", global_position); Sfx.en("cadenas" if tm == 3 else "piedra1", global_position, -9.0, 1.1, 0.07, 0.4)
	elif tm >= 5: hondo = 1.0 if vuela == 0.0 else 0.0; y_vuelo = vuela; reloj = 0.7; Fx.particulas("cascote", global_position, Vector3.UP, Color.WHITE, 0.8); Fx.particulas("polvo", global_position, Vector3.UP, Color(0.7, 0.6, 0.62), 1.4); Sfx.en("piedra1", global_position, -2.0, 0.8)
	else: y_vuelo = 14.0; reloj = 1.0; Fx.peligro(global_position, 1.0, 0.55, Color("ffffff")) 

func brotar() -> void:
	## Survival: comes out of a burning hole or a black orb, always with a warning first.
	estado = "nace"; sale = Brote.AVISO + Brote.SALE; reloj = sale + 0.1; oculto = true; modelo.visible = false; barra.visible = false; velocity = Vector3.ZERO; impulso = Vector3.ZERO; y_vuelo = vuela; _fin_turno()
	var c := Color("9a4dff") if rasgo == "" else Color(RASGOS[rasgo].color); var en_bola := Brote.de_bola(clase)
	Brote.abre(juego, global_position, (1.15 if en_bola else 1.1) * maxf(esc, 0.8), c, en_bola, 1.15 * esc + vuela)

func _brota(dt: float) -> void:
	sale -= dt; var k := clampf(1.0 - sale / Brote.SALE, 0.0, 1.0)
	if sale <= Brote.SALE and not modelo.visible:
		modelo.visible = true
		if clase == "sabueso": Sfx.en("aullido", global_position, -2.0, 1.0, 0.12, 1.6)
		if ap: anim("Spellcast_Raise" if Brote.de_bola(clase) else "Jump_Idle" if clase == "zombicorre" else "Cheer", 0.0, 1.3)
	if Brote.de_bola(clase): talla = clampf(ease(k, 0.4) * 1.08, 0.05, 1.08); modelo.position.y = (1.0 - ease(k, 3.0)) * 0.6 if ap else 0.0
	else: modelo.position.y = -(1.0 - ease(k, 0.35)) * (alto + 0.3) + sin(k * PI) * 0.45
	if k > 0.45: oculto = false
	if k >= 1.0:
		sale = -1.0; oculto = false; talla = 1.0; modelo.position.y = 0.0; bulto = 0.72; Fx.particulas("polvo", global_position, Vector3.UP, Color(0.36, 0.28, 0.44), 0.9); espera = maxf(espera, 0.6)
		if rasgo != "" and aro == null: _corona()

func _montar_personaje() -> void:
	var q: Dictionary = Partida.ENEMIGO[clase]; modelo = Modelos.personaje(q.modelo); modelo.name = clase; modelo.scale = Vector3.ONE * esc; add_child(modelo); ap = modelo.get_meta("ap")
	if q.has("look"): Modelos.maldito(modelo, q.modelo, q.look[0], q.look[1], q.look[2] if q.look.size() > 2 else Color("ff5ae0"))
	if q.has("mascara"):
		for x in modelo.get_meta("mallas"): if String(x.name).contains("Helmet") or String(x.name).contains("Hat") or String(x.name).contains("Cape"): x.visible = false
		var hb := Modelos.hueso(modelo, "head"); var mk := Modelos.pieza(q.mascara); hb.add_child(mk); modelo.get_meta("mallas").append(mk)
	if q.has("tinte"): Modelos.tinte(modelo, q.tinte)
	elif Partida.tema() in [1, 2] and not q.has("look"): Modelos.tinte(modelo, [Color.WHITE, Color(0.72, 0.86, 1.12), Color(0.74, 1.05, 0.88)][Partida.tema()])
	medida = Modelos.medir(modelo, GOLPE[tipo][0], 1.2)
	if juego.sup: for x in modelo.get_meta("mallas"): if not String(x.name).ends_with("Body"): x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF      # crowds: only the body casts
	var m := Modelos.mano(modelo); mano_p = m; if not clase in ["zombi", "zombigordo"]: m.add_child(Modelos.pieza({"esbirro": "hoja_esq", "picaro": "hoja_esq", "guerrero": "hacha_esq", "mago": "baston", "bruja": "baston", "bomba": "cascote", "guardia": "espada2", "ballestero": "ballesta2", "verdugo": "hacha_esq", "hechicero": "baston"}[tipo]))
	match clase:
		"picaro": m.get_child(0).scale = Vector3.ONE * 0.75; var o := Modelos.mano(modelo, "l"); o.add_child(Modelos.pieza("hoja_esq")); o.get_child(0).scale = Vector3.ONE * 0.75
		"verdugo": m.get_child(0).scale = Vector3.ONE * 1.25
		"ballestero": m.get_child(0).quaternion = Quaternion(0, 0.7071, 0, 0.7071)
		"guardia": var o := Modelos.mano(modelo, "l"); var e := Modelos.pieza("escudo"); e.position.z = 0.16; o.add_child(e)

func _montar_partes() -> void:
	modelo = Node3D.new(); modelo.scale = Vector3.ONE * esc; add_child(modelo); var raiz := Node3D.new(); modelo.add_child(raiz); pz.raiz = raiz; var ms: Array = []
	for k in PARTES[clase]: var n := Node3D.new(); n.position = PARTES[clase][k][1]; raiz.add_child(n); var x := Modelos.pieza(PARTES[clase][k][0]); n.add_child(x); pz[k] = n; ms.append(x)
	var pre: String = {"cobra": "cb", "ostra": "ot"}.get(clase, "ca"); var al: String = {"gargola": "ga_ala", "halcon": "hc_ala", "pirana": "pn_ala"}.get(clase, "mu_ala")
	match tipo:
		"soldado": var r := Modelos.pieza("so_rifle" if clase != "buzo" else "bz_arpon"); r.position = Vector3(0.05, -0.55, 0.12); r.rotation.x = PI / 2; pz.bD.add_child(r); ms.append(r)
		"dinamitero": var d := Modelos.pieza("dn_tnt"); d.position = Vector3(0, -0.75, 0.15); pz.bD.add_child(d); ms.append(d)
		"osito", "pato": if clase in ["osito", "pato"]: var l := Modelos.pieza("llave"); l.position = Vector3(0, 0.45, -0.45 if tipo == "osito" else -0.55); pz.cuerpo.add_child(l); pz.llave = l
		"gargola", "murci":
			for s in [1.0, -1.0]: var a := Node3D.new(); a.position = Vector3(0.28 * s, 0.35, -0.25) if tipo == "gargola" else Vector3(0.25 * s, 0.15, -0.1); pz.cuerpo.add_child(a); var x := Modelos.pieza(al); x.scale.x = s; a.add_child(x); ms.append(x); pz["aD" if s < 0 else "aI"] = a
		"caja":
			pz.tapa = Node3D.new(); pz.tapa.position = Vector3(0, 1.2, -0.68); raiz.add_child(pz.tapa); var t := Modelos.pieza(pre + "_tapa"); pz.tapa.add_child(t); ms.append(t); pz.cab = Node3D.new(); raiz.add_child(pz.cab); var h := Modelos.pieza(pre + "_cabeza"); pz.cab.add_child(h); ms.append(h); pz.aros = []
			for i in 5: var a := Modelos.pieza(pre + "_muelle"); raiz.add_child(a); pz.aros.append(a); ms.append(a)
	modelo.set_meta("mallas", ms)

func anim(n: String, mezcla := 0.15, v := 1.0, re := false) -> void:
	if ap == null: _anim = n; return
	if _anim == n and not re and ap.is_playing(): ap.speed_scale = v; return
	_anim = n; ap.speed_scale = v
	if re: ap.stop(true)
	ap.play(n, mezcla)

func girar_a(d: Vector3) -> void: if d.length() > 0.01: mira = Vector3(d.x, 0, d.z).normalized()
func congelar(s: float) -> void:
	congelado = maxf(congelado, s)
	if ap: ap.active = false

func _physics_process(dt: float) -> void:
	if muerto and not caida: return
	if congelado > 0.0:
		congelado -= dt
		if congelado <= 0.0 and ap: ap.active = true
		return
	var j: Jugador = juego.jugador; var hacia := j.global_position - global_position; hacia.y = 0; var dist := hacia.length(); var v := Vector3.ZERO; reloj -= dt; espera -= dt; muro -= dt
	if fuego > 0.0:
		fuego -= dt; _fuego_t -= dt
		if _fuego_t <= 0.0: _fuego_t = 0.4; Fx.particulas("fuego", global_position + Vector3(0, 1 + vuela, 0), Vector3.UP, Color("ff8a2e"), 0.9); recibir(fuego_d, Vector3.ZERO, false, false, true)
		if muerto: return
	if caida:
		velocity.y -= 30.0 * dt; move_and_slide(); modelo.rotation.x += dt * 5.0
		if global_position.y < juego.mundo.islas[juego.isla].c.y - 14.0: _pop(true)
		return
	if rasgo != "" and estado != "nace": _poder(dt)
	if tipo == "sabueso" and estado == "avisa":
		# Barks without slowing down, and picks its landing spot a moment before the leap: a late side step works.
		v = hacia.normalized() * (_galope(j) if dist > 3.0 else 2.0)
		if reloj > 0.12: rumbo = hacia + j.velocity * Vector3(1, 0, 1) * 0.4; rumbo = rumbo.normalized()
	match estado:
		"nace":
			if sale >= 0.0: _brota(dt)
			if y_vuelo > vuela and PARTES.has(clase):
				y_vuelo = maxf(vuela, y_vuelo - dt * (26.0 if vuela == 0.0 else 13.0))
				if y_vuelo <= vuela and vuela == 0.0: bulto = 0.45; Sfx.en("muelle", global_position, -6.0, randf_range(1.2, 1.6)); Fx.particulas("confeti", global_position, Vector3.UP); Fx.particulas("polvo", global_position)
			if reloj <= 0.0: estado = "va"
		"va": v = _va(j, hacia, dist)
		"avisa":
			if tipo not in ["guerrero", "verdugo", "peonza"] or reloj > 0.25: girar_a(hacia)
			if laser: _apunta(j)
			if reloj <= 0.0: _empieza_golpe(dist)
		"pega": v = _pega(dt, j, hacia, dist)
		"herido": if reloj <= 0.0: estado = "va"; espera = maxf(espera, 0.35)
		"ovillo":
			if reloj < 0.8 and fmod(reloj, 0.1) < dt: Fx.particulas("polvo", global_position, Vector3.UP, Color(0.95, 0.88, 0.7), 0.7)
			if reloj <= 0.0: estado = "va"; espera = 0.5; bulto = 1.5; Sfx.en("muelle", global_position, -4.0, 0.7); Fx.anillo(global_position, 2.2, Color("ffe8b0"), 0.4)
	if estado != "nace":
		for o in juego.enemigos:
			if o == self or o.muerto: continue
			var q: Vector3 = global_position - o.global_position; q.y = 0; var l := q.length(); var m: float = radio + o.radio + 0.45
			if l < m and l > 0.01: v += q / l * (m - l) * 5.0
		if dist < radio + 0.65 and dist > 0.01 and vuela == 0.0: v -= hacia / dist * 3.0
	if helado > 0.0: helado -= dt; v *= 0.45
	if rodeo > 0.0: rodeo -= dt; v = v.rotated(Vector3.UP, 1.3 * lado_r)
	velocity = Vector3(v.x + impulso.x, velocity.y - 26.0 * dt, v.z + impulso.z)
	if is_on_floor() and velocity.y < 0.0: velocity.y = -1.0
	impulso = impulso.move_toward(Vector3.ZERO, dt * 30.0); var antes := global_position; move_and_slide()
	if v.length() > 1.0 and global_position.distance_squared_to(antes) < 0.00002: global_position.y += 0.2
	# Pushing against a rock and getting nowhere: go round it, and try the other side if that fails too.
	if estado == "va" and v.length() > 1.0 and Vector2(global_position.x - antes.x, global_position.z - antes.z).length() < v.length() * dt * 0.4: atasco += dt
	else: atasco = maxf(0.0, atasco - dt * 2.0)
	if atasco > 0.22: atasco = 0.0; lado_r = -lado_r if rodeo > 0.0 else (1.0 if randf() < 0.5 else -1.0); rodeo = randf_range(0.6, 1.1)
	var c: Vector3 = juego.mundo.contener(global_position, juego.isla, true, 0.35)
	if c != global_position:
		if impulso.length() > 7.5 and estado == "herido" and vuela == 0.0:
			if juego.mundo.mapa == 0: _caer()
			else: _choca(c)
		else:
			if gira > 0.0 and tipo == "peonza": rumbo = rumbo.bounce((c - global_position).normalized()); Sfx.en("golpe0", global_position, -4.0, 1.4)
			global_position = c
	modelo.rotation.y = lerp_angle(modelo.rotation.y, atan2(mira.x, mira.z), 1.0 - exp(-11.0 * dt)); bulto = lerpf(bulto, 1.0, 1.0 - exp(-13.0 * dt)); modelo.scale = Vector3(2.0 - bulto, bulto, 2.0 - bulto) * esc * talla
	if PARTES.has(clase): _mueve_partes(dt, v.length(), dist)

# --- Behaviour ------------------------------------------------------------------------------------
func _va(j: Jugador, hacia: Vector3, dist: float) -> Vector3:
	if j.estado == "muerto": anim("Taunt" if esquel else "Cheer", 0.2); _fin_turno(); return Vector3.ZERO
	var al: float = GOLPE[tipo][1] + radio * 0.5; girar_a(hacia); var d := hacia / maxf(dist, 0.01); var tan := Vector3(-d.z, 0, d.x) * lado; var v: Vector3
	if tipo in ["caja", "nido"]: v = Vector3.ZERO
	elif tipo == "topo" and (cava or dist > 8.0 and espera <= 0.8):
		# Dives and comes up next to you.
		cava = dist > 2.6 and hondo >= 0.0; hondo = minf(1.0, hondo + get_physics_process_delta_time() * 4.0); v = d * vel * 2.3
		if fmod(juego.t_total + lado, 0.1) < 0.017: Fx.particulas("polvo", global_position, Vector3.UP, Color(0.62, 0.5, 0.48), 1.1)
		if not cava: hondo = 0.0; bulto = 1.45; espera = 0.45; Fx.particulas("cascote", global_position, Vector3.UP, Color.WHITE, 0.8); Sfx.en("piedra0", global_position, 0.0, 1.3)
		return v
	elif tipo == "sabueso":
		# Always faster than the hero, whatever their skills: nobody outruns it. Circles while it waits for its bite.
		var corre := _galope(j)
		if dist > 6.5 or espera <= 0.0 and _toca_morder(): v = d.rotated(Vector3.UP, sin(juego.t_total * 2.2 + lado * vel) * 0.22) * corre
		else: v = tan * corre * 0.72 + d * corre * clampf((dist - 5.5) * 0.6, -0.7, 0.7)
		girar_a(v); if fmod(juego.t_total + vel, 0.16) < 0.017: Fx.particulas("polvo", global_position - mira * 0.7, Vector3.UP, Color(0.42, 0.34, 0.5), 0.6)
	elif tipo in ["gargola", "murci"]: v = tan * vel * 0.75 + d * vel * clampf(dist - 6.0, -1.0, 1.0)
	elif tipo == "peonza": v = tan * vel + d * vel * clampf(dist - 6.5, -1.0, 1.0)
	elif lejos: v = -d * vel if dist < 5.5 else (d * vel if dist > 11.0 else tan * vel * 0.6)
	elif not turno and dist < 4.2: v = tan * vel * 0.55 + (-d * vel * 0.4 if dist < 3.0 else Vector3.ZERO)
	else: v = d * vel
	if tipo == "hechicero" and dist < 4.0 and espera <= 0.4: _teletransporte(); return Vector3.ZERO
	if tipo == "sabueso" and not _toca_morder(): return v
	if dist < al + (3.2 if tipo in ["picaro", "osito", "topo"] else 0.0) and espera <= 0.0:
		if juego.pedir_turno(self): turno = true
		if turno: _avisar(); return Vector3.ZERO
	if dist < 6.0 and not turno and not lejos and tipo != "sabueso" and espera <= 0.0: turno = juego.pedir_turno(self)
	var s := v.length()
	if ap:
		var corre := s >= 3.2 or tipo in ["guerrero", "picaro", "guardia", "verdugo"]
		if s > 0.4: anim(("Running_C" if esquel else "Running_A") if corre else ("Walking_D_Skeletons" if esquel else "Walking_A"), 0.2, clampf(s / (4.0 if corre else 1.9), 0.7, 1.6))
		else: anim("Idle_Combat" if esquel else "Idle", 0.2)
	return v

func _toca_morder() -> bool:
	## Packs take turns: two bite, the rest circle.
	if not turno and juego.turnos.filter(func(x): return is_instance_valid(x) and x is Enemigo and x.tipo == "sabueso" and x != self).size() >= 2: return false
	turno = turno or espera <= 0.0 and juego.pedir_turno(self); return turno

func _galope(j: Jugador) -> float: return maxf(vel, 6.8 * j._ritmo() * 1.35)

func _avisar() -> void:
	estado = "avisa"; reloj = AVISO[tipo]; Fx.flash(modelo, 0.12, juego.aviso); Sfx.en("aviso", global_position, -13.0, 0.7 if tipo in ["guerrero", "verdugo"] else 1.0)
	if ap: anim(GOLPE[tipo][0], 0.1, 1.0, true); ap.speed_scale = maxf(0.05, (float(medida.a) - 0.1) / reloj)
	match tipo:
		"guerrero": Fx.peligro(global_position + mira * 2.1, 2.5, reloj + 0.2)
		"verdugo":
			gira = 1.7 if randf() < 0.45 else 0.0
			if gira > 0.0: Fx.peligro(global_position, 3.0, reloj); anim("2H_Melee_Idle", 0.1)
			else: Fx.peligro(global_position + mira * 2.3, 2.7, reloj + 0.2)
		"bomba", "pato": Fx.peligro(global_position, 3.0, reloj + 0.15); create_tween().tween_property(self, "bulto", 1.5, reloj); if clase == "pato": Sfx.en("pato", global_position, 2.0, 1.3)
		"bruja": Fx.particulas("magia", global_position + Vector3(0, 2.4, 0), Vector3.UP, Color("c08aff"), 1.6); Sfx.en("hechizo", global_position, 0.0, 0.6)
		"ballestero", "soldado":
			laser = MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(0.045, 0.045, 1.0); laser.mesh = b; var mt := Fx._solido(Color("ff3b4a"), 1.0); mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mt.albedo_color.a = 0.55; laser.material_override = mt; laser.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; laser.top_level = true; add_child(laser); _apunta(juego.jugador)
		"peonza": Sfx.en("giro", global_position, 0.0, 1.4); rumbo = mira; Fx.peligro(global_position, 1.6, reloj, Color("ffb03a"))
		"gargola", "murci": Sfx.en("aleteo", global_position, 0.0, 1.4)
		"sabueso": Sfx.en("ladrido", global_position, 0.0, 1.0)
		"cangrejo": Fx.peligro(global_position, 3.0, reloj, Color("5ce0ff")); Sfx.en("control", global_position, -4.0, 0.7)
		"medusa": Fx.peligro(global_position, 3.3, reloj, Color("c08aff")); Sfx.en("campo", global_position, 0.0, 0.7); create_tween().tween_property(self, "bulto", 1.3, reloj)
		"nido": Fx.particulas("magia", global_position + Vector3(0, 1.6, 0), Vector3.UP, Color("ff8ad0"), 1.8); Sfx.en("hechizo", global_position, -2.0, 0.5); create_tween().tween_property(self, "bulto", 1.18, reloj)

func _apunta(j: Jugador) -> void:
	# The aim locks a moment before the shot, so a late side step works.
	if reloj > 0.16: rumbo = (j.global_position - global_position); rumbo.y = 0; rumbo = rumbo.normalized()
	laser.global_position = global_position + Vector3(0, 1.15, 0) + rumbo * 7.5; laser.scale = Vector3(1, 1, 14.0); laser.rotation = Vector3(0, atan2(rumbo.x, rumbo.z), 0)
func _sin_laser() -> void: if laser: laser.queue_free(); laser = null

func _empieza_golpe(dist: float) -> void:
	estado = "pega"; _hecho = false; reloj = 1.0; if ap: ap.speed_scale = 1.5
	match tipo:
		"picaro", "osito", "topo": impulso = mira * minf(15.0, dist * 4.0); salto = 1.0
		"verdugo": if gira > 0.0: anim("2H_Melee_Attack_Spinning", 0.08, 1.4, true); Sfx.en("giro", global_position, 0.0, 0.7)
		"peonza": gira = 1.25; rumbo = mira
		"gargola", "murci": gira = 0.75; rumbo = mira; Sfx.en("tajo_pesado", global_position, 0.0, 1.3)
		"sabueso":
			# Leaps at where the hero is going to be.
			girar_a(rumbo); gira = 0.46; salto = 1.0; Sfx.en("tajo_pesado", global_position, -5.0, 1.5)
		"soldado": tiros_q = 3; reloj = 0.0
		"ballestero": tiros_q = 1; reloj = 0.0
		"hechicero": tiros_q = 3; reloj = 0.0

func _pega(dt: float, j: Jugador, _hacia: Vector3, dist: float) -> Vector3:
	match tipo:
		"peonza":
			gira -= dt
			if gira > 0.0:
				if dist < 1.7 and j.global_position.y - global_position.y < 1.1: if j.recibir(dano, global_position, 13.0): rumbo = -rumbo
				if fmod(gira, 0.12) < dt: Fx.particulas("chispa", global_position + Vector3(0, 0.1, 0), -rumbo + Vector3.UP, Color("ffd23a"), 0.7)
				return rumbo * 12.5
			estado = "herido"; reloj = 1.3; _fin_turno(); espera = 1.2; return Vector3.ZERO    # dizzy: free hits
		"gargola", "murci":
			gira -= dt; y_vuelo = move_toward(y_vuelo, 0.35 if gira > 0.3 else vuela, dt * 9.0)
			if gira > 0.0:
				if dist < 1.5 and y_vuelo < 1.4: j.recibir(dano, global_position, 9.0)
				return rumbo * 13.0
			return _termina(1.2)
		"sabueso":
			gira -= dt; girar_a(rumbo)
			if gira > 0.0:
				if not _hecho and dist < 1.5 and j.global_position.y - global_position.y < 1.3: _hecho = true; if j.recibir(dano, global_position, 8.0): Sfx.en("ladrido", global_position, 2.0, 0.8)
				return rumbo * 17.0
			_fin_turno(); estado = "herido"; reloj = 0.75; espera = 1.3; return Vector3.ZERO    # out of breath: free hits
		"verdugo":
			if gira > 0.0:
				gira -= dt; girar_a(j.global_position - global_position); if dist < 2.9 and j.global_position.y - global_position.y < 1.6: j.recibir(dano * 0.7, global_position, 12.0)
				if fmod(gira, 0.35) < dt: Sfx.en("tajo_pesado", global_position, -5.0, 0.9)
				return _termina(1.6) if gira <= 0.0 else mira * 4.4
		"soldado", "ballestero", "hechicero":
			if reloj <= 0.0:
				if tiros_q <= 0: return _termina(1.4)
				tiros_q -= 1; reloj = 0.16 if tipo != "hechicero" else 0.22; _sin_laser(); var p := global_position + Vector3(0, 1.15, 0) + mira * 0.8
				if tipo == "hechicero": var d := (j.global_position + Vector3(0, 1, 0) - p).normalized().rotated(Vector3.UP, (tiros_q - 1) * 0.24); juego.bola(p + Vector3(0, 0.5, 0), d, dano, Color("ff8a4a")); Sfx.en("hechizo", p, -3.0, 1.2)
				else: juego.bala(p, rumbo.rotated(Vector3.UP, randf_range(-0.05, 0.05) if tipo == "soldado" else 0.0), dano * (0.6 if tipo == "soldado" else 1.0), Color("ffd23a") if tipo == "soldado" else Color("ff5ac8")); Sfx.en("disparo", p, -3.0, 1.5 if tipo == "soldado" else 0.9); bulto = 0.85
				if tiros_q == 0: reloj = 0.45
			return Vector3.ZERO
	# One single blow, at the moment the blade is fastest.
	var ya: bool = ap.current_animation_position >= float(medida.pico) - 0.04 if ap else reloj <= 0.86
	if not _hecho and ya: _hecho = true; reloj = 0.8 if tipo in ["guerrero", "verdugo"] else 0.4; _pegar()
	elif not _hecho and reloj < 0.0: _hecho = true
	if _hecho and reloj <= 0.0 and not muerto: return _termina(randf_range(0.35, 1.1) * (1.5 if lejos else 1.0) + (4.5 if tipo == "bruja" else 3.2 if tipo == "nido" else 0.0))
	return Vector3.ZERO

func _termina(s: float) -> Vector3: _fin_turno(); estado = "va"; espera = s; gira = 0.0; escudo = 3 if tipo in ["guardia", "cangrejo"] else 0; return Vector3.ZERO

func _teletransporte() -> void:
	var a := global_position; Fx.particulas("magia", a + Vector3(0, 1, 0), Vector3.UP, Color("6fe0ff"), 1.8); var q := Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized() * 8.0; global_position = juego.mundo.contener(juego.jugador.global_position + q + Vector3(0, 0.3, 0), juego.isla, true, 1.5); reset_physics_interpolation(); Fx.particulas("magia", global_position + Vector3(0, 1, 0), Vector3.UP, Color("6fe0ff"), 1.8); Fx.anillo(global_position, 2.0, Color("6fe0ff"), 0.4); Sfx.en("onda", global_position, -3.0, 1.5); espera = 0.9

func _pegar() -> void:
	var j: Jugador = juego.jugador; var v := j.global_position - global_position; var h := v.y; v.y = 0
	match tipo:
		"medusa":
			# A shock all round, and it jumps to other jellyfish close by.
			bulto = 0.7; Sfx.en("rayo", global_position, 0.0, 1.2); Fx.anillo(global_position + Vector3(0, 0.3, 0), 3.6, Color("d8b0ff"), 0.4); Fx.sacudir(0.2)
			for i in 6: Fx.rayo(global_position + Vector3(0, vuela + 0.6, 0), global_position + Vector3(cos(i * 1.05), 0.05, sin(i * 1.05)) * 3.2, Color("d8b0ff"))
			for o in juego.enemigos: if o != self and o is Enemigo and o.tipo == "medusa" and not o.muerto and o.global_position.distance_to(global_position) < 8.0: Fx.rayo(global_position + Vector3(0, 1.6, 0), o.global_position + Vector3(0, 1.6, 0), Color("ffd0ff")); var ce := Geometry3D.get_closest_point_to_segment(j.global_position, global_position, o.global_position); if ce.distance_to(j.global_position) < 1.0 and h < 1.6: j.recibir(dano * 0.6, ce, 8.0)
			if v.length() < 3.4 and h < 2.2: if j.recibir(dano, global_position, 9.0): j.frio = maxf(j.frio, 1.0)
		"bomba", "pato": _morir(Vector3.UP, true)
		"cangrejo":
			Sfx.en("campo_roto", global_position, -4.0, 1.5); bulto = 1.3; Fx.anillo(global_position, 3.0, Color("5ce0ff"))
			for i in 8: juego.bala(global_position + Vector3(0, 0.9, 0), Vector3(0, 0, 1).rotated(Vector3.UP, atan2(mira.x, mira.z) + i * TAU / 8), dano, Color("8ff0ff")); juego.tiros[-1].v = 11.0; juego.tiros[-1].q = 13.0
		"dinamitero": Sfx.en("muelle", global_position, -4.0, 1.0); juego.lanzar_bomba(global_position + Vector3(0, 2.0, 0), juego.mundo.contener(j.global_position + j.velocity * 0.45, juego.isla, true, 1.0), dano, 1.15)
		"nido":
			bulto = 0.8; Fx.anillo(global_position, 4.0, Color("ff8ad0"), 0.5)
			if juego.enemigos.size() < 10: juego.crear(["topo", "topo", "murci"].pick_random(), juego.mundo.contener(global_position + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized() * 3.0, juego.isla, true, 1.2), 1)
		"caja" when clase == "ostra":
			Sfx.en("disparo", global_position, 0.0, 0.7); bulto = 1.2; var po := global_position + Vector3(0, 1.7, 0) + mira * 0.8; var dp := (j.global_position + Vector3(0, 1.0, 0) - po).normalized()
			for i in 3: juego.bola(po, dp.rotated(Vector3.UP, (i - 1) * 0.26), dano, Color("ffe0f4")); juego.tiros[-1].v = 12.0
		"caja" when clase == "cobra":
			# Spits where you are and where you are going, and the puddles stay.
			Sfx.en("vapor", global_position, 2.0, 0.8); bulto = 1.25; Fx.particulas("magia", global_position + Vector3(0, 2.2, 0) + mira, mira, Color("a8ff5a"), 1.6)
			for i in 2: var p: Vector3 = juego.mundo.contener(j.global_position + j.velocity * 0.7 * i, juego.isla, true, 1.0); p.y = juego.mundo.suelo(p); juego.veneno(p, 1.9, 2.6, dano * 0.55, Color("a8ff5a"))
			juego.bola(global_position + Vector3(0, 1.9, 0) + mira, (j.global_position + Vector3(0, 1.0, 0) - global_position - Vector3(0, 1.9, 0)).normalized(), dano, Color("a8ff5a"))
		"caja": Sfx.en("muelle", global_position, 0.0, 1.3); bulto = 1.3; for i in 2: juego.lanzar_bomba(global_position + Vector3(0, 2.4, 0), juego.mundo.contener(j.global_position + (j.velocity * 0.5 if i == 0 else Vector3(randf_range(-4, 4), 0, randf_range(-4, 4))), juego.isla, true, 1.0), dano, 1.1 + 0.2 * i)
		"bruja":
			Sfx.en("rugido", global_position, -10.0, 1.7); Fx.anillo(global_position, 5.0, Color("c08aff"), 0.6)
			for i in 2: if juego.enemigos.size() < 18: juego.crear("esbirro", juego.mundo.contener(global_position + Vector3(randf_range(-3, 3), 0.2, randf_range(-3, 3)), juego.isla, true, 1.5), 1)
		"mago": Sfx.en("hechizo", global_position); juego.bola(global_position + mira * 0.8 + Vector3(0, 1.5 * esc, 0), (j.global_position + Vector3(0, 1, 0) - global_position - Vector3(0, 1.5 * esc, 0)).normalized(), dano)
		"guerrero", "verdugo":
			var p := global_position + mira * (2.1 if tipo == "guerrero" else 2.3); Fx.anillo(p, 3.2, Color("ffb09a")); Fx.particulas("cascote", p, Vector3.UP, Color.WHITE, 0.6); Fx.particulas("polvo", p, Vector3.UP, Color(0.93, 0.88, 0.8), 1.4); Fx.sacudir(0.35); Sfx.en("golpe_pesado", p, -2.0, 1.15)
			var q := j.global_position - p; q.y = 0; if q.length() < 2.75 and h < 1.0: j.recibir(dano, global_position, 13.0)
		_:
			Sfx.en("tajo1", global_position, -4.0, 0.9)
			if v.length() < float(GOLPE[tipo][1]) + 0.55 and h < 1.5 and mira.dot(v.normalized()) > 0.3:
				if j.recibir(dano, global_position) and Partida.tema() == 1: j.frio = 1.5; Fx.flash(j.modelo, 0.5, juego.hielo); Fx.texto(j.global_position + Vector3(0, 3.0, 0), "¡Congelado!", 30, Color("a8e8ff"))

func _fin_turno() -> void: _sin_laser(); if turno: turno = false; juego.soltar_turno(self)
func arder(x: float) -> void: fuego = 2.6; fuego_d = x
func helar(s: float) -> void: helado = s; Fx.flash(modelo, minf(s, 0.9), juego.hielo); Fx.particulas("magia", global_position + Vector3(0, 1, 0), Vector3.UP, Color("a8f0ff"), 1.2)

func recibir(x: float, empuje: Vector3, fuerte: bool, _crit := false, dot := false) -> void:
	if muerto or oculto and x < vida_max * 9.0 or hondo > 0.6 and tipo == "topo" and not dot and x < vida_max * 9.0: return
	if escudo > 0 and estado in ["va", "avisa"] and not dot and empuje != Vector3.ZERO and mira.dot(Vector3(empuje.x, 0, empuje.z).normalized()) < -0.25:
		# Shield up: only a finisher, a charged blow or the back get through.
		if fuerte: escudo = 0; Fx.texto(global_position + Vector3(0, 2.8, 0), "¡Guardia rota!", 38, Color("ffd54a")); Sfx.en("escudo", global_position, 3.0, 0.7)
		else:
			escudo -= 1; Sfx.en("escudo", global_position, 0.0, 1.1); Fx.particulas("chispa", global_position + mira * 0.7 + Vector3(0, 1.1, 0), mira + Vector3.UP, Color("cfe0ff"), 0.9); impulso = empuje * 0.35; bulto = 0.93; if estado == "va": anim("Block_Hit", 0.05, 1.6, true)
			if escudo > 0: Fx.texto(global_position + Vector3(0, 2.6, 0), "¡Bloqueado!", 28, Color("cfe0ff")); return
			Fx.texto(global_position + Vector3(0, 2.8, 0), "¡Guardia rota!", 38, Color("ffd54a")); estado = "herido"; reloj = 1.3; _fin_turno(); return
	if clase == "ostra" and float(pz.get("y", 1.0)) < 0.9 and not dot: x *= 0.3; Sfx.en("escudo", global_position, -4.0, 1.3, 0.1, 0.08); Fx.texto(global_position + Vector3(0, 2.4, 0), "¡Cerrada!", 28, Color("e0d0ff"), 0.6)
	if rasgo == "blindado" and not fuerte and not dot: x *= 0.45; Sfx.en("escudo", global_position, -8.0, 1.3, 0.1, 0.08)
	t_ileso = 0.0; vida -= x; barra.visible = true; barra.material_override.set_shader_parameter("v", clampf(vida / vida_max, 0, 1)); Fx.flash(modelo, 0.07 if not dot else 0.04)
	if dot: Fx.numero(global_position + Vector3(0, alto + vuela, 0), x, false, Color("ff9a4a"))
	if vida <= 0.0 and clase == "momia" and not ovillo and not fuerte and not dot and x < vida_max * 3.0 and rasgo == "" and juego.modo == "ronda":
		# Comes apart... and ties itself together again unless you finish the job. A finisher never lets it.
		ovillo = true; vida = vida_max * 0.3; _fin_turno(); estado = "ovillo"; reloj = 2.4; impulso = empuje * 0.5; bulto = 0.6; barra.material_override.set_shader_parameter("v", 0.3); Fx.texto(global_position + Vector3(0, 2.0, 0), "¡Se levanta! Remátala", 30, Color("ffe8b0"), 1.1); Sfx.azar("huesos", 3, global_position, -4.0, 0.7); return
	if vida <= 0.0: _morir(empuje, fuerte); return
	if estado == "ovillo": bulto = 0.7; return
	if dot or empuje == Vector3.ZERO: return
	var pesado := tipo in ["guerrero", "verdugo", "caja", "nido", "cangrejo"]; var firme := rasgo != "" or pesado and not fuerte or gira > 0.0 and not tipo in ["gargola", "murci", "sabueso"]; bulto = 0.78; impulso = empuje * (0.0 if tipo in ["caja", "nido"] else 0.35 if firme else (0.6 if pesado else 1.0)); velocity.y = empuje.y
	if estado == "avisa" and reloj < 0.22 and not fuerte: return   # Too late to interrupt: dodge it.
	if tipo == "nido": return
	hondo = 0.0; cava = false
	if not firme: _fin_turno(); gira = 0.0; estado = "herido"; reloj = 0.5 if fuerte else 0.32; anim("Hit_B" if fuerte else "Hit_A", 0.04, 1.7, true)

func _choca(c: Vector3) -> void:
	## No void here: walls hurt instead.
	global_position = c; var f := impulso.length(); impulso = -impulso * 0.25
	if muro > 0.0: return
	muro = 1.0; reloj = maxf(reloj, 0.9); Fx.texto(global_position + Vector3(0, 2.8, 0), "¡Contra la pared!", 36, Color("ffd54a")); Fx.particulas("polvo", global_position + Vector3(0, 1, 0), Vector3.UP, Color(0.85, 0.82, 0.8), 1.3); Sfx.en("golpe_pesado", global_position, -2.0, 1.3); Fx.sacudir(0.2); recibir(Partida.dano(juego.jugador.arma) * 0.11 * f, Vector3.ZERO, false)

func _caer() -> void:
	muerto = true; caida = true; _fin_turno(); juego.baja(self); if ap: ap.play("Jump_Idle", 0.1)
	velocity = impulso * 1.1 + Vector3(0, 5, 0); barra.visible = false; Fx.texto(global_position + Vector3(0, 2.6, 0), "¡Al vacío!", 46, Color("ffd54a"), 1.0); Sfx.en("tajo_pesado", global_position, 0.0, 0.8)

func _trofeo() -> void:
	var p := global_position; var c: Color = RASGOS[rasgo].color; Fx.anillo(p, 7.0, c, 0.6); Fx.particulas("magia", p + Vector3(0, 1.4, 0), Vector3.UP, c, 2.2); Fx.sacudir(0.5); Sfx.en("explosion", p, 0.0, 1.2); Fx.texto(p + Vector3(0, 3.4, 0), "¡Campeón vencido!", 44, c.lightened(0.3), 1.2); juego.soltar_monedas(p + Vector3(0, 1.5, 0), 12 + 3 * int(Partida.d.mundo_max)); juego.soltar_bono(Partida.BONOS.keys().pick_random(), juego.mundo.contener(p, juego.isla, true, 1.5))
	if rasgo == "explosivo": var j = juego; var x := dano * 1.3; Fx.peligro(p, 4.4, 0.95); Sfx.en("aviso", p, 2.0, 0.6); juego.get_tree().create_timer(0.95, false).timeout.connect(func(): if is_instance_valid(j): j.estallido(p, 4.4, x))

func _morir(empuje: Vector3, fuerte: bool) -> void:
	muerto = true; _fin_turno(); juego.baja(self); barra.visible = false; if ap: ap.active = false
	Fx.flash(modelo, 0.4); if fuerte: Fx.empujon(empuje.normalized() * 0.25)
	# Pops like a balloon: swells white, then bursts.
	var d := empuje.normalized(); var t := create_tween(); t.tween_property(modelo, "scale", Vector3(1.28, 1.2, 1.28) * esc, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); t.parallel().tween_property(self, "global_position", global_position + Vector3(d.x, 0.25, d.z) * 0.6, 0.09); t.tween_callback(_pop.bind(false, d))

func _pop(vacio: bool, d := Vector3.UP) -> void:
	if rasgo != "": _trofeo()
	var p := global_position + Vector3(0, alto * 0.5 + y_vuelo, 0); var tm := Partida.tema()
	if not vacio:
		if esquel: Fx.particulas("hueso", p, d + Vector3(0, 0.9, 0), Color.WHITE, esc); Fx.particulas("craneo", p + Vector3(0, 0.6, 0), d * 0.7 + Vector3.UP); Sfx.azar("huesos", 3, p, 1.0)
		elif tm == 6: Fx.particulas("polvo", p, d + Vector3.UP, Color(0.95, 0.8, 0.5), 2.2); Fx.particulas("chispa" if ap else "cascote", p, d + Vector3(0, 0.8, 0), Color("ffd98a") if ap else Color.WHITE, 1.1 * esc); Fx.particulas("magia", p, Vector3.UP, Color("7dffe0"), 1.6); Sfx.azar("huesos" if clase == "momia" else "piedra", 3, p, 0.0, 0.8)
		elif tm == 7: Fx.particulas("polvo", p, d + Vector3.UP, Color(0.7, 0.95, 1.0), 2.0); Fx.particulas("magia", p, d + Vector3.UP, Color("8ff0ff"), 2.4); Fx.particulas("chispa" if ap else "magia", p, Vector3.UP, Color("ff9ac8"), 1.4); Sfx.en("chapuzon", p, -6.0, randf_range(1.4, 1.9)); Sfx.azar("golpe", 3, p, -6.0, 1.2)
		elif tm == Partida.HISTORIA + 2: Fx.particulas("magia", p, d + Vector3.UP, Color("9adf6a") if clase != "calabaza" else Color("ff9a3a"), 2.0); Fx.particulas("hueso" if ap else "cascote", p, d + Vector3(0, 0.8, 0), Color.WHITE, 0.9); Sfx.azar("golpe", 3, p, -2.0, 0.7)
		elif tm == 3: Fx.particulas("chispa", p, d + Vector3(0, 0.6, 0), Color("c9d4ff"), 1.4); Fx.particulas("magia", p + Vector3(0, 0.5, 0), Vector3.UP, Color("c07aff"), 2.0); Sfx.en("escudo", p, -2.0, 0.8); Sfx.azar("huesos", 3, p, -4.0, 0.8)
		elif tm == 5: Fx.particulas("cascote", p, d + Vector3(0, 0.8, 0), Color.WHITE, 1.1 * esc); Fx.particulas("magia", p, Vector3.UP, Color("ffc060") if tipo != "nido" else Color("ff5ab8"), 2.0); Sfx.azar("piedra", 3, p, 2.0, 1.2); if tipo == "nido": Fx.sacudir(0.7); Sfx.en("explosion", p, 4.0, 1.1); Fx.texto(p + Vector3(0, 1.5, 0), "¡Nido roto!", 48, Color("ff9ad0"), 1.2)
		else: Fx.particulas("confeti", p, d * 0.6 + Vector3.UP, Color.WHITE, 1.3 * esc); Sfx.en("muelle", p, -2.0, randf_range(0.9, 1.4)); Sfx.azar("golpe", 3, p, -5.0, 1.5)
		Fx.particulas("magia", p, Vector3.UP, Color("8ff0ff"), 1.3); Fx.particulas("polvo", p, Vector3.UP); Fx.anillo(global_position, 2.3 * esc, Color("bff6ff"), 0.35)
	if tipo in ["bomba", "pato"] and not vacio: juego.estallido(global_position, 3.0, dano)
	var q: Vector3 = p if not vacio else juego.jugador.global_position + Vector3(0, 3.0, 0); juego.soltar_almas(q, almas)
	if randf() < 0.4: juego.soltar_monedas(q, randi_range(1, 2) + int(Partida.d.mundo) + (3 if almas > 8 * Partida.mult_almas() else 0))
	caida = false; queue_free()

# --- Creatures made of parts ------------------------------------------------------------------------
func _mueve_partes(dt: float, s: float, _dist: float) -> void:
	var r := juego.t_total as float + lado * 3.0; var anda := clampf(s / 3.0, 0.0, 1.0); fase += dt * (5.0 + s * 2.2); var k := 1.0 - exp(-16.0 * dt); var gol := estado == "herido"; var av := estado == "avisa"; var pg := estado == "pega"; salto = maxf(0.0, salto - dt * 3.0)
	pz.raiz.position.y = y_vuelo + sin(salto * PI) * 0.7 - hondo * 2.1
	if hondo > 0.0 and not cava: hondo = maxf(0.0, hondo - dt * 5.0)
	barra.visible = barra.visible and hondo < 0.5
	match tipo:
		"osito", "soldado", "topo", "dinamitero":
			var rig := tipo == "soldado"; var paso := sin(fase) * anda; pz.pD.rotation.x = paso * (0.7 if rig else 0.95); pz.pI.rotation.x = -paso * (0.7 if rig else 0.95); pz.cuerpo.position.y = float(PARTES[clase].cuerpo[1].y) + absf(cos(fase)) * 0.07 * anda; pz.raiz.rotation.z = lerpf(pz.raiz.rotation.z, (0.0 if rig else sin(fase) * 0.16 * anda) + (0.35 * sin(r * 30.0) * 0.3 if gol else 0.0), k); pz.raiz.rotation.x = lerpf(pz.raiz.rotation.x, -0.35 if gol else (-0.15 if av else 0.22 if pg and not rig else 0.0), k)
			var bd := -paso * 0.7; var bi := paso * 0.7
			if clase == "momia" and not (av or pg): bd = -1.35 + 0.12 * sin(r * 3.0); bi = -1.35 + 0.12 * cos(r * 2.6)      # arms out, sleepwalking
			if estado == "ovillo": pz.raiz.rotation.x = lerpf(pz.raiz.rotation.x, -1.45 + (0.2 * sin(r * 40.0) if reloj < 0.8 else 0.0), k); pz.raiz.position.y += 0.25
			if rig: bd = -1.45 if av or pg else -0.75; bi = -1.2 if av or pg else paso * 0.7; pz.bD.rotation.y = 0.0
			elif av: bd = -2.7; bi = -2.7
			elif pg: bd = -0.9; bi = -0.9
			else: bd -= 0.5; bi -= 0.5
			pz.bD.rotation.x = lerpf(pz.bD.rotation.x, bd, k); pz.bI.rotation.x = lerpf(pz.bI.rotation.x, bi, k); pz.bD.rotation.z = lerpf(pz.bD.rotation.z, -0.6 if av and not rig else -0.18, k); pz.bI.rotation.z = lerpf(pz.bI.rotation.z, 0.6 if av and not rig else 0.18, k); pz.cab.rotation = Vector3(0.05 * sin(r * 3.0), 0.0, 0.14 * sin(r * 2.1) if not rig else 0.0)
		"sabueso":
			# Gallop: front pair and back pair out of step, spine rocking between them.
			var g: float = juego.t_total * 17.0 + lado; var z := clampf(s / 6.0, 0.0, 1.0); var f := sin(g) * 1.05 * z; var a := sin(g + 2.2) * 1.05 * z; var q := 0.12 * sin(r * 14.0) if gol else 0.0
			if pg and gira > 0.0: f = -1.35; a = 1.15
			elif av: f = -0.75; a = 0.35
			pz.bD.rotation.x = lerpf(pz.bD.rotation.x, f, k); pz.bI.rotation.x = lerpf(pz.bI.rotation.x, f + 0.35 * z, k); pz.pD.rotation.x = lerpf(pz.pD.rotation.x, a, k); pz.pI.rotation.x = lerpf(pz.pI.rotation.x, a - 0.35 * z, k)
			pz.raiz.position.y += maxf(0.0, sin(g + 0.9)) * 0.22 * z - (0.12 if av else 0.0); pz.raiz.rotation.x = lerpf(pz.raiz.rotation.x, -0.25 if pg and gira > 0.0 else (0.2 if av else sin(g + 1.2) * 0.13 * z), k)
			pz.cab.rotation = Vector3((-0.3 if pg else 0.25 if gol else -0.1 - sin(g) * 0.1 * z) + q, 0, 0); pz.cola.rotation = Vector3(-0.5 * z, sin(r * (18.0 if av else 7.0)) * 0.35, 0)
		"pato":
			pz.raiz.rotation.z = sin(fase * 1.2) * 0.2 * anda; pz.pD.rotation.x = sin(fase * 1.2) * 0.8 * anda; pz.pI.rotation.x = -sin(fase * 1.2) * 0.8 * anda; pz.cuerpo.position.y = float(PARTES[clase].cuerpo[1].y) + absf(sin(fase * 1.2)) * 0.1 * anda + (0.12 * sin(r * 2.4) if clase == "globo" else 0.0)
			if clase == "pato" and fmod(r, 1.6) < dt: Sfx.en("pato", global_position, -12.0, randf_range(0.9, 1.2), 0.0, 0.3)
		"peonza":
			if clase == "escarabajo":
				var ro := dt * ((14.0 if pg and gira > 0.0 else 0.0) + s * 1.3 + (18.0 if av else 0.0)); pz.cuerpo.rotate_x(ro); pz.bicho.position.y = 1.42 + absf(sin(r * (22.0 if pg or av else 9.0))) * 0.07; pz.raiz.rotation.z = 0.35 * sin(r * 6.0) if gol else 0.0; pz.bicho.rotation.x = -0.35 if gol else 0.12; return
			var vg := 30.0 if pg or av else (3.0 if gol else 14.0); pz.cuerpo.rotation.y += dt * vg; var inc := 0.4 if gol else (0.28 if pg else 0.1); pz.raiz.rotation.x = lerpf(pz.raiz.rotation.x, inc * sin(r * (5.0 if gol else 9.0)) + (0.2 if pg else 0.0), k); pz.raiz.rotation.z = inc * cos(r * (5.0 if gol else 9.0))
		"cangrejo":
			pz.raiz.position.y += absf(sin(fase * 1.6)) * 0.08 * anda; pz.pats.rotation.y = sin(fase * 1.6) * 0.16 * anda; pz.raiz.rotation.z = sin(r * 34.0) * 0.06 if av else 0.0; var ab := -1.0 if av else (0.55 if pg else 0.1 * sin(r * 3.0)); pz.bD.rotation = Vector3(ab, 0.5, 0); pz.bI.rotation = Vector3(ab, -0.5, 0)
		"medusa":
			if estado != "nace": y_vuelo = move_toward(y_vuelo, vuela + sin(r * 1.8) * 0.3, dt * 3.0)
			var pu := sin(r * (3.2 if not av else 15.0)); pz.cuerpo.scale = Vector3(1.0 + 0.09 * pu, 1.0 - 0.12 * pu, 1.0 + 0.09 * pu); pz.cola.scale = Vector3(1.0 - 0.1 * pu, 1.0 + 0.16 * pu, 1.0 - 0.1 * pu); pz.cola.rotation = Vector3(0.22 * sin(r * 1.7) - 0.25 * anda, r * 0.4, 0.2 * cos(r * 1.4)); pz.raiz.rotation.x = 0.2 * anda
		"nido": pz.cab.scale = Vector3.ONE * (1.0 + 0.09 * sin(r * (4.0 if not av else 16.0))); pz.cab.rotation.y += dt * 0.6
		"gargola", "murci":
			if estado != "pega" and estado != "nace": y_vuelo = move_toward(y_vuelo, vuela + sin(r * 2.0) * 0.25 - (0.8 if gol else 0.0), dt * 5.0)
			var b := sin(r * (13.0 if not pg else 4.0)) * (0.75 if not pg else 0.15); pz.aI.rotation.z = b + 0.15; pz.aD.rotation.z = -b - 0.15; pz.cuerpo.rotation.x = lerpf(pz.cuerpo.rotation.x, 0.75 if pg else (-0.45 if av else 0.15), k); pz.cuerpo.position.y = 0.9
			if fmod(r, 0.48) < dt: Sfx.en("aleteo", global_position, -16.0, 1.6, 0.1, 0.05)
		"caja":
			var sube := 1.9 if av or (pg and not _hecho) else (1.55 if estado == "va" and espera < 1.2 else 0.55); if gol: sube = 1.3
			var y := lerpf(float(pz.get("y", 0.5)), sube, 1.0 - exp(-(18.0 if pg else 7.0) * dt)); pz.y = y; pz.cab.position = Vector3(0.12 * sin(r * 5.0), y, 0.1 * cos(r * 4.0)); pz.cab.rotation = Vector3(-0.3 if av else 0.1 * sin(r * 4.0), 0, 0.12 * sin(r * 5.0)); pz.cab.scale = Vector3.ONE * (0.6 if y < 0.8 else 1.0); pz.tapa.rotation.x = lerpf(pz.tapa.rotation.x, -2.0 if y > 0.9 else 0.0, k)
			for i in 5: var q := (i + 0.5) / 5.0; pz.aros[i].position = Vector3(0, 0.5, 0).lerp(pz.cab.position, q); pz.aros[i].visible = y > 0.9
	if pz.has("llave"): pz.llave.rotation.z += dt * (3.0 + s * 2.0)
