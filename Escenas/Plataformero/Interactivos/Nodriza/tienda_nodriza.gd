extends CanvasLayer

# La Nodriza (sala secreta 4): por esquirlas te deja repartir de nuevo los niveles
# que subiste en la lámpara. Su única oferta es la Metamorfosis: cada estadística
# vuelve a 1 y los puntos que tenías arriba de 1 se reparten como quieras (A/D o
# ENTER sobre cada fila). Se paga al confirmar; ESC antes de eso no cobra nada.
# Las veces quedan en EstadoJuego.flags["metamorfosis"]: más de una le quita el
# final bueno al Señor de las Tinieblas (jefe_tinieblas.gd).

const E := preload("res://Escenas/Menus/Comun/estilo_menu.gd")
const LAMPARA := preload("res://Escenas/Hud y Menus/MenuLampara/lampara_menu.gd")
const PRECIO := 60
const FLAG := "metamorfosis"

var jugador: Node = null
var _reparto := {}         # stat -> valor elegido
var _libres := 0

@onready var _esquirlas: Label = %Esquirlas
@onready var _dialogo: Label = %Dialogo
@onready var _desc: Label = %Desc
@onready var _metamorfosis: Button = %Metamorfosis
@onready var _panel_reparto: VBoxContainer = %Reparto

func _ready() -> void:
	get_tree().paused = true
	EstadoJuego.pausar_musica(true)
	_metamorfosis.pressed.connect(_empezar)
	_metamorfosis.focus_entered.connect(_al_enfocar.bind(_metamorfosis))
	_metamorfosis.focus_exited.connect(_pintar.bind(_metamorfosis, false))
	for stat in LAMPARA.STATS:
		var b: Button = _panel_reparto.get_node(stat)
		E.hacer_giratorio(b, _mover.bind(stat))
		b.focus_entered.connect(_al_enfocar.bind(b))
		b.focus_exited.connect(_pintar.bind(b, false))
		b.mouse_entered.connect(b.grab_focus)
	%Confirmar.pressed.connect(_confirmar)
	%Irse.pressed.connect(_cerrar)
	for b in [_metamorfosis, %Confirmar, %Irse]:
		b.mouse_entered.connect(b.grab_focus)
	_dialogo.text = _saludo()
	_refrescar()
	_metamorfosis.grab_focus.call_deferred()

static func veces() -> int:
	return int(EstadoJuego.flags.get(FLAG, 0))

func precio() -> int:
	return maxi(1, roundi(PRECIO * EstadoJuego.descuento_carisma()))

func _puntos_comprados() -> int:
	var total := 0
	for stat in LAMPARA.STATS:
		total += int(jugador.get(stat)) - 1
	return total

func _saludo() -> String:
	if veces() >= 1:
		return "Otra vez vos... Cada piel nueva deja una cicatriz. Una más y tu alma ya no vuelve a ser la misma."
	return "Mis crías duermen. No hagas ruido. ¿Querés cambiar de piel? Yo sé tejer almas."

func _refrescar() -> void:
	var esquirlas: int = jugador.esquirlas_alma if jugador else 0
	_esquirlas.text = "Tus esquirlas: %d" % esquirlas
	_metamorfosis.get_node("Fila/Derecha").text = "%d ESQ." % precio()
	_metamorfosis.modulate.a = 1.0 if esquirlas >= precio() else 0.65
	_pintar(_metamorfosis, _metamorfosis.has_focus())
	if _panel_reparto.visible:
		%Libres.text = "Puntos sin repartir: %d" % _libres
		for stat in LAMPARA.STATS:
			var b: Button = _panel_reparto.get_node(stat)
			b.get_node("Fila/Derecha").text = "<  %d  >" % _reparto[stat]
			_pintar(b, b.has_focus())
		%Confirmar.text = "CAMBIAR DE PIEL (%d ESQ.)" % precio()
		%Confirmar.modulate.a = 1.0 if _libres == 0 else 0.65

func _pintar(b: Button, foco: bool) -> void:
	var color := E.CREMA if foco else E.TINTA
	for l in [b.get_node("Fila/Nombre"), b.get_node("Fila/Derecha")]:
		l.add_theme_color_override("font_color", color)

func _al_enfocar(b: Button) -> void:
	_pintar(b, true)
	if b == _metamorfosis:
		_desc.text = "Todo lo que subiste en la lámpara vuelve a 1 y repartís esos puntos de nuevo. Se paga al terminar."
	else:
		_desc.text = "%s: A/D para sacar o poner un punto." % LAMPARA.DATOS[b.name][0]

func _empezar() -> void:
	if _panel_reparto.visible or jugador == null:
		return
	if jugador.esquirlas_alma < precio():
		_dialogo.text = "Sin esquirlas no tejo nada."
		return
	_libres = _puntos_comprados()
	if _libres == 0:
		_dialogo.text = "No hay nada que desarmar en vos. Volvé cuando la lámpara te haya cambiado."
		return
	for stat in LAMPARA.STATS:
		_reparto[stat] = 1
	_panel_reparto.visible = true
	_metamorfosis.visible = false
	%TituloOferta.text = "METAMORFOSIS"
	_dialogo.text = "Quieto... así. Ahora decime qué querés ser." if veces() == 0 \
		else "Si te cambio otra vez, algo de vos se queda en mi tela para siempre. ¿Seguro?"
	_refrescar()
	_panel_reparto.get_node(LAMPARA.STATS[0]).grab_focus.call_deferred()

func _mover(paso: int, stat: String) -> void:
	var nuevo: int = _reparto[stat] + paso
	if nuevo < 1 or nuevo > LAMPARA.VALOR_MAXIMO or (paso > 0 and _libres == 0):
		return
	_reparto[stat] = nuevo
	_libres -= paso
	_refrescar()

func _confirmar() -> void:
	if _libres > 0:
		_dialogo.text = "Te faltan %d puntos. No te dejo a medio tejer." % _libres
		return
	if jugador.esquirlas_alma < precio():
		_dialogo.text = "Sin esquirlas no tejo nada."
		return
	jugador.esquirlas_alma -= precio()
	for stat in LAMPARA.STATS:
		jugador.set(stat, _reparto[stat])
	jugador.recalcular_stats()
	jugador.notificar_inventario_hud()
	EstadoJuego.sumar_flag(FLAG, 1)
	$Sonido.play()
	_salir_del_reparto("Listo. Piel nueva. No la estrenes muriendo." if veces() == 1
		else "Listo... pero esta vez guardé un hilo de tu alma. Ya no sos tan puro.")

func _salir_del_reparto(dicho: String) -> void:
	_panel_reparto.visible = false
	_metamorfosis.visible = true
	%TituloOferta.text = "LO QUE OFRECE"
	_dialogo.text = dicho
	_refrescar()
	_metamorfosis.grab_focus.call_deferred()

func _cerrar() -> void:
	get_tree().paused = false
	EstadoJuego.pausar_musica(false)
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pausa"):
		get_viewport().set_input_as_handled()
		if _panel_reparto.visible:
			_salir_del_reparto("Como quieras. La tela espera.")   # sin pagar: todo queda como estaba
		else:
			_cerrar()
	else:
		E.navegar_con_wasd(event, get_viewport())
