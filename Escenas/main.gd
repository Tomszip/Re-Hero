extends Node2D

@export_group("Audio")
@export var musica_fondo: AudioStream # Arrastra tu música aquí

@export_group("Configuración de Inicio")
@export var pantalla_inicial: String = "Pantalla1"

@export_group("Escalera y abismo (Pantallas 11, 12 y 13)")
# En estas salas la cámara sigue al jugador en vez de quedar fija en el Marker "Camara".
@export var salas_camara_sigue: PackedStringArray = ["Pantalla11", "Pantalla12", "Pantalla13"]
# En estas salas la gravedad del jugador se multiplica (se pega a los escalones).
@export var salas_gravedad_doble: PackedStringArray = ["Pantalla11", "Pantalla12"]
@export var mult_gravedad := 5.0
# Con tanta gravedad se cae muy rápido: este tope evita que atraviese los escalones.
@export var caida_maxima := 260.0
# Escalera infinita: al pasar el Marker "Mitad" de la segunda sala, jugador y cámara
# vuelven al mismo punto de la primera (las dos salas tienen la misma escalera).
@export var sala_bucle_a := "Pantalla11"
@export var sala_bucle_b := "Pantalla12"
@export var vueltas_escalera := 10         # vueltas antes de dejarlo seguir; 0 = sin bucle
# Abismo: la sala se va oscureciendo a medida que el jugador avanza a la derecha.
@export var sala_abismo := "Pantalla13"
@export_range(0.0, 1.0) var oscuridad_min_jugador := 0.3   # el jugador no desaparece del todo
@export var margen_abismo := Vector2(24, 64)              # px desde el borde izq. donde empieza / antes del der. donde es negro total
@export var rapidez_abismo := 2.5                        # 1 = se oscurece a lo largo de toda la sala; 2,5 = ya es negro a 2/5 del pasillo

const TAM_TILE := 16.0
const FLAG_ESCALERA := "escalera_infinita_vueltas"

@onready var region: Node2D = $Region
@onready var camara: Camera2D = $Camera2D
@onready var jugador: CharacterBody2D = $Jugador
@onready var hud: CanvasLayer = $Hud 

var _pantalla_actual_nodo: Node2D = null
var _gravedad_base := 0.5
var _tween_camara: Tween = null
# Cambio de sala por "paso completo": la sala cambia recién cuando el jugador termina
# de atravesar una Salida de la sala actual (sale de ella del lado contrario al que
# entró). Mientras está adentro de la Salida, la sala de destino ya tiene física
# (invisible) para que no se caiga. No hay gracia, ni paredes, ni vuelta atrás: si
# sale por el mismo lado que entró, no pasa nada.
# Se calcula a mano con las formas (no con body_entered), así no depende de qué sala
# está prendida ni de que dos Salidas pegadas se pisen.
var _salida_pisada: Area2D = null       # Salida de la sala actual que el jugador está atravesando
var _lado_entrada := 0.0                # de qué lado de esa Salida entró (-1 / 1 sobre su eje)
var _sala_precargada: Node2D = null     # destino de esa Salida, con física pero oculto

func _ready() -> void:
	_gravedad_base = jugador.mod_gravedad
	# --- REPRODUCTOR BGM GLOBAL (vive en el Autoload, no se corta al cambiar de escena) ---
	EstadoJuego.musica_del_mapa(musica_fondo)     # vacía por ahora: falta la música ambiental
	# Textos de la escalera infinita que le piden al jugador que se dé la vuelta.
	var susurros := Node2D.new()
	susurros.name = "SusurrosEscalera"
	susurros.set_script(load("res://Escenas/Plataformero/susurros_escalera.gd"))
	add_child(susurros)


	# 1. CONEXIÓN DE LA HUD Y EL JUGADOR
	jugador.vida_cambiada.connect(hud.actualizar_vida)
	jugador.escudo_cambiado.connect(hud.actualizar_escudos)
	jugador.inventario_cambiado.connect(hud.actualizar_inventario)
	
	# =========================================================
	# 2. OPTIMIZACIÓN Y CONFIGURACIÓN DEL MUNDO
	# =========================================================
	for pantalla in region.get_children():
		if pantalla is Node2D:
			pantalla.visible = false
			pantalla.process_mode = Node.PROCESS_MODE_DISABLED

	# El combate ya no recarga esta escena (EstadoJuego la pausa y la vuelve a
	# mostrar), así que siempre arrancamos desde la pantalla inicial.
	if region.has_node(pantalla_inicial):
		_pantalla_actual_nodo = region.get_node(pantalla_inicial)
		_pantalla_actual_nodo.visible = true
		_pantalla_actual_nodo.process_mode = Node.PROCESS_MODE_INHERIT

		var centro = _pantalla_actual_nodo.find_child("Camara", true, false)
		if centro:
			camara.global_position = centro.global_position
		EstadoJuego.registrar_inicio(pantalla_inicial, jugador.global_position)
	else:
		push_warning("[MAIN] La pantalla '%s' no está dentro del nodo Region." % pantalla_inicial)

	# Si se está cargando una partida guardada, acá se acomodan el jugador y el mundo.
	EstadoJuego.mundo_listo(self)
	Tutorial.arrancar(self)      # sólo en partida nueva (o si se eligió hacerlo): Escenas/Menus/Tutorial/tutorial.gd

# Nombre de la pantalla en la que está el jugador (para guardar la partida).
func pantalla_actual() -> String:
	return String(_pantalla_actual_nodo.name) if _pantalla_actual_nodo else pantalla_inicial

# Cambia de pantalla al instante (sin el viaje de cámara). La usa EstadoJuego
# al revivir en la última lámpara.
func mostrar_pantalla(nombre: String) -> void:
	if not region.has_node(nombre):
		return
	for pantalla in region.get_children():
		if pantalla is Node2D:
			var activa: bool = pantalla.name == nombre
			pantalla.visible = activa
			pantalla.process_mode = Node.PROCESS_MODE_INHERIT if activa else Node.PROCESS_MODE_DISABLED
	_pantalla_actual_nodo = region.get_node(nombre)
	var centro = _pantalla_actual_nodo.find_child("Camara", true, false)
	if centro:
		camara.global_position = centro.global_position
	jugador.estado_transicionando = false
	_salida_pisada = null
	_sala_precargada = null
	_al_cambiar_sala()
	if _sigue_camara(nombre):
		camara.global_position = jugador.global_position

# Cambio de sala directo (lo usan los trucos y el paso completo por una Salida).
func cambiar_camara_a_pantalla(nombre_destino: String, _salida: Area2D = null) -> void:
	if not region.has_node(nombre_destino):
		push_warning("[MAIN] No se encontró la pantalla destino en Region: %s" % nombre_destino)
		return
	var nivel_nuevo: Node2D = region.get_node(nombre_destino)
	if nivel_nuevo == _pantalla_actual_nodo:
		return
	var centro := nivel_nuevo.find_child("Camara", true, false) as Marker2D
	if centro == null:
		push_warning("[MAIN] La pantalla %s no tiene un Marker2D llamado 'Camara'." % nombre_destino)
		return
	_debug("CAMBIA %s -> %s" % [_pantalla_actual_nodo.name if _pantalla_actual_nodo else "-", nombre_destino])
	_transicion_suave_camara(_pantalla_actual_nodo, nivel_nuevo, centro)

# La sala nueva aparece y la vieja desaparece al instante (física incluida); la
# cámara viaja igual. Si ya estaba viajando, sale desde donde está.
func _transicion_suave_camara(nivel_viejo: Node2D, nivel_nuevo: Node2D, centro: Marker2D) -> void:
	var sigue := _sigue_camara(nivel_nuevo.name)
	if _tween_camara:
		_tween_camara.kill()
	for n in (_salas_del_grupo() if sigue else [nivel_nuevo]):
		_activar(n, true)
	var viejos: Array = [nivel_viejo]
	if nivel_viejo and _sigue_camara(nivel_viejo.name) and not sigue:
		viejos = _salas_del_grupo()
	for n in viejos:
		if n and n != nivel_nuevo and not (sigue and _sigue_camara(n.name)):
			_activar(n, false)
	if _sala_precargada and _sala_precargada != nivel_nuevo and not (sigue and _sigue_camara(_sala_precargada.name)):
		_activar(_sala_precargada, false)
	_sala_precargada = null
	_salida_pisada = null
	_pantalla_actual_nodo = nivel_nuevo
	_al_cambiar_sala()

	jugador.estado_transicionando = true
	var destino: Vector2 = jugador.global_position if sigue else centro.global_position
	_tween_camara = create_tween()
	_tween_camara.tween_property(camara, "global_position", destino, 0.6).set_trans(Tween.TRANS_SINE)
	_tween_camara.finished.connect(func():
		_tween_camara = null
		jugador.estado_transicionando = false
	)

# ------------------------------------------------------------------ Salidas (paso completo)
func _eje(salida: Area2D) -> Vector2:
	return Vector2.RIGHT.rotated(salida.global_rotation)

# De qué lado de la Salida (sobre su eje) está el jugador: -1 o 1.
func _lado(salida: Area2D) -> float:
	var d := (_centro_jugador() - salida.global_position).dot(_eje(salida))
	if absf(d) < 0.01:
		var v := jugador.velocity.dot(_eje(salida))
		return -signf(v) if v != 0.0 else -1.0
	return signf(d)

# ¿El cuerpo del jugador toca la forma de la Salida? (cuenta a mano: rectángulo de la
# Salida contra la caja del jugador, en el espacio de la Salida).
var _medio_jugador := Vector2(9, 12)
var _forma_jugador: CollisionShape2D

func _centro_jugador() -> Vector2:
	if _forma_jugador == null:
		_forma_jugador = jugador.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if _forma_jugador and _forma_jugador.shape is CapsuleShape2D:
			var c := _forma_jugador.shape as CapsuleShape2D
			_medio_jugador = Vector2(c.radius, c.height / 2.0)
	return _forma_jugador.global_position if _forma_jugador else jugador.global_position

func _toca(salida: Area2D) -> bool:
	var forma := salida.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if forma == null or not (forma.shape is RectangleShape2D):
		return false
	var t := forma.global_transform
	var local := t.affine_inverse() * _centro_jugador()
	var ex := t.x.normalized()
	var ey := t.y.normalized()
	var medio_local := Vector2(absf(ex.x) * _medio_jugador.x + absf(ex.y) * _medio_jugador.y,
		absf(ey.x) * _medio_jugador.x + absf(ey.y) * _medio_jugador.y)
	var medio_salida: Vector2 = (forma.shape as RectangleShape2D).size / 2.0 * t.get_scale().abs()
	return absf(local.x) <= medio_salida.x + medio_local.x and absf(local.y) <= medio_salida.y + medio_local.y

func _salidas_de(sala: Node2D) -> Array:
	var lista: Array = []
	var nodo := sala.get_node_or_null("Salidas") if sala else null
	if nodo:
		for s in nodo.get_children():
			if s is Area2D and "nombre_pantalla_destino" in s:
				lista.append(s)
	return lista

# Salidas que valen desde la sala actual (en la escalera, las de todo el grupo que
# llevan afuera del grupo).
func _salidas_validas() -> Array:
	if _pantalla_actual_nodo == null:
		return []
	if not _sigue_camara(_pantalla_actual_nodo.name):
		return _salidas_de(_pantalla_actual_nodo)
	var lista: Array = []
	for sala in _salas_del_grupo():
		for s in _salidas_de(sala):
			if not _sigue_camara(s.nombre_pantalla_destino):
				lista.append(s)
	return lista

func _revisar_salidas() -> void:
	# ¿Sigue adentro de la que estaba atravesando?
	if _salida_pisada != null:
		if is_instance_valid(_salida_pisada) and _toca(_salida_pisada):
			return
		var s := _salida_pisada
		var cruzo := is_instance_valid(s) and _lado(s) != _lado_entrada
		_salida_pisada = null
		if cruzo:
			_debug("atravesó %s (entró del lado %d)" % [s.name, int(_lado_entrada)])
			cambiar_camara_a_pantalla(s.nombre_pantalla_destino)
		else:
			_debug("salió de %s por donde entró: se queda" % (s.name if is_instance_valid(s) else "?"))
			if _sala_precargada:
				_activar(_sala_precargada, false)
				_sala_precargada = null
		return
	# ¿Empezó a pisar una?
	for s in _salidas_validas():
		if _toca(s):
			_salida_pisada = s
			_lado_entrada = _lado(s)
			var destino := region.get_node_or_null(String(s.nombre_pantalla_destino)) as Node2D
			if destino and destino != _pantalla_actual_nodo and not destino.visible:
				destino.process_mode = Node.PROCESS_MODE_INHERIT     # física lista, todavía oculta
				_sala_precargada = destino
			_debug("pisa %s -> %s (entró del lado %d)" % [s.name, s.nombre_pantalla_destino, int(_lado_entrada)])
			return

# ------------------------------------------------------------------ debug de salas
# F3 prende/apaga un cartel con el estado del cambio de sala, y cada evento (pisa
# una Salida, la atraviesa, sale por donde entró, cambia de sala) va a la consola.
# Sólo en el editor, como los trucos (F9, F10): en el .exe exportado F3 no hace nada.
var debug_salas := false
var _cartel_debug: Label

func _debug(texto: String) -> void:
	if debug_salas:
		print("[SALAS %.2f] %s | jugador %s vel %s" % [Time.get_ticks_msec() / 1000.0, texto, jugador.global_position.round(), jugador.velocity.round()])

func _unhandled_input(event: InputEvent) -> void:
	if not OS.is_debug_build():
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F3:
		debug_salas = not debug_salas
		print("[SALAS] debug ", "prendido" if debug_salas else "apagado")
		if _cartel_debug == null:
			var capa := CanvasLayer.new()
			capa.layer = 90
			add_child(capa)
			_cartel_debug = Label.new()
			_cartel_debug.position = Vector2(6, 60)
			_cartel_debug.add_theme_font_size_override("font_size", 9)
			_cartel_debug.add_theme_color_override("font_outline_color", Color.BLACK)
			_cartel_debug.add_theme_constant_override("outline_size", 3)
			capa.add_child(_cartel_debug)
		_cartel_debug.visible = debug_salas

func _process(_delta: float) -> void:
	if not debug_salas or _cartel_debug == null:
		return
	var tocando := []
	for sala in region.get_children():
		for s in _salidas_de(sala):
			if _toca(s):
				tocando.append("%s/%s->%s" % [sala.name, s.name, s.nombre_pantalla_destino])
	var visibles := []
	var con_fisica := []
	for sala in region.get_children():
		if sala is Node2D and sala.visible:
			visibles.append(String(sala.name))
		if sala is Node2D and sala.process_mode != Node.PROCESS_MODE_DISABLED:
			con_fisica.append(String(sala.name))
	_cartel_debug.text = "\n".join([
		"SALA ACTUAL: %s   visibles: %s   con física: %s" % [_pantalla_actual_nodo.name if _pantalla_actual_nodo else "-", ", ".join(visibles), ", ".join(con_fisica)],
		"tocando salidas: %s" % (", ".join(tocando) if tocando else "-"),
		"atravesando: %s (entró del lado %d)" % [_salida_pisada.name if _salida_pisada else "-", int(_lado_entrada)],
		"cámara en movimiento: %s   cámara %s" % ["sí" if jugador.estado_transicionando else "no", camara.global_position.round()],
		"jugador %s   vel %s" % [jugador.global_position.round(), jugador.velocity.round()],
	])

# ------------------------------------------------------------------ escalera y abismo
func _sigue_camara(nombre: String) -> bool:
	return salas_camara_sigue.has(nombre)

func _salas_del_grupo() -> Array:
	var salas: Array = []
	for n in salas_camara_sigue:
		if region.has_node(n):
			salas.append(region.get_node(n))
	return salas

func _activar(sala: Node2D, activa: bool) -> void:
	if sala == null:
		return
	sala.visible = activa
	sala.process_mode = Node.PROCESS_MODE_INHERIT if activa else Node.PROCESS_MODE_DISABLED

# Al entrar a una sala: gravedad, y si se sale del abismo, se devuelve la luz.
func _al_cambiar_sala() -> void:
	var nombre := String(_pantalla_actual_nodo.name) if _pantalla_actual_nodo else ""
	var doble := salas_gravedad_doble.has(nombre)
	jugador.mod_gravedad = _gravedad_base * (mult_gravedad if doble else 1.0)
	jugador.velocidad_caida_max = caida_maxima if doble else 0.0
	if nombre != sala_abismo:
		_fijar_oscuridad(0.0)
	if _sigue_camara(nombre):
		for n in _salas_del_grupo():
			_activar(n, true)

func _physics_process(_delta: float) -> void:
	if _pantalla_actual_nodo == null:
		return
	_revisar_salidas()
	var nombre := String(_pantalla_actual_nodo.name)
	if not _sigue_camara(nombre) or jugador.estado_transicionando:
		return
	var sala := _sala_del_jugador()
	if sala and sala != _pantalla_actual_nodo:
		_pantalla_actual_nodo = sala
		_al_cambiar_sala()
		nombre = String(sala.name)
	_revisar_bucle()
	camara.global_position = jugador.global_position
	if nombre == sala_abismo:
		_actualizar_abismo()

# Rectángulo (global) que ocupan las paredes de una sala, un poco agrandado.
func _rect_sala(sala: Node) -> Rect2:
	var bordes := sala.get_node_or_null("Bordes") as TileMapLayer
	if bordes == null:
		return Rect2()
	var r := bordes.get_used_rect()
	var a := bordes.to_global(bordes.map_to_local(r.position)) - Vector2(TAM_TILE, TAM_TILE) / 2.0
	var b := bordes.to_global(bordes.map_to_local(r.end)) - Vector2(TAM_TILE, TAM_TILE) / 2.0
	return Rect2(a, b - a).grow(8.0)

# Sala del grupo que contiene al jugador (si está en dos a la vez, se queda en la actual).
func _sala_del_jugador() -> Node2D:
	if _rect_sala(_pantalla_actual_nodo).has_point(jugador.global_position):
		return _pantalla_actual_nodo
	for sala in _salas_del_grupo():
		if _rect_sala(sala).has_point(jugador.global_position):
			return sala
	return null

# Escalera infinita. Las dos salas tienen la misma escalera en diagonal: el salto
# es la distancia entre sus Marker "Mitad" redondeada a la grilla de 16 px, así
# los escalones calzan justo y no se nota. Después de "vueltas_escalera" vueltas
# (se guarda en la partida) deja de repetirse y se puede bajar a la sala 13.
func _revisar_bucle() -> void:
	if vueltas_escalera <= 0 or int(EstadoJuego.flags.get(FLAG_ESCALERA, 0)) >= vueltas_escalera:
		return
	if String(_pantalla_actual_nodo.name) != sala_bucle_b:
		return
	var mitad_a := region.get_node_or_null(sala_bucle_a + "/Mitad") as Node2D
	var mitad_b := region.get_node_or_null(sala_bucle_b + "/Mitad") as Node2D
	if mitad_a == null or mitad_b == null or jugador.global_position.x < mitad_b.global_position.x:
		return
	var d := mitad_b.global_position - mitad_a.global_position
	var salto := Vector2(roundf(d.x / TAM_TILE) * TAM_TILE, roundf(d.y / TAM_TILE) * TAM_TILE)
	jugador.global_position -= salto
	camara.global_position -= salto
	camara.reset_smoothing()
	EstadoJuego.sumar_flag(FLAG_ESCALERA, 1)
	_pantalla_actual_nodo = region.get_node(sala_bucle_a)
	_al_cambiar_sala()

# Abismo: cuanto más a la derecha, más oscuro (y al volver a la izquierda, más claro).
func _actualizar_abismo() -> void:
	var bordes := _pantalla_actual_nodo.get_node_or_null("Bordes") as TileMapLayer
	if bordes == null:
		return
	var r := bordes.get_used_rect()
	var izq := bordes.to_global(bordes.map_to_local(r.position)).x + margen_abismo.x
	var der := bordes.to_global(bordes.map_to_local(r.end)).x - margen_abismo.y
	_fijar_oscuridad(clampf(inverse_lerp(izq, der, jugador.global_position.x) * rapidez_abismo, 0.0, 1.0))

func _fijar_oscuridad(t: float) -> void:
	if region.has_node(sala_abismo):
		var v := 1.0 - t
		region.get_node(sala_abismo).modulate = Color(v, v, v, v)   # se oscurece y se vuelve transparente
	var vj := lerpf(1.0, oscuridad_min_jugador, t)
	jugador.rotador.modulate = Color(vj, vj, vj)
