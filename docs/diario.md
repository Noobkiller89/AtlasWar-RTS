# Diario de desarrollo

Una entrada por sesión o semana: qué se hizo, qué falta, qué se decidió.

## 2026-09-28
- **Hecho:** Fase 0.1.1 (proyecto, CI, primer APK) y 0.1.2 (núcleo determinista de referencia en GDScript). Primera Tarea de la Fase 1 completa (docs 02-08, datos medievales).
- **Decidido:** construcción estilo brief v2, recolectores por facción, derrota con cuenta atrás de 60 s, Baliza, Imperio contra Estepa en la Fase 1, energía desde Industrial.
- **Siguiente:** semana 1 del plan: portar `sim/` a C++ (GDExtension) y compilarlo para Android en CI.
- **Pendiente del director:** probar el APK en el Infinix Hot 40 Pro (abre, horizontal, FPS).

## 2026-09-28 · Semana 1: núcleo C++
- **Hecho:** simulación portada a C++ (GDExtension, godot-cpp 4.5, compatible con Godot 4.7) en `native/src/`. Clase `AWSim` con la misma interfaz que `sim/sim.gd`.
- **Paridad:** el test `test_nativo.gd` ejecuta C++ y GDScript en paralelo con las mismas órdenes: hash idéntico en los 1000 ticks, y la rejilla y los campos de flujo son iguales en ambos mapas.
- **Rendimiento** (servidor CI, build de depuración):

| | GDScript | C++ |
|---|---|---|
| Tick, 200 unidades | 6,6 ms | 0,09 ms |
| Tick, 1200 unidades | — | 0,68 ms |
| Campo de flujo 128×128 | ~180 ms | 1,9 ms |

- **Corregido:** crear una unidad fuera del mapa leía memoria inválida en C++. Ahora va a la casilla transitable más cercana (en ambas versiones).
- **CI:** compila la extensión para Linux (tests) y Android arm64 + arm32 (APK), con caché de SCons. Nuevo paso: la documentación generada debe coincidir con `data/`.
- **Siguiente:** semana 2, mundo visible (terreno 3D del Paso del Vado, cámara táctil, arte procedural v0).

## 2026-09-28 · Semana 2 (en curso): mundo visible
- **Hecho:** el juego arranca directamente en *Paso del Vado*:
  - Terreno 3D escalonado por niveles, río, orillas de barro, puente, isla y bosques instanciados.
  - Cuarteles generales y 80 unidades generadas con las recetas de `data/arte/recetas.json` (14 modelos por rol y unidades especiales, con color de facción).
  - Interpolación entre turnos. Cámara ortográfica isométrica: un dedo desplaza, dos dedos hacen zoom.
  - Los ejércitos maniobran solos cada 20 s hasta que lleguen los controles (semana 3).
- `game/sim_adapter.gd` usa la simulación C++ si está cargada y, si no, la de GDScript.
- **Cambio de diseño menor:** el puente y la isla pasan a nivel 1 (a la altura de las orillas) en lugar de 0. Aplicado en C++, GDScript y documentación; la paridad sigue intacta.
- **Capturas:** `docs/capturas/0.1.2_*.png`.

## 2026-09-28 · Semana 3 (en curso): órdenes y controles táctiles
- **Simulación:** las órdenes de movimiento llevan formación (línea, columna, cuadrado, dispersa y cuña) en GDScript y C++, con paridad comprobada con formaciones aleatorias. El formato de comando y de replay sube a la versión 2.
- **Controles** (`game/input/touch_controller.gd`), según docs/07:
  - Toque = seleccionar; doble toque = todas las de su tipo en pantalla.
  - Tocar el terreno o un enemigo = mover.
  - Arrastrar desde la selección = mover con orientación; arrastrar en vacío = cámara.
  - Mantener en vacío sin selección = selección de área; pinza = zoom.
- **HUD** (`ui/hud.gd`):
  - Pausa táctica: marco dorado; las órdenes se ven como líneas fantasma y se ejecutan al reanudar.
  - Panel de selección y anillos verdes bajo las unidades seleccionadas.
  - Botón de formación que cicla según la selección.
- **Escenario automático** `tests/escenario_controles.gd`: simula toques reales y comprueba selección, órdenes, cámara, formación y pausa. Se ejecuta en CI con Xvfb.
- **Compilación:** perfil de godot-cpp (`native/build_profile.json`). Compilación limpia de 3 min 50 s → 12 s.
- **Pendiente de la semana 3:** ruta de 3 puntos (pulsación larga en destino) y menú radial (pulsación larga en unidad), que necesitan colas de órdenes en la simulación. Van a la semana 5 junto a las habilidades.

## 2026-09-28 · Semana 4 (en curso): combate
- **Decisión:** la simulación GDScript queda **congelada** como referencia del movimiento (paridad con C++). Los sistemas nuevos solo se escriben en C++. El determinismo se verifica con dos simulaciones C++ en paralelo, con replays y, más adelante, con una partida de referencia en el móvil (ARM).
- **Combate en C++:**
  - Objetivos automáticos con preferencia por su counter y persecución (con campo de flujo si no hay línea directa).
  - Cuerpo a cuerpo y matriz de daño; flanco (frontal ×1, lateral ×1,25, trasero ×1,5), altura (×1,15 / ×0,85, +alcance) y virote que ignora la defensa.
  - Muerte y cráteres (golpes ≥ 60).
  - Proyectiles sin predicción que golpean al **primer enemigo que cruzan**: quien se aparta de lado esquiva; quien carga de frente recibe la flecha.
  - Vida en milésimas (daño fraccionario exacto con enteros).
- **Tests en la simulación real:** determinismo con combate (1500 ticks, dos simulaciones), triángulo de counters a igual coste (asta > caballería > arqueros > asta), ballesta > pesados, flanco trasero ≈ ×1,5, flecha esquivable y flecha que alcanza a quien carga.
- **Vista:** flechas en vuelo interpoladas, barras de vida, cadáveres que se desvanecen en 30 s y cráteres permanentes. Tocar o arrastrar sobre un enemigo = atacar.
- **CI:** Godot 4.7 aborta al salir si descubre una GDExtension en la primera importación. Se evita creando `.godot/extension_list.cfg` antes de importar (reproducido y verificado en local).

## 2026-09-28 · Semana 5 (en curso): carga, formaciones, moral y habilidades
- **CI en verde por primera vez con la simulación C++:** tests, escenario de controles con Xvfb y APK. El APK incluye `libatlaswar` para arm64 y arm32.
- **Carga** (Catafracto, Jinete de Hierro, Caballero, Condotiero): tras 5 casillas en línea recta (desviación < 20°), +8 de daño, −15 de moral en radio 1,5 y empuje de 0,6. Recarga de 12 s.
- **Formaciones con efecto** (datos en `combate.json`):
  - Cuña: carga ×1,5 y **rompe la Línea** (−20 de moral extra).
  - Cuadrado: sin flancos, carga recibida ×0,25, el jinete recibe 16 de vuelta y sin pérdida de moral por la carga, pero ×1,25 de flechas.
  - Línea: +1 de defensa frontal.
  - Columna: ×1,2 de velocidad y −2 de defensa.
  - Dispersa: −40 % de daño a distancia.
- **Moral:** −6 por muerte cercana (−10 si es del mismo grupo), −2/−4 por golpe de flanco o espalda, +3 por baja causada. Regenera 3/s en casa y 0,5/s fuera de combate. Por debajo de 40 vacila; por debajo de 20 **huye a casa sin obedecer** y se reagrupa a 50. El Imperio pierde un 25 % menos (Disciplina).
- **Habilidades:** Testudo (8 s, −60 % de flechas, ×0,5 de velocidad, recarga de 30 s) y Disparo de Parto (el Arquero a Caballo dispara al galope con ×0,7).
- **Tests:** 31 en verde. Todos los números se comprueban exactos en la simulación.
- **Pendiente de la semana 5:** interfaz (grupos de selección, 3 botones de habilidad, indicador de moral).

## 2026-09-28 · Primera prueba del director en el móvil (v0.1.5) y respuesta (v0.1.6)
- **Resultado en el Infinix Hot 40 Pro:** se ve bien en horizontal, **44 FPS**.
- **Fricciones que señaló, y cómo quedan resueltas en la v0.1.6:**
  1. *No sé cómo seleccionar varias.* Botones **▢ Área** (rectángulo con el dedo) y **👥 Ejército** (todas las tropas). La pulsación larga en vacío sigue funcionando.
  2. *Solo hay orden de movimiento, no de ataque.* El ataque existía, pero al tocar un enemigo con tropas propias cerca se seleccionaba la propia. Ahora, con selección, gana el enemigo si está más cerca del dedo. La flecha de arrastre se vuelve roja sobre un enemigo. Nuevo **ataque en marcha** (por defecto; botón ⚔ Combatir / ➜ Solo mover): avanzan combatiendo lo que encuentran y siguen.
  3. *Menú para elegir formación manteniendo pulsado el grupo.* **Menú radial**: mantener pulsado sobre la selección abre formaciones, Detener, Retirada, Combatir/Solo mover y Testudo.
  4. *Falta minimapa.* **Minimapa** con terreno, unidades y el área de la cámara; tocarlo mueve la vista.
  5. *Gráficos demasiado básicos.* Es el arte v0; toca una pasada de arte.
- **Rendimiento:** en Android el 3D se dibuja al 80 % de resolución (la interfaz sigue nítida) para acercarse a 60 FPS.
- **APK:** el CI publica en la rama `apk` una versión ligera (release, solo arm64, 26 MB) y la universal (depuración, 56 MB).

## 2026-09-28 · Prueba del director con la v0.1.6 → v0.1.7
- **Resultado:** **60 FPS** en el Infinix (el 3D al 80 % funcionó). La rueda de órdenes le gusta y el ataque responde.
- **Seguía sin poder seleccionar varias.** Causa: la pulsación larga en vacío solo seleccionaba por área si no había nada seleccionado, y lo habitual es tener ya una unidad seleccionada.
- **v0.1.7:**
  - Mantener pulsado en vacío y arrastrar = rectángulo **siempre**, con vibración corta y aviso "Arrastra para seleccionar".
  - Doble toque en terreno vacío = todas las tropas visibles.
  - El botón Área se ve activo (dorado) y muestra el aviso.
  - Escenario de controles con 2 casos nuevos: rectángulo con selección previa y doble toque en vacío.
