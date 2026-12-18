extends RefCounted

# Tutorial del plataformero (Escenas/Menus/Tutorial/tutorial.gd): carteles que siguen al
# caballero sin pausar y que quedan hasta que se cumple cada paso.

const NOMBRE := "Tutorial"

func correr(t) -> void:
	var ej = t.estado()
	# Sin venir de la introducción (cargar partida, reaparecer...) no se ofrece.
	var mundo = await t.cargar_mundo()
	t.afirmar(mundo.get_node_or_null("Tutorial") == null, "sin partida nueva no aparece el tutorial")

	# Partida nueva: ofrece hacerlo o saltearlo (lo único que pausa).
	ej.nueva_partida()
	ej.tutorial_pendiente = true
	t.change_scene_to_file(t.ESCENA_JUEGO)
	await t.esperar(25)
	await t.create_timer(EstadoJuego.DURACION_FUNDIDO + 0.6, true, false, true).timeout
	var tuto = t.current_scene.get_node_or_null("Tutorial")
	t.afirmar(tuto != null, "en partida nueva aparece el tutorial")
	t.afirmar(t.paused, "el cartel de hacer o saltear pausa el juego")
	t.afirmar(not ej.tutorial_pendiente, "el aviso de la introducción se consume")
	tuto._eligio.emit()        # "SALTEARLO" (el botón de hacerlo es el que pone la elección en true)
	await t.esperar(2)
	t.afirmar(not t.paused, "elegir despausa")
	t.afirmar(not ej.flags.get("tutorial_activo", true), "saltearlo apaga el tutorial")
	t.afirmar(not is_instance_valid(tuto) or tuto.is_queued_for_deletion(), "y el tutorial se va")

	# Hacerlo: se arma directo con la marca prendida (como al volver de un combate).
	ej.nueva_partida()
	ej.flags["tutorial_activo"] = true
	t.change_scene_to_file(t.ESCENA_JUEGO)
	await t.esperar(25)
	tuto = t.current_scene.get_node("Tutorial")
	var j = tuto.jugador
	await t.esperar_segundos(tuto.ESPERA_INICIAL + 0.3)
	t.iguales(tuto._mostrado, "mover", "primero sale el de moverse")
	t.afirmar(not t.paused, "los carteles no pausan el juego")
	t.afirmar(tuto.cartel.mostrando(), "el cartel está a la vista")
	await t.esperar_segundos(0.5)
	t.iguales(tuto._mostrado, "mover", "y no se va hasta caminar")
	j.global_position.x -= 40.0
	await t.esperar(4)
	t.afirmar(ej.flags.get("tuto_mover", false), "caminar cumple el paso")
	t.iguales(tuto._mostrado, "atacar", "después sale el de atacar")
	var urna = tuto._urna_mas_cercana()
	t.afirmar(urna != null, "el de atacar señala la urna de al lado")
	urna.queue_free()
	await t.esperar(4)
	t.afirmar(ej.flags.get("tuto_atacar", false), "romper la urna cumple el paso")

	# La placa con flecha es urgente: tapa a los demás hasta cubrirse o recibir el flechazo.
	j.global_position = Vector2(-150, 50)
	await t.esperar(4)
	t.iguales(tuto._mostrado, "placa", "cerca de la placa avisa de la flecha")
	j.recibir_impacto_bloqueo("izquierda")
	await t.esperar(3)
	t.afirmar(ej.flags.get("tuto_placa", false), "cubrirse cumple el aviso de la placa")
	t.afirmar(ej.flags.get("tuto_mover", false) and not ej.flags.has("tuto_saltar"), "lo cumplido queda anotado en la partida")

	# Tutorial de combate: se cuelga del combate y explica el turno con la barra estirada.
	for k in tuto.PASOS:
		ej.flags["tuto_" + k] = true
	var zombi = null
	for x in t.current_scene.region.find_children("*", "CharacterBody2D", true, false):
		if x is Enemigo:
			zombi = x
			break
	j.global_position = Vector2(-172, 132)
	ej.iniciar_combate("zombi", j, zombi)
	await t.esperar_segundos(1.6)
	var c = t.current_scene
	var tc = c.get_node_or_null("TutorialCombate")
	c.prob_inspiracion = 0.0      # que no salga una Inspiración al azar antes de explicar el turno (la prueba fallaba 1 de 5)
	t.afirmar(tc != null, "al empezar el combate se engancha el tutorial de combate")
	t.iguales(c.duracion_ventana, tc.VENTANA_TUTORIAL, "mientras explica el turno, la barra dura más")
	var espera := 0.0
	while tc._mostrado != "c_turno" and espera < 6.0:
		await t.esperar_segundos(0.1)
		espera += 0.1
	t.iguales(tc._mostrado, "c_turno", "primero explica el turno")
	t.afirmar(not t.paused, "el combate no se pausa")
	c.hud.boton(1).pressed.emit()
	await t.esperar_segundos(0.3)
	t.afirmar(ej.flags.get("tuto_c_turno", false), "usar una habilidad cumple el paso")
	c._usar_habilidad(0)          # el básico no tiene botón: cierra el turno igual que antes
	espera = 0.0
	while not ej.flags.get("tuto_c_basico", false) and espera < 6.0:
		await t.esperar_segundos(0.1)
		espera += 0.1
	t.afirmar(ej.flags.get("tuto_c_basico", false), "cerrar el turno cumple el del básico")
	t.iguales(c.duracion_ventana, tc._ventana_original, "y la barra vuelve a su duración")
	tuto.queue_free()
	await t.esperar(2)
