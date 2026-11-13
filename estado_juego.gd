extends Node

var reproductor_musica: AudioStreamPlayer

# --- Enemigos ya derrotados (por id): si se recarga el mundo, reaparecen muertos ---
var enemigos_derrotados: Array[String] = []
var id_enemigo_en_combate: String = ""

# --- Tipo de enemigo con el que se pelea (lo carga el enemigo al tocar al jugador) ---
var frames_combate_enemigo: SpriteFrames = null   # sprites grandes para la escena de combate
var frames_mundo_enemigo: SpriteFrames = null     # sprites del plataformero (para la posesión)
var enemigo_ataca_a_distancia := false            # el arquero no embiste: dispara desde su lugar
var kit_enemigo := "duende"                       # habilidades del enemigo en combate (kits_combate.gd)

# --- Posesión: en qué cuerpo está el jugador ---
var poseido := false
var frames_poseido: SpriteFrames = null           # sprites del plataformero del cuerpo poseído
var frames_combate_poseido: SpriteFrames = null   # sprites de combate del cuerpo poseído
var poseido_a_distancia := false                  # el cuerpo poseído ataca con flechas
var kit_poseido := "caballero"                    # habilidades del cuerpo poseído en combate

const ESCENA_COMBATE := "res://Escenas/Combate/Combate.tscn"
const ESCENA_JUEGO := "res://Escenas/Main.tscn"
const ESCENA_MENU := "res://Escenas/Menus/MenuPrincipal.tscn"
const ESCENA_DERROTA := "res://Escenas/Menus/PantallaDerrota.tscn"
const PERDIDA_ESQUIRLAS := 0.5      # al caer se pierde esta fracción de las esquirlas

# --- Dónde reaparece el jugador al caer: la última lámpara usada (o el inicio) ---
var reaparicion_pantalla := ""
var reaparicion_posicion := Vector2.ZERO
const RUTA_OPCIONES := "user://opciones.cfg"

# --- Opciones (se guardan en disco y se aplican al arrancar) ---
var volumen_general := 1.0     # 0..1
var volumen_musica := 1.0      # 0..1

const DURACION_FUNDIDO := 0.35

var _capa_fundido: CanvasLayer
var _rect_fundido: ColorRect
var _cambiando_escena := false

# --- Lo que hay que restaurar al volver del combate ---
var _mundo: Node = null            # Main: queda pausado y oculto durante el combate
var _combate: Node = null
var _jugador: Node2D = null
var _enemigo: Node2D = null
var _capas_ocultas: Array[CanvasLayer] = []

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

# ------------------------------------------------------------------ combate
# Punto único de entrada al combate: lo llama el enemigo al tocar al jugador.
# El mundo NO se destruye: se pausa y se oculta, y el combate se monta encima.
# Así al volver todo sigue igual (cajas rotas, cofres, llaves, palancas, enemigos...).
func iniciar_combate(id_enemigo: String, jugador: Node2D, enemigo: Node2D = null) -> void:
	if _cambiando_escena:
		return
	_cambiando_escena = true

	id_enemigo_en_combate = id_enemigo
	_jugador = jugador
	_enemigo = enemigo
	if enemigo != null:
		frames_combate_enemigo = enemigo.frames_combate
		frames_mundo_enemigo = enemigo.anim.sprite_frames
		enemigo_ataca_a_distancia = enemigo.ataque_a_distancia
		kit_enemigo = enemigo.kit_combate
	jugador.set_physics_process(false)

	await _fundido(1.0)
	_mundo = get_tree().current_scene
	_mundo.process_mode = Node.PROCESS_MODE_DISABLED
	_mundo.visible = false
	_capas_ocultas.clear()
	for capa in _mundo.find_children("*", "CanvasLayer", true, false):
		if capa.visible:
			capa.visible = false
			_capas_ocultas.append(capa)
	var camara := _mundo.get_node_or_null("Camera2D") as Camera2D
	if camara:
		camara.enabled = false        # si no, la cámara del mundo correría el dibujo del combate
	_combate = load(ESCENA_COMBATE).instantiate()
	get_tree().root.add_child(_combate)
	get_tree().current_scene = _combate
	await _fundido(0.0)
	_cambiando_escena = false

# Lo llama el combate al terminar. resultado:
#  "vencer"  el enemigo queda tirado en el plataformero.
#  "poseer"  el jugador se queda con el cuerpo del enemigo y en el piso queda
#            tirado el cuerpo que tenía antes.
#  "derrota" el enemigo vuelve a su puesto y aparece la pantalla "HAS CAÍDO".
func terminar_combate(resultado: String) -> void:
	if _mundo == null or not is_instance_valid(_mundo):
		# Combate abierto suelto (por ejemplo, para probarlo): no hay mundo al que volver.
		cambiar_escena_con_fundido(ESCENA_MENU if resultado == "derrota" else ESCENA_JUEGO)
		return
	_cambiando_escena = true
	await _fundido(1.0)
	var frames_combate_del_enemigo := frames_combate_enemigo
	_combate.queue_free()
	_combate = null
	get_tree().current_scene = _mundo
	_mundo.process_mode = Node.PROCESS_MODE_INHERIT
	_mundo.visible = true
	for capa in _capas_ocultas:
		capa.visible = true
	_capas_ocultas.clear()
	var camara := _mundo.get_node_or_null("Camera2D") as Camera2D
	if camara:
		camara.enabled = true

	if is_instance_valid(_enemigo):
		if resultado == "derrota":
			_enemigo.reiniciar()
		elif resultado == "poseer":
			_dejar_cuerpo_tirado(_jugador, _enemigo)
			poseido = true
			frames_poseido = frames_mundo_enemigo
			frames_combate_poseido = frames_combate_del_enemigo
			poseido_a_distancia = enemigo_ataca_a_distancia
			kit_poseido = kit_enemigo
			_jugador.global_position.x = _enemigo.global_position.x   # el jugador "entra" al cuerpo del enemigo
			_enemigo.queue_free()
			_jugador.aplicar_cuerpo()
		else:
			_enemigo.mostrar_derrotado()
	_jugador.set_physics_process(true)
	_enemigo = null
	if resultado == "derrota":
		_jugador.caer()
		mostrar_derrota()
	await _fundido(0.0)
	_cambiando_escena = false

# ------------------------------------------------------------------ derrota
func registrar_descanso(lugar: Node2D) -> void:
	reaparicion_pantalla = _pantalla_de(lugar)
	reaparicion_posicion = lugar.global_position

func registrar_inicio(pantalla: String, posicion: Vector2) -> void:
	if reaparicion_pantalla == "":
		reaparicion_pantalla = pantalla
		reaparicion_posicion = posicion

func mostrar_derrota() -> void:
	if get_tree().root.has_node("PantallaDerrota"):
		return
	var pantalla: Node = load(ESCENA_DERROTA).instantiate()
	pantalla.name = "PantallaDerrota"
	get_tree().root.add_child(pantalla)

# Revive en la última lámpara: vida llena y se pierde parte de las esquirlas.
# El mundo queda como estaba.
func revivir() -> void:
	_cambiando_escena = true
	await _fundido(1.0)
	var pantalla := get_tree().root.get_node_or_null("PantallaDerrota")
	if pantalla:
		pantalla.queue_free()
	var mundo := get_tree().current_scene
	var jugador := mundo.get_node_or_null("Jugador")
	if jugador:
		jugador.esquirlas_alma = int(jugador.esquirlas_alma * (1.0 - PERDIDA_ESQUIRLAS))
		jugador.revivir(reaparicion_posicion)
	if mundo.has_method("mostrar_pantalla"):
		mundo.mostrar_pantalla(reaparicion_pantalla)
	await _fundido(0.0)
	_cambiando_escena = false

func volver_al_menu() -> void:
	var pantalla := get_tree().root.get_node_or_null("PantallaDerrota")
	if pantalla:
		pantalla.queue_free()
	_mundo = null
	await cambiar_escena_con_fundido(ESCENA_MENU)

# Nombre de la pantalla (hijo directo de Region) que contiene a "nodo".
func _pantalla_de(nodo: Node) -> String:
	while nodo.get_parent() != null and nodo.get_parent().name != "Region":
		nodo = nodo.get_parent()
	return nodo.name

# Deja en el piso el cuerpo que el jugador abandona (el caballero, o el último
# enemigo poseído), con su última imagen de "Muerte".
func _dejar_cuerpo_tirado(jugador: Node2D, enemigo: Node2D) -> void:
	var anim_jugador: AnimatedSprite2D = jugador.anim
	var cuerpo := AnimatedSprite2D.new()
	cuerpo.name = "CuerpoAbandonado"
	cuerpo.sprite_frames = anim_jugador.sprite_frames
	cuerpo.animation = &"Muerte"
	cuerpo.frame = anim_jugador.sprite_frames.get_frame_count("Muerte") - 1
	cuerpo.offset = anim_jugador.offset
	cuerpo.flip_h = anim_jugador.flip_h
	cuerpo.z_index = -1
	# Lo colgamos de la misma pantalla que el enemigo, así se oculta con ella.
	enemigo.get_parent().add_child(cuerpo)
	cuerpo.global_transform = anim_jugador.global_transform   # misma posición, tamaño y lado al que mira

func _fundido(alfa: float) -> void:
	var tween := create_tween()
	tween.tween_property(_rect_fundido, "color:a", alfa, DURACION_FUNDIDO)
	await tween.finished

func cambiar_escena_con_fundido(ruta: String) -> void:
	_cambiando_escena = true
	await _fundido(1.0)
	get_tree().change_scene_to_file(ruta)
	await get_tree().process_frame
	await get_tree().process_frame
	await _fundido(0.0)
	_cambiando_escena = false

# Vive en el Autoload, así que sobrevive a los cambios de escena.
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
	frames_combate_poseido = null
	poseido_a_distancia = false
	kit_poseido = "caballero"
	kit_enemigo = "duende"
	enemigos_derrotados.clear()
	id_enemigo_en_combate = ""
	frames_combate_enemigo = null
	frames_mundo_enemigo = null
	enemigo_ataca_a_distancia = false
	_mundo = null
	_combate = null
	_jugador = null
	_enemigo = null
	reaparicion_pantalla = ""
	reaparicion_posicion = Vector2.ZERO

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

func marcar_enemigo_derrotado(id_enemigo: String) -> void:
	if id_enemigo != "" and not enemigos_derrotados.has(id_enemigo):
		enemigos_derrotados.append(id_enemigo)

func enemigo_esta_derrotado(id_enemigo: String) -> bool:
	return enemigos_derrotados.has(id_enemigo)
