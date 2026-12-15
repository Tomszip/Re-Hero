# ReHero

Plataformero 2D en pixel art con **combate por turnos** y **posesión de cuerpos**, hecho en
Godot 4.7 por el equipo STTF como trabajo final de la materia Desarrollo de Videojuegos.

Un caballero recorre las catacumbas de una necrópolis. Cuando toca a un enemigo, el mundo se
congela y empieza un combate por turnos. Si gana, puede **poseer el cuerpo del enemigo** y seguir
la aventura con su aspecto y sus habilidades: por ejemplo, como araña dispara telarañas.

## Cómo jugar

1. Instalar [Godot 4.7](https://godotengine.org/) (versión estándar, no .NET).
2. Abrir `project.godot` y apretar **F5**. El juego arranca en el menú principal.

| Acción | Tecla |
|---|---|
| Moverse / escaleras | `A` `D` / `W` `S` |
| Saltar | `Espacio` |
| Atacar | `J` |
| Escudo | `L` |
| Curarse | `K` |
| Interactuar (lámparas, herrero, Slix, puertas) | `I` |
| Habilidades, pociones y pergaminos en combate | clic en su botón |
| Crítico / defensa perfecta (cuando el héroe brilla) | `Espacio` / `Shift` |
| Elegir en un evento de combate | `W` `A` `S` `D` |
| Inventario (pociones y pergaminos) | `Tab` |
| Pausa (guardar, cargar, opciones) | `Esc` |

Todas las teclas se pueden cambiar en **Opciones › Controles**. En los menús también se puede
navegar con `W` `A` `S` `D` y confirmar con `Enter`.

## Mecánicas

- **Exploración**: el mapa se divide en pantallas conectadas y la cámara salta de una a otra.
  Hay llaves, cofres, palancas, objetos destructibles, trampas y esquirlas (la moneda del juego).
- **Enemigos**: cada uno cuida su territorio. Cuando te descubre le salta un **"!"** sobre la cabeza
  y te persigue; si salís, espera unos segundos y vuelve a su lugar. La araña no se mueve, pero
  te escupe telaraña apenas te ve.
- **Combate por turnos con ventana de tiempo**: cada turno abre con un ataque básico automático.
  Después hay unos segundos para usar habilidades con enfriamiento: ataques fuertes, curación,
  guardia o esquiva. El enemigo es un bot que elige según su vida y sus habilidades disponibles.
  Al volver de un combate hay 2 segundos de **tregua** (el héroe parpadea) para alejarse de otros enemigos.
- **Efectos de estado**: algunas habilidades y pergaminos dejan efectos que se ven como íconos en
  la placa de vida, con los turnos que les quedan.

  | Efecto | Qué hace |
  |---|---|
  | Veneno | 5% de la vida máxima al empezar cada turno. Red Venenosa de la araña |
  | Sangrado | 4% por turno. Danza de Huesos del esqueleto (los esqueletos son inmunes a ambos) |
  | Quemadura | 6% por turno. Pergamino de fuego |
  | Aturdido | Pierde su turno (o su ventana de habilidades). Escudazo, Golpe Fuerte, pergamino de trueno |
  | Expuesto / Furia / Anclado | Recibe críticos / pega más fuerte / no puede tener Inspiración (eventos y jefes) |
  | Protegido | Los golpes hacen la mitad. Pergamino de protección |

- **Posesión**: al ganar, el juego muestra las habilidades del enemigo y podés quedarte con su
  cuerpo. Tu cuerpo de caballero queda tirado donde peleaste y peleás con el kit del cuerpo nuevo.
- **Lámparas** (punto de descanso): ahí revivís si caés, y se suben estadísticas con esquirlas
  (máximo 10 cada una):

  | Estadística | Efecto por punto |
  |---|---|
  | Constitución | +10 de vida máxima |
  | Resistencia | Potencia la armadura (+10% de lo que frena) |
  | Fuerza | +10% de daño en combate |
  | Agilidad | +3% de velocidad al caminar |
  | Percepción | +3% de chance de hallar una poción al romper urnas, cajas o paredes |
  | Inteligencia | +5% de daño de los pergaminos |
  | Suerte | +2,5% de esquirlas al recogerlas |
  | Carisma | −2% en los precios de Slix y del herrero |

- **Herrero** (la fragua): mejora la espada (daño base) y la armadura (daño que frena), hasta nivel 10.
- **Slix, el vendedor**: un goblin estafador que vende pociones y pergaminos. Al principio cobra
  caro, pero cada compra suma confianza: con 3 compras baja los precios un 20% y con 6 un 40%.
- **Inventario** (`Tab`): hasta 9 de cada objeto. Las pociones de vida se pueden beber fuera de combate.

  | Objeto | Efecto |
  |---|---|
  | Poción de vida / mayor | Cura 30 / 60 |
  | Antídoto | Saca los efectos negativos |
  | Pergamino de fuego | 20 de daño + Quemadura |
  | Pergamino de trueno | 15 de daño + Aturdido |
  | Pergamino de protección | Protegido por un turno |

- **Pausa, guardado y opciones** (`Esc`): 3 ranuras de partida con miniatura, fecha y tiempo jugado
  (se guarda el héroe, el inventario, los enemigos vencidos y lo que cambió en el mundo).
  Opciones de audio (general, música, efectos), video (resolución, pantalla completa, V-Sync) y
  controles. **Continuar** en el menú principal abre las partidas guardadas.
- **Derrota**: si caés, revivís en la última lámpara y perdés parte de las esquirlas.

### Enemigos de las catacumbas

| Enemigo | Dónde | Vida | Estilo | Habilidades |
|---|---|---|---|---|
| Zombi | Pantalla 1 | 110 | Lento y resistente | Zarpazo · Embestida · Mordisco (se cura) |
| Esqueleto | Pantallas 5 y 9 | 90 | Rápido, dos espadas | Doble Tajo · Danza de Huesos (sangrado) · Espadas Cruzadas (guardia) |
| Guerrero esqueleto | Pantalla 4 | 130 | Escudo, mucha vida | Estocada · Escudazo (puede aturdir) · Muro de Hierro (guardia) |
| Araña de la cripta | Pantallas 2, 5 y 9 | 85 | A distancia | Telaraña · Red Venenosa (veneno) · Trepar (esquiva) |

## Pruebas automáticas

La carpeta `Pruebas/` tiene 7 grupos de pruebas (122 casos) que juegan partes del juego sin
ventana y verifican los resultados: inventario y precios, efectos de estado, estadísticas,
herrero y lámpara, pausa/inventario/controles, enemigos (piso, persecución, vuelta, disparo,
"!", tregua) y guardar/cargar. No tocan las partidas ni las opciones del jugador.

Desde la carpeta del proyecto (con la versión *console* de Godot, para ver el resultado):

```
Godot_v4.7.1-stable_win64_console.exe --headless --path . -s res://Pruebas/correr_pruebas.gd
```

Para correr un solo grupo se agrega su nombre al final: `... -- prueba_guardado`.
Muestra `OK` o `FALLÓ` por cada caso y un resumen; termina con código 0 si pasó todo.
Tarda menos de un minuto.

## Estructura del proyecto

```
estado_juego.gd        Autoload: estado global (combate, posesión, enemigos vencidos, inventario,
                       pausa, partidas guardadas, opciones, tregua, música, revivir)
Escenas/
  Main.tscn, main.gd   Mundo: pantallas dentro de "Region" y cámara por pantalla
  Pantallas/           Cada pantalla del mapa (Esquema.tscn las ubica todas)
  Personaje/           Jugador: movimiento, escudo, curación, posesión, estadísticas
  Plataformero/
    Enemigos/          enemigo.gd (IA y alerta "!") + una escena por tipo, heredada de enemigo.tscn
    Proyectiles/       Flecha y telaraña (de enemigos o del jugador poseído)
    Interactivos/      Lámparas, herrero, Slix y su tienda, cofres, destructibles, trampas…
  Objetos/             objetos.gd: catálogo de pociones y pergaminos
  Combate/             combate.gd (turnos y bot), kits_combate.gd (habilidades de cada cuerpo),
                       eventos_combate.gd, jefe_combate.gd, iconos_estados.gd, hud_combate.gd;
                       una carpeta por enemigo/jefe (Arana/, Esqueleto/, Malakor/...) con sus hojas
  Menus/               Menú principal, pausa, inventario, derrota
    Comun/             Estilo de los menús, ventana de opciones y ranuras de guardado
  Hud y Menus/         HUD, menús del herrero y de la lámpara (mejora_comun.gd: piezas y animaciones)
Pruebas/               Pruebas automáticas (correr_pruebas.gd + una suite por sistema)
Sprites/               Héroe, enemigos (versión mundo y combate), íconos, tileset
Herramientas/          Scripts para armar sprites (no forman parte del juego)
  armar_enemigos.py    Arma las hojas de enemigos y NPC a partir de tiras generadas con IA
  recortar_iconos.py   Recorta los íconos de habilidades
  fuentes/             Imágenes originales, por región y enemigo
Tipografias/           Jacquard 24 y Pixelify Sans (licencia SIL OFL)
STATUS.md              Registro detallado de cambios y lista de pendientes
```

### Cómo funciona un combate

1. El enemigo toca al jugador (`enemigo.gd`) y llama a `EstadoJuego.iniciar_combate()`.
2. `EstadoJuego` congela y oculta el mundo (no lo descarga) y monta `Combate.tscn` encima,
   con el kit y los sprites del enemigo.
3. Cada turno empieza aplicando los efectos de estado, abre una ventana corta para encadenar
   habilidades y cierra con el básico (detalle en `DISENO_COMBATE.md`).
4. Al terminar (`vencer`, `poseer` o `derrota`) se quita el combate, el mundo sigue exactamente
   donde estaba y empieza la tregua. El enemigo vencido queda marcado para no volver a aparecer.

### Agregar un enemigo nuevo

1. Guardar las tiras de animación (fondo magenta, mirando a la izquierda) en
   `Herramientas/fuentes/<región>/<enemigo>/`.
2. Configurarlo en `ENEMIGOS` dentro de `armar_enemigos.py` y correr
   `python Herramientas/armar_enemigos.py <enemigo>` (requiere numpy, Pillow y scipy).
3. Crear su kit en `kits_combate.gd` (una habilidad puede dejar un efecto con la clave `"aplica"`)
   y una escena heredada de `enemigo.tscn` con sus sprites (ver `zombi.tscn`).
4. Ubicarlo en una pantalla, dentro del nodo `Enemigos`.

### Agregar un objeto

Sumarlo a `DATOS` en `Escenas/Objetos/objetos.gd` (nombre, precio, descripción y efecto) y a la
lista `POCIONES` o `PERGAMINOS`. Si existe `Sprites/Objetos/<id>.png` se usa como ícono; si no,
se dibuja uno por código. Slix lo vende automáticamente.

## Créditos

- Equipo STTF.
- Tipografías: Jacquard 24 y Pixelify Sans (Google Fonts, SIL Open Font License 1.1).
- Los sprites de los enemigos, de Slix y los íconos de habilidades se generaron con IA y después
  se procesaron con las herramientas del proyecto.
