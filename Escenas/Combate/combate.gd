extends Node2D

# Combate por turnos con "ventanas" de tiempo:
#  - Cada turno abre con el ataque BÁSICO automático (habilidad 0).
#  - Después hay una ventana de tiempo para usar habilidades con enfriamiento.
#  - Turno del jugador: elige él (teclas 1-2-3 o botones).
#  - Turno del enemigo: un bot elige entre básico, ataque fuerte y defensa.
# Cada cuerpo (caballero, zombi, esqueleto...) tiene su kit de habilidades
# (kits_combate.gd). Si el jugador posee un cuerpo, pelea con el kit de ese cuerpo.

@export_group("Configuración de Combate")
@export var jugador_hp_max: int = 100

@export_group("Audio")
@export var sfx_ataque: AudioStream
@export var sfx_danio: AudioStream

@onready var fondo: Sprite2D = $Fondo
@onready var anim_jugador: AnimatedSprite2D = $Escenario/Jugador
@onready var anim_enemigo: AnimatedSprite2D = $Escenario/Enemigo
var hud: HudCombate                          # interfaz (hud_combate.gd)
# Efectos de estado (veneno, quemadura, sangrado, aturdido, protegido): estados_combate.gd
var estados = preload("res://Escenas/Combate/estados_combate.gd").new()

const ACCIONES_HABILIDAD := ["habilidad_1", "habilidad_2", "habilidad_3"]

const DURACION_BANNER := 1.8
const DURACION_VENTANA := 4.0                    # ventana del jugador, después del básico
const DURACION_VENTANA_ENEMIGO := 3.0            # ventana del enemigo, después del básico
const PAUSA_BOT := Vector2(0.9, 1.6)             # el bot "piensa" entre acciones (mín, máx)
const DURACION_CURACION := 1.2
const DURACION_EMBESTIDA := 0.15
const DURACION_CARGA := 0.45                     # aviso antes de un ataque fuerte
const FRAME_IMPACTO := 4                         # frame del ataque en que pega el golpe / sale la flecha (si el kit no dice "impacto")
const REDUCCION_GUARDIA := 0.4                   # con guardia, el golpe hace 40% del daño

# Las hojas de enemigos ya vienen al tamaño de combate (63 px de alto, ver
# armar_enemigos.py ALTO_COMBATE): escala 1, más definidas que el caballero.
const ESCALA_SPRITES := 1.0

# --- Proyectiles (flecha, telaraña) ---
const ORIGEN_FLECHA := Vector2(-21, -45)         # centro del proyectil respecto de los pies del tirador (px de la hoja)
const ORIGEN_BAJO := Vector2(-33, -18)           # para tiradores bajos (la araña escupe a ras del piso)
const VELOCIDAD_FLECHA := 520.0

const DESPLAZAMIENTO_JUGADOR_X := -156.0
const DESPLAZAMIENTO_ENEMIGO_X := 153.0

var kit_jugador: Dictionary
var kit_enemigo: Dictionary
var enfriamiento := {true: [0.0, 0.0, 0.0], false: [0.0, 0.0, 0.0]}   # clave: es_jugador
var defensa := {true: "", false: ""}            # "guardia" / "evasion" activa en cada lado

var icono_defensa := {true: null, false: null}   # ícono de la habilidad que puso la defensa
var _vida_mostrada := {true: -1, false: -1}

var posicion_inicial := {}
var jugador_hp: int
var enemigo_hp: int
var enemigo_hp_max: int
var combate_terminado := false
var ocupado := false
var puede_actuar := false

# Stats del jugador (las mejoras del herrero todavía no llegan al combate: ver STATUS.md).
var bonus_arma: int = 10
var fuerza_jugador: int = 1
var bonus_armadura: int = 0
var resistencia_jugador: int = 1

func _ready() -> void:
	kit_enemigo = KitsCombate.kit(EstadoJuego.kit_enemigo)
	kit_jugador = KitsCombate.kit(EstadoJuego.kit_poseido if EstadoJuego.poseido else "caballero")
	jugador_hp = jugador_hp_max
	enemigo_hp_max = kit_enemigo["vida"]
	enemigo_hp = enemigo_hp_max

	# Sprites del enemigo que nos tocó, con el origen en los pies.
	if EstadoJuego.frames_combate_enemigo:
		anim_enemigo.sprite_frames = EstadoJuego.frames_combate_enemigo
	anim_enemigo.scale = Vector2(ESCALA_SPRITES, ESCALA_SPRITES)
	anim_enemigo.offset.y = Enemigo.offset_pies(anim_enemigo.sprite_frames)
	# Si el jugador posee un cuerpo, pelea con ese cuerpo.
	if EstadoJuego.poseido and EstadoJuego.frames_combate_poseido:
		anim_jugador.sprite_frames = EstadoJuego.frames_combate_poseido
		anim_jugador.scale = Vector2(-ESCALA_SPRITES, ESCALA_SPRITES)   # las hojas miran a la izquierda: lo damos vuelta
		anim_jugador.offset.y = Enemigo.offset_pies(anim_jugador.sprite_frames)
		anim_jugador.position.y = anim_enemigo.position.y

	_centrar_segun_pantalla_real()
	posicion_inicial = {true: anim_jugador.position, false: anim_enemigo.position}

	hud = HudCombate.new()
	$HUD.add_child(hud)
	var nombre_jugador: String = "Caballero" if not EstadoJuego.poseido else kit_jugador["nombre"]
	hud.configurar(kit_jugador, kit_enemigo, _retrato(anim_jugador.sprite_frames), _retrato(anim_enemigo.sprite_frames), nombre_jugador)
	for i in 3:
		hud.boton(i).pressed.connect(_usar_habilidad.bind(i))

	anim_jugador.play("Idle")
	anim_enemigo.play("Idle")
	anim_jugador.frame_changed.connect(_al_cambiar_frame.bind(true))
	anim_enemigo.frame_changed.connect(_al_cambiar_frame.bind(false))
	anim_enemigo.animation_finished.connect(_al_terminar_animacion.bind(anim_enemigo))
	anim_jugador.set_meta("kit", kit_jugador)
	anim_enemigo.set_meta("kit", kit_enemigo)
	anim_jugador.animation_finished.connect(_al_terminar_animacion.bind(anim_jugador))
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

func _al_cambiar_frame(es_jugador: bool) -> void:
	var anim := _sprite(es_jugador)
	if anim.animation.begins_with("Ataque") and anim.frame == _frame_impacto(es_jugador):
		reproducir_sfx(sfx_ataque if es_jugador else sfx_danio)

func _frame_impacto(es_jugador: bool) -> int:
	return (kit_jugador if es_jugador else kit_enemigo).get("impacto", FRAME_IMPACTO)

func _al_terminar_animacion(anim: AnimatedSprite2D) -> void:
	if anim.animation in ["Bloqueo", "Herido"] and not combate_terminado:
		anim.play("Idle")

func _process(delta: float) -> void:
	for lado in enfriamiento:
		for i in 3:
			enfriamiento[lado][i] = maxf(enfriamiento[lado][i] - delta, 0.0)
	_actualizar_hud()
	for i in ACCIONES_HABILIDAD.size():
		if Input.is_action_just_pressed(ACCIONES_HABILIDAD[i]):
			_usar_habilidad(i)

# ------------------------------------------------------------------ turnos
func _iniciar_combate() -> void:
	hud.cartel("¡Inicia la pelea!")
	await get_tree().create_timer(DURACION_BANNER).timeout
	hud.ocultar_cartel()

	while not combate_terminado:
		await _turno_jugador()
		defensa[false] = ""        # la defensa del enemigo duraba hasta el fin de este turno
		if combate_terminado:
			break
		await _turno_enemigo()
		defensa[true] = ""         # y la del jugador, hasta el fin del turno enemigo

func _turno_jugador() -> void:
	puede_actuar = false
	hud.turno(true)
	var aturdido: bool = await estados.empezar_turno(self, true)
	if combate_terminado:
		return
	await _ejecutar(true, 0)                       # el turno abre con el básico
	if combate_terminado or aturdido:              # aturdido: sin ventana de habilidades
		return
	puede_actuar = true
	hud.ventana(DURACION_VENTANA)
	await get_tree().create_timer(DURACION_VENTANA).timeout
	puede_actuar = false
	while ocupado:                                 # que termine la acción en curso
		await get_tree().process_frame

func _turno_enemigo() -> void:
	hud.turno(false)
	var aturdido: bool = await estados.empezar_turno(self, false)
	if combate_terminado:
		return
	await _ejecutar(false, 0)                      # también abre con el básico
	if aturdido:
		return
	hud.ventana(DURACION_VENTANA_ENEMIGO)
	var fin := Time.get_ticks_msec() + int(DURACION_VENTANA_ENEMIGO * 1000.0 / Engine.time_scale)
	while not combate_terminado:
		await get_tree().create_timer(randf_range(PAUSA_BOT.x, PAUSA_BOT.y)).timeout
		if combate_terminado or Time.get_ticks_msec() >= fin:
			break
		var i := _elegir_accion_bot()
		if i >= 0:
			await _ejecutar(false, i)

# El bot elige al azar, pero con pesos según la situación:
#  - el ataque fuerte apenas está disponible es lo más probable;
#  - se cubre (guardia/evasión) más seguido cuando tiene poca vida;
#  - nunca repite una defensa que ya tiene activa.
func _elegir_accion_bot() -> int:
	var opciones: Array = []
	var total := 0.0
	for i in 3:
		if enfriamiento[false][i] > 0.0:
			continue
		var h: Dictionary = kit_enemigo["habilidades"][i]
		var peso := 0.0
		match h["tipo"]:
			"ataque":
				peso = 3.0 if h["mult"] >= 1.5 else 2.0
				if h.has("robo_vida") and enemigo_hp < enemigo_hp_max * 0.6:
					peso = 3.5                 # herido, prefiere morder para curarse
			"guardia", "evasion":
				if defensa[false] == "":
					peso = 3.5 if enemigo_hp < enemigo_hp_max * 0.45 else 1.2
			"curacion":
				if enemigo_hp < enemigo_hp_max * 0.6:
					peso = 2.5
		if peso > 0.0:
			opciones.append([i, peso])
			total += peso
	if opciones.is_empty():
		return -1
	var tirada := randf() * total
	for o in opciones:
		tirada -= o[1]
		if tirada <= 0.0:
			return o[0]
	return opciones[-1][0]

# ------------------------------------------------------------------ habilidades
func _usar_habilidad(indice: int) -> void:
	if not puede_actuar or combate_terminado or ocupado:
		return
	await _ejecutar(true, indice)

func _ejecutar(es_jugador: bool, indice: int) -> void:
	if combate_terminado or enfriamiento[es_jugador][indice] > 0.0:
		return
	var kit := kit_jugador if es_jugador else kit_enemigo
	var h: Dictionary = kit["habilidades"][indice]
	enfriamiento[es_jugador][indice] = h["cooldown"]
	ocupado = true
	var actor := _sprite(es_jugador)
	match h["tipo"]:
		"ataque":
			await _atacar(es_jugador, h, kit["a_distancia"])
		"curacion":
			_curar(es_jugador, h["curacion"])
			actor.play("Descanso")
			await get_tree().create_timer(DURACION_CURACION).timeout
		"guardia":
			defensa[es_jugador] = "guardia"
			icono_defensa[es_jugador] = KitsCombate.icono(h)
			hud.mensaje(("%s: te cubrís con el escudo." if es_jugador else "%s: " + kit_enemigo["nombre"] + " se cubre con el escudo.") % h["nombre"])
			actor.play("Bloqueo")
			await actor.animation_finished
		"evasion":
			defensa[es_jugador] = "evasion"
			icono_defensa[es_jugador] = KitsCombate.icono(h)
			hud.mensaje(("%s: vas a esquivar el próximo golpe." if es_jugador else "%s: " + kit_enemigo["nombre"] + " esquivará el próximo golpe.") % h["nombre"])
			await get_tree().create_timer(0.4).timeout
	if not combate_terminado:
		actor.play("Idle")
	ocupado = false
	_actualizar_hud()
	_revisar_fin_combate()

func _atacar(es_jugador: bool, h: Dictionary, a_distancia: bool) -> void:
	var actor := _sprite(es_jugador)
	var rival := _sprite(not es_jugador)
	var hacia := 1.0 if es_jugador else -1.0
	var fuerte: bool = h["mult"] >= 1.5
	if fuerte:
		hud.mensaje(("Cargás %s..." % h["nombre"]) if es_jugador else ("%s carga %s..." % [kit_enemigo["nombre"], h["nombre"]]))
		await _destello(actor, Color(1.8, 0.7, 0.5), DURACION_CARGA)
	var animacion: String = h.get("anim", "Ataque")
	actor.play(animacion if actor.sprite_frames.has_animation(animacion) else "Ataque")
	if a_distancia:
		await _esperar_frame(actor, _frame_impacto(es_jugador))
		await _disparar_flecha(actor, rival.position.x - 10.0 * hacia, fuerte)
		_impacto(es_jugador, h)
		if actor.is_playing():
			await actor.animation_finished
	else:
		var ida := create_tween()
		ida.tween_property(actor, "position:x", posicion_inicial[es_jugador].x + h.get("embestida", 45.0) * hacia, DURACION_EMBESTIDA)
		await _esperar_frame(actor, _frame_impacto(es_jugador))
		_impacto(es_jugador, h)
		if actor.is_playing():
			await actor.animation_finished
		var vuelta := create_tween()
		vuelta.tween_property(actor, "position:x", posicion_inicial[es_jugador].x, DURACION_EMBESTIDA)
		await vuelta.finished

# El golpe llega: se aplica la defensa del que lo recibe.
func _impacto(atacante_es_jugador: bool, h: Dictionary) -> void:
	var recibe := not atacante_es_jugador
	var sprite_recibe := _sprite(recibe)
	var danio: int = estados.modificar_danio(recibe, _calcular_danio(atacante_es_jugador, h["mult"]))
	var texto := ""
	var esquivo := false
	match defensa[recibe]:
		"evasion":
			danio = 0
			esquivo = true
			defensa[recibe] = ""                    # la evasión sirve para un solo golpe
			texto = "¡Esquivaste el golpe!" if recibe else "¡%s esquivó el golpe!" % kit_enemigo["nombre"]
			_paso_atras(recibe)
		"guardia":
			danio = int(danio * REDUCCION_GUARDIA)
			texto = ("Bloqueaste: %d de daño" % danio) if recibe else ("%s bloqueó: %d de daño" % [kit_enemigo["nombre"], danio])
			if sprite_recibe.sprite_frames.has_animation("Bloqueo"):
				sprite_recibe.play("Bloqueo")
		_:
			texto = ("Usaste %s: %d de daño" % [h["nombre"], danio]) if atacante_es_jugador else ("%s usó %s: %d de daño" % [kit_enemigo["nombre"], h["nombre"], danio])
			_destello(sprite_recibe, Color(2.0, 0.45, 0.45), 0.22)
			if danio > 0 and sprite_recibe.sprite_frames.has_animation("Herido") and not sprite_recibe.animation.begins_with("Ataque"):
				sprite_recibe.play("Herido")
	if recibe:
		jugador_hp = maxi(jugador_hp - danio, 0)
	else:
		enemigo_hp = maxi(enemigo_hp - danio, 0)
	hud.mensaje(texto)
	_numero_flotante(sprite_recibe, "ESQUIVA" if esquivo else str(danio))
	estados.al_golpear(self, recibe, h, danio)
	# Robo de vida (Mordisco): el atacante se cura con parte del daño que hizo.
	if h.has("robo_vida") and danio > 0:
		var cura := maxi(1, int(danio * h["robo_vida"]))
		if atacante_es_jugador:
			jugador_hp = mini(jugador_hp + cura, jugador_hp_max)
		else:
			enemigo_hp = mini(enemigo_hp + cura, enemigo_hp_max)
		_numero_flotante(_sprite(atacante_es_jugador), "+%d" % cura, Color(0.5, 1.0, 0.5))
	_actualizar_hud()

func _calcular_danio(atacante_es_jugador: bool, mult: float) -> int:
	if atacante_es_jugador:
		var bono_fuerza := 1.0 + fuerza_jugador * 0.10
		return int(bonus_arma * bono_fuerza * mult)
	var base := int(kit_enemigo["danio_base"] * mult)
	var reduccion := (bonus_armadura * (1.0 + resistencia_jugador * 0.10)) / 100.0
	return maxi(0, int(base * (1.0 - reduccion)))

func _curar(es_jugador: bool, cantidad: int) -> void:
	if es_jugador:
		jugador_hp = mini(jugador_hp + cantidad, jugador_hp_max)
	else:
		enemigo_hp = mini(enemigo_hp + cantidad, enemigo_hp_max)
	hud.mensaje(("Te curás: +%d de vida" % cantidad) if es_jugador else ("%s se cura: +%d de vida" % [kit_enemigo["nombre"], cantidad]))
	_numero_flotante(_sprite(es_jugador), "+%d" % cantidad, Color(0.5, 1.0, 0.5))

# ------------------------------------------------------------------ efectos
func _sprite(es_jugador: bool) -> AnimatedSprite2D:
	return anim_jugador if es_jugador else anim_enemigo

func _esperar_frame(anim: AnimatedSprite2D, frame: int) -> void:
	while anim.animation.begins_with("Ataque") and anim.frame < frame and anim.is_playing():
		await anim.frame_changed

func _destello(nodo: CanvasItem, color: Color, duracion: float) -> void:
	var t := create_tween()
	t.tween_property(nodo, "modulate", color, duracion * 0.4)
	t.tween_property(nodo, "modulate", Color.WHITE, duracion * 0.6)
	await t.finished

func _paso_atras(es_jugador: bool) -> void:
	var sprite := _sprite(es_jugador)
	var atras := -1.0 if es_jugador else 1.0
	var t := create_tween()
	t.tween_property(sprite, "position:x", posicion_inicial[es_jugador].x + 26.0 * atras, 0.1)
	t.tween_interval(0.25)
	t.tween_property(sprite, "position:x", posicion_inicial[es_jugador].x, 0.18)

func _numero_flotante(sobre: Node2D, texto: String, color := Color(1.0, 0.85, 0.4)) -> void:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", 14)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 5)
	sobre.get_parent().add_child(l)
	l.position = sobre.position + Vector2(-14, -90)
	var t := create_tween().set_parallel()
	t.tween_property(l, "position:y", l.position.y - 28.0, 0.8)
	t.tween_property(l, "modulate:a", 0.0, 0.8).set_delay(0.3)
	t.chain().tween_callback(l.queue_free)

# Proyectil (flecha o telaraña, según el kit del tirador) que sale de "tirador"
# y vuela en línea recta hasta destino_x.
func _disparar_flecha(tirador: AnimatedSprite2D, destino_x: float, cargada := false) -> void:
	var kit: Dictionary = tirador.get_meta("kit", kit_enemigo)
	var flecha := AnimatedSprite2D.new()
	flecha.sprite_frames = KitsCombate.proyectil(kit)[1]
	flecha.play("Volar")
	tirador.get_parent().add_child(flecha)
	var origen := ORIGEN_BAJO if kit.get("proyectil") == "telarana" else ORIGEN_FLECHA
	flecha.position = tirador.position + origen * tirador.scale
	flecha.flip_h = destino_x > flecha.position.x     # el sprite apunta a la izquierda
	flecha.scale = Vector2(ESCALA_SPRITES, ESCALA_SPRITES)
	if cargada:
		flecha.modulate = Color(1.8, 1.3, 0.6)          # brilla: es la flecha cargada
		flecha.scale *= 1.3
	var duracion := absf(flecha.position.x - destino_x) / (VELOCIDAD_FLECHA * (1.4 if cargada else 1.0))
	var tween := create_tween()
	tween.tween_property(flecha, "position:x", destino_x, duracion)
	await tween.finished
	flecha.queue_free()

# ------------------------------------------------------------------ HUD y final
func _actualizar_hud() -> void:
	for lado in [true, false]:
		var hp: int = jugador_hp if lado else enemigo_hp
		if hp != _vida_mostrada[lado]:
			_vida_mostrada[lado] = hp
			hud.vida(lado, hp, jugador_hp_max if lado else enemigo_hp_max)
		hud.defensa(lado, icono_defensa[lado] if defensa[lado] != "" else null)
		hud.estados(lado, estados.lista(lado))
	var maximos: Array = kit_jugador["habilidades"].map(func(h): return h["cooldown"])
	hud.habilidades(enfriamiento[true], maximos, puede_actuar and not ocupado and not combate_terminado)

# Retrato para la placa: la cabeza del primer frame de "Idle".
func _retrato(frames: SpriteFrames) -> Texture2D:
	var img: Image = frames.get_frame_texture("Idle", 0).get_image()
	var usado := img.get_used_rect()
	var lado := int(usado.size.y * 0.42)
	var arriba := img.get_region(Rect2i(usado.position.x, usado.position.y, usado.size.x, maxi(lado / 3, 1))).get_used_rect()
	var cx := usado.position.x + arriba.position.x + arriba.size.x / 2
	var caja := Rect2i(cx - lado / 2, usado.position.y - 2, lado, lado).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	return ImageTexture.create_from_image(img.get_region(caja))

func _revisar_fin_combate() -> void:
	if jugador_hp <= 0 and not combate_terminado:
		combate_terminado = true
		puede_actuar = false
		anim_jugador.modulate = Color.WHITE
		anim_jugador.play("Muerte")
		hud.mensaje("Has caído...")
		hud.resultado("Derrota", false)
		hud.cartel("Has caído")
		await get_tree().create_timer(2.0).timeout
		EstadoJuego.terminar_combate("derrota")
		return
	if enemigo_hp <= 0 and not combate_terminado:
		combate_terminado = true
		EstadoJuego.marcar_enemigo_derrotado(EstadoJuego.id_enemigo_en_combate)
		anim_enemigo.modulate = Color.WHITE
		anim_enemigo.play("Muerte")
		hud.mensaje("¡Victoria!")
		hud.resultado("Victoria", true)
		hud.cartel("¡Victoria!")
		await get_tree().create_timer(1.5).timeout
		hud.ocultar_cartel()
		# Las habilidades se muestran en la misma pregunta, antes de decidir.
		if await hud.preguntar_posesion(kit_enemigo["nombre"], kit_enemigo):
			await poseer()
		else:
			EstadoJuego.terminar_combate("vencer")

# El cuerpo actual "muere" y el jugador pasa al del enemigo. EstadoJuego deja
# el cuerpo abandonado tirado en el plataformero.
func poseer() -> void:
	anim_jugador.play("Muerte")
	await anim_jugador.animation_finished
	EstadoJuego.terminar_combate("poseer")
