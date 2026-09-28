# Mecánica de tormenta (era Medieval)

> Primera Tarea, entregable 6. Datos: `data/reglas/tormenta.json`. Pilar: **el clima es temporal** (la tormenta pasa; lo que destruye no vuelve).

## Modelo: celda móvil
Una tormenta no cubre todo el mapa: es una **celda de radio 30 casillas** que cruza el mapa a **0,35 casillas/s** en línea recta. Entra por un borde al azar (RNG determinista de la partida) y pasa a menos de 20 casillas del centro. Así la tormenta es **táctica**: la ves venir, decides si meterte dentro o apartarte.

### Cuándo
- **La primera no antes del minuto 5.** Después, una cada **4-6 min** desde que termina la anterior. En una escaramuza de 20 min salen **2-3 tormentas**.
- Solo una activa a la vez.

### Fases
| Fase | Duración | Intensidad | Qué pasa |
|---|---|---|---|
| Aviso | 30 s | 0 | El cielo se oscurece y hay viento. El minimapa muestra la celda y su flecha de avance **a todos**. Liga: 15 s antes (Almanaque); con Tablas astronómicas, 30 s más y trayectoria exacta. Estepa con Presagio del cielo: 30 s antes |
| Frente | 15 s | 50 % | Efectos a la mitad |
| Pico | 60-90 s | 100 % | Efectos completos, rayos y crecida de los vados |
| Disipación | 20 s | 50 % | Efectos a la mitad |

Duración total de efectos: **95-125 s** por tormenta.

## Efectos dentro de la celda (en el pico)
| Efecto | Valor | Consecuencia táctica |
|---|---|---|
| Visión | ×0,5 (mínimo 3 casillas) | Se pierde la vista a distancia: más emboscadas |
| Daño a distancia | ×0,6 | Los tiradores rinden peor. Buen momento para cargar |
| Alcance a distancia | −2 casillas | Las torres y los arqueros cubren menos |
| Velocidad | ×0,85 | Todo va más lento (salvo el Jinete de Tormenta) |
| Recolección | ×0,75 | La economía de la zona se resiente |
| Construcción | ×0,8 | Las obras avanzan más despacio |
| Moral fuera de territorio propio | −0,3/s | Un ejército lejos de casa se desgasta |
| Fuego | Desactivado | Sin flechas incendiarias ni incendios nuevos |
| Caminos de tierra | Pasan a **barro** hasta 60 s después | Refuerzos más lentos |
| Vados (crecida) | Velocidad ×0,3 | Casi impracticables: el puente se vuelve decisivo |
| **Rayos** | Uno cada 8 s en la estructura más alta de la celda (torres primero): 60 de daño contundente; 15 % de incendiar madera (5/s durante 20 s) | Las torres sufren; destrucción visible. Aviso visual 1 s antes |

**Después:** la lluvia riega los campos, que dan **+10 % de comida durante 2 min**.

## Cada facción ante la tormenta
| Facción | Regla | Uso |
|---|---|---|
| **Orden de la Estepa** | Ocultación: una unidad que no ataca en 3 s es invisible salvo a 4 casillas. Primer golpe desde la ocultación: ×1,5 de daño y −15 de moral. **Jinete de Tormenta:** velocidad 2,2, sin penalización de visión, ×2 y −20 de moral. Tótem: +50 % de Conocimiento. Sendas −30 % de tiempo | **Su momento:** atacar dentro de la tormenta |
| **Liga de Ciudades** | Aviso 15 s antes (Almanaque). Con Tablas astronómicas, +30 s y trayectoria exacta | Recolocar tiradores y cerrar puertas con antelación. Semilla del Control del clima (eras 7-8) |
| **Imperio del Sol** | Suministro fuera de territorio se pierde un 50 % más rápido | Replegarse y aguantar tras los muros |
| **Compañía Helios** | Seguro: recupera en oro el 50 % del coste de reparar los daños de los rayos | Seguir produciendo; proteger los campos |

## Números clave de un vistazo
```
Celda: radio 30 · 0,35 casillas/s · primera ≥ 5:00 · intervalo 4-6 min
Aviso 30 s → Frente 15 s (50 %) → Pico 60-90 s (100 %) → Disipación 20 s (50 %)
Visión ×0,5 · Distancia ×0,6 y −2 alcance · Velocidad ×0,85 · Recolección ×0,75
Rayo cada 8 s: 60 de daño · Vados ×0,3 · Caminos → barro (+60 s) · Campos +10 % durante 2 min
Estepa: invisible tras 3 s sin atacar (detectada a 4) · emboscada ×1,5 · Jinete de Tormenta 2,2
```

## Interfaz
- **Minimapa, capa Clima:** celda con borde discontinuo y flecha de avance. Contador del tiempo que falta para el pico.
- **Alerta agrupada:** "Tormenta desde el noroeste: pico en 0:45". Una sola notificación por tormenta.
- **Vista:** oscurece la luz, lluvia en partículas **solo dentro de la celda** (barata: un sistema de partículas que sigue a la cámara, recortado al radio) y destellos de rayo con retumbe.

## Implementación (simulación)
- `sim/weather`: la celda es una entidad con posición en punto fijo, fase y temporizador. Los rayos eligen objetivo con el RNG de la partida (determinista).
- Los efectos se aplican **leyendo la intensidad en la casilla**: `intensidad(x,y) = fase × (dentro de la celda ? 1 : 0)`, sin degradado para que sea legible.
- Los sistemas de movimiento, visión, combate, economía y construcción consultan `weather.factor(casilla, efecto)`.
