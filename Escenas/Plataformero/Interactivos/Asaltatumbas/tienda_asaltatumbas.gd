extends CanvasLayer

# Tienda de la Asaltatumbas (sala secreta 3): llaves (sin límite), dónde están las otras salas
# secretas y lo que sabe de los cuatro enemigos de la cripta. Lo que se compra queda
# en EstadoJuego.flags ("asaltatumbas_<fila>") y se puede volver a leer.
# Las filas son botones de TiendaAsaltatumbas.tscn, con el nombre de su clave en INFO.

const PRECIO_LLAVE := 40
const PRECIO_SALA := 20
const PRECIO_DATO := 15
const E := preload("res://Escenas/Menus/Comun/estilo_menu.gd")

const SALAS := {
	"SalaDuende": "Debajo del herrero hay un duende escondido, sus precios son horribles pero vende cosas útiles.",
	"SalaTesoro": "En la sala a la derecha del herrero, en la cámara del tesoro.",
	"SalaCajas": "En donde está la lámpara del subsuelo, detrás de unas cajas.",
}
const DATOS := {
	"Zombi": "ZOMBI. 110 de vida, lento y terco. El Zarpazo envenena y hace sangrar, la Embestida aturde y el Mordisco lo cura: no le des respiro y guardá tu curación para después del Zarpazo. Le ganan los cuerpos sin carne: al Esqueleto y al Guerrero no les entra su veneno ni su sangrado, y al Guerrero ni la Embestida lo frena.",
	"Esqueleto": "ESQUELETO. Poca vida (90), pero pega rápido. Cuando baila entra en Frenesí y pega 40% más: cubrite. Después de las Espadas Cruzadas queda en Contraataque, así que ese turno no le pegues: curate o preparate. Veneno y sangrado no le hacen nada. Le ganan el Guerrero, que aguanta sus combos tras la coraza, y la Araña, que lo deja Vulnerable.",
	"Guerrero": "GUERRERO ESQUELETO. Una muralla: 130 de vida, 20% menos de daño y no le entran veneno, sangrado ni aturdimiento, no los gastes. Su Estocada te deja Débil. Cuando levanta el Muro de Hierro usá el turno para curarte o potenciarte. Vulnerable y Débil sí le entran. Le ganan el Esqueleto con su Frenesí y la Araña con su Telaraña.",
	"Arana": "ARAÑA DE LA CRIPTA. Frágil (85 de vida) pero letal: la Telaraña te envenena y te deja Vulnerable, y después los Colmillos pegan el doble. Cuando veas la tela, protegete o curate antes de la mordida. Con Sentido Arácnido se defiende perfecto a cada rato: esperá a que se le pase. Le ganan el Esqueleto y el Guerrero: sin carne, el veneno no les entra y los Colmillos nunca pegan doble.",
}
const PISTA_FINAL := "Una más, gratis: dicen que allá abajo hay algo que se viste con los cuerpos que robaste. Si es cierto, lo que te vendí te sirve dos veces."
const FRASES_COMPRA := [
	"Un placer hacer negocios con alguien que paga.",
	"Anotalo, que no lo repito.",
	"Esto no lo sabés por mí, ¿eh?",
]

var jugador: Node = null

@onready var _esquirlas: Label = %Esquirlas
@onready var _dialogo: Label = %Dialogo
@onready var _desc: Label = %Desc
@onready var _filas: VBoxContainer = $Centro/Tapa/Hoja/Contenido/Cuerpo/Der

func _ready() -> void:
	get_tree().paused = true
	EstadoJuego.pausar_musica(true)
	for b in _botones():
		b.pressed.connect(_comprar.bind(b.name))
		b.focus_entered.connect(_al_enfocar.bind(b))
		b.focus_exited.connect(_pintar.bind(b, false))
		b.mouse_entered.connect(b.grab_focus)
	%Irse.pressed.connect(_cerrar)
	%Irse.mouse_entered.connect(%Irse.grab_focus)
	_dialogo.text = _saludo()
	_refrescar()
	_filas.get_node("Llave").grab_focus.call_deferred()

func _botones() -> Array:
	return _filas.get_children().filter(func(n): return n is Button)

func _flag(fila: String) -> String:
	return "asaltatumbas_" + fila.to_lower()

func comprado(fila: String) -> bool:
	return int(EstadoJuego.flags.get(_flag(fila), 0)) > 0

func precio(fila: String) -> int:
	var base := PRECIO_LLAVE if fila == "Llave" else (PRECIO_SALA if SALAS.has(fila) else PRECIO_DATO)
	return maxi(1, roundi(base * EstadoJuego.descuento_carisma()))

func _saludo() -> String:
	if DATOS.keys().all(comprado):
		return "Volviste. Ya te conté todo lo que sé de la cripta... casi todo."
	return "Shh. ¿Otro saqueador? Tranquilo, acá se comercia: llaves, secretos, consejos. Todo tiene precio."

func _refrescar() -> void:
	var esquirlas: int = jugador.esquirlas_alma if jugador else 0
	_esquirlas.text = "Tus esquirlas: %d" % esquirlas
	for b in _botones():
		var fila: String = b.name
		var derecha: Label = b.get_node("Fila/Derecha")
		var leer := fila != "Llave" and comprado(fila)
		derecha.text = "LEER" if leer else "%d ESQ." % precio(fila)
		b.modulate.a = 1.0 if leer or esquirlas >= precio(fila) else 0.65
		_pintar(b, b.has_focus())

func _pintar(b: Button, foco: bool) -> void:
	var color := Color("f7ecd2") if foco else Color("3b2a1c")
	for l in [b.get_node("Fila/Nombre"), b.get_node("Fila/Derecha")]:
		l.add_theme_color_override("font_color", color)

func _al_enfocar(b: Button) -> void:
	_pintar(b, true)
	_desc.text = _texto(b.name)

func _texto(fila: String) -> String:
	if fila == "Llave":
		return "Abre una puerta o un cofre cerrados. Tengo todas las que quieras."
	if SALAS.has(fila):
		return SALAS[fila] if comprado(fila) else "Dónde está una de las otras salas secretas de la cripta."
	if comprado(fila):
		return DATOS[fila]
	return "Lo que sé de este bicho: debilidades, cómo pelearlo y qué cuerpos le ganan."

func _comprar(fila: String) -> void:
	if fila != "Llave" and comprado(fila):
		_desc.text = _texto(fila)
		_dialogo.text = "Ya te lo vendí. Leelo de nuevo, no cobro dos veces."
		return
	var costo := precio(fila)
	if jugador == null or jugador.esquirlas_alma < costo:
		_dialogo.text = "Sin esquirlas no hay secretos."
		return
	jugador.esquirlas_alma -= costo
	if fila == "Llave":
		jugador.llaves += 1
	jugador.notificar_inventario_hud()
	EstadoJuego.sumar_flag(_flag(fila), 1)
	_sonar()
	if DATOS.has(fila) and DATOS.keys().all(comprado):
		_dialogo.text = PISTA_FINAL
	else:
		_dialogo.text = FRASES_COMPRA.pick_random()
	_refrescar()
	_desc.text = _texto(fila)

func _sonar() -> void:
	$Sonido.play()

func _cerrar() -> void:
	get_tree().paused = false
	EstadoJuego.pausar_musica(false)
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pausa"):
		get_viewport().set_input_as_handled()
		_cerrar()
	else:
		E.navegar_con_wasd(event, get_viewport())
