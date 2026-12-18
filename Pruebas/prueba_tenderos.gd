extends RefCounted

# La Asaltatumbas (sala secreta 3) y la Nodriza (sala secreta 4): lo que venden,
# que no cobran dos veces, el reparto de la Metamorfosis y el final bueno.

const NOMBRE := "Asaltatumbas y Nodriza"
const COMBATE := preload("res://Escenas/Combate/Combate.tscn")

func correr(t) -> void:
	var ej = t.estado()
	var mundo = await t.cargar_mundo()
	var j = t.jugador_quieto(mundo)
	var asalta = mundo.get_node("Region/PantallaS3/Asaltatumbas")
	var nodriza = mundo.get_node("Region/PantallaS4/Nodriza")
	t.afirmar(asalta != null and nodriza != null, "la Asaltatumbas está en la sala secreta 3 y la Nodriza en la 4")
	# main.gd solo ve las Salidas que están adentro del nodo "Salidas" de cada sala.
	var sueltas := []
	for sala in mundo.get_node("Region").get_children():
		for n in sala.get_children():
			if n is Area2D and "nombre_pantalla_destino" in n:
				sueltas.append(str(sala.name))
	t.iguales(sueltas, [], "ninguna sala tiene Salidas fuera de su nodo Salidas")

	# --- Asaltatumbas
	j.esquirlas_alma = 1000
	asalta.interactuar(j)
	await t.esperar(2)
	var tienda = asalta._abierta
	t.afirmar(t.paused, "la tienda pausa el juego")
	var antes: int = j.esquirlas_alma
	tienda._comprar("Zombi")
	t.iguales(antes - j.esquirlas_alma, tienda.precio("Zombi"), "la información de un enemigo cobra su precio")
	antes = j.esquirlas_alma
	tienda._comprar("Zombi")
	t.iguales(j.esquirlas_alma, antes, "lo ya comprado no se cobra dos veces")
	t.afirmar(tienda._desc.text.begins_with("ZOMBI"), "lo comprado se puede volver a leer")
	for i in 5:
		tienda._comprar("Llave")
	t.iguales(j.llaves, 5, "las llaves no tienen límite de compra")
	tienda._comprar("SalaDuende")
	t.afirmar(tienda._desc.text.contains("duende"), "la sala comprada dice dónde está")
	var nombres := []
	for b in tienda._botones():
		nombres.append(str(b.name))
	t.afirmar(not nombres.has("Malakor") and not nombres.has("Tinieblas"), "no vende nada de Malakor ni del Señor")
	tienda._cerrar()
	await t.esperar(2)
	t.afirmar(not t.paused, "al irse se despausa")

	# --- Nodriza
	j.fuerza = 4
	j.constitucion = 3
	j.esquirlas_alma = 500
	nodriza.interactuar(j)
	await t.esperar(2)
	tienda = nodriza._abierta
	tienda._empezar()
	t.iguales(tienda._libres, 5, "la Metamorfosis devuelve los puntos subidos en la lámpara")
	antes = j.esquirlas_alma
	tienda._confirmar()
	t.iguales(j.esquirlas_alma, antes, "no cobra hasta repartir todo")
	tienda._mover(1, "agilidad")
	for i in 4:
		tienda._mover(1, "suerte")
	tienda._mover(1, "suerte")
	t.iguales(tienda._libres, 0, "no se reparten más puntos de los que había")
	tienda._confirmar()
	t.iguales([j.fuerza, j.constitucion, j.agilidad, j.suerte], [1, 1, 2, 5], "las estadísticas quedan como se repartieron")
	t.iguales(antes - j.esquirlas_alma, tienda.precio(), "cobra la Metamorfosis al confirmar")
	t.iguales(j.hp_maximo, j._calcular_hp_maximo(), "la vida máxima se recalcula")
	t.iguales(int(ej.flags.get("metamorfosis", 0)), 1, "cuenta las metamorfosis")
	tienda._cerrar()
	await t.esperar(2)

	# Más de una metamorfosis le quita el final bueno al Señor.
	t.iguales(await _camino(t, ej), "bueno", "con una metamorfosis sigue el camino bueno")
	ej.sumar_flag("metamorfosis", 1)
	t.iguales(await _camino(t, ej), "neutral", "con dos metamorfosis ya no hay camino bueno")

func _camino(t, ej) -> String:
	ej.kit_enemigo = "tinieblas"
	ej.frames_combate_enemigo = load("res://Escenas/Combate/Tinieblas/caballero_corrupto_frames.tres")
	var c = COMBATE.instantiate()
	t.root.add_child(c)
	await t.esperar(2)
	var camino: String = c.jefe.camino
	c.combate_terminado = true
	c.queue_free()
	await t.esperar(2)
	return camino
