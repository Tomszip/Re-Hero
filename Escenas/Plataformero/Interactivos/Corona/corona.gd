extends Area2D

# La corona de Malakor: queda en el piso de su sala cuando lo vencés (malakor.gd la suelta).
# Sin cartel de interacción: brilla. Con I pregunta si te la llevás al reino; si decís
# que sí, termina la aventura con el final "Falso Héroe".

const TEXTURA := preload("res://Sprites/Plataformero/CoronaMalakor.png")
const CAPA_JUGADOR := 32
const TAMANO_ZONA := Vector2(28, 24)
const BRILLO := Color(1.0, 0.82, 0.35, 0.45)
const ALTURA := 3.0
const VAIVEN := 1.0
const TITULO := "La corona del rey"
const PREGUNTA := "¿Te llevarás la corona del Rey de la Muerte, Malakor, al reino? Esto terminará tu aventura: saldrás victorioso."

var tipo_interaccion := "corona"
var icono_banner: Texture2D = null

var _sprite: Sprite2D
var _halo: Sprite2D
var _t := 0.0
var _usada := false

func _ready() -> void:
	collision_layer = 0
	collision_mask = CAPA_JUGADOR
	var forma := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = TAMANO_ZONA
	forma.shape = rect
	forma.position = Vector2(0, -TAMANO_ZONA.y / 2.0)
	add_child(forma)
	_halo = Sprite2D.new()
	var grad := Gradient.new()
	grad.set_color(0, BRILLO)
	grad.set_color(1, Color(BRILLO, 0.0))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 40
	tex.height = 40
	_halo.texture = tex
	_halo.position = Vector2(0, -8)
	add_child(_halo)
	_sprite = Sprite2D.new()
	_sprite.texture = TEXTURA
	_sprite.offset.y = -TEXTURA.get_height() / 2.0
	add_child(_sprite)
	body_entered.connect(func(b): if "interactivo_cercano" in b: b.interactivo_cercano = self)
	body_exited.connect(func(b): if "interactivo_cercano" in b and b.interactivo_cercano == self: b.interactivo_cercano = null)

func _process(delta: float) -> void:
	_t += delta
	_sprite.position.y = -ALTURA - VAIVEN * sin(_t * 2.0)
	var p := 0.5 + 0.5 * sin(_t * 3.0)
	_halo.modulate.a = lerpf(0.55, 1.0, p)
	_halo.scale = Vector2.ONE * lerpf(0.9, 1.1, p)
	_sprite.modulate = Color.WHITE.lerp(Color(1.5, 1.35, 1.0), p * 0.6)

func interactuar(_jugador) -> void:
	if _usada:
		return
	var si: bool = await EstadoJuego.preguntar_en_mapa(TITULO, PREGUNTA, "LLEVÁRMELA", "DEJARLA")
	if si and not _usada:
		_usada = true
		EstadoJuego.mostrar_final("falso_heroe")
