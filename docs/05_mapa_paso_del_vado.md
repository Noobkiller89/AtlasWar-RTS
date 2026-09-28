# Mapa Medieval 1v1: Paso del Vado

> Primera Tarea, entregable 5. Datos: `data/mapas/paso_del_vado.json`. Imagen generada: `generado/paso_del_vado.svg`.

![Paso del Vado](capturas/paso_del_vado.png)

## Ficha
- **Tamaño:** 128 × 128 casillas (pequeño, 1v1). Partida objetivo: 15-20 min.
- **Coordenadas:** origen arriba a la izquierda; x hacia el este, y hacia el sur.
- **Simetría:** rotación de 180° respecto a (64, 64). Cada elemento en (x, y) tiene su gemelo en (128−x, 128−y). Hay un test que comprueba que la distancia de J1 a J2 es igual a la de J2 a J1.
- **Idea:** un río en diagonal parte el mapa. Hay **tres cruces**:
  - Un puente central **destructible** que pasa por una isla con reliquia.
  - Dos vados lentos en los extremos.
  - Controlar o derribar el puente cambia la partida (colapso permanente).

## Terreno
| Elemento | Posición | Efecto |
|---|---|---|
| Río Atlas | Recorrido (0,6)→(18,20)→(34,38)→(50,48)→(64,64)→(78,80)→(94,90)→(110,108)→(128,122), ancho 4 | Intransitable. Nivel 0 |
| Orillas de barro | 5 casillas a cada lado del río | Velocidad ×0,6 (montadas ×0,54), sin carga |
| Puente de Piedra | Dos mitades: (57,71)→(62,66) y (66,62)→(71,57), ancho 3 | Camino. Cada mitad tiene 3 pilares de 1500 de vida; si caen los 3, esa mitad **se derrumba para siempre** |
| Isla de la Ermita | (64,64), radio 3,5 | Nivel 1 (a la altura de las orillas). Solo se llega por el puente |
| Vado del Norte / Vado del Sur | (34,38) / (94,90), radio 3 | Velocidad ×0,5, −2 de defensa. En tormenta ×0,3 (crecida) |
| Colina del Cuervo (×2) | (48,84) / (80,44), radio 7 | Nivel 2: +15 % de daño, +1 de alcance, +2 de visión |
| Loma del Vigía (×2) | (26,50) / (102,78), radio 4 | Nivel 2, domina el vado propio |
| Bosque del Oeste / del Este | Franja x=4 (y 58→124) / x=124 (y 4→70), ancho 8 | Madera abundante; oculta; frena |
| Bosque Negro (×2) | (12,30) / (116,98), radio 8 | Tapa la boca de las sendas de emboscada |
| Bosquetes | Soto de los Ciervos (42,114)/(86,14); Arboleda del Molino (36,58)/(92,70) | Cobertura y madera cercana |
| Calzada del Puente | (24,104)→(40,88)→(58,70) y su gemela | Camino ×1,25 hacia el puente |
| Camino del Vado | (24,104)→(20,72)→(28,48)→(34,40) y su gemelo | Camino hacia el vado propio |

## Bases iniciales
| Jugador | Cuartel General | Recursos de la base |
|---|---|---|
| J1 Suroeste | (24,104) | Zarzal (16,96) 900 C · Ciervos del Soto (40,110) 400 C · Mina (32,118) 1500 O · Cantera Gris (12,112) 1200 P · Veta (36,96) 1000 H · Bosque del Oeste |
| J2 Noreste | (104,24) | Gemelos en (112,32), (88,18), (96,10), (116,16), (92,32) · Bosque del Este |

Los recursos de la base aguantan unos 8-10 minutos con 4-5 recolectores: después **hay que expandirse** (pilar de economía de riesgo).

## Zonas de expansión (3 por jugador)
| Zona (J1 / J2) | Centro | Recursos | Riesgo |
|---|---|---|---|
| **Robledal** | (18,64) / (110,64) | Oro 2000 (14,66), Hierro 1500 (24,62), bosque | Bajo, pero está junto a la boca de la senda de emboscada |
| **Colina del Cuervo** | (48,86) / (80,42) | Oro rico 2500 (54,90), Piedra 1500 (42,92) | Alto: domina la Calzada del Puente y se ve desde la isla |
| **Molino Viejo** | (24,44) / (104,84) | Huertos 600 C (24,42) y la Aldea del Molino | Muy alto: junto al vado propio, por donde entra el enemigo |

**Recurso central:** Hierro de la Isla, 800 en (64,64). Pequeño pero disputado.

## Estructuras neutrales capturables
| Estructura | J1 / J2 | Captura | Beneficio |
|---|---|---|---|
| Atalaya del Vado | (28,40) / (100,88) | Unidades a 4 casillas sin enemigos durante 15 s | Torre (ataque 8, alcance 8) y radio de control 10 junto al vado |
| Aldea del Molino | (20,46) / (108,82) | 5 casillas, 20 s | +1 de comida/s y +5 de población máxima |
| **Ermita de la Isla** | (64,64) | 3 casillas, 20 s | **Reliquia:** +1 de Conocimiento/s y +10 de moral máxima en radio 12 |

## Sendas de emboscada (rutas fuera del mapa)
| Senda | Entrada → salida | Tránsito | Detalle |
|---|---|---|---|
| Senda del Bosque Negro | (8,40) lado J1 → (40,8) lado J2 | Infantería 40 s, montadas 25 s, asedio no | Capacidad 20 de población. Rodea la esquina noroeste |
| Senda de la Hondonada | (120,88) lado J2 → (88,120) lado J1 | Igual | Rodea la esquina sureste |

- Las unidades en tránsito **desaparecen de la pantalla** y el dueño las ve como un punto discontinuo en el minimapa (brief: "aparecen en minimapa pero no en pantalla").
- El rival las detecta si tiene una unidad o edificio a 12 casillas de la salida (el Estradiote a 15).
- En tormenta, la Estepa tarda un 30 % menos.

## Rutas y ritmo esperados
- **Distancia a pie de Cuartel General a Cuartel General:** unas 120 casillas por el puente (≈ 2 min de infantería) y unas 150 por un vado (≈ 2,5 min + barro).
- **Min 0-4 (escaramuza):** exploradores a los vados; primeros acosos a los recolectores con caballería ligera.
- **Min 4-10 (choque medio):** lucha por la Colina del Cuervo y la isla. Balizas y torres en las expansiones. Primera tormenta a partir del minuto 5.
- **Min 10-20 (final):** asedio a la base o **derribar el puente** para obligar al enemigo a cruzar por los vados defendidos, o emboscada desde la senda contra su expansión.

## Por qué está hecho así
- Los **tres cruces** crean decisiones claras y un punto de colapso permanente (el puente), pilar de destrucción visible.
- Las expansiones escalonadas en riesgo (Robledal, Cuervo, Molino) cumplen el pilar de economía de riesgo.
- Las sendas conectan cada lado con la **retaguardia** del rival (su Robledal), no con su base. Emboscar expansiones es tácticamente útil sin ser un atajo para ganar.
