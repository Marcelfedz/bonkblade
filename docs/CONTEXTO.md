# Bonkblade: contexto para retomar el proyecto

Léelo antes de tocar nada. Resume cómo es el juego hoy, dónde se cambia cada cosa y qué errores ya se han cometido. Los comandos completos están en [DESARROLLO.md](DESARROLLO.md) y las ideas pendientes en [ROADMAP.md](ROADMAP.md).

Última puesta al día: 2026-12-29 (versión 0.11.0).

## Qué es

Acción en tercera persona en Godot 4.8 (Forward+), todo en GDScript y casi todo el arte generado con Python y Blender. Un caballero pelea por rondas, mejora armas y habilidades, y recorre mapas con parkour y tesoros. Interfaz en español; nombres propios en inglés inventado.

| Moneda | Se gana | Se gasta en |
|---|---|---|
| Almas | matando | armas, vida y energía |
| Monedas | rondas, cofres, jarrones, jefes | ropa, nunca poder |
| Experiencia | matando | un punto de habilidad por nivel |

### Mapas

| N.º (`d.mundo`) | Nombre | Tema (`Partida.tema()`) | Zonas y qué las une | Mini jefe | Jefe |
|---|---|---|---|---|---|
| 0 | Skyshards, islas | 0, 1, 2 según la vuelta (pradera, hielo, ciénaga) | 3: llave, parkour | King Rattlebone (zona 2) | Magmaw, `golem.gd` |
| 1 | Gloomhold, castillo | 3 | 3: llave, parkour | Sir Clankalot (zona 1) | Scorchwing, `dragon.gd` |
| 2 | Funfear, feria | 4 | 3: llave, parkour | Big Cuddles (zona 3) | Mister Boing, `payaso.gd` |
| 3 | Underbonk, mina | 5 | 6: puerta ×3, parkour, puerta | Drillbert (sala 3), Itsy & Bitsy (sala 5) | Gulpworm, `gusano.gd` |
| 4 | Sandsnooze, pirámide | 6 | 4: enigma, puerta, parkour | Cleocatra (zona 3) | Napkhamun, `faraon.gd` |
| 5 | Glubhaven, ciudad hundida | 7 | 4: puerta, enigma, parkour | Old Pinchbeard (zona 3) | Krakabloop, `kraken.gd` |
| 6 | Moonrot, supervivencia | 8 | 1, sin rondas | cada 5 oleadas | los seis, cada 10 |

La supervivencia es siempre el último mapa: al añadir uno de historia, se corre un puesto, y `_cargar()` arregla las partidas viejas por el tamaño de `vueltas`. `Partida.HISTORIA` (6) separa la aventura de la supervivencia. Usa esa constante y no `MUNDOS.size()` al recorrer mapas de la historia.

**Dificultad de supervivencia** (`NIVELES` en `superviviente.gd`): Fácil, Difícil (el equilibrio original) y Extremo cambian vida, daño, crecimiento por oleada, ritmo, cuántos atacan a la vez, campeones y premio (`super_p`). Los precios no dependen de ella, solo del progreso (`super_a`). El récord va por nivel: `d.super.<nivel>`, y el último elegido, en `d.super_nivel`. Nunca más de 20 enemigos a la vez: con 24, la gráfica integrada no llega. En pruebas, `--nivel=facil|dificil|extremo`.

**Calendario de supervivencia** (`superviviente.gd`): oleadas acabadas en 3 y 8, un solo enemigo; en 5, mini jefe; en 0, jefe grande; el resto, campeones. La dificultad parte de la fuerza del héroe al entrar (`base_v`, `base_d`) y crece un 11 % de vida y un 6 % de daño por oleada.

## Dónde se cambia cada cosa

| Quiero cambiar… | Archivo |
|---|---|
| Números: daño, costes, enemigos, rondas, precios, bonificaciones, partidas guardadas | `partida.gd` |
| Habilidades: textos, valores, requisitos | `habilidades.gd` (datos), `arbol.gd` (pantalla), efectos en `jugador.gd` |
| Héroe: movimiento, combos, especial, recibir daño | `jugador.gd` |
| Enemigos normales y campeones (`RASGOS`) | `enemigo.gd` |
| Mini jefes | `mini.gd` |
| Jefes | base en `jefe.gd`, uno por archivo |
| Rondas, escenas, cámara, forja, entrada de teclado, bots y pruebas | `main.gd` |
| Mapas: carga, cielo, luces, puertas, caverna de lava | `mundo.gd` |
| Llave, parkour, cofres, reliquias, columnas | `rutas.gd` |
| Armas de fuego (se mantiene el clic): puntería, torso aparte de las piernas, minigun, lanzallamas (`_soplar`, `_tornado`, calor) | `_fuego()` y `picar()` en `jugador.gd`, modelos en `art/fuego.py` |
| Oleadas | `superviviente.gd` |
| Puertas de supervivencia: zonas, precios, lo que vende cada una | `puertas.gd` (muros en `art/noche.py`, `murallas()`) |
| Cómo aparecen los enemigos en supervivencia (agujero o bola negra) | `brote.gd`, `Enemigo.brotar()`, shaders `brote_*` |
| Salas secretas: qué juego hay en cada mapa, el premio y dónde está la grieta | `SALAS` en `salas.gd` |
| Puzles que abren una puerta (`"enigma"` en `pasos`): obeliscos y trilero | `enigma.gd` |
| Interfaz de juego, forja, pausa, final | `hud.gd` |
| Menú, vestuario, partidas, mapas, reliquias | `menu.gd` |
| Tutorial | `tutorial.gd` |
| Efectos y sonido | `fx.gd`, `sfx.gd` |
| Personajes KayKit, materiales por nombre, ropa | `modelos.gd` |

`Partida`, `Fx` y `Sfx` son autoload. `main.gd` crea todo lo demás; cada objeto guarda `juego`, que es esa escena.

### Cómo se añade…

- **Un enemigo:** entrada en `ENEMIGO`. Con `"como": "esbirro"` hereda el comportamiento de otro. `clase` es quién es; `tipo`, cómo se comporta. Si no usa un personaje KayKit, sus piezas van en `PARTES`.
- **Una bonificación:** entrada en `BONOS`, un modelo `bono_<clave>` y su efecto donde se mire `bonos.has("<clave>")`. El icono y la caída al suelo salen solos.
- **Un arma:** `ORDEN` y `ARMAS` en `partida.gd`, su clave en `nueva()`, cinco modelos `<clave>1..5`, texto del especial y su rama en `_especial()`, y los poderes por nivel en `hud._refresca()`. Tienda, ranuras, teclas y fichas de partida recorren `ORDEN`.
- **Una habilidad:** entrada en `N`, sitio en `SITIO`, efecto con `Habilidades.pct()` o `valor()`, y una comprobación en `_prueba_hab`.
- **Una ronda especial:** claves `jefe`, `mini`, `nido` o `{"aguanta": s, "de": [...]}` en `rondas`. Una ronda de aguantar lleva vagonetas; con `"bola": 1`, la bola gigante, y con `"marea": 1`, olas que se saltan.
- **Una sala secreta:** entrada en `SALAS`, un suelo `salaN` y un gorro `cab_<premio>` en `art/secretas.py`, el gorro en `CABEZAS` con precio −1, y su minijuego en una función `_<juego>(k)` que acaba en `_gana()` o `_falla()`. La sala flota 320 m por encima de la zona.
- **Un enemigo con máscara:** personaje KayKit con `look` y `"mascara": "ms_…"`.
- **Un mapa:** `MUNDOS`, un tono por zona en `TONOS`, modelos y JSON, y un valor más en cada lista indexada por `mapa` o por tema (busca `][mapa]`, `][m]` y `tema()`).

## Datos y modelos

- **Contrato de una zona:** cada `modelo.glb` lleva un JSON con centro, radio, borde (72 radios), forja, campana, colisiones, luces y hierba. Lo escribe `finish()` en `art/lugares.py`. En Moonrot, `puertas.limita()` recorta además las zonas cerradas; `RH` y los ángulos están repetidos en `art/noche.py`. Las paredes no son geometría: el héroe se queda dentro porque `mundo.contener()` lo devuelve al borde.
- **Materiales por nombre:** el material del modelo (`prop`, `ground`, `glow`, `lava`, `water`, `lago`, `lavalago`, `roca`, `metal`, `crystal`…) decide el shader en `Modelos.mat()`. `prop` y `roca` se deshacen en puntos cuando tapan al héroe.
- **Ejes:** en Blender el frente es −Y y arriba +Z; en Godot, `z = -y`.
- **Rutas:** listas de `[pieza, distancia, giro, sube, opciones]`. El camino al jefe se curva solo hasta encajar. Las columnas y el decorado son sólidos solo en ruta (capa 9, `CAPA`).
- **Partidas:** hasta seis, `user://cielo_roto.json`, `_2`… El nombre viejo se conserva a propósito. Todo campo nuevo necesita valor por defecto en `nueva()`, y conversión en `_cargar()` si depende de lo ya jugado.
- **Tajos:** `Modelos.ARCOS` define la media luna de cada golpe, girada hacia la cámara; `--muestra_tajo` los enseña.
- **Regenerar arte:** ejecuta el script de `art/` y después `godot --headless --import --path .`.

## Reglas de diseño ya decididas

- Cada mapa cambia de lugar, enemigos y jefe, no solo de color, y no repite el mismo patrón de rondas.
- No es solo matar: entre peleas hay parkour, llaves y tesoros, lejos de la arena.
- Cada mapa esconde una sala secreta con un minijuego, y su premio nunca se vende.
- Caerse quita un poco de vida y nunca mata. Ningún sitio puede dejar al jugador sin salida.
- Lo que mejora al héroe se alcanza desde el herrero, sin volver al menú.
- En supervivencia solo está abierta la plaza; el resto se compra con almas, y cada zona vende algo. Los precios suben por puerta abierta y con `super_a`; un héroe normal gana unas 1.100 almas en seis oleadas.
- En supervivencia no se puede huir para siempre: el héroe corre a 6,8 y casi todos van más lentos, pero el sabueso (`sabueso`) va siempre un 35 % más rápido que él, tenga las mejoras que tenga. Avisa con un ladrido, fija el salto 0,12 s antes y luego queda sin aliento. Solo dos muerden a la vez.
- En supervivencia nadie aparece de golpe: primero 0,7 s de aviso, y hasta que sale no pega ni recibe (`oculto`). Los normales se abren a más de 11 m; los jefes, delante de la cámara.
- Todo golpe fuerte avisa con un círculo rojo que se llena justo cuando cae.
- Estilo low-poly limpio, pero sin triángulos grandes a la vista ni agua o lava que parezcan una imagen repetida.

## Trampas conocidas

**Rutas**
- En mar abierto (`Jugador.flota()`) la gravedad es casi la mitad: los saltos de esa ruta son más largos a propósito, y `./rutas.sh` los mide con otros límites.
- `pasillo()` solo estrecha junto a la puerta. Cualquier recorte de posición necesita comprobar la distancia en las dos direcciones, o teletransporta al héroe desde lejos.

**GDScript**
- `:=` falla con valores Variant: escribe el tipo.
- En una línea, todo lo que sigue a `if x:` o `for x:` tras un `;` pertenece a ese bloque. Un `else:` en la línea siguiente se engancha al `if` de dentro.
- Una lambda de una línea no puede continuar en la siguiente.
- `AnimatableBody3D` hereda de `StaticBody3D`: filtrar por `is StaticBody3D` también atrapa las plataformas.

**Godot**
- `queue_free()` tarda un fotograma: lo que se recoge con `find_children` puede estar ya condenado. Filtra con `is_queued_for_deletion()`.
- Al recargar un personaje KayKit se pierden los bucles de animación; `Modelos.personaje()` los repone siempre.
- Un golpe que se repite muchas veces por segundo va por `picar()`, no por `herir()`: sin congelar, y con `Fx.suave` para que el enemigo no parpadee en blanco.
- `Fx.flash` usa `material_overlay` y luego lo borra: no pongas ahí un brillo permanente.
- El tiempo parado de la tienda en supervivencia usa `get_tree().paused` con la escena en `ALWAYS`. Un nodo nuevo que deba pararse tiene que ser `PAUSABLE`.
- Sin ventana (`--headless`) un MultiMesh devuelve posiciones a cero.

**Rendimiento** (objetivo, 60 fps en una gráfica integrada)
- Los mapas grandes van partidos en cuadrados y la hierba también, para no dibujar lo que no se ve.
- Los esqueletos tienen muchas mallas: en grupos, solo el cuerpo da sombra.
- Con batería, el portátil baja a unos 33 fps sea cual sea la versión.

## Cómo se trabaja

1. Copia el repo a una carpeta aparte y trabaja ahí; así el juego instalado sigue funcionando.
2. Una rama por cambio (`feat/…`, `fix/…`), PR contra `main` con lo que cambia y cómo se probó, y merge. Nada directo a `main`.
3. Antes del merge: `./chequea.sh`, `--teclas` (40 comprobaciones) y las pruebas de lo tocado. **Lee el resultado**: una salida vacía no es un aprobado, suele ser un bot que no llegó a terminar.
4. Las pruebas van con `--nosave`, o con `--saves=prueba` si necesitan archivos. Nunca sobre las partidas del jugador.
5. **Versiones:** `config/version` en `project.godot` (sale en el menú) y una entrada en `CHANGELOG.md`, en su propio PR. Ya en `main`, etiqueta anotada `vX.Y.Z` sobre el commit de merge. Arreglos y retoques suben Z; contenido nuevo sube Y; la 1.0.0 será la primera que se pueda descargar y jugar.
6. Mira capturas (`--shots`, `./hoja.sh`) de todo lo visual.

| He tocado… | Prueba |
|---|---|
| Interfaz o controles | `--teclas` |
| Habilidades | `--prueba_hab` |
| Partidas | `--saves=prueba --huecos` |
| Supervivencia | `--saves=prueba --prueba_super` (38), `--super --jugar --prueba_brote` (20), `--super --jugar --prueba_caza` (4: quién alcanza al héroe en línea recta), `./sv.sh` |
| Rutas o decorado | `./rutas.sh`, `--choques`, `./bots.sh` |
| Enemigos o jefes | `./mb.sh` en los cuatro mapas |
| Campana o ballesta | `--prueba_campana` |
| Puertas | `--super --jugar --prueba_puertas` (30); `--puertas` las abre todas al empezar |
| Minigun | `--super --jugar --prueba_minigun` (7) |
| Lanzallamas | `--super --jugar --prueba_llamas --lanzallamas=5` (8) |
| Salas secretas | `--mundo=N --isla=Z --jugar --prueba_sala` (10; `--foto` guarda una captura) |
| Tutorial | `--alumno`, y también con `--repaso` |

Los bots en paralelo se estorban: con batería o más de seis a la vez, no terminan a tiempo.

## Sin comprobar o pendiente

- Mando real: el código está, nadie lo ha probado.
- Equilibrio con personas: el arquero con muchas habilidades parece demasiado fuerte; las oleadas altas y Underbonk solo las han medido bots.
- El Gulpworm en supervivencia: ningún bot lo ha vencido en dos minutos.
- Versión web: el cielo animado hunde el motor compatible; hay que pintarlo de otra forma. Faltan las plantillas de exportación, también para un `.exe`.
- Marca y dominio de «Bonkblade».
