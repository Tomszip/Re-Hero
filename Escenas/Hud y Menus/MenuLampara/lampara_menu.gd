extends CanvasLayer

# Menú de la lámpara: al descansar se suben las estadísticas con esquirlas.
# Se arma al abrir (abrir(jugador), lo llama lampara.gd) y se borra al cerrar.
# El precio sale del valor actual (así no se pierde al cargar partida).

const E := preload("res://Escenas/Menus/Comun/estilo_menu.gd")
const C := preload("res://Escenas/Hud y Menus/mejora_comun.gd")
const SONIDO := preload("res://Audio/Esencia.wav")

@export var control_hud: Control

const VALOR_MAXIMO := 10
const PRECIO_BASE := 10
const STATS := ["constitucion", "resistencia", "fuerza", "agilidad", "percepcion", "inteligencia", "suerte", "carisma"]
const DATOS := {
	"constitucion": {"nombre": "Constitución", "color": Color("b8322a")},
	"resistencia":  {"nombre": "Resistencia",  "color": Color("8a7a5c")},
	"fuerza":       {"nombre": "Fuerza",       "color": Color("c2621d")},
	"agilidad":     {"nombre": "Agilidad",     "color": Color("5f9a3a")},
	"percepcion":   {"nombre": "Percepción",   "color": Color("3b7f8f")},
	"inteligencia": {"nombre": "Inteligencia", "color": Color("4b5fb0")},
	"suerte":       {"nombre": "Suerte",       "color": Color("c9a227")},
	"carisma":      {"nombre": "Carisma",      "color": Color("a3477f")},
}

var jugador_actual: CharacterBody2D = null
var _filas := {}
var _llamas: Array = []
var _esquirlas: Label
var _desc: Label
var _abierto := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 60
	add_to_group("menu_subida_nivel")

func abrir(jugador: CharacterBody2D) -> void:
	if _abierto:
		return
	_abierto = true
	jugador_actual = jugador
	get_tree().paused = true
	if control_hud:
		control_hud.visible = false
	_construir()
	C.animar_apertura(self)

func cerrar() -> void:
	if not _abierto:
		return
	_abierto = false
	C.animar_cierre(self, func():
		for hijo in get_children():
			hijo.queue_free()
		_filas.clear()
		_llamas.clear()
		get_tree().paused = false
		jugador_actual = null
		if control_hud:
			control_hud.visible = true)

func _construir() -> void:
	var v := E.tomo(self, 380)
	v.add_theme_constant_override("separation", 3)
	var cabeza := HBoxContainer.new()
	cabeza.alignment = BoxContainer.ALIGNMENT_CENTER
	cabeza.add_theme_constant_override("separation", 10)
	v.add_child(cabeza)
	for i in 3:
		if i == 1:
			cabeza.add_child(E.titulo("LA LÁMPARA"))
		else:
			var llama := C.Llama.new()
			cabeza.add_child(llama)
			_llamas.append(llama)
	var dicho := E.etiqueta("Descansás junto a la llama. Tu espíritu se fortalece.", 8, E.TINTA_SUAVE)
	dicho.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(dicho)
	_esquirlas = E.etiqueta("", 9, E.TINTA, E.FUENTE_NEGRITA)
	_esquirlas.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_esquirlas)
	v.add_child(E.separador())

	for stat in STATS:
		var b := C.fila_mejora(null, DATOS[stat].nombre, VALOR_MAXIMO, DATOS[stat].color)
		b.custom_minimum_size.y = 21
		b.focus_entered.connect(_mostrar_desc.bind(stat))
		b.mouse_entered.connect(_mostrar_desc.bind(stat))
		b.pressed.connect(_subir.bind(stat))
		v.add_child(b)
		_filas[stat] = b

	var caja_desc := PanelContainer.new()
	caja_desc.add_theme_stylebox_override("panel", E.caja(Color("e3cf9f"), E.BORDE_HOJA, 1, 6, 4))
	caja_desc.custom_minimum_size = Vector2(0, 30)
	v.add_child(caja_desc)
	_desc = E.etiqueta("", 8)
	_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caja_desc.add_child(_desc)
	var volver := E.boton("LEVANTARSE")
	volver.pressed.connect(cerrar)
	v.add_child(volver)
	var ayuda := E.etiqueta("W / S: ELEGIR    ENTER: SUBIR    ESC: SALIR", 8, E.TINTA_SUAVE)
	ayuda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(ayuda)

	_refrescar()
	_filas[STATS[0]].grab_focus.call_deferred()

func precio(stat: String) -> int:
	return roundi(PRECIO_BASE * pow(1.5, int(jugador_actual.get(stat)) - 1))

func _refrescar() -> void:
	if jugador_actual == null:
		return
	_esquirlas.text = "Tus esquirlas: %d" % jugador_actual.esquirlas_alma
	for stat in _filas:
		var valor: int = jugador_actual.get(stat)
		C.actualizar_fila(_filas[stat], valor, precio(stat),
			jugador_actual.esquirlas_alma >= precio(stat), valor >= VALOR_MAXIMO)

static func _pct(x: float) -> String:
	return ("%.1f" % x).trim_suffix(".0").replace(".", ",") + "%"

# Qué hace la estadística con el valor "v" (para mostrar "ahora → después").
func _efecto(stat: String, v: int) -> String:
	match stat:
		"constitucion": return str(90 + v * 10)
		"resistencia": return _pct(jugador_actual.bonus_armadura * (1.0 + v * 0.10))
		"fuerza": return "+" + _pct(v * 10.0)
		"agilidad": return "+" + _pct((v - 1) * 3.0)
		"percepcion": return _pct((v - 1) * 3.0)
		"inteligencia": return "+" + _pct((v - 1) * 5.0)
		"suerte": return "+" + _pct(v * 2.5)
		"carisma": return "-" + _pct((v - 1) * 2.0)
	return ""

const QUE_HACE := {
	"constitucion": "Vida máxima",
	"resistencia": "Daño que frena tu armadura",
	"fuerza": "Daño de tus golpes en combate",
	"agilidad": "Velocidad al caminar",
	"percepcion": "Chance de hallar una poción al romper urnas, cajas y paredes",
	"inteligencia": "Daño de los pergaminos",
	"suerte": "Esquirlas extra al recogerlas",
	"carisma": "Precios de Slix y del herrero",
}

func _mostrar_desc(stat: String) -> void:
	if jugador_actual == null:
		return
	var v: int = jugador_actual.get(stat)
	var texto: String = "%s: %s" % [QUE_HACE[stat], _efecto(stat, v)]
	if v < VALOR_MAXIMO:
		texto += "  →  %s" % _efecto(stat, v + 1)
	else:
		texto += ".  Al máximo."
	if stat == "resistencia" and jugador_actual.bonus_armadura == 0:
		texto += "  (Necesitás armadura del herrero.)"
	_desc.text = texto

func _subir(stat: String) -> void:
	if jugador_actual == null:
		return
	var b: Button = _filas[stat]
	var valor: int = jugador_actual.get(stat)
	var costo := precio(stat)
	if valor >= VALOR_MAXIMO or jugador_actual.esquirlas_alma < costo:
		_sacudir(b)
		return
	jugador_actual.esquirlas_alma -= costo
	jugador_actual.set(stat, valor + 1)
	jugador_actual.recalcular_stats()
	jugador_actual.notificar_inventario_hud()
	_refrescar()
	_mostrar_desc(stat)
	# La llama se aviva, la fila brilla y el punto nuevo salta.
	for llama in _llamas:
		llama.avivar = 1.0
	var raiz: Control = get_child(0)
	var origen := b.global_position - raiz.global_position + Vector2(b.size.x * 0.55, b.size.y * 0.5)
	C.chispas(raiz, origen, [Color("ffe9a8"), Color("f2c14e"), DATOS[stat].color.lightened(0.3)], 10)
	C.destello(b, Color(1, 0.93, 0.7, 0.6))
	C.rebote_punto(b, valor + 1)
	C.sonar(self, SONIDO, 0.9 + valor * 0.04)

func _sacudir(b: Control) -> void:
	var x := b.position.x
	var t := b.create_tween()
	for d in [4, -4, 3, -2, 0]:
		t.tween_property(b, "position:x", x + d, 0.04)

func _unhandled_input(event: InputEvent) -> void:
	if not _abierto or not event.is_pressed() or event.is_echo():
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pausa") or event.is_action_pressed("interactuar"):
		get_viewport().set_input_as_handled()
		cerrar()
	else:
		E.navegar_con_wasd(event, get_viewport())
