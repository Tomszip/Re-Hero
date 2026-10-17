# ReHero — Estado del proyecto

Plataformero 2D pixel art con combate por turnos (Godot 4.7, GL Compatibility).
Final de la materia Desarrollo de Videojuegos.

## Estructura

| Parte | Archivos |
|---|---|
| Estado global (autoload) | `estado_juego.gd` — música, punto de regreso, enemigos derrotados, stats guardados, fundido y entrada a combate |
| Mundo | `Escenas/Main.tscn` + `main.gd` — pantallas dentro de `Region`, cámara por pantalla |
| Jugador | `Escenas/Personaje/jugador.gd` — movimiento, salto con coyote time, escaleras, escudo, curación, interacción |
| Enemigos (plataformero) | `Escenas/Plataformero/Enemigos/enemigo.tscn` (duende guerrero) + `enemigo.gd`; `arquero.tscn` hereda de `enemigo.tscn` |
| Combate | `Escenas/Combate/Combate.tscn` + `combate.gd` — turnos, 3 habilidades con cooldown, posesión |
| Menú principal | `Escenas/Menus/MenuPrincipal.tscn` + `menu_principal.gd` (escena inicial del juego) |
| Menús | Herrero (mejoras), Lámpara (subir stats con esquirlas), HUD |
| Sprites | `Heroe.png` (grilla 91x64). Enemigos: `Duende_mundo/combate.png`, `Arquero_mundo/combate.png` |
| Herramientas | `Herramientas/armar_enemigos.py`, `Herramientas/construir_menu.gd` + fuentes en `Herramientas/fuentes/` (carpeta ignorada por Godot) |
| Tipografías | `Tipografias/`: Jacquard 24 y Pixelify Sans (Google Fonts, licencia SIL OFL 1.1, archivos OFL incluidos) |

### Hoja del héroe (`Heroe.png`)

Tira **secuencial** (las animaciones siguen de una fila a la otra), (fila, columna):
Correr (0,0)…(1,2) · Ataque Correr (1,3)…(3,0) · Salto (3,1)…(4,1) · Idle (4,2)…(5,1) ·
Escudo (5,2)…(6,1) · Bloqueo (6,2)…(7,1) · Descanso (9,1)…(10,0) · Muerte (10,1)…(11,4) ·
Escudo Correr (12,0)…(13,0) · Ataque (14,0)…(14,4).

### Hojas de enemigos

Armadas por `Herramientas/armar_enemigos.py` desde tiras generadas con IA (una por animación,
fondo magenta #FF00FF) en `Herramientas/fuentes/`. Cada enemigo está configurado en `ENEMIGOS`
dentro del script (qué tira es cada animación y cuáles son provisorias).

| Enemigo | Tiras propias | Provisorias | Hojas |
|---|---|---|---|
| Duende guerrero | Idle, Correr, Ataque, Muerte, Bloqueo | Escudo, Descanso, Salto… (reusan frames) | `Duende_mundo.png`, `Duende_combate.png` |
| Duende arquero | Idle, Correr, Ataque (= disparo), Muerte, Bloqueo (= herido) | Escudo, Descanso, Salto… (reusan frames) | `Arquero_mundo.png`, `Arquero_combate.png` |
| Flecha (proyectil) | Volar (3 frames) | — | `Flecha_mundo.png`, `Flecha_combate.png` |

- Hoja *mundo*: plataformero y posesión, escala 1 real, 23 px de alto (igual que el héroe).
- Hoja *combate*: escena de combate, escala 1, 66 px de alto.
- Los pies quedan en el centro-abajo de cada celda; el juego calcula el offset solo
  (`Enemigo.offset_pies`), no hay que tocar offsets a mano al regenerar.
- Todos los frames miran **a la izquierda**; en el juego se espeja con `flip_h` / `scale.x = -1`.
- Mismos nombres de animación que el héroe, así funciona la posesión.

Regenerar: `python Herramientas/armar_enemigos.py` (todos) o `python Herramientas/armar_enemigos.py arquero`.
**Agregar una animación**: guardar la tira en `fuentes/`, sumarla a `"tiras"` del enemigo y sacarla de `"provisorias"`.

**Agregar un tipo de enemigo nuevo**: (1) tiras en `fuentes/` + entrada en `ENEMIGOS`; (2) correr el script;
(3) escena heredada de `enemigo.tscn` cambiando `Sprite2D.sprite_frames` y `frames_combate` (ver `arquero.tscn`).

## Registro de cambios

### 2026-10-17 (2) — Menú principal (etapa 1)
- Basado en el diseño del amigo `Menu Inicio Medieval.dc.html` (maqueta HTML), reconstruido con nodos de Godot.
- **Portada**: tomo cerrado flotando + "PULSA CUALQUIER TECLA" titilando. Cualquier tecla o clic abre el libro.
- **Libro abierto** (se abre en 4 cuadros): página izquierda con la lámina del caballero (con aura azul animada);
  página derecha con Nueva partida / Continuar / Opciones / Salir y descripción con efecto máquina de escribir.
  Ambientación: antorchas que titilan, brasas que suben, cintas marcador que se mecen, viñeta.
- Navegación: W/S o flechas, Enter/clic para aceptar, Esc para cerrar el tomo o volver de Opciones.
- **Nueva partida**: `EstadoJuego.nueva_partida()` reinicia el estado y entra al juego con fundido.
- **Continuar**: deshabilitado hasta que exista el guardado de partida.
- **Opciones**: volumen general y de música (nuevo bus de audio `Musica` en `default_bus_layout.tres`); se guardan en
  `user://opciones.cfg` y se aplican al arrancar.
- **Salir**: cierra el juego. El menú es ahora la escena inicial (`run/main_scene`).
- La escena la genera `Herramientas/construir_menu.gd` (más confiable que escribir el `.tscn` a mano). **Si se edita la
  escena a mano en Godot, no volver a correr el constructor** (pisa los cambios).
- Ilustración: `Sprites/Menu/lamina_caballero.png`, recorte del `key-art.png` con el mismo encuadre del diseño (así no
  aparecen las flechas de carrusel que tenía la captura). Ideal: pedir el original limpio.
- Detalles resueltos: degradados con filtro suave (el proyecto usa "nearest" y se veían escalones); textos de al menos
  10 px (debajo, en Pixelify Sans la "C" parece "O"); las fuentes no tienen flechas ni ◆, así que los rombos se dibujan.


### 2026-10-17 — Arquero completo + flecha en combate
- Tiras nuevas: `arquero_herido.png` (4), `arquero_muerte.png` (8, suelta el arco y queda tirado) y
  `arquero_flecha.png` (3). El arquero ya no tiene animaciones provisorias importantes.
- **Estatura del arquero = la del héroe** (23 px mundo / 66 px combate, igual que el guerrero). Se revirtió el ajuste
  anterior (29/82) que lo dejaba más alto que el héroe.
- `armar_enemigos.py`: soporte de **proyectiles** (`PROYECTILES`, se escalan por el largo y se centran en la celda) y
  mejor unión de pedacitos sueltos (las líneas de movimiento de la flecha). Genera `Flecha_mundo.png` (14 px) y
  `Flecha_combate.png` (~34 px) con su `.tres` (animación `Volar`).
- **Combate**: el arquero dispara una flecha real: sale del arco en el frame en que suelta la cuerda, vuela hasta el héroe
  y el daño se aplica al llegar.
- **Combate**: el enemigo **reacciona cuando el héroe le pega** (animación `Bloqueo`): el guerrero bloquea con el escudo y
  el arquero acusa el golpe (tira de herido). Si el golpe lo mata, pasa directo a `Muerte`.
- Verificado en el juego: tamaños en mundo y combate, vuelo de la flecha, daño al impactar y reacción al golpe.


### 2026-10-12 (3) — Vista previa en el editor + tamaño del arquero
- **El editor ahora muestra a los enemigos igual que el juego** (`enemigo.gd` es `@tool` solo para la vista previa):
  pies en su lugar y orientación de `mira_a_la_derecha`. Antes ambas cosas se aplicaban recién al jugar, por eso el arquero
  de Pantalla5 se veía mirando a la izquierda en el editor y los enemigos se ubicaban "a ojo" mal.
- **Enemigos que se caían de las tablas**: las tablas son plataformas de una vía; si el cuerpo del enemigo arranca metido
  en la tabla, la atraviesa. Con la vista previa correcta alcanza con apoyar los pies del sprite sobre la tabla.
  Arquero de Pantalla2 subido a (21, -20): queda sobre la tabla colgante más baja.
- **Arquero del mismo tamaño que el guerrero**: antes medían lo mismo de alto pero el arquero (erguido y flaco) se veía
  mucho más chico. Ahora usa la misma escala de dibujo que el guerrero: 29 px en el mundo y 82 px en combate.
- `offset_pies` pasó de `EstadoJuego` a `Enemigo.offset_pies` (el script del enemigo ahora tiene `class_name Enemigo`).


### 2026-10-12 (2) — Orientación de enemigos + arquero en Pantalla2
- Nueva opción **`mira_a_la_derecha`** en el Inspector de cualquier enemigo: hacia dónde mira mientras espera y al
  volver a su lugar (por defecto, izquierda). Conviene apuntarla hacia donde aparece el héroe.
- Arquero de Pantalla5 ahora mira a la derecha (hacia la escalera por donde sube el héroe).
- Nuevo arquero en **Pantalla2** (120, -20): sobre la tabla colgante más baja del andamio de la derecha, lejos de la
  fragua del herrero. Verificado: aparece apoyado y con la orientación correcta.


### 2026-10-12 — Duende arquero
- Tiras de IA del arquero: `arquero_idle.png` (5), `arquero_correr.png` (8, con pasos bien marcados) y
  `arquero_disparo.png` (6: saca la flecha, la carga, tensa, suelta con el arco vacío, baja el arco).
- `armar_duende.py` → **`armar_enemigos.py`**: sirve para cualquier enemigo (config `ENEMIGOS`). Une al frame
  más cercano los pedacitos sueltos (ej. líneas de movimiento del disparo). Volvió la provisoria "caída".
- **Cada enemigo lleva sus sprites de combate** (`frames_combate`) y si ataca a distancia (`ataque_a_distancia`).
  `EstadoJuego.iniciar_combate` los guarda y `combate.gd` muestra al enemigo correcto. El arquero dispara desde su lugar.
- **Posesión** según el enemigo vencido (`EstadoJuego.frames_poseido`).
- Offsets de pies calculados por código (`Enemigo.offset_pies`); se quitaron los offsets fijos de las escenas
  (de paso se corrigió medio píxel de desfase del duende).
- Nueva escena `arquero.tscn` (hereda de `enemigo.tscn`). Primer arquero en **Pantalla5** (-200, -92): rellano de arriba
  a la izquierda, donde termina la escalera (posición elevada, pensando en que después dispare).
- Mismo comportamiento que el guerrero en el plataformero (territorio, persigue, combate al tocar). Verificado en el juego:
  mundo, combate (sprites y disparo sin embestida), regreso al duende con sus sprites y posesión del arquero.


### 2026-10-10 (2) — Territorio del enemigo
- Posiciones de enemigos ajustadas a mano por el usuario en Pantalla7, 8 y 9 (se respetan; no tocar).
- **La zona de detección ahora es un territorio fijo** alrededor de la posición inicial (antes viajaba con el enemigo,
  así que nunca se "salía" de ella). Más chica: 112x40 (antes 180x48).
- Nuevo estado `ESPERANDO`: al salir el jugador del territorio, el enemigo se queda quieto mirándolo `tiempo_espera`
  segundos (2 por defecto) y después vuelve. Si el jugador vuelve a entrar mientras espera o regresa, lo persigue de nuevo.
- Al volver se acomoda exacto en su posición inicial. Se quitó `distancia_perder_interes`.
- Ajustables por enemigo en el Inspector: `tamano_zona_deteccion`, `tiempo_espera`, velocidades, `tiempo_alerta`.


### 2026-10-10 — Muerte y Bloqueo + ubicación de enemigos
- Tiras de IA nuevas integradas: **Muerte** (8 frames, termina tirado en el piso) y **Bloqueo** (5 frames, un solo escudo
  y chispa). Se borraron las versiones provisorias (caída por rotación y destello).
- Enemigo derrotado: ahora cae hasta apoyarse en el piso antes de quedarse quieto (antes quedaba flotando ~6 px).
- **Enemigos reubicados** con criterio (pisos anchos, custodiando algo, separados, sin enemigos en zonas seguras):

  | Pantalla | Posición | Qué hace |
  |---|---|---|
  | 1 (inicio) | (195, 125) | cuida el cofre de abajo a la derecha |
  | 2 (herrero) | — | zona segura |
  | 3 | (-135, -72) | cuida los 3 cofres del piso de arriba |
  | 4 | (40, 128) | pasillo entre las dos puertas |
  | 5 | (60, 2) | rellano central entre las escaleras |
  | 6 | — | sala de plataformas con pinchos (el desafío es el salto) |
  | 7 | (0, 128) | piso de abajo de las celdas, entre las cajas (lejos de la lámpara) |
  | 8 | (-160, 128) y (158, 128) | bloque de celdas: 2 guardias separados (antes 4 en fila, uno caía fuera del mapa) |
  | 9 | (40, 128) | piso de abajo (antes en una tabla colgante chica) |
  | Secretas S1–S4 | — | salas de premio |

  Verificado en el juego: los 8 aparecen apoyados en el piso; persecución y paso a combate siguen funcionando.


### 2026-10-09 (4) — Tamaño del duende + enemigo en la pantalla inicial
- Duende del plataformero achicado de 28 a 23 px de alto: mismo tamaño que el héroe (42 px × 0,556).
- Nuevo enemigo en **Pantalla1** (`Enemigos/Enemigo`, posición 195,125): abajo a la derecha,
  cuidando el cofre, lejos del punto de inicio del jugador. Probado: detecta, persigue y entra a combate.


### 2026-10-09 (3) — Duende con tiras generadas por IA
- Los intentos anteriores convirtiendo la hoja jpg dibujada se veían mal (borrosos, cara al revés,
  mancha marrón a tamaño chico). Se descartaron (`generar_duende.py`, `convertir_hoja_enemigo.py`).
- Nuevas tiras hechas con IA, todas mirando a la izquierda, fondo magenta: Idle (5), Correr (8), Ataque (5).
- `Herramientas/armar_duende.py`: quita el magenta sin borde, separa frames, iguala la escala entre
  tiras, reduce con promedio, paleta común (preservando el tajo y los ojos) y alinea por los pies.
- **Provisorias** (hasta tener sus tiras): Muerte = el Idle cayendo de espaldas (rotación);
  Bloqueo = destello y paso atrás; Escudo/Descanso = Idle; Escudo Correr/Salto = Correr; Ataque Correr = Ataque.
- Combate: el duende se muestra a escala 1 (antes 1.6). Verificado en el juego: mundo, persecución, combate y posesión.

### 2026-10-09 — Enemigo duende + detección y persecución
- Primera conversión de la hoja del duende a la grilla del héroe (reemplazada luego, ver arriba).
- `enemigo_sprite_frames.tres` tenía un mapeo de frames incorrecto (p. ej. "Muerte" solo usaba la fila 11).
- **Enemigo reescrito** como `CharacterBody2D` con máquina de estados:
  `QUIETO → ALERTA → PERSIGUIENDO → (VOLVIENDO) → EN_COMBATE`, y `DERROTADO`.
  - `ZonaDeteccion` (Area2D invisible): si el jugador entra, el enemigo hace una pausa corta y lo persigue (ver cambio 2026-10-10 (2)).
  - `ZonaContacto` (Area2D chica): al tocar al jugador se inicia el combate.
  - `DetectorBorde` (RayCast2D): no se cae de las plataformas.
  - Parámetros exportados: velocidades, tiempo de alerta, distancia, no caerse.
- **Entrada a combate centralizada** en `EstadoJuego.iniciar_combate()` con fundido a negro
  (`cambiar_escena_con_fundido`). La vuelta de combate a `Main` también usa el fundido.
- **ID de enemigo automático**: si `id_enemigo` queda vacío se usa la ruta del nodo.
  Antes los 4 enemigos de Pantalla8 compartían el id `enemigo_pantalla1`, así que al vencer a uno quedaban todos muertos.
- Probado ejecutando el juego: detección, persecución, freno en borde y paso a combate funcionan.

## Problemas conocidos / pendientes

Prioridad alta (afectan cómo se juega):
- [ ] **Vida en combate**: `combate.gd` arranca con 100 de vida fija e ignora `EstadoJuego.hp_guardado` y el máximo real
      (`90 + constitucion*10`). La vida perdida en combate tampoco vuelve al plataformero.
- [ ] **Mejoras del herrero no llegan al combate**: `combate.gd` lee `bonus_arma_guardado`, `fuerza_guardada`,
      `bonus_armadura_guardado` y `resistencia_guardada`, que no existen en `EstadoJuego` → siempre valores por defecto.
- [ ] **No hay derrota en combate**: si la vida llega a 0 el combate sigue.
- [ ] **No hay game over / reaparición** en el plataformero: al morir el héroe queda tirado.

Arquero:
- [ ] Disparos en el **plataformero**. **Decidir** si la flecha hace daño (recomendado: el arquero mantiene distancia y
      dispara) o si inicia el combate. Ya están los sprites (`flecha_mundo_frames.tres`); base: `Trampas/dardo.tscn`.

Prioridad media (completan el juego):
- [ ] Menú principal / pantalla de título y menú de pausa.
- [ ] Guardado de partida (hoy todo vive en memoria y se pierde al cerrar).
- [ ] Música propia de combate y sonidos del duende.
- [ ] Todos los enemigos tienen la misma vida (100) y daño (10): parametrizarlos por enemigo (ej. más fuertes en Pantalla8).
- [ ] El enemigo no usa "Bloqueo" en combate (podría bloquear a veces y reducir el daño).

Prioridad baja / prolijidad:
- [ ] Tira de **Correr** con poco movimiento de piernas (parece deslizarse); regenerar con pasos marcados.
- [ ] Tiras opcionales para Escudo, Salto y Descanso (hoy reusan Idle/Correr; solo se ven con el héroe poseído).
- [ ] Archivos `*.tmp` del editor commiteados → agregar `*.tmp` al `.gitignore` y borrarlos del repo.
- [ ] `Sprites/EnemigosSprites.png` (placeholder viejo) y `Herramientas/fuentes/duende_hoja.jpg` ya no se usan.
- [ ] README casi vacío (agregar controles, cómo correrlo, créditos de assets).

## Prompt para las tiras (IA de imágenes)
Adjuntar: imagen del duende (`fuentes/duende_referencia.webp`) + la fila del héroe de esa animación.
Pedir: pixel art, una fila de N frames, **todos mirando a la izquierda**, mismo tamaño y misma línea
de pies, sin antialias, contorno oscuro de 1 px, **fondo magenta plano #FF00FF**, sin texto ni grilla.
Guardar en PNG (no jpg) en `Herramientas/fuentes/`.

## Menú principal: próximos pasos (etapa 2)
- [ ] Pestaña **Crónica** con las estadísticas reales del héroe (vida, esquirlas, llaves, constitución, fuerza...).
- [ ] **Continuar** cuando exista el guardado de partida (y mostrar en qué pantalla quedó).
- [ ] **Menú de pausa** con el mismo estilo de libro (Esc en el juego): continuar, opciones, volver al menú.
- [ ] Pestañas Mapa y Reliquias: solo si el juego llega a tener esos sistemas.
- [ ] Pedir al amigo el `key-art.png` original sin las flechas de carrusel.

## Ideas próximas
- Más tipos de enemigo reutilizando la misma grilla y el script de conversión.
- Que cada enemigo pase sus stats (vida, daño, sprite) al combate vía `EstadoJuego`.
