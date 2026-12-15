extends Node2D

@export_group("Audio")
@export var musica_fondo: AudioStream # Arrastra tu música aquí

@export_group("Configuración de Inicio")
@export var pantalla_inicial: String = "Pantalla1"

@onready var region: Node2D = $Region
@onready var camara: Camera2D = $Camera2D
@onready var jugador: CharacterBody2D = $Jugador
@onready var hud: CanvasLayer = $Hud 

var _pantalla_actual_nodo: Node2D = null

func _ready() -> void:
	# --- REPRODUCTOR BGM GLOBAL (vive en el Autoload, no se corta al cambiar de escena) ---
	EstadoJuego.reproducir_musica(musica_fondo)


	# 1. CONEXIÓN DE LA HUD Y EL JUGADOR
	jugador.vida_cambiada.connect(hud.actualizar_vida)
	jugador.escudo_cambiado.connect(hud.actualizar_escudos)
	jugador.inventario_cambiado.connect(hud.actualizar_inventario)
	
	# =========================================================
	# 2. OPTIMIZACIÓN Y CONFIGURACIÓN DEL MUNDO
	# =========================================================
	for pantalla in region.get_children():
		if pantalla is Node2D:
			pantalla.visible = false
			pantalla.process_mode = Node.PROCESS_MODE_DISABLED

	# El combate ya no recarga esta escena (EstadoJuego la pausa y la vuelve a
	# mostrar), así que siempre arrancamos desde la pantalla inicial.
	if region.has_node(pantalla_inicial):
		_pantalla_actual_nodo = region.get_node(pantalla_inicial)
		_pantalla_actual_nodo.visible = true
		_pantalla_actual_nodo.process_mode = Node.PROCESS_MODE_INHERIT

		var centro = _pantalla_actual_nodo.find_child("Camara", true, false)
		if centro:
			camara.global_position = centro.global_position
		EstadoJuego.registrar_inicio(pantalla_inicial, jugador.global_position)
	else:
		print("[MAIN] Error: La pantalla '", pantalla_inicial, "' no está dentro del nodo Region.")

	# Si se está cargando una partida guardada, acá se acomodan el jugador y el mundo.
	EstadoJuego.mundo_listo(self)

# Nombre de la pantalla en la que está el jugador (para guardar la partida).
func pantalla_actual() -> String:
	return String(_pantalla_actual_nodo.name) if _pantalla_actual_nodo else pantalla_inicial

# Cambia de pantalla al instante (sin el viaje de cámara). La usa EstadoJuego
# al revivir en la última lámpara.
func mostrar_pantalla(nombre: String) -> void:
	if not region.has_node(nombre):
		return
	for pantalla in region.get_children():
		if pantalla is Node2D:
			var activa: bool = pantalla.name == nombre
			pantalla.visible = activa
			pantalla.process_mode = Node.PROCESS_MODE_INHERIT if activa else Node.PROCESS_MODE_DISABLED
	_pantalla_actual_nodo = region.get_node(nombre)
	var centro = _pantalla_actual_nodo.find_child("Camara", true, false)
	if centro:
		camara.global_position = centro.global_position
	jugador.estado_transicionando = false

# Función llamada por las Salidas (Area2D)
func cambiar_camara_a_pantalla(nombre_destino: String) -> void:
	if not region.has_node(nombre_destino):
		print("[MAIN] Error: No se encontró la pantalla destino en Region: ", nombre_destino)
		return
		
	var nivel_nuevo = region.get_node(nombre_destino)
	
	if nivel_nuevo == _pantalla_actual_nodo:
		return
		
	var centro = nivel_nuevo.find_child("Camara", true, false)
	
	if centro:
		_transicion_suave_camara(_pantalla_actual_nodo, nivel_nuevo, centro)
	else:
		print("[MAIN] Error: La pantalla ", nombre_destino, " no tiene un Marker2D llamado 'Camara'.")

func _transicion_suave_camara(nivel_viejo: Node2D, nivel_nuevo: Node2D, centro: Marker2D) -> void:
	jugador.estado_transicionando = true
	
	# VITAL: Hacemos visible Y activamos las físicas del nuevo nivel ANTES de que la cámara viaje
	nivel_nuevo.visible = true
	nivel_nuevo.process_mode = Node.PROCESS_MODE_INHERIT
	
	var tween = create_tween()
	tween.tween_property(camara, "global_position", centro.global_position, 0.6).set_trans(Tween.TRANS_SINE)
	
	tween.finished.connect(func():
		# VITAL: Ocultamos Y apagamos las físicas del nivel viejo DESPUÉS de que la cámara llega
		if nivel_viejo and nivel_viejo != nivel_nuevo:
			nivel_viejo.visible = false
			nivel_viejo.process_mode = Node.PROCESS_MODE_DISABLED
			
		_pantalla_actual_nodo = nivel_nuevo
		jugador.estado_transicionando = false
	)

# Atajo de prueba (sólo desde el editor): F3 arranca el combate contra Malakor
# sin tener su sala. Cuando la sala exista, se pone malakor.tscn en el mapa.
func _unhandled_input(event: InputEvent) -> void:
	if not OS.is_debug_build() or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if event.keycode == KEY_F3 and EstadoJuego.puede_iniciar_combate():
		var malakor: Enemigo = load("res://Escenas/Plataformero/Enemigos/malakor.tscn").instantiate()
		malakor.id_enemigo = "malakor_prueba_%d" % Time.get_ticks_msec()
		malakor.visible = false
		malakor.process_mode = Node.PROCESS_MODE_DISABLED
		add_child(malakor)
		malakor.global_position = jugador.global_position
		EstadoJuego.iniciar_combate(malakor.id_enemigo, jugador, malakor)
