extends RefCounted

# Menús del herrero (espada y armadura) y de la lámpara (estadísticas).

const NOMBRE := "Herrero y lámpara"

func correr(t) -> void:
	var mundo = await t.cargar_mundo()
	var j = t.jugador_quieto(mundo)

	# ---- herrero
	var herrero = t.get_first_node_in_group("menu_mejora")
	t.afirmar(herrero != null, "el menú del herrero está en el HUD")
	j.esquirlas_alma = 100
	herrero.abrir(j)
	await t.esperar(5)
	t.afirmar(t.paused, "abrir el herrero pausa el juego")
	t.iguales(herrero.precio("arma"), 10, "la primera mejora de la espada cuesta 10")
	herrero._mejorar("arma")
	t.iguales(j.bonus_arma, 11, "mejorar la espada sube su daño base en 1")
	t.iguales(j.esquirlas_alma, 90, "y cobra 10 esquirlas")
	t.iguales(herrero.precio("arma"), 15, "la siguiente cuesta 15 (x1,5)")
	j.esquirlas_alma = 5
	herrero._mejorar("armadura")
	t.iguales(j.bonus_armadura, 0, "sin esquirlas suficientes no mejora")
	j.esquirlas_alma = 100000
	j.bonus_arma = 20
	herrero._mejorar("arma")
	t.iguales(j.bonus_arma, 20, "la espada no pasa del nivel 10")
	herrero.cerrar()
	await t.esperar(20)
	t.afirmar(not t.paused, "cerrar el herrero despausa")
	t.iguales(herrero.get_child_count(), 0, "y borra su interfaz")

	# ---- lámpara
	var lampara = t.get_first_node_in_group("menu_subida_nivel")
	j.esquirlas_alma = 100
	lampara.abrir(j)
	await t.esperar(5)
	t.iguales(lampara.precio("constitucion"), 10, "subir una estadística en 1 cuesta 10")
	lampara._subir("constitucion")
	t.iguales(j.constitucion, 2, "la lámpara sube la estadística")
	t.iguales(j.hp_maximo, 110, "y recalcula la vida máxima")
	t.iguales(j.esquirlas_alma, 90, "cobrando las esquirlas")
	j.esquirlas_alma = 100000
	j.fuerza = 10
	lampara._subir("fuerza")
	t.iguales(j.fuerza, 10, "ninguna estadística pasa de 10")
	lampara.cerrar()
	await t.esperar(20)
	t.afirmar(not t.paused, "cerrar la lámpara despausa")
