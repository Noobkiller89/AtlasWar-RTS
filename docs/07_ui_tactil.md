# Interfaz táctil: sidebar de construcción y UI de combate

> Primera Tarea, entregable 7. Wireframes generados con `tools/wireframes.py` (pantalla 20:9, como el Infinix Hot 40 Pro; se adapta a 16:9 y a tabletas).

## Wireframe 1: modo construcción
![Modo construcción](capturas/wf_construccion.png)

1. **Pestañas** Edificios / Unidades / Defensas / Investigación: 1 toque.
2. **Girar ⟳ y cancelar ✕** junto al fantasma.
3. **Fantasma:** sigue al dedo sobre la rejilla. Verde si es válido, rojo si no (fuera de territorio, sin separación o terreno no apto). **Al soltar se coloca** y empiezan los andamios.
4. **Obras en curso:** progreso de cada obra (una por pestaña). Tocar = centrar la cámara en la obra.
5. **Plegar la barra** para ver más mapa. Plegada deja solo las pestañas (ver wireframe 2).

**Especificación:**
- **Iconos** de 64 × 64 dp como mínimo, con nombre y coste. Si falta un recurso, el coste que falta sale en rojo. Si falta un estadio o edificio, se ve el candado 🔒 y su requisito.
- **Territorio:** al entrar en modo colocación, el territorio propio se tiñe de verde y los bordes se marcan con línea discontinua.
- **Muros:** tras tocar Muralla, se arrastra una línea recta (en pasos de 45°) y se ve el coste total en vivo.
- **Varias obras:** mantener pulsado el icono deja el modo colocación activo para poner varias seguidas.
- **Unidades:** la pestaña muestra las unidades de todos los edificios. Tocar = entrenar en el edificio libre más cercano; mantener pulsado = lote de 5. La cola se ve como círculos de progreso sobre el icono.
- **Investigación:** tecnologías disponibles agrupadas por edificio. Las bloqueadas aparecen atenuadas con su requisito.

## Wireframe 2: modo combate
![Modo combate](capturas/wf_combate.png)

1. **Grupos de la selección** por tipo (icono, cantidad, vida media). Tocar un grupo = quedarse solo con ese tipo.
2. **Formación:** un botón que cicla (ver abajo).
3. **Habilidades:** máximo 3 botones grandes (≥ 72 dp) abajo a la derecha. El anillo indica la recarga.
4. **Alertas jerárquicas:** una sola por suceso y zona ("Recolectores atacados · Robledal ×3"). Tocar = mover la cámara allí.
5. **Pausa táctica** en la barra superior.
6. **Capas del minimapa:** Política, Recursos, Clima (en la Fase 1); Tensión y Cultura llegan con la Fase 2.

## Gestos (resolución de los conflictos del brief)
El brief pide a la vez "un dedo arrastra el mapa" y "arrastrar = mover". Se resuelve según **dónde empieza** el gesto:

| Gesto | Dónde empieza | Resultado | Toques |
|---|---|---|---|
| Toque | Unidad propia | Seleccionar | 1 |
| Doble toque | Unidad propia | Todas las de ese tipo en pantalla | 1 |
| Toque | Terreno (con selección) | Mover allí en formación | 1 |
| Toque | Enemigo (con selección) | Atacar (concentrar fuego) | 1 |
| **Arrastrar** | **Desde la selección** | Mover; la dirección final del trazo fija hacia dónde miran. **Soltar sobre un enemigo = atacar** | 1 |
| **Arrastrar** | **Terreno vacío** | Mover la cámara | — |
| Pinza | Dos dedos | Zoom | — |
| Mantener pulsado | Unidad propia | **Menú radial:** mover, atacar, patrullar, cubrir (guarnecer o posición defensiva), postura, dispersar | 2 |
| Mantener pulsado | Terreno (con selección) | **Ruta de 3 puntos:** el primer punto se fija; los 2 toques siguientes añaden los otros; se ejecuta al 3.º o a los 2 s | 3* |
| Mantener + arrastrar | Terreno (sin selección) | Selección de área (círculo) | 1 |
| Toque | Edificio propio | Seleccionarlo: cola, tecnologías, punto de reunión (tocar después el terreno) | 1-2 |
| Arrastrar | Desde una carreta o convoy seleccionado, tras "Ruta" en el radial | Dibujar la ruta de suministro en bucle | 2 |

\* La ruta de 3 puntos es la única orden de 3 toques. La pidió el brief expresamente y es opcional: la versión básica (mover) cuesta 1.

### Ciclo de formaciones según la selección
El brief pide línea → cuña → columna → dispersa, pero el pilar de combate exige el **cuadrado**, y la cuña solo tiene sentido con caballería. Propuesta:
- **Solo caballería:** Línea → Cuña → Columna → Dispersa.
- **Solo infantería:** Línea → **Cuadrado** → Columna → Dispersa.
- **Mezcla:** Línea → Columna → Dispersa. La cuña o el cuadrado se aplican solo al subgrupo que pueda usarlos.

## Pausa táctica
- **Pausa:** la simulación deja de avanzar, la pantalla se desatura un 40 % y aparece un borde dorado.
- **Órdenes en pausa:** se dan con los gestos normales y se ven como **líneas fantasma**. Se ejecutan todas al reanudar.
- En un jugador, pausas ilimitadas. En multijugador, 3 pausas de hasta 60 s por jugador y partida, y las órdenes de ambos se muestran al reanudar.

## Alertas jerárquicas
- **Clave de agrupación:** (tipo de suceso, zona del mapa de 16 × 16, jugador), con una ventana de 10 s. "Recolectores atacados ×3", no 3 alertas.
- **Prioridad:**
  1. Cuartel General o nodo bajo ataque.
  2. Ataque al ejército o a los recolectores.
  3. Obra terminada, investigación terminada, tormenta.
  4. Recursos agotados.
- Máximo 3 alertas visibles. El resto se acumula en el contador "⚠ N alertas".
- Vibración corta solo para la prioridad 1.

## Medidas y accesibilidad
- Zonas táctiles de **≥ 48 dp** como mínimo, **≥ 64 dp** para los iconos de construcción y **≥ 72 dp** para las habilidades.
- La barra inferior ocupa como máximo el **25 % de la altura** desplegada y el 8 % plegada.
- Respeta las zonas seguras (muesca y barra de gestos de Android) con los márgenes del sistema.
- Texto de 14 sp como mínimo en los paneles. Colores de facción con forma distinta en el minimapa (cuadrado, triángulo, círculo, rombo) para daltonismo.
