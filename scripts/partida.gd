extends Node
## Saved progress and every balance number in one place.
const RUTA := "user://cielo_roto.json"       # first save; the others add _2, _3...
const HUECOS := 6
const HISTORIA := 6            # maps of the adventure; the one after them is survival
const ORDEN := ["espada", "martillo", "ballesta", "lanzallamas"]
const ARMAS := {
	"espada": {"nombre": "Espada", "tiers": ["Rusty Poker", "Kingsteel", "Frostfang", "Magmablade", "Starsplitter"], "dano": [12, 19, 29, 44, 66], "coste": [40, 30, 90, 200, 420], "largo": [1.26, 1.44, 1.55, 1.68, 1.95], "alcance": 3.0, "texto": "Rápida. Tres golpes encadenados."},
	"martillo": {"nombre": "Martillo", "tiers": ["Quarry Bonker", "Guard Mauler", "Icebreaker", "Volcano Fist", "Sundowner"], "dano": [27, 42, 64, 97, 145], "coste": [45, 50, 110, 230, 460], "largo": [1.6, 1.6, 1.65, 1.65, 1.7], "alcance": 3.3, "texto": "Lento y brutal. El segundo golpe revienta el suelo."},
	"ballesta": {"nombre": "Ballesta", "tiers": ["Twigshot", "Siegebow", "Borealis", "Scorcher", "Constellation"], "dano": [11, 17, 26, 39, 58], "coste": [60, 45, 100, 210, 430], "largo": [1, 1, 1, 1, 1], "alcance": 20.0, "texto": "A distancia. Dispara sin dejar de moverte."},
	"lanzallamas": {"nombre": "Lanzallamas", "tiers": ["Backyard Burner", "Toastmaster", "Frostbreath", "Dragonsneeze", "Sunspitter"], "dano": [3, 5, 8, 12, 18], "coste": [80, 50, 105, 220, 440], "largo": [1, 1, 1, 1, 1], "alcance": 6.2, "texto": "Mantén el clic y quema a todos los de delante. Si abusas, se recalienta."},
}
const PODER := ["", "", "Hielo: el último golpe lanza una onda cortante", "Fuego: los enemigos arden", "Rayo: cada golpe salta a otro enemigo"]
const PODER_B := ["", "", "Hielo: el virote atraviesa enemigos", "Fuego: los enemigos arden", "Rayo: tres virotes por disparo"]
const PODER_L := ["", "", "Hielo: el fuego azul frena a los enemigos", "Fuego: llega más lejos y quema el doble", "Rayo: las llamas saltan a otro enemigo"]
const LLAMA := [Color("ff8a2e"), Color("ffb23a"), Color("58c8ff"), Color("ff5a1e"), Color("b07bff")]
const COLOR := [Color("cfd6df"), Color("ffe9b0"), Color("5fd0ff"), Color("ff8a2e"), Color("b48bff")]
const VIDA_COSTE := [25, 55, 110, 190, 300]
const ENERGIA_COSTE := [30, 75, 150]
const ENEMIGO := {
	"esbirro": {"vida": 26, "dano": 8, "vel": 2.7, "almas": 3, "modelo": "Skeleton_Minion", "escala": 1.0},
	"picaro": {"vida": 22, "dano": 9, "vel": 4.6, "almas": 4, "modelo": "Skeleton_Rogue", "escala": 0.95},
	"guerrero": {"vida": 85, "dano": 18, "vel": 2.3, "almas": 9, "modelo": "Skeleton_Warrior", "escala": 1.22},
	"mago": {"vida": 30, "dano": 11, "vel": 2.4, "almas": 6, "modelo": "Skeleton_Mage", "escala": 1.05},
	# Gloomhold: the cursed garrison.
	"guardia": {"vida": 58, "dano": 12, "vel": 3.1, "almas": 6, "modelo": "Knight", "escala": 1.0, "look": [Color("3a3550"), Color("8fa08a")]},
	"ballestero": {"vida": 36, "dano": 13, "vel": 3.0, "almas": 6, "modelo": "Rogue", "escala": 1.0, "look": [Color("40285a"), Color("8fa08a")]},
	"verdugo": {"vida": 130, "dano": 21, "vel": 2.7, "almas": 13, "modelo": "Barbarian", "escala": 1.3, "look": [Color("6a1f2a"), Color("7f9080")]},
	"hechicero": {"vida": 46, "dano": 12, "vel": 2.9, "almas": 9, "modelo": "Mage", "escala": 1.05, "look": [Color("2a4a5a"), Color("8fa08a")]},
	"gargola": {"vida": 30, "dano": 10, "vel": 5.2, "almas": 6, "escala": 1.0, "vuela": 2.1},
	# Funfear: toys nobody came back for.
	"osito": {"vida": 40, "dano": 10, "vel": 3.5, "almas": 4, "escala": 1.05},
	"soldado": {"vida": 36, "dano": 9, "vel": 2.6, "almas": 6, "escala": 1.05},
	"peonza": {"vida": 46, "dano": 14, "vel": 4.0, "almas": 6, "escala": 1.0},
	"pato": {"vida": 20, "dano": 25, "vel": 4.4, "almas": 5, "escala": 1.05},
	"caja": {"vida": 75, "dano": 15, "vel": 0.0, "almas": 11, "escala": 1.05},
	# Underbonk: whoever dug too deep.
	"topo": {"vida": 44, "dano": 10, "vel": 3.3, "almas": 5, "escala": 1.05},
	"murci": {"vida": 26, "dano": 9, "vel": 5.6, "almas": 5, "escala": 1.0, "vuela": 2.2},
	"cangrejo": {"vida": 78, "dano": 12, "vel": 2.4, "almas": 10, "escala": 1.2},
	"dinamitero": {"vida": 42, "dano": 14, "vel": 2.9, "almas": 8, "escala": 1.0},
	"nido": {"vida": 300, "dano": 1, "vel": 0.0, "almas": 26, "escala": 1.35},
	# Moonrot: "como" borrows the behaviour of another enemy.
	"zombi": {"vida": 40, "dano": 9, "vel": 2.1, "almas": 3, "modelo": "Rogue", "escala": 1.0, "look": [Color("4d5a44"), Color("8fbf6a"), Color("d8ff5a")], "como": "esbirro"},
	"zombicorre": {"vida": 26, "dano": 9, "vel": 5.0, "almas": 4, "modelo": "Knight", "escala": 0.92, "look": [Color("5a4038"), Color("9acb70"), Color("ffb03a")], "como": "picaro"},
	"zombigordo": {"vida": 150, "dano": 18, "vel": 1.9, "almas": 11, "modelo": "Barbarian", "escala": 1.42, "look": [Color("5a4a6a"), Color("7fae5e"), Color("ff5a4a")], "como": "guerrero"},
	"hechicera": {"vida": 38, "dano": 10, "vel": 2.7, "almas": 8, "modelo": "Mage", "escala": 1.02, "look": [Color("4a1f6a"), Color("a8d87a"), Color("8aff9a")], "como": "hechicero"},
	"sabueso": {"vida": 24, "dano": 11, "vel": 9.0, "almas": 6, "escala": 1.0},
	"calabaza": {"vida": 18, "dano": 22, "vel": 4.3, "almas": 5, "escala": 0.95, "como": "pato"},
	# Sandsnooze: a palace where everyone was asleep.
	"momia": {"vida": 46, "dano": 10, "vel": 2.9, "almas": 5, "escala": 1.08, "como": "osito"},
	"escarabajo": {"vida": 50, "dano": 14, "vel": 3.8, "almas": 7, "escala": 1.0, "como": "peonza"},
	"anubis": {"vida": 74, "dano": 13, "vel": 3.2, "almas": 9, "modelo": "Knight", "escala": 1.12, "look": [Color("2b2440"), Color("c89a4a"), Color("7dffe0")], "mascara": "ms_chacal", "como": "guardia"},
	"cobra": {"vida": 70, "dano": 13, "vel": 0.0, "almas": 11, "escala": 1.1, "como": "caja"},
	"halcon": {"vida": 28, "dano": 10, "vel": 5.8, "almas": 6, "escala": 1.0, "vuela": 2.2, "como": "murci"},
	# Glubhaven: the city that never drained.
	"pirana": {"vida": 30, "dano": 11, "vel": 5.8, "almas": 6, "escala": 1.0, "vuela": 1.9, "como": "murci"},
	"globo": {"vida": 30, "dano": 18, "vel": 4.0, "almas": 6, "escala": 1.05, "como": "pato"},
	"buzo": {"vida": 62, "dano": 13, "vel": 2.6, "almas": 8, "escala": 1.12, "como": "soldado"},
	"medusa": {"vida": 56, "dano": 15, "vel": 3.4, "almas": 9, "escala": 1.15, "vuela": 1.5},
	"ostra": {"vida": 90, "dano": 14, "vel": 0.0, "almas": 12, "escala": 1.15, "como": "caja"},
	"triton": {"vida": 140, "dano": 21, "vel": 2.8, "almas": 14, "modelo": "Barbarian", "escala": 1.3, "look": [Color("1f5a68"), Color("5ab8a8"), Color("ff5a3a")], "mascara": "ms_pez", "como": "verdugo"},
	"bomba": {"vida": 20, "dano": 26, "vel": 4.2, "almas": 5, "modelo": "Skeleton_Minion", "escala": 0.92, "tinte": Color(1.0, 0.42, 0.3)},
	"bruja": {"vida": 75, "dano": 12, "vel": 2.6, "almas": 14, "modelo": "Skeleton_Mage", "escala": 1.3, "tinte": Color(0.72, 0.5, 1.0)},
}
const MUNDOS := [
	{"nombre": "Skyshards", "sub": "Islas con un clima en cada vuelta", "jefe": "Magmaw", "vida": 1.0, "dano": 1.0, "almas": 1.0, "jefe_vida": 3000.0, "islas": [
		{"nombre": "Meadowdrift", "rondas": [{"esbirro": 6}, {"esbirro": 9, "picaro": 2}, {"esbirro": 9, "picaro": 4, "guerrero": 1}], "vida": 1.0, "dano": 1.0},
		{"nombre": "Rustleaf Ruins", "rondas": [{"esbirro": 9, "picaro": 4, "mago": 2}, {"esbirro": 7, "picaro": 6, "mago": 3, "guerrero": 2}, {"mini": "rattle"}], "vida": 1.6, "dano": 1.3},
		{"nombre": "Cinderheart", "rondas": [{"picaro": 8, "mago": 4, "guerrero": 4}, {"esbirro": 12, "picaro": 6, "mago": 4, "guerrero": 5}, {"jefe": 1}], "vida": 2.4, "dano": 1.55}]},
	{"nombre": "Gloomhold", "sub": "Un castillo maldito y su dragón", "jefe": "Scorchwing", "vida": 2.0, "dano": 1.5, "almas": 1.6, "jefe_vida": 7000.0, "islas": [
		{"nombre": "Hollow Courtyard", "rondas": [{"guardia": 6}, {"guardia": 6, "ballestero": 3}, {"mini": "clank"}], "vida": 1.0, "dano": 1.0},
		{"nombre": "The Long Hall", "rondas": [{"guardia": 7, "gargola": 4, "hechicero": 2}, {"ballestero": 6, "guardia": 5, "verdugo": 2}, {"guardia": 8, "hechicero": 3, "gargola": 5, "verdugo": 2}], "vida": 1.25, "dano": 1.12},
		{"nombre": "Dragon's Roost", "rondas": [{"gargola": 9, "ballestero": 5, "verdugo": 2}, {"guardia": 9, "hechicero": 4, "verdugo": 4, "gargola": 4}, {"jefe": 1}], "vida": 1.55, "dano": 1.25}]},
	{"nombre": "Funfear", "sub": "La feria cerró. Los juguetes no.", "jefe": "Mister Boing", "vida": 4.0, "dano": 2.1, "almas": 2.6, "jefe_vida": 12500.0, "islas": [
		{"nombre": "Broken Carousel", "rondas": [{"osito": 8}, {"osito": 8, "soldado": 4}, {"osito": 8, "peonza": 4, "pato": 3}], "vida": 1.0, "dano": 1.0},
		{"nombre": "Giggle Alley", "rondas": [{"soldado": 7, "peonza": 4, "caja": 2}, {"osito": 9, "pato": 6, "caja": 2}, {"osito": 8, "soldado": 6, "peonza": 5, "caja": 3}], "vida": 1.25, "dano": 1.12},
		{"nombre": "The Last Big Top", "rondas": [{"mini": "oso"}, {"osito": 12, "caja": 4, "soldado": 5, "pato": 5}, {"jefe": 1}], "vida": 1.55, "dano": 1.25}]},
	{"nombre": "Underbonk", "sub": "Seis salas bajo tierra y algo con hambre", "jefe": "Gulpworm", "vida": 6.0, "dano": 2.6, "almas": 3.6, "jefe_vida": 21000.0, "pasos": ["puerta", "puerta", "puerta", "parkour", "puerta"], "islas": [
		{"nombre": "The Gaping Gate", "rondas": [{"topo": 8}, {"topo": 7, "murci": 5}], "vida": 1.0, "dano": 1.0},
		{"nombre": "Glimmer Gallery", "rondas": [{"cangrejo": 4, "topo": 5, "murci": 4}, {"nido": 3}], "vida": 1.1, "dano": 1.05},
		{"nombre": "Dig Site 99", "rondas": [{"mini": "topo"}], "vida": 1.2, "dano": 1.1},
		{"nombre": "Runaway Junction", "rondas": [{"aguanta": 45, "de": ["topo", "topo", "murci", "dinamitero", "cangrejo"]}], "vida": 1.25, "dano": 1.12},
		{"nombre": "Twin Hollow", "rondas": [{"dinamitero": 5, "cangrejo": 4, "murci": 6}, {"mini": "arana"}], "vida": 1.35, "dano": 1.18},
		{"nombre": "The Big Burrow", "rondas": [{"jefe": 1}], "vida": 1.45, "dano": 1.22}]},
	{"nombre": "Sandsnooze", "sub": "Una pirámide que nadie debía despertar", "jefe": "Napkhamun", "vida": 8.4, "dano": 3.1, "almas": 4.8, "jefe_vida": 30000.0, "pasos": ["enigma", "puerta", "parkour"], "islas": [
		{"nombre": "Siesta Oasis", "rondas": [{"momia": 8}, {"momia": 7, "escarabajo": 4}], "vida": 1.0, "dano": 1.0},
		{"nombre": "Hall of Snores", "rondas": [{"anubis": 5, "momia": 5, "halcon": 3}, {"aguanta": 45, "bola": 1, "de": ["momia", "momia", "escarabajo", "halcon", "anubis"]}], "vida": 1.12, "dano": 1.06},
		{"nombre": "Chamber of Nine Lives", "rondas": [{"cobra": 3, "anubis": 4, "halcon": 6}, {"mini": "gata"}], "vida": 1.25, "dano": 1.12},
		{"nombre": "The Royal Bedroom", "rondas": [{"jefe": 1}], "vida": 1.4, "dano": 1.2}]},
	{"nombre": "Glubhaven", "sub": "Una ciudad hundida que alguien ha dejado sin tapón", "jefe": "Krakabloop", "vida": 11.8, "dano": 3.4, "almas": 6.3, "jefe_vida": 46000.0, "pasos": ["puerta", "enigma", "parkour"], "islas": [
		{"nombre": "Pearl Plaza", "rondas": [{"pirana": 9}, {"buzo": 6, "pirana": 5}, {"globo": 6, "buzo": 5, "ostra": 2}], "vida": 1.0, "dano": 1.0},
		{"nombre": "Whalebone Cathedral", "rondas": [{"medusa": 5, "pirana": 6, "triton": 2}, {"aguanta": 45, "marea": 1, "de": ["pirana", "buzo", "globo", "medusa", "pirana"]}], "vida": 1.12, "dano": 1.06},
		{"nombre": "Shipwreck Cove", "rondas": [{"triton": 4, "ostra": 3, "medusa": 5}, {"mini": "pinza"}], "vida": 1.25, "dano": 1.12},
		{"nombre": "The Plughole", "rondas": [{"jefe": 1}], "vida": 1.4, "dano": 1.2}]},
	{"nombre": "Moonrot", "sub": "Aguanta todo lo que puedas", "jefe": "", "vida": 1.0, "dano": 1.0, "almas": 1.0, "jefe_vida": 1.0, "pasos": [], "islas": [{"nombre": "Moonrot", "rondas": [{}], "vida": 1.0, "dano": 1.0}]},
]
## Skyshards changes season with every lap: names, boss and who joins the rounds.
const TEMAS := [{}, {"islas": ["Frostdrift", "Longship Graveyard", "Aurora Peak"], "jefe": "Glacius", "extra": "bomba"}, {"islas": ["Glowmire", "Capwood", "Rootheart"], "jefe": "Shroomking", "extra": "bruja"}]
## One mini boss per map, two in the mine.
const MINIS := {
	"rattle": {"nombre": "King Rattlebone", "vida": 1500, "dano": 15.0, "almas": 60, "escala": 1.95, "radio": 1.1, "alto": 4.4, "color": Color("ffd27a")},
	"clank": {"nombre": "Sir Clankalot", "vida": 3000, "dano": 25.0, "almas": 70, "escala": 1.85, "radio": 1.1, "alto": 4.3, "color": Color("c9a4ff")},
	"oso": {"nombre": "Big Cuddles", "vida": 5600, "dano": 36.0, "almas": 80, "escala": 2.7, "radio": 1.7, "alto": 5.4, "color": Color("ff9ac0")},
	"topo": {"nombre": "Foreman Drillbert", "vida": 8500, "dano": 48.0, "almas": 90, "escala": 1.7, "radio": 1.7, "alto": 4.6, "color": Color("ffb84a")},
	"arana": {"nombre": "Itsy & Bitsy", "vida": 5200, "dano": 46.0, "almas": 60, "escala": 1.7, "radio": 1.5, "alto": 2.9, "color": Color("7de8ff")},
	"gata": {"nombre": "Cleocatra", "vida": 23000, "dano": 56.0, "almas": 100, "escala": 2.05, "radio": 1.5, "alto": 3.6, "color": Color("7dffc0")},
	"pinza": {"nombre": "Old Pinchbeard", "vida": 28000, "dano": 66.0, "almas": 110, "escala": 1.7, "radio": 2.1, "alto": 4.8, "color": Color("ff9a5a")},
}
## Timed pickups dropped by enemies.
const BONOS := {
	"calavera": {"nombre": "Muerte súbita", "texto": "Todo cae de un golpe", "dura": 10.0, "color": Color("ff4d5e")},
	"doble": {"nombre": "Almas dobles", "texto": "Cada alma vale por dos", "dura": 15.0, "color": Color("4cc8ff")},
	"escudo": {"nombre": "Escudo", "texto": "Nada te hace daño", "dura": 8.0, "color": Color("8fd0ff")},
	"furia": {"nombre": "Furia", "texto": "Corres y pegas más rápido", "dura": 12.0, "color": Color("ffd23a")},
	"minigun": {"nombre": "Minigun", "texto": "Mantén el clic: balas sin fin", "dura": 10.0, "color": Color("ff9a2e")},
	"iman": {"nombre": "Imán", "texto": "Todas las almas del mapa vienen a ti", "dura": 12.0, "color": Color("ff6a7a")},
}
const COLORES := [Color("c83a3f"), Color("e8803a"), Color("f0c040"), Color("4fae5a"), Color("2f9fa8"), Color("3f74d0"), Color("7a4fc8"), Color("e06aa8"), Color("f0ece4"), Color("8a8f9c"), Color("2c2a38")]
const PIELES := [Color("ffd9bf"), Color("f2b48c"), Color("cf8f64"), Color("9a5f40"), Color("613a28"), Color("8fd08a"), Color("9ab8f0")]
const PELOS := [Color("2c2230"), Color("6b3f28"), Color("b8743a"), Color("f0cf7a"), Color("d8543a"), Color("e8e4ea"), Color("5a8fe0"), Color("e070b8")]
const HEROES := {"Knight": "Caballero", "Barbarian": "Bárbaro", "Mage": "Mago", "Rogue": "Pícaro"}
## Shop: name and price in coins. 0 = free from the start, -1 = only found in a secret room.
const CABEZAS := {"propio": ["El suyo", 0], "nada": ["Sin nada", 0], "navidad": ["Navidad", 150], "cuernos": ["Cuernos", 250], "seta": ["Seta", 250], "chistera": ["Chistera", 250], "pirata": ["Pirata", 500], "bufon": ["Bufón", 500], "corona": ["Corona", 500], "halo": ["Aureola", 750], "dragon": ["Dragón", 1000], "rey": ["Rey", 2500], "diamante": ["Diamante", 5000],
	"nube": ["Nubarrón", -1], "cubo": ["Cubo", -1], "pato": ["Pato", -1], "minero": ["Minero", -1], "faraon": ["Faraón", -1], "buzo": ["Escafandra", -1]}
const ESPALDAS := {"capa": ["Capa", 0], "nada": ["Sin nada", 0], "mochila": ["Mochila", 250], "globos": ["Globos", 250], "alas": ["Alas", 500], "cohete": ["Cohete", 750], "hielo": ["De hielo", 750], "fuego": ["De fuego", 1000], "dragon": ["De dragón", 1500], "oro": ["De oro", 2500], "diamante": ["De diamante", 5000]}
const TRAJES := {"normal": ["Tela", 0], "sombra": ["Sombra", 500], "neon": ["Neón", 1000], "oro": ["Oro macizo", 3000], "diamante": ["Diamante", 6000]}
var guardar_activo := true
var hueco := 1                # which save is being played
var base := "user://"
var d := {}
var _cache := {}
var args_hechos := false
var directo := false
var super_v := 1.0            # how tough and how mean the current wave is
var super_d := 1.0
var super_a := 1.0            # souls and prices follow the progress of the adventure
var super_p := 1.0            # and the reward follows the difficulty
var pide_super := false       # after a run: open the difficulty page on the title
var repaso_atras := -1
var repaso := false           # tutorial opened from the menu          # Skip the title after a reload.

func _ready() -> void:
	nueva()
	for a in OS.get_cmdline_user_args(): if a.begins_with("--carga="): _cargar(JSON.parse_string(FileAccess.get_file_as_string(a.trim_prefix("--carga=")))); print("[bot] carga ", JSON.stringify(d))
	for a in OS.get_cmdline_user_args(): if a.begins_with("--saves="): base = "user://%s/" % a.trim_prefix("--saves="); DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base))
	if "--nosave" in OS.get_cmdline_user_args() or "--bot" in OS.get_cmdline_user_args(): guardar_activo = false
	else:
		var c = _lee(base + "actual.json"); hueco = clampi(int(c.get("hueco", 1)), 1, HUECOS); if not hay(hueco): for i in HUECOS: if hay(i + 1): hueco = i + 1; break
		var j := _lee(archivo(hueco)); if not j.is_empty(): _cargar(j)

# --- Several saves ----------------------------------------------------------------------------------
func archivo(n: int) -> String: return base + "cielo_roto%s.json" % ("" if n == 1 else "_%d" % n)
func hay(n: int) -> bool: return FileAccess.file_exists(archivo(n))
func _lee(p: String) -> Dictionary:
	if not FileAccess.file_exists(p): return {}
	var j = JSON.parse_string(FileAccess.get_file_as_string(p)); return j if j is Dictionary else {}
func _escribe(p: String, j: Dictionary) -> void:
	## Write aside, then swap: a crash halfway never leaves a broken save.
	var f := FileAccess.open(p + ".tmp", FileAccess.WRITE); if f == null: return
	f.store_string(JSON.stringify(j)); f.close(); DirAccess.rename_absolute(ProjectSettings.globalize_path(p + ".tmp"), ProjectSettings.globalize_path(p))

func ficha(n: int) -> Dictionary:
	## What the save list shows, without loading it. {} = empty.
	var j: Dictionary = d.duplicate(true) if n == hueco and hay(n) else _lee(archivo(n)); if j.is_empty(): return {}
	if String(j.get("nombre", "")) == "": j.nombre = "Partida %d" % n
	return j

func elegir(n: int) -> void:
	guardar(); hueco = n; var s := float(d.sens); var v := float(d.volumen); nueva(); d.sens = s; d.volumen = v; var j := _lee(archivo(n)); if not j.is_empty(): _cargar(j)
	if guardar_activo: _escribe(base + "actual.json", {"hueco": hueco})

func crear_partida(n: int, nombre: String, arma: String, heroe: String) -> void:
	## A fresh start built around one weapon. Whoever has played before skips the tutorial.
	var visto: bool = false; for i in HUECOS: visto = visto or bool(ficha(i + 1).get("tutorial", false))
	elegir(n); d.nombre = nombre.strip_edges().left(18) if nombre.strip_edges() != "" else "Partida %d" % n; d.look.heroe = heroe; d.tutorial = visto
	for a in ORDEN: d[a] = int(a == arma)
	d.arma = arma; guardar()

func renombrar(n: int, nombre: String) -> void:
	var t := nombre.strip_edges().left(18); if t == "": return
	if n == hueco: d.nombre = t; guardar(); return
	var j := _lee(archivo(n)); if j.is_empty(): return
	j.nombre = t; if guardar_activo: _escribe(archivo(n), j)

func borrar(n: int) -> void:
	if guardar_activo: DirAccess.remove_absolute(ProjectSettings.globalize_path(archivo(n)))
	if n != hueco: return
	var s := float(d.sens); var v := float(d.volumen); nueva(); d.sens = s; d.volumen = v; for i in HUECOS: if hay(i + 1): elegir_sin_guardar(i + 1); return
	hueco = 1; if guardar_activo: _escribe(base + "actual.json", {"hueco": 1})
func elegir_sin_guardar(n: int) -> void: hueco = n; _cargar(_lee(archivo(n))); if guardar_activo: _escribe(base + "actual.json", {"hueco": n})

func _cargar(j: Dictionary) -> void:
	## Saves from the first demo had one map and a single lap counter.
	var viejo: bool = not j.has("vueltas"); var look: Dictionary = d.look.duplicate(); d.merge(j, true)
	if viejo:
		var f := FileAccess.open("user://cielo_roto_v1.json", FileAccess.WRITE); f.store_string(JSON.stringify(j)); f.close()
		var v := int(j.get("vuelta", 0)); d.vueltas = [v, 0, 0, 0, 0]; d.jefes = v; d.mundo_max = 1 if v > 0 else 0; look.heroe = j.get("heroe", "Knight"); d.look = look
	else: look.merge(d.look, true); d.look = look
	# Before the difficulties there was one record. Those runs were what is now "Difícil".
	if d.super.has("ola"): d.super = {"dificil": d.super}
	if not Superviviente.NIVELES.has(d.super_nivel): d.super_nivel = "dificil"
	# Levels came later: past fights count.
	if not j.has("xp"): d.xp = int(d.bajas) * 6 + int(d.jefes) * 250
	# Maps added since the save was written. Survival is always the last one: it moves along with every new map.
	var eran: int = d.vueltas.size()
	if eran >= 5 and eran < MUNDOS.size():
		var estaba: bool = int(d.mundo) == eran - 1; d.vueltas[eran - 1] = 0; d.avance[eran - 1] = [0, 0]; if estaba: salir_super()
	while d.vueltas.size() < MUNDOS.size(): d.vueltas.append(0)
	while d.avance.size() < MUNDOS.size(): d.avance.append([0, 0])
	if superando(): salir_super()
	for i in range(1, HISTORIA): if int(d.vueltas[i - 1]) > 0: d.mundo_max = maxi(int(d.mundo_max), i)
	if not j.has("tutorial"): d.tutorial = int(d.bajas) > 0
	if not j.has("comprado"):
		# Before the shop, clothes unlocked by playing: keep what is being worn and pay for past effort in coins.
		d.comprado = ["cabeza:" + String(d.look.cabeza), "espalda:" + String(d.look.espalda)]; d.monedas = mini(1500, int(d.bajas) + 100 * int(d.jefes))

func nueva() -> void:
	d = {"almas": 0, "espada": 1, "martillo": 0, "ballesta": 0, "lanzallamas": 0, "vida": 0, "energia": 0, "arma": "espada", "isla": 0, "ronda": 0, "mundo": 0, "mundo_max": 0, "vueltas": MUNDOS.map(func(_m): return 0), "avance": MUNDOS.map(func(_m): return [0, 0]), "previo": 0, "super": {}, "super_nivel": "dificil", "jefes": 0, "bajas": 0, "monedas": 0, "comprado": [], "tesoros": [], "salas": [], "tutorial": false, "nombre": "", "tiempo": 0.0, "xp": 0, "hab": {}, "activa": "",
		"look": {"heroe": "Knight", "ropa": -1, "capa": -1, "piel": -1, "pelo": -1, "cabeza": "propio", "espalda": "capa", "traje": "normal"}, "sens": 1.0, "volumen": 0.8}

func guardar() -> void:
	if guardar_activo and not repaso and repaso_atras < 0:
		_escribe(archivo(hueco), d)

func nivel(a: String) -> int: return int(d[a])
func tier(a: String) -> int: return clampi(nivel(a), 1, 5)
func dano_en(a: String, n: int) -> float: return float(ARMAS[a].dano[clampi(n, 1, 5) - 1]) * pow(1.12, maxi(0, n - 5))
func dano(a: String) -> float: return dano_en(a, nivel(a))
func fuerza() -> float:
	## Strength of the best weapon owned, measured in sword damage: what the minigun scales with.
	var f := 0.0; for a in ORDEN: if nivel(a) > 0: f = maxf(f, dano(a) / float(ARMAS[a].dano[0]) * 12.0)
	return f
func vida_max() -> float: return (100.0 + 25.0 * int(d.vida) + Habilidades.valor("t1")) * (1.15 if Habilidades.rango("t8") > 0 else 1.0)
func energia_max() -> float: return 100.0 + 35.0 * int(d.energia)
func color(a: String) -> Color: return COLOR[tier(a) - 1]
func mundo() -> Dictionary: return MUNDOS[int(d.mundo)]
func tema() -> int: return vuelta() % 3 if int(d.mundo) == 0 else int(d.mundo) + 2   # 0-2 islands, 3 castle, 4 fair, 5 mine, 6 pyramid, 7 sunken city; the last one is always survival
func paso(z: int) -> String: return mundo().get("pasos", ["llave", "parkour"])[z]   # what joins zone z to the next: key hunt, parkour or a plain gate
func zonas() -> int: return mundo().islas.size()
func superando() -> bool: return int(d.mundo) == HISTORIA
func entrar_super() -> void: d.previo = int(d.mundo); ir_a(HISTORIA); d.isla = 0; d.ronda = 0
func salir_super() -> void: var w := clampi(int(d.get("previo", 0)), 0, HISTORIA - 1); d.mundo = w; d.isla = int(d.avance[w][0]); d.ronda = int(d.avance[w][1])
func jefe() -> String: return TEMAS[tema()].get("jefe", mundo().jefe) if tema() < 3 else mundo().jefe
func islas() -> Array:
	var t := tema(); if t == 0 or t > 2: return mundo().islas
	if _cache.has(t): return _cache[t]
	var r: Array = mundo().islas.duplicate(true)
	for i in 3:
		r[i].nombre = TEMAS[t].islas[i]
		for q in r[i].rondas: if not q.has("jefe") and not q.has("mini"): q[TEMAS[t].extra] = (3 + i) if t == 1 else 1 + i
	_cache[t] = r; return r
func vuelta() -> int: return int(d.vueltas[int(d.mundo)])
func mult_vida(isla: int) -> float: return super_v if superando() else float(mundo().vida) * float(islas()[isla].vida) * pow(2.0, vuelta())
func mult_dano(isla: int) -> float: return super_d if superando() else float(mundo().dano) * float(islas()[isla].dano) * pow(1.35, vuelta())
func record_super(k: String) -> Dictionary: return d.super.get(k, {})
func mult_almas() -> float: return super_a * super_p if superando() else float(mundo().almas) * (1.0 + 0.35 * vuelta())

func precio(clave: String, k: String) -> int: return int({"cabeza": CABEZAS, "espalda": ESPALDAS, "traje": TRAJES}[clave][k][1])
func tiene(clave: String, k: String) -> bool: return precio(clave, k) == 0 or (clave + ":" + k) in d.comprado
func comprar_ropa(clave: String, k: String) -> bool:
	if tiene(clave, k) or precio(clave, k) < 0 or int(d.monedas) < precio(clave, k): return false
	d.monedas = int(d.monedas) - precio(clave, k); d.comprado.append(clave + ":" + k); d.look[clave] = k; guardar(); return true

func coste(k: String) -> int:
	## After the listed steps the price keeps climbing, so there is always something to buy. -1 = no more.
	if k == "vida": var n := int(d.vida); return VIDA_COSTE[n] if n < VIDA_COSTE.size() else (int(round(300.0 * pow(1.3, n - 4) / 10.0)) * 10 if n < 16 else -1)
	if k == "energia": return ENERGIA_COSTE[int(d.energia)] if int(d.energia) < ENERGIA_COSTE.size() else -1
	var q := nivel(k); return ARMAS[k].coste[q] if q < 5 else (int(round(480.0 * pow(1.24, q - 5) / 10.0)) * 10 if q < 30 else -1)

func comprar(k: String) -> bool:
	var c := coste(k)
	if c < 0 or int(d.almas) < c: return false
	d.almas = int(d.almas) - c; d[k] = int(d[k]) + 1
	if k in ORDEN: d.arma = k
	guardar(); return true

func ir_a(m: int) -> void:
	## Every map remembers its own island and round.
	d.avance[int(d.mundo)] = [int(d.isla), int(d.ronda)]; d.mundo = m; d.isla = int(d.avance[m][0]); d.ronda = int(d.avance[m][1]); guardar()

func tesoros(m: int) -> int:
	var n := 0
	for k in 3: if "%d_%d" % [m + 1, k + 1] in d.tesoros: n += 1
	return n
