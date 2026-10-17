@tool
class_name Enemigo
extends CharacterBody2D

# Enemigo del plataformero. Cuida un territorio: la ZonaDeteccion (área
# invisible) queda FIJA alrededor de su posición inicial.
#  - Si el jugador entra al territorio, el enemigo lo persigue.
#  - Si el jugador sale, se queda quieto unos segundos y vuelve a su lugar.
#  - Si lo toca (ZonaContacto), arranca la escena de combate.
#
# Es @tool solo para la vista previa: en el editor se ve con los pies y la
# orientación del juego (así se puede apoyar a ojo sobre una tabla). La lógica
# corre únicamente al jugar.

enum Estado { QUIETO, ALERTA, PERSIGUIENDO, ESPERANDO, VOLVIENDO, EN_COMBATE, DERROTADO }

# Si se deja vacío se usa la ruta del nodo, así cada instancia se recuerda
# por separado sin tener que tocar el Inspector.
@export var id_enemigo: String = ""

@export_group("Tipo de enemigo")
@export var frames_combate: SpriteFrames          # sprites grandes que se ven en la escena de combate
@export var ataque_a_distancia: bool = false      # en combate dispara desde su lugar en vez de embestir
# Hacia dónde mira mientras espera (y al volver a su lugar). Conviene que mire
# hacia donde va a aparecer el héroe.
@export var mira_a_la_derecha: bool = false:
	set(valor):
		mira_a_la_derecha = valor
		if is_node_ready():
			_mirar_hacia(_direccion_reposo())

@export_group("Persecución")
@export var velocidad_persecucion: float = 60.0
@export var velocidad_vuelta: float = 35.0
@export var tiempo_alerta: float = 0.35          # pausa de "¡te vi!" antes de correr
@export var tiempo_espera: float = 2.0           # cuánto se queda quieto al perderte
@export var no_caerse_de_plataformas: bool = true

@export_group("Territorio")
# Tamaño del área invisible (ancho x alto) centrada en la posición inicial.
@export var tamano_zona_deteccion: Vector2 = Vector2(112, 40)

@onready var anim: AnimatedSprite2D = $Sprite2D
@onready var zona_deteccion: Area2D = $ZonaDeteccion
@onready var zona_contacto: Area2D = $ZonaContacto
@onready var detector_borde: RayCast2D = $DetectorBorde

var estado: Estado = Estado.QUIETO
var objetivo: Node2D = null
var posicion_inicial: Vector2
var _tiempo_alerta_restante := 0.0
var _tiempo_espera_restante := 0.0
var _mod_gravedad := 0.5

# Las hojas de enemigos tienen los pies en el centro-abajo de cada celda:
# este offset pone el origen del AnimatedSprite2D en los pies.
static func offset_pies(frames: SpriteFrames) -> float:
	if frames == null or not frames.has_animation("Idle"):
		return 0.0
	return -(frames.get_frame_texture("Idle", 0).get_height() / 2.0 - 1.0)

func _ready() -> void:
	anim.offset.y = offset_pies(anim.sprite_frames)
	if Engine.is_editor_hint():
		_mirar_hacia(_direccion_reposo())
		return
	if id_enemigo == "":
		id_enemigo = str(get_path())
	posicion_inicial = global_position
	# La hoja del duende está dibujada al tamaño final: escala 1 real para que
	# los píxeles se vean nítidos aunque la instancia esté escalada en la pantalla.
	anim.global_scale = Vector2.ONE

	if EstadoJuego.enemigo_esta_derrotado(id_enemigo):
		_mostrar_como_derrotado()
		return

	_fijar_territorio()
	zona_deteccion.body_entered.connect(_al_detectar)
	zona_deteccion.body_exited.connect(_al_salir)
	zona_contacto.body_entered.connect(_al_tocar)
	_mirar_hacia(_direccion_reposo())
	anim.play("Idle")

# La zona deja de seguir al enemigo y queda donde arrancó; cada instancia
# usa su propia forma para poder tener un tamaño distinto.
func _fijar_territorio() -> void:
	zona_deteccion.top_level = true
	zona_deteccion.scale = Vector2.ONE
	zona_deteccion.global_position = posicion_inicial
	var forma: CollisionShape2D = zona_deteccion.get_child(0)
	forma.shape = forma.shape.duplicate()
	forma.shape.size = tamano_zona_deteccion

func _es_jugador(body: Node2D) -> bool:
	return body.name == "Jugador" or body.is_in_group("jugador")

func _al_detectar(body: Node2D) -> void:
	if not _es_jugador(body) or estado in [Estado.EN_COMBATE, Estado.DERROTADO]:
		return
	objetivo = body
	match estado:
		Estado.QUIETO:
			estado = Estado.ALERTA
			_tiempo_alerta_restante = tiempo_alerta
		Estado.ESPERANDO, Estado.VOLVIENDO:
			estado = Estado.PERSIGUIENDO      # ya estaba alerta: sale corriendo directo

func _al_salir(body: Node2D) -> void:
	if not _es_jugador(body):
		return
	if estado in [Estado.ALERTA, Estado.PERSIGUIENDO]:
		estado = Estado.ESPERANDO
		_tiempo_espera_restante = tiempo_espera

func _al_tocar(body: Node2D) -> void:
	if not _es_jugador(body) or estado in [Estado.EN_COMBATE, Estado.DERROTADO]:
		return
	estado = Estado.EN_COMBATE
	velocity = Vector2.ZERO
	anim.play("Ataque")
	EstadoJuego.iniciar_combate(id_enemigo, _nombre_pantalla(), body, self)

# Nombre de la pantalla (hijo directo de Region) en la que vive este enemigo,
# aunque esté agrupado dentro de un nodo "Enemigos".
func _nombre_pantalla() -> String:
	var nodo: Node = self
	while nodo.get_parent() != null and nodo.get_parent().name != "Region":
		nodo = nodo.get_parent()
	return nodo.name

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if not is_on_floor():
		velocity += get_gravity() * _mod_gravedad * delta
	if estado == Estado.DERROTADO:
		# Solo cae hasta apoyarse en el piso (sin perseguir ni animarse).
		velocity.x = 0.0
		move_and_slide()
		return

	match estado:
		Estado.QUIETO, Estado.EN_COMBATE:
			velocity.x = 0.0
		Estado.ALERTA:
			velocity.x = 0.0
			_mirar_hacia(objetivo.global_position.x - global_position.x)
			_tiempo_alerta_restante -= delta
			if _tiempo_alerta_restante <= 0.0:
				estado = Estado.PERSIGUIENDO
		Estado.PERSIGUIENDO:
			_perseguir()
		Estado.ESPERANDO:
			velocity.x = 0.0
			if objetivo != null:
				_mirar_hacia(objetivo.global_position.x - global_position.x)
			_tiempo_espera_restante -= delta
			if _tiempo_espera_restante <= 0.0:
				estado = Estado.VOLVIENDO
		Estado.VOLVIENDO:
			_volver()

	move_and_slide()
	_actualizar_animacion()

func _perseguir() -> void:
	if objetivo == null:
		estado = Estado.ESPERANDO
		_tiempo_espera_restante = tiempo_espera
		return
	var dx := objetivo.global_position.x - global_position.x
	_mirar_hacia(dx)
	if absf(dx) < 2.0 or _hay_borde_adelante():
		velocity.x = 0.0
	else:
		velocity.x = signf(dx) * velocidad_persecucion

func _volver() -> void:
	var dx := posicion_inicial.x - global_position.x
	if absf(dx) < 2.0:
		velocity.x = 0.0
		global_position.x = posicion_inicial.x   # exacto, para que no se corra con cada vuelta
		estado = Estado.QUIETO
		_mirar_hacia(_direccion_reposo())
		return
	_mirar_hacia(dx)
	velocity.x = signf(dx) * velocidad_vuelta

func _direccion_reposo() -> float:
	return 1.0 if mira_a_la_derecha else -1.0

func _hay_borde_adelante() -> bool:
	return no_caerse_de_plataformas and is_on_floor() and not detector_borde.is_colliding()

# Los sprites miran a la izquierda (igual que el héroe): se espeja al ir a la derecha.
func _mirar_hacia(dx: float) -> void:
	if dx == 0.0:
		return
	anim.flip_h = dx > 0.0
	detector_borde.position.x = absf(detector_borde.position.x) * signf(dx)

func _actualizar_animacion() -> void:
	if estado == Estado.EN_COMBATE:
		return
	if absf(velocity.x) > 1.0:
		if anim.animation != "Correr": anim.play("Correr")
	elif anim.animation != "Idle":
		anim.play("Idle")

func _mostrar_como_derrotado() -> void:
	estado = Estado.DERROTADO
	collision_layer = 0
	zona_deteccion.monitoring = false
	zona_contacto.monitoring = false
	anim.play("Muerte")
	anim.frame = anim.sprite_frames.get_frame_count("Muerte") - 1
