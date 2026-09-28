# Plan de implementación: 12 semanas (Fase 1, Prototipo)

> Primera Tarea, entregable 8. Incluye lo que queda de los cimientos (Fase 0) porque la Fase 1 depende de ellos.
> **Alcance de la Fase 1 (brief §21):** un mapa (*Paso del Vado*), dos facciones (**Imperio del Sol contra Orden de la Estepa**), era Medieval, construcción de bases completa, tormenta, IA que ataca y construye. **Objetivo: que sea divertido en 10 minutos.**
> Liga y Helios ya están diseñadas en datos. Se implementan en la Fase 2 (el vertical slice pide 4 facciones).

**Por qué Imperio contra Estepa:** es el contraste más claro (fortificación y logística frente a movilidad y emboscada) y la única pareja que pone a prueba la tormenta: la Estepa la aprovecha y el Imperio la sufre.

**Cada semana acaba con un APK** que genera GitHub Actions, capturas del estado y una lista corta de cosas que probar en tu móvil.

| Sem. | Bloque | Lo que hago | Lo que pruebas tú | Criterio de salida |
|---|---|---|---|---|
| **1** | Núcleo C++ | Portar `sim/` a C++ (GDExtension) con la misma interfaz. CI compila Linux + Android arm64/armv7. Los tests comparan el hash C++ con la referencia GDScript. Validador de `data/` en CI | Que el APK nuevo abre igual | Tick < 1 ms con 200 unidades en CI. Hashes idénticos en C++ y GDScript |
| **2** | Mundo visible | Terreno 3D de *Paso del Vado* desde el JSON (alturas, río, barro, bosque, puente, vados). Cámara ortográfica con desplazamiento y zoom táctil. Recetas de arte v0 (lancero, jinete, buey, recolector, CG). Unidades con MultiMesh e interpolación | Moverte por el mapa: ¿se lee? ¿FPS? | 60 FPS en tu Infinix con 200 unidades en pantalla |
| **3** | Órdenes | Selección (toque, doble toque, área), mover arrastrando con orientación, atacar tocando, pausa táctica con órdenes fantasma, las 5 formaciones (movimiento), rutas jerárquicas para 128×128 | 10 min moviendo ejércitos: ¿algún gesto molesta? | Toda orden en ≤ 2 toques. Una orden de ruta < 2 ms |
| **4** | Combate I | Objetivos, cuerpo a cuerpo, proyectiles esquivables, matriz de daño, flancos, altura, muerte, barras de vida, cráteres permanentes. Tests de counters en la simulación | Peleas pequeñas: ¿se entiende quién gana y por qué? | El triángulo se cumple en la simulación como en `enfrentamientos_medieval.md` |
| **5** | Combate II | Carga, efectos de las formaciones (la cuña rompe la línea, el cuadrado para la carga), moral y huida, habilidades (Testudo, Carga, Disparo de Parto), UI de combate (grupos, formación, 3 habilidades) | Probar cuadrado contra carga y retirar a tiempo | Una carga en cuña visible rompe una línea; unidades que huyen y se reagrupan |
| **6** | Construcción I | Sidebar con pestañas, fantasma que sigue al dedo, validación en la simulación, territorio + niebla por jugador, obra con andamios, colas de producción, punto de reunión | Construir una base de 6 edificios | Colocar = 2 gestos. El territorio se ve y limita dónde construir |
| **7** | Construcción II + economía | Recolectores (Buey, Jinete Recolector) con su ciclo, Almacén, campos, minas, recursos en la barra superior, **secciones y colapso en cadena**, **nodos** (Cuartel General, Refinería, Fábrica), reparar y vender | Hacer economía y que te destrocen un almacén | Si cae la Refinería, sus recolectores se quedan sin depósito. Las secciones caen en cadena |
| **8** | Defensas y asedio | Muros por segmentos y puertas, torres y casamatas con guarnición, estacas y foso, ariete, Ingeniero, catapulta y trebuchet apuntando a secciones, **puente destructible**, estructuras neutrales, sendas de emboscada | Asaltar una base amurallada | Un asedio completo: brecha, colapso y toma |
| **9** | Facciones y tecnologías | Imperio y Estepa completos (Suministro, Saqueo, Cuartel General móvil y carro, Carro de Construcción, bueyes gratis), estadios I-III, árboles tecnológicos de ambos, mejoras visibles | Jugar con cada facción | Cada facción se juega distinto en los primeros 3 minutos |
| **10** | Tormenta + IA I | Tormenta completa (celda, fases, efectos, rayos, crecida, ocultación de la Estepa, Jinete de Tormenta, alertas, capa de clima). IA constructora (orden de construcción por facción, expansión) con primer ataque | Partida contra la IA hasta que ataque | La IA construye una base razonable y ataca antes del minuto 8 |
| **11** | IA II + red + guardado | IA con personalidad (acoso a recolectores, oleadas, defensa, micro táctico) y 3 dificultades. **Multijugador LAN 1v1** lockstep. Guardar y cargar en cualquier momento | Partida por Wi-Fi contra otra persona | 20 min en red sin desincronización. Guardar y cargar conserva el hash |
| **12** | Pulido y prueba | Rendimiento en tu móvil, alertas jerárquicas, sonido procedural básico, tutorial de 3 pasos, **torneo IA contra IA headless** para el balance, corrección de errores | **Prueba final:** partida de 10-15 min contra la IA y contra una persona | "Quiero otra partida". Cierre de la Fase 1 y espera de tu confirmación |

## Reglas del plan
- **Prioridad si algo se retrasa** (se aplaza, no se recorta del proyecto): 1) sonido, 2) trampas, 3) multijugador LAN (pasaría a la semana 1 de la Fase 2), 4) tercera dificultad de la IA. **Nunca** se aplaza: construcción, combate con formaciones y moral, colapso, tormenta ni IA básica. Son el núcleo del brief.
- **Cada semana:** tests verdes en CI, APK nuevo, capturas en `docs/capturas/` y una nota en `docs/diario.md` con lo hecho, lo pendiente y las decisiones tomadas.
- **Balance:** a partir de la semana 10, CI ejecuta 200 partidas IA contra IA por cambio en `data/`. Si una facción gana más del 60 %, falla el aviso de balance.

## Riesgos
| Riesgo | Mitigación |
|---|---|
| El port a C++ se complica (compilación para Android en CI) | Es la semana 1 a propósito. Si se atasca más de una semana, se sigue con GDScript optimizado y el port va en paralelo |
| La sensación táctil solo la puedes juzgar tú | Pruebas cortas cada semana desde la 3. Los gestos son configurables |
| El arte procedural queda pobre | La semana 2 decide el estilo con tu opinión; se prioriza la silueta legible |
| El alcance de 12 semanas es ajustado | Las reglas de prioridad de arriba. El diseño ya está cerrado en datos, así que no se pierde tiempo rediseñando |
