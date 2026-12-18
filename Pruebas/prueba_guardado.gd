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

	await _objetos_con_nombre_automatico(t, ej)

	DirAccess.remove_absolute(ej.ruta_partida(RANURA))
	DirAccess.remove_absolute(ej.ruta_miniatura(RANURA))
	t.afirmar(ej.info_partida(RANURA).is_empty(), "la ranura de prueba se borra al terminar")

# Los objetos pintados como escenas en un TileMapLayer tienen nombres automáticos
# (@Area2D@148) que cambian en cada carga: el mundo tiene que acordarse igual de ellos.
# Se guarda y se carga dos veces seguidas (lo mismo pasa al descansar en una lámpara).
func _objetos_con_nombre_automatico(t, ej) -> void:
	var mundo = t.current_scene
	var j = mundo.get_node("Jugador")
	var de_capa := func(script: String) -> Node:
		for n in mundo.get_node("Region").find_children("@*", "", true, false):
			if n.get_parent() is TileMapLayer and n.get_script() and String(n.get_script().resource_path).ends_with(script):
				return n
		return null
	var llave: Node = de_capa.call("llave.gd")
	var puerta: Node = de_capa.call("puerta.gd")
	var cofre: Node = de_capa.call("cofre.gd")
	var urna: Node = de_capa.call("destruible_base.gd")
	t.afirmar(llave and puerta and cofre and urna, "hay llave, puerta, cofre y urna con nombre automático")
	if not (llave and puerta and cofre and urna):
		return
	var c_llave: String = ej._clave_mundo(mundo, llave)
	var c_puerta: String = ej._clave_mundo(mundo, puerta)
	var c_cofre: String = ej._clave_mundo(mundo, cofre)
	var c_urna: String = ej._clave_mundo(mundo, urna)
	t.afirmar("#" in c_llave, "se los reconoce por capa y celda, no por el nombre")
	j.llaves = 5
	llave._al_entrar(j)
	puerta.desbloquear(j)
	cofre.interactuar(j)
	urna._destruir()
	await t.esperar(5)

	for vuelta in [1, 2]:
		t.afirmar(ej.guardar_partida(RANURA), "guardar con los objetos usados (vuelta %d)" % vuelta)
		ej.cargar_partida(RANURA)
		await t.esperar(150)
		var nodos: Dictionary = ej._nodos_por_clave(t.current_scene)
		t.afirmar(not nodos.has(c_llave), "la llave juntada no vuelve (vuelta %d)" % vuelta)
		t.afirmar(not nodos.has(c_urna), "la urna rota no vuelve (vuelta %d)" % vuelta)
		t.afirmar(nodos.has(c_puerta) and not nodos[c_puerta].esta_bloqueada, "la puerta sigue abierta (vuelta %d)" % vuelta)
		t.afirmar(nodos.has(c_cofre) and not nodos[c_cofre].esta_bloqueado, "el cofre sigue abierto (vuelta %d)" % vuelta)
