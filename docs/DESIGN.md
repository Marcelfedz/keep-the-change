# Keep the Change: diseño

## La idea

Te ponen una multa de aparcamiento de 10.000 $ y decides pagarla en céntimos. Un camión vuelca **un millón de monedas** dentro del Departamento de Multas y Gerald, el funcionario, tiene que contarlas.

En otros juegos del género limpias un montón. Aquí **molestas a alguien que reacciona**.

- **Público:** quien juega a *A Game About Digging a Hole* o *Shred a Billion*. Partida de 3 a 4 horas, unos 5 $, Steam.
- **Tono:** burocracia absurda, sin insultos ni crueldad. Gerald es el contrapunto serio y acaba cayendo bien.
- **Regla de oro:** cada minuto pasa algo: una mejora, un ataque de nervios, una frase o una sorpresa.

## Personajes

- **Tú:** un mapache rencoroso. En primera persona solo se ven las patas.
- **Gerald:** una tortuga con gafas y corbata. Cuanto más se agobia, más se mete en el caparazón.
- **Palomas:** ayudantes que llevan monedas a cambio de nada.

## El bucle

1. Coges monedas del montón.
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

## Herramientas

| Herramienta | Carga | Gracia |
|---|---|---|
| Patas | 5 | Gerald cuenta en voz alta |
| Calcetín usado | 40 | huele |
| Cubo | 200 | |
| Carretilla | 1.000 | |
| Soplador de hojas | chorro | ya no hace falta caminar |
| Cañón de monedas | 8.000 | puntería opcional |
| Camión volquete | 40.000 | dentro del edificio |
| Helicóptero | 150.000 | también dentro del edificio |

## Mejoras

Tarjetas grandes con icono, nivel y precio; casi sin texto.

- **Quick Paws:** coges más por golpe.
- **Deep Pockets:** cargas más.
- **Comfy Shoes:** caminas más rápido.
- **Pure Spite:** más puntos por moneda.
- **Pigeons:** palomas que trabajan solas.

## Las cuatro ventanillas

| | Céntimos | Lugar | Gerald contraataca con |
|---|---|---|---|
| 1 | 20.000 | Recepción | paciencia |
| 2 | 80.000 | Oficina | pausa del café, "ventanilla equivocada" |
| 3 | 250.000 | Archivo | formulario 27-B, recargos |
| 4 | 650.000 | Cámara acorazada | la dirección |

El montón es el mismo todo el juego: el millón se ve entero desde el primer segundo y nunca se rellena. Lo pagado se acumula en la oficina de Gerald y lo va enterrando.

**Final:** al fondo del montón está la multa original. La firmó Gerald, por el sitio donde él aparca siempre. Pagas el último céntimo y te multan por el camión.

## Técnica

- **Godot 4.8, motor Compatibility:** Windows para Steam y, más adelante, navegador.
- **El montón es un mapa de alturas** cubierto de monedas dibujadas con MultiMesh. Nada de un millón de objetos con física.
- **Las monedas en vuelo** (unos cientos) usan una física propia y sencilla. Cada una puede valer varias.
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
8. Ventanillas 2 a 4, palomas, herramientas grandes, final, página de Steam y demo.
