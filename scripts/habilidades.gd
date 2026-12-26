class_name Habilidades
## The skill map: four paths of eight skills. Every kill gives experience, every level one point.
const RAMAS := {
	"g": {"nombre": "Guerrero", "color": Color("ff6a5a"), "s": Vector2(-1, -1), "lema": "Espada, críticos y rachas"},
	"t": {"nombre": "Tanque", "color": Color("5ab0ff"), "s": Vector2(1, -1), "lema": "Vida, escudo y martillo"},
	"a": {"nombre": "Arquero", "color": Color("7ddf6a"), "s": Vector2(-1, 1), "lema": "Ballesta, distancia y velocidad"},
	"h": {"nombre": "Hechicero", "color": Color("c08aff"), "s": Vector2(1, 1), "lema": "Fuego, hielo, rayo y poder"},
}
## Place of the eight skills of a path (mirrored for each corner), and which ones open them.
const SITIO := [Vector2(92, 66), Vector2(214, 72), Vector2(98, 180), Vector2(338, 78), Vector2(222, 186), Vector2(104, 296), Vector2(350, 200), Vector2(462, 292)]
const DE := [[], [0], [0], [1], [1, 2], [2], [3, 4], [6, 5]]
const PIDE := [0, 0, 0, 0, 0, 0, 5, 12]        # points already spent on the path
## name, levels, icon, what each level does (one text per level or one with %s), active?
const N := {
	"g1": ["Filo", 5, "espada", "Espada y martillo hacen un %d %% más de daño", [6, 12, 18, 24, 30]],
	"g2": ["Frenesí", 4, "rayo", "Atacas un %d %% más rápido con espada y martillo", [5, 10, 15, 20]],
	"g3": ["Ojo crítico", 4, "ojo", "+%d %% de probabilidad de golpe crítico", [4, 8, 12, 16]],
	"g4": ["Vampiro", 3, "gota", "Cada enemigo que cae te devuelve %d de vida", [2, 4, 6]],
	"g5": ["Verdugo", 3, "calavera", "+%d %% de daño a enemigos con menos de un tercio de vida", [20, 40, 60]],
	"g6": ["Remate", 3, "puno", "El último golpe del combo pega un %d %% más", [20, 40, 60]],
	"g7": ["Grito de guerra", 3, "grito", "Tecla R: %d segundos pegando un 40 %% más y corriendo más", [7, 9, 11]],
	"g8": ["Sed de sangre", 1, "corona", "Tras matar, tu siguiente golpe es crítico seguro", []],
	"t1": ["Aguante", 5, "corazon", "+%d de vida máxima", [20, 40, 60, 80, 100]],
	"t2": ["Piel dura", 4, "armadura", "Recibes un %d %% menos de daño", [6, 12, 18, 24]],
	"t3": ["Escudo", 3, "escudo", "Llevas un escudo que para un golpe entero cada %d segundos", [14, 11, 8]],
	"t4": ["Espinas", 3, "pinchos", "Quien te pega recibe un %d %% de tu daño", [60, 120, 180]],
	"t5": ["Mazazo", 4, "martillo", "El martillo hace un %d %% más de daño y su onda llega más lejos", [8, 16, 24, 32]],
	"t6": ["Segundo aliento", 2, "fenix", "Una vez por ronda, en vez de caer te quedas con un %d %% de vida", [25, 50]],
	"t7": ["Barrera", 3, "burbuja", "Tecla R: %d segundos en los que nada te hace daño", [3, 4, 5]],
	"t8": ["Coloso", 1, "montana", "Los golpes ya no te interrumpen y tienes un 15 % más de vida", []],
	"a1": ["Puntería", 5, "diana", "La ballesta hace un %d %% más de daño", [7, 14, 21, 28, 35]],
	"a2": ["Recarga rápida", 4, "rayo", "Disparas un %d %% más rápido", [8, 16, 24, 32]],
	"a3": ["Perforar", 3, "flecha", "Los virotes atraviesan a %d enemigos más", [1, 2, 3]],
	"a4": ["Doble disparo", 3, "doble", "%d %% de probabilidad de soltar dos virotes extra", [15, 30, 45]],
	"a5": ["Cazador", 3, "ojo", "+%d %% de daño a más de diez metros", [12, 24, 36]],
	"a6": ["Pies ligeros", 4, "bota", "Corres un %d %% más", [4, 8, 12, 16]],
	"a7": ["Lluvia de flechas", 3, "lluvia", "Tecla R: caen %d virotes sobre los enemigos", [16, 24, 32]],
	"a8": ["Virotes explosivos", 1, "bomba", "Cada virote estalla y daña a los que están al lado", []],
	"h1": ["Poder", 5, "orbe", "La barra de Poder se llena un %d %% más deprisa", [10, 20, 30, 40, 50]],
	"h2": ["Ascuas", 3, "llama", "%d %% de probabilidad de prender fuego. El lanzallamas quema más en esa medida", [12, 24, 36]],
	"h3": ["Escarcha", 3, "copo", "%d %% de probabilidad de helar: van a la mitad de velocidad", [12, 24, 36]],
	"h4": ["Chispa", 3, "rayo", "%d %% de probabilidad de que el golpe salte a otros dos", [10, 20, 30]],
	"h5": ["Sobrecarga", 4, "estrella", "El golpe especial hace un %d %% más de daño", [15, 30, 45, 60]],
	"h6": ["Imán", 3, "iman", "Atraes almas y monedas de más lejos y ganas un %d %% más de almas", [8, 16, 24]],
	"h7": ["Nova", 3, "nova", "Tecla R: explosión de fuego de %d metros que prende a todos", [6, 7, 8]],
	"h8": ["Eco", 1, "eco", "Un tercio de las veces el golpe especial no gasta Poder", []],
}
const ACTIVAS := {"g7": 24.0, "t7": 28.0, "a7": 20.0, "h7": 18.0}      # cooldown at level 1; each level takes 2 s off

static func rango(id: String) -> int: return int(Partida.d.hab.get(id, 0))
static func valor(id: String) -> float: var r := rango(id); return 0.0 if r == 0 else float(N[id][4][r - 1]) if not N[id][4].is_empty() else 1.0
static func pct(id: String) -> float: return valor(id) / 100.0
static func gastados(rama := "") -> int:
	var s := 0; for k in Partida.d.hab: if rama == "" or k.begins_with(rama): s += int(Partida.d.hab[k])
	return s
static func xp_de(n: int) -> int: return ceili(40.0 * pow(n - 1, 1.75))      # total experience to be level n
static func nivel() -> int: return int(pow(float(Partida.d.xp) / 40.0, 1.0 / 1.75) + 0.0001) + 1
static func puntos() -> int: return maxi(0, nivel() - 1 - gastados())
static func avance() -> float: var n := nivel(); return clampf(float(int(Partida.d.xp) - xp_de(n)) / maxf(1.0, xp_de(n + 1) - xp_de(n)), 0, 1)

static func falta(id: String) -> String:
	## Why a skill cannot be raised yet. "" = it can.
	var i := int(id[1]) - 1; var r := id[0]
	if rango(id) >= int(N[id][1]): return "Al máximo"
	if not DE[i].is_empty() and not DE[i].any(func(k): return rango(r + str(k + 1)) > 0): return "Antes: " + " o ".join(DE[i].map(func(k): return N[r + str(k + 1)][0]))
	if gastados(r) < PIDE[i]: return "Pide %d puntos en %s (llevas %d)" % [PIDE[i], RAMAS[r].nombre, gastados(r)]
	return "" if puntos() > 0 else "Sin puntos: sube de nivel luchando"

static func subir(id: String) -> bool:
	if falta(id) != "": return false
	Partida.d.hab[id] = rango(id) + 1; if ACTIVAS.has(id) and String(Partida.d.activa) == "": Partida.d.activa = id
	Partida.guardar(); return true
static func reiniciar() -> void: Partida.d.hab = {}; Partida.d.activa = ""; Partida.guardar()

static func texto(id: String, r: int) -> String: var q: Array = N[id]; return String(q[3]).replace("%%", "%") if q[4].is_empty() else String(q[3]) % q[4][clampi(r, 1, q[1]) - 1]
static func titulo() -> String:
	## What kind of hero this is, from where the points went.
	var m := ""; var mm := 0; var tot := gastados(); for r in RAMAS: var g := gastados(r); if g > mm: mm = g; m = r
	return "Aprendiz" if tot < 3 else "Aventurero" if mm < tot * 0.5 else String(RAMAS[m].nombre)
