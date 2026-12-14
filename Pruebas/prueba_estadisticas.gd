extends RefCounted

# Qué hace cada estadística del héroe (lámpara) fuera del combate.

const NOMBRE := "Estadísticas del héroe"

func correr(t) -> void:
	var mundo = await t.cargar_mundo()
	var j = t.jugador_quieto(mundo)
	var ej = t.estado()

	t.iguales(j.hp_maximo, 100, "con Constitución 1 la vida máxima es 100")
	j.constitucion = 5
	j.recalcular_stats()
	t.iguales(j.hp_maximo, 140, "cada punto de Constitución suma 10 de vida máxima")

	t.cerca(j.velocidad_movimiento(), 85.0, "con Agilidad 1 camina a la velocidad base")
	j.agilidad = 10
	t.cerca(j.velocidad_movimiento(), 85.0 * 1.27, "con Agilidad 10 camina 27% más rápido")

	j.esquirlas_alma = 0
	j.suerte = 4
	j.recolectar_esquirla(10)
	t.iguales(j.esquirlas_alma, 11, "con Suerte 4 una esquirla de 10 da 11")

	t.cerca(ej.probabilidad_hallazgo(), 0.0, "con Percepción 1 no se encuentran pociones")
	j.percepcion = 10
	t.cerca(ej.probabilidad_hallazgo(), 0.27, "con Percepción 10 hay 27% de encontrar una poción")
	var hallazgos := 0
	for i in 400:
		ej.inventario["pocion_vida"] = 0
		ej.intentar_hallazgo(j.global_position)
		hallazgos += ej.cantidad_objeto("pocion_vida")
	t.afirmar(hallazgos > 60 and hallazgos < 160, "romper 400 objetos con Percepción 10 da ~108 pociones (dio %d)" % hallazgos)
	ej.inventario.clear()

	j.carisma = 10
	t.cerca(ej.descuento_carisma(), 0.82, "con Carisma 10 los precios bajan 18%")
	t.iguales(ej.precio_slix("pocion_vida"), 21, "y la poción de Slix cuesta 21 en vez de 25")

	j.inteligencia = 10
	ej.agregar_objeto("pergamino_trueno")
	t.iguales(ej.usar_objeto("pergamino_trueno").get("danio"), 22, "con Inteligencia 10 el pergamino de trueno hace 22 en vez de 15")
