class_name CartelTutorial
extends CanvasLayer

# Cartel del tutorial con el estilo de la fragua y de Slix (tapa de cuero + hoja de
# pergamino): título, teclas dibujadas como botones de pergamino y una explicación corta.
# Se ubica pegado al caballero (arriba si entra; si no, abajo o a un costado) sin taparlo
# a él ni al objeto del que habla. El resto de la pantalla se oscurece apenas.

const E := preload("res://Escenas/Menus/Comun/estilo_menu.gd")
const SEPARACION := 10.0   # px entre el cartel y el caballero

var _velo: ColorRect
var _caja: PanelContainer

func _ready() -> void:
	layer = 55
	process_mode = Node.PROCESS_MODE_ALWAYS
	_velo = ColorRect.new()
	_velo.color = Color(0.03, 0.02, 0.05, 0.35)
	_velo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_velo)

# "teclas" = textos de tecla (ej. ["A", "D"]). "jugador" y "evitar" son rectángulos en
# píxeles de pantalla: el cartel no se pone encima de ninguno de los dos.
func mostrar(titulo: String, teclas: Array, texto: String, pie: String, jugador: Rect2, evitar: Array = []) -> void:
	if _caja:
		_caja.queue_free()
	_caja = PanelContainer.new()
	_caja.add_theme_stylebox_override("panel", E.caja(E.CUERO, E.CUERO_OSCURO, 3, 4, 4, 3))
	add_child(_caja)
	var hoja := PanelContainer.new()
	hoja.add_theme_stylebox_override("panel", E.caja(E.PERGAMINO, E.BORDE_HOJA, 2, 8, 4))
	_caja.add_child(hoja)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	hoja.add_child(v)

	v.add_child(E.titulo(titulo, 20))
	if not teclas.is_empty():
		var fila := HBoxContainer.new()
		fila.alignment = BoxContainer.ALIGNMENT_CENTER
		fila.add_theme_constant_override("separation", 4)
		for k in teclas:
			fila.add_child(_tecla(str(k)))
		v.add_child(fila)
	var d := E.etiqueta(texto, 8)
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.custom_minimum_size = Vector2(170, 0)
	v.add_child(d)
	if pie != "":
		v.add_child(E.separador())
		var p := E.etiqueta(pie, 6, E.TINTA_SUAVE, E.FUENTE_NEGRITA)
		p.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(p)
	_velo.visible = true
	_caja.modulate.a = 0.0
	await get_tree().process_frame
	if not is_instance_valid(_caja):
		return
	var tam := _caja.get_combined_minimum_size()
	_caja.size = tam
	_caja.position = _mejor_lugar(tam, jugador, evitar).round()
	_caja.pivot_offset = tam / 2.0
	_caja.scale = Vector2(0.85, 0.85)
	var tw := _caja.create_tween().set_parallel()
	tw.tween_property(_caja, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_caja, "modulate:a", 1.0, 0.12)

func ocultar() -> void:
	_velo.visible = false
	if _caja:
		_caja.queue_free()
		_caja = null

# Prueba arriba, abajo, a la izquierda y a la derecha del caballero (y arriba de las zonas
# a evitar) y se queda con el primer lugar que entra en pantalla y no tapa ni al caballero
# ni a lo que hay que mirar. Si ninguno sirve, el primero que no tapa al caballero.
func _mejor_lugar(tam: Vector2, jugador: Rect2, evitar: Array) -> Vector2:
	var vista := get_viewport().get_visible_rect().size
	var c := jugador.get_center()
	var opciones := [
		Vector2(c.x - tam.x / 2.0, jugador.position.y - tam.y - SEPARACION),        # arriba
		Vector2(c.x - tam.x / 2.0, jugador.end.y + SEPARACION),                      # abajo
		Vector2(jugador.position.x - tam.x - SEPARACION * 2.0, c.y - tam.y / 2.0),   # izquierda
		Vector2(jugador.end.x + SEPARACION * 2.0, c.y - tam.y / 2.0),                # derecha
	]
	for z in evitar:
		var zona: Rect2 = z
		opciones.append(Vector2(zona.get_center().x - tam.x / 2.0, zona.position.y - tam.y - SEPARACION))   # arriba de la zona
		opciones.append(Vector2(zona.get_center().x - tam.x / 2.0, zona.end.y + SEPARACION))                # abajo de la zona
	var margen := 6.0
	var primera := Vector2.INF
	for o in opciones:
		var p := Vector2(clampf(o.x, margen, vista.x - tam.x - margen), clampf(o.y, margen, vista.y - tam.y - margen))
		var r := Rect2(p, tam)
		if r.intersects(jugador.grow(2.0)):
			continue
		if primera == Vector2.INF:
			primera = p
		var tapa := false
		for z in evitar:
			if (z as Rect2).has_area() and r.intersects((z as Rect2).grow(4.0)):
				tapa = true
		if not tapa:
			return p
	return primera if primera != Vector2.INF else opciones[0]

# Una tecla dibujada como botón de pergamino dorado.
func _tecla(texto: String) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", E.caja(E.SELLO, E.MARCO, 2, 5, 0, 2))
	p.custom_minimum_size = Vector2(16, 16)
	var l := E.etiqueta(texto, 9, E.CREMA, E.FUENTE_NEGRITA)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	p.add_child(l)
	return p
