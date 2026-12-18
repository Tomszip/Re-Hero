# Prompts para Sofía y Fabrizio

Uso: adjuntar el repositorio actualizado (zip o enlace de GitHub) y pegar el prompt completo de la persona.

---

## Prompt de Sofía Acosta

```
Te adjunto el repositorio completo de "Re:Hero", un videojuego hecho en Godot 4.7 por el equipo STTF para el trabajo final de Desarrollo de Videojuegos. El equipo se dividió así:
- Arte y sonido: Sofía Acosta (personajes y animación) y Fabrizio Lasas (mundo, interfaz y sonido).
- Programación: Thomas Fernandez (mapa, combate y jefes) y Tomás Lucero (plataformero y sistemas).

Soy Sofía Acosta. Vamos a presentar el juego y necesito poder explicar bien mi parte, pero también entender lo básico de lo que hicieron los demás, para poder responder si me preguntan. No programo, así que explicame todo en lenguaje simple.

MI PARTE (personajes y animación):
1. El caballero (el héroe) y todas sus animaciones. Buscá en Sprites/Personaje/.
2. Los enemigos de las catacumbas: duendes (guerrero y arquero), zombi, esqueleto, guerrero esqueleto y araña. Buscá en Sprites/Enemigos/.
3. Cada personaje en dos versiones: la del mapa (plataformero) y la del combate por turnos.
4. Los jefes: Malakor y el Señor de las Tinieblas, con sus formas corruptas y transformaciones. Buscá en Sprites/Enemigos/Malakor/ y en Herramientas/fuentes/ (si está en el repo). Leé también DISENO_TINIEBLAS.md.
5. Slix (el comerciante), el herrero y los íconos de habilidades y objetos. Buscá en Sprites/Slix_*.png, Sprites/Plataformero/Herrero*.png y Sprites/Habilidades/.

ANTES DE RESPONDER:
- Escaneá el repositorio. Leé primero README.md, STATUS.md (tiene el registro de cambios desde el principio), CONTEXTO.md y DISENO_COMBATE.md. Después recorré las carpetas.
- Ignorá la carpeta .godot/ y los archivos .import y .uid: los genera Godot solo.
- Basate únicamente en lo que esté en el repositorio. Si algo no lo encontrás, decilo en vez de suponerlo.

ARMÁ LA RESPUESTA EN ESTE ORDEN, con viñetas cortas (una idea por viñeta, nada de párrafos largos):

1. El juego en 30 segundos: de qué trata y cómo es el bucle de juego (explorar, pelear, poseer cuerpos).

2. Cómo está armado el repositorio: una línea por carpeta principal (Escenas, Sprites, Audio, Tipografias, Videos, Tilesets, Pruebas, Herramientas y el archivo estado_juego.gd) diciendo qué guarda. Explicá con palabras simples qué es una escena (.tscn), un script (.gd), un recurso (.tres) y qué es un "autoload" como EstadoJuego.

3. Cómo funciona por dentro, sin código: el recorrido menú principal → introducción → mapa → combate → posesión → guardado. Para cada paso, qué escena o script lo maneja.

4. Lo importante de cada área del equipo, 3 o 4 viñetas por área, para que pueda hablar un poco de todo:
   - Personajes y animación (Sofía)
   - Mundo, interfaz y sonido (Fabrizio)
   - Mapa, combate y jefes (Thomas)
   - Plataformero y sistemas (Tomás)

5. Mi parte en detalle. Para cada uno de mis 5 puntos:
   - dónde está en el repositorio (carpeta y archivos),
   - cómo lo usa el juego (qué escena o script lo carga y en qué momento aparece en pantalla),
   - un dato concreto que pueda contar en la presentación (por ejemplo: cuántas animaciones tiene el caballero y cuáles, cuántos cuadros tiene una animación, en qué se diferencia la versión de mapa de la de combate, cuántos íconos de habilidades hay).

6. Cómo se conecta mi trabajo con el código: 3 a 5 ejemplos concretos de cómo la programación usa lo que hice. Por ejemplo, qué animación se reproduce cuando el héroe ataca o recibe daño, o cómo el juego cambia el aspecto del héroe cuando posee el cuerpo de un enemigo.

7. Preguntas que me pueden hacer: 5 preguntas probables del profesor sobre mi parte y 3 sobre el juego en general, cada una con una respuesta corta.

8. Cierre: un resumen de 3 líneas de mi aporte que pueda decir en voz alta.

FORMATO: español rioplatense, claro y directo, pensado para alguien que no programa. Sin bloques de código (si hace falta mostrar algo, como máximo 3 líneas). Que toda la respuesta entre en unas 2 páginas.
```

---

## Prompt de Fabrizio Lasas

```
Te adjunto el repositorio completo de "Re:Hero", un videojuego hecho en Godot 4.7 por el equipo STTF para el trabajo final de Desarrollo de Videojuegos. El equipo se dividió así:
- Arte y sonido: Sofía Acosta (personajes y animación) y Fabrizio Lasas (mundo, interfaz y sonido).
- Programación: Thomas Fernandez (mapa, combate y jefes) y Tomás Lucero (plataformero y sistemas).

Soy Fabrizio Lasas. Vamos a presentar el juego y necesito poder explicar bien mi parte, pero también entender lo básico de lo que hicieron los demás, para poder responder si me preguntan. No programo, así que explicame todo en lenguaje simple.

MI PARTE (mundo, interfaz y sonido):
1. El tileset de la Necrópolis, la decoración y las trampas (antorchas, telarañas, pinchos, cofres, palancas, escaleras). Buscá en Sprites/Tileset/, Tilesets/ y Sprites/Plataformero/.
2. Los fondos de combate y la sala de Malakor. Buscá en Sprites/Combate/.
3. La introducción: las ilustraciones, el logo STTF y la narración. Buscá en Videos/ y Videos/Imagenes/.
4. La interfaz: los carteles, los menús con estilo de pergamino y cuero, los banners y las tipografías. Buscá en Sprites/Hud/, Sprites/Menu/, Sprites/Banners/, Tipografias/ y Escenas/Menus/Comun/estilo_menu.gd.
5. La música de combate y de los jefes, y los efectos de sonido. Buscá en Audio/.

ANTES DE RESPONDER:
- Escaneá el repositorio. Leé primero README.md, STATUS.md (tiene el registro de cambios desde el principio), CONTEXTO.md y DISENO_COMBATE.md. Después recorré las carpetas.
- Ignorá la carpeta .godot/ y los archivos .import y .uid: los genera Godot solo.
- Basate únicamente en lo que esté en el repositorio. Si algo no lo encontrás, decilo en vez de suponerlo.

ARMÁ LA RESPUESTA EN ESTE ORDEN, con viñetas cortas (una idea por viñeta, nada de párrafos largos):

1. El juego en 30 segundos: de qué trata y cómo es el bucle de juego (explorar, pelear, poseer cuerpos).

2. Cómo está armado el repositorio: una línea por carpeta principal (Escenas, Sprites, Audio, Tipografias, Videos, Tilesets, Pruebas, Herramientas y el archivo estado_juego.gd) diciendo qué guarda. Explicá con palabras simples qué es una escena (.tscn), un script (.gd), un recurso (.tres) y qué es un "autoload" como EstadoJuego.

3. Cómo funciona por dentro, sin código: el recorrido menú principal → introducción → mapa → combate → posesión → guardado. Para cada paso, qué escena o script lo maneja.

4. Lo importante de cada área del equipo, 3 o 4 viñetas por área, para que pueda hablar un poco de todo:
   - Personajes y animación (Sofía)
   - Mundo, interfaz y sonido (Fabrizio)
   - Mapa, combate y jefes (Thomas)
   - Plataformero y sistemas (Tomás)

5. Mi parte en detalle. Para cada uno de mis 5 puntos:
   - dónde está en el repositorio (carpeta y archivos),
   - cómo lo usa el juego (qué escena o script lo carga y en qué momento aparece en pantalla o se escucha),
   - un dato concreto que pueda contar en la presentación (por ejemplo: cuántas pantallas usan el tileset, qué tipografía usa cada parte de la interfaz, cuándo suena cada música y cada efecto, cuántas ilustraciones tiene la introducción).

6. Cómo se conecta mi trabajo con el código: 3 a 5 ejemplos concretos de cómo la programación usa lo que hice. Por ejemplo, qué script reproduce la música cuando empieza un combate o aparece Malakor, cómo se arma el estilo de pergamino de los menús, o cómo el tileset define por dónde se puede caminar.

7. Preguntas que me pueden hacer: 5 preguntas probables del profesor sobre mi parte y 3 sobre el juego en general, cada una con una respuesta corta.

8. Cierre: un resumen de 3 líneas de mi aporte que pueda decir en voz alta.

FORMATO: español rioplatense, claro y directo, pensado para alguien que no programa. Sin bloques de código (si hace falta mostrar algo, como máximo 3 líneas). Que toda la respuesta entre en unas 2 páginas.
```
