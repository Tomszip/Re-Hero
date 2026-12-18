# ReHero — Estado del proyecto

Plataformero 2D pixel art con combate por turnos (Godot 4.7, GL Compatibility).
Final de la materia Desarrollo de Videojuegos.

## ▶ Próxima sesión: empezar por acá (actualizado 2026-12-18, día de la entrega)

**Dónde quedamos:** unida en `union-tomas` la **última versión de Tomás** (La Asaltatumbas, La Nodriza, finales
con diapositivas, créditos, salida de las salas secretas 3 y 4, música ambiental). **Sin subir todavía.**
Lo siguiente, por orden: **probar lo nuevo en el juego** → **exportación final** del `.exe` → push.
Detalle en "Pendientes del juego".

Quién es quién (equipo STTF):
- El usuario que trabaja con Claude es **Tomás Lucero** (GitHub `Tomszip`): plataformero y sistemas.
- "**Tomás**" en este archivo = el compañero **Thomas Fernandez**: jefes, combate, música de combate/jefe y sala de
  Malakor. **No tocar su parte**; si hace falta, cambio mínimo y anotado para él.
- Arte y sonido: Sofía Acosta y Fabrizio Lasas.

Repo y ramas:
- Rama de trabajo: `union-tomas` (incluye la v12, la versión final y la última de Tomás). Se sube con `git push mio union-tomas:main`
  (`mio` = https://github.com/Tomszip/Re-Hero.git). `origin` (CalIBack/Re-Hero) quedó viejo y no se toca.
- Ramas en pausa (no están en el juego): `zona2-cienaga`, `sonidos-enemigos`, `rompibles-catacumbas`.
- **Nunca commitear** `Herramientas/fuentes/catacumbas/jefe/` (arte del jefe de Tomás, se copia a mano entre PCs).
- `Versiones/` (zips de otros integrantes) y `Exportar/` (ejecutables) están ignoradas: no viajan con git.

Probar:
- Pruebas: `<Godot_console> --headless --path . -s res://Pruebas/correr_pruebas.gd` → **275 casos OK**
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

### 2026-12-18 — Unión con la última versión de Tomás (`Versiones/Final/Re-Hero.zip`)
- Base: su versión anterior (la que entró en `de746fe`). Él cambió 29 archivos y sumó 90; nosotros, desde entonces,
  9. Se tocaron los dos sólo `main.gd`, `estado_juego.gd` y este STATUS:
  - `estado_juego.gd`: unión de tres vías sin choques (queda la memoria del mundo por capa y celda).
  - `main.gd`: único choque, el debug de salas. Él lo borró entero (F3 y `[SALAS]`) y se tomó su versión; quedan
    nuestros `push_warning` y su arreglo de Salidas sueltas y de la escalera.
  - STATUS: el suyo partía de antes de nuestra unión; se sumaron sus tres entradas (abajo) a este.
- No se commitean los `.import` ni `project.godot` que salen modificados sólo por fin de línea.
- Pruebas: 275 casos OK (sus 262 más las de memoria del mundo).

### 2026-12-18 — Créditos, salida de las salas secretas 3 y 4, Malakor y música en bucle (pedido de Thomas)

- Créditos (`Sprites/Creditos/`, de Thomas) después de las diapositivas de cualquier final, con el mismo fundido.
  Una tecla saltea las diapositivas y otra los créditos (`PantallaFinal.tscn`, `creditos`).
- Salas secretas 3 y 4: su `Salida1` estaba suelta en la raíz y `main.gd` solo mira las del nodo `Salidas`, así que no
  se podía salir. Ahora está adentro de `Salidas` (hay una prueba que revisa todas las salas) y, por las dudas,
  `main.gd` también acepta Salidas sueltas en la raíz de la sala.
- Se sacó el debug de salas (F3 y los mensajes `[SALAS]` en la consola). Para probar queda el menú de trucos (F10).
- La Asaltatumbas vende llaves sin límite.
- Combate de Malakor: los personajes suben 16 px (`subir_personajes` en su kit) para pararse sobre el puente.
- Toda la música vuelve a empezar al terminar (`EstadoJuego.reproductor_musica.finished`), aunque el archivo no tenga loop.

### 2026-12-18 — La Asaltatumbas, la Nodriza, sonidos del combate, música y detalles (pedido de Thomas)

- **La Asaltatumbas** (sala secreta 3, `Interactivos/Asaltatumbas/`): vende llaves (sin límite), dónde están las
  otras tres salas secretas y lo que sabe de zombi, esqueleto, guerrero y araña (debilidades, cómo pelearlos y qué
  cuerpos les ganan). Nada de Malakor ni del Señor; al comprar los cuatro deja una pista del Señor. Lo comprado queda en
  `EstadoJuego.flags` (`asaltatumbas_*`) y se puede volver a leer. Usa el cartel de la llave (`BannerDesbloquear`).
- **La Nodriza** (sala secreta 4, abajo a la izquierda, `Interactivos/Nodriza/`): araña gigante entre sus huevos.
  Única oferta: **Metamorfosis** (60 esq., con el descuento del Carisma): todo lo subido en la lámpara
  vuelve a 1 y se reparte de nuevo; se cobra al confirmar. `flags["metamorfosis"]` cuenta las veces: **más de una le
  quita el camino bueno** al Señor (`jefe_tinieblas.gd`, pasa a neutral). Cartel `BannerNodriza.png` de Thomas.
- Las dos usan `Interactivos/tendero.gd` (NPC con zona de interacción que abre su tienda) y sus tiendas son escenas
  (`TiendaAsaltatumbas.tscn`, `TiendaNodriza.tscn`). Sprites en `Herramientas/fuentes/asaltatumbas|nodriza/`.
- Sonidos del combate (`combate.gd`, cambio mínimo pedido por Thomas): ataque en cada golpe, daño en todo daño,
  Esencia en curaciones y buffs, Bloqueado al esquivar o cubrirse con guardia, Escudo al aturdir.
- Música: el Señor usa `TinieblasBM.mp3`; `DungeonBG` pasó a llamarse **`CombateBM`**; `Ambiente.mp3` suena de fondo
  en el mapa (`Main.tscn`, `musica_fondo`). Las tres en loop.
- Escaleras (salas 11 a 13): en vez de gravedad x5, el jugador se pega al piso (`floor_snap_length` 12,
  `pegado_escalera` en `main.gd`) y baja en diagonal sin saltitos.
- Trucos: sección Cinemáticas (introducción y los tres finales sin pelear).
- Ícono de Curación recortado al tamaño de los demás.
- Filtro de textura Nearest en todo: el proyecto ya lo tenía por defecto; se sacaron los Linear del menú principal,
  la introducción, las cartas de mejoras y el HUD de combate.
- Pruebas: 262 casos OK (nueva `prueba_tenderos`).

### 2026-12-18 — Diapositivas de los finales y escenas en vez de nodos por código (pedido de Thomas)

- Finales con diapositivas (`Sprites/Finales/`, de `Cine.zip` de Thomas): cada una aparece en 1 s, queda 3 s y se
  desvanece en 1 s; después sale el cartel del final. Cualquier tecla las saltea. El orden está en el Inspector de
  `PantallaFinal.tscn` (`diapositivas_bueno/_malo/_falso_heroe`):
  - Bueno: necrópolis, avance, ¿insuficiente?, rey de la muerte, faro en la oscuridad, espíritu impoluto, paladín.
  - Malo: necrópolis, avance, ¿insuficiente?, rey de la muerte, el nuevo rey, dominando el abismo, señor.
  - Falso héroe: necrópolis, avance, rey de la muerte, héroe legendario, victoria, ¿victoria?
- Lo que se armaba con `.new()` ahora son escenas con sus nodos: `PantallaFinal.tscn`, `Comun/Pregunta.tscn`
  (cartel de sí/no del mapa; se sacó `preguntar` de `hud_combate.gd`, que vuelve a estar como antes),
  `Espejo/espejo.tscn`, `Corona/corona.tscn` y `Plataformero/SusurrosEscalera.tscn` (va en `Main.tscn`).
- El espejo ya no se cuelga de Main: `main.gd` oscurece cada hijo de la sala 13 salvo los del grupo `luz_propia`.
- Menos comentarios en `jefe_tinieblas.gd` (el diseño está en `DISENO_TINIEBLAS.md`) y en los scripts nuevos.
- Quedan armados por código (para revisar): HUD de combate (`hud_combate.gd`), cuerpo tirado, música y fundido
  (`estado_juego.gd`), derrota, pausa, tienda de Slix, cartel del tutorial y estilos de `estilo_menu.gd`.
  Las cartas de mejoras, filas de partidas, pinchos y telarañas sí dependen de datos y está bien que sean por código.
- Pruebas: 244 casos OK.

### 2026-12-18 — Memoria del mundo: llaves, puertas, cofres y urnas no vuelven al descansar, cargar o morir
- Problema: al descansar en la lámpara (que rearma el mundo, `revivir_enemigos`) o al cargar una partida volvían
  llaves juntadas, puertas y cofres cerrados y urnas o cajas rotas. Eran los objetos pintados como escenas en un
  TileMapLayer: Godot les pone nombres automáticos (`@Area2D@148`) que cambian cada vez que se arma el mundo, y el
  guardado los buscaba por ruta. Eran 9 de 18 llaves, 9 de 18 cofres, 4 de 10 puertas y 41 de 53 rompibles.
- Arreglo en `estado_juego.gd`: `_clave_mundo` identifica a esos objetos por capa y celda
  (`Region/Pantalla1/Interactivos#12,5`); el resto sigue por ruta. Lo usan `_estado_del_mundo`, `mundo_listo` y
  `_restaurar_objetos`. Las rutas de partidas viejas se siguen leyendo.
- Prueba nueva en `prueba_guardado.gd`: llave, puerta, cofre y urna con nombre automático, guardar y cargar dos
  veces seguidas. 256 casos OK.
- Los enemigos vencidos siguen reviviendo al descansar en la lámpara (regla de Tomás del 2026-12-18); no se tocó.

### 2026-12-18 — Fuera los `print` de depuración
- Borrados los que contaban cosas normales del juego: llave recogida (`llave.gd`), puerta y cofre cerrados
  (`puerta.gd`, `cofre.gd`; el `else` quedó vacío y se sacó).
- Los que avisan de una escena mal armada pasan a `push_warning` (salen en el depurador de Godot, con el nombre
  del nodo): pantallas y cámara en `main.gd`, recompensas del cofre y de `destruible_base.gd`, dardo de
  `trampa.gd`. En una partida normal no sale ninguno.
- Quedan sólo los `[SALAS]` de `main.gd`, que salen con F3 en el editor (después Tomás sacó F3 y `[SALAS]`). 244 casos OK, consola limpia.

### 2026-12-18 — F3 (debug de salas) sólo en el editor
- `main.gd` → `_unhandled_input`: sale si `not OS.is_debug_build()`, igual que los trucos (F9, F10). En el `.exe`
  exportado F3 no muestra el cartel ni escribe `[SALAS]` en la consola. 244 casos OK.

### 2026-12-18 — Unión con la versión final de Tomás ("señor de las tinieblas")
- Zip `Versiones/Re-Hero-senor-de-las-tinieblas.zip`. Su base era exactamente nuestro `main` (`910205c`), así que
  entra entera sin choques de código; sólo se unió este STATUS (sus cuatro entradas de abajo, marcadas "pedido de
  Thomas", describen todo lo que trae).
- Se sacó la nota de la prueba inestable del tutorial: él la arregló (`prob_inspiracion = 0` en la prueba).
- Pruebas: 244 casos OK con Godot 4.7.2. Capturas del menú y la Pantalla 1 revisadas (letra Jersey 10, fila de
  pociones en el HUD).

### 2026-12-18 — Sala 13, espejo, corona de Malakor, escaleras y pasivas del Señor (pedido de Thomas)

- Señor de las Tinieblas: **una pasiva a la vez, la del cuerpo actual, también en frenesí** (antes en frenesí
  sumaba todas y la araña quedaba inmune a veneno, sangrado y aturdimiento).
- Sala 13: se oscurece más rápido (`rapidez_abismo` en `main.gd`, 2.5).
- Espejo: sin banner de interacción; parpadea cuando el jugador está cerca, como en su aparición.
- Malakor al morir deja una corona que brilla (`Interactivos/Corona/`, sprite `CoronaMalakor.png` dibujado por
  Claude, reemplazable). Sin banner. Al interactuar pregunta si te la llevás; "sí" lleva al final Falso Héroe.
  Cartel nuevo reutilizable: `EstadoJuego.preguntar_en_mapa()` (usa `HudCombate.preguntar`).
- Escaleras infinitas: ahora 10 vueltas (`vueltas_escalera`). Mientras tanto aparecen y se desvanecen mensajes
  que piden dar la vuelta, cada vez más seguidos (`Plataformero/susurros_escalera.gd`, textos editables arriba).
- Archivos de Thomas tocados a pedido suyo: `jefe_tinieblas.gd`, `malakor.gd` (solo suelta la corona),
  `hud_combate.gd` (función `preguntar`). Pruebas: 244 casos OK.

### 2026-12-18 — Señor de las Tinieblas, jefe final (pedido de Thomas)

- Diseño cerrado con Thomas en `DISENO_TINIEBLAS.md`. Lógica en `Escenas/Combate/Tinieblas/jefe_tinieblas.gd`,
  kit `"tinieblas"` en `kits_combate.gd`.
- Formas según los cuerpos poseídos, pasivas solo en su forma (todas en frenesí), puntos por turno (4 / 6),
  enfriamientos +10/+12/+16 s, un aturdimiento cada 2 turnos suyos, un rombo por forma.
- Frenesí a la mitad, después del Reclamo del Alma: 0 cuerpos final bueno, 4+ final malo, 1 a 3 el combate
  termina (volver a la lámpara y la pelea empieza de cero, o tomar la corona: final "Falso Héroe").
- Finales: `EstadoJuego.mostrar_final(id)` y `final_pendiente` (lo deja el jefe al morir) →
  `Escenas/Menus/PantallaFinal.tscn`. Resultado nuevo de `terminar_combate`: `"retirada"`.
- Cambios mínimos en combate (parte de Thomas, pedidos por él): `_contraatacar` pasa por `jefe.ajustar_habilidad`
  y gancho nuevo `velocidad_anim()` en `jefe_combate.gd`.
- Trucos (F10): elegir 0 / 2 / 4 cuerpos poseídos y "Pelear" contra el Señor (usa la escena del guerrero).
- Ubicado en el fondo de la sala 13 (el abismo que se oscurece): un ESPEJO suspendido en el vacío
  (`Escenas/Plataformero/Interactivos/Espejo/`). Con I se raja, sale la sombra del Señor y empieza el combate.
  El espejo se cuelga de Main (no de la sala) para que el oscurecimiento no lo apague; se ve solo con su sala.
  Si volvés (neutral) o caés, el espejo está entero otra vez. Hoja: `armar_enemigos.py espejo` (opciones
  nuevas: PNG con transparencia, "plantilla" para tiras con un objeto fijo pegado y "anclaje": "derecha").
- Fondo del combate: `Sprites/Combate/TinieblasBG.png`, oscuridad morada (el color de fondo del proyecto en los
  bordes, un poco más clara en el medio y un resplandor tenue en el piso). Pruebas: 243 casos OK.
- Sprites corruptos de las 5 formas (tiras de Thomas en `Herramientas/fuentes/tinieblas/`) armados con
  `python Herramientas/armar_enemigos.py tinieblas_<forma>` → `Sprites/Enemigos/Tinieblas/` y
  `Escenas/Combate/Tinieblas/*_frames.tres`. El script ahora también acepta tiras con fondo BLANCO (Caballero
  corrupto). Cada hoja tiene "Transformacion" (sombra → forma): para cambiar de forma el jefe la reproduce al
  revés en la vieja y hacia adelante en la nueva. En frenesí se transforma x2,5 y actúa x1,3 más rápido.

### 2026-12-18 — Balance, posesión fuera de combate, lámparas y cambio de sala (pedido de Thomas)
- Consumibles: cada uno tiene su propio enfriamiento (`"enfriamiento"` en `objetos.gd`): vida 10 s,
  tónico 24 s, furia 18 s, fuego 14 s, trueno 20 s, protección 12 s. Tónico nerfeado: +25% durante 3 turnos.
- Stats: Carisma y Sabiduría -5% por punto; Inteligencia +10% por punto; Sabiduría además alarga el
  turno en combate +0,1 s por punto (`EstadoJuego.bonus_ventana()`).
- Colmillos: si el rival está envenenado pega el doble (`"doble_envenenado"`), nada más.
- Enfriamientos: aturdimientos a 16 s (Barrido, Embestida, Escudazo); Curación 18 s, Espadas Cruzadas 14 s,
  Muro de Hierro 14 s.
- Malakor: 800 de vida y daño base 18 (+50%). Rendirse ante la orden: 50% de tu vida máxima si sos
  esqueleto (y perdés la ventana), 20% si no.
- Posesión fuera de combate: I al lado de un cuerpo tirado abre el cartel de posesión (también para volver
  al caballero). Con dos cuerpos juntos se elige el más cercano. Los cuerpos tomados quedan anotados
  (`cadaveres_tomados`) y no reaparecen al cargar.
- Cartel de posesión: cada kit tiene un `"lema"` con la identidad del cuerpo.
- Curarse con K: el caballero reza gratis; los demás cuerpos gastan una poción de vida por curación (gratis
  al lado de una lámpara). En el HUD, debajo de la llave, una poción roja con cuántas quedan.
- Lámparas: descansar revive a los enemigos vencidos y a los cuerpos poseídos (el mundo se rearma con un
  fundido): al cerrar el menú de subir de nivel (I) o al curarte con K al lado de la lámpara (te deja la vida
  llena). Solo pasar por ella no revive nada. No reviven los jefes ni los perdonados; el caballero sigue tirado.
- Pose de bloqueo: la araña levanta las patas y las sostiene; el zombi se encorva y se cubre (animación
  "Bloqueo" de sus hojas de combate). Al bloquear con guardia o defensa perfecta, destello acerado.
- Enemigos vencidos dan esquirlas (`"esquirlas"` en el kit; la Suerte suma).
- Cambio de sala (`main.gd`), versión final: la sala cambia recién cuando el jugador TERMINA de atravesar una
  Salida de la sala actual (sale de ella del lado contrario al que entró). Se calcula a mano con las formas
  cada cuadro (`_revisar_salidas`, `_toca`), no con body_entered, así las Salidas pegadas de a pares y las
  salas secretas superpuestas (S2 sobre la 2) no se pisan. Al pisar la Salida, la sala de destino ya tiene
  física (oculta). La sala nueva aparece y la vieja desaparece al instante; la cámara viaja igual. Sin gracia,
  sin paredes temporales, sin "arrepentirse": si sale por donde entró, no pasa nada. `salida.gd` ya no avisa.
- Pruebas: 199 casos OK. Cruce de salas, posesión con I, curación con poción y lámpara probados en el juego.
  Cambio de sala: pared secreta de la 2 ida y vuelta 15/15; todas las salidas laterales ida y vuelta con la araña 69/69.
- El proyectil del jugador (araña, arquero) tiene la hitbox estirada hasta los pies: rompe urnas del piso.
- Arreglada la Salida1 de la Pantalla10 (apuntaba a la 7, al lado está la 8).
- Debug de salas: F3 muestra un cartel con sala actual, salas visibles y con física, salidas que toca, cuál
  está atravesando y de qué lado entró, cámara y velocidad; en la consola, cada pisada, cruce y cambio.

### 2026-12-18 — Menús en cartas, letra nueva y HUD de combate nuevo (pedido de Thomas)
- **Letra**: `PixelifySans_SemiBold.tres` y `PixelifySans_Bold.tres` ahora apuntan a **Jersey 10**
  (`Tipografias/Jersey10-Regular.ttf`, OFL) porque Pixelify se leía mal ("25" parecía "2S"). Cambia en todo el juego
  sin tocar escenas (los nombres de los .tres quedaron por compatibilidad).
- **Fragua, lámpara y Slix en cartas** (`mejora_comun.carta_mejora`): ícono grande, nombre, puntos/cantidad y precio.
  Fragua 2 cartas, lámpara 4×2, Slix 3×2. Letras más grandes en todo el menú.
- **HUD de combate** con el arte nuevo (`Sprites/Combate/Hud/`): panel de vida de madera y hierro (el del enemigo
  espejado), barra de abajo en tres cajas (pociones, habilidades, pergaminos; `MarcoTextura` = nine-patch a media
  escala). Íconos de habilidades más grandes (40), sin botón del básico, cartel de turno encima de la barra,
  mensajes entre los dos paneles (cortan renglón; el de Malakor ahora es "Malakor siente tu cuerpo muerto.").
- **Cartelitos al pasar el mouse**: habilidades (qué hace, daño actual, enfriamiento), pociones y pergaminos (qué
  hacen, cuántos tenés, enfriamiento) y estados (nombre, turnos y descripción). `HudCombate.partir()` corta renglones.
- **Estados** en cuadraditos debajo del panel de vida con los turnos abajo; ahora también Furia, Expuesto y Anclado.
- Íconos nuevos de Thomas: pociones y pergaminos (`Sprites/Objetos/<id>.png`), Colmillos y Sentido Arácnido.
  Golpe Ráfaga usa DobleTajo. Los básicos se llaman "Ataque básico" y no tienen ícono. Se borró HabilidadTrepar.
- Tutorial de combate: el paso del básico apunta a la barra de tiempo (ya no hay botón). Su prueba ya no falla
  por una Inspiración al azar.
- Pruebas: 198 casos OK.

### 2026-12-18 — Rework de habilidades, estados y consumibles (rama local `rework-habilidades`)
Diseño de Thomas, revisado en el hilo. Todo en `kits_combate.gd`, `combate.gd`, `objetos.gd` e `iconos_estados.gd`.
- **Básico aparte**: la habilidad 0 de cada kit es un golpe simple x1 que cierra el turno; las 1–3 son las del cuerpo
  (la barra muestra 4 botones). Enfriamientos y bot recorren el tamaño del kit (Malakor sigue con 3).
- **Caballero**: Golpe Ráfaga (2 golpes x1, cd 6), Barrido de Escudo (x0.8, aturde, Protegido 2 turnos rivales, cd 9),
  Curación +20 (cd 12).
- **Zombi** (pasiva: la armadura le da vida, +5 × nivel × (1 + 10%·Resistencia), y no reduce daño; también en el
  plataformero y en el texto del herrero): Zarpazo (x0.6, veneno 2 y sangrado 2, cd 5), Embestida (sin daño, aturde,
  cd 7), Mordisco (x0.8, cura 15% de la vida máxima, cd 8).
- **Esqueleto** (inmune a veneno y sangrado): Doble Tajo (x1, cd 4), Danza de Huesos (Frenesí +40% de daño 2 turnos,
  cd 8), Espadas Cruzadas (2 golpes x0.8 + Contraataque el turno rival: para cada ataque y responde con su básico, cd 8).
- **Guerrero** (inmune a veneno, sangrado y aturdimiento; Coraza 20%): Estocada (x1.2 + Débil 2 turnos: pega 30% menos,
  cd 6), Escudazo (x0.8, aturde, cd 6), Muro de Hierro (los golpes hacen 40%, cd 7).
- **Araña** (básico: Telaraña a distancia): Telaraña Venenosa (x0.2, veneno 5 + Vulnerable 2: recibe 30% más, cd 6),
  Colmillos (cuerpo a cuerpo, x0.8; si el rival está envenenado le saca el veneno, le hace todo lo que quedaba y +x1,
  cd 6), Sentido Arácnido (+60% de chance de Inspiración 2 turnos; si lo usa un enemigo, esquiva 40%, cd 9).
- **Reducciones**: armadura, coraza, guardia, Protegido, Muro y la Debilidad del que pega se multiplican, con tope de
  90% (`TOPE_REDUCCION`); Vulnerable y crítico van aparte.
- **Quemadura** (solo el pergamino de fuego): ya no hace daño por turno; cura la mitad y no le sirve ninguna reducción.
- **Consumibles**: poción de vida +20 y saca veneno y sangrado; poción mayor → Tónico de poder (enfriamientos 50% más
  rápidos 5 turnos); antídoto → Poción de furia (+30% de daño 3 turnos). Las partidas viejas convierten los objetos
  (`OBJETOS.REEMPLAZOS`).
- Íconos de estado nuevos dibujados en código (12×12). Faltan íconos de arte: Golpe Ráfaga (usa Tajo), Colmillos (usa
  TajoSalvaje), los básicos (usan HabilidadBasico) y las imágenes de los consumibles (`Sprites/Objetos/<id>.png`).
- Pruebas: `Pruebas/prueba_habilidades.gd` nueva; 171 casos OK.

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
- [x] **Finales y créditos** en el juego: diapositivas de cada final y créditos con imágenes (Tomás, 2026-12-18).
      Juan Cruz Lucero (QA) no tiene imagen en los créditos: si se lo suma, falta la imagen (arte).
- [x] Sacar los `print(...)` de depuración (2026-12-18).
- [ ] **Partida completa de prueba** de punta a punta y **exportación final** del `.exe`, con lo de Tomás unido.
- [x] **Unir la versión final de Tomás** y la última (2026-12-18).
- [x] **Tutorial del plataformero y del combate** (2026-12-17).
- [x] **Presentación** con la división del trabajo (2026-12-18): `Herramientas/presentacion/`.
- [ ] **Pasaje angosto para la araña** (GDD, catacumbas): sin empezar.
- [ ] **Pociones y pergaminos en el combate** (los cartelitos ya dicen qué hace cada uno, de Tomás; falta lo demás):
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
- [x] Música de combate (CombateBM, antes DungeonBG), de Malakor (MalakorBM), del Señor (TinieblasBM) y ambiental del mapa (Ambiente).
- [x] Sala de Malakor en el mapa (Pantalla10) — v12.
- [x] Jefe final, Señor de las Tinieblas (`DISENO_TINIEBLAS.md`), y los finales según la corrupción (2026-12-18).
- [x] Reposeer cuerpos tirados con I (`EstadoJuego.poseer_cadaver`).
- [x] La Asaltatumbas (S3, llaves sin límite) y La Nodriza (S4, Metamorfosis) — 2026-12-18.
- [x] Salida de las salas secretas 3 y 4 — 2026-12-18.
- [ ] Mensaje de Malakor ("el cuerpo muerto que poseés") sale también con el caballero, sin chequear
      `EstadoJuego.poseido` (`jefe_malakor.gd:61`).
- [ ] Equilibrio del combate (vida, daño y enfriamientos en `kits_combate.gd`; ritmo del bot en `combate.gd`).
- [ ] Contarle que el cartel de turno quedó más chico (2026-12-15 (5)) para que se vea la telaraña.

Notas:
- Pantallas 3, 7 y 8 sin enemigos **a propósito**: son salas de trampas (dardos con placas) y Slix estaba en la 3 y ahora está en la S2.
  Ya eran así en el diseño original del equipo; los duendes se agregaron el 17/10 y se sacaron el 20/11.
- Guardado: los objetos pintados como escenas en un TileMapLayer se guardan por capa y celda
  (`_clave_mundo` en `estado_juego.gd`). Si se mueve uno de lugar en el editor, en las partidas viejas vuelve a aparecer.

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
