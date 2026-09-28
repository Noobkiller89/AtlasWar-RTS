# Era Medieval: facciones, unidades, edificios y tecnologías

> Primera Tarea, entregable 4. Las tablas completas se generan desde `data/` y están en:
> - [`generado/unidades_medieval.md`](generado/unidades_medieval.md): 41 unidades con estadísticas, counters, habilidades y requisitos.
> - [`generado/edificios_medieval.md`](generado/edificios_medieval.md): 47 edificios con coste, radio, nodo, secciones y punto débil.
> - [`generado/tecnologias_medieval.md`](generado/tecnologias_medieval.md): 23 tecnologías comunes y 17 exclusivas.
> - [`generado/enfrentamientos_medieval.md`](generado/enfrentamientos_medieval.md): comprobación numérica de los counters.

## Reglas comunes de la era
- **Recursos:** Comida, Madera, Piedra, Oro, Hierro y Conocimiento (pasivo, 0,5/s por edificio de investigación).
- **Estadios** (se investigan en el Cuartel General):
  - I Feudo.
  - II Castillo: 150 Conocimiento, 400 Comida, 200 Oro y 2 edificios distintos.
  - III Corona: 350 Conocimiento, 800 Comida, 400 Oro, 150 Hierro.
- **Población** por facción, sin casas (estilo RA2): Imperio 120, Estepa 120, Liga 100, Helios 140.
- **Inicio de partida:** Cuartel General, 2 recolectores, 4 lanceros, 2 arqueros, 200 Comida, 200 Madera, 100 Piedra y 100 Oro.
- **Clases de armadura:** ligera, pesada, montada, asedio, estructura. **Tipos de daño:** corte, perforante, perforante pesado (ignora la defensa), asta, contundente.

## Triángulo de counters (verificado con los datos)
- **Asta > caballería:** el asta hace ×2 a las montadas, y el Cuadrado anula la carga.
- **Caballería > tiradores:** el perforante solo hace ×0,6 a las montadas; además la caballería es rápida y los tiradores tienen poca vida.
- **Tiradores > asta:** el perforante hace ×1,5 a la infantería ligera.
- **Fuera del triángulo:**
  - Infantería pesada: aguanta flechas (×0,7).
  - Ballesteros: antiblindaje; ignoran la defensa y hacen ×1,6 a la infantería pesada.
  - Asedio: ×3 contra estructuras.

Resultado de `tools/gen_docs.py`: **0 duelos esperados fallan** (antes del ajuste fallaban 5: se subió +1 el ataque de los arqueros y se creó la regla del virote).

## Las cuatro facciones medievales

### Imperio del Sol: disciplina, fortalezas, logística
- **Juego:** avanza despacio y lo asegura todo. Castiga a quien ataque sus muros.
- **Económico:** el **Buey** es gratis (1 cada 45 s, máx. 3 por depósito) pero muy lento (0,6). Las incursiones rápidas le hacen mucho daño.
- **Militar:** Legionario (Testudo), Catafracto (170 de vida, 4 de defensa), ballesteros. **No tiene caballería ligera** (a propósito: poca movilidad).
- **Icónica: Ingeniero de Asedio.** Levanta arietes, torres de asalto, empalizadas y manteletes **fuera del territorio**.
- **Suministro:** fuera de territorio pierde 1 punto cada 3 s; a 0, ataque ×0,7. La Carreta de Suministro lo recarga en radio 6.
- **Construcción:** defensas −20 % de coste y +25 % de vida. Murallas dobles (tecnología). Cuartel General móvil una vez por partida. Única facción con **Fortaleza**.

### Orden de la Estepa: movilidad, terror, emboscadas (Cenit en Medieval)
- **Juego:** acoso constante a los recolectores y emboscadas en la tormenta. Vive del Saqueo (30 % del coste de lo que destruye).
- **Económico:** el **Jinete Recolector** es rápido (1,8) pero de poca capacidad (12). Huye solo si le atacan.
- **Militar:** 4 tipos de caballería, Arquero a Caballo (dispara en movimiento), Tambor de Guerra (Terror: −0,5 de moral/s a los enemigos cercanos).
- **Icónica: Jinete de Tormenta.** Velocidad 2,2 en tormenta, invisible, y su primer golpe hace ×2 y −20 de moral.
- **Construcción:** −25 % de coste y −30 % de vida. **No necesita territorio** (Carro de Construcción). Cuartel General sobre ruedas. Sin murallas de piedra ni asedio pesado.

### Liga de Ciudades: comercio, diplomacia, tecnología
- **Juego:** pocas unidades pero de élite; tecnología rápida (−20 % de tiempo de investigación). Reacciona pagando.
- **Económico:** la **Carreta** es lenta (0,8) pero de gran capacidad (40). El comercio entre dos mercados lejanos da oro, y las caravanas se pueden atacar.
- **Militar:** Piquero (alcance 1,5; Erizo), Guardia Comunal, Ballestero de Pavés, Estradiote (detecta las sendas de emboscada). **Condotiero** mercenario: se contrata al instante con 180 de oro y cuesta mantenimiento.
- **Icónica medieval: Carroccio.** Aura de +15 % de ataque y moral, pero si cae, −30 de moral a todo el ejército cercano. Anticipa al Ingeniero de clima de las eras 7-8 con la pasiva **Almanaque**: ve la tormenta antes.
- **Construcción:** +20 % de coste y +15 % de vida. Cuartel General con radio 24.

### Compañía Helios: industria, colonialismo, expansión
- **Juego:** produce en masa y se expande rápido; tiene que gestionar la **Legitimidad** para evitar Revueltas.
- **Económico:** la **Vagoneta** se defiende sola (ataque 5, alcance 4). Lonja con comisión del 10 %. La Fundición convierte madera en hierro.
- **Militar:** unidades de leva baratas en **lotes de 5** (−20 % de coste), Sargento (Voz de mando), Capataz (+20 % de recolección y evita revueltas).
- **Icónica medieval: Bombarda.** 110 de daño contundente, 10 % de reventón y cráteres permanentes. Anticipa la Pólvora.
- **Construcción:** +30 % de velocidad, cada edificio resta 1 de Legitimidad. Fábricas modulares (+10 % por módulo). **Torre de Mando**: si cae, la base se paraliza.

## Resumen de unidades por facción

| Rol | Imperio | Estepa | Liga | Helios |
|---|---|---|---|---|
| Recolector | Buey (gratis) | Jinete Recolector | Carreta de Gremio | Vagoneta |
| Asta | Lancero de la Muralla | Guerrero de Clan | Piquero de Gremio | Lancero de Leva |
| Infantería pesada | Legionario Solar | — | Guardia Comunal | Sargento de Compañía |
| Arco | Arquero de Torre | Arquero de Clan, Arquero a Caballo | — | Arquero Contratado |
| Ballesta | Ballestero Imperial | — | Ballestero de Pavés | Ballestero de Manivela |
| Caballería ligera | — | Jinete de Estepa | Estradiote | Jinete de Escolta |
| Caballería pesada | Catafracto Solar | Jinete de Hierro | Condotiero (mercenario) | Caballero de la Compañía |
| Apoyo | Carreta de Suministro, **Ingeniero de Asedio** | Tambor de Guerra, Carro de Construcción | **Carroccio**, Físico | Capataz |
| Asedio | Ariete (del Ingeniero), Trebuchet | Ariete de Clan, Catapulta | Ariete Cubierto, Trebuchet | Ariete, **Bombarda** |
| Icónica | Ingeniero de Asedio | **Jinete de Tormenta** | Carroccio | Bombarda |

La Estepa tiene 11 unidades, porque el Carro de Construcción es su constructor obligatorio. El resto tiene 10.

## Edificios (10-12 por facción)
Cada facción tiene: Cuartel General, Refinería/Almacén, Campo, Cuartel, Establo o equivalente, Taller (nodo fábrica), Herrería, edificio de investigación y defensas (muralla con variante puerta, torre y casamata o búnker). Además:

| Facción | Edificios propios |
|---|---|
| Imperio | Fortaleza del Sol (especial). Sin mercado (autárquico) |
| Estepa | Tótem del Cielo (entrena al Jinete de Tormenta), Mercado de Botín. Empalizada y torre de madera. Sin casamata |
| Liga | Casa de Condotta (mercenarios), Universidad, Mercado con caravanas |
| Helios | Fundición (Bombarda y conversión), Lonja, Escuela de Contables. Cuartel, Establo y Taller modulares |

Comunes a todos: **Baliza** (amplía territorio desde cualquier unidad militar), **Estacas** y **Foso**.

## Árbol tecnológico (resumen)
```
Cuartel General ─ Estadio II ─ Estadio III          Cartografía
Almacén   ─ Yugo reforzado ─ Carros de gran carga    Ruedas herradas    Minería profunda
Campo     ─ Collar de caballo ─ Rotación trienal
Herrería  ─ Cota de malla ─ Armadura de placas (III)   Barda (II)   Flechas punzantes ─ Arco compuesto (II, Cuartel)   Acero templado (II)
Cuartel   ─ Instrucción en formación   Estandartes (II)
Establo   ─ Estribos (II)
Taller    ─ Ingeniería de asedio (III)   Contrapeso (III)
Saber     ─ Mampostería (II) ─ Arquitectura (III)   Matacanes (II)
```

| Exclusivas | |
|---|---|
| Imperio | Raciones de campaña, Caminos imperiales, Testudo mejorado, **Murallas dobles** |
| Estepa | Caballos de la estepa, **Presagio del cielo**, Tributo (Saqueo 50 %), Arco recurvo |
| Liga | **Tablas astronómicas** (trayectoria de la tormenta), Banca, Contratos largos, Picas largas |
| Helios | Cadena de montaje, Dividendos, Pólvora refinada, Módulos estándar, Contratos de leva |

**Decisiones:**
- La Estepa **no puede investigar Arquitectura** (edificios frágiles por identidad).
- El Imperio no tiene mercado.
- Las mejoras de la Herrería se **ven en las unidades**, para que el rival pueda leerlas.
