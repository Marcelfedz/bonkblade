# Roadmap de Bonkblade (carpeta `cielo-roto`; nombre provisional)

## Hecho

Desde la 0.7.5, lo hecho se apunta en [CHANGELOG.md](../CHANGELOG.md). La numeración de abajo equivale a 0.x: la 7.4 es la 0.7.4.

- **Demo:** tres islas, rondas, jefe, tres armas, forja, guardado.
- **Segunda versión:** menú con personalización, bonificaciones, mejoras sin tope.
- **Tercera versión (2026-12-24):**
  - Tres mapas distintos de verdad: Skyshards (islas; hielo y ciénaga son sus vueltas 2 y 3), Gloomhold (castillo) y Funfear (feria nocturna), con diez enemigos nuevos, música propia y jefes propios: Scorchwing (dragón) y Mister Boing (payaso de caja sorpresa).
  - Saltar, doble salto y picado; golpe especial cargado (F) con aura.
  - Monedas y tienda de ropa, con prueba en vivo y piezas de oro y diamante.
  - Arreglado: piernas bloqueadas al correr y enganches en bordillos.

- **Cuarta versión (2026-12-24):** tutorial guiado (se repite desde el menú); entre zonas, llave con escalada y parkour hasta el jefe; tres reliquias y un pato secreto por mapa, con página de colección; jarrones que se rompen; muerte propia para cada jefe; escudo hexagonal.

- **Quinta versión (2026-12-25):** mundos más grandes; la llave está lejos (copa del árbol gigante, torre del reloj, noria en marcha) y el camino al jefe es una ruta larga con curva; plataformas que parpadean, giran o viajan, brazos giratorios y botones contrarreloj; reliquias y patos en desvíos difíciles; trampolín que te devuelve volando; carpa más alta y piscinas de bolas visibles.

- **Séptima versión (2026-12-26):** vestuario en la forja; hasta seis partidas con nombre, arma inicial y héroe; mapa de habilidades (`scripts/habilidades.gd` con los datos, `scripts/arbol.gd` con la pantalla): nivel por experiencia, cuatro caminos, 32 habilidades y una tecla R. Modo supervivencia en un mapa propio, **Moonrot** (`scripts/superviviente.gd`, `art/noche.py`): oleadas sin pausa que crecen con tu equipo, zombis, brujas y calabazas, mini jefe cada cinco, cajas con paracaídas, tienda que para el tiempo y récords.
- **7.4 (2026-12-26):** sabuesos en supervivencia, que corren más que el héroe, y su oleada, «La jauría».
- **7.3 (2026-12-26):** en supervivencia, los enemigos salen de agujeros en llamas o de bolas negras, con aviso previo.
- **7.2 (2026-12-26):** el parkour ya no atraviesa columnas ni torres; arcos de verdad en el castillo; el tutorial enseña la tienda entera; `docs/CONTEXTO.md`.
- **7.1 (2026-12-26):** imán (bonificación); en supervivencia, oleadas de un solo enemigo (3, 8, 13...), campeones con seis poderes (`RASGOS` en `enemigo.gd`) y los jefes de la aventura cada diez oleadas. Calendario: x3 y x8 temáticas, x5 mini jefe, x0 jefe, el resto con campeones.

- **6.1 (2026-12-25):** la ballesta toca la campana y rompe jarrones de lejos; lava, agua y roca nuevas (`shaders/lava_lago`, `lava_cae`, `agua`, `roca`); caverna de paredes suaves que ya no se atraviesan; la reliquia 3 de Underbonk está en una gruta tras una cascada que se abre con un botón.

- **Sexta versión (2026-12-25):** mapa 4, **Underbonk**, una mina de seis salas con un objetivo distinto en cada una (horda, romper nidos, mini jefe, aguantar con vagonetas, parejas de mini jefes, jefe final); cinco enemigos nuevos, parkour sobre un lago de lava con chorros, pared hueca con reliquia, música propia y el gusano Gulpworm.

- **5.2 (2026-12-25):** un mini jefe por mapa, cada uno con su truco (`scripts/mini.gd`): King Rattlebone (guardianes), Sir Clankalot (solo cae si se estampa) y Big Cuddles (se divide).

- **5.1 (2026-12-25):** ya no hay puntos sin retorno: trampolín «Volver» junto a los cofres y tras los tramos contrarreloj, y «Volver a la isla» en el menú de pausa; nubes suaves nuevas (`art/nubes.py`).

## Backlog

### Jugabilidad
- Más bonificaciones: imán, bomba que limpia la pantalla, tiempo congelado, espada gigante.
- Elegir una de tres mejoras al terminar cada ronda.
- Dos caminos por arma a partir del nivel 3; una habilidad propia por héroe.
- Fijar objetivo y bloqueo con contraataque.
- Misiones diarias.

### Mundo
- Elementos del mapa con los que jugar: trampas del castillo, coches de choque, carrusel, noria.
- Vueltas de Gloomhold y Funfear con cambios propios (nieve, incendio, carnaval).
- Mapa 5: ciudad submarina, fábrica de robots o plató de televisión.
- Más variedad entre zonas: palancas, puzles, laberinto del castillo, montaña rusa jugable.
- Más de un recorrido de parkour por mapa, elegido al azar.
- Recompensa especial por completar todas las reliquias.

### Técnica
- Versión web: pintar el cielo de otra forma (hoy hunde el rendimiento en el motor compatible) y medir los mapas nuevos ahí.
- Probar con mando real. Ajustes gráficos. Inglés.
