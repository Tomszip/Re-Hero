# ReHero — Estado del proyecto

Plataformero 2D pixel art con combate por turnos (Godot 4.7, GL Compatibility).
Final de la materia Desarrollo de Videojuegos.

## ▶ Próxima sesión: empezar por acá (actualizado 2026-12-18, día de la entrega)

**Dónde quedamos:** versión final subida a `Tomszip/Re-Hero` (`main`). Hecho y probado: tutorial del plataformero y
del combate, tooltips con estilo, unión con la v12 de Tomás y la presentación (`Herramientas/presentacion/`).
Lo siguiente, por orden: **unir la próxima versión de Tomás** → **final de la demo + créditos** → **sacar `print`
de depuración** → **partida completa + exportación final**. Detalle en "Pendientes del juego".

Quién es quién (equipo STTF):
- El usuario que trabaja con Claude es **Tomás Lucero** (GitHub `Tomszip`): plataformero y sistemas.
- "**Tomás**" en este archivo = el compañero **Thomas Fernandez**: jefes, combate, música de combate/jefe y sala de
  Malakor. **No tocar su parte**; si hace falta, cambio mínimo y anotado para él.
- Arte y sonido: Sofía Acosta y Fabrizio Lasas.

Repo y ramas:
- Rama de trabajo: `union-tomas` (incluye la v12 de Tomás). Se sube con `git push mio union-tomas:main`
  (`mio` = https://github.com/Tomszip/Re-Hero.git). `origin` (CalIBack/Re-Hero) quedó viejo y no se toca.
- Ramas en pausa (no están en el juego): `zona2-cienaga`, `sonidos-enemigos`, `rompibles-catacumbas`.
- **Nunca commitear** `Herramientas/fuentes/catacumbas/jefe/` (arte del jefe de Tomás, se copia a mano entre PCs).
- `Versiones/` (zips de otros integrantes) y `Exportar/` (ejecutables) están ignoradas: no viajan con git.

Probar:
- Pruebas: `<Godot_console> --headless --path . -s res://Pruebas/correr_pruebas.gd` → **147 casos OK**
  (una suite sola: agregar `-- prueba_tutorial`). Reimportar: `<Godot_console> --headless --path . --import`.
- Capturas para revisar cambios: script SceneTree en una carpeta temporal (fuera del proyecto) que llama
  `EstadoJuego.nueva_partida()`, cambia a `res://Escenas/Main.tscn`, espera con `create_timer(s, true, false, true)`
  y guarda `root.get_texture().get_image()` después de `await RenderingServer.frame_post_draw`. Correrlo sin
  `--headless` (con ventana) para que dibuje.
- Godot en la PC de siempre: `C:/Users/Usuario/Downloads/Godot_v4.7.1-stable_win64.exe/Godot_v4.7.1-stable_win64_console.exe`.
  En otra PC: bajar **Godot 4.7.1 estándar** (no .NET) y usar el `_console.exe`.
- Godot en la segunda PC (usuario `iglucero`, repo en `Escritorio/unv/ReHero`): hay **4.7.2**, no 4.7.1:
  `C:/Users/iglucero/OneDrive - FARMAPLUS/Escritorio/unv/VideojDesa/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe`.
  Reimporta sin cambiar contenido (los `.import` salen "modificados" sólo por fin de línea, `core.autocrlf=true`:
  no commitearlos). Ahí no está `Herramientas/fuentes/catacumbas/jefe/` ni las ramas en pausa (eran locales).
- Prueba inestable: "Tutorial › primero explica el turno" falla a veces (2 de 5 corridas el 2026-12-18) porque una
  Inspiración natural al empezar el combate tiene más prioridad que "TU TURNO" (`PRIORIDAD` en `tutorial_combate.gd`).

Forma de trabajo acordada:
- Hablar en español; los prompts para IAs de imágenes, en inglés.
- Preguntar ante cualquier duda; mostrar (captura) antes de ubicar cosas en el mapa.
- Sacar captura después de implementar y analizarla.
- Respetar las posiciones de enemigos y objetos puestas a mano.
- Un commit por funcionalidad, con STATUS.md al día.
- Subir (push) solo cuando el usuario lo pida.
- Archivos temporales en una carpeta temporal, nunca en el proyecto.

## Estructura

| Parte | Archivos |
|---|---|
| Estado global (autoload) | `estado_juego.gd` — música, opciones, fundido, posesión y combate (pausa el mundo y monta el combate encima) |
| Mundo | `Escenas/Main.tscn` + `main.gd` — pantallas dentro de `Region`, cámara por pantalla |
| Jugador | `Escenas/Personaje/jugador.gd` — movimiento, salto con coyote time, escaleras, escudo, curación, interacción |
| Enemigos (plataformero) | `Escenas/Plataformero/Enemigos/enemigo.tscn` (duende guerrero) + `enemigo.gd`; `arquero.tscn` hereda de `enemigo.tscn` |
| Proyectiles | `Escenas/Plataformero/Proyectiles/flecha.tscn` + `flecha.gd` (flechas de enemigos y del jugador poseyendo un arquero) |
| Combate | `Escenas/Combate/Combate.tscn` + `combate.gd` (turnos con ventana, bot enemigo) + `kits_combate.gd` (habilidades de cada cuerpo) + `hud_combate.gd` (interfaz) |
| Derrota | `Escenas/Menus/PantallaDerrota.tscn` + `pantalla_derrota.gd` ("HAS CAÍDO": revivir en la última lámpara o volver al menú) |
| Menú principal | `Escenas/Menus/MenuPrincipal.tscn` + `menu_principal.gd` (escena inicial del juego) |
| Objetos y Slix | `Escenas/Objetos/objetos.gd` (catálogo de pociones y pergaminos), `Escenas/Menus/menu_inventario.gd` (TAB), `Escenas/Plataformero/Interactivos/Slix/` (NPC `slix.tscn` + `tienda_slix.gd`). Cantidades y confianza en `EstadoJuego.inventario` / `confianza_slix` |
| Pausa, opciones y partidas | `Escenas/Menus/menu_pausa.gd` (ventana de pausa, también la usa el menú principal) + `Menus/Comun/` (`panel_opciones.gd`, `panel_ranuras.gd`, `estilo_menu.gd`). Lógica en `estado_juego.gd` |
| Menús | Herrero (mejoras, cambian según el cuerpo poseído), Lámpara (subir stats con esquirlas), HUD |
| Trampas y decoración | `Escenas/Plataformero/Trampas/` (dardos con placa, `pinchos`, `telarana_zona`) y `Escenas/Plataformero/Decoracion/decoracion.tscn` (antorchas, sarcófagos, telarañas colgantes) |
| Sprites | `Sprites/Personaje/Heroe.png` (grilla 91x64). Enemigos: `Sprites/Enemigos/<Enemigo>/<Enemigo>_mundo.png` y `_combate.png` (ver tabla de abajo) |
| Herramientas | `Herramientas/armar_enemigos.py` (hojas de enemigos), `armar_pinchos.py`, `armar_decoracion.py`, `construir_menu.gd` + fuentes en `Herramientas/fuentes/` y la presentación en `Herramientas/presentacion/` (carpeta ignorada por Godot) |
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
| Zombi | Idle, Correr, Ataque, Ataque Fuerte (mordisco), Herido, Muerte, Levantarse | Bloqueo (= Herido), Escudo, Salto… | `Zombi_mundo.png`, `Zombi_combate.png` |
| Esqueleto | Idle, Correr, Ataque, Bloqueo (espadas cruzadas), Herido, Muerte, Levantarse | Escudo (= Bloqueo), Salto… | `Esqueleto_mundo.png`, `Esqueleto_combate.png` |
| Guerrero esqueleto | Idle, Correr, Ataque (estocada), Ataque Fuerte (escudazo), Bloqueo, Herido, Muerte | Escudo (= Bloqueo), Salto… | `Guerrero_mundo.png`, `Guerrero_combate.png` |
| Araña | Idle, Correr, Ataque, Herido, Muerte | Bloqueo (= Herido), Escudo, Salto… | `Arana_mundo.png`, `Arana_combate.png` |
| Telaraña (proyectil) | Volar (4 frames) | — | `Telarana_mundo.png`, `Telarana_combate.png` |
| Flecha (proyectil) | Volar (3 frames) | — | `Flecha_mundo.png`, `Flecha_combate.png` |

- Hoja *mundo*: plataformero y posesión, escala 1 real, 23 px de alto (igual que el héroe).
- Hoja *combate*: escena de combate, **63 px de alto a escala 1** (`ALTO_COMBATE` en el script,
  `ESCALA_SPRITES` = 1 en `combate.gd`): mismo tamaño en pantalla que el caballero pero más definida.
  Historial: 66 px x1 (muy detallado) → 42 px x1,5 (mismo píxel que el héroe, demasiado pixelado) → 63 px x1.
- Opción `"anclaje": "cuerpo"` en una tira: alinea los frames por el centro del cuerpo en vez de por los pies
  (para Idle donde las piernas cambian de pose y el personaje parecía deslizarse).
- Los pies quedan en el centro-abajo de cada celda; el juego calcula el offset solo
  (`Enemigo.offset_pies`), no hay que tocar offsets a mano al regenerar.
- Todos los frames miran **a la izquierda**; en el juego se espeja con `flip_h` / `scale.x = -1`.
- Mismos nombres de animación que el héroe, así funciona la posesión.

Regenerar: `python Herramientas/armar_enemigos.py` (todos) o `python Herramientas/armar_enemigos.py arquero`.
**Agregar una animación**: guardar la tira en `fuentes/`, sumarla a `"tiras"` del enemigo y sacarla de `"provisorias"`.

**Agregar un tipo de enemigo nuevo**: (1) tiras en `fuentes/` + entrada en `ENEMIGOS`; (2) correr el script;
(3) escena heredada de `enemigo.tscn` cambiando `Sprite2D.sprite_frames` y `frames_combate` (ver `arquero.tscn`).

## Registro de cambios

### 2026-12-18 — Presentación y resúmenes del equipo
- `Herramientas/presentacion/ReHero_Presentacion.pptx`: 8 diapositivas con la estética del juego (portada, historia,
  cómo se juega, números, división del trabajo, arte y sonido, programación y "¡Juguemos!" con los controles).
  Se regenera con `build.js` (ver `LEEME.md`); los números salen del repo con `datos.sh`.
- `Resumen_Tomas_Lucero.md` (resumen del proyecto y de su parte) y `Prompts_Arte_y_Sonido.md` (prompts para que
  Sofía y Fabrizio pidan el suyo a una IA adjuntando el repo). Faltan los de Thomas, si los pide.

### 2026-12-17 — Tutorial del plataformero (Pantalla 1), rehecho con Tomás: carteles que siguen al jugador
- Al terminar la introducción (sólo partida nueva) un cartel ofrece **HACER EL TUTORIAL** o **SALTEARLO**
  (es lo único que pausa).
- Después **el juego no se pausa**: un cartel chico (estilo fragua/Slix) va arriba de la cabeza del caballero y
  lo sigue; **cada cartel queda hasta que se cumple su paso**. El primero sale a los 2 s (después del fundido).
- Guiados en orden: moverse (A/D, hasta caminar) → atacar (J, flecha a la urna, hasta romper una urna o caja) →
  esquirlas (1 s después de que aparezcan; flechas a la esquirla y al contador; hasta juntar una y 5 s) →
  saltar (Espacio, hasta saltar).
- Por eventos: llave (1,5 s después de juntar la primera y con los pies en el piso, flecha al contador, 5 s),
  puerta (I, hasta abrirla), placa con flecha (aviso antes de pisarla y a su altura, L, hasta cubrirse o recibir
  el flechazo), curarse (K, primer daño, hasta recuperar vida), primer enemigo (te ve / si te toca hay combate,
  hasta que empiece el combate), herrero y Slix (presentación, hasta hablarles).
- Extras, recién después de los guiados: lámpara, cofre, palanca (hasta usarlos), escalera, cajas, pinchos,
  telaraña (unos segundos) e inventario. Si hay varios, va el más urgente; los de lugar se guardan si te alejás.
- Se esconde en pausa, en menús, en combate y al morir. Lo cumplido va en `EstadoJuego.flags` ("tuto_<id>").
- Archivos: `Escenas/Menus/Tutorial/tutorial.gd` y `cartel_tutorial.gd`; enganche en `main.gd`,
  `introduccion.gd` (`EstadoJuego.tutorial_pendiente`). Prueba: `Pruebas/prueba_tutorial.gd`.
- Un cartel ya leído no vuelve a salir al pasar de nuevo; los de mucho texto duran 1–2 s más.

### 2026-12-17 — Tutorial del combate
- `Escenas/Menus/Tutorial/tutorial_combate.gd`: `tutorial.gd` lo cuelga de la escena de combate cuando empieza una
  pelea y quedan pasos (sólo si se eligió hacer el tutorial). Mismo cartel arriba del caballero, sin pausar.
- Pasos: tu turno (clic en las habilidades, flechas a los botones) → golpe básico (cierra el turno) → turno del
  enemigo (cuando el HUD dice "Turno enemigo") → Inspiración (forzada una vez; texto distinto en tu turno y en el
  del rival) → evento (si sale) → pociones y pergaminos (si tenés) → estados (primer ícono).
  La posesión no lleva cartel: el "¿Poseer el cuerpo?" del HUD ya lo explica.
- **No toca `combate.gd`**: lee su estado y, mientras explica, estira `duracion_ventana` (10 s) y
  `duracion_inspiracion` (6 s) y usa `_forzar_inspiracion` (el del menú de trucos); después los deja como estaban.
  Para Tomás: si renombra esas variables, `puede_actuar`, `_inspiracion_restante`, `_evento_activo`, `estados`,
  `hud._turno_texto`, `hud._ranuras` o `hud._consumibles`, hay que ajustar este archivo.
- Si el combate termina antes, lo que falta sale en el próximo. Pruebas en `prueba_tutorial.gd` (147 casos OK).

### 2026-12-17 — Tooltips del combate con estilo de pergamino
- `estilo_menu.gd` → `tema_tooltips()` (sólo `TooltipPanel` y `TooltipLabel`); `EstadoJuego._ready` lo mezcla con
  el tema por defecto de Godot (puesto en la ventana raíz no le llegaba al tooltip real). Cambia todos los tooltips (pociones, pergaminos, estados del héroe y del enemigo) sin tocar
  `hud_combate.gd`.

### 2026-12-17 — Unión con la v12 de Tomás (en `union-tomas`)
- La v12 (`Versiones/Actual/Re-Hero-v12.zip`) es la línea de Tomás desde la v9 (con trabajo de Thomas) más cosas
  nuestras que él copió y adaptó (herrero, Slix, objetos, pausa y guardado). Su detalle está en su STATUS (v11 a v15).
- **Entra de Tomás**: sala de Malakor (Pantalla10, desde la 8) con fondo y música propios y Malakor más grande;
  escalera infinita y abismo (Pantallas 11–13, ajustes en el nodo Main); cadáveres que quedan y se guardan
  (`Cadaver/cadaver.gd`, cartel BannerPoseer; reposeer todavía no hace nada); registro de posesiones
  (`EstadoJuego.cuerpos_poseidos`, `corrupcion()`); stats nuevas (Percepción → Sabiduría, todas con efecto;
  herrero y lámpara 8 × 1,35^nivel); lámpara nueva; enfriamiento de pociones y pergaminos; cartel de posesión único;
  modo dios (F9); puertas P4→S3, P7↔S4, P8→P10; música de combate DungeonBG y **mapa sin música** hasta la ambiental;
  Slix movido a la **S2**; diseño del jefe final en `DISENO_TINIEBLAS.md` + tiras en `Herramientas/fuentes/tinieblas/`.
- **Se conserva lo nuestro**: introducción, pruebas, exportación, íconos de estados, cartel de turno chico, retratos,
  pinchos, telarañas, decoración y menú principal (el suyo traía el panel viejo de volumen sin usar).
- **Decisiones**: Agilidad hace las dos cosas (+3% al caminar y +2% de Inspiración por punto); el pergamino de
  protección usa nuestro estado **Protegido**; quemadura 4% (valor de Tomás). Se perdió el hallazgo de pociones al
  romper cosas (dependía de Percepción).
- Arreglos sobre lo suyo: el cuerpo abandonado se dibuja delante de la pared del fondo (`_crear_cuerpo_tirado`);
  `EstadoJuego` sigue andando en pausa; el `Cadaver` de un enemigo vencido se agrega diferido (daba errores de física).
- No se trajeron los archivos que habíamos limpiado (FilaStat, capturas viejas, etc.) ni `Cambios de esta rama.md`.
- Pruebas actualizadas a los valores nuevos (quemadura, precios, stats, Slix en la S2): 122 OK, consola sin errores.

### 2026-12-16 — Arreglos: sarcófagos fuera, retratos del combate y cuerpo abandonado
- Se sacaron los 7 sarcófagos de la decoración (quedaban mal y en lugares imprecisos). El tipo sigue existiendo en
  `decoracion.gd` pero no hay ninguno puesto.
- Retratos de las placas de combate (`combate.gd` → `_retrato`): cabeza y hombros centrados en la cabeza (la
  franja de columnas con más píxeles arriba, así las espadas no corren el recorte); la araña muestra el frente.
- Cuerpo que queda tirado al poseer (`estado_juego.gd` → `_dejar_cuerpo_tirado`): tenía `z_index -1` y la pared
  del fondo lo tapaba a medias. Ahora va justo después de las capas de baldosas de la pantalla.

### 2026-12-16 — Zonas de telaraña (GDD, Necrópolis)
- `Escenas/Plataformero/Trampas/telarana_zona.tscn` + `telarana_zona.gd` (@tool; `ancho` y `alto` en baldosas, el
  dibujo se teje solo). Adentro: velocidad x0,35, salto corto (x0,65 → ~23 px) y veneno -3 de vida cada 1,2 s con
  número verde (nunca mata, deja en 1). Se corta con 2 espadazos o flechas, sin botín. Con el cuerpo de la araña
  se cruza libre. Origen = esquina de arriba a la izquierda.
- `jugador.gd` (3 líneas): variable `lentitud` (1 = normal) que multiplica `velocidad_movimiento()` y acorta el salto.
- Puestas 3×3 en: pantalla 8 (piso de abajo a la izquierda), S2 (pasillo de arriba) y S3 (sala del sarcófago).
  Descartado el pasillo de la pantalla 2: queda pegado a los pinchos. **2026-12-17: sacada la de la S2** (sin techo
  arriba parecía colgada en el aire); quedan la de la pantalla 8 y la de la S3.

### 2026-12-16 — Decoración de las catacumbas (GDD): antorchas azules, sarcófagos y telarañas
- `Escenas/Plataformero/Decoracion/decoracion.tscn` + `decoracion.gd` (@tool, no choca con nada). Campo `tipo`:
  ANTORCHA (llama cian animada + halo que parpadea, no hay luces reales en el juego), SARCOFAGO (acostado),
  SARCOFAGO_PARADO (contra la pared) y TELARANA (hilos colgantes con una arañita). `voltear` lo espeja.
  El comentario del script dice dónde va el origen de cada tipo.
- Dibujos: `python Herramientas/armar_decoracion.py` → `AntorchaAzul.png`, `Sarcofago.png`, `Telarana.png`.
  Las telarañas de rincón siguen siendo las del tileset (quedaban mejor que una nueva).
- 36 puestas en un nodo `Decoracion` de cada pantalla (1–6, 8, 9, S2–S4), ubicado antes de los enemigos para que
  queden detrás. Lugares elegidos lejos de puertas, cofres, enemigos, trampas, Slix y el herrero, y sin pisar jaulas,
  cadenas ni rejas. La pantalla 7 quedó sin nada (ya está cargada).

### 2026-12-16 — Pinchos retráctiles ubicados
- Pantalla 2: `PinchosA` (3 baldosas, pasillo de abajo después de la escalera de la herrería) y `PinchosC`
  (2 baldosas, cornisa de arriba entre el cofre y la puerta). Pantalla 5: `PinchosI` (3 baldosas, cornisa del
  esqueleto antes de la subida; las calaveras de decoración se corrieron una baldosa a la izquierda para que entren).
- Descartados: al lado de Slix y del herrero (no se podría hablar con ellos), la cornisa de la pantalla 3 y la de
  abajo de la pantalla 4 (al saltarlos te clavás en pinchos del techo).
- Probado con el caballero en cada uno: caminando te pinchan una vez y te sacan; saltándolos desde cualquier lado no
  pasa nada. Ojo: de 1 baldosa no sirven, porque cruzarlos caminando tarda menos que el aviso.

### 2026-12-16 — Pinchos retráctiles (GDD, Necrópolis)
- `Escenas/Plataformero/Trampas/pinchos.tscn` + `pinchos.gd` (@tool: el ancho en baldosas se ve en el editor).
  Al pisar la placa asoman 0,35 s (aviso), salen, hacen el daño de siempre (15) y empujan al jugador hacia el borde
  más cercano lo justo para sacarlo (mínimo ~1,5 baldosas), quedan 0,9 s afuera, se guardan y esperan 0,8 s.
  Si el jugador se queda parado encima, vuelven a salir. Origen = esquina de arriba a la izquierda de la baldosa
  de piso sobre la que se apoya.
- Hoja `Sprites/Plataformero/Pinchos.png` (4 cuadros) dibujada por `python Herramientas/armar_pinchos.py`, con el
  estilo de los pinchos del tileset (agujas grises con la punta manchada de sangre).

### 2026-12-13 al 2026-12-15 (resumido; el detalle está en el historial de git)
- **Unión con la v9 de Tomás** (rama `union-tomas`, base `639301f`): combate nuevo (ventana de 2,5 s, combos,
  Inspiración, eventos con rombo), Malakor (beta), menú de trucos F10, vida compartida, CONTEXTO.md y
  DISENO_COMBATE.md. Efectos de estado: el sistema de Tomás (`estados` en combate.gd) + Quemadura (6%/turno),
  Protegido (mitad de daño) e íconos 12x12 (`iconos_estados.gd`). Objetos en combate desde el inventario. Quedó la
  gracia de Tomás (se borró nuestra tregua) y su regla `poseible` (los jefes no se poseen). El guardado incluye
  `flags` y `eventos_vistos`.
- **Limpieza del repo**: se borraron sprites y escenas que nadie usaba. Se quedan `Audio/Caminar.wav` y
  `Sprites/Tileset/Tileset1.png` (decisión del usuario).
- **Exportación a Windows**: preset "Windows" en `export_presets.cfg` (un solo `.exe`, sin `Pruebas/` ni `Versiones/`),
  plantillas 4.7.1 instaladas. Exportar: Proyecto › Exportar › Windows (sin depuración) o
  `Godot_v4.7.1-stable_win64_console.exe --headless --path . --export-release "Windows" Exportar/ReHero.exe`.
  Los trucos (F1, F2, F3, F10) no andan en el `.exe`.
- **Introducción** (`Escenas/Menus/Introduccion.tscn`, al tocar NUEVA PARTIDA): logo del equipo y 5 imágenes
  quietas (`Videos/Imagenes/img1..img6`) con la música y el narrador del video original (`Videos/Introduccion.ogg`).
  Cada cambio pasa por negro (sale 0,8 s, entra 0,9 s); los tiempos están en `ESCENAS` de `introduccion.gd` y el
  reloj lo marca el audio. Se salta con cualquier tecla.
- **Retrato de Slix** en su tienda (`Sprites/Slix_retrato.png`).
- **Cartel de turno más chico** (`hud_combate.gd` → `_armar_turno`, código de Tomás) para que se vea la telaraña.
- **Herrero**: animado martillando (`Herrero_martillo.png`, `herrero.tscn`), con sonido de yunque en cada golpe
  según la distancia, y su menú usa nombre e ícono del cuerpo poseído (`CUERPOS` en `herrero_menu.gd`; suben las
  mismas variables).

### Antes del 2026-12-13 (resumido; el detalle está en el historial de git)
- 10/2026: duende guerrero y arquero con tiras de IA, detección y persecución, territorio, posesión, memoria del
  mundo, menú principal, derrota "HAS CAÍDO".
- 11/2026: enemigos de las catacumbas (zombi, esqueleto, guerrero, araña), combate menos pixelado, vida compartida
  entre mundo y combate, gracia al volver.
- 12/2026: combate nuevo por turnos con ritmo, Inspiración y rombo de eventos; beta de Malakor; menú de trucos (F10,
  sólo en el editor); pausa, opciones y partidas guardadas; inventario y Slix; menús del herrero y la lámpara;
  carpetas ordenadas; revisión de enemigos y tregua; efectos de estado; pruebas automáticas y README.

## Pendientes del juego (actualizado el 2026-12-18)

Para entregar (nosotros):
- [x] ~~Jefe final: el Caballero Corrupto~~ → lo hace Tomás como **Señor de las Tinieblas** (`DISENO_TINIEBLAS.md`).
      Las tiras corruptas y las transformaciones ya están en `Herramientas/fuentes/tinieblas/`.
- [ ] **Final de la demo** y **créditos** (README y en el juego): al vencer a Malakor hoy se vuelve al mundo y no
      pasa nada.
- [ ] Sacar los `print(...)` de depuración (`main.gd`, `cofre.gd`, `puerta.gd`, `llave.gd`, `trampa.gd`,
      `destruible_base.gd`).
- [ ] **Partida completa de prueba** de punta a punta y **exportación final** del `.exe`, con lo de Tomás unido.
- [ ] **Unir la próxima versión de Tomás** (la que está haciendo ahora), igual que la v12: base = lo que él tenía
      de nuestro repo, unión de tres vías por archivo y decidir juntos los choques.
- [x] **Tutorial del plataformero y del combate** (2026-12-17).
- [x] **Presentación** con la división del trabajo (2026-12-18): `Herramientas/presentacion/`.
- [ ] **Pasaje angosto para la araña** (GDD, catacumbas): sin empezar.
- [ ] **Pociones y pergaminos en el combate** (tooltips ya con estilo el 2026-12-17; falta lo demás):
      - ~~Tooltips grises de Godot~~: arreglado con `tema_tooltips()`. Queda opcional sumarles el efecto del objeto
        (hoy dicen sólo "Poción de vida x1" / "Quemadura (3)"; el texto sale de `hud_combate.gd`, de Tomás).
      - Al usar un pergamino sobre el enemigo sólo aparece el número suelto y un texto arriba; el mensaje
        "El pergamino estalla: N de daño." se pisa enseguida con el del estado y queda "Guerrero Esqueleto queda
        quemadura." (mal escrito: `_poner_estado` en `combate.gd`). Falta un efecto propio (fuego, rayo o escudo
        según el pergamino), el número con el color del pergamino y un cartel corto con el nombre del objeto.
      - Las pociones curan sin ningún efecto visible además del número. El combate es de Tomás: avisarle.

En pausa (en ramas aparte, no están en el juego):
- **Zona 2 — La Ciénaga Negra** (`zona2-cienaga`): tileset recoloreado, 4 pantallas C1–C4 armadas por
  `armar_pantallas_cienaga.py` y revisadas. Falta: fondo de combate del pantano y Grimgor (arte con Gemini), la
  entrada desde las catacumbas y el combate de Grimgor. Duende chamán a medias (sólo Idle y Hechizo).
- **Sonidos propios de cada enemigo** (`sonidos-enemigos`, `43e268d`): el código anda; al usuario no le gustaron los
  sonidos CC0 de prueba. Falta elegir otros.
- **Ataúd y pilar de huesos rompibles** (`rompibles-catacumbas`, `ad474ae`): hechos y probados; lugares propuestos
  en el mensaje del commit. Para usarlos: `git merge rompibles-catacumbas` y ponerlos en las pantallas.

Los hace Tomás:
- [x] Música de combate (DungeonBG) y de Malakor (MalakorBM) — v12. Falta la **música ambiental del mapa**.
- [x] Sala de Malakor en el mapa (Pantalla10) — v12.
- [ ] Jefe final, Señor de las Tinieblas (`DISENO_TINIEBLAS.md`), y los finales según la corrupción.
- [ ] Reposeer cuerpos tirados (`Cadaver.interactuar()` está vacío).
- [ ] Mensaje de Malakor "el cuerpo muerto que poseés" sin chequear `EstadoJuego.poseido` (`jefe_malakor.gd:61`).
- [ ] Equilibrio del combate (vida, daño y enfriamientos en `kits_combate.gd`; ritmo del bot en `combate.gd`).
- [ ] Contarle que el cartel de turno quedó más chico (2026-12-15 (5)) para que se vea la telaraña.

Notas:
- Pantallas 3, 7 y 8 sin enemigos **a propósito**: son salas de trampas (dardos con placas) y Slix estaba en la 3 y ahora está en la S2.
  Ya eran así en el diseño original del equipo; los duendes se agregaron el 17/10 y se sacaron el 20/11.
- Guardado: si un TileMap tiene dos escenas iguales (ej. dos llaves), sus nombres automáticos pueden variar y una
  llave juntada podría volver al cargar.

Opcionales (si sobra tiempo):
- [ ] Íconos de los objetos de Slix (sección de abajo): hoy se dibujan por código.
- [ ] Retratos dibujados para las placas de combate (hoy recortes del sprite).
- [ ] Pestaña **Crónica** del menú principal con las estadísticas reales del héroe.
- [ ] Tira de **Correr** del héroe con más movimiento de piernas; tiras de Escudo, Salto y Descanso.
- [ ] `zombi_levantarse` (6): que el zombi esté tirado en una cripta y se levante al acercarte.
- [ ] "Detalle técnico" en el resumen para el equipo (https://claude.ai/artifact/L139ER3NbDWewCmSwfCVTv).

Fuera de alcance para el 18/12 (están en el GDD): Catedral Profunda, Abismo, Jardines Elíseos (hub), los otros
jefes, los 3 finales morales, Extras, modo demo automático.

## Íconos de los objetos de Slix (opcional)
6 íconos de 32x32 (fila sobre magenta, estilo de `fuentes/iconos/icons_duende.jpg`): poción de vida, vida mayor,
antídoto, pergamino de fuego, de trueno y de protección. Cortarlos en `Sprites/Objetos/<id>.png` (ids en
`objetos.gd`): el juego los toma solo.

## Tiras con IA (Gemini): reglas que funcionaron
- Una fila de N cuadros iguales, **todos mirando a la izquierda**, misma línea de pies, sin texto ni grilla.
- Fondo plano **magenta #FF00FF** (el script lo saca; un fondo negro borraría también el contorno).
- Adjuntar la tira de referencia de esa animación y decir la cantidad exacta de cuadros.
- Guardar en `Herramientas/fuentes/<zona>/<enemigo>/` y sumar la tira en `ENEMIGOS` de `armar_enemigos.py`.
