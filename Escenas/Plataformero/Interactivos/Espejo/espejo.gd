extends Area2D

# Espejo del fondo del abismo (sala 13). Con I se rompe, sale el Señor de las Tinieblas y
# empieza el combate. Está en el grupo "luz_propia": la oscuridad de la sala no lo apaga.

const FRAMES_COMBATE := "res://Escenas/Combate/Tinieblas/caballero_corrupto_frames.tres"
const ID_JEFE := "senor_de_las_tinieblas"
const ALTURA := 2.0
const VAIVEN := 1.0
const VELOCIDAD_VAIVEN := 1.6
const PASO_ATRAS := 34.0
const COLOR_PARPADEO := Color(1.9, 1.8, 2.5)
const VELOCIDAD_PARPADEO := 5.0

var tipo_interaccion := "espejo"
var icono_banner: Texture2D = null

@onready var _sprite: AnimatedSprite2D = $Sprite

var _cerca := false
var _liberando := false
var _t := 0.0

func _ready() -> void:
	body_entered.connect(_al_entrar)
	body_exited.connect(_al_salir)

func _process(delta: float) -> void:
	if _liberando:
		return
	_t += delta
	_sprite.position.y = -ALTURA - VAIVEN * sin(_t * VELOCIDAD_VAIVEN)
	var p := pow(maxf(sin(_t * VELOCIDAD_PARPADEO), 0.0), 3.0) if _cerca else 0.0
	_sprite.modulate = Color.WHITE.lerp(COLOR_PARPADEO, p)

func _al_entrar(body: Node2D) -> void:
	if "interactivo_cercano" in body:
		body.interactivo_cercano = self
		_cerca = true

func _al_salir(body: Node2D) -> void:
	if "interactivo_cercano" in body:
		_cerca = false
		if body.interactivo_cercano == self:
			body.interactivo_cercano = null

func interactuar(jugador) -> void:
	if _liberando or not EstadoJuego.puede_iniciar_combate():
		return
	_liberando = true
	_sprite.modulate = Color.WHITE
	jugador.set_physics_process(false)
	jugador.velocity = Vector2.ZERO
	jugador.interactivo_cercano = null
	if jugador.banner:
		jugador.banner.visible = false
	# Un paso atrás, para que la sombra salga a la izquierda del espejo.
	create_tween().tween_property(jugador, "global_position:x", global_position.x - PASO_ATRAS, 0.25)
	var t := create_tween()
	for i in 3:
		t.tween_property(_sprite, "modulate", Color(2.2, 2.0, 2.6), 0.06)
		t.parallel().tween_property(_sprite, "position:x", 1.5 if i % 2 == 0 else -1.5, 0.06)
		t.tween_property(_sprite, "modulate", Color.WHITE, 0.12)
		t.parallel().tween_property(_sprite, "position:x", 0.0, 0.12)
	await t.finished
	_sprite.play("Liberar")
	await _sprite.animation_finished
	await get_tree().create_timer(0.5).timeout
	EstadoJuego.kit_enemigo = "tinieblas"
	EstadoJuego.frames_combate_enemigo = load(FRAMES_COMBATE)
	EstadoJuego.frames_mundo_enemigo = null
	EstadoJuego.enemigo_ataca_a_distancia = false
	await EstadoJuego.iniciar_combate(ID_JEFE, jugador, null)
	if EstadoJuego.get("_combate") == null and is_instance_valid(jugador):
		jugador.set_physics_process(true)
	# Si no lo vencés, la próxima vez el espejo está entero y la pelea empieza de cero.
	_sprite.play("Entero")
	_sprite.position = Vector2(0, -ALTURA)
	_liberando = false
