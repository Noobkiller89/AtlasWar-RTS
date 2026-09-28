# Atlas War

RTS histórico para Android: de la Edad de Piedra a la terraformación de Marte. Godot 4.7 · multijugador lockstep · arte procedural.

## Documentación
| Documento | Contenido |
|---|---|
| [Brief maestro v2](docs/brief_maestro_v2.md) | Visión y requisitos del director |
| [00 · Plan maestro](docs/00_plan_maestro.md) | Decisiones y hoja de ruta completa |
| [01 · Fase 0.1](docs/01_fase_0_1.md) | Núcleo jugable (en curso) |
| [02 · Construcción de bases](docs/02_construccion_bases.md) | Sidebar, territorio, recolectores, nodos, defensas |
| [03 · Motor y arquitectura](docs/03_motor_y_arquitectura.md) | Godot 4, módulos de combate y construcción |
| [04 · Era Medieval](docs/04_era_medieval.md) | 4 facciones, unidades, edificios, tecnologías |
| [05 · Mapa Paso del Vado](docs/05_mapa_paso_del_vado.md) | Mapa 1v1 con coordenadas |
| [06 · Tormenta](docs/06_tormenta.md) | Clima con números |
| [07 · UI táctil](docs/07_ui_tactil.md) | Wireframes y gestos |
| [08 · Plan 12 semanas](docs/08_plan_12_semanas.md) | Implementación de la Fase 1 |
| [Tablas generadas](docs/generado/) | Unidades, edificios, tecnologías, enfrentamientos (desde `data/`) |

## Desarrollo
- Tests: `godot --headless --path . -s tests/run_tests.gd`
- Regenerar tablas y mapa: `python3 tools/gen_docs.py` · Wireframes: `python3 tools/wireframes.py`
- APK: cada push genera `atlaswar-apk-*` en la pestaña *Actions* de GitHub.
