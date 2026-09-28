# Atlas War — reglas del proyecto

RTS histórico para Android (Godot 4). Proyecto completo: 8 eras Tierra + puente + 2 eras Marte, 8 facciones, multijugador lockstep. El usuario es director y tester; Claude hace todo el desarrollo (código, arte procedural, diseño).

## Leer primero
- `docs/brief_maestro_v2.md` — brief del director (fuente de verdad del diseño).
- `docs/00_plan_maestro.md` — decisiones y hoja de ruta.
- `docs/02_construccion_bases.md` — construcción, territorio, recolección.
- `docs/01_fase_0_1.md` — hito actual y criterios de salida.
- `data/` — fuente de verdad del diseño (JSON).

## Reglas
- Documentación y textos de juego en español.
- No avanzar de fase sin confirmación del usuario.
- `sim/` es determinista: sin floats, sin `Node`, sin física de Godot, sin `randf()`, sin depender del orden de diccionarios. Punto fijo: 1 casilla = 1024.
- Toda acción de jugador/IA/red es un comando serializado aplicado en un tick.
- Datos fuera del código; validar `data/` en CI.
- Pilares de diseño innegociables: control directo, micro, counters duros, economía de riesgo, destrucción visible, construcción de bases (RA2/Generals), ritmo, coherencia ambiental.
- Regla de UI: ninguna orden necesita más de 2 toques.
