# Re:Hero — Resumen para Tomás Lucero

Plataformero y sistemas · basado en el repo actual (17 pantallas, ~10.700 líneas de GDScript, 147 pruebas)

---

## 1. El juego en 30 segundos

- Un caballero muere emboscado por un duende y su alma renace con un poder: **quedarse con el cuerpo de quien derrota**.
- Desciende a la **Necrópolis** (catacumbas), un plataformero 2D en pixel art hecho en **Godot 4.7**.
- El bucle del juego tiene tres verbos:
  - **Explorar:** pantallas conectadas con llaves, cofres, palancas, trampas y esquirlas, que son la moneda.
  - **Pelear:** al tocar a un enemigo se entra en un combate por turnos con ventana de tiempo.
  - **Poseer:** si ganás, podés quedarte con el cuerpo del enemigo, con su aspecto y sus habilidades.
- Para progresar: lámparas (suben estadísticas y son puntos de reaparición), herrero (arma y defensa), Slix (pociones y pergaminos) y dos jefes, Malakor y el Señor de las Tinieblas.

## 2. Cómo está armado el repo

| Carpeta / archivo | Qué guarda |
|---|---|
| `estado_juego.gd` | **Autoload `EstadoJuego`**: el "cerebro" global que sobrevive a los cambios de escena. Maneja la entrada y salida del combate, la posesión, el guardado, las opciones, la música, el inventario y las estadísticas. |
| `Escenas/Main.tscn` + `main.gd` | El mundo: todas las pantallas cargadas juntas, la cámara que salta de una a otra, la escalera infinita y el abismo. |
| `Escenas/Pantallas/` | Las 17 pantallas (`pantalla_1..13`, `S1..S4`) y el `Esquema` del mapa. |
| `Escenas/Personaje/` | El jugador (`jugador.gd`) y sus shaders de daño y curación. |
| `Escenas/Plataformero/` | Enemigos del mapa, interactivos (llave, puerta, cofre, palanca, lámpara, herrero, Slix, escalera, cadáver), trampas, decoración y proyectiles. |
| `Escenas/Combate/` | Combate por turnos: `combate.gd`, HUD, eventos, kits de habilidades, jefes. |
| `Escenas/Hud y Menus/` | HUD del mapa, menús de lámpara y herrero, y trucos de depuración (`trucos.gd`). |
| `Escenas/Menus/` | Menú principal, introducción, pausa, inventario, derrota, tutorial y estilo común (`Comun/estilo_menu.gd`). |
| `Escenas/Objetos/objetos.gd` | Catálogo de pociones y pergaminos. |
| `Sprites/`, `Audio/`, `Tipografias/`, `Videos/`, `Tilesets/` | Recursos de arte y sonido. |
| `Pruebas/` | 8 suites automáticas que se corren con `correr_pruebas.gd`. |
| `Herramientas/` | Scripts de Python/Godot que generan menús, recortes y ubicación de decoración. No se exportan (`.gdignore`). |

- **Escena (`.tscn`):** un árbol de nodos guardado, por ejemplo un enemigo o una pantalla.
- **Script (`.gd`):** el comportamiento de un nodo.
- **Recurso (`.tres`):** datos reutilizables, como SpriteFrames, temas o materiales.
- **Autoload:** un nodo global que existe siempre. Hay dos: `EstadoJuego` y `Trucos`.

## 3. Cómo funciona por dentro

1. **Menú principal** (`menu_principal.gd`): nueva partida, continuar (3 ranuras), opciones y salir.
2. **Introducción** (`introduccion.gd`): 6 ilustraciones con narración. Al terminar, marca `tutorial_pendiente`.
3. **Mapa** (`main.gd`): todas las pantallas viven en una sola escena. `mostrar_pantalla()` activa la actual y apaga las otras, y la cámara se desliza al cambiar de sala.
4. **Contacto con un enemigo** → `EstadoJuego.iniciar_combate()`:
   - hace un fundido a negro;
   - **congela y oculta el mundo**, sin borrarlo;
   - agrega la escena de combate encima y pone la música de combate.
5. **Fin del combate** → `EstadoJuego.terminar_combate(resultado)`. Según el resultado:
   - `vencer`: el enemigo queda como cadáver;
   - `poseer`: el jugador toma su cuerpo y deja tirado el anterior;
   - `derrota`: aparece la pantalla "HAS CAÍDO" y revivís en la última lámpara perdiendo el 50% de las esquirlas;
   - `perdonar`: el enemigo se va del mapa.
   
   En todos los casos el mundo se reactiva tal como estaba y hay 2 segundos de tregua.
6. **Guardado** (`guardar_partida()`): un JSON por ranura en `user://partida_N.json` con una miniatura PNG. Incluye la posición, la vida, las estadísticas, el cuerpo poseído, los enemigos vencidos, los cadáveres, el inventario, los flags y el estado de cofres y puertas.

## 4. Lo importante de cada área

**Personajes y animación (Sofía)**
- El caballero sale de una sola hoja de sprites (`Sprites/Personaje/Heroe.png`) con todas sus animaciones.
- Cada enemigo tiene **dos juegos de animaciones**: el chico del mapa y el grande del combate (`frames_combate`).
- Jefes: Malakor y el Señor de las Tinieblas, con formas corruptas y transformaciones.
- Slix, el herrero y los íconos de `Sprites/Habilidades/`.

**Mundo, interfaz y sonido (Fabrizio)**
- Tileset de la Necrópolis (`Tilesets/demo.tres`), decoración y trampas.
- Fondos de combate y de la sala de Malakor (`Sprites/Combate/`).
- Introducción: ilustraciones, logo STTF y narración (`Videos/`).
- Interfaz de pergamino y cuero, banners y tipografías (Jacquard 24 para títulos, Pixelify Sans para el texto).
- Música de combate, de Malakor y de las Tinieblas, más 9 efectos (`Audio/`).

**Mapa, combate y jefes (Thomas)**
- El esquema de la Necrópolis y sus salas.
- `combate.gd`, el archivo más grande del juego (~1.100 líneas):
  - cada turno arranca con un golpe básico;
  - después hay una **ventana de 2,5 s** para encadenar habilidades con enfriamiento;
  - la **Inspiración** (cuando el héroe brilla) da un crítico con Espacio o una defensa perfecta con Shift;
  - hay **eventos** que se eligen con WASD.
- `kits_combate.gd`: las habilidades de cada cuerpo. El enemigo es un bot que elige según su vida y lo que tiene disponible.
- Malakor (`jefe_malakor.gd`), la escalera infinita (3 vueltas, con gravedad aumentada) y el abismo que oscurece.
- Corrupción del alma (= cantidad de cuerpos poseídos), las 8 estadísticas y el equilibrio.

**Plataformero y sistemas (Tomás, vos)**
- Todo lo que pasa fuera del combate y lo que conecta las piezas (detalle abajo).

## 5. Tu parte en detalle

### 5.1 El caballero — `Escenas/Personaje/jugador.gd` (~700 líneas)
- Valores principales:
  - velocidad 85, salto −250;
  - **coyote time** de 0,12 s: podés saltar un instante después de salir del borde;
  - 3 cuadros de gracia al aterrizar.
- **Escudo (L):** tiene usos limitados. Bloquea según el lado del impacto, con 4 áreas de daño (arriba, abajo, izquierda y derecha).
- **Curación (K):** se canaliza con un shader verde. El daño se muestra con otro shader y un destello de invulnerabilidad.
- **Escaleras:** lleva un contador de cuántas está tocando y anula la gravedad mientras sube.
- **8 estadísticas** (1 a 10): constitución, resistencia, fuerza, agilidad, sabiduría, inteligencia, suerte y carisma.
- **Señales** que escucha el HUD: `vida_cambiada`, `escudo_cambiado`, `inventario_cambiado`.
- Si posee un cuerpo de ataque a distancia (arquero), dispara una flecha en el cuadro 4 de la animación.
- **Dato para contar:** el mismo script mueve al caballero y a cualquier cuerpo poseído. `aplicar_cuerpo()` cambia los sprites y el kit, no el código.

### 5.2 Enemigos del mapa y posesión — `Plataformero/Enemigos/enemigo.gd`
- Cada enemigo tiene un **territorio**, una zona de detección de 112×40 px:
  - cuando te ve, le salta un **"!"** y hace una pausa de 0,35 s;
  - después te persigue sin caerse de las plataformas;
  - si salís de su zona, espera 2 s y vuelve a su lugar.
- **Tiradores** (arquero, araña): disparan desde su lugar con un alcance de 160 px.
- Al tocarlo pregunta `EstadoJuego.puede_iniciar_combate()`. Así nunca quedan dos combates a la vez ni enemigos trabados.
- **Posesión** (`terminar_combate("poseer")`):
  - guarda los sprites de mapa y de combate del enemigo y su kit;
  - el jugador "entra" en su posición;
  - en el piso queda **tirado el cuerpo anterior** (`cuerpos_abandonados`), que se guarda en la partida.
- **Dato para contar:** los cadáveres y los cuerpos abandonados persisten al guardar y cargar, con su posición exacta en el piso.

### 5.3 Lámparas, herrero, Slix, inventario y estados
- **Lámpara** (`lampara_menu.gd`): sube las 8 estadísticas con esquirlas. Precio = 8 × 1,35 por punto ya comprado, menos el descuento por sabiduría. Además es el punto de reaparición.
- **Herrero** (`herrero_menu.gd`): mejora el arma y la defensa hasta nivel 10. Si poseés un cuerpo, las mejoras **cambian de nombre e ícono** según ese cuerpo, pero suben las mismas variables. El carisma abarata los precios (−4% por punto).
- **Slix** (`tienda_slix.gd`): vende 3 pociones y 3 pergaminos. Cada compra suma confianza, y con 3 y con 6 compras baja los precios.
- **Inventario** (`objetos.gd` + `menu_inventario.gd`, tecla Tab): los objetos son "del espíritu", así que no se pierden al morir ni al cambiar de cuerpo. En combate:
  - cada objeto se usa como máximo 3 veces;
  - las pociones tienen 10 s de enfriamiento y los pergaminos 14 s.
- **Efectos de estado:** veneno, sangrado, quemadura, aturdido y protegido, con íconos y contador de turnos. Los tooltips usan el estilo de pergamino del tema global.
- `mejora_comun.gd` reúne las piezas compartidas por lámpara y herrero: filas de puntos, chispas, brasas y la llama.

### 5.4 Menús, pausa, opciones y guardado
- **Pausa (Esc):** guardar, cargar, opciones y salir. Saca una **miniatura** del momento para la ranura.
- **Opciones** (`panel_opciones.gd`, guardadas en `user://opciones.cfg`):
  - volumen general, de música y de efectos (buses de audio separados);
  - 4 resoluciones y pantalla completa;
  - **remapeo de teclas** con opción de restablecer.
- **3 ranuras de partida** (`panel_ranuras.gd`), cada una con región, fecha, tiempo jugado y miniatura.
- **Pantalla de derrota** y **fundidos** entre escenas (`cambiar_escena_con_fundido`).
- Todos los menús comparten el estilo de **cuero + pergamino + dorado** definido en `estilo_menu.gd`.

### 5.5 Trampas, introducción, tutorial, pruebas y exportación
- **Trampas:**
  - placa de presión que dispara dardos;
  - **pinchos retráctiles:** asoman como aviso, salen, lastiman y empujan unas 1,5 baldosas;
  - **zonas de telaraña:** frenan y envenenan sin matar, se cortan con 2 golpes y la araña las cruza libre;
  - paredes rompibles y objetos destructibles (urnas) que sueltan esquirlas.
- **Introducción:** 6 ilustraciones sincronizadas con la narración, con estática, fundido a negro y cartel final.
- **Tutorial** (`Menus/Tutorial/`), que se puede hacer o saltear:
  - en el **mapa**, los carteles siguen al jugador sin pausar el juego, aparecen la primera vez que te acercás a algo y no desaparecen hasta que cumplís el paso;
  - en el **combate** explica el turno, el golpe básico, el turno enemigo, la Inspiración, los eventos, los objetos y los estados.
- **Pruebas** (`Pruebas/`): **147 casos en 8 suites** que corren sin ventana (`--headless`). Cubren enemigos, estadísticas, estados de combate, guardado, inventario, mejoras, pausa y controles, y tutorial.
- **Trucos** (F10, solo desde el editor): modo dios con F9 (volar y atravesar paredes), vida al máximo, esquirlas y objetos, para probar rápido.
- **Exportación:** preset de Windows en `export_presets.cfg`. `Herramientas/` queda afuera del ejecutable.

## 6. Cómo tu código se conecta con el resto

- **Arte → código:** el enemigo carga dos `SpriteFrames` (mapa y combate). Al poseerlo, `jugador.aplicar_cuerpo()` cambia los sprites del héroe por los del enemigo, y el combate usa los `frames_combate` de ese cuerpo.
- **Tu mundo → combate de Thomas:** `iniciar_combate` le pasa al combate el kit del enemigo, la vida y las estadísticas del jugador. `terminar_combate` devuelve el resultado y la vida restante al mapa.
- **Estadísticas → combate:** la agilidad sube la chance de Inspiración, la inteligencia potencia los objetos y puede evitar gastarlos, y el herrero suma `bonus_arma` / `bonus_armadura`.
- **Sonido:** `jugador.gd` expone efectos como variables exportadas (ataque, escudo, daño, esencia, llave). `EstadoJuego` cambia de la música del mapa a la de combate y después **retoma la del mapa donde había quedado**.
- **Interfaz:** los menús y carteles de todo el juego, incluidos los del combate, usan `estilo_menu.gd` con las tipografías y colores que definió Fabrizio.

## 7. Preguntas que te pueden hacer

**Sobre tu parte**
1. *¿Cómo cambia el héroe de cuerpo sin duplicar código?*
   El jugador es uno solo. Al poseer, se cambian sus SpriteFrames y su "kit" de habilidades. El movimiento es el mismo.
2. *¿Cómo hacen para que el mapa no se reinicie después de un combate?*
   El mundo no se borra: se congela (`PROCESS_MODE_DISABLED`) y se oculta. El combate se pone encima, y al terminar se reactiva.
3. *¿Qué se guarda en una partida?*
   Un JSON con la posición, la vida, las estadísticas, el cuerpo actual, los enemigos vencidos, los cadáveres, el inventario, los flags y el estado de puertas y cofres, más una miniatura.
4. *¿Cómo detecta un enemigo al jugador?*
   Con un Area2D que marca su territorio. Al entrar muestra "!", te persigue y, si salís, vuelve a su puesto.
5. *¿Para qué sirven las pruebas automáticas?*
   Corren 147 casos sin abrir la ventana y nos avisan si un cambio rompe el guardado, el inventario, las estadísticas o el tutorial. Fueron clave al juntar versiones.

**Sobre el juego en general**
1. *¿Cómo funciona el combate?*
   Por turnos, con una ventana de 2,5 s para encadenar habilidades. La Inspiración da críticos o defensa perfecta, y el enemigo es un bot que decide según su vida.
2. *¿Cómo se dividieron el trabajo?*
   Sofía y Fabrizio hicieron todo el arte y el sonido. Thomas y yo, todo el código: él mapa, combate y jefes; yo plataformero y sistemas.
3. *¿Cómo integraron el trabajo de cuatro personas?*
   Con Git, juntando versiones y resolviendo conflictos, usando las pruebas como red de seguridad.

## 8. Cierre en 3 líneas (para decir en voz alta)

> Yo me encargué del plataformero y de los sistemas que unen todo el juego: el movimiento del caballero, los enemigos del mapa y la posesión de cuerpos.
> También programé la progresión (lámparas, herrero, Slix e inventario), los menús con guardado en tres ranuras, las trampas, la introducción y el tutorial.
> Y para que todo siga andando al juntar el trabajo del equipo, armé 147 pruebas automáticas y la exportación final.
