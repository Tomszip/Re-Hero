# ReHero — Estado del proyecto

Plataformero 2D pixel art con combate por turnos (Godot 4.7, GL Compatibility).
Final de la materia Desarrollo de Videojuegos.

## ▶ Próxima sesión: empezar por acá (actualizado 2026-12-15, entrega 2026-12-18)

- Rama de trabajo: `union-tomas`. Se sube con `git push mio union-tomas:main` (`mio` = Tomszip/Re-Hero, Tomás es
  colaborador). `origin` (CalIBack/Re-Hero) quedó viejo y no se toca. Subido hasta `8a68b31`; lo de después
  (introducción, retrato de Slix, cartel de turno, herrero animado) está commiteado pero **sin subir**.
- No commitear `Herramientas/fuentes/catacumbas/jefe/` (arte del jefe de Tomás). `Versiones/` y `Exportar/` están ignoradas.
- Pruebas: `Godot_console --headless --path . -s res://Pruebas/correr_pruebas.gd` → 122 casos OK.
- Lo que falta está en "Pendientes del juego" (abajo).

Forma de trabajo acordada:
- Preguntar ante cualquier duda.
- Sacar captura después de implementar y analizarla.
- Un commit por funcionalidad.
- Subir (push) solo cuando el usuario lo pida.
- Archivos temporales en el scratchpad, nunca en el proyecto.
- El jefe, su combate, la música de combate/jefe y la sala de Malakor son de Tomás: no tocarlos (y si hace falta,
  cambio mínimo y anotado para él).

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

### 2026-12-16 — Zonas de telaraña (GDD, Necrópolis)
- `Escenas/Plataformero/Trampas/telarana_zona.tscn` + `telarana_zona.gd` (@tool; `ancho` y `alto` en baldosas, el
  dibujo se teje solo). Adentro: velocidad x0,35, salto corto (x0,65 → ~23 px) y veneno -3 de vida cada 1,2 s con
  número verde (nunca mata, deja en 1). Se corta con 2 espadazos o flechas, sin botín. Con el cuerpo de la araña
  se cruza libre. Origen = esquina de arriba a la izquierda.
- `jugador.gd` (3 líneas): variable `lentitud` (1 = normal) que multiplica `velocidad_movimiento()` y acorta el salto.
- Puestas 3×3 en: pantalla 8 (piso de abajo a la izquierda), S2 (pasillo de arriba) y S3 (sala del sarcófago).
  Descartado el pasillo de la pantalla 2: queda pegado a los pinchos.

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

### 2026-12-15 (8) — Herrero según el cuerpo poseído
- `herrero_menu.gd`: si poseés un cuerpo, las dos mejoras toman su nombre e ícono (araña: Colmillos / Caparazón;
  zombi: Garras / Carne curtida; esqueleto: Espadas curvas / Huesos reforzados; guerrero, duende y arquero también)
  y el herrero saluda y comenta distinto (`CUERPOS`). Suben las mismas variables de siempre, así que lo mejorado
  vale también para el caballero.

### 2026-12-15 (7) — Sonido del yunque
- `herrero.gd`: en el cuadro del golpe (4) suena `Audio/Escudo.wav` (bus Efectos), más fuerte cuanto más cerca está
  el jugador (-9 dB al lado, nada a más de 220 px) y con un tono que varía un poco en cada golpe.

### 2026-12-15 (6) — Herrero animado
- El herrero ya no es parte del dibujo de la herrería: es un `AnimatedSprite2D` ("Herrero", hijo de `Sprite2D` en
  `herrero.tscn`) que martilla el yunque en loop (6 frames, 8 fps). Tira hecha con Gemini en
  `Herramientas/fuentes/herrero/herrero.webp`; se arma con `python Herramientas/armar_enemigos.py herrero` →
  `Sprites/Plataformero/Herrero_martillo.png` + `herrero_frames.tres` (22 px de alto, limpieza "npc").
- Del fondo `Sprites/Plataformero/Herrero.png` se borró el herrero pintado (x 40–54, y 70–90), rellenando con la
  pared de al lado. El golpe del martillo cae sobre el yunque.
- Probado en la Pantalla 2 con el caballero al lado. Pruebas: 122 OK.

### 2026-12-15 (5) — Introducción quieta y cartel de turno más chico
- Introducción: se sacó el acercamiento (se notaba como un temblor) y el fundido cruzado. Ahora las imágenes
  quedan quietas y en cada cambio la anterior se va a negro (0,8 s) y la siguiente aparece desde negro (0,9 s).
  El final (última imagen a negro a los 24,8 s y la última frase a oscuras) no cambió.
- Combate (`hud_combate.gd` → `_armar_turno`, código de Tomás): el cartel "Tu turno / Turno enemigo" es más chico
  (letra 14 en vez de 20, barra de 90x3, 110 px de ancho) y queda apoyado sobre la barra de habilidades, así la
  telaraña de la araña (que vuela a ras del piso) se ve entera. **Avisarle a Tomás.**

### 2026-12-15 (4) — Introducción más fluida y retrato de Slix
- Introducción: fundidos cruzados más largos (1,6 s, centrados en el cambio y con curva suave) y un acercamiento
  lento (3,5 %) en cada imagen. La última imagen se va a negro a los 24,8 s: la última frase del narrador
  ("El nacimiento de una leyenda") se escucha a oscuras y el audio se apaga a los 29,7 s; después arranca el juego.
  Logo 4,2 s.
- Tienda de Slix: el retrato ya es Slix (`Sprites/Slix_retrato.png`, armado del dibujo `slix_base.webp` sin el
  fondo magenta) en vez del duende guerrero. Asignado en `slix.tscn` → `retrato`.

### 2026-12-15 (3) — Introducción de la historia
- NUEVA PARTIDA pasa por `Escenas/Menus/Introduccion.tscn` antes del juego. Primero el logo del equipo
  (`Videos/Imagenes/img1.png`, 3,6 s, en silencio) y después las 5 escenas de la historia con la música y el narrador
  del video original (`Videos/Introduccion.ogg`, sacado de `Versiones/video trailer.mp4`).
- Las escenas son capturas en buena calidad hechas por el usuario (`img2`..`img6`). Tiempos medidos en el video
  original, en segundos del audio: Partida del Héroe 0–7,7 · Primera Noche 7,7–10,9 · Emboscada 10,9–15 ·
  Muerte del Héroe 15–19,8 · Nacimiento de la Leyenda 19,8–30,5 (el narrador termina a los 29,5). Se ajustan en
  `ESCENAS` de `introduccion.gd`.
- Fundido cruzado de 0,9 s entre escenas (la nueva aparece encima de la anterior, sin oscurecer); al final la
  imagen y el audio se apagan juntos (1,6 s). El reloj lo marca el audio, así no se desincroniza.
- Cualquier tecla o clic la salta (no en los primeros 0,6 s). Aviso "Cualquier tecla para saltar" los primeros
  segundos. El sonido va al bus Música.
- Se descartó la primera versión con el video tal cual (`.ogv`): se veía con poca calidad.
- Probado en el editor (capturas de cada escena y de los fundidos) y exportado sin errores. Pruebas: 122 OK.

### 2026-12-15 (2) — Exportación a Windows
- `export_presets.cfg` con el preset **Windows** (x86_64, un solo `.exe` con el juego adentro, sin consola).
  Deja afuera `Pruebas/` y `Versiones/` (`Herramientas/` ya tiene `.gdignore`). Sale en `Exportar/`, ignorada en git.
- Plantillas de exportación de Godot 4.7.1 instaladas en `%APPDATA%\Godot\export_templates\4.7.1.stable`.
- **Cómo exportar**: en el editor, Proyecto › Exportar › Windows › Exportar proyecto (sin "modo depuración"), o:
  `Godot_v4.7.1-stable_win64_console.exe --headless --path . --export-release "Windows" Exportar/ReHero.exe`
- Probado: exporta sin errores ni avisos (`ReHero.exe`, 140 MB); el menú abre, NUEVA PARTIDA carga el mundo y la
  consola no muestra errores. F1, F2, F3 y F10 (trucos) no andan en el `.exe` (sólo en el editor), como debe ser.

### 2026-12-15 — Limpieza del repo
- Borrados (nadie los usaba, revisado por nombre y por uid): `Sprites/Habilidades/TableroFinal.png`,
  `Sprites/Habilidades/HabilidadBloqueada.png`, `Sprites/Enemigos/EnemigosSprites.png`,
  `Sprites/Plataformero/LlaveFaltante.png` (con sus `.import`), `Escenas/Hud y Menus/FilaStat.tscn` y las capturas
  de prueba `Herramientas/ubicacion_arquero.png`, `vista_previa_arquero.png`, `vista_previa_duende.png`.
- Se quedan `Audio/Caminar.wav` y `Sprites/Tileset/Tileset1.png` (decisión del usuario).
  `duende_hoja.jpg` ya no estaba.
- Pruebas: 122 OK.

### 2026-12-14 — Unión con la versión v9 de Tomás (rama `union-tomas`)
- Se trajo todo lo de Tomás (base común `639301f`):
  - El combate nuevo: ventana de 2,5 s, combos, Inspiración, eventos con rombo.
  - El jefe Malakor (beta), el menú de trucos (F10), vida compartida y stats en combate.
  - Carpetas por enemigo y filtro Nearest.
  - CONTEXTO.md y DISENO_COMBATE.md.
  - Sus entradas de registro, marcadas "Entrada de Tomás".
- Efectos de estado: quedó el sistema de Tomás (`estados` en combate.gd) y se le sumó lo nuestro:
  - **Quemadura**: 6% de la vida por turno.
  - **Protegido**: los golpes hacen la mitad (`REDUCCION_PROTEGIDO`).
  - Clave genérica en los kits: `"veneno"/"sangrado"/"quemadura": turnos` + `"prob"` (lista `ESTADOS_DE_GOLPE`).
  - Íconos 12x12 en las placas (`iconos_estados.gd` + `hud.iconos_estados`). El texto muestra sólo los estados sin
    ícono (expuesto, furia, anclado).
  - Se borró `estados_combate.gd`. Danza de Huesos: sangrado 3 (60%). Escudazo y Red Venenosa quedan como los dejó
    Tomás, con nuestros íconos.
- Objetos en combate: las ranuras de Tomás muestran el inventario (`_actualizar_consumibles`). Un clic gasta el objeto
  (`_usar_consumible` → `EstadoJuego.usar_objeto` → `_aplicar_objeto`): cura, antídoto (saca los estados negativos),
  daño + estado de los pergaminos y protegido. No gasta la ventana. Se corrigió la posición del número de cantidad.
- Tregua: quedó la **gracia de Tomás**. Se borró nuestra `tregua`.
  `enemigo._revisar_contacto()` ahora no consulta un área con el monitoreo apagado.
- Posesión: queda nuestra pregunta con las habilidades, más la regla `poseible` de Tomás (los jefes no se poseen).
- Controles: Opciones › Controles ahora lista Crítico (Espacio) y Defensa perfecta (Shift). Tomás sacó las
  acciones habilidad_1..3: las habilidades se usan con clic.
- Guardado: ahora también guarda `flags` y `eventos_vistos`, los datos de historia de los eventos de Tomás.
- Pruebas: `prueba_estados_combate.gd` usa el Combate real. Resultado: 122 OK, sin errores en consola.
- `Versiones/` (zips de otros integrantes) va en `.gitignore` y tiene `.gdignore`.

### Antes del 2026-12-13 (resumido; el detalle está en el historial de git)
- 10/2026: duende guerrero y arquero con tiras de IA, detección y persecución, territorio, posesión, memoria del
  mundo, menú principal, derrota "HAS CAÍDO".
- 11/2026: enemigos de las catacumbas (zombi, esqueleto, guerrero, araña), combate menos pixelado, vida compartida
  entre mundo y combate, gracia al volver.
- 12/2026: combate nuevo por turnos con ritmo, Inspiración y rombo de eventos; beta de Malakor; menú de trucos (F10,
  sólo en el editor); pausa, opciones y partidas guardadas; inventario y Slix; menús del herrero y la lámpara;
  carpetas ordenadas; revisión de enemigos y tregua; efectos de estado; pruebas automáticas y README.

## Pendientes del juego (ordenado el 2026-12-15)

Para entregar (nosotros):
- [ ] **Zona 2 — La Ciénaga Negra** (se hace ahora, antes del final de la demo; ver más abajo). Arte: el tileset
      sale de recolorear el de las catacumbas; Grimgor y decorados importantes los genera el usuario con Gemini.
- [ ] **Sonidos propios de cada enemigo** (atacar, recibir daño, morir): en pausa. El código y unos sonidos CC0 de
      prueba están en la rama `sonidos-enemigos` (commit `43e268d`), pero al usuario no le gustaron. Falta que elija
      los sonidos (páginas: opengameart.org/content/80-cc0-creature-sfx y /skeletonsfxshortpack).
- [ ] **Rompibles de las catacumbas (ataúd y pilar de huesos)**: en pausa, el usuario prefirió esperar. Hechos y
      probados en la rama `rompibles-catacumbas` (commit `ad474ae`): ataúd 2 golpes / 2 esquirlas, pilar 3 golpes /
      3 esquirlas, sólido (tapa pasillos de techo bajo). Lugares propuestos en el mensaje del commit. Para usarlos:
      `git merge rompibles-catacumbas` y ponerlos en las pantallas.
- [ ] **Pasaje angosto para la araña** (GDD, catacumbas): sin empezar. (Las zonas de telaraña ya están.)
- [ ] **Ejecutable (.exe)**: configurado y probado (2026-12-15). Falta sólo la exportación final, el 17, con lo de
      Tomás unido. Ver "Cómo exportar" en el registro del 2026-12-15 (2).
- [ ] **Final de la demo** (después de la zona 2): al vencer a Malakor hoy se vuelve al mundo y no pasa nada.
      Falta pantalla de cierre y/o el paso a la zona 2.
- [ ] **Créditos** (README y en el juego): el equipo se los divide.
- [ ] **Partida completa de prueba** de punta a punta: al final, con todo unido.
- [ ] Sacar los `print(...)` de depuración (`main.gd`, `cofre.gd`, `puerta.gd`, `llave.gd`, `trampa.gd`,
      `destruible_base.gd`) cuando se termine de testear.

Los hace Tomás:
- [ ] Música de combate y del jefe.
- [ ] Sala de Malakor en el mapa.
- [ ] Mensaje de Malakor "el cuerpo muerto que poseés" sin chequear `EstadoJuego.poseido` (`jefe_malakor.gd:61`).
- [ ] Equilibrio del combate (vida, daño y enfriamientos en `kits_combate.gd`; ritmo del bot en `combate.gd`).
- [ ] Contarle que el cartel de turno quedó más chico (2026-12-15 (5)) para que se vea la telaraña.

Zona 2 — La Ciénaga Negra (decidido hacerla el 2026-12-15, en una rama aparte para no tocar la demo):
- GDD: verdes pantanosos y marrones, árboles negros, raíces, charcos de fango venenoso, faroles goblin.
  Enemigos: goblin guerrero, arquero y chamán, lobo, orco. Jefe: Grimgor, el ogro (2 fases).
- Ya hechos y en el juego: duende guerrero (kit `duende`) y duende arquero (kit `arquero`). Chamán a medias
  (sólo Idle y Hechizo). Falta: tileset pantano, salas, jefe (arte + script con la base `jefe_combate.gd`).

Notas:
- Pantallas 3, 7 y 8 sin enemigos **a propósito**: son salas de trampas (dardos con placas) y en la 3 está Slix.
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

## Prompt para las tiras (IA de imágenes)
Adjuntar: imagen del duende (`fuentes/duende_referencia.webp`) + la fila del héroe de esa animación.
Pedir: pixel art, una fila de N frames, **todos mirando a la izquierda**, mismo tamaño y misma línea
de pies, sin antialias, contorno oscuro de 1 px, **fondo magenta plano #FF00FF**, sin texto ni grilla.
Guardar en PNG (no jpg) en `Herramientas/fuentes/`.

## Duende chamán (a medias, sirve para la zona 2)
- Referencia: `Herramientas/fuentes/chaman_referencia.webp` (mira a la DERECHA: pedir que lo espejen).
- Hechas: `chaman_idle.png` (5) y `chaman_hechizo.png` (6, el orbe se forma en la mano y se lanza).
- [ ] **Rehacer Correr**: `chaman_correr_FONDO_NEGRO_rehacer.png` salió con fondo NEGRO (el script sólo saca el magenta;
      con fondo negro se borraría también el contorno) y casi sin movimiento de piernas. Pedir 8 frames, fondo #FF00FF.
- [ ] `chaman_herido.png` (4) · [ ] `chaman_muerte.png` (8) · [ ] `chaman_orbe.png` (4, proyectil aparte)
- [ ] Implementarlo (kit de combate, comportamiento en el plataformero) cuando estén al menos Idle, Hechizo, Orbe y Muerte.
