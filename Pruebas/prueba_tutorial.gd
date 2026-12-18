extends RefCounted

# Tutorial del plataformero (Escenas/Menus/Tutorial/tutorial.gd).

const NOMBRE := "Tutorial"

func correr(t) -> void:
	var ej = t.estado()
	# Sin venir de la introducción (cargar partida, reaparecer...) no se ofrece.
	var mundo = await t.cargar_mundo()
	t.afirmar(mundo.get_node_or_null("Tutorial") == null, "sin partida nueva no aparece el tutorial")

	# Partida nueva: ofrece hacerlo o saltearlo (y pausa).
	ej.nueva_partida()
	ej.tutorial_pendiente = true
	t.change_scene_to_file(t.ESCENA_JUEGO)
	await t.esperar(25)
	await t.create_timer(EstadoJuego.DURACION_FUNDIDO + 0.6, true, false, true).timeout
	var tuto = t.current_scene.get_node_or_null("Tutorial")
	t.afirmar(tuto != null, "en partida nueva aparece el tutorial")
	t.afirmar(t.paused, "el cartel de hacer o saltear pausa el juego")
	t.afirmar(not ej.tutorial_pendiente, "el aviso de la introducción se consume")

	# Bloquear teclas y devolverlas sin perder ninguna.
	var antes := {}
	for a in tuto.BLOQUEABLES:
		antes[a] = InputMap.action_get_events(a).size()
	tuto._bloquear_menos(["izquierda", "derecha"])
	t.afirmar(InputMap.action_get_events("ataque").is_empty(), "durante un paso las demás teclas no responden")
	t.iguales(InputMap.action_get_events("derecha").size(), antes["derecha"], "la tecla del paso sigue andando")
	tuto._devolver_teclas()
	var iguales := true
	for a in antes:
		iguales = iguales and InputMap.action_get_events(a).size() == antes[a]
	t.afirmar(iguales, "al terminar se devuelven todas las teclas")

	# Los carteles sueltos salen una sola vez.
	t.paused = false
	ej.flags[tuto.FLAG_ACTIVO] = true
	t.afirmar(tuto._mostrar_pista("lampara"), "la primera vez se muestra el cartel de la lámpara")
	t.afirmar(ej.flags.get("tuto_lampara", false), "queda anotado en la partida")
	t.afirmar(not tuto._mostrar_pista("lampara"), "la segunda vez ya no")
	tuto.queue_free()
	await t.esperar(2)
	t.paused = false
