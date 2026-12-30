# Keep the Change: diseño

## La idea

Te ponen una multa de aparcamiento de 10.000 $ y decides pagarla en céntimos. Un camión vuelca **un millón de monedas** dentro del Departamento de Multas y Gerald, el funcionario, tiene que contarlas.

En otros juegos del género limpias un montón. Aquí **molestas a alguien que reacciona**.

- **Público:** quien juega a *A Game About Digging a Hole* o *Shred a Billion*. Partida de 3 a 4 horas, unos 5 $, Steam.
- **Tono:** burocracia absurda, sin insultos ni crueldad. Gerald es el contrapunto serio y acaba cayendo bien.
- **Regla de oro:** cada minuto pasa algo: una mejora, un ataque de nervios, una frase o una sorpresa.

## Personajes

- **Tú:** un mapache rencoroso. En primera persona solo se ven las patas.
- **Gerald** (ventanilla 1, multas): una tortuga con gafas y corbata. Cuanto más se agobia, más se mete en el caparazón.
- **Brenda** (2, reclamaciones): una avestruz cariñosa. Esconde la cabeza debajo de la mesa.
- **Kevin** (3, contabilidad): un pulpo con seis brazos sellando papeles. Quiere volver al mar.
- **El Director** (4): un hámster en un sillón enorme. En la crisis, da la vuelta al sillón.
- **El equipo:** palomas con casco, una abuela, becarios, robots y alienígenas.

## El bucle

1. Coges monedas del montón.
   Cada herramienta tiene su gesto (la pata va al montón y vuelca en el calcetín, el cubo cava, la carretilla se llena a paladas, el supercarro lleva un cepillo) y las monedas solo cuentan como dentro cuando caen.
2. Las lanzas por la ventanilla. Las que fallan se quedan en el suelo y se recogen.
3. Baja la multa, sube la **paciencia perdida** de Gerald y ganas **Petty Points**.
4. Al llegar al 100 % tiene un **ataque de nervios**: se esconde, vuelan papeles y llega un premio de puntos.
5. Compras una mejora y vuelves con algo peor.

| Recurso | Sube con | Sirve para |
|---|---|---|
| Multa (baja) | cada moneda pagada | avanzar de ventanilla |
| Petty Points | cada moneda, por el enfado de Gerald | comprar mejoras |
| Enfado | monedas, timbre, monedazos | multiplicar los puntos, de x1 a x3 |

El enfado baja solo si dejas de molestar: premia ir rápido, pero nunca castiga parar.

## Catálogo de mejoras

Todo se compra en **The Spite Catalogue** (TAB): un escaparate 3D a la izquierda y todo lo que hay a la venta a la derecha. Lo que aún no toca se ve como silueta. Los números viven en `scripts/state.gd`.

| Fila | Qué hay |
|---|---|
| Herramientas | patas, calcetín, cubo, carretilla, **supercarro** eléctrico (recoge al conducir contra el montón), **aspiradora** (succiona y escupe desde lejos) |
| Equipo | paloma, abuela, becario, robot PENNY-9000, alienígena, café gratis y, solo en la ventanilla 4, la **nave nodriza** |
| Camión | volquete (se llena y con E se envía: retrocede y vuelca por la ventana lateral), caja mayor, descuento por volumen, el sobrino (lo envía solo), imán gigante (lo llena solo), nitro |
| Tú | patas rápidas, bolsillos, zapatos, rencor puro, timbre más fuerte, malos modales |

**Dos de cada, como mucho.** A partir del nivel 3 no viene nadie más: esos dos cargan más y se visten mejor (gafas de aviador, boa de plumas, capa, chistera...), hasta acabar de oro macizo. Lo que cargan entre los dos es lo mismo que cargaban antes todos, así que el ritmo no cambia y la sala va más fluida. La lista está en `Crew.WEAR` y los modelos en `art/crew.py`.

**La nave nodriza** (`scripts/mothership.gd`) es exclusiva de la ventanilla 4: entra por el techo, bebe del montón con un rayo y dispara los céntimos al Director. Si te pones debajo, también subes. Tiene tres niveles: 4.000, 7.000 y 11.000 monedas por trago.

**El camión entra rompiendo la pared** (temblor, cámara, cámara lenta, escombros) y el agujero se queda. Cada nivel de sus mejoras es una pieza nueva: pisos en la caja, ejes, escapes con fuego, alerón, bombonas, reactores, cromados de oro, cartel luminoso y el sobrino asomado al techo. El catálogo enseña tu camión con la pieza siguiente puesta.

**Horas extra:** cada cierto número de monedas pagadas (500 al principio, 40.000 al final) salta un fogonazo y todo el equipo trabaja al doble durante 20 segundos. Una barra bajo la multa dice cuánto falta.

**Penique de la suerte:** cada minuto, más o menos, sale una moneda dorada del montón. Da 15 segundos de puntos triples o un buen pellizco de golpe.

## Las cuatro ventanillas

Cada una está en una pared distinta del edificio, con su funcionario, sus colores y su oficina. Al pagar una, baja la persiana y hay que ir a la siguiente; el equipo y el camión te siguen.

| | Céntimos pagados en total | Hora del día | Sale a la venta |
|---|---|---|---|
| 1 | 50.000 | mañana | robot, imán |
| 2 | 200.000 | tarde | aspiradora, alienígena |
| 3 | 500.000 | atardecer | |
| 4 | 1.000.000 | noche | la nave nodriza y el final |

El montón es el mismo todo el juego: el millón se ve entero desde el primer segundo y nunca se rellena. Lo pagado se acumula en la oficina de cada funcionario y lo va enterrando.

**Truco técnico:** la ventanilla en uso siempre es la de delante (z = -3). Al cambiar, el edificio entero gira un cuarto de vuelta con todo lo que hay dentro, y desde dentro no se nota.

**Ritmo:** cada herramienta debe durar entre 5 y 9 minutos. En la segunda partida de Marcel la carretilla duraba más de 10 y la aspiradora solo se usaba al final, así que el supercarro llega ahora a la vez que se paga la ventanilla 1 y la aspiradora, a mitad de la 3. Un bot que siempre compra lo más barato es la referencia (`--test=economy --goal=1000000`).

**Final:** al fondo del montón está la multa original. La firmó Gerald, por el sitio donde él aparca siempre. Pagas el último céntimo y te multan por el camión. Después salen los **créditos** (`scripts/credits.gd`): qué fue de cada uno, con una historia al azar por personaje, solo de los que contrataste, y distintos cada vez.

## Técnica

- **Godot 4.8, motor Compatibility:** Windows para Steam y, más adelante, navegador.
- **El montón es un mapa de alturas** cubierto de monedas dibujadas con MultiMesh. Nada de un millón de objetos con física.
- **Las monedas en vuelo** (unos cientos) usan una física propia y sencilla. Cada una puede valer varias.
- **Fluidez:** el montón se dibuja por parcelas, con una sola pasada de sombra, y `scripts/quality.gd` baja la resolución de la sala (no la de los textos) si el ordenador no llega a 50 fps. `--test=load` y `--test=cost` miden dónde se va el tiempo.
- **La cuenta es exacta:** montón + encima + aire + suelo + pagadas = 1.000.000, siempre. Hay una prueba que lo vigila.
- Interfaz en inglés; español después, desde el mismo archivo de textos.

## Plan

1. Oficina y movimiento.
2. Montón: coger, lanzar y pagar.
3. Gerald: enfado, frases y ataque de nervios.
4. Tienda y cuatro primeras herramientas.
5. Sonido.
6. Guardado, menú y final de la ventanilla 1.
7. **Parada: jugarlo.** Si coger y lanzar no divierte, se cambia antes de seguir.
8. Tras la primera partida (30-12-2026): monedas con peso, catálogo nuevo, equipo, vehículos, camión e imán, cuatro ventanillas y final. Hecho.
9. **Parada: jugarlo entero.**
10. Ataques de Gerald (formulario 27-B, recargos), español, página de Steam y demo.
