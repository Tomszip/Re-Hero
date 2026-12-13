class_name HudCombate
extends Control

# Interfaz de la ventana de combate, con el mismo estilo que el menú principal
# (cuero, pergamino, fuentes Jacquard 24 y Pixelify Sans). Se arma por código.
# combate.gd sólo la usa a través de estas funciones:
#   configurar(kit_jugador, kit_enemigo, retrato_jugador, retrato_enemigo)
#   vida(es_jugador, hp, maximo)        defensa(es_jugador, icono_o_null)
#   mensaje(texto)                      cartel(texto)  /  ocultar_cartel()
#   turno(es_jugador)                   ventana(duracion)   (barra de tiempo)
#   habilidades(enfriamientos, maximos, habilitadas)
#   estados(es_jugador, lista)          (íconos de efectos de estado)
#   await preguntar_posesion(nombre, kit) -> bool      await presentar_habilidades(kit)

signal _respuesta(valor)

const TINTA := Color("3b2a1c")
const CUERO := Color("5e3020")
const CUERO_OSCURO := Color("1b0e08")
const COSTURA := Color("a9673b")
const PERGAMINO := Color("ebd9b0")
const BORDE_PERGAMINO := Color("b79a6a")
const ORO := Color("e0b34a")
const SELLO := Color("8a6620")
const MARCO := Color("2a1d0c")
const ROJO := Color("8e1f1c")
const CREMA := Color("f2e4c2")
const VIDA_JUGADOR := Color("b8322b")
const VIDA_ENEMIGO := Color("6f8a2c")

var f_titulo: Font
var f_negrita: Font
var f_semi: Font

var _placas := {}            # es_jugador -> {barra, texto, estado}
var _texto_mensaje: Label
var _cartel: Label
var _turno_texto: Label
var _turno_barra: ProgressBar
var _tween_turno: Tween
var _ranuras: Array = []     # {boton, velo, numero}
var _velo_modal: ColorRect

func _init() -> void:
	f_titulo = load("res://Tipografias/Jacquard24-Regular.ttf")
	f_negrita = load("res://Tipografias/PixelifySans_Bold.tres")
	f_semi = load("res://Tipografias/PixelifySans_SemiBold.tres")
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

# ------------------------------------------------------------------ armado
func configurar(kit_jugador: Dictionary, kit_enemigo: Dictionary, retrato_jugador: Texture2D, retrato_enemigo: Texture2D, nombre_jugador: String) -> void:
	_placa(true, nombre_jugador, retrato_jugador)
	_placa(false, kit_enemigo["nombre"], retrato_enemigo)
	_armar_turno()
	_armar_mensaje()
	_armar_habilidades(kit_jugador)
	_cartel = _label("", f_titulo, 40, CREMA)
	_cartel.add_theme_color_override("font_shadow_color", CUERO_OSCURO)
	_cartel.add_theme_constant_override("shadow_offset_x", 3)
	_cartel.add_theme_constant_override("shadow_offset_y", 3)
	_cartel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_cartel.offset_top = 110
	_cartel.offset_left = -200
	_cartel.offset_right = 200
	_cartel.hide()
	add_child(_cartel)

func _placa(es_jugador: bool, nombre: String, retrato: Texture2D) -> void:
	var placa := PanelContainer.new()
	placa.add_theme_stylebox_override("panel", _caja(CUERO, CUERO_OSCURO, 3, 5, 4, 3))
	if es_jugador:
		placa.position = Vector2(8, 8)
	else:
		placa.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		placa.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		placa.offset_left = -8
		placa.offset_right = -8
		placa.offset_top = 8
	add_child(placa)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 6)
	placa.add_child(fila)
	# Retrato en un marco de pergamino.
	var marco := PanelContainer.new()
	marco.add_theme_stylebox_override("panel", _caja(Color("241c2e"), ORO, 2, 1, 1))
	var foto := TextureRect.new()
	foto.texture = retrato
	foto.custom_minimum_size = Vector2(34, 34)
	foto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	foto.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	foto.flip_h = es_jugador          # el jugador mira a la derecha
	marco.add_child(foto)
	var datos := VBoxContainer.new()
	datos.add_theme_constant_override("separation", 2)
	var nombre_l := _label(nombre.to_upper(), f_negrita, 10, CREMA)
	nombre_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if es_jugador else HORIZONTAL_ALIGNMENT_RIGHT
	datos.add_child(nombre_l)
	var barra := ProgressBar.new()
	barra.custom_minimum_size = Vector2(150, 10)
	barra.show_percentage = false
	barra.fill_mode = ProgressBar.FILL_BEGIN_TO_END if es_jugador else ProgressBar.FILL_END_TO_BEGIN
	barra.add_theme_stylebox_override("background", _caja(Color("2a1414"), MARCO, 2))
	var relleno := _caja(VIDA_JUGADOR if es_jugador else VIDA_ENEMIGO, Color(0, 0, 0, 0), 0)
	relleno.border_width_top = 2
	relleno.border_color = Color(1, 1, 1, 0.25)
	barra.add_theme_stylebox_override("fill", relleno)
	datos.add_child(barra)
	var abajo := HBoxContainer.new()
	abajo.alignment = BoxContainer.ALIGNMENT_BEGIN if es_jugador else BoxContainer.ALIGNMENT_END
	var texto := _label("", f_semi, 10, ORO)
	var estado := TextureRect.new()
	estado.custom_minimum_size = Vector2(14, 14)
	estado.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	estado.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	# Efectos de estado (veneno, aturdido...): íconos con los turnos que quedan.
	var efectos := HBoxContainer.new()
	efectos.add_theme_constant_override("separation", 2)
	if es_jugador:
		abajo.add_child(texto); abajo.add_child(estado); abajo.add_child(efectos)
	else:
		abajo.add_child(efectos); abajo.add_child(estado); abajo.add_child(texto)
	datos.add_child(abajo)
	if es_jugador:
		fila.add_child(marco); fila.add_child(datos)
	else:
		fila.add_child(datos); fila.add_child(marco)
	_placas[es_jugador] = {"barra": barra, "texto": texto, "estado": estado, "efectos": efectos, "firma": ""}

func _armar_turno() -> void:
	var caja := PanelContainer.new()
	caja.add_theme_stylebox_override("panel", _caja(PERGAMINO, MARCO, 3, 10, 3, 2))
	caja.set_anchors_preset(Control.PRESET_CENTER_TOP)
	caja.offset_left = -80
	caja.offset_right = 80
	caja.offset_top = 8
	caja.grow_horizontal = Control.GROW_DIRECTION_BOTH
	add_child(caja)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	caja.add_child(v)
	_turno_texto = _label("", f_titulo, 20, TINTA)
	v.add_child(_turno_texto)
	_turno_barra = ProgressBar.new()
	_turno_barra.custom_minimum_size = Vector2(130, 6)
	_turno_barra.show_percentage = false
	_turno_barra.max_value = 1.0
	_turno_barra.step = 0.0
	_turno_barra.value = 1.0
	_turno_barra.add_theme_stylebox_override("background", _caja(Color("c9a969"), MARCO, 1))
	v.add_child(_turno_barra)

func _armar_mensaje() -> void:
	var caja := PanelContainer.new()
	caja.add_theme_stylebox_override("panel", _caja(Color("dcc393"), MARCO, 2, 8, 3))
	caja.set_anchors_preset(Control.PRESET_CENTER_TOP)
	caja.offset_left = -180
	caja.offset_right = 180
	caja.offset_top = 62
	caja.grow_horizontal = Control.GROW_DIRECTION_BOTH
	add_child(caja)
	_texto_mensaje = _label("", f_semi, 10, TINTA)
	caja.add_child(_texto_mensaje)

func _armar_habilidades(kit: Dictionary) -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _caja(CUERO, CUERO_OSCURO, 3, 10, 5, 3))
	panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	panel.offset_bottom = -6
	panel.offset_top = -6
	add_child(panel)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 10)
	panel.add_child(fila)
	for i in kit["habilidades"].size():
		var h: Dictionary = kit["habilidades"][i]
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 2)
		fila.add_child(col)
		var boton := TextureButton.new()
		boton.texture_normal = KitsCombate.icono(h)
		boton.custom_minimum_size = Vector2(40, 40)
		boton.ignore_texture_size = true
		boton.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		boton.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		boton.tooltip_text = "%s\n%s" % [h["nombre"], h["desc"]]
		col.add_child(boton)
		# Enfriamiento: un velo oscuro que se va retirando de arriba hacia abajo.
		var velo := ColorRect.new()
		velo.color = Color(0.05, 0.03, 0.06, 0.72)
		velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		boton.add_child(velo)
		var numero := _label("", f_negrita, 14, CREMA)
		numero.add_theme_color_override("font_outline_color", Color.BLACK)
		numero.add_theme_constant_override("outline_size", 4)
		numero.set_anchors_preset(Control.PRESET_FULL_RECT)
		numero.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		boton.add_child(numero)
		var tecla := _label(str(i + 1), f_negrita, 10, CREMA)
		tecla.add_theme_stylebox_override("normal", _caja(ROJO, CUERO_OSCURO, 1, 2, 0))
		tecla.position = Vector2(-4, -4)
		boton.add_child(tecla)
		var nombre := _label(h["nombre"].to_upper(), f_negrita, 10, CREMA)
		nombre.custom_minimum_size = Vector2(84, 0)
		col.add_child(nombre)
		_ranuras.append({"boton": boton, "velo": velo, "numero": numero})

# ------------------------------------------------------------------ actualizar
func vida(es_jugador: bool, hp: int, maximo: int) -> void:
	var p: Dictionary = _placas[es_jugador]
	p["barra"].max_value = maximo
	var t := create_tween()
	t.tween_property(p["barra"], "value", float(hp), 0.25)
	p["texto"].text = "%d / %d" % [hp, maximo]

func defensa(es_jugador: bool, icono: Texture2D) -> void:
	_placas[es_jugador]["estado"].texture = icono

# lista: [{"id", "nombre", "turnos", "icono"}] (estados_combate.gd). Sólo se rearma si cambió.
func estados(es_jugador: bool, lista: Array) -> void:
	var p: Dictionary = _placas[es_jugador]
	var firma := str(lista.map(func(e): return [e["id"], e["turnos"]]))
	if firma == p["firma"]:
		return
	p["firma"] = firma
	var caja: HBoxContainer = p["efectos"]
	for hijo in caja.get_children():
		hijo.queue_free()
	for e in lista:
		var ico := TextureRect.new()
		ico.texture = e["icono"]
		ico.custom_minimum_size = Vector2(14, 14)
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		ico.tooltip_text = "%s (%d)" % [e["nombre"], e["turnos"]]
		var n := _label(str(e["turnos"]), f_negrita, 8, CREMA)
		n.add_theme_color_override("font_outline_color", Color.BLACK)
		n.add_theme_constant_override("outline_size", 3)
		n.position = Vector2(8, 5)
		ico.add_child(n)
		caja.add_child(ico)
		ico.pivot_offset = Vector2(7, 7)
		ico.scale = Vector2(1.6, 1.6)
		create_tween().tween_property(ico, "scale", Vector2.ONE, 0.2)

func mensaje(texto: String) -> void:
	_texto_mensaje.text = texto

func cartel(texto: String) -> void:
	_cartel.text = texto
	_cartel.show()

func ocultar_cartel() -> void:
	_cartel.hide()

func turno(es_jugador: bool) -> void:
	if _tween_turno:
		_tween_turno.kill()
	_turno_texto.text = "Tu turno" if es_jugador else "Turno enemigo"
	_turno_texto.add_theme_color_override("font_color", TINTA if es_jugador else ROJO)
	_turno_barra.add_theme_stylebox_override("fill", _caja(SELLO if es_jugador else ROJO, Color(0, 0, 0, 0), 0))
	_turno_barra.value = 1.0

# Al terminar el combate el cartel de turno muestra el resultado.
func resultado(texto: String, gano: bool) -> void:
	if _tween_turno:
		_tween_turno.kill()
	_turno_texto.text = texto
	_turno_texto.add_theme_color_override("font_color", SELLO if gano else ROJO)
	_turno_barra.value = 0.0

func ventana(duracion: float) -> void:
	if _tween_turno:
		_tween_turno.kill()
	_turno_barra.value = 1.0
	_tween_turno = create_tween()
	_tween_turno.tween_property(_turno_barra, "value", 0.0, duracion)

func habilidades(enfriamientos: Array, maximos: Array, habilitadas: bool) -> void:
	for i in _ranuras.size():
		var r: Dictionary = _ranuras[i]
		var resto: float = enfriamientos[i]
		var frac := clampf(resto / maxf(maximos[i], 0.01), 0.0, 1.0)
		var b: TextureButton = r["boton"]
		r["velo"].position = Vector2.ZERO
		r["velo"].size = Vector2(b.size.x, b.size.y * frac)
		r["numero"].text = str(ceili(resto)) if resto > 0.0 else ""
		b.disabled = resto > 0.0 or not habilitadas
		b.modulate = Color.WHITE if habilitadas else Color(0.6, 0.6, 0.6)

func boton(i: int) -> TextureButton:
	return _ranuras[i]["boton"]

# ------------------------------------------------------------------ posesión
# Con "kit" muestra las habilidades del cuerpo antes de decidir.
func preguntar_posesion(nombre_enemigo: String, kit: Dictionary = {}) -> bool:
	var v := _libro("¿Poseer el cuerpo?")
	var t := _label("El cuerpo de %s quedó sin alma. Podés tomarlo y pelear con sus habilidades; tu cuerpo actual quedará tirado." % nombre_enemigo, f_semi, 10, TINTA)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size = Vector2(280, 0)
	v.add_child(t)
	if not kit.is_empty():
		var sub := _label("SUS HABILIDADES", f_negrita, 10, ROJO)
		v.add_child(sub)
		_filas_habilidades(v, kit)
	var botones := HBoxContainer.new()
	botones.add_theme_constant_override("separation", 8)
	var si := _boton_libro("POSEER")
	var no := _boton_libro("DEJARLO")
	for b in [si, no]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		botones.add_child(b)
	v.add_child(botones)
	si.pressed.connect(func(): _respuesta.emit(true))
	no.pressed.connect(func(): _respuesta.emit(false))
	si.grab_focus()
	var eleccion: bool = await _respuesta
	_cerrar_libro()
	return eleccion

func presentar_habilidades(kit: Dictionary) -> void:
	var v := _libro("Nuevas habilidades")
	var sub := _label("Ahora sos " + kit["nombre"] + ".", f_semi, 10, TINTA)
	v.add_child(sub)
	_filas_habilidades(v, kit)
	var seguir := _boton_libro("CONTINUAR")
	v.add_child(seguir)
	seguir.pressed.connect(func(): _respuesta.emit(true))
	seguir.grab_focus()
	await _respuesta
	_cerrar_libro()

func _filas_habilidades(v: VBoxContainer, kit: Dictionary) -> void:
	for i in kit["habilidades"].size():
		var h: Dictionary = kit["habilidades"][i]
		var fila := HBoxContainer.new()
		fila.add_theme_constant_override("separation", 8)
		var icono := TextureRect.new()
		icono.texture = KitsCombate.icono(h)
		icono.custom_minimum_size = Vector2(30, 30)
		icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icono.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		fila.add_child(icono)
		var textos := VBoxContainer.new()
		textos.add_theme_constant_override("separation", 0)
		var n := _label("[%d] %s" % [i + 1, h["nombre"].to_upper()], f_negrita, 10, ROJO)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		textos.add_child(n)
		var d := _label(h["desc"], f_semi, 10, TINTA)
		d.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.custom_minimum_size = Vector2(240, 0)
		textos.add_child(d)
		fila.add_child(textos)
		v.add_child(fila)

func _libro(titulo: String) -> VBoxContainer:
	_velo_modal = ColorRect.new()
	_velo_modal.color = Color(0.03, 0.02, 0.05, 0.55)
	_velo_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_velo_modal)
	var tapa := PanelContainer.new()
	tapa.add_theme_stylebox_override("panel", _caja(CUERO, CUERO_OSCURO, 3, 8, 8, 4))
	tapa.set_anchors_preset(Control.PRESET_CENTER)
	tapa.grow_horizontal = Control.GROW_DIRECTION_BOTH
	tapa.grow_vertical = Control.GROW_DIRECTION_BOTH
	_velo_modal.add_child(tapa)
	var hoja := PanelContainer.new()
	hoja.add_theme_stylebox_override("panel", _caja(PERGAMINO, BORDE_PERGAMINO, 2, 12, 10))
	tapa.add_child(hoja)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 7)
	hoja.add_child(v)
	var t := _label(titulo, f_titulo, 30, TINTA)
	t.add_theme_color_override("font_shadow_color", Color("c9a969"))
	t.add_theme_constant_override("shadow_offset_x", 2)
	t.add_theme_constant_override("shadow_offset_y", 2)
	v.add_child(t)
	return v

func _cerrar_libro() -> void:
	if _velo_modal:
		_velo_modal.queue_free()
		_velo_modal = null

func _boton_libro(texto: String) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(0, 22)
	b.add_theme_font_override("font", f_negrita)
	b.add_theme_font_size_override("font_size", 10)
	b.add_theme_stylebox_override("normal", _caja(Color("ecdfc0"), MARCO, 2, 10, 3, 2))
	var sel := _caja(SELLO, MARCO, 2, 10, 3, 2)
	for e in ["hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(e, sel)
	b.add_theme_color_override("font_color", TINTA)
	for c in ["font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(c, Color("f7ecd2"))
	b.mouse_entered.connect(b.grab_focus)
	return b

# ------------------------------------------------------------------ helpers
func _label(texto: String, fuente: Font, tam: int, color: Color) -> Label:
	var l := Label.new()
	l.text = texto
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font", fuente)
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	return l

func _caja(fondo: Color, borde: Color, ancho: int, mh := 0, mv := 0, abajo_extra := 0) -> StyleBoxFlat:
	var c := StyleBoxFlat.new()
	c.bg_color = fondo
	c.border_color = borde
	c.set_border_width_all(ancho)
	c.border_width_bottom = ancho + abajo_extra
	c.content_margin_left = mh
	c.content_margin_right = mh
	c.content_margin_top = mv
	c.content_margin_bottom = mv
	return c
