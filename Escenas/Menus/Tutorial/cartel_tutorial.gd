class_name CartelTutorial
extends CanvasLayer

# Cartel del tutorial con el estilo de la fragua y de Slix (tapa de cuero + hoja de
# pergamino), en chico: título, teclas dibujadas como botones dorados y una línea de texto.
# No pausa nada: tutorial.gd le pasa cada cuadro dónde está la cabeza del caballero y el
# cartel la sigue (arriba; si no entra, abajo de los pies). También dibuja flechitas que
# rebotan señalando cosas (una esquirla en el piso, el contador de arriba...).
# Se esconde solo mientras el juego está pausado (menús, pausa).

const E := preload("res://Escenas/Menus/Comun/estilo_menu.gd")
const SEPARACION := 6.0      # px entre el cartel y la cabeza del caballero
const MARGEN := 4.0          # px mínimos al borde de la pantalla

var _caja: PanelContainer
var _flechas: Control
var _puntos_flechas: Array = []     # [punta en pantalla, dirección a la que apunta]
var _tiempo := 0.0
var en_combate := false      # el del tutorial de combate se ve en el combate (el del mapa no)

func _ready() -> void:
	layer = 50        # debajo de los menús (60) y de la pausa
	process_mode = Node.PROCESS_MODE_ALWAYS
	_flechas = Control.new()
	_flechas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flechas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flechas.draw.connect(_dibujar_flechas)
	add_child(_flechas)

func _process(delta: float) -> void:
	_tiempo += delta
	visible = not get_tree().paused and (en_combate or not EstadoJuego.en_combate())
	if not _puntos_flechas.is_empty():
		_flechas.queue_redraw()

func mostrando() -> bool:
	return _caja != null

func mostrar(titulo: String, teclas: Array, texto: String) -> void:
	ocultar()
	_caja = PanelContainer.new()
	_caja.add_theme_stylebox_override("panel", E.caja(E.CUERO, E.CUERO_OSCURO, 2, 3, 3, 2))
	_caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_caja)
	var hoja := PanelContainer.new()
	hoja.add_theme_stylebox_override("panel", E.caja(E.PERGAMINO, E.BORDE_HOJA, 1, 6, 2))
	_caja.add_child(hoja)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 1)
	hoja.add_child(v)

	var cabeza := HBoxContainer.new()
	cabeza.alignment = BoxContainer.ALIGNMENT_CENTER
	cabeza.add_theme_constant_override("separation", 5)
	v.add_child(cabeza)
	cabeza.add_child(E.titulo(titulo, 16))
	for k in teclas:
		cabeza.add_child(_tecla(str(k)))
	var d := E.etiqueta(texto, 8)
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.custom_minimum_size = Vector2(150, 0)
	v.add_child(d)

	_caja.modulate.a = 0.0
	_caja.scale = Vector2(0.8, 0.8)
	_caja.size = _caja.get_combined_minimum_size()
	_caja.pivot_offset = Vector2(_caja.size.x / 2.0, _caja.size.y)
	var tw := _caja.create_tween().set_parallel()
	tw.tween_property(_caja, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_caja, "modulate:a", 0.95, 0.15)

func ocultar() -> void:
	if _caja:
		_caja.queue_free()
		_caja = null
	flechas([])

# Ubica el cartel sobre la cabeza ("cabeza" y "pies" en píxeles de pantalla), sin salirse.
func seguir(cabeza: Vector2, pies: Vector2) -> void:
	if _caja == null:
		return
	var tam := _caja.get_combined_minimum_size()
	_caja.size = tam
	var vista := get_viewport().get_visible_rect().size
	var pos := Vector2(cabeza.x - tam.x / 2.0, cabeza.y - tam.y - SEPARACION)
	if pos.y < MARGEN:
		pos.y = pies.y + SEPARACION       # pegado al techo de la pantalla: va abajo
	pos.x = clampf(pos.x, MARGEN, vista.x - tam.x - MARGEN)
	pos.y = clampf(pos.y, MARGEN, vista.y - tam.y - MARGEN)
	_caja.position = pos.round()

# Flechitas que rebotan. Cada elemento: [punta en pantalla (Vector2), dirección a la que apunta (Vector2)].
func flechas(puntos: Array) -> void:
	_puntos_flechas = puntos
	_flechas.queue_redraw()

func _dibujar_flechas() -> void:
	var rebote := (sin(_tiempo * 7.0) + 1.0) * 2.0
	for f in _puntos_flechas:
		var punta: Vector2 = f[0]
		var dir: Vector2 = (f[1] as Vector2).normalized()
		var lado := Vector2(-dir.y, dir.x)
		var p := punta - dir * (3.0 + rebote)
		var base := p - dir * 7.0
		var borde := PackedVector2Array([p + dir * 1.5, base + lado * 6.5 - dir * 1.0, base - lado * 6.5 - dir * 1.0])
		var cola := PackedVector2Array([base + lado * 2.5, base - lado * 2.5, base - lado * 2.5 - dir * 7.0, base + lado * 2.5 - dir * 7.0])
		var tri := PackedVector2Array([p, base + lado * 5.0, base - lado * 5.0])
		var cola_in := PackedVector2Array([base + lado * 1.2, base - lado * 1.2, base - lado * 1.2 - dir * 5.8, base + lado * 1.2 - dir * 5.8])
		_flechas.draw_colored_polygon(borde, E.MARCO)
		_flechas.draw_colored_polygon(cola, E.MARCO)
		_flechas.draw_colored_polygon(tri, E.SELLO)
		_flechas.draw_colored_polygon(cola_in, E.SELLO)

# Una tecla dibujada como botón de pergamino dorado.
func _tecla(texto: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", E.caja(E.SELLO, E.MARCO, 1, 3, 0, 1))
	p.custom_minimum_size = Vector2(13, 13)
	var l := E.etiqueta(texto, 8, E.CREMA, E.FUENTE_NEGRITA)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	p.add_child(l)
	return p
