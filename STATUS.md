# ReHero — Estado del proyecto

Plataformero 2D pixel art con combate por turnos (Godot 4.7, GL Compatibility).
Final de la materia Desarrollo de Videojuegos.

## ▶ Próxima sesión: empezar por acá (actualizado 2026-12-14, entrega 2026-12-18)

Rama de trabajo: `union-tomas`, con la versión de Tomás ya unida. No está subida. `main` = `e7f68ee`.
No commitear `Herramientas/fuentes/catacumbas/jefe/`. `project.godot` ya se commitea: trae el autoload Trucos y las teclas de Tomás.

**Diagnóstico de la unión (2026-12-14)**: recorrido automático por el juego, con capturas y sin errores en consola.
- Mundo: carga bien.
- Combate con el zombi:
  - La vida es compartida en los dos sentidos (entra con 70/100 y vuelve con la del final).
  - Los turnos avanzan.
  - La pausa congela todo y al cerrarla vuelve a la normalidad.
  - Las pociones se usan desde las ranuras y se descuentan del inventario.
  - La pregunta de posesión muestra las habilidades.
- Gracia: al volver dura 2 s.
- Malakor: arranca con el escudo. Por debajo de la mitad levanta el muro de 5 esqueletos y entra en furia. Al vencerlo vuelve al mundo.
- Tienda de Slix: abre bien con la ruta nueva.
- Pruebas: 122 OK.
- Arreglado en el diagnóstico: la pregunta de posesión mostraba "[1] [2] [3]", teclas que ya no existen.

Hechos el 2026-12-15:
- `union-tomas` pasó a `main` y se subió a `Tomszip/Re-Hero`. El remoto `origin` (CalIBack/Re-Hero) sigue viejo;
  decidir con el equipo cuál es el repo principal.
- Tomás pasa a ser colaborador del repo: el usuario lo invita y le manda un mensaje con los cambios y los 3 puntos de
  abajo. Tomás copia a mano `Herramientas/fuentes/catacumbas/jefe/`, que no se sube.
- Lista de actualizaciones (nuestras, de Tomás y de la unión) entregada al usuario.
- Limpieza del repo hecha (ver el registro).

Para Tomás (su código, no lo tocamos):
- Malakor dice "siente el cuerpo muerto que poseés" aunque no poseas ningún cuerpo (`jefe_malakor.gd:61`;
  falta chequear `EstadoJuego.poseido`).
- Equilibrio: si no usás habilidades, el zombi te saca 50 de vida en 3 turnos y vos le sacás 16. Malakor con
  escudo no recibe daño del básico. Ajustar jugando.

**Pendientes, en orden:**
1. **Créditos del README**: pedirle al usuario los nombres del equipo y el origen de los sonidos y la música.
2. **Música de combate y del jefe**: la hace Tomás (combate común y Malakor). No la componemos nosotros.
3. **Sala de Malakor en el mapa**: la hace Tomás. Hoy sólo se llega con F3 o con el menú de trucos (sólo en el editor).
4. Opcional:
   - Imágenes de Slix (ver la sección "Slix: imágenes pendientes").
   - "Detalle técnico" del resumen para el equipo.
   - Retratos dibujados para las placas de combate.

Forma de trabajo acordada:
- Preguntar ante cualquier duda.
- Sacar captura después de implementar y analizarla.
- Un commit por funcionalidad.
- Subir (push) solo cuando el usuario lo pida.
- Archivos temporales en el scratchpad, nunca en el proyecto.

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

### 2026-12-13 (3) — Pruebas automáticas y README completo
- Carpeta `Pruebas/`: `correr_pruebas.gd` corre 7 suites (123 casos) sin ventana y muestra OK/FALLÓ:
  inventario y precios de Slix, efectos de estado (con `combate_falso.gd`), estadísticas, herrero y lámpara,
  pausa/inventario/controles, los 7 enemigos del mapa (piso, persecución, vuelta, disparo, "!", tregua) y
  guardar/cargar (en la ranura 9, que se borra). Comando en el README. Resultado actual: 123 OK.
- La pausa usa `Engine.time_scale = 0.00001` en vez de 0: con 0 Godot dividía por cero en algunos nodos y llenaba
  la consola de avisos "Vector2 cannot be normalized" (y `combate.gd` divide por `time_scale`).
- README al día: todas las mecánicas (estadísticas, herrero, Slix, objetos, efectos, tregua, guardado),
  enemigos con su pantalla y vida, cómo correr las pruebas, estructura y cómo agregar enemigos u objetos.

### 2026-12-13 (2) — Efectos de estado en combate
- Módulo nuevo `Escenas/Combate/estados_combate.gd` con 5 efectos e íconos pixel dibujados por código
  (12x12, en la placa de cada luchador con los turnos que quedan):
  | Efecto | Qué hace | Quién lo pone |
  |---|---|---|
  | Veneno | 4 de daño al empezar cada turno, 3 turnos | Red Venenosa de la araña (siempre) |
  | Sangrado | 3 de daño por turno, 3 turnos | Danza de Huesos del esqueleto (60%) |
  | Quemadura | 5 de daño por turno, 3 turnos | Pergamino de fuego |
  | Aturdido | pierde la ventana de habilidades de su próximo turno (sólo el básico) | Escudazo del guerrero (35%), pergamino de trueno |
  | Protegido | el golpe recibido hace la mitad hasta su próximo turno | Pergamino de protección |
  El Antídoto saca los efectos negativos.
- Red Venenosa bajó de x1,8 a x1,5 de daño (el veneno suma 12 en 3 turnos).
- **Para Tomás** (cambios chicos en sus archivos): `combate.gd` tiene `var estados` y lo llama al empezar cada turno
  (`empezar_turno`), al calcular el daño (`modificar_danio`), al pegar (`al_golpear`) y en `_actualizar_hud`;
  `hud_combate.gd` suma `estados(lado, lista)`. Para usar un objeto en combate alcanza con
  `await estados.aplicar_efecto_objeto(self, EstadoJuego.usar_objeto(id))`: cura, antídoto, daño del pergamino,
  su efecto y la protección ya quedan resueltos (falta sólo la interfaz para elegir el objeto).
  Para que una habilidad deje un efecto: clave `"aplica"` en `kits_combate.gd`.

### 2026-12-13 — Revisión de enemigos y tregua tras el combate
- **Revisión** de los 7 enemigos del mapa (probado en el juego, uno por uno): zombi (Pantalla1), arañas (Pantallas 2,
  5 y 9), guerrero (Pantalla4) y esqueletos (Pantallas 5 y 9). Todos apoyados en el piso; los cuerpo a cuerpo
  detectan, muestran el "!", persiguen sin caerse de las plataformas y vuelven exacto a su lugar; las arañas ven al
  jugador, le disparan y cada telaraña quita 15 de vida.
- **Tregua** (`EstadoJuego.empezar_tregua`, 2 s): al volver de un combate ganado o poseído ningún enemigo puede
  empezar otro; el jugador parpadea. Si al terminar la tregua el enemigo sigue tocándolo, ahí arranca el combate
  (`enemigo.gd` → `_revisar_contacto`).
- Pendientes viejos de enemigos que ya estaban resueltos se marcaron como hechos.

### 2026-12-10 — Carpetas ordenadas, muro de Malakor delante y filtro de texturas
*(Entrada de Tomás, traída de su versión v9 al unir.)*

- **Combate ordenado**: `Escenas/Combate/` tiene una carpeta por enemigo/jefe (`Arana/` con la telaraña,
  `Arquero/` con la flecha, `Duende/` con `enemigo_sprite_frames.tres`, `Esqueleto/`, `Guerrero/`, `Zombi/`,
  `Malakor/` con `jefe_malakor.gd`, calavera y erupción). Se borró `Jefes/`; la base `jefe_combate.gd` quedó
  suelta en `Escenas/Combate/` junto a `combate.gd`, `hud_combate.gd`, `kits_combate.gd`, `eventos_combate.gd`.
- **Sprites ordenados**: `Sprites/Enemigos/<Enemigo>/` (hojas mundo y combate + proyectiles/efectos de cada uno),
  `Sprites/Personaje/Heroe.png`, `Sprites/Combate/FondoCombate.png`, `Sprites/Tileset/` (Tileset.png,
  Tileset1.png, Tileset.aseprite), `Herrero.png` y los `.aseprite` de palanca y pared a `Sprites/Plataformero/`.
- Todas las rutas actualizadas (`.tscn`, `.tres`, `.gd`, `.import`, `armar_enemigos.py`, que ahora crea las
  carpetas si faltan). Renombrado `pantalla_s1.tscn` → `pantalla_S1.tscn`. Borrados los `*.tmp` del editor y
  agregado `*.tmp` al `.gitignore`.
- **Muro de Malakor**: los 5 esqueletos aparecen DELANTE de Malakor (`z_index` +1) y adelantados hacia el
  jugador (constantes `MURO_ADELANTO_X`, `MURO_SEPARACION_X`, `MURO_ADELANTO_Y` en `jefe_malakor.gd`).
- **Filtro de texturas**: ningún enemigo tenía filtro lineal; todo usa el filtro por defecto del proyecto
  (Nearest), igual que el jugador. Igual se fijó `texture_filter = Nearest` en el sprite de `enemigo.tscn`
  (lo heredan todos) y en el nodo `Escenario` de `Combate.tscn`, por si alguien cambia el default.
- Verificado con Godot 4.7: las 107 escenas/recursos/scripts de `Escenas/` cargan e instancian sin errores;
  pelea de prueba contra Malakor forzando la fase 2 con captura de pantalla.

### 2026-12-08 (5) — Habilidades antes de poseer y "!" sobre los enemigos
- **Posesión**: la pregunta "¿Poseer el cuerpo?" ya muestra las 3 habilidades del cuerpo (ícono, nombre y
  descripción) antes de elegir; se sacó la pantalla "Nuevas habilidades" que venía después. Cambio chico en
  `hud_combate.gd` (`preguntar_posesion(nombre, kit)`, filas en `_filas_habilidades`) y 2 líneas en `combate.gd`.
- **"!"**: cuando un enemigo descubre al jugador le salta un "!" amarillo sobre la cabeza
  (`enemigo.gd` → `mostrar_alerta()`). Los que persiguen, al detectarlo; el arquero, cuando lo ve en su línea
  de tiro. Como mucho uno cada 1,5 s.

### 2026-12-08 (4) — Menús del herrero y la lámpara, y efectos de todas las estadísticas
- **Herrero ("La fragua")** y **lámpara** rehechos con el estilo de tomo (`estilo_menu.gd`), armados por código al
  abrir y borrados al cerrar. Piezas compartidas en `Escenas/Hud y Menus/mejora_comun.gd`. Las escenas
  `HerreroMenu.tscn`/`LamparaMenu.tscn` quedaron sólo con el nodo raíz (siguen instanciadas en `Hud.tscn`).
  `FilaStat.tscn` ya no se usa.
- Cada fila muestra el nivel en puntos (máximo 10), el precio y abajo qué hace ahora → después de mejorar.
  Se navega con W/S, ENTER compra, ESC / I / la tecla de pausa cierran.
- **Animaciones**: apertura y cierre con fundido; al comprar, chispas, destello en la fila, el punto nuevo
  salta y suena (yunque en el herrero, esencia en la lámpara). Brasas que suben en la fragua y llamas que
  titilan (y se avivan al subir) en la lámpara. Si no alcanza, la fila tiembla.
- **Precios** calculados desde el nivel (10 × 1,5^nivel), ya no se pierden al cargar una partida.
  El herrero ahora también tiene tope de 10 niveles por artículo.
- **Efectos nuevos** (fuera del combate de Tomás): Agilidad +3% de velocidad al caminar por punto;
  Percepción 3% por punto de hallar una poción de vida al romper urnas, cajas o paredes (aviso flotante);
  Inteligencia +5% de daño de los pergaminos por punto (lo aplica `EstadoJuego.usar_objeto`);
  Carisma -2% en los precios de Slix y del herrero por punto. Todo cuenta desde el valor 1.

### 2026-12-08 (3) — Sprite propio de Slix
- Slix en el mundo ya usa su propio dibujo: cuenta una moneda (5 cuadros, 5 fps). Fuentes en
  `Herramientas/fuentes/slix/` (`slix_base.webp` quieto, `slix_monedas.webp` el que se usa).
- Se arma con `python Herramientas/armar_enemigos.py slix` → `Sprites/Slix_mundo.png` +
  `Escenas/Plataformero/Interactivos/Slix/slix_frames.tres`. 25 px de alto (algo más que el héroe) y limpieza nueva
  `"npc"` (contorno sin suavizado), así se leen la cara y la moneda.
- Siguen provisorios el retrato de la tienda y los íconos de los objetos.

### 2026-12-08 (2) — Inventario de consumibles y el vendedor Slix
- **Objetos** (`objetos.gd`): 3 pociones (vida +30, vida mayor +60, antídoto) y 3 pergaminos (fuego: 20 + quemadura
  3 turnos; trueno: 15 + aturdido 1 turno; protección: mitad de daño el próximo golpe). Máximo 9 de cada uno.
  Viven en `EstadoJuego.inventario` (del espíritu: no se pierden al morir ni al poseer) y se guardan en la partida.
- **Inventario** con `TAB` (acción `inventario`, reasignable): cantidades, descripción y beber pociones de vida
  fuera de combate. Pausa el juego.
- **Slix** en Pantalla3 (piso de abajo, a la derecha de la puerta), con cartel propio (`Sprites/Banners/BannerSlix.png`).
  Tienda con retrato y frases. Precios base 25–60 esquirlas; cada compra suma confianza: con 3 compras precios x0.8,
  con 6 compras x0.6. **Provisorio**: el retrato usa el del duende (ver 2026-12-08 (3)), y los íconos de los
  objetos se dibujan por código hasta que existan `Sprites/Objetos/<id>.png`.
- **Para Tomás (combate)**: ranuras fijas `objetos.gd` → `POCIONES[0..2]` y `PERGAMINOS[0..2]`, `USOS_POR_COMBATE = 3`.
  `EstadoJuego.usar_objeto(id)` descuenta uno y devuelve el efecto (`cura`, `limpia_estados`, `danio`, `estado`,
  `turnos`, `reduccion_danio`). No se tocó `combate.gd`.

### 2026-12-08 — Menú de pausa, opciones completas y partidas guardadas
- **Pausa** con `Esc` (acción `pausa`) en el plataformero y en combate: CONTINUAR, GUARDAR, CARGAR, OPCIONES,
  SALIR AL MENÚ (pide confirmar). Congela el juego con `paused` + `Engine.time_scale = 0`, así los temporizadores
  del combate también se frenan sin tocar `combate.gd`. No se abre con el herrero/lámpara abiertos ni con el héroe caído.
  En combate no se puede guardar.
- **Opciones** en 3 solapas: Audio (general, música y efectos; bus nuevo `Efectos`, todo sonido que no es música
  se manda ahí solo), Video (resolución 1224x840/1280x720/1600x900/1920x1080, pantalla completa, V-Sync) y
  Controles (12 acciones reasignables; si la tecla ya era de otra acción, se intercambian; RESTABLECER). Todo en
  `user://opciones.cfg`. El menú principal usa la misma ventana (se borró su panel viejo de 2 barras).
- **Saltar** pasa a ser la acción `saltar` (Espacio) en vez de `ui_accept`, para poder reasignarla.
- **Partidas**: 3 ranuras en `user://partida_N.json` + miniatura `partida_N.png`. Guardan stats, vida, esquirlas,
  llaves, mejoras, posesión (rutas de los SpriteFrames), enemigos derrotados, pantalla y posición, lámpara de
  reaparición, tiempo jugado, y el estado del mundo: objetos que ya no están (llaves juntadas, cajas/paredes rotas) y
  puertas, cofres y palancas abiertos. **CONTINUAR** del menú principal abre las ranuras para cargar.
- Probado con capturas: pausa en el mundo y en combate, las 3 solapas, guardar, cargar (la llave juntada no vuelve),
  salir al menú desde combate (no queda el mundo colgado).

### 2026-12-03 (2) — Menú de trucos para testear (F10)
*(Entrada de Tomás, traída de su versión v9 al unir.)*

Autoload `Trucos` (`Escenas/Hud y Menus/trucos.gd`). Sólo al correr desde el editor; **F10** lo abre/cierra
y pausa el juego mientras está abierto.
- Jugador: **Invencible** (plataformero y combate), **Sin enfriamientos**, **Turno sin límite** (la ventana
  no se gasta: cerrás el turno con el básico), Vida al máximo, +100 esquirlas.
- Combate: Ganar ya, Enemigo al 50% (con Malakor dispara la fase 2), Forzar evento, Forzar Inspiración.
- Enemigos (zombi, esqueleto, guerrero, araña, duende guerrero, duende arquero, Malakor): **Aparecer** lo
  pone al lado tuyo en el mapa; **Pelear** arranca el combate ya.
- Siguen F1/F2 (en combate) y F3 (Malakor) como atajos.

### 2026-12-03 — Beta del jefe Malakor (combate)
*(Entrada de Tomás, traída de su versión v9 al unir.)*

Diseño acordado con el usuario (el GDD está desactualizado en jefes; esto manda):
- **Inmune a veneno y sangrado**, como todos los esqueletos (`"inmune"` en el kit; también esqueleto y guerrero).
  Se sumó el estado **veneno** (5% de vida al empezar el turno): lo deja la Red Venenosa de la araña (3 turnos).
- **FURIA 3** bajo su vida: baja 1 en cada turno suyo. En 1 avisa "¡FURIA 1!" y su próximo turno es el
  **Golpe de escudo** (carga con brillo, golpe de arriba x2,4, el suelo erupciona, aturde). Si está aturdido
  no ataca y la cuenta no baja. Cómo prepararse queda a elección: guardia, esquiva, aturdirlo, defensa
  perfecta con la Inspiración o aguantar con vida. Después del golpe: fase 1 → **vulnerable a básicos**
  1 turno; fase 2 → expuesto 1 turno.
- **Fase 1 (100–60%)**: escudo, los básicos hacen 0 ("¡BLOQUEADO!"). Las habilidades sí pegan.
- **Fase 2 (<60%)**: animación de transformación, rompe el escudo y levanta un **muro de 5 esqueletos**
  (sprites del esqueleto, detrás de él). Cada esqueleto vivo es un ataque extra débil (x0,3). Cae uno al
  50, 40, 30, 20 y 10% de su vida.
- **Orden de muerte** (cada 2 turnos tuyos): rombo rápido (2,2 s) con las 4 direcciones, una correcta al azar.
  Con un esqueleto o guerrero esqueleto: RESISTIRSE (si fallás, calavera fuerte y perdés la ventana; además
  Malakor te pega +25%). Con cualquier otro cuerpo (caballero incluido): OPONERSE le quita 1,5% de vida;
  fallar es una calavera chica. No salen los eventos comunes en esta pelea.
- No se posee al vencerlo (`"poseible": false`, a decidir).
- **Arquitectura**: `Escenas/Combate/jefe_combate.gd` (clase `JefeCombate`, ganchos que llama
  `combate.gd`) y `jefe_malakor.gd`. El kit dice `"jefe": ruta`. Los próximos jefes heredan la misma base.
- **Sprites** (tiras temporales en `Herramientas/fuentes/catacumbas/malakor/`, `armar_enemigos.py malakor
  calavera erupcion`): Idle, Idle 2 (fase 2), Ataque (tajo), Ataque 2 (golpe de arriba: básico de la fase 2 y
  Golpe de escudo), Herido, Bloqueo (escudo anti básicos), Transformacion (60%), Hechizo (lanzar hechizo sin
  proyectil: Orden de muerte), Cargar (era "curación": aviso del Golpe de escudo), Muerte. Proyectil
  `calavera` (el hechizo, castigo de la Orden) y efecto `erupcion` (efecto del ataque, bajo tus pies).
- `Escenas/Plataformero/Enemigos/malakor.tscn` listo para poner en su sala (quieto, no persigue).
  **F3** (desde el editor) arranca la pelea contra Malakor en cualquier lado.
- Verificado en Godot 4.7: prueba automática de la pelea (28 comprobaciones) y capturas de cada momento.

### 2026-12-02 (3) — Controles de combate de testing
*(Entrada de Tomás, traída de su versión v9 al unir.)*

Versión de testing pedida por el usuario (después se definen unos universales y reasignables):
- **Habilidades, pociones y pergaminos: solo con clic.** Sin teclas 1/2/3, Q/W/E ni A/S/D.
- **Inspiración**: Espacio = crítico de ataque, Shift izquierdo = defensa perfecta (antes X / C).
- **Rombo de eventos**: WASD (o clic en la opción). Sin flechas.
- Pociones y pergaminos todavía no existen: hay 6 ranuras vacías en la barra (arriba pociones, abajo
  pergaminos) listas para cuando haya objetos (`_usar_consumible` en `combate.gd`, `consumible()` en `hud_combate.gd`).
- Los botones de combate no toman foco, así Espacio nunca "aprieta" el último botón clickeado.

### 2026-12-02 (2) — Combate más tranquilo: nada pausa, rombo de eventos y brillo de Inspiración
*(Entrada de Tomás, traída de su versión v9 al unir.)*

Después de probar la v3: abrumaba (Inspiración y evento juntos con F1, carteles grandes que cortaban el combate).
- **Tiempos más largos**: ventana de tu turno 1,5 → **2,5 s**, cada combo +0,5 → **+0,75 s**, pausa del enemigo
  antes de atacar **0,8–1,3 s**, Inspiración 0,8 → **1,5 s** para responder, eventos **4 s** para leer y elegir.
- **Separación**: entre una Inspiración y un evento (o al revés) pasan **al menos 2 s** (`separacion_estimulos`).
- **Nada pausa el combate**: la Inspiración y los eventos corren mientras la ventana y el rival siguen.
- **Inspiración sin cartel**: el personaje brilla y parpadea en blanco (shader `inspiracion.gdshader`).
  Mientras brilla, X/C hacen el crítico de ataque o de defensa; si no apretás nada, no pasa nada.
  Aviso chico flotante: "¡INSPIRADO!", "EN GUARDIA" o "¡A DESTIEMPO!".
- **Eventos arriba con rombo de acciones** (estilo rol): 2 opciones → izquierda/derecha, 3 → izq/der/abajo,
  1 → abajo. Defensivas a la izquierda, ofensivas a la derecha, especiales abajo (o arriba). Textos cortos en
  MAYÚSCULAS ("TU ENEMIGO RESBALÓ" → "CURARTE" / "ATACAR"). Se elige con flechas/WASD o clic; la barra muestra
  el tiempo que queda. Si no elegís, la mayoría no hace nada.
- **Cronómetro del turno** movido justo encima de la barra de habilidades; los estados se ven bajo cada vida.
- Verificado en Godot 4.7: prueba automática sin fallas (Inspiración sin pausa, X → crítico, 2 s de separación,
  evento con el combate corriendo, elección con flecha, X a destiempo en turno rival, reglas del rombo) y capturas.

### 2026-12-02 — Combate nuevo: turnos con ritmo, Inspiración y eventos
*(Entrada de Tomás, traída de su versión v9 al unir.)*

Basado en el análisis del combate de Swords and Souls (jefe Sir Scarow) y las correcciones del usuario.
- **Turnos**: tu turno es una **ventana corta** (`duracion_ventana` = 1,5 s) para encadenar las habilidades 2 y 3.
  Las animaciones no gastan la ventana. El **básico (1) cierra el turno**: sale solo al terminarse la ventana o
  antes si apretás 1. Lo que apretás durante una animación o en el turno rival queda **en espera** (una a la vez).
- **Extender el turno**: cada habilidad encadenada suma `extension_combo` (0,5 s) y +10% de daño (**combo**).
  Si el rival queda **aturdido** pierde su turno y seguís vos. Aturden: **Golpe Fuerte** del caballero
  (enfriamiento 6 → 8 s) y **Escudazo** del guerrero (`"aturde": 1` en el kit).
- **Turno enemigo**: a veces una habilidad (bot, `prob_habilidad_bot`) y siempre su básico al final.
- **Inspiración** (20% por turno, 0,8 s para responder): X = atacar, C = defender.
  Tu turno: X → próximo golpe crítico (x1,5); C → defensa perfecta pero perdés la ventana.
  Turno rival: C → defensa perfecta (0 de daño); X → error: golpe crítico y quedás aturdido.
  Nuevas acciones del Input Map: `critico` (X) y `defensa_perfecta` (C).
- **Estados** con duración en turnos: aturdido, expuesto (todo golpe recibido es crítico), furia (+25% de daño),
  anclado (sin Inspiración). Se ven debajo de la vida.
- **Eventos en mitad del combate** (`Escenas/Combate/eventos_combate.gd`, guiado por datos como los kits):
  8 generales y 6 especiales con requisitos. Desde el turno 3, 15% por turno, máximo 2 por combate. Se congela
  todo y se elige con ↑ ↓ ← → (o WASD, o clic) en un rombo; si no elegís, se aplica la opción por defecto.
  "Perdonarlo" termina el combate sin posesión (`terminar_combate("perdonar")`) y suma `nobleza` en
  `EstadoJuego.flags`.
- Todo se ajusta en el Inspector de `Combate.tscn` (grupos Ritmo, Inspiración y Eventos).
  Para probar desde el editor: **F1** fuerza un evento y **F2** la Inspiración en el próximo turno.
- Verificado en Godot 4.7 con una prueba automática (29 comprobaciones) y capturas: ventana, combo, aturdido que
  salta el turno rival, tecla 1 que cierra el turno, habilidad en espera, las 4 respuestas de la Inspiración,
  evento con el combate congelado, defensa perfecta y filtros de requisitos.

### 2026-11-30 — Vida compartida, stats en combate y gracia al volver
*(Entrada de Tomás, traída de su versión v9 al unir.)*

- **Vida compartida** entre plataformero y combate (regla del GDD): el combate arranca con la vida que traés
  (`jugador.hp_actual` / `hp_maximo`) y al terminar la devuelve (`EstadoJuego.terminar_combate(resultado, vida_restante)`
  → `jugador.fijar_vida()`). Si te pegó una trampa, entrás debilitado.
- **Mejoras del herrero y stats de la lámpara llegan al combate**: `combate.gd._cargar_jugador()` lee `bonus_arma`,
  `fuerza`, `bonus_armadura` y `resistencia` del jugador (antes eran valores fijos).
- **Cuerpo poseído**: su vida y su daño base cuentan como diferencia con el caballero
  (`KitsCombate.diferencia_con_caballero()`): guerrero +30 de vida y -1 de daño, araña -15 de vida, etc. Las mejoras
  se suman encima. La vida máxima del plataformero también cambia (`EstadoJuego.bonus_vida_cuerpo()`), y al pasar a un
  cuerpo con menos vida se recorta la actual.
- **Gracia al volver**: 2 s (`EstadoJuego.GRACIA_AL_VOLVER`) en los que ningún enemigo puede arrancar otro combate, con
  parpadeo del jugador. También al revivir. Los enemigos preguntan `EstadoJuego.puede_iniciar_combate()` antes de pasar
  a `EN_COMBATE`. De paso se corrigió que un segundo enemigo que te tocaba durante el fundido quedaba trabado en
  `EN_COMBATE` para siempre. Si cuando termina la gracia seguís encima de un enemigo, el combate arranca igual
  (`_revisar_contacto()`).
- Verificado en Godot 4.7 con una prueba automática: vida al entrar y salir, daño con herrero y fuerza, armadura,
  posesión (zombi 110 de vida), gracia y enemigo que no se traba.
- Propuesta de diseño en `DISENO_COMBATE.md`: dividir `jugador.gd`, Inspiración y críticos, eventos en mitad del
  combate y jefe (Malakor).

### 2026-11-20 (2) — Combate menos pixelado
- Las hojas de combate se arman a 63 px (araña 42) con 32 colores y se muestran a escala 1
  (`ESCALA_SPRITES = 1.0`). Mismo tamaño en pantalla, la mitad de pixelado. El plataformero no cambia.
  Orígenes de proyectiles ajustados (`ORIGEN_FLECHA`, `ORIGEN_BAJO`). Verificado con los 4 combates.

### 2026-11-20 — Enemigos de las catacumbas (zombi, esqueleto, guerrero, araña)
- Tiras nuevas en `Herramientas/fuentes/catacumbas/{zombie,esqueleto,guerrero,araña}/` (JPEG, miran a la izquierda).
  `armar_enemigos.py` arma las cuatro hojas + el proyectil de telaraña. Misma estatura que el héroe
  (23 px mundo / 42 px combate x1,5, mismo tamaño de píxel); la araña mide 2/3 del héroe pero es más ancha.
  Menos colores que el dibujo original (16 mundo / 24 combate) para parecerse al estilo del caballero.
  `Araña_down` (bajar del techo) quedó afuera: el hilo agrandaba toda la hoja.
- El filtro de "restos rosados" ahora sólo borra rosa fuerte (antes se comía el violeta de la araña).
- **Kits de combate** (`kits_combate.gd`): Esqueleto (Doble Tajo / Danza de Huesos / Espadas Cruzadas),
  Guerrero Esqueleto (Estocada / Escudazo / Muro de Hierro, 130 de vida), Araña de la Cripta, a distancia
  (Telaraña / Red Venenosa con robo de vida / Trepar = esquiva). El Mordisco del zombi y el Escudazo usan su propia
  animación (`"anim": "Ataque Fuerte"`); `"impacto"` define en qué frame pega cada kit.
- **Combate**: si la hoja tiene "Herido", se reproduce al recibir un golpe. El proyectil sale del kit
  (`"proyectil": "telarana"` / `"flecha"`, `KitsCombate.proyectil()`), igual en el plataformero (enemigo y jugador poseído).
- **Mapa**: se sacaron todos los duendes y arqueros. Enemigos nuevos sólo cerca del inicio (para probar):
  Pantalla1 zombi · Pantalla2 araña · Pantalla4 guerrero · Pantalla5 esqueleto + araña · Pantalla9 esqueleto + araña
  (en los lugares donde estaban los anteriores). Pantallas 3, 7 y 8 quedaron sin enemigos.
  Las escenas y hojas de duende/arquero siguen en el proyecto (para la zona del pantano), sin usar.
- Verificado con capturas: los 6 enemigos apoyados, la araña dispara telaraña, combate con los 4 (ataque fuerte,
  herido, proyectil), victoria y vuelta al mundo, poseer la araña y disparar telaraña.
- Pendiente: íconos propios para esqueleto, guerrero y araña (hoy reusan los del duende/caballero/arquero).

### 2026-10-30 (2) — Zombi quieto en el lugar + misma densidad de píxeles que el héroe
- **Idle del zombi que "caminaba solo"**: los frames se anclaban por los pies y, como las piernas cambian de pose,
  el cuerpo saltaba hasta 5 px de un frame a otro (centros 14/18/19/14/19). Ahora el Idle usa `"anclaje": "cuerpo"`:
  centros 17/16/17/17/17 → respira en el lugar.
- **Zombi demasiado detallado**: todas las hojas de combate (duende, arquero, zombi, flecha) se arman a **44 px**
  y se muestran **x1,5** en `combate.gd` (`ESCALA_SPRITES`, también para el cuerpo poseído y las flechas;
  `ORIGEN_FLECHA` pasó a (-14, -30) en px de la hoja). Mismo tamaño en pantalla, píxel igual al del caballero.
- El zombi además usa una limpieza `"simple"` con menos colores (16 en el mundo, 24 en combate) y suavizado,
  para que la paleta se parezca al resto del juego.
- Verificado: zombi quieto en el mundo (±1 px), combate con zombi y con arquero (flecha sale del arco a x1,5),
  vuelta al mundo.

### 2026-10-30 — Zombi de la cripta + íconos definitivos
- **Fuentes reorganizadas por región** (hecho por el usuario): `Herramientas/fuentes/pantano/<enemigo>/`,
  `fuentes/catacumbas/<enemigo>/` y `fuentes/iconos/`. `armar_enemigos.py` apunta a las rutas nuevas.
- **Zombi** (`Escenas/Plataformero/Enemigos/zombi.tscn`, hereda de `enemigo.tscn`), en **Pantalla1** en lugar del
  duende guerrero (misma posición). Sprites de `fuentes/catacumbas/zombie/` (JPG): Idle, Caminar, Ataque, Herido, Muerte.
  - Las tiras salieron mirando a la DERECHA → se espejan en el script; Muerte venía en 2 filas (9 frames, se usan 8);
    en Ataque y Herido los frames se tocaban → se separan por figuras conectadas.
  - Plataformero: lógica del guerrero pero lento (38 px/s), tarda más en reaccionar, territorio más grande (130x40) y
    espera 3 s antes de volver. Misma estatura que el héroe.
  - Combate (kit "zombi", 110 de vida): Zarpazo, Embestida (x1,8) y **Mordisco** (x1,2 y se cura la mitad del daño:
    nuevo campo `robo_vida` en los kits). El bot prefiere morder cuando tiene poca vida. Poseíble.
- `armar_enemigos.py`: tiras en **varias filas**, opción `espejar`, `frames` (elegir/ordenar) y `cantidad` (separar
  frames que se tocan, por manchas conectadas). Limpieza "sin_rosa" para tiras en JPG.
- **Íconos definitivos** recortados con `Herramientas/recortar_iconos.py` desde `fuentes/iconos/`: guerrero, arquero
  (reemplazan a los provisorios), zombi y chamán (listos para cuando se arme su kit).
- Verificado: zombi apoyado, persigue lento, combate con su kit, el Mordisco cura, posesión; 14 enemigos en el piso;
  el juego arranca sin errores.


### 2026-10-22 — Revisión de estructura
- **Enemigos anidados corregidos**: en Pantalla9 los dos arqueros estaban dentro del guerrero (se movían con él y se
  borraban si lo poseías) y en Pantalla7 había un arquero dentro de otro. Ahora todos son hermanos dentro de `Enemigos`,
  en la misma posición en pantalla. Regla: **los enemigos van siempre como hijos directos del nodo `Enemigos`**.
- Verificado: 14 enemigos en total, todos apoyados en el piso; sin referencias rotas; el editor abre el proyecto sin errores.
- Se borró `Sprites/Menu/papel.png` (textura del menú que no se usaba).


### 2026-10-19 (3) — Derrota, ventana de combate nueva y arquero más nítido
- **Derrota**: si la vida llega a 0 (en combate o en el plataformero) aparece **"HAS CAÍDO"** con
  *Revivir en la última lámpara* / *Volver al menú*. Al revivir: vida llena, se pierde la mitad de las esquirlas
  (`EstadoJuego.PERDIDA_ESQUIRLAS`) y el mundo queda como estaba. Usar una lámpara la vuelve el punto de reaparición
  (si no se usó ninguna, se revive donde se empezó). El enemigo que ganó vuelve a su puesto con la vida llena; los
  enemigos ignoran al jugador caído.
- **Ventana de combate rehecha** (`hud_combate.gd`, mismo estilo que el menú):
  - placas de personaje con retrato (recortado solo de la cabeza del sprite), barra de vida e ícono de estado
    (la habilidad de guardia/esquiva activa);
  - cartel de turno con **barra de tiempo** de la ventana; al final muestra Victoria / Derrota;
  - caja de mensajes de pergamino;
  - barra de habilidades con tecla (1/2/3), nombre y enfriamiento con velo que se retira; se quitó el casillero del candado;
  - panel de posesión con estilo de libro y, al poseer, **presentación de las habilidades nuevas** del cuerpo.
  Se quitó la interfaz vieja de `Combate.tscn` (y el tablero `TableroFinal.png` ya no se usa).
- **Arquero del plataformero más nítido**: a 23 px se veía como una mancha. `armar_enemigos.py` tiene una limpieza
  para sprites chicos ("chico": suavizado leve, sin restos rosados del magenta, más contraste y contorno de 1 px) que se
  aplica sólo al arquero del mundo. Al guerrero no le hace falta (y le quedaba peor).
- Verificado: derrota en combate y en el plataformero, revivir (vida, esquirlas, posición), volver al menú, combates con
  el HUD nuevo, posesión con presentación, y todas las pruebas anteriores (memoria, flechas, bot).


### 2026-10-19 (2) — Habilidades por cuerpo y enemigos con "bot"
- **Kits de habilidades** (`Escenas/Combate/kits_combate.gd`): cada cuerpo tiene 3 habilidades, vida y daño base.

  | Cuerpo | [1] Básico | [2] Fuerte | [3] Especial | Vida |
  |---|---|---|---|---|
  | Caballero | Golpe Rápido (x1) | Golpe Fuerte (x2) | Curación (+15) | 100 |
  | Duende guerrero | Tajo (x1) | Tajo Salvaje (x1.8) | Muro de Escudo (guardia: recibe 40% del daño) | 100 |
  | Duende arquero | Flecha (x0.9) | Flecha Cargada (x2) | Paso Atrás (esquiva el próximo golpe) | 80 |

  Las defensas duran hasta el final del turno siguiente del rival. Los ataques fuertes se "cargan" con un destello
  rojo antes de pegar, para que se vean venir. Enfriamientos: básico 1 s, fuerte 6 s, especial 8-10 s.
- **Turnos**: los dos turnos abren con el **básico automático**; después, ventana de 4 s para el jugador y de 3 s para
  el enemigo.
- **Bot enemigo**: en su ventana elige al azar con pesos: el ataque fuerte apenas está disponible es lo más probable,
  se cubre más seguido con poca vida y nunca repite una defensa activa. Piensa 0,9-1,6 s entre acciones.
- **Al poseer**, el jugador pelea con el kit de ese cuerpo (íconos, nombres, descripciones en el tooltip de cada botón).
  Cada enemigo indica su kit con `kit_combate` en el Inspector (`arquero.tscn` usa "arquero").
- Mejor lectura del combate: números de daño flotantes, destello rojo al recibir golpes, paso atrás al esquivar,
  bloqueo con escudo, estado "EN GUARDIA" / "ESQUIVA LISTA" junto a la vida, mensajes en segunda persona.
- Íconos **provisorios** para las 6 habilidades nuevas (`Sprites/Habilidades/Habilidad*.png`): marco del ícono
  original + recorte del sprite. Reemplazarlos por íconos dibujados (ver propuesta de la ventana de combate).
- Verificado con combates simulados: el bot combina básicos, fuertes y defensas; jugador pasivo pierde por poco,
  jugador activo gana.


### 2026-10-19 — Memoria del mundo, posesión y lógica del arquero
- **El mundo tiene memoria al volver del combate.** Antes `Main.tscn` se destruía al entrar al combate y se recargaba
  al salir (volvían las cajas rotas, los cofres, las llaves, las palancas...). Ahora `EstadoJuego.iniciar_combate`
  **pausa y oculta** el mundo y monta el combate encima; `terminar_combate` lo vuelve a mostrar tal cual estaba
  (mismo jugador, misma cámara, mismos objetos). Se quitó el "punto de regreso" y los "stats guardados", que ya no hacen falta.
- **Posesión**: al poseer, en el piso queda el **cuerpo del caballero** (o del último cuerpo que tenías), con su
  último frame de "Muerte", y el enemigo poseído desaparece (ahora ese cuerpo sos vos). `jugador.aplicar_cuerpo()`
  cambia el cuerpo en el momento.
- **Habilidades del cuerpo poseído**:
  - Plataformero: con cuerpo de arquero el ataque **dispara flechas** (rompen cajas y urnas; si le pegan a un enemigo
    arranca el combate). No hay espadazo.
  - Combate: peleás **con el cuerpo poseído** (sus sprites, mirando a la derecha). Con el arquero, Golpe Rápido y Golpe
    Fuerte pasan a ser "Flecha" y "Flecha Cargada": disparan desde su lugar y el enemigo reacciona al impacto.
- **Arquero enemigo = centinela**: no se mueve de su puesto y **dispara apenas te ve** (hasta 160 px hacia cada lado,
  ±30 px de altura y sin paredes en el medio: lo chequea con un rayo). Espera `tiempo_entre_disparos` (1,8 s) entre
  flechas. La flecha hace daño como el dardo de las trampas, el escudo la bloquea y se frena en las paredes. Si lo
  tocás, combate. Ajustable en el Inspector: `alcance_vision`, `tolerancia_altura`, `tiempo_entre_disparos`.
- El guerrero mantiene su lógica (territorio, persecución, espera y vuelta).
- Verificado en el juego: caja rota sigue rota al volver; jugador y cámara en su lugar; enemigo vencido tirado; el
  arquero dispara, daña y no se mueve; fuera de alcance no dispara; al poseerlo queda el caballero tirado y el jugador
  dispara flechas; en combate pelea como arquero.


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

## Pendientes del juego (ordenado el 2026-12-15)

Para entregar (nosotros):
- [ ] **Ejecutable (.exe)**: configurado y probado (2026-12-15). Falta sólo la exportación final, el 17, con lo de
      Tomás unido. Ver "Cómo exportar" en el registro del 2026-12-15 (2).
- [ ] **Final de la demo**: al vencer a Malakor hoy se vuelve al mundo y no pasa nada. Falta pantalla de cierre
      (y/o paso a la zona 2, ver abajo).
- [x] **Introducción de la historia**: el video del equipo al tocar NUEVA PARTIDA (2026-12-15 (3)).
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

Zona 2 — La Ciénaga Negra (en evaluación, en una rama aparte para no tocar la demo):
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
- [ ] Íconos de los objetos de Slix (sección de abajo): hoy se dibujan por código. El retrato ya está.
- [ ] Retratos dibujados para las placas de combate (hoy recortes del sprite).
- [ ] Pestaña **Crónica** del menú principal con las estadísticas reales del héroe.
- [ ] Tira de **Correr** del héroe con más movimiento de piernas; tiras de Escudo, Salto y Descanso.
- [ ] `zombi_levantarse` (6): que el zombi esté tirado en una cripta y se levante al acercarte.
- [ ] "Detalle técnico" en el resumen para el equipo (https://claude.ai/artifact/L139ER3NbDWewCmSwfCVTv).

Fuera de alcance para el 18/12 (están en el GDD): Catedral Profunda, Abismo, Jardines Elíseos (hub), los otros
jefes, los 3 finales morales, Extras, modo demo automático.

## Slix: imágenes pendientes (ChatGPT, adjuntar `Herramientas/fuentes/slix/slix_base.webp`)
- [ ] **Hablar** (4 cuadros): editar `slix_base.webp` cambiando sólo la boca y una mano que gesticula; se usaría al abrir la tienda.
- [x] **Retrato** para la tienda: `Sprites/Slix_retrato.png` (64x84), sacado de `slix_base.webp` (2026-12-15 (4)).
- [ ] **Íconos de los 6 objetos** (32x32, fila sobre magenta, sin marco; estilo de `fuentes/iconos/icons_duende.jpg`):
  poción de vida (rojo), vida mayor (carmesí), antídoto (verde), pergamino de fuego, de trueno y de protección.
  Cortarlos en `Sprites/Objetos/<id>.png` (ids en `objetos.gd`): el juego los toma solo.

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
