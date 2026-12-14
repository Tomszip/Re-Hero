extends Node

# Imita lo que estados_combate.gd usa de combate.gd, para probar los efectos sin
# abrir la escena de combate.

var jugador_hp := 100
var jugador_hp_max := 100
var enemigo_hp := 100
var enemigo_hp_max := 100
var combate_terminado := false
var kit_enemigo := {"nombre": "Rival"}
var hud = self
var ultimo_mensaje := ""
var _sprites := {true: Node2D.new(), false: Node2D.new()}

func mensaje(texto: String) -> void:
	ultimo_mensaje = texto

func _sprite(es_jugador: bool) -> Node2D:
	return _sprites[es_jugador]

func _numero_flotante(_sobre, _texto, _color := Color.WHITE) -> void:
	pass

func _destello(_nodo, _color, _duracion) -> void:
	pass

func _actualizar_hud() -> void:
	pass

func _revisar_fin_combate() -> void:
	if jugador_hp <= 0 or enemigo_hp <= 0:
		combate_terminado = true

func _curar(es_jugador: bool, cantidad: int) -> void:
	if es_jugador:
		jugador_hp = mini(jugador_hp + cantidad, jugador_hp_max)
	else:
		enemigo_hp = mini(enemigo_hp + cantidad, enemigo_hp_max)
