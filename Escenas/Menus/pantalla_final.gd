extends CanvasLayer

# Pantalla de final (la abre EstadoJuego.mostrar_final después del Señor de las Tinieblas).
# Mismo estilo que "HAS CAÍDO". Los textos son provisorios: cambialos en FINALES.

const TINTA := Color("3b2a1c")
const CUERO := Color("5e3020")
const CUERO_OSCURO := Color("1b0e08")
const PERGAMINO := Color("ebd9b0")
const SELLO := Color("8a6620")
const MARCO := Color("2a1d0c")
const CREMA := Color("f7ecd2")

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

var _boton: Button

func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	var datos: Dictionary = FINALES.get(EstadoJuego.final_actual, FINALES["falso_heroe"])
	var f_titulo: Font = load("res://Tipografias/Jacquard24-Regular.ttf")
	var f_negrita: Font = load("res://Tipografias/PixelifySans_Bold.tres")
	var f_semi: Font = load("res://Tipografias/PixelifySans_SemiBold.tres")

	var raiz := Control.new()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(raiz)
	var velo := ColorRect.new()
	velo.color = Color(0.03, 0.02, 0.05)
	velo.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.add_child(velo)

	var tapa := PanelContainer.new()
	tapa.add_theme_stylebox_override("panel", _caja(CUERO, CUERO_OSCURO, 3, 10, 10, 4))
	tapa.set_anchors_preset(Control.PRESET_CENTER)
	tapa.grow_horizontal = Control.GROW_DIRECTION_BOTH
	tapa.grow_vertical = Control.GROW_DIRECTION_BOTH
	tapa.custom_minimum_size = Vector2(280, 0)
	raiz.add_child(tapa)
	var hoja := PanelContainer.new()
	hoja.add_theme_stylebox_override("panel", _caja(PERGAMINO, Color("b79a6a"), 2, 14, 12))
	tapa.add_child(hoja)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	hoja.add_child(v)

	v.add_child(_label(datos["subtitulo"].to_upper(), f_negrita, 9, SELLO))
	var titulo := _label(datos["titulo"], f_titulo, 40, datos["color"])
	titulo.add_theme_color_override("font_shadow_color", Color("c9a969"))
	titulo.add_theme_constant_override("shadow_offset_x", 2)
	titulo.add_theme_constant_override("shadow_offset_y", 2)
	v.add_child(titulo)
	var texto := _label(datos["texto"], f_semi, 10, TINTA)
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto.custom_minimum_size = Vector2(250, 0)
	v.add_child(texto)

	_boton = Button.new()
	_boton.text = "VOLVER AL MENÚ"
	_boton.custom_minimum_size = Vector2(0, 22)
	_boton.add_theme_font_override("font", f_negrita)
	_boton.add_theme_font_size_override("font_size", 10)
	_boton.add_theme_stylebox_override("normal", _caja(Color("ecdfc0"), MARCO, 2, 10, 3, 2))
	var sel := _caja(SELLO, MARCO, 2, 10, 3, 2)
	for e in ["hover", "pressed", "focus"]:
		_boton.add_theme_stylebox_override(e, sel)
	_boton.add_theme_color_override("font_color", TINTA)
	for c in ["font_hover_color", "font_pressed_color", "font_focus_color"]:
		_boton.add_theme_color_override(c, CREMA)
	_boton.pressed.connect(_volver)
	v.add_child(_boton)

	tapa.modulate.a = 0.0
	create_tween().tween_property(tapa, "modulate:a", 1.0, 1.0)
	_boton.grab_focus()

func _volver() -> void:
	_boton.disabled = true
	EstadoJuego.final_actual = ""
	EstadoJuego.cambiar_escena_con_fundido(EstadoJuego.ESCENA_MENU)

func _label(texto: String, fuente: Font, tam: int, color: Color) -> Label:
	var l := Label.new()
	l.text = texto
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", fuente)
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	return l

func _caja(fondo: Color, borde: Color, ancho: int, mh := 0, mv := 0, abajo_extra := 0) -> StyleBoxFlat:
	var c := StyleBoxFlat.new()
	c.bg_color = fondo
	c.border_color = borde
	c.set_border_width_all(ancho)
	c.border_width_bottom = ancho + abajo_extra
	c.content_margin_left = mh
	c.content_margin_right = mh
	c.content_margin_top = mv
	c.content_margin_bottom = mv
	return c
