# Unidades de la era Medieval

> GENERADO por `tools/gen_docs.py` desde `data/medieval/unidades.json`. No editar a mano.

Coste: C comida, M madera, P piedra, O oro, H hierro. Velocidad en casillas/s; alcance y visión en casillas. Est. = estadio requerido.

## Imperio del Sol

| Unidad | Rol | Clase | Coste | Tiempo | Pob | Vida | Ataque | Cad. | Def | Vel | Alc | Vis | Requiere |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| **Buey de Carga** | recolector | ligera | gratis | 45s | 1 | 70 | — | — | 1 | 0.6 | — | 5 | imp_almacen · Est. 1 |
| **Lancero de la Muralla** | infanteria | ligera | 35C 25M | 22s | 1 | 65 | 6 asta | 2.0 | 1 | 0.95 | 0.8 | 6 | imp_cuartel · Est. 1 |
| **Legionario Solar** | infanteria | pesada | 60C 20O 15H | 28s | 1 | 100 | 9 corte | 2.0 | 3 | 0.85 | 0.8 | 6 | imp_cuartel · Est. 2 |
| **Arquero de Torre** | distancia | ligera | 40M 25O | 24s | 1 | 35 | 7 perforante | 2.0 | 0 | 1.0 | 6 | 8 | imp_cuartel · Est. 1 |
| **Ballestero Imperial** | distancia | ligera | 45M 35O 10H | 28s | 1 | 45 | 9 perforante_pesado | 3.0 | 1 | 0.9 | 7 | 8 | imp_cuartel · Est. 2 |
| **Catafracto Solar** | caballeria | montada | 90C 60O 30H | 36s | 2 | 170 | 11 corte | 2.0 | 4 | 1.2 | 0.8 | 8 | imp_establo · Est. 2 |
| **Carreta de Suministro** | apoyo | asedio | 80M 30O | 25s | 1 | 120 | — | — | 2 | 0.9 | — | 7 | imp_almacen · Est. 1 |
| **Ingeniero de Asedio** ★ | apoyo | ligera | 60C 40M 50O | 30s | 1 | 55 | 4 corte | 2.0 | 1 | 0.95 | 0.8 | 7 | imp_taller · Est. 1 |
| **Ariete Imperial** | asedio | asedio | 150M 40H | 30s | 3 | 300 | 40 contundente | 5.0 | 2 | 0.6 | 0.8 | 4 | imp_ingeniero · Est. 1 |
| **Trebuchet de Contrapeso** | asedio | asedio | 200M 120O 40H | 50s | 3 | 160 | 70 contundente | 10.0 | 2 | 0.5 | 14 | 10 | imp_taller · Est. 3 |

| Unidad | Vence a | Teme a | Habilidad |
|---|---|---|---|
| Buey de Carga | — | caballeria, arqueros | **Yunta imperial** (pasiva): Gratis: cada Almacén o el Cuartel General genera uno cada 45 s, hasta 3 por depósito. Muy lento. |
| Lancero de la Muralla | caballeria | arqueros, infanteria_pesada, catapulta | **Muro de lanzas** (pasiva): En Cuadrado: +2 defensa. |
| Legionario Solar | infanteria_ligera, arqueros | ballesteros, caballeria_pesada | **Testudo** (activa): 8 s: daño perforante recibido -60%, velocidad x0.5. Recarga 30 s. |
| Arquero de Torre | infanteria_ligera, recolectores | caballeria | **Almenas** (pasiva): Guarnecido en muralla o torre: +2 alcance y +2 defensa. |
| Ballestero Imperial | infanteria_pesada, caballeria_pesada | caballeria_ligera, arqueros_a_caballo | — |
| Catafracto Solar | arqueros, infanteria_pesada, asedio | lanceros_en_cuadrado, ballesteros | **Carga** (pasiva): Tras 5 casillas en línea recta: +8 daño en el primer golpe, -15 moral al objetivo y vecinos (radio 1.5). Recarga 12 s. |
| Carreta de Suministro | — | caballeria, arqueros_a_caballo | **Aprovisionar / Convoy** (pasiva): Restaura +5 Suministro/s a aliados en radio 6. Puede seguir una ruta dibujada transportando 40 de recurso entre un campamento y el Almacén. |
| Ingeniero de Asedio | — | caballeria, arqueros | **Obra de campo** (activa): Construye en cualquier punto del mapa: Ariete (150 madera, 40 hierro, 30 s), Torre de asalto (250 madera, 50 hierro, 45 s), Empalizada (10 madera/casilla), Mantelete (40 madera; cobertura móvil: -50% daño a distancia a quien esté detrás). Fuera del radio de construcción. Repara asedio 10 vida/s. |
| Ariete Imperial | edificios, puertas | infanteria_pesada, caballeria | **Techo de pieles** (pasiva): Hasta 4 infantes pueden empujarlo: +0.1 velocidad cada uno y quedan protegidos de proyectiles. |
| Trebuchet de Contrapeso | edificios, murallas, torres | caballeria, infanteria | **Montar / Desmontar** (activa): 6 s para desplegar o plegar. Solo dispara desplegado. Puede elegir la sección estructural objetivo. |

## Orden de la Estepa

| Unidad | Rol | Clase | Coste | Tiempo | Pob | Vida | Ataque | Cad. | Def | Vel | Alc | Vis | Requiere |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| **Jinete Recolector** | recolector | montada | 60C | 18s | 1 | 50 | — | — | 0 | 1.8 | — | 8 | est_ordu · Est. 1 |
| **Carro de Construcción** | constructor | asedio | 100M 50O | 35s | 2 | 180 | — | — | 2 | 0.9 | — | 8 | est_ordu · Est. 1 |
| **Guerrero de Clan** | infanteria | ligera | 30C 20M | 18s | 1 | 55 | 6 asta | 1.9 | 0 | 1.05 | 0.8 | 6 | est_cuartel · Est. 1 |
| **Arquero de Clan** | distancia | ligera | 35M 20O | 20s | 1 | 30 | 6 perforante | 1.8 | 0 | 1.05 | 6 | 8 | est_cuartel · Est. 1 |
| **Jinete de Estepa** | caballeria | montada | 65C 15O | 22s | 2 | 75 | 6 corte | 1.7 | 1 | 1.8 | 0.8 | 11 | est_campamento_jinetes · Est. 1 |
| **Arquero a Caballo** | distancia | montada | 50M 60O | 28s | 2 | 65 | 5 perforante | 2.0 | 1 | 1.6 | 5 | 9 | est_campamento_jinetes · Est. 2 |
| **Jinete de Hierro** | caballeria | montada | 85C 55O 25H | 32s | 2 | 140 | 11 corte | 2.0 | 3 | 1.45 | 0.8 | 8 | est_campamento_jinetes · Est. 2 |
| **Jinete de Tormenta** ★ | caballeria | montada | 80C 60O 20H | 30s | 2 | 95 | 8 corte | 1.7 | 2 | 1.75 | 0.8 | 10 | est_totem · Est. 2 |
| **Tambor de Guerra** | apoyo | montada | 40C 40O | 25s | 1 | 60 | — | — | 1 | 1.5 | — | 9 | est_ordu · Est. 2 |
| **Ariete de Clan** | asedio | asedio | 120M 20O | 32s | 2 | 220 | 32 contundente | 5.0 | 1 | 0.75 | 0.8 | 4 | est_taller · Est. 1 |
| **Catapulta de Campaña** | asedio | asedio | 150M 80O | 40s | 3 | 110 | 30 contundente | 6.0 | 1 | 0.7 | 10 | 10 | est_taller · Est. 2 |

| Unidad | Vence a | Teme a | Habilidad |
|---|---|---|---|
| Jinete Recolector | — | lanceros, arqueros, caballeria | **Galope de huida** (pasiva): Al recibir daño, huye automáticamente al depósito más cercano durante 5 s (luego vuelve a obedecer). Rápido, capacidad baja. |
| Carro de Construcción | — | caballeria, arqueros_a_caballo | **Obra nómada** (activa): Construye edificios en cualquier punto sin necesidad de territorio. Debe permanecer junto a la obra mientras dura; si se aleja, la obra se pausa. |
| Guerrero de Clan | caballeria | arqueros, infanteria_pesada | **Incendiario** (pasiva): +50% daño contra edificios en construcción o en llamas. |
| Arquero de Clan | infanteria_ligera, recolectores | caballeria, catapulta | — |
| Jinete de Estepa | arqueros, recolectores, asedio, carretas | lanceros, caballeria_pesada | **Botín** (pasiva): Matar recolectores o carretas: +15 oro (sustituye al +10 de Saqueo). |
| Arquero a Caballo | infanteria_ligera, infanteria_lenta, asedio | ballesteros, caballeria_ligera, arqueros_en_masa | **Disparo de Parto** (pasiva): Puede disparar en movimiento con -30% daño (kiting). |
| Jinete de Hierro | arqueros, infanteria_pesada, asedio | lanceros_en_cuadrado, ballesteros | **Carga** (pasiva): Tras 5 casillas en línea recta: +8 daño en el primer golpe, -15 moral al objetivo y vecinos (radio 1.5). Recarga 12 s. |
| Jinete de Tormenta | arqueros, asedio, recolectores, unidades_aisladas | lanceros, torres | **Relámpago** (pasiva): En tormenta: velocidad 2.2, sin penalización de visión, oculto si no ataca en 3 s. Primer golpe desde ocultación: daño x2 y -20 moral a enemigos en radio 3 (sustituye a Emboscada). |
| Tambor de Guerra | — | arqueros, caballeria | **Terror** (aura): Enemigos en radio 8: -0.5 moral/s. Aliados en radio 8: +0.5 moral/s incluso en combate. No acumulable. |
| Ariete de Clan | empalizadas, edificios, puertas | infanteria, caballeria | **Ligero** (pasiva): Sin penalización de velocidad en barro. |
| Catapulta de Campaña | infanteria_en_cuadrado, grupos_densos, empalizadas | caballeria | **Sin montaje** (pasiva): Dispara sin desplegar. Daño en área radio 1.5 (también a aliados). |

## Liga de Ciudades

| Unidad | Rol | Clase | Coste | Tiempo | Pob | Vida | Ataque | Cad. | Def | Vel | Alc | Vis | Requiere |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| **Carreta de Gremio** | recolector | asedio | 50C 40M | 25s | 1 | 120 | — | — | 2 | 0.8 | — | 6 | liga_palacio · Est. 1 |
| **Piquero de Gremio** | infanteria | ligera | 40C 30M 10H | 26s | 1 | 80 | 7 asta | 2.2 | 2 | 0.9 | 1.5 | 6 | liga_sala_armas · Est. 1 |
| **Guardia Comunal** | infanteria | pesada | 55C 25O 15H | 30s | 1 | 110 | 9 corte | 2.0 | 3 | 0.85 | 0.8 | 6 | liga_sala_armas · Est. 2 |
| **Ballestero de Pavés** | distancia | ligera | 50M 40O 10H | 32s | 1 | 50 | 10 perforante_pesado | 3.0 | 1 | 0.9 | 7 | 8 | liga_sala_armas · Est. 1 |
| **Estradiote** | caballeria | montada | 70C 25O | 30s | 2 | 85 | 6 corte | 1.8 | 1 | 1.6 | 0.8 | 11 | liga_condotta · Est. 1 |
| **Condotiero** | caballeria | montada | 180O | 0s | 2 | 135 | 11 corte | 1.9 | 3 | 1.4 | 0.8 | 8 | liga_condotta · Est. 2 |
| **Carroccio** ★ | apoyo | asedio | 150M 100O | 45s | 3 | 400 | — | — | 4 | 0.6 | — | 10 | liga_palacio · Est. 2 |
| **Físico** | apoyo | ligera | 40C 50O | 30s | 1 | 38 | — | — | 0 | 1.0 | 3 | 7 | liga_universidad · Est. 1 |
| **Ariete Cubierto** | asedio | asedio | 160M 50O | 40s | 3 | 320 | 40 contundente | 5.0 | 3 | 0.6 | 0.8 | 4 | liga_taller · Est. 2 |
| **Trebuchet de Ingenieros** | asedio | asedio | 220M 140O | 55s | 3 | 170 | 75 contundente | 10.0 | 2 | 0.5 | 15 | 10 | liga_taller · Est. 3 |

| Unidad | Vence a | Teme a | Habilidad |
|---|---|---|---|
| Carreta de Gremio | — | caballeria, arqueros_a_caballo | **Contabilidad** (pasiva): Lenta, capacidad alta. +15% al depositar oro. |
| Piquero de Gremio | caballeria | arqueros, catapulta, infanteria_pesada | **Erizo** (pasiva): En Cuadrado: las cargas recibidas no restan moral y el jinete recibe el 100% de su bonus de carga como daño. |
| Guardia Comunal | infanteria_ligera, arqueros | ballesteros, caballeria_pesada | **Por la ciudad** (pasiva): En territorio propio: +2 defensa y su moral no baja de 30. |
| Ballestero de Pavés | infanteria_pesada, caballeria_pesada, arqueros_a_caballo | caballeria_ligera, catapulta | **Pavés** (activa): Alternar. Desplegado (3 s): inmóvil, +4 defensa contra perforante y +1 alcance. |
| Estradiote | arqueros, asedio, recolectores | lanceros, caballeria_pesada | **Explorador** (pasiva): Detecta unidades en tránsito por sendas de emboscada si está a 15 casillas de una boca de senda. |
| Condotiero | arqueros, infanteria_pesada, asedio | piqueros_en_cuadrado, ballesteros | **Contrato** (pasiva): Contratación instantánea (recarga de la Casa de Condotta: 45 s). Moral máxima 70. Mantenimiento 1 oro/10 s; si el oro llega a 0, deserta. Tiene Carga. |
| Carroccio | — | caballeria, catapulta | **Estandarte de la Comuna** (aura): Aliados en radio 10: +15% ataque, +1 moral/s, inmunes a Terror. Si es destruido: -30 moral a todas las unidades de la Liga en radio 20. Máximo 1. |
| Físico | — | caballeria, arqueros | **Curar** (pasiva): Cura 1.5 vida/s a un aliado herido de infantería en radio 3 que no esté en combate. |
| Ariete Cubierto | edificios, puertas | infanteria_pesada, caballeria | — |
| Trebuchet de Ingenieros | edificios, murallas, torres | caballeria, infanteria | **Cálculo balístico** (pasiva): Montar/Desmontar 6 s. El primer disparo contra una estructura nueva siempre impacta en la sección elegida. |

## Compañía Helios

| Unidad | Rol | Clase | Coste | Tiempo | Pob | Vida | Ataque | Cad. | Def | Vel | Alc | Vis | Requiere |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| **Vagoneta de Compañía** | recolector | asedio | 40C 30M | 20s | 1 | 100 | 5 perforante | 2.0 | 2 | 1.0 | 4 | 7 | hel_factoria · Est. 1 |
| **Lancero de Leva** | infanteria | ligera | 25C 20M | 16s | 1 | 50 | 6 asta | 2.0 | 0 | 1.0 | 0.8 | 6 | hel_cuartel · Est. 1 |
| **Arquero Contratado** | distancia | ligera | 30M 20O | 18s | 1 | 30 | 6 perforante | 1.9 | 0 | 1.0 | 6 | 8 | hel_cuartel · Est. 1 |
| **Ballestero de Manivela** | distancia | ligera | 50M 30O 15H | 30s | 1 | 45 | 12 perforante_pesado | 3.6 | 1 | 0.85 | 7 | 8 | hel_cuartel · Est. 2 |
| **Sargento de Compañía** | infanteria | pesada | 55C 25O 20H | 26s | 1 | 90 | 9 corte | 2.0 | 3 | 0.85 | 0.8 | 6 | hel_cuartel · Est. 2 |
| **Jinete de Escolta** | caballeria | montada | 70C 20O | 26s | 2 | 80 | 6 corte | 1.8 | 2 | 1.5 | 0.8 | 10 | hel_establo · Est. 1 |
| **Caballero de la Compañía** | caballeria | montada | 85C 65O 25H | 34s | 2 | 140 | 12 corte | 2.0 | 3 | 1.4 | 0.8 | 8 | hel_establo · Est. 2 |
| **Capataz** | apoyo | ligera | 40C 60O | 25s | 1 | 60 | 4 corte | 2.0 | 1 | 1.0 | 0.8 | 7 | hel_factoria · Est. 1 |
| **Ariete de Compañía** | asedio | asedio | 140M 30H | 34s | 3 | 280 | 38 contundente | 5.0 | 2 | 0.6 | 0.8 | 4 | hel_taller · Est. 1 |
| **Bombarda** ★ | asedio | asedio | 150M 150O 80H | 50s | 3 | 180 | 110 contundente | 14.0 | 3 | 0.4 | 12 | 9 | hel_fundicion · Est. 3 |

| Unidad | Vence a | Teme a | Habilidad |
|---|---|---|---|
| Vagoneta de Compañía | exploradores | caballeria, infanteria | **Ballesta de pescante** (pasiva): Puede defenderse: dispara a enemigos a 4 casillas mientras recolecta. |
| Lancero de Leva | caballeria | arqueros, infanteria_pesada, catapulta | — |
| Arquero Contratado | infanteria_ligera, recolectores | caballeria | — |
| Ballestero de Manivela | infanteria_pesada, caballeria_pesada | caballeria_ligera | **Manivela** (pasiva): El primer disparo tras 6 s sin disparar hace +50% daño. |
| Sargento de Compañía | infanteria_ligera, arqueros | ballesteros, caballeria_pesada | **Voz de mando** (aura): Unidades de leva en radio 5 no huyen hasta moral 10 (en vez de 20). |
| Jinete de Escolta | arqueros, asedio, caballeria_ligera_saqueadora | lanceros, caballeria_pesada | **Escolta** (pasiva): +3 defensa a 4 casillas de un recolector, Capataz o carreta propios. |
| Caballero de la Compañía | arqueros, infanteria_pesada, asedio | lanceros_en_cuadrado, ballesteros | **Carga** (pasiva): Tras 5 casillas en línea recta: +8 daño en el primer golpe, -15 moral al objetivo y vecinos (radio 1.5). Recarga 12 s. |
| Capataz | — | caballeria, arqueros | **Ritmo de trabajo** (aura): Recolectores en radio 8: +20% velocidad de recolección. Edificios en radio 8 no pueden entrar en Revuelta. |
| Ariete de Compañía | edificios, puertas | infanteria_pesada, caballeria | — |
| Bombarda | murallas, torres, puertas | caballeria, infanteria | **Pólvora temprana** (pasiva): Montar 8 s. 10% de reventón por disparo: pierde 25% de su vida y aliados en radio 4 pierden 10 moral. Cada impacto deja cráter permanente. |
