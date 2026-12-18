class_name Tutorial
extends Node

# Tutorial del plataformero. Arranca en una partida nueva, al terminar la introducción
# (EstadoJuego.tutorial_pendiente), con un cartel para hacerlo o saltearlo (el único que pausa).
#
# Después el juego sigue libre: un cartel chico (cartel_tutorial.gd) va arriba de la cabeza
# del caballero y lo sigue. Cada cartel queda a la vista HASTA QUE SE CUMPLE SU PASO:
#   1. moverse (A/D) -> caminar           2. atacar (J) -> romper una urna o caja
#   3. esquirlas (flechas a la esquirla y al contador) -> juntar una y unos segundos
#   4. saltar (Espacio) -> saltar
# y, cuando pasa algo o te acercás a algo por primera vez:
#   llave (al juntar la primera, unos segundos después y con los pies en el piso; flecha al
#   contador), puerta (I) -> abrirla, placa con flecha (L) -> cubrirse o que te pegue,
#   curarse (K, primer daño) -> recuperar vida, primer enemigo -> que empiece el combate,
#   herrero / Slix / lámpara / cofre / palanca (I) -> hablarles o usarlos,
#   escalera, cajas, pinchos, telarañas, inventario.
# Si hay varios pendientes se muestra el más urgente (PRIORIDAD). Los carteles "de lugar"
# se guardan para después si te alejás sin cumplirlos.
# Lo cumplido se anota en EstadoJuego.flags ("tuto_<id>"), así sigue igual tras cargar
# la partida, morir o volver de un combate.
#
# main.gd llama a Tutorial.arrancar(self) cuando el mundo está listo.

const FLAG_ACTIVO := "tutorial_activo"    # eligió hacer el tutorial
const ESPERA_INICIAL := 2.0               # s antes del primer cartel (que no parpadee con el fundido)
const CERCA := 56.0                       # px para los carteles de lugar
const LEJOS := 130.0                      # px: alejarse más que esto guarda el cartel para después

const PASOS := {
	"mover": ["MOVERSE", ["izquierda", "derecha"], "Caminá hacia los costados."],
	"atacar": ["ATACAR", ["ataque"], "Rompé la urna con la espada."],
	"esquirla": ["ESQUIRLAS", [], "Juntalas pasando por encima. Las ves arriba a la derecha y se gastan en la lámpara, el herrero y Slix."],
	"saltar": ["SALTAR", ["saltar"], "Si mantenés la tecla, saltás más alto."],
	"llave": ["LLAVES", [], "Abren puertas y cofres. Las que tenés se ven arriba a la derecha."],
	"puerta": ["PUERTA", ["interactuar"], "Parate frente a ella y apretá %s para abrirla con una llave."],
	"placa": ["¡CUIDADO!", ["bloqueo"], "Esa placa dispara una flecha desde la pared. Mirá hacia la pared y mantené %s para cubrirte."],
	"curarse": ["CURARSE", ["curarse"], "Te lastimaron. Quedate quieto y mantené %s para recuperar vida."],
	"enemigo": ["UN ENEMIGO", [], "Si te acercás te ve (!) y te persigue. Si te toca, empieza el combate."],
	"herrero": ["EL HERRERO", ["interactuar"], "Mejora tu espada y tu armadura a cambio de esquirlas. Apretá %s para hablarle."],
	"slix": ["SLIX", ["interactuar"], "Un duende que vende pociones y pergaminos. Apretá %s para ver su puesto."],
	"lampara": ["LA LÁMPARA", ["interactuar"], "Apretá %s para descansar y subir tus estadísticas. Si caés, volvés a la última lámpara."],
	"cofre": ["UN COFRE", ["interactuar"], "Se abre con una llave: parate al lado y apretá %s."],
	"palanca": ["UNA PALANCA", ["interactuar"], "Apretá %s al lado para moverla: abre pasajes."],
	"escalera": ["ESCALERA", ["arriba", "abajo"], "Parate delante y subí o bajá."],
	"caja": ["CAJAS", ["ataque"], "Se rompen con la espada, como las urnas."],
	"pinchos": ["PINCHOS", ["saltar"], "Salen al pisar esa piedra. Pasá saltando."],
	"telarana": ["TELARAÑA", ["ataque"], "Te frena y te envenena. Cortala con dos espadazos."],
	"inventario": ["INVENTARIO", ["inventario"], "Conseguiste un objeto: apretá %s para verlo."],
}
# El primero de la lista que esté pendiente es el que se muestra.
const PRIORIDAD := ["placa", "curarse", "enemigo", "herrero", "slix", "puerta", "llave", "esquirla",
	"mover", "atacar", "saltar", "lampara", "cofre", "palanca", "escalera", "caja", "pinchos",
	"telarana", "inventario"]
# Carteles de lugar: palabra en el archivo de la escena -> id.
const LUGARES := {
	"lampara": "lampara", "puerta": "puerta", "cofre": "cofre", "palanca": "palanca", "escalera": "escalera",
	"caja.tscn": "caja", "pinchos": "pinchos", "telarana_zona": "telarana", "herrero.tscn": "herrero",
	"slix.tscn": "slix", "placa": "placa",
}
# Los que pueden aparecer en cualquier momento; el resto de los carteles de lugar espera a
# que terminen los pasos guiados (moverse, atacar, saltar) para no amontonarse al principio.
const URGENTES := ["placa", "curarse", "enemigo", "herrero", "slix", "puerta", "llave", "esquirla", "mover", "atacar", "saltar"]
# Los que se cumplen al usarlos con "interactuar".
const SE_CUMPLEN_AL_USAR := ["herrero", "slix", "lampara", "cofre", "palanca"]
# Los de lugar que se cumplen sólo con haberlos visto un rato (no hay nada que hacer).
const SE_CUMPLEN_AL_VERLOS := {"escalera": 3.0, "caja": 3.0, "pinchos": 3.0, "telarana": 3.0, "inventario": 5.0}

var main: Node = null
var jugador: Node = null
var cartel: CartelTutorial
var _activos := {}            # id -> {"t": segundos a la vista, "nodo": objeto del lugar, ...}
var _mostrado := ""
var _t := 0.0                 # tiempo desde que arrancó (sin contar pausas)
var _lugares: Array = []      # [nodo, id]
var _rompibles: Array = []    # urnas y cajas que había al pedir el ataque
var _t_busqueda := 0.0
var _vio_esquirla := -1.0     # momento en que apareció la primera esquirla en el mapa
var _t_llave := -1.0          # momento en que juntó la primera llave
var _t_ataque := -1.0
var _caminado := 0.0
var _x_antes := 0.0
var _vida_antes := 0
var _escudo_antes := 0
var _bloqueo := false         # bloqueó algo con el escudo desde el último cuadro
var _hud_esquirlas: Control
var _hud_llaves: Control
var _eligiendo := false

signal _eligio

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
	for l in main.find_children("*", "Label", true, false):
		if l.name == "Esencia":
			_hud_esquirlas = l
		elif l.name == "Llaves":
			_hud_llaves = l
	if is_instance_valid(jugador):
		_x_antes = jugador.global_position.x
		_vida_antes = jugador.hp_actual
		_escudo_antes = jugador.usos_escudo
		jugador.escudo_cambiado.connect(func(usos):
			if usos < _escudo_antes:
				_bloqueo = true
			_escudo_antes = usos)

# ------------------------------------------------------------------ hacer o saltear
func _ofrecer() -> void:
	_eligiendo = true
	await get_tree().create_timer(EstadoJuego.DURACION_FUNDIDO + 0.3).timeout
	if not is_instance_valid(jugador):
		return
	get_tree().paused = true
	var E := CartelTutorial.E
	var capa := CanvasLayer.new()
	capa.layer = 56
	add_child(capa)
	var v := E.tomo(capa, 260)
	v.add_child(E.titulo("PRIMEROS PASOS", 26))
	var d := E.etiqueta("¿Querés aprender a moverte, pelear y abrirte paso por la Necrópolis?", 9)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(d)
	v.add_child(E.separador())
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 8)
	v.add_child(fila)
	var si := E.boton("HACER EL TUTORIAL")
	var no := E.boton("SALTEARLO")
	for b in [si, no]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fila.add_child(b)
	si.focus_neighbor_right = no.get_path()
	no.focus_neighbor_left = si.get_path()
	si.grab_focus()
	var eleccion := [false]
	si.pressed.connect(func(): eleccion[0] = true; _eligio.emit())
	no.pressed.connect(func(): _eligio.emit())
	await _eligio
	capa.queue_free()
	get_tree().paused = false
	_eligiendo = false
	EstadoJuego.flags[FLAG_ACTIVO] = eleccion[0]
	if not eleccion[0]:
		queue_free()
		return
	_t = 0.0

# ------------------------------------------------------------------ cada cuadro
func _process(delta: float) -> void:
	if _eligiendo or not EstadoJuego.flags.get(FLAG_ACTIVO, false) or not is_instance_valid(jugador):
		return
	if EstadoJuego.en_combate():
		_enganchar_combate()
		return
	if get_tree().paused or not main.visible:
		return
	_t += delta
	_t_busqueda -= delta
	if _t_busqueda <= 0.0:
		_t_busqueda = 2.0
		_buscar_lugares()
	if jugador.estado_muerto:
		if _mostrado != "":
			_mostrado = ""
			cartel.ocultar()
		return
	_revisar_pasos(delta)
	if _t < ESPERA_INICIAL:
		return
	_elegir_cartel()
	if _mostrado != "":
		_activos[_mostrado]["t"] += delta
		var cabeza := _a_pantalla(jugador.global_position + Vector2(0, -16))
		var pies := _a_pantalla(jugador.global_position + Vector2(0, 14))
		cartel.seguir(cabeza, pies)
		cartel.flechas(_flechas_de(_mostrado))
	# Todo cumplido: el tutorial termina.
	if _todo_cumplido():
		EstadoJuego.flags[FLAG_ACTIVO] = false
		cartel.ocultar()
		queue_free()

func _input(event: InputEvent) -> void:
	if _mostrado in SE_CUMPLEN_AL_USAR and _activos.has(_mostrado) and event.is_action_pressed("interactuar"):
		var n = _activos[_mostrado].get("nodo")
		if n != null and is_instance_valid(n) and jugador.interactivo_cercano == n:
			_cumplir(_mostrado)

# ------------------------------------------------------------------ cuándo aparece y cuándo se cumple cada paso
func _revisar_pasos(delta: float) -> void:
	var j = jugador
	var x: float = j.global_position.x
	_caminado += absf(x - _x_antes)
	_x_antes = x
	var se_lastimo: bool = j.hp_actual < _vida_antes
	var bloqueo := _bloqueo
	_bloqueo = false
	_vida_antes = j.hp_actual

	# --- los guiados, en orden
	if _pendiente("mover") and _t >= ESPERA_INICIAL:
		_activar("mover")
	if _activo("mover") and _caminado >= 32.0:
		_cumplir("mover")
	if _cumplido("mover") and _pendiente("atacar"):
		_rompibles = _lugares.filter(func(l): return l[1] == "caja" or _es_urna(l[0])).map(func(l): return l[0])
		_activar("atacar")
	if _activo("atacar") and _rompio_algo():
		_cumplir("atacar")
		_t_ataque = _t

	# --- esquirlas: un ratito después de que aparezca la primera
	if _vio_esquirla < 0.0 and (_esquirla_cerca() != null or j.esquirlas_alma > 0):
		_vio_esquirla = _t
	if _pendiente("esquirla") and _vio_esquirla >= 0.0 and _t - _vio_esquirla >= 1.0 and _cumplido("atacar"):
		_activar("esquirla")
	if _activo("esquirla") and j.esquirlas_alma > 0 and _activos["esquirla"]["t"] >= 5.0 + _extra("esquirla"):
		_cumplir("esquirla")

	# --- saltar: después de las esquirlas (o si la urna no soltó ninguna)
	var listo_para_saltar := _cumplido("esquirla") or (_cumplido("atacar") and _vio_esquirla < 0.0 and _t_ataque >= 0.0 and _t - _t_ataque > 3.0)
	if _pendiente("saltar") and listo_para_saltar:
		_activar("saltar")
	if _activo("saltar") and _mostrado == "saltar" and not j.is_on_floor() and j.velocity.y < -40.0 and not j.estado_escalando:
		_cumplir("saltar")

	# --- llave: unos segundos después de juntar la primera y con los pies en el piso
	if _t_llave < 0.0 and j.llaves > 0:
		_t_llave = _t
	if _pendiente("llave") and _t_llave >= 0.0 and _t - _t_llave >= 1.5 and j.is_on_floor():
		_activar("llave")
	if _activo("llave") and _activos["llave"]["t"] >= 5.0 + _extra("llave"):
		_cumplir("llave")

	# --- primer daño -> curarse
	if _pendiente("curarse") and se_lastimo and not j.estado_muerto:
		_activar("curarse", {"vida": j.hp_actual})
	if _activo("curarse"):
		if j.hp_actual > _activos["curarse"]["vida"] or j.hp_actual >= j.hp_maximo:
			_cumplir("curarse")
		else:
			_activos["curarse"]["vida"] = mini(_activos["curarse"]["vida"], j.hp_actual)

	# --- placa con flecha: avisar antes de pisarla; se cumple al cubrirse o al recibir el flechazo
	if _activo("placa") and (bloqueo or se_lastimo):
		_cumplir("placa")

	# --- primer enemigo a la vista
	if _pendiente("enemigo") and not _activo("enemigo"):
		var e := _enemigo_cerca()
		if e:
			_activar("enemigo", {"nodo": e})
	if _activo("enemigo"):
		var e = _activos["enemigo"]["nodo"]
		if not is_instance_valid(e) or e.estado == Enemigo.Estado.EN_COMBATE or e.estado == Enemigo.Estado.DERROTADO:
			_cumplir("enemigo")

	# --- inventario
	if _pendiente("inventario") and _tiene_objetos():
		_activar("inventario")

	# --- carteles de lugar
	for l in _lugares:
		if not is_instance_valid(l[0]):
			continue
		var n: Node2D = l[0]
		var id: String = l[1]
		if not PASOS.has(id) or not _pendiente(id) or not n.is_visible_in_tree():
			continue
		if not id in URGENTES and not _cumplido("saltar"):
			continue
		if id == "placa" and (n.get("trampas_a_activar") == null or (n.trampas_a_activar as Array).is_empty()):
			continue
		if id == "puerta" and not n.get("esta_bloqueada"):
			continue
		if id == "cofre" and not n.get("esta_bloqueado"):
			continue      # ya abierto: no hay nada que explicar
		var dist := n.global_position.distance_to(j.global_position)
		# en el mismo piso (no desde una escalera o un piso de arriba o de abajo)
		var cerca := dist < CERCA and (id == "escalera" or absf(n.global_position.y - j.global_position.y) < 32.0)
		if id == "placa":     # antes de pisarla y a su misma altura (no desde el piso de abajo)
			cerca = absf(n.global_position.x - j.global_position.x) < 80.0 and absf(n.global_position.y - j.global_position.y) < 24.0
		if cerca:
			_activar(id, {"nodo": n})
	if _activo("puerta"):
		var p = _activos["puerta"].get("nodo")
		if is_instance_valid(p) and not p.esta_bloqueada:
			_cumplir("puerta")

	# --- los que se cumplen solos al verlos un rato, y los que se guardan al alejarse
	for id in _activos.keys():
		var a: Dictionary = _activos[id]
		if SE_CUMPLEN_AL_VERLOS.has(id) and a["t"] >= SE_CUMPLEN_AL_VERLOS[id] + _extra(id):
			_cumplir(id)
			continue
		var n = a.get("nodo")
		if n != null:
			var lejos := LEJOS * 2.0 if id == "enemigo" else LEJOS
			if not is_instance_valid(n) or (n as Node2D).global_position.distance_to(j.global_position) > lejos:
				if a["t"] >= 1.0:
					_cumplir(id)        # ya lo vio: aunque no lo haya usado, no vuelve a salir
					continue
				_activos.erase(id)      # ni llegó a leerlo (lo tapaba otro): sale la próxima vez

	# subir la escalera también cumple su cartel
	if _activo("escalera") and j.estado_escalando:
		_cumplir("escalera")

# ------------------------------------------------------------------ cuál se muestra
func _elegir_cartel() -> void:
	var elegido := ""
	for id in PRIORIDAD:
		if _activos.has(id):
			elegido = id
			break
	if elegido == _mostrado:
		return
	_mostrado = elegido
	if elegido == "":
		cartel.ocultar()
		return
	var p: Array = PASOS[elegido]
	var teclas: Array = (p[1] as Array).map(func(a): return _tecla(a))
	var texto: String = p[2]
	if texto.contains("%s"):
		texto = texto % (teclas[0] if teclas.size() == 1 else teclas)
	cartel.mostrar(p[0], teclas, texto)

func _flechas_de(id: String) -> Array:
	var f: Array = []
	match id:
		"esquirla":
			var e := _esquirla_cerca()
			if e:
				f.append([_a_pantalla(e.global_position + Vector2(0, -8)), Vector2.DOWN])
			f.append(_flecha_contador(_hud_esquirlas))
		"llave":
			f.append(_flecha_contador(_hud_llaves))
		"placa":
			var n = _activos["placa"].get("nodo")
			if is_instance_valid(n):
				f.append([_a_pantalla(n.global_position + Vector2(0, -6)), Vector2.DOWN])
		"atacar":
			var u := _urna_mas_cercana()
			if u:
				f.append([_a_pantalla(u.global_position + Vector2(0, -10)), Vector2.DOWN])
	return f

# Flecha a la izquierda de un contador del HUD (ícono + número), apuntando hacia él.
func _flecha_contador(numero: Control) -> Array:
	if numero == null:
		return [Vector2(-50, -50), Vector2.RIGHT]
	var r := (numero.get_parent() as Control).get_global_rect()
	return [Vector2(r.position.x - 2, r.get_center().y), Vector2.RIGHT]

# Segundos de más para leer los carteles con mucho texto.
func _extra(id: String) -> float:
	var largo: int = (PASOS[id][2] as String).length()
	return 2.0 if largo > 90 else (1.0 if largo > 60 else 0.0)

# ------------------------------------------------------------------ estado de los pasos
func _activar(id: String, extra := {}) -> void:
	if _activos.has(id):
		return
	var a := {"t": 0.0}
	a.merge(extra)
	_activos[id] = a

func _cumplir(id: String) -> void:
	EstadoJuego.flags["tuto_" + id] = true
	_activos.erase(id)

func _cumplido(id: String) -> bool:
	return EstadoJuego.flags.get("tuto_" + id, false)

func _pendiente(id: String) -> bool:
	return not _cumplido(id) and not _activos.has(id)

func _activo(id: String) -> bool:
	return _activos.has(id)

func _todo_cumplido() -> bool:
	for id in PASOS:
		if not _cumplido(id):
			return false
	return not TutorialCombate.pendiente()

# Al empezar un combate, le cuelga el tutorial de combate si quedan pasos sin ver.
func _enganchar_combate() -> void:
	var c := get_tree().current_scene
	if c == null or c == main or c.has_node("TutorialCombate") or not TutorialCombate.pendiente():
		return
	if not ("puede_actuar" in c):
		return
	var t := TutorialCombate.new()
	t.name = "TutorialCombate"
	c.add_child(t)

# ------------------------------------------------------------------ ayudantes
func _tecla(accion: String) -> String:
	return EstadoJuego.nombre_tecla(EstadoJuego.tecla_de(accion))

func _a_pantalla(p: Vector2) -> Vector2:
	return get_viewport().get_canvas_transform() * p

func _ruta(n: Node) -> String:
	var r: String = n.scene_file_path
	if r == "" and n.get_script():
		r = n.get_script().resource_path
	return r.get_file()

func _es_urna(n: Node) -> bool:
	return is_instance_valid(n) and _ruta(n).contains("urna")

func _buscar_lugares() -> void:
	_lugares.clear()
	for n in main.region.find_children("*", "Node2D", true, false):
		var r := _ruta(n)
		if r == "":
			continue
		if r.contains("urna"):
			_lugares.append([n, "urna"])
			continue
		for clave in LUGARES:
			if r.contains(clave):
				_lugares.append([n, LUGARES[clave]])
				break

func _rompio_algo() -> bool:
	for n in _rompibles:
		if not is_instance_valid(n) or n.is_queued_for_deletion():
			return true
	return _rompibles.is_empty() and _vio_esquirla >= 0.0

func _urna_mas_cercana() -> Node2D:
	var mejor: Node2D = null
	for n in _rompibles:
		if is_instance_valid(n) and _es_urna(n) and n.global_position.distance_to(jugador.global_position) < 120.0:
			if mejor == null or n.global_position.distance_to(jugador.global_position) < mejor.global_position.distance_to(jugador.global_position):
				mejor = n
	return mejor

func _esquirla_cerca() -> Node2D:
	for n in main.region.find_children("*", "RigidBody2D", true, false):
		if _ruta(n) == "esquirla.gd" or _ruta(n) == "esquirla.tscn":
			if n.global_position.distance_to(jugador.global_position) < 160.0:
				return n
	return null

func _enemigo_cerca() -> Node2D:
	for n in main.region.find_children("*", "CharacterBody2D", true, false):
		if n is Enemigo and n.is_visible_in_tree() and n.estado != Enemigo.Estado.DERROTADO:
			var d: Vector2 = n.global_position - jugador.global_position
			if absf(d.x) < 130.0 and absf(d.y) < 40.0:
				return n
	return null

func _tiene_objetos() -> bool:
	for k in EstadoJuego.inventario:
		if int(EstadoJuego.inventario[k]) > 0:
			return true
	return false
