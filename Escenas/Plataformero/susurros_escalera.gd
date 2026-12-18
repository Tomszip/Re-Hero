extends Node2D

# Escalera infinita (salas 11 y 12): mientras el jugador baja, aparecen y se desvanecen
# textos que le piden que se dé la vuelta. Cuantas más vueltas da, más seguido aparecen.
# Después de las vueltas de la escalera (main.gd, vueltas_escalera) se callan y llega a la sala 13.
# Lo crea main.gd.

const MENSAJES := [
	"Date la vuelta.",
	"No vale la pena.",
	"Ya ganaste.",
	"Tu reino te espera.",
	"Volvé a casa, héroe.",
	"Malakor cayó. ¿Qué más buscás?",
	"Abajo no hay nada para vos.",
	"La corona es suficiente.",
	"Subí. Todavía estás a tiempo.",
	"Cada escalón te aleja de la luz.",
	"¿Cuántas veces vas a bajar?",
	"El abismo no devuelve a nadie.",
	"Allá arriba celebran tu nombre.",
	"Ya hiciste bastante.",
	"Esto no termina.",
	"No sigas bajando.",
	"Te estás perdiendo.",
	"Volvé.",
	"Es la misma escalera.",
	"¿No escuchás? Tu reino te llama.",
	"El que baja no vuelve a subir.",
	"Descansá. Ya terminó.",
	"Nadie te pidió esto.",
	"Tu gente te necesita arriba.",
]
const COLOR := Color(0.82, 0.76, 0.98)
const INTERVALO := Vector2(2.4, 0.6)        # segundos entre mensajes: en la primera vuelta y en la última
const APARECER := 0.7
const QUEDARSE := Vector2(1.4, 2.4)
const DESVANECER := 1.0
const MARGEN := 0.75                        # qué parte de la pantalla usan (alrededor de la cámara)

var _espera := 1.0
var _ultimos: Array = []
var _fuente: Font

func _ready() -> void:
	_fuente = load("res://Tipografias/PixelifySans_SemiBold.tres")
	z_index = 50

func _process(delta: float) -> void:
	var m := get_parent()
	if m == null or m.get("_pantalla_actual_nodo") == null:
		return
	var sala := String(m._pantalla_actual_nodo.name)
	var vueltas := int(EstadoJuego.flags.get(m.FLAG_ESCALERA, 0))
	var total: int = m.vueltas_escalera
	if total <= 0 or vueltas >= total or not (sala == m.sala_bucle_a or sala == m.sala_bucle_b):
		return
	_espera -= delta
	if _espera > 0.0:
		return
	var avance := clampf(float(vueltas) / float(maxi(total - 1, 1)), 0.0, 1.0)
	_espera = lerpf(INTERVALO.x, INTERVALO.y, avance) * randf_range(0.8, 1.2)
	_mostrar(m)

func _mostrar(m: Node) -> void:
	var camara := m.get_node_or_null("Camera2D") as Camera2D
	if camara == null:
		return
	var texto: String = MENSAJES.pick_random()
	while _ultimos.has(texto):
		texto = MENSAJES.pick_random()
	_ultimos.append(texto)
	if _ultimos.size() > 6:
		_ultimos.pop_front()
	var l := Label.new()
	l.text = texto
	l.add_theme_font_override("font", _fuente)
	l.add_theme_font_size_override("font_size", 8)
	l.add_theme_color_override("font_color", COLOR)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.08))
	l.add_theme_constant_override("outline_size", 3)
	l.modulate.a = 0.0
	add_child(l)
	var medio: Vector2 = get_viewport_rect().size / camara.zoom / 2.0 * MARGEN
	var centro := camara.get_screen_center_position()
	l.position = centro + Vector2(randf_range(-medio.x, medio.x * 0.4), randf_range(-medio.y, medio.y * 0.6))
	var t := create_tween()
	t.tween_property(l, "modulate:a", 1.0, APARECER)
	t.parallel().tween_property(l, "position:y", l.position.y - 4.0, APARECER + QUEDARSE.y)
	t.tween_interval(randf_range(QUEDARSE.x, QUEDARSE.y) - APARECER)
	t.tween_property(l, "modulate:a", 0.0, DESVANECER)
	t.tween_callback(l.queue_free)
