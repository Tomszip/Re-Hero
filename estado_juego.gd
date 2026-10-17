extends Node

var poseido := false

var reproductor_musica: AudioStreamPlayer

# --- Punto de regreso desde combate ---
var hay_punto_de_regreso := false
var pantalla_regreso: String = ""
var posicion_regreso: Vector2 = Vector2.ZERO

# --- Enemigos ya derrotados (por id), para que reaparezcan muertos ---
var enemigos_derrotados: Array[String] = []
var id_enemigo_en_combate: String = ""

# --- Tipo de enemigo con el que se pelea (lo carga el enemigo al tocar al jugador) ---
var frames_combate_enemigo: SpriteFrames = null   # sprites grandes para la escena de combate
var frames_mundo_enemigo: SpriteFrames = null     # sprites del plataformero (para la posesión)
var enemigo_ataca_a_distancia := false            # el arquero no embiste: dispara desde su lugar
var frames_poseido: SpriteFrames = null           # en qué enemigo se convirtió el jugador

# --- Stats del jugador, para no resetear vida/escudo/inventario al volver ---
var stats_guardados := false
var hp_guardado := 0
var usos_escudo_guardado := 3
var llaves_guardadas := 0
var esquirlas_guardadas := 0

const ESCENA_COMBATE := "res://Escenas/Combate/Combate.tscn"
const ESCENA_JUEGO := "res://Escenas/Main.tscn"
const RUTA_OPCIONES := "user://opciones.cfg"

# --- Opciones (se guardan en disco y se aplican al arrancar) ---
var volumen_general := 1.0     # 0..1
var volumen_musica := 1.0      # 0..1

const DURACION_FUNDIDO := 0.35

var _capa_fundido: CanvasLayer
var _rect_fundido: ColorRect
var _cambiando_escena := false

func _ready() -> void:
	reproductor_musica = AudioStreamPlayer.new()
	reproductor_musica.bus = &"Musica"
	add_child(reproductor_musica)
	cargar_opciones()

	# Fundido a negro global para los cambios de escena (sobrevive al cambio).
	_capa_fundido = CanvasLayer.new()
	_capa_fundido.layer = 100
	add_child(_capa_fundido)
	_rect_fundido = ColorRect.new()
	_rect_fundido.color = Color(0, 0, 0, 0)
	_rect_fundido.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect_fundido.set_anchors_preset(Control.PRESET_FULL_RECT)
	_capa_fundido.add_child(_rect_fundido)

# Punto único de entrada al combate: lo llama el enemigo al tocar al jugador.
func iniciar_combate(id_enemigo: String, pantalla: String, jugador: Node2D, enemigo: Node = null) -> void:
	if _cambiando_escena:
		return
	_cambiando_escena = true

	id_enemigo_en_combate = id_enemigo
	if enemigo != null:
		frames_combate_enemigo = enemigo.frames_combate
		frames_mundo_enemigo = enemigo.anim.sprite_frames
		enemigo_ataca_a_distancia = enemigo.ataque_a_distancia
	guardar_punto_de_regreso(pantalla, jugador.global_position)
	if "hp_actual" in jugador:
		guardar_stats_jugador(jugador.hp_actual, jugador.usos_escudo, jugador.llaves, jugador.esquirlas_alma)

	# Congelamos al jugador mientras dura el fundido.
	jugador.set_physics_process(false)
	await cambiar_escena_con_fundido(ESCENA_COMBATE)

func cambiar_escena_con_fundido(ruta: String) -> void:
	_cambiando_escena = true
	var tween := create_tween()
	tween.tween_property(_rect_fundido, "color:a", 1.0, DURACION_FUNDIDO)
	await tween.finished
	get_tree().change_scene_to_file(ruta)
	await get_tree().process_frame
	await get_tree().process_frame
	var tween_vuelta := create_tween()
	tween_vuelta.tween_property(_rect_fundido, "color:a", 0.0, DURACION_FUNDIDO)
	await tween_vuelta.finished
	_cambiando_escena = false

# Vive en el Autoload, así que sobrevive a los cambios de escena
# (plataformero <-> combate) en vez de cortarse cada vez.
func reproducir_musica(pista: AudioStream) -> void:
	if pista == null:
		return
	if reproductor_musica.stream == pista and reproductor_musica.playing:
		return
	reproductor_musica.stream = pista
	reproductor_musica.play()

# --- Partida nueva: todo vuelve al estado inicial ---
func nueva_partida() -> void:
	poseido = false
	frames_poseido = null
	hay_punto_de_regreso = false
	pantalla_regreso = ""
	posicion_regreso = Vector2.ZERO
	enemigos_derrotados.clear()
	id_enemigo_en_combate = ""
	frames_combate_enemigo = null
	frames_mundo_enemigo = null
	enemigo_ataca_a_distancia = false
	stats_guardados = false

# --- Opciones de audio ---
func aplicar_opciones() -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(&"Master"), linear_to_db(maxf(volumen_general, 0.0001)))
	var bus_musica := AudioServer.get_bus_index(&"Musica")
	if bus_musica >= 0:
		AudioServer.set_bus_volume_db(bus_musica, linear_to_db(maxf(volumen_musica, 0.0001)))

func cargar_opciones() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(RUTA_OPCIONES) == OK:
		volumen_general = cfg.get_value("audio", "general", 1.0)
		volumen_musica = cfg.get_value("audio", "musica", 1.0)
	aplicar_opciones()

func guardar_opciones() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "general", volumen_general)
	cfg.set_value("audio", "musica", volumen_musica)
	cfg.save(RUTA_OPCIONES)

func guardar_punto_de_regreso(pantalla: String, posicion: Vector2) -> void:
	hay_punto_de_regreso = true
	pantalla_regreso = pantalla
	posicion_regreso = posicion

func marcar_enemigo_derrotado(id_enemigo: String) -> void:
	if id_enemigo != "" and not enemigos_derrotados.has(id_enemigo):
		enemigos_derrotados.append(id_enemigo)

func enemigo_esta_derrotado(id_enemigo: String) -> bool:
	return enemigos_derrotados.has(id_enemigo)

func guardar_stats_jugador(hp: int, usos_escudo: int, llaves: int, esquirlas: int) -> void:
	stats_guardados = true
	hp_guardado = hp
	usos_escudo_guardado = usos_escudo
	llaves_guardadas = llaves
	esquirlas_guardadas = esquirlas
