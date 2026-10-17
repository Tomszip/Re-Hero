extends Node2D

@export_group("Configuración de Combate")
@export var jugador_hp_max: int = 100
@export var enemigo_hp_max: int = 100

@export_group("Audio")
@export var sfx_ataque: AudioStream
@export var sfx_danio: AudioStream

@onready var fondo: Sprite2D = $Fondo
@onready var anim_jugador: AnimatedSprite2D = $Escenario/Jugador
@onready var anim_enemigo: AnimatedSprite2D = $Escenario/Enemigo
@onready var barra_vida_jugador: ProgressBar = %BarraVidaJugador
@onready var label_hp_jugador: Label = %LabelHPJugador
@onready var barra_vida_enemigo: ProgressBar = %BarraVidaEnemigo
@onready var label_hp_enemigo: Label = %LabelHPEnemigo
@onready var label_mensaje: Label = %LabelMensaje
@onready var label_banner: Label = %LabelBanner
@onready var botones_habilidad: Array[TextureButton] = [%BotonHabilidad1, %BotonHabilidad2, %BotonHabilidad3]
@onready var labels_cooldown: Array[Label] = [%LabelCooldown1, %LabelCooldown2, %LabelCooldown3]
@onready var panel_posesion: PanelContainer = %PanelPosesion
@onready var boton_poseer_si: Button = %BotonPoseerSi
@onready var boton_poseer_no: Button = %BotonPoseerNo

const ACCIONES_HABILIDAD := ["habilidad_1", "habilidad_2", "habilidad_3"]
const DURACION_DESCANSO := 2.0

const DURACION_BANNER := 1.8
const DURACION_COMBO_JUGADOR := 4.0
const DURACION_VENTANA_ENEMIGO := 2.0
const DANIO_BASICO_ENEMIGO := 10

const DURACION_EMBESTIDA := 0.15

# --- Ataque a distancia (arquero) ---
const FRAME_SUELTA_FLECHA := 4                    # frame del disparo en que suelta la cuerda
const ORIGEN_FLECHA := Vector2(-21, -45)         # centro de la flecha respecto de los pies del arquero
const VELOCIDAD_FLECHA := 520.0
const FRAMES_FLECHA := preload("res://Escenas/Combate/flecha_combate_frames.tres")

const DESPLAZAMIENTO_JUGADOR_X := -156.0
const DESPLAZAMIENTO_ENEMIGO_X := 153.0

var posicion_inicial_jugador: Vector2
var posicion_inicial_enemigo: Vector2
var jugador_hp: int
var enemigo_hp: int
var combate_terminado := false
var ocupado := false
var puede_actuar := false
var _animando_golpe_basico := false

# Stats del jugador traídas desde EstadoJuego (persisten aunque Main.tscn
# se haya destruido al entrar a combate). Si todavía no existen esos campos
# en EstadoJuego, usamos un valor por defecto razonable para no romper nada.
var bonus_arma: int = 10
var fuerza_jugador: int = 1
var bonus_armadura: int = 0
var resistencia_jugador: int = 1

# Cada habilidad de ataque ya NO tiene un daño fijo: "multiplicador_danio"
# se multiplica por el daño real del arma (bonus_arma * bono de fuerza).
# Golpe Rápido = 1x ese daño, Golpe Fuerte = 2x (el doble, como pediste).
var habilidades: Array[Dictionary] = [
	{"nombre": "[1] Golpe Rápido", "multiplicador_danio": 1.0, "curacion": 0, "cooldown_max": 1.0, "cooldown_actual": 0.0, "embestida": 45.0},
	{"nombre": "[2] Golpe Fuerte", "multiplicador_danio": 2.0, "curacion": 0, "cooldown_max": 6.0, "cooldown_actual": 0.0, "embestida": 90.0},
	{"nombre": "[3] Curación", "multiplicador_danio": 0.0, "curacion": 15, "cooldown_max": 10.0, "cooldown_actual": 0.0, "embestida": 0.0},
]

func _ready() -> void:
	jugador_hp = jugador_hp_max
	enemigo_hp = enemigo_hp_max

	bonus_arma = EstadoJuego.bonus_arma_guardado if "bonus_arma_guardado" in EstadoJuego else 10
	fuerza_jugador = EstadoJuego.fuerza_guardada if "fuerza_guardada" in EstadoJuego else 1
	bonus_armadura = EstadoJuego.bonus_armadura_guardado if "bonus_armadura_guardado" in EstadoJuego else 0
	resistencia_jugador = EstadoJuego.resistencia_guardada if "resistencia_guardada" in EstadoJuego else 1

	# Sprites del enemigo que nos tocó (duende, arquero...), con el origen en los pies.
	if EstadoJuego.frames_combate_enemigo:
		anim_enemigo.sprite_frames = EstadoJuego.frames_combate_enemigo
	anim_enemigo.offset.y = Enemigo.offset_pies(anim_enemigo.sprite_frames)

	_centrar_segun_pantalla_real()

	for i in botones_habilidad.size():
		botones_habilidad[i].pressed.connect(_usar_habilidad.bind(i))

	anim_jugador.play("Idle")
	anim_enemigo.play("Idle")
	anim_jugador.frame_changed.connect(_al_cambiar_frame_jugador)
	anim_enemigo.frame_changed.connect(_al_cambiar_frame_enemigo)
	anim_enemigo.animation_finished.connect(_al_terminar_animacion_enemigo)
	label_banner.hide()
	panel_posesion.hide()
	boton_poseer_si.pressed.connect(_on_poseer_si)
	boton_poseer_no.pressed.connect(_on_poseer_no)
	posicion_inicial_jugador = anim_jugador.position
	posicion_inicial_enemigo = anim_enemigo.position
	_actualizar_hud()
	_iniciar_combate()

func _centrar_segun_pantalla_real() -> void:
	var centro_real_x = get_viewport_rect().size.x / 2.0
	fondo.position.x = centro_real_x
	anim_jugador.position.x = centro_real_x + DESPLAZAMIENTO_JUGADOR_X
	anim_enemigo.position.x = centro_real_x + DESPLAZAMIENTO_ENEMIGO_X

func reproducir_sfx(pista: AudioStream) -> void:
	if pista == null:
		return
	var sfx_player = AudioStreamPlayer.new()
	sfx_player.stream = pista
	add_child(sfx_player)
	sfx_player.play()
	sfx_player.finished.connect(sfx_player.queue_free)

func _al_cambiar_frame_jugador() -> void:
	if anim_jugador.animation == "Ataque" and anim_jugador.frame == 4:
		if _animando_golpe_basico:
			reproducir_sfx(sfx_ataque)
		# El golpe conecta: el enemigo reacciona (el guerrero bloquea con el
		# escudo, el arquero acusa el golpe). Si lo matamos, pasa a "Muerte".
		if enemigo_hp > 0 and anim_enemigo.sprite_frames.has_animation("Bloqueo"):
			anim_enemigo.play("Bloqueo")

func _al_terminar_animacion_enemigo() -> void:
	if anim_enemigo.animation == "Bloqueo":
		anim_enemigo.play("Idle")

func _al_cambiar_frame_enemigo() -> void:
	if anim_enemigo.animation == "Ataque" and anim_enemigo.frame == 4:
		reproducir_sfx(sfx_danio)

func _process(delta: float) -> void:
	for habilidad in habilidades:
		if habilidad["cooldown_actual"] > 0.0:
			habilidad["cooldown_actual"] = max(habilidad["cooldown_actual"] - delta, 0.0)
	_actualizar_hud()

	for i in ACCIONES_HABILIDAD.size():
		if Input.is_action_just_pressed(ACCIONES_HABILIDAD[i]):
			_usar_habilidad(i)

func _calcular_danio_ataque(multiplicador_habilidad: float) -> int:
	var bono_fuerza = 1.0 + (fuerza_jugador * 0.10)
	return int(bonus_arma * bono_fuerza * multiplicador_habilidad)

func _jugador_recibe_danio(danio_base: int) -> void:
	var reduccion = (bonus_armadura * (1.0 + resistencia_jugador * 0.10)) / 100.0
	var danio_final = max(0, int(danio_base * (1.0 - reduccion)))
	jugador_hp = max(jugador_hp - danio_final, 0)
	label_mensaje.text = "El enemigo golpeó: %d de daño" % danio_final
	_actualizar_hud()

func _iniciar_combate() -> void:
	label_banner.text = "¡Inicia la pelea!"
	label_banner.show()
	await get_tree().create_timer(DURACION_BANNER).timeout
	label_banner.hide()

	while not combate_terminado:
		await _turno_jugador()
		if combate_terminado:
			break
		await _turno_enemigo()

func _turno_jugador() -> void:
	puede_actuar = false
	label_mensaje.text = "¡Tu turno!"
	_actualizar_hud()

	await _ejecutar_habilidad(0)
	if combate_terminado:
		return

	puede_actuar = true
	_actualizar_hud()
	await get_tree().create_timer(DURACION_COMBO_JUGADOR).timeout
	puede_actuar = false
	_actualizar_hud()

func _turno_enemigo() -> void:
	label_mensaje.text = "Turno del enemigo..."
	_actualizar_hud()

	anim_enemigo.play("Ataque")
	if EstadoJuego.enemigo_ataca_a_distancia:
		# Dispara desde su lugar: al soltar la cuerda sale la flecha y el daño
		# llega cuando la flecha alcanza al héroe.
		while anim_enemigo.frame < FRAME_SUELTA_FLECHA and anim_enemigo.is_playing():
			await anim_enemigo.frame_changed
		await _disparar_flecha()
		if anim_enemigo.is_playing():
			await anim_enemigo.animation_finished
	else:
		var tween_ida = create_tween()
		tween_ida.tween_property(anim_enemigo, "position:x", posicion_inicial_enemigo.x - habilidades[0]["embestida"], DURACION_EMBESTIDA)
		await anim_enemigo.animation_finished
		var tween_vuelta = create_tween()
		tween_vuelta.tween_property(anim_enemigo, "position:x", posicion_inicial_enemigo.x, DURACION_EMBESTIDA)
		await tween_vuelta.finished
	anim_enemigo.play("Idle")

	_jugador_recibe_danio(DANIO_BASICO_ENEMIGO)

	await get_tree().create_timer(DURACION_VENTANA_ENEMIGO).timeout

func _disparar_flecha() -> void:
	var flecha := AnimatedSprite2D.new()
	flecha.sprite_frames = FRAMES_FLECHA
	flecha.play("Volar")
	anim_enemigo.get_parent().add_child(flecha)
	flecha.position = anim_enemigo.position + ORIGEN_FLECHA * anim_enemigo.scale
	var destino_x := anim_jugador.position.x + 10.0
	var duracion := absf(flecha.position.x - destino_x) / VELOCIDAD_FLECHA
	var tween := create_tween()
	tween.tween_property(flecha, "position:x", destino_x, duracion)
	await tween.finished
	flecha.queue_free()

func _usar_habilidad(indice: int) -> void:
	if not puede_actuar or combate_terminado or ocupado:
		return
	await _ejecutar_habilidad(indice)

func _ejecutar_habilidad(indice: int) -> void:
	var habilidad = habilidades[indice]
	if habilidad["cooldown_actual"] > 0.0:
		return

	var es_curacion = habilidad["curacion"] > 0

	if habilidad["multiplicador_danio"] > 0.0:
		var danio = _calcular_danio_ataque(habilidad["multiplicador_danio"])
		enemigo_hp = max(enemigo_hp - danio, 0)
		label_mensaje.text = "Usaste %s: %d de daño" % [habilidad["nombre"], danio]
	elif es_curacion:
		jugador_hp = min(jugador_hp + habilidad["curacion"], jugador_hp_max)
		label_mensaje.text = "Usaste %s: +%d HP" % [habilidad["nombre"], habilidad["curacion"]]

	habilidad["cooldown_actual"] = habilidad["cooldown_max"]
	_actualizar_hud()

	ocupado = true
	if es_curacion:
		anim_jugador.play("Descanso")
		await get_tree().create_timer(DURACION_DESCANSO).timeout
	else:
		_animando_golpe_basico = indice == 0
		anim_jugador.play("Ataque")
		var tween_ida = create_tween()
		tween_ida.tween_property(anim_jugador, "position:x", posicion_inicial_jugador.x + habilidad["embestida"], DURACION_EMBESTIDA)
		await anim_jugador.animation_finished
		var tween_vuelta = create_tween()
		tween_vuelta.tween_property(anim_jugador, "position:x", posicion_inicial_jugador.x, DURACION_EMBESTIDA)
		await tween_vuelta.finished
		_animando_golpe_basico = false
	anim_jugador.play("Idle")
	ocupado = false

	_revisar_fin_combate()

func _actualizar_hud() -> void:
	barra_vida_jugador.max_value = jugador_hp_max
	barra_vida_jugador.value = jugador_hp
	label_hp_jugador.text = "%d / %d" % [jugador_hp, jugador_hp_max]

	barra_vida_enemigo.max_value = enemigo_hp_max
	barra_vida_enemigo.value = enemigo_hp
	label_hp_enemigo.text = "%d / %d" % [enemigo_hp, enemigo_hp_max]

	for i in botones_habilidad.size():
		var habilidad = habilidades[i]
		var boton = botones_habilidad[i]
		var en_cooldown = habilidad["cooldown_actual"] > 0.0

		labels_cooldown[i].text = str(ceili(habilidad["cooldown_actual"])) if en_cooldown else ""
		boton.disabled = en_cooldown or ocupado or combate_terminado or not puede_actuar
		boton.modulate = Color(0.45, 0.45, 0.45, 1) if boton.disabled else Color(1, 1, 1, 1)

func _revisar_fin_combate() -> void:
	if enemigo_hp <= 0 and not combate_terminado:
		combate_terminado = true
		EstadoJuego.marcar_enemigo_derrotado(EstadoJuego.id_enemigo_en_combate)
		anim_enemigo.play("Muerte")
		label_mensaje.text = "¡Victoria!"
		await get_tree().create_timer(1.5).timeout
		panel_posesion.show()

func _on_poseer_si() -> void:
	panel_posesion.hide()
	EstadoJuego.poseido = true
	EstadoJuego.frames_poseido = EstadoJuego.frames_mundo_enemigo
	anim_jugador.play("Muerte")
	await anim_jugador.animation_finished
	EstadoJuego.cambiar_escena_con_fundido("res://Escenas/Main.tscn")

func _on_poseer_no() -> void:
	panel_posesion.hide()
	EstadoJuego.cambiar_escena_con_fundido("res://Escenas/Main.tscn")
