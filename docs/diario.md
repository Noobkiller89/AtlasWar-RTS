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
