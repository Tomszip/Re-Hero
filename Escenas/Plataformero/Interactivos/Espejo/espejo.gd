extends Area2D

# El espejo del fondo de la sala 13 (el abismo). Al avanzar, la sala se oscurece hasta
# desaparecer (main.gd, sala_abismo) y el espejo queda suspendido en el vacío. Con I se
# rompe y suelta al Señor de las Tinieblas (sale la sombra y toma la forma del caballero
# corrupto), y empieza el combate.
#
# El espejo se cuelga de la escena principal y no de la sala, así no se oscurece con ella;
# se ve sólo cuando su sala está visible. Si volvés (final neutral) o caés, el espejo está
# entero de nuevo y la pelea empieza de cero.

const FRAMES := preload("res://Escenas/Plataformero/Interactivos/Espejo/espejo_frames.tres")
const FRAMES_COMBATE := "res://Escenas/Combate/Tinieblas/caballero_corrupto_frames.tres"
const ID_JEFE := "senor_de_las_tinieblas"
const CAPA_JUGADOR := 32
const TAMANO_ZONA := Vector2(40, 30)
const ALTURA := 2.0          # px sobre el piso (flota)
const VAIVEN := 1.0          # px que sube y baja
const VELOCIDAD_VAIVEN := 1.6
const DISTANCIA_JUGADOR := 34.0   # al romperlo, el jugador da un paso atrás: la sombra sale a la izquierda del espejo
const BRILLO := Color(0.55, 0.35, 0.85, 0.35)   # halo morado detrás del espejo, en el vacío

# Sin cartel de interacción: cuando el jugador está cerca, el espejo parpadea.
var tipo_interaccion := "espejo"
var icono_banner: Texture2D = null
const COLOR_PARPADEO := Color(1.9, 1.8, 2.5)
const VELOCIDAD_PARPADEO := 5.0
var _cerca := false

var _sala: Node2D
var _sprite: AnimatedSprite2D
var _liberando := false
var _t := 0.0

func _ready() -> void:
	collision_layer = 0
	collision_mask = CAPA_JUGADOR
	var forma := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = TAMANO_ZONA
	forma.shape = rect
	forma.position = Vector2(0, -TAMANO_ZONA.y / 2.0)
	add_child(forma)
	var halo := Sprite2D.new()
	var grad := Gradient.new()
	grad.set_color(0, BRILLO)
	grad.set_color(1, Color(BRILLO, 0.0))
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 64
	tex.height = 64
	halo.texture = tex
	halo.position = Vector2(0, -24)
	add_child(halo)
	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = FRAMES
	var alto := FRAMES.get_frame_texture("Entero", 0).get_height()
	_sprite.offset.y = -(alto / 2.0 - 1.0)            # el origen en la base
	add_child(_sprite)
	_sprite.play("Entero")
	body_entered.connect(_al_entrar)
	body_exited.connect(_al_salir)
	_sala = get_parent() as Node2D
	while _sala and _sala.get_parent() and _sala.get_parent().name != "Region":
		_sala = _sala.get_parent() as Node2D
	_colgar_de_la_escena.call_deferred()

# Fuera de la sala: así el oscurecimiento del abismo no lo apaga.
func _colgar_de_la_escena() -> void:
	var escena := get_tree().current_scene
	if escena and get_parent() != escena and escena.is_ancestor_of(self):
		reparent(escena, true)
		process_mode = Node.PROCESS_MODE_INHERIT

func _process(delta: float) -> void:
	var en_su_sala := _sala == null or (is_instance_valid(_sala) and _sala.visible)
	visible = en_su_sala
	monitoring = en_su_sala
	if not _liberando:
		_t += delta
		_sprite.position.y = -ALTURA - VAIVEN * sin(_t * VELOCIDAD_VAIVEN)
		# Cerca: destellos como los de cuando se raja.
		var p := pow(maxf(sin(_t * VELOCIDAD_PARPADEO), 0.0), 3.0) if _cerca else 0.0
		_sprite.modulate = Color.WHITE.lerp(COLOR_PARPADEO, p)

func _al_entrar(body: Node2D) -> void:
	if "interactivo_cercano" in body:
		body.interactivo_cercano = self
		_cerca = true

func _al_salir(body: Node2D) -> void:
	if "interactivo_cercano" in body:
		_cerca = false
		if body.interactivo_cercano == self:
			body.interactivo_cercano = null

func interactuar(jugador) -> void:
	if _liberando or not EstadoJuego.puede_iniciar_combate():
		return
	_liberando = true
	_sprite.modulate = Color.WHITE
	jugador.set_physics_process(false)
	jugador.velocity = Vector2.ZERO
	if "interactivo_cercano" in jugador:
		jugador.interactivo_cercano = null
	if "banner" in jugador and jugador.banner:
		jugador.banner.visible = false
	# Un paso atrás: la sombra sale a la izquierda del espejo.
	var paso := create_tween()
	paso.tween_property(jugador, "global_position:x", global_position.x - DISTANCIA_JUGADOR, 0.25)
	# Se raja: destello y temblor.
	var t := create_tween()
	for i in 3:
		t.tween_property(_sprite, "modulate", Color(2.2, 2.0, 2.6), 0.06)
		t.parallel().tween_property(_sprite, "position:x", 1.5 if i % 2 == 0 else -1.5, 0.06)
		t.tween_property(_sprite, "modulate", Color.WHITE, 0.12)
		t.parallel().tween_property(_sprite, "position:x", 0.0, 0.12)
	await t.finished
	# Sale la sombra y toma forma.
	_sprite.play("Liberar")
	await _sprite.animation_finished
	await get_tree().create_timer(0.5).timeout
	EstadoJuego.kit_enemigo = "tinieblas"
	EstadoJuego.frames_combate_enemigo = load(FRAMES_COMBATE)
	EstadoJuego.frames_mundo_enemigo = null
	EstadoJuego.enemigo_ataca_a_distancia = false
	await EstadoJuego.iniciar_combate(ID_JEFE, jugador, null)
	if EstadoJuego.get("_combate") == null and is_instance_valid(jugador):
		jugador.set_physics_process(true)           # no pudo arrancar (otro combate, un fundido)
	# El mundo quedó oculto detrás del combate: el espejo vuelve a estar entero
	# (si no lo vencés, la próxima vez la pelea empieza de cero).
	_sprite.play("Entero")
	_sprite.position = Vector2(0, -ALTURA)
	_liberando = false
