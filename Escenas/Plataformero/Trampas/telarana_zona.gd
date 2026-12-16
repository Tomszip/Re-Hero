@tool
class_name TelaranaZona
extends DestruibleBase
## Zona de telaraña (GDD, Necrópolis): mientras estás adentro caminás y saltás mucho más lento y el veneno te
## saca un poco de vida cada tanto (nunca te mata). Se corta con la espada o con flechas (2 golpes).
## Con el cuerpo de la araña se cruza libre. Origen = esquina de arriba a la izquierda; tamaño en baldosas.

@export_range(1, 8) var ancho := 2:
	set(v):
		ancho = v
		_armar()
@export_range(1, 6) var alto := 2:
	set(v):
		alto = v
		_armar()
@export var golpes_necesarios := 2

const LENTITUD := 0.35        # fracción de la velocidad normal
const VENENO := 3             # vida que saca cada tic
const CADA := 1.2             # segundos entre tics
const COLOR_HILO := Color(0.86, 0.85, 0.9, 0.8)
const COLOR_HILO_FINO := Color(0.6, 0.59, 0.66, 0.6)

var _golpes := 0
var _atrapados: Array[Node2D] = []
var _reloj := 0.0
var _hilos: Array = []        # [desde, hasta, grueso]
var _atrapa: Area2D

func _ready() -> void:
	freeze = true
	gravity_scale = 0.0
	collision_layer = 0
	collision_mask = 0
	es_empujable = false
	da_loot = false
	_armar()

func _armar() -> void:
	if not is_inside_tree():
		return
	for h in get_children():
		h.free()
	var tam := Vector2(ancho * 16, alto * 16)
	# la espada pega en esta (capa 16, máscara 64, como urnas y cajas)
	area_deteccion = _area(tam, 16, 64)
	area_deteccion.name = "Golpes"
	# esta ve al jugador (capa 32)
	_atrapa = _area(tam - Vector2(4, 4), 0, 32)
	_atrapa.name = "Atrapa"
	if not Engine.is_editor_hint():
		_atrapa.body_entered.connect(_entra)
		_atrapa.body_exited.connect(_sale)
	_tejer()
	queue_redraw()

func _area(tam: Vector2, capa: int, mascara: int) -> Area2D:
	var a := Area2D.new()
	a.collision_layer = capa
	a.collision_mask = mascara
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = tam
	f.shape = r
	f.position = Vector2(ancho * 8, alto * 8)
	a.add_child(f)
	add_child(a)
	return a

# Hilos: una o más telas redondas (rayos + anillos que se comban) unidas entre sí y a los bordes por hilos de
# anclaje. Siempre igual para el mismo tamaño.
func _tejer() -> void:
	_hilos.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = ancho * 131 + alto * 17
	var w := ancho * 16.0
	var h := alto * 16.0
	var caja := Rect2(Vector2.ZERO, Vector2(w, h))
	var nx := maxi(1, int(round(w / 28.0)))
	var ny := maxi(1, int(round(h / 28.0)))
	var centros: Array[Vector2] = []
	for iy in ny:
		for ix in nx:
			centros.append(Vector2((ix + 0.5) * w / nx, (iy + 0.5) * h / ny) + Vector2(rng.randf_range(-3, 3), rng.randf_range(-3, 3)))
	for c in centros:
		var radio := minf(w / nx, h / ny) * 0.55
		var rayos := 8
		var giro := rng.randf() * TAU
		var puntas: Array[Vector2] = []
		for k in rayos:
			var a := giro + TAU * k / rayos + rng.randf_range(-0.15, 0.15)
			var largo := radio * rng.randf_range(0.85, 1.25)
			var punta := (c + Vector2.from_angle(a) * largo).clamp(Vector2.ZERO, caja.size)
			puntas.append(punta)
			_hilos.append([c, punta, true])
		for anillo in [0.3, 0.55, 0.8]:
			for k in rayos:
				var a: Vector2 = c.lerp(puntas[k], anillo)
				var b: Vector2 = c.lerp(puntas[(k + 1) % rayos], anillo)
				var medio := (a + b) / 2.0 + Vector2(0, 1.0 + anillo)   # el hilo cuelga un poco
				_hilos.append([a, medio, anillo < 0.6])
				_hilos.append([medio, b, anillo < 0.6])
	# anclajes: de cada tela a las esquinas y entre telas vecinas
	for c in centros:
		for esq in [Vector2.ZERO, Vector2(w, 0), Vector2(0, h), Vector2(w, h)]:
			if c.distance_to(esq) < 40.0:
				_hilos.append([c, esq, false])
	for i in centros.size():
		for k in range(i + 1, centros.size()):
			if centros[i].distance_to(centros[k]) < 40.0:
				_hilos.append([centros[i], centros[k], false])

func _draw() -> void:
	var rotos := _golpes  # cada golpe borra una parte de los hilos
	for i in _hilos.size():
		if rotos > 0 and i % (golpes_necesarios + 1) < rotos:
			continue
		var hl: Array = _hilos[i]
		draw_line(hl[0], hl[1], COLOR_HILO if hl[2] else COLOR_HILO_FINO, 1.0)

func _entra(b: Node2D) -> void:
	if b.is_in_group("jugador") and not _atrapados.has(b):
		_atrapados.append(b)

func _sale(b: Node2D) -> void:
	_atrapados.erase(b)
	if is_instance_valid(b) and "lentitud" in b:
		b.lentitud = 1.0

func _libre() -> bool:
	return EstadoJuego.poseido and EstadoJuego.kit_poseido == "arana"

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	super._physics_process(delta)
	if _atrapados.is_empty():
		_reloj = 0.0
		return
	for b in _atrapados:
		if is_instance_valid(b) and "lentitud" in b:
			b.lentitud = 1.0 if _libre() else LENTITUD
	if _libre():
		return
	_reloj += delta
	if _reloj >= CADA:
		_reloj = 0.0
		for b in _atrapados:
			_envenenar(b)

func _envenenar(b: Node2D) -> void:
	if not is_instance_valid(b) or not ("hp_actual" in b) or b.get("estado_muerto"):
		return
	var saca: int = mini(VENENO, b.hp_actual - 1)   # el veneno no mata
	if saca <= 0:
		return
	b.hp_actual -= saca
	b.vida_cambiada.emit(b.hp_actual, b.hp_maximo)
	var t := b.create_tween()
	t.tween_property(b, "modulate", Color(0.6, 1.4, 0.5), 0.08)
	t.tween_property(b, "modulate", Color(1, 1, 1), 0.25)
	var num := Label.new()
	num.text = "-%d" % saca
	num.add_theme_font_size_override("font_size", 8)
	num.add_theme_color_override("font_color", Color(0.55, 0.9, 0.3))
	num.add_theme_color_override("font_outline_color", Color(0.1, 0.1, 0.1))
	num.add_theme_constant_override("outline_size", 3)
	num.z_index = 50
	get_parent().add_child(num)
	num.global_position = b.global_position + Vector2(-4, -26)
	var tn := num.create_tween()
	tn.tween_property(num, "global_position", num.global_position + Vector2(0, -12), 0.7)
	tn.parallel().tween_property(num, "modulate:a", 0.0, 0.7)
	tn.tween_callback(num.queue_free)

func _recibir_golpe() -> void:
	_golpes += 1
	queue_redraw()
	if _golpes >= golpes_necesarios:
		_destruir()

func _destruir() -> void:
	# Sin botín: una telaraña cortada no esconde nada. Suelta al que estaba enredado y se desvanece.
	for b in _atrapados:
		if is_instance_valid(b) and "lentitud" in b:
			b.lentitud = 1.0
	_atrapados.clear()
	set_physics_process(false)
	area_deteccion.set_deferred("monitoring", false)
	_atrapa.set_deferred("monitoring", false)
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, 0.3)
	t.tween_callback(queue_free)
