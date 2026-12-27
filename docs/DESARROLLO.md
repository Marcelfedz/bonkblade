# Bonkblade: guía de desarrollo

Empieza por [CONTEXTO.md](CONTEXTO.md); aquí están los comandos y el detalle.

Los scripts de prueba esperan Godot en `../tools/godot/` y los de arte un entorno de Python con `bpy` y `numpy` (y `ffmpeg` para la música). Todos los modelos, sonidos y texturas ya generados están en el repo: solo hace falta esto para cambiarlos.

La carpeta y el guardado siguen llamándose Cielo Roto. Acción en tercera persona: seis mapas con rondas, forja de armas, tienda de ropa y un jefe cada uno. Doble clic en `Jugar.cmd`.

## Controles

WASD mover, ratón cámara, clic atacar, Espacio saltar (dos veces: doble salto; atacar en el aire: picado), Shift o dos toques rápidos de W, A, S o D esquivar (`toque_t` en `main.gd`), F o clic derecho cargar el golpe especial (gasta un segmento de poder; el siguiente clic lo suelta), 1/2/3 o Q cambiar de arma, E forja y campana, Esc pausa, F11 pantalla completa. Mando: A saltar, B esquivar, X atacar, Y cargar, cruceta arriba para interactuar.

## Dónde está cada cosa

- `scripts/partida.gd`: todos los números (daño, costes, enemigos, rondas por isla) y el guardado (`user://cielo_roto.json`).
- `scripts/jugador.gd`, `enemigo.gd`, `jefe.gd` (base), `golem.gd`, `dragon.gd`, `payaso.gd`: personajes y jefes. `main.gd`: rondas, cámara, escenas, forja, bot. `mundo.gd`: islas, cielo, puentes. `fx.gd`: sacudidas, destellos, partículas. `hud.gd`: interfaz.
- `scripts/menu.gd`: inicio, personaje y mapas. Las piezas y sus condiciones están en `partida.gd` (`CABEZAS`, `ESPALDAS`), y los modelos en `art/weapons.py` (`extras`).
- Un mapa nuevo: entrada en `MUNDOS` (partida.gd), tonos en `mundo.gd`, islas `mN_isla1..3` y `decorN` en `art/world.py`, cuerpo del jefe en `art/weapons.py` (`golem`).
- Mini jefes: `scripts/mini.gd` (números en `MINIS`, partida.gd; una ronda `{"mini": "rattle"}` lo saca). Tipos de ronda: enemigos por nombre, `jefe`, `mini`, `nido` y `{"aguanta": segundos, "de": [enemigos]}`.
- Mina: `art/mina.py` (`min1..6`, `min_mundo`, `piezas`), `scripts/gusano.gd`. Un mapa puede tener las zonas que quiera: `pasos` en `MUNDOS` dice qué une cada una con la siguiente (`llave`, `parkour`, `puerta`).
- `scripts/modelos.gd` mide cada animación de ataque: de ahí salen la ventana de golpe y la malla del tajo.
- Castillo y feria: `art/lugares.py` (`cas1..3`, `cas_mundo`, `fer1..3`, `fer_mundo`). Juguetes, gárgola, dragón, payaso y ropa de la tienda: `art/criaturas.py`. Música por mapa: `art/audio.py mapa 1|2|3`.
- `scripts/rutas.gd`: llave, parkour, rutas secretas, cofres, reliquias, jarrones y pato. Cada ruta se escribe como una tortuga: `[pieza, distancia, giro, sube, opciones]`, cada paso desde el anterior; las opciones están explicadas arriba del archivo. El camino del jefe y el de la noria se curvan solos hasta encajar entre sus dos extremos. `scripts/tutorial.gd`: las lecciones. Modelos: `art/parkour.py` y `art/parajes.py` (árbol, torre del reloj, ballena, brazos giratorios).
- Pirámide, `art/desierto.py`; ciudad hundida, `art/mar.py`; salas secretas y sus gorros, `art/secretas.py`. `art/genera.sh desierto.py pir1 pir2 …` lanza varias piezas a la vez. `art/pir_ruta.json` y `art/mar_ruta.json` guardan dónde están las plataformas, para no construir encima: rehazlos con `./rutas.sh` si cambia la ruta.
- Precios de la ropa: `CABEZAS`, `ESPALDAS` y `TRAJES` en `partida.gd`.
- Arte y sonido se generan (`PY=../abuela-express/art/.venv/Scripts/python.exe`): `$PY art/weapons.py`, `$PY art/world.py isla1|…|m2_isla1|…|m3_isla3|decor|decor2|decor3`, `$PY art/audio.py sfx|musica`; después, `godot --headless --import`.

## Pruebas

    ./correr.sh 60 --bot=1 --isla=2 --espada=2      # bot sin ventana; torpe = sin esquivar ni mejorar
    godot --path . -- --mute --nosave --teclas      # interfaz con eventos reales de teclado y ratón
    godot --path . -- --nosave --bot=1 --shots=5,9  # capturas y fps en tiempo real
    ./peli.sh nombre 10 --bot=1                     # vídeo fotograma a fotograma

Opciones de arranque: `--mundo --isla --ronda --espada --martillo --ballesta --vida --energia --almas --vuelta --arma --bono=calavera,doble,escudo,furia --menu --pagina=personaje|mapas --bot=viaje`.

    ./correr.sh 60 --bot=1 --mundo=2 --isla=2 --ronda=4 --meta=3   # el bot sube hasta el cofre 3 (ronda=4: tramo entre zonas)
    ./correr.sh 40 --cofres4 --jugar --mundo=4 --isla=2   # los dos cofres de Underbonk que no están en una ruta
    godot --path . -- --mute --saves=prueba --huecos          # partidas, en su propia carpeta (nunca las del jugador)
    ./correr.sh 90 --mundo=5 --isla=1 --jugar --prueba_sala     # encuentra, gana y abandona la sala secreta de un mapa
    ./correr.sh 60 --jugar --prueba_hab                       # una comprobación por habilidad (N=60)
    ./sv.sh nombre espada vida [--oleada=10 --dios]           # un bot en supervivencia; resultado en shots/svnombre.txt
    godot --path . -- --mute --saves=prueba --prueba_super    # una partida de supervivencia entera por la interfaz
    ./correr.sh 60 --choques --jugar --abre --mundo=2         # qué plataformas, saltos o columnas atraviesan el decorado (en el mapa 4, el suelo de la gruta y la cascada salen siempre)
    ./rutas.sh                                      # mide todos los saltos: "!!" demasiado lejos, "ATAJO", "choca"
    ./bots.sh                                       # bots por las 3 llaves, 3 caminos, 9 cofres y 3 patos
    godot --path . -- --nosave --mundo=3 --jugar --planta --abre --shots=3   # mapa entero desde arriba
    ./correr.sh 60 --alumno --tope=70               # completa el tutorial
    ./chequea.sh                                    # errores de sintaxis de todos los scripts
    ./mb.sh nombre mapa zona ronda espada vida      # un bot contra un mini jefe o una ronda; resultado en shots/mbnombre.txt

## Trampa de GDScript

`if a: x; if b: y` seguido de `else:` en la línea siguiente engancha el `else` al `if` de dentro. Y lo que siga a `else: x; y` en la misma línea solo se ejecuta en el `else`.

## Créditos

Personajes y animaciones: KayKit Adventurers y Skeletons, de Kay Lousberg (CC0). Fuentes: Bowlby One y Karla (OFL). Motor: Godot (MIT). Islas, armas, gólem, sonido y música: propios.
