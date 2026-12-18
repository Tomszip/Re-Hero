extends Control

# Introducción de la historia: se ve al tocar NUEVA PARTIDA, antes del juego.
# Primero el logo del equipo (en silencio) y después las 5 escenas de la historia
# con la música y el narrador del video original (Videos/Introduccion.ogg).
# Entre imagen e imagen hay un fundido a negro. Cualquier tecla o clic la salta.
#
# Los tiempos de cada escena salen del video original (en segundos del audio):
# así cada imagen cae justo con lo que va contando el narrador.

const AUDIO := preload("res://Videos/Introduccion.ogg")
const ESTILO := preload("res://Escenas/Menus/Comun/estilo_menu.gd")

const LOGO := preload("res://Videos/Imagenes/img1.png")
const LOGO_DURACION := 4.2          # segundos en pantalla (con sus fundidos)
const PAUSA_TRAS_LOGO := 0.5        # negro entre el logo y la historia

# [imagen, desde, hasta] en segundos del audio. Las imágenes quedan quietas; en cada
# cambio la anterior se va a negro justo antes de "hasta" y la siguiente aparece desde
# negro a partir de su "desde" (el negro cae justo en el cambio).
const ESCENAS := [
	[preload("res://Videos/Imagenes/img2.jpg"), 0.0, 7.7],    # La Partida del Héroe
	[preload("res://Videos/Imagenes/img3.jpg"), 7.7, 10.9],   # La Primera Noche
	[preload("res://Videos/Imagenes/img4.jpg"), 10.9, 15.0],  # La Emboscada
	[preload("res://Videos/Imagenes/img5.png"), 15.0, 19.8],  # La Muerte del Héroe
	[preload("res://Videos/Imagenes/img6.png"), 19.8, 24.8],  # El Nacimiento de la Leyenda
]
const FUNDIDO_SALE := 0.8           # cambio de escena: la imagen se va a negro...
const FUNDIDO_ENTRA := 0.9          # ...y la siguiente aparece desde negro
const FUNDIDO_INICIO := 1.4         # aparición desde negro (logo y primera escena)
const FUNDIDO_FINAL := 2.0          # la última imagen se va a negro
# Después de la última imagen, la última frase del narrador ("El nacimiento de una
# leyenda", 25,8–29,5) se escucha a oscuras; recién después se apaga el audio.
const FIN_AUDIO := 29.7
const FUNDIDO_AUDIO := 1.2

const ESPERA_PARA_SALTAR := 0.6     # que el ENTER de NUEVA PARTIDA no la salte de una
const MOSTRAR_AVISO := 4.0          # segundos que queda visible el aviso de saltar

var _cuadros: Array[TextureRect] = []   # [0] = logo, [1..5] = escenas
var _audio: AudioStreamPlayer
var _aviso: Label
var _tiempo := 0.0                  # reloj de la introducción (0 = arranca el logo)
var _inicio_historia := 0.0         # cuándo arranca el audio, en ese reloj
var _audio_empezo := false
var _terminando := false

func _ready() -> void:
	var fondo := ColorRect.new()
	fondo.color = Color.BLACK
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)

	for textura in [LOGO] + ESCENAS.map(func(e): return e[0]):
		var cuadro := TextureRect.new()
		cuadro.texture = textura
		cuadro.set_anchors_preset(Control.PRESET_FULL_RECT)
		cuadro.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		cuadro.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		cuadro.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR   # son ilustraciones grandes: se achican suaves
		cuadro.modulate.a = 0.0
		add_child(cuadro)
		_cuadros.append(cuadro)

	_audio = AudioStreamPlayer.new()
	_audio.stream = AUDIO
	_audio.bus = &"Musica"              # música y voz: las regula el volumen de música
	add_child(_audio)
	_inicio_historia = LOGO_DURACION + PAUSA_TRAS_LOGO

	# Aviso "saltar" con fondo oscuro (el marco dorado de las escenas es muy cargado),
	# sólo los primeros segundos para no tapar la historia.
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
	_actualizar()

func _process(delta: float) -> void:
	if _terminando:
		return
	# Mientras suena, el reloj de la historia lo marca el audio (así no se desincroniza).
	if _audio_empezo and _audio.playing:
		_tiempo = _inicio_historia + _audio.get_playback_position()
	else:
		_tiempo += delta
	if not _audio_empezo and _tiempo >= _inicio_historia:
		_audio_empezo = true
		_audio.play()
	_actualizar()
	var fin: float = _inicio_historia + FIN_AUDIO + FUNDIDO_AUDIO + 0.3
	if _tiempo >= fin:
		_terminar()

# Opacidad de cada imagen según el reloj.
func _actualizar() -> void:
	# El logo termina de apagarse justo en LOGO_DURACION; después, negro hasta la historia.
	_cuadros[0].modulate.a = _opacidad(_tiempo, 0.0, LOGO_DURACION - FUNDIDO_INICIO, FUNDIDO_INICIO, FUNDIDO_INICIO)
	var t := _tiempo - _inicio_historia
	var ultima := ESCENAS.size() - 1
	for i in ESCENAS.size():
		var desde: float = ESCENAS[i][1]
		var hasta: float = ESCENAS[i][2]
		var entra := FUNDIDO_INICIO if i == 0 else FUNDIDO_ENTRA
		var sale := FUNDIDO_FINAL if i == ultima else FUNDIDO_SALE
		var fin_visible := hasta if i == ultima else hasta - FUNDIDO_SALE
		_cuadros[i + 1].modulate.a = _opacidad(t, desde, fin_visible, entra, sale)
	# El audio sigue a oscuras hasta FIN_AUDIO y ahí se apaga.
	if t > FIN_AUDIO:
		_audio.volume_db = linear_to_db(clampf(1.0 - (t - FIN_AUDIO) / FUNDIDO_AUDIO, 0.0001, 1.0))

# 0..1: aparece en [desde, desde+entra] y desaparece en [hasta, hasta+sale].
func _opacidad(t: float, desde: float, hasta: float, entra: float, sale: float) -> float:
	if t < desde or t > hasta + sale:
		return 0.0
	var a := clampf((t - desde) / entra, 0.0, 1.0)
	if t > hasta:
		a = minf(a, 1.0 - (t - hasta) / sale)
	return 0.5 - 0.5 * cos(PI * a)      # curva suave: arranca y termina despacio

func _input(event: InputEvent) -> void:
	var tecla: bool = event is InputEventKey and event.pressed and not event.echo
	var clic: bool = event is InputEventMouseButton and event.pressed
	if (tecla or clic) and _tiempo > ESPERA_PARA_SALTAR:
		get_viewport().set_input_as_handled()
		_terminar()

func _terminar() -> void:
	if _terminando:
		return
	_terminando = true
	create_tween().tween_property(_audio, "volume_db", -40.0, EstadoJuego.DURACION_FUNDIDO)
	EstadoJuego.tutorial_pendiente = true      # partida nueva: el mundo ofrece el tutorial
	EstadoJuego.cambiar_escena_con_fundido(EstadoJuego.ESCENA_JUEGO)
