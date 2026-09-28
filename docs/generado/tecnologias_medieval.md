# Árbol tecnológico de la era Medieval

> GENERADO por `tools/gen_docs.py` desde `data/medieval/tecnologias.json`. No editar a mano.

## Comunes a todas las facciones

| Tecnología | Edificio | Est. | Coste | Tiempo | Requiere | Efecto |
|---|---|---|---|---|---|---|
| **Estadio II: Castillo** | cg | 1 | 150Con 400C 200O | 90s | — | Desbloquea unidades, edificios y tecnologías de estadio II. Requiere 2 edificios distintos además del Cuartel General. |
| **Estadio III: Corona** | cg | 2 | 350Con 800C 400O 150H | 120s | estadio_2 | Desbloquea asedio pesado y las tecnologías finales. |
| **Cartografía** | cg | 1 | 80Con | 40s | — | +2 de visión a todas las unidades; Balizas con +2 de radio. |
| **Yugo reforzado** | almacen | 1 | 60Con | 30s | — | Recolectores +20% de capacidad. |
| **Ruedas herradas** | almacen | 1 | 80Con | 40s | — | Recolectores +15% de velocidad. |
| **Carros de gran carga** | almacen | 2 | 150Con | 60s | yugo_reforzado | Recolectores +30% de capacidad y +30 de vida. |
| **Minería profunda** | almacen | 2 | 100Con | 45s | — | Minas y canteras +15% de ritmo de recolección. |
| **Collar de caballo** | campo | 1 | 70Con | 35s | — | Campos +20%. |
| **Rotación trienal** | campo | 2 | 150Con | 60s | collar_de_caballo | Campos +25% adicional. |
| **Cota de malla** | herreria | 1 | 80Con 50H | 40s | — | Infantería +1 defensa. |
| **Armadura de placas** | herreria | 3 | 180Con 100H | 70s | cota_de_malla | Infantería +1 defensa (total +2). Visible: placas brillantes. |
| **Barda** | herreria | 2 | 100Con 60H | 45s | — | Caballería +1 defensa. |
| **Flechas punzantes** | herreria | 1 | 80Con | 40s | — | Tiradores +1 ataque. |
| **Acero templado** | herreria | 2 | 120Con 60H | 50s | — | Cuerpo a cuerpo +1 ataque. |
| **Instrucción en formación** | cuartel | 1 | 100Con | 45s | — | Cambio de formación en 1,5 s (antes 3). Cuadrado se mueve a 0,5. |
| **Estandartes** | cuartel | 2 | 120Con | 50s | — | Moral se recupera +50% y se huye a 15 (antes 20). |
| **Arco compuesto** | cuartel | 2 | 160Con | 60s | flechas_punzantes | Tiradores +1 alcance. |
| **Estribos** | establo | 2 | 120Con | 50s | — | Caballería +10% velocidad; carga +3. |
| **Ingeniería de asedio** | taller | 3 | 180Con | 70s | — | Asedio +20% vida y +1 alcance. |
| **Contrapeso** | taller | 3 | 200Con | 80s | — | Asedio dispara un 15% más rápido. |
| **Mampostería** | saber | 2 | 100Con 100P | 50s | — | Edificios +15% vida. |
| **Arquitectura** | saber | 3 | 150Con | 60s | mamposteria | Secciones de soporte +30%: el colapso en cadena cuesta más. |
| **Matacanes** | saber | 2 | 140Con | 60s | — | Torres +2 ataque y disparan a pie de muro. |

## Exclusivas: Imperio del Sol

| Tecnología | Edificio | Est. | Coste | Tiempo | Requiere | Efecto |
|---|---|---|---|---|---|---|
| **Raciones de campaña** | almacen | 1 | 90Con | 40s | — | El Suministro dura +50% fuera de territorio. |
| **Caminos imperiales** | saber | 2 | 150Con 100P | 60s | — | En territorio propio, caminos +15%; Carreta aprovisiona en radio 9. |
| **Testudo mejorado** | cuartel | 2 | 110Con | 45s | — | Testudo dura 12 s. |
| **Murallas dobles** | saber | 2 | 160Con 150P | 70s | — | Permite murallas de dos filas: la interior solo recibe daño si cae la exterior. |

## Exclusivas: Orden de la Estepa

| Tecnología | Edificio | Est. | Coste | Tiempo | Requiere | Efecto |
|---|---|---|---|---|---|---|
| **Caballos de la estepa** | establo | 2 | 130Con | 50s | — | Toda unidad montada (también recolectores) +10% velocidad. |
| **Presagio del cielo** | saber | 1 | 90Con | 40s | — | Ve la tormenta 30 s antes; se oculta tras 2 s sin atacar (antes 3). |
| **Tributo** | saber | 2 | 140Con | 60s | — | Saqueo 50% (antes 30%). |
| **Arco recurvo** | establo | 2 | 150Con | 60s | — | Arquero a Caballo +1 alcance; dispara en movimiento con -15% (antes -30%). |

## Exclusivas: Liga de Ciudades

| Tecnología | Edificio | Est. | Coste | Tiempo | Requiere | Efecto |
|---|---|---|---|---|---|---|
| **Tablas astronómicas** | saber | 1 | 90Con | 40s | — | Ve la tormenta 30 s antes y su trayectoria exacta. Semilla del Control del clima. |
| **Banca** | almacen | 2 | 140Con | 60s | — | Cada Mercado genera 0,1 oro/s. |
| **Contratos largos** | establo | 2 | 130Con | 50s | — | Condotieros: moral máxima 90 y mantenimiento -50%. |
| **Picas largas** | cuartel | 2 | 120Con | 50s | — | Piqueros +0,5 alcance y +20% de carga reflejada. |

## Exclusivas: Compañía Helios

| Tecnología | Edificio | Est. | Coste | Tiempo | Requiere | Efecto |
|---|---|---|---|---|---|---|
| **Cadena de montaje** | saber | 2 | 150Con | 60s | — | Lotes un 10% más rápidos. |
| **Dividendos** | cg | 1 | 90Con | 40s | — | El Dividendo da +15 de Legitimidad (antes +10). |
| **Pólvora refinada** | herreria | 3 | 170Con 80H | 70s | — | Reventón de Bombarda 3% (antes 10%). |
| **Módulos estándar** | taller | 2 | 140Con | 60s | — | Fábricas modulares +15% por módulo (antes +10%). |
| **Contratos de leva** | cuartel | 2 | 120Con | 50s | — | Lotes de 8 unidades (antes 5). |
