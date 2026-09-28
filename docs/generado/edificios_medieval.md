# Edificios de la era Medieval

> GENERADO por `tools/gen_docs.py` desde `data/medieval/edificios.json`. No editar a mano.

Valores finales con los modificadores de construcción de cada facción. Radio = radio de control (territorio y visión).

## Imperio del Sol

| Edificio | Categoría | Coste | Tiempo | Vida | Def | Tamaño | Radio | Nodo | Produce | Investiga |
|---|---|---|---|---|---|---|---|---|---|---|
| **Palacio del Sol** | cuartel_general | 350M 250P 100O | 120s | 2400 | 8 | 5×5 | 16 | cg | imp_buey | 3 |
| **Almacén Imperial** | economia | 150M | 30s | 1000 | 4 | 3×3 | 7 | refineria | imp_buey, imp_carreta | 5 |
| **Terraza de Cultivo** | economia | 60M | 15s | 300 | 0 | 3×3 | 4 | — | — | 2 |
| **Cuartel de Legión** | produccion | 175M | 40s | 1500 | 5 | 4×3 | 7 | — | imp_lancero, imp_legionario, imp_arquero, imp_ballestero | 4 |
| **Establo Imperial** | produccion | 200M 25O | 45s | 1500 | 5 | 4×4 | 7 | — | imp_catafracto | 1 |
| **Taller de Asedio** | produccion | 225M 50H | 55s | 1400 | 5 | 4×4 | 7 | fabrica | imp_ingeniero, imp_trebuchet | 2 |
| **Forja Imperial** | investigacion | 150M 75P | 40s | 1400 | 6 | 3×3 | 6 | — | — | 5 |
| **Archivo Imperial** | investigacion | 175M 125P | 50s | 1600 | 6 | 3×3 | 8 | — | — | 5 |
| **Muralla del Sol** | defensa | 5P /casilla | 5s | 1125 | 12 | 1×1 | 0 | — | — | 0 |
| **Torre de Vigía** | defensa | 80P 40M | 50s | 1500 | 10 | 2×2 | 10 | — | — | 0 |
| **Casamata de Piedra** | defensa | 120P 40M | 45s | 2000 | 12 | 3×3 | 6 | — | — | 0 |
| **Fortaleza del Sol** | especial | 480P 160O | 150s | 6000 | 15 | 6×6 | 20 | — | — | 0 |

| Edificio | Función | Secciones (soporte → lo que sostiene) | Punto débil |
|---|---|---|---|
| Palacio del Sol | Cuartel General: construye, genera bueyes, asciende de estadio, investiga economía. | cimientos 30% → salon, torre_mando; salon 50%; torre_mando 20% | Cimientos: solo los daña el asedio; si caen, cae todo el palacio. |
| Almacén Imperial | Refinería: depósito de todos los recursos. Genera bueyes gratis (1 cada 45 s, máx. 3). Produce Carretas de Suministro. | pilares 40% → nave; nave 60% | Pilares: si caen, la nave se hunde y el almacén deja de aceptar depósitos. |
| Terraza de Cultivo | Crea un campo de comida infinito (3×3) junto al que trabajan los bueyes. | estructura 50% → tejado; tejado 50% | — |
| Cuartel de Legión | Infantería y tiradores. | muro_carga 40% → ala_a, ala_b; ala_a 30%; ala_b 30% | Muro de carga central: al caer se desploman ambas alas. |
| Establo Imperial | Caballería pesada. | muro_carga 40% → ala_a, ala_b; ala_a 30%; ala_b 30% | — |
| Taller de Asedio | Nodo fábrica. Ingenieros y trebuchets. | muro_carga 40% → ala_a, ala_b; ala_a 30%; ala_b 30% | — |
| Forja Imperial | Mejoras de armas y armaduras. | estructura 50% → tejado; tejado 50% | — |
| Archivo Imperial | Investigación general. Genera 0,5 de Conocimiento/s. | estructura 50% → tejado; tejado 50% | — |
| Muralla del Sol | Muralla por segmentos. Con Murallas Dobles se construye en dos filas. Incluye la variante Puerta (50 piedra, 3×1). | lienzo 100% | — |
| Torre de Vigía | Torre antipersona guarnecible. | base 50% → fuste; fuste 30% → almenas; almenas 20% | Base: si cae, la torre entera se derrumba sobre lo que tenga debajo. |
| Casamata de Piedra | Búnker: 6 infantes a cubierto (+2 alcance, +3 defensa). | muros 60% → techo; techo 40% | — |
| Fortaleza del Sol | Especial: gran radio, 4 flechas, guarnición 20, recarga Suministro en radio 12. | cimiento_este 20% → homenaje, lienzo_este; cimiento_oeste 20% → homenaje, lienzo_oeste; homenaje 30%; lienzo_este 15%; lienzo_oeste 15% | Torre del homenaje sostenida por dos cimientos: tumba los dos y cae la fortaleza. |

## Orden de la Estepa

| Edificio | Categoría | Coste | Tiempo | Vida | Def | Tamaño | Radio | Nodo | Produce | Investiga |
|---|---|---|---|---|---|---|---|---|---|---|
| **Ordu del Khan** | cuartel_general | 262M 188P 75O | 120s | 1680 | 8 | 5×5 | 12 | cg | est_jinete_recolector, est_carro_construccion, est_tambor | 3 |
| **Campamento de Caza** | economia | 112M | 30s | 700 | 4 | 3×3 | 7 | refineria | — | 4 |
| **Corral** | economia | 45M | 15s | 210 | 0 | 3×3 | 4 | — | — | 2 |
| **Cuartel de Clan** | produccion | 131M | 40s | 1050 | 5 | 4×3 | 7 | — | est_guerrero, est_arquero_clan | 3 |
| **Campamento de Jinetes** | produccion | 150M 19O | 45s | 1050 | 5 | 4×4 | 7 | — | est_jinete, est_arquero_caballo, est_jinete_hierro | 3 |
| **Taller de Clan** | produccion | 169M 38H | 55s | 980 | 5 | 4×4 | 7 | fabrica | est_ariete, est_catapulta | 2 |
| **Herrería de Clan** | investigacion | 112M 56P | 40s | 980 | 6 | 3×3 | 6 | — | — | 5 |
| **Tótem del Cielo** | investigacion | 131M 94P | 50s | 1120 | 6 | 3×3 | 8 | — | est_jinete_tormenta | 4 |
| **Mercado de Botín** | economia | 131M 56P | 45s | 1260 | 5 | 4×4 | 7 | — | — | 0 |
| **Empalizada** | defensa | 4M /casilla | 5s | 630 | 12 | 1×1 | 0 | — | — | 0 |
| **Torre de Madera** | defensa | 110M | 50s | 840 | 10 | 2×2 | 10 | — | — | 0 |

| Edificio | Función | Secciones (soporte → lo que sostiene) | Punto débil |
|---|---|---|---|
| Ordu del Khan | Cuartel General sobre ruedas: se empaqueta en 10 s y se mueve (0,5). Produce jinetes recolectores, carros de construcción y tambores. | cimientos 30% → salon, torre_mando; salon 50%; torre_mando 20% | Ejes del carro: si caen, el Ordu ya no puede moverse. |
| Campamento de Caza | Refinería ligera. Empaquetable como el Ordu. | pilares 40% → nave; nave 60% | — |
| Corral | Ganado: campo de comida infinito (3×3). +25% si el recolector es Jinete. | estructura 50% → tejado; tejado 50% | — |
| Cuartel de Clan | Infantería ligera y arqueros a pie. | muro_carga 40% → ala_a, ala_b; ala_a 30%; ala_b 30% | — |
| Campamento de Jinetes | Toda la caballería. Horda: -20% de tiempo. | muro_carga 40% → ala_a, ala_b; ala_a 30%; ala_b 30% | — |
| Taller de Clan | Nodo fábrica. Arietes y catapultas. | muro_carga 40% → ala_a, ala_b; ala_a 30%; ala_b 30% | — |
| Herrería de Clan | Armas y armaduras. | estructura 50% → tejado; tejado 50% | — |
| Tótem del Cielo | Investigación. 0,5 Conocimiento/s (+50% en tormenta). Entrena al Jinete de Tormenta. | estructura 50% → tejado; tejado 50% | — |
| Mercado de Botín | Comercio. Vende con +20% de precio los recursos obtenidos por Saqueo. | estructura 50% → tejado; tejado 50% | — |
| Empalizada | Muro de madera por segmentos (madera en vez de piedra). Variante Puerta. | lienzo 100% | — |
| Torre de Madera | Torre antipersona barata (madera). Arde con flechas incendiarias. | base 50% → fuste; fuste 30% → almenas; almenas 20% | — |

## Liga de Ciudades

| Edificio | Categoría | Coste | Tiempo | Vida | Def | Tamaño | Radio | Nodo | Produce | Investiga |
|---|---|---|---|---|---|---|---|---|---|---|
| **Palacio Comunal** | cuartel_general | 420M 300P 120O | 120s | 2760 | 8 | 5×5 | 24 | cg | liga_carreta, liga_carroccio | 3 |
| **Almacén de Gremio** | economia | 180M | 30s | 1150 | 4 | 3×3 | 7 | refineria | liga_carreta | 5 |
| **Granja Comunal** | economia | 72M | 15s | 345 | 0 | 3×3 | 4 | — | — | 2 |
| **Sala de Armas** | produccion | 210M | 40s | 1725 | 5 | 4×3 | 7 | — | liga_piquero, liga_guardia, liga_ballestero | 4 |
| **Casa de Condotta** | produccion | 240M 30O | 45s | 1725 | 5 | 4×4 | 7 | — | liga_estradiote, liga_condotiero | 2 |
| **Taller de Ingenieros** | produccion | 270M 60H | 55s | 1610 | 5 | 4×4 | 7 | fabrica | liga_ariete, liga_trebuchet | 2 |
| **Herrería de Gremio** | investigacion | 180M 90P | 40s | 1610 | 6 | 3×3 | 6 | — | — | 5 |
| **Universidad** | investigacion | 210M 150P | 50s | 1840 | 6 | 3×3 | 8 | — | liga_fisico | 4 |
| **Mercado de la Liga** | economia | 210M 90P | 45s | 2070 | 5 | 4×4 | 7 | — | — | 0 |
| **Muralla Comunal** | defensa | 7P /casilla | 5s | 1035 | 12 | 1×1 | 0 | — | — | 0 |
| **Torre de Guardia** | defensa | 120P 60M | 50s | 1380 | 10 | 2×2 | 10 | — | — | 0 |
| **Casamata Comunal** | defensa | 180P 60M | 45s | 1840 | 12 | 3×3 | 6 | — | — | 0 |

| Edificio | Función | Secciones (soporte → lo que sostiene) | Punto débil |
|---|---|---|---|
| Palacio Comunal | Cuartel General con radio 24. Produce carretas y Carroccio. Asciende de estadio. | cimientos 30% → salon, torre_mando; salon 50%; torre_mando 20% | — |
| Almacén de Gremio | Refinería. +1 carreta gratis al construirlo. | pilares 40% → nave; nave 60% | — |
| Granja Comunal | Campo de comida infinito (3×3). | estructura 50% → tejado; tejado 50% | — |
| Sala de Armas | Piqueros, guardias y ballesteros. | muro_carga 40% → ala_a, ala_b; ala_a 30%; ala_b 30% | — |
| Casa de Condotta | Estradiotes y contratación instantánea de Condotieros (recarga 45 s). | muro_carga 40% → ala_a, ala_b; ala_a 30%; ala_b 30% | — |
| Taller de Ingenieros | Nodo fábrica. Ariete cubierto y trebuchet. | muro_carga 40% → ala_a, ala_b; ala_a 30%; ala_b 30% | — |
| Herrería de Gremio | Armas y armaduras. | estructura 50% → tejado; tejado 50% | — |
| Universidad | Investigación (Gremios: -20% de tiempo). 0,5 Conocimiento/s. Entrena Físicos. | estructura 50% → tejado; tejado 50% | — |
| Mercado de la Liga | Comercio. Con dos mercados a más de 40 casillas, caravanas automáticas generan oro (0,02 oro/s por casilla de distancia). Las caravanas se pueden atacar. | estructura 50% → tejado; tejado 50% | — |
| Muralla Comunal | Muralla por segmentos. Variante Puerta. | lienzo 100% | — |
| Torre de Guardia | Torre antipersona guarnecible. | base 50% → fuste; fuste 30% → almenas; almenas 20% | — |
| Casamata Comunal | Búnker: 6 infantes a cubierto (+2 alcance, +3 defensa). | muros 60% → techo; techo 40% | — |

## Compañía Helios

| Edificio | Categoría | Coste | Tiempo | Vida | Def | Tamaño | Radio | Nodo | Produce | Investiga |
|---|---|---|---|---|---|---|---|---|---|---|
| **Factoría Helios** | cuartel_general | 350M 250P 100O | 92s | 2400 | 8 | 5×5 | 16 | cg | hel_vagoneta, hel_capataz | 4 |
| **Almacén de Compañía** | economia | 150M | 23s | 1000 | 4 | 3×3 | 7 | refineria | hel_vagoneta | 4 |
| **Granja Extensiva** | economia | 60M | 12s | 300 | 0 | 3×3 | 4 | — | — | 2 |
| **Cuartel de Leva** | produccion | 175M | 31s | 1500 | 5 | 4×3 | 7 | — | hel_leva, hel_arquero, hel_ballestero, hel_sargento | 4 |
| **Establo de Compañía** | produccion | 200M 25O | 35s | 1500 | 5 | 4×4 | 7 | — | hel_escolta, hel_caballero | 1 |
| **Taller de Compañía** | produccion | 225M 50H | 42s | 1400 | 5 | 4×4 | 7 | fabrica | hel_ariete | 3 |
| **Fundición** | investigacion | 150M 75P | 31s | 1400 | 6 | 3×3 | 6 | — | hel_bombarda | 6 |
| **Escuela de Contables** | investigacion | 175M 125P | 38s | 1600 | 6 | 3×3 | 8 | — | — | 4 |
| **Lonja** | economia | 175M 75P | 35s | 1800 | 5 | 4×4 | 7 | — | — | 0 |
| **Muralla de Compañía** | defensa | 6P /casilla | 4s | 900 | 12 | 1×1 | 0 | — | — | 0 |
| **Torre de Compañía** | defensa | 100P 50M | 38s | 1200 | 10 | 2×2 | 10 | — | — | 0 |
| **Blocao** | defensa | 150P 50M | 35s | 1600 | 12 | 3×3 | 6 | — | — | 0 |

| Edificio | Función | Secciones (soporte → lo que sostiene) | Punto débil |
|---|---|---|---|
| Factoría Helios | Cuartel General: lotes de vagonetas, capataces, Dividendo (150 oro = +10 Legitimidad). | cimientos 30% → salon, torre_mando; salon 50%; torre_mando 20% | Torre de Mando: si cae, toda la base queda paralizada (sin producción ni construcción) hasta repararla. |
| Almacén de Compañía | Refinería. +1 vagoneta gratis al construirlo. | pilares 40% → nave; nave 60% | — |
| Granja Extensiva | Campo de comida infinito (3×3); +20% de rendimiento, -1 Legitimidad al construirla. | estructura 50% → tejado; tejado 50% | — |
| Cuartel de Leva | Infantería y tiradores en lotes. Modular: se conecta con Establo y Taller adosados. | muro_carga 40% → ala_a, ala_b; ala_a 30%; ala_b 30% | — |
| Establo de Compañía | Caballería. Modular. | muro_carga 40% → ala_a, ala_b; ala_a 30%; ala_b 30% | — |
| Taller de Compañía | Nodo fábrica. Arietes. Modular. | muro_carga 40% → ala_a, ala_b; ala_a 30%; ala_b 30% | — |
| Fundición | Herrería + Bombarda. Convierte 3 madera en 1 hierro cada 10 s (activable). | estructura 50% → tejado; tejado 50% | — |
| Escuela de Contables | Investigación. 0,5 Conocimiento/s. | estructura 50% → tejado; tejado 50% | — |
| Lonja | Mercado con comisión del 10% (resto de facciones: 30%). | estructura 50% → tejado; tejado 50% | — |
| Muralla de Compañía | Muralla por segmentos. Variante Puerta. | lienzo 100% | — |
| Torre de Compañía | Torre antipersona guarnecible. | base 50% → fuste; fuste 30% → almenas; almenas 20% | — |
| Blocao | Búnker: 6 infantes a cubierto (+2 alcance, +3 defensa). | muros 60% → techo; techo 40% | — |

## Estructuras comunes

| Estructura | Coste | Tiempo | Función |
|---|---|---|---|
| **Baliza** | 25M | 10s | Amplía territorio y visión. Barata y frágil. |
| **Estacas** | 15M | 6s | Anula la carga y hace 20 de daño de asta a la caballería que la cruza. |
| **Foso** | 10M | 8s | Terreno barro permanente en 1 casilla; bloquea arietes. Se rellena con 30 madera. |
