@tool
extends Node2D

# Tendero del mapa (la Asaltatumbas, la Nodriza): parado en su sala, con el jugador
# en ZonaInteraccion sale su cartel y la I abre su tienda (una escena aparte).
#   Sprite            AnimatedSprite2D con los pies en el origen
#   ZonaInteraccion   Area2D con máscara del jugador

@export var tienda: PackedScene
@export var icono_banner: Texture2D
@export var mira_a_la_derecha := false:
	set(valor):
		mira_a_la_derecha = valor
		if is_node_ready():
			_mirar()

var tipo_interaccion := "tendero"
var _abierta: Node = null

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var zona: Area2D = $ZonaInteraccion

func _ready() -> void:
	_mirar()
	sprite.play("Idle")
	if Engine.is_editor_hint():
		return
	zona.body_entered.connect(_on_body_entered)
	zona.body_exited.connect(_on_body_exited)

func _mirar() -> void:
	sprite.flip_h = mira_a_la_derecha

func interactuar(jugador) -> void:
	if is_instance_valid(_abierta) or tienda == null:
		return
	_abierta = tienda.instantiate()
	_abierta.jugador = jugador
	get_tree().root.add_child(_abierta)

func _on_body_entered(body: Node2D) -> void:
	if "interactivo_cercano" in body:
		body.interactivo_cercano = self

func _on_body_exited(body: Node2D) -> void:
	if "interactivo_cercano" in body and body.interactivo_cercano == self:
		body.interactivo_cercano = null
