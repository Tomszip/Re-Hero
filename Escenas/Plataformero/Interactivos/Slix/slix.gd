extends Area2D

# Slix, el goblin estafador: vende pociones y pergaminos (tienda_slix.gd).
# Sprite del mundo: slix_frames.tres (Herramientas/armar_enemigos.py, "slix").
# Retrato de la tienda: Sprites/Slix_retrato.png (del dibujo Herramientas/fuentes/slix/slix_base.webp).

const TIENDA := preload("res://Escenas/Plataformero/Interactivos/Slix/tienda_slix.gd")

var tipo_interaccion: String = "slix"
var icono_banner: Texture2D = preload("res://Sprites/Banners/BannerSlix.png")

@export var retrato: Texture2D            # cara de Slix en la tienda
@export var mira_a_la_derecha := false

@onready var sprite: AnimatedSprite2D = $Sprite

func _ready() -> void:
	sprite.offset.y = Enemigo.offset_pies(sprite.sprite_frames)
	sprite.flip_h = mira_a_la_derecha
	sprite.play("Idle")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func interactuar(jugador) -> void:
	if get_tree().root.has_node("TiendaSlix"):
		return
	var tienda: CanvasLayer = TIENDA.new()
	tienda.name = "TiendaSlix"
	tienda.jugador = jugador
	tienda.retrato = retrato
	get_tree().root.add_child(tienda)

func _on_body_entered(body: Node2D) -> void:
	if "interactivo_cercano" in body:
		body.interactivo_cercano = self

func _on_body_exited(body: Node2D) -> void:
	if "interactivo_cercano" in body and body.interactivo_cercano == self:
		body.interactivo_cercano = null
