extends CanvasLayer

# Cartel de sí o no con el estilo del libro. Lo abre EstadoJuego.preguntar_en_mapa().

signal respondida(si: bool)

@onready var _si: Button = %Si
@onready var _no: Button = %No

func _ready() -> void:
	_si.pressed.connect(respondida.emit.bind(true))
	_no.pressed.connect(respondida.emit.bind(false))
	_si.mouse_entered.connect(_si.grab_focus)
	_no.mouse_entered.connect(_no.grab_focus)

func preguntar(titulo: String, texto: String, si_texto: String, no_texto: String) -> bool:
	%Titulo.text = titulo
	%Texto.text = texto
	_si.text = si_texto
	_no.text = no_texto
	_no.grab_focus()
	return await respondida
