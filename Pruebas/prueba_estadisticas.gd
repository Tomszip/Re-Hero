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

	t.cerca(ej.bonus_inspiracion(), 0.18, "con Agilidad 10 la Inspiración sale 18% más (además de caminar más rápido)")

	j.sabiduria = 10
	t.cerca(ej.descuento_sabiduria(), 0.64, "con Sabiduría 10 subir de nivel cuesta 36% menos")

	j.carisma = 10
	t.cerca(ej.descuento_carisma(), 0.64, "con Carisma 10 los precios bajan 36%")
	t.iguales(ej.precio_slix("pocion_vida"), 16, "y la poción de Slix cuesta 16 en vez de 25")

	j.inteligencia = 10
	t.cerca(ej.potencia_consumibles(), 1.72, "con Inteligencia 10 pociones y pergaminos rinden 72% más")
	t.cerca(ej.chance_no_gastar(), 0.45, "y hay 45% de chance de no gastarlos")
