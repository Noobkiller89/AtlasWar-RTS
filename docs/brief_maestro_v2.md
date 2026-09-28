# PROMPT MAESTRO — ATLAS WAR (v2)

> Brief técnico y de diseño del director, copiado tal como llegó (2026-09-28).
> Recibido en dos mensajes (secciones 1-19 y 19-23); aquí unidos.
> Las decisiones posteriores que lo matizan están en `docs/00_plan_maestro.md` y `docs/02_construccion_bases.md`.

---

## 1. Contexto del proyecto

Estoy desarrollando un RTS para Android, proyecto personal, sin ánimo comercial inicial. El objetivo es revivir la sensación de los RTS clásicos: Red Alert 2, Command & Conquer: Generals, Rise of Nations. Control directo de unidades, construcción de bases, enfrentamientos tácticos, destrucción visible, economía de riesgo, partidas de 15-90 minutos según el modo. Sin energías, sin timers, sin gacha, sin auto-play, sin moneda virtual.

El juego se llama Atlas War. Nombre comercial en tienda: Atlas War RTS. Nombre limpio en pantalla de título: Atlas War.

Es un RTS histórico macro con dos campañas conectadas:

- Campaña 1 — Tierra: 8 eras, desde la Edad de Piedra hasta la era Orbital. Mapa de conquista mundial estilo Rise of Nations. Construcción de bases estilo Generals.
- Puente — El Lanzamiento: una misión única que conecta ambas campañas.
- Campaña 2 — Marte: 2 eras, Colonización y Terraformación. Mapa de conquista marciano con reglas propias: soporte vital, descompresión en cadena, ciclo día/noche, tormentas globales, terraformación en vivo.

Necesito que actúes como equipo completo: diseñador de juego, diseñador de sistemas, programador, diseñador de arte, diseñador de UI, diseñador de misiones y diseñador de mapas. Trabajarás conmigo por fases. No avances de fase sin mi confirmación.

## 2. Restricciones técnicas

- Plataforma: Android (móvil y tablet).
- Motor: por decidir. Recomiéndame entre Godot 4, Unity o un motor propio ligero, justificando para un proyecto personal de un solo desarrollador con experiencia media.
- Rendimiento objetivo: 60 FPS en gama media de 2020 en adelante. 30 FPS mínimo en gama baja.
- Tamaño de partida: 4-8 jugadores en skirmish. 1 jugador en campaña.
- Duración:
  - Skirmish: 15-25 minutos.
  - Campaña corta por era: 10-20 minutos por misión.
  - Gran Campaña persistente: sesiones de 30-90 minutos, guardable en cualquier momento.
- Perspectiva: isométrica 2D con sprites o 3D ligero con cámara ortográfica. Recomiéndame cuál encaja mejor con el alcance.
- Controles: táctiles, con pausa táctica real (pausar, dar órdenes, reanudar).

## 3. Pilares de diseño

Estos son innegociables. Todo lo que diseñes debe respetarlos.

1. Control directo. El jugador selecciona y ordena. No hay auto-battle ni IA que decida por él.
2. Micro importa. Posicionar, flanquear, retirar, focus fire, kiting. La habilidad del jugador se nota.
3. Counters duros. Infantería > Caballería > Arqueros > Infantería. Asedio rompe murallas. Naval controla costas. Aire rompe el triángulo en eras avanzadas.
4. Economía de riesgo. Recolectores expuestos, expansiones que hay que defender. El mapa es el recurso.
5. Destrucción visible. Todo lo que muere, se rompe. Torretas que saltan, edificios que colapsan por secciones, cráteres permanentes.
6. Construcción de bases. Cada edificio es individual. Sidebar lateral. Territorio. Recolectores. Como RA2 o Generals.
7. Ritmo. Escaramuza temprana, choque medio, final con asedio o superarma.
8. Coherencia ambiental. El clima es temporal. El colapso estructural es permanente. La terraformación solo existe en Marte.

## 4. Las 8 eras de Tierra

| # | Era | Mecánica nueva | Cenit de |
|---|---|---|---|
| 1 | Piedra | Recolección básica, primeras aldeas | Orden de la Estepa |
| 2 | Bronce | Murallas, primeras formaciones | Imperio del Sol |
| 3 | Clásica | Diplomacia, comercio, asedios | Liga de Ciudades |
| 4 | Medieval | Caballería, castillos, moral | Orden de la Estepa |
| 5 | Pólvora | Artillería, fuertes, línea de fuego | Imperio del Sol |
| 6 | Imperial | Ferrocarriles, colonialismo, logística | Corporación Helios |
| 7 | Industrial | Vapor, fábricas, contaminación, clima | Liga de Ciudades |
| 8 | Moderna | Aviación, medios, guerra de información | Imperio del Sol |

La era Orbital es el puente, no una era jugable en Tierra. Se resuelve en la misión de lanzamiento.

## 5. Las 2 eras de Marte

| # | Era | Mecánica nueva | Cenit de |
|---|---|---|---|
| 9 | Colonización | Soporte vital, descompresión, ciclo marciano | Colonias Libres |
| 10 | Terraformación | Terraformación en vivo, clima permanente | Corporación Helios |

## 6. Facciones de Tierra (4)

### Liga de Ciudades
- Identidad: comercio, diplomacia, tecnología.
- Cenit: Clásica, Industrial, Orbital.
- Unidad icónica: Ingeniero de clima (eras 7-8).
- Mecánica única: Control del clima. Puede invocar lluvia, sequía o tormenta en una zona del mapa.
- Construcción: edificios caros pero avanzados. Puede construir acueductos (Clásica) y tendido eléctrico (Industrial) que extienden territorio sin edificios. Cuartel General con radio de control mayor.
- Debilidad: movilización lenta, pocas unidades.

### Imperio del Sol
- Identidad: disciplina, fortalezas, logística.
- Cenit: Bronce, Pólvora, Moderna.
- Unidad icónica: Ingeniero de asedio. Construye torres y arietes en el campo.
- Mecánica única: Red de suministros. Unidades con suministros limitados fuera de base, pero convoyes más eficientes.
- Construcción: edificios defensivos más baratos y resistentes. Puede construir murallas dobles y torres de asedio en el campo. Cuartel General móvil una vez por partida.
- Debilidad: poca movilidad, mal en mapas abiertos.

### Orden de la Estepa
- Identidad: movilidad, terror, emboscadas.
- Cenit: Piedra, Medieval, Pólvora.
- Unidad icónica: Jinete de tormenta. Se mueve más rápido durante tormentas.
- Mecánica única: Emboscadas desde el clima. Durante tormentas, sus unidades se ocultan.
- Construcción: edificios baratos pero frágiles. No necesita territorio: puede construir en cualquier lugar con un carro de construcción móvil. Cuartel General es un carro que se mueve.
- Debilidad: economía frágil, depende del saqueo.

### Corporación Helios
- Identidad: industria, colonialismo, expansión.
- Cenit: Imperial, Digital, Terraformación.
- Unidad icónica: Máquina terraformadora (solo Marte).
- Mecánica única: Producción en masa. Convierte recursos más rápido, pero legitimidad baja.
- Construcción: construye más rápido pero con legitimidad baja. Puede construir fábricas modulares que se conectan entre sí para bonus. Cuartel General tiene torre de mando destructible que paraliza la base.
- Debilidad: revueltas frecuentes.

## 7. Facciones de Marte (4, heredan ADN de las terrestres)

- **Colonias Libres** (hereda de Liga de Ciudades): túneles, resistencia, ingenio. Unidades baratas, tecnología lenta.
- **Helios Marciana** (hereda de Corporación Helios): robots, eficiencia, dependencia de energía. Si le cortas la energía, su ejército se apaga.
- **IA Prometeo** (hereda de Imperio del Sol): autónomos, hackeo, eficiencia. No puede reclutar humanos. Legitimidad penalizada.
- **Nómadas del Polvo** (hereda de Orden de la Estepa): movilidad, caravanas, desgaste. Construyen sobre vehículos. Nunca sabes dónde está su base.

## 8. Economía

### Recursos por era (Tierra)
- Piedra a Clásica: Comida, Madera, Piedra, Oro.
- Medieval a Pólvora: + Hierro, + Conocimiento.
- Imperial a Industrial: + Carbón, + Acero.
- Moderna: + Petróleo, + Datos.

### Recursos por era (Marte)
- Colonización: Agua, Oxígeno, Energía, Polvo, Datos.
- Terraformación: + Helio-3, + Biomasa.

### Legitimidad (transversal)
No se compra. Se gana defendiendo, cumpliendo tratados, estabilidad. Se pierde con guerras injustas, hambrunas, represión, terraformación agresiva.

### Sistema de Ruina
Cada provincia tiene índice de tensión. Sube por impuestos altos, falta de comida, guerras largas, diferencias culturales, cambios climáticos bruscos. Al cruzar el umbral: revuelta, secesión o golpe. Sistémico, no scriptado.

### Recolección de recursos (estilo RA2 / Generals)
1. Recolector sale del Cuartel General o de la Refinería.
2. Va al recurso más cercano (mina, bosque, campo).
3. Recolecta durante X segundos.
4. Vuelve a la Refinería.
5. Deposita. Repite.

| Facción | Recolector | Particularidad |
|---|---|---|
| Liga | Carreta | Lenta, capacidad alta |
| Imperio | Buey | Muy lento, gratis |
| Estepa | Jinete | Rápido, capacidad baja |
| Helios | Vagoneta | Media, puede defender |

Recolectores mejorables: con tecnología, aumentan capacidad o velocidad. Y son matables. Si el enemigo te los destruye, tu economía se hunde.

## 9. Combate

### Núcleo histórico (Tierra)
- Formaciones reales: cuña, línea, columna, cuadrado. La carga de caballería en cuña rompe una línea de infantería. La infantería en cuadrado para la carga.
- Moral: unidades que ven morir a las de al lado huyen. No mueren, huyen. Se recuperan en base.
- Asedios: murallas con secciones destruibles. Torres que caen. Arietes. Escaleras. Duran, se deciden por desgaste y por cortar suministros.
- Contraataques de flanco: rutas fuera del mapa (bosques, pasos de montaña) que aparecen en minimapa pero no en pantalla.
- Terreno importa: altura da bonus de alcance y visión. Barro ralentiza. Bosque oculta. Río divide.

### Capa moderna (eras 7-8)
- Blindaje direccional: frontal fuerte, lateral medio, trasero débil.
- Cobertura destructible: muros, contenedores, ruinas. Se destruyen.
- Supresión: infantería bajo fuego pesado se agacha, dispara peor, se mueve lento.
- Munición limitada en élite: misiles AT no infinitos. Recarga en vehículo de suministro o base.
- Humo real: bloquea línea de visión y de disparo.
- Niebla contestada: drones señuelo aparecen como unidades reales hasta que disparas o te acercas.
- Superarmas como eventos: el ataque orbital no es un botón con cooldown. Es un dron lento que cruza el mapa entero. Hay que defenderlo o interceptarlo.

### Capa ambiental (todas las eras)
- Clima temporal: tormentas, sequías, ventiscas, crecidas. Afectan movimiento, visión, suministros. Pasan.
- Ciclo día/noche: de noche solo ves por antorchas, hogueras o sensores, según la era.
- Colapso en cadena: destruyes un nodo estructural y todo lo que cuelga cae. Permanente. Táctico. Aplicable a asedios, minas, barcos, murallas y edificios.

### Capa marciana (eras 9-10)
- Descompresión en cadena: edificios conectados por esclusas presurizadas. Destruyes un conector, todo lo que cuelga se despresuriza. Unidades mueren en 20 segundos.
- Ciclo marciano: día/noche de 24h39m comprimido. Solar de día, baterías o nuclear de noche.
- Tormenta de polvo global: cada cierto tiempo, la solar cae al 10% durante 3-4 minutos.
- Terraformación en vivo: aparecen ríos y lagos reales que se pueden cruzar, bloquear, defender. El mapa cambia bajo tus pies.
- Mantenimiento y desgaste: las unidades acumulan desgaste. Sin taller, pierden velocidad, luego blindaje, luego se averían.

## 10. Construcción de bases (RA2 / Generals)

### Principios
1. Cada edificio es individual. No hay zonas de construcción ni plots. Colocas cada edificio donde quieras, con espacio libre entre ellos.
2. El edificio se construye desde el sidebar. Seleccionas el edificio, aparece un fantasma en el mapa, lo colocas, y empieza la construcción.
3. La construcción es progresiva. El edificio aparece con andamios y se completa con el tiempo. No es instantáneo.
4. Los edificios definen territorio. Cada edificio proyecta un radio de control que expande tu base, revela mapa, y permite construir más lejos.
5. Todo edificio es destruible por secciones. Aplicable al colapso en cadena.
6. El sidebar es la interfaz principal. Toda la construcción, producción e investigación sale de ahí.

### Categorías de edificios

| Categoría | Función | Ejemplos |
|---|---|---|
| Cuartel General | Centro de la base. Si cae, pierdes. | Town Center, Command Center, Nexus |
| Producción | Unidades. | Barracks, Factory, Airfield, Shipyard |
| Economía | Recursos. | Farm, Refinery, Supply Center, Power Plant |
| Investigación | Tecnología. | Academy, Lab, War Factory |
| Defensa | Torretas y muros. | Wall, Turret, AA Gun, Bunker |
| Especial | Superarmas y únicos. | Superweapon, Radar, Temple |
| Soporte | Reparación, suministros. | Repair Pad, Supply Depot |

### Construcción por era

| Era | Estilo visual | Mecánica nueva |
|---|---|---|
| Piedra | Cabañas, empalizadas, hogueras | Nada. Solo recolección. |
| Bronce | Adobe, murallas de piedra | Muros y puertas. |
| Clásica | Mármol, columnas, foros | Acueductos (extienden territorio). |
| Medieval | Castillos, torres, murallas gruesas | Murallas con secciones. |
| Pólvora | Fuertes, baluartes, polvorines | Baluartes con cañones. |
| Imperial | Ferrocarriles, estaciones, colonias | Vías férreas como rutas de suministro. |
| Industrial | Fábricas, chimeneas, tendido eléctrico | Energía como recurso construible. |
| Moderna | Hormigón, búnkeres, helipuertos | Blindaje direccional en edificios. |

### Nodos estructurales (colapso en cadena)
Los edificios no son bloques aislados. Tienen nodos estructurales:
- Cuartel General: nodo central. Si cae, toda la base pierde bonus.
- Refinería: nodo económico. Si cae, los recolectores no depositan.
- Fábrica: nodo de producción. Si cae, no produces unidades pesadas.
- Torre de energía: nodo de energía. Si cae, las defensas se apagan.

Destruir un nodo no solo quita ese edificio. Colapsa todo lo que dependa de él.

### Territorio y niebla
- Cada edificio proyecta un radio de control.
- Dentro del radio: visión completa, sin niebla.
- Fuera: niebla de guerra.
- La niebla se expande al construir más edificios hacia adelante.
- Los exploradores revelan territorio sin construir.

No puedes construir en cualquier lugar. Tienes que expandir territorio con edificios o con exploradores.

### Defensas
- Muros: se construyen por segmentos. Se destruyen por secciones.
- Torretas: antitanque, antiaérea, antipersona. Se construyen en el campo, no solo en base.
- Búnkeres: guarecen infantería. Aumentan su alcance y defensa.
- Trampas: minas, fosos, alambre. Baratas, útiles, tácticas.
- Superarmas: construibles en eras avanzadas. Ocupan mucho espacio, tardan mucho, son visibles y atacables.

## 11. Unidades

Necesito que diseñes, por era y por facción, una lista de unidades con: nombre; coste (por recurso); tiempo de construcción; población que ocupa; rol (infantería, caballería, asedio, naval, aire, apoyo); stats (vida, ataque, defensa, velocidad, alcance, visión); counters (a qué unidad vence y a cuál teme); habilidad especial si la tiene; requisitos de construcción (edificio, era, tecnología).

Empieza por la era Medieval con las 4 facciones. 8-10 unidades por facción. Es el prototipo.

## 12. Edificios

Necesito que diseñes, por era y por facción, una lista de edificios con: nombre; coste; tiempo de construcción; función (producción, investigación, defensa, economía, especial); requisitos; puntos débiles estructurales (para el colapso en cadena); radio de control (para territorio).

Empieza por la era Medieval. 10-12 edificios por facción.

## 13. Árbol tecnológico

Necesito un árbol por facción y por era, con: tecnologías desbloqueables; coste en conocimiento; tiempo de investigación; efectos; requisitos previos; tecnologías exclusivas de facción.

Empieza por la era Medieval.

## 14. Mapas

Necesito que diseñes:
- Tipos de mapa: desierto, bosque, montaña, costa, ciudad, marciano (Marte).
- Tamaños: pequeño (1v1), mediano (2v2), grande (4v4), campaña.
- Puntos de control: cantidad, distribución, recursos asociados.
- Zonas de expansión: lugares donde se puede construir la segunda base.
- Terreno: altura, barro, bosque, río, camino.
- Estructuras neutrales: aldeas, ruinas, torres capturables.
- Zonas de emboscada: rutas fuera del mapa que conectan puntos.
- Puntos de interés: reliquias, tecnologías, recursos raros.

Empieza por un mapa Medieval pequeño 1v1. Descríbelo con precisión: coordenadas, distribución, recursos, zonas de expansión, rutas.

## 15. Misiones de campaña

### Campaña 1 — Tierra (8 eras, 4-5 misiones por era = 32-40 misiones)
Ejemplos por era:
- Piedra: "El Primer Fuego". Sobrevive el primer invierno con 50 aldeanos. Sin murallas.
- Bronce: "La Muralla". Defiende una ciudad en construcción de 3 oleadas. Sin cuarteles.
- Clásica: "La Ruta de la Seda". Controla 6 nodos comerciales sin declarar guerra.
- Medieval: "El Paso de Montaña". Emboscada con caballería ligera a un ejército pesado.
- Pólvora: "El Fuerte". Asedio con artillería y minas. Sin fábricas.
- Imperial: "El Ferrocarril". Conecta dos provincias antes de que se rebelen. Solo vías y estaciones.
- Industrial: "Revolución de Vapor". Industrialízate antes de que tus provincias se rebelen.
- Moderna: "Zona Gris". No puedes disparar primero. Objetivos secundarios si provocas al enemigo.

### Puente — "El Lanzamiento"
Misión única. Construyes la nave, eliges tripulación, eliges carga. Decisiones que afectan a Marte:
- ¿Colonos o científicos?
- ¿Armas o terraformadores?
- ¿Líder militar o ingeniero?

### Campaña 2 — Marte (2 eras, 6-8 misiones por era = 12-16 misiones)
Ejemplos:
- Colonización: "Primer Sol". Sobrevive 10 minutos con energía limitada. No puedes construir nada nuevo.
- Colonización: "El Acuífero". Dos facciones quieren el mismo hielo. Negocia, sabotea o invade.
- Colonización: "Tormenta Global". Defensa pura. Tu ejército está fuera de la base. Aguanta. Solo reparar.
- Terraformación: "La Falla". Destruye un conector y mata una base entera desde dentro.
- Terraformación: "El Río". Terraforma una zona para crear un río que bloquea al enemigo.
- Terraformación: "Independencia". Corta suministros con la Tierra.

Empieza por las 5 misiones de la era Medieval. Para cada una: objetivo principal, objetivos secundarios, mapa, enemigos, restricciones de construcción, recompensas, diálogo.

## 16. Mapa de conquista mundial

Estilo Rise of Nations. Necesito: provincias (cantidad, distribución, recursos, capitales); conexiones (rutas terrestres, marítimas, aéreas según era); movimiento (ejércitos que se mueven entre provincias); batallas (cuándo se resuelven en mapa táctico y cuándo en automático); diplomacia (alianzas, tratados, guerras); tensión (índice por provincia); límite de edificios (cada provincia tiene un límite según su riqueza); eventos (hambrunas, revueltas, descubrimientos); condiciones de victoria (conquista, ciencia, diplomacia, cultura, economía).

Empieza por el mapa de la era Medieval. 20-30 provincias.

## 17. Mapa de conquista marciano

Hereda del terrestre, pero con: soporte vital (cada provincia consume oxígeno, agua, energía); descompresión (provincias conectadas por túneles; si cortas un túnel, la provincia se despresuriza); terraformación (cambiar el terreno de una provincia permanentemente); clima (tormentas globales que afectan a todo el mapa); independencia (cortar suministros con la Tierra); límite de edificios (según su soporte vital).

Empieza por el mapa de la era Colonización. 15-20 provincias.

## 18. UI táctil

### Sidebar de construcción (corazón del juego)
- Barra inferior con pestañas: Edificios / Unidades / Defensas / Investigación.
- Al tocar una pestaña, se despliega una rejilla de iconos grandes (64x64 mínimo).
- Al tocar un icono, el juego entra en modo colocación: aparece un fantasma en el mapa que sigues con el dedo.
- Al soltar, se coloca y empieza la construcción.
- Cola de producción: cada edificio tiene su cola. Se ve en la parte inferior.
- El sidebar se puede colapsar para ver más mapa.

### Selección y órdenes
- Doble toque = todas las unidades del mismo tipo en pantalla.
- Mantener pulsado = menú radial (mover, atacar, hackear, cubrir).
- Arrastrar = mover. Arrastrar sobre enemigo = atacar.
- Toca y mantén pulsado el destino = 3 puntos de ruta.
- Formaciones: botón único que cicla: línea → cuña → columna → dispersa.
- Habilidades: máximo 3 botones grandes en esquina inferior derecha.
- Cámara: un dedo arrastra el mapa. Dos dedos hacen zoom.
- Pausa táctica: pausar, dar órdenes, reanudar.
- Minimapa: capas conmutables (política, recursos, tensión, cultura, clima).
- Alertas: jerárquicas. Una sola notificación para "base 3 sin oxígeno", no diez.
- Rutas de suministro: dibujadas con el dedo.
- Gestión de provincias: pestañas.

Regla de oro: si una orden necesita más de 2 toques, está mal diseñada.

## 19. Arte y paleta

### Tierra por era
- Piedra: tierra, bronce, pieles, hogueras.
- Bronce: cobre, estaño, mármol temprano, púrpura.
- Clásica: mármol, púrpura, oro, columnas.
- Medieval: piedra, madera, hierro, estandartes.
- Pólvora: acero, pólvora, humo, uniformes.
- Imperial: latón, carbón, vapor, colonial.
- Industrial: óxido, humo, lluvia ácida, neón temprano.
- Moderna: hormigón, camuflaje digital, neón cian y magenta, negro carbón.

### Marte
Rojo óxido, blanco, cian de iluminación, naranja de polvo. Interiores presurizados con luz fría. Exteriores con sol duro y sombras negras. Todo industrial, remachado, parcheado.

### Estilo
- Isométrico, legible, con desgaste visible.
- Unidades con silueta clara y rol reconocible a primera vista.
- Edificios con secciones destructibles visibles.
- Terreno con cráteres permanentes.
- Andamios visibles durante la construcción.

## 20. Código

Necesito que diseñes la arquitectura del juego:
- Estructura de carpetas.
- Módulos: unidades, edificios, construcción, economía, combate, clima, colapso, terraformación, IA, mapa de conquista, misiones, UI.
- Patrones: ECS o componentes, máquina de estados, eventos.
- Datos: unidades, edificios, tecnologías y misiones en archivos de datos (JSON, YAML) separados del código.
- Guardado: partidas guardables en cualquier momento, con estado completo.
- IA: scripted pero agresiva. Ataca, expande, defiende, construye. Con personalidad por facción.
- Rendimiento: object pooling, LOD, culling, pathfinding jerárquico.
- Modding: si es posible, datos externos editables.

Empieza por la arquitectura general y el módulo de combate y construcción.

## 21. Plan de producción

### Fase 1 — Prototipo (2-3 meses)
- Un mapa, dos facciones.
- Una era: Medieval. Formaciones, moral, asedio simple.
- Construcción de bases completa: sidebar, colocación, territorio, recolectores, nodos estructurales.
- Una mecánica ambiental: tormenta.
- IA simple que ataca y construye.
- Objetivo: que sea divertido en 10 minutos.

### Fase 2 — Vertical slice (3-4 meses)
- Tres eras: Piedra, Medieval, Industrial.
- Cuatro facciones con identidad clara.
- Sistema de ruina simplificado.
- Una misión de campaña completa.
- Objetivo: que se sienta como un RTS de verdad.

### Fase 3 — Campaña Tierra (6-9 meses)
- Ocho eras completas.
- Mapa de conquista mundial.
- Campaña persistente.
- Objetivo: que lo juegues durante meses.

### Fase 4 — Puente y Campaña Marte (4-6 meses)
- Misión de lanzamiento.
- Mapa marciano.
- Dos eras: Colonización y Terraformación.
- Descompresión en cadena.
- Objetivo: cerrar el arco.

### Fase 5 — Pulido
- Balance, UI, rendimiento.
- Multijugador si quieres.
- Editor de mapas si puedes.

> Nota: el director decidió después que el multijugador **sí** va, y desde el núcleo (ver `docs/00_plan_maestro.md`).

## 22. Cómo quiero que trabajes

1. Pregunta antes de asumir. Si algo no está claro, pregunta.
2. Propón alternativas. Si ves una solución mejor, dila.
3. Justifica decisiones. No solo qué, también por qué.
4. Trabaja por fases. No avances sin mi confirmación.
5. Sé concreto. Números, nombres, coordenadas, stats.
6. Piensa en móvil. Cada decisión debe tener en cuenta el táctil.
7. Respeta los pilares. Si algo los rompe, no lo hagas.
8. Documenta. Cada decisión debe quedar escrita.

## 23. Primera tarea

Empieza por la Fase 1 — Prototipo. Necesito que me entregues:

1. Elección de motor con justificación (Godot 4, Unity o propio).
2. Arquitectura general del prototipo, con módulo de combate y construcción.
3. Sistema de construcción de bases completo:
   - Sidebar táctil con pestañas.
   - Modo colocación con fantasma.
   - Territorio y radio de control.
   - Recolectores y refinerías.
   - Nodos estructurales y colapso en cadena.
   - Defensas: muros, torretas, búnkeres.
4. Diseño de la era Medieval con las 4 facciones:
   - 8-10 unidades por facción con stats completos.
   - 10-12 edificios por facción.
   - Árbol tecnológico.
5. Diseño de un mapa Medieval 1v1 con coordenadas, recursos, zonas de expansión, rutas.
6. Diseño de la mecánica de tormenta con números concretos.
7. Wireframe del sidebar táctil y de la UI de combate.
8. Plan de implementación semana a semana para 3 meses.

Cuando termines, espera mi confirmación antes de avanzar a la Fase 2.

---

Fin del prompt maestro.
