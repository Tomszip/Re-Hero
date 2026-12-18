extends SceneTree

# Corre todas las pruebas automáticas del juego y muestra OK / FALLÓ por cada caso.
#
#   Godot_v4.7.1_console.exe --headless --path . -s res://Pruebas/correr_pruebas.gd
#
# Para correr sólo una: agregar el nombre del archivo al final, p. ej.
#   ... -s res://Pruebas/correr_pruebas.gd -- prueba_inventario
#
# Termina con código 0 si pasó todo y 1 si algo falló. No toca las partidas ni
# las opciones del jugador (el guardado se prueba en una ranura aparte que se borra).

const SUITES := [
	"prueba_inventario",
	"prueba_estados_combate",
	"prueba_habilidades",
	"prueba_estadisticas",
	"prueba_mejoras",
	"prueba_pausa_y_controles",
	"prueba_enemigos",
	"prueba_guardado",
	"prueba_tutorial",
	"prueba_tinieblas",
	"prueba_tenderos",
]
const ESCENA_JUEGO := "res://Escenas/Main.tscn"

var total := 0
var fallas: Array[String] = []
var _suite := ""

func _initialize() -> void:
	_correr.call_deferred()

func _correr() -> void:
	var elegidas: Array = OS.get_cmdline_user_args()
	print("\n=== Pruebas de Re:Hero ===")
	for nombre in SUITES:
		if not elegidas.is_empty() and not elegidas.has(nombre):
			continue
		var suite = load("res://Pruebas/%s.gd" % nombre).new()
		_suite = suite.NOMBRE
		print("\n-- %s" % _suite)
		await suite.correr(self)
	print("\n=== %d casos, %d fallaron ===" % [total, fallas.size()])
	for f in fallas:
		print("  FALLÓ: " + f)
	Engine.time_scale = 1.0
	paused = false
	quit(1 if fallas.size() > 0 else 0)

# ------------------------------------------------------------------ ayudas para las suites
func afirmar(condicion: bool, descripcion: String) -> void:
	total += 1
	if condicion:
		print("  OK     " + descripcion)
	else:
		fallas.append("%s › %s" % [_suite, descripcion])
		print("  FALLÓ  " + descripcion)

func iguales(obtenido, esperado, descripcion: String) -> void:
	afirmar(obtenido == esperado, "%s (esperado %s, dio %s)" % [descripcion, str(esperado), str(obtenido)])

func cerca(obtenido: float, esperado: float, descripcion: String, margen := 0.001) -> void:
	afirmar(absf(obtenido - esperado) <= margen, "%s (esperado %s, dio %s)" % [descripcion, str(esperado), str(obtenido)])

func esperar(cuadros: int) -> void:
	for i in cuadros:
		await physics_frame

# Espera tiempo real (los cuadros sin ventana pueden pasar más rápido que el reloj).
func esperar_segundos(segundos: float) -> void:
	await create_timer(segundos).timeout

func estado() -> Node:
	return root.get_node("EstadoJuego")

# Partida nueva en el mundo del plataformero. Devuelve Main.
func cargar_mundo() -> Node:
	paused = false
	Engine.time_scale = 1.0
	estado().nueva_partida()
	change_scene_to_file(ESCENA_JUEGO)
	await esperar(25)
	return current_scene

# El jugador quieto (sin gravedad) y con la vida llena, para que no se caiga ni muera.
func jugador_quieto(mundo: Node) -> Node:
	var j = mundo.get_node("Jugador")
	j.set_physics_process(false)
	j.estado_muerto = false
	j.estado_herido = false
	j.hp_actual = j.hp_maximo
	return j

func enemigos(mundo: Node) -> Array:
	return mundo.find_children("*", "CharacterBody2D", true, false).filter(
		func(n): return n.has_method("mostrar_alerta"))

func pantalla_de(nodo: Node) -> Node:
	var p := nodo.get_parent()
	while p and not p.name.begins_with("Pantalla"):
		p = p.get_parent()
	return p
