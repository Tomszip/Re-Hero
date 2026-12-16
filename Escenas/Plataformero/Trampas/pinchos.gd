@tool
extends Node2D
# Pinchos retráctiles (GDD, Necrópolis): estacas que salen del piso al pisar la baldosa.
# Al pisarla asoman un instante (aviso), salen del todo, lastiman y empujan al jugador
# hacia el costado (~1,5 baldosas), quedan afuera un rato y se guardan.
# Se apoya sobre el piso: el origen es la esquina de arriba a la izquierda de la primera
# baldosa del piso. "ancho" = cuántas baldosas ocupa (se ve en el editor al cambiarlo).

const HOJA := preload("res://Sprites/Plataformero/Pinchos.png")
const SONIDO := preload("res://Audio/Ataque.wav")

@export_range(1, 8) var ancho := 2:
	set(v):
		ancho = v
		if is_inside_tree():
			_armar()
@export var aviso := 0.35          # segundos que asoman antes de salir
@export var tiempo_afuera := 0.9
@export var espera := 0.8          # después de guardarse, cuánto tarda en poder salir otra vez

const EMPUJE := 0.55              # con esta fracción del empujón normal el jugador se corre ~21 px
const PX_POR_EMPUJE := 21.0

enum { GUARDADOS, AVISO, AFUERA, VOLVIENDO }
var _estado := GUARDADOS
var _sprites: Array[Sprite2D] = []
var _sensor: Area2D
var _danio: Area2D

func _ready() -> void:
	_armar()
	if Engine.is_editor_hint():
		return
	_sensor.body_entered.connect(func(b): if _es_jugador(b): _disparar())
	_danio.body_entered.connect(_lastimar)

func _armar() -> void:
	for h in get_children():
		if h.has_meta("pinchos"):
			remove_child(h)
			h.queue_free()
	_sprites.clear()
	for i in ancho:
		var s := Sprite2D.new()
		s.texture = HOJA
		s.hframes = 4
		s.centered = false
		s.position = Vector2(i * 16, -13)      # la placa (3 px) queda apoyada sobre el piso
		s.set_meta("pinchos", true)
		add_child(s)
		_sprites.append(s)
	# Sensor: el jugador parado o caminando sobre la placa.
	_sensor = _area(Vector2(ancho * 16 - 8, 6), Vector2(ancho * 8, -3))
	# Zona que lastima cuando los pinchos están afuera (alto de las agujas).
	_danio = _area(Vector2(ancho * 16 - 2, 12), Vector2(ancho * 8, -7))
	_danio.monitoring = false
	_poner_cuadro(0)

func _area(tam: Vector2, centro: Vector2) -> Area2D:
	var a := Area2D.new()
	a.collision_layer = 0
	a.collision_mask = 32                       # el jugador
	a.set_meta("pinchos", true)
	var c := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = tam
	c.shape = r
	c.position = centro
	a.add_child(c)
	add_child(a)
	return a

func _poner_cuadro(f: int) -> void:
	for s in _sprites:
		s.frame = f

func _es_jugador(b: Node) -> bool:
	return b.name == "Jugador" or b.is_in_group("jugador")

func _disparar() -> void:
	if _estado != GUARDADOS:
		return
	_estado = AVISO
	_poner_cuadro(1)
	await get_tree().create_timer(aviso, false).timeout
	_estado = AFUERA
	_poner_cuadro(2)
	var sonido := AudioStreamPlayer2D.new()
	sonido.stream = SONIDO
	sonido.pitch_scale = 1.35
	sonido.bus = "Efectos"
	add_child(sonido)
	sonido.play()
	sonido.finished.connect(sonido.queue_free)
	await get_tree().create_timer(0.05, false).timeout
	_poner_cuadro(3)
	_danio.monitoring = true
	for b in _danio.get_overlapping_bodies():
		_lastimar(b)
	await get_tree().create_timer(tiempo_afuera, false).timeout
	_danio.monitoring = false
	_estado = VOLVIENDO
	for f in [2, 1, 0]:
		_poner_cuadro(f)
		await get_tree().create_timer(0.06, false).timeout
	await get_tree().create_timer(espera, false).timeout
	_estado = GUARDADOS
	# Si el jugador se quedó parado encima, vuelven a salir.
	for b in _sensor.get_overlapping_bodies():
		if _es_jugador(b):
			_disparar()
			break

func _lastimar(b: Node) -> void:
	if not _es_jugador(b) or not b.has_method("_recibir_danio"):
		return
	# Lo empuja hacia el borde más cercano, lo justo para sacarlo de la trampa (mínimo
	# ~1,5 baldosas, como pide el GDD). El golpe común empuja mucho más, por eso se escala.
	var izq := global_position.x
	var der := global_position.x + ancho * 16
	var a_la_izquierda: bool = b.global_position.x < (izq + der) / 2
	var falta: float = (b.global_position.x - izq if a_la_izquierda else der - b.global_position.x) + 14
	b._recibir_danio(self, "derecha" if a_la_izquierda else "izquierda")
	if "fuerza_empuje" in b:
		b.fuerza_empuje.x *= EMPUJE * maxf(falta, 24.0) / PX_POR_EMPUJE
