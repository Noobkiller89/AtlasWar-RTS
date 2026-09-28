# Motor y arquitectura

> Primera Tarea, entregables 1 y 2. Estado: propuesta; el motor ya está en uso (Fase 0.1).

## 1. Motor: Godot 4 (4.7.2)

| Criterio | Godot 4 | Unity | Motor propio |
|---|---|---|---|
| Coste y licencia | Gratis, MIT, sin cuotas ni royalties | Gratis con límites; historial de cambios de licencia (2023) | Gratis |
| Exportar a Android | Integrado; APK desde CI con plantillas oficiales | Muy maduro | Hay que hacerlo todo (NDK, Vulkan/GLES, entrada) |
| Tamaño del APK vacío | ~25-35 MB | ~40-60 MB | Mínimo |
| Rendimiento con cientos de unidades | Bueno si la simulación va en C++ (GDExtension) y el render con MultiMesh | Muy bueno (DOTS), pero es complejo | El mejor posible, a un coste enorme |
| Trabajar como texto (clave porque todo lo hago yo por código) | Excelente: escenas, recursos y proyecto son texto legible; editor opcional | Escenas en YAML con GUIDs frágiles; depende del editor | Excelente |
| Tests y CI headless | `godot --headless` ejecuta tests y exporta | Posible, pero requiere licencia en CI | Propio |
| Determinismo para lockstep | Controlable: la simulación es nuestra (C++/enteros) | Igual | Igual |

**Decisión: Godot 4.7.2.** Los motivos que pesan de verdad:
1. **Todo es texto.** Yo trabajo sin editor visual, así que puedo crear escenas, materiales y configuración por código y revisarlo todo en git.
2. **Licencia sin riesgo** para un proyecto que quizá acabe publicándose.
3. **Android desde CI** ya funciona: el primer APK se generó solo.

Unity solo ganaría si el equipo supiera usar su editor. Un motor propio multiplicaría el trabajo sin darle nada visible al jugador.

### Perspectiva: 3D low-poly con cámara ortográfica
- **Por qué no sprites 2D:** 8 direcciones × animaciones × 40 unidades por era × 10 eras son decenas de miles de fotogramas. Además, las secciones destructibles y los cráteres son mucho más fáciles en 3D (se quita una malla y se deja escombro).
- **Arte procedural** (lo hago yo): cada unidad y edificio es una **receta de datos** (primitivas, paleta, piezas de secciones) que el juego ensambla al cargar. La silueta y el color priman sobre el detalle: estilo facetado y legible, como pide el brief.
- **Cámara:** ortográfica, inclinación de 35° e isométrica a 45°, con zoom de 12 a 40 casillas de ancho visible.
- **Renderizador: GL Compatibility** (OpenGL ES 3.0). Funciona en prácticamente cualquier Android de los últimos 10 años. Vulkan (Mobile) dejaría fuera muchos móviles de gama baja.

### Lenguajes
- **C++ (GDExtension)** para la simulación (`sim/`). El núcleo en GDScript tardó 6,6 ms por turno con 200 unidades y 40 ms por campo de flujo, frente a un objetivo de menos de 4 ms. La versión en GDScript se mantiene como **especificación ejecutable**: los tests comprueban que la de C++ da los mismos hashes.
- **GDScript** para todo lo demás: render, interfaz, entrada, red, IA de alto nivel y herramientas.

## 2. Arquitectura general

```
                ┌──────────── Jugador (táctil) ─────────────┐
                │                                          │
         game/input ──► Comandos ◄── ai/ (IA = un jugador más)
                            │
                  net/ (lockstep: reparte comandos por tick)
                            │
                            ▼
   ┌──────────────── sim/  SIMULACIÓN DETERMINISTA ─────────────────┐
   │  tick 10 Hz · enteros (1 casilla = 1024) · RNG propio · hash   │
   │  Sistemas: órdenes → construcción → economía → movimiento →    │
   │  visión → combate → moral → colapso → clima → limpieza         │
   └──────────────┬─────────────────────────────────────┬───────────┘
                  │ lee estado (solo lectura)            │ eventos del tick
                  ▼                                      ▼
          game/view (render, interpolación)     ui/ (sidebar, alertas, minimapa)
                                                audio/ (sonidos por evento)
```

**Reglas:**
1. **La simulación es la única verdad.** No usa floats, nodos ni física de Godot. Solo avanza con `step()`.
2. **Todo cambio entra como comando** (jugador, IA, red o replay) en un tick concreto. La pausa táctica consiste en dejar de avanzar ticks mientras se siguen aceptando comandos.
3. **La vista solo lee.** Interpola posiciones entre ticks para verse a 60 FPS con una simulación a 10 Hz.
4. **Eventos:** cada tick, la simulación deja una lista de eventos (`UnitDied`, `SectionCollapsed`, `BuildingDone`, `StormPhase`…). La vista, el audio y las alertas se suscriben a ellos. Nunca al revés.

### Estructura de carpetas (juego completo)
```
AtlasWar-RTS/
├── project.godot · export_presets.cfg · CLAUDE.md
├── data/                        # FUENTE DE VERDAD (JSON), moddable
│   ├── reglas/                  # combate, economía, tormenta, clima, moral…
│   ├── <era>/                   # piedra … moderna, colonizacion, terraformacion
│   │   ├── facciones.json  unidades.json  edificios.json  tecnologias.json
│   ├── mapas/                   # mapas tácticos
│   ├── conquista/               # mapa mundial y marciano: provincias, eventos
│   ├── misiones/                # campaña: guion, objetivos, diálogos
│   └── arte/recetas/            # modelos procedurales como datos
├── sim/                         # C++ GDExtension (+ referencia GDScript)
│   ├── core/        fixed, rng, hash, commands, events, snapshot (guardado)
│   ├── world/       entidades SoA, rejilla, territorio
│   ├── units/       tipos, estados, órdenes
│   ├── buildings/   secciones, colapso, nodos, construcción
│   ├── economy/     recolección, depósitos, mercado, legitimidad
│   ├── combat/      objetivos, daño, proyectiles, flancos, carga, moral, formaciones
│   ├── pathing/     rejilla jerárquica, campos de flujo, separación
│   ├── vision/      niebla por jugador
│   ├── weather/     tormenta, día/noche, (Marte) tormenta global
│   ├── collapse/    colapso estructural y (Marte) descompresión
│   ├── terraform/   (Fase 4) cambios de terreno en vivo
│   └── ruin/        tensión y revueltas (Fase 2)
├── game/                        # puente Godot ↔ simulación
│   ├── game_loop.gd  session.gd  data_loader.gd  mods.gd  save.gd
│   ├── view/        terreno, unidades (MultiMesh), edificios por secciones, FX, cámara
│   ├── art/         ensamblador de recetas → mallas
│   └── input/       gestos → comandos
├── ai/                          # estratega, economía, militar, táctico, personalidades
├── net/                         # lockstep, sala, relay, detección de desincronización
├── conquest/                    # mapa de conquista (capa estratégica por turnos)
├── campaign/                    # misiones, scripts de misión, progreso
├── ui/                          # sidebar, HUD de combate, radial, minimapa, alertas
├── audio/                       # sonido procedural por eventos
├── tests/  tools/  docs/
```

### Patrones
- **ECS ligero, estructura de arrays:** una entidad es un índice. Cada componente es un array compacto (`px`, `py`, `hp`, `facing`…). Así la simulación es rápida y fácil de serializar. Edificios y proyectiles tienen sus propios almacenes.
- **Sistemas en orden fijo** dentro del tick (el orden es parte del determinismo).
- **Máquinas de estado por unidad:** `Quieta → Moviendo → Atacando → Cargando → Huyendo → Recolectando → Guarnecida → Muerta`. La orden actual está en una cola de hasta 3 puntos de ruta.
- **Eventos:** una cola por tick (simulación → vista, audio e interfaz).
- **Comandos:** `Move`, `Attack`, `SetFormation`, `Place`, `Train`, `Research`, `Garrison`, `Repair`, `Sell`, `SetRally`, `UseAbility`, `Stance`, `DrawRoute`…

### Datos y modding
- Todo el diseño está en `data/*.json`. Un **validador** (CI) comprueba tipos, rangos y referencias cruzadas: que cada unidad tenga su edificio, cada tecnología su edificio, etc.
- **Mods:** `user://mods/<mod>/data/...` se superpone a `data/` **por `id`** (un mod cambia una sola unidad sin copiar el archivo entero). En multijugador, la sala compara un hash de los datos: todos deben tener los mismos.
- `tools/gen_docs.py` genera tablas, el mapa SVG y la matriz de enfrentamientos a partir de los datos. La documentación nunca se desincroniza de los datos.

### Guardado (en cualquier momento, estado completo)
- **Instantánea de la simulación:** todos los arrays, el tick, el estado del RNG, las órdenes vivas, los campos de flujo activos (se regeneran), las colas, el clima, etc. Se serializa a bytes con versión de formato y se comprime (~200-600 KB).
- **Guardado rápido y autoguardado** cada 2 minutos y al pasar la app a segundo plano (Android puede cerrarla).
- **Gran Campaña:** estado del mapa de conquista en JSON aparte y una instantánea por batalla táctica en curso.
- **Test obligatorio:** guardar, cargar y seguir da el mismo hash que no haber guardado.

### IA (un jugador más, determinista)
La IA emite **los mismos comandos** que un humano; nunca toca la simulación directamente. Por eso funciona igual en local, en red y en replays. Es scripted, agresiva y con capas:
1. **Estratega** (cada 5 s): elige el plan según la personalidad (`agresion`, `expansion`, `fortificacion`, `micro`, `primer_ataque_min` en `facciones.json`) y el estado (recursos, amenaza, estadio).
2. **Economía/constructor** (cada 2 s): orden de construcción por facción, recolectores por recurso, expansión cuando la base se agota. Coloca edificios con reglas: defensas mirando al enemigo, fábricas detrás.
3. **Militar** (cada 2 s): escuadras (asalto, acoso a recolectores, defensa). Oleadas cada vez mayores y retirada si la batalla va perdida.
4. **Táctico** (cada tick, barato): concentrar el fuego en el más débil, retirar unidades con moral baja, formar en cuadrado ante caballería, alejar a los tiradores.
- La IA no tiene visión extra: usa la niebla como el jugador (salvo en el nivel "Difícil+", que se muestra como trampa declarada).

### Rendimiento
| Técnica | Dónde |
|---|---|
| Simulación en C++ + 10 Hz con interpolación | `sim/`, `game/view` |
| **Instancias (MultiMesh)** por tipo de unidad y facción = pooling de render | `view/units` |
| **Pools** de proyectiles, partículas, decals y etiquetas de daño | `view/fx` |
| **LOD** por nivel de zoom: malla completa → simplificada → silueta de color | `art/` |
| **Culling:** terreno por bloques de 16×16; unidades fuera de cámara sin animar | `view/` |
| **Rutas jerárquicas:** sectores de 16×16 con portales + campos de flujo por sector, cacheados y compartidos por grupo | `sim/pathing` |
| **Escalonar:** visión cada 3 ticks, IA estratégica cada 50, separación con rejilla espacial | `sim/` |
| **Cicatrices del terreno** (cráteres) en una textura que se actualiza por regiones | `view/terrain` |

### Multijugador (lockstep)
- Cada cliente ejecuta la misma simulación. Solo viajan **comandos** (bytes).
- **Retardo de entrada** de 2 ticks (200 ms): un comando dado en el tick T se ejecuta en T+2 en todos los clientes.
- **Hash cada 10 ticks.** Si difiere: desincronización, se vuelca el estado para depurar y se intenta recuperar desde la instantánea del anfitrión.
- LAN/Wi-Fi primero (ENet, 0.3); después un servidor de relevo para Internet (Fase 2).
- **Pausa táctica en red:** cada jugador tiene 3 pausas de hasta 60 s por partida. Durante la pausa todos pueden dar órdenes.

## 3. Módulo de combate

Reglas numéricas en `data/reglas/combate.json` y en `docs/generado/enfrentamientos_medieval.md`.

**Sistemas del tick (en este orden):**
1. **Objetivos:** cada unidad con orden de ataque persigue su objetivo (concentración de fuego manual). Si está en postura agresiva, busca objetivo en su visión con prioridad por rol: el asta prefiere montadas, la caballería prefiere tiradores y recolectores, los tiradores prefieren infantería ligera, el asedio prefiere estructuras. Busca con la rejilla espacial.
2. **Ataque:** la cadencia se cuenta en ticks. El cuerpo a cuerpo aplica el daño al instante. A distancia se crea un **proyectil sin predicción** que va al punto donde estaba el objetivo: si el objetivo se mueve, puede esquivarlo. Así el kiting y retirarse a tiempo cuentan (pilar Micro).
3. **Daño:** `max(1, ataque × matriz × flanco × altura × formaciones × moral × clima − defensa_efectiva)`
   - **Flanco:** según el ángulo entre la orientación del defensor y el atacante: frontal ×1,0, lateral ×1,25, trasero ×1,5 (y quita moral).
   - **Altura:** más alto ×1,15, +1 de alcance y +2 de visión por nivel; más bajo ×0,85.
   - **Virote:** ignora la defensa (antiblindaje).
4. **Carga:** tras 5 casillas en línea recta: +8 de daño, −15 de moral y empuje. En Cuña ×1,5 y rompe la Línea (−20 de moral). Contra un Cuadrado: carga ×0,25 y el jugador que carga recibe ×2 de vuelta.
5. **Moral** (0-100): la muerte de un aliado cercano quita 6 (10 si era del mismo grupo); los flancos, cargas y estandartes perdidos también restan. Por debajo de 40: vacilante (−15 % de ataque). Por debajo de 20: **huye** al edificio propio más cercano, no obedece y se reagrupa al llegar a 50.
6. **Muerte y colapso:** la unidad muere y deja un cadáver temporal. Los impactos grandes dejan **cráteres permanentes** (≥ 60 de daño en un golpe). Los edificios se resuelven en el módulo de construcción.

**Formaciones** (el botón cicla según la selección; ver `docs/07`):

| Formación | Velocidad | Efecto clave |
|---|---|---|
| Línea | ×1,0 | +1 de defensa frontal, tiradores ×1,1. Flancos vulnerables |
| Cuña (solo montadas) | ×0,9 | Carga ×1,5 y rompe la Línea |
| Columna | ×1,2 | −2 de defensa, recibe cargas ×2 |
| Cuadrado (solo infantería) | ×0,4 | Sin flancos, carga recibida ×0,25, pero ×1,25 de daño a distancia |
| Dispersa | ×1,0 | −40 % de daño a distancia y −50 % de área; −20 % en cuerpo a cuerpo |

## 4. Módulo de construcción

Reglas de diseño en `docs/02_construccion_bases.md`; datos en `data/medieval/edificios.json`.

**Almacenes de la simulación:**
- `buildings`: tipo, dueño, casilla de origen, rotación, progreso de obra (0-1000), estado (fantasma en cola / en obra / activo / derribado), secciones (vida por sección), guarnición, cola de producción, tecnología en curso.
- `territory[jugador]`: mapa de bits por casilla. Se recalcula **de forma incremental** solo al crear o destruir un edificio o una baliza (suma o resta de discos precalculados). Es a la vez el permiso para construir y la visión sin niebla.
- `nodes`: grafo de dependencias (Cuartel General, Refinería, Fábrica, Energía). Se evalúa cuando cambia un nodo.

**Colocación (`Place`):** se valida en la simulación, nunca solo en la interfaz:
1. La huella cabe en el mapa, sobre terreno construible (no agua, vado ni bosque; se puede en llano, camino, colina o barro).
2. Tiene al menos 1 casilla libre de separación con otros edificios (salvo muros y módulos de Helios).
3. Está dentro del territorio del jugador (Estepa: el Carro de Construcción a menos de 3 casillas).
4. Hay recursos (se cobran al colocar) y un hueco en la cola de la pestaña.

**Obra:** el avance es `tiempo_s × 10` ticks. La vida crece del 10 % al 100 %. Los andamios son una sección extra (100 de vida) que al caer pausa la obra hasta repararla. Helios: ×1,3 de velocidad y −1 de Legitimidad.

**Secciones y colapso:** cada sección tiene vida y una lista de lo que sostiene.
- Al llegar a 0 → evento `SectionCollapsed`. Las secciones sostenidas **solo** por soportes caídos también caen (recorrido del grafo en el mismo tick).
- Cada caída hace 40 de daño contundente en radio 1,5 y deja escombros permanentes.
- El edificio muere cuando caen todos sus soportes o su sección crítica.
- El cuerpo a cuerpo y los tiradores dañan primero lo exterior (remate → cuerpo). El asedio elige sección, y la interfaz lo resalta al apuntar.

**Nodos:** al caer un nodo, sus dependientes cambian de estado en el mismo tick:
- Refinería: los recolectores asignados buscan otro depósito o esperan.
- Fábrica: la cola de asedio se pausa.
- Cuartel General: no se pueden colocar edificios nuevos y la base pierde sus bonus. Si no queda ninguno ni nada que despliegue uno, empieza la cuenta atrás de derrota de 60 s (pendiente de tu confirmación).

**Recolección (estado del recolector):** `IrARecurso → Cargar (10 u. cada 4 s × fuente × tecnología hasta llenar) → VolverADepósito → Descargar → repetir`.
- El recurso se elige como el más cercano del tipo asignado con sitio libre (máximo 3 recolectores por punto de mina).
- Si le atacan, avisa (alerta agrupada) y, en la Estepa, huye solo 5 s.
- Los bueyes del Imperio aparecen gratis cada 45 s hasta 3 por depósito.

**Defensas:**
- **Torres y casamatas:** guarnición (entran y salen con un toque). Cada infante dentro añade un proyectil a la torre o +2 de alcance y +3 de defensa en la casamata.
- **Muros:** segmentos de 1 casilla. La puerta abre solo al dueño y a los aliados.
- **Trampas:** estacas (anulan la carga y hacen 20 de daño) y foso (barro permanente que bloquea arietes).
