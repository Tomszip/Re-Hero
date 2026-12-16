extends Control

# Introducción de la historia: se ve al tocar NUEVA PARTIDA, antes del juego.
# Es el video del equipo (Videos/Introduccion.ogv, convertido a Ogg Theora desde
# el trailer original) con su música y su narrador. Cualquier tecla o clic lo salta.

const VIDEO := preload("res://Videos/Introduccion.ogv")
const ESTILO := preload("res://Escenas/Menus/Comun/estilo_menu.gd")
const ESPERA_PARA_SALTAR := 0.6     # segundos: que el ENTER de NUEVA PARTIDA no lo salte de una
const MOSTRAR_AVISO := 4.0          # segundos que queda visible el aviso de saltar

var _video: VideoStreamPlayer
var _aviso: Label
var _terminando := false
var _inicio_ms := 0

func _ready() -> void:
	var fondo := ColorRect.new()
	fondo.color = Color.BLACK
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)

	# El video ocupa todo lo que puede sin deformarse (bandas negras si hace falta).
	var caja := AspectRatioContainer.new()
	caja.set_anchors_preset(Control.PRESET_FULL_RECT)
	caja.ratio = 832.0 / 464.0
	add_child(caja)
	_video = VideoStreamPlayer.new()
	_video.stream = VIDEO
	_video.expand = true
	_video.bus = &"Musica"              # música y voz: las regula el volumen de música
	caja.add_child(_video)
	_video.finished.connect(_terminar)

	# Aviso "saltar": con fondo oscuro (el marco dorado del video es muy cargado) y sólo
	# los primeros segundos, para no tapar la historia.
	_aviso = ESTILO.etiqueta("Cualquier tecla para saltar", 12, Color(1, 1, 1, 0.8))
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0, 0, 0, 0.7)
	estilo.set_content_margin_all(5)
	estilo.content_margin_left = 9
	estilo.content_margin_right = 9
	_aviso.add_theme_stylebox_override("normal", estilo)
	add_child(_aviso)
	_aviso.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 14)
	_aviso.modulate.a = 0.0
	var aparecer := create_tween()
	aparecer.tween_property(_aviso, "modulate:a", 1.0, 0.6).set_delay(1.0)
	aparecer.tween_interval(MOSTRAR_AVISO)
	aparecer.tween_property(_aviso, "modulate:a", 0.0, 0.8)

	EstadoJuego.reproductor_musica.stop()   # la música del menú vuelve sola en el juego
	_inicio_ms = Time.get_ticks_msec()
	_video.play()

func _input(event: InputEvent) -> void:
	var tecla: bool = event is InputEventKey and event.pressed and not event.echo
	var clic: bool = event is InputEventMouseButton and event.pressed
	if (tecla or clic) and Time.get_ticks_msec() - _inicio_ms > ESPERA_PARA_SALTAR * 1000:
		get_viewport().set_input_as_handled()
		_terminar()

func _terminar() -> void:
	if _terminando:
		return
	_terminando = true
	var tween := create_tween()
	tween.tween_property(_video, "volume_db", -40.0, EstadoJuego.DURACION_FUNDIDO)
	EstadoJuego.cambiar_escena_con_fundido(EstadoJuego.ESCENA_JUEGO)
