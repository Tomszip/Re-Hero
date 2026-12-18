class_name Tutorial
extends Node

# Tutorial del plataformero (Pantalla 1). Arranca sólo en una partida nueva, al terminar la
# introducción (EstadoJuego.tutorial_pendiente), con un cartel para hacerlo o saltearlo.
#
# 1) Pasos guiados, en orden: moverse, atacar (romper la urna), saltar (a la cornisa de la
#    trampa) y cubrirse (del dardo de la placa). En cada uno el juego se congela, aparece el
#    cartel arriba del caballero y sólo responde la tecla del paso; al apretarla sigue el juego
#    y hay que hacer la acción. Las teclas de los pasos siguientes están bloqueadas
#    (se sacan del InputMap y se devuelven al terminar).
# 2) Después, carteles sueltos la PRIMERA vez que te acercás a algo (lámpara, llave, puerta,
#    cofre, palanca, escalera, caja, pinchos, telaraña) o que pasa algo (primera esquirla,
#    primer daño -> curarse, primer objeto -> inventario). Lo visto se anota en
#    EstadoJuego.flags ("tuto_<id>"), así que se guarda con la partida.
#
# main.gd llama a Tutorial.arrancar(self) cuando el mundo está listo.

const FLAG_ACTIVO := "tutorial_activo"     # eligió hacer el tutorial: siguen los carteles sueltos
const DISTANCIA_PISTA := 56.0              # px: qué tan cerca hay que pasar para que salte un cartel
const RESPIRO_ENTRE_PISTAS := 2.0          # s de juego entre un cartel suelto y el siguiente

# Acciones que se bloquean durante los pasos guiados (las que todavía no se enseñaron).
const BLOQUEABLES := ["izquierda", "derecha", "arriba", "abajo", "saltar", "ataque", "bloqueo",
	"interactuar", "curarse", "inventario"]

# Carteles sueltos: id -> [título, acciones a mostrar, texto]. Las acciones se muestran con la tecla asignada.
const PISTAS := {
	"lampara": ["LA LÁMPARA", ["interactuar"], "Parate al lado y apretá %s para descansar: con esquirlas subís tus estadísticas. Si caés, volvés a la última lámpara."],
	"esquirla": ["ESQUIRLAS DE ALMA", [], "Las sueltan las cosas rotas y los enemigos. Las ves arriba a la derecha y se gastan en la lámpara, el herrero y el puesto de Slix."],
	"llave": ["UNA LLAVE", [], "Las llaves se juntan pasando por encima y abren puertas y cofres. Las tuyas se ven arriba a la derecha."],
	"puerta": ["PUERTA CERRADA", ["interactuar"], "Con una llave, parate frente a la puerta y apretá %s para abrirla."],
	"cofre": ["UN COFRE", ["interactuar"], "También se abre con una llave: parate al lado y apretá %s."],
	"palanca": ["UNA PALANCA", ["interactuar"], "Apretá %s al lado para moverla: abre pasajes."],
	"escalera": ["ESCALERA", ["arriba", "abajo"], "Parate delante y usá %s y %s para subir y bajar."],
	"caja": ["CAJAS", ["ataque"], "Se rompen con la espada (%s), como las urnas, y a veces sueltan esquirlas."],
	"pinchos": ["PINCHOS OCULTOS", ["saltar"], "Salen al pisar esa placa de piedra y te lastiman. Pasá saltando (%s)."],
	"telarana": ["TELARAÑA", ["ataque"], "Te frena y te envenena. Cortala con dos espadazos (%s)."],
	"curarse": ["CURARSE", ["curarse"], "Te lastimaron. Quedate quieto en el piso y mantené %s: cada 3 segundos recuperás vida."],
	"inventario": ["INVENTARIO", ["inventario"], "Conseguiste un objeto. Apretá %s para ver tu inventario y tomar pociones."],
}
# Qué carteles salen al acercarse a un nodo: palabra en la ruta de su escena o script -> id.
const PISTA_POR_RUTA := {
	"lampara": "lampara", "llave": "llave", "puerta": "puerta", "cofre": "cofre", "palanca": "palanca",
	"escalera": "escalera", "caja.tscn": "caja", "pinchos": "pinchos", "telarana_zona": "telarana",
}

var main: Node = null
var jugador: Node = null
var cartel: CartelTutorial
var _eventos_guardados := {}      # acción -> eventos originales (para devolverlos)
var _esperando := ""              # acción que destraba el congelado ("*" = cualquier tecla)
var _guiado := false
var _candidatos: Array = []       # [nodo, id de pista]
var _tiempo_revision := 0.0
var _tiempo_busqueda := 0.0

signal _tecla_apretada

static func arrancar(mundo: Node) -> void:
	var nuevo := EstadoJuego.tutorial_pendiente
	EstadoJuego.tutorial_pendiente = false
	if not nuevo and not EstadoJuego.flags.get(FLAG_ACTIVO, false):
		return
	var t := Tutorial.new()
	t.name = "Tutorial"
	t.main = mundo
	mundo.add_child(t)
	if nuevo:
		t._ofrecer.call_deferred()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	jugador = main.jugador
	cartel = CartelTutorial.new()
	add_child(cartel)
	cartel.ocultar()
	_buscar_candidatos()
	tree_exiting.connect(_devolver_teclas)

# ------------------------------------------------------------------ entrada
func _input(event: InputEvent) -> void:
	if _esperando == "" or not get_tree().paused:
		return
	var vale := false
	if _esperando == "*":
		vale = (event is InputEventKey and event.pressed and not event.echo) or (event is InputEventMouseButton and event.pressed)
	else:
		for a in _esperando.split("|"):
			if event.is_action_pressed(a):
				vale = true
	if vale:
		_esperando = ""
		get_viewport().set_input_as_handled()
		_tecla_apretada.emit()

# Congela el juego con el cartel hasta que se apriete "accion" ("*" = cualquier tecla).
# "evitar" = zonas del mapa (en coordenadas del mundo) que el cartel no debe tapar.
func _congelar(titulo: String, acciones: Array, texto: String, accion: String, evitar: Array = []) -> void:
	var teclas: Array = []
	for a in acciones:
		teclas.append(_tecla(a))
	var pie := "APRETÁ CUALQUIER TECLA PARA SEGUIR" if accion == "*" else "APRETÁ %s PARA SEGUIR" % " O ".join(teclas)
	get_tree().paused = true
	cartel.mostrar(titulo, teclas, texto, pie, _rect_jugador(), evitar.map(_a_pantalla_rect))
	await get_tree().create_timer(0.35, true, false, true).timeout   # que no se saltee con la tecla que veníamos apretando
	_esperando = accion
	await _tecla_apretada
	cartel.ocultar()
	get_tree().paused = false
	_tiempo_revision = RESPIRO_ENTRE_PISTAS

func _tecla(accion: String) -> String:
	return EstadoJuego.nombre_tecla(EstadoJuego.tecla_de(accion))

# ------------------------------------------------------------------ hacer o saltear
func _ofrecer() -> void:
	await get_tree().create_timer(EstadoJuego.DURACION_FUNDIDO + 0.3).timeout
	if not is_instance_valid(jugador):
		return
	get_tree().paused = true
	var capa := CanvasLayer.new()
	capa.layer = 56
	add_child(capa)
	var v := CartelTutorial.E.tomo(capa, 260)
	v.add_child(CartelTutorial.E.titulo("PRIMEROS PASOS", 26))
	var d := CartelTutorial.E.etiqueta("¿Querés aprender a moverte, pelear y abrirte paso por la Necrópolis?", 9)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(d)
	v.add_child(CartelTutorial.E.separador())
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 8)
	v.add_child(fila)
	var si := CartelTutorial.E.boton("HACER EL TUTORIAL")
	var no := CartelTutorial.E.boton("SALTEARLO")
	for b in [si, no]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fila.add_child(b)
	si.focus_neighbor_right = no.get_path()
	no.focus_neighbor_left = si.get_path()
	si.grab_focus()
	var eleccion := [false]
	si.pressed.connect(func(): eleccion[0] = true; _tecla_apretada.emit())
	no.pressed.connect(func(): _tecla_apretada.emit())
	await _tecla_apretada
	capa.queue_free()
	get_tree().paused = false
	if not eleccion[0]:
		EstadoJuego.flags[FLAG_ACTIVO] = false
		queue_free()
		return
	EstadoJuego.flags[FLAG_ACTIVO] = true
	_pasos_guiados()

# ------------------------------------------------------------------ pasos guiados
func _pasos_guiados() -> void:
	_guiado = true
	_bloquear_menos([])
	var p1: Node = main.region.get_node_or_null("Pantalla1")

	# 1) Moverse
	_bloquear_menos(["izquierda", "derecha"])
	await _congelar("MOVERSE", ["izquierda", "derecha"], "Caminá hacia los costados.", "izquierda|derecha")
	# Cuenta lo caminado para cualquier lado (la urna está pegada a la derecha y frena enseguida).
	var caminado := 0.0
	var antes: float = jugador.global_position.x
	var apretando := 0.0
	while is_instance_valid(jugador) and caminado < 24.0 and apretando < 0.6:
		await get_tree().process_frame
		caminado += absf(jugador.global_position.x - antes)
		antes = jugador.global_position.x
		if Input.get_axis("izquierda", "derecha") != 0.0:
			apretando += get_process_delta_time()

	# 2) Atacar: la urna más cercana
	var urna := _mas_cercano(p1, "urna")
	_bloquear_menos(["izquierda", "derecha", "ataque"])
	await _congelar("ATACAR", ["ataque"], "Rompé la urna con la espada. Las cosas rotas sueltan esquirlas.", "ataque", [_rect_nodo(urna)])
	while is_instance_valid(urna) and not urna.is_queued_for_deletion():
		await get_tree().process_frame

	# 3) Saltar a la cornisa de la trampa (la de la placa)
	var placa := _mas_cercano(p1, "placa")
	_bloquear_menos(["izquierda", "derecha", "ataque", "saltar", "arriba"])
	# Que no tape el camino: la escalera de piedra (a la derecha) y la cornisa de la placa.
	var camino: Array = []
	if placa:
		camino.append(Rect2(placa.global_position + Vector2(-80, -24), Vector2(220, 100)))
	await _congelar("SALTAR", ["saltar"], "Subí por la escalera de piedra y saltá a la cornisa. Si mantenés la tecla, saltás más alto.", "saltar", camino)
	while is_instance_valid(jugador) and not (jugador.is_on_floor() and placa and jugador.global_position.y < placa.global_position.y + 20.0 and jugador.global_position.x < placa.global_position.x + 24.0):
		await get_tree().process_frame

	# 4) Cubrirse del dardo
	_bloquear_menos(["izquierda", "derecha", "ataque", "saltar", "arriba", "abajo", "bloqueo"])
	var trampa := _mas_cercano(p1, "trampa")
	var linea_dardo: Array = []
	if trampa and placa:
		linea_dardo.append(Rect2(trampa.global_position + Vector2(0, -16), Vector2(placa.global_position.x - trampa.global_position.x + 16, 32)))
	var texto := "La placa dispara un dardo desde la pared. Mirá hacia ella y mantené %s. El escudo tiene 3 usos y se recarga solo." % _tecla("bloqueo")
	await _congelar("CUBRIRSE", ["bloqueo"], texto, "bloqueo", linea_dardo)
	while true:
		var r: String = await _esperar_dardo()
		if r == "bloqueo":
			break
		await _congelar("¡TE DIO!", ["bloqueo"], "Bajate de la placa y volvé a pisarla mirando hacia la pared, con %s apretada." % _tecla("bloqueo"), "bloqueo")

	_devolver_teclas()
	_guiado = false
	await _congelar("¡BIEN HECHO!", [], "Ya sabés lo básico. Seguí explorando: te vamos a avisar cuando encuentres algo nuevo.", "*")

# Espera a que el dardo te pegue o a que lo bloquees.
func _esperar_dardo() -> String:
	var resultado := [""]
	var vida_antes: int = jugador.hp_actual
	var al_bloquear := func(_u): resultado[0] = "bloqueo"
	jugador.escudo_cambiado.connect(al_bloquear)
	while resultado[0] == "" and is_instance_valid(jugador):
		if jugador.hp_actual < vida_antes:
			resultado[0] = "danio"
		await get_tree().process_frame
	if is_instance_valid(jugador):
		jugador.escudo_cambiado.disconnect(al_bloquear)
	return resultado[0]

# ------------------------------------------------------------------ carteles sueltos
func _process(delta: float) -> void:
	if _guiado or get_tree().paused or _esperando != "" or not is_instance_valid(jugador):
		return
	if not EstadoJuego.flags.get(FLAG_ACTIVO, false) or EstadoJuego.en_combate():
		return
	_tiempo_revision -= delta
	if _tiempo_revision > 0.0:
		return
	_tiempo_revision = 0.2
	_tiempo_busqueda -= 0.2
	if _tiempo_busqueda <= 0.0:      # el mapa termina de armarse después del _ready y cambia al romper cosas
		_tiempo_busqueda = 3.0
		_buscar_candidatos()
	# Lo que pasa (no depende de dónde estés)
	if jugador.esquirlas_alma > 0 and _mostrar_pista("esquirla"):
		return
	if jugador.hp_actual < jugador.hp_maximo and _mostrar_pista("curarse"):
		return
	if _tiene_objetos() and _mostrar_pista("inventario"):
		return
	if jugador.llaves > 0 and _mostrar_pista("llave"):
		return
	# Lo que está cerca
	for c in _candidatos:
		var n: Node2D = c[0]
		if not is_instance_valid(n) or not n.is_visible_in_tree() or _ya_visto(c[1]):
			continue
		if c[1] == "llave" and _tapada_por_caja(n):
			continue      # las llaves escondidas detrás de cajas no se delatan
		if n.global_position.distance_to(jugador.global_position) < DISTANCIA_PISTA:
			if _mostrar_pista(c[1], [_rect_nodo(n)]):
				return

func _mostrar_pista(id: String, evitar: Array = []) -> bool:
	if _ya_visto(id):
		return false
	EstadoJuego.flags["tuto_" + id] = true
	var p: Array = PISTAS[id]
	var teclas: Array = p[1]
	var texto: String = p[2]
	if texto.contains("%s"):
		var nombres: Array = teclas.map(func(a): return _tecla(a))
		texto = texto % nombres
	_congelar(p[0], teclas, texto, "*", evitar)
	return true

func _tapada_por_caja(llave: Node2D) -> bool:
	for c in _candidatos:
		if c[1] == "caja" and is_instance_valid(c[0]) and (c[0] as Node2D).global_position.distance_to(llave.global_position) < 20.0:
			return true
	return false

func _ya_visto(id: String) -> bool:
	return EstadoJuego.flags.get("tuto_" + id, false)

func _tiene_objetos() -> bool:
	for k in EstadoJuego.inventario:
		if int(EstadoJuego.inventario[k]) > 0:
			return true
	return false

func _buscar_candidatos() -> void:
	_candidatos.clear()
	for n in main.region.find_children("*", "Node2D", true, false):
		var ruta: String = n.scene_file_path
		if ruta == "" and n.get_script():
			ruta = n.get_script().resource_path
		if ruta == "":
			continue
		for clave in PISTA_POR_RUTA:
			if ruta.get_file().contains(clave):
				_candidatos.append([n, PISTA_POR_RUTA[clave]])
				break

# ------------------------------------------------------------------ teclas
# Deja en el InputMap sólo las acciones permitidas (de las bloqueables).
func _bloquear_menos(permitidas: Array) -> void:
	for a in BLOQUEABLES:
		if not InputMap.has_action(a):
			continue
		if not _eventos_guardados.has(a):
			_eventos_guardados[a] = InputMap.action_get_events(a)
		InputMap.action_erase_events(a)
		if a in permitidas:
			for e in _eventos_guardados[a]:
				InputMap.action_add_event(a, e)

func _devolver_teclas() -> void:
	for a in _eventos_guardados:
		InputMap.action_erase_events(a)
		for e in _eventos_guardados[a]:
			InputMap.action_add_event(a, e)
	_eventos_guardados.clear()

# ------------------------------------------------------------------ ubicación en pantalla
func _escala() -> Vector2:
	return get_viewport().get_canvas_transform().get_scale()

func _a_pantalla(p: Vector2) -> Vector2:
	return get_viewport().get_canvas_transform() * p

func _rect_jugador() -> Rect2:
	# El caballero mide ~24 px de alto con los pies en +12 del origen.
	return _a_pantalla_rect(Rect2(jugador.global_position + Vector2(-10, -14), Vector2(20, 26)))

func _a_pantalla_rect(r: Rect2) -> Rect2:
	return Rect2(_a_pantalla(r.position), r.size * _escala())

# Zona (del mundo) alrededor de un objeto, para no taparlo.
func _rect_nodo(n: Node) -> Rect2:
	if n == null or not (n is Node2D):
		return Rect2()
	return Rect2(n.global_position - Vector2(16, 20), Vector2(32, 32))

func _mas_cercano(raiz: Node, palabra: String) -> Node2D:
	if raiz == null:
		return null
	var mejor: Node2D = null
	for n in raiz.find_children("*", "Node2D", true, false):
		var ruta: String = n.scene_file_path
		if ruta == "" and n.get_script():
			ruta = n.get_script().resource_path
		if ruta.get_file().contains(palabra):
			if mejor == null or n.global_position.distance_to(jugador.global_position) < mejor.global_position.distance_to(jugador.global_position):
				mejor = n
	return mejor
