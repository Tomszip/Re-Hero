extends CanvasLayer

# Final del juego: las diapositivas del final, los créditos y después su cartel.
# Una tecla saltea las diapositivas; otra, los créditos. Los textos del cartel son provisorios.

const APARECER := 1.0
const QUEDARSE := 3.0
const DESVANECER := 1.0

const FINALES := {
	"bueno": {
		"titulo": "HÉROE",
		"subtitulo": "Final bueno",
		"color": Color("2f5e8a"),
		"texto": "No tomaste un solo cuerpo. Te impusiste al Señor de las Tinieblas con tu propia alma, " +
			"y el caballero vuelve al reino tal como partió: puro e infalible.",
	},
	"malo": {
		"titulo": "EL NUEVO SEÑOR",
		"subtitulo": "Final malo",
		"color": Color("6a1f5e"),
		"texto": "Devoraste la oscuridad y la oscuridad te devoró a vos. El caballero ya no existe: " +
			"el abismo tiene un nuevo Señor de las Tinieblas.",
	},
	"falso_heroe": {
		"titulo": "FALSO HÉROE",
		"subtitulo": "Final neutral",
		"color": Color("8a6620"),
		"texto": "Tomaste la corona de Malakor y volviste al reino como su salvador. " +
			"Nadie sabe que el Señor de las Tinieblas sigue esperando en el abismo.",
	},
}

@export var diapositivas_bueno: Array[Texture2D] = []
@export var diapositivas_malo: Array[Texture2D] = []
@export var diapositivas_falso_heroe: Array[Texture2D] = []
@export var creditos: Array[Texture2D] = []          # salen después de cualquier final

@onready var _diapositiva: TextureRect = %Diapositiva
@onready var _tapa: PanelContainer = %Tapa
@onready var _volver: Button = %Volver

var _final := "falso_heroe"
var _tween: Tween
var _saltar := false

func _ready() -> void:
	if FINALES.has(EstadoJuego.final_actual):
		_final = EstadoJuego.final_actual
	var datos: Dictionary = FINALES[_final]
	%Subtitulo.text = datos["subtitulo"].to_upper()
	%Titulo.text = datos["titulo"]
	%Titulo.add_theme_color_override("font_color", datos["color"])
	%Texto.text = datos["texto"]
	_volver.pressed.connect(_al_volver)
	_mostrar_diapositivas()

func _diapositivas() -> Array[Texture2D]:
	match _final:
		"bueno": return diapositivas_bueno
		"malo": return diapositivas_malo
	return diapositivas_falso_heroe

func _mostrar_diapositivas() -> void:
	await _pasar(_diapositivas())
	_saltar = false
	await _pasar(creditos)
	_saltar = true
	_diapositiva.hide()
	_tapa.modulate.a = 0.0
	_tapa.show()
	create_tween().tween_property(_tapa, "modulate:a", 1.0, 1.0)
	_volver.grab_focus()

func _pasar(texturas: Array[Texture2D]) -> void:
	for textura in texturas:
		if _saltar:
			break
		_diapositiva.texture = textura
		_tween = create_tween()
		_tween.tween_property(_diapositiva, "modulate:a", 1.0, APARECER)
		_tween.tween_interval(QUEDARSE)
		_tween.tween_property(_diapositiva, "modulate:a", 0.0, DESVANECER)
		await _tween.finished

# Cualquier tecla o clic salta las diapositivas (o los créditos).
func _input(event: InputEvent) -> void:
	if _tapa.visible or _saltar or event.is_echo() or not event.is_pressed():
		return
	if event is InputEventKey or event is InputEventMouseButton:
		_saltar = true
		if _tween and _tween.is_running():
			_tween.custom_step(APARECER + QUEDARSE + DESVANECER)
		get_viewport().set_input_as_handled()

func _al_volver() -> void:
	_volver.disabled = true
	EstadoJuego.final_actual = ""
	EstadoJuego.cambiar_escena_con_fundido(EstadoJuego.ESCENA_MENU)
