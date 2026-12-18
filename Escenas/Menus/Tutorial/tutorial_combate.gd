class_name TutorialCombate
extends Node

# Tutorial del combate. Lo engancha tutorial.gd a la escena de combate cuando empieza una
# pelea y quedan pasos sin ver (sólo si se eligió hacer el tutorial). Mismo cartel chico que
# el del plataformero (cartel_tutorial.gd), arriba del caballero, sin pausar: el combate no
# se pausa nunca. Cada cartel queda hasta que se cumple su paso. La posesión no lleva cartel:
# el de "¿Poseer el cuerpo?" del HUD ya lo explica.
#
# NO toca combate.gd: sólo lee su estado (puede_actuar, _inspiracion_restante, _evento_activo,
# estados...) y, mientras se explican las cosas, estira dos valores que el combate ya deja
# ajustar desde el Inspector (duracion_ventana y duracion_inspiracion) y usa el interruptor
# _forzar_inspiracion (el mismo del menú de trucos) para que la Inspiración salga una vez.
# Al terminar los vuelve a dejar como estaban.

const PASOS := {
	"c_turno": ["TU TURNO", [], "Tenés el tiempo de la barra para encadenar habilidades: hacé clic en ellas."],
	"c_basico": ["GOLPE BÁSICO", [], "Cuando se acaba la barra, tu golpe básico sale solo y cierra tu turno."],
	"c_enemigo": ["TURNO DEL ENEMIGO", [], "Ahora ataca él. Arriba ves su vida y la tuya."],
	"c_inspiracion": ["¡INSPIRACIÓN!", ["critico", "defensa_perfecta"], ""],
	"c_evento": ["UN EVENTO", ["arriba", "izquierda", "abajo", "derecha"], "Arriba salió un rombo con opciones: elegí una mientras seguís peleando."],
	"c_objetos": ["POCIONES Y PERGAMINOS", [], "Hacé clic en uno para usarlo. Después hay que esperar para usar otro igual."],
	"c_estados": ["ESTADOS", [], "Los íconos al lado de la vida son efectos (quemadura, aturdido...). Pasá el mouse para ver cuántos turnos les quedan."],
}
const TEXTO_INSPIRACION_PROPIA := "Mientras brilla: %s y tu próximo golpe es crítico. %s te pone en guardia, pero perdés el turno."
const TEXTO_INSPIRACION_RIVAL := "Mientras brilla: %s y su golpe no te hace daño. ¡%s es un error: te pega crítico!"
const PRIORIDAD := ["c_inspiracion", "c_evento", "c_turno", "c_basico", "c_enemigo", "c_objetos", "c_estados"]
const VENTANA_TUTORIAL := 10.0        # s de la barra mientras se explica el turno
const INSPIRACION_TUTORIAL := 6.0     # s de brillo la primera vez

var combate: Node = null
var cartel: CartelTutorial
var _activos := {}          # id -> {"t": segundos a la vista}
var _mostrado := ""
var _ventana_original := 0.0
var _inspiracion_original := 0.0
var _forzo_inspiracion := false
var _uso_objeto := false
var _t := 0.0

static func pendiente() -> bool:
	for id in PASOS:
		if not EstadoJuego.flags.get("tuto_" + id, false):
			return true
	return false

func _ready() -> void:
	combate = get_parent()
	cartel = CartelTutorial.new()
	cartel.en_combate = true
	add_child(cartel)
	_ventana_original = combate.duracion_ventana
	_inspiracion_original = combate.duracion_inspiracion
	if not _cumplido("c_turno") or not _cumplido("c_basico"):
		combate.duracion_ventana = VENTANA_TUTORIAL
	if not _cumplido("c_inspiracion"):
		combate.duracion_inspiracion = INSPIRACION_TUTORIAL
	if combate.hud:
		combate.hud.consumible_usado.connect(func(_tipo, _i): _uso_objeto = true)

func _process(delta: float) -> void:
	if get_tree().paused:
		return
	_t += delta
	_revisar(delta)
	_elegir()
	if _mostrado != "":
		_activos[_mostrado]["t"] += delta
		var anim: AnimatedSprite2D = combate.anim_jugador
		cartel.seguir(_pantalla(anim, -0.2), _pantalla(anim, 0.5))
		cartel.flechas(_flechas_de(_mostrado))

func _revisar(_delta: float) -> void:
	var c = combate
	# --- tu turno: encadenar habilidades
	if _pendiente("c_turno") and c.puede_actuar:
		_activar("c_turno")
	if _activos.has("c_turno") and (c._combo > 0 or _uso_habilidad()):
		_cumplir("c_turno")
	# --- el básico cierra el turno
	if _pendiente("c_basico") and _cumplido("c_turno") and c.puede_actuar:
		_activar("c_basico")
	if _activos.has("c_basico") and not c.puede_actuar:
		_cumplir("c_basico")
	if _cumplido("c_turno") and _cumplido("c_basico") and c.duracion_ventana == VENTANA_TUTORIAL:
		c.duracion_ventana = _ventana_original
	# --- turno del enemigo
	if _pendiente("c_enemigo") and _cumplido("c_basico") and _turno_del_enemigo() and not c.combate_terminado:
		_activar("c_enemigo")
	if _activos.has("c_enemigo") and _activos["c_enemigo"]["t"] >= 4.0:
		_cumplir("c_enemigo")
	# --- Inspiración: se fuerza una vez después de explicar el turno del enemigo
	if not _cumplido("c_inspiracion") and _cumplido("c_enemigo") and not _forzo_inspiracion:
		_forzo_inspiracion = true
		c._forzar_inspiracion = true
	if _pendiente("c_inspiracion") and c._inspiracion_restante > 0.0:
		_activar("c_inspiracion", {"propia": c._inspiracion_propia})
	if _activos.has("c_inspiracion") and c._inspiracion_restante <= 0.0:
		_cumplir("c_inspiracion")
		c.duracion_inspiracion = _inspiracion_original
	# --- eventos
	if _pendiente("c_evento") and c._evento_activo:
		_activar("c_evento")
	if _activos.has("c_evento") and not c._evento_activo:
		_cumplir("c_evento")
	# --- pociones y pergaminos (si tenés alguno)
	if _pendiente("c_objetos") and _cumplido("c_basico") and c.puede_actuar and _boton_objeto() != null:
		_activar("c_objetos")
	if _activos.has("c_objetos") and (_uso_objeto or _activos["c_objetos"]["t"] >= 8.0):
		_cumplir("c_objetos")
	# --- estados
	if _pendiente("c_estados") and (not (c.estados[true] as Dictionary).is_empty() or not (c.estados[false] as Dictionary).is_empty()):
		_activar("c_estados")
	if _activos.has("c_estados") and _activos["c_estados"]["t"] >= 7.0:
		_cumplir("c_estados")
	# Terminó el combate: lo que no llegó a cumplirse sale en el próximo.
	if c.combate_terminado:
		for id in ["c_turno", "c_basico", "c_enemigo", "c_objetos", "c_estados", "c_inspiracion", "c_evento"]:
			_activos.erase(id)

func _elegir() -> void:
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
	if elegido == "c_inspiracion":
		var propia: bool = _activos[elegido].get("propia", true)
		texto = (TEXTO_INSPIRACION_PROPIA if propia else TEXTO_INSPIRACION_RIVAL) % [
			("%s = atacar" if propia else "%s = defender") % (teclas[0] if propia else teclas[1]),
			(teclas[1] if propia else teclas[0])]
		if not propia:
			teclas = [teclas[1]]
	cartel.mostrar(p[0], teclas, texto)

func _flechas_de(id: String) -> Array:
	var f: Array = []
	var hud = combate.hud
	match id:
		"c_turno":
			for i in range(1, 4):
				var b := _boton(i)
				if b:
					f.append(_flecha_sobre(b))
		"c_basico":
			if hud and hud._turno_barra:              # el básico no tiene botón: apunta a la barra de tiempo
				f.append(_flecha_sobre(hud._turno_barra))
		"c_objetos":
			var b := _boton_objeto()
			if b:
				f.append(_flecha_sobre(b))
	return f

# ------------------------------------------------------------------ ayudantes
func _boton(i: int) -> Control:
	var hud = combate.hud
	if hud == null:
		return null
	return hud.boton(i)

func _boton_objeto() -> Control:
	var hud = combate.hud
	if hud == null:
		return null
	for tipo in hud._consumibles:
		for r in hud._consumibles[tipo]:
			var b: TextureButton = r["boton"]
			if b.texture_normal != null and b.is_visible_in_tree():
				return b
	return null

func _flecha_sobre(c: Control) -> Array:
	var r := c.get_global_rect()
	return [Vector2(r.get_center().x, r.position.y - 1), Vector2.DOWN]

# El cartel de turno del HUD dice "Turno enemigo" (si el rival queda aturdido, seguís vos).
func _turno_del_enemigo() -> bool:
	var hud = combate.hud
	return hud != null and not combate.puede_actuar and str(hud._turno_texto.text).begins_with("Turno enemigo")

func _uso_habilidad() -> bool:
	var enf: Array = combate.enfriamiento[true]
	for i in range(1, enf.size()):
		if enf[i] > 0.0:
			return true
	return false

# Punto del sprite en pantalla: "fraccion" = -0.5 arriba del cuadro, 0.5 abajo.
func _pantalla(anim: AnimatedSprite2D, fraccion: float) -> Vector2:
	var alto := 48.0
	if anim.sprite_frames and anim.sprite_frames.has_animation(anim.animation):
		var tex := anim.sprite_frames.get_frame_texture(anim.animation, anim.frame)
		if tex:
			alto = tex.get_size().y
	var local := anim.offset + Vector2(0, alto * fraccion)
	if not anim.centered:
		local.y += alto / 2.0
	return anim.get_global_transform_with_canvas() * local

func _tecla(accion: String) -> String:
	return EstadoJuego.nombre_tecla(EstadoJuego.tecla_de(accion))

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
