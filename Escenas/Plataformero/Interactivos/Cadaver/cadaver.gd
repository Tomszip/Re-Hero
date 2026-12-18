class_name Cadaver
extends Area2D

# Zona de interacción de un cuerpo muerto en el mapa: un enemigo vencido o el
# cuerpo que el jugador dejó tirado al poseer otro. Al acercarse aparece el
# cartel de poseer (BannerPoseer.png).
#
# Guarda lo necesario para REPOSEER el cuerpo (kit, sprites del mundo y del
# combate, si ataca a distancia): con I sale el cartel de posesión
# (EstadoJuego.poseer_cadaver). Si hay dos cuerpos juntos, se elige el más cercano.
#
# El origen va en los pies del cuerpo; la zona se arma por código.

const ICONO := preload("res://Sprites/Banners/BannerPoseer.png")
const TAMANO_ZONA := Vector2(30, 26)
const CAPA_JUGADOR := 32          # el jugador está en la capa 6 (valor 32)

var tipo_interaccion := "cadaver"
var icono_banner: Texture2D = ICONO

var kit := ""
var frames_mundo: SpriteFrames = null
var frames_combate: SpriteFrames = null
var a_distancia := false

func _ready() -> void:
	collision_layer = 0
	collision_mask = CAPA_JUGADOR
	set_deferred("monitorable", false)
	var forma := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = TAMANO_ZONA
	forma.shape = rect
	forma.position = Vector2(0, -TAMANO_ZONA.y / 2.0)
	add_child(forma)
	add_to_group("cadaveres")
	body_entered.connect(_al_entrar)
	body_exited.connect(_al_salir)

func interactuar(jugador) -> void:
	EstadoJuego.poseer_cadaver(self, jugador)

func _al_entrar(body: Node2D) -> void:
	if not "interactivo_cercano" in body:
		return
	var actual = body.interactivo_cercano
	# Con dos cuerpos pegados, queda marcado el más cercano.
	if actual is Cadaver and is_instance_valid(actual) and actual.overlaps_body(body) \
			and actual.global_position.distance_to(body.global_position) < global_position.distance_to(body.global_position):
		return
	body.interactivo_cercano = self

func _al_salir(body: Node2D) -> void:
	if not "interactivo_cercano" in body or body.interactivo_cercano != self:
		return
	# Si sigue al lado de otro cuerpo, pasa a ese.
	var otro: Cadaver = null
	for c in get_tree().get_nodes_in_group("cadaveres"):
		if c != self and c.is_inside_tree() and c.overlaps_body(body):
			if otro == null or c.global_position.distance_to(body.global_position) < otro.global_position.distance_to(body.global_position):
				otro = c
	body.interactivo_cercano = otro
