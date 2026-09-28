# Atlas War — Plan maestro (replanificado)

> Estado: propuesta pendiente de confirmación · Rama: `claude/atlas-war-rts-design-rtbwrm`

## 1. Decisiones del director (confirmadas)

| Tema | Decisión | Consecuencia técnica |
|---|---|---|
| Alcance | Proyecto completo: 8 eras de Tierra, puente, 2 eras de Marte, 8 facciones, 2 campañas, 2 mapas de conquista. **No se recorta nada.** | El orden se decide por dependencias técnicas, no por recortes. Todo sistema se diseña pensando en las 10 eras desde el día 1. |
| Tiempo | Sin límite de horas: se trabaja mientras haya capacidad. | Plan por **hitos con criterios de salida**, no por semanas. |
| Multijugador | Sí. | **Simulación determinista lockstep desde la Fase 0.1**: matemáticas en punto fijo, sin física de Godot dentro de la simulación, RNG propio, orden de iteración estable. Añadirlo al final obligaría a reescribir el núcleo. |
| Arte 3D | Lo hace Claude. | **Arte procedural**: los modelos se definen como "recetas" de datos (primitivas low-poly, paletas por era y facción) que el motor ensambla al cargar. Así el arte también es texto, versionable y moddable, y las 10 eras × 8 facciones salen de variantes y no de modelar cada pieza a mano. |
| Diseño ya hecho | Se mantienen las unidades, eras, facciones y tecnologías. | `data/` sigue siendo la fuente de verdad. |
| Prototipo | Imperio del Sol contra Orden de la Estepa en la Fase 1; Liga y Helios en la Fase 2 (ya diseñadas). | `docs/08_plan_12_semanas.md`. |
| Energía | "Sin energías" = sin mecánicas de espera de juegos móviles. La energía como recurso de construcción sí existe desde Industrial. | `docs/02`. |
| Brief v2 | Construcción de bases como pilar (sidebar, obra progresiva, territorio con visión, nodos), recolectores por facción en lugar de aldeanos, energía desde Industrial. | `docs/brief_maestro_v2.md` y `docs/02_construccion_bases.md`. La construcción y la recolección entran en la Fase 1. |

## 2. Reparto de papeles

**Tú (director y jugador de pruebas):**
- Decides el diseño y confirmas cada fase.
- Instalas cada APK en tu móvil y me dices qué se siente mal.
- Pruebas el multijugador con otra persona cuando toque.

**Yo (equipo completo):**
- Diseño, código, arte procedural, interfaz, IA, mapas, misiones, efectos de sonido procedurales, herramientas, tests y CI.

**Límites que conviene saber:**
1. **No tengo un móvil físico.** GitHub Actions compila el APK y tú lo pruebas. El rendimiento real y la sensación táctil solo los puedes medir tú. El juego trae un contador de FPS y un registro de rendimiento que me puedes pegar.
2. **No tengo memoria entre sesiones.** La continuidad está en el repositorio: `CLAUDE.md` (reglas del proyecto), `docs/` (diseño y decisiones) y el estado de cada hito. Cada sesión empieza leyéndolos.
3. **El equilibrio necesita humanos**, pero el determinismo permite otra cosa: torneos automáticos IA contra IA en modo headless (miles de partidas en CI) para detectar unidades rotas antes de que las pruebes tú.

## 3. Hoja de ruta

Cada fase termina con un APK jugable y un criterio de salida. No se avanza sin tu confirmación.

### Fase 0 — Cimientos
Todo lo que sería muy caro cambiar después.

| Hito | Contenido | Criterio de salida |
|---|---|---|
| **0.1 Núcleo jugable** | Proyecto Godot, CI con APK, simulación determinista, datos JSON validados, terreno básico, 2 unidades procedurales, selección y movimiento táctil, pausa táctica, replays. | Ver `docs/01_fase_0_1.md`. |
| 0.2 Arte procedural | Sistema de recetas de modelos completo, terreno con alturas, ríos, bosque y barro, edificios por secciones, cráteres permanentes, iluminación y paleta Medieval. | Las 40 unidades medievales se generan desde datos y son reconocibles por su silueta a distancia de juego. |
| 0.3 Red lockstep | Multijugador LAN/Wi-Fi 1v1 lockstep, sala de espera, detección de desincronización con volcado de estado, reconexión, pausa táctica en red (acordada entre jugadores). | Partida 1v1 de 20 min entre dos móviles sin desincronización. |
| 0.4 Herramientas | Runner headless IA contra IA, registro de combate en CSV, validador de datos con informe de balance y matriz de enfrentamientos. | CI publica un informe de balance en cada cambio de `data/`. |

### Fase 1 — Prototipo Medieval
Combate completo (formaciones, moral, flancos, carga, asedio con colapso), 4 facciones medievales, mapa *Paso del Vado* 1v1, tormenta, economía, tecnologías medievales, IA agresiva con personalidad y 1v1 en red.
**Criterio de salida:** una partida de 10-15 minutos que quieras repetir, y contra otra persona.

### Fase 2 — Vertical slice
Eras Piedra, Medieval e Industrial (transición de era dentro de la partida), escaramuza de 4 a 8 jugadores (local, IA y red), Sistema de Ruina simplificado, legitimidad, ciclo día/noche, una misión de campaña completa y multijugador por Internet con servidor de relevo.
**Criterio de salida:** se siente como un RTS de verdad de principio a fin.

### Fase 3 — Campaña Tierra
Las 8 eras completas (4 facciones × 8 eras), mapa de conquista mundial estilo Rise of Nations, Gran Campaña persistente con guardado en cualquier momento, las 32-40 misiones, diplomacia, eventos y todas las condiciones de victoria.

### Fase 4 — Puente y Marte
*El Lanzamiento* (con decisiones que se heredan), las 4 facciones marcianas, Colonización y Terraformación, descompresión en cadena, soporte vital, tormentas globales, terraformación en vivo, mapa de conquista marciano y las 12-16 misiones.

### Fase 5 — Pulido y publicación
Balance final, rendimiento en gama baja, editor de mapas, soporte de mods (`user://mods`), ficha de Play Store como *Atlas War RTS*.

## 4. Trabajo de diseño en paralelo
Mientras avanza el código de la Fase 0, completo los entregables de diseño de la primera tarea, que necesita la Fase 1:
- Edificios medievales (10-12 por facción, con secciones estructurales).
- Árbol tecnológico medieval.
- Mapa *Paso del Vado* con coordenadas.
- Tormenta con números concretos.
- Wireframes de la interfaz táctil.
- Matriz de enfrentamientos calculada a partir de los datos.

## 5. Principios técnicos fijos
1. **La simulación no toca Godot.** `sim/` es código puro con enteros en punto fijo. Godot solo dibuja y lee el input. Esto hace posible el lockstep, los replays, el guardado completo, la IA headless y los tests.
2. **Todo se hace mediante comandos.** El jugador, la IA y la red producen comandos serializados que la simulación aplica en un tick concreto. La pausa táctica consiste en dejar de avanzar ticks mientras se siguen aceptando comandos.
3. **Los datos van fuera del código.** Unidades, edificios, tecnologías, mapas, misiones y recetas de arte están en `data/`, validados en CI y sobrescribibles por mods.
4. **Nada se integra sin tests.** Los tests de determinismo (dos simulaciones con los mismos comandos dan el mismo hash) se ejecutan en cada push.
