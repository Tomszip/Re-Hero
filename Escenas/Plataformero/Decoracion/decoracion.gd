@tool
extends Node2D
## Decoración de las catacumbas (no choca con nada). Dónde va el origen según el tipo:
## - ANTORCHA: centro de la baldosa de pared donde se clava.
## - SARCOFAGO / SARCOFAGO_PARADO: esquina de arriba a la izquierda de la baldosa de piso donde se apoya.
## - TELARANA: esquina de abajo a la izquierda de la baldosa de techo de la que cuelga.
## Los dibujos salen de Herramientas/armar_decoracion.py.

enum Tipo { ANTORCHA, SARCOFAGO, SARCOFAGO_PARADO, TELARANA }

@export var tipo: Tipo = Tipo.ANTORCHA:
	set(v):
		tipo = v
		_armar()
@export var voltear := false:
	set(v):
		voltear = v
		_armar()

const ANTORCHA := preload("res://Sprites/Plataformero/AntorchaAzul.png")
const SARCOFAGO := preload("res://Sprites/Plataformero/Sarcofago.png")
const TELARANA := preload("res://Sprites/Plataformero/Telarana.png")

var _sprite: Sprite2D
var _halo: Sprite2D
var _t := 0.0

func _ready() -> void:
	_t = randf() * 10.0
	_armar()

func _armar() -> void:
	if not is_inside_tree():
		return
	for h in get_children():
		h.free()
	_halo = null
	_sprite = Sprite2D.new()
	_sprite.centered = false
	_sprite.flip_h = voltear
	match tipo:
		Tipo.ANTORCHA:
			_halo = Sprite2D.new()
			var g := Gradient.new()
			g.set_color(0, Color(0.05, 0.97, 0.88, 0.32))
			g.set_color(1, Color(0.05, 0.97, 0.88, 0.0))
			var tex := GradientTexture2D.new()
			tex.gradient = g
			tex.fill = GradientTexture2D.FILL_RADIAL
			tex.fill_from = Vector2(0.5, 0.5)
			tex.fill_to = Vector2(1.0, 0.5)
			tex.width = 64
			tex.height = 64
			_halo.texture = tex
			var mat := CanvasItemMaterial.new()
			mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			_halo.material = mat
			_halo.position = Vector2(0, -6)
			add_child(_halo)
			_sprite.texture = ANTORCHA
			_sprite.hframes = 4
			_sprite.position = Vector2(-8, -21)
		Tipo.SARCOFAGO:
			_sprite.texture = SARCOFAGO
			_sprite.region_enabled = true
			_sprite.region_rect = Rect2(0, 8, 32, 24)
			_sprite.position = Vector2(0, -24)
		Tipo.SARCOFAGO_PARADO:
			_sprite.texture = SARCOFAGO
			_sprite.region_enabled = true
			_sprite.region_rect = Rect2(32, 0, 16, 32)
			_sprite.position = Vector2(0, -32)
		Tipo.TELARANA:
			_sprite.texture = TELARANA
			_sprite.position = Vector2.ZERO
	add_child(_sprite)
	set_process(tipo == Tipo.ANTORCHA)

func _process(delta: float) -> void:
	_t += delta
	_sprite.frame = int(_t * 8.0) % 4
	if _halo:
		var p := 1.0 + sin(_t * 9.0) * 0.04 + sin(_t * 23.0) * 0.03
		_halo.scale = Vector2(p, p)
		_halo.modulate.a = 0.85 + sin(_t * 13.0) * 0.15
