extends RefCounted

# Guardar y cargar una partida (en una ranura de prueba que no usa el juego).

const NOMBRE := "Guardar y cargar partida"
const RANURA := 9            # el juego usa las ranuras 1 a 3
const ESTADO_DERROTADO := 6

func correr(t) -> void:
	var mundo = await t.cargar_mundo()
	var j = t.jugador_quieto(mundo)
	var ej = t.estado()

	var zombi = t.enemigos(mundo).filter(func(e): return e.kit_combate == "zombi")[0]
	ej.marcar_enemigo_derrotado(zombi.id_enemigo)
	j.esquirlas_alma = 123
	j.fuerza = 4
	j.bonus_arma = 13
	j.llaves = 2
	ej.agregar_objeto("pocion_vida", 3)
	ej.agregar_objeto("pergamino_trueno", 1)
	ej.confianza_slix = 4
	mundo.mostrar_pantalla("PantallaS2")
	j.global_position = mundo.get_node("Region/PantallaS2/Slix").global_position + Vector2(-30, -14)
	await t.esperar(5)
	var posicion: Vector2 = j.global_position

	t.afirmar(ej.puede_guardar(), "en el plataformero se puede guardar")
	t.afirmar(ej.guardar_partida(RANURA), "guardar la partida funciona")
	var info: Dictionary = ej.info_partida(RANURA)
	t.iguales(info.get("pantalla"), "PantallaS2", "el archivo recuerda la pantalla")

	# Cambiar todo antes de cargar
	j.esquirlas_alma = 0
	ej.inventario.clear()
	ej.confianza_slix = 0
	ej.cargar_partida(RANURA)
	await t.esperar(150)

	var cargado = t.current_scene
	var j2 = cargado.get_node("Jugador")
	t.iguales(cargado.pantalla_actual(), "PantallaS2", "al cargar vuelve a la misma pantalla")
	t.afirmar(j2.global_position.distance_to(posicion) < 20.0, "y casi a la misma posición")
	t.iguales(j2.esquirlas_alma, 123, "recupera las esquirlas")
	t.iguales([j2.fuerza, j2.bonus_arma, j2.llaves], [4, 13, 2], "recupera estadísticas, espada y llaves")
	t.iguales(ej.cantidad_objeto("pocion_vida"), 3, "recupera el inventario")
	t.iguales(ej.cantidad_objeto("pergamino_trueno"), 1, "con los pergaminos")
	t.iguales(ej.confianza_slix, 4, "y la confianza de Slix")
	var zombi2 = t.enemigos(cargado).filter(func(e): return e.kit_combate == "zombi")[0]
	t.iguales(zombi2.estado, ESTADO_DERROTADO, "un enemigo vencido sigue vencido")

	DirAccess.remove_absolute(ej.ruta_partida(RANURA))
	DirAccess.remove_absolute(ej.ruta_miniatura(RANURA))
	t.afirmar(ej.info_partida(RANURA).is_empty(), "la ranura de prueba se borra al terminar")
