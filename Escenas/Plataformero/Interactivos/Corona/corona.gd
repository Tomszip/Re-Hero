extends Area2D

# Corona de Malakor: la suelta al morir (malakor.gd). Con I pregunta si te la llevás al
# reino; si decís que sí, termina la aventura con el final "Falso Héroe".

const ALTURA := 3.0
const VAIVEN := 1.0
const TITULO := "La corona del rey"
const PREGUNTA := "¿Te llevarás la corona del Rey de la Muerte, Malakor, al reino? Esto terminará tu aventura: saldrás victorioso."

var tipo_interaccion := "corona"
var icono_banner: Texture2D = null

@onready var _sprite: Sprite2D = $Sprite
@onready var _halo: Sprite2D = $Halo

var _t := 0.0
var _usada := false

func _ready() -> void:
	body_entered.connect(_al_entrar)
	body_exited.connect(_al_salir)

func _process(delta: float) -> void:
	_t += delta
	_sprite.position.y = -ALTURA - VAIVEN * sin(_t * 2.0)
	var p := 0.5 + 0.5 * sin(_t * 3.0)
	_halo.modulate.a = lerpf(0.55, 1.0, p)
	_halo.scale = Vector2.ONE * lerpf(0.9, 1.1, p)
	_sprite.modulate = Color.WHITE.lerp(Color(1.5, 1.35, 1.0), p * 0.6)

func _al_entrar(body: Node2D) -> void:
	if "interactivo_cercano" in body:
		body.interactivo_cercano = self

func _al_salir(body: Node2D) -> void:
	if "interactivo_cercano" in body and body.interactivo_cercano == self:
		body.interactivo_cercano = null

func interactuar(_jugador) -> void:
	if _usada:
		return
	var si: bool = await EstadoJuego.preguntar_en_mapa(TITULO, PREGUNTA, "LLEVÁRMELA", "DEJARLA")
	if si and not _usada:
		_usada = true
		EstadoJuego.mostrar_final("falso_heroe")
