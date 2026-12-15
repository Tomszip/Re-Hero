# ReHero — Estado del proyecto

Plataformero 2D pixel art con combate por turnos (Godot 4.7, GL Compatibility).
Final de la materia Desarrollo de Videojuegos.

## ▶ Próxima sesión: empezar por acá (actualizado 2026-12-14, entrega 2026-12-18)

Estado: rama `enemigos-y-menu` subida a `mio/main` (último commit `ecaf1a9`). Las 123 pruebas automáticas pasan.
No commitear `project.godot` (modificado antes, no es nuestro) ni `Herramientas/fuentes/catacumbas/jefe/` (de Tomás).

1. **Unión con la versión de Tomás (v9) — EN CURSO en la rama `union-tomas`**
   - El zip está en `versiones/Re-Hero-v9.zip` (dentro del proyecto: ignorarlo en git y ponerle `.gdignore`).
     Se descomprime en el scratchpad para trabajar.
   - Base común: nuestro commit `639301f`. Tomás cambió 187 archivos (casi todos nuevos o movidos: una carpeta por
     enemigo en `Escenas/Combate/<Enemigo>/` y `Sprites/Enemigos/<Enemigo>/`, Malakor, `trucos.gd` (F10, autoload
     "Trucos"), `eventos_combate.gd`, `jefe_combate.gd`, `inspiracion.gdshader`, CONTEXTO.md, DISENO_COMBATE.md).
     Nosotros cambiamos 95. Los dos tocamos 10: combate.gd, hud_combate.gd, kits_combate.gd, jugador.gd, enemigo.gd,
     main.gd, armar_enemigos.py, estado_juego.gd, project.godot, STATUS.md (`git merge-file`: 13 conflictos en 6 archivos).
   - Única ruta nuestra rota por los movimientos: `tienda_slix.gd` → `Escenas/Combate/Duende/duende_combate_frames.tres`.
   - **Decisiones del usuario (2026-12-14):**
     - Efectos de estado: queda el sistema de Tomás (`estados` en combate.gd: aturdido, expuesto, furia, anclado,
       veneno) y se le **suman** sangrado, quemadura, protegido y los íconos de `estados_combate.gd`; después se borra
       `estados_combate.gd`. La clave `"aplica"` de nuestros kits se pasa al formato de Tomás (`"aturde"`, `"veneno"`...).
     - Tregua: queda la **gracia de Tomás** (`puede_iniciar_combate`, `_dar_gracia`, `iniciar_parpadeo_gracia`).
       Borrar nuestra `tregua`/`en_tregua`/`_avanzar_tregua`/`_revisar_contacto` y ajustar `prueba_enemigos.gd`.
     - Objetos en combate: conectar las ranuras de Tomás (`_usar_consumible`, `hud.consumible(...)`) con
       `EstadoJuego.inventario`/`usar_objeto`. Documentarlo para Tomás.
     - Posesión: queda **la nuestra** (`preguntar_posesion(nombre, kit)` con habilidades) + su regla `poseible`.
   - Otros ajustes: Tomás sacó las acciones `habilidad_1..3` (ahora clic) y agregó `critico` (Espacio) y
     `defensa_perfecta` (Shift): cambiar la lista de controles en `estado_juego.gd`. Guardar `flags` y
     `eventos_vistos` en el guardado. Unir README/STATUS con CONTEXTO.md y DISENO_COMBATE.md de Tomás.
   - Al terminar: correr pruebas, sacar capturas (combate, Malakor, tienda), mostrar al usuario y recién ahí pasar a main.
2. **Lista para el usuario**: las actualizaciones que hicimos a partir de los mensajes de Tomás que el usuario adjuntó
   en la sesión anterior. Buscarlas en este registro de cambios: entradas que mencionan a Tomás, y los pendientes "lo ve Tomás".
3. **Limpieza del repo**:
   - Agregar `*.tmp` al `.gitignore` y hacer `git rm --cached` de los `.tmp` commiteados.
   - Archivos viejos sin uso, a borrar **solo si el usuario confirma**: `Sprites/EnemigosSprites.png`,
     `Sprites/Habilidades/TableroFinal.png`, `Sprites/Habilidades/HabilidadBloqueada.png`, `Audio/Caminar.wav`,
     `Sprites/Plataformero/LlaveFaltante.png`, `Sprites/Tileset1.png`, `Herramientas/fuentes/duende_hoja.jpg`,
     `Escenas/Hud y Menus/MenuLampara/FilaStat.tscn` (lo reemplazó el menú hecho por código).
4. **Créditos del README**: pedir al usuario los nombres del equipo y el origen de los sonidos y la música.
5. **README vs. combate**: el README dice que la Fuerza y la espada suben el daño en combate. Si Tomás no lo conectó, aclararlo.
6. Opcional: imágenes de Slix (sección "Slix: imágenes pendientes") y "Detalle técnico" del resumen para el equipo.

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

## Problemas conocidos / pendientes

Prioridad alta (afectan cómo se juega):
- [ ] **Resumen para el equipo**: sumar la sección "Detalle técnico" (memoria, derrota, posesión, enemigos, combate,
      paneles, menú, sprites) al PDF y a la página compartida (https://claude.ai/artifact/L139ER3NbDWewCmSwfCVTv).
- [ ] **Vida en combate**: `combate.gd` arranca con 100 de vida fija e ignora la vida real del jugador
      (`90 + constitucion*10`). La vida perdida en combate tampoco vuelve al plataformero. Ahora que el mundo no se
      destruye, el combate puede leer y devolver la vida directamente del nodo del jugador.
- [ ] **Mejoras del herrero no llegan al combate**: `combate.gd` lee `bonus_arma_guardado`, `fuerza_guardada`,
      `bonus_armadura_guardado` y `resistencia_guardada`, que no existen en `EstadoJuego` → siempre valores por defecto.

Arquero:
- [x] ~~Ubicar los arqueros junto a cofres~~: ya no hay arqueros en el mapa de las catacumbas (las arañas cumplen ese papel).
- [x] Al volver de un combate hay 2 s de tregua (el jugador parpadea): ningún enemigo puede empezar otro combate
      (ver 2026-12-13).

Prioridad media (completan el juego):
- [x] Menú principal / pantalla de título y menú de pausa.
- [x] Guardado de partida (3 ranuras). Límite: si un TileMap tiene dos escenas iguales (ej. dos llaves), sus nombres
      automáticos pueden variar y una llave juntada podría volver al cargar.
- [ ] Música propia de combate y sonidos del duende.
- [x] Vida y daño por enemigo: ya están en cada kit de `kits_combate.gd` (zombi 110/10, esqueleto 90/11, guerrero 130/9,
      araña 85/10). Falta ajustarlos jugando (lo ve Tomás).
- [x] El enemigo se cubre en combate: habilidades de guardia/evasión del kit, el bot las usa más con poca vida.

Prioridad baja / prolijidad:
- [ ] Tira de **Correr** con poco movimiento de piernas (parece deslizarse); regenerar con pasos marcados.
- [ ] Tiras opcionales para Escudo, Salto y Descanso (hoy reusan Idle/Correr; solo se ven con el héroe poseído).
- [ ] Archivos `*.tmp` del editor commiteados (siguen en el repo) → agregar `*.tmp` al `.gitignore` y `git rm --cached`.
- [ ] Archivos que ya no se usan (del juego original; decidir con el equipo): `Sprites/EnemigosSprites.png`,
      `Sprites/Habilidades/TableroFinal.png`, `Sprites/Habilidades/HabilidadBloqueada.png`, `Audio/Caminar.wav`
      (nunca se usó), `Sprites/Plataformero/LlaveFaltante.png`, `Sprites/Tileset1.png`.
- [ ] `Sprites/EnemigosSprites.png` (placeholder viejo) y `Herramientas/fuentes/duende_hoja.jpg` ya no se usan.
- [x] README con controles, estructura y cómo correrlo (falta sólo créditos de assets).

## Slix: imágenes pendientes (ChatGPT, adjuntar `Herramientas/fuentes/slix/slix_base.webp`)
- [ ] **Hablar** (4 cuadros): editar `slix_base.webp` cambiando sólo la boca y una mano que gesticula; se usaría al abrir la tienda.
- [ ] **Retrato** para la tienda (busto, 128x96, fondo #1b1424): hoy usa la cara del duende. Asignarlo en `slix.tscn` → `retrato`.
- [ ] **Íconos de los 6 objetos** (32x32, fila sobre magenta, sin marco; estilo de `fuentes/iconos/icons_duende.jpg`):
  poción de vida (rojo), vida mayor (carmesí), antídoto (verde), pergamino de fuego, de trueno y de protección.
  Cortarlos en `Sprites/Objetos/<id>.png` (ids en `objetos.gd`): el juego los toma solo.

## Prompt para las tiras (IA de imágenes)
Adjuntar: imagen del duende (`fuentes/duende_referencia.webp`) + la fila del héroe de esa animación.
Pedir: pixel art, una fila de N frames, **todos mirando a la izquierda**, mismo tamaño y misma línea
de pies, sin antialias, contorno oscuro de 1 px, **fondo magenta plano #FF00FF**, sin texto ni grilla.
Guardar en PNG (no jpg) en `Herramientas/fuentes/`.

## Menú principal: próximos pasos (etapa 2)
- [ ] Pestaña **Crónica** con las estadísticas reales del héroe (vida, esquirlas, llaves, constitución, fuerza...).
- [x] **Continuar** cuando exista el guardado de partida (y mostrar en qué pantalla quedó).
- [x] **Menú de pausa** con el mismo estilo de libro (Esc en el juego): continuar, opciones, volver al menú.
- [ ] Pestañas Mapa y Reliquias: solo si el juego llega a tener esos sistemas.
- [ ] Pedir al amigo el `key-art.png` original sin las flechas de carrusel.

## Ventana de combate: lo que falta
- [ ] Retratos dibujados para las placas (hoy recortes del sprite). Los íconos ya son definitivos.
- [ ] Ajustar el equilibrio jugando (vida, daño, enfriamientos en `kits_combate.gd`; ritmo del bot en `combate.gd`).

## Próximo enemigo: duende chamán (en diseño)
- Referencia: `Herramientas/fuentes/chaman_referencia.webp` (mira a la DERECHA: pedir que lo espejen).
- Hechas: `chaman_idle.png` (5) y `chaman_hechizo.png` (6, el orbe se forma en la mano y se lanza).
- [ ] **Rehacer Correr**: `chaman_correr_FONDO_NEGRO_rehacer.png` salió con fondo NEGRO (el script sólo saca el magenta;
      con fondo negro se borraría también el contorno) y casi sin movimiento de piernas. Pedir 8 frames, fondo #FF00FF.
- [ ] `chaman_herido.png` (4) · [ ] `chaman_muerte.png` (8) · [ ] `chaman_orbe.png` (4, proyectil aparte)
- [ ] Opcionales: `chaman_impacto.png` (4, explosión) y `chaman_especial.png` (6, habilidad propia en combate).
- [ ] Implementarlo (kit de combate, comportamiento en el plataformero) cuando estén al menos Idle, Hechizo, Orbe y Muerte.

## Zombi: opcionales pendientes
- [ ] `zombi_levantarse` (6): que esté tirado en una cripta y se levante al acercarte.
- [x] `zombi_mordisco`: el Mordisco ya usa "Ataque Fuerte" (tira `Zombie_second_attack`).

## Próximo enemigo: esqueleto de la cripta (en diseño)
- Referencia: `Herramientas/fuentes/esqueleto_referencia.webp` (de frente/derecha: pedir que mire a la IZQUIERDA).
  Esqueleto con dos espadas oxidadas y taparrabos. Cuerpo a cuerpo, sin proyectil.
- Misma estatura que el duende guerrero (adjuntar `tira_idle.png` como referencia de altura).
- Tiras: `esqueleto_idle` (5), `esqueleto_correr` (8), `esqueleto_ataque` (5), `esqueleto_herido` (4),
  `esqueleto_muerte` (8); opcionales `esqueleto_bloqueo` (4) y `esqueleto_rearmarse` (6). Íconos: `iconos_esqueleto.png`.

## Próximo enemigo: araña de la cripta (en diseño)
- Referencia: `Herramientas/fuentes/arana_referencia.webp` (vista de frente: pedir de PERFIL mirando a la IZQUIERDA).
  Araña gigante negro-violácea, ojos brillantes, colmillos. Más baja y ancha que un duende.
- Tiras: `arana_idle` (5), `arana_caminar` (8), `arana_ataque` (5, mordida), `arana_herido` (4), `arana_muerte` (8);
  opcionales `arana_escupir` (6) + proyectil `arana_telarana` (4), y `arana_bajar` (6, baja del techo colgada de un hilo).
- Al armar sus hojas: alto propio más bajo que el de los duendes (definir en `armar_enemigos.py`).
- Íconos: `iconos_arana.png`.

## Ideas próximas
- Más tipos de enemigo reutilizando la misma grilla y el script de conversión.
- Que cada enemigo pase sus stats (vida, daño, sprite) al combate vía `EstadoJuego`.
