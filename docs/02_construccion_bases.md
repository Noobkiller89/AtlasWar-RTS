# Construcción de bases

> Estado: alineado con el brief v2 (sección 10). Aplica a todas las eras.
> Fuente: `docs/brief_maestro_v2.md`. Aquí se concreta con números y reglas implementables.

## 1. Flujo de construcción (Generals con sidebar de RA2)
1. **Barra inferior** con pestañas: **Edificios · Unidades · Defensas · Investigación**. Al tocar una pestaña se despliega una rejilla de iconos de 64×64 dp como mínimo. La barra se puede plegar.
2. **Toque en un icono**: se entra en modo colocación. El fantasma del edificio **sigue al dedo** sobre la rejilla (verde si es válido, rojo si no).
3. **Al soltar**, se coloca: aparecen **cimientos y andamios** y la construcción avanza sola en el sitio, **sin trabajadores**.
   - **Coste:** se paga al colocar. Cancelar devuelve el 100 % antes de empezar y el 50 % después.
   - **Durante la obra:** el edificio tiene el 10 % de su vida al empezar y crece con el avance. El enemigo lo ve y lo puede destruir. Los andamios son la sección más débil.
   - **Varias obras a la vez:** una por pestaña (Edificios y Defensas en paralelo). El resto queda en cola con los fantasmas ya colocados.
   - **Muros:** se arrastra una línea con el dedo; se construye por segmentos.
   - **Girar:** botón ⟳ mientras se coloca.
   - **Toques:** 1 toque en el icono + 1 arrastre = cumple la regla de 2 toques.
4. **Cada edificio es individual:** sin parcelas. Hace falta **1 casilla libre** entre edificios (salvo muros y fábricas modulares de Helios).

## 2. Territorio, visión y dónde construir
- Cada edificio proyecta un **radio de control**. Dentro de él: **visión completa (sin niebla)** y permiso para construir.
- Fuera: niebla de guerra. **No se puede construir** salvo con las excepciones de facción.
- **Los exploradores amplían el territorio (confirmado):** cualquier unidad militar puede plantar una **Baliza** (edificio mínimo y barato: 25 madera, 10 s, radio 6, 150 de vida) fuera del territorio. Así "se expande territorio con edificios o con exploradores", como pide el brief. Es barata y frágil.
- Radios de control de referencia (Medieval): Cuartel General 16, Fortaleza 20, Torre 10, Baliza 6, resto de edificios 6-8. Cada edificio tiene su radio en `data/`.

### Diferencias por facción (del brief)

| Facción | Estilo | Regla concreta |
|---|---|---|
| **Liga de Ciudades** | Caros pero avanzados | Coste +20 %, vida +15 %, una mejora extra por edificio. Cuartel General con radio +50 % (24). **Acueductos** (Clásica) y **tendido eléctrico** (Industrial): tramos lineales baratos que extienden territorio 4 casillas a cada lado, sin ser edificios completos. |
| **Imperio del Sol** | Defensas baratas y resistentes | Defensas −20 % de coste y +25 % de vida. **Murallas dobles**: 2 filas, la interior solo recibe daño si la exterior cae. El Ingeniero de Asedio levanta torres de asedio en el campo. **Cuartel General móvil una vez por partida**: se pliega (30 s), se mueve a 0,4 casillas/s y se despliega (30 s). |
| **Orden de la Estepa** | Baratos pero frágiles | Coste −25 %, vida −30 %. **No necesita territorio**: el **Carro de Construcción** construye en cualquier punto al que llegue (tiene que estar presente mientras dura la obra). Su **Cuartel General es un carro** que se mueve siempre (empaquetar y desempaquetar en 10 s). |
| **Corporación Helios** | Rápido, legitimidad baja | Construcción +30 % más rápida; cada edificio colocado resta 1 de Legitimidad. **Fábricas modulares**: los edificios de producción adosados comparten cola y ganan +10 % de velocidad por módulo conectado (máx. +40 %). Su **Cuartel General tiene una Torre de Mando** (sección destructible): si cae, toda la base queda paralizada (sin producción ni construcción) hasta repararla. |

## 3. Nodos estructurales y colapso en cadena
Dos niveles de colapso:

1. **Dentro de un edificio** (secciones): cada edificio tiene secciones con vida propia y una lista de qué sostiene cada una. Si cae una sección de soporte, cae todo lo que cuelga de ella. El asedio puede apuntar a la sección que elija.
2. **Entre edificios** (nodos de la base): los edificios dependen de nodos. Si cae un nodo, **se desactiva todo lo que depende de él**:

| Nodo | Si cae… |
|---|---|
| Cuartel General | La base pierde sus bonus (investigación, reparación, radio extra) y no se pueden colocar edificios nuevos hasta tener otro. |
| Refinería / Almacén | Sus recolectores no pueden depositar y van a otro depósito si existe. |
| Fábrica (Taller en Medieval) | No se producen unidades pesadas (asedio). |
| Torre de energía (desde Industrial) | Las defensas conectadas se apagan. |

Las dependencias se ven en pantalla: al tocar un nodo, se iluminan las líneas hacia lo que depende de él. Así el jugador puede leer la base del enemigo.

## 4. Derrota
El brief dice "si cae el Cuartel General, pierdes" y también que "si cae, la base pierde bonus". **Decisión (confirmada):** si no te queda ningún Cuartel General **ni** ninguna unidad capaz de desplegar uno (carro de la Estepa, Cuartel General móvil del Imperio, Carreta de Asentamiento), empieza una **cuenta atrás de 60 s** visible para todos. Si no lo recuperas, pierdes.

## 5. Recolección (estilo RA2 / Generals)
Sustituye a los aldeanos.

1. El recolector sale del Cuartel General o de la Refinería.
2. Va automáticamente al recurso más cercano del tipo asignado (mina, bosque o campo).
3. Recolecta, vuelve a la Refinería, deposita y repite. **Control directo**: el jugador puede ordenarle ir a otro recurso o huir.

| Facción | Recolector | Velocidad | Capacidad | Particularidad |
|---|---|---|---|---|
| Liga | Carreta | 0,8 | 40 | Lenta, capacidad alta |
| Imperio | Buey | 0,6 | 25 | **Gratis**: la Refinería o el Cuartel General genera uno cada 45 s hasta 3 por depósito |
| Estepa | Jinete recolector | 1,8 | 12 | Rápido, capacidad baja, huye solo si le atacan |
| Helios | Vagoneta | 1,0 | 25 | Puede defender (ataque 5, alcance 4) |

- Recolección: 10 unidades cada 4 s en el recurso (ajustable por tecnología).
- Los recolectores son **matables** y son el objetivo prioritario del acoso. Las tecnologías aumentan su capacidad, velocidad o blindaje.
- El **Conocimiento** no se recolecta: lo generan los edificios de Investigación de forma pasiva (Medieval: 0,5/s por edificio, mejorable).

## 6. Producción, investigación y mantenimiento
- **Pestaña Unidades:** entrena desde cualquier parte del mapa. Con varios edificios iguales, la cola se reparte entre ellos.
- **Pestaña Investigación:** tecnologías del árbol. Cada una se investiga en su edificio (Herrería, Establo, Taller…) y mejora las unidades de ese edificio. Las mejoras se ven en las unidades.
- **Punto de reunión:** tocar el edificio y luego el terreno.
- **Reparar:** botón de llave inglesa + toque en el edificio. Cuesta recursos.
- **Vender:** devuelve el 50 %. Se derrumba por secciones.
- **Capturar:** las estructuras neutrales se capturan con unidades cerca sin enemigos. Desde Pólvora, los ingenieros capturan edificios enemigos con menos del 30 % de vida.

## 7. Energía
Según el brief: **desde la era Industrial** ("Energía como recurso construible"). Las centrales y las torres de energía son nodos: si caen, las defensas conectadas se apagan y la producción va al 50 %. En Marte, la energía es el sistema central.

## 8. Defensas y trampas
- **Muros:** por segmentos, destruibles por secciones. Puertas que abren solo a los tuyos.
- **Torretas:** se construyen también en el campo dentro del territorio (antipersona desde Piedra; antitanque y antiaérea en eras modernas).
- **Búnkeres** (en Medieval: casamatas y torres guarnecibles): la infantería dentro gana +2 de alcance y +3 de defensa.
- **Trampas** baratas por era: estacas y fosos (Piedra → Medieval), minas (Pólvora en adelante), alambre (Industrial en adelante).
- **Superarmas** (eras avanzadas): enormes, lentas de construir, visibles y atacables.

## Decisiones confirmadas
- Regla de derrota del punto 4 (cuenta atrás de 60 s).
- Baliza plantable por cualquier unidad militar.
- "Sin energías" en el brief se refiere a mecánicas móviles de espera; la energía como recurso existe desde la era Industrial.
